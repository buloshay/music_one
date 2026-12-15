import Foundation

/// 【职责说明】：描述 Huygens-Fokker Scala `.scl` 微音律音阶文件中单个音级的精确数学表达（纯律有理分数 $p/q$ 或十进制音分值）。
/// 【设计模式】：代数和类型/判别联合值对象（Algebraic Pitch Degree Value Object）。
/// 【设计原则】：遵循单一职责原则（SRP），保留原始整比分子分母以支持纯律 Tonnetz 谐波距离分析，拒绝过早有损浮点化。
public enum ScalaDegreeSpecification: Equatable, Hashable, Codable, Sendable {
    /// 纯律或毕达哥拉斯精确正整数比 $p/q$（如 `3/2`, `5/4`, `7/4`, `2/1`）
    case rationalRatio(numerator: Int64, denominator: Int64)
    /// 显式十进制音分值（Scala 规范：含小数点 `.` 的数字均按音分解释，如 `701.955` 或 `1200.0`）
    case explicitCents(Double)

    /// 该音级相对于主音 `1/1` (`0.0 cents`) 的精确音分跨度
    public var centsFromUnison: Double {
        switch self {
        case let .rationalRatio(num, den):
            let safeNum = Double(max(1, num))
            let safeDen = Double(max(1, den))
            return 1200.0 * Foundation.log2(safeNum / safeDen)
        case let .explicitCents(c):
            return c.isFinite ? c : 0.0
        }
    }

    /// 该音级相对于主音 `1/1` 的线性频率乘数比
    public var frequencyRatio: Double {
        switch self {
        case let .rationalRatio(num, den):
            return Double(max(1, num)) / Double(max(1, den))
        case let .explicitCents(c):
            let safeC = c.isFinite ? c : 0.0
            return Foundation.pow(2.0, safeC / 1200.0)
        }
    }

    /// 导出符合 `.scl` 文件行语法的规范字符串表示
    public var scalaLineToken: String {
        switch self {
        case let .rationalRatio(num, den):
            return den == 1 ? "\(num)/1" : "\(num)/\(den)"
        case let .explicitCents(c):
            return String(format: "%.6f", c)
        }
    }
}

/// 【职责说明】：封装完整 Huygens-Fokker Scala `.scl` 微音律音阶文档（标题描述、音级数组、形式等价倍频程如八度 `2/1` 或 Bohlen-Pierce 三倍频程 `3/1`）。
/// 【设计模式】：微音律文档模型值对象（Scala Scale Document Model）。
/// 【设计原则】：遵循值语义与并发安全（Sendable），隐式包含 `0.0 cents (1/1)` 起始度并显式暴露周期跨度音分。
public struct ScalaScaleDocument: Equatable, Codable, Sendable, Identifiable {
    /// 稳定标识键
    public let id: UUID
    /// 音阶英文学术描述行（`.scl` 第一个非注释行）
    public let scaleDescription: String
    /// 头部 `!` 注释元数据行集合
    public let headerComments: [String]
    /// 除隐式 `1/1 (0 cents)` 外的全部 $N$ 个音级定义（最后一个音级即为形式周期音程，如 `2/1` 或 `3/1`）
    public let degrees: [ScalaDegreeSpecification]

    /// 构造 Scala 音阶文档对象
    public init(
        id: UUID = UUID(),
        scaleDescription: String,
        headerComments: [String] = [],
        degrees: [ScalaDegreeSpecification]
    ) {
        self.id = id
        self.scaleDescription = scaleDescription
        self.headerComments = headerComments
        self.degrees = degrees
    }

    /// 音阶每个重复周期内的独立音级总数 $N$
    public var noteCountPerPeriod: Int {
        degrees.count
    }

    /// 形式周期音程（Formal Octave / Equave，最后一个音级的音分值，非空默认 `1200.0`）
    public var periodEquaveCents: Double {
        degrees.last?.centsFromUnison ?? 1200.0
    }

    /// 返回包含起始 `0.0 cents` 至周期终点的音分单调序列（长度 $N + 1$）
    public var cumulativeCentsWithUnison: [Double] {
        [0.0] + degrees.map(\.centsFromUnison)
    }
}

/// 【职责说明】：封装 Scala `.kbm` 键盘映射文件模型（映射表尺寸、MIDI 起止键范围、中心键、参考定音键与精确参考频率 Hz、以及未映射哑键 `x` 掩码）。
/// 【设计模式】：键盘拓扑映射值对象（Keyboard Mapping Specification Model）。
/// 【设计原则】：遵循单一职责原则（SRP），支持非十二度音阶（如 7 音甘美兰、13 音 Bohlen-Pierce、19/31/53-EDO）在 128 键 MIDI 键盘上的白键抽选或全连续线性平铺。
public struct ScalaKeyboardMappingDocument: Equatable, Codable, Sendable {
    /// 重复映射模式尺寸（`0` 代表按音阶音级数线性一对一连续映射）
    public let mappingPatternSize: Int
    /// 生效的最低 MIDI 键号（0..127）
    public let firstMidiKey: Int
    /// 生效的最高 MIDI 键号（0..127）
    public let lastMidiKey: Int
    /// 音阶第 0 级（`1/1` 主音）锚定的中心 MIDI 键号（典型中央 C `60`）
    public let middleZeroDegreeMidiKey: Int
    /// 指定绝对物理频率的参考 MIDI 键号（典型 A4 `69` 或 C4 `60`）
    public let referenceMidiKey: Int
    /// 参考 MIDI 键号的精确物理频率（Hz，如 `440.0`, `415.0`, `392.0`, `261.625565`）
    public let referenceFrequencyHz: Double
    /// 用作重复周期倍增的正式音阶音级序号（0 表示自动使用 `.scl` 的最后一个音级）
    public let formalOctaveScaleDegree: Int
    /// 长度为 `mappingPatternSize` 的音阶音级索引表（`nil` 对应 `.kbm` 中的 `'x'` 未映射静音键！）
    public let degreeMapEntries: [Int?]

    /// 构造标准线性 1:1 连续映射或自定义抽选键盘映射表
    public init(
        mappingPatternSize: Int = 0,
        firstMidiKey: Int = 0,
        lastMidiKey: Int = 127,
        middleZeroDegreeMidiKey: Int = 60,
        referenceMidiKey: Int = 69,
        referenceFrequencyHz: Double = 440.0,
        formalOctaveScaleDegree: Int = 0,
        degreeMapEntries: [Int?] = []
    ) {
        self.mappingPatternSize = max(0, mappingPatternSize)
        self.firstMidiKey = min(max(firstMidiKey, 0), 127)
        self.lastMidiKey = min(max(lastMidiKey, self.firstMidiKey), 127)
        self.middleZeroDegreeMidiKey = min(max(middleZeroDegreeMidiKey, 0), 127)
        self.referenceMidiKey = min(max(referenceMidiKey, 0), 127)
        self.referenceFrequencyHz = (referenceFrequencyHz.isFinite && referenceFrequencyHz > 8.0) ? referenceFrequencyHz : 440.0
        self.formalOctaveScaleDegree = max(0, formalOctaveScaleDegree)
        self.degreeMapEntries = degreeMapEntries
    }

    /// 默认以 `C4 (MIDI 60) = 261.6255653 Hz` 为主音 `1/1` 的全键盘连续线性映射配置
    public static let standardLinearC4Mapping = ScalaKeyboardMappingDocument(
        mappingPatternSize: 0,
        firstMidiKey: 0,
        lastMidiKey: 127,
        middleZeroDegreeMidiKey: 60,
        referenceMidiKey: 60,
        referenceFrequencyHz: 261.6255653005986,
        formalOctaveScaleDegree: 0,
        degreeMapEntries: []
    )
}

/// 【职责说明】：表示 Open Sound Control (OSC 1.1) 协议支持的类型化原子参数载荷枚举。
/// 【设计模式】：代数联合协议参数枚举（OSC 1.1 Typed Argument Sum Type）。
/// 【设计原则】：遵循开闭原则（OCP），完整覆盖 `i` (Int32), `f` (Float32), `s` (String), `b` (Blob), `h` (Int64), `t` (NTP Timetag), `d` (Float64), `T`/`F`/`N`/`I` 十一类标准标签。
public enum OscTypedArgument: Equatable, Hashable, Sendable {
    /// 32 位有符号大端整数 (`'i'`)
    case int32(Int32)
    /// 32 位 IEEE-754 单精度浮点 (`'f'`)
    case float32(Float)
    /// 4 字节对齐的零终止 UTF-8 字符串 (`'s'`)
    case string(String)
    /// 前置 32 位长度的 4 字节对齐二进制块 (`'b'`)
    case blob(Data)
    /// 64 位有符号大端整数 (`'h'`)
    case int64(Int64)
    /// 64 位 NTP 绝对定点时间戳 (`'t'`，高 32 位自 1900 年秒数，低 32 位分数秒；`1` 代表立即执行 Immediately)
    case ntpTimetag(UInt64)
    /// 64 位 IEEE-754 双精度浮点 (`'d'`)
    case float64(Double)
    /// 无字节载荷布尔真 (`'T'`)
    case boolTrue
    /// 无字节载荷布尔假 (`'F'`)
    case boolFalse
    /// 无字节载荷空值 (`'N'`)
    case nullValue
    /// 无字节载荷脉冲触发器 (`'I'` Infinitum / Impulse Bang)
    case impulseBang

    /// 对应的 OSC 1.1 单字符类型标签（Type Tag Character）
    public var oscTypeTagCharacter: Character {
        switch self {
        case .int32: return "i"
        case .float32: return "f"
        case .string: return "s"
        case .blob: return "b"
        case .int64: return "h"
        case .ntpTimetag: return "t"
        case .float64: return "d"
        case .boolTrue: return "T"
        case .boolFalse: return "F"
        case .nullValue: return "N"
        case .impulseBang: return "I"
        }
    }

    /// 若参数可强制解释为双精度数值（供 24 项钟表参数路由消费），返回其 `Double` 值
    public var numericDoubleValue: Double? {
        switch self {
        case let .int32(v): return Double(v)
        case let .float32(v): return Double(v)
        case let .int64(v): return Double(v)
        case let .float64(v): return v
        case .boolTrue, .impulseBang: return 1.0
        case .boolFalse: return 0.0
        default: return nil
        }
    }
}

/// 【职责说明】：表示单条 OSC 1.1 地址模式加参数列表报文（如 `/polybox/param/masterTempoBpm ,f 108.5`）。
/// 【设计模式】：不可变网络/进程间控制命令对象（Immutable OSC Command Message）。
/// 【设计原则】：遵循单一职责原则（SRP），完全独立于底层传输层，可用于本地硬件表面环回、AUv3 IPC 或离线自动化脚本。
public struct OscMessagePacket: Equatable, Sendable, Identifiable {
    /// 唯一报文跟踪 ID
    public let id: UUID
    /// 以 `'/'` 开头的层级地址模式字符串（如 `"/polybox/rotor/1/sides"`）
    public let addressPattern: String
    /// 有序强类型参数列表
    public let arguments: [OscTypedArgument]

    /// 构造 OSC 1.1 消息帧
    public init(id: UUID = UUID(), addressPattern: String, arguments: [OscTypedArgument] = []) {
        self.id = id
        self.addressPattern = addressPattern.hasPrefix("/") ? addressPattern : "/\(addressPattern)"
        self.arguments = arguments
    }

    /// 拼接带前导逗号 `,` 的 OSC 类型标签串（如 `",ifsT"`）
    public var typeTagString: String {
        "," + String(arguments.map(\.oscTypeTagCharacter))
    }
}

/// 【职责说明】：表示带 64 位 NTP 原子调度时戳与递归子元素（消息或嵌套子包）的 OSC 1.1 `#bundle` 复合帧。
/// 【设计模式】：组合模式（GoF Composite Pattern — Bundle contains Leaf Messages or Nested Child Bundles）。
/// 【设计原则】：遵循里氏替换原则（LSP），支持样本级原子参数组事务同步下发。
public struct OscBundlePacket: Equatable, Sendable {
    /// 【职责说明】：描述 OSC 1.1 组合包内部递归子元素（叶子消息或嵌套子包）的和类型。
    /// 【设计模式】：组合模式节点判别枚举（Composite Node Sum Type）。
    /// 【设计原则】：遵循里氏替换原则（LSP），使任意深度的嵌套事务包共享一致遍历契约。
    public enum Element: Equatable, Sendable {
        /// 叶子单条 OSC 消息
        case message(OscMessagePacket)
        /// 递归嵌套子 Bundle
        case nestedBundle(OscBundlePacket)
    }

    /// 64 位 NTP 执行时戳（`0x00000000_00000001` 代表立即原子执行）
    public let ntpTimetag: UInt64
    /// 包内有序子元素数组
    public let elements: [Element]

    /// 构造 OSC `#bundle` 原子事务包
    public init(ntpTimetag: UInt64 = 1, elements: [Element]) {
        self.ntpTimetag = ntpTimetag
        self.elements = elements
    }

    /// 递归展平提取该 Bundle 及其所有嵌套子 Bundle 内的全部叶子消息（附带生效 NTP 时戳）
    public func flattenedMessages() -> [(timetag: UInt64, message: OscMessagePacket)] {
        var out: [(UInt64, OscMessagePacket)] = []
        for el in elements {
            switch el {
            case let .message(msg):
                out.append((ntpTimetag, msg))
            case let .nestedBundle(sub):
                out.append(contentsOf: sub.flattenedMessages())
            }
        }
        return out
    }
}

/// 【职责说明】：统一提供 Scala `.scl`、`.kbm` 键盘映射、AnaMark `.tun` v2.00 微音律文件互转以及 Open Sound Control (OSC 1.1) 二进制编解码与通配符路由的协议引擎。
/// 【设计模式】：多格式编解码器与通配符地址路由器（Multi-Codec & Wildcard Address Router）。
/// 【设计原则】：遵循开闭原则（OCP）与防御性解析原则，对任意畸形文本或截断二进制包均抛出强类型 `PolyBoxError` 绝不崩溃。
public struct ScalaKbmAnaMarkAndOscCodec: Sendable {

    /// 构造无状态微音律文件与 OSC 协议引擎
    public init() {}

    // MARK: - 1. Scala (.scl) 解析与序列化

    /// 解析标准 Huygens-Fokker `.scl` 文本为 `ScalaScaleDocument`
    public static func parseScalaScl(_ text: String) throws -> ScalaScaleDocument {
        let rawLines = text.components(separatedBy: .newlines)
        var comments: [String] = []
        var nonCommentLines: [String] = []

        for line in rawLines {
            let trimmedLead = line.trimmingCharacters(in: .whitespaces)
            if trimmedLead.hasPrefix("!") {
                let body = String(trimmedLead.dropFirst()).trimmingCharacters(in: .whitespaces)
                if !body.isEmpty {
                    comments.append(body)
                }
                continue
            }
            // 按 Scala 规范：描述行与计数行之后的音级行允许空行跳过，但第 1 个非 `!` 行即使为空也可能是空标题行
            if nonCommentLines.isEmpty {
                nonCommentLines.append(trimmedLead)
            } else if !trimmedLead.isEmpty {
                nonCommentLines.append(trimmedLead)
            }
        }

        guard nonCommentLines.count >= 2 else {
            throw PolyBoxError.presetCorruptedOrTampered(reason: "Scala .scl file missing description or note count line.")
        }

        let descriptionLine = nonCommentLines[0].isEmpty ? "Untitled Microtonal Scale" : nonCommentLines[0]
        let countToken = nonCommentLines[1].split(whereSeparator: \.isWhitespace).first.map(String.init) ?? ""
        guard let expectedCount = Int(countToken), expectedCount >= 0, expectedCount <= 512 else {
            throw PolyBoxError.presetCorruptedOrTampered(reason: "Invalid Scala .scl note count token: \(countToken)")
        }

        if expectedCount == 0 {
            return ScalaScaleDocument(scaleDescription: descriptionLine, headerComments: comments, degrees: [])
        }

        var degrees: [ScalaDegreeSpecification] = []
        degrees.reserveCapacity(expectedCount)

        for line in nonCommentLines.dropFirst(2) {
            if degrees.count >= expectedCount { break }
            // Scala 音级行允许前导空白，首个空白分隔词即为音高规格，后续文字视为行内注释忽略
            guard let pitchTokenSub = line.split(whereSeparator: \.isWhitespace).first else { continue }
            let token = String(pitchTokenSub)

            if token.contains(".") {
                guard let cents = Double(token), cents.isFinite else {
                    throw PolyBoxError.presetCorruptedOrTampered(reason: "Malformed cents value in .scl: \(token)")
                }
                degrees.append(.explicitCents(cents))
            } else if token.contains("/") {
                let parts = token.split(separator: "/", omittingEmptySubsequences: false)
                guard parts.count == 2,
                      let num = Int64(parts[0]),
                      let den = Int64(parts[1]),
                      num > 0,
                      den > 0 else {
                    throw PolyBoxError.presetCorruptedOrTampered(reason: "Malformed rational ratio in .scl: \(token)")
                }
                degrees.append(.rationalRatio(numerator: num, denominator: den))
            } else {
                // Scala 规范：既无 '.' 又无 '/' 的正整数 N 严格代表整倍频谐波比 N/1（如 '2' == 2/1 == 1200 cents！）
                guard let harmonicInt = Int64(token), harmonicInt > 0 else {
                    throw PolyBoxError.presetCorruptedOrTampered(reason: "Malformed integer harmonic token in .scl: \(token)")
                }
                degrees.append(.rationalRatio(numerator: harmonicInt, denominator: 1))
            }
        }

        guard degrees.count == expectedCount else {
            throw PolyBoxError.presetCorruptedOrTampered(
                reason: "Scala .scl declared \(expectedCount) degrees but provided only \(degrees.count)."
            )
        }

        return ScalaScaleDocument(
            scaleDescription: descriptionLine,
            headerComments: comments,
            degrees: degrees
        )
    }

    /// 将 `ScalaScaleDocument` 序列化为规范 `.scl` 文本
    public static func serializeScalaScl(_ doc: ScalaScaleDocument, fileNameHint: String = "polybox_scale.scl") -> String {
        var lines: [String] = ["! \(fileNameHint)"]
        for c in doc.headerComments {
            lines.append("! \(c)")
        }
        lines.append("!")
        lines.append(doc.scaleDescription)
        lines.append(" \(doc.degrees.count)")
        lines.append("!")
        for deg in doc.degrees {
            lines.append(" \(deg.scalaLineToken)")
        }
        return lines.joined(separator: "\n") + "\n"
    }

    // MARK: - 2. Scala Keyboard Mapping (.kbm) 解析、序列化与 128 键频率解算

    /// 解析 Scala `.kbm` 键盘映射文件文本
    public static func parseScalaKbm(_ text: String) throws -> ScalaKeyboardMappingDocument {
        let dataLines = text
            .components(separatedBy: .newlines)
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty && !$0.hasPrefix("!") }

        guard dataLines.count >= 7 else {
            throw PolyBoxError.presetCorruptedOrTampered(reason: "Scala .kbm requires at least 7 header parameter lines.")
        }

        func parseFirstInt(_ idx: Int) throws -> Int {
            let tok = dataLines[idx].split(whereSeparator: \.isWhitespace).first.map(String.init) ?? ""
            guard let v = Int(tok) else {
                throw PolyBoxError.presetCorruptedOrTampered(reason: "Invalid integer on .kbm parameter line \(idx + 1): \(tok)")
            }
            return v
        }

        let mapSize = try parseFirstInt(0)
        let firstMidi = try parseFirstInt(1)
        let lastMidi = try parseFirstInt(2)
        let middleKey = try parseFirstInt(3)
        let refKey = try parseFirstInt(4)

        let refFreqTok = dataLines[5].split(whereSeparator: \.isWhitespace).first.map(String.init) ?? ""
        guard let refHz = Double(refFreqTok), refHz.isFinite, refHz > 1.0 else {
            throw PolyBoxError.presetCorruptedOrTampered(reason: "Invalid reference frequency in .kbm: \(refFreqTok)")
        }
        let formalOctDeg = try parseFirstInt(6)

        var entries: [Int?] = []
        if mapSize > 0 {
            for line in dataLines.dropFirst(7) {
                if entries.count >= mapSize { break }
                let tok = line.split(whereSeparator: \.isWhitespace).first.map(String.init) ?? ""
                if tok.lowercased() == "x" {
                    entries.append(nil)
                } else if let degIdx = Int(tok), degIdx >= 0 {
                    entries.append(degIdx)
                } else {
                    throw PolyBoxError.presetCorruptedOrTampered(reason: "Invalid degree mapping entry in .kbm: \(tok)")
                }
            }
            while entries.count < mapSize {
                entries.append(nil)
            }
        }

        return ScalaKeyboardMappingDocument(
            mappingPatternSize: mapSize,
            firstMidiKey: firstMidi,
            lastMidiKey: lastMidi,
            middleZeroDegreeMidiKey: middleKey,
            referenceMidiKey: refKey,
            referenceFrequencyHz: refHz,
            formalOctaveScaleDegree: formalOctDeg,
            degreeMapEntries: entries
        )
    }

    /// 将 `ScalaKeyboardMappingDocument` 导出为标准 `.kbm` 文件文本
    public static func serializeScalaKbm(_ kbm: ScalaKeyboardMappingDocument) -> String {
        var lines: [String] = [
            "! PolyBox Horology Microtonal Keyboard Mapping (.kbm)",
            "\(kbm.mappingPatternSize)",
            "\(kbm.firstMidiKey)",
            "\(kbm.lastMidiKey)",
            "\(kbm.middleZeroDegreeMidiKey)",
            "\(kbm.referenceMidiKey)",
            String(format: "%.6f", kbm.referenceFrequencyHz),
            "\(kbm.formalOctaveScaleDegree)",
            "! Mapping entries:"
        ]
        for entry in kbm.degreeMapEntries {
            if let d = entry {
                lines.append("\(d)")
            } else {
                lines.append("x")
            }
        }
        return lines.joined(separator: "\n") + "\n"
    }

    /// 联合 `.scl` 音阶与 `.kbm` 键盘映射精确解算全部 128 个 MIDI 键位的物理频率（Hz；对于未映射静音键 `'x'` 返回 `nil`）
    public static func resolve128MidiKeyFrequenciesHz(
        scale: ScalaScaleDocument,
        mapping: ScalaKeyboardMappingDocument = .standardLinearC4Mapping
    ) -> [Double?] {
        let nDegrees = max(1, scale.degrees.count)
        let cumulativeCents = scale.cumulativeCentsWithUnison
        let octDeg = (mapping.formalOctaveScaleDegree > 0 && mapping.formalOctaveScaleDegree <= nDegrees)
            ? mapping.formalOctaveScaleDegree
            : nDegrees
        let periodCents = cumulativeCents[octDeg]

        // 计算任意给定 MIDI 键相对于 middleZeroDegreeMidiKey 的总音分偏移（nil 代表落在 'x' 哑键或超出起止范围）
        func relativeCentsFromMiddle(forMidiKey key: Int, ignoreRangeBounds: Bool = false) -> Double? {
            if !ignoreRangeBounds && (key < mapping.firstMidiKey || key > mapping.lastMidiKey) {
                return nil
            }
            let offset = key - mapping.middleZeroDegreeMidiKey

            if mapping.mappingPatternSize == 0 || mapping.degreeMapEntries.isEmpty {
                // 连续线性映射：每 octDeg 个键跨过一个 periodCents
                var q = offset / octDeg
                var r = offset % octDeg
                if r < 0 {
                    r += octDeg
                    q -= 1
                }
                return Double(q) * periodCents + cumulativeCents[r]
            } else {
                let patSize = mapping.mappingPatternSize
                var q = offset / patSize
                var r = offset % patSize
                if r < 0 {
                    r += patSize
                    q -= 1
                }
                guard r < mapping.degreeMapEntries.count, let mappedDeg = mapping.degreeMapEntries[r] else {
                    return nil
                }
                let extraPeriods = mappedDeg / octDeg
                let withinDeg = mappedDeg % octDeg
                return Double(q + extraPeriods) * periodCents + cumulativeCents[withinDeg]
            }
        }

        // 先求出 referenceMidiKey 相对于 middleZeroDegreeMidiKey 的音分偏移，从而反推出 middleZeroDegreeMidiKey 的绝对频率 f_middle！
        let refOffsetCents = relativeCentsFromMiddle(forMidiKey: mapping.referenceMidiKey, ignoreRangeBounds: true)
            ?? (Double(mapping.referenceMidiKey - mapping.middleZeroDegreeMidiKey) * (periodCents / Double(octDeg)))
        let middleZeroHz = mapping.referenceFrequencyHz * Foundation.pow(2.0, -refOffsetCents / 1200.0)

        return (0..<128).map { key in
            guard let relCents = relativeCentsFromMiddle(forMidiKey: key, ignoreRangeBounds: false) else {
                return nil
            }
            return middleZeroHz * Foundation.pow(2.0, relCents / 1200.0)
        }
    }

    // MARK: - 3. AnaMark v2.00 (.tun) 调音表双向编解码

    /// 将 128 键物理频率表导出为行业通用合成器微音律格式 AnaMark `.tun` v2.00（基准 `MIDI 0 = 8.175798915643707 Hz` 之上的精确音分表）
    public static func serializeAnaMarkTunV200(
        scaleTitle: String,
        frequencies128Hz: [Double?]
    ) -> String {
        let cMinus1RefHz = 8.175798915643707
        var lines: [String] = [
            "; AnaMark V2.00 Microtonal Tuning Table generated by PolyBox",
            "[Scale Begin]",
            "Format= \"AnaMark-TUN\"",
            "FormatVersion= 200",
            "FormatSpecs= \"http://www.mark-henning.de/eternity/tuningspecs.html\"",
            "",
            "[Info]",
            "Name= \"\(scaleTitle.replacingOccurrences(of: "\"", with: "'"))\"",
            "",
            "[Exact Tuning]"
        ]

        for key in 0..<128 {
            let fallbackHz = 440.0 * Foundation.pow(2.0, (Double(key) - 69.0) / 12.0)
            let hz = (key < frequencies128Hz.count ? frequencies128Hz[key] : nil) ?? fallbackHz
            let safeHz = max(0.5, hz)
            let centsAboveNote0 = 1200.0 * Foundation.log2(safeHz / cMinus1RefHz)
            lines.append(String(format: "note %d=%.6f", key, centsAboveNote0))
        }

        lines.append("")
        lines.append("[Scale End]")
        return lines.joined(separator: "\n") + "\n"
    }

    /// 解析 AnaMark `.tun`（支持 `[Tuning]` 整数音分节与 `[Exact Tuning]` 亚音分浮点节）还原 128 键物理频率表（Hz）
    public static func parseAnaMarkTun(_ text: String) throws -> (scaleName: String, frequencies128Hz: [Double]) {
        let cMinus1RefHz = 8.175798915643707
        var freqs: [Double] = (0..<128).map { key in
            440.0 * Foundation.pow(2.0, (Double(key) - 69.0) / 12.0)
        }
        var parsedAnyNote = false
        var parsedName = "Imported AnaMark Tuning"
        var activeSection = ""

        for rawLine in text.components(separatedBy: .newlines) {
            let line = rawLine.trimmingCharacters(in: .whitespaces)
            if line.isEmpty || line.hasPrefix(";") { continue }
            if line.hasPrefix("[") && line.hasSuffix("]") {
                activeSection = line.lowercased()
                continue
            }

            if let eqIdx = line.firstIndex(of: "=") {
                let lhs = line[..<eqIdx].trimmingCharacters(in: .whitespaces).lowercased()
                let rhs = line[line.index(after: eqIdx)...].trimmingCharacters(in: .whitespaces)

                if activeSection == "[info]" && lhs == "name" {
                    parsedName = rhs.trimmingCharacters(in: CharacterSet(charactersIn: "\""))
                } else if (activeSection == "[exact tuning]" || activeSection == "[tuning]") && lhs.hasPrefix("note ") {
                    let idxStr = lhs.dropFirst(5).trimmingCharacters(in: .whitespaces)
                    if let noteIdx = Int(idxStr), (0..<128).contains(noteIdx), let centsVal = Double(rhs), centsVal.isFinite {
                        freqs[noteIdx] = cMinus1RefHz * Foundation.pow(2.0, centsVal / 1200.0)
                        parsedAnyNote = true
                    }
                }
            }
        }

        guard parsedAnyNote else {
            throw PolyBoxError.presetCorruptedOrTampered(reason: "AnaMark .tun file contained no valid [Exact Tuning] or [Tuning] note entries.")
        }
        return (parsedName, freqs)
    }

    // MARK: - 4. Open Sound Control (OSC 1.1) 4 字节对齐二进制编解码与通配符匹配

    /// 将 UTF-8 字符串按 OSC 1.1 规范编码为至少含 1 个 `\0` 终止符且总字节数为 4 的整数倍的数据块
    public static func encodeOscPaddedString(_ value: String) -> Data {
        var bytes = Array(value.utf8)
        bytes.append(0x00)
        while (bytes.count % 4) != 0 {
            bytes.append(0x00)
        }
        return Data(bytes)
    }

    /// 从二进制偏移处读取一个 4 字节对齐的零终止 OSC 字符串并推进游标
    private static func readOscPaddedString(from data: Data, cursor: inout Int) throws -> String {
        guard cursor < data.count else {
            throw PolyBoxError.presetCorruptedOrTampered(reason: "OSC stream truncated before string start.")
        }
        var nulPos: Int?
        for idx in cursor..<data.count where data[idx] == 0x00 {
            nulPos = idx
            break
        }
        guard let endPos = nulPos else {
            throw PolyBoxError.presetCorruptedOrTampered(reason: "OSC string missing NUL terminator.")
        }
        let slice = data[cursor..<endPos]
        guard let str = String(data: slice, encoding: .utf8) else {
            throw PolyBoxError.presetCorruptedOrTampered(reason: "OSC string is not valid UTF-8.")
        }
        // 含 NUL 字节后向上对齐至 4 字节边界
        let rawConsumed = (endPos - cursor) + 1
        let alignedConsumed = ((rawConsumed + 3) / 4) * 4
        guard cursor + alignedConsumed <= data.count else {
            throw PolyBoxError.presetCorruptedOrTampered(reason: "OSC string 4-byte padding truncated.")
        }
        cursor += alignedConsumed
        return str
    }

    /// 序列化单条 `OscMessagePacket` 为标准大端字节序 4 字节对齐 OSC 1.1 二进制帧
    public static func encodeOscMessage(_ message: OscMessagePacket) -> Data {
        var out = Data()
        out.append(encodeOscPaddedString(message.addressPattern))
        out.append(encodeOscPaddedString(message.typeTagString))

        for arg in message.arguments {
            switch arg {
            case let .int32(v):
                var be = v.bigEndian
                withUnsafeBytes(of: &be) { out.append(contentsOf: $0) }
            case let .float32(v):
                var be = v.bitPattern.bigEndian
                withUnsafeBytes(of: &be) { out.append(contentsOf: $0) }
            case let .string(s):
                out.append(encodeOscPaddedString(s))
            case let .blob(blob):
                var lenBe = Int32(blob.count).bigEndian
                withUnsafeBytes(of: &lenBe) { out.append(contentsOf: $0) }
                out.append(blob)
                let rem = blob.count % 4
                if rem != 0 {
                    out.append(contentsOf: Array(repeating: UInt8(0), count: 4 - rem))
                }
            case let .int64(v):
                var be = v.bigEndian
                withUnsafeBytes(of: &be) { out.append(contentsOf: $0) }
            case let .ntpTimetag(t):
                var be = t.bigEndian
                withUnsafeBytes(of: &be) { out.append(contentsOf: $0) }
            case let .float64(v):
                var be = v.bitPattern.bigEndian
                withUnsafeBytes(of: &be) { out.append(contentsOf: $0) }
            case .boolTrue, .boolFalse, .nullValue, .impulseBang:
                // OSC 1.1 规范：T, F, N, I 信息已完整编码于类型标签串中，参数区占 0 字节
                break
            }
        }
        return out
    }

    /// 解码单条二进制 OSC 1.1 消息帧
    public static func decodeOscMessage(_ data: Data) throws -> OscMessagePacket {
        var cursor = 0
        let address = try readOscPaddedString(from: data, cursor: &cursor)
        guard address.hasPrefix("/") else {
            throw PolyBoxError.presetCorruptedOrTampered(reason: "OSC message address must begin with '/'.")
        }

        // 若无类型标签串（极早期 OSC 1.0 兼容帧），视作空参数列表
        if cursor >= data.count {
            return OscMessagePacket(addressPattern: address, arguments: [])
        }
        let typeTags = try readOscPaddedString(from: data, cursor: &cursor)
        guard typeTags.hasPrefix(",") else {
            throw PolyBoxError.presetCorruptedOrTampered(reason: "OSC type tag string must begin with ','.")
        }

        func readUInt32BE() throws -> UInt32 {
            guard cursor + 4 <= data.count else {
                throw PolyBoxError.presetCorruptedOrTampered(reason: "OSC payload truncated reading 32-bit word.")
            }
            let b0 = UInt32(data[cursor]) << 24
            let b1 = UInt32(data[cursor + 1]) << 16
            let b2 = UInt32(data[cursor + 2]) << 8
            let b3 = UInt32(data[cursor + 3])
            cursor += 4
            return b0 | b1 | b2 | b3
        }

        func readUInt64BE() throws -> UInt64 {
            let hi = UInt64(try readUInt32BE()) << 32
            let lo = UInt64(try readUInt32BE())
            return hi | lo
        }

        var args: [OscTypedArgument] = []
        for ch in typeTags.dropFirst() {
            switch ch {
            case "i":
                args.append(.int32(Int32(bitPattern: try readUInt32BE())))
            case "f":
                args.append(.float32(Float(bitPattern: try readUInt32BE())))
            case "s":
                args.append(.string(try readOscPaddedString(from: data, cursor: &cursor)))
            case "b":
                let byteLen = Int(Int32(bitPattern: try readUInt32BE()))
                guard byteLen >= 0, cursor + byteLen <= data.count else {
                    throw PolyBoxError.presetCorruptedOrTampered(reason: "OSC blob length out of bounds.")
                }
                let payload = Data(data[cursor..<(cursor + byteLen)])
                let aligned = ((byteLen + 3) / 4) * 4
                guard cursor + aligned <= data.count else {
                    throw PolyBoxError.presetCorruptedOrTampered(reason: "OSC blob 4-byte padding truncated.")
                }
                cursor += aligned
                args.append(.blob(payload))
            case "h":
                args.append(.int64(Int64(bitPattern: try readUInt64BE())))
            case "t":
                args.append(.ntpTimetag(try readUInt64BE()))
            case "d":
                args.append(.float64(Double(bitPattern: try readUInt64BE())))
            case "T":
                args.append(.boolTrue)
            case "F":
                args.append(.boolFalse)
            case "N":
                args.append(.nullValue)
            case "I":
                args.append(.impulseBang)
            default:
                throw PolyBoxError.presetCorruptedOrTampered(reason: "Unsupported OSC type tag '\(ch)'.")
            }
        }

        return OscMessagePacket(addressPattern: address, arguments: args)
    }

    /// 编码递归 OSC 1.1 `#bundle\0` 二进制复合包（8 字节 `#bundle\0` 头 + 8 字节大端 NTP 时戳 + 若干 `[Int32 Size + ElementData]`）
    public static func encodeOscBundle(_ bundle: OscBundlePacket) -> Data {
        var out = Data()
        out.append(encodeOscPaddedString("#bundle")) // 恰好 8 字节 "#bundle\0"
        var timetagBe = bundle.ntpTimetag.bigEndian
        withUnsafeBytes(of: &timetagBe) { out.append(contentsOf: $0) }

        for element in bundle.elements {
            let elemData: Data
            switch element {
            case let .message(msg):
                elemData = encodeOscMessage(msg)
            case let .nestedBundle(sub):
                elemData = encodeOscBundle(sub)
            }
            var sizeBe = Int32(elemData.count).bigEndian
            withUnsafeBytes(of: &sizeBe) { out.append(contentsOf: $0) }
            out.append(elemData)
        }
        return out
    }

    /// 解码递归 OSC 1.1 `#bundle\0` 二进制复合包
    public static func decodeOscBundle(_ data: Data) throws -> OscBundlePacket {
        guard data.count >= 16 else {
            throw PolyBoxError.presetCorruptedOrTampered(reason: "OSC #bundle packet shorter than 16-byte header.")
        }
        var cursor = 0
        let magic = try readOscPaddedString(from: data, cursor: &cursor)
        guard magic == "#bundle", cursor == 8 else {
            throw PolyBoxError.presetCorruptedOrTampered(reason: "Invalid OSC #bundle magic header.")
        }

        var timetag: UInt64 = 0
        for i in 0..<8 {
            timetag = (timetag << 8) | UInt64(data[cursor + i])
        }
        cursor += 8

        var elements: [OscBundlePacket.Element] = []
        while cursor < data.count {
            guard cursor + 4 <= data.count else {
                throw PolyBoxError.presetCorruptedOrTampered(reason: "OSC #bundle element size field truncated.")
            }
            let sz = (Int(data[cursor]) << 24)
                | (Int(data[cursor + 1]) << 16)
                | (Int(data[cursor + 2]) << 8)
                | Int(data[cursor + 3])
            cursor += 4
            guard sz > 0, (sz % 4) == 0, cursor + sz <= data.count else {
                throw PolyBoxError.presetCorruptedOrTampered(reason: "OSC #bundle element size \(sz) invalid or unaligned.")
            }
            let slice = Data(data[cursor..<(cursor + sz)])
            cursor += sz

            if slice.count >= 8 && slice.starts(with: [0x23, 0x62, 0x75, 0x6E, 0x64, 0x6C, 0x65, 0x00]) {
                elements.append(.nestedBundle(try decodeOscBundle(slice)))
            } else {
                elements.append(.message(try decodeOscMessage(slice)))
            }
        }

        return OscBundlePacket(ntpTimetag: timetag, elements: elements)
    }

    /// 实现完整 OSC 1.1 层级地址模式通配符匹配器（支持 `?`, `*`, `{a,b,c}` 枚举集合及 `[a-z]` / `[!0-9]` 字符类；严禁跨 `'/'` 越界匹配）
    public static func matchesOscAddressPattern(pattern: String, concreteAddress: String) -> Bool {
        let patParts = pattern.split(separator: "/", omittingEmptySubsequences: true).map(Array.init)
        let addrParts = concreteAddress.split(separator: "/", omittingEmptySubsequences: true).map(Array.init)
        guard patParts.count == addrParts.count else { return false }

        for (pSeg, aSeg) in zip(patParts, addrParts) {
            if !matchOscSegment(pSeg, 0, aSeg, 0) {
                return false
            }
        }
        return true
    }

    private static func matchOscSegment(_ pat: [Character], _ pi: Int, _ target: [Character], _ ti: Int) -> Bool {
        if pi == pat.count && ti == target.count { return true }
        if pi < pat.count && pat[pi] == "*" {
            // '*' 可匹配当前段内 0 个或多个字符
            if matchOscSegment(pat, pi + 1, target, ti) { return true }
            if ti < target.count && matchOscSegment(pat, pi, target, ti + 1) { return true }
            return false
        }
        if pi == pat.count || ti == target.count {
            // 注意 `{foo,}` 中可能含空分支，仅当当前字符为 '{' 时继续尝试
            if pi < pat.count && pat[pi] == "{" {
                // 继续走花括号分支
            } else {
                return false
            }
        }

        let pc = pat[pi]
        switch pc {
        case "?":
            return ti < target.count && matchOscSegment(pat, pi + 1, target, ti + 1)

        case "{":
            guard let closeBrace = pat[pi...].firstIndex(of: "}") else { return false }
            let inner = String(pat[(pi + 1)..<closeBrace])
            let options = inner.split(separator: ",", omittingEmptySubsequences: false).map(Array.init)
            for opt in options {
                if ti + opt.count <= target.count && Array(target[ti..<(ti + opt.count)]) == opt {
                    if matchOscSegment(pat, closeBrace + 1, target, ti + opt.count) {
                        return true
                    }
                }
            }
            return false

        case "[":
            guard ti < target.count, let closeBracket = pat[(pi + 1)...].firstIndex(of: "]") else { return false }
            var cursor = pi + 1
            var negated = false
            if cursor < closeBracket && pat[cursor] == "!" {
                negated = true
                cursor += 1
            }
            let tc = target[ti]
            var matchedChar = false
            while cursor < closeBracket {
                if cursor + 2 < closeBracket && pat[cursor + 1] == "-" {
                    if tc >= pat[cursor] && tc <= pat[cursor + 2] {
                        matchedChar = true
                    }
                    cursor += 3
                } else {
                    if tc == pat[cursor] {
                        matchedChar = true
                    }
                    cursor += 1
                }
            }
            let ok = negated ? !matchedChar : matchedChar
            return ok && matchOscSegment(pat, closeBracket + 1, target, ti + 1)

        default:
            return ti < target.count && pc == target[ti] && matchOscSegment(pat, pi + 1, target, ti + 1)
        }
    }

    /// 将传入的 OSC 1.1 消息通过通配符模式路由至 PolyBox 的 24 项强类型 `PolyParameterAddress` 变更集（如 `/polybox/param/rotor*Sides` 一条指令批量调整全部 5 个转子边数！）
    public static func routeOscMessageToPolyParameters(_ message: OscMessagePacket) -> [(parameter: PolyParameterAddress, clampedValue: Double)] {
        guard let numericVal = message.arguments.first?.numericDoubleValue, numericVal.isFinite else {
            return []
        }

        var mutations: [(PolyParameterAddress, Double)] = []
        for addr in PolyParameterAddress.allCases {
            let camelKey = String(describing: addr)
            let canonicalPath = "/polybox/param/\(camelKey)"
            let indexPath = "/polybox/param/\(addr.rawValue)"
            if matchesOscAddressPattern(pattern: message.addressPattern, concreteAddress: canonicalPath)
                || matchesOscAddressPattern(pattern: message.addressPattern, concreteAddress: indexPath) {
                mutations.append((addr, addr.clamp(numericVal)))
            }
        }
        return mutations
    }
}
