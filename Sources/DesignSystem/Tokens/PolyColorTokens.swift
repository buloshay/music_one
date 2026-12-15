import Foundation
import SwiftUI

/// 【职责说明】：以线性 sRGB 精确浮点分量表示语义颜色，支持 Alpha 预合成计算与 WCAG 2.1 AA 相对亮度对比度数学审计。
/// 【设计模式】：不可变色彩学值对象（Colorimetric Value Object）。
/// 【设计原则】：遵循单一职责原则（SRP），将色彩无障碍对比度数学证明与 SwiftUI 渲染类型解耦以便离线单测 100% 校验。
public struct PolyRGBAColor: Sendable, Equatable, Codable {
    /// 红色 sRGB 归一化通道 [0.0, 1.0]
    public let red: Double
    /// 绿色 sRGB 归一化通道 [0.0, 1.0]
    public let green: Double
    /// 蓝色 sRGB 归一化通道 [0.0, 1.0]
    public let blue: Double
    /// 不透明度通道 [0.0, 1.0]
    public let alpha: Double

    /// 【业务意图】：通过归一化 RGBA 分量构造语义色值。
    /// 【边界条件】：各通道均安全钳位在 [0.0, 1.0] 闭区间并过滤非有限数。
    /// 【副作用说明】：纯值初始化。
    public init(red: Double, green: Double, blue: Double, alpha: Double = 1.0) {
        self.red = red.isFinite ? min(max(red, 0.0), 1.0) : 0.0
        self.green = green.isFinite ? min(max(green, 0.0), 1.0) : 0.0
        self.blue = blue.isFinite ? min(max(blue, 0.0), 1.0) : 0.0
        self.alpha = alpha.isFinite ? min(max(alpha, 0.0), 1.0) : 1.0
    }

    /// 【业务意图】：通过 24 位十六进制整数（如 0xE8B968）与可选透明度构造语义色值。
    /// 【边界条件】：自动按位掩码提取 R/G/B 8 位通道。
    /// 【副作用说明】：纯值初始化。
    public init(hex24: UInt32, alpha: Double = 1.0) {
        let r = Double((hex24 >> 16) & 0xFF) / 255.0
        let g = Double((hex24 >> 8) & 0xFF) / 255.0
        let b = Double(hex24 & 0xFF) / 255.0
        self.init(red: r, green: g, blue: b, alpha: alpha)
    }

    /// 转换为 SwiftUI 原生 sRGB `Color`
    public var swiftUIColor: Color {
        Color(.sRGB, red: red, green: green, blue: blue, opacity: alpha)
    }

    /// 【业务意图】：将当前可能半透明的颜色按 Porter-Duff Source-Over 规则合成在给定不透明底色之上。
    /// 【边界条件】：合成结果的 alpha 合并后作为实心背景参与对比度评估，杜绝半透明玻璃叠层漏检对比度劣化。
    /// 【副作用说明】：纯函数无状态计算。
    public func composited(over backdrop: PolyRGBAColor) -> PolyRGBAColor {
        let invA = 1.0 - alpha
        let outA = alpha + backdrop.alpha * invA
        guard outA > 1.0e-6 else {
            return PolyRGBAColor(red: 0, green: 0, blue: 0, alpha: 0)
        }
        let outR = (red * alpha + backdrop.red * backdrop.alpha * invA) / outA
        let outG = (green * alpha + backdrop.green * backdrop.alpha * invA) / outA
        let outB = (blue * alpha + backdrop.blue * backdrop.alpha * invA) / outA
        return PolyRGBAColor(red: outR, green: outG, blue: outB, alpha: outA)
    }

    /// 【业务意图】：按 W3C WCAG 2.1 标准（IEC 61966-2-1 分段伽马逆变换）计算相对亮度 L in [0.0, 1.0]。
    /// 【边界条件】：黑色返回 0.0，纯白返回 1.0。
    /// 【副作用说明】：纯数学计算。
    public var relativeLuminance: Double {
        let rLin = Self.linearizeChannel(red)
        let gLin = Self.linearizeChannel(green)
        let bLin = Self.linearizeChannel(blue)
        return 0.2126 * rLin + 0.7152 * gLin + 0.0722 * bLin
    }

    /// 【业务意图】：计算当前前景色（必要时先与背景做 Alpha 合成）相对给定实心背景色的 WCAG 对比度比值 [1.0, 21.0]。
    /// 【边界条件】：若当前颜色 alpha < 1.0，自动先在 backdrop 上合成后再计算相对亮度比。
    /// 【副作用说明】：纯数学计算。
    public func contrastRatio(against backdrop: PolyRGBAColor) -> Double {
        let effectiveFg = alpha < 0.9999 ? composited(over: backdrop) : self
        let lum1 = effectiveFg.relativeLuminance
        let lum2 = backdrop.relativeLuminance
        let lighter = max(lum1, lum2)
        let darker = min(lum1, lum2)
        return (lighter + 0.05) / (darker + 0.05)
    }

    private static func linearizeChannel(_ c: Double) -> Double {
        if c <= 0.04045 {
            return c / 12.92
        }
        return Foundation.pow((c + 0.055) / 1.055, 2.4)
    }
}

/// 【职责说明】：描述单条色彩无障碍对比度审计违规记录。
/// 【设计模式】：审计诊断报告条目（Audit Violation DTO）。
/// 【设计原则】：遵循单一职责原则（SRP），向单测断言提供精确令牌对名称与实测比值。
public struct PolyContrastAuditViolation: Sendable, Equatable {
    /// 主题名称
    public let themeName: String
    /// 语义色彩对标识（如 "inkSecondary on panelSurface"）
    public let pairDescription: String
    /// 实测 WCAG 对比度比值
    public let measuredRatio: Double
    /// 要求的最低阈值
    public let requiredMinimum: Double
}

/// 【职责说明】：封装单套主题（暗房黄铜黑曜石或日光白瓷）的全部语义色彩令牌，杜绝任何视图硬编码裸色值。
/// 【设计模式】：语义色板令牌包（Semantic Design Token Palette）。
/// 【设计原则】：遵循开闭原则（OCP）与无障碍设计准则，包含显式高对比度禁用态与强调色反白字令牌。
public struct PolyThemePalette: Sendable, Equatable {
    /// 所属主题枚举模式
    public let mode: HorologyThemeMode
    /// 机壳深空/白瓷底盘主底色
    public let chassisVoid: PolyRGBAColor
    /// 工作舱仪表盘面与侧轨底板
    public let panelSurface: PolyRGBAColor
    /// 独立凸起仪器模块卡槽背景
    public let cardElevated: PolyRGBAColor
    /// 半透明悬浮玻璃条底色（自动参与叠层合成审计）
    public let translucentDockOverlay: PolyRGBAColor
    /// 1pt 机械倒角边框与坐标轴线
    public let bezelHairline: PolyRGBAColor
    /// 细微刻度参考网格线
    public let subtleGridLine: PolyRGBAColor

    /// 主标题与核心等宽遥测读数墨色
    public let inkPrimary: PolyRGBAColor
    /// 次级旋钮标签与单位说明墨色
    public let inkSecondary: PolyRGBAColor
    /// 显式无障碍禁用态文本墨色（严禁使用系统默认低透明度冲淡，确保对比度 >= 4.5:1）
    public let inkDisabled: PolyRGBAColor

    /// 外环低音陀飞轮与主激活态黄铜色
    public let accentTourbillonBrass: PolyRGBAColor
    /// 黄铜实心胶囊上的反差文字墨色
    public let onBrassInk: PolyRGBAColor

    /// 中环青瓷荧光与克拉尼驻波节线色
    public let accentCeladonPhosphor: PolyRGBAColor
    /// 青瓷实心胶囊上的反差文字墨色
    public let onCeladonInk: PolyRGBAColor

    /// 内环赤铜高音与粗糙度告警色
    public let accentCopperHarmonic: PolyRGBAColor
    /// 赤铜实心胶囊上的反差文字墨色
    public let onCopperInk: PolyRGBAColor

    /// 行星从动齿轮啮合与 FSRS 稳定度钴蓝色
    public let accentCobaltGear: PolyRGBAColor
    /// 钴蓝实心胶囊上的反差文字墨色
    public let onCobaltInk: PolyRGBAColor

    /// 静音橡皮休止边哑光缓冲垫描边色
    public let mutedRubberBumper: PolyRGBAColor

    /// 预设暗房黑曜石与拉丝黄铜色板（全语义对对比度 >= 5.2:1）
    public static let smokedObsidian = PolyThemePalette(
        mode: .smokedObsidian,
        chassisVoid: PolyRGBAColor(hex24: 0x0A0B0E),
        panelSurface: PolyRGBAColor(hex24: 0x13161C),
        cardElevated: PolyRGBAColor(hex24: 0x1B1F28),
        translucentDockOverlay: PolyRGBAColor(hex24: 0x151820, alpha: 0.90),
        bezelHairline: PolyRGBAColor(hex24: 0x384052),
        subtleGridLine: PolyRGBAColor(hex24: 0x272D3B),
        inkPrimary: PolyRGBAColor(hex24: 0xF4F0E6),
        inkSecondary: PolyRGBAColor(hex24: 0xAEB4C0),
        inkDisabled: PolyRGBAColor(hex24: 0x8A91A0),
        accentTourbillonBrass: PolyRGBAColor(hex24: 0xE8B968),
        onBrassInk: PolyRGBAColor(hex24: 0x141008),
        accentCeladonPhosphor: PolyRGBAColor(hex24: 0x5AD2BA),
        onCeladonInk: PolyRGBAColor(hex24: 0x071613),
        accentCopperHarmonic: PolyRGBAColor(hex24: 0xF49570),
        onCopperInk: PolyRGBAColor(hex24: 0x180B06),
        accentCobaltGear: PolyRGBAColor(hex24: 0x7AB4FF),
        onCobaltInk: PolyRGBAColor(hex24: 0x081120),
        mutedRubberBumper: PolyRGBAColor(hex24: 0x8C93A4)
    )

    /// 预设日光白瓷与古青铜色板（全语义对对比度 >= 5.2:1）
    public static let ceramicDaylight = PolyThemePalette(
        mode: .ceramicDaylight,
        chassisVoid: PolyRGBAColor(hex24: 0xF5F2EB),
        panelSurface: PolyRGBAColor(hex24: 0xEAE5D9),
        cardElevated: PolyRGBAColor(hex24: 0xFFFFFF),
        translucentDockOverlay: PolyRGBAColor(hex24: 0xEFECE3, alpha: 0.92),
        bezelHairline: PolyRGBAColor(hex24: 0x9A8F7E),
        subtleGridLine: PolyRGBAColor(hex24: 0xBDB3A2),
        inkPrimary: PolyRGBAColor(hex24: 0x16181D),
        inkSecondary: PolyRGBAColor(hex24: 0x323741),
        inkDisabled: PolyRGBAColor(hex24: 0x4F5562),
        accentTourbillonBrass: PolyRGBAColor(hex24: 0x784805),
        onBrassInk: PolyRGBAColor(hex24: 0xFFFFFF),
        accentCeladonPhosphor: PolyRGBAColor(hex24: 0x0B5E4E),
        onCeladonInk: PolyRGBAColor(hex24: 0xFFFFFF),
        accentCopperHarmonic: PolyRGBAColor(hex24: 0x9E330D),
        onCopperInk: PolyRGBAColor(hex24: 0xFFFFFF),
        accentCobaltGear: PolyRGBAColor(hex24: 0x14489C),
        onCobaltInk: PolyRGBAColor(hex24: 0xFFFFFF),
        mutedRubberBumper: PolyRGBAColor(hex24: 0x48433B)
    )

    /// 【业务意图】：对当前主题色板的所有文本/底面、半透明悬浮层合成底面及强调色胶囊反差字执行全覆盖 WCAG AA 对比度审计。
    /// 【边界条件】：默认门槛为 WCAG 2.1 AA 标准文本阈值 4.5:1；返回空数组即代表 100% 达标。
    /// 【副作用说明】：纯函数无状态校验。
    public func auditReadableContrast(minimumRatio: Double = 4.5) -> [PolyContrastAuditViolation] {
        let compositedDockOnVoid = translucentDockOverlay.composited(over: chassisVoid)
        let compositedDockOnCard = translucentDockOverlay.composited(over: cardElevated)

        let surfaces: [(String, PolyRGBAColor)] = [
            ("chassisVoid", chassisVoid),
            ("panelSurface", panelSurface),
            ("cardElevated", cardElevated),
            ("dockCompositedOverVoid", compositedDockOnVoid),
            ("dockCompositedOverCard", compositedDockOnCard)
        ]

        let readableInks: [(String, PolyRGBAColor)] = [
            ("inkPrimary", inkPrimary),
            ("inkSecondary", inkSecondary),
            ("inkDisabled", inkDisabled),
            ("accentTourbillonBrass", accentTourbillonBrass),
            ("accentCeladonPhosphor", accentCeladonPhosphor),
            ("accentCopperHarmonic", accentCopperHarmonic),
            ("accentCobaltGear", accentCobaltGear),
            ("mutedRubberBumper", mutedRubberBumper)
        ]

        var violations: [PolyContrastAuditViolation] = []
        for (surfName, surfColor) in surfaces {
            for (inkName, inkColor) in readableInks {
                let ratio = inkColor.contrastRatio(against: surfColor)
                if ratio < minimumRatio {
                    violations.append(
                        PolyContrastAuditViolation(
                            themeName: mode.displayTitle,
                            pairDescription: "\(inkName) over \(surfName)",
                            measuredRatio: ratio,
                            requiredMinimum: minimumRatio
                        )
                    )
                }
            }
        }

        let badgePairs: [(String, PolyRGBAColor, PolyRGBAColor)] = [
            ("onBrassInk over accentTourbillonBrass", onBrassInk, accentTourbillonBrass),
            ("onCeladonInk over accentCeladonPhosphor", onCeladonInk, accentCeladonPhosphor),
            ("onCopperInk over accentCopperHarmonic", onCopperInk, accentCopperHarmonic),
            ("onCobaltInk over accentCobaltGear", onCobaltInk, accentCobaltGear)
        ]

        for (desc, fg, bg) in badgePairs {
            let ratio = fg.contrastRatio(against: bg)
            if ratio < minimumRatio {
                violations.append(
                    PolyContrastAuditViolation(
                        themeName: mode.displayTitle,
                        pairDescription: desc,
                        measuredRatio: ratio,
                        requiredMinimum: minimumRatio
                    )
                )
            }
        }
        return violations
    }
}
