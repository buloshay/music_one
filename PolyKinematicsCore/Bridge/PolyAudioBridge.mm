#import "../Public/PolyAudioBridge.h"
#include "../ChamberDSP/SeamlessLoopTapeRecorder.hpp"
#include "../ChamberDSP/Soundbox8x8FDNReverb.hpp"
#include "../ChamberDSP/SuikinkutsuBubbleEngine.hpp"
#include "../Kinematics/MultiTopologyRotorArena.hpp"
#include "../LuthieryDSP/ContinuumEigenModeSolver.hpp"
#include "../LuthieryDSP/HertzianMalletExciter.hpp"
#include "../LuthieryDSP/ModalPercussionPool.hpp"
#include "../Public/HarmonicScaleTable.hpp"
#include "../Public/IAcousticModule.hpp"
#include "../Public/PolyEngineConstants.hpp"
#include "../Public/SpscCommandQueue.hpp"
#include "../Public/TripleFrameSnapshotBus.hpp"
#include <algorithm>
#include <array>
#include <atomic>
#include <cmath>
#include <cstring>
#include <memory>
#include <vector>

namespace polybox::engine {

/// 【职责说明】：串联 32 采样亚帧多拓扑旋转竞技场、24×8 物理制琴模态池、水琴窟气泡共振器、8x8 FDN 正交共鸣箱与无锁跨线程总线的实时声学总核。
/// 【设计模式】：实时无锁声学管道聚合根（Real-Time Lock-Free Acoustic Pipeline Core）。
/// 【设计原则】：遵循单一职责原则（SRP）与零动态堆分配铁律，单实例静态内存严格低于 512 KB，在 44.1 / 48 / 96kHz 下维持亚毫秒级节奏精度。
struct PolyRealtimeContext final : public IAcousticModule {
    float sampleRate{PolyEngineConstants::kDefaultSampleRate};
    uint32_t maxFramesPerSlice{PolyEngineConstants::kMaxFramesPerSlice};
    uint32_t substepSampleCounter{0u};
    uint64_t totalRenderedSamples{0u};
    bool hasTriggeredAcousticStrike{false};

    SpscCommandQueue commandQueue{};
    TripleFrameSnapshotBus snapshotBus{};
    SpscStrikeEventRing strikeRing{};

    std::array<std::atomic<float>, static_cast<size_t>(PolyParameterID::Count)> parameterMirror{};
    std::array<float, static_cast<size_t>(PolyParameterID::Count)> audioThreadParams{};

    MultiTopologyRotorArena rotorArena{};
    ModalPercussionPool modalPool{};
    SuikinkutsuBubbleEngine suikinkutsuEngine{};
    Soundbox8x8FDNReverb fdnReverb{};
    OnePoleParameterSmoother masterGainSmoother{0.85f};

    /// 【业务意图】：构造实时总引擎并初始化 `#01 Kyoto Tourbillon (3:4:5)` 出厂几何、制琴模态、水琴窟/FDN 空间声学与首帧遥测快照。
    /// 【边界条件】：全程静态栈/成员内存就位，零运行期堆分配。
    /// 【副作用说明】：写入默认参数表并发布第 1 帧完整视觉快照。
    PolyRealtimeContext() noexcept {
        initializeDefaults();
    }

    /// 【业务意图】：将全部 24 项引擎参数、多腔几何轨道、模态复音池、水琴窟气泡池与 8x8 FDN 共鸣箱复位至出厂初始态。
    /// 【边界条件】：在主线程初始化或实时 ResetAllMechanisms 指令下均可零分配执行。
    /// 【副作用说明】：重置 arena、modalPool、suikinkutsuEngine、fdnReverb 并发布新快照。
    void initializeDefaults() noexcept {
        for (uint16_t addr = 0; addr < static_cast<uint16_t>(PolyParameterID::Count); ++addr) {
            const float defVal = PolyParameterCatalog::specFor(addr).defaultValue;
            parameterMirror[addr].store(defVal, std::memory_order_relaxed);
            audioThreadParams[addr] = defVal;
        }
        substepSampleCounter = 0u;
        hasTriggeredAcousticStrike = false;
        rotorArena.resetToFactoryOrbit();
        modalPool.reset();
        suikinkutsuEngine.reset();
        suikinkutsuEngine.setAutoDropsEnabled(false);
        fdnReverb.reset();
        masterGainSmoother.configure(sampleRate, 10.0f);
        masterGainSmoother.snapTo(audioThreadParams[static_cast<size_t>(PolyParameterID::MasterOutputGain)]);
        syncLuthieryEngineFromParams();
        syncChamberEngineFromParams();
        publishTelemetrySnapshot(0.0f, 0.0f, 0.0f);
    }

    void prepare(float newSampleRate, uint32_t maxFrames) noexcept override {
        sampleRate = HarmonicScaleTable::clampFinite(
            newSampleRate,
            PolyEngineConstants::kMinSampleRate,
            PolyEngineConstants::kMaxSampleRate
        );
        maxFramesPerSlice = std::clamp(maxFrames, 16u, PolyEngineConstants::kMaxFramesPerSlice);
        modalPool.prepare(sampleRate, maxFramesPerSlice);
        suikinkutsuEngine.prepare(sampleRate, maxFramesPerSlice);
        fdnReverb.prepare(sampleRate, maxFramesPerSlice);
        masterGainSmoother.configure(sampleRate, 10.0f);
        syncLuthieryEngineFromParams();
        syncChamberEngineFromParams();
    }

    void reset() noexcept override {
        commandQueue.clearFromConsumer();
        strikeRing.clearFromConsumer();
        totalRenderedSamples = 0u;
        initializeDefaults();
    }

    /// 【业务意图】：将音频线程参数表中的制琴力学参数同步至 ModalPercussionPool。
    /// 【边界条件】：所有枚举索引与浮点坐标自动钳位防越界。
    /// 【副作用说明】：触发 ContinuumEigenModeSolver 更新 8 阶模态频率比与节点增益。
    void syncLuthieryEngineFromParams() noexcept {
        const int rawBody = std::clamp(
            static_cast<int>(std::round(audioThreadParams[static_cast<size_t>(PolyParameterID::ResonatorBodyKind)])),
            0,
            2
        );
        modalPool.updateLuthieryParameters(
            static_cast<ResonatorBodyKind>(rawBody),
            audioThreadParams[static_cast<size_t>(PolyParameterID::YoungsModulusNormalized)],
            audioThreadParams[static_cast<size_t>(PolyParameterID::PlateAspectOrTension)],
            audioThreadParams[static_cast<size_t>(PolyParameterID::StrikePositionX)],
            audioThreadParams[static_cast<size_t>(PolyParameterID::StrikePositionY)],
            audioThreadParams[static_cast<size_t>(PolyParameterID::MalletHardness)],
            audioThreadParams[static_cast<size_t>(PolyParameterID::ModalDecaySeconds)]
        );
    }

    /// 【业务意图】：将水琴窟气泡混入度与 8x8 FDN 共鸣箱体积/干湿比同步至下游空间声学模块。
    /// 【边界条件】：参数经各自模块安全钳位，无堆分配。
    /// 【副作用说明】：更新陶瓮亥姆霍兹谐振频率与 8 条互质延迟线抽头目标。
    void syncChamberEngineFromParams() noexcept {
        const float bubbleMix = audioThreadParams[static_cast<size_t>(PolyParameterID::SuikinkutsuBubbleMix)];
        const float boxSize   = audioThreadParams[static_cast<size_t>(PolyParameterID::SoundboxFDNSize)];
        const float wetMix    = audioThreadParams[static_cast<size_t>(PolyParameterID::SoundboxFDNWetMix)];
        suikinkutsuEngine.setBubbleMixAndJarSize(bubbleMix, boxSize);
        fdnReverb.setChamberSizeAndWetMix(boxSize, wetMix);
    }

    /// 【业务意图】：在参数变更后同步竞技场拓扑、多边形边数、制琴力学或空间共鸣箱参数。
    /// 【边界条件】：仅在受影响参数变化时按需触发对应子引擎更新。
    /// 【副作用说明】：更新 rotorArena、modalPool、suikinkutsuEngine 或 fdnReverb。
    void applyParameterSideEffects(uint16_t address, float safeVal) noexcept {
        switch (static_cast<PolyParameterID>(address)) {
            case PolyParameterID::ArenaTopologyMode: {
                const int modeInt = std::clamp(static_cast<int>(std::round(safeVal)), 0, 2);
                rotorArena.setTopologyKind(static_cast<ArenaTopologyKind>(modeInt));
                break;
            }
            case PolyParameterID::Rotor0Sides:
            case PolyParameterID::Rotor1Sides:
            case PolyParameterID::Rotor2Sides:
            case PolyParameterID::Rotor3Sides:
            case PolyParameterID::Rotor4Sides: {
                const uint8_t rIdx = static_cast<uint8_t>(
                    address - static_cast<uint16_t>(PolyParameterID::Rotor0Sides)
                );
                const int rounded = std::clamp(static_cast<int>(std::round(safeVal)), 0, 12);
                rotorArena.setRotorPolygonSides(rIdx, static_cast<uint8_t>(rounded));
                break;
            }
            case PolyParameterID::ResonatorBodyKind:
            case PolyParameterID::YoungsModulusNormalized:
            case PolyParameterID::PlateAspectOrTension:
            case PolyParameterID::MalletHardness:
            case PolyParameterID::StrikePositionX:
            case PolyParameterID::StrikePositionY:
            case PolyParameterID::ModalDecaySeconds: {
                syncLuthieryEngineFromParams();
                break;
            }
            case PolyParameterID::SuikinkutsuBubbleMix:
            case PolyParameterID::SoundboxFDNSize:
            case PolyParameterID::SoundboxFDNWetMix: {
                syncChamberEngineFromParams();
                break;
            }
            case PolyParameterID::MasterOutputGain: {
                masterGainSmoother.setTarget(safeVal);
                break;
            }
            default:
                break;
        }
    }

    /// 【业务意图】：在实时音频帧起点排空全部积压 SPSC 指令并分派至竞技场、制琴池与空间声学舱。
    /// 【边界条件】：单帧最多排空 kCommandRingCapacity (1024) 条指令，有界时间完成。
    /// 【副作用说明】：消费 commandQueue。
    void drainPendingCommands() noexcept {
        EngineCommand cmd{};
        size_t count = 0u;
        while (count < PolyEngineConstants::kCommandRingCapacity && commandQueue.tryPop(cmd)) {
            ++count;
            switch (cmd.kind) {
                case EngineCommandKind::SetParameter: {
                    if (cmd.parameterAddress < audioThreadParams.size()) {
                        const float safeVal = PolyParameterCatalog::specFor(cmd.parameterAddress).clampSafe(cmd.scalarA);
                        audioThreadParams[cmd.parameterAddress] = safeVal;
                        parameterMirror[cmd.parameterAddress].store(safeVal, std::memory_order_release);
                        applyParameterSideEffects(cmd.parameterAddress, safeVal);
                    }
                    break;
                }
                case EngineCommandKind::SpawnMarble: {
                    const auto profile = static_cast<MarbleMassProfile>(cmd.profileOrMode % 6u);
                    const float spin = static_cast<float>(static_cast<int16_t>(cmd.euclideanPulsesMask)) * 0.1f;
                    rotorArena.collisionSolver().spawnMarble(
                        cmd.rotorIndex,
                        profile,
                        cmd.scalarA,
                        cmd.scalarB,
                        cmd.scalarC,
                        cmd.scalarD,
                        spin
                    );
                    break;
                }
                case EngineCommandKind::RemoveMarble: {
                    rotorArena.collisionSolver().removeMarbleInRotor(cmd.rotorIndex, cmd.secondaryIndex);
                    break;
                }
                case EngineCommandKind::ClearRotorMarbles: {
                    rotorArena.collisionSolver().clearRotorMarbles(cmd.rotorIndex);
                    break;
                }
                case EngineCommandKind::SetEdgeAcousticMode: {
                    const auto mode = static_cast<EdgeAcousticMode>(cmd.profileOrMode % 5u);
                    rotorArena.setOrCycleEdgeMode(cmd.rotorIndex, cmd.secondaryIndex, mode, false);
                    break;
                }
                case EngineCommandKind::CycleEdgeAcousticMode: {
                    rotorArena.setOrCycleEdgeMode(
                        cmd.rotorIndex,
                        cmd.secondaryIndex,
                        EdgeAcousticMode::ResonantBase,
                        true
                    );
                    break;
                }
                case EngineCommandKind::ApplyRotorAngularImpulse: {
                    rotorArena.applyAngularScrubImpulse(cmd.rotorIndex, cmd.scalarA);
                    break;
                }
                case EngineCommandKind::ConfigureEuclideanRotor: {
                    rotorArena.setRotorEuclideanGeometry(
                        cmd.rotorIndex,
                        cmd.secondaryIndex,
                        cmd.profileOrMode,
                        cmd.scalarA
                    );
                    break;
                }
                case EngineCommandKind::TriggerExternalMidiNote: {
                    const float midiNote = HarmonicScaleTable::clampFinite(static_cast<float>(cmd.secondaryIndex), 24.0f, 108.0f);
                    const float freq = (cmd.scalarB >= 20.0f)
                        ? HarmonicScaleTable::clampFinite(cmd.scalarB, 24.0f, 12500.0f)
                        : HarmonicScaleTable::midiToEqualTempHz(midiNote, 440.0f);
                    const float vel = HarmonicScaleTable::clampFinite(cmd.scalarA, 0.05f, 1.0f);
                    const float pan = (cmd.scalarB >= 20.0f)
                        ? HarmonicScaleTable::clampFinite(cmd.scalarC, -0.85f, 0.85f)
                        : (((static_cast<int>(cmd.secondaryIndex) % 12) - 5.5f) / 6.5f);
                    hasTriggeredAcousticStrike = true;
                    suikinkutsuEngine.setAutoDropsEnabled(true);
                    modalPool.triggerModalStrike(freq, vel, pan, MarbleMassProfile::BorosilicateGlass);
                    break;
                }
                case EngineCommandKind::ResetAllMechanisms: {
                    initializeDefaults();
                    break;
                }
                case EngineCommandKind::SetChamberWallDamping: {
                    fdnReverb.setWallHighFreqDampingOverride(cmd.scalarA);
                    break;
                }
                case EngineCommandKind::TriggerSuikinkutsuDroplet: {
                    const float radiusMm = HarmonicScaleTable::clampFinite(cmd.scalarA, 1.35f, 5.40f);
                    const float vel = HarmonicScaleTable::clampFinite(cmd.scalarB, 0.10f, 1.0f);
                    const float pan = HarmonicScaleTable::clampFinite(cmd.scalarC, -0.85f, 0.85f);
                    hasTriggeredAcousticStrike = true;
                    suikinkutsuEngine.setAutoDropsEnabled(true);
                    suikinkutsuEngine.triggerDropletBubble(radiusMm, vel, pan);
                    break;
                }
            }
        }
    }

    /// 【业务意图】：处理一个物理亚帧产出的全部刚体碰撞发声请求，量化音律、激发模态声部、按比例协同激发水琴窟气泡并压入无锁 MIDI 事件环。
    /// 【边界条件】：所有频率经 HarmonicScaleTable 量化在合法声学频带内。
    /// 【副作用说明】：激发 ModalPercussionPool、SuikinkutsuBubbleEngine 并向 strikeRing 推送 OutgoingStrikeEvent。
    void dispatchSubframeTriggers(
        const std::array<AcousticStrikeTrigger, MarbleCollisionSolver::kMaxTriggersPerSubstep>& triggers,
        size_t triggerCount,
        uint16_t sampleOffsetInSlice
    ) noexcept {
        if (triggerCount == 0u) {
            return;
        }
        const int rawTemp = std::clamp(
            static_cast<int>(std::round(audioThreadParams[static_cast<size_t>(PolyParameterID::TemperamentIndex)])),
            0,
            static_cast<int>(TemperamentKind::Count) - 1
        );
        const auto temperament = static_cast<TemperamentKind>(rawTemp);
        const float baseRootMidi = audioThreadParams[static_cast<size_t>(PolyParameterID::RootNoteMidi)];
        const float effectiveRootMidi = HarmonicScaleTable::clampFinite(
            baseRootMidi + static_cast<float>(rotorArena.collisionSolver().dynamicRootTransposeSemitones()),
            36.0f,
            84.0f
        );
        const float bubbleMix = audioThreadParams[static_cast<size_t>(PolyParameterID::SuikinkutsuBubbleMix)];

        for (size_t i = 0; i < triggerCount; ++i) {
            const auto& trig = triggers[i];
            const QuantizedPitchResult pitch = HarmonicScaleTable::quantizeScaleDegree(
                temperament,
                trig.scaleDegreeIndex,
                trig.octaveOffset,
                effectiveRootMidi,
                440.0f
            );

            modalPool.triggerModalStrike(
                pitch.frequencyHz,
                trig.normalizedVelocity,
                trig.stereoPan,
                trig.marbleProfile
            );

            if (trig.normalizedVelocity > 0.0f) {
                hasTriggeredAcousticStrike = true;
                suikinkutsuEngine.setAutoDropsEnabled(true);
            }

            if (bubbleMix > 0.03f && trig.normalizedVelocity > 0.16f) {
                // Minnaert 等效半径随弹珠质量与音高倍频耦合映射至 [1.45, 4.95] mm
                const float massScale = 0.85f + 0.12f * static_cast<float>(static_cast<uint8_t>(trig.marbleProfile));
                const float pitchRadiusMm = (3260.0f / std::clamp(pitch.frequencyHz * 2.0f, 660.0f, 2240.0f)) * massScale;
                suikinkutsuEngine.triggerDropletBubble(
                    pitchRadiusMm,
                    trig.normalizedVelocity * 0.72f,
                    trig.stereoPan
                );
            }

            OutgoingStrikeEvent evt{};
            evt.rotorIndex = trig.rotorIndex;
            evt.edgeIndex = trig.edgeIndex;
            evt.midiChannel = trig.rotorIndex;
            evt.midiNote = pitch.nearestMidiNote;
            evt.velocity127 = static_cast<uint8_t>(
                HarmonicScaleTable::clampFinite(std::round(trig.normalizedVelocity * 127.0f), 1.0f, 127.0f)
            );
            evt.marbleProfile = static_cast<uint8_t>(trig.marbleProfile);
            evt.sampleOffsetInSlice = sampleOffsetInSlice;
            evt.exactFrequencyHz = pitch.frequencyHz;
            evt.normalizedImpulse = trig.normalizedVelocity;
            evt.monotonicSampleTimestamp = totalRenderedSamples + sampleOffsetInSlice;
            (void)strikeRing.tryPush(evt);
        }
    }

    void renderFrames(float* inOutLeft, float* inOutRight, uint32_t numFrames) noexcept override {
        drainPendingCommands();
        if (numFrames == 0u) {
            return;
        }

        const float substepDt = static_cast<float>(PolyEngineConstants::kPhysicsSubstepFrame) / sampleRate;
        const float tempoBpm = audioThreadParams[static_cast<size_t>(PolyParameterID::MasterTempoBpm)];
        const float rateMult = audioThreadParams[static_cast<size_t>(PolyParameterID::MotionRateMultiplier)];
        const float tiltX = audioThreadParams[static_cast<size_t>(PolyParameterID::GravityTiltX)];
        const float tiltY = audioThreadParams[static_cast<size_t>(PolyParameterID::GravityTiltY)];
        const float wellBlend = audioThreadParams[static_cast<size_t>(PolyParameterID::MagneticWellBlend)];
        const bool steadyEnvelope = (wellBlend > 0.05f) || (std::abs(tiltX) + std::abs(tiltY) > 0.05f);

        std::array<AcousticStrikeTrigger, MarbleCollisionSolver::kMaxTriggersPerSubstep> triggers{};

        // 1. 按 32 采样切片交替推进多腔刚体物理子步与 24×8 模态合成，实现亚毫秒级采样精确打击定时
        uint32_t offset = 0u;
        while (offset < numFrames) {
            const uint32_t remainingToSubstep = PolyEngineConstants::kPhysicsSubstepFrame - substepSampleCounter;
            const uint32_t chunk = std::min(numFrames - offset, remainingToSubstep);

            modalPool.renderFrames(inOutLeft + offset, inOutRight + offset, chunk);

            substepSampleCounter += chunk;
            offset += chunk;

            if (substepSampleCounter >= PolyEngineConstants::kPhysicsSubstepFrame) {
                substepSampleCounter = 0u;
                const size_t trigCount = rotorArena.stepSubframe(
                    substepDt,
                    tempoBpm,
                    rateMult,
                    tiltX,
                    tiltY,
                    wellBlend,
                    steadyEnvelope,
                    triggers
                );
                dispatchSubframeTriggers(triggers, trigCount, static_cast<uint16_t>(std::min<uint32_t>(offset, 65535u)));
            }
        }

        // 2. 叠加水琴窟 Minnaert 气泡向上啁啾与陶瓮亥姆霍兹腔体共振，再馈入 8x8 正交 Hadamard FDN 共鸣箱
        suikinkutsuEngine.renderFrames(inOutLeft, inOutRight, numFrames);
        fdnReverb.renderFrames(inOutLeft, inOutRight, numFrames);

        // 3. 平滑应用母带输出增益与双曲正切防爆音软削波，并统计双声道 RMS 与峰值电平
        float sumSqL = 0.0f;
        float sumSqR = 0.0f;
        float peak = 0.0f;

        for (uint32_t i = 0; i < numFrames; ++i) {
            const float g = masterGainSmoother.nextSample();
            const float clippedL = HarmonicScaleTable::softClipMaster(inOutLeft[i] * g);
            const float clippedR = HarmonicScaleTable::softClipMaster(inOutRight[i] * g);
            inOutLeft[i] = clippedL;
            inOutRight[i] = clippedR;

            sumSqL += clippedL * clippedL;
            sumSqR += clippedR * clippedR;
            peak = std::max(peak, std::max(std::abs(clippedL), std::abs(clippedR)));
        }

        totalRenderedSamples += numFrames;
        const float invN = 1.0f / static_cast<float>(numFrames);
        publishTelemetrySnapshot(std::sqrt(sumSqL * invN), std::sqrt(sumSqR * invN), peak);
    }

    void publishTelemetrySnapshot(float rmsL, float rmsR, float peak) noexcept {
        ArenaTelemetrySnapshot& slot = snapshotBus.acquireWriteSlot();
        slot.renderedSampleCount = totalRenderedSamples;
        slot.activeVoiceCount = modalPool.activeVoiceCount();
        slot.masterRmsLeft = rmsL;
        slot.masterRmsRight = rmsR;
        slot.masterPeakLevel = peak;
        slot.suikinkutsuBubbleEnergy = suikinkutsuEngine.latestBubbleEnergy();
        slot.effectiveGravityX = audioThreadParams[static_cast<size_t>(PolyParameterID::GravityTiltX)];
        slot.effectiveGravityY = audioThreadParams[static_cast<size_t>(PolyParameterID::GravityTiltY)];
        slot.magneticWellBlend = audioThreadParams[static_cast<size_t>(PolyParameterID::MagneticWellBlend)];

        const float effectiveRoot = HarmonicScaleTable::clampFinite(
            audioThreadParams[static_cast<size_t>(PolyParameterID::RootNoteMidi)]
            + static_cast<float>(rotorArena.collisionSolver().dynamicRootTransposeSemitones()),
            36.0f,
            84.0f
        );
        slot.currentRootFrequencyHz = HarmonicScaleTable::midiToEqualTempHz(effectiveRoot, 440.0f);
        rotorArena.exportArenaSnapshot(slot);
        slot.activeModalEnergies = modalPool.latestModalEnergies();
        snapshotBus.publishWriteSlot();
    }
};

static_assert(
    sizeof(PolyRealtimeContext) < 524288u,
    "PolyRealtimeContext single-instance static memory footprint must stay strictly below 512 KB."
);

} // namespace polybox::engine

extern "C" {

void PolyEngineRenderRealtimeByAddress(
    uintptr_t rawContextAddress,
    float* _Nonnull outLeft,
    float* _Nonnull outRight,
    uint32_t numFrames
) {
    if (rawContextAddress == 0u || outLeft == nullptr || outRight == nullptr || numFrames == 0u) {
        return;
    }
    auto* ctx = reinterpret_cast<polybox::engine::PolyRealtimeContext*>(rawContextAddress);
    ctx->renderFrames(outLeft, outRight, numFrames);
}

bool PolyEnginePushParameterRealtimeByAddress(
    uintptr_t rawContextAddress,
    uint16_t parameterAddress,
    float rawValue
) {
    if (rawContextAddress == 0u) {
        return false;
    }
    auto* ctx = reinterpret_cast<polybox::engine::PolyRealtimeContext*>(rawContextAddress);
    const auto cmd = polybox::engine::EngineCommand::makeSetParameter(parameterAddress, rawValue);
    const bool pushed = ctx->commandQueue.tryPush(cmd);
    if (pushed && parameterAddress < ctx->parameterMirror.size()) {
        ctx->parameterMirror[parameterAddress].store(cmd.scalarA, std::memory_order_release);
    }
    return pushed;
}

void PolyEngineTriggerExternalMidiNoteOnRenderThreadByAddress(
    uintptr_t rawContextAddress,
    uint8_t midiNote,
    float normalizedVelocity
) {
    if (rawContextAddress == 0u) {
        return;
    }
    auto* ctx = reinterpret_cast<polybox::engine::PolyRealtimeContext*>(rawContextAddress);
    const float clampedNote = polybox::engine::HarmonicScaleTable::clampFinite(static_cast<float>(midiNote), 24.0f, 108.0f);
    const float freq = polybox::engine::HarmonicScaleTable::midiToEqualTempHz(clampedNote, 440.0f);
    const float vel = polybox::engine::HarmonicScaleTable::clampFinite(normalizedVelocity, 0.05f, 1.0f);
    const float pan = (((static_cast<int>(midiNote) % 12) - 5.5f) / 6.5f);
    ctx->hasTriggeredAcousticStrike = true;
    ctx->suikinkutsuEngine.setAutoDropsEnabled(true);
    ctx->modalPool.triggerModalStrike(freq, vel, pan, polybox::engine::MarbleMassProfile::BorosilicateGlass);
}

uint32_t PolyQueryRealtimeContextStaticBytesC(void) {
    return static_cast<uint32_t>(sizeof(polybox::engine::PolyRealtimeContext));
}

PolyQuantizedPitchC PolyQuantizeScaleDegreeC(
    uint8_t temperamentIndex,
    int32_t degreeIndex,
    int32_t octaveShift,
    float rootNoteMidi,
    float referenceA4Hz
) {
    const uint8_t safeIdx = static_cast<uint8_t>(
        temperamentIndex % static_cast<uint8_t>(polybox::engine::TemperamentKind::Count)
    );
    const auto kind = static_cast<polybox::engine::TemperamentKind>(safeIdx);
    const auto res = polybox::engine::HarmonicScaleTable::quantizeScaleDegree(
        kind,
        degreeIndex,
        octaveShift,
        rootNoteMidi,
        referenceA4Hz
    );
    PolyQuantizedPitchC out{};
    out.frequencyHz = res.frequencyHz;
    out.nearestMidiNote = res.nearestMidiNote;
    out.centsOffsetFrom12Tet = res.centsOffsetFrom12Tet;
    return out;
}

float PolyComputePairRoughnessC(
    float freq1Hz,
    float amp1,
    float freq2Hz,
    float amp2
) {
    return polybox::engine::HarmonicScaleTable::computePairRoughness(freq1Hz, amp1, freq2Hz, amp2);
}

PolyHertzianPulseTelemetryC PolyAnalyzeHertzianPulseC(
    float sampleRate,
    float normalizedVelocity,
    float malletHardnessNormalized,
    uint8_t marbleProfileRaw
) {
    const auto profile = static_cast<polybox::engine::MarbleMassProfile>(marbleProfileRaw % 6u);
    const auto res = polybox::engine::HertzianMalletExciter::analyzePulseCharacteristics(
        sampleRate,
        normalizedVelocity,
        malletHardnessNormalized,
        profile
    );
    PolyHertzianPulseTelemetryC out{};
    out.contactDurationSamples = res.contactDurationSamples;
    out.contactDurationMicroseconds = res.contactDurationMicroseconds;
    out.peakContactForceNewtons = res.peakContactForceNewtons;
    out.peakIndentationMeters = res.peakIndentationMeters;
    out.spectralCentroidHz = res.spectralCentroidHz;
    return out;
}

PolyContinuumModalSolutionC PolySolveContinuumEigenModesC(
    uint8_t bodyKindRaw,
    float youngsModulusNormalized,
    float aspectOrTensionRatio,
    float strikePosX,
    float strikePosY,
    float pickupPosX,
    float pickupPosY
) {
    const auto kind = static_cast<polybox::engine::ResonatorBodyKind>(bodyKindRaw % 3u);
    const auto sol = polybox::engine::ContinuumEigenModeSolver::solveEightModes(
        kind,
        youngsModulusNormalized,
        aspectOrTensionRatio,
        strikePosX,
        strikePosY,
        pickupPosX,
        pickupPosY
    );
    PolyContinuumModalSolutionC out{};
    for (size_t i = 0; i < 8u; ++i) {
        out.frequencyRatios[i] = sol.frequencyRatios[i];
        out.spatialGains[i] = sol.spatialGains[i];
        out.decayMultipliers[i] = sol.decayMultipliers[i];
    }
    return out;
}

PolyPairwiseCollisionResultC PolySimulatePairwiseCollisionC(
    uint8_t profileARaw,
    float posAX,
    float posAY,
    float velAX,
    float velAY,
    uint8_t profileBRaw,
    float posBX,
    float posBY,
    float velBX,
    float velBY,
    float restitution
) {
    using namespace polybox::engine;
    const auto profA = static_cast<MarbleMassProfile>(profileARaw % 6u);
    const auto profB = static_cast<MarbleMassProfile>(profileBRaw % 6u);

    KineticMarbleEntity a{};
    a.isActive = true;
    a.profile = profA;
    a.mass = MarbleCollisionSolver::massForProfile(profA);
    a.radius = MarbleCollisionSolver::radiusForProfile(profA);
    a.posX = posAX;
    a.posY = posAY;
    a.velX = velAX;
    a.velY = velAY;

    KineticMarbleEntity b{};
    b.isActive = true;
    b.profile = profB;
    b.mass = MarbleCollisionSolver::massForProfile(profB);
    b.radius = MarbleCollisionSolver::radiusForProfile(profB);
    b.posX = posBX;
    b.posY = posBY;
    b.velX = velBX;
    b.velY = velBY;

    PolyPairwiseCollisionResultC out{};
    out.totalMomentumBeforeX = a.mass * a.velX + b.mass * b.velX;
    out.totalMomentumBeforeY = a.mass * a.velY + b.mass * b.velY;

    MarbleCollisionSolver::resolvePairwiseElasticCollision(a, b, restitution);

    out.outVelAX = a.velX;
    out.outVelAY = a.velY;
    out.outVelBX = b.velX;
    out.outVelBY = b.velY;
    out.totalMomentumAfterX = a.mass * a.velX + b.mass * b.velX;
    out.totalMomentumAfterY = a.mass * a.velY + b.mass * b.velY;
    return out;
}

void PolySimulateFreeFlightMagnusC(
    float initialVelX,
    float initialVelY,
    float spinRadPerSec,
    float dtSec,
    uint32_t steps,
    float* _Nonnull outFinalPosX,
    float* _Nonnull outFinalPosY
) {
    if (outFinalPosX == nullptr || outFinalPosY == nullptr) {
        return;
    }
    const float safeDt = polybox::engine::HarmonicScaleTable::clampFinite(dtSec, 1.0e-4f, 0.02f);
    const uint32_t safeSteps = std::clamp(steps, 1u, 4096u);
    constexpr float kMagnusCoeff = 0.095f;

    float px = 0.0f;
    float py = 0.0f;
    float vx = initialVelX;
    float vy = initialVelY;
    float spin = spinRadPerSec;

    for (uint32_t s = 0u; s < safeSteps; ++s) {
        const float ax = -kMagnusCoeff * spin * vy;
        const float ay =  kMagnusCoeff * spin * vx;
        vx += ax * safeDt;
        vy += ay * safeDt;
        spin *= (1.0f - 0.12f * safeDt);
        px += vx * safeDt;
        py += vy * safeDt;
    }
    *outFinalPosX = px;
    *outFinalPosY = py;
}

PolyBubbleChirpReportC PolyVerifySuikinkutsuBubbleChirpC(
    float sampleRate,
    float bubbleRadiusMm
) {
    const auto rep = polybox::engine::SuikinkutsuBubbleEngine::verifySingleBubbleUpwardChirp(
        sampleRate,
        bubbleRadiusMm
    );
    PolyBubbleChirpReportC out{};
    out.initialMinnaertFreqHz = rep.initialMinnaertFreqHz;
    out.earlyWindowCentroidHz = rep.earlyWindowCentroidHz;
    out.midWindowCentroidHz = rep.midWindowCentroidHz;
    out.lateWindowCentroidHz = rep.lateWindowCentroidHz;
    out.peakAmplitude = rep.peakAmplitude;
    out.isStrictlyMonotonicUpward = rep.isStrictlyMonotonicUpward ? 1u : 0u;
    return out;
}

void PolyVerifyBubbleIntoFdnStabilityC(
    float sampleRate,
    float bubbleRadiusMm,
    float chamberSize,
    float wetMix,
    uint32_t numFrames,
    float* _Nonnull outPeakAmplitude,
    bool* _Nonnull outAllFinite
) {
    if (outPeakAmplitude == nullptr || outAllFinite == nullptr) {
        return;
    }
    using namespace polybox::engine;
    const float safeFs = HarmonicScaleTable::clampFinite(sampleRate, 22050.0f, 96000.0f);
    const uint32_t safeFrames = std::clamp(numFrames, 256u, 192000u);

    auto bubble = std::make_unique<SuikinkutsuBubbleEngine>();
    auto reverb = std::make_unique<Soundbox8x8FDNReverb>();
    bubble->prepare(safeFs, 512u);
    reverb->prepare(safeFs, 512u);
    bubble->setBubbleMixAndJarSize(1.0f, chamberSize);
    reverb->setChamberSizeAndWetMix(chamberSize, wetMix);

    // 连续注入多颗大振幅水滴气泡激振并验证 8x8 正交 FDN 反馈环在满腔体增益下无发散、无 NaN/Inf
    bubble->triggerDropletBubble(bubbleRadiusMm, 1.0f, -0.35f);
    bubble->triggerDropletBubble(bubbleRadiusMm * 0.78f, 0.95f, 0.42f);

    std::array<float, 256> leftBuf{};
    std::array<float, 256> rightBuf{};
    float peak = 0.0f;
    bool allFinite = true;

    uint32_t rendered = 0u;
    while (rendered < safeFrames) {
        const uint32_t chunk = std::min(256u, safeFrames - rendered);
        leftBuf.fill(0.0f);
        rightBuf.fill(0.0f);

        bubble->renderFrames(leftBuf.data(), rightBuf.data(), chunk);
        reverb->renderFrames(leftBuf.data(), rightBuf.data(), chunk);

        for (uint32_t i = 0; i < chunk; ++i) {
            if (!std::isfinite(leftBuf[i]) || !std::isfinite(rightBuf[i])) {
                allFinite = false;
            }
            const float cL = HarmonicScaleTable::softClipMaster(leftBuf[i]);
            const float cR = HarmonicScaleTable::softClipMaster(rightBuf[i]);
            if (!std::isfinite(cL) || !std::isfinite(cR)) {
                allFinite = false;
            }
            peak = std::max(peak, std::max(std::abs(cL), std::abs(cR)));
        }
        rendered += chunk;
    }

    *outPeakAmplitude = peak;
    *outAllFinite = allFinite;
}

void PolyCaptureFdnDecayHistogramC(
    float sampleRate,
    float chamberSize,
    float durationSeconds,
    float* _Nonnull outEnergyBins,
    uint32_t numBins
) {
    polybox::engine::Soundbox8x8FDNReverb::captureEnergyDecayHistogram(
        sampleRate,
        chamberSize,
        durationSeconds,
        outEnergyBins,
        numBins
    );
}

void PolyCaptureFdnDampedDecayHistogramC(
    float sampleRate,
    float chamberSize,
    float wallDampingCoeff,
    float durationSeconds,
    float* _Nonnull outEnergyBins,
    uint32_t numBins
) {
    polybox::engine::Soundbox8x8FDNReverb::captureDampedEnergyDecayHistogram(
        sampleRate,
        chamberSize,
        wallDampingCoeff,
        durationSeconds,
        outEnergyBins,
        numBins
    );
}

float PolyMeasureDirectFdnAudibleRt60C(
    float sampleRate,
    float chamberSize,
    float wallDampingCoeff
) {
    return polybox::engine::Soundbox8x8FDNReverb::measureDirectAudibleImpulseTailRt60(
        sampleRate,
        chamberSize,
        wallDampingCoeff
    );
}

PolyMidiFileParseSummaryC PolyVerifyStandardMidiDataC(
    const uint8_t* _Nullable midiBytes,
    uint32_t byteLength
) {
    const auto summary = polybox::engine::SeamlessLoopTapeRecorder::parseAndVerifyStandardMidiBytes(
        midiBytes,
        static_cast<size_t>(byteLength)
    );
    PolyMidiFileParseSummaryC out{};
    out.isValidHeader = summary.isValidHeader ? 1u : 0u;
    out.midiFormat = summary.midiFormat;
    out.trackCount = summary.trackCount;
    out.ticksPerQuarterNote = summary.ticksPerQuarterNote;
    out.detectedTempoBpm = summary.detectedTempoBpm;
    out.totalNoteOnEvents = summary.totalNoteOnEvents;
    out.totalNoteOffEvents = summary.totalNoteOffEvents;
    return out;
}

} // extern "C"

@implementation PolyAudioBridge {
    std::unique_ptr<polybox::engine::PolyRealtimeContext> _context;
}

- (instancetype)init {
    self = [super init];
    if (self != nil) {
        _context = std::make_unique<polybox::engine::PolyRealtimeContext>();
    }
    return self;
}

- (uintptr_t)rawContextAddress {
    return reinterpret_cast<uintptr_t>(_context.get());
}

- (NSUInteger)commandQueueUsableCapacity {
    return static_cast<NSUInteger>(polybox::engine::SpscCommandQueue::usableCapacity());
}

- (uint32_t)realtimeContextStaticBytes {
    return static_cast<uint32_t>(sizeof(polybox::engine::PolyRealtimeContext));
}

- (void)prepareWithSampleRate:(double)sampleRate maxFramesPerSlice:(uint32_t)maxFrames {
    if (_context != nullptr) {
        _context->prepare(static_cast<float>(sampleRate), maxFrames);
    }
}

- (void)resetRealtimeState {
    if (_context != nullptr) {
        _context->reset();
    }
}

- (BOOL)enqueueParameterAddress:(uint16_t)paramAddress value:(float)value {
    if (_context == nullptr) {
        return NO;
    }
    const auto cmd = polybox::engine::EngineCommand::makeSetParameter(paramAddress, value);
    const bool ok = _context->commandQueue.tryPush(cmd);
    if (ok && paramAddress < _context->parameterMirror.size()) {
        _context->parameterMirror[paramAddress].store(cmd.scalarA, std::memory_order_release);
    }
    return ok ? YES : NO;
}

- (float)currentParameterValueForAddress:(uint16_t)paramAddress {
    if (_context == nullptr || paramAddress >= _context->parameterMirror.size()) {
        return 0.0f;
    }
    return _context->parameterMirror[paramAddress].load(std::memory_order_acquire);
}

- (BOOL)enqueueSpawnMarbleInRotor:(uint8_t)rotorIndex
                      massProfile:(uint8_t)massProfile
                             posX:(float)posX
                             posY:(float)posY
                             velX:(float)velX
                             velY:(float)velY {
    return [self enqueueSpawnSpinningMarbleInRotor:rotorIndex
                                       massProfile:massProfile
                                              posX:posX
                                              posY:posY
                                              velX:velX
                                              velY:velY
                                     spinRadPerSec:0.0f];
}

- (BOOL)enqueueSpawnSpinningMarbleInRotor:(uint8_t)rotorIndex
                              massProfile:(uint8_t)massProfile
                                     posX:(float)posX
                                     posY:(float)posY
                                     velX:(float)velX
                                     velY:(float)velY
                            spinRadPerSec:(float)spinRadPerSec {
    if (_context == nullptr) {
        return NO;
    }
    const auto profile = static_cast<polybox::engine::MarbleMassProfile>(massProfile % 6u);
    auto cmd = polybox::engine::EngineCommand::makeSpawnMarble(rotorIndex, profile, posX, posY, velX, velY);
    const float clampedSpin = polybox::engine::HarmonicScaleTable::clampFinite(spinRadPerSec, -36.0f, 36.0f);
    cmd.euclideanPulsesMask = static_cast<uint16_t>(static_cast<int16_t>(std::round(clampedSpin * 10.0f)));
    return _context->commandQueue.tryPush(cmd) ? YES : NO;
}

- (BOOL)enqueueRemoveMarbleInRotor:(uint8_t)rotorIndex slotWithinRotor:(uint8_t)slotWithinRotor {
    if (_context == nullptr) {
        return NO;
    }
    polybox::engine::EngineCommand cmd{};
    cmd.kind = polybox::engine::EngineCommandKind::RemoveMarble;
    cmd.rotorIndex = static_cast<uint8_t>(rotorIndex % 5u);
    cmd.secondaryIndex = slotWithinRotor;
    return _context->commandQueue.tryPush(cmd) ? YES : NO;
}

- (BOOL)enqueueClearMarblesInRotor:(uint8_t)rotorIndex {
    if (_context == nullptr) {
        return NO;
    }
    polybox::engine::EngineCommand cmd{};
    cmd.kind = polybox::engine::EngineCommandKind::ClearRotorMarbles;
    cmd.rotorIndex = rotorIndex;
    return _context->commandQueue.tryPush(cmd) ? YES : NO;
}

- (BOOL)enqueueEuclideanRotor:(uint8_t)rotorIndex
                       pulses:(uint8_t)pulses
                        steps:(uint8_t)steps
              starIndentation:(float)starIndentation {
    if (_context == nullptr) {
        return NO;
    }
    polybox::engine::EngineCommand cmd{};
    cmd.kind = polybox::engine::EngineCommandKind::ConfigureEuclideanRotor;
    cmd.rotorIndex = static_cast<uint8_t>(rotorIndex % 5u);
    cmd.secondaryIndex = pulses;
    cmd.profileOrMode = steps;
    cmd.scalarA = starIndentation;
    return _context->commandQueue.tryPush(cmd) ? YES : NO;
}

- (BOOL)enqueueEdgeModeForRotor:(uint8_t)rotorIndex
                      edgeIndex:(uint8_t)edgeIndex
                           mode:(uint8_t)mode
                      cycleNext:(BOOL)cycleNext {
    if (_context == nullptr) {
        return NO;
    }
    const auto edgeMode = static_cast<polybox::engine::EdgeAcousticMode>(mode % 5u);
    const auto cmd = polybox::engine::EngineCommand::makeSetEdgeMode(
        rotorIndex,
        edgeIndex,
        edgeMode,
        cycleNext == YES
    );
    return _context->commandQueue.tryPush(cmd) ? YES : NO;
}

- (BOOL)enqueueRotorAngularImpulse:(uint8_t)rotorIndex
               deltaOmegaRadPerSec:(float)deltaOmega {
    if (_context == nullptr) {
        return NO;
    }
    const auto cmd = polybox::engine::EngineCommand::makeAngularImpulse(rotorIndex, deltaOmega);
    return _context->commandQueue.tryPush(cmd) ? YES : NO;
}

- (BOOL)enqueueExternalMidiNote:(uint8_t)midiNote normalizedVelocity:(float)velocity {
    if (_context == nullptr) {
        return NO;
    }
    polybox::engine::EngineCommand cmd{};
    cmd.kind = polybox::engine::EngineCommandKind::TriggerExternalMidiNote;
    cmd.secondaryIndex = midiNote;
    cmd.scalarA = velocity;
    cmd.scalarB = 0.0f;
    return _context->commandQueue.tryPush(cmd) ? YES : NO;
}

- (BOOL)enqueueExternalFrequencyHz:(float)frequencyHz
                normalizedVelocity:(float)velocity
                         stereoPan:(float)stereoPan {
    if (_context == nullptr) {
        return NO;
    }
    polybox::engine::EngineCommand cmd{};
    cmd.kind = polybox::engine::EngineCommandKind::TriggerExternalMidiNote;
    cmd.secondaryIndex = 60u;
    cmd.scalarA = velocity;
    cmd.scalarB = polybox::engine::HarmonicScaleTable::clampFinite(frequencyHz, 24.0f, 12500.0f);
    cmd.scalarC = polybox::engine::HarmonicScaleTable::clampFinite(stereoPan, -0.85f, 0.85f);
    return _context->commandQueue.tryPush(cmd) ? YES : NO;
}

- (BOOL)enqueueChamberWallDamping:(float)wallDampingCoeff {
    if (_context == nullptr) {
        return NO;
    }
    polybox::engine::EngineCommand cmd{};
    cmd.kind = polybox::engine::EngineCommandKind::SetChamberWallDamping;
    cmd.scalarA = wallDampingCoeff;
    return _context->commandQueue.tryPush(cmd) ? YES : NO;
}

- (BOOL)enqueueSuikinkutsuDropletWithRadiusMm:(float)bubbleRadiusMm
                           normalizedVelocity:(float)velocity
                                    stereoPan:(float)stereoPan {
    if (_context == nullptr) {
        return NO;
    }
    polybox::engine::EngineCommand cmd{};
    cmd.kind = polybox::engine::EngineCommandKind::TriggerSuikinkutsuDroplet;
    cmd.scalarA = bubbleRadiusMm;
    cmd.scalarB = velocity;
    cmd.scalarC = stereoPan;
    return _context->commandQueue.tryPush(cmd) ? YES : NO;
}

- (NSUInteger)pendingCommandCount {
    if (_context == nullptr) {
        return 0u;
    }
    return static_cast<NSUInteger>(_context->commandQueue.approximateCount());
}

- (void)renderOfflineFrames:(uint32_t)numFrames
                    outLeft:(float* _Nonnull)outLeft
                   outRight:(float* _Nonnull)outRight {
    if (_context != nullptr) {
        _context->renderFrames(outLeft, outRight, numFrames);
    }
}

- (BOOL)exportOfflineSeamlessLoopWithBars:(uint32_t)barCount
                               sampleRate:(double)sampleRate
                           bitDepthFormat:(uint8_t)bitDepthRaw
                               outWavData:(NSData* _Nullable * _Nonnull)outWavData
                              outMidiData:(NSData* _Nullable * _Nonnull)outMidiData
                           outTotalFrames:(uint32_t* _Nonnull)outTotalFrames
                       outMaxBoundaryJump:(float* _Nonnull)outMaxBoundaryJump {
    if (_context == nullptr || outWavData == nullptr || outMidiData == nullptr ||
        outTotalFrames == nullptr || outMaxBoundaryJump == nullptr) {
        return NO;
    }

    using namespace polybox::engine;
    const uint32_t safeBars = std::clamp(barCount, 1u, 32u);
    const float safeFs = HarmonicScaleTable::clampFinite(
        static_cast<float>(sampleRate),
        PolyEngineConstants::kMinSampleRate,
        PolyEngineConstants::kMaxSampleRate
    );

    // 1. 克隆当前实时引擎的 24 项原子参数镜像到独立离线渲染副本，彻底隔离实时音频线程
    auto offlineCtx = std::make_unique<PolyRealtimeContext>();
    offlineCtx->prepare(safeFs, 512u);
    for (uint16_t addr = 0; addr < static_cast<uint16_t>(PolyParameterID::Count); ++addr) {
        const float mirrorVal = _context->parameterMirror[addr].load(std::memory_order_acquire);
        offlineCtx->audioThreadParams[addr] = mirrorVal;
        offlineCtx->parameterMirror[addr].store(mirrorVal, std::memory_order_relaxed);
        offlineCtx->applyParameterSideEffects(addr, mirrorVal);
    }
    offlineCtx->masterGainSmoother.snapTo(
        offlineCtx->audioThreadParams[static_cast<size_t>(PolyParameterID::MasterOutputGain)]
    );

    const float tempoBpm = offlineCtx->audioThreadParams[static_cast<size_t>(PolyParameterID::MasterTempoBpm)];
    const uint32_t exactLoopFrames = SeamlessLoopTapeRecorder::computeExactBarLoopFrames(
        safeBars,
        tempoBpm,
        safeFs
    );
    const uint32_t preRollFrames = SeamlessLoopTapeRecorder::computeExactBarLoopFrames(
        1u,
        tempoBpm,
        safeFs
    );
    const uint32_t crossfadeFrames = std::clamp(
        static_cast<uint32_t>(std::round(safeFs * 0.024f)),
        128u,
        std::max(128u, exactLoopFrames / 8u)
    );

    // 2. 执行 1 小节周期预热以使模态余振、水琴窟陶瓮与 8x8 FDN 延迟线进入周期稳态
    std::array<float, 256> scratchL{};
    std::array<float, 256> scratchR{};
    uint32_t warmed = 0u;
    while (warmed < preRollFrames) {
        const uint32_t chunk = std::min(256u, preRollFrames - warmed);
        offlineCtx->renderFrames(scratchL.data(), scratchR.data(), chunk);
        OutgoingStrikeEvent discardEvt{};
        while (offlineCtx->strikeRing.tryPop(discardEvt)) {}
        warmed += chunk;
    }

    // 3. 正式采样 exactLoopFrames + crossfadeFrames，同时采集循环窗口内的刚体撞壁 MIDI 事件
    const uint64_t loopOriginSample = offlineCtx->totalRenderedSamples;
    const uint32_t captureFrames = exactLoopFrames + crossfadeFrames;
    std::vector<float> leftChannel(captureFrames, 0.0f);
    std::vector<float> rightChannel(captureFrames, 0.0f);
    std::vector<OutgoingStrikeEvent> capturedMidiStrikes;
    capturedMidiStrikes.reserve(256u);

    uint32_t captured = 0u;
    while (captured < captureFrames) {
        const uint32_t chunk = std::min(256u, captureFrames - captured);
        offlineCtx->renderFrames(leftChannel.data() + captured, rightChannel.data() + captured, chunk);

        OutgoingStrikeEvent evt{};
        while (offlineCtx->strikeRing.tryPop(evt)) {
            if (evt.monotonicSampleTimestamp >= loopOriginSample) {
                const uint64_t relSample = evt.monotonicSampleTimestamp - loopOriginSample;
                if (relSample < static_cast<uint64_t>(exactLoopFrames)) {
                    evt.monotonicSampleTimestamp = relSample;
                    capturedMidiStrikes.push_back(evt);
                }
            }
        }
        captured += chunk;
    }

    // 4. 周期折叠余弦微交叉淡化与首末过零跳变对齐
    SeamlessLoopTapeRecorder::foldPeriodicCrossfadeInPlace(
        leftChannel,
        rightChannel,
        exactLoopFrames,
        crossfadeFrames
    );

    if (exactLoopFrames == 0u || leftChannel.size() != exactLoopFrames || rightChannel.size() != exactLoopFrames) {
        return NO;
    }

    const float jumpL = std::abs(leftChannel.front() - leftChannel.back());
    const float jumpR = std::abs(rightChannel.front() - rightChannel.back());
    *outMaxBoundaryJump = std::max(jumpL, jumpR);
    *outTotalFrames = exactLoopFrames;

    // 5. 编码标准 RIFF WAVE 与 Format-1 多轨 .mid 二进制数据
    WavBitDepthFormat fmt = WavBitDepthFormat::Pcm24BitInt;
    if (bitDepthRaw == 0u) {
        fmt = WavBitDepthFormat::Pcm16BitInt;
    } else if (bitDepthRaw == 2u) {
        fmt = WavBitDepthFormat::Ieee32BitFloat;
    }

    const std::vector<uint8_t> wavBytes = SeamlessLoopTapeRecorder::encodeRiffWaveBytes(
        leftChannel.data(),
        rightChannel.data(),
        exactLoopFrames,
        static_cast<uint32_t>(std::round(safeFs)),
        fmt
    );
    const std::vector<uint8_t> midiBytes = SeamlessLoopTapeRecorder::encodeFormat1MultiTrackMidiBytes(
        capturedMidiStrikes.empty() ? nullptr : capturedMidiStrikes.data(),
        capturedMidiStrikes.size(),
        safeBars,
        tempoBpm,
        safeFs
    );

    *outWavData = [NSData dataWithBytes:wavBytes.data() length:wavBytes.size()];
    *outMidiData = [NSData dataWithBytes:midiBytes.data() length:midiBytes.size()];
    return YES;
}

- (void)pullLatestTelemetryFrame:(PolyArenaTelemetryFrameC* _Nonnull)outFrame {
    if (_context == nullptr || outFrame == nullptr) {
        return;
    }
    const auto& snap = _context->snapshotBus.pullLatestReadSlot();
    static_assert(sizeof(PolyArenaTelemetryFrameC) == sizeof(polybox::engine::ArenaTelemetrySnapshot),
                  "C ABI telemetry struct must exactly match C++ ArenaTelemetrySnapshot layout.");
    std::memcpy(outFrame, &snap, sizeof(PolyArenaTelemetryFrameC));
}

- (BOOL)popOutgoingStrikeEvent:(PolyOutgoingStrikeEventC* _Nonnull)outEvent {
    if (_context == nullptr || outEvent == nullptr) {
        return NO;
    }
    polybox::engine::OutgoingStrikeEvent evt{};
    if (!_context->strikeRing.tryPop(evt)) {
        return NO;
    }
    static_assert(sizeof(PolyOutgoingStrikeEventC) == sizeof(polybox::engine::OutgoingStrikeEvent),
                  "C ABI strike event struct must match C++ OutgoingStrikeEvent layout.");
    std::memcpy(outEvent, &evt, sizeof(PolyOutgoingStrikeEventC));
    return YES;
}

- (BOOL)runLockFreeBusSelfVerificationWithIterations:(uint32_t)iterations {
    polybox::engine::SpscCommandQueue ring{};
    const size_t cap = polybox::engine::SpscCommandQueue::usableCapacity();
    if (cap != 1023u) {
        return NO;
    }

    for (size_t i = 0; i < cap; ++i) {
        auto cmd = polybox::engine::EngineCommand::makeSetParameter(0u, 40.0f + static_cast<float>(i % 120u));
        cmd.euclideanPulsesMask = static_cast<uint16_t>(i);
        if (!ring.tryPush(cmd)) {
            return NO;
        }
    }
    if (ring.tryPush(polybox::engine::EngineCommand::makeSetParameter(0u, 96.0f))) {
        return NO;
    }

    for (size_t i = 0; i < cap; ++i) {
        polybox::engine::EngineCommand popped{};
        if (!ring.tryPop(popped) || popped.euclideanPulsesMask != static_cast<uint16_t>(i)) {
            return NO;
        }
    }
    polybox::engine::EngineCommand extra{};
    if (ring.tryPop(extra)) {
        return NO;
    }

    polybox::engine::TripleFrameSnapshotBus bus{};
    uint64_t lastSeq = 0u;
    const uint32_t safeIters = std::max(iterations, 256u);
    for (uint32_t step = 1u; step <= safeIters; ++step) {
        auto& writeRef = bus.acquireWriteSlot();
        const float marker = static_cast<float>(step % 500u) * 0.002f;
        writeRef.renderedSampleCount = static_cast<uint64_t>(step) * 128u;
        writeRef.masterRmsLeft = marker;
        writeRef.masterRmsRight = marker * 0.5f;
        bus.publishWriteSlot();

        if ((step % 3u) == 0u) {
            const auto& readRef = bus.pullLatestReadSlot();
            if (readRef.frameSequence < lastSeq) {
                return NO;
            }
            const float expectedMarker = static_cast<float>(readRef.frameSequence % 500u) * 0.002f;
            if (std::abs(readRef.masterRmsLeft - expectedMarker) > 1.0e-6f ||
                std::abs(readRef.masterRmsRight - expectedMarker * 0.5f) > 1.0e-6f) {
                return NO;
            }
            lastSeq = readRef.frameSequence;
        }
    }
    return YES;
}

@end
