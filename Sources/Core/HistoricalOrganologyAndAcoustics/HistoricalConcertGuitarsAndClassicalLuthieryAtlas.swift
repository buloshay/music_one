import Foundation

/// 【职责说明】定义吉他与拨弦琴箱面板的内部音梁支撑拓扑，涵盖托雷斯扇形音梁、马丁 X 形音梁、格栅音梁与双层蜂窝面板。
/// 【设计模式】代数枚举模式（Algebraic Enum）。
/// 【设计原则】单一职责原则（SRP）：区分不同力学支撑体系对面板纵横刚度比与低频偶极共振的影响。
public enum GuitarTopBracingArchitecture: String, CaseIterable, Sendable, Codable {
    /// 托雷斯 7 根经典扇形音梁（Torres 7-Strut Fan Bracing）。
    case torresFanBracing
    /// 澳洲斯莫曼碳纤轻木格栅音梁（Smallman Balsa-Carbon Lattice）。
    case balsaCarbonLattice
    /// 德国双层面板 Nomex 芳纶蜂窝夹芯（Double-Top Nomex Sandwich）。
    case doubleTopNomexSandwich
    /// 马丁经典扇贝形 X 交叉音梁（Scalloped X-Bracing，钢弦民谣标准）。
    case scallopedSteelXBracing
    /// 拱面爵士琴平行纵梁或 X 梁（Carved Archtop Parallel Tone Bars）。
    case carvedArchtopParallelBars
    /// 弗拉门戈薄云杉低阻尼 5 扇梁（Flamenco Blanca Light Fan）。
    case flamencoLightFan

    /// 英文可读音梁架构名称。
    public var displayName: String {
        switch self {
        case .torresFanBracing:
            return "Torres 7-Strut Fan Bracing"
        case .balsaCarbonLattice:
            return "Balsa-Carbon Lattice Bracing"
        case .doubleTopNomexSandwich:
            return "Double-Top Nomex Honeycomb"
        case .scallopedSteelXBracing:
            return "Scalloped X-Bracing (Steel)"
        case .carvedArchtopParallelBars:
            return "Carved Archtop Tone Bars"
        case .flamencoLightFan:
            return "Flamenco Blanca Light Fan"
        }
    }
}

/// 【职责说明】封装历史著名古典、弗拉门戈、民谣与爵士拱面吉他的制琴声学档案规格。
/// 【设计模式】不可变目录实体（Immutable Catalog Entry）。
/// 【设计原则】制琴计量保真原则：保留精确有效弦长、面板木材、音孔直径、箱体容积与主空气/面板共振基频。
public struct HistoricalConcertGuitarSpec: Identifiable, Sendable, Codable, Equatable {
    /// 吉他档案唯一标识。
    public let id: String
    /// 制琴师与名琴型号（纯英文）。
    public let luthierAndModel: String
    /// 制作年份。
    public let yearBuilt: Int
    /// 面板材质（例如 "Alpine Spruce", "Western Red Cedar", "Adirondack Spruce"）。
    public let soundboardWood: String
    /// 背侧板材质。
    public let backAndSidesWood: String
    /// 面板音梁拓扑类型。
    public let bracingArchitecture: GuitarTopBracingArchitecture
    /// 有效弦长（毫米，Scale Length）。
    public let scaleLengthMillimeters: Double
    /// 共鸣箱内部空气容积（升，Liters）。
    public let cavityVolumeLiters: Double
    /// 音孔等效直径（毫米，F 孔拱面琴取等效面积直径）。
    public let soundholeEquivalentDiameterMm: Double
    /// 面板等效有效质量（克，主单极振动模 $T(1,1)$）。
    public let topModalMassGrams: Double
    /// 实测耦合空气共振 $A_0$（赫兹）。
    public let measuredAirModeA0Hz: Double
    /// 实测主面板偶极共振 $T(1,1)$（赫兹）。
    public let measuredTopModeT11Hz: Double

    /// 初始化历史吉他声学规格。
    public init(
        id: String,
        luthierAndModel: String,
        yearBuilt: Int,
        soundboardWood: String,
        backAndSidesWood: String,
        bracingArchitecture: GuitarTopBracingArchitecture,
        scaleLengthMillimeters: Double,
        cavityVolumeLiters: Double,
        soundholeEquivalentDiameterMm: Double,
        topModalMassGrams: Double,
        measuredAirModeA0Hz: Double,
        measuredTopModeT11Hz: Double
    ) {
        self.id = id
        self.luthierAndModel = luthierAndModel
        self.yearBuilt = yearBuilt
        self.soundboardWood = soundboardWood
        self.backAndSidesWood = backAndSidesWood
        self.bracingArchitecture = bracingArchitecture
        self.scaleLengthMillimeters = scaleLengthMillimeters
        self.cavityVolumeLiters = cavityVolumeLiters
        self.soundholeEquivalentDiameterMm = soundholeEquivalentDiameterMm
        self.topModalMassGrams = topModalMassGrams
        self.measuredAirModeA0Hz = measuredAirModeA0Hz
        self.measuredTopModeT11Hz = measuredTopModeT11Hz
    }
}

/// 【职责说明】封装吉他面板-箱体空气双自由度耦合共振器（Christensen-Vistisen 二自由度模型）求解结果。
/// 【设计模式】物理求解结果对象（Physics Result DTO）。
/// 【设计原则】力学耦合透明原则：输出未耦合与耦合后的低频空气模 $f_-$、主面板模 $f_+$ 及低音扩展比。
public struct GuitarCoupledBoxResonanceReport: Sendable, Codable, Equatable {
    /// 刚性壁理论亥姆霍兹空气频率 $f_H$（赫兹）。
    public let rigidWallHelmholtzHz: Double
    /// 耦合后的实际下支空气共振 $f_-$（即 $A_0$，赫兹）。
    public let coupledLowerModeA0Hz: Double
    /// 耦合后的实际上支面板主共振 $f_+$（即 $T(1,1)$，赫兹）。
    public let coupledUpperModeT11Hz: Double
    /// 双峰频率分离比 $f_+ / f_-$（理想古典琴通常位于 1.75 至 2.05 即近八度）。
    public let modalSplitRatio: Double
    /// 面板柔顺度导致的空气峰下移量（赫兹）。
    public let compliantWallShiftHz: Double

    /// 初始化吉他双自由度耦合共振报告。
    public init(
        rigidWallHelmholtzHz: Double,
        coupledLowerModeA0Hz: Double,
        coupledUpperModeT11Hz: Double,
        modalSplitRatio: Double,
        compliantWallShiftHz: Double
    ) {
        self.rigidWallHelmholtzHz = rigidWallHelmholtzHz
        self.coupledLowerModeA0Hz = coupledLowerModeA0Hz
        self.coupledUpperModeT11Hz = coupledUpperModeT11Hz
        self.modalSplitRatio = modalSplitRatio
        self.compliantWallShiftHz = compliantWallShiftHz
    }
}

/// 【职责说明】封装吉他琴码下弦枕八度音准补偿量（Saddle Intonation Compensation）计算结果。
/// 【设计模式】制琴工艺计算结果（Luthiery Result DTO）。
/// 【设计原则】几何与弹性力学结合原则：基于弦高按压拉伸应变与弦芯刚度推导精确的琴码后移毫米数。
public struct GuitarSaddleCompensationReport: Sendable, Codable, Equatable {
    /// 标称有效弦长（毫米）。
    public let nominalScaleLengthMillimeters: Double
    /// 第 12 品处按弦导致的几何张力增量音分偏高（无补偿时，音分）。
    public let uncompensatedTwelfthFretSharpCents: Double
    /// 推荐琴码下弦枕向后补偿位移 $\Delta L$（毫米）。
    public let recommendedSaddleSetbackMillimeters: Double
    /// 补偿后的实际物理弦长（毫米）。
    public let compensatedPhysicalLengthMillimeters: Double
    /// 补偿后第 12 品残余音准误差（音分，理想接近 0）。
    public let residualIntonationErrorCents: Double

    /// 初始化琴码音准补偿报告。
    public init(
        nominalScaleLengthMillimeters: Double,
        uncompensatedTwelfthFretSharpCents: Double,
        recommendedSaddleSetbackMillimeters: Double,
        compensatedPhysicalLengthMillimeters: Double,
        residualIntonationErrorCents: Double
    ) {
        self.nominalScaleLengthMillimeters = nominalScaleLengthMillimeters
        self.uncompensatedTwelfthFretSharpCents = uncompensatedTwelfthFretSharpCents
        self.recommendedSaddleSetbackMillimeters = recommendedSaddleSetbackMillimeters
        self.compensatedPhysicalLengthMillimeters = compensatedPhysicalLengthMillimeters
        self.residualIntonationErrorCents = residualIntonationErrorCents
    }
}

/// 【职责说明】历史音乐会古典吉他、弗拉门戈吉他、钢弦与拱面爵士吉他声学档案及耦合共振/琴码补偿计算引擎。
/// 【设计模式】无状态领域制琴物理引擎（Stateless Luthiery Engine）。
/// 【设计原则】声学第一性原理：采用 Christensen-Vistisen 二自由度耦合特征值与弦张力弹性伸长方程。
public enum HistoricalConcertGuitarsAndClassicalLuthieryAtlas: Sendable {
    /// 16 把载入制琴史的经典古典、弗拉门戈、民谣与拱面吉他规格目录。
    public static let allHistoricalGuitars: [HistoricalConcertGuitarSpec] = [
        HistoricalConcertGuitarSpec(
            id: "gtr_torres_fe17_1864",
            luthierAndModel: "Antonio de Torres FE 17 (Tarrega)",
            yearBuilt: 1864,
            soundboardWood: "European Alpine Spruce",
            backAndSidesWood: "Flamed European Maple",
            bracingArchitecture: .torresFanBracing,
            scaleLengthMillimeters: 650.0,
            cavityVolumeLiters: 13.8,
            soundholeEquivalentDiameterMm: 84.0,
            topModalMassGrams: 118.0,
            measuredAirModeA0Hz: 98.0,
            measuredTopModeT11Hz: 186.0
        ),
        HistoricalConcertGuitarSpec(
            id: "gtr_torres_la_leona_1856",
            luthierAndModel: "Antonio de Torres La Leona FE 04",
            yearBuilt: 1856,
            soundboardWood: "European Spruce (Tornavoz)",
            backAndSidesWood: "Spanish Cypress",
            bracingArchitecture: .torresFanBracing,
            scaleLengthMillimeters: 648.0,
            cavityVolumeLiters: 13.2,
            soundholeEquivalentDiameterMm: 82.0,
            topModalMassGrams: 112.0,
            measuredAirModeA0Hz: 92.0,
            measuredTopModeT11Hz: 182.0
        ),
        HistoricalConcertGuitarSpec(
            id: "gtr_hauser_i_1937",
            luthierAndModel: "Hermann Hauser I 1937 (Segovia)",
            yearBuilt: 1937,
            soundboardWood: "Bavarian Alpine Spruce",
            backAndSidesWood: "Brazilian Rosewood",
            bracingArchitecture: .torresFanBracing,
            scaleLengthMillimeters: 650.0,
            cavityVolumeLiters: 14.5,
            soundholeEquivalentDiameterMm: 85.0,
            topModalMassGrams: 124.0,
            measuredAirModeA0Hz: 96.5,
            measuredTopModeT11Hz: 194.0
        ),
        HistoricalConcertGuitarSpec(
            id: "gtr_santos_hernandez_1924",
            luthierAndModel: "Santos Hernandez Flamenco Blanca",
            yearBuilt: 1924,
            soundboardWood: "Light German Spruce",
            backAndSidesWood: "Spanish Cypress",
            bracingArchitecture: .flamencoLightFan,
            scaleLengthMillimeters: 655.0,
            cavityVolumeLiters: 12.6,
            soundholeEquivalentDiameterMm: 86.0,
            topModalMassGrams: 98.0,
            measuredAirModeA0Hz: 106.0,
            measuredTopModeT11Hz: 205.0
        ),
        HistoricalConcertGuitarSpec(
            id: "gtr_ramirez_iii_1966",
            luthierAndModel: "Jose Ramirez III 1A Concert",
            yearBuilt: 1966,
            soundboardWood: "Western Red Cedar",
            backAndSidesWood: "Brazilian Rosewood",
            bracingArchitecture: .torresFanBracing,
            scaleLengthMillimeters: 664.0,
            cavityVolumeLiters: 16.4,
            soundholeEquivalentDiameterMm: 88.0,
            topModalMassGrams: 136.0,
            measuredAirModeA0Hz: 93.0,
            measuredTopModeT11Hz: 178.0
        ),
        HistoricalConcertGuitarSpec(
            id: "gtr_fleta_barcelona_1957",
            luthierAndModel: "Ignacio Fleta e Hijos (John Williams)",
            yearBuilt: 1957,
            soundboardWood: "Western Red Cedar",
            backAndSidesWood: "Brazilian Rosewood",
            bracingArchitecture: .torresFanBracing,
            scaleLengthMillimeters: 650.0,
            cavityVolumeLiters: 15.2,
            soundholeEquivalentDiameterMm: 86.0,
            topModalMassGrams: 132.0,
            measuredAirModeA0Hz: 95.0,
            measuredTopModeT11Hz: 184.0
        ),
        HistoricalConcertGuitarSpec(
            id: "gtr_bouchet_paris_1963",
            luthierAndModel: "Robert Bouchet Paris Concert",
            yearBuilt: 1963,
            soundboardWood: "Swiss Alpine Spruce",
            backAndSidesWood: "Brazilian Rosewood",
            bracingArchitecture: .torresFanBracing,
            scaleLengthMillimeters: 650.0,
            cavityVolumeLiters: 14.8,
            soundholeEquivalentDiameterMm: 85.0,
            topModalMassGrams: 122.0,
            measuredAirModeA0Hz: 97.0,
            measuredTopModeT11Hz: 191.0
        ),
        HistoricalConcertGuitarSpec(
            id: "gtr_friederich_1975",
            luthierAndModel: "Daniel Friederich Concert Classic",
            yearBuilt: 1975,
            soundboardWood: "Western Red Cedar",
            backAndSidesWood: "Indian Rosewood",
            bracingArchitecture: .torresFanBracing,
            scaleLengthMillimeters: 650.0,
            cavityVolumeLiters: 15.6,
            soundholeEquivalentDiameterMm: 86.0,
            topModalMassGrams: 126.0,
            measuredAirModeA0Hz: 94.5,
            measuredTopModeT11Hz: 185.0
        ),
        HistoricalConcertGuitarSpec(
            id: "gtr_smallman_lattice_1982",
            luthierAndModel: "Greg Smallman & Sons Lattice",
            yearBuilt: 1982,
            soundboardWood: "Ultra-Thin Red Cedar (0.9mm)",
            backAndSidesWood: "Laminated Rosewood Arch-Back",
            bracingArchitecture: .balsaCarbonLattice,
            scaleLengthMillimeters: 650.0,
            cavityVolumeLiters: 16.2,
            soundholeEquivalentDiameterMm: 87.0,
            topModalMassGrams: 84.0,
            measuredAirModeA0Hz: 96.0,
            measuredTopModeT11Hz: 198.0
        ),
        HistoricalConcertGuitarSpec(
            id: "gtr_dammann_doubletop_1998",
            luthierAndModel: "Matthias Dammann Double-Top",
            yearBuilt: 1998,
            soundboardWood: "Cedar-Nomex-Cedar Composite",
            backAndSidesWood: "Madagascar Rosewood",
            bracingArchitecture: .doubleTopNomexSandwich,
            scaleLengthMillimeters: 650.0,
            cavityVolumeLiters: 15.8,
            soundholeEquivalentDiameterMm: 86.0,
            topModalMassGrams: 92.0,
            measuredAirModeA0Hz: 95.5,
            measuredTopModeT11Hz: 192.0
        ),
        HistoricalConcertGuitarSpec(
            id: "gtr_lacote_romantic_1828",
            luthierAndModel: "Rene Francois Lacote Romantic",
            yearBuilt: 1828,
            soundboardWood: "French Alpine Spruce",
            backAndSidesWood: "Birdseye Maple",
            bracingArchitecture: .torresFanBracing,
            scaleLengthMillimeters: 630.0,
            cavityVolumeLiters: 9.4,
            soundholeEquivalentDiameterMm: 76.0,
            topModalMassGrams: 88.0,
            measuredAirModeA0Hz: 118.0,
            measuredTopModeT11Hz: 226.0
        ),
        HistoricalConcertGuitarSpec(
            id: "gtr_martin_d28_1937",
            luthierAndModel: "C.F. Martin D-28 Pre-War Herringbone",
            yearBuilt: 1937,
            soundboardWood: "Adirondack Red Spruce",
            backAndSidesWood: "Brazilian Rosewood",
            bracingArchitecture: .scallopedSteelXBracing,
            scaleLengthMillimeters: 645.2,
            cavityVolumeLiters: 20.8,
            soundholeEquivalentDiameterMm: 100.0,
            topModalMassGrams: 168.0,
            measuredAirModeA0Hz: 98.0,
            measuredTopModeT11Hz: 174.0
        ),
        HistoricalConcertGuitarSpec(
            id: "gtr_martin_om28_1930",
            luthierAndModel: "C.F. Martin OM-28 Orchestra Model",
            yearBuilt: 1930,
            soundboardWood: "Adirondack Red Spruce",
            backAndSidesWood: "Brazilian Rosewood",
            bracingArchitecture: .scallopedSteelXBracing,
            scaleLengthMillimeters: 645.2,
            cavityVolumeLiters: 16.5,
            soundholeEquivalentDiameterMm: 98.0,
            topModalMassGrams: 148.0,
            measuredAirModeA0Hz: 104.0,
            measuredTopModeT11Hz: 188.0
        ),
        HistoricalConcertGuitarSpec(
            id: "gtr_selmer_maccaferri_1932",
            luthierAndModel: "Selmer Petite Bouche (Django Reinhardt)",
            yearBuilt: 1932,
            soundboardWood: "Heat-Bent European Spruce",
            backAndSidesWood: "Laminated Brazilian Rosewood",
            bracingArchitecture: .carvedArchtopParallelBars,
            scaleLengthMillimeters: 670.0,
            cavityVolumeLiters: 17.2,
            soundholeEquivalentDiameterMm: 74.0,
            topModalMassGrams: 142.0,
            measuredAirModeA0Hz: 108.0,
            measuredTopModeT11Hz: 215.0
        ),
        HistoricalConcertGuitarSpec(
            id: "gtr_gibson_l5_loar_1923",
            luthierAndModel: "Gibson L-5 Master Model (Lloyd Loar)",
            yearBuilt: 1923,
            soundboardWood: "Hand-Carved Red Spruce",
            backAndSidesWood: "Carved Curly Maple",
            bracingArchitecture: .carvedArchtopParallelBars,
            scaleLengthMillimeters: 628.6,
            cavityVolumeLiters: 14.9,
            soundholeEquivalentDiameterMm: 82.0,
            topModalMassGrams: 185.0,
            measuredAirModeA0Hz: 112.0,
            measuredTopModeT11Hz: 238.0
        ),
        HistoricalConcertGuitarSpec(
            id: "gtr_dangelico_newyorker_1938",
            luthierAndModel: "John D'Angelico New Yorker 18-Inch",
            yearBuilt: 1938,
            soundboardWood: "Carved Sitka Spruce",
            backAndSidesWood: "Carved Flamed Maple",
            bracingArchitecture: .scallopedSteelXBracing,
            scaleLengthMillimeters: 647.7,
            cavityVolumeLiters: 19.6,
            soundholeEquivalentDiameterMm: 90.0,
            topModalMassGrams: 205.0,
            measuredAirModeA0Hz: 102.0,
            measuredTopModeT11Hz: 218.0
        )
    ]

    /// 使用 Christensen-Vistisen 二自由度耦合振子方程求解吉他空气共振 $A_0$ 与主面板共振 $T(1,1)$。
    public static func solveCoupledBoxResonances(
        guitar: HistoricalConcertGuitarSpec,
        uncoupledTopFrequencyHz: Double = 175.0,
        couplingCoefficientK: Double = 0.34
    ) -> GuitarCoupledBoxResonanceReport {
        let volCubicMeters = max(0.005, guitar.cavityVolumeLiters / 1000.0)
        let rHole = max(0.02, (guitar.soundholeEquivalentDiameterMm * 0.5) / 1000.0)
        let areaHole = Double.pi * rHole * rHole
        // 薄板圆孔有效颈长 l_eff ≈ 1.7 * r
        let lEff = 1.7 * rHole
        let cSound = 343.2

        let fHelmholtz = (cSound / (2.0 * Double.pi)) * sqrt(areaHole / (volCubicMeters * lEff))
        let fTop = max(90.0, uncoupledTopFrequencyHz)
        let k = max(0.05, min(0.75, couplingCoefficientK))

        // 耦合特征方程：(w^2 - wH^2)(w^2 - wT^2) = k^2 * wH^2 * wT^2
        let wH2 = fHelmholtz * fHelmholtz
        let wT2 = fTop * fTop
        let trace = wH2 + wT2
        let det = wH2 * wT2 * (1.0 - k * k)
        let disc = sqrt(max(0.0, trace * trace - 4.0 * det))

        let fLower = sqrt(max(100.0, 0.5 * (trace - disc)))
        let fUpper = sqrt(max(100.0, 0.5 * (trace + disc)))

        return GuitarCoupledBoxResonanceReport(
            rigidWallHelmholtzHz: fHelmholtz,
            coupledLowerModeA0Hz: fLower,
            coupledUpperModeT11Hz: fUpper,
            modalSplitRatio: fUpper / max(1.0, fLower),
            compliantWallShiftHz: max(0.0, fHelmholtz - fLower)
        )
    }

    /// 计算按压第 12 品导致的琴弦张力伸长偏高量与推荐的琴码下弦枕补偿后移量（毫米）。
    public static func calculateSaddleIntonationCompensation(
        scaleLengthMillimeters: Double,
        actionHeight12thFretMillimeters: Double,
        stringCoreDiameterMillimeters: Double,
        openStringTensionNewtons: Double,
        stringYoungsModulusGPa: Double = 200.0
    ) -> GuitarSaddleCompensationReport {
        let lMm = max(450.0, scaleLengthMillimeters)
        let hMm = max(0.5, min(8.0, actionHeight12thFretMillimeters))
        let dMeters = max(0.00015, stringCoreDiameterMillimeters / 1000.0)
        let areaSqM = 0.25 * Double.pi * dMeters * dMeters
        let ePa = max(3.0, stringYoungsModulusGPa) * 1e9
        let tensionN = max(20.0, openStringTensionNewtons)

        // 按下第 12 品使弦产生几何伸长 ΔL/L ≈ 2 * (h / L)^2，导致张力增加 ΔT = E * A * (ΔL / L)
        let geometricStrain = 2.0 * pow(hMm / lMm, 2.0)
        let deltaTension = ePa * areaSqM * geometricStrain
        let pitchRatio = sqrt(1.0 + deltaTension / tensionN)
        let sharpCents = 1200.0 * log2(pitchRatio)

        // 琴码后移量 ΔL_saddle = L * (pitchRatio - 1) 叠加弦刚度有效缩短补偿
        let setbackMm = max(0.2, min(6.5, lMm * (pitchRatio - 1.0) + dMeters * 950.0))
        let compensatedLength = lMm + setbackMm
        let correctedRatio = (lMm / compensatedLength) * pitchRatio
        let residualCents = 1200.0 * log2(max(0.5, correctedRatio))

        return GuitarSaddleCompensationReport(
            nominalScaleLengthMillimeters: lMm,
            uncompensatedTwelfthFretSharpCents: sharpCents,
            recommendedSaddleSetbackMillimeters: setbackMm,
            compensatedPhysicalLengthMillimeters: compensatedLength,
            residualIntonationErrorCents: residualCents
        )
    }
}
