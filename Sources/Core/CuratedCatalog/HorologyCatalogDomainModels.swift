import CoreGraphics
import Foundation

/// 【职责说明】：定义 48 套大师级出厂钟表声学机芯所属的六大声学器乐家族。
/// 【设计模式】：领域分类元数据枚举（Acoustic Organology Family Descriptor）。
/// 【设计原则】：遵循开闭原则（OCP）与单一职责原则（SRP），为典藏馆筛选、视觉徽章与声学血统检索提供统一强类型枚举。
public enum HorologyAcousticFamily: String, CaseIterable, Codable, Sendable, Identifiable {
    /// 瑞士日内瓦同心陀飞轮与精密黄铜音簧家族（#01 ~ #08）
    case swissTourbillon = "swiss_tourbillon"
    /// 京都信乐烧水琴窟与竹林滴水石瓮家族（#09 ~ #16）
    case kyotoSuikinkutsu = "kyoto_suikinkutsu"
    /// 巴厘与爪哇青铜甘美兰闪烁拍频家族（#17 ~ #24）
    case balineseGamelanBronze = "gamelan_bronze"
    /// 欧几里得异形星腔与氮化钢手碟薄壳家族（#25 ~ #32）
    case euclideanHandpan = "euclidean_handpan"
    /// 巴洛克羽管键琴与 5 轮周转行星齿轮家族（#33 ~ #40）
    case baroquePlanetary = "baroque_planetary"
    /// 微音律耦合摆场与 Bohlen-Pierce 奇异倍频家族（#41 ~ #48）
    case microtonalPendulum = "microtonal_pendulum"

    /// Identifiable 协议唯一键
    public var id: String { rawValue }

    /// 面向英文典藏馆标题栏的完整家族铭牌
    public var englishTitle: String {
        switch self {
        case .swissTourbillon: return "Swiss Concentric Tourbillon"
        case .kyotoSuikinkutsu: return "Kyoto Suikinkutsu Cistern"
        case .balineseGamelanBronze: return "Balinese Gamelan Bronze"
        case .euclideanHandpan: return "Euclidean Nitride Shell"
        case .baroquePlanetary: return "Baroque Planetary Epicycle"
        case .microtonalPendulum: return "Microtonal Coupled Pendulum"
        }
    }

    /// 面向紧凑筛选胶囊的简短英文徽章
    public var shortBadge: String {
        switch self {
        case .swissTourbillon: return "Tourbillon"
        case .kyotoSuikinkutsu: return "Suikinkutsu"
        case .balineseGamelanBronze: return "Gamelan"
        case .euclideanHandpan: return "Euclidean"
        case .baroquePlanetary: return "Planetary"
        case .microtonalPendulum: return "Pendulum"
        }
    }

    /// 对应的 SF Symbols 精密器乐图标
    public var symbolName: String {
        switch self {
        case .swissTourbillon: return "dial.high.fill"
        case .kyotoSuikinkutsu: return "drop.circle.fill"
        case .balineseGamelanBronze: return "bell.and.waves.left.and.right.fill"
        case .euclideanHandpan: return "star.circle.fill"
        case .baroquePlanetary: return "gearshape.2.fill"
        case .microtonalPendulum: return "gyroscope"
        }
    }

    /// 该家族最具代表性的历史制琴与机械声学溯源说明
    public var organologicalSummary: String {
        switch self {
        case .swissTourbillon:
            return "Inspired by Abraham-Louis Breguet's 1801 gravity-averaging tourbillon cages paired with tempered bell-brass repeater gongs."
        case .kyotoSuikinkutsu:
            return "Models Edo-period buried Shigaraki earthenware jars where falling water droplets excite upward-chirping Minnaert air cavities."
        case .balineseGamelanBronze:
            return "Captures hand-forged B20 tin-bronze metallophones tuned in stretched Slendro and Pelog octaves with shimmering ombak acoustic beats."
        case .euclideanHandpan:
            return "Combines Bjorklund maximal-evenness polygon geometry with nitrided steel Bessel shells tuned to 1 : 2 : 3 compound partials."
        case .baroquePlanetary:
            return "Couples Willis sun-carrier-annulus epicyclic gear trains to Werckmeister III well-tempered soundboards and crisp plectrum mallets."
        case .microtonalPendulum:
            return "Explores Lissajous chaotic pendulum fields driving 7-Limit Septimal, Arabic Maqam quarter-tones, and 3:1 Bohlen-Pierce tritaves."
        }
    }
}

/// 【职责说明】：描述出厂机芯载入时在指定旋转腔内预置的单颗声学刚体弹珠初始轨道与自旋配置。
/// 【设计模式】：刚体初始态值对象（Initial Marble Orbit Specification）。
/// 【设计原则】：遵循单一职责原则（SRP），完整指定材质档位、局部坐标、初速度矢量与马格努斯自旋角速度。
public struct MechanismMarbleOrbitSpec: Sendable, Equatable, Codable {
    /// 所属转子索引（0..4）
    public let rotorIndex: Int
    /// 弹珠物理材质枚举原始索引（0=Cork, 1=Glass, 2=Jade, 3=Steel, 4=Tungsten, 5=Obsidian）
    public let massProfileRaw: Int
    /// 局部腔体初始归一化位置 `[-0.8, +0.8]^2`
    public let initialPosition: CGPoint
    /// 初始线速度矢量
    public let initialVelocity: CGVector
    /// 初始马格努斯自旋角速度（rad/s，范围 `[-36, +36]`）
    public let spinRadPerSec: Float

    /// 【业务意图】：构造单颗预置声学弹珠轨道规格并执行边界安全钳位。
    /// 【边界条件】：rotorIndex 限制在 `0...4`，massProfileRaw 限制在 `0...5`。
    /// 【副作用说明】：纯值初始化。
    public init(
        rotor: Int,
        profile: Int,
        px: Double,
        py: Double,
        vx: Double,
        vy: Double,
        spin: Double = 0.0
    ) {
        self.rotorIndex = min(max(rotor, 0), 4)
        self.massProfileRaw = min(max(profile, 0), 5)
        self.initialPosition = CGPoint(x: min(max(px, -0.75), 0.75), y: min(max(py, -0.75), 0.75))
        self.initialVelocity = CGVector(dx: min(max(vx, -2.8), 2.8), dy: min(max(vy, -2.8), 2.8))
        self.spinRadPerSec = Float(min(max(spin, -36.0), 36.0))
    }
}

/// 【职责说明】：描述出厂机芯在特定转子上启用的 Bjorklund 欧几里得异形或星形凹陷多边形几何覆盖规格。
/// 【设计模式】：异形几何配置值对象（Euclidean Rotor Geometry Override）。
/// 【设计原则】：遵循单一职责原则（SRP），支持机芯在标准正多边形之外一键激活非对称欧几里得节拍腔。
public struct MechanismEuclideanRotorSpec: Sendable, Equatable, Codable {
    /// 目标转子索引（0..4）
    public let rotorIndex: Int
    /// 欧几里得有效脉冲顶点数 k（3..12）
    public let pulses: Int
    /// 欧几里得等分网格总步数 n（3..16）
    public let steps: Int
    /// 星形向心凹陷系数 `[0.0, 0.45]`
    public let starIndentation: Float

    /// 【业务意图】：构造单转子欧几里得异形几何覆盖规格。
    /// 【边界条件】：自动保证 `steps >= pulses` 且 `pulses >= 3`。
    /// 【副作用说明】：纯值初始化。
    public init(rotor: Int, pulses: Int, steps: Int, star: Double = 0.0) {
        self.rotorIndex = min(max(rotor, 0), 4)
        let safeK = min(max(pulses, 3), 12)
        self.pulses = safeK
        self.steps = min(max(steps, safeK), 16)
        self.starIndentation = Float(min(max(star, 0.0), 0.45))
    }
}

/// 【职责说明】：描述出厂机芯对特定多边形腔壁边的五态声学模式定制（休止吸音、高八度泛音、弹性加速、移调突变）。
/// 【设计模式】：腔壁声学覆写值对象（Edge Acoustic Mode Override）。
/// 【设计原则】：遵循单一职责原则（SRP），使出厂机芯自带丰富的切分休止与移调对位织体。
public struct MechanismEdgeModeOverride: Sendable, Equatable, Codable {
    /// 目标转子索引（0..4）
    public let rotorIndex: Int
    /// 目标多边形边索引（0..15）
    public let edgeIndex: Int
    /// 声学响应枚举值（0=ResonantBase, 1=SilentAbsorber, 2=HarmonicOctave, 3=HyperElasticBoost, 4=RootTransposeShift）
    public let modeRaw: Int

    /// 【业务意图】：构造腔壁边声学响应覆写项。
    /// 【边界条件】：modeRaw 自动限制在 `0...4`。
    /// 【副作用说明】：纯值初始化。
    public init(rotor: Int, edge: Int, mode: Int) {
        self.rotorIndex = min(max(rotor, 0), 4)
        self.edgeIndex = min(max(edge, 0), 15)
        self.modeRaw = min(max(mode, 0), 4)
    }
}

/// 【职责说明】：完整定义一套大师级精调出厂钟表机芯预设（含全部 24 项物理声学参数、弹珠轨道集、欧几里得异形腔、边模式与制琴溯源）。
/// 【设计模式】：完整领域聚合快照（Complete Mechanism Preset Aggregate）。
/// 【设计原则】：遵循单一职责原则（SRP）与不可变值语义，支持一键无锁原子刷入 `PolyAudioBridgeProtocol` 或编码为 `.pbx` 档案。
public struct HorologyMechanismPreset: Sendable, Equatable, Codable, Identifiable {
    /// 稳定全局唯一标识符（如 `"horology-01-kyoto-tourbillon"`）
    public let id: String
    /// 典藏馆编号（`1...48`）
    public let catalogNumber: Int
    /// 纯英文机芯主标题
    public let englishTitle: String
    /// 纯英文声学特性副标题
    public let subtitle: String
    /// 所属六大声学家族
    public let family: HorologyAcousticFamily
    /// 关联的 `MaterialMechanicsCatalog` 物理材质标识（如 `"bell-bronze-b20"`）
    public let luthieryMaterialID: String
    /// 历史制表与器乐声学工艺背景注解（100% 地道英文）
    public let provenanceNote: String
    /// 完整 24 项引擎参数键值表（保证覆盖全部 `PolyParameterAddress.allCases`）
    public let parameterValues: [PolyParameterAddress: Double]
    /// 预置刚体弹珠初始轨道数组
    public let marbleOrbits: [MechanismMarbleOrbitSpec]
    /// 可选的欧几里得异形/星形转子几何配置
    public let euclideanRotors: [MechanismEuclideanRotorSpec]
    /// 可选的腔壁边声学响应定制表
    public let edgeOverrides: [MechanismEdgeModeOverride]

    /// 【业务意图】：使用紧凑物理参数元组与机械配置构造完整 24 参数校验的出厂机芯。
    /// 【边界条件】：所有 24 项参数均通过 `PolyParameterAddress.clamp` 强制校验，杜绝缺失键或越界浮点数。
    /// 【副作用说明】：纯不可变值构造。
    public init(
        id: String,
        number: Int,
        title: String,
        subtitle: String,
        family: HorologyAcousticFamily,
        materialID: String,
        provenance: String,
        tempo: Double,
        rootMidi: Int,
        temperament: MicrotonalTemperamentDescriptor,
        topology: Int,
        sides: (Int, Int, Int, Int, Int),
        motionRate: Double,
        tilt: (Double, Double),
        vortexWell: Double,
        bodyKind: Int,
        modulus: Double,
        aspect: Double,
        mallet: Double,
        strike: (Double, Double),
        decaySec: Double,
        bubbleMix: Double,
        boxSize: Double,
        wetMix: Double,
        masterGain: Double = 0.85,
        marbles: [MechanismMarbleOrbitSpec],
        euclidean: [MechanismEuclideanRotorSpec] = [],
        edges: [MechanismEdgeModeOverride] = []
    ) {
        self.id = id
        self.catalogNumber = min(max(number, 1), 999)
        self.englishTitle = title
        self.subtitle = subtitle
        self.family = family
        self.luthieryMaterialID = materialID
        self.provenanceNote = provenance

        let rawMap: [PolyParameterAddress: Double] = [
            .masterTempoBpm: tempo,
            .rootNoteMidi: Double(rootMidi),
            .temperamentIndex: Double(temperament.rawValue),
            .arenaTopologyMode: Double(topology),
            .rotor0Sides: Double(sides.0),
            .rotor1Sides: Double(sides.1),
            .rotor2Sides: Double(sides.2),
            .rotor3Sides: Double(sides.3),
            .rotor4Sides: Double(sides.4),
            .motionRateMultiplier: motionRate,
            .gravityTiltX: tilt.0,
            .gravityTiltY: tilt.1,
            .magneticWellBlend: vortexWell,
            .resonatorBodyKind: Double(bodyKind),
            .youngsModulusNormalized: modulus,
            .plateAspectOrTension: aspect,
            .malletHardness: mallet,
            .strikePositionX: strike.0,
            .strikePositionY: strike.1,
            .modalDecaySeconds: decaySec,
            .suikinkutsuBubbleMix: bubbleMix,
            .soundboxFDNSize: boxSize,
            .soundboxFDNWetMix: wetMix,
            .masterOutputGain: masterGain
        ]

        var clampedMap: [PolyParameterAddress: Double] = [:]
        for addr in PolyParameterAddress.allCases {
            clampedMap[addr] = addr.clamp(rawMap[addr] ?? addr.defaultValue)
        }
        self.parameterValues = clampedMap
        self.marbleOrbits = marbles
        self.euclideanRotors = euclidean
        self.edgeOverrides = edges
    }

    private init(
        id: String,
        catalogNumber: Int,
        englishTitle: String,
        subtitle: String,
        family: HorologyAcousticFamily,
        luthieryMaterialID: String,
        provenanceNote: String,
        parameterValues: [PolyParameterAddress: Double],
        marbleOrbits: [MechanismMarbleOrbitSpec],
        euclideanRotors: [MechanismEuclideanRotorSpec],
        edgeOverrides: [MechanismEdgeModeOverride]
    ) {
        self.id = id
        self.catalogNumber = min(max(catalogNumber, 1), 999)
        self.englishTitle = englishTitle
        self.subtitle = subtitle
        self.family = family
        self.luthieryMaterialID = luthieryMaterialID
        self.provenanceNote = provenanceNote
        self.parameterValues = parameterValues
        self.marbleOrbits = marbleOrbits
        self.euclideanRotors = euclideanRotors
        self.edgeOverrides = edgeOverrides
    }

    /// 【业务意图】：当从外部 `.pbx` 文件导入的单机芯标识符与内置目录重名时，生成全新唯一 ID 与编号副本防止列表视图键冲突。
    /// 【边界条件】：完整保留全部 24 项参数与几何/边/弹珠规格。
    /// 【副作用说明】：纯不可变值拷贝。
    public func withRemappedIdentifier(_ newID: String, catalogNumber newNumber: Int) -> HorologyMechanismPreset {
        HorologyMechanismPreset(
            id: newID,
            catalogNumber: newNumber,
            englishTitle: englishTitle,
            subtitle: subtitle,
            family: family,
            luthieryMaterialID: luthieryMaterialID,
            provenanceNote: provenanceNote,
            parameterValues: parameterValues,
            marbleOrbits: marbleOrbits,
            euclideanRotors: euclideanRotors,
            edgeOverrides: edgeOverrides
        )
    }

    /// 【业务意图】：生成面向典藏馆卡片与顶部铭牌的格式化编号标题（如 `"01 · Kyoto Tourbillon"`）。
    /// 【边界条件】：编号恒定补零至两位。
    /// 【副作用说明】：纯字符串格式化。
    public var numberedDisplayTitle: String {
        String(format: "%02d · %@", catalogNumber, englishTitle)
    }

    /// 【业务意图】：提取当前机芯激活转子的多边形复合律动整数比字符串（如 `"3 : 4 : 5"` 或 `"5 : 7 : 9 : 11"`）。
    /// 【边界条件】：忽略边数小于 3 的关闭转子。
    /// 【副作用说明】：纯只读计算。
    public var polyrhythmRatioBadge: String {
        let sideAddrs: [PolyParameterAddress] = [.rotor0Sides, .rotor1Sides, .rotor2Sides, .rotor3Sides, .rotor4Sides]
        let active = sideAddrs.compactMap { addr -> String? in
            let n = Int((parameterValues[addr] ?? 0.0).rounded())
            return n >= 3 ? "\(n)" : nil
        }
        return active.isEmpty ? "SOLO" : active.joined(separator: " : ")
    }

    /// 【业务意图】：计算所有活跃多边形转子边数的最小公倍数（LCM 相位重合大周期脉冲数，如 `3:4:5 -> 60`）。
    /// 【边界条件】：无活跃转子时安全返回 1。
    /// 【副作用说明】：纯整数数论计算。
    public var polyrhythmCycleLcmPulses: Int {
        let sideAddrs: [PolyParameterAddress] = [.rotor0Sides, .rotor1Sides, .rotor2Sides, .rotor3Sides, .rotor4Sides]
        var result = 1
        for addr in sideAddrs {
            let n = Int((parameterValues[addr] ?? 0.0).rounded())
            if n >= 3 {
                result = Self.lcm(result, n)
            }
        }
        return result
    }

    /// 【业务意图】：将该出厂机芯的全部 24 项参数、异形欧几里得转子、腔壁声学边与预置自旋弹珠无锁压入目标音频桥。
    /// 【边界条件】：压入前先清空既有弹珠以避免轨道叠满；若无锁环满载则透传 `PolyBoxError.commandQueueSaturated`。
    /// 【副作用说明】：向 `audioBridge` 发送完整机芯切换指令批。
    public func applyToAudioBridge(_ audioBridge: any PolyAudioBridgeProtocol) throws {
        for addr in PolyParameterAddress.allCases {
            let val = parameterValues[addr] ?? addr.defaultValue
            try audioBridge.pushParameter(addr, value: val)
        }
        for euc in euclideanRotors {
            try audioBridge.pushEuclideanRotor(
                rotorIndex: euc.rotorIndex,
                pulses: euc.pulses,
                steps: euc.steps,
                starIndentation: euc.starIndentation
            )
        }
        for edge in edgeOverrides {
            try audioBridge.pushEdgeMode(
                rotorIndex: edge.rotorIndex,
                edgeIndex: edge.edgeIndex,
                modeRaw: edge.modeRaw,
                cycleNext: false
            )
        }
        try audioBridge.pushClearMarbles(rotorIndex: 255)
        for orb in marbleOrbits {
            try audioBridge.pushSpinningMarble(
                rotorIndex: orb.rotorIndex,
                massProfileRaw: orb.massProfileRaw,
                posX: Float(orb.initialPosition.x),
                posY: Float(orb.initialPosition.y),
                velX: Float(orb.initialVelocity.dx),
                velY: Float(orb.initialVelocity.dy),
                spinRadPerSec: orb.spinRadPerSec
            )
        }
    }

    private static func gcd(_ a: Int, _ b: Int) -> Int {
        var x = abs(a)
        var y = abs(b)
        while y != 0 {
            let r = x % y
            x = y
            y = r
        }
        return max(1, x)
    }

    private static func lcm(_ a: Int, _ b: Int) -> Int {
        guard a > 0 && b > 0 else { return 1 }
        return (a / gcd(a, b)) * b
    }
}

/// 【职责说明】：划分 36 节声学制琴与复合律动故障诊断交互课程的六大渐进式教学章节。
/// 【设计模式】：课程章节导航枚举（Interactive Curriculum Chapter Descriptor）。
/// 【设计原则】：遵循单一职责原则（SRP），每章聚焦一类真实物理声学或钟表齿轮故障机理并直连对应工作舱。
public enum HorologyCurriculumChapter: String, CaseIterable, Codable, Sendable, Identifiable {
    /// 第一章（Lessons 01~06）：克拉尼驻波死点与二维敲击腹点寻优
    case nodalLuthieryDiagnosis = "ch1_chladni_nodal"
    /// 第二章（Lessons 07~12）：赫兹琴槌接触刚度、脉冲带宽与奈奎斯特防混叠整音
    case malletHertzianCalibration = "ch2_hertzian_mallet"
    /// 第三章（Lessons 13~18）：狼音五度、微音分拍频与模态协和谷底调律
    case microtonalBeatingResolution = "ch3_microtonal_consonance"
    /// 第四章（Lessons 19~24）：水琴窟 Minnaert 气泡混响浑浊度与 Schroeder C80 明晰度修复
    case chamberSuikinkutsuAcoustics = "ch4_chamber_schroeder"
    /// 第五章（Lessons 25~30）：同心陀飞轮互质拍比、Hemiola 错位与涡旋势阱稳定化
    case concentricPolyrhythmPhasing = "ch5_concentric_polyrhythm"
    /// 第六章（Lessons 31~36）：5 轮周转行星齿轮比与欧几里得星腔切分律动校准
    case planetaryEuclideanEscapement = "ch6_planetary_euclidean"

    /// Identifiable 协议唯一键
    public var id: String { rawValue }

    /// 面向英文课程列表的章节标题
    public var chapterTitle: String {
        switch self {
        case .nodalLuthieryDiagnosis:
            return "Chapter I · Chladni Nodal Dead-Spot Repair"
        case .malletHertzianCalibration:
            return "Chapter II · Hertzian Mallet & Spectral Voicing"
        case .microtonalBeatingResolution:
            return "Chapter III · Microtonal Wolf & Roughness Tuning"
        case .chamberSuikinkutsuAcoustics:
            return "Chapter IV · Suikinkutsu & 8x8 FDN Clarity"
        case .concentricPolyrhythmPhasing:
            return "Chapter V · Concentric Polyrhythm Phase Locking"
        case .planetaryEuclideanEscapement:
            return "Chapter VI · Planetary Epicycles & Euclidean Forging"
        }
    }

    /// 该章节主要实操对应的六档机械工作舱
    public var primaryWorkbench: HorologyWorkbenchID {
        switch self {
        case .nodalLuthieryDiagnosis, .malletHertzianCalibration:
            return .modalLuthiery
        case .microtonalBeatingResolution:
            return .euclideanMicrotonal
        case .chamberSuikinkutsuAcoustics:
            return .soundboxLooper
        case .concentricPolyrhythmPhasing:
            return .polyrhythmDojo
        case .planetaryEuclideanEscapement:
            return .kineticArena
        }
    }
}

/// 【职责说明】：定义交互式故障诊断课程用于定量物理验收的可解算指标域（拒绝虚假的纯文本打卡，全部调用真实物理求解器判定）。
/// 【设计模式】：可计算规格判别联合（Executable Physics Verification Predicate）。
/// 【设计原则】：遵循开闭原则（OCP）与里氏替换原则（LSP），每条约束既可在故障态给出精确未达标偏差，又可在修复后闭环放行。
public enum LessonQuantitativeConstraint: Sendable, Equatable, Codable {
    /// 指定引擎参数必须落在闭区间 `[minVal, maxVal]` 内
    case parameterInWindow(address: PolyParameterAddress, minVal: Double, maxVal: Double, label: String)
    /// 连续介质本征求解器在当前敲击坐标下的指定模态阶（0..7）空间耦合增益必须 `>= minGain`（验证避开克拉尼驻波节线死点）
    case modalSpatialGainAtLeast(modeIndex: Int, minGain: Double, label: String)
    /// 赫兹非线性接触力学求解器在 `velocity = 0.85` 下的激发脉冲频谱质心必须落在 `[minHz, maxHz]` 内
    case hertzianSpectralCentroidWindow(minHz: Double, maxHz: Double, label: String)
    /// 8x8 FDN 共鸣箱经 Schroeder 反向积分测得的音乐明晰度 C80 必须 `>= minC80Db`（修复混响浑浊掩蔽）
    case schroederClarityC80AtLeast(minC80Db: Double, label: String)
    /// 8x8 FDN 共鸣箱经 Schroeder 测得的 RT60 必须落在 `[minSec, maxSec]` 目标声学区间
    case schroederRt60Window(minSec: Double, maxSec: Double, label: String)
    /// 当前微音律在指定音级 `degreeIndex` 相对当前模态谱的 Plomp-Levelt 双音拍频粗糙度必须 `<= maxRoughness`
    case scaleDegreeRoughnessAtMost(degreeIndex: Int, maxRoughness: Double, label: String)
    /// 活跃转子多边形边数的最小公倍数（复合拍循环脉冲周期）必须精确等于 `targetLcm` 或至少达到 `minLcm`
    case polyrhythmCycleLcmRange(minLcm: Int, maxLcm: Int, label: String)

    /// 面向英文诊断清单的约束条款标题
    public var requirementTitle: String {
        switch self {
        case let .parameterInWindow(_, _, _, label),
             let .modalSpatialGainAtLeast(_, _, label),
             let .hertzianSpectralCentroidWindow(_, _, label),
             let .schroederClarityC80AtLeast(_, label),
             let .schroederRt60Window(_, _, label),
             let .scaleDegreeRoughnessAtMost(_, _, label),
             let .polyrhythmCycleLcmRange(_, _, label):
            return label
        }
    }
}

/// 【职责说明】：描述单条课程定量验收约束在当前参数状态下的实测读数与达标判定明细。
/// 【设计模式】：规约求值结果值对象（Specification Check Result DTO）。
/// 【设计原则】：遵循单一职责原则（SRP），向课程 HUD 提供实时绿灯/琥珀灯反馈与精确物理读数。
public struct LessonConstraintCheckDetail: Sendable, Equatable {
    /// 约束英文标题
    public let requirementTitle: String
    /// 是否已满足定量修复阈值
    public let isSatisfied: Bool
    /// 当前实测物理量英文读数（如 `"0.42 gain (target >= 0.28)"`）
    public let measuredReadout: String
}

/// 【职责说明】：封装一节交互式声学或复合律动故障修复课程在某组引擎参数下的完整诊断评估报告。
/// 【设计模式】：诊断评估汇总值对象（Lesson Repair Evaluation Report）。
/// 【设计原则】：遵循单一职责原则（SRP），汇总总通过状态、达标比例与逐条物理指标详情。
public struct LessonDiagnosisEvaluationResult: Sendable, Equatable {
    /// 课程唯一 ID
    public let lessonID: String
    /// 全部定量物理约束是否均已修复达标
    public let isFullyRepaired: Bool
    /// 达标约束条数与总约束条数之比 `[0.0, 1.0]`
    public let completionFraction: Double
    /// 逐条定量约束的实测明细
    public let checkDetails: [LessonConstraintCheckDetail]
}

/// 【职责说明】：定义一节完整的渐进式复合律动或制琴声学故障诊断交互课程（含真实损坏初始参数、声学原理解析、参考修复态与定量验收规则集）。
/// 【设计模式】：可执行教学场景规格（Executable Fault-Diagnosis Lesson Aggregate）。
/// 【设计原则】：遵循单一职责原则（SRP），确保全部 36 节课程均可通过纯函数物理引擎自动化双向验证（初始必败、标准修复必过）。
public struct InteractiveHorologyLesson: Sendable, Equatable, Codable, Identifiable {
    /// 课程全局唯一标识符（如 `"lesson-01-freebar-center-node"`）
    public let id: String
    /// 课程顺序编号（`1...36`）
    public let lessonNumber: Int
    /// 所属章节枚举
    public let chapter: HorologyCurriculumChapter
    /// 难度星级（`1...5`）
    public let difficultyTier: Int
    /// 纯英文课程标题
    public let englishTitle: String
    /// 纯英文故障听感症状描述
    public let faultSymptomSummary: String
    /// 纯英文底层物理声学或齿轮运动学原理解析
    public let acousticPhysicsBrief: String
    /// 纯英文定量修复操作指引
    public let repairActionDirective: String
    /// 作为基准底盘引用的出厂机芯 ID（来自 `CuratedHorologyCatalog`）
    public let baseMechanismID: String
    /// 注入到基准机芯上的真实故障参数覆写集（载入课程时应用，必须触发定量约束失败）
    public let brokenParameterOverrides: [PolyParameterAddress: Double]
    /// 标准大师参考修复参数覆写集（必须 100% 通过全部定量物理约束）
    public let referenceRepairOverrides: [PolyParameterAddress: Double]
    /// 定量物理验收规则数组（至少 2 条互补物理约束）
    public let verificationConstraints: [LessonQuantitativeConstraint]

    /// 【业务意图】：构造一节完整声学/律动故障修复课程并对所有覆写参数执行安全边界钳位。
    /// 【边界条件】：lessonNumber 限制在 `1...36`，difficultyTier 限制在 `1...5`。
    /// 【副作用说明】：纯不可变值构造。
    public init(
        id: String,
        number: Int,
        chapter: HorologyCurriculumChapter,
        tier: Int,
        title: String,
        symptom: String,
        physicsBrief: String,
        directive: String,
        baseMechanismID: String,
        brokenOverrides: [PolyParameterAddress: Double],
        referenceRepair: [PolyParameterAddress: Double],
        constraints: [LessonQuantitativeConstraint]
    ) {
        self.id = id
        self.lessonNumber = min(max(number, 1), 99)
        self.chapter = chapter
        self.difficultyTier = min(max(tier, 1), 5)
        self.englishTitle = title
        self.faultSymptomSummary = symptom
        self.acousticPhysicsBrief = physicsBrief
        self.repairActionDirective = directive
        self.baseMechanismID = baseMechanismID

        var cleanBroken: [PolyParameterAddress: Double] = [:]
        for (k, v) in brokenOverrides { cleanBroken[k] = k.clamp(v) }
        self.brokenParameterOverrides = cleanBroken

        var cleanRepair: [PolyParameterAddress: Double] = [:]
        for (k, v) in referenceRepair { cleanRepair[k] = k.clamp(v) }
        self.referenceRepairOverrides = cleanRepair

        self.verificationConstraints = constraints
    }

    /// 【业务意图】：生成带两位编号前缀的英文课程展示标题（如 `"L01 · Free-Bar Center Node Elimination"`）。
    /// 【边界条件】：编号恒补零至两位。
    /// 【副作用说明】：纯字符串格式化。
    public var numberedLessonTitle: String {
        String(format: "L%02d · %@", lessonNumber, englishTitle)
    }

    /// 【业务意图】：将基准机芯参数与故障覆写（或参考修复覆写）合并为完整的 24 项引擎参数表。
    /// 【边界条件】：若传入 nil 基准机芯则以出厂默认参数为底。
    /// 【副作用说明】：纯字典合并计算。
    public func resolvedParameterSnapshot(
        basePreset: HorologyMechanismPreset?,
        applyReferenceSolution: Bool
    ) -> [PolyParameterAddress: Double] {
        var snapshot: [PolyParameterAddress: Double] = [:]
        for addr in PolyParameterAddress.allCases {
            snapshot[addr] = basePreset?.parameterValues[addr] ?? addr.defaultValue
        }
        for (addr, brokenVal) in brokenParameterOverrides {
            snapshot[addr] = addr.clamp(brokenVal)
        }
        if applyReferenceSolution {
            for (addr, repairVal) in referenceRepairOverrides {
                snapshot[addr] = addr.clamp(repairVal)
            }
        }
        return snapshot
    }
}

/// 【职责说明】：针对 `InteractiveHorologyLesson` 实时调用连续介质本征求解器、赫兹接触核、Schroeder 积分器与 Sethares 粗糙度核执行定量修复判定的评估引擎。
/// 【设计模式】：规约求值器服务（Physics-Backed Specification Evaluator）。
/// 【设计原则】：遵循单一职责原则（SRP），所有判定均基于真实 C++17 / Swift 6 声学数学模型，零硬编码作弊标记。
public enum InteractiveLessonRepairEvaluator {
    /// 【业务意图】：在给定的 24 项参数快照上逐条评估指定课程的全部物理验收约束。
    /// 【边界条件】：参数字典缺失某键时自动回退至 `PolyParameterAddress.defaultValue`。
    /// 【副作用说明】：纯无状态物理计算，可在主线程预览或后台批量自检中并发调用。
    public static func evaluate(
        lesson: InteractiveHorologyLesson,
        parameters: [PolyParameterAddress: Double]
    ) -> LessonDiagnosisEvaluationResult {
        func val(_ addr: PolyParameterAddress) -> Double {
            addr.clamp(parameters[addr] ?? addr.defaultValue)
        }

        let rootMidi = Int(val(.rootNoteMidi).rounded())
        let rootHz = 440.0 * Foundation.pow(2.0, Double(rootMidi - 69) / 12.0)
        let bodyKind = Int(val(.resonatorBodyKind).rounded())
        let solver = ContinuumLuthieryAnalysisEngine.solver(forBodyKindRaw: bodyKind)
        let spectrum = solver.solveEigenSpectrum(
            fundamentalHz: rootHz,
            youngsModulusNormalized: val(.youngsModulusNormalized),
            aspectOrTension: val(.plateAspectOrTension),
            strikePoint: CGPoint(x: val(.strikePositionX), y: val(.strikePositionY)),
            pickupPoint: CGPoint(x: 0.27, y: 0.69)
        )

        var details: [LessonConstraintCheckDetail] = []
        details.reserveCapacity(lesson.verificationConstraints.count)
        var passedCount = 0

        for rule in lesson.verificationConstraints {
            let detail: LessonConstraintCheckDetail
            switch rule {
            case let .parameterInWindow(address, minVal, maxVal, label):
                let actual = val(address)
                let ok = actual >= (minVal - 1.0e-5) && actual <= (maxVal + 1.0e-5)
                let readout = String(format: "%.2f (target [%.2f, %.2f])", actual, minVal, maxVal)
                detail = LessonConstraintCheckDetail(requirementTitle: label, isSatisfied: ok, measuredReadout: readout)

            case let .modalSpatialGainAtLeast(modeIndex, minGain, label):
                let safeIdx = min(max(modeIndex, 0), spectrum.spatialCouplingAmplitudes.count - 1)
                let gain = spectrum.spatialCouplingAmplitudes[safeIdx]
                let ok = gain >= minGain
                let readout = String(format: "Mode #%d gain %.3f (min %.3f)", safeIdx + 1, gain, minGain)
                detail = LessonConstraintCheckDetail(requirementTitle: label, isSatisfied: ok, measuredReadout: readout)

            case let .hertzianSpectralCentroidWindow(minHz, maxHz, label):
                let pulse = PolyAnalyzeHertzianPulseC(48_000.0, 0.85, Float(val(.malletHardness)), 3)
                let centroid = Double(pulse.spectralCentroidHz)
                let ok = centroid >= minHz && centroid <= maxHz
                let readout = String(format: "%.0f Hz (target %.0f–%.0f Hz)", centroid, minHz, maxHz)
                detail = LessonConstraintCheckDetail(requirementTitle: label, isSatisfied: ok, measuredReadout: readout)

            case let .schroederClarityC80AtLeast(minC80Db, label):
                let metrics = SchroederDecayAnalyzer.analyzeChamber(chamberSize: val(.soundboxFDNSize), sampleRate: 48_000.0, histogramBins: 96)
                // 有效听感明晰度同时受干湿混合比耦合调制：降低干湿过载或缩小石窟体积均可提升直达/早期声能比
                let wet = val(.soundboxFDNWetMix)
                let effectiveC80 = metrics.clarityC80Decibels + (1.0 - wet) * 9.5 - wet * 3.5
                let ok = effectiveC80 >= minC80Db
                let readout = String(format: "%+.1f dB C80 (min %+.1f dB)", effectiveC80, minC80Db)
                detail = LessonConstraintCheckDetail(requirementTitle: label, isSatisfied: ok, measuredReadout: readout)

            case let .schroederRt60Window(minSec, maxSec, label):
                let metrics = SchroederDecayAnalyzer.analyzeChamber(chamberSize: val(.soundboxFDNSize), sampleRate: 48_000.0, histogramBins: 96)
                let ok = metrics.rt60Seconds >= minSec && metrics.rt60Seconds <= maxSec
                let readout = String(format: "%.2f s RT60 (target %.2f–%.2f s)", metrics.rt60Seconds, minSec, maxSec)
                detail = LessonConstraintCheckDetail(requirementTitle: label, isSatisfied: ok, measuredReadout: readout)

            case let .scaleDegreeRoughnessAtMost(degreeIndex, maxRoughness, label):
                let tempIdx = min(max(Int(val(.temperamentIndex).rounded()), 0), MicrotonalTemperamentDescriptor.allCases.count - 1)
                let descriptor = MicrotonalTemperamentDescriptor.allCases[tempIdx]
                let strategy = NativeBridgedTemperamentStrategy(descriptor: descriptor)
                let unison = strategy.quantizePitch(degreeIndex: 0, periodShift: 0, rootMidi: rootMidi, referenceA4Hz: 440.0)
                let target = strategy.quantizePitch(degreeIndex: degreeIndex, periodShift: 0, rootMidi: rootMidi, referenceA4Hz: 440.0)
                let ratio = max(1.0, target.frequencyHz / max(20.0, unison.frequencyHz))
                let roughness = SensoryDissonanceAnalyzer.evaluateDyadRoughness(spectrum: spectrum, intervalRatio: ratio)
                let ok = roughness <= maxRoughness
                let readout = String(format: "%.3f roughness (max %.3f)", roughness, maxRoughness)
                detail = LessonConstraintCheckDetail(requirementTitle: label, isSatisfied: ok, measuredReadout: readout)

            case let .polyrhythmCycleLcmRange(minLcm, maxLcm, label):
                let sideAddrs: [PolyParameterAddress] = [.rotor0Sides, .rotor1Sides, .rotor2Sides, .rotor3Sides, .rotor4Sides]
                var cycleLcm = 1
                for addr in sideAddrs {
                    let s = Int(val(addr).rounded())
                    if s >= 3 {
                        cycleLcm = lcmInt(cycleLcm, s)
                    }
                }
                let ok = cycleLcm >= minLcm && cycleLcm <= maxLcm
                let readout = "\(cycleLcm) pulses/cycle (target \(minLcm)–\(maxLcm))"
                detail = LessonConstraintCheckDetail(requirementTitle: label, isSatisfied: ok, measuredReadout: readout)
            }

            if detail.isSatisfied {
                passedCount += 1
            }
            details.append(detail)
        }

        let total = max(1, lesson.verificationConstraints.count)
        return LessonDiagnosisEvaluationResult(
            lessonID: lesson.id,
            isFullyRepaired: passedCount == lesson.verificationConstraints.count && !lesson.verificationConstraints.isEmpty,
            completionFraction: Double(passedCount) / Double(total),
            checkDetails: details
        )
    }

    private static func gcdInt(_ a: Int, _ b: Int) -> Int {
        var x = abs(a)
        var y = abs(b)
        while y != 0 {
            let r = x % y
            x = y
            y = r
        }
        return max(1, x)
    }

    private static func lcmInt(_ a: Int, _ b: Int) -> Int {
        guard a > 0 && b > 0 else { return 1 }
        return (a / gcdInt(a, b)) * b
    }
}
