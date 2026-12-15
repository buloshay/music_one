import Foundation

/// 【职责说明】定义声学超材料与声子晶体的物理工作机制分类。
/// 【设计模式】代数枚举模式（Algebraic Enum）。
/// 【设计原则】单一职责原则（SRP）：明确区分布拉格散射带隙、局域共振负体积模量与迷宫空间卷曲慢声效应。
public enum AcousticMetamaterialMechanism: String, CaseIterable, Sendable, Codable {
    /// 一维/二维布拉格散射声子晶体（Bragg Scattering Phononic Crystal，带隙位于半波长处）。
    case braggPhononicCrystal
    /// 局域共振亥姆霍兹超材料（Locally Resonant Negative Bulk Modulus，亚波长低频带隙）。
    case helmholtzLocalResonance
    /// 空间卷曲迷宫超表面（Space-Coiled Labyrinthine Metasurface，等效高折射率慢声相位调控）。
    case spaceCoiledLabyrinthine
    /// 质量定律双层隔声复合墙（Mass-Air-Mass Double-Leaf Wall）。
    case doubleLeafMassAirMass

    /// 英文可读机制名称。
    public var displayName: String {
        switch self {
        case .braggPhononicCrystal:
            return "Bragg Phononic Crystal"
        case .helmholtzLocalResonance:
            return "Locally Resonant Helmholtz Metamaterial"
        case .spaceCoiledLabyrinthine:
            return "Space-Coiled Labyrinthine Metasurface"
        case .doubleLeafMassAirMass:
            return "Double-Leaf Mass-Air-Mass Partition"
        }
    }
}

/// 【职责说明】封装周期性声子晶体布拉格带隙（Bandgap）计算结果。
/// 【设计模式】物理求解结果对象（Physics Result DTO）。
/// 【设计原则】显式频带边界原则：清晰输出第一布里渊区中心频率、带隙上下沿及相对带宽比。
public struct PhononicBraggBandgapReport: Sendable, Codable, Equatable {
    /// 晶格常数 $a$（毫米）。
    public let latticeConstantMillimeters: Double
    /// 散射体填充率（0.05 至 0.78）。
    public let fillingFraction: Double
    /// 第一布拉格带隙中心频率 $f_B = c / (2 a)$（赫兹）。
    public let braggCenterFrequencyHz: Double
    /// 带隙下沿截止频率（赫兹）。
    public let lowerBandEdgeHz: Double
    /// 带隙上沿截止频率（赫兹）。
    public let upperBandEdgeHz: Double
    /// 归一化带隙宽度比 $\Delta f / f_B$。
    public let relativeGapWidthRatio: Double
    /// 带隙中心处 5 层周期晶格的估计透射衰减（分贝）。
    public let fiveLayerAttenuationDecibels: Double

    /// 初始化声子晶体布拉格带隙报告。
    public init(
        latticeConstantMillimeters: Double,
        fillingFraction: Double,
        braggCenterFrequencyHz: Double,
        lowerBandEdgeHz: Double,
        upperBandEdgeHz: Double,
        relativeGapWidthRatio: Double,
        fiveLayerAttenuationDecibels: Double
    ) {
        self.latticeConstantMillimeters = latticeConstantMillimeters
        self.fillingFraction = fillingFraction
        self.braggCenterFrequencyHz = braggCenterFrequencyHz
        self.lowerBandEdgeHz = lowerBandEdgeHz
        self.upperBandEdgeHz = upperBandEdgeHz
        self.relativeGapWidthRatio = relativeGapWidthRatio
        self.fiveLayerAttenuationDecibels = fiveLayerAttenuationDecibels
    }
}

/// 【职责说明】封装局域共振亥姆霍兹声学超材料在指定频率处的等效体积模量 $K_{\text{eff}}(\omega)$ 与负模量阻带判定。
/// 【设计模式】物理求解结果对象（Physics Result DTO）。
/// 【设计原则】色散透明原则：明确输出实部/虚部模量比、局域共振频率与负模量阻带状态。
public struct HelmholtzMetamaterialDispersionPoint: Sendable, Codable, Equatable {
    /// 评估频率（赫兹）。
    public let frequencyHz: Double
    /// 单元局域亥姆霍兹共振频率 $f_0$（赫兹）。
    public let localResonanceHz: Double
    /// 归一化等效体积模量实部 $\operatorname{Re}(K_{\text{eff}}) / K_0$（负值表示亚波长阻带）。
    public let normalizedEffectiveBulkModulusReal: Double
    /// 归一化等效体积模量虚部（表征黏热损耗阻尼）。
    public let normalizedEffectiveBulkModulusImag: Double
    /// 是否处于负体积模量亚波长衰减带内。
    public let isNegativeModulusStopband: Bool
    /// 单胞估计透射损耗（分贝）。
    public let unitCellTransmissionLossDecibels: Double

    /// 初始化局域共振超材料色散点。
    public init(
        frequencyHz: Double,
        localResonanceHz: Double,
        normalizedEffectiveBulkModulusReal: Double,
        normalizedEffectiveBulkModulusImag: Double,
        isNegativeModulusStopband: Bool,
        unitCellTransmissionLossDecibels: Double
    ) {
        self.frequencyHz = frequencyHz
        self.localResonanceHz = localResonanceHz
        self.normalizedEffectiveBulkModulusReal = normalizedEffectiveBulkModulusReal
        self.normalizedEffectiveBulkModulusImag = normalizedEffectiveBulkModulusImag
        self.isNegativeModulusStopband = isNegativeModulusStopband
        self.unitCellTransmissionLossDecibels = unitCellTransmissionLossDecibels
    }
}

/// 【职责说明】封装空间卷曲迷宫声学超表面（Space-Coiled Metasurface）的慢声折射率与相位延迟设计结果。
/// 【设计模式】物理设计结果对象（Design Result DTO）。
/// 【设计原则】几何-声学映射原则：将物理总厚度与折返通道路径长度直接映射为有效声速与相位偏移。
public struct SpaceCoiledMetasurfaceDesign: Sendable, Codable, Equatable {
    /// 超表面结构物理厚度（毫米）。
    public let physicalThicknessMillimeters: Double
    /// 迷宫内部折叠声道总路径长度（毫米）。
    public let coiledPathLengthMillimeters: Double
    /// 等效声学折射率 $n_{\text{eff}} = L_{\text{eff}} / d$。
    public let effectiveRefractiveIndex: Double
    /// 通道内等效慢声传播速度（米/秒）。
    public let effectiveSlowSoundSpeedMps: Double
    /// 在目标工作频率处产生的全透射相位延迟（弧度）。
    public let transmittedPhaseDelayRadians: Double
    /// 与自由空间波长相比的亚波长厚度比 $d / \lambda$。
    public let subwavelengthThicknessRatio: Double

    /// 初始化空间卷曲超表面设计结果。
    public init(
        physicalThicknessMillimeters: Double,
        coiledPathLengthMillimeters: Double,
        effectiveRefractiveIndex: Double,
        effectiveSlowSoundSpeedMps: Double,
        transmittedPhaseDelayRadians: Double,
        subwavelengthThicknessRatio: Double
    ) {
        self.physicalThicknessMillimeters = physicalThicknessMillimeters
        self.coiledPathLengthMillimeters = coiledPathLengthMillimeters
        self.effectiveRefractiveIndex = effectiveRefractiveIndex
        self.effectiveSlowSoundSpeedMps = effectiveSlowSoundSpeedMps
        self.transmittedPhaseDelayRadians = transmittedPhaseDelayRadians
        self.subwavelengthThicknessRatio = subwavelengthThicknessRatio
    }
}

/// 【职责说明】封装双层隔声墙（Mass-Air-Mass）的质量定律、耦合共振与吻合效应（Coincidence Dip）隔声量（STL）分析结果。
/// 【设计模式】建筑隔声评估对象（Sound Insulation DTO）。
/// 【设计原则】建筑声学完整性原则：明确区分质量-空气-质量低频共振谷、质量定律斜坡与板弯曲波吻合谷。
public struct DoubleLeafPartitionStlReport: Sendable, Codable, Equatable {
    /// 质量-空气-质量双板耦合共振频率 $f_{\text{mam}}$（赫兹，该频率附近隔声量出现低谷）。
    public let massAirMassResonanceHz: Double
    /// 单板弯曲波临界吻合频率 $f_c$（赫兹）。
    public let panelCoincidenceFrequencyHz: Double
    /// 125 Hz 至 4000 Hz 六倍频程隔声量 STL（分贝）。
    public let octaveTransmissionLossDecibels: [Double]
    /// 近似加权隔声指数（STC / $R_w$ 估计值，分贝）。
    public let estimatedStcRating: Double

    /// 初始化双层隔声墙分析报告。
    public init(
        massAirMassResonanceHz: Double,
        panelCoincidenceFrequencyHz: Double,
        octaveTransmissionLossDecibels: [Double],
        estimatedStcRating: Double
    ) {
        self.massAirMassResonanceHz = massAirMassResonanceHz
        self.panelCoincidenceFrequencyHz = panelCoincidenceFrequencyHz
        self.octaveTransmissionLossDecibels = octaveTransmissionLossDecibels
        self.estimatedStcRating = estimatedStcRating
    }
}

/// 【职责说明】声学超材料、布拉格声子晶体、亥姆霍兹负模量色散与多层复合隔声墙传递矩阵计算引擎。
/// 【设计模式】无状态领域计算引擎（Stateless Domain Engine）。
/// 【设计原则】物理严格性原则：采用经典布拉格色散、Fang（2006）负体积模量公式与双层墙质量-空气-质量解析模型。
public enum AcousticMetamaterialsAndPhononicCrystalEngine: Sendable {
    /// 空气声速（米/秒）。
    public static let speedOfSoundMetersPerSec: Double = 343.2

    /// 求解周期性二维柱状声子晶体的第一布拉格带隙位置、宽度与 5 层周期结构衰减量。
    public static func analyzeBraggPhononicCrystal(
        latticeConstantMillimeters: Double,
        cylinderRadiusMillimeters: Double,
        impedanceContrastRatio: Double = 1000.0
    ) -> PhononicBraggBandgapReport {
        let aMm = max(5.0, latticeConstantMillimeters)
        let rMm = max(1.0, min(aMm * 0.48, cylinderRadiusMillimeters))
        let aMeters = aMm / 1000.0

        // 正方晶格柱状散射体填充率 f = pi * r^2 / a^2
        let filling = min(0.785, (Double.pi * rMm * rMm) / (aMm * aMm))
        let fBragg = speedOfSoundMetersPerSec / (2.0 * aMeters)

        // 阻抗对比度与填充率共同决定布拉格相对带隙宽度（最佳填充率在 0.35–0.55 区间）
        let contrastFactor = min(1.0, log10(max(2.0, impedanceContrastRatio)) / 3.0)
        let fillingFactor = sin(min(Double.pi, filling * 3.8))
        let relWidth = max(0.06, min(0.68, 0.56 * contrastFactor * max(0.15, fillingFactor)))

        let lowerHz = fBragg * (1.0 - 0.5 * relWidth)
        let upperHz = fBragg * (1.0 + 0.5 * relWidth)
        let atten5LayerDb = 8.0 + relWidth * 58.0

        return PhononicBraggBandgapReport(
            latticeConstantMillimeters: aMm,
            fillingFraction: filling,
            braggCenterFrequencyHz: fBragg,
            lowerBandEdgeHz: lowerHz,
            upperBandEdgeHz: upperHz,
            relativeGapWidthRatio: relWidth,
            fiveLayerAttenuationDecibels: atten5LayerDb
        )
    }

    /// 依据 Fang et al. (2006, Nature Materials) 模型求解亥姆霍兹超材料在给定频率处的复数等效体积模量。
    public static func evaluateHelmholtzMetamaterialDispersion(
        evaluationFrequencyHz: Double,
        localResonanceHz: Double,
        geometricFactorF: Double = 0.35,
        dampingFactorGammaHz: Double = 18.0
    ) -> HelmholtzMetamaterialDispersionPoint {
        let f = max(10.0, evaluationFrequencyHz)
        let f0 = max(20.0, localResonanceHz)
        let geomF = max(0.05, min(0.95, geometricFactorF))
        let gamma = max(1.0, dampingFactorGammaHz)

        // 1 / K_eff = (1 / K_0) * (1 - F * f0^2 / (f^2 - f0^2 + i * f * gamma))
        let denomReal = (f * f) - (f0 * f0)
        let denomImag = f * gamma
        let denomSq = max(1e-6, denomReal * denomReal + denomImag * denomImag)

        let invKReal = 1.0 - (geomF * f0 * f0 * denomReal) / denomSq
        let invKImag = (geomF * f0 * f0 * denomImag) / denomSq

        // 取复数倒数得到归一化 K_eff / K_0
        let invMagSq = max(1e-9, invKReal * invKReal + invKImag * invKImag)
        let kRealNorm = invKReal / invMagSq
        let kImagNorm = -invKImag / invMagSq

        let isNegative = kRealNorm < 0.0
        let tlDb: Double
        if isNegative {
            tlDb = min(42.0, 12.0 + 10.0 * log10(1.0 + abs(invKReal) * 8.0))
        } else {
            tlDb = max(0.5, 3.0 * log10(1.0 + abs(1.0 - kRealNorm) * 2.0))
        }

        return HelmholtzMetamaterialDispersionPoint(
            frequencyHz: f,
            localResonanceHz: f0,
            normalizedEffectiveBulkModulusReal: kRealNorm,
            normalizedEffectiveBulkModulusImag: kImagNorm,
            isNegativeModulusStopband: isNegative,
            unitCellTransmissionLossDecibels: tlDb
        )
    }

    /// 设计空间卷曲迷宫超表面，计算等效慢声折射率、声速与全透射相位偏移。
    public static func designSpaceCoiledMetasurface(
        physicalThicknessMillimeters: Double,
        channelFoldingCount: Int,
        channelWidthMillimeters: Double,
        targetFrequencyHz: Double
    ) -> SpaceCoiledMetasurfaceDesign {
        let dMm = max(5.0, physicalThicknessMillimeters)
        let folds = max(1, min(16, channelFoldingCount))
        let wMm = max(2.0, channelWidthMillimeters)
        let freq = max(80.0, targetFrequencyHz)

        // 折返路径长度近似为直通厚度加上每次弯折的横向行程
        let coiledMm = dMm + Double(folds) * (dMm * 0.72 + wMm * 0.45)
        let nEff = coiledMm / dMm
        let slowSpeed = speedOfSoundMetersPerSec / nEff
        let wavelengthMm = (speedOfSoundMetersPerSec / freq) * 1000.0

        let rawPhase = (2.0 * Double.pi * coiledMm) / wavelengthMm
        let wrappedPhase = rawPhase.truncatingRemainder(dividingBy: 2.0 * Double.pi)
        let subwavelengthRatio = dMm / wavelengthMm

        return SpaceCoiledMetasurfaceDesign(
            physicalThicknessMillimeters: dMm,
            coiledPathLengthMillimeters: coiledMm,
            effectiveRefractiveIndex: nEff,
            effectiveSlowSoundSpeedMps: slowSpeed,
            transmittedPhaseDelayRadians: wrappedPhase,
            subwavelengthThicknessRatio: subwavelengthRatio
        )
    }

    /// 计算双层复合隔声墙（Mass-Air-Mass）在六倍频程下的隔声量 STL 与等效 STC 评级。
    public static func evaluateDoubleLeafPartitionStl(
        leaf1SurfaceDensityKgPerSqM: Double,
        leaf2SurfaceDensityKgPerSqM: Double,
        airCavityDepthMillimeters: Double,
        hasCavityMineralWool: Bool = true,
        panelThicknessMillimeters: Double = 16.0
    ) -> DoubleLeafPartitionStlReport {
        let m1 = max(2.0, leaf1SurfaceDensityKgPerSqM)
        let m2 = max(2.0, leaf2SurfaceDensityKgPerSqM)
        let dMeters = max(0.02, airCavityDepthMillimeters / 1000.0)
        let hMm = max(4.0, panelThicknessMillimeters)

        // 双板质量-空气-质量耦合共振：f_mam = 60 * sqrt((m1 + m2) / (m1 * m2 * d))
        let isothermalFactor = hasCavityMineralWool ? 51.0 : 60.0
        let fMam = isothermalFactor * sqrt((m1 + m2) / (m1 * m2 * dMeters))

        // 典型石膏板/胶合板吻合临界频率 f_c ≈ 38000 / h_mm
        let fCoincidence = 38_000.0 / hMm

        let bands: [Double] = [125.0, 250.0, 500.0, 1000.0, 2000.0, 4000.0]
        let cavityBonus = hasCavityMineralWool ? 7.5 : 2.0
        let totalMass = m1 + m2

        var stlByBand: [Double] = []
        stlByBand.reserveCapacity(bands.count)

        for freq in bands {
            // 单层参考质量定律：TL_mass = 20 * log10(m * f) - 47.3
            let massLaw = max(8.0, 20.0 * log10(totalMass * freq) - 47.3)
            var tl: Double
            if freq < fMam * 0.85 {
                tl = massLaw
            } else if freq <= fMam * 1.35 {
                // 共振谷处隔声量跌落
                tl = max(6.0, massLaw - 5.5)
            } else {
                // 高于 f_mam 后呈 12 dB/oct 至 18 dB/oct 爬升
                let octavesAbove = log2(freq / fMam)
                tl = massLaw + min(24.0, octavesAbove * 6.0 + cavityBonus)
            }

            // 吻合效应谷（f_c 附近跌落约 6–9 dB）
            let ratioToFc = freq / fCoincidence
            if ratioToFc > 0.72 && ratioToFc < 1.38 {
                let dip = 8.0 * exp(-pow((ratioToFc - 1.0) / 0.22, 2.0))
                tl = max(12.0, tl - dip)
            }
            stlByBand.append(tl)
        }

        // STC 近似值（以 500 Hz 及中高倍频程加权估计）
        let stcEst = min(72.0, (stlByBand[1] * 0.15 + stlByBand[2] * 0.30 + stlByBand[3] * 0.30 + stlByBand[4] * 0.25))

        return DoubleLeafPartitionStlReport(
            massAirMassResonanceHz: fMam,
            panelCoincidenceFrequencyHz: fCoincidence,
            octaveTransmissionLossDecibels: stlByBand,
            estimatedStcRating: stcEst
        )
    }
}
