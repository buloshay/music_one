#include "MarbleCollisionSolver.hpp"
#include <algorithm>
#include <cmath>

namespace polybox::engine {

MarbleCollisionSolver::MarbleCollisionSolver() noexcept {
    resetAll();
}

void MarbleCollisionSolver::resetAll() noexcept {
    spawnSequenceCounter_ = 0u;
    dynamicTransposeSemitones_ = 0;
    for (auto& m : marbles_) {
        m = KineticMarbleEntity{};
    }
    for (auto& echo : tripletEchoes_) {
        echo = TripletEchoSlot{};
    }
}

size_t MarbleCollisionSolver::spawnMarble(
    uint8_t rotorIndex,
    MarbleMassProfile profile,
    float worldPosX,
    float worldPosY,
    float velX,
    float velY,
    float initialSpinRadPerSec
) noexcept {
    const uint8_t safeRotor = static_cast<uint8_t>(rotorIndex % PolyEngineConstants::kMaxRotors);

    // 统计目标转子当前已激活弹珠数，并记录该转子最早投入的旧槽位以便满 4 颗时平滑回收
    size_t countInRotor = 0u;
    size_t oldestInRotorSlot = 0u;
    uint64_t oldestSeq = UINT64_MAX;
    size_t firstFreeGlobalSlot = PolyEngineConstants::kMaxMarblesTotal;

    for (size_t idx = 0; idx < marbles_.size(); ++idx) {
        if (!marbles_[idx].isActive) {
            if (firstFreeGlobalSlot == PolyEngineConstants::kMaxMarblesTotal) {
                firstFreeGlobalSlot = idx;
            }
        } else if (marbles_[idx].rotorIndex == safeRotor) {
            ++countInRotor;
            if (marbles_[idx].spawnSequence < oldestSeq) {
                oldestSeq = marbles_[idx].spawnSequence;
                oldestInRotorSlot = idx;
            }
        }
    }

    size_t targetSlot = 0u;
    if (countInRotor >= PolyEngineConstants::kMaxMarblesPerRotor) {
        targetSlot = oldestInRotorSlot;
    } else if (firstFreeGlobalSlot < PolyEngineConstants::kMaxMarblesTotal) {
        targetSlot = firstFreeGlobalSlot;
    } else {
        // 全局 16 槽已满时回收全局最老槽位
        uint64_t globalOldest = UINT64_MAX;
        for (size_t idx = 0; idx < marbles_.size(); ++idx) {
            if (marbles_[idx].spawnSequence < globalOldest) {
                globalOldest = marbles_[idx].spawnSequence;
                targetSlot = idx;
            }
        }
    }

    auto& entity = marbles_[targetSlot];
    entity = KineticMarbleEntity{};
    entity.isActive = true;
    entity.rotorIndex = safeRotor;
    entity.profile = profile;
    entity.spawnSequence = ++spawnSequenceCounter_;
    entity.mass = massForProfile(profile);
    entity.radius = radiusForProfile(profile);
    entity.posX = HarmonicScaleTable::clampFinite(worldPosX, -1.25f, 1.25f);
    entity.posY = HarmonicScaleTable::clampFinite(worldPosY, -1.25f, 1.25f);
    entity.velX = HarmonicScaleTable::clampFinite(velX, -4.5f, 4.5f);
    entity.velY = HarmonicScaleTable::clampFinite(velY, -4.5f, 4.5f);
    entity.spinRadPerSec = HarmonicScaleTable::clampFinite(initialSpinRadPerSec, -40.0f, 40.0f);
    entity.trailX.fill(entity.posX);
    entity.trailY.fill(entity.posY);
    return targetSlot;
}

void MarbleCollisionSolver::removeMarbleInRotor(uint8_t rotorIndex, uint8_t slotWithinRotor) noexcept {
    const uint8_t safeRotor = static_cast<uint8_t>(rotorIndex % PolyEngineConstants::kMaxRotors);
    if (slotWithinRotor == 254u) {
        size_t newestIdx = marbles_.size();
        uint64_t maxSeq = 0u;
        for (size_t idx = 0; idx < marbles_.size(); ++idx) {
            if (marbles_[idx].isActive && marbles_[idx].rotorIndex == safeRotor &&
                marbles_[idx].spawnSequence >= maxSeq) {
                maxSeq = marbles_[idx].spawnSequence;
                newestIdx = idx;
            }
        }
        if (newestIdx < marbles_.size()) {
            marbles_[newestIdx].isActive = false;
        }
        return;
    }
    uint8_t seen = 0u;
    for (auto& m : marbles_) {
        if (m.isActive && m.rotorIndex == safeRotor) {
            if (seen == slotWithinRotor) {
                m.isActive = false;
                return;
            }
            ++seen;
        }
    }
}

void MarbleCollisionSolver::clearRotorMarbles(uint8_t rotorIndex) noexcept {
    for (auto& m : marbles_) {
        if (rotorIndex == 255u || m.rotorIndex == rotorIndex) {
            m.isActive = false;
        }
    }
}

void MarbleCollisionSolver::resolvePairwiseElasticCollision(
    KineticMarbleEntity& marbleA,
    KineticMarbleEntity& marbleB,
    float restitution
) noexcept {
    if (!marbleA.isActive || !marbleB.isActive) {
        return;
    }
    const float dx = marbleB.posX - marbleA.posX;
    const float dy = marbleB.posY - marbleA.posY;
    const float minDist = marbleA.radius + marbleB.radius;
    const float distSq = dx * dx + dy * dy;

    if (distSq >= minDist * minDist) {
        return;
    }

    const float dist = std::sqrt(distSq);
    float nx = 1.0f;
    float ny = 0.0f;
    if (dist > 1.0e-6f) {
        nx = dx / dist;
        ny = dy / dist;
    }

    const float invMassA = 1.0f / std::max(0.1f, marbleA.mass);
    const float invMassB = 1.0f / std::max(0.1f, marbleB.mass);
    const float invMassSum = invMassA + invMassB;

    // 1. 按逆质量比例分离穿透重叠量，保持质心位置严格不变
    const float overlap = minDist - dist;
    if (overlap > 0.0f) {
        const float corr = overlap / invMassSum;
        marbleA.posX -= corr * invMassA * nx;
        marbleA.posY -= corr * invMassA * ny;
        marbleB.posX += corr * invMassB * nx;
        marbleB.posY += corr * invMassB * ny;
    }

    // 2. 沿碰撞法线执行精确牛顿弹性冲量交换，严格保证 mA*vA' + mB*vB' == mA*vA + mB*vB
    const float relVelX = marbleB.velX - marbleA.velX;
    const float relVelY = marbleB.velY - marbleA.velY;
    const float velAlongNormal = relVelX * nx + relVelY * ny;

    if (velAlongNormal >= 0.0f) {
        return;
    }

    const float safeE = HarmonicScaleTable::clampFinite(restitution, 0.0f, 1.0f);
    const float impulseScalar = -(1.0f + safeE) * velAlongNormal / invMassSum;
    const float impulseX = impulseScalar * nx;
    const float impulseY = impulseScalar * ny;

    marbleA.velX -= impulseX * invMassA;
    marbleA.velY -= impulseY * invMassA;
    marbleB.velX += impulseX * invMassB;
    marbleB.velY += impulseY * invMassB;
}

void MarbleCollisionSolver::scheduleTripletSubPulses(
    const AcousticStrikeTrigger& primaryStrike,
    float masterTempoBpm
) noexcept {
    const float safeBpm = HarmonicScaleTable::clampFinite(masterTempoBpm, 30.0f, 220.0f);
    const float beatSec = 60.0f / safeBpm;
    const std::array<float, 2> delays = {beatSec / 6.0f, beatSec / 3.0f};
    const std::array<float, 2> velDecays = {0.64f, 0.40f};
    const std::array<int32_t, 2> degreeSteps = {2, 4};

    for (size_t sub = 0; sub < 2u; ++sub) {
        for (auto& slot : tripletEchoes_) {
            if (!slot.isPending) {
                slot.isPending = true;
                slot.remainingSeconds = delays[sub];
                slot.payload = primaryStrike;
                slot.payload.isTripletSubPulse = true;
                slot.payload.scaleDegreeIndex = primaryStrike.scaleDegreeIndex + degreeSteps[sub];
                slot.payload.normalizedVelocity = HarmonicScaleTable::clampFinite(
                    primaryStrike.normalizedVelocity * velDecays[sub],
                    0.08f,
                    0.95f
                );
                break;
            }
        }
    }
}

size_t MarbleCollisionSolver::stepArenaSubframe(
    float dtSec,
    float masterTempoBpm,
    bool enableSteadySpeedEnvelope,
    const std::array<PolygonCavityGeometry, PolyEngineConstants::kMaxRotors>& cavities,
    const std::array<bool, PolyEngineConstants::kMaxRotors>& rotorActiveFlags,
    const std::array<std::array<EdgeAcousticMode, PolyEngineConstants::kMaxEdgesPerRotor>, PolyEngineConstants::kMaxRotors>& edgeModes,
    std::array<std::array<float, PolyEngineConstants::kMaxEdgesPerRotor>, PolyEngineConstants::kMaxRotors>& inOutEdgeWaveEnergy,
    const ChaosGravityAndPendulumField& forceField,
    float gravityTiltX,
    float gravityTiltY,
    float magneticWellBlend,
    ArenaTopologyKind topology,
    std::array<AcousticStrikeTrigger, kMaxTriggersPerSubstep>& outTriggers
) noexcept {
    size_t triggerCount = 0u;
    const float safeDt = HarmonicScaleTable::clampFinite(dtSec, 1.0e-5f, 0.02f);

    // 1. 优先推进到期三连音分裂回声槽
    for (auto& slot : tripletEchoes_) {
        if (!slot.isPending) {
            continue;
        }
        slot.remainingSeconds -= safeDt;
        if (slot.remainingSeconds <= 0.0f) {
            slot.isPending = false;
            if (triggerCount < kMaxTriggersPerSubstep) {
                outTriggers[triggerCount++] = slot.payload;
            }
        }
    }

    // 2. 计算同腔 DipoleMagnet 磁偶极排斥力并积分外力 + 马格努斯横向升力
    for (size_t i = 0; i < marbles_.size(); ++i) {
        auto& m = marbles_[i];
        if (!m.isActive) {
            continue;
        }
        const uint8_t rIdx = m.rotorIndex;
        if (rIdx >= PolyEngineConstants::kMaxRotors || !rotorActiveFlags[rIdx]) {
            continue;
        }

        if (m.wallCooldownSubsteps > 0u) {
            --m.wallCooldownSubsteps;
        }

        const auto& cavity = cavities[rIdx];
        const float relX = m.posX - cavity.centerX();
        const float relY = m.posY - cavity.centerY();

        const ForceFieldSample field = forceField.evaluateAtLocalOffset(
            relX,
            relY,
            gravityTiltX,
            gravityTiltY,
            magneticWellBlend,
            topology
        );

        // 马格努斯横向气动/涡旋升力：a_M = c_M * omega_spin * (-vy, vx)
        constexpr float kMagnusCoeff = 0.095f;
        const float magnusAccelX = -kMagnusCoeff * m.spinRadPerSec * m.velY;
        const float magnusAccelY =  kMagnusCoeff * m.spinRadPerSec * m.velX;

        // 磁偶极珠（DipoleMagnet）对同腔其他弹珠施加软核反立方排斥偏转力
        float dipoleAccelX = 0.0f;
        float dipoleAccelY = 0.0f;
        for (size_t j = 0; j < marbles_.size(); ++j) {
            if (i == j || !marbles_[j].isActive || marbles_[j].rotorIndex != rIdx) {
                continue;
            }
            if (m.profile == MarbleMassProfile::DipoleMagnet || marbles_[j].profile == MarbleMassProfile::DipoleMagnet) {
                const float dx = m.posX - marbles_[j].posX;
                const float dy = m.posY - marbles_[j].posY;
                const float r2 = dx * dx + dy * dy + 0.0045f;
                if (r2 < 0.16f) {
                    const float invR3 = 0.018f / (r2 * std::sqrt(r2) * m.mass);
                    dipoleAccelX += dx * invR3;
                    dipoleAccelY += dy * invR3;
                }
            }
        }

        m.velX += (field.accelX + magnusAccelX + dipoleAccelX) * safeDt;
        m.velY += (field.accelY + magnusAccelY + dipoleAccelY) * safeDt;
        m.spinRadPerSec *= (1.0f - 0.12f * safeDt);

        if (enableSteadySpeedEnvelope) {
            const float speedSq = m.velX * m.velX + m.velY * m.velY;
            const float minSpeedSq = 0.16f;
            const float maxSpeedSq = 4.80f;
            if (speedSq > 1.0e-7f && speedSq < minSpeedSq) {
                const float boost = 1.0f + 1.45f * safeDt;
                m.velX *= boost;
                m.velY *= boost;
            } else if (speedSq > maxSpeedSq) {
                const float scale = std::sqrt(maxSpeedSq / speedSq);
                m.velX *= scale;
                m.velY *= scale;
            }
        }

        m.posX += m.velX * safeDt;
        m.posY += m.velY * safeDt;
        m.impactFlash *= 0.92f;

        if (++m.trailSubstepDivider >= 3u) {
            m.trailSubstepDivider = 0u;
            m.trailX[m.trailWriteCursor] = m.posX;
            m.trailY[m.trailWriteCursor] = m.posY;
            m.trailWriteCursor = static_cast<uint8_t>((m.trailWriteCursor + 1u) % PolyEngineConstants::kMarbleTrailPoints);
        }
    }

    // 3. 求解同腔活跃弹珠对之间的质量加权二维弹性散射
    for (size_t i = 0; i < marbles_.size(); ++i) {
        if (!marbles_[i].isActive) {
            continue;
        }
        for (size_t j = i + 1u; j < marbles_.size(); ++j) {
            if (!marbles_[j].isActive || marbles_[i].rotorIndex != marbles_[j].rotorIndex) {
                continue;
            }
            const bool hasFelt = (marbles_[i].profile == MarbleMassProfile::FeltDamper ||
                                  marbles_[j].profile == MarbleMassProfile::FeltDamper);
            const float pairRestitution = hasFelt ? 0.74f : 0.96f;
            resolvePairwiseElasticCollision(marbles_[i], marbles_[j], pairRestitution);
        }
    }

    // 4. 求解旋转多边形腔壁内约束反射与五态声学触发
    for (size_t i = 0; i < marbles_.size(); ++i) {
        auto& m = marbles_[i];
        if (!m.isActive) {
            continue;
        }
        const uint8_t rIdx = m.rotorIndex;
        if (rIdx >= PolyEngineConstants::kMaxRotors || !rotorActiveFlags[rIdx]) {
            continue;
        }

        const auto& cavity = cavities[rIdx];
        const WallContactManifold contact = cavity.detectInteriorContainmentCollision(m.posX, m.posY, m.radius);
        if (!contact.hasPenetration) {
            continue;
        }

        // 将穿透的弹珠沿外法线反方向推回腔体合法内切面
        m.posX -= contact.penetrationDepth * contact.normalX;
        m.posY -= contact.penetrationDepth * contact.normalY;

        // 相对旋转壁的速度分解
        const float relVx = m.velX - contact.wallVelX;
        const float relVy = m.velY - contact.wallVelY;
        const float vn = relVx * contact.normalX + relVy * contact.normalY;

        if (vn <= 0.015f) {
            continue;
        }

        const uint8_t hitEdge = static_cast<uint8_t>(contact.edgeIndex % cavity.vertexCount());
        const EdgeAcousticMode edgeMode = edgeModes[rIdx][hitEdge];

        const float wallRestitution = (m.profile == MarbleMassProfile::FeltDamper)
            ? 0.76f
            : ((edgeMode == EdgeAcousticMode::MutedRubber) ? 0.94f : 0.98f);

        // 法向弹性反射 + 旋转壁面切向摩擦带动与自旋角速度激发
        const float tx = -contact.normalY;
        const float ty =  contact.normalX;
        const float vt = relVx * tx + relVy * ty;

        const float reflectedRelVx = relVx - (1.0f + wallRestitution) * vn * contact.normalX - 0.14f * vt * tx;
        const float reflectedRelVy = relVy - (1.0f + wallRestitution) * vn * contact.normalY - 0.14f * vt * ty;

        m.velX = contact.wallVelX + reflectedRelVx;
        m.velY = contact.wallVelY + reflectedRelVy;
        m.spinRadPerSec = HarmonicScaleTable::clampFinite(m.spinRadPerSec + vt * 3.2f, -36.0f, 36.0f);

        if (m.wallCooldownSubsteps > 0u) {
            continue;
        }

        m.wallCooldownSubsteps = 10u;
        m.lastEdgeHit = hitEdge;
        ++m.validWallHitCount;

        const float massBoost = (m.profile == MarbleMassProfile::TungstenCore) ? 1.28f : 1.0f;
        const float normImpulse = HarmonicScaleTable::clampFinite(vn * 0.62f * massBoost, 0.08f, 1.0f);
        m.impactFlash = normImpulse;

        // 静音橡皮休止边（MutedRubber）：仅更新阻尼缓冲能量包络，严格零声部激发、零 MIDI 事件
        if (edgeMode == EdgeAcousticMode::MutedRubber) {
            inOutEdgeWaveEnergy[rIdx][hitEdge] = std::max(inOutEdgeWaveEnergy[rIdx][hitEdge], normImpulse * 0.35f);
            continue;
        }

        // 激发腔壁一维驻波琴弦视觉颤动包络
        inOutEdgeWaveEnergy[rIdx][hitEdge] = std::max(inOutEdgeWaveEnergy[rIdx][hitEdge], normImpulse);

        // 分频幽灵珠（GhostDivider）：严格每逢偶数次有效撞壁（2, 4, 6...）才触发声部与 MIDI
        if (m.profile == MarbleMassProfile::GhostDivider && ((m.validWallHitCount % 2u) != 0u)) {
            continue;
        }

        // 移调触发边（RootTransposeTrigger）：沿纯五度圈步进移调全局动态根音偏移
        if (edgeMode == EdgeAcousticMode::RootTransposeTrigger) {
            dynamicTransposeSemitones_ = ((dynamicTransposeSemitones_ + 7 + 12) % 24) - 12;
        }

        // 按转子层级分配低/中/高声部八度区间
        int32_t baseOctave = 0;
        if (rIdx == 0u) {
            baseOctave = -1;
        } else if (rIdx >= 2u) {
            baseOctave = 1;
        }
        if (edgeMode == EdgeAcousticMode::HarmonicOctave) {
            baseOctave += 1;
        }

        int32_t degree = static_cast<int32_t>(hitEdge) + static_cast<int32_t>(i % 2u) * 2;
        if (edgeMode == EdgeAcousticMode::HarmonicFifth) {
            degree += 3;
        }

        if (triggerCount < kMaxTriggersPerSubstep) {
            AcousticStrikeTrigger trig{};
            trig.rotorIndex = rIdx;
            trig.edgeIndex = hitEdge;
            trig.marbleProfile = m.profile;
            trig.edgeMode = edgeMode;
            trig.scaleDegreeIndex = degree;
            trig.octaveOffset = baseOctave;
            trig.normalizedVelocity = normImpulse;
            trig.stereoPan = HarmonicScaleTable::clampFinite(m.posX, -1.0f, 1.0f);
            trig.isFeltDamperStrike = (m.profile == MarbleMassProfile::FeltDamper);
            trig.isTripletSubPulse = false;
            outTriggers[triggerCount++] = trig;

            // 三连音分裂母珠（TripletFission）：强冲量撞击（>= 0.45）时无堆分配排入 2 枚三连音分裂回声
            if (m.profile == MarbleMassProfile::TripletFission && normImpulse >= 0.45f) {
                scheduleTripletSubPulses(trig, masterTempoBpm);
            }
        }
    }

    return triggerCount;
}

uint8_t MarbleCollisionSolver::exportVisualTelemetry(
    std::array<MarbleVisualTelemetry, PolyEngineConstants::kMaxMarblesTotal>& outMarbles
) const noexcept {
    uint8_t activeTotal = 0u;
    for (size_t i = 0; i < PolyEngineConstants::kMaxMarblesTotal; ++i) {
        const auto& src = marbles_[i];
        auto& dst = outMarbles[i];
        if (!src.isActive) {
            dst = MarbleVisualTelemetry{};
            continue;
        }
        ++activeTotal;
        dst.isActive = 1u;
        dst.rotorIndex = src.rotorIndex;
        dst.massProfile = static_cast<uint8_t>(src.profile);
        dst.lastEdgeHit = src.lastEdgeHit;
        dst.posX = src.posX;
        dst.posY = src.posY;
        dst.velX = src.velX;
        dst.velY = src.velY;
        dst.spinRadPerSec = src.spinRadPerSec;
        dst.impactFlashEnvelope = src.impactFlash;
        dst.trailX = src.trailX;
        dst.trailY = src.trailY;
    }
    return activeTotal;
}

} // namespace polybox::engine
