import Foundation

/// 【职责说明】：标识历史管风琴音栓的五大发声家族（主音管 Principals、长笛管 Flutes、突变泛音管 Mutations、混合管 Mixtures 与簧管 Reeds）。
/// 【设计模式】：管风琴声学家族策略枚举（Pipe Organ Stop Family Classification）。
/// 【设计原则】：遵循开闭原则（OCP），准确区分哨管（Labial Flue）与簧管（Lingual Reed）在声学阻抗与泛音衰减上的本质差异。
public enum PipeOrganStopFamily: String, Codable, CaseIterable, Sendable, Identifiable {
    /// 主音管家族（Diapason / Prinzipal / Montre：圆柱形开放金属管，管风琴骨架声）
    case principalDiapason = "Principal"
    /// 长笛管家族（Gedackt / Bourdon / Flûte Harmonique：宽管径闭管、半闭管或过吹八度长笛）
    case fluteFamily = "Flute"
    /// 突变泛音管家族（Nazard 2-2/3' / Tierce 1-3/5' / Larigot 1-1/3'：纯律奇次泛音合成音栓）
    case mutationRank = "Mutation"
    /// 复音混合管家族（Mixtur / Scharff / Plein-Jeu / Cornet：多排随音区折返的亮银合唱音栓）
    case mixtureChorus = "Mixture"
    /// 金属簧管家族（Trompette / Posaune / Cromorne / Vox Humana：打舌簧片耦合圆锥或短圆柱共鸣管）
    case lingualReed = "Reed"

    /// 唯一稳定标识符
    public var id: String { rawValue }
}

/// 【职责说明】：标识单根音管或簧管共鸣体的几何轮廓类型（开放圆柱、闭合圆柱、烟囱半闭、锥形渐缩、倒锥铜管喇叭、短分数长共鸣管）。
/// 【设计模式】：管腔几何轮廓枚举（Organ Pipe Geometry Profile）。
/// 【设计原则】：遵循单一职责原则（SRP），决定奇/偶次泛音列抑制比与端面校正长度系数。
public enum OrganPipeGeometryKind: String, Codable, CaseIterable, Sendable, Identifiable {
    /// 全长开放圆柱金属或木管（完整奇偶次泛音列）
    case openCylindrical = "Open Cylindrical"
    /// 半长闭合木管或金属盖管（奇次泛音为主，偶次受强抑制）
    case stoppedCylindrical = "Stopped Cylindrical"
    /// 烟囱式半闭管（Rohrflöte：第 5/6 泛音受烟囱亥姆霍兹谐振增强）
    case chimneyHalfStopped = "Chimney Half-Stopped"
    /// 渐缩圆锥开放管（Spitzflöte / Gemshorn：柔和第 2/3 泛音）
    case taperedConical = "Tapered Conical"
    /// 过吹双倍长谐波管（Flûte Harmonique：管身中点开小孔锁定第 2 模态）
    case overblowingHarmonic = "Harmonic Overblowing"
    /// 倒锥扩口铜管共鸣管（Trompette / Posaune：富集高频奇偶共振峰）
    case invertedConicalReed = "Inverted Conical Reed"
    /// 分数短柱共鸣管（Regal / Vox Humana / Krummhorn：鼻音人声共振峰簇）
    case fractionalCylindricalReed = "Fractional Reed"

    /// 唯一稳定标识符
    public var id: String { rawValue }
}

/// 【职责说明】：描述历史名琴单支管风琴音栓的完整制琴标度、风压整音参数与 8 阶泛音谱包络。
/// 【设计模式】：历史管风琴音栓计量值对象（Historical Organ Stop Specification DTO）。
/// 【设计原则】：遵循单一职责原则（SRP），忠实记录历史制琴师流派、音高脚数（Pitch Footage）、Töpfer 标度半音偏移与唇口切高比。
public struct HistoricalOrganStopSpec: Equatable, Codable, Sendable, Identifiable {
    /// 唯一音栓编号（`ORG-01` .. `ORG-40`）
    public let id: String
    /// 历史标准音栓名称（纯英文/拉丁/法德传统名）
    public let stopName: String
    /// 历史制琴大师与学派（如 Arp Schnitger 1693 / Gottfried Silbermann 1714 / Aristide Cavaillé-Coll 1862）
    public let builderAndSchool: String
    /// 所属音栓家族
    public let family: PipeOrganStopFamily
    /// 管腔几何形态
    public let geometry: OrganPipeGeometryKind
    /// 传统管风琴音高脚数标注（如 `"8'"`, `"16'"`, `"4'"`, `"2-2/3'"`, `"1-3/5'"`, `"IV-VI"`）
    public let footageLabel: String
    /// 相对 `8'` 基音的精确纯律或等律频率倍频比（如 8'=1.0, 4'=2.0, 2-2/3'=3.0, 1-3/5'=5.0）
    public let pitchMultiplier: Double
    /// 相对 Johann Gottlob Töpfer (1833) 标准标度（`1 : sqrt(8)`）的半音管径偏移量（HT；正值更宽洪亮，负值更细弦乐化）
    public let toepferScaleOffsetHalftones: Double
    /// 标称风箱静压（毫米水柱 mmH2O；巴洛克 65..82 mm，浪漫派交响管风琴 95..180 mm）
    public let windPressureMmWater: Double
    /// 唇口切高与唇口宽度之比（Cut-up Ratio；主音管典型 0.25，柔和长笛 0.33..0.42）
    public let mouthCutUpRatio: Double
    /// 8 阶特征泛音相对幅值包络（归一化 `0..1`）
    public let harmonicFormantEnvelope8: [Double]
    /// 历史声学与整音特征评注
    public let voicingNotes: String

    /// 构造历史管风琴音栓规格对象
    public init(
        id: String,
        stopName: String,
        builderAndSchool: String,
        family: PipeOrganStopFamily,
        geometry: OrganPipeGeometryKind,
        footageLabel: String,
        pitchMultiplier: Double,
        toepferScaleOffsetHalftones: Double,
        windPressureMmWater: Double,
        mouthCutUpRatio: Double,
        harmonicFormantEnvelope8: [Double],
        voicingNotes: String
    ) {
        self.id = id
        self.stopName = stopName
        self.builderAndSchool = builderAndSchool
        self.family = family
        self.geometry = geometry
        self.footageLabel = footageLabel
        self.pitchMultiplier = pitchMultiplier
        self.toepferScaleOffsetHalftones = toepferScaleOffsetHalftones
        self.windPressureMmWater = windPressureMmWater
        self.mouthCutUpRatio = mouthCutUpRatio
        self.harmonicFormantEnvelope8 = harmonicFormantEnvelope8
        self.voicingNotes = voicingNotes
    }
}

/// 【职责说明】：承载单根音管在指定 MIDI 音高与室温下的气动声学物理尺度解算报告（Töpfer 管径、端面校正管长、伯努利射流速度与伊辛/斯特劳哈尔哨声数）。
/// 【设计模式】：管风琴气动声学标度快照（Organ Pipe Scaling & Jet Physics Report DTO）。
/// 【设计原则】：遵循单一职责原则（SRP），直接关联管径标度、空气射流动力学与起音吐音瞬态（Chiff）。
public struct OrganPipeScalingPhysicsReport: Equatable, Codable, Sendable {
    /// 目标音栓 ID
    public let stopID: String
    /// 目标 MIDI 音符编号（36=C2 .. 96=C7）
    public let midiNote: Int
    /// 目标发声频率（Hz）
    public let speakingFrequencyHz: Double
    /// 按 Töpfer `1:sqrt(8)` 对数律计算的物理管内径（毫米 mm）
    public let pipeInnerDiameterMm: Double
    /// 计入唇口与管口声学端面校正后的物理管身有效长度（毫米 mm）
    public let acousticBodyLengthMm: Double
    /// 由风箱静压决定的伯努利唇口空气射流速度 $v_{\text{jet}} = \sqrt{2 P / \rho}$ （米/秒 m/s）
    public let bernoulliJetVelocityMps: Double
    /// 哨口喷流渡越斯特劳哈尔数（Ising / Fletcher Jet Drive Number；最佳基音耦合窗口 `1.8..2.6`）
    public let fletcherJetDriveNumber: Double
    /// 起音吐音（Chiff）高频瞬态过冲权重（0..1，巴洛克低切高、无齿刻音管偏高）
    public let onsetChiffProminence: Double

    /// 构造音管标度与气动声学解算报告
    public init(
        stopID: String,
        midiNote: Int,
        speakingFrequencyHz: Double,
        pipeInnerDiameterMm: Double,
        acousticBodyLengthMm: Double,
        bernoulliJetVelocityMps: Double,
        fletcherJetDriveNumber: Double,
        onsetChiffProminence: Double
    ) {
        self.stopID = stopID
        self.midiNote = midiNote
        self.speakingFrequencyHz = speakingFrequencyHz
        self.pipeInnerDiameterMm = pipeInnerDiameterMm
        self.acousticBodyLengthMm = acousticBodyLengthMm
        self.bernoulliJetVelocityMps = bernoulliJetVelocityMps
        self.fletcherJetDriveNumber = fletcherJetDriveNumber
        self.onsetChiffProminence = onsetChiffProminence
    }
}

/// 【职责说明】：描述多支管风琴音栓拉栓组合（Registration Chorus）后的合成 16 阶频谱、频谱质心、风箱总耗气量与历史风格判定报告。
/// 【设计模式】：管风琴配音组合合成快照（Organ Registration Chorus Report DTO）。
/// 【设计原则】：遵循单一职责原则（SRP），将单支音栓的非谐或纯律倍频叠加映射为直观声学合唱指标。
public struct OrganRegistrationChorusReport: Equatable, Codable, Sendable {
    /// 参与合奏的已拉出音栓 ID 列表
    public let activeStopIDs: [String]
    /// 合成后的 16 阶归一化频谱能量分布（按基音 C3 = 130.81 Hz 计）
    public let compositeSpectrum16: [Double]
    /// 合成管风琴声群的频谱质心（Hz）
    public let spectralCentroidHz: Double
    /// 估算风箱瞬间空气流量需求（升/秒 L/s）
    public let estimatedWindDemandLitersPerSec: Double
    /// 声学亮度与威严度综合评定标签（纯英文）
    public let registrationCharacterLabel: String

    /// 构造管风琴配音组合报告
    public init(
        activeStopIDs: [String],
        compositeSpectrum16: [Double],
        spectralCentroidHz: Double,
        estimatedWindDemandLitersPerSec: Double,
        registrationCharacterLabel: String
    ) {
        self.activeStopIDs = activeStopIDs
        self.compositeSpectrum16 = compositeSpectrum16
        self.spectralCentroidHz = spectralCentroidHz
        self.estimatedWindDemandLitersPerSec = estimatedWindDemandLitersPerSec
        self.registrationCharacterLabel = registrationCharacterLabel
    }
}

/// 【职责说明】：收录 40 支跨越巴洛克、法国古典与浪漫派交响管风琴的历史名琴音栓，并提供 Töpfer 标度、伯努利射流与多栓合唱合成引擎。
/// 【设计模式】：不可变历史音栓百科与气动声学引擎（Pipe Organ Atlas & Voicing Engine）。
/// 【设计原则】：遵循单一职责原则（SRP），数据严格锚定欧洲历史管风琴档案并具备确定性物理推演能力。
public struct HistoricalPipeOrganStopsAndVoicingAtlas: Sendable {
    /// 构造管风琴音栓百科引擎实例
    public init() {}

    /// 完整 40 支历史欧洲管风琴音栓典藏目录（`ORG-01` .. `ORG-40`）
    public static let all40HistoricalStops: [HistoricalOrganStopSpec] = [
        // 1..10: Principals (Diapason / Prinzipal / Montre / Prestant)
        HistoricalOrganStopSpec(
            id: "ORG-01", stopName: "Prinzipal 16'", builderAndSchool: "Arp Schnitger · Hamburg 1693",
            family: .principalDiapason, geometry: .openCylindrical, footageLabel: "16'", pitchMultiplier: 0.5,
            toepferScaleOffsetHalftones: 0.0, windPressureMmWater: 78.0, mouthCutUpRatio: 0.25,
            harmonicFormantEnvelope8: [1.0, 0.74, 0.52, 0.36, 0.24, 0.16, 0.10, 0.07],
            voicingNotes: "Tin-rich facade rank anchoring the North German Werkprinzip plenum."
        ),
        HistoricalOrganStopSpec(
            id: "ORG-02", stopName: "Prinzipal 8'", builderAndSchool: "Arp Schnitger · Zwolle 1721",
            family: .principalDiapason, geometry: .openCylindrical, footageLabel: "8'", pitchMultiplier: 1.0,
            toepferScaleOffsetHalftones: 0.5, windPressureMmWater: 80.0, mouthCutUpRatio: 0.24,
            harmonicFormantEnvelope8: [1.0, 0.78, 0.55, 0.38, 0.27, 0.18, 0.12, 0.08],
            voicingNotes: "Unnicked languids yield articulate speech transient and vocal clarity."
        ),
        HistoricalOrganStopSpec(
            id: "ORG-03", stopName: "Montre 8'", builderAndSchool: "Francois-Henri Clicquot · Poitiers 1790",
            family: .principalDiapason, geometry: .openCylindrical, footageLabel: "8'", pitchMultiplier: 1.0,
            toepferScaleOffsetHalftones: 1.5, windPressureMmWater: 88.0, mouthCutUpRatio: 0.27,
            harmonicFormantEnvelope8: [1.0, 0.82, 0.50, 0.32, 0.20, 0.13, 0.08, 0.05],
            voicingNotes: "Warm French classical foundation with generous fundamental gravity."
        ),
        HistoricalOrganStopSpec(
            id: "ORG-04", stopName: "Open Diapason 8'", builderAndSchool: "Henry Willis · Royal Albert Hall 1871",
            family: .principalDiapason, geometry: .openCylindrical, footageLabel: "8'", pitchMultiplier: 1.0,
            toepferScaleOffsetHalftones: 2.8, windPressureMmWater: 115.0, mouthCutUpRatio: 0.29,
            harmonicFormantEnvelope8: [1.0, 0.68, 0.44, 0.28, 0.16, 0.10, 0.06, 0.04],
            voicingNotes: "Broad Victorian scaling with leathered upper lips for cathedral roll."
        ),
        HistoricalOrganStopSpec(
            id: "ORG-05", stopName: "Oktave 4'", builderAndSchool: "Gottfried Silbermann · Freiberg 1714",
            family: .principalDiapason, geometry: .openCylindrical, footageLabel: "4'", pitchMultiplier: 2.0,
            toepferScaleOffsetHalftones: -0.5, windPressureMmWater: 82.0, mouthCutUpRatio: 0.24,
            harmonicFormantEnvelope8: [1.0, 0.80, 0.60, 0.42, 0.30, 0.20, 0.14, 0.09],
            voicingNotes: "Silvery Saxon brilliance bridging foundation and upperwork."
        ),
        HistoricalOrganStopSpec(
            id: "ORG-06", stopName: "Prestant 4'", builderAndSchool: "Aristide Cavaille-Coll · Saint-Sulpice 1862",
            family: .principalDiapason, geometry: .openCylindrical, footageLabel: "4'", pitchMultiplier: 2.0,
            toepferScaleOffsetHalftones: 0.8, windPressureMmWater: 98.0, mouthCutUpRatio: 0.26,
            harmonicFormantEnvelope8: [1.0, 0.76, 0.54, 0.36, 0.24, 0.15, 0.10, 0.06],
            voicingNotes: "Symphonic octave rank engineered for seamless crescendo integration."
        ),
        HistoricalOrganStopSpec(
            id: "ORG-07", stopName: "Superoktave 2'", builderAndSchool: "Arp Schnitger · Norden 1688",
            family: .principalDiapason, geometry: .openCylindrical, footageLabel: "2'", pitchMultiplier: 4.0,
            toepferScaleOffsetHalftones: -1.2, windPressureMmWater: 74.0, mouthCutUpRatio: 0.23,
            harmonicFormantEnvelope8: [1.0, 0.84, 0.64, 0.46, 0.32, 0.22, 0.15, 0.10],
            voicingNotes: "Crystalline crowning octave prior to compound mixture engagement."
        ),
        HistoricalOrganStopSpec(
            id: "ORG-08", stopName: "Doublette 2'", builderAndSchool: "Dom Bedos de Celles · Treatise 1778",
            family: .principalDiapason, geometry: .openCylindrical, footageLabel: "2'", pitchMultiplier: 4.0,
            toepferScaleOffsetHalftones: 0.0, windPressureMmWater: 85.0, mouthCutUpRatio: 0.25,
            harmonicFormantEnvelope8: [1.0, 0.79, 0.57, 0.39, 0.26, 0.17, 0.11, 0.07],
            voicingNotes: "Canonical French plein-jeu crown calibrated by Dom Bedos scaling plates."
        ),
        HistoricalOrganStopSpec(
            id: "ORG-09", stopName: "Principale 8' (Ripieno)", builderAndSchool: "Costanzo Antegnati · Brescia 1581",
            family: .principalDiapason, geometry: .openCylindrical, footageLabel: "8'", pitchMultiplier: 1.0,
            toepferScaleOffsetHalftones: -0.8, windPressureMmWater: 52.0, mouthCutUpRatio: 0.22,
            harmonicFormantEnvelope8: [1.0, 0.72, 0.50, 0.34, 0.22, 0.14, 0.09, 0.06],
            voicingNotes: "Low-pressure Italian Renaissance singing principal built for pure meantone."
        ),
        HistoricalOrganStopSpec(
            id: "ORG-10", stopName: "Violone 16'", builderAndSchool: "Eberhard Friedrich Walcker · Ulm 1856",
            family: .principalDiapason, geometry: .taperedConical, footageLabel: "16'", pitchMultiplier: 0.5,
            toepferScaleOffsetHalftones: -4.5, windPressureMmWater: 92.0, mouthCutUpRatio: 0.23,
            harmonicFormantEnvelope8: [0.82, 1.0, 0.86, 0.68, 0.50, 0.35, 0.24, 0.16],
            voicingNotes: "Narrow string-scaled pedal rank with bearded mouths for bowed definition."
        ),

        // 11..20: Flutes (Gedackt / Bourdon / Rohrflöte / Flûte Harmonique / Spitzflöte)
        HistoricalOrganStopSpec(
            id: "ORG-11", stopName: "Subbass 16'", builderAndSchool: "Gottfried Silbermann · Dresden 1755",
            family: .fluteFamily, geometry: .stoppedCylindrical, footageLabel: "16'", pitchMultiplier: 0.5,
            toepferScaleOffsetHalftones: 4.0, windPressureMmWater: 84.0, mouthCutUpRatio: 0.36,
            harmonicFormantEnvelope8: [1.0, 0.09, 0.38, 0.05, 0.14, 0.03, 0.06, 0.02],
            voicingNotes: "Stopped spruce pedal pipes providing pure odd-harmonic low gravity."
        ),
        HistoricalOrganStopSpec(
            id: "ORG-12", stopName: "Bourdon 8'", builderAndSchool: "Francois-Henri Clicquot · Paris 1784",
            family: .fluteFamily, geometry: .stoppedCylindrical, footageLabel: "8'", pitchMultiplier: 1.0,
            toepferScaleOffsetHalftones: 3.2, windPressureMmWater: 86.0, mouthCutUpRatio: 0.35,
            harmonicFormantEnvelope8: [1.0, 0.10, 0.42, 0.06, 0.16, 0.03, 0.07, 0.02],
            voicingNotes: "Hollow wooden-to-metal stopped flute underpinning French tierce en taille."
        ),
        HistoricalOrganStopSpec(
            id: "ORG-13", stopName: "Gedackt 8'", builderAndSchool: "Arp Schnitger · Steinkirchen 1687",
            family: .fluteFamily, geometry: .stoppedCylindrical, footageLabel: "8'", pitchMultiplier: 1.0,
            toepferScaleOffsetHalftones: 2.2, windPressureMmWater: 72.0, mouthCutUpRatio: 0.33,
            harmonicFormantEnvelope8: [1.0, 0.12, 0.46, 0.07, 0.19, 0.04, 0.08, 0.03],
            voicingNotes: "Intimate oak stopped rank with delicate fifth-partial chiff."
        ),
        HistoricalOrganStopSpec(
            id: "ORG-14", stopName: "Rohrflote 8'", builderAndSchool: "Gottfried Silbermann · Rotha 1721",
            family: .fluteFamily, geometry: .chimneyHalfStopped, footageLabel: "8'", pitchMultiplier: 1.0,
            toepferScaleOffsetHalftones: 2.6, windPressureMmWater: 80.0, mouthCutUpRatio: 0.31,
            harmonicFormantEnvelope8: [1.0, 0.18, 0.44, 0.11, 0.32, 0.24, 0.09, 0.04],
            voicingNotes: "Soldered top chimneys excite a liquid fifth and sixth harmonic bloom."
        ),
        HistoricalOrganStopSpec(
            id: "ORG-15", stopName: "Flute Harmonique 8'", builderAndSchool: "Aristide Cavaille-Coll · Saint-Denis 1841",
            family: .fluteFamily, geometry: .overblowingHarmonic, footageLabel: "8'", pitchMultiplier: 1.0,
            toepferScaleOffsetHalftones: 1.8, windPressureMmWater: 112.0, mouthCutUpRatio: 0.32,
            harmonicFormantEnvelope8: [1.0, 0.48, 0.22, 0.10, 0.05, 0.03, 0.02, 0.01],
            voicingNotes: "Double-length overblowing pipes pierced at mid-node for orchestral radiance."
        ),
        HistoricalOrganStopSpec(
            id: "ORG-16", stopName: "Spitzflote 4'", builderAndSchool: "Arp Schnitger · Groningen 1702",
            family: .fluteFamily, geometry: .taperedConical, footageLabel: "4'", pitchMultiplier: 2.0,
            toepferScaleOffsetHalftones: 0.6, windPressureMmWater: 76.0, mouthCutUpRatio: 0.28,
            harmonicFormantEnvelope8: [1.0, 0.56, 0.34, 0.18, 0.11, 0.07, 0.04, 0.02],
            voicingNotes: "Conical taper attenuates upper clutter while preserving bell-like 2nd partial."
        ),
        HistoricalOrganStopSpec(
            id: "ORG-17", stopName: "Nachthorn 4'", builderAndSchool: "Esaias Compenius · Frederiksborg 1610",
            family: .fluteFamily, geometry: .openCylindrical, footageLabel: "4'", pitchMultiplier: 2.0,
            toepferScaleOffsetHalftones: 5.5, windPressureMmWater: 64.0, mouthCutUpRatio: 0.38,
            harmonicFormantEnvelope8: [1.0, 0.32, 0.14, 0.06, 0.03, 0.02, 0.01, 0.01],
            voicingNotes: "Ultra-wide cylindrical bore producing dark, horn-like fundamental purity."
        ),
        HistoricalOrganStopSpec(
            id: "ORG-18", stopName: "Blockflote 2'", builderAndSchool: "Hendrik Niehoff · 's-Hertogenbosch 1550",
            family: .fluteFamily, geometry: .taperedConical, footageLabel: "2'", pitchMultiplier: 4.0,
            toepferScaleOffsetHalftones: 3.8, windPressureMmWater: 68.0, mouthCutUpRatio: 0.34,
            harmonicFormantEnvelope8: [1.0, 0.44, 0.20, 0.09, 0.05, 0.02, 0.01, 0.01],
            voicingNotes: "Recorder-inspired wide tapered flute prized in Renaissance consort registrations."
        ),
        HistoricalOrganStopSpec(
            id: "ORG-19", stopName: "Flute Octaviante 4'", builderAndSchool: "Aristide Cavaille-Coll · Notre-Dame 1868",
            family: .fluteFamily, geometry: .overblowingHarmonic, footageLabel: "4'", pitchMultiplier: 2.0,
            toepferScaleOffsetHalftones: 1.4, windPressureMmWater: 118.0, mouthCutUpRatio: 0.31,
            harmonicFormantEnvelope8: [1.0, 0.52, 0.25, 0.12, 0.06, 0.03, 0.02, 0.01],
            voicingNotes: "High-pressure harmonic flute lending luminous sheen to French symphonic swells."
        ),
        HistoricalOrganStopSpec(
            id: "ORG-20", stopName: "Gemshorn 8'", builderAndSchool: "Zacharias Hildebrandt · Naumburg 1746",
            family: .fluteFamily, geometry: .taperedConical, footageLabel: "8'", pitchMultiplier: 1.0,
            toepferScaleOffsetHalftones: -1.4, windPressureMmWater: 78.0, mouthCutUpRatio: 0.26,
            harmonicFormantEnvelope8: [1.0, 0.64, 0.42, 0.26, 0.16, 0.10, 0.06, 0.04],
            voicingNotes: "Hybrid string-flute taper lauded by J. S. Bach in his 1746 inspection."
        ),

        // 21..27: Mutations (Quinte / Nazard / Tierce / Larigot / Septieme / None)
        HistoricalOrganStopSpec(
            id: "ORG-21", stopName: "Quinte 5-1/3'", builderAndSchool: "Arp Schnitger · Hamburg 1693",
            family: .mutationRank, geometry: .openCylindrical, footageLabel: "5-1/3'", pitchMultiplier: 1.5,
            toepferScaleOffsetHalftones: 1.0, windPressureMmWater: 78.0, mouthCutUpRatio: 0.27,
            harmonicFormantEnvelope8: [1.0, 0.58, 0.30, 0.16, 0.09, 0.05, 0.03, 0.02],
            voicingNotes: "Resultant acoustic 16' generator via Tartini difference tone with 8' fundamental."
        ),
        HistoricalOrganStopSpec(
            id: "ORG-22", stopName: "Nazard 2-2/3'", builderAndSchool: "Francois-Henri Clicquot · Souvigny 1783",
            family: .mutationRank, geometry: .chimneyHalfStopped, footageLabel: "2-2/3'", pitchMultiplier: 3.0,
            toepferScaleOffsetHalftones: 3.5, windPressureMmWater: 85.0, mouthCutUpRatio: 0.33,
            harmonicFormantEnvelope8: [1.0, 0.24, 0.38, 0.12, 0.18, 0.08, 0.04, 0.02],
            voicingNotes: "Wide-scaled pure 3:1 harmonic rank locking seamlessly into the 8' flute."
        ),
        HistoricalOrganStopSpec(
            id: "ORG-23", stopName: "Tierce 1-3/5'", builderAndSchool: "Dom Bedos de Celles · Treatise 1778",
            family: .mutationRank, geometry: .openCylindrical, footageLabel: "1-3/5'", pitchMultiplier: 5.0,
            toepferScaleOffsetHalftones: 3.0, windPressureMmWater: 85.0, mouthCutUpRatio: 0.32,
            harmonicFormantEnvelope8: [1.0, 0.42, 0.20, 0.10, 0.05, 0.03, 0.02, 0.01],
            voicingNotes: "Pure just 5:1 harmonic third defining the nasal French Grand Jeu color."
        ),
        HistoricalOrganStopSpec(
            id: "ORG-24", stopName: "Larigot 1-1/3'", builderAndSchool: "Gottfried Silbermann · Freiberg 1714",
            family: .mutationRank, geometry: .taperedConical, footageLabel: "1-1/3'", pitchMultiplier: 6.0,
            toepferScaleOffsetHalftones: 1.2, windPressureMmWater: 80.0, mouthCutUpRatio: 0.28,
            harmonicFormantEnvelope8: [1.0, 0.48, 0.24, 0.12, 0.06, 0.03, 0.02, 0.01],
            voicingNotes: "Pure 6:1 nineteenth mutation adding sparkling silver sheen to solo flutes."
        ),
        HistoricalOrganStopSpec(
            id: "ORG-25", stopName: "Septieme 1-1/7'", builderAndSchool: "Aristide Cavaille-Coll · Rouen 1890",
            family: .mutationRank, geometry: .openCylindrical, footageLabel: "1-1/7'", pitchMultiplier: 7.0,
            toepferScaleOffsetHalftones: 1.5, windPressureMmWater: 100.0, mouthCutUpRatio: 0.29,
            harmonicFormantEnvelope8: [1.0, 0.36, 0.16, 0.08, 0.04, 0.02, 0.01, 0.01],
            voicingNotes: "Pure harmonic seventh (7:1, 968.8 cents) synthesizing reedy cornet richness."
        ),
        HistoricalOrganStopSpec(
            id: "ORG-26", stopName: "Sifflote 1'", builderAndSchool: "Arp Schnitger · Stade 1675",
            family: .mutationRank, geometry: .openCylindrical, footageLabel: "1'", pitchMultiplier: 8.0,
            toepferScaleOffsetHalftones: 2.0, windPressureMmWater: 74.0, mouthCutUpRatio: 0.30,
            harmonicFormantEnvelope8: [1.0, 0.30, 0.12, 0.05, 0.02, 0.01, 0.01, 0.01],
            voicingNotes: "Pure 8:1 flute rank imparting crystalline bell-like high shimmer."
        ),
        HistoricalOrganStopSpec(
            id: "ORG-27", stopName: "None 8/9'", builderAndSchool: "Charles Mutin · Paris 1905",
            family: .mutationRank, geometry: .openCylindrical, footageLabel: "8/9'", pitchMultiplier: 9.0,
            toepferScaleOffsetHalftones: 0.8, windPressureMmWater: 95.0, mouthCutUpRatio: 0.28,
            harmonicFormantEnvelope8: [1.0, 0.28, 0.12, 0.05, 0.02, 0.01, 0.01, 0.01],
            voicingNotes: "Pure 9:1 ninth harmonic completing the full overtone synthesis series."
        ),

        // 28..33: Mixtures (Mixtur / Scharff / Plein-Jeu / Sesquialtera / Grand Cornet / Zimbel)
        HistoricalOrganStopSpec(
            id: "ORG-28", stopName: "Mixtur IV-VI", builderAndSchool: "Arp Schnitger · Hamburg 1693",
            family: .mixtureChorus, geometry: .openCylindrical, footageLabel: "IV-VI", pitchMultiplier: 4.0,
            toepferScaleOffsetHalftones: -1.5, windPressureMmWater: 78.0, mouthCutUpRatio: 0.23,
            harmonicFormantEnvelope8: [0.85, 1.0, 0.92, 0.78, 0.62, 0.45, 0.32, 0.20],
            voicingNotes: "Octave-and-fifth chorus breaking back systematically to crown the Hauptwerk."
        ),
        HistoricalOrganStopSpec(
            id: "ORG-29", stopName: "Scharff IV", builderAndSchool: "Gottfried Silbermann · Freiberg 1714",
            family: .mixtureChorus, geometry: .openCylindrical, footageLabel: "IV", pitchMultiplier: 6.0,
            toepferScaleOffsetHalftones: -2.0, windPressureMmWater: 82.0, mouthCutUpRatio: 0.22,
            harmonicFormantEnvelope8: [0.75, 0.95, 1.0, 0.88, 0.70, 0.52, 0.36, 0.24],
            voicingNotes: "High-pitched bright mixture giving polyphonic voices razor articulation."
        ),
        HistoricalOrganStopSpec(
            id: "ORG-30", stopName: "Plein-Jeu V", builderAndSchool: "Francois-Henri Clicquot · Poitiers 1790",
            family: .mixtureChorus, geometry: .openCylindrical, footageLabel: "V", pitchMultiplier: 4.0,
            toepferScaleOffsetHalftones: -0.5, windPressureMmWater: 88.0, mouthCutUpRatio: 0.25,
            harmonicFormantEnvelope8: [0.90, 1.0, 0.88, 0.72, 0.54, 0.38, 0.24, 0.15],
            voicingNotes: "Combined Fourniture and Cymbale shimmering over classical Montre 16'-8'-4'."
        ),
        HistoricalOrganStopSpec(
            id: "ORG-31", stopName: "Sesquialtera II", builderAndSchool: "Arp Schnitger · Zwolle 1721",
            family: .mixtureChorus, geometry: .openCylindrical, footageLabel: "II (2-2/3'+1-3/5')", pitchMultiplier: 3.0,
            toepferScaleOffsetHalftones: 0.2, windPressureMmWater: 80.0, mouthCutUpRatio: 0.26,
            harmonicFormantEnvelope8: [1.0, 0.62, 0.88, 0.40, 0.76, 0.25, 0.14, 0.08],
            voicingNotes: "Principal-scaled fifth and third compound rank for cantus firmus projection."
        ),
        HistoricalOrganStopSpec(
            id: "ORG-32", stopName: "Grand Cornet V", builderAndSchool: "Dom Bedos de Celles · Treatise 1778",
            family: .mixtureChorus, geometry: .openCylindrical, footageLabel: "V (8'-4'-2-2/3'-2'-1-3/5')", pitchMultiplier: 2.0,
            toepferScaleOffsetHalftones: 4.2, windPressureMmWater: 88.0, mouthCutUpRatio: 0.32,
            harmonicFormantEnvelope8: [1.0, 0.94, 0.86, 0.78, 0.72, 0.42, 0.22, 0.12],
            voicingNotes: "Mounted five-rank wide flute synthesizer reinforcing treble reed power."
        ),
        HistoricalOrganStopSpec(
            id: "ORG-33", stopName: "Zimbel III", builderAndSchool: "Michael Praetorius · Syntagma 1619",
            family: .mixtureChorus, geometry: .openCylindrical, footageLabel: "III", pitchMultiplier: 8.0,
            toepferScaleOffsetHalftones: -2.4, windPressureMmWater: 70.0, mouthCutUpRatio: 0.22,
            harmonicFormantEnvelope8: [0.68, 0.86, 1.0, 0.94, 0.82, 0.66, 0.48, 0.34],
            voicingNotes: "High repeating treble mixture adding metallic bell-cluster sparkle."
        ),

        // 34..40: Reeds (Posaune / Trompette / Bombard / Cromorne / Hautbois / Vox Humana / Regal)
        HistoricalOrganStopSpec(
            id: "ORG-34", stopName: "Posaune 16'", builderAndSchool: "Arp Schnitger · Hamburg 1693",
            family: .lingualReed, geometry: .invertedConicalReed, footageLabel: "16'", pitchMultiplier: 0.5,
            toepferScaleOffsetHalftones: 1.5, windPressureMmWater: 82.0, mouthCutUpRatio: 0.0,
            harmonicFormantEnvelope8: [0.85, 1.0, 0.94, 0.86, 0.78, 0.66, 0.54, 0.42],
            voicingNotes: "Full-length wooden and tin resonators delivering thunderous baroque pedal bite."
        ),
        HistoricalOrganStopSpec(
            id: "ORG-35", stopName: "Trompette 8'", builderAndSchool: "Francois-Henri Clicquot · Poitiers 1790",
            family: .lingualReed, geometry: .invertedConicalReed, footageLabel: "8'", pitchMultiplier: 1.0,
            toepferScaleOffsetHalftones: 1.0, windPressureMmWater: 92.0, mouthCutUpRatio: 0.0,
            harmonicFormantEnvelope8: [0.80, 0.96, 1.0, 0.92, 0.84, 0.72, 0.60, 0.48],
            voicingNotes: "Open French shallots and wide tin bells producing fiery brass fanfare."
        ),
        HistoricalOrganStopSpec(
            id: "ORG-36", stopName: "Bombarde 16'", builderAndSchool: "Aristide Cavaille-Coll · Saint-Sulpice 1862",
            family: .lingualReed, geometry: .invertedConicalReed, footageLabel: "16'", pitchMultiplier: 0.5,
            toepferScaleOffsetHalftones: 2.2, windPressureMmWater: 155.0, mouthCutUpRatio: 0.0,
            harmonicFormantEnvelope8: [0.92, 1.0, 0.96, 0.90, 0.82, 0.74, 0.64, 0.52],
            voicingNotes: "High-pressure divided-windchest reed anchor of the French symphonic tutti."
        ),
        HistoricalOrganStopSpec(
            id: "ORG-37", stopName: "Cromorne 8'", builderAndSchool: "Dom Bedos de Celles · Treatise 1778",
            family: .lingualReed, geometry: .fractionalCylindricalReed, footageLabel: "8'", pitchMultiplier: 1.0,
            toepferScaleOffsetHalftones: -2.0, windPressureMmWater: 84.0, mouthCutUpRatio: 0.0,
            harmonicFormantEnvelope8: [0.95, 0.22, 1.0, 0.20, 0.82, 0.18, 0.54, 0.14],
            voicingNotes: "Half-length cylindrical resonators emphasizing odd clarinet-like formants."
        ),
        HistoricalOrganStopSpec(
            id: "ORG-38", stopName: "Basson-Hautbois 8'", builderAndSchool: "Aristide Cavaille-Coll · Sainte-Clotilde 1859",
            family: .lingualReed, geometry: .invertedConicalReed, footageLabel: "8'", pitchMultiplier: 1.0,
            toepferScaleOffsetHalftones: -1.8, windPressureMmWater: 102.0, mouthCutUpRatio: 0.0,
            harmonicFormantEnvelope8: [0.76, 0.88, 1.0, 0.84, 0.62, 0.40, 0.26, 0.16],
            voicingNotes: "Expressive capped oboe voice central to Cesar Franck's symphonic chorales."
        ),
        HistoricalOrganStopSpec(
            id: "ORG-39", stopName: "Vox Humana 8'", builderAndSchool: "Gottfried Silbermann · Freiberg 1714",
            family: .lingualReed, geometry: .fractionalCylindricalReed, footageLabel: "8'", pitchMultiplier: 1.0,
            toepferScaleOffsetHalftones: -3.2, windPressureMmWater: 80.0, mouthCutUpRatio: 0.0,
            harmonicFormantEnvelope8: [0.62, 0.78, 1.0, 0.94, 0.74, 0.48, 0.28, 0.16],
            voicingNotes: "Quarter-length capped resonators clustering formants near human vowel bands."
        ),
        HistoricalOrganStopSpec(
            id: "ORG-40", stopName: "Trichterregal 8'", builderAndSchool: "Arp Schnitger · Norden 1688",
            family: .lingualReed, geometry: .fractionalCylindricalReed, footageLabel: "8'", pitchMultiplier: 1.0,
            toepferScaleOffsetHalftones: -4.0, windPressureMmWater: 74.0, mouthCutUpRatio: 0.0,
            harmonicFormantEnvelope8: [0.48, 0.68, 0.88, 1.0, 0.94, 0.82, 0.66, 0.50],
            voicingNotes: "Funnel-shaped fractional resonators producing buzzing renaissance snarls."
        )
    ]

    /// 针对指定音栓、MIDI 音高与环境温度（摄氏度）解算 Töpfer 管径、端面校正管长、伯努利射流速度与 Fletcher 哨声驱动数
    public static func computePipeScalingPhysics(
        stop: HistoricalOrganStopSpec,
        midiNote: Int,
        ambientTempCelsius: Double = 20.0
    ) -> OrganPipeScalingPhysicsReport {
        let clampedMidi = min(max(midiNote, 24), 108)
        let baseHz = 440.0 * Foundation.pow(2.0, (Double(clampedMidi) - 69.0) / 12.0)
        let speakingHz = max(16.0, baseHz * stop.pitchMultiplier)
        let soundSpeed = 331.3 * Foundation.sqrt(1.0 + ambientTempCelsius / 273.15)

        // Johann Gottlob Töpfer (1833) 标准标度：C2 (MIDI 36) 8' 管内径 155.5 mm，每 16 半音减半 (1 : sqrt(8))
        let effectiveSemitoneFromC2 = Double(clampedMidi - 36) + 12.0 * log2(max(0.25, stop.pitchMultiplier)) - stop.toepferScaleOffsetHalftones
        let diameterMm = 155.5 * Foundation.pow(2.0, -effectiveSemitoneFromC2 / 16.0)

        // 依据管腔开闭几何计算声学波长长度与端面校正（0.6 * D 管口校正 + 唇口修正）
        let halfWaveMm = (soundSpeed / (2.0 * speakingHz)) * 1000.0
        let rawBodyMm: Double
        switch stop.geometry {
        case .openCylindrical, .taperedConical:
            rawBodyMm = max(18.0, halfWaveMm - 1.65 * diameterMm)
        case .stoppedCylindrical:
            rawBodyMm = max(14.0, halfWaveMm * 0.5 - 0.85 * diameterMm)
        case .chimneyHalfStopped:
            rawBodyMm = max(16.0, halfWaveMm * 0.56 - 0.80 * diameterMm)
        case .overblowingHarmonic:
            rawBodyMm = max(36.0, halfWaveMm * 2.0 - 1.75 * diameterMm)
        case .invertedConicalReed:
            rawBodyMm = max(24.0, halfWaveMm * 0.88)
        case .fractionalCylindricalReed:
            rawBodyMm = max(15.0, halfWaveMm * 0.25)
        }

        // 伯努利喷流速度：1 mmH2O = 9.80665 Pa，空气密度 rho = 1.204 kg/m^3
        let pressurePa = max(100.0, stop.windPressureMmWater * 9.80665)
        let jetVelMps = Foundation.sqrt(2.0 * pressurePa / 1.204)

        // Fletcher 哨口喷流驱动数 I = v_jet / (f * W_cutup)
        let mouthWidthMeters = max(0.004, (Double.pi * (diameterMm / 1000.0)) * 0.25)
        let cutUpMeters = max(0.0015, mouthWidthMeters * max(0.18, stop.mouthCutUpRatio))
        let fletcherNum = stop.family == .lingualReed
            ? 2.25
            : min(6.0, max(0.5, jetVelMps / max(0.01, speakingHz * cutUpMeters)))

        // 低切高比 + 中低风压产生更明显的巴洛克起音吐音（Chiff）
        let chiff = stop.family == .lingualReed
            ? 0.22
            : min(1.0, max(0.05, (0.38 - stop.mouthCutUpRatio) * 3.8 * (85.0 / max(50.0, stop.windPressureMmWater))))

        return OrganPipeScalingPhysicsReport(
            stopID: stop.id,
            midiNote: clampedMidi,
            speakingFrequencyHz: speakingHz,
            pipeInnerDiameterMm: diameterMm,
            acousticBodyLengthMm: rawBodyMm,
            bernoulliJetVelocityMps: jetVelMps,
            fletcherJetDriveNumber: fletcherNum,
            onsetChiffProminence: chiff
        )
    }

    /// 将用户拉出的多支音栓合成为完整管风琴合唱声谱，估算频谱质心与风箱耗气量
    public static func synthesizeRegistrationChorus(
        selectedStopIDs: [String],
        referenceFundamentalHz: Double = 130.8128
    ) -> OrganRegistrationChorusReport {
        let lookup = Dictionary(uniqueKeysWithValues: all40HistoricalStops.map { ($0.id, $0) })
        let chosen = selectedStopIDs.compactMap { lookup[$0] }
        guard !chosen.isEmpty else {
            return OrganRegistrationChorusReport(
                activeStopIDs: [],
                compositeSpectrum16: [Double](repeating: 0.0, count: 16),
                spectralCentroidHz: 0.0,
                estimatedWindDemandLitersPerSec: 0.0,
                registrationCharacterLabel: "Silent Windchest"
            )
        }

        var bins = [Double](repeating: 0.0, count: 16)
        var totalWind = 0.0

        for stop in chosen {
            let baseWeight = stop.family == .lingualReed ? 1.35 : (stop.family == .mixtureChorus ? 1.15 : 1.0)
            totalWind += (stop.windPressureMmWater / 80.0) * (1.2 / Foundation.sqrt(max(0.5, stop.pitchMultiplier)))

            for (hIdx, amp) in stop.harmonicFormantEnvelope8.enumerated() {
                let harmonicOrder = Int(Foundation.floor(Double(hIdx + 1) * stop.pitchMultiplier + 0.5))
                if harmonicOrder >= 1 && harmonicOrder <= 16 {
                    bins[harmonicOrder - 1] += amp * baseWeight
                }
            }
        }

        let maxBin = max(1.0e-6, bins.max() ?? 1.0)
        let normalized = bins.map { $0 / maxBin }

        var weightedFreq = 0.0
        var sumAmp = 0.0
        for (idx, amp) in normalized.enumerated() {
            let freq = referenceFundamentalHz * Double(idx + 1)
            weightedFreq += freq * amp
            sumAmp += amp
        }
        let centroid = weightedFreq / max(1.0e-6, sumAmp)

        let hasReed = chosen.contains { $0.family == .lingualReed }
        let hasMixture = chosen.contains { $0.family == .mixtureChorus }
        let label: String
        if hasReed && hasMixture {
            label = "Grand Tutti Plenum"
        } else if hasReed {
            label = "French Grand Jeu"
        } else if hasMixture {
            label = "Baroque Werkprinzip Plenum"
        } else if chosen.allSatisfy({ $0.family == .fluteFamily || $0.family == .mutationRank }) {
            label = "Consort Flute & Cornet"
        } else {
            label = "Foundation Principal Chorus"
        }

        return OrganRegistrationChorusReport(
            activeStopIDs: chosen.map(\.id),
            compositeSpectrum16: normalized,
            spectralCentroidHz: centroid,
            estimatedWindDemandLitersPerSec: totalWind,
            registrationCharacterLabel: label
        )
    }
}
