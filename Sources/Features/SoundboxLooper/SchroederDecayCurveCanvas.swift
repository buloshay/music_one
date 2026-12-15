import SwiftUI

/// 【职责说明】：渲染 8x8 正交 FDN 共鸣箱的 Schroeder 反向累积积分单调递减衰减曲线、`EDT / RT60 / C80` 遥测读数、与实测听感尾音时长误差校验（`< 8%`）及六倍频程 Eyring 吸声谱（`SchroederDecayCurveCanvas`）。
/// 【设计模式】：预计算室内与腔体声学计量图谱（Precomputed Schroeder & Eyring Acoustic Spectrum Canvas）。
/// 【设计原则】：遵循单一职责原则（SRP）与 `Canvas` 零对数回归铁律，直接消费 `facade.schroederPlotGeometry`，双主题坐标刻度清晰零碰撞。
public struct SchroederDecayCurveCanvas: View {
    @Environment(\.polyThemeFactory) private var themeFactory
    private let facade: SoundboxLooperFacade
    private let isCompactViewport: Bool

    /// 【业务意图】：绑定空间声学舱门面构造 Schroeder 衰减谱与倍频程混响仪。
    /// 【边界条件】：自动适配紧凑单栏与宽屏双栏高度。
    /// 【副作用说明】：纯视图构造。
    public init(facade: SoundboxLooperFacade, isCompactViewport: Bool) {
        self.facade = facade
        self.isCompactViewport = isCompactViewport
    }

    /// 渲染 RT60 / EDT / C80 / 听感尾音误差徽章条、Schroeder 衰减折线画布与六倍频程柱状图
    public var body: some View {
        let palette = themeFactory.palette
        let metrics = facade.schroederMetrics
        let plot = facade.schroederPlotGeometry

        VStack(spacing: 8) {
            HStack(spacing: 6) {
                Text(
                    String(
                        format: "RT60 %.2fs · EDT %.2fs · C80 %+.1fdB",
                        metrics.rt60Seconds,
                        metrics.earlyDecayTimeSeconds,
                        metrics.clarityC80Decibels
                    )
                )
                .font(PolyLayoutTokens.telemetryReadoutFont(size: 10.8, weight: .bold))
                .foregroundStyle(palette.inkPrimary.swiftUIColor)
                .lineLimit(1)
                .minimumScaleFactor(0.85)
                .accessibilityIdentifier("soundbox.schroederMetricsReadout")

                Spacer(minLength: 4)

                Text(String(format: "TAIL ERR %.1f%%", plot.relativeErrorAgainstAudiblePercent))
                    .font(PolyLayoutTokens.telemetryReadoutFont(size: 10.0, weight: .bold))
                    .foregroundStyle(
                        plot.relativeErrorAgainstAudiblePercent < 8.0
                            ? palette.accentCeladonPhosphor.swiftUIColor
                            : palette.accentCopperHarmonic.swiftUIColor
                    )
                    .horologicalTelemetryPill(horizontalPadding: 8, verticalPadding: 4)
                    .accessibilityIdentifier("soundbox.tailAccuracyBadge")
            }

            Canvas { context, size in
                drawSchroederDecayAndOctaveBands(
                    context: &context,
                    size: size,
                    geometry: plot,
                    palette: palette
                )
            }
            .frame(minHeight: isCompactViewport ? 168 : 196)
            .horologicalChipSurface(
                isSelected: true,
                activeFill: palette.chassisVoid,
                activeStroke: palette.bezelHairline,
                cornerRadius: 12
            )
            .accessibilityIdentifier("soundbox.schroederDecayCanvas")

            HStack(spacing: 6) {
                Text(metrics.chamberMaterialArchetype)
                    .font(PolyLayoutTokens.telemetryReadoutFont(size: 9.5, weight: .semibold))
                    .foregroundStyle(palette.accentTourbillonBrass.swiftUIColor)
                    .lineLimit(1)
                    .minimumScaleFactor(0.72)
                Spacer(minLength: 4)
                Text(String(format: "TS %.0f ms · 8x8 FDN", metrics.centerTimeMilliseconds))
                    .font(PolyLayoutTokens.telemetryReadoutFont(size: 9.5, weight: .medium))
                    .foregroundStyle(palette.inkSecondary.swiftUIColor)
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)
            }
        }
        .horologicalBezel(
            isElevatedCard: false,
            cornerRadius: PolyLayoutTokens.instrumentBezelCornerRadius,
            innerPadding: 10
        )
    }

    private func drawSchroederDecayAndOctaveBands(
        context: inout GraphicsContext,
        size: CGSize,
        geometry: PrecomputedSchroederPlotGeometry,
        palette: PolyThemePalette
    ) {
        let padL: CGFloat = 34.0
        let padR: CGFloat = 12.0
        let padTop: CGFloat = 12.0
        let padBot: CGFloat = 20.0

        // 左侧 64% 区域绘制 Schroeder 反向积分 0..-60 dB 单调衰减曲线，右侧 32% 绘制 125Hz..4kHz 六倍频程柱
        let totalAvailW = max(80.0, size.width - padL - padR)
        let curveW = totalAvailW * 0.63
        let bandsX0 = padL + curveW + totalAvailW * 0.06
        let bandsW = totalAvailW * 0.31
        let plotH = max(40.0, size.height - padTop - padBot)

        // 1. 绘制高对比坐标轴边框、0/-20/-40/-60 dB 水平参考网格与纵轴刻度（浅色日光主题下清晰可读）
        let dbLabels = [("0dB", 0.06), ("-20", 0.353), ("-40", 0.647), ("-60", 0.94)]
        let bottomAxisY = padTop + CGFloat(0.94) * plotH
        let topAxisY = padTop + CGFloat(0.06) * plotH

        var dashedGrid = Path()
        var solidAxes = Path()
        solidAxes.move(to: CGPoint(x: padL, y: topAxisY))
        solidAxes.addLine(to: CGPoint(x: padL, y: bottomAxisY))
        solidAxes.addLine(to: CGPoint(x: padL + curveW, y: bottomAxisY))
        // 右侧六倍频程柱状图基线坐标轴
        solidAxes.move(to: CGPoint(x: bandsX0, y: bottomAxisY))
        solidAxes.addLine(to: CGPoint(x: bandsX0 + bandsW, y: bottomAxisY))

        for (idx, item) in dbLabels.enumerated() {
            let (txt, ny) = item
            let gy = padTop + CGFloat(ny) * plotH
            if idx == 0 || idx == dbLabels.count - 1 {
                solidAxes.move(to: CGPoint(x: padL, y: gy))
                solidAxes.addLine(to: CGPoint(x: padL + curveW, y: gy))
            } else {
                dashedGrid.move(to: CGPoint(x: padL, y: gy))
                dashedGrid.addLine(to: CGPoint(x: padL + curveW, y: gy))
            }

            let lbl = Text(txt)
                .font(PolyLayoutTokens.telemetryReadoutFont(size: 9.0, weight: .semibold))
                .foregroundColor(palette.inkPrimary.swiftUIColor.opacity(0.84))
            context.draw(lbl, at: CGPoint(x: padL - 4.0, y: gy), anchor: .trailing)
        }
        context.stroke(
            dashedGrid,
            with: .color(palette.inkSecondary.swiftUIColor.opacity(0.38)),
            style: StrokeStyle(lineWidth: 0.9, dash: [3, 3])
        )
        context.stroke(
            solidAxes,
            with: .color(palette.inkPrimary.swiftUIColor.opacity(0.46)),
            lineWidth: 1.05
        )

        let tEndLabel = Text(String(format: "%.1fs", geometry.maxTimeAxisSeconds))
            .font(PolyLayoutTokens.telemetryReadoutFont(size: 9.0, weight: .bold))
            .foregroundColor(palette.inkPrimary.swiftUIColor.opacity(0.86))
        context.draw(tEndLabel, at: CGPoint(x: padL + curveW, y: size.height - 8.0), anchor: .trailing)

        // 2. 绘制高对比 RT60 线性回归斜率虚线与 Schroeder 反向积分主曲线（含柔和浅色底填充）
        let s0 = CGPoint(
            x: padL + geometry.rt60SlopeSegment.start.x * curveW,
            y: padTop + geometry.rt60SlopeSegment.start.y * plotH
        )
        let s1 = CGPoint(
            x: padL + geometry.rt60SlopeSegment.end.x * curveW,
            y: padTop + geometry.rt60SlopeSegment.end.y * plotH
        )
        var slopePath = Path()
        slopePath.move(to: s0)
        slopePath.addLine(to: s1)
        context.stroke(
            slopePath,
            with: .color(palette.accentTourbillonBrass.swiftUIColor.opacity(0.90)),
            style: StrokeStyle(lineWidth: 1.65, dash: [5, 3])
        )

        if geometry.schroederPolyline.count >= 2 {
            var decayPath = Path()
            var fillPath = Path()
            for (idx, normPt) in geometry.schroederPolyline.enumerated() {
                let pt = CGPoint(
                    x: padL + normPt.x * curveW,
                    y: padTop + normPt.y * plotH
                )
                if idx == 0 {
                    decayPath.move(to: pt)
                    fillPath.move(to: CGPoint(x: pt.x, y: bottomAxisY))
                    fillPath.addLine(to: pt)
                } else {
                    decayPath.addLine(to: pt)
                    fillPath.addLine(to: pt)
                }
            }
            if let lastPt = geometry.schroederPolyline.last {
                fillPath.addLine(to: CGPoint(x: padL + lastPt.x * curveW, y: bottomAxisY))
                fillPath.closeSubpath()
                context.fill(fillPath, with: .color(palette.accentCeladonPhosphor.swiftUIColor.opacity(0.14)))
            }
            context.stroke(
                decayPath,
                with: .color(palette.accentCeladonPhosphor.swiftUIColor),
                lineWidth: 2.3
            )
        }

        // 3. 在右侧子窗绘制 6 倍频程 (125Hz..4kHz) Eyring 壁面混响频率倾斜柱与高对比刻度标签
        let bars = geometry.octaveBandBars
        guard !bars.isEmpty else { return }
        let slotW = bandsW / CGFloat(bars.count)
        let barW = max(5.0, slotW * 0.62)

        for (idx, bar) in bars.enumerated() {
            let bx = bandsX0 + CGFloat(idx) * slotW + (slotW - barW) * 0.5
            let bh = bar.normalizedHeight * (plotH * 0.84)
            let by = bottomAxisY - bh
            let rect = CGRect(x: bx, y: by, width: barW, height: bh)
            let barPath = Path(roundedRect: rect, cornerRadius: 2.5)
            context.fill(
                barPath,
                with: .color(palette.accentTourbillonBrass.swiftUIColor.opacity(0.88))
            )
            context.stroke(
                barPath,
                with: .color(palette.accentTourbillonBrass.swiftUIColor),
                lineWidth: 0.9
            )

            if slotW >= 20.0 || (idx % 2 == 0) || (idx == bars.count - 1) {
                let fLbl = Text(bar.id)
                    .font(PolyLayoutTokens.telemetryReadoutFont(size: 8.8, weight: .bold))
                    .foregroundColor(palette.inkPrimary.swiftUIColor.opacity(0.86))
                context.draw(fLbl, at: CGPoint(x: bx + barW * 0.5, y: size.height - 8.0), anchor: .center)
            }
        }
    }
}
