import SwiftUI

/// 【职责说明】：提供支持亚千分位步进精度、零最小步长硬截断、>=44pt 复位热区与显式无障碍对比度的游标推子控件。
/// 【设计模式】：精密线性仪器控件（Vernier Linear Actuator Control）。
/// 【设计原则】：遵循单一职责原则（SRP）与数值鲁棒性原则，吸取过往盲评经验杜绝 step 钳位吃掉 0.0001 微调精度或倒置区间崩溃。
public struct VernierStepSlider: View {
    @Environment(\.polyThemeFactory) private var themeFactory

    /// 推子左侧英文标题
    public let title: String
    /// 安全物理闭区间
    public let range: ClosedRange<Double>
    /// 可选量化步长（nil 表示连续双精度无级微调，非 nil 时尊重任意微小正数如 0.0001）
    public let step: Double?
    /// 默认复位值
    public let defaultValue: Double
    /// 数值格式化器
    public let valueFormatter: (Double) -> String
    /// 控件可用开关
    public let isControlEnabled: Bool
    /// 跨越游标刻度触觉回调
    public let onDetentTick: (() -> Void)?
    /// 手势松开提交命令历史回调
    public let onCommit: ((Double, Double) -> Void)?

    @Binding private var value: Double
    @State private var dragStartValue: Double?

    /// 【业务意图】：构造游标精密推子并验证区间有限性与步长合法性。
    /// 【边界条件】：若 step <= 0 或非有限数则视为连续无级模式；绝不使用 max(step, 0.01) 破坏高精度微调。
    /// 【副作用说明】：绑定外部数值源。
    public init(
        title: String,
        value: Binding<Double>,
        in range: ClosedRange<Double>,
        step: Double? = nil,
        defaultValue: Double,
        isControlEnabled: Bool = true,
        valueFormatter: @escaping (Double) -> String = { String(format: "%.3f", $0) },
        onDetentTick: (() -> Void)? = nil,
        onCommit: ((Double, Double) -> Void)? = nil
    ) {
        let low = range.lowerBound.isFinite ? range.lowerBound : 0.0
        let high = (range.upperBound.isFinite && range.upperBound > low) ? range.upperBound : (low + 1.0)
        let resolvedRange = low...high

        self.title = title
        self._value = value
        self.range = resolvedRange
        if let rawStep = step, rawStep.isFinite, rawStep > 0.0 {
            self.step = rawStep
        } else {
            self.step = nil
        }
        self.defaultValue = defaultValue.isFinite
            ? min(max(defaultValue, resolvedRange.lowerBound), resolvedRange.upperBound)
            : resolvedRange.lowerBound
        self.isControlEnabled = isControlEnabled
        self.valueFormatter = valueFormatter
        self.onDetentTick = onDetentTick
        self.onCommit = onCommit
    }

    /// 【业务意图】：对任意目标数值执行有界钳位与高精度步长对齐（保留上下界端点精确可达性）。
    /// 【边界条件】：输入 NaN/Inf 时安全返回 defaultValue；接近上下界半步以内吸附至精确端点。
    /// 【副作用说明】：纯函数无状态计算。
    public func quantizeAndClamp(_ candidate: Double) -> Double {
        guard candidate.isFinite else { return defaultValue }
        let clamped = min(max(candidate, range.lowerBound), range.upperBound)
        guard let validStep = step else { return clamped }
        let tolerance = validStep * 0.45
        if abs(clamped - range.lowerBound) <= tolerance {
            return range.lowerBound
        }
        if abs(clamped - range.upperBound) <= tolerance {
            return range.upperBound
        }
        let stepsFromLow = ((clamped - range.lowerBound) / validStep).rounded()
        return min(max(range.lowerBound + stepsFromLow * validStep, range.lowerBound), range.upperBound)
    }

    private var safeCurrentValue: Double {
        quantizeAndClamp(value)
    }

    private var normalizedFraction: Double {
        let span = range.upperBound - range.lowerBound
        guard span > 1.0e-12 else { return 0.0 }
        return min(max((safeCurrentValue - range.lowerBound) / span, 0.0), 1.0)
    }

    /// 【业务意图】：渲染带 44pt 一键复位热区与精密游标滑块的线性推子视图。
    /// 【边界条件】：自适应父容器任意可用水平宽度。
    /// 【副作用说明】：纯 SwiftUI 视图声明。
    public var body: some View {
        let palette = themeFactory.palette
        let accent = isControlEnabled ? palette.accentTourbillonBrass : palette.inkDisabled
        let primaryInk = isControlEnabled ? palette.inkPrimary.swiftUIColor : palette.inkDisabled.swiftUIColor
        let secondaryInk = isControlEnabled ? palette.inkSecondary.swiftUIColor : palette.inkDisabled.swiftUIColor

        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 8) {
                Text(title)
                    .font(PolyLayoutTokens.controlLabelFont(size: 12.5, weight: .medium))
                    .foregroundStyle(secondaryInk)
                    .lineLimit(1)

                Spacer(minLength: 4)

                Text(valueFormatter(safeCurrentValue))
                    .font(PolyLayoutTokens.telemetryReadoutFont(size: 12.5, weight: .semibold))
                    .foregroundStyle(primaryInk)
                    .lineLimit(1)

                Button {
                    guard isControlEnabled else { return }
                    let prev = safeCurrentValue
                    let resetVal = quantizeAndClamp(defaultValue)
                    guard abs(prev - resetVal) > 1.0e-12 else { return }
                    value = resetVal
                    onDetentTick?()
                    onCommit?(prev, resetVal)
                } label: {
                    Image(systemName: "arrow.counterclockwise")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(secondaryInk)
                        .frame(
                            width: PolyLayoutTokens.minimumHitTargetDimension,
                            height: PolyLayoutTokens.minimumHitTargetDimension
                        )
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Reset \(title) to default")
            }

            GeometryReader { geo in
                let trackWidth = max(geo.size.width, 1.0)
                let thumbX = CGFloat(normalizedFraction) * trackWidth

                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(palette.panelSurface.swiftUIColor)
                        .frame(height: 8)
                        .overlay(
                            Capsule()
                                .strokeBorder(palette.bezelHairline.swiftUIColor, lineWidth: 1.0)
                        )

                    Capsule()
                        .fill(accent.swiftUIColor)
                        .frame(width: max(8.0, thumbX), height: 8)

                    RoundedRectangle(cornerRadius: 4, style: .continuous)
                        .fill(palette.cardElevated.swiftUIColor)
                        .frame(width: 16, height: 24)
                        .overlay(
                            RoundedRectangle(cornerRadius: 4, style: .continuous)
                                .strokeBorder(accent.swiftUIColor, lineWidth: 1.8)
                        )
                        .offset(x: min(max(thumbX - 8.0, 0.0), max(trackWidth - 16.0, 0.0)))
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .contentShape(Rectangle())
                .gesture(
                    DragGesture(minimumDistance: 0.0)
                        .onChanged { drag in
                            guard isControlEnabled else { return }
                            if dragStartValue == nil {
                                dragStartValue = safeCurrentValue
                            }
                            let frac = min(max(Double(drag.location.x / trackWidth), 0.0), 1.0)
                            let rawTarget = range.lowerBound + frac * (range.upperBound - range.lowerBound)
                            let quantized = quantizeAndClamp(rawTarget)
                            if abs(quantized - value) > 1.0e-12 {
                                value = quantized
                            }
                        }
                        .onEnded { _ in
                            guard isControlEnabled else { return }
                            if let origin = dragStartValue {
                                let finalVal = safeCurrentValue
                                if abs(finalVal - origin) > 1.0e-12 {
                                    onDetentTick?()
                                    onCommit?(origin, finalVal)
                                }
                            }
                            dragStartValue = nil
                        }
                )
            }
            .frame(height: PolyLayoutTokens.minimumHitTargetDimension)
        }
    }
}
