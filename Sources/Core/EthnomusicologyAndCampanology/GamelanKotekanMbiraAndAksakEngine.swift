import Foundation

/// 【职责说明】：标识巴厘岛青铜甘美兰（*Gamelan Gong Kebyar*）四类经典高速双声部咬合交织技法（*Kotekan*：*Polos* 正拍骨干 vs *Sangsih* 切分互补）的拓扑枚举。
/// 【设计模式】：双声部咬合编织策略枚举（Balinese Kotekan Interlock Weave Strategy）。
/// 【设计原则】：遵循开闭原则（OCP），无损刻画单音交替、邻音追逐、三度双音及四音和弦高速互锁。
public enum BalineseKotekanArchetype: String, Codable, CaseIterable, Sendable, Identifiable {
    /// Nyog Cag：严格奇偶单音乒乓交替（Polos 与 Sangsih 绝不重叠，合成无缝 16 分音符疾驰单旋律线）
    case nyogCagAlternating = "Nyog Cag (Strict Hocket)"
    /// Norot：邻音前置回音追逐（Polos 奏本位与次音，Sangsih 以高一度邻音滞后半脉冲紧追并共享转折重音）
    case norotNeighborEcho = "Norot (Neighbor-Tone Chase)"
    /// Chandetan / Nyangsih：不规则双拍反相位切分（两声部共享部分支点音并在间隙互补双敲）
    case chandetanSyncopated = "Chandetan (Syncopated Pivot)"
    /// Kotekan Empat：覆盖四级 Pelog/Slendro 音高的双音八度/四度立体声交织（下二音归 Polos，上二音归 Sangsih，合成四声部灿烂铜音墙！）
    case kotekanEmpatFourVoiced = "Kotekan Empat (Four-Tone Dyadic)"

    /// Identifiable 唯一标识键
    public var id: String { rawValue }
}

/// 【职责说明】：承载一对编织完成的巴厘岛 *Kotekan* 双转子交织音序（*Polos* 声部、*Sangsih* 声部与合成连续密度审计指标）。
/// 【设计模式】：双轨交织织体值对象（Woven Kotekan Interlock Frame DTO）。
/// 【设计原则】：遵循单一职责原则（SRP），显式检验两声部并集是否填满 100% 十六分微脉冲槽位（零断裂漏音！）。
public struct WovenKotekanInterlockFrame: Equatable, Codable, Sendable {
    /// 采用的咬合交织类型
    public let archetype: BalineseKotekanArchetype
    /// 总十六分音符高速微脉冲步数
    public let stepCount: Int
    /// Polos（正拍主奏）在每一步触发的五声音阶音级索引集合（空数组代表该步休止留给 Sangsih）
    public let polosScaleDegreesByStep: [[Int]]
    /// Sangsih（反拍互补）在每一步触发的五声音阶音级索引集合
    public let sangsihScaleDegreesByStep: [[Int]]
    /// 两声部合并后的总脉冲填充覆盖率（`0.0 ... 1.0`，地道巴厘 *Kotekan* 恒等于 `1.0` 无缝水流！）
    public let compositePulseCoverageRatio: Double
    /// 两声部同时撞击产生纯四度/五度共振重音的重合步占比
    public let sharedUnisonOrDyadRatio: Double

    /// 构造巴厘 Kotekan 交织结果
    public init(
        archetype: BalineseKotekanArchetype,
        stepCount: Int,
        polosScaleDegreesByStep: [[Int]],
        sangsihScaleDegreesByStep: [[Int]],
        compositePulseCoverageRatio: Double,
        sharedUnisonOrDyadRatio: Double
    ) {
        self.archetype = archetype
        self.stepCount = stepCount
        self.polosScaleDegreesByStep = polosScaleDegreesByStep
        self.sangsihScaleDegreesByStep = sangsihScaleDegreesByStep
        self.compositePulseCoverageRatio = compositePulseCoverageRatio
        self.sharedUnisonOrDyadRatio = sharedUnisonOrDyadRatio
    }
}

/// 【职责说明】：描述中爪哇宫廷甘美兰分句大锣循环体系（*Colotomic Gongan Structure*：*Gong Ageng, Kenong, Kempul, Kethuk, Kempyang* 五层嵌套铜锣标点矩阵）。
/// 【设计模式】：层级分句周期标点值对象（Javanese Colotomic Matrix DTO）。
/// 【设计原则】：遵循单一职责原则（SRP），精确还原爪哇二元对分结束重音哲学（最强重音永远位于周期最末拍 *Sele* 而非西方第 1 拍！）。
public struct JavaneseColotomicCycle: Equatable, Codable, Sendable, Identifiable {
    /// 结构稳定 ID（如 `"COL-Ladrang-32"`）
    public let id: String
    /// 爪哇古典曲式名称（*Lancaran 16*, *Ketawang 16*, *Ladrang 32*, *Merong Kethuk 2 Kerep 64*）
    public let formTitle: String
    /// 单轮大锣周期（*Satu Gongan*）包含的骨干旋律拍数（*Balungan Keteg*）
    public let gonganBeatCount: Int
    /// Gong Ageng（直径 1 米低音巨锣，周期终点至尊落点）所在 1-based 拍位
    public let gongAgengBeats1Based: [Int]
    /// Kenong（大型卧式釜锣，平分四分之一或二分之一周期）所在 1-based 拍位
    public let kenongBeats1Based: [Int]
    /// Kempul（中型悬吊锣，切分填充后半句）所在 1-based 拍位
    public let kempulBeats1Based: [Int]
    /// Kethuk（小型闷音平顶釜锣，奇数弱拍支点）所在 1-based 拍位
    public let kethukBeats1Based: [Int]

    /// 构造爪哇分句铜锣矩阵
    public init(
        formTitle: String,
        gonganBeatCount: Int,
        gongAgengBeats1Based: [Int],
        kenongBeats1Based: [Int],
        kempulBeats1Based: [Int],
        kethukBeats1Based: [Int]
    ) {
        self.id = "COL-\(formTitle.replacingOccurrences(of: " ", with: "_"))-\(gonganBeatCount)"
        self.formTitle = formTitle
        self.gonganBeatCount = gonganBeatCount
        self.gongAgengBeats1Based = gongAgengBeats1Based
        self.kenongBeats1Based = kenongBeats1Based
        self.kempulBeats1Based = kempulBeats1Based
        self.kethukBeats1Based = kethukBeats1Based
    }
}

/// 【职责说明】：描述津巴布韦绍纳族 48 脉冲铁片拇指琴（*Shona Mbira Dzavadzimu*）领奏 *Kushaura* 与追随移相 *Kutsinhira*（滞后 1 个三连音脉冲形成三度叠置幻听泛音旋律！）的双机芯交织帧。
/// 【设计模式】：48 脉冲四乐句拇指琴织体值对象（Shona 48-Pulse Mbira Interlock DTO）。
/// 【设计原则】：遵循单一职责原则（SRP），完整建模 `4 Phrases × 12 Pulses = 48 Pulses` 古典和声根音循环（如 *Nhemamusasa* 或 *Nyamaropa*）。
public struct ShonaMbira48PulseWeave: Equatable, Codable, Sendable, Identifiable {
    /// 曲目标识键
    public let id: String
    /// 传统绍纳拇指琴经典曲牌名
    public let pieceTitle: String
    /// 48 个微脉冲上领奏琴 *Kushaura* 的七声自然音级编号（0..13 跨越两个八度）
    public let kushauraDegrees48: [Int]
    /// 48 个微脉冲上伴奏互锁琴 *Kutsinhira*（以 +1 脉冲相位偏移嵌入空隙）的音级编号
    public let kutsinhiraDegrees48: [Int]
    /// Hosho 葫芦沙锤三拍主重音所在脉冲（0, 3, 6, ..., 45 共 16 个重拍锚点）
    public let hoshoDownbeatPulses: [Int]
    /// 由双琴快速度交错在听者听觉皮层涌现出的高音区隐伏旋律流（Inherent Auditory Stream Degrees）
    public let emergentHighAuditoryStream: [(pulse: Int, degree: Int)]

    /// 构造 48 脉冲绍纳 Mbira 织体（自定义 Equatable 以兼容元组派生属性）
    public init(
        pieceTitle: String,
        kushauraDegrees48: [Int],
        kutsinhiraDegrees48: [Int],
        hoshoDownbeatPulses: [Int]
    ) {
        self.id = "MBIRA-\(pieceTitle.replacingOccurrences(of: " ", with: "_"))"
        self.pieceTitle = pieceTitle
        self.kushauraDegrees48 = kushauraDegrees48
        self.kutsinhiraDegrees48 = kutsinhiraDegrees48
        self.hoshoDownbeatPulses = hoshoDownbeatPulses
        self.emergentHighAuditoryStream = Self.extractHighStream(kush: kushauraDegrees48, kuts: kutsinhiraDegrees48)
    }

    /// Equatable 值比较
    public static func == (lhs: ShonaMbira48PulseWeave, rhs: ShonaMbira48PulseWeave) -> Bool {
        lhs.id == rhs.id
            && lhs.kushauraDegrees48 == rhs.kushauraDegrees48
            && lhs.kutsinhiraDegrees48 == rhs.kutsinhiraDegrees48
            && lhs.hoshoDownbeatPulses == rhs.hoshoDownbeatPulses
    }

    /// 私有序列化键
    private enum CodingKeys: String, CodingKey {
        case id, pieceTitle, kushauraDegrees48, kutsinhiraDegrees48, hoshoDownbeatPulses
    }

    /// 解码恢复听觉涌现高音流
    public init(from decoder: any Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        self.id = try c.decode(String.self, forKey: .id)
        self.pieceTitle = try c.decode(String.self, forKey: .pieceTitle)
        let ka = try c.decode([Int].self, forKey: .kushauraDegrees48)
        let kt = try c.decode([Int].self, forKey: .kutsinhiraDegrees48)
        self.kushauraDegrees48 = ka
        self.kutsinhiraDegrees48 = kt
        self.hoshoDownbeatPulses = try c.decode([Int].self, forKey: .hoshoDownbeatPulses)
        self.emergentHighAuditoryStream = Self.extractHighStream(kush: ka, kuts: kt)
    }

    /// 编码核心数组
    public func encode(to encoder: any Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(id, forKey: .id)
        try c.encode(pieceTitle, forKey: .pieceTitle)
        try c.encode(kushauraDegrees48, forKey: .kushauraDegrees48)
        try c.encode(kutsinhiraDegrees48, forKey: .kutsinhiraDegrees48)
        try c.encode(hoshoDownbeatPulses, forKey: .hoshoDownbeatPulses)
    }

    private static func extractHighStream(kush: [Int], kuts: [Int]) -> [(Int, Int)] {
        let count = min(kush.count, kuts.count)
        var out: [(Int, Int)] = []
        for i in 0..<count {
            let hi = max(kush[i], kuts[i])
            if hi >= 7 {
                out.append((i, hi))
            }
        }
        return out
    }
}

/// 【职责说明】：描述巴尔干半岛、保加利亚与安纳托利亚奥斯曼非等时跛行节拍（*Aksak / Rachenitsa / Kopanitsa / Usul*：由短拍 `2` 与长拍 `3` 加法拼接的不对称舞曲节拍）的档案条目。
/// 【设计模式】：加法复合节拍档案值对象（Additive Aksak Meter Entry DTO）。
/// 【设计原则】：遵循单一职责原则（SRP），显式编码 `[2, 2, 3]` 等加法拍群分组以便直接生成异形非等角钟表凸轮多边形。
public struct BalkanAnatolianAksakEntry: Equatable, Codable, Sendable, Identifiable {
    /// 目录编号（`"AK01" .. "AK20"`）
    public let id: String
    /// 舞曲或奥斯曼 *Usul* 英文名称
    public let danceOrUsulTitle: String
    /// 地区文化归属
    public let regionTradition: String
    /// 加法短长拍分组向量（元素为 `2` 或 `3` 或 `4`，如保加利亚 *Kopanitsa* 11/16 为 `[2, 2, 3, 2, 2]`！）
    public let additiveBeatGroupings: [Int]
    /// 音乐律动特征注解
    public let choreographyNotes: String

    /// 构造巴尔干/安纳托利亚加法节拍档案
    public init(
        catalogIndex: Int,
        danceOrUsulTitle: String,
        regionTradition: String,
        additiveBeatGroupings: [Int],
        choreographyNotes: String
    ) {
        self.id = String(format: "AK%02d", catalogIndex)
        self.danceOrUsulTitle = danceOrUsulTitle
        self.regionTradition = regionTradition
        self.additiveBeatGroupings = additiveBeatGroupings.map { max(1, $0) }
        self.choreographyNotes = choreographyNotes
    }

    /// 拍号总脉冲分子 $N = \sum g_i$
    public var totalNumeratorPulses: Int {
        additiveBeatGroupings.reduce(0, +)
    }

    /// 各分组重拍起始 0-based 脉冲位置数组（如 `[2, 2, 3]` -> `[0, 2, 4]`）
    public var downbeatOnsetIndices: [Int] {
        var idx = 0
        var out: [Int] = []
        out.reserveCapacity(additiveBeatGroupings.count)
        for g in additiveBeatGroupings {
            out.append(idx)
            idx += g
        }
        return out
    }

    /// 加法拍号公式标签（如 `"11/16 (2+2+3+2+2)"`）
    public var additiveSignatureBadge: String {
        let sumStr = additiveBeatGroupings.map(String.init).joined(separator: "+")
        let denom = totalNumeratorPulses <= 9 ? 8 : 16
        return "\(totalNumeratorPulses)/\(denom) (\(sumStr))"
    }
}

/// 【职责说明】：承载 Conlon Nancarrow 自动钢琴练习曲（*Studies for Player Piano*）风格的无理数速度卡农（如 $\pi : e$、$\sqrt{2} : 1$、黄金分割 $\varphi : 1$、$\sqrt[12]{2}$ 等比速度层）向单一汇聚时间视界（Convergence Point $T_{\text{conv}}$）收束与发散的精确运动学解。
/// 【设计模式】：无理数速度卡农时空汇聚快照（Irrational Tempo Canon Convergence DTO）。
/// 【设计原则】：遵循单一职责原则（SRP），通过反向对齐起始偏移时间 $t_{\text{start}, i} = T_{\text{conv}} - K_i / v_i$ 保证任意不可通约无理速度声部在汇聚奇点实现亚微秒绝对同相齐奏！
public struct IrrationalTempoCanonPlan: Equatable, Codable, Sendable {
    /// 【职责说明】：卡农中单个无理数速度声部的起奏时刻、脉冲总数与撞击时间表。
    /// 【设计模式】：单声部时空轨迹值对象（Canon Voice Trajectory）。
    /// 【设计原则】：遵循值语义与并发安全（Sendable）。
    public struct VoiceTrajectory: Equatable, Codable, Sendable, Identifiable {
        /// 声部编号（0-based）
        public let voiceIndex: Int
        /// 速度比例标签（如 `"π (3.141593)"` 或 `"φ (1.618034)"`）
        public let ratioSymbolLabel: String
        /// 精确无理速度乘数
        public let irrationalMultiplier: Double
        /// 实际物理速度（BPM）
        public let effectiveTempoBpm: Double
        /// 在汇聚点之前该声部需精确走完的整数拍数 $K_i$
        public let preConvergenceBeats: Int
        /// 该声部为了精确撞上 `convergenceHorizonSeconds` 必须准时切入起奏的绝对秒数 $t_{\text{entry}}$
        public let entryStartTimeSeconds: Double
        /// 该声部在 `[0, postHorizonEndSeconds]` 内的前 32 个精确脉冲发声时刻（秒 s）
        public let sampleOnsetTimestampsSec: [Double]

        /// Identifiable 唯一键
        public var id: Int { voiceIndex }

        /// 构造无理速度卡农单声部轨迹
        public init(
            voiceIndex: Int,
            ratioSymbolLabel: String,
            irrationalMultiplier: Double,
            effectiveTempoBpm: Double,
            preConvergenceBeats: Int,
            entryStartTimeSeconds: Double,
            sampleOnsetTimestampsSec: [Double]
        ) {
            self.voiceIndex = voiceIndex
            self.ratioSymbolLabel = ratioSymbolLabel
            self.irrationalMultiplier = irrationalMultiplier
            self.effectiveTempoBpm = effectiveTempoBpm
            self.preConvergenceBeats = preConvergenceBeats
            self.entryStartTimeSeconds = entryStartTimeSeconds
            self.sampleOnsetTimestampsSec = sampleOnsetTimestampsSec
        }
    }

    /// 卡农标题
    public let canonTitle: String
    /// 全声部毫秒不差共同撞击齐奏的汇聚时间视界 $T_{\text{conv}}$（秒 s）
    public let convergenceHorizonSeconds: Double
    /// 各无理速度声部轨迹数组
    public let voiceTrajectories: [VoiceTrajectory]
    /// 在汇聚视界前由于丢番图逼近偶然产生的亚 5 毫秒准重合事件次数
    public let nearCoincidenceCountBeforeHorizon: Int

    /// 构造无理数速度卡农时空规划
    public init(
        canonTitle: String,
        convergenceHorizonSeconds: Double,
        voiceTrajectories: [VoiceTrajectory],
        nearCoincidenceCountBeforeHorizon: Int
    ) {
        self.canonTitle = canonTitle
        self.convergenceHorizonSeconds = convergenceHorizonSeconds
        self.voiceTrajectories = voiceTrajectories
        self.nearCoincidenceCountBeforeHorizon = nearCoincidenceCountBeforeHorizon
    }
}

/// 【职责说明】：集成巴厘岛四类 *Kotekan* 高速咬合交织器、爪哇宫廷分句大锣矩阵、津巴布韦绍纳 48 脉冲 *Mbira* 双机芯编织、20 种巴尔干/安纳托利亚 *Aksak* 跛行节拍图鉴与 Conlon Nancarrow 无理数速度卡农汇聚求解器的跨文化复合律动核心引擎。
/// 【设计模式】：多传统律动编织与时空汇聚求解引擎（World Interlock & Irrational Canon Engine）。
/// 【设计原则】：遵循单一职责原则（SRP）与开闭原则（OCP），全部输出可直接驱动 PolyBox 五转子异形凸轮与双通道立体声金属键琴。
public struct GamelanKotekanMbiraAndAksakEngine: Sendable {

    /// 构造无状态甘美兰、拇指琴、Aksak 与无理数卡农引擎
    public init() {}

    // MARK: - 1. 巴厘岛 Gamelan Gong Kebyar 四类 Kotekan 高速双声部编织器

    /// 输入一条骨干五声旋律轮廓 `cantusScaleDegrees`（每个骨干音细分为 4 个高速十六分脉冲），按指定的巴厘岛 *Kotekan* 技法自动编织互锁的 *Polos* 与 *Sangsih* 双转子音序！
    public static func weaveBalineseKotekan(
        archetype: BalineseKotekanArchetype,
        cantusScaleDegrees: [Int] = [0, 1, 2, 3, 2, 1, 0, 4]
    ) -> WovenKotekanInterlockFrame {
        let baseContour = cantusScaleDegrees.isEmpty ? [0, 1, 2, 1] : cantusScaleDegrees
        let totalSteps = baseContour.count * 4

        var polos: [[Int]] = Array(repeating: [], count: totalSteps)
        var sangsih: [[Int]] = Array(repeating: [], count: totalSteps)

        for (beatIdx, deg) in baseContour.enumerated() {
            let nextDeg = baseContour[(beatIdx + 1) % baseContour.count]
            let s0 = beatIdx * 4

            switch archetype {
            case .nyogCagAlternating:
                // 严格奇偶乒乓交替：偶数子步归 Polos，奇数子步归高一度互补 Sangsih，零重叠且 100% 填满脉冲！
                polos[s0]     = [deg]
                sangsih[s0+1] = [deg + 1]
                polos[s0+2]   = [deg]
                sangsih[s0+3] = [nextDeg + 1]

            case .norotNeighborEcho:
                // 巴厘最经典 Norot：Polos 在 0, 2, 3 奏主音过渡，Sangsih 在 1, 2, 3 以高一度上邻音紧追，在第 2、3 步产生双音二度和声闪烁！
                polos[s0]     = [deg]
                sangsih[s0+1] = [deg + 1]
                polos[s0+2]   = [deg]
                sangsih[s0+2] = [deg + 1]
                polos[s0+3]   = [nextDeg]
                sangsih[s0+3] = [deg + 1]

            case .chandetanSyncopated:
                // 反相位切分支点：第 0 步共同敲击四度双音支点 [deg, deg+3]，第 1 步 Sangsih 独奏，第 2 步 Polos 独奏，第 3 步 Sangsih 抢拍引出下一音
                polos[s0]     = [deg]
                sangsih[s0]   = [deg + 3]
                sangsih[s0+1] = [deg + 2]
                polos[s0+2]   = [deg + 1]
                sangsih[s0+3] = [nextDeg + 2]

            case .kotekanEmpatFourVoiced:
                // 四声部立交：Polos 掌控下方二度 [deg, deg+1]，Sangsih 掌控上方三四度 [deg+2, deg+3]，当需要外框四度八度齐鸣时两部同时落槌！
                polos[s0]     = [deg]
                sangsih[s0]   = [deg + 3]
                polos[s0+1]   = [deg + 1]
                sangsih[s0+2] = [deg + 2]
                polos[s0+3]   = [deg + 1]
                sangsih[s0+3] = [deg + 3]
            }
        }

        var covered = 0
        var shared = 0
        for i in 0..<totalSteps {
            let hasP = !polos[i].isEmpty
            let hasS = !sangsih[i].isEmpty
            if hasP || hasS { covered += 1 }
            if hasP && hasS { shared += 1 }
        }

        return WovenKotekanInterlockFrame(
            archetype: archetype,
            stepCount: totalSteps,
            polosScaleDegreesByStep: polos,
            sangsihScaleDegreesByStep: sangsih,
            compositePulseCoverageRatio: Double(covered) / Double(max(1, totalSteps)),
            sharedUnisonOrDyadRatio: Double(shared) / Double(max(1, totalSteps))
        )
    }

    // MARK: - 2. 中爪哇宫廷甘美兰分句铜锣矩阵 (Colotomic Gongan Cycles)

    /// 四种标准中爪哇苏拉卡尔塔/日惹宫廷甘美兰分句大锣循环矩阵
    public static let canonicalJavaneseColotomicCycles: [JavaneseColotomicCycle] = [
        JavaneseColotomicCycle(
            formTitle: "Gangsaran Martial Ostinato",
            gonganBeatCount: 8,
            gongAgengBeats1Based: [8],
            kenongBeats1Based: [2, 4, 6, 8],
            kempulBeats1Based: [3, 5, 7],
            kethukBeats1Based: [1, 3, 5, 7]
        ),
        JavaneseColotomicCycle(
            formTitle: "Lancaran Fast Binary",
            gonganBeatCount: 16,
            gongAgengBeats1Based: [16],
            kenongBeats1Based: [4, 8, 12, 16],
            kempulBeats1Based: [6, 10, 14], // 第 2 拍为著名的 Wela 大锣余音神圣静默空拍！
            kethukBeats1Based: [1, 3, 5, 7, 9, 11, 13, 15]
        ),
        JavaneseColotomicCycle(
            formTitle: "Ketawang Royal Meditative",
            gonganBeatCount: 16,
            gongAgengBeats1Based: [16],
            kenongBeats1Based: [8, 16],
            kempulBeats1Based: [12], // 前半程第 4 拍静默 Wela，仅第 12 拍单次 Kempul 悬锣轻叹
            kethukBeats1Based: [2, 6, 10, 14]
        ),
        JavaneseColotomicCycle(
            formTitle: "Ladrang Court Masterwork",
            gonganBeatCount: 32,
            gongAgengBeats1Based: [32],
            kenongBeats1Based: [8, 16, 24, 32],
            kempulBeats1Based: [12, 20, 28], // 第 4 拍 Wela 静默敬畏 Gong Ageng 余振
            kethukBeats1Based: [2, 6, 10, 14, 18, 22, 26, 30]
        )
    ]

    // MARK: - 3. 津巴布韦绍纳族 48 脉冲 Mbira Dzavadzimu (Kushaura & Kutsinhira) 编织器

    /// 生成津巴布韦绍纳族经典 48 脉冲四乐句拇指琴双琴互锁织体（`Nhemamusasa` 或 `Nyamaropa`：`Kutsinhira` 以 1 脉冲滞后及三度上方音程穿插于 `Kushaura` 之中，激发出高音区涌现幻听旋律线）
    public static func buildShonaMbira48PulseCycle(isNyamaropaMode: Bool = false) -> ShonaMbira48PulseWeave {
        // 四个 12 脉冲和声小节的底层低音根音级进（绍纳四句和声循环：I-III-V / I-IV-VI / II-IV-VI / III-V-VII）
        let fourPhraseRoots: [[Int]] = isNyamaropaMode
            ? [[0, 4, 7], [0, 5, 9], [1, 5, 8], [2, 6, 9]]
            : [[0, 3, 7], [2, 5, 9], [1, 4, 8], [3, 6, 10]]

        var kushaura = Array(repeating: 0, count: 48)
        var kutsinhira = Array(repeating: 0, count: 48)

        for phrase in 0..<4 {
            let triad = fourPhraseRoots[phrase]
            let base = phrase * 12
            for p in 0..<12 {
                // Kushaura 按低-中-高三连音琶音展开
                let tier = p % 3
                let octaveLift = (p >= 6 && tier == 2) ? 3 : 0
                kushaura[base + p] = triad[tier] + octaveLift
            }
        }

        // Kutsinhira 滞后 1 个微脉冲切入并叠置上方三度 (+2 七声音级)，形成璀璨的 48 脉冲非洲复调水晶网
        for idx in 0..<48 {
            let srcIdx = (idx + 47) % 48
            kutsinhira[idx] = kushaura[srcIdx] + 2
        }

        let hoshoBeats = stride(from: 0, to: 48, by: 3).map { $0 }
        return ShonaMbira48PulseWeave(
            pieceTitle: isNyamaropaMode ? "Nyamaropa Spirit Invocation (48-Pulse)" : "Nhemamusasa Shelter-Cutting Cycle (48-Pulse)",
            kushauraDegrees48: kushaura,
            kutsinhiraDegrees48: kutsinhira,
            hoshoDownbeatPulses: hoshoBeats
        )
    }

    // MARK: - 4. 20 种巴尔干与安纳托利亚奥斯曼 Aksak / Usul 加法节拍图鉴 (AK01 .. AK20)

    /// 20 种权威巴尔干不对称舞曲与土耳其奥斯曼古典 *Usul* 加法节拍目录
    public static let all20AksakAndUsulMeters: [BalkanAnatolianAksakEntry] = [
        BalkanAnatolianAksakEntry(catalogIndex: 1, danceOrUsulTitle: "Paidushko Horo (5/8)", regionTradition: "Bulgaria & North Macedonia", additiveBeatGroupings: [2, 3], choreographyNotes: "Quick-slow limping leap [Short-Long]."),
        BalkanAnatolianAksakEntry(catalogIndex: 2, danceOrUsulTitle: " Turk Aksagi / Tik (5/8)", regionTradition: "Black Sea Pontic & Anatolia", additiveBeatGroupings: [3, 2], choreographyNotes: "Inverted slow-quick [Long-Short] kemence bow lilt."),
        BalkanAnatolianAksakEntry(catalogIndex: 3, danceOrUsulTitle: "Rachenitsa Wedding Dance (7/16)", regionTradition: "Thrace & Shopsko, Bulgaria", additiveBeatGroupings: [2, 2, 3], choreographyNotes: "Two nimble steps crowned by an elongated 3-pulse squat-kick."),
        BalkanAnatolianAksakEntry(catalogIndex: 4, danceOrUsulTitle: "Lesnoto / Kalamatianos (7/8)", regionTradition: "Greece & North Macedonia", additiveBeatGroupings: [3, 2, 2], choreographyNotes: "Dignified Pan-Hellenic circle dance leading with the 3-pulse thesis."),
        BalkanAnatolianAksakEntry(catalogIndex: 5, danceOrUsulTitle: "Devri Hindi Ottoman Usul (7/8)", regionTradition: "Istanbul Classical Makam", additiveBeatGroupings: [2, 3, 2], choreographyNotes: "Arch-symmetric [Short-Long-Short] Sufi devotional meter."),
        BalkanAnatolianAksakEntry(catalogIndex: 6, danceOrUsulTitle: "Karsilama / Dokuz Sekizlik (9/8)", regionTradition: "Thrace, Edirne & Smyrna", additiveBeatGroupings: [2, 2, 2, 3], choreographyNotes: "Canonical Turkish Aksak ('limping') face-to-face dance."),
        BalkanAnatolianAksakEntry(catalogIndex: 7, danceOrUsulTitle: "Zeybek Eagle Dance (9/4)", regionTradition: "Aegean Western Anatolia", additiveBeatGroupings: [3, 2, 2, 2], choreographyNotes: "Monumental slow heroic 9-beat meter opening on the 3-unit Dum stroke."),
        BalkanAnatolianAksakEntry(catalogIndex: 8, danceOrUsulTitle: "Daychovo Horo (9/16)", regionTradition: "Danubian Northern Bulgaria", additiveBeatGroupings: [2, 2, 3, 2], choreographyNotes: "Places the elongated 3-pulse lift on the third beat before a quick pickup."),
        BalkanAnatolianAksakEntry(catalogIndex: 9, danceOrUsulTitle: "Curcuna Usul (10/16)", regionTradition: "Ottoman Urban Fasil & Armenia", additiveBeatGroupings: [3, 2, 2, 3], choreographyNotes: "Mirror-palindromic 10-pulse frame [Long-Short-Short-Long]."),
        BalkanAnatolianAksakEntry(catalogIndex: 10, danceOrUsulTitle: "Kopanitsa / Gankino Horo (11/16)", regionTradition: "Western Bulgaria", additiveBeatGroupings: [2, 2, 3, 2, 2], choreographyNotes: "Symmetric five-beat keystone arch centering the 3-pulse leap squarely in the middle!"),
        BalkanAnatolianAksakEntry(catalogIndex: 11, danceOrUsulTitle: "Krivo Plovdivsko Horo (13/16)", regionTradition: "Plovdiv Thrace, Bulgaria", additiveBeatGroupings: [2, 2, 2, 3, 2, 2], choreographyNotes: "Virtuosic 13-pulse clarinet & kaval crooked dance."),
        BalkanAnatolianAksakEntry(catalogIndex: 12, danceOrUsulTitle: "Postupano Macedonian (13/16)", regionTradition: "Vardar Macedonia", additiveBeatGroupings: [3, 2, 2, 2, 2, 2], choreographyNotes: "Long initial tapan bass drum strike followed by five rapid duple steps."),
        BalkanAnatolianAksakEntry(catalogIndex: 13, danceOrUsulTitle: "Bucimis Thracian Line (15/16)", regionTradition: "Southern Bulgaria", additiveBeatGroupings: [2, 2, 2, 2, 3, 2, 2], choreographyNotes: "Seven-beat 15/16 endurance dance with single asymmetric 3-unit breath."),
        BalkanAnatolianAksakEntry(catalogIndex: 14, danceOrUsulTitle: "Jove Malaj Mome (18/16)", regionTradition: "Pirin & Shopsko, Bulgaria", additiveBeatGroupings: [2, 2, 3, 2, 2, 2, 3, 2], choreographyNotes: "Compound 7 + 11 = 18/16 (Rachenitsa fused seamlessly with Kopanitsa!)."),
        BalkanAnatolianAksakEntry(catalogIndex: 15, danceOrUsulTitle: "Sedi Donka Compound (25/16)", regionTradition: "Eastern Bulgaria Wedding Brass", additiveBeatGroupings: [3, 2, 2, 3, 2, 2, 2, 2, 3, 2, 2], choreographyNotes: "7 + 7 + 11 = 25/16 Asymmetric macro-phrase."),
        BalkanAnatolianAksakEntry(catalogIndex: 16, danceOrUsulTitle: "Aksak Semai Ottoman Court (10/8)", regionTradition: "Topkapi Classical Repertoire", additiveBeatGroupings: [3, 2, 3, 2], choreographyNotes: "Instrumental Samai finale meter alternating two quintuple halves."),
        BalkanAnatolianAksakEntry(catalogIndex: 17, danceOrUsulTitle: "Frenkcin Franco-Ottoman (12/8)", regionTradition: "16th-Century Istanbul", additiveBeatGroupings: [3, 3, 2, 2, 2], choreographyNotes: "Transitions from ternary hemiola into three duple marches within one bar."),
        BalkanAnatolianAksakEntry(catalogIndex: 18, danceOrUsulTitle: "Nim Sofyan & Devri Kebir (14/8)", regionTradition: "Mevlevi Whirling Ceremony", additiveBeatGroupings: [3, 2, 2, 3, 2, 2], choreographyNotes: "Double-arch 14-beat mystical cycle."),
        BalkanAnatolianAksakEntry(catalogIndex: 19, danceOrUsulTitle: "Berefsan Classical Usul (16/8)", regionTradition: "Ottoman Chamber Ney & Tanbur", additiveBeatGroupings: [3, 3, 2, 2, 3, 3], choreographyNotes: "Palindromic 16-pulse frame avoiding ordinary 4x4 symmetry."),
        BalkanAnatolianAksakEntry(catalogIndex: 20, danceOrUsulTitle: "Hafif 32-Pulse Grand Usul", regionTradition: "17th-Century Cantemir Notation", additiveBeatGroupings: [4, 4, 4, 4, 3, 3, 2, 2, 3, 3], choreographyNotes: "Opens in stately quaternary poise before accelerating into Aksak asymmetries.")
    ]

    // MARK: - 5. Conlon Nancarrow 无理数速度卡农时空汇聚视界求解器

    /// 为一组不可通约的无理数速度乘数声部（如 `[("1 (Anchor)", 1.0), ("√2", sqrt(2)), ("φ (Golden)", 1.6180339887), ("e", M_E), ("π", Double.pi)]`）精确反解各自在时间轴上的切入时刻 $t_{\text{entry}, i}$，使得所有无理速度转子在 `convergenceHorizonSeconds` 这一微秒瞬间发生完美天体连珠式同步撞击！
    public static func solveNancarrowIrrationalConvergenceCanon(
        canonTitle: String = "Nancarrow Study #33/40 Irrational Horizon",
        baseAnchorTempoBpm: Double = 72.0,
        convergenceHorizonSeconds: Double = 24.0,
        voiceSpecs: [(symbolLabel: String, irrationalRatio: Double)] = [
            ("1 (Unit)", 1.0),
            ("√2 (Pythagoras)", 2.0.squareRoot()),
            ("φ (Golden)", 1.618033988749895),
            ("e (Euler)", 2.718281828459045),
            ("π (Archimedes)", Double.pi)
        ]
    ) -> IrrationalTempoCanonPlan {
        let safeBaseBpm = min(max(baseAnchorTempoBpm.isFinite ? baseAnchorTempoBpm : 72.0, 20.0), 240.0)
        let horizon = min(max(convergenceHorizonSeconds.isFinite ? convergenceHorizonSeconds : 24.0, 4.0), 300.0)
        let postTail = horizon + 6.0

        var trajectories: [IrrationalTempoCanonPlan.VoiceTrajectory] = []
        trajectories.reserveCapacity(voiceSpecs.count)
        var allPreHorizonOnsets: [(voice: Int, time: Double)] = []

        for (vIdx, spec) in voiceSpecs.enumerated() {
            let mult = min(max(spec.irrationalRatio.isFinite ? spec.irrationalRatio : 1.0, 0.25), 8.0)
            let bpm = safeBaseBpm * mult
            let beatPeriodSec = 60.0 / bpm

            // 选择整数拍数 K_i = max(1, floor(horizon / beatPeriodSec))，使得起奏点 t_entry = horizon - K_i * beatPeriodSec >= 0.0！
            let kBeats = max(1, Int(Foundation.floor(horizon / beatPeriodSec)))
            let entrySec = max(0.0, horizon - Double(kBeats) * beatPeriodSec)

            var timestamps: [Double] = []
            timestamps.reserveCapacity(32)
            var step = 0
            while timestamps.count < 32 {
                let t = entrySec + Double(step) * beatPeriodSec
                if t > postTail { break }
                timestamps.append(t)
                if t < horizon - 0.002 {
                    allPreHorizonOnsets.append((vIdx, t))
                }
                step += 1
            }
            // 确保精确汇聚点包含在采样列表内（若前 32 拍未覆盖到 horizon 则将最后一个槽位替换为精确汇聚奇点以便可视化校验）
            if !timestamps.contains(where: { abs($0 - horizon) < 1.0e-6 }) {
                if timestamps.count == 32 {
                    timestamps[31] = horizon
                } else {
                    timestamps.append(horizon)
                }
            }

            trajectories.append(
                IrrationalTempoCanonPlan.VoiceTrajectory(
                    voiceIndex: vIdx,
                    ratioSymbolLabel: spec.symbolLabel,
                    irrationalMultiplier: mult,
                    effectiveTempoBpm: bpm,
                    preConvergenceBeats: kBeats,
                    entryStartTimeSeconds: entrySec,
                    sampleOnsetTimestampsSec: timestamps
                )
            )
        }

        // 统计汇聚视界前不同无理速度声部之间间距小于 5.0 ms 的丢番图准重合闪烁次数
        allPreHorizonOnsets.sort { $0.time < $1.time }
        var nearHits = 0
        if allPreHorizonOnsets.count >= 2 {
            for i in 0..<(allPreHorizonOnsets.count - 1) {
                let a = allPreHorizonOnsets[i]
                let b = allPreHorizonOnsets[i + 1]
                if a.voice != b.voice && (b.time - a.time) <= 0.005 {
                    nearHits += 1
                }
            }
        }

        return IrrationalTempoCanonPlan(
            canonTitle: canonTitle,
            convergenceHorizonSeconds: horizon,
            voiceTrajectories: trajectories,
            nearCoincidenceCountBeforeHorizon: nearHits
        )
    }
}
