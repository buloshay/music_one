import Foundation

/// 【职责说明】定义日本雅乐/邦乐与韩国国乐的核心五声及七声调式体系。
/// 【设计模式】代数枚举模式（Algebraic Enum）。
/// 【设计原则】单一职责原则（SRP）：明确区分律旋、吕旋、都节音阶（阴旋）、琉球音阶与韩国平调/界面调。
public enum EastAsianCourtScaleSystem: String, CaseIterable, Sendable, Codable {
    /// 日本雅乐律旋（Ritsu，D-E-G-A-B-D 五声，纯五度生律）。
    case gagakuRitsu
    /// 日本雅乐吕旋（Ryo，D-E-F#-A-B-D 五声）。
    case gagakuRyo
    /// 邦乐都节音阶 / 阴旋（In / Miyako-bushi，D-Eb-G-A-Bb-D，含半音下降倾向）。
    case miyakoBushiIn
    /// 邦乐平调子古筝音阶（Hirajoshi，C-D-Eb-G-Ab）。
    case kotoHirajoshi
    /// 冲绳琉球音阶（Ryukyu，C-E-F-G-B）。
    case okinawaRyukyu
    /// 韩国雅乐平调（Pyeongjo，五声清亮宫调式）。
    case koreanPyeongjo
    /// 韩国国乐界面调（Gyemyeonjo，含特征颤音 Nonghyeon 与折音 Kkeokneun-mok）。
    case koreanGyemyeonjo

    /// 英文可读调式名称。
    public var displayName: String {
        switch self {
        case .gagakuRitsu:
            return "Gagaku Ritsu (Court Pentatonic)"
        case .gagakuRyo:
            return "Gagaku Ryo (Major Pentatonic)"
        case .miyakoBushiIn:
            return "Miyako-bushi / In Scale"
        case .kotoHirajoshi:
            return "Koto Hirajoshi Tuning"
        case .okinawaRyukyu:
            return "Okinawa Ryukyu Scale"
        case .koreanPyeongjo:
            return "Korean Pyeongjo (Court)"
        case .koreanGyemyeonjo:
            return "Korean Gyemyeonjo (Expressive)"
        }
    }
}

/// 【职责说明】封装东亚传统宫廷与剧场乐器（筝、尺八、能管、琵琶、伽倻琴、杖鼓、牙筝）的声学档案条目。
/// 【设计模式】不可变目录实体（Immutable Catalog Entry）。
/// 【设计原则】器乐分类严谨原则：完整记录地域流派、发声机制、典型音域与特征声学现象（如 Sawari 或 Nodo）。
public struct EastAsianTraditionalInstrumentSpec: Identifiable, Sendable, Codable, Equatable {
    /// 乐器档案唯一代码。
    public let id: String
    /// 乐器英文名称。
    public let instrumentName: String
    /// 所属文化传统（"Japanese Gagaku", "Japanese Hogaku", "Korean Gugak"）。
    public let culturalTradition: String
    /// 声学发声类别（"Plucked Zither", "Edge-Blown Flute", "Double-Reed", "Hourglass Drum"）。
    public let organologyCategory: String
    /// 有效弦数或音孔数。
    public let stringOrHoleCount: Int
    /// 典型最低基频（赫兹）。
    public let lowestPitchHz: Double
    /// 典型最高基频（赫兹）。
    public let highestPitchHz: Double
    /// 特征非线性声学现象英文标识（例如 "Sawari Buzz", "Nodo Non-Octave Overblow", "Nonghyeon Micro-Vibrato"）。
    public let signatureAcousticPhenomenon: String

    /// 初始化东亚传统乐器规格。
    public init(
        id: String,
        instrumentName: String,
        culturalTradition: String,
        organologyCategory: String,
        stringOrHoleCount: Int,
        lowestPitchHz: Double,
        highestPitchHz: Double,
        signatureAcousticPhenomenon: String
    ) {
        self.id = id
        self.instrumentName = instrumentName
        self.culturalTradition = culturalTradition
        self.organologyCategory = organologyCategory
        self.stringOrHoleCount = stringOrHoleCount
        self.lowestPitchHz = lowestPitchHz
        self.highestPitchHz = highestPitchHz
        self.signatureAcousticPhenomenon = signatureAcousticPhenomenon
    }
}

/// 【职责说明】封装日本十三弦筝（Koto）或韩国十二弦伽倻琴（Gayageum）左手按弦（Oshide / Nonghyeon）张力变音求解结果。
/// 【设计模式】物理求解结果对象（Physics Result DTO）。
/// 【设计原则】弦力学准确原则：基于琴柱（Ji / Anjok）两侧分段弦长与按下深度推导精确张力增量与音分抬升。
public struct KotoOshidePitchBendReport: Sendable, Codable, Equatable {
    /// 空弦基准音高（赫兹）。
    public let openPitchHz: Double
    /// 左手按弦深度（毫米）。
    public let pressDepthMillimeters: Double
    /// 按弦后的新振动频率（赫兹）。
    public let bentPitchHz: Double
    /// 向上推音音分值（典型 Oshide 为 +100 至 +200 音分）。
    public let pitchLiftCents: Double
    /// 琴弦相对空弦的张力增长倍率。
    public let tensionMultiplier: Double

    /// 初始化筝/伽倻琴按弦变音报告。
    public init(
        openPitchHz: Double,
        pressDepthMillimeters: Double,
        bentPitchHz: Double,
        pitchLiftCents: Double,
        tensionMultiplier: Double
    ) {
        self.openPitchHz = openPitchHz
        self.pressDepthMillimeters = pressDepthMillimeters
        self.bentPitchHz = bentPitchHz
        self.pitchLiftCents = pitchLiftCents
        self.tensionMultiplier = tensionMultiplier
    }
}

/// 【职责说明】封装日本尺八（Shakuhachi）俯吹（Meri）与仰吹（Kari）吹口遮盖角下的音高偏移与气声噪信比报告。
/// 【设计模式】流体声学输出对象（Aeroacoustic DTO）。
/// 【设计原则】单一职责原则（SRP）：量化吹口遮盖度导致的端部声抗增大、基频下移与气动湍流增加。
public struct ShakuhachiMeriKariReport: Sendable, Codable, Equatable {
    /// 吹奏俯仰角偏移（度，负值为 Meri 俯吹遮盖，正值为 Kari 仰吹敞开）。
    public let embouchureTiltDegrees: Double
    /// 有效吹口开放面积比（0.25 至 1.0）。
    public let effectiveEmboucheOpenRatio: Double
    /// 相对平吹基准的音高偏移（音分，大 Meri 可低至 -200 音分）。
    public let pitchShiftCents: Double
    /// 气声宽带湍流噪声比例增量（分贝）。
    public let breathNoiseLiftDecibels: Double
    /// 频谱明亮质心衰减比（0.0 到 1.0，Meri 音色更暗沉内敛）。
    public let spectralDarkeningFactor: Double

    /// 初始化尺八 Meri/Kari 分析报告。
    public init(
        embouchureTiltDegrees: Double,
        effectiveEmboucheOpenRatio: Double,
        pitchShiftCents: Double,
        breathNoiseLiftDecibels: Double,
        spectralDarkeningFactor: Double
    ) {
        self.embouchureTiltDegrees = embouchureTiltDegrees
        self.effectiveEmboucheOpenRatio = effectiveEmboucheOpenRatio
        self.pitchShiftCents = pitchShiftCents
        self.breathNoiseLiftDecibels = breathNoiseLiftDecibels
        self.spectralDarkeningFactor = spectralDarkeningFactor
    }
}

/// 【职责说明】封装日本能管（Nohkan）内部竹节喉管收缩（Nodo）引发的非八度过吹（约小七度/大六度）声学求解结果。
/// 【设计模式】管乐声学结果对象（Bore Acoustics DTO）。
/// 【设计原则】声学奇异性保真原则：精确再现能管因吹口与第一指孔间缩颈造成的第二模态压缩现象。
public struct NohkanNodoOverblowReport: Sendable, Codable, Equatable {
    /// 第一模态（低音区）基频（赫兹）。
    public let firstModeHz: Double
    /// 经由内部缩颈（Nodo）扰动后的第二模态过吹频率（赫兹）。
    public let secondModeOverblowHz: Double
    /// 过吹音程跨度（音分，普通长笛约 1200 音分，能管压缩至约 950–1080 音分）。
    public let overblowIntervalCents: Double
    /// 相对标准纯八度（1200 音分）的压缩偏移量（音分）。
    public let nonOctaveCompressionCents: Double

    /// 初始化能管 Nodo 过吹报告。
    public init(
        firstModeHz: Double,
        secondModeOverblowHz: Double,
        overblowIntervalCents: Double,
        nonOctaveCompressionCents: Double
    ) {
        self.firstModeHz = firstModeHz
        self.secondModeOverblowHz = secondModeOverblowHz
        self.overblowIntervalCents = overblowIntervalCents
        self.nonOctaveCompressionCents = nonOctaveCompressionCents
    }
}

/// 【职责说明】日本雅乐/能乐与韩国国乐器乐档案、调式频率生成、筝按弦变音、尺八俯仰吹与能管非八度过吹求解引擎。
/// 【设计模式】无状态领域民族音乐声学引擎（Stateless Ethno-Acoustics Engine）。
/// 【设计原则】文化与物理双重保真原则：以解析力学模型刻画东亚传统器乐独特的微分音与非谐波声学特征。
public enum JapaneseGagakuNohAndKoreanGugakOrganologyEngine: Sendable {
    /// 14 件日本雅乐/能乐/邦乐与韩国国乐经典乐器档案库。
    public static let traditionalInstruments: [EastAsianTraditionalInstrumentSpec] = [
        EastAsianTraditionalInstrumentSpec(
            id: "ea_koto_13",
            instrumentName: "13-String Sou-Koto (Paulownia)",
            culturalTradition: "Japanese Hogaku",
            organologyCategory: "Plucked Zither",
            stringOrHoleCount: 13,
            lowestPitchHz: 146.83,
            highestPitchHz: 1174.66,
            signatureAcousticPhenomenon: "Oshide Left-Hand Bridge Tension Bend"
        ),
        EastAsianTraditionalInstrumentSpec(
            id: "ea_shakuhachi_18",
            instrumentName: "Shakuhachi 1.8 Shaku (Madake Bamboo)",
            culturalTradition: "Japanese Hogaku",
            organologyCategory: "Edge-Blown Flute",
            stringOrHoleCount: 5,
            lowestPitchHz: 293.66,
            highestPitchHz: 1760.0,
            signatureAcousticPhenomenon: "Meri/Kari Embouchure Pitch & Muraiki Breath"
        ),
        EastAsianTraditionalInstrumentSpec(
            id: "ea_nohkan_flute",
            instrumentName: "Nohkan (Noh Theatre Transverse Flute)",
            culturalTradition: "Japanese Noh",
            organologyCategory: "Edge-Blown Flute",
            stringOrHoleCount: 7,
            lowestPitchHz: 440.0,
            highestPitchHz: 2489.0,
            signatureAcousticPhenomenon: "Nodo Internal Constriction Non-Octave Overblow"
        ),
        EastAsianTraditionalInstrumentSpec(
            id: "ea_hichiriki_reed",
            instrumentName: "Hichiriki (Gagaku Double-Reed)",
            culturalTradition: "Japanese Gagaku",
            organologyCategory: "Double-Reed",
            stringOrHoleCount: 9,
            lowestPitchHz: 392.0,
            highestPitchHz: 1046.5,
            signatureAcousticPhenomenon: "Enbai Wide Lip-Reed Microtonal Glissando"
        ),
        EastAsianTraditionalInstrumentSpec(
            id: "ea_ryuteki_flute",
            instrumentName: "Ryuteki (Dragon Transverse Flute)",
            culturalTradition: "Japanese Gagaku",
            organologyCategory: "Edge-Blown Flute",
            stringOrHoleCount: 7,
            lowestPitchHz: 440.0,
            highestPitchHz: 2093.0,
            signatureAcousticPhenomenon: "Soaring Conical-Bore Octave Glide"
        ),
        EastAsianTraditionalInstrumentSpec(
            id: "ea_satsuma_biwa",
            instrumentName: "Satsuma Biwa (4-String High-Fret Lute)",
            culturalTradition: "Japanese Hogaku",
            organologyCategory: "Plucked Lute",
            stringOrHoleCount: 4,
            lowestPitchHz: 110.0,
            highestPitchHz: 587.3,
            signatureAcousticPhenomenon: "Sawari Ivory-Fret Grazing Harmonic Buzz"
        ),
        EastAsianTraditionalInstrumentSpec(
            id: "ea_tsugaru_shamisen",
            instrumentName: "Tsugaru Futozao Shamisen",
            culturalTradition: "Japanese Hogaku",
            organologyCategory: "Plucked Lute",
            stringOrHoleCount: 3,
            lowestPitchHz: 146.83,
            highestPitchHz: 880.0,
            signatureAcousticPhenomenon: "Azuma-Sawari Adjustable Nut Buzz Cavity"
        ),
        EastAsianTraditionalInstrumentSpec(
            id: "ea_kotsuzumi_drum",
            instrumentName: "Kotsuzumi (Noh Shoulder Hourglass Drum)",
            culturalTradition: "Japanese Noh",
            organologyCategory: "Hourglass Drum",
            stringOrHoleCount: 2,
            lowestPitchHz: 165.0,
            highestPitchHz: 390.0,
            signatureAcousticPhenomenon: "Shirabe-O Rope Squeeze Real-Time Pitch Glide"
        ),
        EastAsianTraditionalInstrumentSpec(
            id: "ea_gayageum_12",
            instrumentName: "Sanjo Gayageum (12 Silk Strings)",
            culturalTradition: "Korean Gugak",
            organologyCategory: "Plucked Zither",
            stringOrHoleCount: 12,
            lowestPitchHz: 130.81,
            highestPitchHz: 1046.5,
            signatureAcousticPhenomenon: "Nonghyeon Deep Left-Hand Micro-Vibrato"
        ),
        EastAsianTraditionalInstrumentSpec(
            id: "ea_geomungo_6",
            instrumentName: "Geomungo (6-String Fretted Zither)",
            culturalTradition: "Korean Gugak",
            organologyCategory: "Plucked Zither",
            stringOrHoleCount: 6,
            lowestPitchHz: 98.0,
            highestPitchHz: 523.25,
            signatureAcousticPhenomenon: "Suldae Bamboo-Stick Percussive Pluck"
        ),
        EastAsianTraditionalInstrumentSpec(
            id: "ea_daegeum_flute",
            instrumentName: "Daegeum (Large Bamboo Flute with Cheong)",
            culturalTradition: "Korean Gugak",
            organologyCategory: "Edge-Blown Flute",
            stringOrHoleCount: 6,
            lowestPitchHz: 246.94,
            highestPitchHz: 1480.0,
            signatureAcousticPhenomenon: "Cheong Reed-Membrane Nonlinear Buzz"
        ),
        EastAsianTraditionalInstrumentSpec(
            id: "ea_haegeum_fiddle",
            instrumentName: "Haegeum (Two-String Silk Spike Fiddle)",
            culturalTradition: "Korean Gugak",
            organologyCategory: "Bowed Fiddle",
            stringOrHoleCount: 2,
            lowestPitchHz: 196.0,
            highestPitchHz: 1318.5,
            signatureAcousticPhenomenon: "Fretless Pulling Tension Pitch Inflection"
        ),
        EastAsianTraditionalInstrumentSpec(
            id: "ea_ajaeng_zither",
            instrumentName: "Ajaeng (Forsythia-Wood Bowed Zither)",
            culturalTradition: "Korean Gugak",
            organologyCategory: "Bowed Zither",
            stringOrHoleCount: 7,
            lowestPitchHz: 73.42,
            highestPitchHz: 440.0,
            signatureAcousticPhenomenon: "High-Rosin Sub-Harmonic Bowed Gravel"
        ),
        EastAsianTraditionalInstrumentSpec(
            id: "ea_janggu_drum",
            instrumentName: "Janggu (Double-Headed Hourglass Drum)",
            culturalTradition: "Korean Gugak",
            organologyCategory: "Hourglass Drum",
            stringOrHoleCount: 2,
            lowestPitchHz: 95.0,
            highestPitchHz: 420.0,
            signatureAcousticPhenomenon: "Bukpyeon Low Skin vs. Chaepyeon High Rim Contrast"
        )
    ]

    /// 生成指定东亚调式在给定主音基准频率下的音阶音高数组（赫兹，基于纯五度生律与传统微音程）。
    public static func synthesizeScaleFrequenciesHz(
        scale: EastAsianCourtScaleSystem,
        tonicFrequencyHz: Double = 293.6648
    ) -> [Double] {
        let base = max(55.0, tonicFrequencyHz)
        let centsOffsets: [Double]
        switch scale {
        case .gagakuRitsu:
            centsOffsets = [0.0, 203.91, 498.04, 701.96, 905.87, 1200.0]
        case .gagakuRyo:
            centsOffsets = [0.0, 203.91, 407.82, 701.96, 905.87, 1200.0]
        case .miyakoBushiIn:
            centsOffsets = [0.0, 90.22, 498.04, 701.96, 792.18, 1200.0]
        case .kotoHirajoshi:
            centsOffsets = [0.0, 203.91, 294.13, 701.96, 792.18, 1200.0]
        case .okinawaRyukyu:
            centsOffsets = [0.0, 386.31, 498.04, 701.96, 1088.27, 1200.0]
        case .koreanPyeongjo:
            centsOffsets = [0.0, 203.91, 498.04, 701.96, 905.87, 1200.0]
        case .koreanGyemyeonjo:
            centsOffsets = [0.0, 315.64, 498.04, 701.96, 1017.60, 1200.0]
        }
        return centsOffsets.map { base * pow(2.0, $0 / 1200.0) }
    }

    /// 求解十三弦筝（Koto）或伽倻琴在琴柱左侧施加按弦深度时的张力增量与推音音分值。
    public static func solveKotoOshidePitchBend(
        openPitchHz: Double,
        pressDepthMillimeters: Double,
        leftSegmentLengthMillimeters: Double = 420.0,
        stringElasticityFactor: Double = 145.0
    ) -> KotoOshidePitchBendReport {
        let f0 = max(65.0, openPitchHz)
        let depth = max(0.0, min(28.0, pressDepthMillimeters))
        let segLen = max(120.0, leftSegmentLengthMillimeters)

        // 按下深度 d 使左侧弦段伸长 ΔL/L ≈ 2 * (d / segLen)^2
        let strain = 2.0 * pow(depth / segLen, 2.0)
        let tensionMult = 1.0 + stringElasticityFactor * strain
        let bentHz = f0 * sqrt(tensionMult)
        let cents = 1200.0 * log2(bentHz / f0)

        return KotoOshidePitchBendReport(
            openPitchHz: f0,
            pressDepthMillimeters: depth,
            bentPitchHz: bentHz,
            pitchLiftCents: cents,
            tensionMultiplier: tensionMult
        )
    }

    /// 评估尺八（Shakuhachi）在不同俯仰角（Meri/Kari）下的音高偏移、气声湍流增益与频谱暗化因子。
    public static func evaluateShakuhachiMeriKari(
        embouchureTiltDegrees: Double
    ) -> ShakuhachiMeriKariReport {
        // 负角为 Meri（低头遮盖吹口），正角为 Kari（抬头敞开吹口）
        let tilt = max(-35.0, min(15.0, embouchureTiltDegrees))
        let openRatio = max(0.24, min(1.0, 0.78 + (tilt / 45.0)))
        let pitchShiftCents = tilt < 0.0 ? (tilt * 5.6) : (tilt * 2.4)
        let breathLiftDb = tilt < 0.0 ? min(11.5, abs(tilt) * 0.30) : max(0.0, tilt * 0.12)
        let darkening = tilt < 0.0 ? min(0.85, abs(tilt) / 40.0) : 0.0

        return ShakuhachiMeriKariReport(
            embouchureTiltDegrees: tilt,
            effectiveEmboucheOpenRatio: openRatio,
            pitchShiftCents: pitchShiftCents,
            breathNoiseLiftDecibels: breathLiftDb,
            spectralDarkeningFactor: darkening
        )
    }

    /// 求解能管（Nohkan）内部喉管缩颈（Nodo）对第二模态过吹音程的非八度压缩效应。
    public static func evaluateNohkanNodoOverblow(
        firstModeHz: Double,
        nodoAreaConstrictionRatio: Double = 0.52
    ) -> NohkanNodoOverblowReport {
        let f1 = max(250.0, min(1200.0, firstModeHz))
        // 喉管截面积收缩比越小（位于第二模态声压波腹附近），第二模态频率被拉低越多
        let ratio = max(0.30, min(1.0, nodoAreaConstrictionRatio))
        let compressionCents = (1.0 - ratio) * 440.0
        let intervalCents = max(860.0, 1200.0 - compressionCents)
        let f2 = f1 * pow(2.0, intervalCents / 1200.0)

        return NohkanNodoOverblowReport(
            firstModeHz: f1,
            secondModeOverblowHz: f2,
            overblowIntervalCents: intervalCents,
            nonOctaveCompressionCents: compressionCents
        )
    }
}
