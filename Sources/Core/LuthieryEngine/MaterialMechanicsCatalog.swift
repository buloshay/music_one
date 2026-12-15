import Foundation

/// 【职责说明】：分类标识制琴声学材料的五大物理微观结构家族。
/// 【设计模式】：材料学分类标签枚举（Acoustic Material Family Discriminator）。
/// 【设计原则】：遵循开闭原则（OCP），供制琴工坊筛选器、克拉尼阻尼模型与出厂机芯徽章共享语义。
public enum AcousticMaterialFamily: String, Codable, CaseIterable, Sendable, Identifiable {
    /// 正交各向异性天然共鸣音木（红木、紫檀、云杉、枫木等）
    case orthotropicTonewood = "Orthotropic Tonewood"
    /// 非晶态硅酸盐与水晶玻璃（京都硼硅玻璃、石英熔融玻璃、铅晶质玻璃）
    case silicateGlassAndCrystal = "Silicate Glass & Crystal"
    /// 铸造与锻造钟琴铜合金（高锡响铜、磷青铜、黄铜机芯合金）
    case bellBronzeAndBrass = "Bell Bronze & Brass"
    /// 锤锻氮化钢与特种钛铝合金（手碟氮化钢、颤音琴硬铝、钛音舌）
    case tunedSteelAndTitanium = "Tuned Steel & Alloy"
    /// 张力薄膜与天然陶质（小牛皮定音鼓膜、迈拉合成膜、信乐烧水琴窟陶胎）
    case tensionMembraneAndCeramic = "Membrane & Ceramic"

    /// Identifiable 协议唯一稳定英文键
    public var id: String { rawValue }
}

/// 【职责说明】：封装单一真实声学制琴材料的国际单位制（SI）连续介质力学常数与声辐射品质因数。
/// 【设计模式】：不可变科学参数规格对象（Physical Material Mechanics Specification）。
/// 【设计原则】：遵循单一职责原则（SRP），基于木材科学与声学手册真实实测物理量建模，杜绝随意编造无意义随机数。
public struct AcousticMaterialSpec: Sendable, Equatable, Codable, Identifiable {
    /// 材料唯一稳定标识符
    public let id: String
    /// 面向英文 UI 的标准声学材料名称
    public let englishName: String
    /// 所属物理材料家族
    public let family: AcousticMaterialFamily
    /// 体密度 rho (kg / m^3)
    public let densityKgPerM3: Double
    /// 顺纹或主轴杨氏弹性模量 E_x (GPa)
    public let youngsModulusExGPa: Double
    /// 横纹或次轴杨氏弹性模量 E_y (GPa)
    public let youngsModulusEyGPa: Double
    /// 面内剪切模量 G_xy (GPa)
    public let shearModulusGxyGPa: Double
    /// 主泊松比 nu_xy
    public let poissonRatio: Double
    /// 内摩擦损耗角正切 tan(delta) = Q^-1（数值越小余韵越悠长清亮）
    public let internalLossTangent: Double
    /// 映射至底层 C++17 `YoungsModulusNormalized` [0.0, 1.0] 的归一化刚度锚点
    public let normalizedEngineStiffness: Double

    /// 【业务意图】：构造经过正定性物理边界校验的声学材料力学规格。
    /// 【边界条件】：密度、弹性模量与损耗因子均强制限制在合理物理正值区间，防止开方或除零异常。
    /// 【副作用说明】：纯值初始化。
    public init(
        id: String,
        englishName: String,
        family: AcousticMaterialFamily,
        densityKgPerM3: Double,
        youngsModulusExGPa: Double,
        youngsModulusEyGPa: Double,
        shearModulusGxyGPa: Double,
        poissonRatio: Double,
        internalLossTangent: Double,
        normalizedEngineStiffness: Double
    ) {
        self.id = id
        self.englishName = englishName
        self.family = family
        self.densityKgPerM3 = max(120.0, densityKgPerM3)
        self.youngsModulusExGPa = max(0.05, youngsModulusExGPa)
        self.youngsModulusEyGPa = max(0.02, youngsModulusEyGPa)
        self.shearModulusGxyGPa = max(0.02, shearModulusGxyGPa)
        self.poissonRatio = min(max(poissonRatio, 0.02), 0.49)
        self.internalLossTangent = min(max(internalLossTangent, 1.0e-5), 0.15)
        self.normalizedEngineStiffness = min(max(normalizedEngineStiffness, 0.0), 1.0)
    }

    /// 顺纹纵波声速 c_L = sqrt(E_x / rho) (m/s)
    public var longitudinalWaveSpeedMetersPerSec: Double {
        let exPascals = youngsModulusExGPa * 1.0e9
        return (exPascals / densityKgPerM3).squareRoot()
    }

    /// 正交各向异性弯曲刚度比 E_x / E_y（各向同性玻璃与金属接近 1.0，云杉/红木可达 10 ~ 18）
    public var orthotropicAnisotropyRatio: Double {
        youngsModulusExGPa / max(0.01, youngsModulusEyGPa)
    }

    /// 声学品质因数 Q = 1 / tan(delta)
    public var mechanicalQualityFactorQ: Double {
        1.0 / internalLossTangent
    }

    /// 谢林声辐射效率品质指标 R = c_L / rho (m^4 / (kg * s))
    public var schellengRadiationRatio: Double {
        longitudinalWaveSpeedMetersPerSec / densityKgPerM3
    }
}

/// 【职责说明】：提供 24 种横跨音木、硼硅玻璃、青铜钟合金、手碟氮化钢与张力膜的权威制琴材料库及连续插值查询器。
/// 【设计模式】：不可变领域目录与插值策略（Curated Scientific Material Registry）。
/// 【设计原则】：遵循单一职责原则（SRP），为 Piece 2 制琴工坊、微音律粗糙度匹配与 48 套出厂机芯提供统一物理数据源。
public enum MaterialMechanicsCatalog {
    /// 全部 24 种精选制琴声学材料静态清单（按归一化刚度由柔暖至刚亮升序排列）
    public static let allMaterials: [AcousticMaterialSpec] = [
        AcousticMaterialSpec(
            id: "mat-01-calfskin-vellum",
            englishName: "Tuned Calfskin Vellum",
            family: .tensionMembraneAndCeramic,
            densityKgPerM3: 940.0,
            youngsModulusExGPa: 0.45,
            youngsModulusEyGPa: 0.42,
            shearModulusGxyGPa: 0.16,
            poissonRatio: 0.38,
            internalLossTangent: 0.0240,
            normalizedEngineStiffness: 0.04
        ),
        AcousticMaterialSpec(
            id: "mat-02-mylar-timpani",
            englishName: "Biaxial Mylar PET Film",
            family: .tensionMembraneAndCeramic,
            densityKgPerM3: 1390.0,
            youngsModulusExGPa: 3.10,
            youngsModulusEyGPa: 3.05,
            shearModulusGxyGPa: 1.12,
            poissonRatio: 0.37,
            internalLossTangent: 0.0145,
            normalizedEngineStiffness: 0.09
        ),
        AcousticMaterialSpec(
            id: "mat-03-western-red-cedar",
            englishName: "Western Red Cedar Soundboard",
            family: .orthotropicTonewood,
            densityKgPerM3: 350.0,
            youngsModulusExGPa: 8.40,
            youngsModulusEyGPa: 0.65,
            shearModulusGxyGPa: 0.62,
            poissonRatio: 0.34,
            internalLossTangent: 0.0078,
            normalizedEngineStiffness: 0.14
        ),
        AcousticMaterialSpec(
            id: "mat-04-engelmann-spruce",
            englishName: "Alpine Engelmann Spruce",
            family: .orthotropicTonewood,
            densityKgPerM3: 410.0,
            youngsModulusExGPa: 12.80,
            youngsModulusEyGPa: 0.78,
            shearModulusGxyGPa: 0.76,
            poissonRatio: 0.36,
            internalLossTangent: 0.0064,
            normalizedEngineStiffness: 0.19
        ),
        AcousticMaterialSpec(
            id: "mat-05-sitka-spruce",
            englishName: "Quarter-Sawn Sitka Spruce",
            family: .orthotropicTonewood,
            densityKgPerM3: 445.0,
            youngsModulusExGPa: 14.20,
            youngsModulusEyGPa: 0.92,
            shearModulusGxyGPa: 0.88,
            poissonRatio: 0.37,
            internalLossTangent: 0.0060,
            normalizedEngineStiffness: 0.23
        ),
        AcousticMaterialSpec(
            id: "mat-06- paulownia-kiri",
            englishName: "Aged Kiri Paulownia Koto Wood",
            family: .orthotropicTonewood,
            densityKgPerM3: 295.0,
            youngsModulusExGPa: 6.90,
            youngsModulusEyGPa: 0.58,
            shearModulusGxyGPa: 0.51,
            poissonRatio: 0.33,
            internalLossTangent: 0.0072,
            normalizedEngineStiffness: 0.27
        ),
        AcousticMaterialSpec(
            id: "mat-07-flamed-maple",
            englishName: "Bosnian Flamed Archtop Maple",
            family: .orthotropicTonewood,
            densityKgPerM3: 625.0,
            youngsModulusExGPa: 11.90,
            youngsModulusEyGPa: 1.55,
            shearModulusGxyGPa: 1.28,
            poissonRatio: 0.39,
            internalLossTangent: 0.0082,
            normalizedEngineStiffness: 0.32
        ),
        AcousticMaterialSpec(
            id: "mat-08-african-padauk",
            englishName: "Kiln-Seasoned African Padauk",
            family: .orthotropicTonewood,
            densityKgPerM3: 745.0,
            youngsModulusExGPa: 13.60,
            youngsModulusEyGPa: 1.62,
            shearModulusGxyGPa: 1.34,
            poissonRatio: 0.35,
            internalLossTangent: 0.0052,
            normalizedEngineStiffness: 0.37
        ),
        AcousticMaterialSpec(
            id: "mat-09-honduran-rosewood",
            englishName: "Honduran Marimba Rosewood",
            family: .orthotropicTonewood,
            densityKgPerM3: 980.0,
            youngsModulusExGPa: 19.40,
            youngsModulusEyGPa: 2.15,
            shearModulusGxyGPa: 1.85,
            poissonRatio: 0.36,
            internalLossTangent: 0.0031,
            normalizedEngineStiffness: 0.43
        ),
        AcousticMaterialSpec(
            id: "mat-10-african-blackwood",
            englishName: "Mozambique Grenadilla Wood",
            family: .orthotropicTonewood,
            densityKgPerM3: 1260.0,
            youngsModulusExGPa: 21.80,
            youngsModulusEyGPa: 2.65,
            shearModulusGxyGPa: 2.12,
            poissonRatio: 0.37,
            internalLossTangent: 0.0028,
            normalizedEngineStiffness: 0.48
        ),
        AcousticMaterialSpec(
            id: "mat-11-shigaraki-stoneware",
            englishName: "Shigaraki Suikinkutsu Stoneware",
            family: .tensionMembraneAndCeramic,
            densityKgPerM3: 2320.0,
            youngsModulusExGPa: 52.00,
            youngsModulusEyGPa: 51.40,
            shearModulusGxyGPa: 21.10,
            poissonRatio: 0.23,
            internalLossTangent: 0.0021,
            normalizedEngineStiffness: 0.54
        ),
        AcousticMaterialSpec(
            id: "mat-12-porcelain-celadon",
            englishName: "High-Fired Celadon Porcelain",
            family: .tensionMembraneAndCeramic,
            densityKgPerM3: 2460.0,
            youngsModulusExGPa: 68.50,
            youngsModulusEyGPa: 68.50,
            shearModulusGxyGPa: 27.80,
            poissonRatio: 0.23,
            internalLossTangent: 0.0012,
            normalizedEngineStiffness: 0.59
        ),
        AcousticMaterialSpec(
            id: "mat-13-lead-crystal-harmonica",
            englishName: "Franklin Armonica Lead Crystal",
            family: .silicateGlassAndCrystal,
            densityKgPerM3: 3120.0,
            youngsModulusExGPa: 59.00,
            youngsModulusEyGPa: 59.00,
            shearModulusGxyGPa: 23.80,
            poissonRatio: 0.24,
            internalLossTangent: 0.00095,
            normalizedEngineStiffness: 0.64
        ),
        AcousticMaterialSpec(
            id: "mat-14-kyoto-borosilicate",
            englishName: "Kyoto Furin Borosilicate Glass",
            family: .silicateGlassAndCrystal,
            densityKgPerM3: 2230.0,
            youngsModulusExGPa: 64.00,
            youngsModulusEyGPa: 64.00,
            shearModulusGxyGPa: 26.70,
            poissonRatio: 0.20,
            internalLossTangent: 0.00062,
            normalizedEngineStiffness: 0.68
        ),
        AcousticMaterialSpec(
            id: "mat-15-fused-quartz-silica",
            englishName: "Optical Fused Quartz Singing Bowl",
            family: .silicateGlassAndCrystal,
            densityKgPerM3: 2203.0,
            youngsModulusExGPa: 72.70,
            youngsModulusEyGPa: 72.70,
            shearModulusGxyGPa: 31.10,
            poissonRatio: 0.17,
            internalLossTangent: 0.00018,
            normalizedEngineStiffness: 0.73
        ),
        AcousticMaterialSpec(
            id: "mat-16-vibraphone-duralumin",
            englishName: "Anodized Vibraphone 2024 Alloy",
            family: .tunedSteelAndTitanium,
            densityKgPerM3: 2780.0,
            youngsModulusExGPa: 73.10,
            youngsModulusEyGPa: 73.10,
            shearModulusGxyGPa: 27.50,
            poissonRatio: 0.33,
            internalLossTangent: 0.00032,
            normalizedEngineStiffness: 0.77
        ),
        AcousticMaterialSpec(
            id: "mat-17-horological-brass",
            englishName: "Swiss Watchmaker C36000 Brass",
            family: .bellBronzeAndBrass,
            densityKgPerM3: 8500.0,
            youngsModulusExGPa: 97.00,
            youngsModulusEyGPa: 97.00,
            shearModulusGxyGPa: 37.00,
            poissonRatio: 0.34,
            internalLossTangent: 0.00055,
            normalizedEngineStiffness: 0.81
        ),
        AcousticMaterialSpec(
            id: "mat-18-phosphor-bronze-comb",
            englishName: "Tempered Music-Box Phosphor Bronze",
            family: .bellBronzeAndBrass,
            densityKgPerM3: 8860.0,
            youngsModulusExGPa: 112.00,
            youngsModulusEyGPa: 112.00,
            shearModulusGxyGPa: 42.00,
            poissonRatio: 0.34,
            internalLossTangent: 0.00040,
            normalizedEngineStiffness: 0.85
        ),
        AcousticMaterialSpec(
            id: "mat-19-balinese-kerawang-bronze",
            englishName: "Balinese Gamelan B22 Bell Bronze",
            family: .bellBronzeAndBrass,
            densityKgPerM3: 8740.0,
            youngsModulusExGPa: 106.00,
            youngsModulusEyGPa: 106.00,
            shearModulusGxyGPa: 39.80,
            poissonRatio: 0.33,
            internalLossTangent: 0.00026,
            normalizedEngineStiffness: 0.88
        ),
        AcousticMaterialSpec(
            id: "mat-20-carillon-cast-bronze",
            englishName: "Flemish Carillon High-Tin Bronze",
            family: .bellBronzeAndBrass,
            densityKgPerM3: 8820.0,
            youngsModulusExGPa: 109.00,
            youngsModulusEyGPa: 109.00,
            shearModulusGxyGPa: 41.20,
            poissonRatio: 0.33,
            internalLossTangent: 0.00022,
            normalizedEngineStiffness: 0.91
        ),
        AcousticMaterialSpec(
            id: "mat-21-grade5-titanium-shell",
            englishName: "Grade-5 Ti-6Al-4V Acoustic Shell",
            family: .tunedSteelAndTitanium,
            densityKgPerM3: 4430.0,
            youngsModulusExGPa: 113.80,
            youngsModulusEyGPa: 113.80,
            shearModulusGxyGPa: 44.00,
            poissonRatio: 0.34,
            internalLossTangent: 0.00029,
            normalizedEngineStiffness: 0.94
        ),
        AcousticMaterialSpec(
            id: "mat-22-nitrided-handpan-steel",
            englishName: "Gas-Nitrided Handpan DC04 Steel",
            family: .tunedSteelAndTitanium,
            densityKgPerM3: 7850.0,
            youngsModulusExGPa: 206.00,
            youngsModulusEyGPa: 206.00,
            shearModulusGxyGPa: 79.80,
            poissonRatio: 0.29,
            internalLossTangent: 0.00024,
            normalizedEngineStiffness: 0.96
        ),
        AcousticMaterialSpec(
            id: "mat-23-blued-clock-spring-steel",
            englishName: "Swiss Blued Hair-Spring High-C Steel",
            family: .tunedSteelAndTitanium,
            densityKgPerM3: 7840.0,
            youngsModulusExGPa: 211.00,
            youngsModulusEyGPa: 211.00,
            shearModulusGxyGPa: 81.50,
            poissonRatio: 0.29,
            internalLossTangent: 0.00019,
            normalizedEngineStiffness: 0.98
        ),
        AcousticMaterialSpec(
            id: "mat-24-beryllium-tuning-fork",
            englishName: "Reference Standard Tuning-Fork Alloy",
            family: .tunedSteelAndTitanium,
            densityKgPerM3: 8020.0,
            youngsModulusExGPa: 215.00,
            youngsModulusEyGPa: 215.00,
            shearModulusGxyGPa: 83.00,
            poissonRatio: 0.29,
            internalLossTangent: 0.00011,
            normalizedEngineStiffness: 1.00
        )
    ]

    /// 【业务意图】：根据归一化引擎刚度参数 [0.0, 1.0] 查找最邻近的代表性制琴材料规格。
    /// 【边界条件】：输入越界或非有限数时回退至默认京都硼硅风铃玻璃（Kyoto Furin Borosilicate Glass）。
    /// 【副作用说明】：纯只读查表。
    public static func nearestMaterial(forNormalizedStiffness normalized: Double) -> AcousticMaterialSpec {
        guard normalized.isFinite else {
            return allMaterials[13]
        }
        let clamped = min(max(normalized, 0.0), 1.0)
        var best = allMaterials[0]
        var bestDist = abs(best.normalizedEngineStiffness - clamped)

        for candidate in allMaterials.dropFirst() {
            let d = abs(candidate.normalizedEngineStiffness - clamped)
            if d < bestDist {
                bestDist = d
                best = candidate
            }
        }
        return best
    }

    /// 【业务意图】：按材料家族过滤返回子集目录（供 Piece 2 制琴工坊分类胶囊调用）。
    /// 【边界条件】：任意家族均保证返回至少 2 种以上真实材料。
    /// 【副作用说明】：纯函数过滤。
    public static func materials(in family: AcousticMaterialFamily) -> [AcousticMaterialSpec] {
        allMaterials.filter { $0.family == family }
    }
}
