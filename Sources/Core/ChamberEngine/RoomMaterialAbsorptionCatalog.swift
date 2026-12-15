import Foundation

/// 【职责说明】：标识声学共鸣箱与水琴窟腔壁建筑材料的四大物理吸声家族。
/// 【设计模式】：建筑声学材料分类枚举（Chamber Wall Material Category）。
/// 【设计原则】：遵循开闭原则（OCP），供共鸣箱壁面配置、多频段 Eyring-Sabine RT60 预测与 UI 材质徽章统一复用。
public enum ChamberWallMaterialCategory: String, CaseIterable, Codable, Sendable, Identifiable {
    /// 钟表金属机壳与高反射雕花铜壳
    case horologicalMetalEnclosure = "Horological Metal Case"
    /// 制琴共鸣音木箱体（云杉、胡桃木、扁柏、红木）
    case resonantTonewoodCabinet = "Resonant Tonewood Box"
    /// 埋地陶瓮与水琴窟石质蓄水腔（信乐烧、玄武岩、青瓷）
    case earthenCisternAndStone = "Earthenware & Stone Cistern"
    /// 阻尼吸音衬里（羊毛毡、软木衬垫、丝绒内胆）
    case dampedAcousticLining = "Damped Acoustic Lining"

    /// Identifiable 协议唯一键
    public var id: String { rawValue }
}

/// 【职责说明】：封装单一共鸣箱壁面材料在六个倍频程中心频段（125Hz ~ 4kHz）的实测 Sabine 吸声系数与声阻抗密度。
/// 【设计模式】：不可变建筑声学规格值对象（Octave-Band Absorption Specification）。
/// 【设计原则】：遵循单一职责原则（SRP），基于建筑与乐器腔体声学实测吸声曲线建模，支持多频段混响色彩定量预测。
public struct ChamberWallAbsorptionSpec: Sendable, Equatable, Codable, Identifiable {
    /// 壁面材质唯一标识符
    public let id: String
    /// 纯英文材质名称
    public let englishName: String
    /// 所属腔壁声学分类
    public let category: ChamberWallMaterialCategory
    /// 表面面密度（kg/m^2）
    public let surfaceDensityKgPerM2: Double
    /// 125 Hz 倍频程吸声系数 `[0.005, 0.98]`
    public let alpha125Hz: Double
    /// 250 Hz 倍频程吸声系数 `[0.005, 0.98]`
    public let alpha250Hz: Double
    /// 500 Hz 倍频程吸声系数 `[0.005, 0.98]`
    public let alpha500Hz: Double
    /// 1000 Hz 倍频程吸声系数 `[0.005, 0.98]`
    public let alpha1000Hz: Double
    /// 2000 Hz 倍频程吸声系数 `[0.005, 0.98]`
    public let alpha2000Hz: Double
    /// 4000 Hz 倍频程吸声系数 `[0.005, 0.98]`
    public let alpha4000Hz: Double
    /// 推荐映射的引擎 `SoundboxFDNSize` 锚点 `[0.05, 1.0]`
    public let suggestedEngineBoxSize: Double

    /// 【业务意图】：构造经过吸声系数物理边界 `[0.005, 0.98]` 钳位校验的壁面材料规格。
    /// 【边界条件】：严格避免 `alpha == 0` 或 `alpha == 1` 导致 Eyring 对数公式 `ln(1 - alpha)` 奇异。
    /// 【副作用说明】：纯不可变值构造。
    public init(
        id: String,
        name: String,
        category: ChamberWallMaterialCategory,
        density: Double,
        bands: (Double, Double, Double, Double, Double, Double),
        suggestedSize: Double
    ) {
        self.id = id
        self.englishName = name
        self.category = category
        self.surfaceDensityKgPerM2 = max(0.5, density)
        self.alpha125Hz = Self.clampAlpha(bands.0)
        self.alpha250Hz = Self.clampAlpha(bands.1)
        self.alpha500Hz = Self.clampAlpha(bands.2)
        self.alpha1000Hz = Self.clampAlpha(bands.3)
        self.alpha2000Hz = Self.clampAlpha(bands.4)
        self.alpha4000Hz = Self.clampAlpha(bands.5)
        self.suggestedEngineBoxSize = min(max(suggestedSize, 0.05), 1.0)
    }

    /// 六个标准倍频程吸声系数数组（对应 125, 250, 500, 1000, 2000, 4000 Hz）
    public var sixOctaveAlphas: [Double] {
        [alpha125Hz, alpha250Hz, alpha500Hz, alpha1000Hz, alpha2000Hz, alpha4000Hz]
    }

    /// 建筑声学标准语言/乐器核心频段平均吸声系数 NRC（250, 500, 1000, 2000 Hz 算术均值）
    public var noiseReductionCoefficientNRC: Double {
        (alpha250Hz + alpha500Hz + alpha1000Hz + alpha2000Hz) * 0.25
    }

    /// 高频温暖衰减比（`alpha4000Hz / alpha250Hz`，大于 1.5 表示温暖吸高音，小于 1.0 表示低频薄板共振吸收）
    public var trebleToBassAbsorptionTilt: Double {
        alpha4000Hz / max(0.005, alpha250Hz)
    }

    private static func clampAlpha(_ v: Double) -> Double {
        v.isFinite ? min(max(v, 0.005), 0.98) : 0.05
    }
}

/// 【职责说明】：封装亥姆霍兹埋地陶瓮（水琴窟）或音箱音孔空腔几何尺寸与理论共振基频计算结果。
/// 【设计模式】：物理腔体谐振蓝图值对象（Helmholtz Cavity Blueprint DTO）。
/// 【设计原则】：遵循单一职责原则（SRP），基于国际单位制升（L）、孔径毫米（mm）与末端修正系数输出精确声学频率。
public struct HelmholtzCavityBlueprint: Sendable, Equatable, Codable {
    /// 瓮腔内部有效空气容积（升 Liters）
    public let cavityVolumeLiters: Double
    /// 顶部滴水音孔直径（毫米 mm）
    public let apertureDiameterMillimeters: Double
    /// 瓮壁音孔颈部物理厚度（毫米 mm）
    public let neckThicknessMillimeters: Double
    /// 含法兰末端辐射修正后的等效声学颈长（毫米 mm）
    public let effectiveNeckLengthMillimeters: Double
    /// 亥姆霍兹空腔主共振基频（Hz）
    public let helmholtzFundamentalHz: Double
    /// 瓮体纵向驻波一阶管模频率（Hz）
    public let axialStandingWaveModeHz: Double
}

/// 【职责说明】：提供 16 种真实钟表铜壳、制琴木箱、信乐烧水琴窟陶瓮及阻尼衬垫吸声目录，并求解多频段 Eyring-Norris 混响曲线与亥姆霍兹瓮腔共振物理量。
/// 【设计模式】：不可变科学目录与建筑声学求解器（Chamber Absorption Catalog & Eyring/Helmholtz Solver）。
/// 【设计原则】：遵循单一职责原则（SRP），为 Piece 4 空间声学工作台提供与底层 8x8 FDN 互补的物理几何标定。
public enum RoomMaterialAbsorptionCatalog {
    /// 标准六个倍频程中心频率（Hz）
    public static let standardOctaveCenterHz: [Double] = [125.0, 250.0, 500.0, 1000.0, 2000.0, 4000.0]

    /// 16 种权威共鸣箱与石窟壁面吸声材料静态库
    public static let allWallMaterials: [ChamberWallAbsorptionSpec] = [
        ChamberWallAbsorptionSpec(
            id: "wall-01-guilloche-brass-case", name: "Geneva Engine-Turned Brass Case", category: .horologicalMetalEnclosure,
            density: 25.5, bands: (0.012, 0.014, 0.018, 0.022, 0.028, 0.035), suggestedSize: 0.14
        ),
        ChamberWallAbsorptionSpec(
            id: "wall-02-sterling-silver-hunter", name: "Polished Sterling Pocket Hunter", category: .horologicalMetalEnclosure,
            density: 31.4, bands: (0.010, 0.012, 0.015, 0.019, 0.024, 0.030), suggestedSize: 0.12
        ),
        ChamberWallAbsorptionSpec(
            id: "wall-03-cast-bell-bronze-dome", name: "Cast Bell-Bronze Belfry Vault", category: .horologicalMetalEnclosure,
            density: 52.0, bands: (0.015, 0.016, 0.020, 0.025, 0.031, 0.039), suggestedSize: 0.76
        ),
        ChamberWallAbsorptionSpec(
            id: "wall-04-anodized-titanium-chassis", name: "Brushed Grade-5 Titanium Chassis", category: .horologicalMetalEnclosure,
            density: 17.7, bands: (0.014, 0.017, 0.021, 0.026, 0.032, 0.041), suggestedSize: 0.22
        ),
        ChamberWallAbsorptionSpec(
            id: "wall-05-alpine-spruce-soundbox", name: "Ribbed Alpine Spruce Soundbox", category: .resonantTonewoodCabinet,
            density: 3.8, bands: (0.180, 0.140, 0.095, 0.075, 0.068, 0.065), suggestedSize: 0.42
        ),
        ChamberWallAbsorptionSpec(
            id: "wall-06-swiss-walnut-musicbox", name: "Sainte-Croix Burl Walnut Cabinet", category: .resonantTonewoodCabinet,
            density: 6.4, bands: (0.145, 0.115, 0.088, 0.078, 0.074, 0.072), suggestedSize: 0.36
        ),
        ChamberWallAbsorptionSpec(
            id: "wall-07-kyoto-hinoki-pavilion", name: "Aged Kyoto Hinoki Cypress Hall", category: .resonantTonewoodCabinet,
            density: 4.9, bands: (0.160, 0.128, 0.092, 0.080, 0.076, 0.078), suggestedSize: 0.58
        ),
        ChamberWallAbsorptionSpec(
            id: "wall-08-honduran-mahogany-console", name: "French-Polished Mahogany Plinth", category: .resonantTonewoodCabinet,
            density: 7.2, bands: (0.130, 0.105, 0.082, 0.072, 0.069, 0.068), suggestedSize: 0.46
        ),
        ChamberWallAbsorptionSpec(
            id: "wall-09-shigaraki-unglazed-jar", name: "Buried Shigaraki Earthenware Jar", category: .earthenCisternAndStone,
            density: 38.0, bands: (0.024, 0.028, 0.036, 0.048, 0.062, 0.078), suggestedSize: 0.68
        ),
        ChamberWallAbsorptionSpec(
            id: "wall-10-celadon-glazed-cistern", name: "Vitrified Celadon Porcelain Jar", category: .earthenCisternAndStone,
            density: 41.5, bands: (0.014, 0.016, 0.020, 0.024, 0.029, 0.036), suggestedSize: 0.64
        ),
        ChamberWallAbsorptionSpec(
            id: "wall-11-kurama-wet-granite-basin", name: "Wet Kurama Granite & River Gravel", category: .earthenCisternAndStone,
            density: 78.0, bands: (0.018, 0.022, 0.030, 0.042, 0.058, 0.074), suggestedSize: 0.82
        ),
        ChamberWallAbsorptionSpec(
            id: "wall-12-subterranean-basalt-vault", name: "Subterranean Basalt Stone Cistern", category: .earthenCisternAndStone,
            density: 96.0, bands: (0.012, 0.014, 0.018, 0.023, 0.030, 0.042), suggestedSize: 0.94
        ),
        ChamberWallAbsorptionSpec(
            id: "wall-13-baize-wool-felt-case", name: "Watchmaker Baize Wool-Felt Lining", category: .dampedAcousticLining,
            density: 2.1, bands: (0.085, 0.165, 0.340, 0.560, 0.710, 0.790), suggestedSize: 0.18
        ),
        ChamberWallAbsorptionSpec(
            id: "wall-14-portuguese-cork-baffle", name: "Natural Micro-Porous Cork Baffle", category: .dampedAcousticLining,
            density: 2.8, bands: (0.070, 0.130, 0.260, 0.410, 0.530, 0.610), suggestedSize: 0.28
        ),
        ChamberWallAbsorptionSpec(
            id: "wall-15-tatami-woven-igusa", name: "Kyoto Woven Tatami & Shoji Paper", category: .dampedAcousticLining,
            density: 5.5, bands: (0.195, 0.220, 0.255, 0.310, 0.380, 0.440), suggestedSize: 0.52
        ),
        ChamberWallAbsorptionSpec(
            id: "wall-16-velvet-instrument-vault", name: "Silk-Velvet Collector Display Vault", category: .dampedAcousticLining,
            density: 1.9, bands: (0.065, 0.140, 0.310, 0.520, 0.680, 0.760), suggestedSize: 0.24
        )
    ]

    /// 【业务意图】：根据引擎归一化箱体尺寸 `[0.05, 1.0]` 匹配最贴近的物理壁面吸声材料规格。
    /// 【边界条件】：越界或 NaN 输入安全回退至信乐烧水琴窟陶瓮规格。
    /// 【副作用说明】：纯只读查表。
    public static func nearestWallMaterial(forEngineBoxSize boxSize: Double) -> ChamberWallAbsorptionSpec {
        guard boxSize.isFinite else { return allWallMaterials[8] }
        let clamped = min(max(boxSize, 0.05), 1.0)
        var best = allWallMaterials[0]
        var bestDist = abs(best.suggestedEngineBoxSize - clamped)
        for item in allWallMaterials.dropFirst() {
            let dist = abs(item.suggestedEngineBoxSize - clamped)
            if dist < bestDist {
                bestDist = dist
                best = item
            }
        }
        return best
    }

    /// 【业务意图】：应用 Eyring-Norris 室内与腔体声学方程（含高频空气湿度衰减项 `4mV`）求解六个倍频程的理论 RT60 秒数。
    /// 【边界条件】：等效腔体特征边长限制在 `[0.08, 18.0]` 米，相对湿度限制在 `[10%, 98%]`。
    /// 【副作用说明】：返回长度为 6 的倍频程 RT60 数组（秒）。
    public static func computeSixOctaveEyringRT60(
        material: ChamberWallAbsorptionSpec,
        characteristicLengthMeters: Double,
        relativeHumidityPercent: Double = 62.0
    ) -> [Double] {
        let sideL = min(max(characteristicLengthMeters, 0.08), 18.0)
        let humidity = min(max(relativeHumidityPercent, 10.0), 98.0)
        // 按黄金长宽高比例 1 : 1.28 : 1.62 计算等效腔体体积 V 与总内表面积 S
        let lx = sideL
        let ly = sideL * 1.28
        let lz = sideL * 1.62
        let volumeM3 = lx * ly * lz
        let surfaceM2 = 2.0 * (lx * ly + ly * lz + lz * lx)

        // 空气分子弛豫高频吸声系数 m (Np/m) 随湿度微调
        let humidityFactor = 1.35 - 0.55 * (humidity / 100.0)
        let airAttenuationM: [Double] = [
            0.0001, 0.0003, 0.0007,
            0.0014 * humidityFactor,
            0.0032 * humidityFactor,
            0.0086 * humidityFactor
        ]

        let alphas = material.sixOctaveAlphas
        return (0..<6).map { band in
            let alpha = min(max(alphas[band], 0.005), 0.98)
            let eyringDenom = -surfaceM2 * Foundation.log(1.0 - alpha) + 4.0 * airAttenuationM[band] * volumeM3
            let rt60 = (0.161 * volumeM3) / max(1.0e-6, eyringDenom)
            return min(max(rt60, 0.03), 14.0)
        }
    }

    /// 【业务意图】：计算信乐烧水琴窟埋地陶瓮（近似圆柱穹顶腔 + 顶部单圆滴水孔）的精确亥姆霍兹空腔共振基频与一阶轴向驻波模。
    /// 【边界条件】：容积钳位在 `[8.0, 240.0]` 升，滴水孔直径钳位在 `[12.0, 110.0]` 毫米，壁厚钳位在 `[6.0, 45.0]` 毫米。
    /// 【副作用说明】：纯物理公式无状态计算（20°C 湿润瓮腔声速 `c = 343.8 m/s`）。
    public static func designSuikinkutsuHelmholtzJar(
        volumeLiters: Double,
        apertureDiameterMm: Double,
        wallThicknessMm: Double,
        jarHeightMm: Double = 540.0
    ) -> HelmholtzCavityBlueprint {
        let volL = min(max(volumeLiters, 8.0), 240.0)
        let diamMm = min(max(apertureDiameterMm, 12.0), 110.0)
        let thickMm = min(max(wallThicknessMm, 6.0), 45.0)
        let heightM = min(max(jarHeightMm, 180.0), 1400.0) * 1.0e-3

        let speedOfSound = 343.8
        let volumeM3 = volL * 1.0e-3
        let radiusM = (diamMm * 0.5) * 1.0e-3
        let areaM2 = Double.pi * radiusM * radiusM
        // 双侧法兰孔口瑞利辐射质量末端修正：L_eff = t + 1.7 * a
        let neckM = thickMm * 1.0e-3
        let effectiveNeckM = neckM + 1.70 * radiusM

        let helmholtzHz = (speedOfSound / (2.0 * Double.pi)) * (areaM2 / max(1.0e-9, volumeM3 * effectiveNeckM)).squareRoot()
        let axialModeHz = speedOfSound / (2.0 * heightM)

        return HelmholtzCavityBlueprint(
            cavityVolumeLiters: volL,
            apertureDiameterMillimeters: diamMm,
            neckThicknessMillimeters: thickMm,
            effectiveNeckLengthMillimeters: effectiveNeckM * 1.0e3,
            helmholtzFundamentalHz: helmholtzHz,
            axialStandingWaveModeHz: axialModeHz
        )
    }
}
