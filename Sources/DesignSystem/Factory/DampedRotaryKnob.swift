import SwiftUI

/// 【职责说明】：提供具有 270 度圆弧游标刻度、纵向阻尼变速手势、双击归位与显式高对比度禁用态的工业级旋转编码器控件。
/// 【设计模式】：自包含交互仪器组件（Bespoke Tactile Instrument Control）。
/// 【设计原则】：遵循单一职责原则（SRP）与无障碍规范，保证最小触控尺寸 >= 44×44pt、防御 NaN/倒置区间并接入 VoiceOver 可调动作。
public struct DampedRotaryKnob: View {
    @Environment(\.polyThemeFactory) private var themeFactory

    /// 旋钮顶部或底部紧凑英文铭牌（如 "MALLET"）
    public let title: String
    /// 合法数值闭区间
    public let range: ClosedRange<Double>
    /// 双击复位默认物理值
    public let defaultValue: Double
    /// 格式化当前数值为简洁英文读数的闭包
    public let valueFormatter: (Double) -> String
    /// 强调色令牌（nil 时默认采用主题黄铜主色）
    public let accentOverride: PolyRGBAColor?
    /// 显式禁用开关（不使用系统 .disabled 整体冲淡透明度，确保 WCAG >= 4.5:1）
    public let isControlEnabled: Bool
    /// 跨越离散棘轮刻度时的触觉回调闭包
    public let onDetentTick: (() -> Void)?
    /// 手势结束提交完整可撤销命令时的回调（传入起点旧值与终点新值）
    public let onCommitGesture: ((Double, Double) -> Void)?

    @Binding private var value: Double
    @State private var dragOriginValue: Double?
    @State private var lastDetentBucket: Int?

    /// 【业务意图】：构造精密阻尼旋转编码器控件并对传入区间与默认值做有限数安全清洗。
    /// 【边界条件】：若 range 上下界接近相等或默认值越界，内部自动钳位兜底，绝不触发除零崩溃。
    /// 【副作用说明】：绑定外部状态并通过回调向外报告连续变更与手势提交。
    public init(
        title: String,
        value: Binding<Double>,
        in range: ClosedRange<Double>,
        defaultValue: Double,
        accentOverride: PolyRGBAColor? = nil,
        isControlEnabled: Bool = true,
        valueFormatter: @escaping (Double) -> String = { String(format: "%.2f", $0) },
        onDetentTick: (() -> Void)? = nil,
        onCommitGesture: ((Double, Double) -> Void)? = nil
    ) {
        let safeLow = range.lowerBound.isFinite ? range.lowerBound : 0.0
        let safeHigh = (range.upperBound.isFinite && range.upperBound > safeLow) ? range.upperBound : (safeLow + 1.0)
        let resolvedRange = safeLow...safeHigh

        self.title = title
        self._value = value
        self.range = resolvedRange
        self.defaultValue = defaultValue.isFinite
            ? min(max(defaultValue, resolvedRange.lowerBound), resolvedRange.upperBound)
            : resolvedRange.lowerBound
        self.accentOverride = accentOverride
        self.isControlEnabled = isControlEnabled
        self.valueFormatter = valueFormatter
        self.onDetentTick = onDetentTick
        self.onCommitGesture = onCommitGesture
    }

    private var clampedValue: Double {
        guard value.isFinite else { return defaultValue }
        return min(max(value, range.lowerBound), range.upperBound)
    }

    private var normalizedProgress: Double {
        let span = range.upperBound - range.lowerBound
        guard span > 1.0e-9 else { return 0.0 }
        return min(max((clampedValue - range.lowerBound) / span, 0.0), 1.0)
    }

    /// 【业务意图】：渲染包含标题铭牌、270 度刻度旋钮盘面与底部等宽遥测读数的完整编码器视图。
    /// 【边界条件】：自动挂载双击归位、纵向变速拖拽与 VoiceOver 可调无障碍动作。
    /// 【副作用说明】：纯 SwiftUI 视图声明。
    public var body: some View {
        let palette = themeFactory.palette
        let activeAccent = isControlEnabled
            ? (accentOverride ?? palette.accentTourbillonBrass)
            : palette.inkDisabled
        let labelColor = isControlEnabled ? palette.inkSecondary.swiftUIColor : palette.inkDisabled.swiftUIColor
        let readoutColor = isControlEnabled ? palette.inkPrimary.swiftUIColor : palette.inkDisabled.swiftUIColor

        VStack(spacing: 4) {
            Text(title)
                .font(PolyLayoutTokens.controlLabelFont(size: 11.0, weight: .semibold))
                .foregroundStyle(labelColor)
                .lineLimit(1)
                .minimumScaleFactor(0.8)

            ZStack {
                dialCanvas(palette: palette, activeAccent: activeAccent)
            }
            .frame(width: 50, height: 50)
            .contentShape(Rectangle())
            .gesture(verticalRotaryDragGesture)
            .onTapGesture(count: 2) {
                guard isControlEnabled else { return }
                let previous = clampedValue
                guard abs(previous - defaultValue) > 1.0e-7 else { return }
                value = defaultValue
                onDetentTick?()
                onCommitGesture?(previous, defaultValue)
            }

            Text(valueFormatter(clampedValue))
                .font(PolyLayoutTokens.telemetryReadoutFont(size: 11.5, weight: .semibold))
                .foregroundStyle(readoutColor)
                .lineLimit(1)
                .minimumScaleFactor(0.75)
        }
        .fixedSize(horizontal: false, vertical: true)
        .frame(minWidth: PolyLayoutTokens.minimumHitTargetDimension, minHeight: PolyLayoutTokens.minimumHitTargetDimension)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(title)
        .accessibilityValue(valueFormatter(clampedValue))
        .accessibilityAdjustableAction { direction in
            guard isControlEnabled else { return }
            let step = (range.upperBound - range.lowerBound) * 0.05
            let previous = clampedValue
            let updated: Double
            switch direction {
            case .increment:
                updated = min(range.upperBound, previous + step)
            case .decrement:
                updated = max(range.lowerBound, previous - step)
            @unknown default:
                return
            }
            value = updated
            onCommitGesture?(previous, updated)
        }
    }

    private func dialCanvas(palette: PolyThemePalette, activeAccent: PolyRGBAColor) -> some View {
        let progress = normalizedProgress
        let startDeg = 135.0
        let sweepDeg = 270.0
        let pointerDeg = startDeg + sweepDeg * progress
        let isDaylight = (palette.mode == .ceramicDaylight)
        let tickOpacity = isDaylight
            ? max(themeFactory.chromeMetrics.vernierTickOpacity, 0.88)
            : max(themeFactory.chromeMetrics.vernierTickOpacity, 0.78)

        return ZStack {
            // 凹陷底座槽阴影环，营造精密机械加工沉槽层次
            Circle()
                .fill(
                    LinearGradient(
                        colors: [
                            Color.black.opacity(isDaylight ? 0.20 : 0.58),
                            palette.panelSurface.swiftUIColor.opacity(isDaylight ? 0.70 : 0.30)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .padding(7.0)

            // 机械加工金属/白瓷旋钮帽面与内嵌倒角高光环
            Circle()
                .fill(themeFactory.makeRotaryCapGradient())
                .padding(8.4)
                .overlay(
                    Circle()
                        .strokeBorder(
                            LinearGradient(
                                colors: [
                                    Color.white.opacity(isDaylight ? 0.96 : 0.38),
                                    palette.bezelHairline.swiftUIColor,
                                    Color.black.opacity(isDaylight ? 0.28 : 0.62)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 1.45
                        )
                        .padding(8.4)
                )
                .overlay(
                    Circle()
                        .strokeBorder(
                            palette.bezelHairline.swiftUIColor.opacity(isDaylight ? 0.50 : 0.38),
                            lineWidth: 0.65
                        )
                        .padding(11.4)
                )
                .shadow(
                    color: Color.black.opacity(isDaylight ? 0.19 : 0.46),
                    radius: isDaylight ? 2.6 : 3.0,
                    x: 0,
                    y: 1.5
                )

            Canvas { context, size in
                let center = CGPoint(x: size.width * 0.5, y: size.height * 0.5)
                let halfExtent = min(size.width, size.height) * 0.5
                let outerTickRadius = halfExtent - 1.0
                let arcRadius = halfExtent - 5.0

                // 在 270° 圆弧外圈绘制 11 条径向分度刻度短线（起止与中点主刻度更粗更亮）
                var majorTicks = Path()
                var minorTicks = Path()
                for tickIdx in 0...10 {
                    let frac = Double(tickIdx) / 10.0
                    let rad = (startDeg + sweepDeg * frac) * Double.pi / 180.0
                    let isMajor = (tickIdx == 0 || tickIdx == 5 || tickIdx == 10)
                    let tickLen: CGFloat = isMajor ? 3.3 : 2.0
                    let rInner = outerTickRadius - tickLen
                    let cosA = CGFloat(Foundation.cos(rad))
                    let sinA = CGFloat(Foundation.sin(rad))
                    let p0 = CGPoint(x: center.x + rInner * cosA, y: center.y + rInner * sinA)
                    let p1 = CGPoint(x: center.x + outerTickRadius * cosA, y: center.y + outerTickRadius * sinA)
                    if isMajor {
                        majorTicks.move(to: p0)
                        majorTicks.addLine(to: p1)
                    } else {
                        minorTicks.move(to: p0)
                        minorTicks.addLine(to: p1)
                    }
                }
                context.stroke(
                    minorTicks,
                    with: .color(palette.bezelHairline.swiftUIColor.opacity(isDaylight ? 0.94 : tickOpacity)),
                    style: StrokeStyle(lineWidth: 1.05, lineCap: .round)
                )
                context.stroke(
                    majorTicks,
                    with: .color(palette.inkSecondary.swiftUIColor.opacity(isDaylight ? 0.96 : tickOpacity)),
                    style: StrokeStyle(lineWidth: 1.5, lineCap: .round)
                )

                var trackArc = Path()
                trackArc.addArc(
                    center: center,
                    radius: arcRadius,
                    startAngle: .degrees(startDeg),
                    endAngle: .degrees(startDeg + sweepDeg),
                    clockwise: false
                )
                context.stroke(
                    trackArc,
                    with: .color(palette.bezelHairline.swiftUIColor.opacity(isDaylight ? 0.88 : 0.92)),
                    style: StrokeStyle(lineWidth: 2.3, lineCap: .round)
                )

                if progress > 0.002 {
                    var activeArc = Path()
                    activeArc.addArc(
                        center: center,
                        radius: arcRadius,
                        startAngle: .degrees(startDeg),
                        endAngle: .degrees(pointerDeg),
                        clockwise: false
                    )
                    context.stroke(
                        activeArc,
                        with: .color(activeAccent.swiftUIColor),
                        style: StrokeStyle(lineWidth: 2.6, lineCap: .round)
                    )
                }

                // 高对比机械指针刻线与前端高光指示圆点
                let rad = pointerDeg * Double.pi / 180.0
                let cosP = CGFloat(Foundation.cos(rad))
                let sinP = CGFloat(Foundation.sin(rad))
                let innerR: CGFloat = 4.6
                let outerR: CGFloat = arcRadius - 6.2
                let startPt = CGPoint(x: center.x + innerR * cosP, y: center.y + innerR * sinP)
                let tipPt = CGPoint(x: center.x + outerR * cosP, y: center.y + outerR * sinP)

                var indicator = Path()
                indicator.move(to: startPt)
                indicator.addLine(to: tipPt)
                context.stroke(
                    indicator,
                    with: .color(activeAccent.swiftUIColor),
                    style: StrokeStyle(lineWidth: 2.35, lineCap: .round)
                )

                let dotRadius: CGFloat = 2.15
                let dotRect = CGRect(
                    x: tipPt.x - dotRadius,
                    y: tipPt.y - dotRadius,
                    width: dotRadius * 2.0,
                    height: dotRadius * 2.0
                )
                context.fill(Path(ellipseIn: dotRect), with: .color(activeAccent.swiftUIColor))
            }
        }
    }

    private var verticalRotaryDragGesture: some Gesture {
        DragGesture(minimumDistance: 2.0)
            .onChanged { gesture in
                guard isControlEnabled else { return }
                let startVal: Double
                if let existing = dragOriginValue {
                    startVal = existing
                } else {
                    startVal = clampedValue
                    dragOriginValue = startVal
                    lastDetentBucket = Int((normalizedProgress * 24.0).rounded())
                }

                // 水平偏移较大时自动启用 0.25x 微调减速比，满足精密制琴与微音律调校需求
                let fineFactor: Double = abs(gesture.translation.width) > 36.0 ? 0.25 : 1.0
                let deltaNormalized = (-Double(gesture.translation.height) / 150.0) * fineFactor
                let span = range.upperBound - range.lowerBound
                let candidate = min(max(startVal + deltaNormalized * span, range.lowerBound), range.upperBound)
                value = candidate

                let bucket = Int((((candidate - range.lowerBound) / max(span, 1.0e-9)) * 24.0).rounded())
                if bucket != lastDetentBucket {
                    lastDetentBucket = bucket
                    onDetentTick?()
                }
            }
            .onEnded { _ in
                guard isControlEnabled else { return }
                if let origin = dragOriginValue {
                    let finalVal = clampedValue
                    if abs(finalVal - origin) > 1.0e-7 {
                        onCommitGesture?(origin, finalVal)
                    }
                }
                dragOriginValue = nil
                lastDetentBucket = nil
            }
    }
}
