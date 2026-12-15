import Foundation

/// 【职责说明】：标识提琴家族历史制琴流派（克雷莫纳阿玛蒂、斯特拉迪瓦里黄金期、瓜尔内里晚年、布雷西亚、威尼斯与蒂罗尔高拱流派）。
/// 【设计模式】：制琴声学流派值对象枚举（Luthiery School Enumeration）。
/// 【设计原则】：遵循开闭原则（OCP）与 Swift 6 `Sendable` 不可变值语义。
public enum CremoneseLuthierySchool: String, CaseIterable, Identifiable, Sendable {
    /// 阿玛蒂家族经典高雅中拱流派
    case amatiClassical = "Amati Classical"
    /// 斯特拉迪瓦里黄金期低扁平展拱流派
    case stradivariGolden = "Stradivari Golden"
    /// 瓜尔内里·德尔·杰苏厚板宽音孔爆发力流派
    case guarneriDelGesu = "Guarneri del Gesu"
    /// 布雷西亚早期深沉古朴双镶线流派
    case brescianEarly = "Brescian Early"
    /// 威尼斯宽肩深侧板浓烈共鸣流派
    case venetianDeep = "Venetian Deep"
    /// 蒂罗尔斯泰纳高拱银亮高频流派
    case tyroleanHighArch = "Tyrolean High-Arch"

    /// 唯一稳定标识符
    public var id: String { rawValue }
}

/// 【职责说明】：标识提琴油漆底漆与树脂面漆体系（矿物硅酸盐底漆、松香亚麻仁油、琥珀热炼油漆、蜂胶虫胶醇溶漆等），量化涂装后对云杉与枫木面板阻尼及声速的偏移。
/// 【设计模式】：涂装阻尼策略枚举（Varnish Damping Chemistry Strategy）。
/// 【设计原则】：遵循单一职责原则（SRP），将化学配方参数与有限元板模态解耦。
public enum HistoricalVarnishSystem: String, CaseIterable, Identifiable, Sendable {
    /// 克雷莫纳硅酸钾矿物底漆加核桃油松香面漆
    case cremoneseMineralOil = "Cremonese Mineral + Oil-Resin"
    /// 威尼斯红宝石龙血竭琥珀热炼油漆
    case venetianAmberOil = "Venetian Amber Oil"
    /// 法国维约姆快干虫胶醇溶漆（高刚度高阻尼）
    case frenchSpiritShellac = "French Spirit Shellac"
    /// 裸白木未涂装校准基准态
    case bareUnvarnishedWhite = "Bare White Wood Reference"
    /// 蜂胶加威尼斯松节油弹性清漆
    case propolisVeniceTurpentine = "Propolis & Venice Turpentine"

    /// 唯一稳定标识符
    public var id: String { rawValue }

    /// 涂装后对面板质量密度的相对增重比（例如 0.032 表示 +3.2%）
    public var arealMassAdditionRatio: Double {
        switch self {
        case .cremoneseMineralOil: return 0.028
        case .venetianAmberOil: return 0.034
        case .frenchSpiritShellac: return 0.041
        case .bareUnvarnishedWhite: return 0.0
        case .propolisVeniceTurpentine: return 0.025
        }
    }

    /// 涂装后对顺纹弯曲刚度（EL）的相对增益比
    public var longitudinalStiffnessShiftRatio: Double {
        switch self {
        case .cremoneseMineralOil: return 0.045
        case .venetianAmberOil: return 0.038
        case .frenchSpiritShellac: return 0.062
        case .bareUnvarnishedWhite: return 0.0
        case .propolisVeniceTurpentine: return 0.022
        }
    }

    /// 涂装后对横纹弯曲刚度（ER）的相对增益比（决定 M2 交叉模态频率提升）
    public var crossGrainStiffnessShiftRatio: Double {
        switch self {
        case .cremoneseMineralOil: return 0.145
        case .venetianAmberOil: return 0.128
        case .frenchSpiritShellac: return 0.182
        case .bareUnvarnishedWhite: return 0.0
        case .propolisVeniceTurpentine: return 0.095
        }
    }

    /// 涂装后内耗阻尼增量 Delta tan(delta)
    public var lossFactorIncrement: Double {
        switch self {
        case .cremoneseMineralOil: return 0.0018
        case .venetianAmberOil: return 0.0024
        case .frenchSpiritShellac: return 0.0046
        case .bareUnvarnishedWhite: return 0.0
        case .propolisVeniceTurpentine: return 0.0015
        }
    }
}

/// 【职责说明】：描述单件历史名琴的完整几何拱度、板厚梯度、共鸣箱空气容积、F 孔面积与自由板克拉尼特征频率基准。
/// 【设计模式】：不可变历史提琴计量档案记录（Immutable Cremonese Instrument Record）。
/// 【设计原则】：遵循值类型不可变性原则，全部物理量严格采用毫米、克、立方厘米与赫兹国际单位。
public struct HistoricalViolinMetrologyEntry: Identifiable, Sendable {
    /// 档案唯一编码（如 CRV-01）
    public let id: String
    /// 名琴英文历史名号
    public let instrumentTitle: String
    /// 制琴大师与制作年份
    public let luthierAndYear: String
    /// 所属历史制琴流派
    public let school: CremoneseLuthierySchool
    /// 琴身背板长度（mm，典型 352..362）
    public let bodyLengthMm: Double
    /// 下宽最宽处宽度（mm，典型 204..212）
    public let lowerBoutWidthMm: Double
    /// 面板最高拱度（mm，典型 14.2..18.5）
    public let topArchHeightMm: Double
    /// 背板最高拱度（mm，典型 14.0..17.8）
    public let backArchHeightMm: Double
    /// 面板音柱区中心厚度（mm，典型 2.6..3.6）
    public let topCenterThicknessMm: Double
    /// 面板边缘柔顺沟槽厚度（mm，典型 2.0..2.7）
    public let topEdgeThicknessMm: Double
    /// 琴箱内部空气容积（cm^3，典型 1760..2080）
    public let internalAirVolumeCc: Double
    /// 双 F 孔总有效声辐射面积（cm^2，典型 11.2..14.8）
    public let totalFHoleAreaCm2: Double
    /// 面板白木净质量（克，典型 60..76）
    public let topPlateMassGrams: Double
    /// 自由面板克拉尼 M5 环形模态基准频率（Hz，典型 330..375）
    public let freePlateM5ReferenceHz: Double
    /// 自由面板克拉尼 M2 X 形模态基准频率（Hz，典型 155..185）
    public let freePlateM2ReferenceHz: Double
    /// 默认历史油漆体系
    public let defaultVarnish: HistoricalVarnishSystem
    /// 纯英文声学特征简评
    public let acousticSignatureNote: String

    /// 构造单件历史名琴完整计量档案
    public init(
        id: String,
        instrumentTitle: String,
        luthierAndYear: String,
        school: CremoneseLuthierySchool,
        bodyLengthMm: Double,
        lowerBoutWidthMm: Double,
        topArchHeightMm: Double,
        backArchHeightMm: Double,
        topCenterThicknessMm: Double,
        topEdgeThicknessMm: Double,
        internalAirVolumeCc: Double,
        totalFHoleAreaCm2: Double,
        topPlateMassGrams: Double,
        freePlateM5ReferenceHz: Double,
        freePlateM2ReferenceHz: Double,
        defaultVarnish: HistoricalVarnishSystem,
        acousticSignatureNote: String
    ) {
        self.id = id
        self.instrumentTitle = instrumentTitle
        self.luthierAndYear = luthierAndYear
        self.school = school
        self.bodyLengthMm = bodyLengthMm
        self.lowerBoutWidthMm = lowerBoutWidthMm
        self.topArchHeightMm = topArchHeightMm
        self.backArchHeightMm = backArchHeightMm
        self.topCenterThicknessMm = topCenterThicknessMm
        self.topEdgeThicknessMm = topEdgeThicknessMm
        self.internalAirVolumeCc = internalAirVolumeCc
        self.totalFHoleAreaCm2 = totalFHoleAreaCm2
        self.topPlateMassGrams = topPlateMassGrams
        self.freePlateM5ReferenceHz = freePlateM5ReferenceHz
        self.freePlateM2ReferenceHz = freePlateM2ReferenceHz
        self.defaultVarnish = defaultVarnish
        self.acousticSignatureNote = acousticSignatureNote
    }
}

/// 【职责说明】：记录短摆线（Curtate Cycloid）横截面拱度采样点及其局部曲率与边缘反弯点坐标。
/// 【设计模式】：几何截面采样值对象（Arching Cross-Section Sample）。
/// 【设计原则】：保持纯数学无状态表示，供 SwiftUI Canvas 直接绘制 1:1 制琴样板曲线。
public struct CurtateCycloidArchPoint: Sendable {
    /// 相对中缝横向位置（mm，-halfWidth..+halfWidth）
    public let lateralMm: Double
    /// 拱高纵坐标（mm，0..archHeight）
    public let elevationMm: Double
    /// 局部二阶曲率（1/mm，由正转负处即为边缘反弯槽）
    public let curvaturePerMm: Double

    /// 构造短摆线拱度采样点
    public init(lateralMm: Double, elevationMm: Double, curvaturePerMm: Double) {
        self.lateralMm = lateralMm
        self.elevationMm = elevationMm
        self.curvaturePerMm = curvaturePerMm
    }
}

/// 【职责说明】：汇总历史名琴在特定油漆体系与湿度条件下的自由板克拉尼模态、装配后箱体特征共振（A0/B1-/B1+/CBR）与琴马山（Bridge Hill）声辐射指标。
/// 【设计模式】：不可变声学求解快照（Immutable Luthiery Metrology Report）。
/// 【设计原则】：将几何解析、油漆化学偏移与声箱耦合模态统一封装，杜绝视图层临时拼凑公式。
public struct CremoneseAcousticBodyReport: Sendable {
    /// 对应的名琴档案编号
    public let instrumentID: String
    /// 当前求解使用的油漆体系
    public let appliedVarnish: HistoricalVarnishSystem
    /// 相对湿度百分比（30..75%）
    public let relativeHumidityPercent: Double
    /// 49 点短摆线横截面拱度曲线
    public let archProfilePoints: [CurtateCycloidArchPoint]
    /// 拱度边缘反弯点距中缝比例（0.55..0.85）
    public let inflectionPointRatio: Double
    /// 涂装与湿度修正后的自由面板 M1 扭转模态（Hz）
    public let freePlateM1Hz: Double
    /// 涂装与湿度修正后的自由面板 M2 X 形模态（Hz）
    public let freePlateM2Hz: Double
    /// 涂装与湿度修正后的自由面板 M5 环形模态（Hz）
    public let freePlateM5Hz: Double
    /// M5 / M2 自由板八度调谐比（理想值接近 2.00）
    public let m5ToM2OctaveRatio: Double
    /// 装配后 A0 亥姆霍兹空气主共振频率（Hz，典型 265..285）
    public let a0HelmholtzHz: Double
    /// 装配后 CBR 中央弯扭模态频率（Hz，典型 385..430）
    public let cbrModeHz: Double
    /// 装配后 B1- 第一箱体弯曲模态频率（Hz，典型 435..485）
    public let b1MinusModeHz: Double
    /// 装配后 B1+ 第二箱体呼吸模态频率（Hz，典型 515..565）
    public let b1PlusModeHz: Double
    /// B1+ 与 B1- 模态间距（Hz，理想 45..80 Hz 以避免狼音）
    public let b1ModeSplitHz: Double
    /// 琴马山（Bridge Hill）高频声辐射中心频率（Hz，典型 2100..2900）
    public let bridgeHillCenterHz: Double
    /// 有效复合面板阻尼比 Q 因子（越高高频越明亮）
    public let effectivePlateQFactor: Double
    /// 32 频点箱体声辐射导纳包络（150 Hz .. 4000 Hz，单位 dB 相对基准）
    public let radiativityEnvelopeDb32: [Double]

    /// 构造克雷莫纳提琴声箱计量分析报告
    public init(
        instrumentID: String,
        appliedVarnish: HistoricalVarnishSystem,
        relativeHumidityPercent: Double,
        archProfilePoints: [CurtateCycloidArchPoint],
        inflectionPointRatio: Double,
        freePlateM1Hz: Double,
        freePlateM2Hz: Double,
        freePlateM5Hz: Double,
        m5ToM2OctaveRatio: Double,
        a0HelmholtzHz: Double,
        cbrModeHz: Double,
        b1MinusModeHz: Double,
        b1PlusModeHz: Double,
        b1ModeSplitHz: Double,
        bridgeHillCenterHz: Double,
        effectivePlateQFactor: Double,
        radiativityEnvelopeDb32: [Double]
    ) {
        self.instrumentID = instrumentID
        self.appliedVarnish = appliedVarnish
        self.relativeHumidityPercent = relativeHumidityPercent
        self.archProfilePoints = archProfilePoints
        self.inflectionPointRatio = inflectionPointRatio
        self.freePlateM1Hz = freePlateM1Hz
        self.freePlateM2Hz = freePlateM2Hz
        self.freePlateM5Hz = freePlateM5Hz
        self.m5ToM2OctaveRatio = m5ToM2OctaveRatio
        self.a0HelmholtzHz = a0HelmholtzHz
        self.cbrModeHz = cbrModeHz
        self.b1MinusModeHz = b1MinusModeHz
        self.b1PlusModeHz = b1PlusModeHz
        self.b1ModeSplitHz = b1ModeSplitHz
        self.bridgeHillCenterHz = bridgeHillCenterHz
        self.effectivePlateQFactor = effectivePlateQFactor
        self.radiativityEnvelopeDb32 = radiativityEnvelopeDb32
    }
}

/// 【职责说明】：收录 24 件克雷莫纳、布雷西亚、威尼斯与蒂罗尔历史名琴的完整几何与声学档案，并提供短摆线拱度参数求解、油漆/湿度模态偏移与 A0/B1-/B1+/Bridge Hill 箱体声辐射谱计算引擎。
/// 【设计模式】：静态档案库与确定性物理求解门面（Atlas Repository & Deterministic Luthiery Physics Facade）。
/// 【设计原则】：遵循单一职责原则（SRP）与零隐式状态约束，确保每次求解均纯函数化、可复现且无堆内存抖动。
public enum CremoneseViolinArchingAndVarnishAtlas {
    /// 24 件历史名琴计量档案全集（CRV-01 .. CRV-24）
    public static let all24HistoricalViolins: [HistoricalViolinMetrologyEntry] = [
        HistoricalViolinMetrologyEntry(
            id: "CRV-01",
            instrumentTitle: "Il Cremonese (Joachim)",
            luthierAndYear: "Antonio Stradivari, 1715",
            school: .stradivariGolden,
            bodyLengthMm: 356.5,
            lowerBoutWidthMm: 207.5,
            topArchHeightMm: 15.2,
            backArchHeightMm: 15.0,
            topCenterThicknessMm: 2.9,
            topEdgeThicknessMm: 2.3,
            internalAirVolumeCc: 1925.0,
            totalFHoleAreaCm2: 12.6,
            topPlateMassGrams: 64.5,
            freePlateM5ReferenceHz: 358.0,
            freePlateM2ReferenceHz: 174.0,
            defaultVarnish: .cremoneseMineralOil,
            acousticSignatureNote: "Golden-period balanced projection with luminous 2.6 kHz bridge hill."
        ),
        HistoricalViolinMetrologyEntry(
            id: "CRV-02",
            instrumentTitle: "Il Cannone (Paganini)",
            luthierAndYear: "Giuseppe Guarneri del Gesu, 1743",
            school: .guarneriDelGesu,
            bodyLengthMm: 355.0,
            lowerBoutWidthMm: 208.0,
            topArchHeightMm: 15.6,
            backArchHeightMm: 15.4,
            topCenterThicknessMm: 3.5,
            topEdgeThicknessMm: 2.6,
            internalAirVolumeCc: 1960.0,
            totalFHoleAreaCm2: 13.8,
            topPlateMassGrams: 74.2,
            freePlateM5ReferenceHz: 368.0,
            freePlateM2ReferenceHz: 179.0,
            defaultVarnish: .cremoneseMineralOil,
            acousticSignatureNote: "Thick central graduation and wide f-holes yielding thunderous G-string punch."
        ),
        HistoricalViolinMetrologyEntry(
            id: "CRV-03",
            instrumentTitle: "Le Messie (Salabue)",
            luthierAndYear: "Antonio Stradivari, 1716",
            school: .stradivariGolden,
            bodyLengthMm: 355.5,
            lowerBoutWidthMm: 208.5,
            topArchHeightMm: 15.4,
            backArchHeightMm: 15.1,
            topCenterThicknessMm: 2.8,
            topEdgeThicknessMm: 2.2,
            internalAirVolumeCc: 1940.0,
            totalFHoleAreaCm2: 12.4,
            topPlateMassGrams: 63.8,
            freePlateM5ReferenceHz: 356.0,
            freePlateM2ReferenceHz: 173.0,
            defaultVarnish: .cremoneseMineralOil,
            acousticSignatureNote: "Virtually unplayed benchmark preserving pristine Cremonese curtate cycloid arching."
        ),
        HistoricalViolinMetrologyEntry(
            id: "CRV-04",
            instrumentTitle: "Alard Grand Pattern",
            luthierAndYear: "Nicolo Amati, 1649",
            school: .amatiClassical,
            bodyLengthMm: 354.0,
            lowerBoutWidthMm: 207.0,
            topArchHeightMm: 16.4,
            backArchHeightMm: 16.0,
            topCenterThicknessMm: 2.7,
            topEdgeThicknessMm: 2.1,
            internalAirVolumeCc: 1895.0,
            totalFHoleAreaCm2: 11.8,
            topPlateMassGrams: 61.5,
            freePlateM5ReferenceHz: 344.0,
            freePlateM2ReferenceHz: 166.0,
            defaultVarnish: .cremoneseMineralOil,
            acousticSignatureNote: "Deep recurve channeling delivering velvety chamber sweetness and fast bow response."
        ),
        HistoricalViolinMetrologyEntry(
            id: "CRV-05",
            instrumentTitle: "Vieuxtemps Late Guarneri",
            luthierAndYear: "Giuseppe Guarneri del Gesu, 1741",
            school: .guarneriDelGesu,
            bodyLengthMm: 353.5,
            lowerBoutWidthMm: 206.5,
            topArchHeightMm: 14.9,
            backArchHeightMm: 14.8,
            topCenterThicknessMm: 3.3,
            topEdgeThicknessMm: 2.4,
            internalAirVolumeCc: 1910.0,
            totalFHoleAreaCm2: 13.4,
            topPlateMassGrams: 71.0,
            freePlateM5ReferenceHz: 364.0,
            freePlateM2ReferenceHz: 177.0,
            defaultVarnish: .cremoneseMineralOil,
            acousticSignatureNote: "Dark contralto core paired with effortless upper-register carrying power."
        ),
        HistoricalViolinMetrologyEntry(
            id: "CRV-06",
            instrumentTitle: "Betts PG-Form",
            luthierAndYear: "Antonio Stradivari, 1704",
            school: .stradivariGolden,
            bodyLengthMm: 355.0,
            lowerBoutWidthMm: 206.0,
            topArchHeightMm: 15.1,
            backArchHeightMm: 14.9,
            topCenterThicknessMm: 2.9,
            topEdgeThicknessMm: 2.2,
            internalAirVolumeCc: 1915.0,
            totalFHoleAreaCm2: 12.5,
            topPlateMassGrams: 65.2,
            freePlateM5ReferenceHz: 355.0,
            freePlateM2ReferenceHz: 172.0,
            defaultVarnish: .cremoneseMineralOil,
            acousticSignatureNote: "Early golden-period PG mold with crystal-clear articulation across all four strings."
        ),
        HistoricalViolinMetrologyEntry(
            id: "CRV-07",
            instrumentTitle: "Lady Blunt",
            luthierAndYear: "Antonio Stradivari, 1721",
            school: .stradivariGolden,
            bodyLengthMm: 355.0,
            lowerBoutWidthMm: 206.5,
            topArchHeightMm: 15.3,
            backArchHeightMm: 15.0,
            topCenterThicknessMm: 2.85,
            topEdgeThicknessMm: 2.25,
            internalAirVolumeCc: 1920.0,
            totalFHoleAreaCm2: 12.7,
            topPlateMassGrams: 64.9,
            freePlateM5ReferenceHz: 359.0,
            freePlateM2ReferenceHz: 175.0,
            defaultVarnish: .cremoneseMineralOil,
            acousticSignatureNote: "Unworn original varnish layer offering pure reference damping metrology."
        ),
        HistoricalViolinMetrologyEntry(
            id: "CRV-08",
            instrumentTitle: "Lord Wilton",
            luthierAndYear: "Giuseppe Guarneri del Gesu, 1742",
            school: .guarneriDelGesu,
            bodyLengthMm: 354.0,
            lowerBoutWidthMm: 207.5,
            topArchHeightMm: 15.0,
            backArchHeightMm: 14.9,
            topCenterThicknessMm: 3.2,
            topEdgeThicknessMm: 2.5,
            internalAirVolumeCc: 1935.0,
            totalFHoleAreaCm2: 13.6,
            topPlateMassGrams: 70.4,
            freePlateM5ReferenceHz: 363.0,
            freePlateM2ReferenceHz: 176.0,
            defaultVarnish: .cremoneseMineralOil,
            acousticSignatureNote: "Broad B1 mode separation yielding zero wolf-note instability under heavy bow pressure."
        ),
        HistoricalViolinMetrologyEntry(
            id: "CRV-09",
            instrumentTitle: "Absam High-Arch Concert",
            luthierAndYear: "Jacob Stainer, 1668",
            school: .tyroleanHighArch,
            bodyLengthMm: 353.0,
            lowerBoutWidthMm: 204.5,
            topArchHeightMm: 18.2,
            backArchHeightMm: 17.5,
            topCenterThicknessMm: 2.75,
            topEdgeThicknessMm: 2.05,
            internalAirVolumeCc: 1985.0,
            totalFHoleAreaCm2: 11.4,
            topPlateMassGrams: 62.0,
            freePlateM5ReferenceHz: 349.0,
            freePlateM2ReferenceHz: 168.0,
            defaultVarnish: .propolisVeniceTurpentine,
            acousticSignatureNote: "Stately Tyrolean barrel arching renowned in Baroque courts for silvery flute-like upper harmonics."
        ),
        HistoricalViolinMetrologyEntry(
            id: "CRV-10",
            instrumentTitle: "San Marco Double-Purfled",
            luthierAndYear: "Giovanni Paolo Maggini, 1618",
            school: .brescianEarly,
            bodyLengthMm: 364.5,
            lowerBoutWidthMm: 211.5,
            topArchHeightMm: 16.0,
            backArchHeightMm: 15.6,
            topCenterThicknessMm: 3.1,
            topEdgeThicknessMm: 2.4,
            internalAirVolumeCc: 2075.0,
            totalFHoleAreaCm2: 13.2,
            topPlateMassGrams: 69.8,
            freePlateM5ReferenceHz: 334.0,
            freePlateM2ReferenceHz: 161.0,
            defaultVarnish: .venetianAmberOil,
            acousticSignatureNote: "Generous Brescian air volume shifting A0 downward for viola-like lower-register warmth."
        ),
        HistoricalViolinMetrologyEntry(
            id: "CRV-11",
            instrumentTitle: "Sleeping Beauty Venetian",
            luthierAndYear: "Domenico Montagnana, 1739",
            school: .venetianDeep,
            bodyLengthMm: 355.5,
            lowerBoutWidthMm: 210.5,
            topArchHeightMm: 16.2,
            backArchHeightMm: 15.8,
            topCenterThicknessMm: 3.05,
            topEdgeThicknessMm: 2.35,
            internalAirVolumeCc: 2020.0,
            totalFHoleAreaCm2: 13.1,
            topPlateMassGrams: 68.5,
            freePlateM5ReferenceHz: 350.0,
            freePlateM2ReferenceHz: 170.0,
            defaultVarnish: .venetianAmberOil,
            acousticSignatureNote: "Broad Venetian lower bouts and lustrous amber oil varnish creating rich baritone bloom."
        ),
        HistoricalViolinMetrologyEntry(
            id: "CRV-12",
            instrumentTitle: "Kreisler 1733 del Gesu",
            luthierAndYear: "Giuseppe Guarneri del Gesu, 1733",
            school: .guarneriDelGesu,
            bodyLengthMm: 352.5,
            lowerBoutWidthMm: 205.5,
            topArchHeightMm: 15.3,
            backArchHeightMm: 15.0,
            topCenterThicknessMm: 3.15,
            topEdgeThicknessMm: 2.45,
            internalAirVolumeCc: 1885.0,
            totalFHoleAreaCm2: 13.3,
            topPlateMassGrams: 68.0,
            freePlateM5ReferenceHz: 361.0,
            freePlateM2ReferenceHz: 175.0,
            defaultVarnish: .cremoneseMineralOil,
            acousticSignatureNote: "Compact middle-period Guarneri with effortless cantabile phrasing and golden midrange."
        ),
        HistoricalViolinMetrologyEntry(
            id: "CRV-13",
            instrumentTitle: "Hellier Inlaid",
            luthierAndYear: "Antonio Stradivari, 1679",
            school: .amatiClassical,
            bodyLengthMm: 358.0,
            lowerBoutWidthMm: 208.0,
            topArchHeightMm: 15.8,
            backArchHeightMm: 15.5,
            topCenterThicknessMm: 2.95,
            topEdgeThicknessMm: 2.3,
            internalAirVolumeCc: 1955.0,
            totalFHoleAreaCm2: 12.2,
            topPlateMassGrams: 67.4,
            freePlateM5ReferenceHz: 352.0,
            freePlateM2ReferenceHz: 171.0,
            defaultVarnish: .cremoneseMineralOil,
            acousticSignatureNote: "Early Amatise-transition Stradivari with ornamental purfling adding slight edge mass."
        ),
        HistoricalViolinMetrologyEntry(
            id: "CRV-14",
            instrumentTitle: "Long Pattern Harrison",
            luthierAndYear: "Antonio Stradivari, 1693",
            school: .stradivariGolden,
            bodyLengthMm: 362.5,
            lowerBoutWidthMm: 204.0,
            topArchHeightMm: 14.8,
            backArchHeightMm: 14.6,
            topCenterThicknessMm: 2.85,
            topEdgeThicknessMm: 2.2,
            internalAirVolumeCc: 1930.0,
            totalFHoleAreaCm2: 12.8,
            topPlateMassGrams: 65.8,
            freePlateM5ReferenceHz: 357.0,
            freePlateM2ReferenceHz: 173.0,
            defaultVarnish: .cremoneseMineralOil,
            acousticSignatureNote: "Elongated 1690s outline lowering longitudinal bending mode for focused dark core."
        ),
        HistoricalViolinMetrologyEntry(
            id: "CRV-15",
            instrumentTitle: "Soil Concert",
            luthierAndYear: "Antonio Stradivari, 1714",
            school: .stradivariGolden,
            bodyLengthMm: 356.0,
            lowerBoutWidthMm: 208.0,
            topArchHeightMm: 15.2,
            backArchHeightMm: 15.0,
            topCenterThicknessMm: 2.95,
            topEdgeThicknessMm: 2.25,
            internalAirVolumeCc: 1930.0,
            totalFHoleAreaCm2: 12.7,
            topPlateMassGrams: 65.0,
            freePlateM5ReferenceHz: 360.0,
            freePlateM2ReferenceHz: 176.0,
            defaultVarnish: .cremoneseMineralOil,
            acousticSignatureNote: "High-brilliance soloist archetype with pronounced 2.8 kHz singer-formant shimmer."
        ),
        HistoricalViolinMetrologyEntry(
            id: "CRV-16",
            instrumentTitle: "Carlo Bergonzi Cremona",
            luthierAndYear: "Carlo Bergonzi, 1736",
            school: .stradivariGolden,
            bodyLengthMm: 353.0,
            lowerBoutWidthMm: 209.0,
            topArchHeightMm: 15.4,
            backArchHeightMm: 15.2,
            topCenterThicknessMm: 3.0,
            topEdgeThicknessMm: 2.35,
            internalAirVolumeCc: 1915.0,
            totalFHoleAreaCm2: 12.9,
            topPlateMassGrams: 66.8,
            freePlateM5ReferenceHz: 358.0,
            freePlateM2ReferenceHz: 174.0,
            defaultVarnish: .venetianAmberOil,
            acousticSignatureNote: "Low-set f-holes and wide lower bouts fusing Stradivari clarity with Guarneri grit."
        ),
        HistoricalViolinMetrologyEntry(
            id: "CRV-17",
            instrumentTitle: "Turin Flat-Arch Soloist",
            luthierAndYear: "Giovanni Battista Guadagnini, 1775",
            school: .stradivariGolden,
            bodyLengthMm: 354.5,
            lowerBoutWidthMm: 206.5,
            topArchHeightMm: 14.3,
            backArchHeightMm: 14.2,
            topCenterThicknessMm: 3.1,
            topEdgeThicknessMm: 2.4,
            internalAirVolumeCc: 1875.0,
            totalFHoleAreaCm2: 12.5,
            topPlateMassGrams: 66.2,
            freePlateM5ReferenceHz: 365.0,
            freePlateM2ReferenceHz: 178.0,
            defaultVarnish: .propolisVeniceTurpentine,
            acousticSignatureNote: "Flat Turin arching yielding razor-sharp transient attack and direct hall projection."
        ),
        HistoricalViolinMetrologyEntry(
            id: "CRV-18",
            instrumentTitle: "Grand Canal Seraphin",
            luthierAndYear: "Santo Seraphin, 1744",
            school: .venetianDeep,
            bodyLengthMm: 354.0,
            lowerBoutWidthMm: 206.0,
            topArchHeightMm: 16.8,
            backArchHeightMm: 16.4,
            topCenterThicknessMm: 2.85,
            topEdgeThicknessMm: 2.2,
            internalAirVolumeCc: 1945.0,
            totalFHoleAreaCm2: 12.1,
            topPlateMassGrams: 64.0,
            freePlateM5ReferenceHz: 348.0,
            freePlateM2ReferenceHz: 169.0,
            defaultVarnish: .venetianAmberOil,
            acousticSignatureNote: "Jewel-like Venetian varnish over Amatise arching with singing soprano transparency."
        ),
        HistoricalViolinMetrologyEntry(
            id: "CRV-19",
            instrumentTitle: "Goffriller Lagoon",
            luthierAndYear: "Matteo Goffriller, 1708",
            school: .venetianDeep,
            bodyLengthMm: 355.0,
            lowerBoutWidthMm: 208.5,
            topArchHeightMm: 15.9,
            backArchHeightMm: 15.5,
            topCenterThicknessMm: 3.05,
            topEdgeThicknessMm: 2.35,
            internalAirVolumeCc: 1970.0,
            totalFHoleAreaCm2: 13.0,
            topPlateMassGrams: 67.6,
            freePlateM5ReferenceHz: 346.0,
            freePlateM2ReferenceHz: 168.0,
            defaultVarnish: .venetianAmberOil,
            acousticSignatureNote: "Deep red Venetian oil ground fostering lush lower-mid harmonic saturation."
        ),
        HistoricalViolinMetrologyEntry(
            id: "CRV-20",
            instrumentTitle: "Gasparo Archaic Brescia",
            luthierAndYear: "Gasparo da Salo, 1585",
            school: .brescianEarly,
            bodyLengthMm: 361.0,
            lowerBoutWidthMm: 209.5,
            topArchHeightMm: 16.3,
            backArchHeightMm: 15.9,
            topCenterThicknessMm: 3.2,
            topEdgeThicknessMm: 2.5,
            internalAirVolumeCc: 2035.0,
            totalFHoleAreaCm2: 13.5,
            topPlateMassGrams: 71.5,
            freePlateM5ReferenceHz: 336.0,
            freePlateM2ReferenceHz: 162.0,
            defaultVarnish: .propolisVeniceTurpentine,
            acousticSignatureNote: "Renaissance wide-grain spruce top producing dark, smoky vocal reediness."
        ),
        HistoricalViolinMetrologyEntry(
            id: "CRV-21",
            instrumentTitle: "Andrea Amati Charles IX",
            luthierAndYear: "Andrea Amati, 1566",
            school: .amatiClassical,
            bodyLengthMm: 343.0,
            lowerBoutWidthMm: 198.5,
            topArchHeightMm: 16.1,
            backArchHeightMm: 15.7,
            topCenterThicknessMm: 2.65,
            topEdgeThicknessMm: 2.05,
            internalAirVolumeCc: 1765.0,
            totalFHoleAreaCm2: 11.2,
            topPlateMassGrams: 59.5,
            freePlateM5ReferenceHz: 342.0,
            freePlateM2ReferenceHz: 165.0,
            defaultVarnish: .cremoneseMineralOil,
            acousticSignatureNote: "Compact royal French court small-pattern prototype with intimate lute-like clarity."
        ),
        HistoricalViolinMetrologyEntry(
            id: "CRV-22",
            instrumentTitle: "Ruggeri Cremona",
            luthierAndYear: "Francesco Ruggeri, 1688",
            school: .amatiClassical,
            bodyLengthMm: 353.5,
            lowerBoutWidthMm: 206.0,
            topArchHeightMm: 16.0,
            backArchHeightMm: 15.6,
            topCenterThicknessMm: 2.8,
            topEdgeThicknessMm: 2.2,
            internalAirVolumeCc: 1890.0,
            totalFHoleAreaCm2: 12.0,
            topPlateMassGrams: 63.2,
            freePlateM5ReferenceHz: 347.0,
            freePlateM2ReferenceHz: 168.0,
            defaultVarnish: .cremoneseMineralOil,
            acousticSignatureNote: "Balanced Amati disciple geometry prized for chamber quartet blending."
        ),
        HistoricalViolinMetrologyEntry(
            id: "CRV-23",
            instrumentTitle: "Vuillaume Messiah Replica",
            luthierAndYear: "Jean-Baptiste Vuillaume, 1863",
            school: .stradivariGolden,
            bodyLengthMm: 356.0,
            lowerBoutWidthMm: 208.0,
            topArchHeightMm: 15.1,
            backArchHeightMm: 15.0,
            topCenterThicknessMm: 2.95,
            topEdgeThicknessMm: 2.35,
            internalAirVolumeCc: 1925.0,
            totalFHoleAreaCm2: 12.6,
            topPlateMassGrams: 66.5,
            freePlateM5ReferenceHz: 362.0,
            freePlateM2ReferenceHz: 176.0,
            defaultVarnish: .frenchSpiritShellac,
            acousticSignatureNote: "Parisian precision copy with stiffer spirit-varnish top boosting immediate brilliance."
        ),
        HistoricalViolinMetrologyEntry(
            id: "CRV-24",
            instrumentTitle: "Klotz Mittenwald Alpine",
            luthierAndYear: "Sebastian Klotz, 1740",
            school: .tyroleanHighArch,
            bodyLengthMm: 354.5,
            lowerBoutWidthMm: 205.0,
            topArchHeightMm: 17.4,
            backArchHeightMm: 16.9,
            topCenterThicknessMm: 2.8,
            topEdgeThicknessMm: 2.1,
            internalAirVolumeCc: 1950.0,
            totalFHoleAreaCm2: 11.7,
            topPlateMassGrams: 62.8,
            freePlateM5ReferenceHz: 351.0,
            freePlateM2ReferenceHz: 170.0,
            defaultVarnish: .propolisVeniceTurpentine,
            acousticSignatureNote: "Mittenwald spruce high-arch contour bridging Stainer delicacy and Italian warmth."
        )
    ]

    /// 生成 49 点短摆线（Curtate Cycloid）横截面拱度曲线并定位边缘反弯点比例
    public static func synthesizeCurtateCycloidArching(
        boutWidthMm: Double,
        archHeightMm: Double,
        sampleCount: Int = 49
    ) -> (points: [CurtateCycloidArchPoint], inflectionRatio: Double) {
        let count = max(9, sampleCount | 1)
        let halfW = max(40.0, boutWidthMm * 0.5)
        let aRadius = halfW / Double.pi
        let bAmplitude = max(4.0, archHeightMm * 0.5)
        var points: [CurtateCycloidArchPoint] = []
        points.reserveCapacity(count)

        for i in 0..<count {
            let u = -Double.pi + (2.0 * Double.pi * Double(i)) / Double(count - 1)
            let x = aRadius * u - bAmplitude * sin(u)
            let y = bAmplitude * (1.0 + cos(u))
            let dx = aRadius - bAmplitude * cos(u)
            let dy = -bAmplitude * sin(u)
            let ddx = bAmplitude * sin(u)
            let ddy = -bAmplitude * cos(u)
            let denom = pow(max(1e-6, dx * dx + dy * dy), 1.5)
            let kappa = (dx * ddy - dy * ddx) / denom
            points.append(
                CurtateCycloidArchPoint(
                    lateralMm: x,
                    elevationMm: y,
                    curvaturePerMm: kappa
                )
            )
        }

        // 短摆线解析反弯角满足 cos(u*) = b / a
        let cosStar = min(0.95, max(0.05, bAmplitude / max(1e-6, aRadius)))
        let uStar = acos(cosStar)
        let xStar = aRadius * uStar - bAmplitude * sin(uStar)
        let inflectionRatio = min(0.92, max(0.45, abs(xStar) / halfW))
        return (points, inflectionRatio)
    }

    /// 求解指定历史名琴在目标油漆体系与环境相对湿度下的自由板克拉尼模态、箱体特征共振与 32 频点声辐射包络
    public static func analyzeInstrumentAcoustics(
        entry: HistoricalViolinMetrologyEntry,
        varnishOverride: HistoricalVarnishSystem? = nil,
        relativeHumidityPercent: Double = 50.0
    ) -> CremoneseAcousticBodyReport {
        let varnish = varnishOverride ?? entry.defaultVarnish
        let rhClamped = min(75.0, max(30.0, relativeHumidityPercent))
        let rhDelta = (rhClamped - 50.0) / 10.0

        // 湿度每升高 10%，木材含水率上升约 1.8%，质量增重约 1.5%，弹性模量下降约 3.2%
        let moistureMassFactor = 1.0 + 0.015 * rhDelta
        let moistureStiffFactor = max(0.75, 1.0 - 0.032 * rhDelta)

        let totalMassFactor = (1.0 + varnish.arealMassAdditionRatio) * moistureMassFactor
        let longStiffFactor = (1.0 + varnish.longitudinalStiffnessShiftRatio) * moistureStiffFactor
        let crossStiffFactor = (1.0 + varnish.crossGrainStiffnessShiftRatio) * moistureStiffFactor

        let m5Freq = entry.freePlateM5ReferenceHz * sqrt((0.65 * longStiffFactor + 0.35 * crossStiffFactor) / totalMassFactor)
        let m2Freq = entry.freePlateM2ReferenceHz * sqrt((0.30 * longStiffFactor + 0.70 * crossStiffFactor) / totalMassFactor)
        let m1Freq = m2Freq * (0.48 + 0.012 * (entry.topArchHeightMm - 15.0))
        let m5m2Ratio = m5Freq / max(1.0, m2Freq)

        // A0 亥姆霍兹空气共振（考虑箱壁柔顺度使刚性箱频率降低约 14%）
        let speedOfSoundCmPerSec = 34320.0
        let effNeckLengthCm = 0.32 + 0.85 * sqrt(entry.totalFHoleAreaCm2 / Double.pi) * 0.28
        let rigidHelmholtz = (speedOfSoundCmPerSec / (2.0 * Double.pi)) * sqrt(
            entry.totalFHoleAreaCm2 / max(500.0, entry.internalAirVolumeCc * effNeckLengthCm)
        )
        let wallComplianceFactor = 0.865 - 0.008 * max(0.0, 2.9 - entry.topCenterThicknessMm)
        let a0Hz = min(295.0, max(252.0, rigidHelmholtz * wallComplianceFactor))

        // 箱体特征共振：CBR、B1-、B1+（与自由板 M5、拱高及背板刚度耦合）
        let archStiffBoost = 1.0 + 0.014 * (entry.topArchHeightMm - 15.2)
        let cbrHz = (392.0 + 0.14 * (m5Freq - 350.0)) * archStiffBoost
        let b1MinusHz = (456.0 + 0.36 * (m5Freq - 350.0) + 12.0 * (entry.topEdgeThicknessMm - 2.3)) * archStiffBoost
        let b1PlusHz = (528.0 + 0.44 * (m5Freq - 350.0) + 18.0 * (entry.topCenterThicknessMm - 2.9)) * archStiffBoost
        let b1Split = max(25.0, b1PlusHz - b1MinusHz)

        // 琴马山（Bridge Hill）高频声辐射中心：由琴马摇摆刚度与面板岛区质量共同决定
        let bridgeHillHz = 2480.0
            + 195.0 * (entry.topCenterThicknessMm - 2.9)
            - 45.0 * (entry.topArchHeightMm - 15.2)
            + 90.0 * (longStiffFactor - 1.0) * 10.0

        // 复合面板 Q 因子（白木典型内耗 0.0085）
        let totalLoss = 0.0085 + varnish.lossFactorIncrement + max(0.0, rhDelta) * 0.0007
        let plateQ = 1.0 / max(0.004, totalLoss)

        // 合成 32 频点对数声辐射导纳包络（150 Hz .. 4000 Hz）
        let modes: [(freq: Double, bw: Double, gain: Double)] = [
            (a0Hz, 16.0, 1.00),
            (cbrHz, 22.0, 0.52),
            (b1MinusHz, 24.0, 0.88),
            (b1PlusHz, 28.0, 0.96),
            (bridgeHillHz, 420.0, 0.84)
        ]
        var env32: [Double] = []
        env32.reserveCapacity(32)
        let fMin = 150.0
        let fMax = 4000.0
        for i in 0..<32 {
            let t = Double(i) / 31.0
            let f = fMin * pow(fMax / fMin, t)
            var powerSum = 0.0025
            for mode in modes {
                let df = f - mode.freq
                let halfBw = mode.bw * 0.5
                let lorentz = (mode.gain * mode.gain) / (1.0 + (df * df) / max(1.0, halfBw * halfBw))
                powerSum += lorentz
            }
            let db = 10.0 * log10(max(1e-5, powerSum))
            env32.append(db)
        }

        let arch = synthesizeCurtateCycloidArching(
            boutWidthMm: entry.lowerBoutWidthMm,
            archHeightMm: entry.topArchHeightMm,
            sampleCount: 49
        )

        return CremoneseAcousticBodyReport(
            instrumentID: entry.id,
            appliedVarnish: varnish,
            relativeHumidityPercent: rhClamped,
            archProfilePoints: arch.points,
            inflectionPointRatio: arch.inflectionRatio,
            freePlateM1Hz: m1Freq,
            freePlateM2Hz: m2Freq,
            freePlateM5Hz: m5Freq,
            m5ToM2OctaveRatio: m5m2Ratio,
            a0HelmholtzHz: a0Hz,
            cbrModeHz: cbrHz,
            b1MinusModeHz: b1MinusHz,
            b1PlusModeHz: b1PlusHz,
            b1ModeSplitHz: b1Split,
            bridgeHillCenterHz: bridgeHillHz,
            effectivePlateQFactor: plateQ,
            radiativityEnvelopeDb32: env32
        )
    }
}
