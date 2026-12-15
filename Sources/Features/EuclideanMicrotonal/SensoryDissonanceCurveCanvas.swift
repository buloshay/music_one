import SwiftUI

/// 【职责说明】：渲染 Plomp-Levelt / Sethares 连续感觉拍频粗糙度地形曲线、局部极小值协和凹槽标记、微音律音阶刻度针及“Snap Scale to Minima Valleys”零拍频凹槽寻优台（`SensoryDissonanceCurveCanvas`）。
/// 【设计模式】：预计算声学粗糙度图谱视图（Precomputed Sensory Roughness & Valley Snap Plotter）。
/// 【设计原则】：遵循单一职责原则（SRP）与 `Canvas` 零对数运算铁律，直接读取 `facade.dissonancePlotGeometry` 并采用双层交错标签彻底消除刻度碰撞。
public struct SensoryDissonanceCurveCanvas: View {
    @Environment(\.polyThemeFactory) private var themeFactory
    private let facade: MicrotonalForgeFacade
    private let isCompactViewport: Bool

    /// 【业务意图】：绑定微音律门面构造拍频粗糙度与音阶凹槽对齐画布。
    /// 【边界条件】：自动适配 `2.25:1` 常规八度视窗与 `3.12:1` Bohlen-Pierce 奇异倍频视窗。
    /// 【副作用说明】：纯视图构造。
    public init(facade: MicrotonalForgeFacade, isCompactViewport: Bool) {
        self.facade = facade
        self.isCompactViewport = isCompactViewport
    }

    /// 渲染三档泛音谱源切换器、预计算粗糙度曲线画布与“Snap Scale to Minima Valleys”动作栏
    public var body: some View {
        let palette = themeFactory.palette
        let geom = facade.dissonancePlotGeometry
        let opt = facade.scaleOptimizationReport

        VStack(spacing: 8) {
            HStack(spacing: 5) {
                ForEach(DissonanceSpectrumSource.allCases) { src in
                    let isSelected = (facade.spectrumSource == src)
                    Button {
                        facade.setSpectrumSource(src)
                    } label: {
                        Text(src.rawValue)
                            .font(PolyLayoutTokens.telemetryReadoutFont(size: 10.0, weight: .bold))
                            .foregroundStyle(
                                isSelected ? palette.onBrassInk.swiftUIColor : palette.inkPrimary.swiftUIColor
                            )
                            .lineLimit(1)
                            .minimumScaleFactor(0.82)
                            .padding(.horizontal, 8)
                            .frame(
                                maxWidth: .infinity,
                                minHeight: PolyLayoutTokens.minimumHitTargetDimension
                            )
                            .horologicalChipSurface(isSelected: isSelected, cornerRadius: 9)
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("microtonal.spectrum.\(src.rawValue.lowercased().replacingOccurrences(of: " ", with: "_"))")
                }
            }

            Canvas { context, size in
                drawRoughnessTerrainAndValleys(
                    context: &context,
                    size: size,
                    geometry: geom,
                    isSnapped: facade.isScaleSnappedToValleys,
                    palette: palette
                )
            }
            .frame(minHeight: isCompactViewport ? 176 : 204)
            .horologicalChipSurface(
                isSelected: true,
                activeFill: palette.chassisVoid,
                activeStroke: palette.bezelHairline,
                cornerRadius: 12
            )
            .accessibilityIdentifier("microtonal.dissonanceCurveCanvas")

            VStack(alignment: .leading, spacing: 6) {
                Text(
                    facade.isScaleSnappedToValleys
                        ? String(format: "SNAPPED · -%.0f%% BEAT ROUGHNESS", opt.overallRoughnessDropPercent)
                        : String(format: "POTENTIAL -%.0f%% BEAT ROUGHNESS", opt.overallRoughnessDropPercent)
                )
                .font(PolyLayoutTokens.telemetryReadoutFont(size: 10.5, weight: .bold))
                .foregroundStyle(
                    facade.isScaleSnappedToValleys
                        ? palette.accentCeladonPhosphor.swiftUIColor
                        : palette.inkPrimary.swiftUIColor.opacity(0.84)
                )
                .lineLimit(1)
                .minimumScaleFactor(0.80)
                .accessibilityIdentifier("microtonal.roughnessReductionBadge")

                HStack(spacing: 6) {
                    Button {
                        do {
                            try facade.snapScaleToMinimaValleys()
                        } catch {
                            // 满环瞬态忽略
                        }
                    } label: {
                        HStack(spacing: 4) {
                            Image(systemName: facade.isScaleSnappedToValleys ? "checkmark.seal.fill" : "arrow.down.to.line.compact")
                                .font(.system(size: 12.0, weight: .semibold))
                            Text("Snap Scale to Minima Valleys")
                                .font(PolyLayoutTokens.controlLabelFont(size: 11.5, weight: .semibold))
                                .lineLimit(1)
                                .minimumScaleFactor(0.82)
                        }
                        .foregroundStyle(
                            facade.isScaleSnappedToValleys
                                ? palette.onBrassInk.swiftUIColor
                                : palette.accentCeladonPhosphor.swiftUIColor
                        )
                        .padding(.horizontal, 10)
                        .frame(maxWidth: .infinity, minHeight: PolyLayoutTokens.minimumHitTargetDimension)
                        .horologicalChipSurface(isSelected: facade.isScaleSnappedToValleys, cornerRadius: 10)
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("microtonal.snapValleysButton")

                    Button {
                        facade.auditionActiveScaleChord()
                    } label: {
                        Image(systemName: "speaker.wave.2.fill")
                            .font(.system(size: 12.5, weight: .semibold))
                            .foregroundStyle(palette.accentTourbillonBrass.swiftUIColor)
                            .frame(
                                width: PolyLayoutTokens.minimumHitTargetDimension,
                                height: PolyLayoutTokens.minimumHitTargetDimension
                            )
                            .horologicalChipSurface(isSelected: false, cornerRadius: 10)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Audition Active Microtonal Scale")
                    .accessibilityIdentifier("microtonal.auditionScaleButton")
                }
            }
        }
        .horologicalBezel(
            isElevatedCard: false,
            cornerRadius: PolyLayoutTokens.instrumentBezelCornerRadius,
            innerPadding: 10
        )
    }

    private func drawRoughnessTerrainAndValleys(
        context: inout GraphicsContext,
        size: CGSize,
        geometry: PrecomputedDissonancePlotGeometry,
        isSnapped: Bool,
        palette: PolyThemePalette
    ) {
        let padL: CGFloat = 14.0
        let padR: CGFloat = 14.0
        let padTop: CGFloat = 26.0
        let padBottom: CGFloat = 20.0
        let plotW = max(32.0, size.width - padL - padR)
        let plotH = max(32.0, size.height - padTop - padBottom)

        func screenPt(_ norm: CGPoint) -> CGPoint {
            CGPoint(x: padL + norm.x * plotW, y: padTop + norm.y * plotH)
        }

        let isLight = (palette.mode == .ceramicDaylight)
        let gridStrokeColor = isLight
            ? palette.inkSecondary.swiftUIColor.opacity(0.32)
            : palette.subtleGridLine.swiftUIColor
        let axisLabelColor = isLight
            ? palette.inkPrimary.swiftUIColor.opacity(0.86)
            : palette.inkSecondary.swiftUIColor

        // 1. 绘制水平粗糙度基准线与起止倍频轴标
        var grid = Path()
        for row in 0...2 {
            let gy = padTop + CGFloat(row) * 0.5 * plotH
            grid.move(to: CGPoint(x: padL, y: gy))
            grid.addLine(to: CGPoint(x: padL + plotW, y: gy))
        }
        context.stroke(grid, with: .color(gridStrokeColor), lineWidth: isLight ? 1.0 : 0.8)

        let leftAxis = Text("1.00x (Unison)")
            .font(PolyLayoutTokens.telemetryReadoutFont(size: 9.0, weight: isLight ? .semibold : .medium))
            .foregroundColor(axisLabelColor)
        let rightAxis = Text(String(format: "%.2fx", geometry.maxDisplayedRatio))
            .font(PolyLayoutTokens.telemetryReadoutFont(size: 9.0, weight: isLight ? .semibold : .medium))
            .foregroundColor(axisLabelColor)
        context.draw(leftAxis, at: CGPoint(x: padL, y: size.height - 9.0), anchor: .leading)
        context.draw(rightAxis, at: CGPoint(x: padL + plotW, y: size.height - 9.0), anchor: .trailing)

        // 2. 绘制局部极小值协和凹槽青瓷虚线垂线与交错防碰撞比例短标
        var lastLabelXByRow: [CGFloat] = [-100.0, -100.0]
        for marker in geometry.valleyMarkers {
            let vx = padL + marker.normalizedX * plotW
            let vy = padTop + marker.normalizedY * plotH

            var drop = Path()
            drop.move(to: CGPoint(x: vx, y: padTop))
            drop.addLine(to: CGPoint(x: vx, y: padTop + plotH))
            context.stroke(
                drop,
                with: .color(palette.accentCeladonPhosphor.swiftUIColor.opacity(isLight ? 0.56 : 0.32)),
                style: StrokeStyle(lineWidth: isLight ? 1.25 : 1.0, dash: [3, 3])
            )

            let dotRect = CGRect(x: vx - 3.2, y: vy - 3.2, width: 6.4, height: 6.4)
            context.fill(Path(ellipseIn: dotRect), with: .color(palette.accentCeladonPhosphor.swiftUIColor))

            let row = marker.staggerRow % 2
            if vx - lastLabelXByRow[row] >= 32.0 && vx >= (padL + 12.0) && vx <= (padL + plotW - 12.0) {
                lastLabelXByRow[row] = vx
                let labelY: CGFloat = row == 0 ? 8.5 : 18.5
                let txt = Text(marker.shortTag)
                    .font(PolyLayoutTokens.telemetryReadoutFont(size: 8.8, weight: .bold))
                    .foregroundColor(palette.accentCeladonPhosphor.swiftUIColor)
                context.draw(txt, at: CGPoint(x: vx, y: labelY), anchor: .center)
            }
        }

        // 3. 绘制预计算粗糙度地形填充与描边折线
        guard geometry.terrainPolyline.count >= 2 else { return }
        var linePath = Path()
        var fillPath = Path()

        let firstPt = screenPt(geometry.terrainPolyline[0])
        linePath.move(to: firstPt)
        fillPath.move(to: CGPoint(x: firstPt.x, y: padTop + plotH))
        fillPath.addLine(to: firstPt)

        for pt in geometry.terrainPolyline.dropFirst() {
            let sp = screenPt(pt)
            linePath.addLine(to: sp)
            fillPath.addLine(to: sp)
        }
        if let lastNorm = geometry.terrainPolyline.last {
            let lastSp = screenPt(lastNorm)
            fillPath.addLine(to: CGPoint(x: lastSp.x, y: padTop + plotH))
            fillPath.closeSubpath()
        }

        context.fill(fillPath, with: .color(palette.accentTourbillonBrass.swiftUIColor.opacity(isLight ? 0.24 : 0.15)))
        context.stroke(linePath, with: .color(palette.accentTourbillonBrass.swiftUIColor), lineWidth: isLight ? 2.5 : 2.0)

        // 4. 绘制当前音阶刻度针（吸附激活时显示从原音级滑向极小值凹槽的高亮青瓷锁定针）
        for pin in geometry.scalePins {
            let activeX = padL + (isSnapped ? pin.snappedX : pin.nominalX) * plotW
            let activeY = padTop + (isSnapped ? pin.snappedY : pin.nominalY) * plotH
            let pinColor = isSnapped ? palette.accentCeladonPhosphor.swiftUIColor : palette.accentCopperHarmonic.swiftUIColor

            var stem = Path()
            stem.move(to: CGPoint(x: activeX, y: padTop + plotH))
            stem.addLine(to: CGPoint(x: activeX, y: activeY))
            context.stroke(stem, with: .color(pinColor), lineWidth: isLight ? 2.0 : 1.6)

            let headRect = CGRect(x: activeX - 3.8, y: activeY - 3.8, width: 7.6, height: 7.6)
            context.fill(Path(ellipseIn: headRect), with: .color(pinColor))
        }
    }
}
