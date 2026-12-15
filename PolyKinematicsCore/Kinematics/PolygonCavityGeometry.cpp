#include "PolygonCavityGeometry.hpp"
#include <algorithm>
#include <cmath>

namespace polybox::engine {

PolygonCavityGeometry::PolygonCavityGeometry() noexcept {
    localRadiusFactors_.fill(1.0f);
    configureRegularPolygon(3u, 0.0f, 0.0f, 0.75f);
}

void PolygonCavityGeometry::configureRegularPolygon(
    uint8_t sides,
    float centerX,
    float centerY,
    float circumradius
) noexcept {
    const uint8_t clampedSides = static_cast<uint8_t>(
        std::clamp<int>(static_cast<int>(sides), 3, 12)
    );
    vertexCount_ = clampedSides;
    isEuclideanCustom_ = false;
    centerX_ = centerX;
    centerY_ = centerY;
    circumradius_ = HarmonicScaleTable::clampFinite(circumradius, 0.08f, 1.20f);

    const float stepAngle = PolyEngineConstants::kTwoPi / static_cast<float>(clampedSides);
    for (size_t i = 0; i < PolyEngineConstants::kMaxEdgesPerRotor; ++i) {
        if (i < clampedSides) {
            localAngles_[i] = static_cast<float>(i) * stepAngle;
            localRadiusFactors_[i] = 1.0f;
        } else {
            localAngles_[i] = 0.0f;
            localRadiusFactors_[i] = 1.0f;
        }
    }
    rebuildWorldEdgesFromLocalPolar();
}

void PolygonCavityGeometry::configureEuclideanPolygon(
    uint8_t pulses,
    uint8_t steps,
    float starIndentation,
    float centerX,
    float centerY,
    float circumradius
) noexcept {
    const int safeSteps = std::clamp<int>(static_cast<int>(steps), 3, static_cast<int>(PolyEngineConstants::kMaxEdgesPerRotor));
    const int safePulses = std::clamp<int>(static_cast<int>(pulses), 2, std::min<int>(12, safeSteps));
    const float safeIndent = HarmonicScaleTable::clampFinite(starIndentation, 0.0f, 0.42f);

    centerX_ = centerX;
    centerY_ = centerY;
    circumradius_ = HarmonicScaleTable::clampFinite(circumradius, 0.08f, 1.20f);
    isEuclideanCustom_ = true;

    // 使用 Bresenham / Bjorklund 整数斜率累加器在 safeSteps 个等分相位槽中均匀选取欧几里得脉冲顶点
    std::array<uint8_t, PolyEngineConstants::kMaxEdgesPerRotor> activeStepSlots{};
    size_t selectedCount = 0u;
    int bucket = 0;
    for (int s = 0; s < safeSteps; ++s) {
        bucket += safePulses;
        if (bucket >= safeSteps) {
            bucket -= safeSteps;
            if (selectedCount < PolyEngineConstants::kMaxEdgesPerRotor) {
                activeStepSlots[selectedCount++] = static_cast<uint8_t>(s);
            }
        }
    }
    if (selectedCount < 2u) {
        configureRegularPolygon(3u, centerX, centerY, circumradius);
        return;
    }

    if (selectedCount == 2u) {
        // 双脉冲 E(2, n) 双极欧几里得腔：在两个脉冲主顶点之间插入一对横向收腰鞍点构成闭合非自交四边菱形/双极星腔
        const float waistIndent = std::max(0.28f, safeIndent);
        const float a0 = (static_cast<float>(activeStepSlots[0]) / static_cast<float>(safeSteps))
                       * PolyEngineConstants::kTwoPi;
        float a1 = (static_cast<float>(activeStepSlots[1]) / static_cast<float>(safeSteps))
                 * PolyEngineConstants::kTwoPi;
        if (a1 <= a0) {
            a1 += PolyEngineConstants::kTwoPi;
        }
        const float mid01 = std::fmod(0.5f * (a0 + a1), PolyEngineConstants::kTwoPi);
        const float mid10 = std::fmod(0.5f * (a1 + a0 + PolyEngineConstants::kTwoPi), PolyEngineConstants::kTwoPi);
        vertexCount_ = 4u;
        localAngles_[0] = a0;
        localRadiusFactors_[0] = 1.0f;
        localAngles_[1] = mid01;
        localRadiusFactors_[1] = 1.0f - waistIndent;
        localAngles_[2] = std::fmod(a1, PolyEngineConstants::kTwoPi);
        localRadiusFactors_[2] = 1.0f;
        localAngles_[3] = mid10;
        localRadiusFactors_[3] = 1.0f - waistIndent;
    } else if (safeIndent <= 0.005f) {
        // 非对称凸多边形：仅连接被选中的欧几里得脉冲相位顶点（边长长短交错形成天然摇摆律动）
        vertexCount_ = static_cast<uint8_t>(selectedCount);
        for (size_t i = 0; i < selectedCount; ++i) {
            localAngles_[i] = (static_cast<float>(activeStepSlots[i]) / static_cast<float>(safeSteps))
                            * PolyEngineConstants::kTwoPi;
            localRadiusFactors_[i] = 1.0f;
        }
    } else {
        // 欧几里得星形谐振腔：在相邻两个脉冲外尖峰之间插入向内凹陷的鞍部顶点（总顶点数 2 * selectedCount <= 16）
        const size_t maxStarPairs = std::min<size_t>(selectedCount, PolyEngineConstants::kMaxEdgesPerRotor / 2u);
        vertexCount_ = static_cast<uint8_t>(maxStarPairs * 2u);
        for (size_t i = 0; i < maxStarPairs; ++i) {
            const float a0 = (static_cast<float>(activeStepSlots[i]) / static_cast<float>(safeSteps))
                           * PolyEngineConstants::kTwoPi;
            float a1 = (static_cast<float>(activeStepSlots[(i + 1u) % maxStarPairs]) / static_cast<float>(safeSteps))
                     * PolyEngineConstants::kTwoPi;
            if (a1 <= a0) {
                a1 += PolyEngineConstants::kTwoPi;
            }
            const float midAngle = std::fmod(0.5f * (a0 + a1), PolyEngineConstants::kTwoPi);
            localAngles_[2u * i] = a0;
            localRadiusFactors_[2u * i] = 1.0f;
            localAngles_[2u * i + 1u] = midAngle;
            localRadiusFactors_[2u * i + 1u] = 1.0f - safeIndent;
        }
    }

    rebuildWorldEdgesFromLocalPolar();
}

void PolygonCavityGeometry::updateWorldTransform(
    float centerX,
    float centerY,
    float circumradius,
    float rotationRadians,
    float angularVelocityRadPerSec
) noexcept {
    centerX_ = centerX;
    centerY_ = centerY;
    circumradius_ = HarmonicScaleTable::clampFinite(circumradius, 0.08f, 1.20f);

    float wrapped = std::fmod(rotationRadians, PolyEngineConstants::kTwoPi);
    if (wrapped < 0.0f) {
        wrapped += PolyEngineConstants::kTwoPi;
    }
    rotationRadians_ = wrapped;
    angularVelocity_ = HarmonicScaleTable::clampFinite(angularVelocityRadPerSec, -32.0f, 32.0f);
    rebuildWorldEdgesFromLocalPolar();
}

void PolygonCavityGeometry::rebuildWorldEdgesFromLocalPolar() noexcept {
    const size_t n = std::max<size_t>(3u, static_cast<size_t>(vertexCount_));
    for (size_t i = 0; i < n; ++i) {
        const float worldAngle = rotationRadians_ + localAngles_[i];
        const float radius = circumradius_ * localRadiusFactors_[i];
        worldVertX_[i] = centerX_ + radius * std::cos(worldAngle);
        worldVertY_[i] = centerY_ + radius * std::sin(worldAngle);
    }

    // 逆时针（CCW）顶点序：有向边向量 (dx, dy) 的右侧法线 (dy, -dx) 恒指向腔体外侧
    for (size_t i = 0; i < n; ++i) {
        const size_t next = (i + 1u) % n;
        auto& seg = worldEdges_[i];
        seg.startX = worldVertX_[i];
        seg.startY = worldVertY_[i];
        seg.endX = worldVertX_[next];
        seg.endY = worldVertY_[next];

        const float dx = seg.endX - seg.startX;
        const float dy = seg.endY - seg.startY;
        const float len = std::sqrt(dx * dx + dy * dy);
        if (len > 1.0e-6f) {
            const float invLen = 1.0f / len;
            seg.length = len;
            seg.tangentX = dx * invLen;
            seg.tangentY = dy * invLen;
            seg.outwardNormalX = dy * invLen;
            seg.outwardNormalY = -dx * invLen;
        } else {
            seg.length = 1.0e-4f;
            seg.tangentX = 1.0f;
            seg.tangentY = 0.0f;
            seg.outwardNormalX = 0.0f;
            seg.outwardNormalY = 1.0f;
        }
    }
}

WallContactManifold PolygonCavityGeometry::detectInteriorContainmentCollision(
    float marbleX,
    float marbleY,
    float marbleRadius
) const noexcept {
    WallContactManifold best{};
    const size_t n = std::max<size_t>(3u, static_cast<size_t>(vertexCount_));
    const float safeRadius = HarmonicScaleTable::clampFinite(marbleRadius, 0.005f, 0.12f);

    if (!isEuclideanCustom_) {
        // 凸多边形精确半平面内切距离判据：任意边外法线有符号距离 signedOut >= -safeRadius 即发生壁面接触或越界穿透
        float maxPenetration = 0.0f;
        for (size_t i = 0; i < n; ++i) {
            const auto& seg = worldEdges_[i];
            const float relX = marbleX - seg.startX;
            const float relY = marbleY - seg.startY;
            const float signedOutside = relX * seg.outwardNormalX + relY * seg.outwardNormalY;
            const float penetration = signedOutside + safeRadius;

            if (penetration > maxPenetration) {
                maxPenetration = penetration;
                best.hasPenetration = true;
                best.edgeIndex = static_cast<uint8_t>(i);
                best.penetrationDepth = penetration;
                best.normalX = seg.outwardNormalX;
                best.normalY = seg.outwardNormalY;

                const float projAlong = HarmonicScaleTable::clampFinite(
                    relX * seg.tangentX + relY * seg.tangentY,
                    0.0f,
                    seg.length
                );
                best.contactX = seg.startX + projAlong * seg.tangentX;
                best.contactY = seg.startY + projAlong * seg.tangentY;
            }
        }
    } else {
        // 异形/星形多边形（含非凸内折鞍点）：计算圆心到所有边线段的最短有向距离，以及外接安全球兜底约束
        float maxPenetration = 0.0f;
        for (size_t i = 0; i < n; ++i) {
            const auto& seg = worldEdges_[i];
            const float relX = marbleX - seg.startX;
            const float relY = marbleY - seg.startY;
            const float projAlong = HarmonicScaleTable::clampFinite(
                relX * seg.tangentX + relY * seg.tangentY,
                0.0f,
                seg.length
            );
            const float closestX = seg.startX + projAlong * seg.tangentX;
            const float closestY = seg.startY + projAlong * seg.tangentY;
            const float diffX = marbleX - closestX;
            const float diffY = marbleY - closestY;
            const float dist = std::sqrt(diffX * diffX + diffY * diffY);
            const float signedHalfPlane = relX * seg.outwardNormalX + relY * seg.outwardNormalY;

            // 当弹珠位于边外侧（signedHalfPlane > 0）或距线段不足弹珠半径时记录穿透深度
            float penetration = 0.0f;
            float nx = seg.outwardNormalX;
            float ny = seg.outwardNormalY;

            if (signedHalfPlane > 0.0f && projAlong > 0.0f && projAlong < seg.length) {
                penetration = signedHalfPlane + safeRadius;
            } else if (dist < safeRadius) {
                penetration = safeRadius - dist;
                if (dist > 1.0e-5f) {
                    // 指向外侧的排斥法线需满足与边外法线同半球，把弹珠往腔心回推
                    nx = -diffX / dist;
                    ny = -diffY / dist;
                    if (nx * seg.outwardNormalX + ny * seg.outwardNormalY < 0.0f) {
                        nx = -nx;
                        ny = -ny;
                    }
                }
            }

            if (penetration > maxPenetration) {
                maxPenetration = penetration;
                best.hasPenetration = true;
                best.edgeIndex = static_cast<uint8_t>(i);
                best.penetrationDepth = penetration;
                best.normalX = nx;
                best.normalY = ny;
                best.contactX = closestX;
                best.contactY = closestY;
            }
        }

        // 外接逃逸防护：若高速异形反射意外跨出外接圆，强制拉回最近边内侧
        const float rx = marbleX - centerX_;
        const float ry = marbleY - centerY_;
        const float radialDist = std::sqrt(rx * rx + ry * ry);
        const float maxAllowedR = std::max(0.04f, circumradius_ - safeRadius);
        if (!best.hasPenetration && radialDist > maxAllowedR && radialDist > 1.0e-5f) {
            best.hasPenetration = true;
            best.penetrationDepth = radialDist - maxAllowedR;
            best.normalX = rx / radialDist;
            best.normalY = ry / radialDist;
            best.contactX = centerX_ + best.normalX * circumradius_;
            best.contactY = centerY_ + best.normalY * circumradius_;
            const float polar = std::fmod(
                std::atan2(ry, rx) - rotationRadians_ + PolyEngineConstants::kTwoPi * 2.0f,
                PolyEngineConstants::kTwoPi
            );
            best.edgeIndex = static_cast<uint8_t>(
                (static_cast<size_t>((polar / PolyEngineConstants::kTwoPi) * static_cast<float>(n))) % n
            );
        }
    }

    if (best.hasPenetration) {
        // 旋转刚体壁接触点线速度：v_wall = omega x (r_contact - r_center)
        const float armX = best.contactX - centerX_;
        const float armY = best.contactY - centerY_;
        best.wallVelX = -angularVelocity_ * armY;
        best.wallVelY =  angularVelocity_ * armX;
    }
    return best;
}

} // namespace polybox::engine
