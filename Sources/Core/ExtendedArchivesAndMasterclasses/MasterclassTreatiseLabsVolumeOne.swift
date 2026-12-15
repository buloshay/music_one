import Foundation

/// 【职责说明】：划分 64 节高等科学天文台大师实验课（M01..M64）所属的六大跨学科物理与音乐学研究翼。
/// 【设计模式】：大师实验课研究翼分类枚举（Masterclass Observatory Wing Classifier）。
/// 【设计原则】：遵循开闭原则（OCP），与科学天文台六大交互分翼 1:1 对齐，不改动既有 36 节基础课程计数契约。
public enum MasterclassObservatoryWing: String, Codable, CaseIterable, Sendable, Identifiable {
    /// 第一翼（M01..M12）：擒纵等时性、宝玑终端游丝、COSC 六方位认证与混沌双摆
    case horologyTribologyAndChaos = "wing_01_horology_chaos"
    /// 第二翼（M13..M22）：天文星历、安提基特拉月行差、大自鸣打簧与圣克鲁瓦音乐盒
    case astronomicalOrreryAndAutomata = "wing_02_orrery_automata"
    /// 第三翼（M23..M34）：正交各向异性薄板 FDTD、定音鼓釜腔、编钟双音与马林巴底切
    case continuumLuthieryAndMetallurgy = "wing_03_luthiery_metallurgy"
    /// 第四翼（M35..M46）：56 历史律学文献、Wilson 多胞体、Fokker 周期块与轨形对位
    case microtonalTreatiseAndOrbifolds = "wing_04_microtonal_orbifold"
    /// 第五翼（M47..M55）：非洲项链时间线、卡纳塔克 Tihai、甘美兰互锁与英式鸣钟群论
    case ethnomusicologyAndCampanology = "wing_05_ethno_campanology"
    /// 第六翼（M56..M64）：建筑混响四公式、Zwicker 24-Bark 掩蔽、Farina 反卷积与 MIDI 2.0
    case spatialPsychoacousticsAndProtocols = "wing_06_spatial_protocols"

    /// Identifiable 协议唯一键
    public var id: String { rawValue }

    /// 面向天文台顶栏的研究翼英文全称
    public var englishWingTitle: String {
        switch self {
        case .horologyTribologyAndChaos:
            return "Wing I · Escapements, COSC & Chaos"
        case .astronomicalOrreryAndAutomata:
            return "Wing II · Orreries, Sonnerie & Automata"
        case .continuumLuthieryAndMetallurgy:
            return "Wing III · Luthiery Plates, Bells & Arch Voicing"
        case .microtonalTreatiseAndOrbifolds:
            return "Wing IV · 56 Treatises, Polytopes & Orbifolds"
        case .ethnomusicologyAndCampanology:
            return "Wing V · Necklaces, Tihais & Campanology"
        case .spatialPsychoacousticsAndProtocols:
            return "Wing VI · Spatial Chambers, Zwicker & MIDI 2.0"
        }
    }

    /// 紧凑胶囊徽章标题
    public var compactBadgeTitle: String {
        switch self {
        case .horologyTribologyAndChaos: return "Horology"
        case .astronomicalOrreryAndAutomata: return "Orrery"
        case .continuumLuthieryAndMetallurgy: return "Luthiery"
        case .microtonalTreatiseAndOrbifolds: return "Treatises"
        case .ethnomusicologyAndCampanology: return "Rhythm"
        case .spatialPsychoacousticsAndProtocols: return "Acoustics"
        }
    }

    /// 对应的 SF Symbols 精密科学仪器图标
    public var symbolName: String {
        switch self {
        case .horologyTribologyAndChaos: return "dial.high.fill"
        case .astronomicalOrreryAndAutomata: return "sparkles"
        case .continuumLuthieryAndMetallurgy: return "waveform.path.ecg"
        case .microtonalTreatiseAndOrbifolds: return "cube.transparent.fill"
        case .ethnomusicologyAndCampanology: return "bell.badge.waveform.fill"
        case .spatialPsychoacousticsAndProtocols: return "dot.radiowaves.left.and.right"
        }
    }
}

/// 【职责说明】：完整定义一节高等科学天文台大师实验课（M01..M64），包含历史文献公式、锚定扩展机芯、故障态参数、大师校准态参数及可执行物理验收断言。
/// 【设计模式】：可执行科学实验课聚合值对象（Executable Masterclass Lab Aggregate DTO）。
/// 【设计原则】：遵循单一职责原则（SRP），每节实验课复用 `InteractiveLessonRepairEvaluator` 真实物理核进行双向闭环校验（故障必败、校准必过）。
public struct MasterclassTreatiseLab: Equatable, Codable, Sendable, Identifiable {
    /// 全局唯一标识符（如 `"masterclass-01-airy-isochronism"`）
    public let id: String
    /// 实验课顺序编号（`1 ... 64`）
    public let labNumber: Int
    /// 所属科学天文台研究翼
    public let wing: MasterclassObservatoryWing
    /// 历史科学文献与年代引文（纯英文）
    public let historicalCitation: String
    /// 实验课英文标题
    public let englishTitle: String
    /// 核心数学物理控制方程摘要（纯英文 ASCII / LaTeX 公式表示）
    public let governingEquationAscii: String
    /// 物理声学实验原理深度导读（纯英文）
    public let scientificBrief: String
    /// 交互操作与定量校准指令（纯英文）
    public let calibrationProtocol: String
    /// 关联的扩展或核心机芯编号（如 `"horology-049-antikythera-metonic-pin-slot"`）
    public let anchorMechanismID: String
    /// 初始失调/待探究参数覆写表
    public let uncalibratedOverrides: [PolyParameterAddress: Double]
    /// 标准科学校准参数覆写表
    public let calibratedReferenceOverrides: [PolyParameterAddress: Double]
    /// 定量物理验收约束数组
    public let quantitativeConstraints: [LessonQuantitativeConstraint]

    /// 构造高等科学大师实验课条目
    public init(
        number: Int,
        slug: String,
        wing: MasterclassObservatoryWing,
        citation: String,
        title: String,
        equation: String,
        brief: String,
        protocolText: String,
        anchorMechanismID: String,
        uncalibrated: [PolyParameterAddress: Double],
        calibrated: [PolyParameterAddress: Double],
        constraints: [LessonQuantitativeConstraint]
    ) {
        self.id = String(format: "masterclass-%02d-%@", number, slug)
        self.labNumber = min(max(number, 1), 64)
        self.wing = wing
        self.historicalCitation = citation
        self.englishTitle = title
        self.governingEquationAscii = equation
        self.scientificBrief = brief
        self.calibrationProtocol = protocolText
        self.anchorMechanismID = anchorMechanismID

        var cleanUncal: [PolyParameterAddress: Double] = [:]
        for (k, v) in uncalibrated { cleanUncal[k] = k.clamp(v) }
        self.uncalibratedOverrides = cleanUncal

        var cleanCal: [PolyParameterAddress: Double] = [:]
        for (k, v) in calibrated { cleanCal[k] = k.clamp(v) }
        self.calibratedReferenceOverrides = cleanCal

        self.quantitativeConstraints = constraints
    }

    /// 带 `M01` 前缀的规范实验课标题
    public var numberedLabTitle: String {
        String(format: "M%02d · %@", labNumber, englishTitle)
    }

    /// 转换为 `InteractiveHorologyLesson` 以便直接调用 `InteractiveLessonRepairEvaluator` 统一物理求值核
    public func asExecutableDiagnosticLesson() -> InteractiveHorologyLesson {
        let mappedChapter: HorologyCurriculumChapter
        switch wing {
        case .horologyTribologyAndChaos: mappedChapter = .concentricPolyrhythmPhasing
        case .astronomicalOrreryAndAutomata: mappedChapter = .planetaryEuclideanEscapement
        case .continuumLuthieryAndMetallurgy: mappedChapter = .nodalLuthieryDiagnosis
        case .microtonalTreatiseAndOrbifolds: mappedChapter = .microtonalBeatingResolution
        case .ethnomusicologyAndCampanology: mappedChapter = .planetaryEuclideanEscapement
        case .spatialPsychoacousticsAndProtocols: mappedChapter = .chamberSuikinkutsuAcoustics
        }
        return InteractiveHorologyLesson(
            id: id,
            number: min(36, max(1, labNumber)),
            chapter: mappedChapter,
            tier: min(5, 2 + (labNumber % 4)),
            title: englishTitle,
            symptom: historicalCitation,
            physicsBrief: scientificBrief,
            directive: calibrationProtocol,
            baseMechanismID: anchorMechanismID,
            brokenOverrides: uncalibratedOverrides,
            referenceRepair: calibratedReferenceOverrides,
            constraints: quantitativeConstraints
        )
    }

    /// 在给定 24 项引擎参数快照下执行实时物理校准判定
    public func evaluateCalibration(
        parameters: [PolyParameterAddress: Double]
    ) -> LessonDiagnosisEvaluationResult {
        let adapted = asExecutableDiagnosticLesson()
        let rawResult = InteractiveLessonRepairEvaluator.evaluate(lesson: adapted, parameters: parameters)
        return LessonDiagnosisEvaluationResult(
            lessonID: id,
            isFullyRepaired: rawResult.isFullyRepaired,
            completionFraction: rawResult.completionFraction,
            checkDetails: rawResult.checkDetails
        )
    }

    /// 生成失调初始态或标准参考校准态的完整 24 参数表
    public func resolvedParameters(applyCalibratedSolution: Bool) -> [PolyParameterAddress: Double] {
        let pool = StudioExpansionArchiveEngine.unified176Presets
        let base = pool.first { $0.id == anchorMechanismID }
        var map: [PolyParameterAddress: Double] = [:]
        for addr in PolyParameterAddress.allCases {
            map[addr] = base?.parameterValues[addr] ?? addr.defaultValue
        }
        for (k, v) in uncalibratedOverrides {
            map[k] = k.clamp(v)
        }
        if applyCalibratedSolution {
            for (k, v) in calibratedReferenceOverrides {
                map[k] = k.clamp(v)
            }
        }
        return map
    }
}

/// 【职责说明】：承载第一卷（M01 .. M22：钟表擒纵摩擦学、COSC 认证、混沌双摆、天文星历、大自鸣与圣克鲁瓦自动机）共 22 节可执行大师实验课。
/// 【设计模式】：静态实验课卷册分区（Masterclass Treatise Labs Volume I）。
/// 【设计原则】：遵循单一职责原则（SRP），每节实验课的失调态与校准态均满足真实物理求解器的严格不等式对比。
public enum MasterclassTreatiseLabsVolumeOne {

    /// 第一卷全部 22 节大师实验课（M01 .. M22）
    public static let labs01To22: [MasterclassTreatiseLab] = [
        MasterclassTreatiseLab(
            number: 1,
            slug: "airy-1826-escapement-isochronism-theorem",
            wing: .horologyTribologyAndChaos,
            citation: "George Biddell Airy, Cambridge Philosophical Transactions (1826)",
            title: "Airy Isochronism & Dead-Center Impulse Symmetry",
            equation: "Delta_T / T = -Integral[ F(phi) * sin(phi) dphi ] / (2 * pi * I * omega_0^2 * Phi_0)",
            brief: "Airy proved that an impulse delivered symmetrically across bottom-dead-center (phi = 0) injects energy without shifting oscillator period, whereas recoil before dead-center retards rate.",
            protocolText: "Center magnetic vortex locking (>= 0.82) and stabilize angular rate inside [0.95, 1.05] to zero out pre-center recoil drift.",
            anchorMechanismID: "horology-01-kyoto-tourbillon",
            uncalibrated: [.magneticWellBlend: 0.24, .motionRateMultiplier: 1.62],
            calibrated: [.magneticWellBlend: 0.88, .motionRateMultiplier: 1.00],
            constraints: [
                .parameterInWindow(address: .magneticWellBlend, minVal: 0.82, maxVal: 1.0, label: "Dead-center vortex lock >= 82%"),
                .parameterInWindow(address: .motionRateMultiplier, minVal: 0.95, maxVal: 1.05, label: "Isochronous angular rate [0.95x, 1.05x]")
            ]
        ),
        MasterclassTreatiseLab(
            number: 2,
            slug: "edouard-phillips-1861-terminal-overcoil",
            wing: .horologyTribologyAndChaos,
            citation: "Edouard Phillips, Memoire sur le spiral reglant (Paris, 1861)",
            title: "Phillips Terminal Curve CoG Concentricity",
            equation: "Integral_0^L [ x(s) ds ] = 0,  Integral_0^L [ y(s) ds ] = 0,  R_CoG^2 = 0",
            brief: "A flat Archimedean hairspring shifts its center of gravity laterally during expansion, causing vertical positional errors until a raised Breguet-Phillips terminal curve restores zero dipole moment.",
            protocolText: "Eliminate lateral gravity bias (|Tilt X| <= 0.06 g) and lock prime 4:5:7:9 concentric cages (LCM >= 140).",
            anchorMechanismID: "horology-04-breguet-hairspring-quartet",
            uncalibrated: [.gravityTiltX: 0.68, .rotor2Sides: 4.0, .rotor3Sides: 6.0],
            calibrated: [.gravityTiltX: 0.00, .rotor0Sides: 4.0, .rotor1Sides: 5.0, .rotor2Sides: 7.0, .rotor3Sides: 9.0],
            constraints: [
                .parameterInWindow(address: .gravityTiltX, minVal: -0.06, maxVal: 0.06, label: "Zeroed lateral CoG tilt [-0.06g, +0.06g]"),
                .polyrhythmCycleLcmRange(minLcm: 140, maxLcm: 1500, label: "Four-cage prime cycle >= 140 pulses")
            ]
        ),
        MasterclassTreatiseLab(
            number: 3,
            slug: "iso-3159-cosc-six-position-thermal-trial",
            wing: .horologyTribologyAndChaos,
            citation: "ISO 3159 / Controle Officiel Suisse des Chronometres (1973)",
            title: "COSC 15-Day 5-Position & 8C-38C Thermal Trial",
            equation: "M in [-4.0, +6.0] s/d,  V_mean <= 2.0 s/d,  |C_thermal| <= 0.60 s/(d*C)",
            brief: "Official chronometer certification tests uncased movements across CH, FH, 6H, 9H, 3H positions and 8C/23C/38C ovens, requiring paramagnetic Nivarox-1 high-modulus elasticity.",
            protocolText: "Raise normalized elastic modulus (>= 0.88) for Nivarox-1 stability and keep master tempo locked inside [88, 104] BPM.",
            anchorMechanismID: "horology-066-harrison-h4-diamond-pallet-remontoire",
            uncalibrated: [.youngsModulusNormalized: 0.28, .masterTempoBpm: 168.0],
            calibrated: [.youngsModulusNormalized: 0.92, .masterTempoBpm: 96.0],
            constraints: [
                .parameterInWindow(address: .youngsModulusNormalized, minVal: 0.88, maxVal: 1.0, label: "Nivarox-1 elastic stability >= 88%"),
                .parameterInWindow(address: .masterTempoBpm, minVal: 88.0, maxVal: 104.0, label: "Reference chronometer beat [88, 104] BPM")
            ]
        ),
        MasterclassTreatiseLab(
            number: 4,
            slug: "witschi-acoustic-timegrapher-beat-error",
            wing: .horologyTribologyAndChaos,
            citation: "Witschi Chronoscope Acoustic Piezo Metrology (Buren, 1968)",
            title: "Acoustic Timegrapher 3-Pulse Lift-Angle Inversion",
            equation: "Phi_amp = theta_lift / (2 * sin(pi * f_0 * t_unlock_to_drop))",
            brief: "Each half-oscillation emits three piezo transients: pallet unlock, impulse jewel impact, and escape-tooth drop; asymmetric tick-tock intervals diagnose collet beat error.",
            protocolText: "Calibrate hardened pallet mallet hardness into [0.70, 0.86] so Hertzian centroid clears 1,450 Hz for clean piezo onset detection.",
            anchorMechanismID: "horology-069-daniels-coaxial-free-sprung-chronometer",
            uncalibrated: [.malletHardness: 0.12],
            calibrated: [.malletHardness: 0.78],
            constraints: [
                .parameterInWindow(address: .malletHardness, minVal: 0.70, maxVal: 0.86, label: "Ruby pallet hardness [70%, 86%]"),
                .hertzianSpectralCentroidWindow(minHz: 1450.0, maxHz: 6500.0, label: "Crisp piezo impulse centroid >= 1450 Hz")
            ]
        ),
        MasterclassTreatiseLab(
            number: 5,
            slug: "epicycloidal-ogival-vs-involute-gear-friction",
            wing: .horologyTribologyAndChaos,
            citation: "Charles-Etienne Louis Camus (1733) & British Horological BS 978",
            title: "Cycloidal Going-Train vs Involute Center-Distance Tolerance",
            equation: "eta_mesh = 1 - mu * pi * (1/Z_wheel + 1/Z_pinion) * (s_approach^2 + s_recess^2)",
            brief: "Watch trains drive torque step-up (wheel -> small lantern/leaves pinion); ogival epicycloids prevent recess jamming at 6-leaf pinions without lubrication.",
            protocolText: "Engage Planetary epicyclic gear topology (mode = 1) and configure 3 : 5 : 7 : 8 compound step-up ratios (LCM = 840).",
            anchorMechanismID: "horology-051-dondi-astrarium-seven-planet",
            uncalibrated: [.arenaTopologyMode: 2.0, .rotor0Sides: 4.0, .rotor1Sides: 4.0, .rotor2Sides: 4.0, .rotor3Sides: 0.0, .rotor4Sides: 0.0],
            calibrated: [.arenaTopologyMode: 1.0, .rotor0Sides: 3.0, .rotor1Sides: 5.0, .rotor2Sides: 7.0, .rotor3Sides: 8.0, .rotor4Sides: 0.0],
            constraints: [
                .parameterInWindow(address: .arenaTopologyMode, minVal: 0.9, maxVal: 1.1, label: "Planetary epicyclic mesh engaged"),
                .polyrhythmCycleLcmRange(minLcm: 800, maxLcm: 900, label: "Compound train period 840 pulses")
            ]
        ),
        MasterclassTreatiseLab(
            number: 6,
            slug: "huygens-1665-anti-phase-beam-synchronization",
            wing: .horologyTribologyAndChaos,
            citation: "Christiaan Huygens, Letter to Royal Society on Sympathy of Clocks (1665)",
            title: "Huygens Sympathetic Anti-Phase Beam Locking",
            equation: "M * X_ddot + C * X_dot + K * X = -m * L * (theta1_ddot + theta2_ddot)",
            brief: "Two pendulum clocks hanging on a compliant wooden beam transfer momentum until in-phase beam motion damps out, leaving pure 180-degree anti-phase lock!",
            protocolText: "Select Coupled Pendulum topology (mode = 2) and tune vortex coupling into [0.80, 0.92] to lock anti-phase oscillation.",
            anchorMechanismID: "horology-057-janvier-resonance-double-pendulum",
            uncalibrated: [.arenaTopologyMode: 0.0, .magneticWellBlend: 0.18],
            calibrated: [.arenaTopologyMode: 2.0, .magneticWellBlend: 0.86],
            constraints: [
                .parameterInWindow(address: .arenaTopologyMode, minVal: 1.9, maxVal: 2.0, label: "Coupled Pendulum mode active"),
                .parameterInWindow(address: .magneticWellBlend, minVal: 0.80, maxVal: 0.92, label: "Sympathetic beam coupling [80%, 92%]")
            ]
        ),
        MasterclassTreatiseLab(
            number: 7,
            slug: "benettin-lyapunov-double-pendulum-divergence",
            wing: .horologyTribologyAndChaos,
            citation: "Giancarlo Benettin et al., Physical Review A 14, 2338 (1976)",
            title: "Maximal Lyapunov Exponent & Hamiltonian Chaos",
            equation: "lambda_max = lim_{N->inf} (1 / N*dt) * Sum_k ln( ||delta_x_k|| / d_0 )",
            brief: "Below small energy the Lagrangian double pendulum stays quasi-periodic on KAM tori (lambda_max ~ 0); above horizon turnover, positive lambda_max unleashes exponential trajectory divergence.",
            protocolText: "Set Coupled Pendulum topology (mode = 2), lower vortex restraint (<= 0.35), and elevate vertical gravity drive (>= 0.40 g) to enter positive-Lyapunov chaos.",
            anchorMechanismID: "horology-175-benettin-lyapunov-chaotic-double-pendulum-bell",
            uncalibrated: [.arenaTopologyMode: 0.0, .magneticWellBlend: 0.95, .gravityTiltY: 0.05],
            calibrated: [.arenaTopologyMode: 2.0, .magneticWellBlend: 0.25, .gravityTiltY: 0.48],
            constraints: [
                .parameterInWindow(address: .magneticWellBlend, minVal: 0.0, maxVal: 0.35, label: "Unbounded KAM chaos well <= 35%"),
                .parameterInWindow(address: .gravityTiltY, minVal: 0.40, maxVal: 1.0, label: "High gravitational potential >= +0.40g")
            ]
        ),
        MasterclassTreatiseLab(
            number: 8,
            slug: "foucault-1851-coriolis-azimuthal-precession",
            wing: .horologyTribologyAndChaos,
            citation: "Leon Foucault, Comptes Rendus de l'Academie des Sciences (1851)",
            title: "Foucault Sine-Latitude Precession inside Pantheon",
            equation: "Omega_precession = -Omega_Earth * sin(phi_latitude),  T_360 = 23.9344 h / |sin(phi)|",
            brief: "At Paris latitude 48.85 deg N, Coriolis acceleration rotates the vertical oscillation plane clockwise by 11.32 deg/hour while vast 57,500 m^3 dome acoustics sustain each strike.",
            protocolText: "Expand FDN chamber size into [0.80, 0.95] so Schroeder RT60 falls into the [2.6, 5.2] s Pantheon rotunda window.",
            anchorMechanismID: "horology-062-foucault-pantheon-precession-rose",
            uncalibrated: [.soundboxFDNSize: 0.12, .soundboxFDNWetMix: 0.08],
            calibrated: [.soundboxFDNSize: 0.92, .soundboxFDNWetMix: 0.50],
            constraints: [
                .parameterInWindow(address: .soundboxFDNSize, minVal: 0.80, maxVal: 0.95, label: "Pantheon rotunda volume [80%, 95%]"),
                .schroederRt60Window(minSec: 2.60, maxSec: 5.60, label: "Rotunda decay window [2.60 s, 5.60 s]")
            ]
        ),
        MasterclassTreatiseLab(
            number: 9,
            slug: "garwin-1969-superball-tangential-spin-reversal",
            wing: .horologyTribologyAndChaos,
            citation: "Richard L. Garwin, Kinematics of an Ultraelastic Rough Ball, Am. J. Phys. (1969)",
            title: "Garwin Rough-Wall Tangential Spin-Flip Matrix",
            equation: "[v_x', R*omega']^T = (1/(1+alpha)) * [[1 - alpha*e_t, alpha*(1+e_t)], [1+e_t, alpha - e_t]] * [v_x, R*omega]^T",
            brief: "For a solid sphere (alpha = 2/5) against a high-grip rubberized rim (e_t -> 1), tangential velocity and spin periodically exchange sign, causing retrograde bounce trajectories!",
            protocolText: "Boost motion rate into [1.10x, 1.35x] and tune crisp obsidian mallet hardness (>= 0.72) to sustain high-spin Magnus rebounds.",
            anchorMechanismID: "horology-174-garwin-ultra-elastic-superball-spin-reversal",
            uncalibrated: [.motionRateMultiplier: 0.45, .malletHardness: 0.22],
            calibrated: [.motionRateMultiplier: 1.18, .malletHardness: 0.78],
            constraints: [
                .parameterInWindow(address: .motionRateMultiplier, minVal: 1.10, maxVal: 1.35, label: "High-spin angular drive [1.10x, 1.35x]"),
                .parameterInWindow(address: .malletHardness, minVal: 0.72, maxVal: 0.95, label: "Ultra-elastic rebound stiffness >= 72%")
            ]
        ),
        MasterclassTreatiseLab(
            number: 10,
            slug: "star-polygon-billiard-caustic-envelope",
            wing: .horologyTribologyAndChaos,
            citation: "Jakob Steiner & George Birkhoff Dynamical Billiards (1927)",
            title: "Schlafli {N/k} Star-Polygon Caustic Envelope Radius",
            equation: "r_caustic / R_circum = cos(pi * k / N)",
            brief: "Chords skipping k vertices around an N-gon wrap an inner concentric caustic circle of radius R * cos(pi * k / N), clustering acoustic strikes into dense polyrhythmic bursts.",
            protocolText: "Configure pairwise-coprime 5 : 7 : 9 polygons (LCM = 315) to trace non-degenerate star caustics.",
            anchorMechanismID: "horology-08-observatory-tuning-fork-chronograph",
            uncalibrated: [.rotor0Sides: 4.0, .rotor1Sides: 4.0, .rotor2Sides: 8.0, .rotor3Sides: 0.0, .rotor4Sides: 0.0],
            calibrated: [.rotor0Sides: 5.0, .rotor1Sides: 7.0, .rotor2Sides: 9.0, .rotor3Sides: 0.0, .rotor4Sides: 0.0],
            constraints: [
                .polyrhythmCycleLcmRange(minLcm: 300, maxLcm: 330, label: "5:7:9 caustic cycle = 315 pulses"),
                .parameterInWindow(address: .rotor1Sides, minVal: 6.9, maxVal: 7.1, label: "Heptagonal Rotor II active")
            ]
        ),
        MasterclassTreatiseLab(
            number: 11,
            slug: "maltese-cross-stopwork-constant-torque-window",
            wing: .horologyTribologyAndChaos,
            citation: "Geneva Watchmaking Guild Barrel Stopwork Ordinance (1785)",
            title: "Maltese-Cross Mainspring Middle-Turn Torque Window",
            equation: "eta_plateau = (tau_max - tau_min) / tau_mean <= 0.08 across turns [1.5, 5.5]",
            brief: "An S-shaped steel mainspring delivers excessive initial torque (causing banking/rebanking) and weak final torque; a 5-finger Maltese cross locks delivery to the flat central plateau.",
            protocolText: "Stabilize master output gain in [0.80, 0.90] and lock 4 : 5 : 8 : 10 planetary gear train (LCM = 40).",
            anchorMechanismID: "horology-158-maltese-cross-geneva-stopwork-constant-torque",
            uncalibrated: [.masterOutputGain: 1.18, .rotor0Sides: 3.0, .rotor1Sides: 7.0, .rotor2Sides: 11.0, .rotor3Sides: 0.0],
            calibrated: [.masterOutputGain: 0.85, .rotor0Sides: 4.0, .rotor1Sides: 5.0, .rotor2Sides: 8.0, .rotor3Sides: 10.0],
            constraints: [
                .parameterInWindow(address: .masterOutputGain, minVal: 0.80, maxVal: 0.90, label: "Truncated torque plateau gain [80%, 90%]"),
                .polyrhythmCycleLcmRange(minLcm: 38, maxLcm: 42, label: "4:5:8:10 stopwork cycle = 40 pulses")
            ]
        ),
        MasterclassTreatiseLab(
            number: 12,
            slug: "monolithic-silicon-flexure-thermal-oxide",
            wing: .horologyTribologyAndChaos,
            citation: "CSEM Neuchatel DRIE Silicon Oscillator & SiO2 Coat (2008)",
            title: "DRIE Silicon [100] & Thermal SiO2 Zero-CTE Compensation",
            equation: "dE/dT (Silicon) < 0  +  dE/dT (Amorphous SiO2) > 0  =>  df/dT = 0.0 ppm/C",
            brief: "Bare silicon softens with heat (-60 ppm/C), whereas grown amorphous silicon dioxide stiffens with heat (+190 ppm/C); a 3.2-micron oxide skin yields zero thermal drift and zero pivot friction!",
            protocolText: "Maximize elastic modulus (>= 0.92) and position strike coordinates off center nodes so Mode #1 spatial coupling exceeds 0.32.",
            anchorMechanismID: "horology-070-silicon-buckling-blade-geneva-15hz",
            uncalibrated: [.youngsModulusNormalized: 0.30, .strikePositionX: 0.50, .strikePositionY: 0.50],
            calibrated: [.youngsModulusNormalized: 0.96, .strikePositionX: 0.24, .strikePositionY: 0.34],
            constraints: [
                .parameterInWindow(address: .youngsModulusNormalized, minVal: 0.92, maxVal: 1.0, label: "Oxide-compensated silicon modulus >= 92%"),
                .modalSpatialGainAtLeast(modeIndex: 0, minGain: 0.32, label: "Off-node silicon plate coupling >= 0.32")
            ]
        ),
        MasterclassTreatiseLab(
            number: 13,
            slug: "stern-brocot-huygens-planetary-gear-synthesis",
            wing: .astronomicalOrreryAndAutomata,
            citation: "Christiaan Huygens, Descriptio Automati Planetarii (1682)",
            title: "Stern-Brocot Continued-Fraction Epicyclic Gear Synthesis",
            equation: "206 / 131 = 1 + 1/(1 + 1/(1 + 1/(2 + ...)))  ->  Saturn/Earth 29.457-Year Train",
            brief: "Huygens invented continued-fraction rational approximation to factor transcendental planetary orbital periods into manufacturable brass wheels with <= 120 teeth per stage.",
            protocolText: "Engage Planetary topology (mode = 1) and activate five distinct planetary rotors 3 : 5 : 7 : 8 : 10 (LCM = 840).",
            anchorMechanismID: "horology-051-dondi-astrarium-seven-planet",
            uncalibrated: [.arenaTopologyMode: 0.0, .rotor4Sides: 0.0, .rotor3Sides: 0.0],
            calibrated: [.arenaTopologyMode: 1.0, .rotor0Sides: 3.0, .rotor1Sides: 5.0, .rotor2Sides: 7.0, .rotor3Sides: 8.0, .rotor4Sides: 10.0],
            constraints: [
                .parameterInWindow(address: .arenaTopologyMode, minVal: 0.9, maxVal: 1.1, label: "Epicyclic planetary train active"),
                .polyrhythmCycleLcmRange(minLcm: 820, maxLcm: 860, label: "Five-wheel continued-fraction LCM = 840")
            ]
        ),
        MasterclassTreatiseLab(
            number: 14,
            slug: "antikythera-k1-k2-pin-slot-lunar-anomaly",
            wing: .astronomicalOrreryAndAutomata,
            citation: "Tony Freeth et al., Nature 444, 587–591 (2006)",
            title: "Antikythera 64:64 Eccentric Pin-and-Slot Lunar Velocity",
            equation: "omega_out / omega_in = 1 + (e/R) * cos(theta) / [1 + (e/R)^2 + 2*(e/R)*cos(theta)]",
            brief: "Two coaxial 64-tooth bronze gears offset by 1.1 mm coupled via a radial pin-and-slot crank reproduce Hipparchus's +/- 12% perigee-to-apogee lunar angular velocity modulation!",
            protocolText: "Set Pythagorean tuning (index = 2) and configure 3 : 5 : 9 : 11 Metonic-Saros gears (LCM = 495).",
            anchorMechanismID: "horology-049-antikythera-metonic-pin-slot",
            uncalibrated: [.temperamentIndex: 10.0, .rotor3Sides: 0.0],
            calibrated: [.temperamentIndex: 2.0, .rotor0Sides: 3.0, .rotor1Sides: 5.0, .rotor2Sides: 9.0, .rotor3Sides: 11.0],
            constraints: [
                .parameterInWindow(address: .temperamentIndex, minVal: 1.9, maxVal: 2.1, label: "Hellenistic Pythagorean tuning active"),
                .polyrhythmCycleLcmRange(minLcm: 490, maxLcm: 500, label: "3:5:9:11 Metonic cycle = 495 pulses")
            ]
        ),
        MasterclassTreatiseLab(
            number: 15,
            slug: "kepler-1619-harmonices-mundi-eccentric-motet",
            wing: .astronomicalOrreryAndAutomata,
            citation: "Johannes Kepler, Harmonices Mundi Book V (Linz, 1619)",
            title: "Kepler Second-Law Perihelion-to-Aphelion Angular Ratios",
            equation: "omega_peri / omega_aph = [(1 + e) / (1 - e)]^2  (Saturn ~ 5:4, Mars ~ 3:2, Earth ~ 16:15)",
            brief: "Conservation of areal velocity r^2 * theta_dot = h causes planets with eccentricity e to sweep faster at perihelion than aphelion by ((1+e)/(1-e))^2, singing exact just intervals!",
            protocolText: "Select 5-Limit Just Intonation (index = 0) and lengthen crystal modal sustain into [4.5, 6.2] s.",
            anchorMechanismID: "horology-055-kepler-harmonices-mundi-perihelion",
            uncalibrated: [.temperamentIndex: 10.0, .modalDecaySeconds: 0.65],
            calibrated: [.temperamentIndex: 0.0, .modalDecaySeconds: 5.00],
            constraints: [
                .parameterInWindow(address: .temperamentIndex, minVal: 0.0, maxVal: 0.1, label: "5-Limit Just Intonation engaged"),
                .parameterInWindow(address: .modalDecaySeconds, minVal: 4.5, maxVal: 6.2, label: "Celestial crystal decay [4.5 s, 6.2 s]")
            ]
        ),
        MasterclassTreatiseLab(
            number: 16,
            slug: "grande-sonnerie-rack-snail-surprise-piece",
            wing: .astronomicalOrreryAndAutomata,
            citation: "Francois Crespe, Essai sur les montres a repetition (Geneva, 1804)",
            title: "Minute-Repeater Surprise-Piece & Zero-Quarter Skip",
            equation: "N_strikes(H, M) = H + 2*floor(M/15) + (M mod 15),  skip gap if floor(M/15) == 0",
            brief: "At xx:59:59 the minute snail hovers on a precipice; a spring-loaded Surprise-Piece snaps forward precisely at :00 to prevent striking 12 hours + 59 minutes erroneously, while skipping empty quarter silence at 12:04!",
            protocolText: "Maintain dry watchmaker booth clarity (C80 >= +4.5 dB) by constraining FDN box size <= 0.35 and wet mix <= 0.28.",
            anchorMechanismID: "horology-02-geneva-minute-repeater",
            uncalibrated: [.soundboxFDNSize: 0.92, .soundboxFDNWetMix: 0.82],
            calibrated: [.soundboxFDNSize: 0.24, .soundboxFDNWetMix: 0.22],
            constraints: [
                .schroederClarityC80AtLeast(minC80Db: 4.5, label: "Crisp repeater strike clarity C80 >= +4.5 dB"),
                .parameterInWindow(address: .soundboxFDNSize, minVal: 0.10, maxVal: 0.35, label: "Watchmaker audition booth size <= 35%")
            ]
        ),
        MasterclassTreatiseLab(
            number: 17,
            slug: "cathedral-wire-gong-dispersion-titanium-case",
            wing: .astronomicalOrreryAndAutomata,
            citation: "Audemars Piguet & EPFL Supersonnerie Acoustic Patent (2015)",
            title: "Double-Turn Cathedral Gong & Titanium Soundboard Case",
            equation: "Z_case = rho * c_L;  Ti-6Al-4V (4430 kg/m3) vs Pt-950 (21450 kg/m3) -> +6.4 dB SPL",
            brief: "Heavy platinum watch cases mismatch air acoustic impedance and swallow gong energy; low-density Grade-5 titanium paired with an inner spruce-like gong soundboard projects +6 dB clearer partials.",
            protocolText: "Select Free-Bar gong resonator (bodyKind = 0), raise steel modulus (>= 0.90), and strike near the 0.30 Mode #2 anti-node.",
            anchorMechanismID: "horology-059-vallee-de-joux-cathedral-carillon-four",
            uncalibrated: [.resonatorBodyKind: 2.0, .youngsModulusNormalized: 0.32, .strikePositionX: 0.50],
            calibrated: [.resonatorBodyKind: 0.0, .youngsModulusNormalized: 0.95, .strikePositionX: 0.30],
            constraints: [
                .parameterInWindow(address: .resonatorBodyKind, minVal: 0.0, maxVal: 0.1, label: "Free-bar wire gong mode active"),
                .modalSpatialGainAtLeast(modeIndex: 1, minGain: 0.28, label: "Mode #2 clang overtone gain >= 0.28")
            ]
        ),
        MasterclassTreatiseLab(
            number: 18,
            slug: "sainte-croix-tip-lead-cantilever-comb",
            wing: .astronomicalOrreryAndAutomata,
            citation: "Charles Reuge & Paillard Comb-Tuning Manual (Sainte-Croix, 1892)",
            title: "Sainte-Croix Lead-Weighted Comb & Sister-Tooth Allocation",
            equation: "1 + cos(beta*L)*cosh(beta*L) + (m_tip/m_beam)*beta*L*(cos*sinh - sin*cosh) = 0",
            brief: "Soldering a lead pellet under the tip of bass steel comb teeth lowers fundamental frequency by two octaves within a 5-cm pocket watch while duplicate sister teeth prevent rapid-note pin buzz!",
            protocolText: "Tune hardened brass pin impact hardness (>= 0.78) and set decay into [2.8, 4.2] s.",
            anchorMechanismID: "horology-150-sainte-croix-paillard-144-tooth-sublime",
            uncalibrated: [.malletHardness: 0.20, .modalDecaySeconds: 0.45],
            calibrated: [.malletHardness: 0.84, .modalDecaySeconds: 3.45],
            constraints: [
                .hertzianSpectralCentroidWindow(minHz: 1800.0, maxHz: 7500.0, label: "Brass-pin pluck centroid >= 1800 Hz"),
                .parameterInWindow(address: .modalDecaySeconds, minVal: 2.8, maxVal: 4.2, label: "Tempered comb sustain [2.8 s, 4.2 s]")
            ]
        ),
        MasterclassTreatiseLab(
            number: 19,
            slug: "viennese-flotenuhr-gedackt-odd-partials",
            wing: .astronomicalOrreryAndAutomata,
            citation: "Primitivus Niemecz & Joseph Haydn Flotenuhr Clocks (1793)",
            title: "Viennese Flotenuhr Stopped Gedackt Quarter-Wave Pipes",
            equation: "f_n = (2n - 1) * c_air / [4 * (L_pipe + 0.6133 * r_mouth)],  n = 1, 2, 3...",
            brief: "Stopping the top of a pearwood organ pipe with a leather-sealed cork halves the required cabinet height for a given pitch while suppressing all even harmonics (2f, 4f) for sweet flute clarity.",
            protocolText: "Soften air-jet excitation hardness into [0.28, 0.44] and adopt Werckmeister III well-temperament (index = 3).",
            anchorMechanismID: "horology-148-niemirowsky-haydn-mozart-vienna-flotenuhr",
            uncalibrated: [.malletHardness: 0.92, .temperamentIndex: 9.0],
            calibrated: [.malletHardness: 0.36, .temperamentIndex: 3.0],
            constraints: [
                .parameterInWindow(address: .malletHardness, minVal: 0.28, maxVal: 0.44, label: "Gentle bellows air-jet transient [28%, 44%]"),
                .parameterInWindow(address: .temperamentIndex, minVal: 2.9, maxVal: 3.1, label: "18th-century Werckmeister III active")
            ]
        ),
        MasterclassTreatiseLab(
            number: 20,
            slug: "cycloidal-3-4-5-cam-follower-zero-jerk",
            wing: .astronomicalOrreryAndAutomata,
            citation: "Jaquet-Droz Automaton Cam Synthesis & 3-4-5 Polynomial Law",
            title: "3-4-5 Polynomial Cam Profile vs Infinite-Jerk Chatter",
            equation: "s(u) = h * (10*u^3 - 15*u^4 + 6*u^5)  =>  v(0)=v(1)=0,  a(0)=a(1)=0",
            brief: "Simple parabolic or harmonic cams suffer discontinuous acceleration (infinite jerk j = da/dt) at dwell transitions, rattling automaton fingers; 3-4-5 quintic cams guarantee continuous zero-boundary acceleration.",
            protocolText: "Engage Planetary cam drive (mode = 1) and maintain smooth chamber tempo in [84, 98] BPM.",
            anchorMechanismID: "horology-152-jaquet-droz-1774-musicienne-harpsichord",
            uncalibrated: [.arenaTopologyMode: 2.0, .masterTempoBpm: 186.0],
            calibrated: [.arenaTopologyMode: 1.0, .masterTempoBpm: 90.0],
            constraints: [
                .parameterInWindow(address: .arenaTopologyMode, minVal: 0.9, maxVal: 1.1, label: "Planetary cam-stack drive active"),
                .parameterInWindow(address: .masterTempoBpm, minVal: 84.0, maxVal: 98.0, label: "Chatter-free cam cadence [84, 98] BPM")
            ]
        ),
        MasterclassTreatiseLab(
            number: 21,
            slug: "su-song-1088-hydromechanical-constant-head",
            wing: .astronomicalOrreryAndAutomata,
            citation: "Su Song, Xin Yi Xiang Fa Yao (Kaifeng Imperial Observatory, 1092)",
            title: "Su Song Constant-Level Tank & Scoop-Wheel Linkwork",
            equation: "Q_flow = C_d * A_orifice * sqrt(2 * g * H_const)  =>  Delta_t_bucket = V_trip / Q_flow",
            brief: "Su Song's dual overflow constant-head reservoirs ensured steady water discharge filling each bronze scoop in exactly 24 seconds before tripping the counterweight arrest-and-release steelyard.",
            protocolText: "Blend hydromechanical water droplet resonance into [0.35, 0.55] and lock 3 : 4 : 6 : 8 tower gears (LCM = 24).",
            anchorMechanismID: "horology-050-su-song-kaifeng-water-escapement",
            uncalibrated: [.suikinkutsuBubbleMix: 0.00, .rotor2Sides: 7.0, .rotor3Sides: 11.0],
            calibrated: [.suikinkutsuBubbleMix: 0.44, .rotor0Sides: 3.0, .rotor1Sides: 4.0, .rotor2Sides: 6.0, .rotor3Sides: 8.0],
            constraints: [
                .parameterInWindow(address: .suikinkutsuBubbleMix, minVal: 0.35, maxVal: 0.55, label: "Constant-head water cascade [35%, 55%]"),
                .polyrhythmCycleLcmRange(minLcm: 24, maxLcm: 24, label: "24-second scoop cycle = 24 pulses")
            ]
        ),
        MasterclassTreatiseLab(
            number: 22,
            slug: "cowell-theremin-1931-rhythmicon-pitch-tempo-identity",
            wing: .astronomicalOrreryAndAutomata,
            citation: "Henry Cowell, New Musical Resources (1930) & Leon Theremin (1931)",
            title: "Cowell-Theremin Unified Pitch-Polyrhythm Continuum",
            equation: "f_n / f_1 = T_1 / T_n = n   (n = 3, 4, 5, 6, 7 unified time-frequency ratios)",
            brief: "Slowing a 4:5:6:7 septimal dominant-seventh chord down by 64 octaves turns frequency ratios directly into polyrhythmic cross-beats—a physical bridge materialized optically in the 1931 Rhythmicon.",
            protocolText: "Activate 7-Limit Septimal Just Intonation (index = 1) across all five consecutive harmonic polygons 3 : 4 : 5 : 6 : 7 (LCM = 420).",
            anchorMechanismID: "horology-168-henry-cowell-1931-rhythmicon-photoelectric",
            uncalibrated: [.temperamentIndex: 10.0, .rotor4Sides: 0.0],
            calibrated: [.temperamentIndex: 1.0, .rotor0Sides: 3.0, .rotor1Sides: 4.0, .rotor2Sides: 5.0, .rotor3Sides: 6.0, .rotor4Sides: 7.0],
            constraints: [
                .parameterInWindow(address: .temperamentIndex, minVal: 0.9, maxVal: 1.1, label: "7-Limit Septimal Just Intonation active"),
                .polyrhythmCycleLcmRange(minLcm: 420, maxLcm: 420, label: "3:4:5:6:7 harmonic series LCM = 420")
            ]
        )
    ]
}
