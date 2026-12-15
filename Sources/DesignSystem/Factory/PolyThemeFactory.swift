import SwiftUI

/// 【职责说明】：封装单套硬件主题下的金属倒角线宽、旋钮阻尼轨道光泽度与阴影光学参数。
/// 【设计模式】：抽象工厂产品族配置值对象（Theme Chrome Metrics Product）。
/// 【设计原则】：遵循单一职责原则（SRP），将光影几何质感与纯色值色板分层管理。
public struct HorologyChromeMetrics: Sendable, Equatable {
    /// 仪器主外框描边线宽（pt）
    public let bezelLineWidth: CGFloat
    /// 游标分度环刻度线不透明度
    public let vernierTickOpacity: Double
    /// 激活态荧光光晕半径（pt）
    public let activePhosphorGlowRadius: CGFloat
    /// 卡片阴影扩散半径（pt）
    public let elevationShadowRadius: CGFloat
    /// 卡片阴影不透明度
    public let elevationShadowOpacity: Double

    /// 【业务意图】：构造特定主题下的硬件光影质感指标。
    /// 【边界条件】：线宽与半径自动钳位为非负数。
    /// 【副作用说明】：纯值初始化。
    public init(
        bezelLineWidth: CGFloat,
        vernierTickOpacity: Double,
        activePhosphorGlowRadius: CGFloat,
        elevationShadowRadius: CGFloat,
        elevationShadowOpacity: Double
    ) {
        self.bezelLineWidth = max(0.5, bezelLineWidth)
        self.vernierTickOpacity = min(max(vernierTickOpacity, 0.1), 1.0)
        self.activePhosphorGlowRadius = max(0.0, activePhosphorGlowRadius)
        self.elevationShadowRadius = max(0.0, elevationShadowRadius)
        self.elevationShadowOpacity = min(max(elevationShadowOpacity, 0.0), 0.6)
    }
}

/// 【职责说明】：定义生产一整套风格自洽的钟表声学双主题色板、金属光泽梯度与控件表面样式的抽象工厂协议。
/// 【设计模式】：抽象工厂模式（GoF Abstract Factory Pattern）。
/// 【设计原则】：遵循开闭原则（OCP）与里氏替换原则（LSP），新增主题皮肤时仅需注册新具体工厂而无需在业务视图中编写 if/switch 分支。
public protocol PolyThemeFactory: Sendable {
    /// 当前工厂代表的主题枚举模式
    var mode: HorologyThemeMode { get }
    /// 经过 WCAG 2.1 AA 验证的完整语义色彩表
    var palette: PolyThemePalette { get }
    /// 对应的机械倒角与荧光辉光光学参数
    var chromeMetrics: HorologyChromeMetrics { get }
    /// 对应系统 ColorScheme（供顶层 preferredColorScheme 同步状态栏外观）
    var systemColorScheme: ColorScheme { get }

    /// 【业务意图】：为指定转子索引（Rotor 0..4）生成具有清晰声部辨识度的腔壁与弹珠主强调色。
    /// 【边界条件】：对任意整数索引安全取模映射至黄铜/青瓷/赤铜/钴蓝四色环。
    /// 【副作用说明】：纯只读映射。
    func accentToken(forRotorIndex rotorIndex: Int) -> PolyRGBAColor

    /// 【业务意图】：生成旋钮圆盘金属拉丝线性渐变背景。
    /// 【边界条件】：在深色与浅色主题下均保持充足边缘轮廓感。
    /// 【副作用说明】：纯函数构造 LinearGradient。
    func makeRotaryCapGradient() -> LinearGradient
}

extension PolyThemeFactory {
    /// 【业务意图】：统一按转子声部层级分配四色声部令牌（外腔黄铜、中腔青瓷、内腔赤铜、行星从动轮钴蓝）。
    /// 【边界条件】：负数或越界索引通过正模运算安全折返。
    /// 【副作用说明】：纯只读查表，消除不同具体主题工厂之间的重复映射分支。
    public func accentToken(forRotorIndex rotorIndex: Int) -> PolyRGBAColor {
        let normalized = ((rotorIndex % 4) + 4) % 4
        switch normalized {
        case 0: return palette.accentTourbillonBrass
        case 1: return palette.accentCeladonPhosphor
        case 2: return palette.accentCopperHarmonic
        default: return palette.accentCobaltGear
        }
    }
}

/// 【职责说明】：生产 `Smoked Obsidian`（暗房黑曜石与拉丝黄铜）全套视觉组件令牌的具体主题工厂。
/// 【设计模式】：具体工厂（Concrete Abstract Factory — Dark Studio Edition）。
/// 【设计原则】：遵循里氏替换原则（LSP），适配夜间录音棚与舞台低眩光高反差环境。
public struct SmokedObsidianThemeFactory: PolyThemeFactory, Sendable {
    /// 暗房黑曜石主题枚举标识
    public let mode: HorologyThemeMode = .smokedObsidian
    /// 暗房黑曜石 WCAG AA 验证色板
    public let palette: PolyThemePalette = .smokedObsidian
    /// 暗房示波荧光与微阴影光学参数
    public let chromeMetrics = HorologyChromeMetrics(
        bezelLineWidth: 1.0,
        vernierTickOpacity: 0.85,
        activePhosphorGlowRadius: 6.0,
        elevationShadowRadius: 10.0,
        elevationShadowOpacity: 0.38
    )
    /// 对应系统暗黑配色方案
    public let systemColorScheme: ColorScheme = .dark

    /// 【业务意图】：构造默认暗房黑曜石主题工厂。
    /// 【边界条件】：无外部状态依赖。
    /// 【副作用说明】：无。
    public init() {}

    /// 【业务意图】：构造暗黑阳极氧化铝旋钮顶盖斜向金属高光渐变。
    /// 【边界条件】：起点与终点色均源于静态验证色值。
    /// 【副作用说明】：纯函数返回 LinearGradient。
    public func makeRotaryCapGradient() -> LinearGradient {
        LinearGradient(
            colors: [
                PolyRGBAColor(hex24: 0x323949).swiftUIColor,
                PolyRGBAColor(hex24: 0x11141B).swiftUIColor
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
}

/// 【职责说明】：生产 `Ceramic Daylight`（日光白瓷与古青铜）全套视觉组件令牌的具体主题工厂。
/// 【设计模式】：具体工厂（Concrete Abstract Factory — Daylight Atelier Edition）。
/// 【设计原则】：遵循里氏替换原则（LSP），在强自然光环境下剔除过曝辉光并强化精密印刷游标对比度。
public struct CeramicDaylightThemeFactory: PolyThemeFactory, Sendable {
    /// 日光白瓷主题枚举标识
    public let mode: HorologyThemeMode = .ceramicDaylight
    /// 日光白瓷 WCAG AA 验证色板
    public let palette: PolyThemePalette = .ceramicDaylight
    /// 日光哑光陶瓷无眩光光学参数
    public let chromeMetrics = HorologyChromeMetrics(
        bezelLineWidth: 1.0,
        vernierTickOpacity: 0.90,
        activePhosphorGlowRadius: 0.0,
        elevationShadowRadius: 7.0,
        elevationShadowOpacity: 0.14
    )
    /// 对应系统浅色配色方案
    public let systemColorScheme: ColorScheme = .light

    /// 【业务意图】：构造日光白瓷主题工厂。
    /// 【边界条件】：无外部状态依赖。
    /// 【副作用说明】：无。
    public init() {}

    /// 【业务意图】：构造哑光白瓷旋钮顶盖微立体斜向渐变。
    /// 【边界条件】：保持指针刻线在其上的高对比度可读性。
    /// 【副作用说明】：纯函数返回 LinearGradient。
    public func makeRotaryCapGradient() -> LinearGradient {
        LinearGradient(
            colors: [
                PolyRGBAColor(hex24: 0xFFFFFF).swiftUIColor,
                PolyRGBAColor(hex24: 0xD7CEBD).swiftUIColor
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
}

/// 【职责说明】：根据枚举标识解析对应具体 `PolyThemeFactory` 实例的工厂解析注册点。
/// 【设计模式】：工厂注册选择器（Theme Factory Resolver）。
/// 【设计原则】：遵循依赖倒置原则（DIP），使顶层容器按偏好枚举获得抽象 `any PolyThemeFactory`。
public enum PolyThemeFactoryResolver {
    /// 【业务意图】：根据 `HorologyThemeMode` 返回对应的具体主题抽象工厂实例。
    /// 【边界条件】：全枚举覆盖，绝无默认回退死角。
    /// 【副作用说明】：纯无状态实例化。
    public static func resolve(for mode: HorologyThemeMode) -> any PolyThemeFactory {
        switch mode {
        case .smokedObsidian:
            return SmokedObsidianThemeFactory()
        case .ceramicDaylight:
            return CeramicDaylightThemeFactory()
        }
    }
}

/// 【职责说明】：承载 SwiftUI 环境树中当前活跃 `PolyThemeFactory` 默认值的内部环境键。
/// 【设计模式】：环境上下文注入键（SwiftUI EnvironmentKey）。
/// 【设计原则】：遵循依赖倒置原则（DIP），使子组件无需显式层层传参即可获取主题工厂。
private struct PolyThemeFactoryEnvironmentKey: EnvironmentKey {
    static let defaultValue: any PolyThemeFactory = SmokedObsidianThemeFactory()
}

extension EnvironmentValues {
    /// 【业务意图】：在 SwiftUI 环境树中向下传递当前活跃的 `PolyThemeFactory` 抽象工厂。
    /// 【边界条件】：未显式注入时默认回退至 `SmokedObsidianThemeFactory`。
    /// 【副作用说明】：读写 SwiftUI EnvironmentValues 字典槽。
    public var polyThemeFactory: any PolyThemeFactory {
        get { self[PolyThemeFactoryEnvironmentKey.self] }
        set { self[PolyThemeFactoryEnvironmentKey.self] = newValue }
    }
}
