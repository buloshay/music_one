import Foundation

/// 【职责说明】：标识制琴声学材料与钟表冶金合金的六大材料科学分类枚举。
/// 【设计模式】：声学材料家族分类枚举（Acoustic Material Family Classifier）。
/// 【设计原则】：遵循开闭原则（OCP），供 Ashby 辐射比散点图、温湿度漂移模拟器与薄板 FDTD 求解器统一检索。
public enum OrganologyMaterialFamily: String, Codable, CaseIterable, Sendable, Identifiable {
    /// 针叶共鸣音板木材（高顺纹声速、超低密度、最高 Schelleng 声辐射比 $R = c_L / \rho > 12$）
    case coniferousSoundboardWood = "Coniferous Soundboard Softwood"
    /// 热带高密度打击乐硬木（洪都拉斯玫瑰木、紫檀、乌木：高硬度耐槌击、温润高频内阻尼）
    case tropicalTonebarHardwood = "Tropical Idiophone Hardwood"
    /// 铸造锡青铜与编钟铜合金（B20 钹铜、22% 锡卡里钟青铜、先秦含铅双音钟青铜）
    case castBellAndCymbalBronze = "Cast Bell & Gong Bronze"
    /// 钟表精密恒弹游丝与音簧特种钢（Nivarox-1, Elinvar, 蓝钢教堂音簧、铍青铜）
    case horologicalAlloyAndGongSteel = "Horological Hairspring & Gong Steel"
    /// 非晶玻璃、熔融石英与水琴窟高温陶瓮（极低内耗 $\tan\delta < 10^{-4}$、水晶般超长余振）
    case amorphousGlassAndCeramic = "Amorphous Quartz, Glass & Stoneware"
    /// 现代航空单晶硅与碳纤维复合材料（各向异性可裁剪刚度、零吸湿蠕变）
    case advancedSiliconAndComposite = "Monocrystalline Silicon & Composite"

    /// Identifiable 协议唯一键
    public var id: String { rawValue }
}

/// 【职责说明】：封装一种真实制琴木材、钟铃青铜、游丝合金或声学陶瓷的正交各向异性弹性常数、内耗角正切与温湿度敏感系数的完整物理卡片。
/// 【设计模式】：不可变材料本构参数值对象（Anisotropic Acoustic Material Specification DTO）。
/// 【设计原则】：遵循单一职责原则（SRP），全部导出物理指标（纵波声速 $c_L$、特征声阻抗 $Z$、Schelleng 声辐射比 $R$、临界吻合频率 $f_c$）均由第一性原理实时计算。
public struct MetallurgicalAndTonewoodEntry: Equatable, Codable, Sendable, Identifiable {
    /// 目录编号（`"MAT01" .. "MAT36"`）
    public let id: String
    /// 材料英文规范名称及产地/牌号
    public let materialTitle: String
    /// 材料家族分类
    public let family: OrganologyMaterialFamily
    /// 体密度 $\rho$（$\text{kg/m}^3$）
    public let densityKgPerM3: Double
    /// 顺纹或主晶轴杨氏弹性模量 $E_L$（GPa）
    public let longitudinalYoungsGPa: Double
    /// 横纹径向杨氏弹性模量 $E_R$（GPa，各向同性金属/玻璃 $E_R == E_L$，云杉顺横比可达 `14 : 1`！）
    public let radialTransverseYoungsGPa: Double
    /// 内摩擦损耗角正切 $\tan\delta = 1 / Q$（无量纲，数值越小余音越长）
    public let internalLossTangent: Double
    /// 热频率漂移系数（$\text{ppm / }^\circ\text{C}$，含热膨胀与热弹性模量软化净效应）
    public let thermalPitchDriftPpmPerC: Double
    /// 相对湿度每升高 `10% RH` 引起的吸湿增重与模量软化净音分漂移（cents / +10% RH；金属与石英为 `0.0`）
    public let humidityPitchShiftCentsPer10Rh: Double
    /// 典型器乐与钟表工程用途说明
    public let organologicalApplication: String

    /// 构造声学与钟表材料档案条目
    public init(
        catalogNumber: Int,
        materialTitle: String,
        family: OrganologyMaterialFamily,
        densityKgPerM3: Double,
        longitudinalYoungsGPa: Double,
        radialTransverseYoungsGPa: Double,
        internalLossTangent: Double,
        thermalPitchDriftPpmPerC: Double,
        humidityPitchShiftCentsPer10Rh: Double,
        organologicalApplication: String
    ) {
        self.id = String(format: "MAT%02d", catalogNumber)
        self.materialTitle = materialTitle
        self.family = family
        self.densityKgPerM3 = max(50.0, densityKgPerM3)
        self.longitudinalYoungsGPa = max(0.1, longitudinalYoungsGPa)
        self.radialTransverseYoungsGPa = max(0.05, radialTransverseYoungsGPa)
        self.internalLossTangent = max(1.0e-6, internalLossTangent)
        self.thermalPitchDriftPpmPerC = thermalPitchDriftPpmPerC
        self.humidityPitchShiftCentsPer10Rh = humidityPitchShiftCentsPer10Rh
        self.organologicalApplication = organologicalApplication
    }

    /// 顺纹一维纵波声速 $c_L = \sqrt{E_L / \rho}$（m/s）
    public var longitudinalSoundSpeedMps: Double {
        Foundation.sqrt((longitudinalYoungsGPa * 1.0e9) / densityKgPerM3)
    }

    /// 特征比声阻抗 $Z_0 = \rho \cdot c_L$（$\text{MPa}\cdot\text{s/m} = 10^6 \text{ Rayl}$）
    public var characteristicImpedanceMRayl: Double {
        (densityKgPerM3 * longitudinalSoundSpeedMps) * 1.0e-6
    }

    /// John Schelleng (1963) 音板黄金品质指标——声辐射比 $R = c_L / \rho$（$\text{m}^4 / (\text{kg}\cdot\text{s})$，欧洲高寒云杉高达 `13..15`！）
    public var schellengRadiationRatio: Double {
        longitudinalSoundSpeedMps / densityKgPerM3
    }

    /// 正交各向异性刚度比 $E_L / E_R$
    public var orthotropicAnisotropyRatio: Double {
        longitudinalYoungsGPa / radialTransverseYoungsGPa
    }

    /// 机械谐振品质因数 $Q = 1 / \tan\delta$
    public var mechanicalQualityFactorQ: Double {
        1.0 / internalLossTangent
    }

    /// 计算厚度为 `thicknessMm`（毫米）的该材料平板与空气声速（20°C `343.4 m/s`）发生弯曲波波长吻合辐射突增的临界吻合频率 $f_c = \frac{c_{\text{air}}^2}{2\pi h} \sqrt{\frac{12 \rho}{E_L}}$（Hz）
    public func criticalCoincidenceFrequencyHz(forPlateThicknessMm thicknessMm: Double = 3.0) -> Double {
        let hMeters = max(0.0003, thicknessMm * 0.001)
        let cAirSq = 343.4 * 343.4
        let ePa = longitudinalYoungsGPa * 1.0e9
        return (cAirSq / (2.0 * Double.pi * hMeters)) * Foundation.sqrt((12.0 * densityKgPerM3) / ePa)
    }
}

/// 【职责说明】：承载自由两端欧拉-伯努利音条底部抛物线拱形变截面切削（Marimba / Vibraphone / Xylophone Arch Undercut Voicing）的 Rayleigh-Ritz 广义特征值谐波调音结果与下悬四分之一波长共鸣管匹配蓝图。
/// 【设计模式】：结构声学逆向调音优化结果值对象（Bar Arch Voicing & Resonator Blueprint DTO）。
/// 【设计原则】：遵循单一职责原则（SRP），通过实对称矩阵 Jacobi 正交对角化精确计算变厚度自由梁前 4 阶弯曲频率比 $(1 : f_2/f_1 : f_3/f_1 : f_4/f_1)$。
public struct TonebarArchVoicingBlueprint: Equatable, Codable, Sendable {
    /// 目标乐器调音范式名称（如 `"Concert Marimba Triple-Octave (1 : 4.00 : 10.00)"` 或 `"Orchestral Xylophone Twelfth (1 : 3.00 : 6.00)"`）
    public let voicingTargetTitle: String
    /// 未切削均匀矩形棒的天然欧拉-伯努利非谐比（恒为 `1.000 : 2.7565 : 5.4039 : 8.9330`）
    public let uniformUncutRatios: [Double]
    /// 优化得到的中心最小剩余厚度比例 $h_{\text{min}} / h_0$（如马林巴低音键中心通常削薄至端部的 `0.26 .. 0.34`！）
    public let optimalCenterThicknessRatio: Double
    /// 优化得到的拱形切削半跨度比例 $w_{\text{arch}} / L$（`0.25 .. 0.46`）
    public let optimalArchSpanFraction: Double
    /// 拱顶双肩微凸修正权重（用于在不移动 $f_2$ 的前提下把第 3 泛音微推至精确 `10.00` 倍两个八度加大三度！）
    public let shoulderContourModifier: Double
    /// 经 Rayleigh-Ritz 5 阶自由梁基函数 + Jacobi 特征值求解得到的实测前 4 阶弯曲模态频率比 `[1.0, f2/f1, f3/f1, f4/f1]`
    public let realizedModalRatios: [Double]
    /// 第二分音与目标倍率（`4.0` 或 `3.0`）之间的残余音分偏差（cents）
    public let secondPartialTuningErrorCents: Double
    /// 第三分音与目标倍率（`10.0` 或 `6.0`）之间的残余音分偏差（cents）
    public let thirdPartialTuningErrorCents: Double
    /// 沿音条全长 `x/L in [0, 1]` 均匀采样的 33 点归一化厚度轮廓蓝图（供 CNC 制琴画布直接绘制拱形横截面！）
    public let thicknessProfile33Points: [Double]
    /// 下方配套封闭端四分之一波长铝合金共鸣管在计入开口法兰末端修正（`0.6133 * r`）后的精确切割物理长度（毫米 mm）
    public let stoppedResonatorTubeLengthMm: Double

    /// 构造音条拱形切削调音与共鸣管蓝图
    public init(
        voicingTargetTitle: String,
        uniformUncutRatios: [Double],
        optimalCenterThicknessRatio: Double,
        optimalArchSpanFraction: Double,
        shoulderContourModifier: Double,
        realizedModalRatios: [Double],
        secondPartialTuningErrorCents: Double,
        thirdPartialTuningErrorCents: Double,
        thicknessProfile33Points: [Double],
        stoppedResonatorTubeLengthMm: Double
    ) {
        self.voicingTargetTitle = voicingTargetTitle
        self.uniformUncutRatios = uniformUncutRatios
        self.optimalCenterThicknessRatio = optimalCenterThicknessRatio
        self.optimalArchSpanFraction = optimalArchSpanFraction
        self.shoulderContourModifier = shoulderContourModifier
        self.realizedModalRatios = realizedModalRatios
        self.secondPartialTuningErrorCents = secondPartialTuningErrorCents
        self.thirdPartialTuningErrorCents = thirdPartialTuningErrorCents
        self.thicknessProfile33Points = thicknessProfile33Points
        self.stoppedResonatorTubeLengthMm = stoppedResonatorTubeLengthMm
    }
}

/// 【职责说明】：收录 36 种世界名贵共鸣音木、钟铃青铜、恒弹游丝钢与声学陶瓷石英本构图鉴，并实现温湿度气候漂移推演与五模态 Rayleigh-Ritz + Jacobi 特征值马林巴/木琴拱形底切调音优化的制琴材料科学核心引擎。
/// 【设计模式】：材料本构数据库与变分有限元特征值优化引擎（Materials Acoustics Atlas & Rayleigh-Ritz Voicing Optimizer）。
/// 【设计原则】：遵循单一职责原则（SRP），通过真实高斯求积刚度/质量矩阵对角化计算变厚度弯曲模态，彻底杜绝假插值比率。
public struct TonewoodMetallurgyAndArchVoicingAtlas: Sendable {

    /// 构造无状态制琴冶金与音条调音引擎
    public init() {}

    // MARK: - 1. 36 种各向异性制琴音木、钟磬青铜、游丝合金与声学陶瓷权威图鉴 (MAT01 .. MAT36)

    /// 36 种制琴与精密钟表材料本构目录
    public static let all36Materials: [MetallurgicalAndTonewoodEntry] = [
        // I. 针叶音板共鸣软木 (MAT01..MAT06)
        .init(catalogNumber: 1, materialTitle: "Val di Fiemme Alpine Norway Spruce (Picea abies)", family: .coniferousSoundboardWood, densityKgPerM3: 405.0, longitudinalYoungsGPa: 14.2, radialTransverseYoungsGPa: 0.96, internalLossTangent: 0.0062, thermalPitchDriftPpmPerC: -35.0, humidityPitchShiftCentsPer10Rh: -14.5, organologicalApplication: "Stradivari violin bellies & concert harpsichord soundboards (R = 14.6)."),
        .init(catalogNumber: 2, materialTitle: "Alaskan Mastergrade Sitka Spruce (Picea sitchensis)", family: .coniferousSoundboardWood, densityKgPerM3: 435.0, longitudinalYoungsGPa: 13.4, radialTransverseYoungsGPa: 1.02, internalLossTangent: 0.0068, thermalPitchDriftPpmPerC: -38.0, humidityPitchShiftCentsPer10Rh: -13.8, organologicalApplication: "Steinway concert grand piano soundboards & steel-string tops."),
        .init(catalogNumber: 3, materialTitle: "High-Altitude Engelmann Spruce", family: .coniferousSoundboardWood, densityKgPerM3: 375.0, longitudinalYoungsGPa: 11.6, radialTransverseYoungsGPa: 0.88, internalLossTangent: 0.0065, thermalPitchDriftPpmPerC: -36.0, humidityPitchShiftCentsPer10Rh: -15.2, organologicalApplication: "Featherweight high-overtone classical guitar & lute soundboards."),
        .init(catalogNumber: 4, materialTitle: "Western Red Cedar (Thuja plicata)", family: .coniferousSoundboardWood, densityKgPerM3: 355.0, longitudinalYoungsGPa: 9.8, radialTransverseYoungsGPa: 0.82, internalLossTangent: 0.0074, thermalPitchDriftPpmPerC: -32.0, humidityPitchShiftCentsPer10Rh: -11.2, organologicalApplication: "Warm immediate-response concert guitar tops & organ gedackt pipes."),
        .init(catalogNumber: 5, materialTitle: "Aged Japanese Paulownia Kiri (Paulownia tomentosa)", family: .coniferousSoundboardWood, densityKgPerM3: 285.0, longitudinalYoungsGPa: 6.4, radialTransverseYoungsGPa: 0.62, internalLossTangent: 0.0082, thermalPitchDriftPpmPerC: -29.0, humidityPitchShiftCentsPer10Rh: -12.4, organologicalApplication: "13-string Koto & Guqin hollowed soundchests (ultra-high R = 16.6!)."),
        .init(catalogNumber: 6, materialTitle: "Adirondack Red Spruce (Picea rubens)", family: .coniferousSoundboardWood, densityKgPerM3: 450.0, longitudinalYoungsGPa: 14.8, radialTransverseYoungsGPa: 1.15, internalLossTangent: 0.0060, thermalPitchDriftPpmPerC: -34.0, humidityPitchShiftCentsPer10Rh: -13.0, organologicalApplication: "High-headroom bluegrass mandolin & archtop carved plates."),

        // II. 热带打击乐音条与琴弓硬木 (MAT07..MAT14)
        .init(catalogNumber: 7, materialTitle: "Honduran Rosewood (Dalbergia stevensoniana)", family: .tropicalTonebarHardwood, densityKgPerM3: 1020.0, longitudinalYoungsGPa: 20.4, radialTransverseYoungsGPa: 2.35, internalLossTangent: 0.0038, thermalPitchDriftPpmPerC: -42.0, humidityPitchShiftCentsPer10Rh: -8.6, organologicalApplication: "Unrivaled gold standard for 5-octave concert marimba & orchestral xylophone bars."),
        .init(catalogNumber: 8, materialTitle: "African Padauk (Pterocarpus soyauxii)", family: .tropicalTonebarHardwood, densityKgPerM3: 760.0, longitudinalYoungsGPa: 13.8, radialTransverseYoungsGPa: 1.68, internalLossTangent: 0.0056, thermalPitchDriftPpmPerC: -45.0, humidityPitchShiftCentsPer10Rh: -9.8, organologicalApplication: "Warm bass marimba & West African Gyil gourd-resonated xylophone slats."),
        .init(catalogNumber: 9, materialTitle: "Brazilian Pernambuco (Paubrasilia echinata)", family: .tropicalTonebarHardwood, densityKgPerM3: 1010.0, longitudinalYoungsGPa: 23.6, radialTransverseYoungsGPa: 2.50, internalLossTangent: 0.0032, thermalPitchDriftPpmPerC: -39.0, humidityPitchShiftCentsPer10Rh: -7.5, organologicalApplication: "Tourte master violin/cello bows with unmatched c_L = 4833 m/s & low loss."),
        .init(catalogNumber: 10, materialTitle: "Bosnian Flamed Maple (Acer pseudoplatanus)", family: .tropicalTonebarHardwood, densityKgPerM3: 615.0, longitudinalYoungsGPa: 11.2, radialTransverseYoungsGPa: 1.54, internalLossTangent: 0.0092, thermalPitchDriftPpmPerC: -48.0, humidityPitchShiftCentsPer10Rh: -16.0, organologicalApplication: "Cremonese violin backs, ribs, bridges & Viennese Flotenuhr woodwind pipes."),
        .init(catalogNumber: 11, materialTitle: "Mozambique Grenadilla / African Blackwood", family: .tropicalTonebarHardwood, densityKgPerM3: 1270.0, longitudinalYoungsGPa: 20.8, radialTransverseYoungsGPa: 2.95, internalLossTangent: 0.0036, thermalPitchDriftPpmPerC: -44.0, humidityPitchShiftCentsPer10Rh: -6.2, organologicalApplication: "Concert clarinet/oboe bores, castanets & high-register piccolo xylophones."),
        .init(catalogNumber: 12, materialTitle: "Gaboonese Ceylon Ebony (Diospyros crassiflora)", family: .tropicalTonebarHardwood, densityKgPerM3: 1180.0, longitudinalYoungsGPa: 18.9, radialTransverseYoungsGPa: 2.60, internalLossTangent: 0.0046, thermalPitchDriftPpmPerC: -46.0, humidityPitchShiftCentsPer10Rh: -7.9, organologicalApplication: "Fingerboards, tailpieces & dense woodblock transient resonators."),
        .init(catalogNumber: 13, materialTitle: "Lignum Vitae Guaiacum Self-Lubricating Heartwood", family: .tropicalTonebarHardwood, densityKgPerM3: 1290.0, longitudinalYoungsGPa: 16.5, radialTransverseYoungsGPa: 2.85, internalLossTangent: 0.0061, thermalPitchDriftPpmPerC: -50.0, humidityPitchShiftCentsPer10Rh: -5.4, organologicalApplication: "John Harrison H1–H3 sea-clock roller bearings & grasshopper pallets (oil-free!)."),
        .init(catalogNumber: 14, materialTitle: "Moso Smoked Bamboo Culm (Phyllostachys edulis)", family: .tropicalTonebarHardwood, densityKgPerM3: 720.0, longitudinalYoungsGPa: 17.8, radialTransverseYoungsGPa: 1.12, internalLossTangent: 0.0052, thermalPitchDriftPpmPerC: -30.0, humidityPitchShiftCentsPer10Rh: -10.5, organologicalApplication: "Balinese Jegogan / Angklung shook tubes & Shakuhachi bores."),

        // III. 铸造钟铃青铜与铜锣合金 (MAT15..MAT21)
        .init(catalogNumber: 15, materialTitle: "Hemony Carillon Bell Bronze (78% Cu · 22% Sn)", family: .castBellAndCymbalBronze, densityKgPerM3: 8680.0, longitudinalYoungsGPa: 104.0, radialTransverseYoungsGPa: 104.0, internalLossTangent: 0.00018, thermalPitchDriftPpmPerC: -158.0, humidityPitchShiftCentsPer10Rh: 0.0, organologicalApplication: "17th-century Flemish & modern concert carillon bells (Q > 5,500!)."),
        .init(catalogNumber: 16, materialTitle: "Zeng Hou Yi Dual-Tone Bianzhong Bronze (Cu-Sn14-Pb6)", family: .castBellAndCymbalBronze, densityKgPerM3: 8840.0, longitudinalYoungsGPa: 96.5, radialTransverseYoungsGPa: 96.5, internalLossTangent: 0.00058, thermalPitchDriftPpmPerC: -165.0, humidityPitchShiftCentsPer10Rh: 0.0, organologicalApplication: "6% dispersed lead globules accelerate high-partial decay so dual tones articulate fast melodies!"),
        .init(catalogNumber: 17, materialTitle: "Turkish B20 Quenched Beta-Bronze (80% Cu · 20% Sn + Ag)", family: .castBellAndCymbalBronze, densityKgPerM3: 8620.0, longitudinalYoungsGPa: 112.0, radialTransverseYoungsGPa: 112.0, internalLossTangent: 0.00032, thermalPitchDriftPpmPerC: -152.0, humidityPitchShiftCentsPer10Rh: 0.0, organologicalApplication: "Hand-hammered Istanbul/Wuhan cymbals, Tam-Tams & Javanese Gamelan Gangsa Perunggu."),
        .init(catalogNumber: 18, materialTitle: "Himalayan Seven-Metal Spun High-Tin Bronze", family: .castBellAndCymbalBronze, densityKgPerM3: 8710.0, longitudinalYoungsGPa: 108.5, radialTransverseYoungsGPa: 108.5, internalLossTangent: 0.00014, thermalPitchDriftPpmPerC: -155.0, humidityPitchShiftCentsPer10Rh: 0.0, organologicalApplication: "25-second singing bowls supporting rim stick-slip quadruple standing waves."),
        .init(catalogNumber: 19, materialTitle: "Horological Wheel Brass CuZn37 (C27200 Half-Hard)", family: .castBellAndCymbalBronze, densityKgPerM3: 8440.0, longitudinalYoungsGPa: 106.0, radialTransverseYoungsGPa: 106.0, internalLossTangent: 0.00045, thermalPitchDriftPpmPerC: -172.0, humidityPitchShiftCentsPer10Rh: 0.0, organologicalApplication: "Going-train wheels, Sainte-Croix pinned music-box cylinders & tourbillon bridges."),
        .init(catalogNumber: 20, materialTitle: "Phosphor Bronze C51000 Acoustic Reed & String", family: .castBellAndCymbalBronze, densityKgPerM3: 8860.0, longitudinalYoungsGPa: 110.0, radialTransverseYoungsGPa: 110.0, internalLossTangent: 0.00036, thermalPitchDriftPpmPerC: -160.0, humidityPitchShiftCentsPer10Rh: 0.0, organologicalApplication: "Harmonium/Chromelodeon free reeds & acoustic guitar wound bass cores."),
        .init(catalogNumber: 21, materialTitle: "Tempered 7075-T6 Vibraphone Alloy Aluminum", family: .castBellAndCymbalBronze, densityKgPerM3: 2810.0, longitudinalYoungsGPa: 71.7, radialTransverseYoungsGPa: 71.7, internalLossTangent: 0.00011, thermalPitchDriftPpmPerC: -215.0, humidityPitchShiftCentsPer10Rh: 0.0, organologicalApplication: "Concert vibraphone & metallophone tonebars (c_L = 5051 m/s, Q ~ 9,000!)."),

        // IV. 钟表特种恒弹钢与三问教堂音簧合金 (MAT22..MAT28)
        .init(catalogNumber: 22, materialTitle: "Nivarox-1 Paramagnetic Hairspring Alloy (Fe-Ni-Cr-Ti-Be)", family: .horologicalAlloyAndGongSteel, densityKgPerM3: 8150.0, longitudinalYoungsGPa: 198.0, radialTransverseYoungsGPa: 198.0, internalLossTangent: 0.00022, thermalPitchDriftPpmPerC: 0.55, humidityPitchShiftCentsPer10Rh: 0.0, organologicalApplication: "Reinhard Straumann self-compensating balance spring (< 0.6 ppm/C!)."),
        .init(catalogNumber: 23, materialTitle: "Guillaume Invar-36 Pendulum Rod (64% Fe · 36% Ni)", family: .horologicalAlloyAndGongSteel, densityKgPerM3: 8050.0, longitudinalYoungsGPa: 148.0, radialTransverseYoungsGPa: 148.0, internalLossTangent: 0.00040, thermalPitchDriftPpmPerC: 1.20, humidityPitchShiftCentsPer10Rh: 0.0, organologicalApplication: "1920 Nobel-winning observatory Riefler & Shortt pendulum rods."),
        .init(catalogNumber: 24, materialTitle: "Swedish Tempered Blue Cathedral Gong Steel (1.05% C)", family: .horologicalAlloyAndGongSteel, densityKgPerM3: 7850.0, longitudinalYoungsGPa: 208.0, radialTransverseYoungsGPa: 208.0, internalLossTangent: 0.00016, thermalPitchDriftPpmPerC: -132.0, humidityPitchShiftCentsPer10Rh: 0.0, organologicalApplication: "Minute repeater circular wire gongs & Sainte-Croix 144-tooth tuned music-box combs."),
        .init(catalogNumber: 25, materialTitle: "18K Rose Gold 5N Repeater Case & Gong Alloy", family: .horologicalAlloyAndGongSteel, densityKgPerM3: 15450.0, longitudinalYoungsGPa: 98.0, radialTransverseYoungsGPa: 98.0, internalLossTangent: 0.00048, thermalPitchDriftPpmPerC: -145.0, humidityPitchShiftCentsPer10Rh: 0.0, organologicalApplication: "Warm low-impedance mellow minute repeater soundboards & peripheral rotors."),
        .init(catalogNumber: 26, materialTitle: "Grade 5 Titanium Ti-6Al-4V Acoustic Minute Repeater", family: .horologicalAlloyAndGongSteel, densityKgPerM3: 4430.0, longitudinalYoungsGPa: 114.0, radialTransverseYoungsGPa: 114.0, internalLossTangent: 0.00019, thermalPitchDriftPpmPerC: -118.0, humidityPitchShiftCentsPer10Rh: 0.0, organologicalApplication: "High radiation-efficiency modern Grande Sonnerie cases (+6 dB louder than platinum!)."),
        .init(catalogNumber: 27, materialTitle: "Beryllium Copper C17200 Non-Magnetic Balance & Gong", family: .horologicalAlloyAndGongSteel, densityKgPerM3: 8250.0, longitudinalYoungsGPa: 131.0, radialTransverseYoungsGPa: 131.0, internalLossTangent: 0.00015, thermalPitchDriftPpmPerC: -140.0, humidityPitchShiftCentsPer10Rh: 0.0, organologicalApplication: "Glucydur precision balance wheels & non-sparking high-Q acoustic chimes."),
        .init(catalogNumber: 28, materialTitle: "Nitrided Handpan / Steelpan Sheet Steel", family: .horologicalAlloyAndGongSteel, densityKgPerM3: 7820.0, longitudinalYoungsGPa: 204.0, radialTransverseYoungsGPa: 204.0, internalLossTangent: 0.00028, thermalPitchDriftPpmPerC: -135.0, humidityPitchShiftCentsPer10Rh: 0.0, organologicalApplication: "1 : 2 : 3 oval dimple-tuned Hang & Trinidadian chrome-steel tenor pans."),

        // V. 非晶熔融石英、玻璃琴与水琴窟陶瓮陶瓷 (MAT29..MAT33)
        .init(catalogNumber: 29, materialTitle: "Optical Fused Silica Quartz (SiO2 Ultra-Pure)", family: .amorphousGlassAndCeramic, densityKgPerM3: 2203.0, longitudinalYoungsGPa: 72.8, radialTransverseYoungsGPa: 72.8, internalLossTangent: 0.000015, thermalPitchDriftPpmPerC: 78.0, humidityPitchShiftCentsPer10Rh: 0.0, organologicalApplication: "Crystal singing bowls & LIGO-grade ultra-high-Q (Q > 65,000!) reference resonators; positive thermal modulus!"),
        .init(catalogNumber: 30, materialTitle: "Benjamin Franklin Lead-Crystal Armonica Glass", family: .amorphousGlassAndCeramic, densityKgPerM3: 3120.0, longitudinalYoungsGPa: 62.0, radialTransverseYoungsGPa: 62.0, internalLossTangent: 0.00035, thermalPitchDriftPpmPerC: -42.0, humidityPitchShiftCentsPer10Rh: 0.0, organologicalApplication: "1761 rotating wet-finger glass Armonica bowls & Verrophone tubes."),
        .init(catalogNumber: 31, materialTitle: "Borosilicate Pyrex Cloud-Chamber Bowl Glass", family: .amorphousGlassAndCeramic, densityKgPerM3: 2230.0, longitudinalYoungsGPa: 64.0, radialTransverseYoungsGPa: 64.0, internalLossTangent: 0.00021, thermalPitchDriftPpmPerC: 18.0, humidityPitchShiftCentsPer10Rh: 0.0, organologicalApplication: "Harry Partch 1950 cut carboy Cloud-Chamber Bowls & glass marimbas."),
        .init(catalogNumber: 32, materialTitle: "Kyoto Bizen / Shigaraki High-Fired Suikinkutsu Stoneware", family: .amorphousGlassAndCeramic, densityKgPerM3: 2380.0, longitudinalYoungsGPa: 54.0, radialTransverseYoungsGPa: 54.0, internalLossTangent: 0.00085, thermalPitchDriftPpmPerC: -24.0, humidityPitchShiftCentsPer10Rh: -0.6, organologicalApplication: "Inverted buried Edo garden water-koto jars amplifying Minnaert droplet chirps."),
        .init(catalogNumber: 33, materialTitle: "Lingbi & Sibin Sonic Bianqing Limestone (CaCO3 Microcrystalline)", family: .amorphousGlassAndCeramic, densityKgPerM3: 2720.0, longitudinalYoungsGPa: 68.5, radialTransverseYoungsGPa: 68.5, internalLossTangent: 0.00042, thermalPitchDriftPpmPerC: -28.0, humidityPitchShiftCentsPer10Rh: -0.2, organologicalApplication: "Warring States L-shaped hanging jade/limestone chimes (Bianqing 135-deg obtuse apex)."),

        // VI. 单晶硅、蓝宝石与现代声学碳纤维复材 (MAT34..MAT36)
        .init(catalogNumber: 34, materialTitle: "DRIE SiO2-Compensated Monocrystalline Silicon [100]", family: .advancedSiliconAndComposite, densityKgPerM3: 2329.0, longitudinalYoungsGPa: 130.0, radialTransverseYoungsGPa: 169.0, internalLossTangent: 0.000022, thermalPitchDriftPpmPerC: 0.15, humidityPitchShiftCentsPer10Rh: 0.0, organologicalApplication: "Thermal-oxide-coated silicon hairsprings, buckling blades & 15 Hz monolithic oscillators."),
        .init(catalogNumber: 35, materialTitle: "Synthetic Corundum Ruby / Sapphire (Al2O3 Single Crystal)", family: .advancedSiliconAndComposite, densityKgPerM3: 3980.0, longitudinalYoungsGPa: 380.0, radialTransverseYoungsGPa: 345.0, internalLossTangent: 0.000018, thermalPitchDriftPpmPerC: -32.0, humidityPitchShiftCentsPer10Rh: 0.0, organologicalApplication: "Pallet jewels, transparent cathedral repeater watch cases & 9775 m/s ultra-fast wave plates."),
        .init(catalogNumber: 36, materialTitle: "Unidirectional Pitch-Carbon / Balsa Sandwich Soundboard", family: .advancedSiliconAndComposite, densityKgPerM3: 480.0, longitudinalYoungsGPa: 26.5, radialTransverseYoungsGPa: 1.85, internalLossTangent: 0.0041, thermalPitchDriftPpmPerC: -4.0, humidityPitchShiftCentsPer10Rh: 0.0, organologicalApplication: "Climate-immune tropical/arctic concert cello & marimba soundboards (R = 15.5, zero RH drift!).")
    ]

    // MARK: - 2. 温湿度气候微音分漂移推演器 (Climatic Pitch Drift Simulator)

    /// 计算选定材料制成的音板、音条或游丝在环境温度从 `20.0°C` 变至 `ambientCelsius` 且相对湿度从 `50% RH` 变至 `relativeHumidityPercent` 时的净物理频率与音分漂移（揭示为何弦乐团与玫瑰木马林巴同台在潮湿雨季会产生十余音分错位！）
    public static func simulateClimaticPitchDrift(
        material: MetallurgicalAndTonewoodEntry,
        referencePitchHzAt20C50Rh: Double = 440.0,
        ambientCelsius: Double,
        relativeHumidityPercent: Double
    ) -> (shiftedFrequencyHz: Double, netDriftCents: Double, thermalComponentCents: Double, humidityComponentCents: Double) {
        let baseHz = max(16.0, referencePitchHzAt20C50Rh.isFinite ? referencePitchHzAt20C50Rh : 440.0)
        let dTemp = min(max(ambientCelsius.isFinite ? ambientCelsius : 20.0, -30.0), 70.0) - 20.0
        let dRh10 = (min(max(relativeHumidityPercent.isFinite ? relativeHumidityPercent : 50.0, 5.0), 98.0) - 50.0) / 10.0

        let thermalRatio = 1.0 + (material.thermalPitchDriftPpmPerC * 1.0e-6) * dTemp
        let thermalCents = 1200.0 * Foundation.log2(max(0.8, thermalRatio))
        let humidityCents = material.humidityPitchShiftCentsPer10Rh * dRh10

        let totalCents = thermalCents + humidityCents
        let shiftedHz = baseHz * Foundation.pow(2.0, totalCents / 1200.0)
        return (shiftedHz, totalCents, thermalCents, humidityCents)
    }

    // MARK: - 3. 五模态 Rayleigh-Ritz + Jacobi 正交对角化马林巴/木琴拱形底切调音优化器

    /// 利用 6 阶自由梁欧拉-伯努利特征振型基函数的高斯求积变分矩阵 $K \mathbf{v} = \lambda M \mathbf{v}$（其中刚度加权 $h(x)^3$，质量加权 $h(x)$）与实对称广义特征值 Cholesky/Jacobi 精确旋转求解器，为马林巴（目标 `1 : 4.00 : 10.00` 双八度+三度调音）或管弦木琴（目标 `1 : 3.00 : 6.00` 十二度调音）自动搜索最优底部抛物线拱形切削轮廓并匹配四分之一波长封闭共鸣管物理长度！
    public static func optimizeTonebarUndercutArch(
        fundamentalPitchHz: Double = 220.0,
        targetIsMarimba1410: Bool = true,
        resonatorTubeInnerRadiusMm: Double = 26.0,
        airTemperatureCelsius: Double = 21.0
    ) -> TonebarArchVoicingBlueprint {
        let targetR2 = targetIsMarimba1410 ? 4.00 : 3.00
        let targetR3 = targetIsMarimba1410 ? 10.00 : 6.00
        let f0 = min(max(fundamentalPitchHz.isFinite ? fundamentalPitchHz : 220.0, 43.65), 2093.0)

        // 预计算 6 个自由两端（Free-Free）均匀梁解析标准正交基函数 phi_m(u) 及其二阶曲率导数 phi_m''(u) 在 40 个中点求积节点上的采样表！
        // 自由梁特征波数 beta_m * L:
        // m=1: 4.73004074, m=2: 7.85320462, m=3: 10.99560784, m=4: 14.13716549, m=5: 17.27875966, m=6: 20.42035225
        let betas: [Double] = [
            4.730040744862704,
            7.853204624095838,
            10.995607838001671,
            14.137165491257464,
            17.278759657399481,
            20.420352251041251
        ]
        let nBasis = 6
        let nQuad = 48

        var phiVal = Array(repeating: Array(repeating: 0.0, count: nQuad), count: nBasis)
        var phiD2  = Array(repeating: Array(repeating: 0.0, count: nQuad), count: nBasis)

        for m in 0..<nBasis {
            let b = betas[m]
            // 为避免高阶 cosh(20) 数值大数相减损失，改用指数稳定形式构建自由梁振型：
            // sigma_m = (cosh(b) - cos(b)) / (sinh(b) - sin(b)) ~ 1 - ...
            let expNegB = Foundation.exp(-b)
            // (cosh b - cos b)/(sinh b - sin b) = (1 + e^-2b - 2 e^-b cos b) / (1 - e^-2b - 2 e^-b sin b)
            let numS = 1.0 + expNegB * expNegB - 2.0 * expNegB * Foundation.cos(b)
            let denS = 1.0 - expNegB * expNegB - 2.0 * expNegB * Foundation.sin(b)
            let sigma = numS / denS

            for q in 0..<nQuad {
                let u = (Double(q) + 0.5) / Double(nQuad)
                let bx = b * u
                // cosh(bx) - sigma * sinh(bx) = 0.5*(1 - sigma)*e^{bx} + 0.5*(1 + sigma)*e^{-bx}
                // 由 1 - sigma = 2 * e^{-b} * (cos b - sin b - e^{-b}) / denS，令 e^{bx - b} = e^{-b(1-u)} 恒 <= 1 彻底消除上溢！
                let tailRight = (Foundation.cos(b) - Foundation.sin(b) - expNegB) / denS * Foundation.exp(-b * (1.0 - u))
                let tailLeft = 0.5 * (1.0 + sigma) * Foundation.exp(-bx)
                let hypCombo = tailRight + tailLeft
                // 二阶导中 sinh/cosh 符号不变，三角函数 cos/sin 变负！
                let baseShape = hypCombo + Foundation.cos(bx) - sigma * Foundation.sin(bx)
                let curvShape = (b * b) * (hypCombo - Foundation.cos(bx) + sigma * Foundation.sin(bx))

                phiVal[m][q] = baseShape
                phiD2[m][q] = curvShape
            }
        }

        // 定义参数化对称底切厚度函数 h(u; hMin, archHalfSpan, shoulder)：u in [0, 1]，中心在 u = 0.5
        func evaluateThickness(at u: Double, hMin: Double, halfSpan: Double, shoulder: Double) -> Double {
            let dist = abs(u - 0.5)
            guard dist < halfSpan else { return 1.0 }
            let xi = dist / max(0.05, halfSpan) // [0, 1]
            // 光滑余弦-四次双肩轮廓，保证在拱脚 xi=1 处斜率一阶连续无应力裂纹
            let smoothArch = 0.5 * (1.0 - Foundation.cos(Double.pi * xi))
            let shoulderPerturb = shoulder * Foundation.sin(2.0 * Double.pi * xi) * (1.0 - xi)
            let h = hMin + (1.0 - hMin) * Foundation.pow(smoothArch, 0.85) + shoulderPerturb
            return min(max(h, 0.14), 1.0)
        }

        // 给定一组切削参数，组装 6×6 Rayleigh-Ritz K 与 M 矩阵，经对称正定平方根白化 + Jacobi 旋转精确提取前 4 阶弯曲频率比！
        func solveModalRatios(hMin: Double, halfSpan: Double, shoulder: Double) -> [Double] {
            var matK = Array(repeating: Array(repeating: 0.0, count: nBasis), count: nBasis)
            var matM = Array(repeating: Array(repeating: 0.0, count: nBasis), count: nBasis)
            let du = 1.0 / Double(nQuad)

            var hArr = Array(repeating: 1.0, count: nQuad)
            var h3Arr = Array(repeating: 1.0, count: nQuad)
            for q in 0..<nQuad {
                let u = (Double(q) + 0.5) / Double(nQuad)
                let h = evaluateThickness(at: u, hMin: hMin, halfSpan: halfSpan, shoulder: shoulder)
                hArr[q] = h
                h3Arr[q] = h * h * h
            }

            for i in 0..<nBasis {
                for j in i..<nBasis {
                    var sumK = 0.0
                    var sumM = 0.0
                    for q in 0..<nQuad {
                        sumK += h3Arr[q] * phiD2[i][q] * phiD2[j][q]
                        sumM += hArr[q] * phiVal[i][q] * phiVal[j][q]
                    }
                    matK[i][j] = sumK * du
                    matK[j][i] = sumK * du
                    matM[i][j] = sumM * du
                    matM[j][i] = sumM * du
                }
            }

            let lambdas = solveGeneralizedSymmetricEigenvalues(stiffnessK: matK, massM: matM, dimension: nBasis)
            let omegas = lambdas.map { Foundation.sqrt(max(1.0e-6, $0)) }.sorted()
            let w0 = max(1.0e-6, omegas[0])
            return (0..<4).map { omegas[$0] / w0 }
        }

        let uncutRatios = solveModalRatios(hMin: 1.0, halfSpan: 0.35, shoulder: 0.0)

        // 两阶段粗细坐标下降优化器（搜索中心厚度比 hMin、拱跨度 halfSpan 与拱肩微雕 shoulder，使 f2/f1 与 f3/f1 同时逼近 1:4:10 或 1:3:6！）
        var bestHMin = targetIsMarimba1410 ? 0.30 : 0.52
        var bestSpan = targetIsMarimba1410 ? 0.36 : 0.31
        var bestShoulder = 0.0
        var bestRatios = uncutRatios
        var bestLoss = Double.greatestFiniteMagnitude

        let coarseH = targetIsMarimba1410 ? [0.22, 0.26, 0.30, 0.34, 0.38, 0.42, 0.46] : [0.42, 0.48, 0.54, 0.60, 0.66, 0.72]
        let coarseS = [0.26, 0.32, 0.37, 0.42]
        let coarseSh = [-0.06, -0.02, 0.0, 0.03, 0.06]

        for h in coarseH {
            for sp in coarseS {
                for sh in coarseSh {
                    let r = solveModalRatios(hMin: h, halfSpan: sp, shoulder: sh)
                    let c2 = 1200.0 * Foundation.log2(r[1] / targetR2)
                    let c3 = 1200.0 * Foundation.log2(r[2] / targetR3)
                    let loss = c2 * c2 + 0.65 * c3 * c3
                    if loss < bestLoss {
                        bestLoss = loss
                        bestHMin = h
                        bestSpan = sp
                        bestShoulder = sh
                        bestRatios = r
                    }
                }
            }
        }

        // 局部精细坐标搜索（3 轮逐次折半步长）
        var stepH = 0.025
        var stepSp = 0.025
        var stepSh = 0.020
        for _ in 0..<4 {
            for dh in [-stepH, 0.0, stepH] {
                for dsp in [-stepSp, 0.0, stepSp] {
                    for dsh in [-stepSh, 0.0, stepSh] {
                        let candH = min(max(bestHMin + dh, 0.16), 0.85)
                        let candSp = min(max(bestSpan + dsp, 0.18), 0.47)
                        let candSh = min(max(bestShoulder + dsh, -0.11), 0.11)
                        let r = solveModalRatios(hMin: candH, halfSpan: candSp, shoulder: candSh)
                        let c2 = 1200.0 * Foundation.log2(r[1] / targetR2)
                        let c3 = 1200.0 * Foundation.log2(r[2] / targetR3)
                        let loss = c2 * c2 + 0.65 * c3 * c3
                        if loss < bestLoss {
                            bestLoss = loss
                            bestHMin = candH
                            bestSpan = candSp
                            bestShoulder = candSh
                            bestRatios = r
                        }
                    }
                }
            }
            stepH *= 0.45
            stepSp *= 0.45
            stepSh *= 0.45
        }

        let err2Cents = 1200.0 * Foundation.log2(bestRatios[1] / targetR2)
        let err3Cents = 1200.0 * Foundation.log2(bestRatios[2] / targetR3)

        let profile33: [Double] = (0..<33).map { idx in
            let u = Double(idx) / 32.0
            return evaluateThickness(at: u, hMin: bestHMin, halfSpan: bestSpan, shoulder: bestShoulder)
        }

        // 计算下方匹配基频 f0 的一端封闭圆筒共鸣管切割长度：L_phys = c_air / (4 * f0) - 0.6133 * r_tube
        let tempC = min(max(airTemperatureCelsius.isFinite ? airTemperatureCelsius : 21.0, -10.0), 45.0)
        let cAirMmPerSec = 331_300.0 * Foundation.sqrt(1.0 + tempC / 273.15)
        let radiusMm = min(max(resonatorTubeInnerRadiusMm.isFinite ? resonatorTubeInnerRadiusMm : 26.0, 6.0), 90.0)
        let tubeLengthMm = max(18.0, (cAirMmPerSec / (4.0 * f0)) - 0.6133 * radiusMm)

        return TonebarArchVoicingBlueprint(
            voicingTargetTitle: targetIsMarimba1410
                ? "Concert Marimba Triple-Harmonic Arch (1 : 4.00 : 10.00)"
                : "Orchestral Xylophone Twelfth Arch (1 : 3.00 : 6.00)",
            uniformUncutRatios: uncutRatios,
            optimalCenterThicknessRatio: bestHMin,
            optimalArchSpanFraction: bestSpan,
            shoulderContourModifier: bestShoulder,
            realizedModalRatios: bestRatios,
            secondPartialTuningErrorCents: err2Cents,
            thirdPartialTuningErrorCents: err3Cents,
            thicknessProfile33Points: profile33,
            stoppedResonatorTubeLengthMm: tubeLengthMm
        )
    }

    // MARK: - Private Generalized Cholesky + Jacobi Symmetric Eigensolver

    private static func solveGeneralizedSymmetricEigenvalues(
        stiffnessK: [[Double]],
        massM: [[Double]],
        dimension n: Int
    ) -> [Double] {
        // 1. 对正定质量矩阵 M 执行 Cholesky 分解 M = L * L^T
        var cholL = Array(repeating: Array(repeating: 0.0, count: n), count: n)
        for i in 0..<n {
            for j in 0...i {
                var sum = massM[i][j]
                for k in 0..<j {
                    sum -= cholL[i][k] * cholL[j][k]
                }
                if i == j {
                    cholL[i][i] = Foundation.sqrt(max(1.0e-12, sum))
                } else {
                    cholL[i][j] = sum / cholL[j][j]
                }
            }
        }

        // 求下三角逆 L^{-1}
        var invL = Array(repeating: Array(repeating: 0.0, count: n), count: n)
        for i in 0..<n {
            invL[i][i] = 1.0 / cholL[i][i]
            for j in 0..<i {
                var sum = 0.0
                for k in j..<i {
                    sum -= cholL[i][k] * invL[k][j]
                }
                invL[i][j] = sum / cholL[i][i]
            }
        }

        // 2. 化为标准实对称特征值矩阵 A = L^{-1} * K * (L^{-1})^T
        var temp = Array(repeating: Array(repeating: 0.0, count: n), count: n)
        for i in 0..<n {
            for j in 0..<n {
                var s = 0.0
                for k in 0...i {
                    s += invL[i][k] * stiffnessK[k][j]
                }
                temp[i][j] = s
            }
        }
        var symA = Array(repeating: Array(repeating: 0.0, count: n), count: n)
        for i in 0..<n {
            for j in i..<n {
                var s = 0.0
                for k in 0...j {
                    s += temp[i][k] * invL[j][k]
                }
                symA[i][j] = s
                symA[j][i] = s
            }
        }

        // 3. 经典循环 Jacobi 正交 Givens 旋转消去所有非对角元（6×6 矩阵 12 轮扫描即收敛至 1e-14！）
        for _ in 0..<14 {
            for p in 0..<(n - 1) {
                for q in (p + 1)..<n {
                    let apq = symA[p][q]
                    if abs(apq) < 1.0e-13 { continue }
                    let app = symA[p][p]
                    let aqq = symA[q][q]
                    let tau = (aqq - app) / (2.0 * apq)
                    let t: Double
                    if tau >= 0.0 {
                        t = 1.0 / (tau + Foundation.sqrt(1.0 + tau * tau))
                    } else {
                        t = -1.0 / (-tau + Foundation.sqrt(1.0 + tau * tau))
                    }
                    let c = 1.0 / Foundation.sqrt(1.0 + t * t)
                    let s = t * c

                    symA[p][p] = app - t * apq
                    symA[q][q] = aqq + t * apq
                    symA[p][q] = 0.0
                    symA[q][p] = 0.0

                    for r in 0..<n where r != p && r != q {
                        let arp = symA[r][p]
                        let arq = symA[r][q]
                        let newRp = c * arp - s * arq
                        let newRq = s * arp + c * arq
                        symA[r][p] = newRp
                        symA[p][r] = newRp
                        symA[r][q] = newRq
                        symA[q][r] = newRq
                    }
                }
            }
        }

        return (0..<n).map { symA[$0][$0] }
    }
}
