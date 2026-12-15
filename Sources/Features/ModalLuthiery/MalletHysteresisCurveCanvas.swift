import SwiftUI

/// 【职责说明】：渲染赫兹非线性粘弹性琴槌接触滞回环画布（`MalletHysteresisCurveCanvas`），定量绘制 $F(\delta) = k_H \delta^{3/2}(1 + \alpha \dot{\delta})$ 加载-卸载能量损耗环、接触微秒时长与频谱质心。
/// 【设计模式】：预计算力学曲线仪（Precomputed Contact Hysteresis Plotter）。
/// 【设计原则】：遵循单一职责原则（SRP），`Canvas` 仅消费 `facade.hysteresisPlot` 归一化几何点集，搭配无重叠四格遥测徽章与双游标滑杆。
public struct MalletHysteresisCurveCanvas: View {
    @Environment(\.polyThemeFactory) private var themeFactory
    @Bindable private var coordinator: PolyBoxSessionCoordinator
    private let facade: ModalLuthieryFacade

    /// 【业务意图】：绑定会话协调器与制琴门面构造赫兹接触滞回曲线仪视图。
    /// 【边界条件】：自动在刚度或试听力度变化时刷新预计算滞回轨迹。
    /// 【副作用说明】：纯视图声明。
    public init(coordinator: PolyBoxSessionCoordinator, facade: ModalLuthieryFacade) {
        self.coordinator = coordinator
        self.facade = facade
    }

    /// 渲染赫兹接触四项定量指标、加载-卸载滞回环画布与琴槌刚度/撞击力度双游标控制栏
    public var body: some View {
        let palette = themeFactory.palette
        let report = facade.hertzianReport
        let plot = facade.hysteresisPlot

        VStack(spacing: 8) {
            HStack(spacing: 6) {
                telemetryMiniTile(
                    label: "CONTACT",
                    value: String(format: "%.0f us", report.contactDurationMicroseconds),
                    accent: palette.accentTourbillonBrass.swiftUIColor,
                    palette: palette
                )
                telemetryMiniTile(
                    label: "PEAK FORCE",
                    value: String(format: "%.1f N", report.peakForceNewtons),
                    accent: palette.accentCopperHarmonic.swiftUIColor,
                    palette: palette
                )
                telemetryMiniTile(
                    label: "CENTROID",
                    value: String(format: "%.1f kHz", report.spectralCentroidHz * 0.001),
                    accent: palette.accentCeladonPhosphor.swiftUIColor,
                    palette: palette
                )
                telemetryMiniTile(
                    label: "HYSTERESIS",
                    value: String(format: "%.1f%%", report.hysteresisEnergyLossPercent),
                    accent: palette.accentCobaltGear.swiftUIColor,
                    palette: palette
                )
            }
            .accessibilityIdentifier("luthiery.hertzianTelemetryRow")

            Canvas { context, size in
                drawHysteresisLoop(context: &context, size: size, plot: plot, palette: palette)
            }
            .frame(minHeight: 138)
            .background(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(palette.chassisVoid.swiftUIColor)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .strokeBorder(palette.bezelHairline.swiftUIColor, lineWidth: 1.0)
            )
            .accessibilityIdentifier("luthiery.hysteresisCanvas")

            VernierStepSlider(
                title: "Mallet Felt Hardness",
                value: Binding(
                    get: { coordinator.value(for: .malletHardness) },
                    set: { nextVal in
                        coordinator.setParameterLive(.malletHardness, rawValue: nextVal)
                        facade.recomputeAllPrecomputedSnapshots()
                    }
                ),
                in: PolyParameterAddress.malletHardness.validRange,
                step: 0.01,
                defaultValue: PolyParameterAddress.malletHardness.defaultValue,
                valueFormatter: { PolyParameterAddress.malletHardness.formattedReadout(for: $0) },
                onCommit: { prev, next in
                    coordinator.commitParameterMutation(.malletHardness, from: prev, to: next)
                    facade.recomputeAllPrecomputedSnapshots()
                }
            )

            VernierStepSlider(
                title: "Strike Velocity Probe",
                value: Binding(
                    get: { facade.auditionImpactVelocity },
                    set: { facade.setAuditionImpactVelocity($0) }
                ),
                in: 0.10...1.00,
                step: 0.01,
                defaultValue: 0.85,
                valueFormatter: { String(format: "%.0f%%", $0 * 100.0) },
                onCommit: { _, _ in
                    facade.triggerAuditionStrike()
                }
            )
        }
        .horologicalBezel(
            isElevatedCard: false,
            cornerRadius: PolyLayoutTokens.instrumentBezelCornerRadius,
            innerPadding: 10
        )
    }

    private func telemetryMiniTile(
        label: String,
        value: String,
        accent: Color,
        palette: PolyThemePalette
    ) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(label)
                .font(PolyLayoutTokens.telemetryReadoutFont(size: 9.0, weight: .semibold))
                .foregroundStyle(palette.inkSecondary.swiftUIColor)
                .lineLimit(1)
            Text(value)
                .font(PolyLayoutTokens.telemetryReadoutFont(size: 11.0, weight: .bold))
                .foregroundStyle(accent)
                .lineLimit(1)
                .minimumScaleFactor(0.85)
        }
        .padding(.horizontal, 7)
        .padding(.vertical, 5)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .fill(palette.cardElevated.swiftUIColor)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .strokeBorder(palette.bezelHairline.swiftUIColor, lineWidth: 1.0)
        )
    }

    private func drawHysteresisLoop(
        context: inout GraphicsContext,
        size: CGSize,
        plot: HysteresisPlotGeometry,
        palette: PolyThemePalette
    ) {
        let leftPad: CGFloat = 42.0
        let rightPad: CGFloat = 14.0
        let topPad: CGFloat = 14.0
        let bottomPad: CGFloat = 22.0

        let plotW = max(30.0, size.width - leftPad - rightPad)
        let plotH = max(30.0, size.height - topPad - bottomPad)
        let baseY = size.height - bottomPad

        func mapPoint(_ normPt: CGPoint) -> CGPoint {
            CGPoint(
                x: leftPad + normPt.x * plotW,
                y: baseY - normPt.y * plotH
            )
        }

        let isLight = (palette.mode == .ceramicDaylight)
        let gridStrokeColor = isLight
            ? palette.inkSecondary.swiftUIColor.opacity(0.28)
            : palette.subtleGridLine.swiftUIColor
        let axisStrokeColor = isLight
            ? palette.inkSecondary.swiftUIColor.opacity(0.75)
            : palette.bezelHairline.swiftUIColor
        let axisLabelColor = isLight
            ? palette.inkPrimary.swiftUIColor.opacity(0.86)
            : palette.inkSecondary.swiftUIColor

        // 内部参考网格线（50% 十字刻度线）
        var refGrid = Path()
        let midY = baseY - plotH * 0.5
        let midX = leftPad + plotW * 0.5
        refGrid.move(to: CGPoint(x: leftPad, y: midY))
        refGrid.addLine(to: CGPoint(x: leftPad + plotW, y: midY))
        refGrid.move(to: CGPoint(x: midX, y: topPad))
        refGrid.addLine(to: CGPoint(x: midX, y: baseY))
        context.stroke(
            refGrid,
            with: .color(gridStrokeColor),
            style: StrokeStyle(lineWidth: isLight ? 1.0 : 0.8, dash: [3, 3])
        )

        // 坐标轴框线与两端零碰撞满量程标注
        var axes = Path()
        axes.move(to: CGPoint(x: leftPad, y: topPad))
        axes.addLine(to: CGPoint(x: leftPad, y: baseY))
        axes.addLine(to: CGPoint(x: leftPad + plotW, y: baseY))
        context.stroke(axes, with: .color(axisStrokeColor), lineWidth: isLight ? 1.4 : 1.1)

        let yMaxText = Text(String(format: "%.0fN", plot.yAxisFullScaleNewtons))
            .font(PolyLayoutTokens.telemetryReadoutFont(size: 9.5, weight: isLight ? .semibold : .medium))
            .foregroundColor(axisLabelColor)
        context.draw(yMaxText, at: CGPoint(x: leftPad - 5, y: topPad + 4), anchor: .trailing)

        let xZeroText = Text("0 um")
            .font(PolyLayoutTokens.telemetryReadoutFont(size: 9.5, weight: isLight ? .semibold : .medium))
            .foregroundColor(axisLabelColor)
        context.draw(xZeroText, at: CGPoint(x: leftPad, y: baseY + 11), anchor: .leading)

        let xMaxText = Text(String(format: "%.0f um", plot.xAxisFullScaleMicrometers))
            .font(PolyLayoutTokens.telemetryReadoutFont(size: 9.5, weight: isLight ? .semibold : .medium))
            .foregroundColor(axisLabelColor)
        context.draw(xMaxText, at: CGPoint(x: leftPad + plotW, y: baseY + 11), anchor: .trailing)

        // 1. 填充粘弹性滞回能量损耗闭合环阴影面积
        if plot.enclosedLoopPolygon.count >= 3 {
            var loopArea = Path()
            for (idx, pt) in plot.enclosedLoopPolygon.enumerated() {
                let mapped = mapPoint(pt)
                if idx == 0 {
                    loopArea.move(to: mapped)
                } else {
                    loopArea.addLine(to: mapped)
                }
            }
            loopArea.closeSubpath()
            context.fill(loopArea, with: .color(palette.accentTourbillonBrass.swiftUIColor.opacity(isLight ? 0.28 : 0.20)))
        }

        // 2. 压缩加载上升分支（黄铜实线）
        if plot.loadingCurveNormalized.count >= 2 {
            var loadPath = Path()
            for (idx, pt) in plot.loadingCurveNormalized.enumerated() {
                let mapped = mapPoint(pt)
                if idx == 0 {
                    loadPath.move(to: mapped)
                } else {
                    loadPath.addLine(to: mapped)
                }
            }
            context.stroke(
                loadPath,
                with: .color(palette.accentTourbillonBrass.swiftUIColor),
                style: StrokeStyle(lineWidth: isLight ? 2.6 : 2.2, lineCap: .round)
            )
        }

        // 3. 弹性恢复卸载下降分支（青瓷虚线，清晰区分滞回环上下支）
        if plot.unloadingCurveNormalized.count >= 2 {
            var unloadPath = Path()
            for (idx, pt) in plot.unloadingCurveNormalized.enumerated() {
                let mapped = mapPoint(pt)
                if idx == 0 {
                    unloadPath.move(to: mapped)
                } else {
                    unloadPath.addLine(to: mapped)
                }
            }
            context.stroke(
                unloadPath,
                with: .color(palette.accentCeladonPhosphor.swiftUIColor),
                style: StrokeStyle(lineWidth: isLight ? 2.3 : 1.9, lineCap: .round, dash: [5, 3])
            )
        }
    }
}
