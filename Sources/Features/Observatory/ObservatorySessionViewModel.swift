import CoreGraphics
import Foundation
import Observation
import simd

/// 【职责说明】：标识科学天文台八大交互实验翼（擒纵钟表学、天文星象与混沌、连续介质制琴与 Metal 物理场、56 论著微音律与轨形、民族音乐学与编钟群论、空间心理声学与离线母带、176 机芯典藏与 Shepard 变形进化、64 节大师课与 22 子系统校准台）。
/// 【设计模式】：天文台多翼路由枚举策略（Observatory Wing Navigation Strategy）。
/// 【设计原则】：遵循开闭原则（OCP），全部界面标题与徽章严格采用纯英文工程术语以确保零中文泄漏。
public enum ObservatoryWing: Int, CaseIterable, Identifiable, Sendable {
    /// 第 1 翼：擒纵机构极限环、宝玑游丝与 ISO 3159 COSC 天文台认证
    case horologyEscapement = 0
    /// 第 2 翼：开普勒星历仪、安提基特拉销槽与双摆李雅普诺夫混沌台
    case astronomyChaos = 1
    /// 第 3 翼：二维正交各向异性薄板、定音鼓、韦伯斯特号筒与 16 弦共鸣琴马
    case continuumLuthiery = 2
    /// 第 4 翼：56 部微音律历史论著、Wilson CPS 多胞体与 Tymoczko 和弦轨形
    case microtonalOrbifold = 3
    /// 第 5 翼：西非节奏项链、南印度 Tihai 丢番图求解、巴厘岛 Kotekan 与编钟凯莱图
    case ethnomusicologyCampanology = 4
    /// 第 6 翼：28 栋建筑 6 倍频程 RT60、Zwicker 24-Bark 心理声学、Farina 扫频与离线多轨母带
    case spatialPsychoacoustics = 5
    /// 第 7 翼：128 机芯扩展典藏、8 锚点 Shepard 测地线变形、Catmull-Rom 样条与盲眼钟表匠遗传育种
    case expansionMorphVault = 6
    /// 第 8 翼：64 节物理声学大师课实战舱与 22 子系统全链路 Metrological 校准台
    case masterclassCalibration = 7
    /// 第 9 翼：40 支历史管风琴音栓合唱台、16 套编钟滚筒与 Sethares 协和曲谱
    case pipeOrganAutomata = 8
    /// 第 10 翼：AUv3 8 槽位调制矩阵、MIDI 2.0 UMP Q7.25 报文与 Gauntlet 飞行记录仪
    case telemetryModulation = 9
    /// 第 11 翼：24 克雷莫纳名琴拱度与油漆、东亚十二律/编钟与 20 元音 Kelly-Lochbaum 声道
    case organologyPhonetics = 10
    /// 第 12 翼：Thiele-Small 扬声器、磁带磁滞、塔布拉/石磬模态、Xenakis 音筛与计时离合凸轮
    case transducersSpectral = 11
    /// 第 13 翼：历史键盘乐器、世界弹拨偏振、阿拉伯/土耳其/波斯玛卡姆与印度拉格/塔拉
    case worldKeyboardsMusicology = 12
    /// 第 14 翼：录音棚传声器指向性、施罗德 QRD 扩散体、馆藏大复杂机芯与恒星时/ZDF 梯形滤波
    case studioQrdEphemeris = 13
    /// 第 15 翼：表壳静水压、METAS 抗磁屏蔽、三问打簧编排与航空 E6B 对数表圈
    case horologyRegulatorsAtomic = 14
    /// 第 16 翼：高阶 3rd-Order Ambisonics 球谐、磁带偏磁/Dolby SR 与语音清晰度 STI
    case dspMasteringAmbisonics = 15

    /// 唯一稳定标识符
    public var id: Int { rawValue }

    /// 纯英文导航短标签
    public var shortTitle: String {
        switch self {
        case .horologyEscapement:
            return "Escapement"
        case .astronomyChaos:
            return "Orrery & Chaos"
        case .continuumLuthiery:
            return "Luthiery GPU"
        case .microtonalOrbifold:
            return "Microtonal"
        case .ethnomusicologyCampanology:
            return "World & Bells"
        case .spatialPsychoacoustics:
            return "Acoustics"
        case .expansionMorphVault:
            return "176 Vault"
        case .masterclassCalibration:
            return "Labs & Bench"
        case .pipeOrganAutomata:
            return "Organ & Bells"
        case .telemetryModulation:
            return "Mod & UMP"
        case .organologyPhonetics:
            return "Luthiery II"
        case .transducersSpectral:
            return "Analog & Sieve"
        case .worldKeyboardsMusicology:
            return "Maqam & Keys"
        case .studioQrdEphemeris:
            return "QRD & Sidereal"
        case .horologyRegulatorsAtomic:
            return "Case & Chime"
        case .dspMasteringAmbisonics:
            return "HOA & Tape"
        }
    }

    /// 纯英文翼厅完整工程标题
    public var fullTitle: String {
        switch self {
        case .horologyEscapement:
            return "Horology Escapement & ISO 3159 COSC"
        case .astronomyChaos:
            return "Astronomical Orrery & Lyapunov Chaos"
        case .continuumLuthiery:
            return "Continuum Luthiery & Webster Bore Lab"
        case .microtonalOrbifold:
            return "56-Treatise Microtonal & CPS Orbifold"
        case .ethnomusicologyCampanology:
            return "Ethnomusicology & Change-Ringing Lab"
        case .spatialPsychoacoustics:
            return "Spatial RT60, Zwicker & Farina Studio"
        case .expansionMorphVault:
            return "176-Mechanism Vault & Genetic Morpher"
        case .masterclassCalibration:
            return "64 Masterclass Labs & 22-Probe Bench"
        case .pipeOrganAutomata:
            return "40-Stop Pipe Organ & Pinned Automata"
        case .telemetryModulation:
            return "AUv3 Modulation, MIDI 2.0 UMP & Telemetry"
        case .organologyPhonetics:
            return "Cremonese Violins, 12-Lu & Vocal Tract"
        case .transducersSpectral:
            return "Thiele-Small, Tape, Tabla & Xenakis Sieves"
        case .worldKeyboardsMusicology:
            return "Historical Keyboards, Maqam & Hindustani Raga"
        case .studioQrdEphemeris:
            return "Studio Mics, Schroeder QRD, Calibers & ZDF"
        case .horologyRegulatorsAtomic:
            return "ISO 6425 Case, METAS Shielding, Sonnerie & E6B"
        case .dspMasteringAmbisonics:
            return "3rd-Order HOA Ambisonics, Tape Calibration & STI"
        }
    }

    /// SF Symbols 矢量图标名
    public var symbolName: String {
        switch self {
        case .horologyEscapement:
            return "gearshape.2"
        case .astronomyChaos:
            return "sparkles"
        case .continuumLuthiery:
            return "waveform.path.ecg"
        case .microtonalOrbifold:
            return "hexagon"
        case .ethnomusicologyCampanology:
            return "bell"
        case .spatialPsychoacoustics:
            return "cube.transparent"
        case .expansionMorphVault:
            return "square.grid.3x3"
        case .masterclassCalibration:
            return "checkmark.shield"
        case .pipeOrganAutomata:
            return "music.quarternote.3"
        case .telemetryModulation:
            return "gauge.with.dots.needle.67percent"
        case .organologyPhonetics:
            return "tuningfork"
        case .transducersSpectral:
            return "dial.high"
        case .worldKeyboardsMusicology:
            return "pianokeys"
        case .studioQrdEphemeris:
            return "globe.europe.africa"
        case .horologyRegulatorsAtomic:
            return "shield.lefthalf.filled"
        case .dspMasteringAmbisonics:
            return "dot.radiowaves.left.and.right"
        }
    }
}

/// 【职责说明】：封装科学天文台所有 8 大实验翼的交互状态与确定性物理求解快照，严禁在 SwiftUI `View.body` 内执行任何物理积分运算。
/// 【设计模式】：主隔离区观察者状态管理器（MainActor Observable Observatory ViewModel）。
/// 【设计原则】：遵循单一职责原则（SRP）与 Swift 6 严格并发隔离准则，所有求解器仅在初始化或用户显式调节控件时触发并缓存只读快照。
@MainActor
@Observable
public final class ObservatorySessionViewModel {
    // MARK: - Navigation & Global HUD

    /// 当前激活的天文台实验翼
    public var activeWing: ObservatoryWing = .horologyEscapement

    /// 最近一次状态操作确认条（纯英文）
    public var statusBannerMessage: String = "Observatory Ready · 22-Subsystem Metrology Online"

    // MARK: - Wing 1: Horology Escapement & COSC

    /// 当前选中的 24 历史擒纵条目索引
    public var selectedEscapementIndex: Int = 0
    /// 宝玑—Phillips 终端曲线合规度（0..1）
    public var phillipsCompliance: Double = 0.94
    /// 擒纵升角（度，28..64）
    public var liftAngleDeg: Double = 52.0
    /// 单次冲量能量（微焦耳，0.8..8.0）
    public var impulseMicroJoules: Double = 3.2
    /// 摆轮瞬时偏转角（度，-300..+300）
    public var balanceDeflectionDeg: Double = 220.0
    /// 擒纵 RK4 极限环与 COSC 快照缓存
    public private(set) var escapementSnapshot: EscapementMetrologyAndSpiralSnapshot
    /// 声学走时仪节拍误差与波形快照
    public private(set) var timegrapherDiagnostic: AcousticTimegrapherDiagnostic

    // MARK: - Wing 2: Astronomical Orrery & Lyapunov Chaos

    /// 目标齿轮传动比（如朔望月 29.530589 或黄金比 1.618034）
    public var targetGearRatio: Double = 29.530589
    /// 安提基特拉销槽偏心距参数（0.02..0.28）
    public var antikytheraEccentricity: Double = 0.115
    /// 双摆初始释放角（度，15..165）
    public var doublePendulumAngleDeg: Double = 118.0
    /// 傅科摆地理纬度（度，-90..+90）
    public var foucaultLatitudeDeg: Double = 48.8566
    /// 距 J2000.0 历元天数（用于太阳系星历仪推算）
    public var daysSinceJ2000: Double = 9843.0
    /// 齿轮综合与双摆混沌 C 桥接摘要缓存
    public private(set) var gearAndChaosSummary: PolyGearAndChaosSummaryC
    /// 太阳系七大天体开普勒星历状态数组
    public private(set) var solarSystemPlanets: [KeplerianPlanetEphemerisState]
    /// 当前选中的三问报时方案
    public var selectedRepeaterScheme: GrandeSonnerieChimeScheme = .westminsterFourGong
    /// 三问报时小时（1..12）与分钟（0..59）
    public var repeaterHour: Int = 10
    /// 三问报时分钟（0..59）
    public var repeaterMinute: Int = 47
    /// 编译后的三问报时敲击时序计划
    public private(set) var repeaterPlan: MinuteRepeaterStrikePlan

    // MARK: - Wing 3: Continuum Luthiery, Metal GPU Field & Webster Bore

    /// 当前激活的 GPU 物理场着色器模式
    public var gpuFieldMode: ObservatoryGpuFieldMode = .chladniOrthotropicPlate
    /// 克拉尼板 X 阶次 m（1..7）
    public var chladniModeM: Double = 3.0
    /// 克拉尼板 Y 阶次 n（1..7）
    public var chladniModeN: Double = 2.0
    /// 音板正交各向异性模量比（0.5..3.2）
    public var plateAnisotropy: Double = 1.65
    /// 敲击探针归一化坐标（0.05..0.95）
    public var strikeProbePoint: CGPoint = CGPoint(x: 0.36, y: 0.42)
    /// 是否暂停 GPU 物理场演化
    public var isGpuFieldPaused: Bool = false
    /// 韦伯斯特号筒母线索引（0..5）
    public var websterBoreProfileIndex: Int = 2
    /// 是否为铜管向外推开型唇簧（false 则为单簧闭合型木管）
    public var isOutwardLipReed: Bool = true
    /// 口腔吹奏压力（Pa，300..9000）
    public var blowingPressurePa: Double = 2850.0
    /// 16 弦共鸣琴马柔性导纳（0.05..0.90）
    public var bridgeCompliance: Double = 0.42
    /// 西塔琴 Jawari 抛物线掠射曲率（0..1）
    public var jawariCurvature: Double = 0.58
    /// 12 阶非线性钹片几何耦合强度（0.2..2.2）
    public var cymbalNonlinearity: Double = 1.25
    /// 韦伯斯特号筒与 16 弦共鸣琴马联合快照缓存
    public private(set) var websterAndSympatheticSnapshot: WebsterAndSympatheticSnapshot
    /// 36 种琴木与青铜材料当前选中索引
    public var selectedMaterialIndex: Int = 0
    /// 马林巴 1:4:10 拱形切削优化蓝图缓存
    public private(set) var tonebarBlueprint: TonebarArchVoicingBlueprint

    // MARK: - Wing 4: Microtonal 56-Treatise & CPS Orbifold

    /// 当前选中的 56 部历史微音律论著索引
    public var selectedTreatiseIndex: Int = 0
    /// 当前论著循环音差与调性色彩审计报告
    public private(set) var treatiseCommaAudit: CircularCommaAuditReport
    /// Erv Wilson CPS 组合积阶次（2=Hexany, 3=Eikosany）
    public var cpsCombinationOrderK: Int = 2
    /// Wilson CPS 多胞体图缓存
    public private(set) var cpsPolytopeGraph: WilsonCpsPolytopeGraph
    /// Harry Partch 奇限调性菱形（7/9/11）
    public var partchOddLimit: Int = 11
    /// Partch 调性菱形快照缓存
    public private(set) var partchDiamond: PartchTonalityDiamond

    // MARK: - Wing 5: Ethnomusicology & Change-Ringing

    /// 当前选中的 28 条西非节奏时间线索引
    public var selectedAfricanTimelineIndex: Int = 0
    /// 当前节奏项链代数审计报告
    public private(set) var necklaceAudit: NecklaceAlgebraAuditReport
    /// 南印度塔拉家族选择
    public var selectedTalaFamily: KarnatakSuladiTalaFamily = .triputa
    /// 南印度 Jati 基数选择
    public var selectedTalaJati: KarnatakPanchaJatiRadix = .chatusra4
    /// 编译后的南印度塔拉单元
    public private(set) var compiledTalaCell: CompiledKarnatakTalaCell
    /// 丢番图 Tihai 终结句解集
    public private(set) var tihaiSolutions: [DiophantineTihaiSolution]
    /// 巴厘岛 Kotekan 交织原型
    public var selectedKotekanArchetype: BalineseKotekanArchetype = .chandetanSyncopated
    /// 编织后的 Kotekan 帧缓存
    public private(set) var kotekanFrame: WovenKotekanInterlockFrame
    /// 教堂编钟置换方法
    public var selectedBellMethod: CampanologyChangeMethod = .plainBob
    /// 编译后的编钟完整循环报告
    public private(set) var bellTouchReport: CampanologyPealTouchReport

    // MARK: - Wing 6: Spatial Psychoacoustics & Farina Studio

    /// 当前选中的 28 栋历史建筑声学空间索引
    public var selectedSpaceIndex: Int = 0
    /// 建筑空间 6 倍频程 RT60 与 Bonello 驻波计量报告
    public private(set) var roomMetrologyReport: ArchitecturalRoomMetrologyReport
    /// Zwicker 24-Bark 心理声学响度与 Terhardt 虚拟基音审计报告
    public private(set) var zwickerReport: ZwickerPsychoacousticAuditReport
    /// Farina 指数扫频解卷积与预脉冲谐波失真报告
    public private(set) var farinaReport: FarinaDeconvolvedImpulseReport
    /// Zwicker 测试基频（Hz，110..880）
    public var psychoacousticBaseHz: Double = 220.0
    /// Zwicker 测试泛音非谐度系数 B（0..0.004）
    public var psychoacousticInharmonicity: Double = 0.0006

    // MARK: - Wing 7: 176-Mechanism Expansion Vault & Genetic Morpher

    /// 扩展典藏卷别过滤器（nil 表示全部 8 卷 128 机芯）
    public var selectedExpansionVolume: StudioExpansionVolumeID? = nil
    /// 扩展典藏关键词搜索词
    public var expansionSearchQuery: String = ""
    /// Shepard 8 锚点二维测地线游标坐标（[-1, 1]^2）
    public var shepardCursorPoint: CGPoint = CGPoint(x: 0.15, y: -0.10)
    /// Shepard 8 锚点实时权重分布
    public private(set) var shepardAnchors: [ShepardMorphAnchorState]
    /// Shepard 融合生成的 24 项参数表
    public private(set) var shepardMorphedParameters: [PolyParameterAddress: Double]
    /// Catmull-Rom 4 关键帧自动化时间轴进度（0..1）
    public var splineProgressU: Double = 0.35
    /// Catmull-Rom 样条插值快照
    public private(set) var splineSnapshot: CatmullRomParameterSplineSnapshot
    /// 盲眼钟表匠遗传育种代数计数器
    public var evolutionGenerationIndex: Int = 1
    /// 遗传育种变异强度（0.05..0.55）
    public var evolutionMutationIntensity: Double = 0.22
    /// 当前子代机芯进化族群（6 个体）
    public private(set) var evolutionOffspring: [WatchmakerEvolutionOffspring]

    // MARK: - Wing 8: 64-Lab Masterclass Runner & 22-Probe Calibration Bench

    /// 当前选中的 64 节大师课索引（0..63）
    public var selectedMasterclassIndex: Int = 0
    /// 当前已标记完成的大师课 ID 集合
    public var completedMasterclassIDs: Set<String> = []
    /// 22 子系统全链路 Metrological 校准探针结果
    public private(set) var calibrationProbes: [AcousticBenchProbeResult]

    /// 构造科学天文台会话视图模型并完成八大实验翼的初始确定性求解
    public init() {
        let initialEsc = HorologyEscapementHairspringAndCoscEngine.all24Escapements[0]
        let escSnap = HorologyEscapementHairspringAndCoscEngine.evaluateMetrologyAndHairspring(
            entry: initialEsc,
            overridePhillipsCompliance: 0.94,
            overrideLiftAngleDeg: 52.0,
            overrideImpulseMicroJoules: 3.2,
            instantaneousBalanceDeflectionDeg: 220.0
        )
        self.escapementSnapshot = escSnap
        self.timegrapherDiagnostic = HorologyEscapementHairspringAndCoscEngine.synthesizeAcousticTimegrapherTrace(
            entry: initialEsc,
            metrology: escSnap
        )

        var gearSummary = PolyGearAndChaosSummaryC()
        PolyEvaluateGearTrainAndChaosC(29.530589, 0.115, 118.0, 48.8566, &gearSummary)
        self.gearAndChaosSummary = gearSummary
        self.solarSystemPlanets = AstronomicalOrreryRepeaterAndCausticsEngine.evaluateSolarSystemOrrery(daysSinceJ2000: 9843.0)
        self.repeaterPlan = AstronomicalOrreryRepeaterAndCausticsEngine.compileMinuteRepeaterStrikePlan(
            hour0To23: 10,
            minute0To59: 47,
            scheme: .westminsterFourGong
        )

        self.websterAndSympatheticSnapshot = WebsterAndSympatheticSnapshot.evaluate(
            boreProfileIndex: 2,
            isOutwardLipReed: true,
            blowingPressurePa: 2850.0,
            bridgeCompliance: 0.42,
            jawariCurvature: 0.58,
            cymbalNonlinearity: 1.25
        )
        self.tonebarBlueprint = TonewoodMetallurgyAndArchVoicingAtlas.optimizeTonebarUndercutArch(
            fundamentalPitchHz: 261.6256,
            targetIsMarimba1410: true
        )

        let firstTreatise = BaroqueModernAndNonOctaveTreatises.all56Treatises[0]
        self.treatiseCommaAudit = BaroqueModernAndNonOctaveTreatises.auditCircularCommaAndKeyColors(for: firstTreatise)
        self.cpsPolytopeGraph = WilsonMosPolytopeAndFokkerSolver.buildCombinationProductSet(
            seedFactors: [1, 3, 5, 7],
            combinationOrderK: 2
        )
        self.partchDiamond = WilsonMosPolytopeAndFokkerSolver.buildPartchTonalityDiamond(oddLimit: 11)

        let firstTimeline = AfricanNecklaceAndEuclideanAlgebraEngine.all28Timelines[0]
        self.necklaceAudit = AfricanNecklaceAndEuclideanAlgebraEngine.auditRhythmNecklace(
            Self.stepMask(for: firstTimeline)
        )
        let talaCell = KarnatakTalaTihaiAndKonnakolEngine.compileTalaCell(
            family: .triputa,
            jati: .chatusra4,
            gati: .chatusra4
        )
        self.compiledTalaCell = talaCell
        self.tihaiSolutions = KarnatakTalaTihaiAndKonnakolEngine.solveDiophantineTihaiCadences(
            cycleMatras: talaCell.totalSubdivisionMatras
        )
        self.kotekanFrame = GamelanKotekanMbiraAndAksakEngine.weaveBalineseKotekan(
            archetype: .chandetanSyncopated,
            cantusScaleDegrees: [0, 2, 4, 3, 2, 1, 2, 0]
        )
        self.bellTouchReport = CampanologyChangeRingingAndAutomataEngine.compileChangeRingingCourse(
            method: .plainBob
        )

        let firstSpace = ArchitecturalSpacesHelmholtzAndFdnAtlas.all28Spaces[0]
        self.roomMetrologyReport = ArchitecturalSpacesHelmholtzAndFdnAtlas.analyzeRoomMetrology(space: firstSpace)
        self.zwickerReport = Self.buildZwickerReport(baseHz: 220.0, inharmonicityB: 0.0006)
        self.farinaReport = Self.buildDefaultFarinaReport()

        let anchorSlice = Array(StudioExpansionArchiveEngine.unified176Presets.prefix(8))
        let morphResult = StudioExpansionArchiveEngine.evaluateShepardEightAnchorMorph(
            anchorPresets: anchorSlice,
            cursorPoint: CGPoint(x: 0.15, y: -0.10)
        )
        self.shepardAnchors = morphResult.anchors
        self.shepardMorphedParameters = morphResult.morphedParameters

        let keyframeSlice = Array(StudioExpansionArchiveEngine.unified176Presets.prefix(4))
        self.splineSnapshot = StudioExpansionArchiveEngine.evaluateFourKeyframeSpline(
            keyframes: keyframeSlice,
            timelineProgress: 0.35
        )
        let pA = StudioExpansionArchiveEngine.unified176Presets[0]
        let pB = StudioExpansionArchiveEngine.unified176Presets[min(12, StudioExpansionArchiveEngine.unified176Presets.count - 1)]
        self.evolutionOffspring = StudioExpansionArchiveEngine.breedWatchmakerGeneration(
            parentA: pA,
            parentB: pB,
            baseSeed: 0x504F_4C59_0000_0001,
            mutationIntensity: 0.22,
            offspringCount: 6
        )

        self.calibrationProbes = MasterclassTreatiseLabRegistry.runFull22SubsystemCalibrationSuite()
    }

    // MARK: - Derived Configurations & Filtered Views

    /// 供 `MetalObservatoryShaderHostView` 直接消费的不可变 GPU 物理场配置
    public var currentGpuFieldConfiguration: ObservatoryGpuFieldConfiguration {
        let pParams: SIMD4<Float>
        switch gpuFieldMode {
        case .chladniOrthotropicPlate:
            pParams = SIMD4<Float>(Float(chladniModeM), Float(chladniModeN), Float(plateAnisotropy), 0.78)
        case .kirchhoffDispersiveWavefield:
            pParams = SIMD4<Float>(Float(chladniModeM), Float(chladniModeN), Float(plateAnisotropy), 0.65)
        case .phillipsHairspringStrain:
            pParams = SIMD4<Float>(11.0, Float(phillipsCompliance), Float(abs(balanceDeflectionDeg) / 260.0), 0.85)
        case .keplerianEpicycleRose:
            pParams = SIMD4<Float>(8.0, 13.0, Float(min(0.60, max(0.24, antikytheraEccentricity * 3.4))), 0.90)
        case .ambisonicSphericalLobes:
            pParams = SIMD4<Float>(Float(strikeProbePoint.x * 6.283185), 0.85, 0.72, 1.0)
        }
        return ObservatoryGpuFieldConfiguration(
            mode: gpuFieldMode,
            primaryParams: pParams,
            secondaryParams: SIMD4<Float>(
                Float(strikeProbePoint.x),
                Float(strikeProbePoint.y),
                Float(bridgeCompliance),
                Float(jawariCurvature)
            ),
            phosphorGlowWeight: 0.92,
            isPaused: isGpuFieldPaused
        )
    }

    /// 依据当前卷别与关键词过滤后的 128 扩展机芯列表
    public var filteredExpansionEntries: [StudioExpansionMechanismEntry] {
        StudioExpansionArchiveEngine.searchExpansionEntries(
            volumeFilter: selectedExpansionVolume,
            searchQuery: expansionSearchQuery
        )
    }

    /// 22 项 Metrological 校准探针当前通过计数
    public var passedCalibrationCount: Int {
        calibrationProbes.filter(\.passesTolerance).count
    }

    // MARK: - Explicit Solver Recalculation Actions

    /// 重新求解第 1 翼擒纵极限环、宝玑游丝螺旋与声学走时仪波形
    public func recomputeEscapementLab() {
        let all = HorologyEscapementHairspringAndCoscEngine.all24Escapements
        let safeIdx = min(max(selectedEscapementIndex, 0), max(0, all.count - 1))
        let entry = all[safeIdx]
        let snap = HorologyEscapementHairspringAndCoscEngine.evaluateMetrologyAndHairspring(
            entry: entry,
            overridePhillipsCompliance: phillipsCompliance,
            overrideLiftAngleDeg: liftAngleDeg,
            overrideImpulseMicroJoules: impulseMicroJoules,
            instantaneousBalanceDeflectionDeg: balanceDeflectionDeg
        )
        escapementSnapshot = snap
        timegrapherDiagnostic = HorologyEscapementHairspringAndCoscEngine.synthesizeAcousticTimegrapherTrace(
            entry: entry,
            metrology: snap
        )
        statusBannerMessage = "Escapement Solved · Rate \(String(format: "%+.2f", snap.combinedDailyRateSecPerDay)) s/d"
    }

    /// 重新求解第 2 翼 Stern-Brocot 复合齿轮、安提基特拉变速曲线、双摆混沌李雅普诺夫指数与星历仪
    public func recomputeAstronomyAndChaosLab() {
        var summary = PolyGearAndChaosSummaryC()
        PolyEvaluateGearTrainAndChaosC(
            targetGearRatio,
            antikytheraEccentricity,
            doublePendulumAngleDeg,
            foucaultLatitudeDeg,
            &summary
        )
        gearAndChaosSummary = summary
        solarSystemPlanets = AstronomicalOrreryRepeaterAndCausticsEngine.evaluateSolarSystemOrrery(
            daysSinceJ2000: daysSinceJ2000
        )
        repeaterPlan = AstronomicalOrreryRepeaterAndCausticsEngine.compileMinuteRepeaterStrikePlan(
            hour0To23: min(max(repeaterHour, 0), 23),
            minute0To59: min(max(repeaterMinute, 0), 59),
            scheme: selectedRepeaterScheme
        )
        statusBannerMessage = "Orrery & Chaos Updated · Err \(String(format: "%.2f", summary.relativeErrorPpm)) ppm"
    }

    /// 重新求解第 3 翼韦伯斯特号筒 24 段声阻抗、唇簧激波、16 弦共鸣琴马与马林巴拱形切削蓝图
    public func recomputeContinuumLuthieryLab() {
        websterAndSympatheticSnapshot = WebsterAndSympatheticSnapshot.evaluate(
            boreProfileIndex: UInt8(min(max(websterBoreProfileIndex, 0), 5)),
            isOutwardLipReed: isOutwardLipReed,
            blowingPressurePa: blowingPressurePa,
            bridgeCompliance: bridgeCompliance,
            jawariCurvature: jawariCurvature,
            cymbalNonlinearity: cymbalNonlinearity
        )
        tonebarBlueprint = TonewoodMetallurgyAndArchVoicingAtlas.optimizeTonebarUndercutArch(
            fundamentalPitchHz: 261.6256,
            targetIsMarimba1410: true
        )
        statusBannerMessage = "Luthiery Solved · Benade Cutoff \(String(format: "%.0f", websterAndSympatheticSnapshot.benadeBellCutoffHz)) Hz"
    }

    /// 重新求解第 4 翼 56 部历史微音律循环音差、Wilson CPS 多胞体与 Partch 调性菱形
    public func recomputeMicrotonalLab() {
        let allT = BaroqueModernAndNonOctaveTreatises.all56Treatises
        let entry = allT[min(max(selectedTreatiseIndex, 0), max(0, allT.count - 1))]
        treatiseCommaAudit = BaroqueModernAndNonOctaveTreatises.auditCircularCommaAndKeyColors(for: entry)
        let seeds = cpsCombinationOrderK == 3 ? [1, 3, 5, 7, 9, 11] : [1, 3, 5, 7]
        cpsPolytopeGraph = WilsonMosPolytopeAndFokkerSolver.buildCombinationProductSet(
            seedFactors: seeds,
            combinationOrderK: cpsCombinationOrderK
        )
        partchDiamond = WilsonMosPolytopeAndFokkerSolver.buildPartchTonalityDiamond(
            oddLimit: partchOddLimit
        )
        statusBannerMessage = "Microtonal Audited · \(entry.englishTitle)"
    }

    /// 重新求解第 5 翼西非节奏项链、南印度塔拉与 Tihai、巴厘岛 Kotekan 及教堂编钟循环
    public func recomputeEthnomusicologyLab() {
        let timelines = AfricanNecklaceAndEuclideanAlgebraEngine.all28Timelines
        let entry = timelines[min(max(selectedAfricanTimelineIndex, 0), max(0, timelines.count - 1))]
        necklaceAudit = AfricanNecklaceAndEuclideanAlgebraEngine.auditRhythmNecklace(Self.stepMask(for: entry))

        let cell = KarnatakTalaTihaiAndKonnakolEngine.compileTalaCell(
            family: selectedTalaFamily,
            jati: selectedTalaJati,
            gati: .chatusra4
        )
        compiledTalaCell = cell
        tihaiSolutions = KarnatakTalaTihaiAndKonnakolEngine.solveDiophantineTihaiCadences(
            cycleMatras: cell.totalSubdivisionMatras
        )
        kotekanFrame = GamelanKotekanMbiraAndAksakEngine.weaveBalineseKotekan(
            archetype: selectedKotekanArchetype,
            cantusScaleDegrees: [0, 2, 4, 3, 2, 1, 2, 0]
        )
        bellTouchReport = CampanologyChangeRingingAndAutomataEngine.compileChangeRingingCourse(
            method: selectedBellMethod
        )
        statusBannerMessage = "World Rhythm & Bells Compiled · \(bellTouchReport.generatedRows.count) Rows"
    }

    /// 重新求解第 6 翼建筑空间 6 倍频程 RT60、Zwicker 24-Bark 响度与 Farina 扫频解卷积
    public func recomputeSpatialPsychoacousticsLab() {
        let spaces = ArchitecturalSpacesHelmholtzAndFdnAtlas.all28Spaces
        let space = spaces[min(max(selectedSpaceIndex, 0), max(0, spaces.count - 1))]
        roomMetrologyReport = ArchitecturalSpacesHelmholtzAndFdnAtlas.analyzeRoomMetrology(space: space)
        zwickerReport = Self.buildZwickerReport(
            baseHz: psychoacousticBaseHz,
            inharmonicityB: psychoacousticInharmonicity
        )
        farinaReport = Self.buildDefaultFarinaReport()
        statusBannerMessage = "Acoustics Solved · \(space.spaceTitle)"
    }

    /// 更新第 7 翼 Shepard 8 锚点二维变形游标与 Catmull-Rom 样条进度
    public func recomputeMorphAndSpline() {
        let anchorSlice = Array(StudioExpansionArchiveEngine.unified176Presets.prefix(8))
        let morph = StudioExpansionArchiveEngine.evaluateShepardEightAnchorMorph(
            anchorPresets: anchorSlice,
            cursorPoint: shepardCursorPoint
        )
        shepardAnchors = morph.anchors
        shepardMorphedParameters = morph.morphedParameters

        let keyframeSlice = Array(StudioExpansionArchiveEngine.unified176Presets.prefix(4))
        splineSnapshot = StudioExpansionArchiveEngine.evaluateFourKeyframeSpline(
            keyframes: keyframeSlice,
            timelineProgress: splineProgressU
        )
    }

    /// 触发第 7 翼盲眼钟表匠遗传育种推进至下一代族群
    public func breedNextWatchmakerGeneration() {
        evolutionGenerationIndex += 1
        let pool = StudioExpansionArchiveEngine.unified176Presets
        let idxA = (evolutionGenerationIndex * 7) % max(1, pool.count)
        let idxB = (evolutionGenerationIndex * 19 + 5) % max(1, pool.count)
        let seed = 0x504F_4C59_0000_0000 &+ UInt64(evolutionGenerationIndex &* 1_047_29)
        evolutionOffspring = StudioExpansionArchiveEngine.breedWatchmakerGeneration(
            parentA: pool[idxA],
            parentB: pool[idxB],
            baseSeed: seed,
            mutationIntensity: evolutionMutationIntensity,
            offspringCount: 6
        )
        statusBannerMessage = "Generation \(evolutionGenerationIndex) Bred · 6 Acoustic Offspring"
    }

    /// 切换第 8 翼指定大师课的完成状态
    public func toggleMasterclassCompletion(labID: String) {
        if completedMasterclassIDs.contains(labID) {
            completedMasterclassIDs.remove(labID)
        } else {
            completedMasterclassIDs.insert(labID)
        }
    }

    /// 重新运行第 8 翼 22 子系统全链路 Metrological 校准探针组
    public func rerun22SubsystemCalibrationBench() {
        calibrationProbes = MasterclassTreatiseLabRegistry.runFull22SubsystemCalibrationSuite()
        statusBannerMessage = "Bench Verified · \(passedCalibrationCount)/\(calibrationProbes.count) Probes PASS"
    }

    // MARK: - Private Deterministic Builders

    private static func buildZwickerReport(
        baseHz: Double,
        inharmonicityB: Double
    ) -> ZwickerPsychoacousticAuditReport {
        var partials: [PsychoacousticPartialComponent] = []
        partials.reserveCapacity(12)
        for n in 1...12 {
            let nf = Double(n)
            let stretchedHz = baseHz * nf * Foundation.sqrt(1.0 + inharmonicityB * nf * nf)
            let levelDb = max(34.0, 78.0 - 11.5 * log2(nf))
            partials.append(
                PsychoacousticPartialComponent(
                    partialIndex: n,
                    frequencyHz: stretchedHz,
                    levelDbSpl: levelDb
                )
            )
        }
        return PsychoacousticZwickerAndPitchAuditor.auditSpectrum(partials: partials)
    }

    private static func stepMask(for entry: CanonicalAfricanTimelineEntry) -> [Bool] {
        let n = max(1, entry.cyclePulseCount)
        var mask = [Bool](repeating: false, count: n)
        for pos in entry.onsetPositions where pos >= 0 && pos < n {
            mask[pos] = true
        }
        return mask
    }

    private static func buildDefaultFarinaReport() -> FarinaDeconvolvedImpulseReport {
        let config = FarinaSweepConfiguration(
            sampleRateHz: 24_000.0,
            startFrequencyHz: 45.0,
            stopFrequencyHz: 9_600.0,
            durationSeconds: 0.40,
            fadeWindowFraction: 0.04
        )
        let sweep = FarinaSweepDeconvolverAndOnsetAuditor.generateExponentialSweepAndInverseFilter(
            config: config
        )
        var nonlinearResponse = [Double](repeating: 0.0, count: sweep.excitationSweep.count)
        for i in 0..<sweep.excitationSweep.count {
            let x: Double = sweep.excitationSweep[i]
            let x2: Double = x * x
            let x3: Double = x2 * x
            nonlinearResponse[i] = 0.86 * x + 0.055 * x2 + 0.025 * x3
        }
        return FarinaSweepDeconvolverAndOnsetAuditor.deconvolveSweepResponse(
            recordedResponse: nonlinearResponse,
            matchedInverseFilter: sweep.matchedInverseFilter,
            config: config
        )
    }
}
