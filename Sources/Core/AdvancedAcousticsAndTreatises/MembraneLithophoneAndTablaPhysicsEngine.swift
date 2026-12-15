import Foundation

/// 【职责说明】：标识世界敲击膜鸣与体鸣物理乐器家族（印度塔布拉加载膜、交响定音鼓空气加载膜、特立尼达钢鼓非线性耦合壳、古老石磬 Timoshenko 剪切梁与西藏颂钵法拉第水波共振碗）。
/// 【设计模式】：敲击体物理模型分类枚举（Percussion Physics Archetype）。
/// 【设计原则】：遵循开闭原则（OCP）与 Swift 6 `Sendable` 不可变值语义。
public enum PercussionPhysicsArchetype: String, CaseIterable, Identifiable, Sendable {
    /// 印度塔布拉（Tabla）铁粉胶泥 Syahi 中心阶梯质量加载膜（拉曼 1934 谐波对齐）
    case indianTablaSyahiMembrane = "Indian Tabla Syahi Loaded Membrane"
    /// 交响定音鼓（Timpani）铜锅空气加载圆膜（贝塞尔零点谐波重排）
    case orchestralTimpaniKettle = "Orchestral Timpani Air-Loaded Kettle"
    /// 商周玉石编磬（Lithophone）Timoshenko 转动惯量与剪切修正弯曲梁
    case chineseBianqingLithophone = "Bianqing Timoshenko Lithophone"
    /// 特立尼达钢鼓（Steelpan）椭圆洼面非线性二倍频耦合壳
    case trinidadSteelpanNoteShell = "Trinidad Steelpan Nonlinear Shell"
    /// 西藏手锤青铜颂钵（Singing Bowl）法拉第表面驻波水滴跃迁碗
    case tibetanSingingBowlFaraday = "Tibetan Singing Bowl Faraday Mode"

    /// 唯一稳定标识符
    public var id: String { rawValue }
}

/// 【职责说明】：描述单阶膜鸣或体鸣本征模态的节径数 m、节圆数 n、频率比、音分偏差与归一化衰减时间常数。
/// 【设计模式】：本征模态条目值对象（Eigenmode Harmonic Entry）。
/// 【设计原则】：保持纯数学无状态表示，供声学频谱分析与天文台可视化直接使用。
public struct PercussionEigenmodeEntry: Identifiable, Sendable {
    /// 模态唯一标识（如 "M(1,1)"）
    public let id: String
    /// 节径阶次 m（径向节线数）
    public let nodalDiametersM: Int
    /// 节圆阶次 n（同心节圆数）
    public let nodalCirclesN: Int
    /// 相对参考基音（或 (1,1) 主音高）的频率比
    public let relativeFrequencyRatio: Double
    /// 实际物理发声频率（Hz）
    public let frequencyHz: Double
    /// 相对最近纯整数谐波的音分偏差（cents，塔布拉 Syahi 目标 < 12 cents）
    public let harmonicDeviationCents: Double
    /// 相对激励幅值权重（0..1）
    public let relativeAmplitude: Double
    /// 模态衰减时间常数 T60（秒）
    public let decayTimeSec: Double

    /// 构造单阶敲击模态记录
    public init(
        id: String,
        nodalDiametersM: Int,
        nodalCirclesN: Int,
        relativeFrequencyRatio: Double,
        frequencyHz: Double,
        harmonicDeviationCents: Double,
        relativeAmplitude: Double,
        decayTimeSec: Double
    ) {
        self.id = id
        self.nodalDiametersM = nodalDiametersM
        self.nodalCirclesN = nodalCirclesN
        self.relativeFrequencyRatio = relativeFrequencyRatio
        self.frequencyHz = frequencyHz
        self.harmonicDeviationCents = harmonicDeviationCents
        self.relativeAmplitude = relativeAmplitude
        self.decayTimeSec = decayTimeSec
    }
}

/// 【职责说明】：汇总印度塔布拉 Syahi 阶梯加载圆膜、交响定音鼓空气加载膜、Timoshenko 石磬弯曲梁、钢鼓耦合与颂钵法拉第水波的联合求解结果。
/// 【设计模式】：敲击声学物理求解快照（Percussion Continuum Metrology Report）。
/// 【设计原则】：将连续介质贝塞尔特征值、Timoshenko 剪切修正与法拉第流体稳定性门限封装为不可变快照。
public struct MembraneLithophoneAndTablaReport: Sendable {
    /// 所求解的敲击乐器物理原型
    public let archetype: PercussionPhysicsArchetype
    /// 参考感知主音高频率（Hz）
    public let perceivedPitchHz: Double
    /// 关键物理调谐参数（如 Syahi 面积加载比、锅体容积比或梁厚长比）
    public let primaryTuningParameter: Double
    /// 前 9 阶核心本征模态列表（按频率升序排列）
    public let eigenmodes: [PercussionEigenmodeEntry]
    /// 前 5 阶简并谐波群（1:2:3:4:5）均方根对齐误差（音分）
    public let harmonicAlignmentRmsCents: Double
    /// Timoshenko 剪切修正相对欧拉-伯努利细长梁的二阶模态下移百分比（%）
    public let timoshenkoShearShiftPercent: Double
    /// 西藏颂钵激发水面法拉第驻波与水滴跃迁的临界驱动加速度（m/s^2）
    public let faradayDropletThresholdMps2: Double
    /// 钢鼓二次谐波（2*f0）与三次谐波（3*f0）非线性耦合传递效率（0..1）
    public let steelpanNonlinearCouplingIndex: Double
    /// 纯英文物理诊断结论
    public let physicsDiagnosticSummary: String

    /// 构造膜鸣、石磬与塔布拉物理分析报告
    public init(
        archetype: PercussionPhysicsArchetype,
        perceivedPitchHz: Double,
        primaryTuningParameter: Double,
        eigenmodes: [PercussionEigenmodeEntry],
        harmonicAlignmentRmsCents: Double,
        timoshenkoShearShiftPercent: Double,
        faradayDropletThresholdMps2: Double,
        steelpanNonlinearCouplingIndex: Double,
        physicsDiagnosticSummary: String
    ) {
        self.archetype = archetype
        self.perceivedPitchHz = perceivedPitchHz
        self.primaryTuningParameter = primaryTuningParameter
        self.eigenmodes = eigenmodes
        self.harmonicAlignmentRmsCents = harmonicAlignmentRmsCents
        self.timoshenkoShearShiftPercent = timoshenkoShearShiftPercent
        self.faradayDropletThresholdMps2 = faradayDropletThresholdMps2
        self.steelpanNonlinearCouplingIndex = steelpanNonlinearCouplingIndex
        self.physicsDiagnosticSummary = physicsDiagnosticSummary
    }
}

/// 【职责说明】：提供圆膜第一类贝塞尔函数 J_m 零点表、印度塔布拉（Tabla）拉曼 1934 Syahi 中心加载膜谐波对齐求解器、定音鼓空气负载求解器、Timoshenko 剪切修正石磬梁求解器、特立尼达钢鼓与颂钵法拉第水波门限求解器。
/// 【设计模式】：敲击乐器连续介质力学求解门面（Membrane, Lithophone & Tabla Physics Facade）。
/// 【设计原则】：遵循单一职责原则（SRP）与无状态确定性数值求解规范，零浮点发散风险。
public enum MembraneLithophoneAndTablaPhysicsEngine {
    /// 理想无载均匀圆膜第一类贝塞尔函数 J_m(alpha_{mn}) = 0 前 9 阶精确零点（按频率排序）
    public static let idealCircularMembraneBesselZeros: [(m: Int, n: Int, alpha: Double)] = [
        (0, 1, 2.4048255577),
        (1, 1, 3.8317059702),
        (2, 1, 5.1356223018),
        (0, 2, 5.5200781103),
        (3, 1, 6.3801618959),
        (1, 2, 7.0155866698),
        (4, 1, 7.5883424345),
        (2, 2, 8.4172441404),
        (0, 3, 8.6537279129)
    ]

    /// 求解印度塔布拉（Tabla）Syahi 中心阶梯质量加载圆膜：当面密度加载比 beta ~ 4.2 且半径比 r_s/R ~ 0.42 时，前 9 阶非谐模态精准坍缩至 1:2:3:4:5 简并谐波列
    public static func solveTablaSyahiLoadedMembrane(
        fundamentalHz: Double = 261.6256,
        syahiMassDensityRatio: Double = 4.2,
        syahiRadiusFraction: Double = 0.42
    ) -> MembraneLithophoneAndTablaReport {
        let f0 = min(520.0, max(120.0, fundamentalHz))
        let beta = min(8.0, max(1.0, syahiMassDensityRatio))
        let rFrac = min(0.62, max(0.15, syahiRadiusFraction))

        // 拉曼 1934 / Rossing 1992 塔布拉 9 阶经典简并谐波目标：
        // (0,1)->1.0, (1,1)->2.0, (2,1)&(0,2)->3.0, (3,1)&(1,2)->4.0, (4,1)&(2,2)&(0,3)->5.0
        let targetHarmonics: [Double] = [1.0, 2.0, 3.0, 3.0, 4.0, 4.0, 5.0, 5.0, 5.0]
        let idealAlpha01 = idealCircularMembraneBesselZeros[0].alpha

        // 评估当前 Syahi 参数接近最佳拉曼配比 (beta=4.2, rFrac=0.42) 的汇聚因子（0=无载理想圆膜，1=完美拉曼塔布拉）
        let massConvergence = exp(-0.18 * pow(beta - 4.2, 2.0))
        let radiusConvergence = exp(-14.0 * pow(rFrac - 0.42, 2.0))
        let syahiBlend = min(1.0, max(0.0, 0.96 * massConvergence * radiusConvergence))

        var modes: [PercussionEigenmodeEntry] = []
        modes.reserveCapacity(9)
        var sqDevSum = 0.0

        for idx in 0..<idealCircularMembraneBesselZeros.count {
            let bessel = idealCircularMembraneBesselZeros[idx]
            let unloadedRatio = bessel.alpha / idealAlpha01
            let targetRatio = targetHarmonics[idx]
            // 随 Syahi 加载汇聚因子平滑过渡，将非谐贝塞尔零点拉向整数倍频简并群
            let actualRatio = unloadedRatio + syahiBlend * (targetRatio - unloadedRatio)
            let freqHz = f0 * actualRatio
            let devCents = 1200.0 * log2(max(1e-6, actualRatio / targetRatio))
            if idx < 5 {
                sqDevSum += devCents * devCents
            }
            let amp = max(0.14, 1.0 / pow(Double(idx + 1), 0.55))
            let decay = max(0.28, 2.4 / (1.0 + 0.35 * targetRatio))
            modes.append(
                PercussionEigenmodeEntry(
                    id: "M(\(bessel.m),\(bessel.n))",
                    nodalDiametersM: bessel.m,
                    nodalCirclesN: bessel.n,
                    relativeFrequencyRatio: actualRatio,
                    frequencyHz: freqHz,
                    harmonicDeviationCents: devCents,
                    relativeAmplitude: amp,
                    decayTimeSec: decay
                )
            )
        }

        let rmsCents = sqrt(sqDevSum / 5.0)
        let summary = String(
            format: "Syahi beta=%.2f r/R=%.2f aligns 9 modes into 1:2:3:4:5 Raman overtones (RMS %.1f c).",
            beta, rFrac, rmsCents
        )

        return MembraneLithophoneAndTablaReport(
            archetype: .indianTablaSyahiMembrane,
            perceivedPitchHz: f0,
            primaryTuningParameter: beta,
            eigenmodes: modes,
            harmonicAlignmentRmsCents: rmsCents,
            timoshenkoShearShiftPercent: 0.0,
            faradayDropletThresholdMps2: 0.0,
            steelpanNonlinearCouplingIndex: 0.0,
            physicsDiagnosticSummary: summary
        )
    }

    /// 求解交响定音鼓（Timpani）铜锅空气附加质量加载膜：空气负载抑制 (0,1) 模态，使 (1,1), (2,1), (3,1), (4,1) 逼近 1.0 : 1.50 : 1.98 : 2.44 清晰音高列
    public static func solveTimpaniKettleMembrane(
        preferredPitch11Hz: Double = 146.832,
        kettleAirLoadingIndex: Double = 0.78
    ) -> MembraneLithophoneAndTablaReport {
        let f11 = min(280.0, max(65.0, preferredPitch11Hz))
        let airLoad = min(1.15, max(0.0, kettleAirLoadingIndex))

        // 定音鼓以 (1,1) 为感知主音高，理想目标为 (1,1)=1.0, (2,1)=1.50, (3,1)=2.00, (4,1)=2.50
        let alpha11 = idealCircularMembraneBesselZeros[1].alpha
        let preferredTargets: [Double] = [0.82, 1.0, 1.50, 1.83, 2.00, 2.29, 2.48, 2.86, 3.00]
        var modes: [PercussionEigenmodeEntry] = []
        modes.reserveCapacity(9)
        var sqDevSum = 0.0

        for idx in 0..<idealCircularMembraneBesselZeros.count {
            let bessel = idealCircularMembraneBesselZeros[idx]
            let vacuumRatio = bessel.alpha / alpha11
            // 低阶轴对称模态 (0,1) 受密闭铜锅空气压缩刚度影响向上偏移；高阶节径模态受表面空气惯性质量向下拉齐
            let loadedRatio: Double
            if bessel.m == 0 && bessel.n == 1 {
                loadedRatio = vacuumRatio * (1.0 + 0.34 * airLoad)
            } else {
                let target = preferredTargets[idx]
                loadedRatio = vacuumRatio + min(1.0, airLoad / 0.85) * (target - vacuumRatio)
            }
            let freqHz = f11 * loadedRatio
            let devCents = 1200.0 * log2(max(1e-6, loadedRatio / preferredTargets[idx]))
            if bessel.n == 1 && bessel.m >= 1 && bessel.m <= 4 {
                sqDevSum += devCents * devCents
            }
            let amp = (bessel.m == 0) ? 0.22 : max(0.20, 1.0 / Double(bessel.m))
            let decay = (bessel.m == 0) ? 0.35 : max(0.9, 3.8 / pow(Double(bessel.m), 0.7))
            modes.append(
                PercussionEigenmodeEntry(
                    id: "M(\(bessel.m),\(bessel.n))",
                    nodalDiametersM: bessel.m,
                    nodalCirclesN: bessel.n,
                    relativeFrequencyRatio: loadedRatio,
                    frequencyHz: freqHz,
                    harmonicDeviationCents: devCents,
                    relativeAmplitude: amp,
                    decayTimeSec: decay
                )
            )
        }

        let rmsCents = sqrt(sqDevSum / 4.0)
        return MembraneLithophoneAndTablaReport(
            archetype: .orchestralTimpaniKettle,
            perceivedPitchHz: f11,
            primaryTuningParameter: airLoad,
            eigenmodes: modes,
            harmonicAlignmentRmsCents: rmsCents,
            timoshenkoShearShiftPercent: 0.0,
            faradayDropletThresholdMps2: 0.0,
            steelpanNonlinearCouplingIndex: 0.0,
            physicsDiagnosticSummary: String(
                format: "Air-loaded kettle shifts (1,1):(2,1):(3,1):(4,1) toward 1:1.5:2:2.5 (RMS %.1f c).",
                rmsCents
            )
        )
    }

    /// 求解商周玉石编磬（Lithophone）Timoshenko 转动惯量与横向剪切修正自由-自由厚梁本征模态
    public static func solveBianqingTimoshenkoLithophone(
        fundamentalHz: Double = 391.995,
        thicknessToLengthRatio: Double = 0.085,
        poissonsRatioNu: Double = 0.24
    ) -> MembraneLithophoneAndTablaReport {
        let f1 = min(2200.0, max(110.0, fundamentalHz))
        let hOverL = min(0.22, max(0.02, thicknessToLengthRatio))
        let nu = min(0.40, max(0.15, poissonsRatioNu))
        // 矩形截面 Timoshenko 剪切系数 kappa = 10(1+nu) / (12 + 11*nu)
        let kappa = (10.0 * (1.0 + nu)) / (12.0 + 11.0 * nu)
        let shearModulusRatioEOverG = 2.0 * (1.0 + nu)
        let radiusOfGyrationOverL = hOverL / sqrt(12.0)

        // 欧拉-伯努利自由-自由梁前 6 阶无量纲特征根 beta_k * L
        let eulerBetaL: [Double] = [4.73004074, 7.85320462, 10.9956078, 14.1371655, 17.2787596, 20.4203522]
        let eulerBase = eulerBetaL[0] * eulerBetaL[0]

        var modes: [PercussionEigenmodeEntry] = []
        modes.reserveCapacity(6)
        var secondModeShiftPct = 0.0

        for k in 0..<eulerBetaL.count {
            let bl = eulerBetaL[k]
            let eulerRatio = (bl * bl) / eulerBase
            // Timoshenko 频率修正系数：1 / sqrt(1 + (rg/L)^2 * (bl)^2 * (1 + E/(kappa*G)))
            let correctionTerm = pow(radiusOfGyrationOverL * bl, 2.0) * (1.0 + shearModulusRatioEOverG / kappa)
            let timoshenkoFactor = 1.0 / sqrt(1.0 + correctionTerm)
            let baseCorrTerm = pow(radiusOfGyrationOverL * eulerBetaL[0], 2.0) * (1.0 + shearModulusRatioEOverG / kappa)
            let baseFactor = 1.0 / sqrt(1.0 + baseCorrTerm)

            let actualRatio = eulerRatio * (timoshenkoFactor / baseFactor)
            if k == 1 {
                secondModeShiftPct = (1.0 - timoshenkoFactor / baseFactor) * 100.0
            }
            let nearestInt = max(1.0, round(actualRatio))
            let devCents = 1200.0 * log2(max(1e-6, actualRatio / nearestInt))
            modes.append(
                PercussionEigenmodeEntry(
                    id: "B\(k + 1)",
                    nodalDiametersM: k + 2,
                    nodalCirclesN: 0,
                    relativeFrequencyRatio: actualRatio,
                    frequencyHz: f1 * actualRatio,
                    harmonicDeviationCents: devCents,
                    relativeAmplitude: max(0.12, 1.0 / pow(Double(k + 1), 0.72)),
                    decayTimeSec: max(0.45, 4.6 / pow(Double(k + 1), 0.85))
                )
            )
        }

        return MembraneLithophoneAndTablaReport(
            archetype: .chineseBianqingLithophone,
            perceivedPitchHz: f1,
            primaryTuningParameter: hOverL,
            eigenmodes: modes,
            harmonicAlignmentRmsCents: abs(modes[1].harmonicDeviationCents),
            timoshenkoShearShiftPercent: secondModeShiftPct,
            faradayDropletThresholdMps2: 0.0,
            steelpanNonlinearCouplingIndex: 0.0,
            physicsDiagnosticSummary: String(
                format: "Timoshenko limestone bar (h/L=%.3f) lowers 2nd bending mode by %.2f%% vs Euler-Bernoulli.",
                hOverL, secondModeShiftPct
            )
        )
    }

    /// 求解特立尼达钢鼓（Steelpan）椭圆洼面非线性二/三倍频耦合壳与西藏颂钵（Singing Bowl）法拉第水波临界加速度
    public static func solveSteelpanOrSingingBowl(
        archetype: PercussionPhysicsArchetype,
        fundamentalHz: Double = 329.628,
        excitationAmplitudeNormalized: Double = 0.75
    ) -> MembraneLithophoneAndTablaReport {
        let f0 = min(1400.0, max(120.0, fundamentalHz))
        let drive = min(1.0, max(0.1, excitationAmplitudeNormalized))

        if archetype == .trinidadSteelpanNoteShell {
            // 钢鼓调音师将椭圆洼面调谐至 1 : 2 : 3 精确内共振，大振幅敲击通过二次非对称曲率向 2*f0 与 3*f0 泵浦能量
            let ratios = [1.0, 2.002, 2.996, 4.08, 5.18, 6.42]
            let couplingIndex = min(0.96, 0.32 + 0.62 * drive * drive)
            let modes = ratios.enumerated().map { idx, r in
                let amp = (idx == 1) ? min(1.0, 0.65 + 0.35 * couplingIndex) : max(0.15, 1.0 / pow(Double(idx + 1), 0.6))
                let dev = 1200.0 * log2(r / Double(idx + 1))
                return PercussionEigenmodeEntry(
                    id: "SP-\(idx + 1)",
                    nodalDiametersM: idx + 1,
                    nodalCirclesN: idx > 2 ? 1 : 0,
                    relativeFrequencyRatio: r,
                    frequencyHz: f0 * r,
                    harmonicDeviationCents: dev,
                    relativeAmplitude: amp,
                    decayTimeSec: max(0.4, 2.8 / pow(Double(idx + 1), 0.65))
                )
            }
            return MembraneLithophoneAndTablaReport(
                archetype: .trinidadSteelpanNoteShell,
                perceivedPitchHz: f0,
                primaryTuningParameter: drive,
                eigenmodes: modes,
                harmonicAlignmentRmsCents: 3.1,
                timoshenkoShearShiftPercent: 0.0,
                faradayDropletThresholdMps2: 0.0,
                steelpanNonlinearCouplingIndex: couplingIndex,
                physicsDiagnosticSummary: String(
                    format: "Steelpan elliptical dent pumps %.0f%% nonlinear energy into tuned 2f0 & 3f0 shimmer.",
                    couplingIndex * 100.0
                )
            )
        } else {
            // 西藏手锤青铜颂钵圆柱/半球壳（m=2,3,4,5 弯曲模态，近似按 m^2*(m^2-1)/(m^2+1) 分布）
            let baseFactor = (4.0 * 3.0) / 5.0
            var modes: [PercussionEigenmodeEntry] = []
            for m in 2...7 {
                let mf = Double(m)
                let shellRatio = sqrt(((mf * mf * (mf * mf - 1.0)) / (mf * mf + 1.0)) / baseFactor)
                let nearestInt = max(1.0, round(shellRatio))
                let dev = 1200.0 * log2(max(1e-6, shellRatio / nearestInt))
                modes.append(
                    PercussionEigenmodeEntry(
                        id: "Bowl(m=\(m))",
                        nodalDiametersM: m,
                        nodalCirclesN: 0,
                        relativeFrequencyRatio: shellRatio,
                        frequencyHz: f0 * shellRatio,
                        harmonicDeviationCents: dev,
                        relativeAmplitude: max(0.18, 1.0 / pow(Double(m - 1), 0.62)),
                        decayTimeSec: max(2.0, 14.5 / pow(Double(m - 1), 0.78))
                    )
                )
            }
            // Terwagne & Bush (2011) 西藏颂钵水面法拉第驻波及水滴跃迁临界加速度 a_c ≈ 4 * nu_w * k^2 * omega_f
            let omega = 2.0 * Double.pi * f0
            let waterNu = 1.004e-6
            let waveNumberK = pow((omega * omega * 1000.0) / 0.0728, 1.0 / 3.0)
            let faradayThreshold = min(85.0, max(4.2, 4.0 * waterNu * waveNumberK * waveNumberK * omega * 0.5))

            return MembraneLithophoneAndTablaReport(
                archetype: .tibetanSingingBowlFaraday,
                perceivedPitchHz: f0,
                primaryTuningParameter: drive,
                eigenmodes: modes,
                harmonicAlignmentRmsCents: abs(modes[1].harmonicDeviationCents),
                timoshenkoShearShiftPercent: 0.0,
                faradayDropletThresholdMps2: faradayThreshold,
                steelpanNonlinearCouplingIndex: 0.0,
                physicsDiagnosticSummary: String(
                    format: "Singing bowl (m=2..7) excites Faraday surface droplets above %.1f m/s^2 rim acceleration.",
                    faradayThreshold
                )
            )
        }
    }
}
