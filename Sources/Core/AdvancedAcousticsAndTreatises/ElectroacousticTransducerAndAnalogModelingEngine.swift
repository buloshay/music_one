import Foundation

/// 【职责说明】：标识扬声器箱体调谐拓扑（密闭式巴特沃斯/贝塞尔箱体、倒相式亥姆霍兹反射箱与被动辐射器声学箱）。
/// 【设计模式】：扬声器箱体拓扑策略枚举（Loudspeaker Alignment Topology）。
/// 【设计原则】：遵循开闭原则（OCP）与 Swift 6 `Sendable` 不可变值语义。
public enum LoudspeakerEnclosureAlignment: String, CaseIterable, Identifiable, Sendable {
    /// 密闭式无限障板/空气弹簧箱体（12 dB/oct 滚降，瞬态群延迟极低）
    case sealedAcousticSuspension = "Sealed Acoustic Suspension"
    /// 倒相式亥姆霍兹开口箱（24 dB/oct 滚降，低频下潜延伸）
    case ventedBassReflexHelmholtz = "Vented Bass-Reflex (QB3/B4)"
    /// 临界阻尼贝塞尔箱体（Qtc = 0.577，零振铃阶跃响应）
    case besselTransientOptimal = "Bessel Transient Optimal"

    /// 唯一稳定标识符
    public var id: String { rawValue }
}

/// 【职责说明】：描述单只动圈扬声器单元的完整 Thiele-Small 机电参数档案（谐振频率 Fs、总品质因数 Qts、等效顺性容积 Vas、振膜有效面积 Sd、最大线性冲程 Xmax）。
/// 【设计模式】：不可变扬声器换能器参数记录（Immutable Thiele-Small Driver Entry）。
/// 【设计原则】：遵循国际单位制计量规范，所有参数严格大于零以保证开方与对数运算安全。
public struct ThieleSmallDriverEntry: Identifiable, Sendable {
    /// 换能器档案编号（DRV-01 .. DRV-12）
    public let id: String
    /// 监听或经典单元型号英文名
    public let driverTitle: String
    /// 自由空气谐振频率 Fs（Hz）
    public let freeAirResonanceFsHz: Double
    /// 总机电品质因数 Qts（机械 Qms 与电气 Qes 并联）
    public let totalQts: Double
    /// 电气品质因数 Qes
    public let electricalQes: Double
    /// 等效空气顺性容积 Vas（升，Liters）
    public let equivalentVolumeVasLiters: Double
    /// 振膜有效辐射面积 Sd（cm^2）
    public let effectivePistonAreaSdCm2: Double
    /// 单向最大线性冲程 Xmax（mm）
    public let linearExcursionXmaxMm: Double
    /// 标称音圈直流电阻 Re（欧姆）
    public let voiceCoilResistanceReOhm: Double
    /// 推荐箱体净容积 Vb（升）
    public let recommendedBoxVolumeLiters: Double
    /// 纯英文工程特色说明
    public let engineeringNote: String

    /// 构造单只 Thiele-Small 扬声器换能器记录
    public init(
        id: String,
        driverTitle: String,
        freeAirResonanceFsHz: Double,
        totalQts: Double,
        electricalQes: Double,
        equivalentVolumeVasLiters: Double,
        effectivePistonAreaSdCm2: Double,
        linearExcursionXmaxMm: Double,
        voiceCoilResistanceReOhm: Double,
        recommendedBoxVolumeLiters: Double,
        engineeringNote: String
    ) {
        self.id = id
        self.driverTitle = driverTitle
        self.freeAirResonanceFsHz = freeAirResonanceFsHz
        self.totalQts = totalQts
        self.electricalQes = electricalQes
        self.equivalentVolumeVasLiters = equivalentVolumeVasLiters
        self.effectivePistonAreaSdCm2 = effectivePistonAreaSdCm2
        self.linearExcursionXmaxMm = linearExcursionXmaxMm
        self.voiceCoilResistanceReOhm = voiceCoilResistanceReOhm
        self.recommendedBoxVolumeLiters = recommendedBoxVolumeLiters
        self.engineeringNote = engineeringNote
    }
}

/// 【职责说明】：汇总 Thiele-Small 箱体调谐求解结果，包含系统品质因数 Qtc、-3 dB 下限频率 F3、倒相管物理长度、位移受限最大声压级与 32 频点频响曲线。
/// 【设计模式】：扬声器箱体求解快照（Immutable Enclosure Alignment Report）。
/// 【设计原则】：保持纯不可变值结构体，隔离声学计算与界面绘制。
public struct ThieleSmallAlignmentReport: Sendable {
    /// 换能器档案编号
    public let driverID: String
    /// 选用的箱体调谐拓扑
    public let alignment: LoudspeakerEnclosureAlignment
    /// 实际求解箱体净容积 Vb（升）
    public let boxVolumeLiters: Double
    /// 顺性比 alpha = Vas / Vb
    public let complianceRatioAlpha: Double
    /// 密闭系统谐振频率 Fc（Hz）
    public let closedSystemFcHz: Double
    /// 密闭系统总品质因数 Qtc
    public let closedSystemQtc: Double
    /// 倒相箱调谐频率 Fb（Hz，密闭箱为 0）
    public let ventedTuningFbHz: Double
    /// 倒相管计算长度（cm，以 6.8 cm 内径圆管计算）
    public let portLengthCm: Double
    /// 系统 -3 dB 低频下限截止频率 F3（Hz）
    public let minus3dBCutoffF3Hz: Double
    /// 50 Hz 处受 Xmax 冲程限制的最大不失真声压级（dB SPL @ 1m）
    public let maxLinearSplAt50HzDb: Double
    /// 32 频点对数频响曲线（20 Hz .. 2000 Hz，相对通带 0 dB）
    public let responseCurveDb32: [Double]

    /// 构造 Thiele-Small 箱体求解报告
    public init(
        driverID: String,
        alignment: LoudspeakerEnclosureAlignment,
        boxVolumeLiters: Double,
        complianceRatioAlpha: Double,
        closedSystemFcHz: Double,
        closedSystemQtc: Double,
        ventedTuningFbHz: Double,
        portLengthCm: Double,
        minus3dBCutoffF3Hz: Double,
        maxLinearSplAt50HzDb: Double,
        responseCurveDb32: [Double]
    ) {
        self.driverID = driverID
        self.alignment = alignment
        self.boxVolumeLiters = boxVolumeLiters
        self.complianceRatioAlpha = complianceRatioAlpha
        self.closedSystemFcHz = closedSystemFcHz
        self.closedSystemQtc = closedSystemQtc
        self.ventedTuningFbHz = ventedTuningFbHz
        self.portLengthCm = portLengthCm
        self.minus3dBCutoffF3Hz = minus3dBCutoffF3Hz
        self.maxLinearSplAt50HzDb = maxLinearSplAt50HzDb
        self.responseCurveDb32 = responseCurveDb32
    }
}

/// 【职责说明】：描述 Jiles-Atherton 磁带磁滞回线采样点（磁场强度 H 与磁感应强度 B），用于可视化开盘机磁带饱和与偏磁特性。
/// 【设计模式】：磁滞回线坐标值对象（Magnetic Hysteresis Point）。
/// 【设计原则】：保持轻量不可变值语义。
public struct MagneticHysteresisLoopPoint: Sendable {
    /// 归一化激励磁场 H（-1..+1）
    public let fieldH: Double
    /// 归一化磁通密度 B（-1..+1）
    public let fluxDensityB: Double

    /// 构造磁滞回线采样点
    public init(fieldH: Double, fluxDensityB: Double) {
        self.fieldH = fieldH
        self.fluxDensityB = fluxDensityB
    }
}

/// 【职责说明】：汇总开盘磁带磁滞回线、磁头低频凸起（Head Bump）、螺旋弹簧混响色散群延迟、BBD 桶链时钟混叠与 Koren 12AX7 三极管饱和失真联合报告。
/// 【设计模式】：复古模拟电路与换能器综合求解快照（Analog Hardware Modeling Report）。
/// 【设计原则】：遵循单一职责原则（SRP），将非线性物理方程求解结果一次性打包输出。
public struct AnalogTapeSpringAndTubeReport: Sendable {
    /// 开盘机带速（ips，7.5 / 15 / 30）
    public let tapeSpeedIps: Double
    /// 磁头缝隙低频凸起中心频率（Hz，带速 15 ips 典型 65 Hz）
    public let tapeHeadBumpHz: Double
    /// 磁带高频自退磁 -3 dB 滚降频率（Hz）
    public let tapeHighFreqRolloffHz: Double
    /// 64 点 Jiles-Atherton 闭合磁滞回线轨迹
    public let hysteresisLoop64: [MagneticHysteresisLoopPoint]
    /// 磁带奇次三次谐波（H3）失真百分比（%）
    public let tapeThirdHarmonicPercent: Double
    /// 螺旋弹簧混响色散截止频率 fc（Hz，典型 3200..4600 Hz）
    public let springDispersionCutoffHz: Double
    /// 16 频点弹簧混响群延迟曲线（毫秒，200 Hz .. 3500 Hz，呈现高频延迟拉长的经典“Boing”啁啾）
    public let springGroupDelayMs16: [Double]
    /// BBD 桶链芯片（如 4096 级 MN3005）延迟时间（毫秒）与奈奎斯特时钟混叠阈值（Hz）
    public let bbdDelayMs: Double
    /// BBD 时钟频率一半对应的抗混叠奈奎斯特截止频率（Hz）
    public let bbdNyquistCeilingHz: Double
    /// Koren 12AX7 三极管静态屏极电流（mA）
    public let triodeQuiescentPlateCurrentMa: Double
    /// 三极管偶次二次谐波温暖度占比（H2 / (H2 + H3)）
    public let triodeEvenHarmonicWarmthRatio: Double
    /// 32 点三极管网格电压至输出电压非对称传输特性曲线
    public let triodeTransferCurve32: [Double]

    /// 构造模拟磁带、弹簧混响与电子管综合建模报告
    public init(
        tapeSpeedIps: Double,
        tapeHeadBumpHz: Double,
        tapeHighFreqRolloffHz: Double,
        hysteresisLoop64: [MagneticHysteresisLoopPoint],
        tapeThirdHarmonicPercent: Double,
        springDispersionCutoffHz: Double,
        springGroupDelayMs16: [Double],
        bbdDelayMs: Double,
        bbdNyquistCeilingHz: Double,
        triodeQuiescentPlateCurrentMa: Double,
        triodeEvenHarmonicWarmthRatio: Double,
        triodeTransferCurve32: [Double]
    ) {
        self.tapeSpeedIps = tapeSpeedIps
        self.tapeHeadBumpHz = tapeHeadBumpHz
        self.tapeHighFreqRolloffHz = tapeHighFreqRolloffHz
        self.hysteresisLoop64 = hysteresisLoop64
        self.tapeThirdHarmonicPercent = tapeThirdHarmonicPercent
        self.springDispersionCutoffHz = springDispersionCutoffHz
        self.springGroupDelayMs16 = springGroupDelayMs16
        self.bbdDelayMs = bbdDelayMs
        self.bbdNyquistCeilingHz = bbdNyquistCeilingHz
        self.triodeQuiescentPlateCurrentMa = triodeQuiescentPlateCurrentMa
        self.triodeEvenHarmonicWarmthRatio = triodeEvenHarmonicWarmthRatio
        self.triodeTransferCurve32 = triodeTransferCurve32
    }
}

/// 【职责说明】：提供 12 只经典监听与声学换能器档案、Thiele-Small 密闭/倒相箱体物理求解器、Jiles-Atherton 磁带磁滞模拟、螺旋弹簧色散群延迟与 Koren 12AX7 电子管非线性模型。
/// 【设计模式】：电声换能器与模拟硬件物理建模门面（Electroacoustic & Analog Modeling Facade）。
/// 【设计原则】：遵循单一职责原则（SRP）与无状态确定性求解规范，所有数值分支均具备上下界夹紧保护。
public enum ElectroacousticTransducerAndAnalogModelingEngine {
    /// 12 只经典动圈扬声器换能器 Thiele-Small 档案（DRV-01 .. DRV-12）
    public static let all12ReferenceDrivers: [ThieleSmallDriverEntry] = [
        ThieleSmallDriverEntry(
            id: "DRV-01",
            driverTitle: "NS-10M White Pulp 7-Inch",
            freeAirResonanceFsHz: 52.0,
            totalQts: 0.44,
            electricalQes: 0.49,
            equivalentVolumeVasLiters: 24.0,
            effectivePistonAreaSdCm2: 148.0,
            linearExcursionXmaxMm: 3.5,
            voiceCoilResistanceReOhm: 6.4,
            recommendedBoxVolumeLiters: 10.4,
            engineeringNote: "Classic sealed nearfield benchmark prized for rapid time-domain decay and revealing midrange."
        ),
        ThieleSmallDriverEntry(
            id: "DRV-02",
            driverTitle: "LS3/5a Bextrene 5-Inch BBC",
            freeAirResonanceFsHz: 56.0,
            totalQts: 0.48,
            electricalQes: 0.54,
            equivalentVolumeVasLiters: 13.5,
            effectivePistonAreaSdCm2: 88.0,
            linearExcursionXmaxMm: 3.0,
            voiceCoilResistanceReOhm: 11.2,
            recommendedBoxVolumeLiters: 5.2,
            engineeringNote: "BBC broadcast reference sealed monitor with subtle 120 Hz upper-bass warmth bump."
        ),
        ThieleSmallDriverEntry(
            id: "DRV-03",
            driverTitle: "15-Inch Alnico Dual-Concentric",
            freeAirResonanceFsHz: 28.0,
            totalQts: 0.31,
            electricalQes: 0.34,
            equivalentVolumeVasLiters: 295.0,
            effectivePistonAreaSdCm2: 855.0,
            linearExcursionXmaxMm: 6.5,
            voiceCoilResistanceReOhm: 5.8,
            recommendedBoxVolumeLiters: 185.0,
            engineeringNote: "Large-format mastering coaxial driver delivering effortless low-distortion transient impact."
        ),
        ThieleSmallDriverEntry(
            id: "DRV-04",
            driverTitle: "12-Inch Paper Accordion Woofer",
            freeAirResonanceFsHz: 32.0,
            totalQts: 0.35,
            electricalQes: 0.39,
            equivalentVolumeVasLiters: 168.0,
            effectivePistonAreaSdCm2: 530.0,
            linearExcursionXmaxMm: 7.2,
            voiceCoilResistanceReOhm: 5.5,
            recommendedBoxVolumeLiters: 88.0,
            engineeringNote: "High-efficiency pleated-surround studio woofer engineered for vented QB3 alignment."
        ),
        ThieleSmallDriverEntry(
            id: "DRV-05",
            driverTitle: "8-Inch Woven Kevlar Reference",
            freeAirResonanceFsHz: 34.0,
            totalQts: 0.36,
            electricalQes: 0.40,
            equivalentVolumeVasLiters: 54.0,
            effectivePistonAreaSdCm2: 220.0,
            linearExcursionXmaxMm: 6.0,
            voiceCoilResistanceReOhm: 5.9,
            recommendedBoxVolumeLiters: 32.0,
            engineeringNote: "Stiff composite cone suppressing breakup modes above 2.2 kHz for crisp vocal imaging."
        ),
        ThieleSmallDriverEntry(
            id: "DRV-06",
            driverTitle: "10-Inch Acoustic Suspension Classic",
            freeAirResonanceFsHz: 22.0,
            totalQts: 0.41,
            electricalQes: 0.46,
            equivalentVolumeVasLiters: 145.0,
            effectivePistonAreaSdCm2: 346.0,
            linearExcursionXmaxMm: 9.5,
            voiceCoilResistanceReOhm: 3.4,
            recommendedBoxVolumeLiters: 48.0,
            engineeringNote: "Villchur acoustic-suspension archetype relying on trapped cabinet air stiffness for linearity."
        ),
        ThieleSmallDriverEntry(
            id: "DRV-07",
            driverTitle: "18-Inch Infrasonic Organ Sub",
            freeAirResonanceFsHz: 19.0,
            totalQts: 0.33,
            electricalQes: 0.36,
            equivalentVolumeVasLiters: 460.0,
            effectivePistonAreaSdCm2: 1210.0,
            linearExcursionXmaxMm: 14.0,
            voiceCoilResistanceReOhm: 5.2,
            recommendedBoxVolumeLiters: 280.0,
            engineeringNote: "Concert-hall pedal-pipe subwoofer capable of clean 16 Hz 32-foot organ fundamental reproduction."
        ),
        ThieleSmallDriverEntry(
            id: "DRV-08",
            driverTitle: "6.5-Inch Sliced-Paper Scandinavian",
            freeAirResonanceFsHz: 37.0,
            totalQts: 0.34,
            electricalQes: 0.38,
            equivalentVolumeVasLiters: 31.0,
            effectivePistonAreaSdCm2: 136.0,
            linearExcursionXmaxMm: 6.5,
            voiceCoilResistanceReOhm: 5.7,
            recommendedBoxVolumeLiters: 18.0,
            engineeringNote: "Radial damping slits eliminate standing waves across the cone membrane."
        ),
        ThieleSmallDriverEntry(
            id: "DRV-09",
            driverTitle: "12-Inch Vintage Alnico Guitar Cone",
            freeAirResonanceFsHz: 75.0,
            totalQts: 0.72,
            electricalQes: 0.80,
            equivalentVolumeVasLiters: 58.0,
            effectivePistonAreaSdCm2: 510.0,
            linearExcursionXmaxMm: 2.2,
            voiceCoilResistanceReOhm: 6.8,
            recommendedBoxVolumeLiters: 65.0,
            engineeringNote: "High-Qts open-back guitar transducer prized for chimey edge-of-breakup cone cry."
        ),
        ThieleSmallDriverEntry(
            id: "DRV-10",
            driverTitle: "5.25-Inch Aluminum Die-Cast Nearfield",
            freeAirResonanceFsHz: 48.0,
            totalQts: 0.38,
            electricalQes: 0.43,
            equivalentVolumeVasLiters: 12.2,
            effectivePistonAreaSdCm2: 95.0,
            linearExcursionXmaxMm: 5.0,
            voiceCoilResistanceReOhm: 6.0,
            recommendedBoxVolumeLiters: 7.5,
            engineeringNote: "Compact desktop studio monitor woofer with low-turbulence curved bass-reflex port."
        ),
        ThieleSmallDriverEntry(
            id: "DRV-11",
            driverTitle: "10-Inch Carbon-Nomex Mastering Midbass",
            freeAirResonanceFsHz: 29.0,
            totalQts: 0.29,
            electricalQes: 0.32,
            equivalentVolumeVasLiters: 110.0,
            effectivePistonAreaSdCm2: 350.0,
            linearExcursionXmaxMm: 8.0,
            voiceCoilResistanceReOhm: 5.6,
            recommendedBoxVolumeLiters: 52.0,
            engineeringNote: "Ultra-low Qts motor with copper Faraday shorting rings minimizing inductance modulation."
        ),
        ThieleSmallDriverEntry(
            id: "DRV-12",
            driverTitle: "4-Inch Full-Range Horological Desk",
            freeAirResonanceFsHz: 68.0,
            totalQts: 0.52,
            electricalQes: 0.61,
            equivalentVolumeVasLiters: 4.8,
            effectivePistonAreaSdCm2: 52.0,
            linearExcursionXmaxMm: 3.2,
            voiceCoilResistanceReOhm: 7.1,
            recommendedBoxVolumeLiters: 3.4,
            engineeringNote: "Single-point-source bamboo-fiber driver eliminating crossover phase shifts."
        )
    ]

    /// 求解指定扬声器单元在给定箱体容积与拓扑下的 Thiele-Small 机电声学响应
    public static func solveThieleSmallAlignment(
        driver: ThieleSmallDriverEntry,
        alignment: LoudspeakerEnclosureAlignment,
        overrideBoxVolumeLiters: Double? = nil
    ) -> ThieleSmallAlignmentReport {
        let vb: Double
        if let customVb = overrideBoxVolumeLiters {
            vb = min(600.0, max(1.5, customVb))
        } else if alignment == .besselTransientOptimal {
            // 求解使 Qtc = 0.57735 的贝塞尔容积
            let targetQtc = 0.57735
            if driver.totalQts < targetQtc {
                let alphaBessel = pow(targetQtc / max(0.1, driver.totalQts), 2.0) - 1.0
                vb = min(600.0, max(2.0, driver.equivalentVolumeVasLiters / max(0.15, alphaBessel)))
            } else {
                vb = driver.recommendedBoxVolumeLiters * 1.6
            }
        } else {
            vb = driver.recommendedBoxVolumeLiters
        }

        let alpha = driver.equivalentVolumeVasLiters / max(1.0, vb)
        let closedFc = driver.freeAirResonanceFsHz * sqrt(1.0 + alpha)
        let closedQtc = driver.totalQts * sqrt(1.0 + alpha)

        var fbHz = 0.0
        var portLenCm = 0.0
        let f3Hz: Double

        switch alignment {
        case .sealedAcousticSuspension, .besselTransientOptimal:
            let qSq = closedQtc * closedQtc
            let term = (1.0 / (2.0 * max(0.05, qSq))) - 1.0
            let radicand = term * term + 1.0
            let ratioF3 = sqrt(max(0.05, term + sqrt(radicand)))
            f3Hz = closedFc * ratioF3
        case .ventedBassReflexHelmholtz:
            // Keele 倒相箱近似公式：Fb = (Vas / Vb)^0.31 * Fs
            fbHz = driver.freeAirResonanceFsHz * pow(max(0.2, alpha), 0.31)
            f3Hz = driver.freeAirResonanceFsHz * pow(max(0.2, alpha), 0.44)
            // 以 6.8 cm 内径圆管计算亥姆霍兹倒相管长度 L = (23562.5 * D^2) / (Vb * Fb^2) - 0.732 * D
            let portDiaCm = 6.8
            let rawLen = (23562.5 * portDiaCm * portDiaCm) / max(100.0, vb * fbHz * fbHz) - 0.732 * portDiaCm
            portLenCm = min(65.0, max(4.0, rawLen))
        }

        // 50 Hz 处受 Xmax 位移限制的最大线性声压级（自由场半空间公式）
        let vdCubicMeters = (driver.effectivePistonAreaSdCm2 * 1e-4) * (driver.linearExcursionXmaxMm * 1e-3)
        let refFreq = 50.0
        let acousticPowerWatts = 4.0 * pow(Double.pi, 3.0) * 1.204 * pow(refFreq, 4.0) * vdCubicMeters * vdCubicMeters / 343.0
        let maxSpl50 = min(132.0, max(72.0, 112.0 + 10.0 * log10(max(1e-8, acousticPowerWatts))))

        // 生成 32 频点对数频响（20 Hz .. 2000 Hz）
        var curve32: [Double] = []
        curve32.reserveCapacity(32)
        for i in 0..<32 {
            let frac = Double(i) / 31.0
            let freq = 20.0 * pow(2000.0 / 20.0, frac)
            let magSq: Double
            switch alignment {
            case .sealedAcousticSuspension, .besselTransientOptimal:
                let r = freq / max(1.0, closedFc)
                let r2 = r * r
                let denom = pow(1.0 - r2, 2.0) + (r2 / max(0.04, closedQtc * closedQtc))
                magSq = (r2 * r2) / max(1e-6, denom)
            case .ventedBassReflexHelmholtz:
                // 四阶高通倒相声学传递函数近似
                let fn = freq / max(1.0, driver.freeAirResonanceFsHz)
                let h = fbHz / max(1.0, driver.freeAirResonanceFsHz)
                let ql = 7.0
                let a1 = (1.0 / ql) + (h / max(0.15, driver.totalQts))
                let a2 = 1.0 + alpha + h * h + (h / (ql * max(0.15, driver.totalQts)))
                let a3 = (h * h / max(0.15, driver.totalQts)) + (h / ql)
                let a4 = h * h
                let re = pow(fn, 4.0) - a2 * fn * fn + a4
                let im = a3 * fn - a1 * pow(fn, 3.0)
                magSq = pow(fn, 8.0) / max(1e-6, re * re + im * im)
            }
            let db = max(-36.0, min(8.0, 10.0 * log10(max(1e-6, magSq))))
            curve32.append(db)
        }

        return ThieleSmallAlignmentReport(
            driverID: driver.id,
            alignment: alignment,
            boxVolumeLiters: vb,
            complianceRatioAlpha: alpha,
            closedSystemFcHz: closedFc,
            closedSystemQtc: closedQtc,
            ventedTuningFbHz: fbHz,
            portLengthCm: portLenCm,
            minus3dBCutoffF3Hz: f3Hz,
            maxLinearSplAt50HzDb: maxSpl50,
            responseCurveDb32: curve32
        )
    }

    /// 求解模拟磁带 Jiles-Atherton 磁滞回线、螺旋弹簧色散群延迟、BBD 时钟混叠与 Koren 12AX7 三极管曲线
    public static func analyzeAnalogTapeSpringAndTube(
        tapeSpeedIps: Double = 15.0,
        tapeDriveFluxNormalized: Double = 0.72,
        springWireRadiusMm: Double = 0.28,
        bbdClockKhz: Double = 42.0,
        triodePlateSupplyVolts: Double = 250.0
    ) -> AnalogTapeSpringAndTubeReport {
        let speed = min(30.0, max(3.75, tapeSpeedIps))
        let drive = min(1.35, max(0.15, tapeDriveFluxNormalized))
        let wireR = min(0.55, max(0.15, springWireRadiusMm))
        let bbdClock = min(120.0, max(12.0, bbdClockKhz))
        let vSupply = min(350.0, max(120.0, triodePlateSupplyVolts))

        // 磁头低频凸起随带速线性上移（7.5 ips -> ~34 Hz, 15 ips -> ~68 Hz, 30 ips -> ~135 Hz）
        let headBumpHz = 4.5 * speed
        let hfRolloffHz = min(24000.0, 1250.0 * speed + 3500.0)

        // Jiles-Atherton 准静态磁滞回线：采用 Langevin 不可逆磁化近似合成 64 点闭合回线
        let coerciveHc = 0.24
        var loop64: [MagneticHysteresisLoopPoint] = []
        loop64.reserveCapacity(64)
        for i in 0..<64 {
            let phase = (2.0 * Double.pi * Double(i)) / 64.0
            let h = drive * sin(phase)
            let dhSign = cos(phase) >= 0.0 ? 1.0 : -1.0
            let effectiveH = h - dhSign * coerciveHc * (0.65 + 0.35 * drive)
            let b = tanh(2.15 * effectiveH)
            loop64.append(MagneticHysteresisLoopPoint(fieldH: h / max(1.0, drive), fluxDensityB: b))
        }
        // 对称磁滞主导奇次三次谐波失真（典型 +3 dB 磁通时约 1.8%..3.2%）
        let tapeH3Pct = min(12.0, 0.25 + 2.4 * pow(drive, 2.6))

        // 螺旋弹簧混响色散截止频率 fc 与 16 频点群延迟曲线（Parker 2010 螺旋波导模型）
        let springFcHz = min(5600.0, max(2200.0, 3850.0 * (wireR / 0.28)))
        var groupDelayMs16: [Double] = []
        groupDelayMs16.reserveCapacity(16)
        let baseDelayMs = 34.0
        for idx in 0..<16 {
            let frac = Double(idx) / 15.0
            let freq = 200.0 + frac * (springFcHz * 0.90 - 200.0)
            let ratio = min(0.94, freq / max(500.0, springFcHz))
            // 接近色散截止频率时，群速度趋近零，群延迟急剧拉长形成经典金属弹簧“Boing”啁啾
            let delayMs = baseDelayMs / sqrt(max(0.08, 1.0 - ratio * ratio))
            groupDelayMs16.append(delayMs)
        }

        // BBD 4096 级桶链（MN3005）：延迟 T = N / (2 * f_clk)，奈奎斯特混叠上限 f_clk / 2
        let bbdDelayMs = 4096.0 / (2.0 * bbdClock)
        let bbdNyquistHz = (bbdClock * 1000.0) * 0.5

        // Norman Koren 12AX7 三极管模型（mu = 100, Ex = 1.4, Kg1 = 1060, Kp = 600, Kvb = 300）
        let mu = 100.0
        let ex = 1.4
        let kg1 = 1060.0
        let kp = 600.0
        let kvb = 300.0
        let biasVg = -1.5

        func korenPlateCurrentMa(vg: Double, vp: Double) -> Double {
            let inner = kp * (1.0 / mu + vg / sqrt(kvb + vp * vp))
            let logTerm = inner > 20.0 ? inner : log(1.0 + exp(max(-30.0, inner)))
            let e1 = (vp / kp) * logTerm
            guard e1 > 0.0 else { return 0.0 }
            return (pow(e1, ex) / kg1) * 1000.0
        }

        let iqMa = korenPlateCurrentMa(vg: biasVg, vp: vSupply * 0.62)
        var transfer32: [Double] = []
        transfer32.reserveCapacity(32)
        for i in 0..<32 {
            let x = -1.0 + 2.0 * Double(i) / 31.0
            let vg = biasVg + x * 1.45
            let ip = korenPlateCurrentMa(vg: vg, vp: vSupply * 0.62)
            // 共阴极反相放大器输出归一化
            let vOutNorm = max(-1.0, min(1.0, (iqMa - ip) / max(0.5, iqMa * 1.15)))
            transfer32.append(vOutNorm)
        }

        // 评估三极管非对称度（正负半周绝对值差反映偶次二次谐波温暖度）
        let posPeak = abs(transfer32.last ?? 0.8)
        let negPeak = abs(transfer32.first ?? 0.6)
        let asymmetry = abs(posPeak - negPeak) / max(0.1, posPeak + negPeak)
        let warmthRatio = min(0.92, max(0.55, 0.62 + asymmetry * 1.25))

        return AnalogTapeSpringAndTubeReport(
            tapeSpeedIps: speed,
            tapeHeadBumpHz: headBumpHz,
            tapeHighFreqRolloffHz: hfRolloffHz,
            hysteresisLoop64: loop64,
            tapeThirdHarmonicPercent: tapeH3Pct,
            springDispersionCutoffHz: springFcHz,
            springGroupDelayMs16: groupDelayMs16,
            bbdDelayMs: bbdDelayMs,
            bbdNyquistCeilingHz: bbdNyquistHz,
            triodeQuiescentPlateCurrentMa: iqMa,
            triodeEvenHarmonicWarmthRatio: warmthRatio,
            triodeTransferCurve32: transfer32
        )
    }
}
