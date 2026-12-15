import SwiftUI

/// 【职责说明】：渲染 **Murphy-Brier 元认知把握度可靠性对角线图（`BrierReliabilityCurveCanvas`）**，绘制 $y = x$ 完美校准对角线、四档投注分箱（`25% / 50% / 75% / 95%`）经验命中率连线、**Wilson 95% 二项置信误差棒**以及 $\text{BS} = \text{REL} - \text{RES} + \text{UNC}$ 精确分解读数。
/// 【设计模式】：预计算统计可靠性曲线画布（Precomputed Murphy-Brier Reliability Diagonal Canvas）。
/// 【设计原则】：遵循单一职责原则（SRP）与 `Canvas` 零数学计算铁律，直观暴露练习者“盲目自信（对角线下方）”或“低估实力（对角线上方）”的元认知盲区。
public struct BrierReliabilityCurveCanvas: View {
    @Environment(\.polyThemeFactory) private var themeFactory
    private let report: MurphyBrierDecompositionReport
    private let plotGeometry: PrecomputedBrierPlotGeometry
    private let isCompact: Bool

    /// 【业务意图】：使用预计算好的 Murphy-Brier 分解报告与绘图坐标包构造可靠性对角线仪表。
    /// 【边界条件】：`totalTrials == 0` 时展示清晰的对角线基准网与四档待采集空心靶标。
    /// 【副作用说明】：纯视图构造。
    public init(
        report: MurphyBrierDecompositionReport,
        plotGeometry: PrecomputedBrierPlotGeometry,
        isCompact: Bool
    ) {
        self.report = report
        self.plotGeometry = plotGeometry
        self.isCompact = isCompact
    }

    /// 渲染 Murphy 三项分解徽章栏、45° 可靠性校准画布及元认知定性诊断脚标
    public var body: some View {
        let palette = themeFactory.palette

        VStack(alignment: .leading, spacing: 6) {
            Text("MURPHY-BRIER CALIBRATION")
                .font(PolyLayoutTokens.telemetryReadoutFont(size: 10.5, weight: .bold))
                .foregroundStyle(palette.inkSecondary.swiftUIColor)

            Text(
                String(
                    format: "BS %.3f = REL %.3f - RES %.3f + UNC %.3f",
                    report.brierScoreBS,
                    report.reliabilityREL,
                    report.resolutionRES,
                    report.uncertaintyUNC
                )
            )
            .font(PolyLayoutTokens.telemetryReadoutFont(size: 10.0, weight: .bold))
            .foregroundStyle(palette.accentCeladonPhosphor.swiftUIColor)
            .lineLimit(1)
            .minimumScaleFactor(0.75)
            .accessibilityIdentifier("dojo.brierDecompositionReadout")

            Canvas { context, size in
                drawReliabilityDiagonalAndWilsonBars(
                    context: &context,
                    size: size,
                    palette: palette
                )
            }
            .frame(height: isCompact ? 138 : 168)
            .horologicalChipSurface(
                isSelected: true,
                activeFill: palette.chassisVoid,
                activeStroke: palette.bezelHairline,
                cornerRadius: 11
            )
            .accessibilityIdentifier("dojo.brierReliabilityCanvas")

            HStack {
                Text(report.calibrationVerdictBadge)
                    .font(PolyLayoutTokens.telemetryReadoutFont(size: 10.0, weight: .bold))
                    .foregroundStyle(palette.accentTourbillonBrass.swiftUIColor)
                Spacer()
                Text("TRIALS \(report.totalTrials) · WILSON 95% CI")
                    .font(PolyLayoutTokens.telemetryReadoutFont(size: 9.8, weight: .medium))
                    .foregroundStyle(palette.inkSecondary.swiftUIColor)
            }
        }
        .horologicalBezel(
            isElevatedCard: false,
            cornerRadius: PolyLayoutTokens.instrumentBezelCornerRadius,
            innerPadding: 10
        )
    }

    private func drawReliabilityDiagonalAndWilsonBars(
        context: inout GraphicsContext,
        size: CGSize,
        palette: PolyThemePalette
    ) {
        let w = size.width
        let h = size.height

        // 1. 绘制四档投注水平与垂直网格线
        for node in plotGeometry.nodes {
            let px = node.xNormalized * w
            let idealY = node.idealDiagonalYNormalized * h

            var vGrid = Path()
            vGrid.move(to: CGPoint(x: px, y: h * 0.08))
            vGrid.addLine(to: CGPoint(x: px, y: h * 0.90))
            context.stroke(vGrid, with: .color(palette.inkSecondary.swiftUIColor.opacity(0.28)), lineWidth: 0.85)

            var hGrid = Path()
            hGrid.move(to: CGPoint(x: w * 0.10, y: idealY))
            hGrid.addLine(to: CGPoint(x: w * 0.94, y: idealY))
            context.stroke(hGrid, with: .color(palette.inkSecondary.swiftUIColor.opacity(0.24)), lineWidth: 0.85)
        }

        // 2. 绘制 y = x 完美元认知校准 45 度对角虚线
        let startPt = CGPoint(x: plotGeometry.diagonalStart.x * w, y: plotGeometry.diagonalStart.y * h)
        let endPt = CGPoint(x: plotGeometry.diagonalEnd.x * w, y: plotGeometry.diagonalEnd.y * h)
        var diagPath = Path()
        diagPath.move(to: startPt)
        diagPath.addLine(to: endPt)
        context.stroke(
            diagPath,
            with: .color(palette.accentTourbillonBrass.swiftUIColor.opacity(0.75)),
            style: StrokeStyle(lineWidth: 1.4, dash: [5, 4])
        )

        // 3. 绘制已有样本分箱的经验命中率折线与 Wilson 95% 置信区间误差棒
        let populatedNodes = plotGeometry.nodes.filter { $0.sampleCount > 0 }
        if populatedNodes.count >= 2 {
            var empiricalCurve = Path()
            for (idx, node) in populatedNodes.enumerated() {
                let pt = CGPoint(x: node.xNormalized * w, y: node.observedYNormalized * h)
                if idx == 0 {
                    empiricalCurve.move(to: pt)
                } else {
                    empiricalCurve.addLine(to: pt)
                }
            }
            context.stroke(
                empiricalCurve,
                with: .color(palette.accentCeladonPhosphor.swiftUIColor),
                lineWidth: 2.0
            )
        }

        for node in plotGeometry.nodes {
            let px = node.xNormalized * w
            let py = node.observedYNormalized * h

            if node.sampleCount > 0 {
                let topY = node.wilsonUpperYNormalized * h
                let botY = node.wilsonLowerYNormalized * h
                var errBar = Path()
                errBar.move(to: CGPoint(x: px, y: topY))
                errBar.addLine(to: CGPoint(x: px, y: botY))
                errBar.move(to: CGPoint(x: px - 4.0, y: topY))
                errBar.addLine(to: CGPoint(x: px + 4.0, y: topY))
                errBar.move(to: CGPoint(x: px - 4.0, y: botY))
                errBar.addLine(to: CGPoint(x: px + 4.0, y: botY))
                context.stroke(
                    errBar,
                    with: .color(palette.accentCobaltGear.swiftUIColor.opacity(0.85)),
                    lineWidth: 1.4
                )

                let dotRect = CGRect(x: px - 4.5, y: py - 4.5, width: 9.0, height: 9.0)
                context.fill(Path(ellipseIn: dotRect), with: .color(palette.accentCeladonPhosphor.swiftUIColor))
            } else {
                let idealY = node.idealDiagonalYNormalized * h
                let hollowRect = CGRect(x: px - 3.5, y: idealY - 3.5, width: 7.0, height: 7.0)
                context.stroke(
                    Path(ellipseIn: hollowRect),
                    with: .color(palette.inkSecondary.swiftUIColor.opacity(0.65)),
                    lineWidth: 1.2
                )
            }
        }
    }
}
