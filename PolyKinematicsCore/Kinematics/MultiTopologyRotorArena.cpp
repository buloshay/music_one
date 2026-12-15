#include "MultiTopologyRotorArena.hpp"
#include <algorithm>
#include <cmath>

namespace polybox::engine {

MultiTopologyRotorArena::MultiTopologyRotorArena() noexcept {
    resetToFactoryOrbit();
}

void MultiTopologyRotorArena::resetToFactoryOrbit() noexcept {
    topology_ = ArenaTopologyKind::ConcentricTourbillon;
    sunUnwrappedPhaseRad_ = 0.0;
    tourbillonUnwrappedPhases_.fill(0.0);
    transientOmegaOffsets_.fill(0.0f);
    forceField_.reset();
    collisionSolver_.resetAll();

    for (size_t r = 0; r < PolyEngineConstants::kMaxRotors; ++r) {
        edgeModes_[r].fill(EdgeAcousticMode::ResonantBase);
        edgeStandingWaves_[r].fill(0.0f);
    }

    rotorActive_ = {true, true, true, false, false};
    recomputeTopologyCentersAndRadii(false);

    cavities_[0].configureRegularPolygon(3u, layoutCenterX_[0], layoutCenterY_[0], layoutRadius_[0]);
    cavities_[1].configureRegularPolygon(4u, layoutCenterX_[1], layoutCenterY_[1], layoutRadius_[1]);
    cavities_[2].configureRegularPolygon(5u, layoutCenterX_[2], layoutCenterY_[2], layoutRadius_[2]);
    cavities_[3].configureRegularPolygon(6u, layoutCenterX_[3], layoutCenterY_[3], layoutRadius_[3]);
    cavities_[4].configureRegularPolygon(8u, layoutCenterX_[4], layoutCenterY_[4], layoutRadius_[4]);

    seedDefaultMarblesForActiveRotors();
}

void MultiTopologyRotorArena::seedDefaultMarblesForActiveRotors() noexcept {
    // 为激活腔体布置初始高能非对称切向速度，保证冷启动 0.1 秒内立即碰撞发声
    if (rotorActive_[0]) {
        collisionSolver_.spawnMarble(
            0u, MarbleMassProfile::TungstenCore,
            layoutCenterX_[0] + 0.18f, layoutCenterY_[0] + 0.12f,
            -0.78f, 0.96f, 4.5f
        );
        collisionSolver_.spawnMarble(
            0u, MarbleMassProfile::BorosilicateGlass,
            layoutCenterX_[0] - 0.21f, layoutCenterY_[0] - 0.08f,
            0.92f, -0.74f, -6.0f
        );
    }
    if (rotorActive_[1]) {
        collisionSolver_.spawnMarble(
            1u, MarbleMassProfile::BorosilicateGlass,
            layoutCenterX_[1] + 0.11f, layoutCenterY_[1] - 0.14f,
            0.88f, 0.84f, 5.2f
        );
    }
    if (rotorActive_[2]) {
        collisionSolver_.spawnMarble(
            2u, MarbleMassProfile::BorosilicateGlass,
            layoutCenterX_[2] - 0.07f, layoutCenterY_[2] + 0.06f,
            -0.96f, 0.72f, -8.0f
        );
    }
}

void MultiTopologyRotorArena::recomputeTopologyCentersAndRadii(bool relocateExistingMarbles) noexcept {
    std::array<float, PolyEngineConstants::kMaxRotors> oldCX = layoutCenterX_;
    std::array<float, PolyEngineConstants::kMaxRotors> oldCY = layoutCenterY_;
    std::array<float, PolyEngineConstants::kMaxRotors> oldR  = layoutRadius_;

    if (topology_ == ArenaTopologyKind::PlanetaryGearTrain) {
        // 5 轮行星齿轮阵列：中央太阳轮 Rotor 0 位于原点，4 枚从动行星轮对称咬合在对角象限节圆上
        constexpr float kSunRadius = 0.30f;
        constexpr float kPlanetRadius = 0.27f;
        constexpr float kOrbitPitchDist = 0.59f;

        layoutCenterX_[0] = 0.0f;
        layoutCenterY_[0] = 0.0f;
        layoutRadius_[0]  = kSunRadius;

        constexpr std::array<float, 4> kMountAngles = {
            0.25f * PolyEngineConstants::kPi,
            0.75f * PolyEngineConstants::kPi,
            1.25f * PolyEngineConstants::kPi,
            1.75f * PolyEngineConstants::kPi
        };
        for (size_t p = 0; p < 4u; ++p) {
            layoutCenterX_[p + 1u] = kOrbitPitchDist * std::cos(kMountAngles[p]);
            layoutCenterY_[p + 1u] = kOrbitPitchDist * std::sin(kMountAngles[p]);
            layoutRadius_[p + 1u]  = kPlanetRadius;
        }
    } else {
        // 同心陀飞轮与双摆混沌场共享同心嵌套中心 (0, 0)，由外向内层级排布
        constexpr std::array<float, PolyEngineConstants::kMaxRotors> kConcentricRadii = {
            0.88f, 0.62f, 0.40f, 0.25f, 0.16f
        };
        for (size_t r = 0; r < PolyEngineConstants::kMaxRotors; ++r) {
            layoutCenterX_[r] = 0.0f;
            layoutCenterY_[r] = 0.0f;
            layoutRadius_[r]  = kConcentricRadii[r];
        }
    }

    for (size_t r = 0; r < PolyEngineConstants::kMaxRotors; ++r) {
        cavities_[r].updateWorldTransform(
            layoutCenterX_[r],
            layoutCenterY_[r],
            layoutRadius_[r],
            cavities_[r].rotationRadians(),
            cavities_[r].angularVelocity()
        );
    }

    if (relocateExistingMarbles) {
        // 收集并按比例平移/缩放各腔现有弹珠坐标至新腔心安全内切区
        struct SavedMarble {
            uint8_t rotor;
            MarbleMassProfile profile;
            float localNormX;
            float localNormY;
            float vx;
            float vy;
            float spin;
        };
        std::array<SavedMarble, PolyEngineConstants::kMaxMarblesTotal> saved{};
        size_t savedCount = 0u;

        for (size_t i = 0; i < PolyEngineConstants::kMaxMarblesTotal; ++i) {
            const auto& ent = collisionSolver_.entityAt(i);
            if (!ent.isActive) {
                continue;
            }
            const uint8_t r = ent.rotorIndex;
            const float denom = std::max(0.08f, oldR[r]);
            saved[savedCount++] = SavedMarble{
                r,
                ent.profile,
                HarmonicScaleTable::clampFinite((ent.posX - oldCX[r]) / denom, -0.45f, 0.45f),
                HarmonicScaleTable::clampFinite((ent.posY - oldCY[r]) / denom, -0.45f, 0.45f),
                ent.velX,
                ent.velY,
                ent.spinRadPerSec
            };
        }

        collisionSolver_.clearRotorMarbles(255u);
        for (size_t k = 0; k < savedCount; ++k) {
            const auto& s = saved[k];
            const float newX = layoutCenterX_[s.rotor] + s.localNormX * layoutRadius_[s.rotor] * 0.65f;
            const float newY = layoutCenterY_[s.rotor] + s.localNormY * layoutRadius_[s.rotor] * 0.65f;
            collisionSolver_.spawnMarble(s.rotor, s.profile, newX, newY, s.vx, s.vy, s.spin);
        }
    }
}

void MultiTopologyRotorArena::setTopologyKind(ArenaTopologyKind nextTopology) noexcept {
    if (topology_ == nextTopology) {
        return;
    }
    topology_ = nextTopology;
    recomputeTopologyCentersAndRadii(true);
}

void MultiTopologyRotorArena::setRotorPolygonSides(uint8_t rotorIndex, uint8_t sidesOrZero) noexcept {
    const size_t r = rotorIndex % PolyEngineConstants::kMaxRotors;
    if (sidesOrZero < 3u) {
        rotorActive_[r] = false;
        static constexpr std::array<uint8_t, PolyEngineConstants::kMaxRotors> kDefaultSides = {3u, 4u, 5u, 6u, 8u};
        cavities_[r].configureRegularPolygon(
            kDefaultSides[r],
            layoutCenterX_[r],
            layoutCenterY_[r],
            layoutRadius_[r]
        );
        return;
    }
    const bool wasInactive = !rotorActive_[r];
    rotorActive_[r] = true;
    const uint8_t clampedSides = static_cast<uint8_t>(std::clamp<int>(static_cast<int>(sidesOrZero), 3, 12));
    cavities_[r].configureRegularPolygon(
        clampedSides,
        layoutCenterX_[r],
        layoutCenterY_[r],
        layoutRadius_[r]
    );

    if (wasInactive) {
        bool hasAnyMarble = false;
        for (size_t i = 0; i < PolyEngineConstants::kMaxMarblesTotal; ++i) {
            const auto& m = collisionSolver_.entityAt(i);
            if (m.isActive && m.rotorIndex == r) {
                hasAnyMarble = true;
                break;
            }
        }
        if (!hasAnyMarble) {
            collisionSolver_.spawnMarble(
                static_cast<uint8_t>(r),
                MarbleMassProfile::BorosilicateGlass,
                layoutCenterX_[r] + 0.05f,
                layoutCenterY_[r] + 0.04f,
                0.82f,
                -0.68f,
                4.0f
            );
        }
    }
}

void MultiTopologyRotorArena::setRotorEuclideanGeometry(
    uint8_t rotorIndex,
    uint8_t pulses,
    uint8_t steps,
    float starIndentation
) noexcept {
    const size_t r = rotorIndex % PolyEngineConstants::kMaxRotors;
    rotorActive_[r] = true;
    cavities_[r].configureEuclideanPolygon(
        pulses,
        steps,
        starIndentation,
        layoutCenterX_[r],
        layoutCenterY_[r],
        layoutRadius_[r]
    );
}

void MultiTopologyRotorArena::setOrCycleEdgeMode(
    uint8_t rotorIndex,
    uint8_t edgeIndex,
    EdgeAcousticMode explicitMode,
    bool cycleNext
) noexcept {
    const size_t r = rotorIndex % PolyEngineConstants::kMaxRotors;
    const size_t e = edgeIndex % PolyEngineConstants::kMaxEdgesPerRotor;
    if (cycleNext) {
        const uint8_t nextRaw = static_cast<uint8_t>((static_cast<uint8_t>(edgeModes_[r][e]) + 1u) % 5u);
        edgeModes_[r][e] = static_cast<EdgeAcousticMode>(nextRaw);
    } else {
        edgeModes_[r][e] = explicitMode;
    }
}

void MultiTopologyRotorArena::applyAngularScrubImpulse(uint8_t rotorIndex, float deltaOmegaRadPerSec) noexcept {
    const size_t r = (topology_ == ArenaTopologyKind::PlanetaryGearTrain)
        ? 0u
        : (rotorIndex % PolyEngineConstants::kMaxRotors);
    transientOmegaOffsets_[r] = HarmonicScaleTable::clampFinite(
        transientOmegaOffsets_[r] + deltaOmegaRadPerSec,
        -18.0f,
        18.0f
    );
}

size_t MultiTopologyRotorArena::stepSubframe(
    float dtSec,
    float masterTempoBpm,
    float motionRateMultiplier,
    float gravityTiltX,
    float gravityTiltY,
    float magneticWellBlend,
    bool enableSteadySpeedEnvelope,
    std::array<AcousticStrikeTrigger, MarbleCollisionSolver::kMaxTriggersPerSubstep>& outTriggers
) noexcept {
    const float safeDt = HarmonicScaleTable::clampFinite(dtSec, 1.0e-5f, 0.02f);
    const float safeBpm = HarmonicScaleTable::clampFinite(masterTempoBpm, 30.0f, 220.0f);
    const float safeRate = HarmonicScaleTable::clampFinite(motionRateMultiplier, 0.0f, 2.5f);

    // 1. 推进双摆与洛伦兹混沌力场
    forceField_.stepSubframe(safeDt, safeRate);

    const float beatsPerSec = safeBpm / 60.0f;
    // 主驱动轴基准角速度：每 4 拍完整旋转一圈（2*pi / 4 = pi/2 rad/beat）
    const float baseQuarterBarOmega = beatsPerSec * (0.5f * PolyEngineConstants::kPi) * safeRate;

    // 衰减外圈搓盘瞬态偏置
    for (float& offset : transientOmegaOffsets_) {
        offset *= std::exp(-3.2f * safeDt);
        if (std::abs(offset) < 1.0e-5f) {
            offset = 0.0f;
        }
    }

    if (topology_ == ArenaTopologyKind::PlanetaryGearTrain) {
        // 行星齿轮无滑移啮合传动铁律：
        // 太阳轮 Rotor 0 角速度为 omega_0，任意从动行星轮 k (1..4) 角速度严格等于 -omega_0 * (N_0 / N_k)，
        // 且旋转相位直接由双精度累积主轴角 sunUnwrappedPhaseRad_ * (-N_0 / N_k) 导出，彻底消除数小时运行累积漂移！
        const float sunSides = static_cast<float>(std::max<uint8_t>(3u, cavities_[0].vertexCount()));
        const float omega0 = baseQuarterBarOmega + transientOmegaOffsets_[0];
        sunUnwrappedPhaseRad_ += static_cast<double>(omega0) * static_cast<double>(safeDt);

        const float sunWrapped = static_cast<float>(
            std::fmod(sunUnwrappedPhaseRad_, static_cast<double>(PolyEngineConstants::kTwoPi))
        );
        cavities_[0].updateWorldTransform(layoutCenterX_[0], layoutCenterY_[0], layoutRadius_[0], sunWrapped, omega0);

        for (size_t k = 1u; k < PolyEngineConstants::kMaxRotors; ++k) {
            const float planetSides = static_cast<float>(std::max<uint8_t>(3u, cavities_[k].vertexCount()));
            const double gearRatio = -static_cast<double>(sunSides) / static_cast<double>(planetSides);
            const float omegaPlanet = static_cast<float>(static_cast<double>(omega0) * gearRatio);
            const double planetUnwrapped = sunUnwrappedPhaseRad_ * gearRatio + static_cast<double>(k) * 0.39269908169872414;
            const float planetWrapped = static_cast<float>(
                std::fmod(planetUnwrapped, static_cast<double>(PolyEngineConstants::kTwoPi))
            );
            cavities_[k].updateWorldTransform(
                layoutCenterX_[k],
                layoutCenterY_[k],
                layoutRadius_[k],
                planetWrapped,
                omegaPlanet
            );
        }
    } else {
        // 同心陀飞轮 / 双摆耦合旋转：各环按和谐正反拍比旋转
        static constexpr std::array<float, PolyEngineConstants::kMaxRotors> kHarmonicSpinMultipliers = {
            1.0f, -4.0f / 3.0f, 5.0f / 3.0f, -2.0f, 2.5f
        };
        const float chaosMod = (topology_ == ArenaTopologyKind::CoupledPendulumField)
            ? (1.0f + 0.25f * std::sin(forceField_.secondaryPendulumAngle()))
            : 1.0f;

        for (size_t r = 0; r < PolyEngineConstants::kMaxRotors; ++r) {
            const float omegaR = baseQuarterBarOmega * kHarmonicSpinMultipliers[r] * chaosMod
                               + transientOmegaOffsets_[r];
            tourbillonUnwrappedPhases_[r] += static_cast<double>(omegaR) * static_cast<double>(safeDt);
            const float wrapped = static_cast<float>(
                std::fmod(tourbillonUnwrappedPhases_[r], static_cast<double>(PolyEngineConstants::kTwoPi))
            );
            cavities_[r].updateWorldTransform(
                layoutCenterX_[r],
                layoutCenterY_[r],
                layoutRadius_[r],
                wrapped,
                omegaR
            );
        }
    }

    // 衰减所有腔壁驻波振幅包络
    const float waveDecay = std::exp(-11.0f * safeDt);
    for (size_t r = 0; r < PolyEngineConstants::kMaxRotors; ++r) {
        for (float& e : edgeStandingWaves_[r]) {
            e *= waveDecay;
            if (e < 1.0e-5f) {
                e = 0.0f;
            }
        }
    }

    // 2. 推进刚体弹珠碰撞求解器
    return collisionSolver_.stepArenaSubframe(
        safeDt,
        safeBpm,
        enableSteadySpeedEnvelope,
        cavities_,
        rotorActive_,
        edgeModes_,
        edgeStandingWaves_,
        forceField_,
        gravityTiltX,
        gravityTiltY,
        magneticWellBlend,
        topology_,
        outTriggers
    );
}

void MultiTopologyRotorArena::exportArenaSnapshot(ArenaTelemetrySnapshot& outSnapshot) const noexcept {
    outSnapshot.topologyKind = static_cast<uint8_t>(topology_);
    for (size_t r = 0; r < PolyEngineConstants::kMaxRotors; ++r) {
        auto& dst = outSnapshot.rotors[r];
        const auto& cav = cavities_[r];
        dst.isActive = rotorActive_[r] ? 1u : 0u;
        dst.numSides = cav.vertexCount();
        dst.isEuclideanCustom = cav.isEuclideanCustom() ? 1u : 0u;
        dst.centerX = cav.centerX();
        dst.centerY = cav.centerY();
        dst.circumradius = cav.circumradius();
        dst.rotationRadians = cav.rotationRadians();
        dst.angularVelocityRadPerSec = cav.angularVelocity();
        for (size_t e = 0; e < PolyEngineConstants::kMaxEdgesPerRotor; ++e) {
            dst.edgeModes[e] = static_cast<uint8_t>(edgeModes_[r][e]);
            dst.edgeStandingWaveEnergy[e] = edgeStandingWaves_[r][e];
            dst.customVertexAnglesRadians[e] = cav.localVertexAngle(e);
        }
    }
    outSnapshot.activeMarbleCount = collisionSolver_.exportVisualTelemetry(outSnapshot.marbles);
}

} // namespace polybox::engine
