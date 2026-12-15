import Foundation

/// 【职责说明】：承载真实制琴工程尺寸反演结果（精确琴键毫米长度、中心拱形切削厚度、圆膜线性张力与热胀音分漂移率）。
/// 【设计模式】：工程量纲计算报告值对象（Dimensional Luthiery Blueprint DTO）。
/// 【设计原则】：遵循单一职责原则（SRP），将 SI 物理单位制反演结果结构化输出至制琴工坊蓝图铭牌。
public struct LuthieryDimensionalBlueprint: Sendable, Equatable, Codable {
    /// 目标基频（Hz）
    public let targetFundamentalHz: Double
    /// 所用声学材料英文名称
    public let materialName: String
    /// 谐振体几何主跨度或直径（毫米，mm）
    public let primarySpanMillimeters: Double
    /// 谐振体基准厚度（毫米，mm）
    public let nominalThicknessMillimeters: Double
    /// 自由梁中心拱形调音切削后残余厚度（毫米，mm；薄板/圆膜等于基准厚度）
    public let archCenterThicknessMillimeters: Double
    /// 圆膜等效表面线性张力（N/m；刚性板梁为 0）
    public let membraneTensionNewtonsPerMeter: Double
    /// 自由梁第一阶对称弯曲双波节距左端与右端的精确毫米支承点（0.2242 * L）
    public let nodalMountingOffsetMillimeters: Double
    /// 环境温度每升高 10 摄氏度引发的预计基频音分漂移（cents / +10C）
    public let thermalDriftCentsPerTenCelsius: Double
}

/// 【职责说明】：根据真实材料杨氏模量、体密度与目标基频反演马林巴音条长度、正交音板厚度及定音鼓膜表面张力的制琴量纲引擎。
/// 【设计模式】：纯函数连续介质工程计算器（Stateless Dimensional Luthiery Calculator）。
/// 【设计原则】：遵循单一职责原则（SRP），严格满足国际单位制（SI）量纲一致性校验。
public enum DimensionalLuthieryCalculator {
    /// 两端自由均匀欧拉-伯努利梁第 0 阶无量纲特征根 beta_0 * L
    public static let freeBeamFundamentalBetaL: Double = 4.73004074
    /// 两端自由均匀梁一阶弯曲模态外侧悬吊绳孔最优无损节点比（0.22416 * L）
    public static let freeBeamFirstNodalRatio: Double = 0.22416
    /// 圆形薄膜固定边缘 J_0(j_01) = 0 基频零点
    public static let besselJ01Root: Double = 2.40482556

    /// 【业务意图】：给定声学材料规格、目标基频（Hz）与基准板厚（mm），反演精确的自由音条毫米长度及悬吊绳孔节点位置。
    /// 【边界条件】：基频钳位在 [27.5, 4186.0] Hz，厚度钳位在 [1.5, 45.0] mm，拱形切削比钳位在 [0.35, 1.0]。
    /// 【副作用说明】：纯函数无状态计算。
    public static func designFreeBarBlueprint(
        material: AcousticMaterialSpec,
        targetFundamentalHz: Double,
        barThicknessMillimeters: Double = 19.0,
        archUndercutRatio: Double = 0.52
    ) -> LuthieryDimensionalBlueprint {
        let f0 = min(max(targetFundamentalHz.isFinite ? targetFundamentalHz : 261.6256, 27.5), 4186.0)
        let hMeters = min(max(barThicknessMillimeters.isFinite ? barThicknessMillimeters : 19.0, 1.5), 45.0) * 1.0e-3
        let safeUndercut = min(max(archUndercutRatio.isFinite ? archUndercutRatio : 1.0, 0.35), 1.0)

        // 欧拉-伯努利梁基频公式：f0 = (beta0_L^2 / (2 * pi * L^2)) * sqrt((E_x * h_eff^2) / (12 * rho))
        // 反解长度：L = sqrt( (beta0_L^2 / (2 * pi * f0)) * sqrt((E_x * h_eff^2) / (12 * rho)) )
        let effectiveH = hMeters * (0.65 + 0.35 * safeUndercut)
        let exPa = material.youngsModulusExGPa * 1.0e9
        let bendingWaveFactor = ((exPa * effectiveH * effectiveH) / (12.0 * material.densityKgPerM3)).squareRoot()
        let lengthMeters = (((freeBeamFundamentalBetaL * freeBeamFundamentalBetaL) / (2.0 * Double.pi * f0)) * bendingWaveFactor).squareRoot()

        let lengthMm = lengthMeters * 1000.0
        let nominalMm = hMeters * 1000.0
        let centerArchMm = nominalMm * safeUndercut
        let mountNodeMm = lengthMm * freeBeamFirstNodalRatio

        return LuthieryDimensionalBlueprint(
            targetFundamentalHz: f0,
            materialName: material.englishName,
            primarySpanMillimeters: lengthMm,
            nominalThicknessMillimeters: nominalMm,
            archCenterThicknessMillimeters: centerArchMm,
            membraneTensionNewtonsPerMeter: 0.0,
            nodalMountingOffsetMillimeters: mountNodeMm,
            thermalDriftCentsPerTenCelsius: estimateThermalDriftCents(for: material.family)
        )
    }

    /// 【业务意图】：给定矩形正交各向异性音板边长（mm）、长宽比与目标 (1,1) 基频（Hz），反演所需精确音板毫米厚度。
    /// 【边界条件】：主跨度钳位在 [80.0, 1200.0] mm，长宽比钳位在 [0.5, 2.5]。
    /// 【副作用说明】：纯函数无状态计算。
    public static func designOrthotropicPlateBlueprint(
        material: AcousticMaterialSpec,
        targetFundamentalHz: Double,
        plateLengthMillimeters: Double = 320.0,
        aspectRatioLxOverLy: Double = 1.38
    ) -> LuthieryDimensionalBlueprint {
        let f0 = min(max(targetFundamentalHz.isFinite ? targetFundamentalHz : 261.6256, 27.5), 4186.0)
        let lxMeters = min(max(plateLengthMillimeters.isFinite ? plateLengthMillimeters : 320.0, 80.0), 1200.0) * 1.0e-3
        let gamma = min(max(aspectRatioLxOverLy.isFinite ? aspectRatioLxOverLy : 1.38, 0.5), 2.5)

        let exPa = material.youngsModulusExGPa * 1.0e9
        let eyPa = material.youngsModulusEyGPa * 1.0e9
        let nu = material.poissonRatio
        let denomNu = max(0.5, 1.0 - nu * nu)

        // 单位厚度三次方下的归一化弯曲刚度因子
        let dUnitX = exPa / (12.0 * denomNu)
        let dUnitY = eyPa / (12.0 * denomNu)
        let dUnitXY = (dUnitX * dUnitY).squareRoot()
        let modalStiffnessSum = dUnitX + 2.0 * dUnitXY * gamma * gamma + dUnitY * Foundation.pow(gamma, 4.0)

        // 基尔霍夫简支正交板 (1,1) 基频：f11 = (pi / (2 * Lx^2)) * h * sqrt(modalStiffnessSum / rho)
        let unitWaveSpeed = (modalStiffnessSum / material.densityKgPerM3).squareRoot()
        let thicknessMeters = (2.0 * f0 * lxMeters * lxMeters) / (Double.pi * max(1.0, unitWaveSpeed))
        let clampedMm = min(max(thicknessMeters * 1000.0, 0.4), 60.0)

        return LuthieryDimensionalBlueprint(
            targetFundamentalHz: f0,
            materialName: material.englishName,
            primarySpanMillimeters: lxMeters * 1000.0,
            nominalThicknessMillimeters: clampedMm,
            archCenterThicknessMillimeters: clampedMm,
            membraneTensionNewtonsPerMeter: 0.0,
            nodalMountingOffsetMillimeters: 0.0,
            thermalDriftCentsPerTenCelsius: estimateThermalDriftCents(for: material.family)
        )
    }

    /// 【业务意图】：给定圆形薄膜直径（mm）、膜厚（mm）与目标基频（Hz），精确反演膜边缘所需径向线性张力 T (N/m)。
    /// 【边界条件】：直径钳位在 [100.0, 900.0] mm，膜厚钳位在 [0.05, 3.0] mm。
    /// 【副作用说明】：纯函数无状态计算。
    public static func designCircularMembraneBlueprint(
        material: AcousticMaterialSpec,
        targetFundamentalHz: Double,
        diameterMillimeters: Double = 360.0,
        membraneThicknessMillimeters: Double = 0.22
    ) -> LuthieryDimensionalBlueprint {
        let f0 = min(max(targetFundamentalHz.isFinite ? targetFundamentalHz : 146.83, 27.5), 2093.0)
        let diamMm = min(max(diameterMillimeters.isFinite ? diameterMillimeters : 360.0, 100.0), 900.0)
        let radiusMeters = (diamMm * 0.5) * 1.0e-3
        let thickMm = min(max(membraneThicknessMillimeters.isFinite ? membraneThicknessMillimeters : 0.22, 0.05), 3.0)
        let arealDensityKgPerM2 = material.densityKgPerM3 * (thickMm * 1.0e-3)

        // 圆膜基频：f01 = (j01 / (2 * pi * R)) * sqrt(T / sigma_area)  ==>  T = sigma_area * (2 * pi * R * f01 / j01)^2
        let waveSpeed = (2.0 * Double.pi * radiusMeters * f0) / besselJ01Root
        let linearTension = arealDensityKgPerM2 * waveSpeed * waveSpeed

        return LuthieryDimensionalBlueprint(
            targetFundamentalHz: f0,
            materialName: material.englishName,
            primarySpanMillimeters: diamMm,
            nominalThicknessMillimeters: thickMm,
            archCenterThicknessMillimeters: thickMm,
            membraneTensionNewtonsPerMeter: linearTension,
            nodalMountingOffsetMillimeters: diamMm * 0.5,
            thermalDriftCentsPerTenCelsius: estimateThermalDriftCents(for: material.family)
        )
    }

    private static func estimateThermalDriftCents(for family: AcousticMaterialFamily) -> Double {
        switch family {
        case .orthotropicTonewood:
            return -6.8
        case .silicateGlassAndCrystal:
            return -1.4
        case .bellBronzeAndBrass:
            return -5.2
        case .tunedSteelAndTitanium:
            return -4.1
        case .tensionMembraneAndCeramic:
            return -14.5
        }
    }
}
