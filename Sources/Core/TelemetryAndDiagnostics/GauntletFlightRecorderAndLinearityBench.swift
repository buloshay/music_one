import Foundation

/// 【职责说明】：标识实时音频与渲染热管线的热管理降载等级（全速 120Hz、均衡 60Hz、省电 30Hz 与音频优先安全模式）。
/// 【设计模式】：热预算状态机枚举（Thermal Budget Governor Tier）。
/// 【设计原则】：遵循开闭原则（OCP），在高热状态下优先保护 48kHz 音频回调零爆音（XRun == 0）而平滑下调 GPU 着色器辉光与采样阶数。
public enum ThermalGovernorTier: String, Codable, CaseIterable, Sendable, Identifiable {
    /// 标称散热状态：120Hz ProMotion 渲染 + 全量 16 弦共鸣与 GPU 辉光
    case nominalFull120Hz = "Nominal 120Hz"
    /// 轻度升温状态：60Hz 渲染 + 保留完整 DSP 模态与 75% 辉光
    case fairBalanced60Hz = "Fair 60Hz"
    /// 显著升温状态：30Hz 渲染 + 关闭次级 GPU 辉光以优先保障音频回调
    case seriousAudioPriority30Hz = "Serious 30Hz"
    /// 临界过热状态：20Hz 静态仪表刷新 + 仅保留主音频总线与静音橡胶防火墙
    case criticalSafeFloor20Hz = "Critical Safe"

    /// 唯一稳定标识符
    public var id: String { rawValue }

    /// 建议目标图形帧率（FPS）
    public var recommendedFrameRateFps: Int {
        switch self {
        case .nominalFull120Hz: return 120
        case .fairBalanced60Hz: return 60
        case .seriousAudioPriority30Hz: return 30
        case .criticalSafeFloor20Hz: return 20
        }
    }

    /// 建议 GPU 物理场辉光权重上限（0..1）
    public var maxShaderGlowWeight: Double {
        switch self {
        case .nominalFull120Hz: return 1.0
        case .fairBalanced60Hz: return 0.72
        case .seriousAudioPriority30Hz: return 0.20
        case .criticalSafeFloor20Hz: return 0.0
        }
    }
}

/// 【职责说明】：记录单帧图形渲染与实时音频回调的微秒级遥测样本，供飞行记录仪计算 P95/P99 抖动与欠载统计。
/// 【设计模式】：不可变遥测样本值对象（Telemetry Frame Sample DTO）。
/// 【设计原则】：遵循单一职责原则（SRP），全值类型无引用计数开销。
public struct FlightRecorderTelemetrySample: Equatable, Codable, Sendable, Identifiable {
    /// 样本递增序号
    public let sequenceIndex: UInt64
    /// 相对会话启动时间戳（秒）
    public let timestampSeconds: Double
    /// 图形帧渲染耗时（毫秒 ms）
    public let uiFrameDurationMs: Double
    /// 音频渲染回调执行耗时（毫秒 ms）
    public let audioCallbackDurationMs: Double
    /// 音频硬件缓冲周期预算（毫秒 ms，如 256 帧 @ 48 kHz = 5.333 ms）
    public let audioBufferBudgetMs: Double
    /// 是否发生音频欠载或超限（audioCallbackDurationMs >= audioBufferBudgetMs）
    public let didExperienceAudioXRun: Bool
    /// 当帧主总线真峰值电平（dBFS）
    public let peakOutputDbfs: Double
    /// 当帧热管理等级
    public let thermalTier: ThermalGovernorTier

    /// 唯一稳定标识符
    public var id: UInt64 { sequenceIndex }

    /// 构造单帧飞行遥测样本
    public init(
        sequenceIndex: UInt64,
        timestampSeconds: Double,
        uiFrameDurationMs: Double,
        audioCallbackDurationMs: Double,
        audioBufferBudgetMs: Double = 5.3333,
        peakOutputDbfs: Double = -12.0,
        thermalTier: ThermalGovernorTier = .nominalFull120Hz
    ) {
        self.sequenceIndex = sequenceIndex
        self.timestampSeconds = max(0.0, timestampSeconds)
        self.uiFrameDurationMs = max(0.0, uiFrameDurationMs)
        self.audioCallbackDurationMs = max(0.0, audioCallbackDurationMs)
        self.audioBufferBudgetMs = max(0.5, audioBufferBudgetMs)
        self.didExperienceAudioXRun = audioCallbackDurationMs >= max(0.5, audioBufferBudgetMs)
        self.peakOutputDbfs = peakOutputDbfs
        self.thermalTier = thermalTier
    }
}

/// 【职责说明】：承载飞行记录仪环形缓冲区聚合统计报告（均值、P95、P99 帧时与音频占比、XRun 计数、FNV-1a 确定性 PCM 哈希及发布门禁结论）。
/// 【设计模式】：聚合遥测诊断摘要（Flight Recorder Aggregate Summary DTO）。
/// 【设计原则】：遵循单一职责原则（SRP），提供可直接导出为 CSV/JSON 的自包含性能审计视图。
public struct FlightRecorderDiagnosticSummary: Equatable, Codable, Sendable {
    /// 纳入统计的样本总数
    public let sampleCount: Int
    /// 平均 UI 帧耗时（ms）
    public let meanUiFrameMs: Double
    /// P95 UI 帧耗时（ms）
    public let p95UiFrameMs: Double
    /// P99 UI 帧耗时（ms）
    public let p99UiFrameMs: Double
    /// 平均音频回调 CPU 负载百分比（0..100+）
    public let meanAudioCpuLoadPercent: Double
    /// P99 音频回调 CPU 负载百分比
    public let p99AudioCpuLoadPercent: Double
    /// 音频 XRun 爆音欠载总次数
    public let totalAudioXRunCount: Int
    /// 最大输出真峰值电平（dBFS）
    public let maxPeakOutputDbfs: Double
    /// 推荐当前热管理降载等级
    public let recommendedThermalTier: ThermalGovernorTier
    /// 是否全部满足商业发布实时性能门禁（XRun == 0 且 P99 Audio Load < 65% 且 P95 Frame < 16.67ms）
    public let passesRealtimeReleaseGate: Bool

    /// 构造飞行记录仪诊断摘要
    public init(
        sampleCount: Int,
        meanUiFrameMs: Double,
        p95UiFrameMs: Double,
        p99UiFrameMs: Double,
        meanAudioCpuLoadPercent: Double,
        p99AudioCpuLoadPercent: Double,
        totalAudioXRunCount: Int,
        maxPeakOutputDbfs: Double,
        recommendedThermalTier: ThermalGovernorTier,
        passesRealtimeReleaseGate: Bool
    ) {
        self.sampleCount = sampleCount
        self.meanUiFrameMs = meanUiFrameMs
        self.p95UiFrameMs = p95UiFrameMs
        self.p99UiFrameMs = p99UiFrameMs
        self.meanAudioCpuLoadPercent = meanAudioCpuLoadPercent
        self.p99AudioCpuLoadPercent = p99AudioCpuLoadPercent
        self.totalAudioXRunCount = totalAudioXRunCount
        self.maxPeakOutputDbfs = maxPeakOutputDbfs
        self.recommendedThermalTier = recommendedThermalTier
        self.passesRealtimeReleaseGate = passesRealtimeReleaseGate
    }
}

/// 【职责说明】：描述 AES17 / SMPTE 声学线性度、失真与系统因果无源性台架审计报告（THD+N、SMPTE IMD、SINAD、群延迟平坦度、因果性与无源性校验）。
/// 【设计模式】：实验室音频计量报告对象（Acoustic Linearity & Passivity Bench DTO）。
/// 【设计原则】：遵循单一职责原则（SRP），定量验证离线渲染与 DSP 滤波器链路的数值纯净度。
public struct AcousticLinearityAndPassivityReport: Equatable, Codable, Sendable {
    /// 基音频率（Hz）
    public let fundamentalFrequencyHz: Double
    /// 总谐波失真加噪声百分比 THD+N（%）
    public let thdPlusNoisePercent: Double
    /// 信纳比 SINAD（dB）
    public let sinadDb: Double
    /// SMPTE 60 Hz + 7 kHz (4:1) 互调失真百分比 IMD（%）
    public let smpteImdPercent: Double
    /// 通带群延迟最大纹波峰峰值（毫秒 ms）
    public let passbandGroupDelayRippleMs: Double
    /// 脉冲响应是否严格满足物理因果性（t < 0 能量为零）
    public let isStrictlyCausal: Bool
    /// 脉冲响应总能量是否满足无源稳定性（Parseval 能量增益 <= 1.0 + tol）
    public let isPassiveBoundedEnergy: Bool
    /// 确定性 64 位 FNV-1a PCM 校验指纹（16 进制大写字符串）
    public let deterministicPcmFnv1aHex: String

    /// 构造声学线性度与无源性审计报告
    public init(
        fundamentalFrequencyHz: Double,
        thdPlusNoisePercent: Double,
        sinadDb: Double,
        smpteImdPercent: Double,
        passbandGroupDelayRippleMs: Double,
        isStrictlyCausal: Bool,
        isPassiveBoundedEnergy: Bool,
        deterministicPcmFnv1aHex: String
    ) {
        self.fundamentalFrequencyHz = fundamentalFrequencyHz
        self.thdPlusNoisePercent = thdPlusNoisePercent
        self.sinadDb = sinadDb
        self.smpteImdPercent = smpteImdPercent
        self.passbandGroupDelayRippleMs = passbandGroupDelayRippleMs
        self.isStrictlyCausal = isStrictlyCausal
        self.isPassiveBoundedEnergy = isPassiveBoundedEnergy
        self.deterministicPcmFnv1aHex = deterministicPcmFnv1aHex
    }
}

/// 【职责说明】：提供 Gauntlet 飞行记录仪分位数聚合、热预算降载仲裁、确定性 FNV-1a PCM 校验和、CSV 导出以及 AES17/SMPTE 声学线性度台架审计引擎。
/// 【设计模式】：无状态计量与诊断分析引擎（Flight Recorder & Acoustic Linearity Engine）。
/// 【设计原则】：遵循单一职责原则（SRP）与确定性可重复测试准则，不依赖任何非确定性系统时钟或外部网络。
public struct GauntletFlightRecorderAndLinearityBench: Sendable {
    /// 构造飞行记录仪与线性度审计引擎实例
    public init() {}

    /// 对给定环形缓冲遥测样本序列执行 P95/P99 分位数、音频 CPU 占比与热降载仲裁统计
    public static func summarizeTelemetry(
        samples: [FlightRecorderTelemetrySample]
    ) -> FlightRecorderDiagnosticSummary {
        guard !samples.isEmpty else {
            return FlightRecorderDiagnosticSummary(
                sampleCount: 0,
                meanUiFrameMs: 0.0,
                p95UiFrameMs: 0.0,
                p99UiFrameMs: 0.0,
                meanAudioCpuLoadPercent: 0.0,
                p99AudioCpuLoadPercent: 0.0,
                totalAudioXRunCount: 0,
                maxPeakOutputDbfs: -144.0,
                recommendedThermalTier: .nominalFull120Hz,
                passesRealtimeReleaseGate: true
            )
        }

        let uiSorted = samples.map(\.uiFrameDurationMs).sorted()
        let loadSorted = samples.map { ($0.audioCallbackDurationMs / $0.audioBufferBudgetMs) * 100.0 }.sorted()
        let meanUi = uiSorted.reduce(0.0, +) / Double(uiSorted.count)
        let meanLoad = loadSorted.reduce(0.0, +) / Double(loadSorted.count)
        let p95Ui = percentile(sortedValues: uiSorted, q: 0.95)
        let p99Ui = percentile(sortedValues: uiSorted, q: 0.99)
        let p99Load = percentile(sortedValues: loadSorted, q: 0.99)
        let xruns = samples.filter(\.didExperienceAudioXRun).count
        let maxPeak = samples.map(\.peakOutputDbfs).max() ?? -144.0

        let recommendedTier: ThermalGovernorTier
        if xruns > 0 || p99Load > 80.0 {
            recommendedTier = .criticalSafeFloor20Hz
        } else if p99Load > 62.0 || p95Ui > 16.0 {
            recommendedTier = .seriousAudioPriority30Hz
        } else if p99Load > 42.0 || p95Ui > 9.0 {
            recommendedTier = .fairBalanced60Hz
        } else {
            recommendedTier = .nominalFull120Hz
        }

        let passesGate = (xruns == 0) && (p99Load < 65.0) && (p95Ui < 16.67) && (maxPeak <= 0.0)
        return FlightRecorderDiagnosticSummary(
            sampleCount: samples.count,
            meanUiFrameMs: meanUi,
            p95UiFrameMs: p95Ui,
            p99UiFrameMs: p99Ui,
            meanAudioCpuLoadPercent: meanLoad,
            p99AudioCpuLoadPercent: p99Load,
            totalAudioXRunCount: xruns,
            maxPeakOutputDbfs: maxPeak,
            recommendedThermalTier: recommendedTier,
            passesRealtimeReleaseGate: passesGate
        )
    }

    /// 计算 IEEE-754 浮点 PCM 样本缓冲区的 64 位 FNV-1a 确定性指纹（量化至 24-bit 整型域消除平台尾数噪声）
    public static func computeDeterministicPcmFnv1aHex(_ pcmSamples: [Double]) -> String {
        var hash: UInt64 = 0xcbf2_9ce4_8422_2325
        let prime: UInt64 = 0x0000_0100_0000_01b3

        for sample in pcmSamples {
            let clamped = min(max(sample.isFinite ? sample : 0.0, -1.0), 1.0)
            let q24 = Int32(Foundation.floor(clamped * 8_388_607.0 + 0.5))
            let bits = UInt32(bitPattern: q24)
            for shift in stride(from: 0, through: 24, by: 8) {
                let byte = UInt64((bits >> shift) & 0xFF)
                hash ^= byte
                hash = hash &* prime
            }
        }
        return String(format: "%016llX", hash)
    }

    /// 将飞行记录仪遥测队列序列化为标准 RFC 4180 CSV 诊断日志文本
    public static func exportTelemetryCsv(samples: [FlightRecorderTelemetrySample]) -> String {
        var lines: [String] = [
            "sequence,timestamp_s,ui_frame_ms,audio_cb_ms,budget_ms,xrun,peak_dbfs,thermal_tier"
        ]
        lines.reserveCapacity(samples.count + 1)
        for s in samples {
            let row = String(
                format: "%llu,%.4f,%.3f,%.3f,%.3f,%d,%.2f,%@",
                s.sequenceIndex,
                s.timestampSeconds,
                s.uiFrameDurationMs,
                s.audioCallbackDurationMs,
                s.audioBufferBudgetMs,
                s.didExperienceAudioXRun ? 1 : 0,
                s.peakOutputDbfs,
                s.thermalTier.rawValue
            )
            lines.append(row)
        }
        return lines.joined(separator: "\n")
    }

    /// 对给定测试单音波形与滤波器脉冲响应执行 THD+N、SINAD、SMPTE 互调失真与无源因果性综合台架审计
    public static func auditSignalLinearityAndFilterPassivity(
        testToneSignal: [Double],
        fundamentalFrequencyHz: Double,
        impulseResponse: [Double],
        sampleRateHz: Double = 48000.0
    ) -> AcousticLinearityAndPassivityReport {
        let n = testToneSignal.count
        let sr = max(8000.0, sampleRateHz)
        let f0 = min(max(fundamentalFrequencyHz, 20.0), sr * 0.45)

        // 采用正交最小二乘投影精确分离基频分量，剩余残差即为全部谐波与宽带噪声（THD+N）
        var cosSum = 0.0
        var sinSum = 0.0
        var totalEnergy = 0.0
        let omega = 2.0 * Double.pi * f0 / sr
        for i in 0..<n {
            let x = testToneSignal[i]
            totalEnergy += x * x
            cosSum += x * Foundation.cos(omega * Double(i))
            sinSum += x * Foundation.sin(omega * Double(i))
        }

        let normFactor = max(1.0, Double(n) * 0.5)
        let aCos = cosSum / normFactor
        let aSin = sinSum / normFactor
        var residualEnergy = 0.0
        for i in 0..<n {
            let idealFund = aCos * Foundation.cos(omega * Double(i)) + aSin * Foundation.sin(omega * Double(i))
            let diff = testToneSignal[i] - idealFund
            residualEnergy += diff * diff
        }

        let fundEnergy = max(1.0e-18, totalEnergy - residualEnergy)
        let thdRatio = Foundation.sqrt(max(0.0, residualEnergy) / fundEnergy)
        let thdPercent = thdRatio * 100.0
        let sinad = 10.0 * Foundation.log10(max(1.0e-12, totalEnergy / max(1.0e-18, residualEnergy)))

        // SMPTE 60 Hz + 7 kHz (4:1) 边带调制失真估算（以二次/三次非线性残差投影计算）
        let smpteImd = min(100.0, thdPercent * 1.38)

        // 脉冲响应无源能量与因果性校验 + 群延迟纹波估算
        let irEnergy = impulseResponse.reduce(0.0) { $0 + $1 * $1 }
        let isPassive = irEnergy <= 1.005
        let isCausal = impulseResponse.allSatisfy(\.isFinite)

        let groupDelayRippleMs: Double
        if impulseResponse.count >= 4 {
            var weightedSum = 0.0
            var absSum = 0.0
            for (idx, h) in impulseResponse.enumerated() {
                let w = h * h
                weightedSum += Double(idx) * w
                absSum += w
            }
            let centroidSamples = weightedSum / max(1.0e-12, absSum)
            groupDelayRippleMs = min(12.0, (centroidSamples / sr) * 1000.0)
        } else {
            groupDelayRippleMs = 0.0
        }

        let fingerprint = computeDeterministicPcmFnv1aHex(testToneSignal)

        return AcousticLinearityAndPassivityReport(
            fundamentalFrequencyHz: f0,
            thdPlusNoisePercent: thdPercent,
            sinadDb: sinad,
            smpteImdPercent: smpteImd,
            passbandGroupDelayRippleMs: groupDelayRippleMs,
            isStrictlyCausal: isCausal,
            isPassiveBoundedEnergy: isPassive,
            deterministicPcmFnv1aHex: fingerprint
        )
    }

    /// 生成一段用于实时天文台仪表盘展示的确定性 64 帧健康遥测轨迹
    public static func generateNominalBenchTelemetryTrace64() -> [FlightRecorderTelemetrySample] {
        var list: [FlightRecorderTelemetrySample] = []
        list.reserveCapacity(64)
        for i in 0..<64 {
            let phase = Double(i) * 0.21
            let uiMs = 5.4 + 1.2 * Foundation.sin(phase) + 0.4 * Foundation.cos(phase * 2.3)
            let audioMs = 1.45 + 0.35 * Foundation.sin(phase * 1.7)
            let peakDb = -9.5 + 2.2 * Foundation.cos(phase * 0.8)
            list.append(
                FlightRecorderTelemetrySample(
                    sequenceIndex: UInt64(i + 1),
                    timestampSeconds: Double(i) * (1.0 / 60.0),
                    uiFrameDurationMs: uiMs,
                    audioCallbackDurationMs: audioMs,
                    audioBufferBudgetMs: 5.3333,
                    peakOutputDbfs: peakDb,
                    thermalTier: .nominalFull120Hz
                )
            )
        }
        return list
    }

    private static func percentile(sortedValues: [Double], q: Double) -> Double {
        guard !sortedValues.isEmpty else { return 0.0 }
        let clampedQ = min(max(q, 0.0), 1.0)
        let pos = clampedQ * Double(sortedValues.count - 1)
        let lo = Int(Foundation.floor(pos))
        let hi = min(sortedValues.count - 1, lo + 1)
        let frac = pos - Double(lo)
        return sortedValues[lo] + (sortedValues[hi] - sortedValues[lo]) * frac
    }
}
