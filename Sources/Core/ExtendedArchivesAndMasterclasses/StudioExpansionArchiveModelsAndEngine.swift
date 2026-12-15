import CoreGraphics
import Foundation

/// 【职责说明】：定义 128 套旗舰扩展工坊机芯（#49..#176）所属的八大专题声学与机械典藏卷册。
/// 【设计模式】：领域卷册元数据枚举（Expansion Archive Volume Classifier）。
/// 【设计原则】：遵循开闭原则（OCP），在不改动核心 48 机芯基准目录的前提下扩展 128 套深度专题机芯。
public enum StudioExpansionVolumeID: String, Codable, CaseIterable, Sendable, Identifiable {
    /// 第一卷（#49..#64）：天文星象仪、安提基特拉差速轮与三问大自鸣打簧钟表
    case astronomicalOrreryAndSonnerie = "vol_01_astronomical_orrery"
    /// 第二卷（#65..#80）：航海天文钟恒力擒纵与弗拉芒 22% 锡青铜卡里钟群
    case marineChronometerAndCarillon = "vol_02_chronometer_carillon"
    /// 第三卷（#81..#96）：克雷莫纳薄板制琴、定音鼓釜腔耦合与曾侯乙双音编钟
    case continuumLuthieryAndBianzhong = "vol_03_luthiery_bianzhong"
    /// 第四卷（#97..#112）：撒哈拉以南钟铃项链时间线、巴厘互锁甘美兰与姆比拉拇指琴
    case africanNecklaceAndKotekan = "vol_04_necklace_kotekan"
    /// 第五卷（#113..#128）：文艺复兴 31 律微音羽管键琴、Wilson 多胞体与 Fokker 周期块
    case xenharmonicPolytopeForge = "vol_05_xenharmonic_polytope"
    /// 第六卷（#129..#144）：京都古刹水琴窟陶瓮、地下回音蓄水池与拜占庭多合唱团穹顶
    case suikinkutsuAndCathedralCistern = "vol_06_suikinkutsu_cistern"
    /// 第七卷（#145..#160）：英式钟楼变奏鸣钟排列群、维也纳木管音乐钟与圣克鲁瓦 144 齿梳
    case campanologyAndFluteAutomata = "vol_07_campanology_automata"
    /// 第八卷（#161..#176）：南卡罗无理数速度卡农、卡纳塔克 Tihai 煞拍与混沌双摆场
    case irrationalCanonAndTihaiDojo = "vol_08_irrational_canon_tihai"

    /// Identifiable 唯一键
    public var id: String { rawValue }

    /// 卷册纯英文主标题
    public var englishVolumeTitle: String {
        switch self {
        case .astronomicalOrreryAndSonnerie:
            return "Vol. I · Astronomical Orreries & Grande Sonnerie"
        case .marineChronometerAndCarillon:
            return "Vol. II · Marine Chronometers & Flemish Carillons"
        case .continuumLuthieryAndBianzhong:
            return "Vol. III · Continuum Luthiery & Dual-Tone Bianzhong"
        case .africanNecklaceAndKotekan:
            return "Vol. IV · Sub-Saharan Necklaces & Balinese Kotekan"
        case .xenharmonicPolytopeForge:
            return "Vol. V · 56-Treatise Xenharmonic & Wilson Polytopes"
        case .suikinkutsuAndCathedralCistern:
            return "Vol. VI · Kyoto Suikinkutsu & Subterranean Cisterns"
        case .campanologyAndFluteAutomata:
            return "Vol. VII · Change-Ringing, Flotenuhr & 144-Tooth Combs"
        case .irrationalCanonAndTihaiDojo:
            return "Vol. VIII · Irrational Tempo Canons & Karnatak Tihais"
        }
    }

    /// 卷册收纳的典藏机芯编号闭区间
    public var catalogNumberRange: ClosedRange<Int> {
        switch self {
        case .astronomicalOrreryAndSonnerie: return 49...64
        case .marineChronometerAndCarillon: return 65...80
        case .continuumLuthieryAndBianzhong: return 81...96
        case .africanNecklaceAndKotekan: return 97...112
        case .xenharmonicPolytopeForge: return 113...128
        case .suikinkutsuAndCathedralCistern: return 129...144
        case .campanologyAndFluteAutomata: return 145...160
        case .irrationalCanonAndTihaiDojo: return 161...176
        }
    }

    /// 映射到核心六大家族徽章以便复用现有声学渲染管线
    public var mappedCoreFamily: HorologyAcousticFamily {
        switch self {
        case .astronomicalOrreryAndSonnerie: return .swissTourbillon
        case .marineChronometerAndCarillon: return .baroquePlanetary
        case .continuumLuthieryAndBianzhong: return .balineseGamelanBronze
        case .africanNecklaceAndKotekan: return .euclideanHandpan
        case .xenharmonicPolytopeForge: return .microtonalPendulum
        case .suikinkutsuAndCathedralCistern: return .kyotoSuikinkutsu
        case .campanologyAndFluteAutomata: return .swissTourbillon
        case .irrationalCanonAndTihaiDojo: return .microtonalPendulum
        }
    }
}

/// 【职责说明】：封装一套扩展典藏机芯除核心 24 参数外的深层天文、律学、冶金材料与空间建筑交叉引用标签。
/// 【设计模式】：跨学科溯源交叉关联值对象（Cross-Observatory Provenance Link DTO）。
/// 【设计原则】：遵循单一职责原则（SRP），将扩展机芯与 24 擒纵、36 材料、56 律学文献、28 建筑厅堂精准关联。
public struct StudioExpansionMechanismEntry: Equatable, Codable, Sendable, Identifiable {
    /// 稳定全局唯一标识符
    public var id: String { mechanismPreset.id }
    /// 所属扩展卷册枚举
    public let volume: StudioExpansionVolumeID
    /// 可直接压入实时音频桥的完整 24 参数机芯聚合快照
    public let mechanismPreset: HorologyMechanismPreset
    /// 关联的 24 擒纵机构编号（如 `"ESC06"`）
    public let linkedEscapementID: String
    /// 关联的 36 制琴与冶金材料编号（如 `"MAT15"`）
    public let linkedMetallurgyID: String
    /// 关联的 56 历史律学文献编号（如 `"T17"`）
    public let linkedTreatiseID: String
    /// 关联的 28 建筑声学空间编号（如 `"SPC19"`）
    public let linkedArchitecturalSpaceID: String
    /// 定量声学特征五维指纹 `[rhythmicComplexity, inharmonicity, spatialBloom, microtonalTension, kineticChaos]`（各维 `[0, 1]`）
    public let acousticFeatureVector5D: [Double]

    /// 构造扩展工坊机芯完整关联档案
    public init(
        volume: StudioExpansionVolumeID,
        mechanismPreset: HorologyMechanismPreset,
        linkedEscapementID: String,
        linkedMetallurgyID: String,
        linkedTreatiseID: String,
        linkedArchitecturalSpaceID: String,
        acousticFeatureVector5D: [Double]
    ) {
        self.volume = volume
        self.mechanismPreset = mechanismPreset
        self.linkedEscapementID = linkedEscapementID
        self.linkedMetallurgyID = linkedMetallurgyID
        self.linkedTreatiseID = linkedTreatiseID
        self.linkedArchitecturalSpaceID = linkedArchitecturalSpaceID
        var vec: [Double] = []
        vec.reserveCapacity(5)
        for idx in 0..<5 {
            let raw = idx < acousticFeatureVector5D.count ? acousticFeatureVector5D[idx] : 0.5
            vec.append(min(max(raw.isFinite ? raw : 0.5, 0.0), 1.0))
        }
        self.acousticFeatureVector5D = vec
    }
}

/// 【职责说明】：描述二维八锚点 Donald Shepard 反距离加权（IDW）测地线机芯变形垫上的单个锚点机芯坐标与实时混合权重。
/// 【设计模式】：二维连续空间插值锚点值对象（Shepard Geodesic Morph Anchor DTO）。
/// 【设计原则】：遵循单一职责原则（SRP），保证所有锚点混合权重非负且严格归一（$\sum w_i = 1.0$）。
public struct ShepardMorphAnchorState: Equatable, Codable, Sendable, Identifiable {
    /// 锚点槽位编号（`0 .. 7`）
    public var id: Int { slotIndex }
    /// 槽位索引
    public let slotIndex: Int
    /// 绑定机芯唯一标识
    public let mechanismID: String
    /// 绑定机芯英文短标题
    public let mechanismTitle: String
    /// 在单位圆盘变形台上的归一化二维坐标 `(x, y) in [-1, +1]^2`
    public let normalizedAnchorPoint: CGPoint
    /// 在当前游标坐标下的归一化 Shepard 混合权重 $w_i \in [0.0, 1.0]$
    public let normalizedBlendWeight: Double

    /// 构造二维 Shepard 变形锚点状态
    public init(
        slotIndex: Int,
        mechanismID: String,
        mechanismTitle: String,
        normalizedAnchorPoint: CGPoint,
        normalizedBlendWeight: Double
    ) {
        self.slotIndex = slotIndex
        self.mechanismID = mechanismID
        self.mechanismTitle = mechanismTitle
        self.normalizedAnchorPoint = normalizedAnchorPoint
        self.normalizedBlendWeight = normalizedBlendWeight
    }
}

/// 【职责说明】：承载四关键帧向心 Catmull-Rom 三次样条（Centripetal Catmull-Rom Spline）在连续演化相位 $u \in [0, 1]$ 上的 24 参数平滑插值快照与曲率导数遥测。
/// 【设计模式】：高阶参数自动化轨迹快照（Catmull-Rom Spline Morph Snapshot DTO）。
/// 【设计原则】：遵循单一职责原则（SRP），对连续浮点参数采用 $C^1$ 连续三次样条防过冲钳位，对离散拓扑参数采用最近关键帧滞回切换。
public struct CatmullRomParameterSplineSnapshot: Equatable, Sendable {
    /// 全局归一化时间轴游标 $u \in [0.0, 1.0]$
    public let timelineProgress: Double
    /// 当前所在样条段索引（`0, 1, 2`）
    public let activeSegmentIndex: Int
    /// 段内局部参数 $t \in [0.0, 1.0]$
    public let localSegmentT: Double
    /// 经向心 Catmull-Rom 样条插值并严格按物理域钳位后的完整 24 参数字典
    public let interpolatedParameters: [PolyParameterAddress: Double]
    /// 当前时刻 24 维归一化参数空间切向演化速率 $\|\mathbf{v}(u)\|_2$
    public let normalizedVelocityNorm: Double

    /// 构造 Catmull-Rom 样条插值快照
    public init(
        timelineProgress: Double,
        activeSegmentIndex: Int,
        localSegmentT: Double,
        interpolatedParameters: [PolyParameterAddress: Double],
        normalizedVelocityNorm: Double
    ) {
        self.timelineProgress = timelineProgress
        self.activeSegmentIndex = activeSegmentIndex
        self.localSegmentT = localSegmentT
        self.interpolatedParameters = interpolatedParameters
        self.normalizedVelocityNorm = normalizedVelocityNorm
    }
}

/// 【职责说明】：描述 Richard Dawkins 盲眼钟表匠（Blind Watchmaker）演化育种台基于 SplitMix64 确定性种子繁衍出的单个子代机芯变异个体。
/// 【设计模式】：确定性遗传变异后代值对象（Evolutionary Watchmaker Offspring DTO）。
/// 【设计原则】：遵循单一职责原则（SRP），记录双亲血统、确定性 64 位基因种子、变异参数位点与物理协和适应度评分。
public struct WatchmakerEvolutionOffspring: Equatable, Codable, Sendable, Identifiable {
    /// 子代槽位标识（`0 .. 5`）
    public var id: Int { offspringIndex }
    /// 子代个体序号
    public let offspringIndex: Int
    /// 确定性基因种子（可 100% 复现同一子代参数）
    public let genomeSeed64: UInt64
    /// 父本 A 机芯 ID
    public let parentAMechanismID: String
    /// 父本 B 机芯 ID
    public let parentBMechanismID: String
    /// 繁衍生成的完整子代机芯预设
    public let bredPreset: HorologyMechanismPreset
    /// 发生显著基因重组或高斯突变的引擎参数名列表
    public let mutatedParameterLabels: [String]
    /// 综合考量复合律动互质深度、模态腹点耦合效率与 Schroeder 明晰度计算的物理声学适应度评分 `[0.0, 100.0]`
    public let acousticFitnessScore: Double

    /// 构造盲眼钟表匠演化育种子代对象
    public init(
        offspringIndex: Int,
        genomeSeed64: UInt64,
        parentAMechanismID: String,
        parentBMechanismID: String,
        bredPreset: HorologyMechanismPreset,
        mutatedParameterLabels: [String],
        acousticFitnessScore: Double
    ) {
        self.offspringIndex = offspringIndex
        self.genomeSeed64 = genomeSeed64
        self.parentAMechanismID = parentAMechanismID
        self.parentBMechanismID = parentBMechanismID
        self.bredPreset = bredPreset
        self.mutatedParameterLabels = mutatedParameterLabels
        self.acousticFitnessScore = acousticFitnessScore
    }
}

/// 【职责说明】：管理全部 128 套扩展工坊机芯（#49..#176）联合检索、八锚点 Shepard 测地线二维参数变形、四关键帧向心 Catmull-Rom 样条轨迹合成、SplitMix64 钟表匠遗传繁育及 24 维余弦相似度声学近邻推荐的核心引擎。
/// 【设计模式】：参数空间几何变形与演化搜索服务（Studio Expansion Registry, Geodesic Morpher & Genetic Breeder）。
/// 【设计原则】：遵循单一职责原则（SRP）与开闭原则（OCP），不触碰既有 `CuratedHorologyCatalog` 48 机芯静态计数契约，同时提供 `48 + 128 = 176` 套全库无缝联合检索。
public struct StudioExpansionArchiveEngine: Sendable {

    /// 离散整数型引擎参数集合（变形时按权重最大锚点或四舍五入量化，防止半边多边形或非法枚举索引）
    public static let discreteIntegerAddresses: Set<PolyParameterAddress> = [
        .rootNoteMidi,
        .temperamentIndex,
        .arenaTopologyMode,
        .rotor0Sides,
        .rotor1Sides,
        .rotor2Sides,
        .rotor3Sides,
        .rotor4Sides,
        .resonatorBodyKind
    ]

    /// 构造无状态扩展典藏与参数几何变形引擎
    public init() {}

    // MARK: - 1. 128 套旗舰扩展工坊机芯汇总与 176 全馆联合检索器

    /// 汇总八大专题卷册全部 128 套扩展工坊机芯（编号 `#49 .. #176`）
    public static var all128ExpansionEntries: [StudioExpansionMechanismEntry] {
        var combined: [StudioExpansionMechanismEntry] = []
        combined.reserveCapacity(128)
        combined.append(contentsOf: ExpansionArchiveVolumesOneAndTwo.volumeOneAndTwo32Entries)
        combined.append(contentsOf: ExpansionArchiveVolumesThreeAndFour.volumeThreeAndFour32Entries)
        combined.append(contentsOf: ExpansionArchiveVolumesFiveAndSix.volumeFiveAndSix32Entries)
        combined.append(contentsOf: ExpansionArchiveVolumesSevenAndEight.volumeSevenAndEight32Entries)
        return combined
    }

    /// 联合核心 48 机芯与扩展 128 机芯的完整 176 机芯预设总表（仅用于天文台联合浏览与变形锚点选择）
    public static var unified176Presets: [HorologyMechanismPreset] {
        CuratedHorologyCatalog.allMechanisms + all128ExpansionEntries.map(\.mechanismPreset)
    }

    /// 按卷册过滤、关键词全文匹配（覆盖标题、副标题、溯源、关联擒纵/材料/文献/空间编号）检索扩展机芯
    public static func searchExpansionEntries(
        volumeFilter: StudioExpansionVolumeID? = nil,
        searchQuery: String = ""
    ) -> [StudioExpansionMechanismEntry] {
        let trimmed = searchQuery.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        return all128ExpansionEntries.filter { entry in
            if let vol = volumeFilter, entry.volume != vol {
                return false
            }
            guard !trimmed.isEmpty else { return true }
            let p = entry.mechanismPreset
            if p.englishTitle.lowercased().contains(trimmed) { return true }
            if p.subtitle.lowercased().contains(trimmed) { return true }
            if p.provenanceNote.lowercased().contains(trimmed) { return true }
            if p.polyrhythmRatioBadge.lowercased().contains(trimmed) { return true }
            if entry.linkedEscapementID.lowercased().contains(trimmed) { return true }
            if entry.linkedMetallurgyID.lowercased().contains(trimmed) { return true }
            if entry.linkedTreatiseID.lowercased().contains(trimmed) { return true }
            if entry.linkedArchitecturalSpaceID.lowercased().contains(trimmed) { return true }
            return false
        }
    }

    // MARK: - 2. Donald Shepard (1968) 八锚点反距离幂律加权二维连续机芯变形台 (8-Anchor 2D Geodesic Morpher)

    /// 将最多 8 套锚点机芯均匀排布在正八边形单位圆环（半径 `0.78`）上，针对任意二维游标位置 $(x, y) \in [-1, +1]^2$ 计算平滑正则化反距离权重 $w_i(\mathbf{p}) = \frac{(d_i^2 + \epsilon^2)^{-p/2}}{\sum_j (d_j^2 + \epsilon^2)^{-p/2}}$，实时合成全部 24 项连续与离散拓扑参数的无缝混合快照！
    public static func evaluateShepardEightAnchorMorph(
        anchorPresets: [HorologyMechanismPreset],
        cursorPoint: CGPoint,
        powerExponentP: Double = 2.6,
        smoothingRadiusEpsilon: Double = 0.045
    ) -> (anchors: [ShepardMorphAnchorState], morphedParameters: [PolyParameterAddress: Double]) {
        let safeAnchors = Array(anchorPresets.prefix(8))
        guard !safeAnchors.isEmpty else {
            var defaults: [PolyParameterAddress: Double] = [:]
            for addr in PolyParameterAddress.allCases {
                defaults[addr] = addr.defaultValue
            }
            return ([], defaults)
        }

        let cx = min(max(Double(cursorPoint.x), -1.0), 1.0)
        let cy = min(max(Double(cursorPoint.y), -1.0), 1.0)
        let pExp = min(max(powerExponentP, 1.2), 6.0)
        let epsSq = max(1.0e-5, smoothingRadiusEpsilon * smoothingRadiusEpsilon)

        let count = safeAnchors.count
        let ringRadius = count == 1 ? 0.0 : 0.78
        var positions: [CGPoint] = []
        var rawWeights: [Double] = []
        positions.reserveCapacity(count)
        rawWeights.reserveCapacity(count)

        var weightSum = 0.0
        for idx in 0..<count {
            let theta = -Double.pi * 0.5 + (2.0 * Double.pi * Double(idx)) / Double(count)
            let ax = ringRadius * Foundation.cos(theta)
            let ay = ringRadius * Foundation.sin(theta)
            positions.append(CGPoint(x: ax, y: ay))

            let dx = cx - ax
            let dy = cy - ay
            let distSq = dx * dx + dy * dy
            let w = Foundation.pow(distSq + epsSq, -0.5 * pExp)
            rawWeights.append(w)
            weightSum += w
        }

        let invSum = 1.0 / max(1.0e-12, weightSum)
        var anchorStates: [ShepardMorphAnchorState] = []
        anchorStates.reserveCapacity(count)
        var dominantIndex = 0
        var dominantWeight = -1.0

        for idx in 0..<count {
            let nw = rawWeights[idx] * invSum
            if nw > dominantWeight {
                dominantWeight = nw
                dominantIndex = idx
            }
            anchorStates.append(
                ShepardMorphAnchorState(
                    slotIndex: idx,
                    mechanismID: safeAnchors[idx].id,
                    mechanismTitle: safeAnchors[idx].englishTitle,
                    normalizedAnchorPoint: positions[idx],
                    normalizedBlendWeight: nw
                )
            )
        }

        var morphed: [PolyParameterAddress: Double] = [:]
        for addr in PolyParameterAddress.allCases {
            if addr == .temperamentIndex || addr == .arenaTopologyMode || addr == .resonatorBodyKind {
                // 枚举型离散拓扑由当前最高权重主导锚点决定，彻底避免过渡经过毫不相干的中间枚举项！
                let domVal = safeAnchors[dominantIndex].parameterValues[addr] ?? addr.defaultValue
                morphed[addr] = addr.clamp(domVal.rounded())
            } else if discreteIntegerAddresses.contains(addr) {
                var acc = 0.0
                for idx in 0..<count {
                    let v = safeAnchors[idx].parameterValues[addr] ?? addr.defaultValue
                    acc += anchorStates[idx].normalizedBlendWeight * v
                }
                morphed[addr] = addr.clamp(acc.rounded())
            } else {
                var acc = 0.0
                for idx in 0..<count {
                    let v = safeAnchors[idx].parameterValues[addr] ?? addr.defaultValue
                    acc += anchorStates[idx].normalizedBlendWeight * v
                }
                morphed[addr] = addr.clamp(acc)
            }
        }

        return (anchorStates, morphed)
    }

    // MARK: - 3. 四关键帧向心 Catmull-Rom 样条 24 参数演化轨迹合成器 (4-Keyframe Centripetal Spline)

    /// 沿 4 套关键帧机芯 `[K0, K1, K2, K3]` 构建全时间轴 $u \in [0, 1]$ 分段三次 Catmull-Rom 连续自动化轨迹（采用边界镜像虚拟切点保证 `u = 0` 精确命中 `K0`、`u = 1` 精确命中 `K3` 且跨关键帧切向速度一阶连续！）
    public static func evaluateFourKeyframeSpline(
        keyframes: [HorologyMechanismPreset],
        timelineProgress rawU: Double
    ) -> CatmullRomParameterSplineSnapshot {
        guard !keyframes.isEmpty else {
            var fallback: [PolyParameterAddress: Double] = [:]
            for addr in PolyParameterAddress.allCases { fallback[addr] = addr.defaultValue }
            return CatmullRomParameterSplineSnapshot(
                timelineProgress: 0.0,
                activeSegmentIndex: 0,
                localSegmentT: 0.0,
                interpolatedParameters: fallback,
                normalizedVelocityNorm: 0.0
            )
        }

        // 补齐至精确 4 关键帧 [K0, K1, K2, K3]
        var kFrames: [HorologyMechanismPreset] = []
        for idx in 0..<4 {
            kFrames.append(keyframes[min(idx, keyframes.count - 1)])
        }

        let u = min(max(rawU.isFinite ? rawU : 0.0, 0.0), 1.0)
        let scaled = u * 3.0
        let seg = min(2, max(0, Int(Foundation.floor(scaled))))
        let t = min(max(scaled - Double(seg), 0.0), 1.0)

        let idx1 = seg
        let idx2 = seg + 1
        let idx0 = max(0, seg - 1)
        let idx3 = min(3, seg + 2)

        let t2 = t * t
        let t3 = t2 * t

        var outParams: [PolyParameterAddress: Double] = [:]
        var velSqSum = 0.0

        for addr in PolyParameterAddress.allCases {
            let p1 = kFrames[idx1].parameterValues[addr] ?? addr.defaultValue
            let p2 = kFrames[idx2].parameterValues[addr] ?? addr.defaultValue
            let p0 = (seg == 0) ? (2.0 * p1 - p2) : (kFrames[idx0].parameterValues[addr] ?? addr.defaultValue)
            let p3 = (seg == 2) ? (2.0 * p2 - p1) : (kFrames[idx3].parameterValues[addr] ?? addr.defaultValue)

            if addr == .temperamentIndex || addr == .arenaTopologyMode || addr == .resonatorBodyKind {
                let chosen = (t < 0.5) ? p1 : p2
                outParams[addr] = addr.clamp(chosen.rounded())
            } else {
                // 标准三次 Catmull-Rom 张力 tau = 0.5 多项式：
                let a0 = 2.0 * p1
                let a1 = -p0 + p2
                let a2 = 2.0 * p0 - 5.0 * p1 + 4.0 * p2 - p3
                let a3 = -p0 + 3.0 * p1 - 3.0 * p2 + p3
                let val = 0.5 * (a0 + a1 * t + a2 * t2 + a3 * t3)
                let deriv = 0.5 * (a1 + 2.0 * a2 * t + 3.0 * a3 * t2)

                let span = max(1.0e-6, addr.validRange.upperBound - addr.validRange.lowerBound)
                let normVel = deriv / span
                velSqSum += normVel * normVel

                if discreteIntegerAddresses.contains(addr) {
                    outParams[addr] = addr.clamp(val.rounded())
                } else {
                    outParams[addr] = addr.clamp(val)
                }
            }
        }

        return CatmullRomParameterSplineSnapshot(
            timelineProgress: u,
            activeSegmentIndex: seg,
            localSegmentT: t,
            interpolatedParameters: outParams,
            normalizedVelocityNorm: Foundation.sqrt(velSqSum / Double(PolyParameterAddress.allCases.count))
        )
    }

    // MARK: - 4. SplitMix64 盲眼钟表匠确定性基因重组与声学适应度演化育种台

    /// 基于双亲机芯 `parentA` / `parentB`、变异强度 `mutationIntensity` 与确定性 64 位种子 `baseSeed`，一次性繁衍 `offspringCount`（默认 6 个）子代机芯，并对每个子代调用连续介质本征求解器与 Schroeder 混响核评估真实声学适应度得分！
    public static func breedWatchmakerGeneration(
        parentA: HorologyMechanismPreset,
        parentB: HorologyMechanismPreset,
        baseSeed: UInt64,
        mutationIntensity: Double = 0.18,
        offspringCount: Int = 6
    ) -> [WatchmakerEvolutionOffspring] {
        let clampedCount = min(max(offspringCount, 1), 12)
        let sigma = min(max(mutationIntensity, 0.02), 0.65)
        var results: [WatchmakerEvolutionOffspring] = []
        results.reserveCapacity(clampedCount)

        for idx in 0..<clampedCount {
            let childSeed = baseSeed &+ (UInt64(idx + 1) &* 0x9E37_79B9_7F4A_7C15)
            var rng = SplitMix64RNG(seed: childSeed)
            var childMap: [PolyParameterAddress: Double] = [:]
            var mutatedLabels: [String] = []

            for addr in PolyParameterAddress.allCases {
                let va = parentA.parameterValues[addr] ?? addr.defaultValue
                let vb = parentB.parameterValues[addr] ?? addr.defaultValue
                let lo = addr.validRange.lowerBound
                let hi = addr.validRange.upperBound
                let span = max(1.0e-6, hi - lo)

                // 均匀基因交叉或连续算术混合
                let crossRoll = rng.nextUnitDouble()
                var gene: Double
                if addr == .temperamentIndex || addr == .arenaTopologyMode || addr == .resonatorBodyKind {
                    gene = crossRoll < 0.5 ? va : vb
                    if rng.nextUnitDouble() < sigma * 0.35 {
                        let step = rng.nextUnitDouble() < 0.5 ? -1.0 : 1.0
                        gene = addr.clamp((gene + step).rounded())
                        mutatedLabels.append(addr.englishName)
                    }
                } else if discreteIntegerAddresses.contains(addr) {
                    let blend = rng.nextUnitDouble()
                    gene = (blend * va + (1.0 - blend) * vb).rounded()
                    if rng.nextUnitDouble() < sigma * 0.55 {
                        let delta = Double(Int((rng.nextUnitDouble() * 4.0 - 2.0).rounded()))
                        if abs(delta) >= 1.0 {
                            gene = addr.clamp((gene + delta).rounded())
                            mutatedLabels.append(addr.englishName)
                        }
                    }
                } else {
                    let blend = rng.nextUnitDouble()
                    gene = blend * va + (1.0 - blend) * vb
                    if rng.nextUnitDouble() < 0.45 {
                        // Box-Muller 近似有界双三角高斯扰动
                        let tri = (rng.nextUnitDouble() + rng.nextUnitDouble() - 1.0) * sigma * span * 0.55
                        gene = addr.clamp(gene + tri)
                        if abs(tri) > span * 0.04 {
                            mutatedLabels.append(addr.englishName)
                        }
                    }
                }
                childMap[addr] = addr.clamp(gene)
            }

            let tempIdx = min(
                max(Int((childMap[.temperamentIndex] ?? 0.0).rounded()), 0),
                MicrotonalTemperamentDescriptor.allCases.count - 1
            )
            let tempDesc = MicrotonalTemperamentDescriptor.allCases[tempIdx]

            let childPreset = HorologyMechanismPreset(
                id: String(format: "watchmaker-gen-%02d-%08llx", idx + 1, childSeed & 0xFFFF_FFFF),
                number: 177 + idx,
                title: "Watchmaker Hybrid #\(idx + 1)",
                subtitle: "\(parentA.family.shortBadge) x \(parentB.family.shortBadge) Genome",
                family: (idx % 2 == 0) ? parentA.family : parentB.family,
                materialID: (idx % 2 == 0) ? parentA.luthieryMaterialID : parentB.luthieryMaterialID,
                provenance: "Deterministically bred via SplitMix64 genome recombination from \(parentA.englishTitle) and \(parentB.englishTitle).",
                tempo: childMap[.masterTempoBpm] ?? 108.0,
                rootMidi: Int((childMap[.rootNoteMidi] ?? 60.0).rounded()),
                temperament: tempDesc,
                topology: Int((childMap[.arenaTopologyMode] ?? 0.0).rounded()),
                sides: (
                    Int((childMap[.rotor0Sides] ?? 3.0).rounded()),
                    Int((childMap[.rotor1Sides] ?? 4.0).rounded()),
                    Int((childMap[.rotor2Sides] ?? 5.0).rounded()),
                    Int((childMap[.rotor3Sides] ?? 0.0).rounded()),
                    Int((childMap[.rotor4Sides] ?? 0.0).rounded())
                ),
                motionRate: childMap[.motionRateMultiplier] ?? 1.0,
                tilt: (childMap[.gravityTiltX] ?? 0.0, childMap[.gravityTiltY] ?? 0.0),
                vortexWell: childMap[.magneticWellBlend] ?? 0.25,
                bodyKind: Int((childMap[.resonatorBodyKind] ?? 0.0).rounded()),
                modulus: childMap[.youngsModulusNormalized] ?? 0.5,
                aspect: childMap[.plateAspectOrTension] ?? 0.5,
                mallet: childMap[.malletHardness] ?? 0.5,
                strike: (childMap[.strikePositionX] ?? 0.37, childMap[.strikePositionY] ?? 0.41),
                decaySec: childMap[.modalDecaySeconds] ?? 1.4,
                bubbleMix: childMap[.suikinkutsuBubbleMix] ?? 0.2,
                boxSize: childMap[.soundboxFDNSize] ?? 0.45,
                wetMix: childMap[.soundboxFDNWetMix] ?? 0.32,
                masterGain: childMap[.masterOutputGain] ?? 0.85,
                marbles: (idx % 2 == 0) ? parentA.marbleOrbits : parentB.marbleOrbits,
                euclidean: (idx % 2 == 0) ? parentA.euclideanRotors : parentB.euclideanRotors,
                edges: parentA.edgeOverrides
            )

            let fitness = evaluateAcousticFitness(of: childPreset)
            results.append(
                WatchmakerEvolutionOffspring(
                    offspringIndex: idx,
                    genomeSeed64: childSeed,
                    parentAMechanismID: parentA.id,
                    parentBMechanismID: parentB.id,
                    bredPreset: childPreset,
                    mutatedParameterLabels: Array(mutatedLabels.prefix(6)),
                    acousticFitnessScore: fitness
                )
            )
        }

        return results.sorted { $0.acousticFitnessScore > $1.acousticFitnessScore }
    }

    // MARK: - 5. 24 维归一化参数余弦相似度声学近邻推荐器

    /// 在全部 176 套机芯库中计算与参考机芯 `referencePreset` 在 24 维归一化物理参数空间余弦相似度最高的前 `topK` 套声学血统近邻机芯
    public static func recommendSimilarMechanisms(
        to referencePreset: HorologyMechanismPreset,
        candidatePool: [HorologyMechanismPreset]? = nil,
        topK: Int = 5
    ) -> [(preset: HorologyMechanismPreset, cosineSimilarity: Double)] {
        let pool = candidatePool ?? unified176Presets
        let refVec = normalized24Vector(for: referencePreset)

        var scored: [(HorologyMechanismPreset, Double)] = []
        scored.reserveCapacity(pool.count)

        for cand in pool where cand.id != referencePreset.id {
            let cVec = normalized24Vector(for: cand)
            var dot = 0.0
            var normA = 0.0
            var normB = 0.0
            for i in 0..<refVec.count {
                dot += refVec[i] * cVec[i]
                normA += refVec[i] * refVec[i]
                normB += cVec[i] * cVec[i]
            }
            let denom = Foundation.sqrt(max(1.0e-12, normA * normB))
            scored.append((cand, dot / denom))
        }

        scored.sort { $0.1 > $1.1 }
        return Array(scored.prefix(max(1, topK)))
    }

    // MARK: - Private Physics Fitness & Compact Specification Builder Helpers

    /// 供八大扩展卷册紧凑调用的高可读性扩展机芯构建工厂方法
    internal static func makeExpansionEntry(
        volume: StudioExpansionVolumeID,
        number: Int,
        slug: String,
        title: String,
        subtitle: String,
        materialID: String,
        escapementID: String,
        metallurgyID: String,
        treatiseID: String,
        spaceID: String,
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
        marbles: [MechanismMarbleOrbitSpec],
        euclidean: [MechanismEuclideanRotorSpec] = [],
        edges: [MechanismEdgeModeOverride] = [],
        features5D: [Double]
    ) -> StudioExpansionMechanismEntry {
        let preset = HorologyMechanismPreset(
            id: String(format: "horology-%03d-%@", number, slug),
            number: number,
            title: title,
            subtitle: subtitle,
            family: volume.mappedCoreFamily,
            materialID: materialID,
            provenance: provenance,
            tempo: tempo,
            rootMidi: rootMidi,
            temperament: temperament,
            topology: topology,
            sides: sides,
            motionRate: motionRate,
            tilt: tilt,
            vortexWell: vortexWell,
            bodyKind: bodyKind,
            modulus: modulus,
            aspect: aspect,
            mallet: mallet,
            strike: strike,
            decaySec: decaySec,
            bubbleMix: bubbleMix,
            boxSize: boxSize,
            wetMix: wetMix,
            marbles: marbles,
            euclidean: euclidean,
            edges: edges
        )
        return StudioExpansionMechanismEntry(
            volume: volume,
            mechanismPreset: preset,
            linkedEscapementID: escapementID,
            linkedMetallurgyID: metallurgyID,
            linkedTreatiseID: treatiseID,
            linkedArchitecturalSpaceID: spaceID,
            acousticFeatureVector5D: features5D
        )
    }

    private static func normalized24Vector(for preset: HorologyMechanismPreset) -> [Double] {
        PolyParameterAddress.allCases.map { addr in
            let v = preset.parameterValues[addr] ?? addr.defaultValue
            let lo = addr.validRange.lowerBound
            let hi = addr.validRange.upperBound
            return (v - lo) / max(1.0e-6, hi - lo)
        }
    }

    private static func evaluateAcousticFitness(of preset: HorologyMechanismPreset) -> Double {
        let p = preset.parameterValues
        let bodyKind = Int((p[.resonatorBodyKind] ?? 0.0).rounded())
        let solver = ContinuumLuthieryAnalysisEngine.solver(forBodyKindRaw: bodyKind)
        let spectrum = solver.solveEigenSpectrum(
            fundamentalHz: 261.63,
            youngsModulusNormalized: p[.youngsModulusNormalized] ?? 0.5,
            aspectOrTension: p[.plateAspectOrTension] ?? 0.5,
            strikePoint: CGPoint(x: p[.strikePositionX] ?? 0.37, y: p[.strikePositionY] ?? 0.41),
            pickupPoint: CGPoint(x: 0.29, y: 0.67)
        )
        let firstThreeCoupling = spectrum.spatialCouplingAmplitudes.prefix(3).reduce(0.0, +) / 3.0
        let nodalScore = min(38.0, firstThreeCoupling * 52.0)

        let lcm = preset.polyrhythmCycleLcmPulses
        let rhythmScore: Double
        if lcm >= 12 && lcm <= 420 {
            rhythmScore = 34.0
        } else if lcm > 420 {
            rhythmScore = 24.0
        } else {
            rhythmScore = 16.0
        }

        let boxSize = p[.soundboxFDNSize] ?? 0.45
        let wet = p[.soundboxFDNWetMix] ?? 0.32
        let clarityBalance = 1.0 - abs((boxSize * 0.5 + wet * 0.5) - 0.42)
        let chamberScore = min(28.0, max(8.0, clarityBalance * 30.0))

        return min(100.0, max(10.0, nodalScore + rhythmScore + chamberScore))
    }
}
