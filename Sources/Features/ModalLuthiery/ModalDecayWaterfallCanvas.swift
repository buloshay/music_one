import SwiftUI

/// 【职责说明】：渲染三维等轴测 8 阶模态衰减瀑布谱（`ModalDecayWaterfallCanvas`），直观展示各阶泛音的空间激励分贝柱、等轴时间余韵衰退带以及克拉尼节线 `> 35 dB` 消隐状态。
/// 【设计模式】：预计算等轴测频谱画布（Precomputed 3D-Isometric Waterfall Canvas）。
/// 【设计原则】：遵循单一职责原则（SRP），`Canvas` 闭包仅消费 `facade.waterfallSlices` 预计算归一化高度，横纵坐标轴标签采用宽松非重叠排布。
public struct ModalDecayWaterfallCanvas: View {
    @Environment(\.polyThemeFactory) private var themeFactory
    private let facade: ModalLuthieryFacade

    /// 【业务意图】：绑定物理模态制琴门面构造三维等轴测模态衰减瀑布谱视图。
    /// 【边界条件】：支持点击任意泛音列切换当前聚焦的克拉尼节线模态。
    /// 【副作用说明】：纯视图构造。
    public init(facade: ModalLuthieryFacade) {
        self.facade = facade
    }

    /// 渲染顶部聚焦泛音物理指标摘要与三维等轴测 8 阶衰减瀑布画布
    public var body: some View {
        let palette = themeFactory.palette
        let slices = facade.waterfallSlices
        let focusedIdx = min(max(facade.focusedPartialIndex, 0), max(0, slices.count - 1))
        let focusedSlice = slices.isEmpty ? nil : slices[focusedIdx]

        let isDaylight = (palette.mode == .ceramicDaylight)

        VStack(spacing: 6) {
            HStack(spacing: 6) {
                Text("8-MODE ISOMETRIC WATERFALL")
                    .font(PolyLayoutTokens.telemetryReadoutFont(size: 11.0, weight: .bold))
                    .foregroundStyle(palette.inkSecondary.swiftUIColor)

                Spacer(minLength: 4)

                if let slice = focusedSlice {
                    Text(
                        slice.isMutedAboveNyquist
                            ? "\(slice.shortAxisLabel) NYQUIST MUTE"
                            : String(
                                format: "%@ %.0f Hz · T60 %.2fs",
                                slice.shortAxisLabel,
                                slice.frequencyHz,
                                slice.modeDecayT60Seconds
                            )
                    )
                    .font(PolyLayoutTokens.telemetryReadoutFont(size: 11.0, weight: .semibold))
                    .foregroundStyle(palette.accentTourbillonBrass.swiftUIColor)
                    .lineLimit(1)
                }
            }

            GeometryReader { proxy in
                Canvas { context, size in
                    drawIsometricWaterfall(
                        context: &context,
                        size: size,
                        slices: slices,
                        focusedIndex: focusedIdx,
                        palette: palette
                    )
                }
                .contentShape(Rectangle())
                .accessibilityIdentifier("luthiery.waterfallCanvas")
                .gesture(
                    SpatialTapGesture(count: 1)
                        .onEnded { tap in
                            guard !slices.isEmpty else { return }
                            let leftMargin: CGFloat = 38.0
                            let rightMargin: CGFloat = 34.0
                            let usableW = max(1.0, proxy.size.width - leftMargin - rightMargin)
                            let frac = (tap.location.x - leftMargin) / usableW
                            let col = Int((frac * CGFloat(slices.count)).rounded(.down))
                            if (0..<slices.count).contains(col) {
                                facade.selectFocusedPartial(col)
                            }
                        }
                )
            }
            .frame(minHeight: 126)
            .background(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(palette.chassisVoid.swiftUIColor)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .strokeBorder(palette.bezelHairline.swiftUIColor, lineWidth: isDaylight ? 1.35 : 1.0)
            )
        }
        .horologicalBezel(
            isElevatedCard: false,
            cornerRadius: PolyLayoutTokens.instrumentBezelCornerRadius,
            innerPadding: 8
        )
        .overlay(
            RoundedRectangle(cornerRadius: PolyLayoutTokens.instrumentBezelCornerRadius, style: .continuous)
                .strokeBorder(palette.bezelHairline.swiftUIColor, lineWidth: isDaylight ? 1.35 : 0.0)
        )
    }

    private func drawIsometricWaterfall(
        context: inout GraphicsContext,
        size: CGSize,
        slices: [WaterfallPartialSlice],
        focusedIndex: Int,
        palette: PolyThemePalette
    ) {
        guard !slices.isEmpty else { return }

        let leftMargin: CGFloat = 38.0
        let rightMargin: CGFloat = 36.0
        let topMargin: CGFloat = 18.0
        let bottomMargin: CGFloat = 22.0

        // 等轴测向右上深处推进的总偏移量（模拟时间轴 t -> T60）
        let isoShiftX: CGFloat = 22.0
        let isoShiftY: CGFloat = -18.0

        let frontBaseY = size.height - bottomMargin
        let plotWidth = max(40.0, size.width - leftMargin - rightMargin - isoShiftX)
        let maxBarHeight = max(38.0, frontBaseY - topMargin + isoShiftY)

        let isLight = (palette.mode == .ceramicDaylight)
        let gridStrokeColor = isLight
            ? palette.inkSecondary.swiftUIColor.opacity(0.44)
            : palette.subtleGridLine.swiftUIColor
        let axisLabelColor = isLight
            ? palette.inkPrimary.swiftUIColor.opacity(0.92)
            : palette.inkSecondary.swiftUIColor

        // 1. 绘制不重叠的分贝水平基准线（0 dB, -30 dB, -60 dB 三档宽间距刻度，彻底杜绝纵轴数字碰撞）
        let dbTicks: [(String, CGFloat)] = [("0dB", 1.0), ("-30", 0.5), ("-60", 0.0)]
        for (labelStr, normY) in dbTicks {
            let yPos = frontBaseY - normY * maxBarHeight
            var line = Path()
            line.move(to: CGPoint(x: leftMargin, y: yPos))
            line.addLine(to: CGPoint(x: leftMargin + plotWidth, y: yPos))
            context.stroke(line, with: .color(gridStrokeColor), lineWidth: isLight ? 1.1 : 0.8)

            let tickText = Text(labelStr)
                .font(PolyLayoutTokens.telemetryReadoutFont(size: 10.2, weight: isLight ? .bold : .medium))
                .foregroundColor(axisLabelColor)
            context.draw(tickText, at: CGPoint(x: leftMargin - 5, y: yPos), anchor: .trailing)
        }

        let colStep = plotWidth / CGFloat(slices.count)
        let barWidth = min(20.0, colStep * 0.48)

        // 2. 逐阶绘制向后延展的等轴时间余韵衰退丝带与前景主分贝柱
        for (idx, slice) in slices.enumerated() {
            let centerX = leftMargin + (CGFloat(idx) + 0.5) * colStep
            let isFocused = (idx == focusedIndex)
            let isSuppressed = slice.isDeeplySuppressedByNode

            let baseTint: Color = {
                if slice.isMutedAboveNyquist {
                    return palette.inkDisabled.swiftUIColor
                } else if isSuppressed {
                    return palette.accentCopperHarmonic.swiftUIColor
                } else if isFocused {
                    return palette.accentTourbillonBrass.swiftUIColor
                } else {
                    return palette.accentCeladonPhosphor.swiftUIColor
                }
            }()

            // 绘制三维等轴测时间衰减侧面多边形丝带（跳过超低高度底噪声柱以消除底边斜向毛刺）
            let ribbonCount = slice.timeRibbonHeights.count
            let barH = max(3.0, CGFloat(slice.normalizedBarHeight) * maxBarHeight)
            if ribbonCount >= 2 && barH >= 5.0 {
                let startOffsetX = barWidth * 0.42
                var ribbonPoly = Path()
                var ribbonCrest = Path()
                for rIdx in 0..<ribbonCount {
                    let depthFrac = CGFloat(rIdx) / CGFloat(ribbonCount - 1)
                    let px = centerX + startOffsetX + depthFrac * isoShiftX
                    let basePy = frontBaseY + depthFrac * isoShiftY
                    let topPy = basePy - CGFloat(slice.timeRibbonHeights[rIdx]) * maxBarHeight
                    let pt = CGPoint(x: px, y: topPy)
                    if rIdx == 0 {
                        ribbonPoly.move(to: pt)
                        ribbonCrest.move(to: pt)
                    } else {
                        ribbonPoly.addLine(to: pt)
                        ribbonCrest.addLine(to: pt)
                    }
                }
                for rIdx in stride(from: ribbonCount - 1, through: 0, by: -1) {
                    let depthFrac = CGFloat(rIdx) / CGFloat(ribbonCount - 1)
                    let px = centerX + startOffsetX + depthFrac * isoShiftX
                    let basePy = frontBaseY + depthFrac * isoShiftY
                    ribbonPoly.addLine(to: CGPoint(x: px, y: basePy))
                }
                ribbonPoly.closeSubpath()
                let fillOpacity = isFocused ? (isLight ? 0.52 : 0.34) : (isLight ? 0.36 : 0.20)
                context.fill(ribbonPoly, with: .color(baseTint.opacity(fillOpacity)))
                if isLight {
                    context.stroke(
                        ribbonCrest,
                        with: .color(baseTint.opacity(isFocused ? 0.92 : 0.74)),
                        style: StrokeStyle(lineWidth: 1.35, lineCap: .round)
                    )
                }
            }

            // 绘制前景瞬态空间耦合分贝立柱
            let barRect = CGRect(
                x: centerX - barWidth * 0.5,
                y: frontBaseY - barH,
                width: barWidth,
                height: barH
            )
            let barPath = Path(roundedRect: barRect, cornerRadius: 3.0)
            context.fill(barPath, with: .color(baseTint.opacity(isSuppressed ? (isLight ? 0.54 : 0.38) : (isLight ? 0.96 : 0.88))))

            if isSuppressed {
                context.stroke(
                    barPath,
                    with: .color(palette.accentCopperHarmonic.swiftUIColor),
                    style: StrokeStyle(lineWidth: isLight ? 1.7 : 1.4, dash: [3, 2])
                )
            } else if isFocused {
                context.stroke(barPath, with: .color(palette.inkPrimary.swiftUIColor), lineWidth: isLight ? 1.7 : 1.3)
            } else if isLight {
                context.stroke(barPath, with: .color(baseTint), lineWidth: 1.2)
            }

            // 底部不重叠模态编号刻度 M1..M8
            let xAxisLabel = Text(slice.shortAxisLabel)
                .font(PolyLayoutTokens.telemetryReadoutFont(size: 10.0, weight: (isFocused || isLight) ? .bold : .medium))
                .foregroundColor(isFocused ? palette.accentTourbillonBrass.swiftUIColor : axisLabelColor)
            context.draw(xAxisLabel, at: CGPoint(x: centerX, y: frontBaseY + 11.5), anchor: .center)
        }
    }
}
