import Foundation

/// 【职责说明】定义西洋管弦乐与历史古管乐器的内膛几何轮廓与发声激励源分类。
/// 【设计模式】代数枚举模式（Algebraic Enum）。
/// 【设计原则】单一职责原则（SRP）：明确区分圆柱闭管（仅奇次谐波）、圆锥闭管（全整数谐波）、开管边棱与贝塞尔铜管号筒。
public enum WindInstrumentBoreAndExcitationType: String, CaseIterable, Sendable, Codable {
    /// 圆柱形单簧闭管（Clarinet，过吹十二度，低音区奇次谐波主导）。
    case cylindricalSingleReed
    /// 圆锥形双簧闭管（Oboe / Bassoon，过吹八度，全谐波丰富）。
    case conicalDoubleReed
    /// 圆锥形单簧闭管（Saxophone，大锥度强二次/三次泛音）。
    case conicalSingleReed
    /// 开管边棱气鸣长笛（Flute / Traverso，两端开放半波长共振）。
    case openCylindricalEdgeFlute
    /// 贝塞尔指数扩张铜管号筒（Trumpet / Horn / Tuba，嘴唇向外簧与号口截止频率）。
    case besselFlaredBrassHorn

    /// 英文可读内膛激励名称。
    public var displayName: String {
        switch self {
        case .cylindricalSingleReed:
            return "Cylindrical Single-Reed (12th Overblow)"
        case .conicalDoubleReed:
            return "Conical Double-Reed (Octave Overblow)"
        case .conicalSingleReed:
            return "Wide-Conical Single-Reed"
        case .openCylindricalEdgeFlute:
            return "Open-Open Edge-Blown Flute"
        case .besselFlaredBrassHorn:
            return "Bessel-Flared Brass Horn"
        }
    }
}

/// 【职责说明】封装历史著名管弦乐铜管、木管与古管乐器的声学内膛档案规格。
/// 【设计模式】不可变目录实体（Immutable Catalog Entry）。
/// 【设计原则】器乐计量保真原则：保留精确有效管长、最小喉径、号口直径、移调关系与 Benade 音孔截止频率。
public struct HistoricalWindInstrumentSpec: Identifiable, Sendable, Codable, Equatable {
    /// 乐器档案唯一代码。
    public let id: String
    /// 品牌与历史型号英文名称。
    public let makerAndModel: String
    /// 问世或定型年份。
    public let yearEstablished: Int
    /// 内膛与激励类型。
    public let boreType: WindInstrumentBoreAndExcitationType
    /// 调性移调标签（纯英文，例如 "Bb", "F", "C", "Eb"）。
    public let transpositionKey: String
    /// 全闭指法等效物理管长（毫米）。
    public let nominalTubeLengthMillimeters: Double
    /// 最小内膛直径（毫米）。
    public let minimumBoreDiameterMm: Double
    /// 喇叭口或末端内径（毫米）。
    public let bellOrExitDiameterMm: Double
    /// 音孔阵列或号口截止频率（赫兹，高于该频率声波直接辐射不再反射形成驻波）。
    public let acousticCutoffFrequencyHz: Double
    /// 典型演奏最低音频率（赫兹）。
    public let lowestPlayableHz: Double

    /// 初始化历史管乐器声学规格。
    public init(
        id: String,
        makerAndModel: String,
        yearEstablished: Int,
        boreType: WindInstrumentBoreAndExcitationType,
        transpositionKey: String,
        nominalTubeLengthMillimeters: Double,
        minimumBoreDiameterMm: Double,
        bellOrExitDiameterMm: Double,
        acousticCutoffFrequencyHz: Double,
        lowestPlayableHz: Double
    ) {
        self.id = id
        self.makerAndModel = makerAndModel
        self.yearEstablished = yearEstablished
        self.boreType = boreType
        self.transpositionKey = transpositionKey
        self.nominalTubeLengthMillimeters = nominalTubeLengthMillimeters
        self.minimumBoreDiameterMm = minimumBoreDiameterMm
        self.bellOrExitDiameterMm = bellOrExitDiameterMm
        self.acousticCutoffFrequencyHz = acousticCutoffFrequencyHz
        self.lowestPlayableHz = lowestPlayableHz
    }
}

/// 【职责说明】封装管乐器内膛在指定环境温度与呼出气湿度下的声速偏移、音高热漂移与 Benade 开放音孔晶格截止频率评估结果。
/// 【设计模式】物理求解结果对象（Physics Result DTO）。
/// 【设计原则】声学热力学严谨原则：分离管体热膨胀与管内湿热呼气声速增长对音高的净贡献。
public struct WindBoreThermalAndCutoffReport: Sendable, Codable, Equatable {
    /// 管内混合空气柱等效温度（摄氏度）。
    public let boreAirTemperatureCelsius: Double
    /// 考虑呼出气 CO2 与水蒸气后的管内等效声速（米/秒）。
    public let effectiveBoreSoundSpeedMps: Double
    /// 相对 20°C 基准调音温度的净音高漂移（音分）。
    public let thermalPitchDriftCents: Double
    /// 需要拔出调音管以校正回 440 Hz 的物理长度补偿（毫米）。
    public let requiredTuningSlidePullMm: Double
    /// 开放音孔阵列理论截止频率（赫兹）。
    public let openHoleLatticeCutoffHz: Double
    /// 第一过吹泛音与基频的理论比值（圆柱单簧管约 3.0，其余约 2.0）。
    public let nominalOverblowRatio: Double

    /// 初始化管乐器热漂移与截止频率报告。
    public init(
        boreAirTemperatureCelsius: Double,
        effectiveBoreSoundSpeedMps: Double,
        thermalPitchDriftCents: Double,
        requiredTuningSlidePullMm: Double,
        openHoleLatticeCutoffHz: Double,
        nominalOverblowRatio: Double
    ) {
        self.boreAirTemperatureCelsius = boreAirTemperatureCelsius
        self.effectiveBoreSoundSpeedMps = effectiveBoreSoundSpeedMps
        self.thermalPitchDriftCents = thermalPitchDriftCents
        self.requiredTuningSlidePullMm = requiredTuningSlidePullMm
        self.openHoleLatticeCutoffHz = openHoleLatticeCutoffHz
        self.nominalOverblowRatio = nominalOverblowRatio
    }
}

/// 【职责说明】历史管弦乐铜管、木管与双簧乐器内膛声学档案库及热漂移/音孔截止频率计算引擎。
/// 【设计模式】无状态领域计算引擎（Stateless Domain Engine）。
/// 【设计原则】声学文献保真原则：基于 Arthur Benade 音孔晶格理论与管内热湿空气声速方程。
public enum HistoricalBrassWoodwindAndDoubleReedBoreAtlas: Sendable {
    /// 16 件经典西洋管弦乐与历史古管乐器内膛规格目录。
    public static let allWindInstruments: [HistoricalWindInstrumentSpec] = [
        HistoricalWindInstrumentSpec(
            id: "wnd_boehm_1847_flute",
            makerAndModel: "Theobald Boehm 1847 Cylindrical Silver Flute",
            yearEstablished: 1847,
            boreType: .openCylindricalEdgeFlute,
            transpositionKey: "C",
            nominalTubeLengthMillimeters: 660.0,
            minimumBoreDiameterMm: 17.0,
            bellOrExitDiameterMm: 19.0,
            acousticCutoffFrequencyHz: 2100.0,
            lowestPlayableHz: 261.63
        ),
        HistoricalWindInstrumentSpec(
            id: "wnd_quantz_baroque_traverso",
            makerAndModel: "Quantz One-Key Boxwood Baroque Traverso",
            yearEstablished: 1752,
            boreType: .openCylindricalEdgeFlute,
            transpositionKey: "D",
            nominalTubeLengthMillimeters: 620.0,
            minimumBoreDiameterMm: 13.8,
            bellOrExitDiameterMm: 18.8,
            acousticCutoffFrequencyHz: 1450.0,
            lowestPlayableHz: 277.18
        ),
        HistoricalWindInstrumentSpec(
            id: "wnd_buffet_r13_clarinet",
            makerAndModel: "Buffet Crampon R13 Poly-Cylindrical Clarinet",
            yearEstablished: 1955,
            boreType: .cylindricalSingleReed,
            transpositionKey: "Bb",
            nominalTubeLengthMillimeters: 665.0,
            minimumBoreDiameterMm: 14.65,
            bellOrExitDiameterMm: 58.0,
            acousticCutoffFrequencyHz: 1520.0,
            lowestPlayableHz: 146.83
        ),
        HistoricalWindInstrumentSpec(
            id: "wnd_oehler_german_clarinet",
            makerAndModel: "Oskar Oehler German-System Clarinet",
            yearEstablished: 1905,
            boreType: .cylindricalSingleReed,
            transpositionKey: "Bb",
            nominalTubeLengthMillimeters: 670.0,
            minimumBoreDiameterMm: 14.9,
            bellOrExitDiameterMm: 55.0,
            acousticCutoffFrequencyHz: 1410.0,
            lowestPlayableHz: 146.83
        ),
        HistoricalWindInstrumentSpec(
            id: "wnd_selmer_bass_clarinet",
            makerAndModel: "Selmer Privilege Low-C Bass Clarinet",
            yearEstablished: 1930,
            boreType: .cylindricalSingleReed,
            transpositionKey: "Bb",
            nominalTubeLengthMillimeters: 1410.0,
            minimumBoreDiameterMm: 23.6,
            bellOrExitDiameterMm: 118.0,
            acousticCutoffFrequencyHz: 780.0,
            lowestPlayableHz: 58.27
        ),
        HistoricalWindInstrumentSpec(
            id: "wnd_loree_conservatoire_oboe",
            makerAndModel: "F. Loree Conservatoire Grenadilla Oboe",
            yearEstablished: 1881,
            boreType: .conicalDoubleReed,
            transpositionKey: "C",
            nominalTubeLengthMillimeters: 645.0,
            minimumBoreDiameterMm: 4.1,
            bellOrExitDiameterMm: 36.5,
            acousticCutoffFrequencyHz: 1380.0,
            lowestPlayableHz: 233.08
        ),
        HistoricalWindInstrumentSpec(
            id: "wnd_english_horn_cor_anglais",
            makerAndModel: "Loree Cor Anglais (Pear-Bell English Horn)",
            yearEstablished: 1885,
            boreType: .conicalDoubleReed,
            transpositionKey: "F",
            nominalTubeLengthMillimeters: 915.0,
            minimumBoreDiameterMm: 4.8,
            bellOrExitDiameterMm: 42.0,
            acousticCutoffFrequencyHz: 940.0,
            lowestPlayableHz: 164.81
        ),
        HistoricalWindInstrumentSpec(
            id: "wnd_heckel_bassoon",
            makerAndModel: "Wilhelm Heckel German-System Maple Bassoon",
            yearEstablished: 1879,
            boreType: .conicalDoubleReed,
            transpositionKey: "C",
            nominalTubeLengthMillimeters: 2540.0,
            minimumBoreDiameterMm: 4.2,
            bellOrExitDiameterMm: 39.0,
            acousticCutoffFrequencyHz: 460.0,
            lowestPlayableHz: 58.27
        ),
        HistoricalWindInstrumentSpec(
            id: "wnd_heckel_contrabassoon",
            makerAndModel: "Heckel Model Contrabassoon (16-Foot Bore)",
            yearEstablished: 1879,
            boreType: .conicalDoubleReed,
            transpositionKey: "C",
            nominalTubeLengthMillimeters: 5480.0,
            minimumBoreDiameterMm: 5.8,
            bellOrExitDiameterMm: 105.0,
            acousticCutoffFrequencyHz: 240.0,
            lowestPlayableHz: 29.14
        ),
        HistoricalWindInstrumentSpec(
            id: "wnd_sax_1846_alto",
            makerAndModel: "Adolphe Sax 1846 / Selmer Mark VI Alto Saxophone",
            yearEstablished: 1846,
            boreType: .conicalSingleReed,
            transpositionKey: "Eb",
            nominalTubeLengthMillimeters: 1060.0,
            minimumBoreDiameterMm: 12.2,
            bellOrExitDiameterMm: 122.0,
            acousticCutoffFrequencyHz: 1180.0,
            lowestPlayableHz: 138.59
        ),
        HistoricalWindInstrumentSpec(
            id: "wnd_baroque_natural_trumpet",
            makerAndModel: "Johann Leonhard Ehe III Baroque Natural Trumpet",
            yearEstablished: 1746,
            boreType: .besselFlaredBrassHorn,
            transpositionKey: "D",
            nominalTubeLengthMillimeters: 2150.0,
            minimumBoreDiameterMm: 11.2,
            bellOrExitDiameterMm: 108.0,
            acousticCutoffFrequencyHz: 1480.0,
            lowestPlayableHz: 73.42
        ),
        HistoricalWindInstrumentSpec(
            id: "wnd_bach_stradivarius_37",
            makerAndModel: "Vincent Bach Stradivarius Model 37 Trumpet",
            yearEstablished: 1924,
            boreType: .besselFlaredBrassHorn,
            transpositionKey: "Bb",
            nominalTubeLengthMillimeters: 1480.0,
            minimumBoreDiameterMm: 11.66,
            bellOrExitDiameterMm: 122.2,
            acousticCutoffFrequencyHz: 1520.0,
            lowestPlayableHz: 164.81
        ),
        HistoricalWindInstrumentSpec(
            id: "wnd_alexander_103_horn",
            makerAndModel: "Gebr. Alexander Model 103 Double French Horn",
            yearEstablished: 1909,
            boreType: .besselFlaredBrassHorn,
            transpositionKey: "F/Bb",
            nominalTubeLengthMillimeters: 3740.0,
            minimumBoreDiameterMm: 12.1,
            bellOrExitDiameterMm: 310.0,
            acousticCutoffFrequencyHz: 760.0,
            lowestPlayableHz: 61.74
        ),
        HistoricalWindInstrumentSpec(
            id: "wnd_vienna_pumpenhorn_f",
            makerAndModel: "Viennese Single F-Horn (Pumpenventil)",
            yearEstablished: 1855,
            boreType: .besselFlaredBrassHorn,
            transpositionKey: "F",
            nominalTubeLengthMillimeters: 3780.0,
            minimumBoreDiameterMm: 10.8,
            bellOrExitDiameterMm: 295.0,
            acousticCutoffFrequencyHz: 720.0,
            lowestPlayableHz: 65.41
        ),
        HistoricalWindInstrumentSpec(
            id: "wnd_conn_88h_trombone",
            makerAndModel: "C.G. Conn 88H Symphonic Tenor Trombone",
            yearEstablished: 1954,
            boreType: .besselFlaredBrassHorn,
            transpositionKey: "Bb/F",
            nominalTubeLengthMillimeters: 2740.0,
            minimumBoreDiameterMm: 13.89,
            bellOrExitDiameterMm: 216.0,
            acousticCutoffFrequencyHz: 890.0,
            lowestPlayableHz: 82.41
        ),
        HistoricalWindInstrumentSpec(
            id: "wnd_york_orchestral_cc_tuba",
            makerAndModel: "J.W. York & Sons 6/4 Orchestral CC Tuba",
            yearEstablished: 1930,
            boreType: .besselFlaredBrassHorn,
            transpositionKey: "C",
            nominalTubeLengthMillimeters: 4880.0,
            minimumBoreDiameterMm: 19.05,
            bellOrExitDiameterMm: 508.0,
            acousticCutoffFrequencyHz: 390.0,
            lowestPlayableHz: 32.70
        )
    ]

    /// 评估管乐器在给定环境温度与吹奏暖管后的声速偏移、音高漂移与调音管拔出补偿长度。
    public static func analyzeBoreThermalAndCutoff(
        instrument: HistoricalWindInstrumentSpec,
        ambientTemperatureCelsius: Double,
        warmedUpPlayerFraction: Double = 0.75
    ) -> WindBoreThermalAndCutoffReport {
        let ambTemp = max(0.0, min(42.0, ambientTemperatureCelsius))
        let warm = max(0.0, min(1.0, warmedUpPlayerFraction))
        // 呼出气体约 34°C，吹奏暖管后管内等效空气温度介于室温与 31°C 之间
        let boreTemp = ambTemp + warm * max(0.0, (31.0 - ambTemp) * 0.65)

        // 干空气声速 331.45 * sqrt(1 + T/273.15)，呼出气含 ~4% CO2 略降声速，水蒸气略升声速，净修正约 -0.25%
        let drySpeed = 331.45 * sqrt(1.0 + boreTemp / 273.15)
        let refSpeed20C = 331.45 * sqrt(1.0 + 20.0 / 273.15)
        let effectiveSpeed = drySpeed * (1.0 - 0.0025 * warm)

        // 音高与声速成正比，减去黄铜/木材管体微小热膨胀（约 18 ppm/°C）
        let thermalExpansionRatio = 1.0 + 18.0e-6 * (boreTemp - 20.0)
        let freqRatio = (effectiveSpeed / refSpeed20C) / thermalExpansionRatio
        let driftCents = 1200.0 * log2(max(0.5, freqRatio))

        // 为抵消漂移需调节的调音管总长 ΔL = L * (freqRatio - 1)
        let slidePullMm = instrument.nominalTubeLengthMillimeters * (freqRatio - 1.0)
        let overblowRatio = (instrument.boreType == .cylindricalSingleReed) ? 3.0 : 2.0

        return WindBoreThermalAndCutoffReport(
            boreAirTemperatureCelsius: boreTemp,
            effectiveBoreSoundSpeedMps: effectiveSpeed,
            thermalPitchDriftCents: driftCents,
            requiredTuningSlidePullMm: slidePullMm,
            openHoleLatticeCutoffHz: instrument.acousticCutoffFrequencyHz,
            nominalOverblowRatio: overblowRatio
        )
    }

    /// 依据 Benade 开放音孔晶格理论计算木管乐器指定指孔半径与孔距的声学辐射截止频率 $f_c$（赫兹）。
    public static func benadeToneHoleLatticeCutoffHz(
        boreRadiusMillimeters: Double,
        toneHoleRadiusMillimeters: Double,
        chimneyEffectiveLengthMillimeters: Double,
        interHoleSpacingMillimeters: Double
    ) -> Double {
        let a = max(2.0, boreRadiusMillimeters) / 1000.0
        let b = max(1.0, toneHoleRadiusMillimeters) / 1000.0
        let tEff = max(2.0, chimneyEffectiveLengthMillimeters) / 1000.0
        let s = max(8.0, interHoleSpacingMillimeters) / 1000.0
        let c = 343.2

        // f_c = (c / (2 * pi)) * (b / a) * (1 / sqrt(s * t_eff))
        return (c / (2.0 * Double.pi)) * (b / a) / sqrt(s * tEff)
    }
}
