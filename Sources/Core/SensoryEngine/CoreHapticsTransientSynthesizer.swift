import CoreHaptics
import Foundation
import Observation

/// 【职责说明】：描述单次刚体撞壁、齿轮棘爪步进或水琴窟气泡破裂映射出的物理触觉瞬态参数包。
/// 【设计模式】：触觉脉冲规格值对象（Tactile Transient Descriptor DTO）。
/// 【设计原则】：遵循单一职责原则（SRP），将物理材质硬度/冲量与 `CHHapticEngine` 硬件副作用彻底解耦，便于离线单测断言触觉映射曲线。
public struct HorologyTactilePulseSpec: Sendable, Equatable, Codable {
    /// 脉冲来源语义标签（如 `"Tungsten Wall Impact"` 或 `"Cam Detent Click"`）
    public let eventTag: String
    /// 主瞬态冲击强度 `[0.05, 1.0]`
    public let transientIntensity: Float
    /// 主瞬态锐利度 `[0.0, 1.0]`（软木/毛毡偏圆润低值，淬火钢/黑曜石偏高锐度）
    public let transientSharpness: Float
    /// 谐振余韵连续触觉拖尾强度 `[0.0, 0.75]`
    public let resonantTailIntensity: Float
    /// 谐振余韵持续秒数 `[0.0, 0.18]`
    public let resonantTailDurationSeconds: Double

    /// 【业务意图】：构造经合法触觉硬件量程 `[0, 1]` 钳位校验的脉冲规格。
    /// 【边界条件】：所有浮点值均确保有限且在 `CoreHaptics` 允许域内。
    /// 【副作用说明】：纯值初始化。
    public init(
        eventTag: String,
        transientIntensity: Float,
        transientSharpness: Float,
        resonantTailIntensity: Float,
        resonantTailDurationSeconds: Double
    ) {
        self.eventTag = eventTag
        self.transientIntensity = min(max(transientIntensity, 0.05), 1.0)
        self.transientSharpness = min(max(transientSharpness, 0.0), 1.0)
        self.resonantTailIntensity = min(max(resonantTailIntensity, 0.0), 0.75)
        self.resonantTailDurationSeconds = min(max(resonantTailDurationSeconds, 0.0), 0.18)
    }
}

/// 【职责说明】：将底层 C++17 弹珠撞壁冲量、旋钮棘爪步进及水琴窟气泡事件实时合成 Taptic Engine 精密机械触感的自愈式触觉驱动器。
/// 【设计模式】：硬件能力降级适配器与节流合成器（Self-Healing CoreHaptics Driver & Coalesced Synthesizer）。
/// 【设计原则】：遵循单一职责原则（SRP），内置 22ms 高频打击节流护栏防止高复音弹珠风暴导致 Taptic Engine 过载丢帧，并在模拟器无硬件时自动无缝切换为确定性遥测记录。
@MainActor
@Observable
public final class CoreHapticsTransientSynthesizer {
    /// 用户是否开启了钟表擒纵触觉反馈开关
    public var isHapticsEnabled: Bool = true
    /// 当前设备硬件是否原生支持 `CoreHaptics`
    public let hardwareSupportsHaptics: Bool
    /// 累计已触发或记录的触觉脉冲计数
    public private(set) var dispatchedPulseCount: Int = 0
    /// 最近一次触发的触觉脉冲规格（供状态监测与单测直接断言物理映射单调性）
    public private(set) var lastDispatchedPulse: HorologyTactilePulseSpec?

    private var hapticEngine: CHHapticEngine?
    private var isEngineStarted: Bool = false
    private var lastStrikeTimestampSeconds: Double = -1.0
    private let minimumInterPulseIntervalSeconds: Double = 0.022

    /// 【业务意图】：初始化自愈式机械触觉合成器并按需检测设备 `CHHapticEngine` 硬件能力。
    /// 【边界条件】：当 `allowHardwareEngine == false`（如 CI 或模拟器单测）时不创建底层 `CHHapticEngine`，零日志噪音。
    /// 【副作用说明】：在支持触觉的真机上注册 `stoppedHandler` 与 `resetHandler` 自愈钩子。
    public init(allowHardwareEngine: Bool = true) {
        let supported = allowHardwareEngine && CHHapticEngine.capabilitiesForHardware().supportsHaptics
        self.hardwareSupportsHaptics = supported
        if supported {
            prepareHardwareEngineIfNeeded()
        }
    }

    /// 【业务意图】：根据刚体弹珠材质档位（`0..5`）、归一化撞击冲量与琴槌硬度纯函数合成物理可信的触觉瞬态规格。
    /// 【边界条件】：velocity 钳位在 `[0.05, 1.0]`，hardness 钳位在 `[0.0, 1.0]`。
    /// 【副作用说明】：纯无状态计算。
    public static func synthesizeStrikePulseSpec(
        marbleProfileRaw: UInt8,
        normalizedImpulse: Float,
        malletHardness: Double
    ) -> HorologyTactilePulseSpec {
        let safeImp = min(max(normalizedImpulse, 0.05), 1.0)
        let safeHard = Float(min(max(malletHardness, 0.0), 1.0))

        // 按六类弹珠物理属性差异化赋予质量厚重度与触觉锐利度：
        // 0=BorosilicateGlass, 1=TungstenCore, 2=GhostDivider, 3=TripletFission, 4=FeltDamper, 5=DipoleMagnet
        let (massScale, baseSharpness, tailSec, label): (Float, Float, Double, String) = {
            switch marbleProfileRaw % 6 {
            case 1: return (1.18, 0.76, 0.095, "Tungsten Core Impact")
            case 2: return (0.72, 0.68, 0.045, "Ghost Sub-Harmonic Tick")
            case 3: return (0.88, 0.84, 0.055, "Triplet Fission Spark")
            case 4: return (0.78, 0.18, 0.075, "Felt Damper Cushion")
            case 5: return (1.04, 0.72, 0.085, "Dipole Vortex Snap")
            default: return (0.90, 0.90, 0.050, "Borosilicate Glass Ping")
            }
        }()

        let intensity = min(1.0, max(0.08, powf(safeImp, 0.82) * massScale))
        let sharpness = min(1.0, max(0.05, baseSharpness * 0.65 + safeHard * 0.35))
        let tailIntensity = min(0.65, intensity * 0.42)

        return HorologyTactilePulseSpec(
            eventTag: label,
            transientIntensity: intensity,
            transientSharpness: sharpness,
            resonantTailIntensity: tailIntensity,
            resonantTailDurationSeconds: tailSec
        )
    }

    /// 【业务意图】：消费一条来自无锁音频桥的 `PolyOutgoingStrikeEventC` 并在满足 22ms 节流间隔时驱动 Taptic Engine。
    /// 【边界条件】：当 `isHapticsEnabled == false` 或距离上一次脉冲不足 22ms 时安全节流跳过。
    /// 【副作用说明】：播放 `CHHapticPattern` 并更新 `lastDispatchedPulse` 与计数。
    public func triggerFromRealtimeStrike(
        _ strike: PolyOutgoingStrikeEventC,
        currentMalletHardness: Double,
        monotonicNowSeconds: Double
    ) {
        guard isHapticsEnabled else { return }
        if lastStrikeTimestampSeconds >= 0.0 &&
           (monotonicNowSeconds - lastStrikeTimestampSeconds) < minimumInterPulseIntervalSeconds {
            return
        }
        lastStrikeTimestampSeconds = monotonicNowSeconds

        let spec = Self.synthesizeStrikePulseSpec(
            marbleProfileRaw: strike.marbleProfile,
            normalizedImpulse: strike.normalizedImpulse,
            malletHardness: currentMalletHardness
        )
        dispatchPulse(spec)
    }

    /// 【业务意图】：在用户旋转阻尼旋钮跨越刻度、切换六档机械工作舱凸轮或拨动腔壁边状态时触发清脆钟表棘爪微咔嗒感。
    /// 【边界条件】：isHeavyCamSwitch 为 true 时模拟重型凸轮落锁，为 false 时模拟精细棘轮齿步进。
    /// 【副作用说明】：发送即时瞬态触觉事件。
    public func triggerMechanicalCamDetent(isHeavyCamSwitch: Bool) {
        guard isHapticsEnabled else { return }
        let spec = HorologyTactilePulseSpec(
            eventTag: isHeavyCamSwitch ? "Workbench Cam Engagement" : "Vernier Ratchet Tooth",
            transientIntensity: isHeavyCamSwitch ? 0.78 : 0.42,
            transientSharpness: isHeavyCamSwitch ? 0.64 : 0.88,
            resonantTailIntensity: isHeavyCamSwitch ? 0.22 : 0.0,
            resonantTailDurationSeconds: isHeavyCamSwitch ? 0.038 : 0.0
        )
        dispatchPulse(spec)
    }

    private func dispatchPulse(_ spec: HorologyTactilePulseSpec) {
        lastDispatchedPulse = spec
        dispatchedPulseCount += 1

        guard hardwareSupportsHaptics else { return }
        prepareHardwareEngineIfNeeded()
        guard let engine = hapticEngine, isEngineStarted else { return }

        var events: [CHHapticEvent] = [
            CHHapticEvent(
                eventType: .hapticTransient,
                parameters: [
                    CHHapticEventParameter(parameterID: .hapticIntensity, value: spec.transientIntensity),
                    CHHapticEventParameter(parameterID: .hapticSharpness, value: spec.transientSharpness)
                ],
                relativeTime: 0.0
            )
        ]

        if spec.resonantTailDurationSeconds >= 0.015 && spec.resonantTailIntensity >= 0.05 {
            events.append(
                CHHapticEvent(
                    eventType: .hapticContinuous,
                    parameters: [
                        CHHapticEventParameter(parameterID: .hapticIntensity, value: spec.resonantTailIntensity),
                        CHHapticEventParameter(parameterID: .hapticSharpness, value: spec.transientSharpness * 0.55)
                    ],
                    relativeTime: 0.006,
                    duration: spec.resonantTailDurationSeconds
                )
            )
        }

        do {
            let pattern = try CHHapticPattern(events: events, parameters: [])
            let player = try engine.makePlayer(with: pattern)
            try player.start(atTime: CHHapticTimeImmediate)
        } catch {
            isEngineStarted = false
        }
    }

    private func prepareHardwareEngineIfNeeded() {
        if hapticEngine == nil {
            do {
                let engine = try CHHapticEngine()
                engine.isAutoShutdownEnabled = true
                engine.stoppedHandler = { [weak self] _ in
                    Task { @MainActor in
                        self?.isEngineStarted = false
                    }
                }
                engine.resetHandler = { [weak self] in
                    Task { @MainActor in
                        self?.restartEngineCleanly()
                    }
                }
                self.hapticEngine = engine
            } catch {
                self.hapticEngine = nil
                self.isEngineStarted = false
                return
            }
        }

        if !isEngineStarted, let engine = hapticEngine {
            do {
                try engine.start()
                isEngineStarted = true
            } catch {
                isEngineStarted = false
            }
        }
    }

    private func restartEngineCleanly() {
        guard let engine = hapticEngine else { return }
        do {
            try engine.start()
            isEngineStarted = true
        } catch {
            isEngineStarted = false
        }
    }
}
