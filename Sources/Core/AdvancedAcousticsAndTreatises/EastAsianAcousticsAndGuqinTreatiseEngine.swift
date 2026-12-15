import Foundation

/// 【职责说明】：标识东亚历史律学算法体系（《管子》三分损益十二律、朱载堉 1584 年新法密率十二平均律、京房六十律螺旋、蔡元定十八律）。
/// 【设计模式】：律学求解算法策略枚举（Historical Pitch-Pipe Algorithm Strategy）。
/// 【设计原则】：遵循开闭原则（OCP），所有枚举值均采用纯英文工程名称以满足零中文界面泄漏门禁。
public enum EastAsianPitchPipeSystem: String, CaseIterable, Identifiable, Sendable {
    /// 《管子·地员篇》与《吕氏春秋》三分损益十二律
    case sanfenSunyiTwelveLu = "Sanfen Sunyi 12-Lu (Guanzi)"
    /// 朱载堉《律学新说》(1584) 新法密率等比数列 2^(k/12)
    case zhuZaiyu1584EqualLu = "Zhu Zaiyu 1584 Equal 12-Lu"
    /// 汉代京房六十律五度相生螺旋前十二律（含仲吕回黄钟微差校准）
    case jingFangSixtyLuProjection = "Jing Fang 60-Lu Comma Spiral"
    /// 宋代蔡元定《律吕新书》十八律旋宫变律体系
    case caiYuandingEighteenLu = "Cai Yuanding 18-Lu Modulatory"

    /// 唯一稳定标识符
    public var id: String { rawValue }
}

/// 【职责说明】：描述东亚十二律单支竹/铜律管的管长（寸/毫米）、内径、末端修正声长、频率比、音分值与相对十二平均律偏差。
/// 【设计模式】：律管声学计量值对象（Immutable Pitch-Pipe Entry）。
/// 【设计原则】：遵循值类型不可变性原则，确保声学管长与频率换算精确可复现。
public struct PitchPipeLuMeasurement: Identifiable, Sendable {
    /// 律序索引（0..11，0 = Huangzhong 黄钟）
    public let id: Int
    /// 十二律英文标准音译名
    public let luName: String
    /// 阴阳律吕属性（Yang Lu 或 Yin Lv）
    public let polarityLabel: String
    /// 理论管长比例（以黄钟 1.0 为基准，采用朱载堉径围递减或定径法）
    public let normalizedPipeLength: Double
    /// 对应现代毫米管长（黄钟基准 228.6 mm = 汉尺九寸）
    public let physicalLengthMm: Double
    /// 考虑管口端校正（0.61 * r）后的实际开口端声学有效管长（mm）
    public let acousticEffectiveLengthMm: Double
    /// 相对黄钟基准的纯频率比（1.0 .. 2.0）
    public let frequencyRatio: Double
    /// 相对黄钟基准的音分值（0.0 .. 1200.0）
    public let centsFromHuangzhong: Double
    /// 相对 12-TET 等程音律的偏差（音分）
    public let deviationFrom12TetCents: Double
    /// 相对黄钟基准频率（如 261.6256 Hz）的发声频率（Hz）
    public let speakingFrequencyHz: Double

    /// 构造单支十二律管声学计量结果
    public init(
        id: Int,
        luName: String,
        polarityLabel: String,
        normalizedPipeLength: Double,
        physicalLengthMm: Double,
        acousticEffectiveLengthMm: Double,
        frequencyRatio: Double,
        centsFromHuangzhong: Double,
        deviationFrom12TetCents: Double,
        speakingFrequencyHz: Double
    ) {
        self.id = id
        self.luName = luName
        self.polarityLabel = polarityLabel
        self.normalizedPipeLength = normalizedPipeLength
        self.physicalLengthMm = physicalLengthMm
        self.acousticEffectiveLengthMm = acousticEffectiveLengthMm
        self.frequencyRatio = frequencyRatio
        self.centsFromHuangzhong = centsFromHuangzhong
        self.deviationFrom12TetCents = deviationFrom12TetCents
        self.speakingFrequencyHz = speakingFrequencyHz
    }
}

/// 【职责说明】：描述古琴十三个螺钿徽位（1 徽至 13 徽）的精确几何弦长分数、泛音（Fan-Yin）纯律倍频阶次与按音（An-Yin）丝弦张力偏音计量。
/// 【设计模式】：古琴徽位声学节点值对象（Guqin Hui Harmonic Node Record）。
/// 【设计原则】：保持纯物理数学结构，严禁混入视图状态。
public struct GuqinHuiHarmonicNode: Identifiable, Sendable {
    /// 徽位序号（1..13，从岳山至龙龈方向）
    public let id: Int
    /// 英文徽位标记（如 "Hui 7 (Center)"）
    public let huiLabel: String
    /// 距岳山（右端琴桥）的归一化弦长位置（1/8 .. 7/8）
    public let positionFractionFromYueshan: Double
    /// 有效弦长 1120 mm 下的物理毫米坐标
    public let positionMmFromYueshan: Double
    /// 纯律泛音分数字符串（如 "1/2", "1/3", "2/5"）
    public let nodeRatioLabel: String
    /// 触发的最低泛音谐波阶次（2, 3, 4, 5, 6, 8）
    public let excitedHarmonicOrder: Int
    /// 泛音（Fan-Yin）相对空弦基频的音分偏移（折回单八度 0..1200）
    public let fanyinPitchClassCents: Double
    /// 按音（An-Yin）按压该徽位时的理论八度折回音分（0..1200）
    public let anyinStoppedCents: Double
    /// 丝弦（Silk）因弯曲刚度与按压下陷产生的微升音分修正（cents）
    public let silkStringPressStretchCents: Double
    /// 泛音节点处丝弦粘弹性衰减时间常数（秒）
    public let fanyinDecayTimeSec: Double

    /// 构造古琴单徽位声学节点记录
    public init(
        id: Int,
        huiLabel: String,
        positionFractionFromYueshan: Double,
        positionMmFromYueshan: Double,
        nodeRatioLabel: String,
        excitedHarmonicOrder: Int,
        fanyinPitchClassCents: Double,
        anyinStoppedCents: Double,
        silkStringPressStretchCents: Double,
        fanyinDecayTimeSec: Double
    ) {
        self.id = id
        self.huiLabel = huiLabel
        self.positionFractionFromYueshan = positionFractionFromYueshan
        self.positionMmFromYueshan = positionMmFromYueshan
        self.nodeRatioLabel = nodeRatioLabel
        self.excitedHarmonicOrder = excitedHarmonicOrder
        self.fanyinPitchClassCents = fanyinPitchClassCents
        self.anyinStoppedCents = anyinStoppedCents
        self.silkStringPressStretchCents = silkStringPressStretchCents
        self.fanyinDecayTimeSec = fanyinDecayTimeSec
    }
}

/// 【职责说明】：描述日本雅乐十七管笙（Gagaku Shō）十一组传统合竹（Aitake）和声簇的发声竹管集合、五度堆叠密度与感觉粗糙度指标。
/// 【设计模式】：雅乐合竹声簇值对象（Gagaku Sho Aitake Cluster Record）。
/// 【设计原则】：遵循单一职责原则（SRP），将历史管位定义与频谱声学分析解耦。
public struct GagakuShoAitakeCluster: Identifiable, Sendable {
    /// 合竹标准编号（SHO-01 .. SHO-11）
    public let id: String
    /// 合竹英文罗马音名（如 "Otsu", "Kotsu", "Ichi"）
    public let aitakeName: String
    /// 构成该合竹的竹管名称数组（5 至 6 管齐鸣）
    public let activePipeNames: [String]
    /// 对应 12 半音音级偏移数组（以 A4 = 430 Hz 雅乐基准推算）
    public let semitoneOffsetsFromA4: [Int]
    /// 纯五度音程对数目（衡量雅乐“天光”空灵共鸣度）
    public let pureFifthPairCount: Int
    /// 大二度簇叠对数目（产生标志性高频微光拍频）
    public let majorSecondClusterPairs: Int
    /// 基于自由簧片频谱计算的合竹总感觉粗糙度（0..5）
    public let spectralShimmerRoughness: Double
    /// 雅乐调式适用说明（纯英文）
    public let modalUsageNote: String

    /// 构造雅乐笙合竹和声簇记录
    public init(
        id: String,
        aitakeName: String,
        activePipeNames: [String],
        semitoneOffsetsFromA4: [Int],
        pureFifthPairCount: Int,
        majorSecondClusterPairs: Int,
        spectralShimmerRoughness: Double,
        modalUsageNote: String
    ) {
        self.id = id
        self.aitakeName = aitakeName
        self.activePipeNames = activePipeNames
        self.semitoneOffsetsFromA4 = semitoneOffsetsFromA4
        self.pureFifthPairCount = pureFifthPairCount
        self.majorSecondClusterPairs = majorSecondClusterPairs
        self.spectralShimmerRoughness = spectralShimmerRoughness
        self.modalUsageNote = modalUsageNote
    }
}

/// 【职责说明】：汇总曾侯乙合瓦形双音编钟（Bianzhong）正鼓音（Sui）与侧鼓音（Gu）的椭圆薄壳模态分裂及日本梵钟（Bonshō）拍频（Uneri）冶金分析结果。
/// 【设计模式】：青铜礼乐双音与拍频求解快照（Bianzhong & Bonsho Bronze Acoustics Report）。
/// 【设计原则】：保持纯不可变输出结构体，供天文台可视化与单元测试直接断言。
public struct BronzeBianzhongAndBonshoReport: Sendable {
    /// 编钟长轴与短轴之比（典型合瓦截面 1.32 .. 1.65）
    public let almondAspectRatio: Double
    /// 锡青铜含锡质量百分比（《考工记》六齐钟鼎之齐约 16.7% .. 21%）
    public let tinAlloyPercent: Double
    /// 钟枚（Mei 乳钉）附加质量比（0.0 .. 0.14，抑制高频杂波并微调侧鼓音）
    public let meiNippleMassRatio: Double
    /// 正鼓音（Sui，沿短轴敲击）基频（Hz）
    public let suiFundamentalHz: Double
    /// 侧鼓音（Gu，沿 45° 偏角敲击）基频（Hz）
    public let guFundamentalHz: Double
    /// 侧鼓音相对正鼓音的音程分裂（音分，曾侯乙大三度 ~386c 或小三度 ~316c）
    public let suiToGuIntervalCents: Double
    /// 判定双音音程类型（"Minor Third (Xiao-San-Du)", "Major Third (Da-San-Du)" 等）
    public let dualToneIntervalClassification: String
    /// 钟枚对高阶杂音模态的衰减抑制分贝（dB）
    public let meiHighModeDampingDb: Double
    /// 梵钟（Bonshō）微椭圆偏心产生的慢拍频 Uneri（Hz，典型 0.4 .. 2.2 Hz）
    public let bonshoUneriBeatHz: Double
    /// 青铜声学阻尼时间 RT60（秒）
    public let bronzeDecayRt60Sec: Double

    /// 构造青铜编钟与梵钟声学分析报告
    public init(
        almondAspectRatio: Double,
        tinAlloyPercent: Double,
        meiNippleMassRatio: Double,
        suiFundamentalHz: Double,
        guFundamentalHz: Double,
        suiToGuIntervalCents: Double,
        dualToneIntervalClassification: String,
        meiHighModeDampingDb: Double,
        bonshoUneriBeatHz: Double,
        bronzeDecayRt60Sec: Double
    ) {
        self.almondAspectRatio = almondAspectRatio
        self.tinAlloyPercent = tinAlloyPercent
        self.meiNippleMassRatio = meiNippleMassRatio
        self.suiFundamentalHz = suiFundamentalHz
        self.guFundamentalHz = guFundamentalHz
        self.suiToGuIntervalCents = suiToGuIntervalCents
        self.dualToneIntervalClassification = dualToneIntervalClassification
        self.meiHighModeDampingDb = meiHighModeDampingDb
        self.bonshoUneriBeatHz = bonshoUneriBeatHz
        self.bronzeDecayRt60Sec = bronzeDecayRt60Sec
    }
}

/// 【职责说明】：提供东亚传统律学与礼乐声学四大核心求解器：十二律管长与仲吕回黄钟音差引擎、古琴十三徽泛音/丝弦按音物理引擎、日本雅乐十七管笙十一合竹集群分析仪、以及曾侯乙双音编钟与梵钟拍频冶金引擎。
/// 【设计模式】：东亚礼乐声学求解门面（East Asian Organology & Pitch-Pipe Facade）。
/// 【设计原则】：遵循单一职责原则（SRP）与无状态确定性数值计算规范，全部算法基于公开历史文献与连续介质声学公式。
public enum EastAsianAcousticsAndGuqinTreatiseEngine {
    /// 传统十二律标准音译名表（按半音序 0..11）
    public static let twelveLuCanonicalNames: [(name: String, polarity: String)] = [
        ("Huangzhong", "Yang Lu"),
        ("Dalu", "Yin Lv"),
        ("Taicu", "Yang Lu"),
        ("Jiazhong", "Yin Lv"),
        ("Guxian", "Yang Lu"),
        ("Zhonglu", "Yin Lv"),
        ("Ruibin", "Yang Lu"),
        ("Linzhong", "Yin Lv"),
        ("Yize", "Yang Lu"),
        ("Nanlu", "Yin Lv"),
        ("Wuyi", "Yang Lu"),
        ("Yingzhong", "Yin Lv")
    ]

    /// 求解指定历史东亚律学体系的十二律管长、端校正声学长度、音分与相对 12-TET 偏差
    public static func computeTwelveLuPitchPipes(
        system: EastAsianPitchPipeSystem,
        huangzhongBaseHz: Double = 261.6256,
        pipeInnerDiameterMm: Double = 8.4
    ) -> (pipes: [PitchPipeLuMeasurement], zhongluReturnCommaCents: Double) {
        let baseLengthMm = 228.6
        let radiusMm = max(2.0, pipeInnerDiameterMm * 0.5)
        let endCorrectionMm = 0.61 * radiusMm * 2.0

        // 先计算十二律相对黄钟频率比
        var ratios = [Double](repeating: 1.0, count: 12)
        let pythagoreanStepOrder = [0, 7, 2, 9, 4, 11, 6, 1, 8, 3, 10, 5]

        switch system {
        case .sanfenSunyiTwelveLu:
            var current = 1.0
            for idx in 0..<12 {
                let semitone = pythagoreanStepOrder[idx]
                ratios[semitone] = current
                current *= 1.5
                if current >= 2.0 {
                    current *= 0.5
                }
            }
        case .zhuZaiyu1584EqualLu:
            for k in 0..<12 {
                ratios[k] = pow(2.0, Double(k) / 12.0)
            }
        case .jingFangSixtyLuProjection:
            // 京房第 53 律色育（53-EDO 近似）与第 12 步仲吕微调映射
            let comma53 = pow(3.0 / 2.0, 53.0) / pow(2.0, 31.0)
            let perFifthTrim = pow(comma53, -1.0 / 53.0)
            var current = 1.0
            for idx in 0..<12 {
                let semitone = pythagoreanStepOrder[idx]
                ratios[semitone] = current
                current *= 1.5 * perFifthTrim
                if current >= 2.0 {
                    current *= 0.5
                }
            }
        case .caiYuandingEighteenLu:
            // 蔡元定十八律在传统十二律基础上对前六变律采用清黄钟微抬 1/4 毕达哥拉斯音差平滑
            let pythComma = pow(1.5, 12.0) / 128.0
            let smoothShift = pow(pythComma, -0.25 / 12.0)
            var current = 1.0
            for idx in 0..<12 {
                let semitone = pythagoreanStepOrder[idx]
                ratios[semitone] = current * pow(smoothShift, Double(idx))
                current *= 1.5
                if current >= 2.0 {
                    current *= 0.5
                }
            }
        }

        var measurements: [PitchPipeLuMeasurement] = []
        measurements.reserveCapacity(12)
        for k in 0..<12 {
            let ratio = ratios[k]
            let cents = 1200.0 * log2(max(1e-6, ratio))
            let tetCents = Double(k) * 100.0
            let dev = cents - tetCents
            // 朱载堉采用管径按 2^(k/24) 递减以消除端校正失真；传统定径法则直接按 1/ratio 裁剪
            let normLen: Double
            let effLenMm: Double
            if system == .zhuZaiyu1584EqualLu {
                normLen = 1.0 / ratio
                let scaledRadius = radiusMm / sqrt(ratio)
                effLenMm = baseLengthMm * normLen + 1.22 * scaledRadius
            } else {
                normLen = 1.0 / ratio
                effLenMm = baseLengthMm * normLen + endCorrectionMm
            }
            let meta = twelveLuCanonicalNames[k]
            measurements.append(
                PitchPipeLuMeasurement(
                    id: k,
                    luName: meta.name,
                    polarityLabel: meta.polarity,
                    normalizedPipeLength: normLen,
                    physicalLengthMm: baseLengthMm * normLen,
                    acousticEffectiveLengthMm: effLenMm,
                    frequencyRatio: ratio,
                    centsFromHuangzhong: cents,
                    deviationFrom12TetCents: dev,
                    speakingFrequencyHz: huangzhongBaseHz * ratio
                )
            )
        }

        // 仲吕（k=5）上生回黄钟的闭合误差（毕达哥拉斯音差 = +23.46001 cents；朱载堉密率 = 0.00000 cents）
        let zhongluReturnRatio = (ratios[5] * 1.5) / 2.0
        let returnCommaCents: Double
        if system == .zhuZaiyu1584EqualLu {
            returnCommaCents = 0.0
        } else {
            returnCommaCents = 1200.0 * log2(max(1e-6, zhongluReturnRatio))
        }
        return (measurements, returnCommaCents)
    }

    /// 求解古琴十三徽泛音（Fan-Yin）纯律节点与按音（An-Yin）丝弦张力偏音分布
    public static func analyzeGuqinThirteenHui(
        effectiveStringLengthMm: Double = 1120.0,
        openStringHz: Double = 110.0,
        isSilkString: Bool = true
    ) -> [GuqinHuiHarmonicNode] {
        // 历史古琴十三徽严格按简单整数比分布（关于七徽 1/2 完美对称）
        let huiTable: [(hui: Int, num: Int, den: Int, harmonic: Int, title: String)] = [
            (1, 1, 8, 8, "Hui 1 (1/8 Node)"),
            (2, 1, 6, 6, "Hui 2 (1/6 Node)"),
            (3, 1, 5, 5, "Hui 3 (1/5 Node)"),
            (4, 1, 4, 4, "Hui 4 (1/4 Node)"),
            (5, 1, 3, 3, "Hui 5 (1/3 Node)"),
            (6, 2, 5, 5, "Hui 6 (2/5 Node)"),
            (7, 1, 2, 2, "Hui 7 (Center 1/2)"),
            (8, 3, 5, 5, "Hui 8 (3/5 Node)"),
            (9, 2, 3, 3, "Hui 9 (2/3 Node)"),
            (10, 3, 4, 4, "Hui 10 (3/4 Node)"),
            (11, 4, 5, 5, "Hui 11 (4/5 Node)"),
            (12, 5, 6, 6, "Hui 12 (5/6 Node)"),
            (13, 7, 8, 8, "Hui 13 (7/8 Node)")
        ]

        let stiffnessFactor = isSilkString ? 0.00028 : 0.00009
        let baseDecay = isSilkString ? 3.8 : 7.2
        var nodes: [GuqinHuiHarmonicNode] = []
        nodes.reserveCapacity(13)

        for item in huiTable {
            let frac = Double(item.num) / Double(item.den)
            let posMm = effectiveStringLengthMm * frac
            // 泛音基频为 openStringHz * harmonic，折回单八度
            let harmRatio = Double(item.harmonic)
            let rawFanyinCents = 1200.0 * log2(harmRatio)
            let fanyinOctaveCents = rawFanyinCents.truncatingRemainder(dividingBy: 1200.0)

            // 按音有效发音段为龙龈到徽位（1 - frac），对应频率比 = 1 / (1 - frac)
            let soundingFraction = max(0.08, 1.0 - frac)
            let anyinRatio = 1.0 / soundingFraction
            let anyinOctaveCents = (1200.0 * log2(anyinRatio)).truncatingRemainder(dividingBy: 1200.0)

            // 按弦下压弦距约 2.8 mm，中段下压弹性伸长最柔和，两端高张力区略微偏高
            let pressClearanceMm = 2.8
            let stretchStrain = 0.5 * (pressClearanceMm * pressClearanceMm) / max(1000.0, effectiveStringLengthMm * effectiveStringLengthMm * frac * soundingFraction)
            let pressStretchCents = min(28.0, stretchStrain * (isSilkString ? 220000.0 : 120000.0))

            // 泛音高阶粘弹性衰减随谐波阶次平方衰减
            let orderSq = Double(item.harmonic * item.harmonic)
            let decaySec = baseDecay / (1.0 + 0.085 * orderSq + stiffnessFactor * openStringHz * orderSq * 0.04)

            nodes.append(
                GuqinHuiHarmonicNode(
                    id: item.hui,
                    huiLabel: item.title,
                    positionFractionFromYueshan: frac,
                    positionMmFromYueshan: posMm,
                    nodeRatioLabel: "\(item.num)/\(item.den)",
                    excitedHarmonicOrder: item.harmonic,
                    fanyinPitchClassCents: fanyinOctaveCents,
                    anyinStoppedCents: anyinOctaveCents,
                    silkStringPressStretchCents: pressStretchCents,
                    fanyinDecayTimeSec: decaySec
                )
            )
        }
        return nodes
    }

    /// 雅乐十七管笙十一组传统合竹（Aitake）和声簇全集及频谱微光分析
    public static func compileAll11GagakuShoAitakeClusters(
        referenceA4Hz: Double = 430.0
    ) -> [GagakuShoAitakeCluster] {
        // 笙 15 支发音竹管对应半音偏移（以 A4=0 为基准）
        let pipePitchMap: [String: Int] = [
            "Sen": -9, "Ju": -7, "Ge": -5, "Otsu": -3, "Ku": -2,
            "Kotsu": 0, "Ichi": 2, "Bo": 3, "Boku": 4, "Gyoku": 5,
            "Bi": 7, "Hachi": 9, "Shichi": 10, "Kyo": 11, "Jo": 12
        ]

        let rawClusters: [(id: String, name: String, pipes: [String], usage: String)] = [
            ("SHO-01", "Otsu", ["Otsu", "Ge", "Kotsu", "Ichi", "Bi", "Hachi"], "Hyujo (E) and Oshikicho tonic luminous pillar."),
            ("SHO-02", "Kotsu", ["Kotsu", "Ge", "Ichi", "Bi", "Hachi", "Jo"], "Primary A-rooted pentatonic halo in Etenraku."),
            ("SHO-03", "Ichi", ["Ichi", "Kotsu", "Boku", "Bi", "Hachi", "Jo"], "B-rooted suspended fifth shimmer for Sojo cadences."),
            ("SHO-04", "Ku", ["Ku", "Ge", "Ichi", "Bi", "Hachi"], "G-rooted Ichikotsucho opening celestial cluster."),
            ("SHO-05", "Bo", ["Bo", "Ku", "Ichi", "Gyoku", "Bi", "Shichi"], "D-minor inflected Taishikicho passing cluster."),
            ("SHO-06", "Ge", ["Ge", "Kotsu", "Ichi", "Boku", "Bi", "Hachi"], "E-rooted Hyujo dominant-like upper cloud."),
            ("SHO-07", "Ju", ["Ju", "Ge", "Kotsu", "Ichi", "Bi", "Hachi"], "D-rooted Ichikotsucho resonant foundation."),
            ("SHO-08", "Bi", ["Bi", "Kotsu", "Ichi", "Boku", "Hachi", "Jo"], "E5 upper-register floating overtone canopy."),
            ("SHO-09", "Gyoku", ["Gyoku", "Kotsu", "Ichi", "Bi", "Hachi"], "F# bright transitional cluster in Banshikicho."),
            ("SHO-10", "Boku", ["Boku", "Ge", "Kotsu", "Ichi", "Bi", "Jo"], "C# modal pivot linking Ichikotsucho and Hyujo."),
            ("SHO-11", "Sen", ["Sen", "Ju", "Ge", "Kotsu", "Bi"], "Low C-anchored archaic ceremonial drone chord.")
        ]

        return rawClusters.map { item in
            let offsets = item.pipes.compactMap { pipePitchMap[$0] }.sorted()
            var fifthPairs = 0
            var majorSecondPairs = 0
            var roughness = 0.0

            for i in 0..<offsets.count {
                for j in (i + 1)..<offsets.count {
                    let diff = abs(offsets[j] - offsets[i]) % 12
                    if diff == 7 || diff == 5 {
                        fifthPairs += 1
                    }
                    if diff == 2 || diff == 10 {
                        majorSecondPairs += 1
                    }
                    let f1 = referenceA4Hz * pow(2.0, Double(offsets[i]) / 12.0)
                    let f2 = referenceA4Hz * pow(2.0, Double(offsets[j]) / 12.0)
                    let fMin = min(f1, f2)
                    let fDiff = abs(f2 - f1)
                    let s = 0.24 / (0.0207 * fMin + 18.96)
                    let d = exp(-3.5 * s * fDiff) - exp(-5.75 * s * fDiff)
                    roughness += max(0.0, d)
                }
            }

            return GagakuShoAitakeCluster(
                id: item.id,
                aitakeName: item.name,
                activePipeNames: item.pipes,
                semitoneOffsetsFromA4: offsets,
                pureFifthPairCount: fifthPairs,
                majorSecondClusterPairs: majorSecondPairs,
                spectralShimmerRoughness: roughness,
                modalUsageNote: item.usage
            )
        }
    }

    /// 求解曾侯乙合瓦形双音编钟（正鼓音 Sui 与侧鼓音 Gu 分裂）与日本梵钟（Bonshō）拍频冶金特性
    public static func analyzeBianzhongAndBonshoBronze(
        almondAspectRatio: Double,
        tinAlloyPercent: Double = 18.5,
        meiNippleMassRatio: Double = 0.065,
        suiNominalHz: Double = 261.6256
    ) -> BronzeBianzhongAndBonshoReport {
        let aspect = min(1.75, max(1.02, almondAspectRatio))
        let tin = min(24.0, max(10.0, tinAlloyPercent))
        let mei = min(0.15, max(0.0, meiNippleMassRatio))

        // 锡含量影响青铜纵波声速（约 18.5% 锡时为钟鼎之齐最佳弹阻比）
        let alloyVelocityRatio = 1.0 + 0.008 * (tin - 18.5) - 0.0009 * (tin - 18.5) * (tin - 18.5)
        let suiHz = suiNominalHz * alloyVelocityRatio * (1.0 - 0.18 * mei)

        // 合瓦形椭圆截面打破圆柱轴对称性，将退化 (2,0) 模态分裂为正鼓音 (反对称) 与侧鼓音 (对称)
        // aspect ~ 1.38 -> 小三度 (~315 cents)；aspect ~ 1.54 -> 大三度 (~388 cents)
        let rawSplitCents = 825.0 * (aspect - 1.0) - 420.0 * mei
        let splitCents = min(520.0, max(15.0, rawSplitCents))
        let guHz = suiHz * pow(2.0, splitCents / 1200.0)

        let classification: String
        if splitCents < 120.0 {
            classification = "Quasi-Circular Split (< 120 c)"
        } else if splitCents < 260.0 {
            classification = "Major Second Dual-Tone"
        } else if splitCents < 355.0 {
            classification = "Minor Third (Xiao-San-Du)"
        } else if splitCents < 445.0 {
            classification = "Major Third (Da-San-Du)"
        } else {
            classification = "Perfect Fourth Wide Almond"
        }

        // 36 枚钟乳钉（Mei）在钟体上段形成局域质量阻尼，抑制 > 3.5*f0 高阶杂音
        let meiDampingDb = 18.5 * (1.0 - exp(-18.0 * mei))

        // 梵钟（Bonshō）近圆微偏心（取微小残余不对称度）产生慢速 Uneri 拍频
        let bonshoEccentricity = 0.0045 + 0.012 * abs(aspect - 1.42)
        let bonshoBeatHz = max(0.35, min(3.2, suiHz * bonshoEccentricity * 0.42))

        // 高锡青铜（17%..21%）呈现极低内耗，RT60 可达 6..18 秒
        let tinOptimaPenalty = abs(tin - 19.0) * 0.14
        let rt60 = max(2.2, (13.8 - tinOptimaPenalty * 2.5) * (1.0 - 1.2 * mei))

        return BronzeBianzhongAndBonshoReport(
            almondAspectRatio: aspect,
            tinAlloyPercent: tin,
            meiNippleMassRatio: mei,
            suiFundamentalHz: suiHz,
            guFundamentalHz: guHz,
            suiToGuIntervalCents: splitCents,
            dualToneIntervalClassification: classification,
            meiHighModeDampingDb: meiDampingDb,
            bonshoUneriBeatHz: bonshoBeatHz,
            bronzeDecayRt60Sec: rt60
        )
    }
}
