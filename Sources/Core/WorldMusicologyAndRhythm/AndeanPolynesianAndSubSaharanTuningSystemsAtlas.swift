import Foundation

/// 非西方民族声学与音律文化区域枚举。
/// 【职责说明】按地理与音乐学传统划分安第斯高原、撒哈拉以南非洲、波利尼西亚与大洋洲及欧亚草原呼麦体系。
/// 【设计模式】值类型枚举（Value Enum）。
/// 【设计原则】单一职责原则（SRP），用于民族音乐学图谱的清晰分类索引。
public enum EthnomusicologyRegion: String, CaseIterable, Sendable, Equatable, Hashable {
    /// 安第斯高原（玻利维亚、秘鲁、厄瓜多尔）。
    case andeanHighlands = "ANDEAN_HIGHLANDS"
    /// 撒哈拉以南非洲（乌干达、津巴布韦、中非森林、西非）。
    case subSaharanAfrica = "SUB_SAHARAN_AFRICA"
    /// 波利尼西亚与密克罗尼西亚群岛（夏威夷、塔希提、萨摩亚、新西兰）。
    case polynesiaOceania = "POLYNESIA_OCEANIA"
    /// 澳大利亚原住民声学传统（阿纳姆地）。
    case indigenousAustralia = "INDIGENOUS_AUSTRALIA"
    /// 图瓦与蒙古阿尔泰草原喉音泛音传统。
    case centralAsianOvertones = "CENTRAL_ASIAN_OVERTONES"

    /// 返回用户界面可读英文区域名称。
    public var displayName: String {
        switch self {
        case .andeanHighlands: return "Andean Highlands"
        case .subSaharanAfrica: return "Sub-Saharan Africa"
        case .polynesiaOceania: return "Polynesia & Pacific"
        case .indigenousAustralia: return "Arnhem Land Australia"
        case .centralAsianOvertones: return "Tuva & Altai Steppe"
        }
    }
}

/// 民族传统乐器与音律体系规格结构体。
/// 【职责说明】记录乐器名称、文化区域、发声体机制、音阶或等分律特征（如 5-EDO、7-EDO、纯泛音列）、交替互锁织体与声学要点。
/// 【设计模式】不可变值对象（Immutable Value Object）。
/// 【设计原则】开闭原则（OCP），新文化传统与乐器条目可直接追加至静态编目。
public struct TraditionalTuningInstrumentSpec: Sendable, Equatable, Hashable, Identifiable {
    /// 乐器唯一标识符。
    public let id: String
    /// 英文可读名称。
    public let title: String
    /// 所属文化区域。
    public let region: EthnomusicologyRegion
    /// 发声物理分类（纯英文，如 Stopped Bamboo Panpipe）。
    public let acousticClassification: String
    /// 音律结构描述（纯英文，如 Equi-pentatonic 5-EDO 240 cents）。
    public let tuningSystemSummary: String
    /// 音阶各音相对主音的音分偏移数组（一个八度内）。
    public let scaleCentsFromTonic: [Double]
    /// 典型基频范围下限（Hz）。
    public let lowestFrequencyHz: Double
    /// 典型基频范围上限（Hz）。
    public let highestFrequencyHz: Double
    /// 节奏或复音演奏织体特征说明（纯英文）。
    public let ensembleTextureNote: String

    /// 初始化民族传统乐器与音律体系规格。
    public init(
        id: String,
        title: String,
        region: EthnomusicologyRegion,
        acousticClassification: String,
        tuningSystemSummary: String,
        scaleCentsFromTonic: [Double],
        lowestFrequencyHz: Double,
        highestFrequencyHz: Double,
        ensembleTextureNote: String
    ) {
        self.id = id
        self.title = title
        self.region = region
        self.acousticClassification = acousticClassification
        self.tuningSystemSummary = tuningSystemSummary
        self.scaleCentsFromTonic = scaleCentsFromTonic
        self.lowestFrequencyHz = lowestFrequencyHz
        self.highestFrequencyHz = highestFrequencyHz
        self.ensembleTextureNote = ensembleTextureNote
    }
}

/// 闭管排箫（Siku / Zampoña）单管声学尺寸解算结构体。
/// 【职责说明】描述闭口竹管在给定音高、内径与海拔气温下的精确有效长度、末端开口修正及声速。
/// 【设计模式】不可变值对象（Value Object）。
/// 【设计原则】单一职责原则（SRP），将闭管四分之一波长驻波物理公式封装为可读输出。
public struct StoppedPanpipeTubeSpec: Sendable, Equatable {
    /// 所属声部标识（"Ira" 6 管领奏或 "Arka" 7 管应答）。
    public let hocketHalfRole: String
    /// 管序号（1 为最长低音管）。
    public let tubeIndex: Int
    /// 目标基频（Hz）。
    public let targetFrequencyHz: Double
    /// 实际切割内部气柱净长（毫米，已扣除开口端修正 $0.61 r$）。
    public let cutInternalLengthMm: Double
    /// 第一超吹奇次泛音（3 次谐波，十二度）频率（Hz）。
    public let firstOverblowFrequencyHz: Double

    /// 初始化闭管排箫单管声学尺寸结构体。
    public init(
        hocketHalfRole: String,
        tubeIndex: Int,
        targetFrequencyHz: Double,
        cutInternalLengthMm: Double,
        firstOverblowFrequencyHz: Double
    ) {
        self.hocketHalfRole = hocketHalfRole
        self.tubeIndex = tubeIndex
        self.targetFrequencyHz = targetFrequencyHz
        self.cutInternalLengthMm = cutInternalLengthMm
        self.firstOverblowFrequencyHz = firstOverblowFrequencyHz
    }
}

/// 乌干达 Amadinda 木琴互锁节奏合成事件结构体。
/// 【职责说明】记录由领奏（Okunaga）与副奏（Okwawula）交替敲击在等分五声 5-EDO 音条上织就的复合旋律脉冲与第三声部（Okukoonera）浮现模式。
/// 【设计模式】不可变值对象（Value Object）。
/// 【设计原则】单一职责原则（SRP），准确表达非洲东南部复合互锁织体。
public struct AmadindaInterlockStep: Sendable, Equatable {
    /// 复合脉冲步序索引（0 起算）。
    public let compositePulseIndex: Int
    /// 演奏者角色标识（"Okunaga" 或 "Okwawula"）。
    public let playerRole: String
    /// 5-EDO 音阶度索引（0...4）。
    public let scaleDegree5Edo: Int
    /// 对应 5-EDO 精确频率（Hz）。
    public let frequencyHz: Double
    /// 是否落入高八度浮现旋律（Okukoonera）触发槽位（顶部两音区）。
    public let triggersEmergentTopLine: Bool

    /// 初始化 Amadinda 互锁节奏事件。
    public init(
        compositePulseIndex: Int,
        playerRole: String,
        scaleDegree5Edo: Int,
        frequencyHz: Double,
        triggersEmergentTopLine: Bool
    ) {
        self.compositePulseIndex = compositePulseIndex
        self.playerRole = playerRole
        self.scaleDegree5Edo = scaleDegree5Edo
        self.frequencyHz = frequencyHz
        self.triggersEmergentTopLine = triggersEmergentTopLine
    }
}

/// 安第斯、波利尼西亚与撒哈拉以南非洲音律及乐器声学图谱引擎。
/// 【职责说明】编目 12 种跨洲传统乐器与非西方音律体系（含 5-EDO、7-EDO、纯泛音列、安第斯五声与声道共振），提供安第斯 Siku 闭管排箫双排 Ira/Arka 交替管长设计器、乌干达 Amadinda 互锁织体编译器及 Didgeridoo 声道阻抗共振频率求解器。
/// 【设计模式】无状态纯函数音乐学引擎 + 静态图谱目录（Stateless Ethnomusicology Atlas）。
/// 【设计原则】高内聚与并发安全原则（Sendable），尊重原初文化音分特征而非强行量化至 12-TET。
public enum AndeanPolynesianAndSubSaharanTuningSystemsAtlas: Sendable {
    /// 12 种跨洲非西方传统乐器与音律体系编目。
    public static let traditionalInstruments: [TraditionalTuningInstrumentSpec] = [
        TraditionalTuningInstrumentSpec(
            id: "bolivian_siku_zampona",
            title: "Bolivian Siku (Zampoña Malta)",
            region: .andeanHighlands,
            acousticClassification: "Stopped Bamboo Panpipe (Dual-Row Hocket)",
            tuningSystemSummary: "G-Major / E-Minor Andean diatonic split across Ira (6) & Arka (7)",
            scaleCentsFromTonic: [0, 200, 300, 500, 700, 900, 1000],
            lowestFrequencyHz: 293.66,
            highestFrequencyHz: 1174.66,
            ensembleTextureNote: "Paired players interlock alternating scale steps into seamless melodies"
        ),
        TraditionalTuningInstrumentSpec(
            id: "peruvian_charango",
            title: "Peruvian & Bolivian Charango",
            region: .andeanHighlands,
            acousticClassification: "Five-Course Double-Strung Lute (Armadillo/Carved Wood)",
            tuningSystemSummary: "Reentrant G4-C5-E5/E4-A4-E5 octave-split middle course",
            scaleCentsFromTonic: [0, 200, 400, 500, 700, 900, 1100],
            lowestFrequencyHz: 329.63,
            highestFrequencyHz: 1318.51,
            ensembleTextureNote: "Rapid rasgueado strumming with shimmering reentrant octave third course"
        ),
        TraditionalTuningInstrumentSpec(
            id: "andean_quena",
            title: "Andean Quena Notched Flute",
            region: .andeanHighlands,
            acousticClassification: "End-Blown Open Bamboo Flute with U-Notch",
            tuningSystemSummary: "Pentatonic and diatonic modal inflection via half-holing",
            scaleCentsFromTonic: [0, 200, 400, 700, 900],
            lowestFrequencyHz: 392.0,
            highestFrequencyHz: 2093.0,
            ensembleTextureNote: "Breathy edge-tone transient paired with bombo leguero pulse"
        ),
        TraditionalTuningInstrumentSpec(
            id: "ugandan_amadinda",
            title: "Buganda Amadinda Log Xylophone",
            region: .subSaharanAfrica,
            acousticClassification: "12-Key Banana-Stem Free-Bar Xylophone",
            tuningSystemSummary: "Equi-pentatonic 5-EDO (240 cents per step)",
            scaleCentsFromTonic: [0, 240, 480, 720, 960],
            lowestFrequencyHz: 174.6,
            highestFrequencyHz: 880.0,
            ensembleTextureNote: "Three players interlock Okunaga, Okwawula, and emergent Okukoonera"
        ),
        TraditionalTuningInstrumentSpec(
            id: "zimbabwean_mbira",
            title: "Shona Mbira Dzavadzimu",
            region: .subSaharanAfrica,
            acousticClassification: "22-Key Forged Steel Lamellophone in Deze Gourd",
            tuningSystemSummary: "Nyamaropa heptatonic with slightly stretched neutral thirds/sevenths",
            scaleCentsFromTonic: [0, 182, 345, 515, 702, 888, 1042],
            lowestFrequencyHz: 110.0,
            highestFrequencyHz: 1046.5,
            ensembleTextureNote: "48-pulse cyclic kushaura/kutsinhira polyphony with bottle-cap buzzers"
        ),
        TraditionalTuningInstrumentSpec(
            id: "chop_timbila",
            title: "Chopi Timbila Resonated Xylophone",
            region: .subSaharanAfrica,
            acousticClassification: "Mwenje Hardwood Xylophone with Mirliton Gourd Resonators",
            tuningSystemSummary: "Equi-heptatonic 7-EDO (~171.4 cents per step)",
            scaleCentsFromTonic: [0, 171.4, 342.9, 514.3, 685.7, 857.1, 1028.6],
            lowestFrequencyHz: 87.3,
            highestFrequencyHz: 1046.5,
            ensembleTextureNote: "Large multi-register orchestral suites with buzzing mirliton membranes"
        ),
        TraditionalTuningInstrumentSpec(
            id: "baaka_yodel_hocket",
            title: "BaAka Forest Polyphonic Yodel & Hindewhu",
            region: .subSaharanAfrica,
            acousticClassification: "Single-Pitch Papaya Stem Whistle + Vocal Register Flip",
            tuningSystemSummary: "Tetratonic / pentatonic interlocking chest-falsetto voice exchange",
            scaleCentsFromTonic: [0, 204, 498, 702, 996],
            lowestFrequencyHz: 196.0,
            highestFrequencyHz: 1174.7,
            ensembleTextureNote: "Dense cyclical hocket weaving vocal yodels around a single whistle tone"
        ),
        TraditionalTuningInstrumentSpec(
            id: "hawaiian_ohe_hano_ihu",
            title: "Hawaiian ʻOhe Hano Ihu Nose Flute",
            region: .polynesiaOceania,
            acousticClassification: "Stopped-Node Bamboo Transverse Nose Flute",
            tuningSystemSummary: "Intimate 3-to-4-tone microtonal chant contour",
            scaleCentsFromTonic: [0, 180, 390, 685],
            lowestFrequencyHz: 440.0,
            highestFrequencyHz: 987.8,
            ensembleTextureNote: "Soft low-pressure breath turbulence yielding pure fundamental sine tone"
        ),
        TraditionalTuningInstrumentSpec(
            id: "tahitian_pate",
            title: "Tahitian & Cook Islands Pātē Slit Drum",
            region: .polynesiaOceania,
            acousticClassification: "Hollowed Miro / Tou Hardwood Slit Idiophone",
            tuningSystemSummary: "Dual-lip Helmholtz cavity pitch interval (~minor third to fourth)",
            scaleCentsFromTonic: [0, 340, 520],
            lowestFrequencyHz: 185.0,
            highestFrequencyHz: 520.0,
            ensembleTextureNote: "High-speed interlocking polyrhythmic rolls driving ori tahiti ensembles"
        ),
        TraditionalTuningInstrumentSpec(
            id: "maori_koauau",
            title: "Māori Kōauau Bone & Wood Ductless Flute",
            region: .polynesiaOceania,
            acousticClassification: "Open-Ended Three-Hole Edge-Blown Flute",
            tuningSystemSummary: "Microtonal narrow-span inflected pitch cluster",
            scaleCentsFromTonic: [0, 115, 250, 410],
            lowestFrequencyHz: 523.2,
            highestFrequencyHz: 1244.5,
            ensembleTextureNote: "Subtle rim-angle rolling produces expressive microtonal glides"
        ),
        TraditionalTuningInstrumentSpec(
            id: "yolngu_yidaki_didgeridoo",
            title: "Yolŋu Yidaki (Didgeridoo)",
            region: .indigenousAustralia,
            acousticClassification: "Termite-Hollowed Conical Eucalyptus Lip-Reed Aerophone",
            tuningSystemSummary: "Drone fundamental + non-harmonic conical overblow + vocal formants",
            scaleCentsFromTonic: [0, 1902],
            lowestFrequencyHz: 58.3,
            highestFrequencyHz: 320.0,
            ensembleTextureNote: "Circular breathing drone sculpted by tongue-cavity impedance antiresonances"
        ),
        TraditionalTuningInstrumentSpec(
            id: "tuvan_khoomei_sygyt",
            title: "Tuvan Khoomei & Sygyt Overtone Singing",
            region: .centralAsianOvertones,
            acousticClassification: "Biphonic Vocal-Tract Narrowband Formant Filter",
            tuningSystemSummary: "Pure Just Harmonic Series partials H4 through H12",
            scaleCentsFromTonic: [0, 203.9, 386.3, 551.3, 702.0, 840.5, 968.8, 1088.3],
            lowestFrequencyHz: 82.4,
            highestFrequencyHz: 1975.5,
            ensembleTextureNote: "Sharp tongue constriction isolates whistling harmonics above a steady drone"
        )
    ]

    /// 为安第斯双排闭管排箫（Ira 6 管 + Arka 7 管）计算全部 13 根竹管在指定海拔气温下的精确切割长度。
    /// - Parameters:
    ///   - baseScaleFrequenciesHz: 从低到高排列的 13 个目标音高频率（Hz）。
    ///   - tubeInnerDiameterMm: 竹管平均内径（毫米，用于计算开口端修正 $0.61 r$，典型 10–14 mm）。
    ///   - ambientTemperatureCelsius: 演奏环境温度（°C，安第斯 Altiplano 高原典型 10°C–15°C）。
    /// - Returns: 标明 Ira/Arka 交替归属与精确净长的 `StoppedPanpipeTubeSpec` 列表。
    public static func designAndeanSikuHocketTubes(
        baseScaleFrequenciesHz: [Double],
        tubeInnerDiameterMm: Double = 11.5,
        ambientTemperatureCelsius: Double = 14.0
    ) -> [StoppedPanpipeTubeSpec] {
        // 理想气体声速随温度变化：c = 331.3 + 0.606 * T (m/s)
        let speedOfSoundMmPerSec = (331.3 + 0.606 * ambientTemperatureCelsius) * 1000.0
        let radiusMm = max(2.0, tubeInnerDiameterMm * 0.5)
        let endCorrectionMm = 0.61 * radiusMm

        var iraCount = 0
        var arkaCount = 0
        return baseScaleFrequenciesHz.enumerated().map { idx, rawFreq in
            let f = max(80.0, rawFreq)
            // 偶数索引归 Arka (7 管)，奇数索引归 Ira (6 管)
            let isArka = (idx % 2 == 0)
            let role: String
            let tubeNum: Int
            if isArka {
                arkaCount += 1
                role = "Arka"
                tubeNum = arkaCount
            } else {
                iraCount += 1
                role = "Ira"
                tubeNum = iraCount
            }
            // 闭管四分之一波长公式：L_eff = c / (4 f)，扣除开口端修正
            let effectiveLengthMm = speedOfSoundMmPerSec / (4.0 * f)
            let cutLengthMm = max(15.0, effectiveLengthMm - endCorrectionMm)
            return StoppedPanpipeTubeSpec(
                hocketHalfRole: role,
                tubeIndex: tubeNum,
                targetFrequencyHz: f,
                cutInternalLengthMm: cutLengthMm,
                firstOverblowFrequencyHz: f * 3.0
            )
        }
    }

    /// 将乌干达 Amadinda 领奏（Okunaga）与副奏（Okwawula）两条 5-EDO 音条序列交错编织为双倍速复合互锁织体。
    /// - Parameters:
    ///   - okunagaDegrees: 领奏者敲击的 5-EDO 音阶度数组（元素 0...4）。
    ///   - okwawulaDegrees: 副奏者填补空拍的 5-EDO 音阶度数组（元素 0...4）。
    ///   - tonicFrequencyHz: 5-EDO 最低基准主音频率（Hz）。
    /// - Returns: 交替排列的 `AmadindaInterlockStep` 序列。
    public static func weaveAmadindaInterlockPattern(
        okunagaDegrees: [Int],
        okwawulaDegrees: [Int],
        tonicFrequencyHz: Double = 220.0
    ) -> [AmadindaInterlockStep] {
        let pairCount = min(okunagaDegrees.count, okwawulaDegrees.count)
        guard pairCount > 0 else { return [] }
        let baseHz = max(60.0, tonicFrequencyHz)
        var steps: [AmadindaInterlockStep] = []
        steps.reserveCapacity(pairCount * 2)

        for i in 0..<pairCount {
            let degA = ((okunagaDegrees[i] % 5) + 5) % 5
            let freqA = baseHz * pow(2.0, Double(degA) / 5.0)
            steps.append(
                AmadindaInterlockStep(
                    compositePulseIndex: i * 2,
                    playerRole: "Okunaga",
                    scaleDegree5Edo: degA,
                    frequencyHz: freqA,
                    triggersEmergentTopLine: degA <= 1
                )
            )

            let degB = ((okwawulaDegrees[i] % 5) + 5) % 5
            let freqB = baseHz * pow(2.0, Double(degB) / 5.0)
            steps.append(
                AmadindaInterlockStep(
                    compositePulseIndex: i * 2 + 1,
                    playerRole: "Okwawula",
                    scaleDegree5Edo: degB,
                    frequencyHz: freqB,
                    triggersEmergentTopLine: degB <= 1
                )
            )
        }
        return steps
    }

    /// 估算澳大利亚 Didgeridoo 锥形管基频、第一超吹共振与吹奏者口腔声道增强共振带。
    /// - Parameters:
    ///   - tubeLengthMeters: 管体长度（米，典型 1.25–1.60 m）。
    ///   - mouthpieceInnerDiameterMm: 吹口内径（毫米，典型 30–34 mm）。
    ///   - bellInnerDiameterMm: 喇叭口内径（毫米，典型 65–110 mm）。
    ///   - vocalTractConstrictionRatio: 演奏者舌位收缩比例（0.0 = 宽口腔低共振，1.0 = 窄前舌高频泛音峰）。
    /// - Returns: 元组（持续低音基频 `droneFundamentalHz`、超吹号角音 `tootOverblowHz`、声道共振峰中心频率 `vocalFormantCenterHz`）。
    public static func evaluateDidgeridooTubeAndVocalTract(
        tubeLengthMeters: Double,
        mouthpieceInnerDiameterMm: Double = 32.0,
        bellInnerDiameterMm: Double = 82.0,
        vocalTractConstrictionRatio: Double = 0.5
    ) -> (droneFundamentalHz: Double, tootOverblowHz: Double, vocalFormantCenterHz: Double) {
        let len = max(0.8, min(2.4, tubeLengthMeters))
        let flareRatio = max(1.0, bellInnerDiameterMm / max(15.0, mouthpieceInnerDiameterMm))
        let speedOfSound = 344.0
        // 截断圆锥闭管基频高于圆柱闭管 c/(4L)，张口比越大基频越高、超吹比越偏离 3.0 趋近 2.6
        let flareBoost = 1.0 + 0.145 * log(flareRatio)
        let droneHz = (speedOfSound / (4.0 * len)) * flareBoost
        let overblowRatio = max(2.2, 3.0 - 0.34 * log(flareRatio))
        let tootHz = droneHz * overblowRatio
        let clampedTongue = max(0.0, min(1.0, vocalTractConstrictionRatio))
        let formantHz = 650.0 + clampedTongue * 1850.0
        return (droneHz, tootHz, formantHz)
    }
}
