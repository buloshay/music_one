import Foundation

/// 【职责说明】：标识 AUv3 8 槽位音频与控制速率调制矩阵支持的核心波形拓扑（正弦、三角、锯齿、反向锯齿、脉宽矩形、平滑随机、阶梯采样保持、混沌 Logistic、钟表摆轮余弦）。
/// 【设计模式】：低频振荡器波形策略枚举（LFO Waveform Topology Strategy）。
/// 【设计原则】：遵循开闭原则（OCP），所有波形均在 `[0, 1)` 归一化相位上解析求值，严禁动态内存分配。
public enum ModulationLfoWaveform: String, Codable, CaseIterable, Sendable, Identifiable {
    /// 纯净正弦波
    case sine = "Sine"
    /// 对称线性三角波
    case triangle = "Triangle"
    /// 上升锯齿波
    case sawUp = "Saw Up"
    /// 下降锯齿波
    case sawDown = "Saw Down"
    /// 可调占空比矩形脉冲波
    case pulse = "Pulse"
    /// 确定性哈希平滑三次样条随机波（Smooth Random）
    case smoothRandom = "Smooth Random"
    /// 阶梯采样保持（Sample & Hold）
    case sampleAndHold = "Sample & Hold"
    /// 非线性混沌 Logistic 映射摆动波
    case chaoticLogistic = "Chaotic Logistic"
    /// 钟表游丝摆轮阻尼余弦微颤波
    case balanceWheelCosine = "Balance Wheel"

    /// 唯一稳定标识符
    public var id: String { rawValue }
}

/// 【职责说明】：标识 8 槽位调制矩阵可选的 12 路调制源（双低频振荡器、双 DADSR 包络、力度、复音触后、滑轮、MIDI 2.0 逐音色压力、重力倾角、摆轮振幅、混沌李雅普诺夫因子、宏旋钮）。
/// 【设计模式】：调制源标识枚举（Modulation Source Selector）。
/// 【设计原则】：遵循单一职责原则（SRP），将实时音频、传感器与 MIDI 2.0 逐音色表达统一抽象为归一化 `[-1, +1]` 控制总线。
public enum ModulationSourceKind: String, Codable, CaseIterable, Sendable, Identifiable {
    /// 低频振荡器 1（主时钟同步或自由运行）
    case lfo1 = "LFO 1"
    /// 低频振荡器 2（辅相移振荡器）
    case lfo2 = "LFO 2"
    /// 包络发生器 1（音符敲击瞬态包络）
    case env1 = "Env 1 (Strike)"
    /// 包络发生器 2（共鸣腔体慢演化包络）
    case env2 = "Env 2 (Body)"
    /// 音符敲击力度（0..1）
    case noteVelocity = "Velocity"
    /// 复音/通道触后压力（0..1）
    case polyAftertouch = "Poly Pressure"
    /// 调制轮 CC1（0..1）
    case modWheel = "Mod Wheel"
    /// MIDI 2.0 逐音色音色亮度控制器（Per-Note Timbre）
    case midi2PerNoteTimbre = "UMP Timbre"
    /// 物理重力倾角 X 轴分量（-1..+1）
    case gravityTiltX = "Tilt X"
    /// 物理重力倾角 Y 轴分量（-1..+1）
    case gravityTiltY = "Tilt Y"
    /// 钟表擒纵摆轮实时角位移（-1..+1）
    case escapementBalancePhase = "Balance Phase"
    /// 全局宏旋钮 Macro A（0..1）
    case macroAlpha = "Macro A"

    /// 唯一稳定标识符
    public var id: String { rawValue }
}

/// 【职责说明】：标识调制响应转移曲线形态（线性、指数、对数、S 型双曲正切、量化步进），用于精细雕刻敲击与共鸣参数手感。
/// 【设计模式】：转移函数策略枚举（Modulation Transfer Curve Strategy）。
/// 【设计原则】：遵循开闭原则（OCP），所有转移函数保持严格有界输出 `[-1, +1]`。
public enum ModulationTransferCurve: String, Codable, CaseIterable, Sendable, Identifiable {
    /// 线性直通映射
    case linear = "Linear"
    /// 平方指数映射（低值细腻、高值陡峭）
    case exponential = "Exponential"
    /// 对数压缩映射（低值灵敏、高值平缓）
    case logarithmic = "Logarithmic"
    /// S 型双曲正切柔和饱和映射
    case sCurveTanh = "S-Curve"
    /// 8 级量化阶梯映射（模拟棘轮棘齿步进）
    case quantized8Step = "8-Step Ratchet"

    /// 唯一稳定标识符
    public var id: String { rawValue }

    /// 对归一化输入值 `x`（`-1...1`）施加对应转移函数并保证输出严格落在 `[-1, 1]`
    public func shape(_ x: Double) -> Double {
        let clamped = min(max(x, -1.0), 1.0)
        let sign = clamped < 0.0 ? -1.0 : 1.0
        let mag = abs(clamped)
        switch self {
        case .linear:
            return clamped
        case .exponential:
            return sign * (mag * mag)
        case .logarithmic:
            return sign * Foundation.log1p(mag * 9.0) / Foundation.log(10.0)
        case .sCurveTanh:
            return Foundation.tanh(clamped * 2.2) / Foundation.tanh(2.2)
        case .quantized8Step:
            return (Foundation.floor(clamped * 4.0 + 0.5)) / 4.0
        }
    }
}

/// 【职责说明】：描述单路可同步低频振荡器的完整配置参数，包括波形、频率、节拍分频同步、相位偏移、脉宽与平滑压摆时间。
/// 【设计模式】：不可变振荡器参数值对象（LFO Specification DTO）。
/// 【设计原则】：遵循单一职责原则（SRP），全部参数自带物理安全钳位边界。
public struct ModulationLfoSpec: Equatable, Codable, Sendable {
    /// 波形拓扑
    public var waveform: ModulationLfoWaveform
    /// 自由运行频率（Hz，0.02..40.0）
    public var rateHz: Double
    /// 是否锁定主速度 BPM 分频同步
    public var isTempoSynced: Bool
    /// 速度同步周期拍数（例如 0.25=十六分音符，1.0=四分音符，4.0=全音符）
    public var tempoSyncBeats: Double
    /// 初始相位偏移（0..1）
    public var phaseOffsetNormalized: Double
    /// 矩形脉冲占空比（0.08..0.92）
    public var pulseWidth: Double
    /// 双极性开关（true 输出 `[-1, 1]`，false 输出 `[0, 1]`）
    public var isBipolar: Bool
    /// 输出压摆率低通平滑时间常数（毫秒 ms，0..120）
    public var slewSmoothingMs: Double

    /// 构造 LFO 参数配置
    public init(
        waveform: ModulationLfoWaveform = .sine,
        rateHz: Double = 1.25,
        isTempoSynced: Bool = false,
        tempoSyncBeats: Double = 1.0,
        phaseOffsetNormalized: Double = 0.0,
        pulseWidth: Double = 0.5,
        isBipolar: Bool = true,
        slewSmoothingMs: Double = 4.0
    ) {
        self.waveform = waveform
        self.rateHz = min(max(rateHz, 0.02), 40.0)
        self.isTempoSynced = isTempoSynced
        self.tempoSyncBeats = min(max(tempoSyncBeats, 0.0625), 16.0)
        self.phaseOffsetNormalized = phaseOffsetNormalized - Foundation.floor(phaseOffsetNormalized)
        self.pulseWidth = min(max(pulseWidth, 0.08), 0.92)
        self.isBipolar = isBipolar
        self.slewSmoothingMs = min(max(slewSmoothingMs, 0.0), 120.0)
    }

    /// 结合当前宿主主速度 BPM 计算有效振荡频率（Hz）
    public func effectiveFrequencyHz(hostTempoBpm: Double) -> Double {
        guard isTempoSynced else { return rateHz }
        let safeBpm = min(max(hostTempoBpm, 20.0), 300.0)
        let beatsPerSec = safeBpm / 60.0
        return beatsPerSec / max(0.0625, tempoSyncBeats)
    }
}

/// 【职责说明】：描述五段式 DADSR（延迟-起音-衰减-延音-释音）曲线包络参数，支持指数/对数弯曲度调节。
/// 【设计模式】：包络分段参数值对象（DADSR Envelope Spec DTO）。
/// 【设计原则】：遵循单一职责原则（SRP），所有时间常量以秒表示并具备防除零下限。
public struct ModulationDadsrEnvelopeSpec: Equatable, Codable, Sendable {
    /// 触发前延迟时间（秒，0..2.0）
    public var delaySeconds: Double
    /// 起音爬升时间（秒，0.001..8.0）
    public var attackSeconds: Double
    /// 峰值至延音衰减时间（秒，0.005..12.0）
    public var decaySeconds: Double
    /// 延音电平（0..1）
    public var sustainLevel: Double
    /// 释音衰减时间（秒，0.005..15.0）
    public var releaseSeconds: Double
    /// 起音与衰减段弯曲指数（0.35=对数柔和，1.0=线性，2.5=指数锐利）
    public var curveExponent: Double

    /// 构造 DADSR 包络参数
    public init(
        delaySeconds: Double = 0.0,
        attackSeconds: Double = 0.015,
        decaySeconds: Double = 0.42,
        sustainLevel: Double = 0.35,
        releaseSeconds: Double = 0.85,
        curveExponent: Double = 1.6
    ) {
        self.delaySeconds = min(max(delaySeconds, 0.0), 2.0)
        self.attackSeconds = min(max(attackSeconds, 0.001), 8.0)
        self.decaySeconds = min(max(decaySeconds, 0.005), 12.0)
        self.sustainLevel = min(max(sustainLevel, 0.0), 1.0)
        self.releaseSeconds = min(max(releaseSeconds, 0.005), 15.0)
        self.curveExponent = min(max(curveExponent, 0.35), 3.0)
    }

    /// 在给定门控按住时长 `gateDurationSeconds` 与当前绝对时刻 `timeSeconds` 下解析求解包络瞬时电平 `[0, 1]`
    public func evaluateLevel(at timeSeconds: Double, gateDurationSeconds: Double) -> Double {
        let t = max(0.0, timeSeconds)
        if t < delaySeconds {
            return 0.0
        }
        let localT = t - delaySeconds
        let gateEnd = max(0.0, gateDurationSeconds - delaySeconds)

        let levelAtGateEnd: Double
        if gateEnd <= attackSeconds {
            let norm = gateEnd / max(0.001, attackSeconds)
            levelAtGateEnd = Foundation.pow(min(max(norm, 0.0), 1.0), curveExponent)
        } else if gateEnd <= attackSeconds + decaySeconds {
            let dNorm = (gateEnd - attackSeconds) / max(0.005, decaySeconds)
            let shaped = Foundation.pow(1.0 - min(max(dNorm, 0.0), 1.0), curveExponent)
            levelAtGateEnd = sustainLevel + (1.0 - sustainLevel) * shaped
        } else {
            levelAtGateEnd = sustainLevel
        }

        if localT <= gateEnd {
            if localT <= attackSeconds {
                let norm = localT / max(0.001, attackSeconds)
                return Foundation.pow(min(max(norm, 0.0), 1.0), curveExponent)
            } else if localT <= attackSeconds + decaySeconds {
                let dNorm = (localT - attackSeconds) / max(0.005, decaySeconds)
                let shaped = Foundation.pow(1.0 - min(max(dNorm, 0.0), 1.0), curveExponent)
                return sustainLevel + (1.0 - sustainLevel) * shaped
            } else {
                return sustainLevel
            }
        } else {
            let relT = localT - gateEnd
            if relT >= releaseSeconds {
                return 0.0
            }
            let rNorm = 1.0 - (relT / max(0.005, releaseSeconds))
            return levelAtGateEnd * Foundation.pow(min(max(rNorm, 0.0), 1.0), curveExponent)
        }
    }
}

/// 【职责说明】：描述 AUv3 8 槽位调制矩阵中的单条路由跳线（源、辅助乘法调制门、目标参数地址、深度、转移曲线与启停状态）。
/// 【设计模式】：调制跳线路由值对象（Modulation Patch Slot DTO）。
/// 【设计原则】：遵循单一职责原则（SRP），支持 Via 副源交叉乘法（如 ModWheel 控制 LFO 深度）与安全范围限制。
public struct ModulationMatrixSlot: Equatable, Codable, Sendable, Identifiable {
    /// 槽位索引（0..7）
    public let slotIndex: Int
    /// 是否启用该路由槽位
    public var isEnabled: Bool
    /// 主调制源
    public var source: ModulationSourceKind
    /// 可选副调制乘法源（Via Source，nil 表示恒定 1.0 增益）
    public var viaSource: ModulationSourceKind?
    /// 目标物理参数地址（全 24 项 `PolyParameterAddress` 任选）
    public var destination: PolyParameterAddress
    /// 归一化调制深度（-1.0..+1.0，按目标参数 `validRange` 跨度缩放）
    public var depthNormalized: Double
    /// 响应转移曲线
    public var transferCurve: ModulationTransferCurve

    /// 唯一稳定标识符
    public var id: Int { slotIndex }

    /// 构造单条调制矩阵跳线槽位
    public init(
        slotIndex: Int,
        isEnabled: Bool = true,
        source: ModulationSourceKind,
        viaSource: ModulationSourceKind? = nil,
        destination: PolyParameterAddress,
        depthNormalized: Double,
        transferCurve: ModulationTransferCurve = .linear
    ) {
        self.slotIndex = min(max(slotIndex, 0), 7)
        self.isEnabled = isEnabled
        self.source = source
        self.viaSource = viaSource
        self.destination = destination
        self.depthNormalized = min(max(depthNormalized, -1.0), 1.0)
        self.transferCurve = transferCurve
    }
}

/// 【职责说明】：承载实时控制总线所有 12 路调制源的瞬时采样帧，供无锁调制矩阵一次性完成 8 槽位聚合。
/// 【设计模式】：控制帧快照值对象（Modulation Bus Frame DTO）。
/// 【设计原则】：遵循单一职责原则（SRP），所有源值按规范化区间传入，确保跨线程完全不可变。
public struct ModulationControlBusFrame: Equatable, Sendable {
    /// 12 路源的瞬时归一化值字典
    public let sourceValues: [ModulationSourceKind: Double]

    /// 构造实时控制总线帧
    public init(sourceValues: [ModulationSourceKind: Double]) {
        self.sourceValues = sourceValues
    }

    /// 读取指定调制源的当前瞬时值（缺失时返回 0.0）
    public func value(for source: ModulationSourceKind) -> Double {
        sourceValues[source] ?? 0.0
    }
}

/// 【职责说明】：记录调制矩阵单帧求值结果，包含调制后的 24 项最终参数表、每条槽位的实时贡献偏移量以及目标参数是否发生边界限幅的诊断标志。
/// 【设计模式】：矩阵求值输出快照（Modulation Evaluation Result DTO）。
/// 【设计原则】：遵循单一职责原则（SRP），便于 AUv3 UI 实时绘制动态参数环与调制深度光弧。
public struct ModulationMatrixEvaluationSnapshot: Equatable, Sendable {
    /// 施加全部激活槽位叠加并钳位至合法量程后的最终参数字典
    public let modulatedParameters: [PolyParameterAddress: Double]
    /// 8 条槽位各自产生的归一化瞬时贡献值（用于 UI 电平条与示波器）
    public let perSlotNormalizedContributions: [Double]
    /// 发生上下界限幅保护的参数地址集合
    public let clampedDestinations: Set<PolyParameterAddress>

    /// 构造调制矩阵求值快照
    public init(
        modulatedParameters: [PolyParameterAddress: Double],
        perSlotNormalizedContributions: [Double],
        clampedDestinations: Set<PolyParameterAddress>
    ) {
        self.modulatedParameters = modulatedParameters
        self.perSlotNormalizedContributions = perSlotNormalizedContributions
        self.clampedDestinations = clampedDestinations
    }
}

/// 【职责说明】：提供 AUv3 8 槽位调制矩阵核心求值算法、9 波形 LFO 解析合成、压摆率滤波、包络采样曲线生成与出厂钟表声学调制预设库。
/// 【设计模式】：纯函数无锁 DSP 控制求解引擎（Stateless Lock-Free Modulation Matrix Engine）。
/// 【设计原则】：遵循单一职责原则（SRP）与音频线程安全规范，全流程零锁、零 I/O，可同时服务实时音频渲染与 SwiftUI 60Hz 预览画布。
public struct AuV3ModulationMatrixAndLfoEngine: Sendable {
    /// 构造调制引擎命名空间实例
    public init() {}

    /// 针对任意相位 `phaseNormalized` 与周期序号 `cycleIndex` 确定性求值单路 LFO 波形
    public static func evaluateLfoWaveform(
        spec: ModulationLfoSpec,
        phaseNormalized rawPhase: Double,
        cycleIndex: Int
    ) -> Double {
        let shifted = rawPhase + spec.phaseOffsetNormalized
        let phase = shifted - Foundation.floor(shifted)

        let rawBipolar: Double
        switch spec.waveform {
        case .sine:
            rawBipolar = Foundation.sin(2.0 * Double.pi * phase)
        case .triangle:
            if phase < 0.25 {
                rawBipolar = phase * 4.0
            } else if phase < 0.75 {
                rawBipolar = 2.0 - phase * 4.0
            } else {
                rawBipolar = phase * 4.0 - 4.0
            }
        case .sawUp:
            rawBipolar = 2.0 * phase - 1.0
        case .sawDown:
            rawBipolar = 1.0 - 2.0 * phase
        case .pulse:
            rawBipolar = phase < spec.pulseWidth ? 1.0 : -1.0
        case .sampleAndHold:
            rawBipolar = deterministicHashBipolar(step: cycleIndex)
        case .smoothRandom:
            let y0 = deterministicHashBipolar(step: cycleIndex - 1)
            let y1 = deterministicHashBipolar(step: cycleIndex)
            let y2 = deterministicHashBipolar(step: cycleIndex + 1)
            let y3 = deterministicHashBipolar(step: cycleIndex + 2)
            rawBipolar = catmullRomInterpolate(y0: y0, y1: y1, y2: y2, y3: y3, t: phase)
        case .chaoticLogistic:
            let iterCount = max(1, (abs(cycleIndex) % 24) + 8)
            var x = 0.3719
            let r = 3.94
            for _ in 0..<iterCount {
                x = r * x * (1.0 - x)
            }
            let nextX = r * x * (1.0 - x)
            let blended = x + (nextX - x) * phase
            rawBipolar = min(max(blended * 2.0 - 1.0, -1.0), 1.0)
        case .balanceWheelCosine:
            let theta = 2.0 * Double.pi * phase
            // 模拟游丝微弱三次非等时性谐波项
            rawBipolar = min(max(0.88 * Foundation.cos(theta) + 0.12 * Foundation.cos(3.0 * theta), -1.0), 1.0)
        }

        if spec.isBipolar {
            return min(max(rawBipolar, -1.0), 1.0)
        } else {
            return min(max(0.5 * (rawBipolar + 1.0), 0.0), 1.0)
        }
    }

    /// 生成指定周期数内 64 点平滑滤波后的 LFO 波形轨迹（供 AUv3 示波器与单元测试验证）
    public static func sampleLfoTrace64(
        spec: ModulationLfoSpec,
        hostTempoBpm: Double = 120.0,
        cyclesToRender: Double = 2.0
    ) -> [Double] {
        let count = 64
        let freq = spec.effectiveFrequencyHz(hostTempoBpm: hostTempoBpm)
        let totalTime = max(0.05, cyclesToRender / max(0.02, freq))
        let dt = totalTime / Double(count)
        let tau = spec.slewSmoothingMs / 1000.0
        let alpha = tau > 1.0e-5 ? (1.0 - Foundation.exp(-dt / tau)) : 1.0

        var trace: [Double] = []
        trace.reserveCapacity(count)
        var state = 0.0

        for i in 0..<count {
            let continuousCycle = (Double(i) / Double(count)) * cyclesToRender
            let cycIdx = Int(Foundation.floor(continuousCycle))
            let frac = continuousCycle - Double(cycIdx)
            let raw = evaluateLfoWaveform(spec: spec, phaseNormalized: frac, cycleIndex: cycIdx)
            if i == 0 {
                state = raw
            } else {
                state += alpha * (raw - state)
            }
            trace.append(state)
        }
        return trace
    }

    /// 针对基础 24 项参数、8 槽位跳线配置与实时 12 路控制总线帧执行确定性调制聚合与合法量程限幅
    public static func evaluateMatrix(
        baseParameters: [PolyParameterAddress: Double],
        slots: [ModulationMatrixSlot],
        busFrame: ModulationControlBusFrame
    ) -> ModulationMatrixEvaluationSnapshot {
        var accumulatedNormalizedOffsets: [PolyParameterAddress: Double] = [:]
        var contributions = [Double](repeating: 0.0, count: 8)

        for slot in slots.prefix(8) {
            let idx = min(max(slot.slotIndex, 0), 7)
            guard slot.isEnabled else {
                contributions[idx] = 0.0
                continue
            }
            let rawPrimary = busFrame.value(for: slot.source)
            let shapedPrimary = slot.transferCurve.shape(rawPrimary)
            let viaGain: Double
            if let via = slot.viaSource {
                viaGain = min(max(abs(busFrame.value(for: via)), 0.0), 1.0)
            } else {
                viaGain = 1.0
            }
            let deltaNorm = shapedPrimary * viaGain * slot.depthNormalized
            contributions[idx] = deltaNorm
            accumulatedNormalizedOffsets[slot.destination, default: 0.0] += deltaNorm
        }

        var outputParams = baseParameters
        var clampedSet: Set<PolyParameterAddress> = []

        for addr in PolyParameterAddress.allCases {
            let baseVal = baseParameters[addr] ?? addr.defaultValue
            let normOffset = accumulatedNormalizedOffsets[addr] ?? 0.0
            if abs(normOffset) < 1.0e-9 {
                outputParams[addr] = addr.clamp(baseVal)
                continue
            }
            let span = addr.validRange.upperBound - addr.validRange.lowerBound
            let unclamped = baseVal + normOffset * span
            let clamped = addr.clamp(unclamped)
            if abs(clamped - unclamped) > 1.0e-9 {
                clampedSet.insert(addr)
            }
            outputParams[addr] = clamped
        }

        return ModulationMatrixEvaluationSnapshot(
            modulatedParameters: outputParams,
            perSlotNormalizedContributions: contributions,
            clampedDestinations: clampedSet
        )
    }

    /// 出厂默认 8 槽位钟表声学调制跳线表（LFO/包络/重力倾角/摆轮相位联动阻尼、混响与微音律偏置）
    public static let defaultHorologicalSlots: [ModulationMatrixSlot] = [
        ModulationMatrixSlot(
            slotIndex: 0,
            isEnabled: true,
            source: .lfo1,
            viaSource: .modWheel,
            destination: .strikePositionX,
            depthNormalized: 0.28,
            transferCurve: .sCurveTanh
        ),
        ModulationMatrixSlot(
            slotIndex: 1,
            isEnabled: true,
            source: .lfo2,
            viaSource: nil,
            destination: .strikePositionY,
            depthNormalized: 0.22,
            transferCurve: .linear
        ),
        ModulationMatrixSlot(
            slotIndex: 2,
            isEnabled: true,
            source: .noteVelocity,
            viaSource: nil,
            destination: .malletHardness,
            depthNormalized: 0.45,
            transferCurve: .exponential
        ),
        ModulationMatrixSlot(
            slotIndex: 3,
            isEnabled: true,
            source: .env1,
            viaSource: nil,
            destination: .modalDecaySeconds,
            depthNormalized: -0.18,
            transferCurve: .logarithmic
        ),
        ModulationMatrixSlot(
            slotIndex: 4,
            isEnabled: true,
            source: .polyAftertouch,
            viaSource: nil,
            destination: .magneticWellBlend,
            depthNormalized: 0.34,
            transferCurve: .linear
        ),
        ModulationMatrixSlot(
            slotIndex: 5,
            isEnabled: true,
            source: .gravityTiltX,
            viaSource: nil,
            destination: .gravityTiltX,
            depthNormalized: 0.25,
            transferCurve: .sCurveTanh
        ),
        ModulationMatrixSlot(
            slotIndex: 6,
            isEnabled: true,
            source: .escapementBalancePhase,
            viaSource: nil,
            destination: .soundboxFDNSize,
            depthNormalized: 0.14,
            transferCurve: .linear
        ),
        ModulationMatrixSlot(
            slotIndex: 7,
            isEnabled: false,
            source: .midi2PerNoteTimbre,
            viaSource: .macroAlpha,
            destination: .soundboxFDNWetMix,
            depthNormalized: 0.30,
            transferCurve: .quantized8Step
        )
    ]

    private static func deterministicHashBipolar(step: Int) -> Double {
        var z = UInt64(bitPattern: Int64(step)) &+ 0x9E37_79B9_7F4A_7C15
        z = (z ^ (z >> 30)) &* 0xBF58_476D_1CE4_E5B9
        z = (z ^ (z >> 27)) &* 0x94D0_49BB_1331_11EB
        z = z ^ (z >> 31)
        let unit = Double(z >> 11) / Double(1 << 53)
        return unit * 2.0 - 1.0
    }

    private static func catmullRomInterpolate(
        y0: Double,
        y1: Double,
        y2: Double,
        y3: Double,
        t: Double
    ) -> Double {
        let t2 = t * t
        let t3 = t2 * t
        let val = 0.5 * (
            (2.0 * y1)
                + (-y0 + y2) * t
                + (2.0 * y0 - 5.0 * y1 + 4.0 * y2 - y3) * t2
                + (-y0 + 3.0 * y1 - 3.0 * y2 + y3) * t3
        )
        return min(max(val, -1.0), 1.0)
    }
}
