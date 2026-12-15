import Foundation

/// 【职责说明】：标识 PolyBox 双主题视觉模式（暗房黄铜黑曜石 vs 日光白瓷青铜）。
/// 【设计模式】：主题工厂选择器枚举（Theme Mode Discriminator）。
/// 【设计原则】：遵循开闭原则（OCP），供主应用、AUv3 插件与桌面 Widget 共享统一外观令牌键。
public enum HorologyThemeMode: String, Codable, CaseIterable, Sendable, Identifiable {
    /// 默认暗房黑曜石与拉丝黄铜主题
    case smokedObsidian = "dark"
    /// 高可读日光白瓷与古青铜主题
    case ceramicDaylight = "light"

    /// Identifiable 协议唯一稳定字符串键
    public var id: String { rawValue }

    /// 面向英文 UI 切换胶囊的铭牌名称
    public var displayTitle: String {
        switch self {
        case .smokedObsidian:
            return "Smoked Obsidian"
        case .ceramicDaylight:
            return "Ceramic Daylight"
        }
    }

    /// 对应的 SF Symbols 图标名
    public var symbolName: String {
        switch self {
        case .smokedObsidian:
            return "moon.stars.fill"
        case .ceramicDaylight:
            return "sun.max.fill"
        }
    }
}

/// 【职责说明】：定义一体式机械机壳上由 `HorologyCamModeRail` 切换的六大深度硬件工作舱标识。
/// 【设计模式】：工作舱路由枚举（Workbench Cam Route Descriptor）。
/// 【设计原则】：遵循单一职责原则（SRP），支持 `-ui-screen` 启动参数、深链 URL 与 iPad/iPhone 自适应凸轮导航 1:1 映射。
public enum HorologyWorkbenchID: String, Codable, CaseIterable, Sendable, Identifiable {
    /// Piece 1: 同心陀飞轮与 5 轮行星齿轮啮合多腔物理舞台
    case kineticArena = "arena"
    /// Piece 2: 物理模态制琴工坊与二维克拉尼驻波节线台
    case modalLuthiery = "luthiery"
    /// Piece 3: 欧几里得异形多边形锻造与微音律/拍频协和度实验台
    case euclideanMicrotonal = "microtonal"
    /// Piece 4: 水琴窟/8x8 FDN 空间声学舱、XY 矢量变形垫与无缝磁带台
    case soundboxLooper = "soundbox"
    /// Piece 5: 复合律动听觉内化与双垫敲击相位校准道场
    case polyrhythmDojo = "dojo"
    /// Piece 6: 48 机芯典藏馆、SHA-256 备份舱与 5 通道 CoreMIDI 矩阵
    case horologyVault = "vault"

    /// Identifiable 协议唯一工作舱路由键
    public var id: String { rawValue }

    /// 面向 iPad 侧轨与顶部铭牌的完整英文仪器名称
    public var fullTitle: String {
        switch self {
        case .kineticArena:
            return "Kinetic Gear Arena"
        case .modalLuthiery:
            return "Modal Luthiery Lab"
        case .euclideanMicrotonal:
            return "Microtonal & Forge"
        case .soundboxLooper:
            return "Soundbox & Looper"
        case .polyrhythmDojo:
            return "Polyrhythm Dojo"
        case .horologyVault:
            return "Horology Vault"
        }
    }

    /// 面向 iPhone 紧凑底部凸轮轨的零截断短标签（<= 8 字符）
    public var compactRailLabel: String {
        switch self {
        case .kineticArena:
            return "Arena"
        case .modalLuthiery:
            return "Luthiery"
        case .euclideanMicrotonal:
            return "Tuning"
        case .soundboxLooper:
            return "Chamber"
        case .polyrhythmDojo:
            return "Dojo"
        case .horologyVault:
            return "Vault"
        }
    }

    /// 对应的精密仪器 SF Symbols 图标名
    public var symbolName: String {
        switch self {
        case .kineticArena:
            return "gearshape.2.fill"
        case .modalLuthiery:
            return "waveform.path.ecg.rectangle"
        case .euclideanMicrotonal:
            return "hexagon.lefthalf.filled"
        case .soundboxLooper:
            return "recordingtape.circle.fill"
        case .polyrhythmDojo:
            return "metronome.fill"
        case .horologyVault:
            return "archivebox.fill"
        }
    }
}

/// 【职责说明】：与 C++17 `PolyParameterID` 严格 1:1 对齐的 24 项 Swift 强类型参数元数据枚举。
/// 【设计模式】：跨层参数描述符契约（Cross-Layer Parameter Metadata Enum）。
/// 【设计原则】：遵循开闭原则（OCP）与里氏替换原则（LSP），确保主界面阻尼旋钮与 AUv3 `AUParameterTree` 共享完全一致的量程与英文单位格式。
public enum PolyParameterAddress: UInt16, CaseIterable, Codable, Sendable, Identifiable {
    case masterTempoBpm          = 0
    case rootNoteMidi            = 1
    case temperamentIndex        = 2
    case arenaTopologyMode       = 3
    case rotor0Sides             = 4
    case rotor1Sides             = 5
    case rotor2Sides             = 6
    case rotor3Sides             = 7
    case rotor4Sides             = 8
    case motionRateMultiplier    = 9
    case gravityTiltX            = 10
    case gravityTiltY            = 11
    case magneticWellBlend       = 12
    case resonatorBodyKind       = 13
    case youngsModulusNormalized = 14
    case plateAspectOrTension    = 15
    case malletHardness          = 16
    case strikePositionX         = 17
    case strikePositionY         = 18
    case modalDecaySeconds       = 19
    case suikinkutsuBubbleMix    = 20
    case soundboxFDNSize         = 21
    case soundboxFDNWetMix       = 22
    case masterOutputGain        = 23

    /// Identifiable 协议唯一 16 位参数地址键
    public var id: UInt16 { rawValue }

    /// 参数英文全称（供 AUParameterTree 与命令历史撤销标题使用）
    public var englishName: String {
        switch self {
        case .masterTempoBpm: return "Master Tempo"
        case .rootNoteMidi: return "Root Pitch"
        case .temperamentIndex: return "Temperament"
        case .arenaTopologyMode: return "Gear Topology"
        case .rotor0Sides: return "Rotor I Sides"
        case .rotor1Sides: return "Rotor II Sides"
        case .rotor2Sides: return "Rotor III Sides"
        case .rotor3Sides: return "Rotor IV Sides"
        case .rotor4Sides: return "Rotor V Sides"
        case .motionRateMultiplier: return "Angular Rate"
        case .gravityTiltX: return "Gravity X"
        case .gravityTiltY: return "Gravity Y"
        case .magneticWellBlend: return "Vortex Well"
        case .resonatorBodyKind: return "Resonator Body"
        case .youngsModulusNormalized: return "Elastic Modulus"
        case .plateAspectOrTension: return "Geometry Ratio"
        case .malletHardness: return "Mallet Hardness"
        case .strikePositionX: return "Strike Node X"
        case .strikePositionY: return "Strike Node Y"
        case .modalDecaySeconds: return "Modal Decay"
        case .suikinkutsuBubbleMix: return "Suikinkutsu Drip"
        case .soundboxFDNSize: return "Soundbox Cavity"
        case .soundboxFDNWetMix: return "Chamber Acoustic"
        case .masterOutputGain: return "Output Gain"
        }
    }

    /// 紧凑旋钮铭牌短名（<= 10 字符，杜绝小屏旋钮底座折行截断）
    public var compactKnobLabel: String {
        switch self {
        case .masterTempoBpm: return "TEMPO"
        case .rootNoteMidi: return "ROOT"
        case .temperamentIndex: return "TUNING"
        case .arenaTopologyMode: return "TOPOLOGY"
        case .rotor0Sides: return "ROTOR I"
        case .rotor1Sides: return "ROTOR II"
        case .rotor2Sides: return "ROTOR III"
        case .rotor3Sides: return "ROTOR IV"
        case .rotor4Sides: return "ROTOR V"
        case .motionRateMultiplier: return "MOTION"
        case .gravityTiltX: return "TILT X"
        case .gravityTiltY: return "TILT Y"
        case .magneticWellBlend: return "VORTEX"
        case .resonatorBodyKind: return "BODY"
        case .youngsModulusNormalized: return "MODULUS"
        case .plateAspectOrTension: return "ASPECT"
        case .malletHardness: return "MALLET"
        case .strikePositionX: return "STRIKE X"
        case .strikePositionY: return "STRIKE Y"
        case .modalDecaySeconds: return "DECAY"
        case .suikinkutsuBubbleMix: return "DRIP CAV"
        case .soundboxFDNSize: return "BOX SIZE"
        case .soundboxFDNWetMix: return "CHAMBER"
        case .masterOutputGain: return "MASTER"
        }
    }

    /// 合法物理区间闭范围
    public var validRange: ClosedRange<Double> {
        switch self {
        case .masterTempoBpm: return 30.0...220.0
        case .rootNoteMidi: return 36.0...84.0
        case .temperamentIndex: return 0.0...10.0
        case .arenaTopologyMode: return 0.0...2.0
        case .rotor0Sides, .rotor1Sides, .rotor2Sides, .rotor3Sides, .rotor4Sides: return 0.0...12.0
        case .motionRateMultiplier: return 0.0...2.5
        case .gravityTiltX, .gravityTiltY: return -1.0...1.0
        case .magneticWellBlend: return 0.0...1.0
        case .resonatorBodyKind: return 0.0...2.0
        case .youngsModulusNormalized: return 0.0...1.0
        case .plateAspectOrTension: return 0.5...2.5
        case .malletHardness: return 0.0...1.0
        case .strikePositionX, .strikePositionY: return 0.05...0.95
        case .modalDecaySeconds: return 0.05...8.0
        case .suikinkutsuBubbleMix: return 0.0...1.0
        case .soundboxFDNSize: return 0.05...1.0
        case .soundboxFDNWetMix: return 0.0...1.0
        case .masterOutputGain: return 0.0...1.2
        }
    }

    /// 与 C++17 PolyParameterCatalog 完全一致的出厂默认数值
    public var defaultValue: Double {
        switch self {
        case .masterTempoBpm: return 96.0
        case .rootNoteMidi: return 60.0
        case .temperamentIndex: return 0.0
        case .arenaTopologyMode: return 0.0
        case .rotor0Sides: return 3.0
        case .rotor1Sides: return 4.0
        case .rotor2Sides: return 5.0
        case .rotor3Sides: return 0.0
        case .rotor4Sides: return 0.0
        case .motionRateMultiplier: return 1.0
        case .gravityTiltX: return 0.04
        case .gravityTiltY: return 0.34
        case .magneticWellBlend: return 0.75
        case .resonatorBodyKind: return 1.0
        case .youngsModulusNormalized: return 0.68
        case .plateAspectOrTension: return 1.38
        case .malletHardness: return 0.62
        case .strikePositionX: return 0.31
        case .strikePositionY: return 0.43
        case .modalDecaySeconds: return 2.40
        case .suikinkutsuBubbleMix: return 0.18
        case .soundboxFDNSize: return 0.52
        case .soundboxFDNWetMix: return 0.32
        case .masterOutputGain: return 0.85
        }
    }

    /// 【业务意图】：将原始数值安全钳位至该参数的合法区间并拦截 NaN/Inf。
    /// 【边界条件】：若 rawValue 非有限数则回退至 defaultValue。
    /// 【副作用说明】：纯函数计算。
    public func clamp(_ rawValue: Double) -> Double {
        guard rawValue.isFinite else {
            return defaultValue
        }
        return min(max(rawValue, validRange.lowerBound), validRange.upperBound)
    }

    /// 【业务意图】：将参数当前物理值格式化为简洁等宽英文仪表读数（如 "96.0 BPM"、"2.40 s"、"C4"）。
    /// 【边界条件】：对所有区间边界值均输出无截断定宽文本。
    /// 【副作用说明】：纯函数字符串格式化。
    public func formattedReadout(for rawValue: Double) -> String {
        let v = clamp(rawValue)
        switch self {
        case .masterTempoBpm:
            return String(format: "%.1f BPM", v)
        case .rootNoteMidi:
            return Self.midiNoteName(Int(v.rounded()))
        case .temperamentIndex:
            let idx = min(max(Int(v.rounded()), 0), MicrotonalTemperamentDescriptor.allCases.count - 1)
            return MicrotonalTemperamentDescriptor.allCases[idx].shortBadge
        case .arenaTopologyMode:
            let mode = Int(v.rounded())
            if mode == 1 { return "Planetary" }
            if mode == 2 { return "Pendulum" }
            return "Tourbillon"
        case .rotor0Sides, .rotor1Sides, .rotor2Sides, .rotor3Sides, .rotor4Sides:
            let sides = Int(v.rounded())
            return sides < 3 ? "OFF" : "\(sides)-Gon"
        case .motionRateMultiplier:
            return String(format: "%.2fx", v)
        case .modalDecaySeconds:
            return String(format: "%.2f s", v)
        case .plateAspectOrTension:
            return String(format: "1 : %.2f", v)
        case .resonatorBodyKind:
            let kind = Int(v.rounded())
            if kind == 0 { return "Free Bar" }
            if kind == 2 { return "Membrane" }
            return "Plate"
        case .gravityTiltX, .gravityTiltY:
            return String(format: "%+.2f g", v)
        default:
            return String(format: "%.0f%%", v * 100.0)
        }
    }

    private static func midiNoteName(_ midi: Int) -> String {
        let names = ["C", "C#", "D", "Eb", "E", "F", "F#", "G", "Ab", "A", "Bb", "B"]
        let clamped = min(max(midi, 12), 127)
        let pitchClass = ((clamped % 12) + 12) % 12
        let octave = (clamped / 12) - 1
        return "\(names[pitchClass])\(octave)"
    }
}

/// 【职责说明】：在 Swift 领域层描述 11 种历史与世界微音律制的英文学术名称与拍频特性摘要。
/// 【设计模式】：元数据策略描述符（Temperament Metadata Descriptor）。
/// 【设计原则】：遵循单一职责原则（SRP），与 C++ `TemperamentKind` 枚举索引严格对齐。
public enum MicrotonalTemperamentDescriptor: Int, CaseIterable, Codable, Sendable, Identifiable {
    case fiveLimitJust           = 0
    case sevenLimitJust          = 1
    case pythagorean             = 2
    case werckmeisterIII         = 3
    case japaneseInSen           = 4
    case japaneseIwato           = 5
    case gamelanSlendroStretched = 6
    case gamelanPelog            = 7
    case arabicMaqamRast         = 8
    case bohlenPierceTritave     = 9
    case equal12TET              = 10

    /// Identifiable 协议唯一微音律枚举索引键
    public var id: Int { rawValue }

    /// 完整英文律制学名
    public var fullTitle: String {
        switch self {
        case .fiveLimitJust: return "5-Limit Just Intonation"
        case .sevenLimitJust: return "7-Limit Septimal Just"
        case .pythagorean: return "Pythagorean Fifth Chain"
        case .werckmeisterIII: return "Werckmeister III (1691)"
        case .japaneseInSen: return "Japanese In-Sen Pentatonic"
        case .japaneseIwato: return "Japanese Iwato Dark Scale"
        case .gamelanSlendroStretched: return "Balinese Gamelan Slendro"
        case .gamelanPelog: return "Javanese Gamelan Pelog"
        case .arabicMaqamRast: return "Arabic Maqam Rast (Quarter-Tone)"
        case .bohlenPierceTritave: return "Bohlen-Pierce 3:1 Tritave"
        case .equal12TET: return "12-Tone Equal Lydian"
        }
    }

    /// 紧凑徽章缩写（<= 10 字符）
    public var shortBadge: String {
        switch self {
        case .fiveLimitJust: return "5-Just"
        case .sevenLimitJust: return "7-Just"
        case .pythagorean: return "Pythag"
        case .werckmeisterIII: return "Werck III"
        case .japaneseInSen: return "In-Sen"
        case .japaneseIwato: return "Iwato"
        case .gamelanSlendroStretched: return "Slendro"
        case .gamelanPelog: return "Pelog"
        case .arabicMaqamRast: return "Maqam"
        case .bohlenPierceTritave: return "B-Pierce"
        case .equal12TET: return "12-TET"
        }
    }
}
