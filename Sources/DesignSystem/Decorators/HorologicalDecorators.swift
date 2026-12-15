import SwiftUI

/// 【职责说明】：为任意仪器面板动态叠加拉丝金属圆角底板、1pt 精密机械倒角线与主题自适应微阴影的视图装饰器。
/// 【设计模式】：装饰器模式（GoF Decorator Pattern via SwiftUI ViewModifier）。
/// 【设计原则】：遵循开闭原则（OCP）与单一职责原则（SRP），避免在各工作舱视图中重复拼装背景与边框代码。
public struct HorologicalBezelDecorator: ViewModifier {
    @Environment(\.polyThemeFactory) private var themeFactory
    /// 是否使用凸起二级卡片底色（false 则使用一级仪表盘底色）
    public let isElevatedCard: Bool
    /// 边框圆角半径
    public let cornerRadius: CGFloat
    /// 内边距大小
    public let innerPadding: CGFloat

    /// 【业务意图】：构造机械倒角面板装饰器。
    /// 【边界条件】：圆角与内边距自动保护为非负数。
    /// 【副作用说明】：纯视图修饰配置。
    public init(
        isElevatedCard: Bool = true,
        cornerRadius: CGFloat = PolyLayoutTokens.subpanelCornerRadius,
        innerPadding: CGFloat = 12.0
    ) {
        self.isElevatedCard = isElevatedCard
        self.cornerRadius = max(0.0, cornerRadius)
        self.innerPadding = max(0.0, innerPadding)
    }

    /// 【业务意图】：将圆角金属底板、1pt 倒角描边、顶缘内高光与微阴影叠加至目标内容视图。
    /// 【边界条件】：自动适配当前注入环境的深浅主题表面色。
    /// 【副作用说明】：纯 SwiftUI 视图树组合。
    public func body(content: Content) -> some View {
        let palette = themeFactory.palette
        let metrics = themeFactory.chromeMetrics
        let isDaylight = (palette.mode == .ceramicDaylight)
        let fill = isElevatedCard ? palette.cardElevated.swiftUIColor : palette.panelSurface.swiftUIColor
        let topSpecularOpacity = isDaylight ? (isElevatedCard ? 0.85 : 0.55) : 0.10

        content
            .padding(innerPadding)
            .background(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(fill)
            )
            .overlay(
                RoundedRectangle(cornerRadius: max(0.0, cornerRadius - 1.0), style: .continuous)
                    .strokeBorder(
                        LinearGradient(
                            colors: [
                                Color.white.opacity(topSpecularOpacity),
                                Color.clear
                            ],
                            startPoint: .top,
                            endPoint: .center
                        ),
                        lineWidth: 0.9
                    )
                    .padding(1.0)
            )
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .strokeBorder(
                        palette.bezelHairline.swiftUIColor,
                        lineWidth: max(metrics.bezelLineWidth, isDaylight ? 1.15 : 1.0)
                    )
            )
            .shadow(
                color: Color.black.opacity(metrics.elevationShadowOpacity),
                radius: metrics.elevationShadowRadius,
                x: 0,
                y: 3
            )
    }
}

/// 【职责说明】：为激活态声学元件附加主题感知的示波荧光辉光与高亮边框装饰器（日光模式下自动收敛辉光转为锐利青铜描边）。
/// 【设计模式】：装饰器模式（GoF Conditional Optical Decorator）。
/// 【设计原则】：遵循里氏替换原则（LSP），保证深色暗房辉光在日光白瓷主题下绝不糊成脏雾。
public struct PhosphorGlowDecorator: ViewModifier {
    @Environment(\.polyThemeFactory) private var themeFactory
    /// 荧光色彩令牌
    public let accentColor: PolyRGBAColor
    /// 当前是否处于激活点亮态
    public let isIlluminated: Bool
    /// 容器圆角半径
    public let cornerRadius: CGFloat

    /// 【业务意图】：构造可控激活态的示波荧光边缘装饰器。
    /// 【边界条件】：isIlluminated 为 false 时不叠加额外 GPU 阴影开销。
    /// 【副作用说明】：纯视图渲染修饰。
    public init(
        accentColor: PolyRGBAColor,
        isIlluminated: Bool,
        cornerRadius: CGFloat = PolyLayoutTokens.pillCornerRadius
    ) {
        self.accentColor = accentColor
        self.isIlluminated = isIlluminated
        self.cornerRadius = max(0.0, cornerRadius)
    }

    /// 【业务意图】：根据激活态为目标控件附加荧光描边与柔和外发光。
    /// 【边界条件】：日光白瓷模式下自动将 glowRadius 置 0 以保持清晰边缘。
    /// 【副作用说明】：纯 SwiftUI 视图树组合。
    public func body(content: Content) -> some View {
        let glowRadius = isIlluminated ? themeFactory.chromeMetrics.activePhosphorGlowRadius : 0.0
        let strokeColor = isIlluminated
            ? accentColor.swiftUIColor
            : themeFactory.palette.bezelHairline.swiftUIColor

        content
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .strokeBorder(strokeColor, lineWidth: isIlluminated ? 1.5 : 1.0)
            )
            .shadow(
                color: isIlluminated && glowRadius > 0.0 ? accentColor.swiftUIColor.opacity(0.42) : .clear,
                radius: glowRadius
            )
    }
}

/// 【职责说明】：为静音橡皮休止边指示器或旁通模块渲染哑光炭黑双虚线缓冲边框的装饰器。
/// 【设计模式】：装饰器模式（GoF Acoustic State Decorator）。
/// 【设计原则】：遵循单一职责原则（SRP），使列表胶囊与舞台图例共享统一的 `MutedRubber` 视觉符号。
public struct MutedRubberBumperDecorator: ViewModifier {
    @Environment(\.polyThemeFactory) private var themeFactory
    /// 是否启用静音橡皮虚线外观
    public let isMutedRubber: Bool
    /// 圆角半径
    public let cornerRadius: CGFloat

    /// 【业务意图】：构造静音橡皮垫双虚线边框装饰器。
    /// 【边界条件】：未静音时不覆盖原有实线边框。
    /// 【副作用说明】：纯视图绘制叠加。
    public init(isMutedRubber: Bool, cornerRadius: CGFloat = 10.0) {
        self.isMutedRubber = isMutedRubber
        self.cornerRadius = max(0.0, cornerRadius)
    }

    /// 【业务意图】：在静音橡皮边开启时叠加双虚线缓冲描边。
    /// 【边界条件】：非静音态下零额外绘制层。
    /// 【副作用说明】：纯 SwiftUI 视图树组合。
    public func body(content: Content) -> some View {
        let bumperColor = themeFactory.palette.mutedRubberBumper.swiftUIColor
        content.overlay {
            if isMutedRubber {
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .strokeBorder(
                        bumperColor,
                        style: StrokeStyle(lineWidth: 1.5, lineCap: .round, dash: [5.0, 4.0])
                    )
            }
        }
    }
}

/// 【职责说明】：为旋转舞台或圆形相位图外围动态叠加精密游标角度分度刻度环的画布装饰器。
/// 【设计模式】：装饰器模式（GoF Vernier Reticle Decorator）。
/// 【设计原则】：遵循开闭原则（OCP），任意圆形声学仪表均可一键挂载标准钟表刻度外圈。
public struct VernierScaleRingDecorator: ViewModifier {
    @Environment(\.polyThemeFactory) private var themeFactory
    /// 圆周总刻度齿数（默认 36 齿，每 10 度一齿，每 30 度长主齿）
    public let tickCount: Int
    /// 刻度环内缩边距
    public let insetPadding: CGFloat

    /// 【业务意图】：构造圆形钟表游标刻度环叠加修饰器。
    /// 【边界条件】：tickCount 自动钳位在 [12, 120] 合理密度区间。
    /// 【副作用说明】：通过轻量 SwiftUI Canvas 绘制静态矢量刻度，无状态副作用。
    public init(tickCount: Int = 36, insetPadding: CGFloat = 4.0) {
        self.tickCount = min(max(tickCount, 12), 120)
        self.insetPadding = max(0.0, insetPadding)
    }

    /// 【业务意图】：在圆形仪器周围叠加不拦截点击的精密角度游标分度环。
    /// 【边界条件】：当视图可用半径小于 16pt 时自动跳过绘制防止负半径异常。
    /// 【副作用说明】：纯 SwiftUI Canvas 矢量叠加。
    public func body(content: Content) -> some View {
        let palette = themeFactory.palette
        let tickOpacity = max(
            themeFactory.chromeMetrics.vernierTickOpacity,
            palette.mode == .ceramicDaylight ? 0.72 : themeFactory.chromeMetrics.vernierTickOpacity
        )

        content.overlay {
            Canvas { context, size in
                let center = CGPoint(x: size.width * 0.5, y: size.height * 0.5)
                let outerRadius = min(size.width, size.height) * 0.5 - insetPadding
                guard outerRadius > 16.0 else { return }

                var majorPath = Path()
                var minorPath = Path()

                for idx in 0..<tickCount {
                    let angle = (Double(idx) / Double(tickCount)) * 2.0 * Double.pi - Double.pi * 0.5
                    let isMajor = (idx % 3) == 0
                    let tickLength: CGFloat = isMajor ? 7.0 : 3.5
                    let innerRadius = outerRadius - tickLength

                    let cosA = CGFloat(Foundation.cos(angle))
                    let sinA = CGFloat(Foundation.sin(angle))
                    let p0 = CGPoint(x: center.x + innerRadius * cosA, y: center.y + innerRadius * sinA)
                    let p1 = CGPoint(x: center.x + outerRadius * cosA, y: center.y + outerRadius * sinA)

                    if isMajor {
                        majorPath.move(to: p0)
                        majorPath.addLine(to: p1)
                    } else {
                        minorPath.move(to: p0)
                        minorPath.addLine(to: p1)
                    }
                }

                context.stroke(
                    minorPath,
                    with: .color(palette.bezelHairline.swiftUIColor.opacity(tickOpacity)),
                    lineWidth: 1.0
                )
                context.stroke(
                    majorPath,
                    with: .color(palette.inkSecondary.swiftUIColor.opacity(tickOpacity)),
                    lineWidth: 1.4
                )
            }
            .allowsHitTesting(false)
        }
    }
}

/// 【职责说明】：为工具栏拨片、拓扑按钮与课程标签提供统一的机械圆角底色与细线倒角描边装饰器。
/// 【设计模式】：装饰器模式（GoF Reusable Control Chrome Decorator）。
/// 【设计原则】：遵循 DRY 与开闭原则（OCP），将各工作舱重复的选中态/常态按钮外壳收敛为单一可组合修饰器。
public struct HorologicalChipSurfaceDecorator: ViewModifier {
    @Environment(\.polyThemeFactory) private var themeFactory
    /// 当前拨片是否处于选中高亮态
    public let isSelected: Bool
    /// 选中态自定义填充色（默认使用陀飞轮拉丝黄铜主色）
    public let activeFillToken: PolyRGBAColor?
    /// 选中态自定义边框色（默认跟随填充色）
    public let activeStrokeToken: PolyRGBAColor?
    /// 未选中态是否使用较沉的一级仪表盘底色（默认使用凸起卡片色）
    public let inactiveIsPanelSurface: Bool
    /// 圆角半径
    public let cornerRadius: CGFloat

    /// 【业务意图】：构造可参数化的精密机械拨片按钮外壳装饰器。
    /// 【边界条件】：圆角自动钳位为非负数。
    /// 【副作用说明】：纯视图修饰配置。
    public init(
        isSelected: Bool = false,
        activeFillToken: PolyRGBAColor? = nil,
        activeStrokeToken: PolyRGBAColor? = nil,
        inactiveIsPanelSurface: Bool = false,
        cornerRadius: CGFloat = 10.0
    ) {
        self.isSelected = isSelected
        self.activeFillToken = activeFillToken
        self.activeStrokeToken = activeStrokeToken
        self.inactiveIsPanelSurface = inactiveIsPanelSurface
        self.cornerRadius = max(0.0, cornerRadius)
    }

    /// 【业务意图】：根据选中态与当前深浅主题渲染圆角底色、精密倒角边框与微内高光。
    /// 【边界条件】：无分支隐式阴影，确保高频滚动拨片组维持 120Hz 流畅帧率。
    /// 【副作用说明】：纯 SwiftUI 视图树组合。
    public func body(content: Content) -> some View {
        let palette = themeFactory.palette
        let isDaylight = (palette.mode == .ceramicDaylight)
        let resolvedActiveFill = activeFillToken ?? palette.accentTourbillonBrass
        let resolvedActiveStroke = activeStrokeToken ?? resolvedActiveFill
        let inactiveFill = inactiveIsPanelSurface ? palette.panelSurface : palette.cardElevated
        let innerHighlightOpacity = isSelected ? 0.18 : (isDaylight ? 0.72 : 0.11)
        let borderWidth: CGFloat = isSelected ? 1.25 : (isDaylight ? 1.15 : 1.05)

        content
            .background(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill((isSelected ? resolvedActiveFill : inactiveFill).swiftUIColor)
            )
            .overlay(
                RoundedRectangle(cornerRadius: max(0.0, cornerRadius - 1.0), style: .continuous)
                    .strokeBorder(
                        LinearGradient(
                            colors: [
                                Color.white.opacity(innerHighlightOpacity),
                                Color.clear
                            ],
                            startPoint: .top,
                            endPoint: .bottom
                        ),
                        lineWidth: 0.85
                    )
                    .padding(1.0)
            )
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .strokeBorder(
                        (isSelected ? resolvedActiveStroke : palette.bezelHairline).swiftUIColor,
                        lineWidth: borderWidth
                    )
            )
    }
}

/// 【职责说明】：为舞台与工作舱遥测数值徽章渲染统一的胶囊底板与细线金属边框装饰器。
/// 【设计模式】：装饰器模式（GoF Telemetry Capsule Decorator）。
/// 【设计原则】：遵循单一职责原则（SRP）与 DRY 铁律，消除多工作舱遥测浮层中的重复胶囊样式代码。
public struct HorologicalTelemetryPillDecorator: ViewModifier {
    @Environment(\.polyThemeFactory) private var themeFactory
    /// 水平内边距
    public let horizontalPadding: CGFloat
    /// 垂直内边距
    public let verticalPadding: CGFloat

    /// 【业务意图】：构造精密遥测胶囊徽章装饰器。
    /// 【边界条件】：内边距自动钳位为非负数。
    /// 【副作用说明】：纯视图修饰配置。
    public init(horizontalPadding: CGFloat = 9.0, verticalPadding: CGFloat = 5.0) {
        self.horizontalPadding = max(0.0, horizontalPadding)
        self.verticalPadding = max(0.0, verticalPadding)
    }

    /// 【业务意图】：为单行遥测文本叠加主题感知的胶囊底色与 1pt 倒角描边。
    /// 【边界条件】：自动响应深浅双主题表面色切换。
    /// 【副作用说明】：纯 SwiftUI 视图树组合。
    public func body(content: Content) -> some View {
        let palette = themeFactory.palette
        content
            .padding(.horizontal, horizontalPadding)
            .padding(.vertical, verticalPadding)
            .background(Capsule().fill(palette.panelSurface.swiftUIColor))
            .overlay(Capsule().strokeBorder(palette.bezelHairline.swiftUIColor, lineWidth: 1.0))
    }
}

/// 【职责说明】：为横向超宽卡片与预设芯片滚动区附加右侧渐隐蒙版装饰器，彻底消除边缘硬裁切观感。
/// 【设计模式】：装饰器模式（GoF Scroll Edge Mask Decorator）。
/// 【设计原则】：遵循 DRY 与单一职责原则（SRP），供六大工作舱所有横向滚动条统一复用。
public struct HorizontalScrollEdgeFadeDecorator: ViewModifier {
    private let trailingFadeFraction: CGFloat

    /// 【业务意图】：构造水平滚动右缘渐隐长度装饰器。
    /// 【边界条件】：比例安全限制在 `[0.02, 0.25]` 范围内。
    /// 【副作用说明】：纯透明蒙版配置。
    public init(trailingFadeFraction: CGFloat = 0.14) {
        self.trailingFadeFraction = min(max(trailingFadeFraction, 0.02), 0.25)
    }

    /// 【业务意图】：对可横滑视图末尾平滑叠加渐隐遮罩提示可继续横向滑动。
    /// 【边界条件】：不影响内部手势点击区域。
    /// 【副作用说明】：返回带蒙版修饰的视图。
    public func body(content: Content) -> some View {
        let solidEnd = max(0.75, 1.0 - trailingFadeFraction)
        content.mask(
            LinearGradient(
                stops: [
                    .init(color: .black, location: 0.0),
                    .init(color: .black, location: solidEnd),
                    .init(color: .clear, location: 1.0)
                ],
                startPoint: .leading,
                endPoint: .trailing
            )
        )
    }
}

extension View {
    /// 【业务意图】：链式挂载机械倒角面板装饰器。
    /// 【边界条件】：透传圆角与内边距配置。
    /// 【副作用说明】：返回被装饰后的新视图值。
    public func horologicalBezel(
        isElevatedCard: Bool = true,
        cornerRadius: CGFloat = PolyLayoutTokens.subpanelCornerRadius,
        innerPadding: CGFloat = 12.0
    ) -> some View {
        modifier(
            HorologicalBezelDecorator(
                isElevatedCard: isElevatedCard,
                cornerRadius: cornerRadius,
                innerPadding: innerPadding
            )
        )
    }

    /// 【业务意图】：链式挂载示波荧光边缘高亮装饰器。
    /// 【边界条件】：日光主题下自动抑制模糊光晕。
    /// 【副作用说明】：返回被装饰后的新视图值。
    public func phosphorGlow(
        accent: PolyRGBAColor,
        isIlluminated: Bool,
        cornerRadius: CGFloat = PolyLayoutTokens.pillCornerRadius
    ) -> some View {
        modifier(
            PhosphorGlowDecorator(
                accentColor: accent,
                isIlluminated: isIlluminated,
                cornerRadius: cornerRadius
            )
        )
    }

    /// 【业务意图】：链式挂载静音橡皮休止边双虚线装饰器。
    /// 【边界条件】：仅当 isMutedRubber 为 true 时绘制虚线描边。
    /// 【副作用说明】：返回被装饰后的新视图值。
    public func mutedRubberBumper(isMutedRubber: Bool, cornerRadius: CGFloat = 10.0) -> some View {
        modifier(MutedRubberBumperDecorator(isMutedRubber: isMutedRubber, cornerRadius: cornerRadius))
    }

    /// 【业务意图】：链式挂载钟表圆周游标分度刻度环装饰器。
    /// 【边界条件】：不拦截底层触控手势（allowsHitTesting == false）。
    /// 【副作用说明】：返回被装饰后的新视图值。
    public func vernierScaleRing(tickCount: Int = 36, insetPadding: CGFloat = 4.0) -> some View {
        modifier(VernierScaleRingDecorator(tickCount: tickCount, insetPadding: insetPadding))
    }

    /// 【业务意图】：链式挂载精密机械拨片按钮底板与倒角描边装饰器。
    /// 【边界条件】：支持自定义选中填充与描边令牌。
    /// 【副作用说明】：返回被装饰后的新视图值。
    public func horologicalChipSurface(
        isSelected: Bool = false,
        activeFill: PolyRGBAColor? = nil,
        activeStroke: PolyRGBAColor? = nil,
        inactiveIsPanelSurface: Bool = false,
        cornerRadius: CGFloat = 10.0
    ) -> some View {
        modifier(
            HorologicalChipSurfaceDecorator(
                isSelected: isSelected,
                activeFillToken: activeFill,
                activeStrokeToken: activeStroke,
                inactiveIsPanelSurface: inactiveIsPanelSurface,
                cornerRadius: cornerRadius
            )
        )
    }

    /// 【业务意图】：链式挂载舞台与仪表盘遥测胶囊徽章装饰器。
    /// 【边界条件】：透传水平与垂直内边距。
    /// 【副作用说明】：返回被装饰后的新视图值。
    public func horologicalTelemetryPill(
        horizontalPadding: CGFloat = 9.0,
        verticalPadding: CGFloat = 5.0
    ) -> some View {
        modifier(
            HorologicalTelemetryPillDecorator(
                horizontalPadding: horizontalPadding,
                verticalPadding: verticalPadding
            )
        )
    }

    /// 【业务意图】：链式挂载横向滚动右缘渐隐装饰器消除字面半截硬裁切。
    /// 【边界条件】：默认右侧渐隐占比 14%。
    /// 【副作用说明】：返回带平滑蒙版后的新视图值。
    public func horizontalScrollEdgeFade(trailingFadeFraction: CGFloat = 0.14) -> some View {
        modifier(HorizontalScrollEdgeFadeDecorator(trailingFadeFraction: trailingFadeFraction))
    }

    /// 【业务意图】：链式挂载纵向滚动底缘渐隐装饰器，柔和衔接底部凸轮导航轨以消除卡片文字半截硬裁切。
    /// 【边界条件】：默认底部渐隐占比 6%。
    /// 【副作用说明】：返回带平滑蒙版后的新视图值。
    public func verticalScrollEdgeFade(bottomFadeFraction: CGFloat = 0.06) -> some View {
        modifier(VerticalScrollEdgeFadeDecorator(bottomFadeFraction: bottomFadeFraction))
    }
}

/// 【职责说明】：为可滚动垂直工作舱内容动态叠加底部透明过渡蒙版，消除与底部凸轮导航轨交界处的文字硬裁切。
/// 【设计模式】：装饰器模式（GoF Edge Fade Decorator）。
/// 【设计原则】：遵循单一职责原则（SRP）与开闭原则（OCP），不侵入底层列表或卡片结构即可实现边缘视觉柔和化。
public struct VerticalScrollEdgeFadeDecorator: ViewModifier {
    /// 底部渐隐占容器总高度比例
    public let bottomFadeFraction: CGFloat

    /// 【业务意图】：构造纵向边缘渐隐蒙版装饰器。
    /// 【边界条件】：自动将渐隐比例钳位在 `[0.02, 0.25]` 安全视觉区间。
    /// 【副作用说明】：纯视图渲染修饰。
    public init(bottomFadeFraction: CGFloat = 0.06) {
        self.bottomFadeFraction = min(max(bottomFadeFraction, 0.02), 0.25)
    }

    /// 【业务意图】：在垂直滚动视口底缘叠加平滑透明度渐变蒙版。
    /// 【边界条件】：顶缘与主视觉区保持 100% 不透明清晰显示。
    /// 【副作用说明】：仅作用于合成阶段 Alpha 通道，不拦截触控事件。
    public func body(content: Content) -> some View {
        let stopLocation = max(0.75, 1.0 - bottomFadeFraction)
        content.mask(
            LinearGradient(
                stops: [
                    .init(color: .black, location: 0.0),
                    .init(color: .black, location: stopLocation),
                    .init(color: .clear, location: 1.0)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
        )
    }
}
