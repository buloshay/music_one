import SwiftUI

/// 【职责说明】：渲染二维克拉尼驻波零振幅沙纹节线图（`ChladniNodalPlateCanvas`），支持直接在板面拖拽琴槌敲击准星（`S`）与压电拾音准星（`P`）、切换 8 阶聚焦模态及一键吸附节线。
/// 【设计模式】：预计算只读画布与直接操纵覆盖层（Precomputed Iso-Contour Canvas & Dual-Node Manipulator）。
/// 【设计原则】：遵循单一职责原则（SRP）与 `Canvas` 零特征求根铁律，绘制闭包仅读取 `facade.chladniSnapshot` 的预提取矢量线段，所有按钮热区 `>= 44×44pt`。
public struct ChladniNodalPlateCanvas: View {
    @Environment(\.polyThemeFactory) private var themeFactory
    private let facade: ModalLuthieryFacade
    private let isCompactViewport: Bool

    @State private var draggingTarget: DragTargetNode?
    @State private var gestureInitialStrike: CGPoint = CGPoint(x: 0.31, y: 0.43)
    @State private var gestureInitialPickup: CGPoint = CGPoint(x: 0.27, y: 0.69)

    /// 【职责说明】：标识当前在克拉尼谐振板画布上被手势捕获并实时拖拽的准星节点类型。
    /// 【设计模式】：局部值枚举状态标记（Scoped Gesture Target Discriminator）。
    /// 【设计原则】：遵循单一职责原则（SRP），将敲击点与拾音点手势路由显式类型化，杜绝布尔标志位歧义。
    private enum DragTargetNode {
        case strikeCrosshair
        case pickupCrosshair
    }

    /// 【业务意图】：绑定物理模态制琴门面构造二维克拉尼节线交互画布。
    /// 【边界条件】：自动适配自由梁、正交矩形薄板与贝塞尔圆膜三种物理边值轮廓。
    /// 【副作用说明】：纯视图构造。
    public init(facade: ModalLuthieryFacade, isCompactViewport: Bool) {
        self.facade = facade
        self.isCompactViewport = isCompactViewport
    }

    /// 渲染顶部模态公式/抑制分贝遥测条、二维克拉尼沙纹画布与 8 阶模态选择拨片
    public var body: some View {
        let palette = themeFactory.palette
        let snap = facade.chladniSnapshot
        let suppressionDb = facade.focusedPartialSuppressionDecibels
        let isOnNode = suppressionDb >= 35.0
        let clampedSuppression = min(99.9, max(0.0, suppressionDb))
        let displaySuppression = abs(clampedSuppression) < 0.05 ? 0.0 : clampedSuppression
        let suppressionBadgeText: String = {
            if isOnNode {
                return String(format: "NODE -%.1f dB", displaySuppression)
            }
            if displaySuppression == 0.0 {
                return "ANTINODE 0.0 dB"
            }
            return String(format: "ANTINODE -%.1f dB", displaySuppression)
        }()

        let isDaylight = (palette.mode == .ceramicDaylight)

        VStack(spacing: isCompactViewport ? 4 : 8) {
            HStack(spacing: 6) {
                Text(snap.modeFormulaLabel)
                    .font(PolyLayoutTokens.telemetryReadoutFont(size: 11.5, weight: .semibold))
                    .foregroundStyle(palette.inkPrimary.swiftUIColor)
                    .lineLimit(1)

                Spacer(minLength: 4)

                Text(suppressionBadgeText)
                    .font(PolyLayoutTokens.telemetryReadoutFont(size: 11.0, weight: .bold))
                    .foregroundStyle(
                        isOnNode ? palette.accentCopperHarmonic.swiftUIColor : palette.accentCeladonPhosphor.swiftUIColor
                    )
                    .horologicalTelemetryPill(horizontalPadding: 8, verticalPadding: isCompactViewport ? 3 : 4)
                    .accessibilityIdentifier("luthiery.nodalSuppressionBadge")
            }

            GeometryReader { proxy in
                let plateRect = computePlateBounds(in: proxy.size, body: facade.activeBodyDescriptor)

                ZStack {
                    Canvas { context, _ in
                        drawResonatorDomainAndContours(
                            context: &context,
                            plateRect: plateRect,
                            snapshot: snap,
                            palette: palette
                        )
                    }
                    .allowsHitTesting(false)

                    Color.clear
                        .contentShape(Rectangle())
                        .accessibilityIdentifier("luthiery.chladniPlateArea")
                        .gesture(
                            DragGesture(minimumDistance: 0.0)
                                .onChanged { value in
                                    handlePlateDragChanged(value: value, plateRect: plateRect)
                                }
                                .onEnded { value in
                                    handlePlateDragEnded(value: value, plateRect: plateRect)
                                }
                        )
                }
            }
            .frame(minHeight: isCompactViewport ? 142 : 228)
            .horologicalChipSurface(
                isSelected: true,
                activeFill: palette.chassisVoid,
                activeStroke: palette.bezelHairline,
                cornerRadius: 12
            )

            // 8 阶本征模态聚焦拨片（4×2 紧凑等分栅格彻底杜绝 M8 边缘裁切）+ 非截断坐标与敲击试听动作栏
            LazyVGrid(
                columns: Array(repeating: GridItem(.flexible(), spacing: isCompactViewport ? 4 : 5), count: 4),
                spacing: isCompactViewport ? 4 : 5
            ) {
                ForEach(0..<8, id: \.self) { pIdx in
                    let isFocused = (facade.focusedPartialIndex == pIdx)
                    let sliceSuppressed = pIdx < facade.waterfallSlices.count
                        ? facade.waterfallSlices[pIdx].isDeeplySuppressedByNode
                        : false

                    Button {
                        facade.selectFocusedPartial(pIdx)
                    } label: {
                        HStack(spacing: 3) {
                            Text("M\(pIdx + 1)")
                                .font(PolyLayoutTokens.telemetryReadoutFont(size: 11.0, weight: .bold))
                            if pIdx < facade.currentEigenSpectrum.partialRatios.count {
                                Text(String(format: "%.2fx", facade.currentEigenSpectrum.partialRatios[pIdx]))
                                    .font(PolyLayoutTokens.telemetryReadoutFont(size: 9.0, weight: .regular))
                                    .lineLimit(1)
                                    .minimumScaleFactor(0.75)
                            }
                        }
                        .foregroundStyle(
                            isFocused
                                ? palette.onBrassInk.swiftUIColor
                                : (sliceSuppressed ? palette.accentCopperHarmonic.swiftUIColor : palette.inkPrimary.swiftUIColor)
                        )
                        .padding(.horizontal, 4)
                        .frame(
                            maxWidth: .infinity,
                            minHeight: PolyLayoutTokens.minimumHitTargetDimension
                        )
                        .horologicalChipSurface(isSelected: isFocused, cornerRadius: 9)
                        .mutedRubberBumper(isMutedRubber: sliceSuppressed && !isFocused, cornerRadius: 9)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Inspect Eigenmode \(pIdx + 1)")
                    .accessibilityIdentifier("luthiery.modeButton.\(pIdx)")
                }
            }

            HStack(spacing: 6) {
                Text(
                    String(
                        format: "S(%.2f, %.2f) · P(%.2f, %.2f)",
                        facade.strikePoint.x,
                        facade.strikePoint.y,
                        facade.pickupPoint.x,
                        facade.pickupPoint.y
                    )
                )
                .font(PolyLayoutTokens.telemetryReadoutFont(size: 10.5, weight: .semibold))
                .foregroundStyle(palette.inkSecondary.swiftUIColor)
                .lineLimit(1)
                .minimumScaleFactor(0.72)

                Spacer(minLength: 4)

                Button {
                    do {
                        try facade.snapStrikeToNearestFocusedNodalLine()
                    } catch {
                        // 满环瞬态安全忽略
                    }
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "scope")
                            .font(.system(size: 12.0, weight: .semibold))
                        Text("Snap Node")
                            .font(PolyLayoutTokens.controlLabelFont(size: 11.5, weight: .semibold))
                            .lineLimit(1)
                            .minimumScaleFactor(0.85)
                    }
                    .foregroundStyle(palette.accentCeladonPhosphor.swiftUIColor)
                    .padding(.horizontal, 8)
                    .frame(minHeight: PolyLayoutTokens.minimumHitTargetDimension)
                    .horologicalChipSurface(isSelected: false, cornerRadius: 10)
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("luthiery.snapNodeButton")

                Button {
                    facade.triggerAuditionStrike()
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "hammer.fill")
                            .font(.system(size: 12.0, weight: .semibold))
                        Text("Strike")
                            .font(PolyLayoutTokens.controlLabelFont(size: 11.5, weight: .semibold))
                            .lineLimit(1)
                    }
                    .foregroundStyle(palette.onBrassInk.swiftUIColor)
                    .padding(.horizontal, 10)
                    .frame(minHeight: PolyLayoutTokens.minimumHitTargetDimension)
                    .horologicalChipSurface(isSelected: true, cornerRadius: 10)
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("luthiery.auditionButton")
            }
        }
        .horologicalBezel(
            isElevatedCard: false,
            cornerRadius: PolyLayoutTokens.instrumentBezelCornerRadius,
            innerPadding: isCompactViewport ? 6 : 8
        )
        .overlay(
            RoundedRectangle(cornerRadius: PolyLayoutTokens.instrumentBezelCornerRadius, style: .continuous)
                .strokeBorder(palette.bezelHairline.swiftUIColor, lineWidth: isDaylight ? 1.35 : 0.0)
        )
    }

    private func computePlateBounds(in canvasSize: CGSize, body: ResonatorBodyDescriptor) -> CGRect {
        let inset: CGFloat = 14.0
        let availW = max(40.0, canvasSize.width - inset * 2.0)
        let availH = max(40.0, canvasSize.height - inset * 2.0)

        switch body {
        case .eulerBernoulliFreeBar:
            let barH = min(availH * 0.46, availW * 0.30)
            return CGRect(
                x: (canvasSize.width - availW) * 0.5,
                y: (canvasSize.height - barH) * 0.5,
                width: availW,
                height: barH
            )
        case .besselCircularMembrane:
            let diam = min(availW, availH)
            return CGRect(
                x: (canvasSize.width - diam) * 0.5,
                y: (canvasSize.height - diam) * 0.5,
                width: diam,
                height: diam
            )
        case .kirchhoffOrthotropicPlate:
            return CGRect(x: inset, y: inset, width: availW, height: availH)
        }
    }

    private func drawResonatorDomainAndContours(
        context: inout GraphicsContext,
        plateRect: CGRect,
        snapshot: ChladniPatternSnapshot,
        palette: PolyThemePalette
    ) {
        let body = facade.activeBodyDescriptor

        // 1. 绘制谐振体物理外框与细微坐标基准网格
        if body == .besselCircularMembrane {
            let circlePath = Path(ellipseIn: plateRect)
            context.fill(circlePath, with: .color(palette.panelSurface.swiftUIColor))
            context.stroke(circlePath, with: .color(palette.bezelHairline.swiftUIColor), lineWidth: 1.6)

            let sweetRadius = plateRect.width * 0.33
            let sweetRect = CGRect(
                x: plateRect.midX - sweetRadius,
                y: plateRect.midY - sweetRadius,
                width: sweetRadius * 2.0,
                height: sweetRadius * 2.0
            )
            context.stroke(
                Path(ellipseIn: sweetRect),
                with: .color(palette.subtleGridLine.swiftUIColor),
                style: StrokeStyle(lineWidth: 1.0, dash: [4, 4])
            )
        } else {
            let boxPath = Path(roundedRect: plateRect, cornerRadius: body == .eulerBernoulliFreeBar ? 6 : 10)
            context.fill(boxPath, with: .color(palette.panelSurface.swiftUIColor))
            context.stroke(boxPath, with: .color(palette.bezelHairline.swiftUIColor), lineWidth: 1.6)

            var grid = Path()
            for step in 1...3 {
                let frac = CGFloat(step) * 0.25
                let gx = plateRect.minX + plateRect.width * frac
                let gy = plateRect.minY + plateRect.height * frac
                grid.move(to: CGPoint(x: gx, y: plateRect.minY))
                grid.addLine(to: CGPoint(x: gx, y: plateRect.maxY))
                grid.move(to: CGPoint(x: plateRect.minX, y: gy))
                grid.addLine(to: CGPoint(x: plateRect.maxX, y: gy))
            }
            context.stroke(grid, with: .color(palette.subtleGridLine.swiftUIColor), lineWidth: 0.8)
        }

        // 2. 绘制预计算完毕的零振幅克拉尼沙纹等值线段（零特征求根计算）
        var contourPath = Path()
        for seg in snapshot.nodalSegments {
            let p0 = CGPoint(
                x: plateRect.minX + CGFloat(seg.startX) * plateRect.width,
                y: plateRect.minY + CGFloat(seg.startY) * plateRect.height
            )
            let p1 = CGPoint(
                x: plateRect.minX + CGFloat(seg.endX) * plateRect.width,
                y: plateRect.minY + CGFloat(seg.endY) * plateRect.height
            )
            contourPath.move(to: p0)
            contourPath.addLine(to: p1)
        }

        if themeFactory.chromeMetrics.activePhosphorGlowRadius > 0.1 {
            context.stroke(
                contourPath,
                with: .color(palette.accentCeladonPhosphor.swiftUIColor.opacity(0.30)),
                lineWidth: 5.5
            )
        }
        context.stroke(
            contourPath,
            with: .color(palette.accentCeladonPhosphor.swiftUIColor),
            style: StrokeStyle(lineWidth: 2.1, lineCap: .round)
        )

        // 3. 绘制压电拾音准星（Pickup 'P'）与琴槌敲击准星（Strike 'S'）
        drawCrosshairMarker(
            context: &context,
            normalizedPt: facade.pickupPoint,
            plateRect: plateRect,
            tint: palette.accentCobaltGear.swiftUIColor,
            fillBg: palette.cardElevated.swiftUIColor,
            badgeLetter: "P"
        )
        drawCrosshairMarker(
            context: &context,
            normalizedPt: facade.strikePoint,
            plateRect: plateRect,
            tint: palette.accentTourbillonBrass.swiftUIColor,
            fillBg: palette.cardElevated.swiftUIColor,
            badgeLetter: "S"
        )
    }

    private func drawCrosshairMarker(
        context: inout GraphicsContext,
        normalizedPt: CGPoint,
        plateRect: CGRect,
        tint: Color,
        fillBg: Color,
        badgeLetter: String
    ) {
        let px = plateRect.minX + normalizedPt.x * plateRect.width
        let py = plateRect.minY + normalizedPt.y * plateRect.height
        let center = CGPoint(x: px, y: py)

        var reticle = Path()
        reticle.move(to: CGPoint(x: px - 15, y: py))
        reticle.addLine(to: CGPoint(x: px + 15, y: py))
        reticle.move(to: CGPoint(x: px, y: py - 15))
        reticle.addLine(to: CGPoint(x: px, y: py + 15))
        context.stroke(reticle, with: .color(tint), lineWidth: 1.5)

        let ringRect = CGRect(x: px - 10, y: py - 10, width: 20, height: 20)
        context.fill(Path(ellipseIn: ringRect), with: .color(fillBg))
        context.stroke(Path(ellipseIn: ringRect), with: .color(tint), lineWidth: 2.0)

        let label = Text(badgeLetter)
            .font(PolyLayoutTokens.telemetryReadoutFont(size: 10.5, weight: .bold))
            .foregroundColor(tint)
        context.draw(label, at: center, anchor: .center)
    }

    private func normalizedPoint(from location: CGPoint, in plateRect: CGRect) -> CGPoint {
        let nx = (location.x - plateRect.minX) / max(1.0, plateRect.width)
        let ny = (location.y - plateRect.minY) / max(1.0, plateRect.height)
        return CGPoint(
            x: min(max(nx, 0.05), 0.95),
            y: min(max(ny, 0.05), 0.95)
        )
    }

    private func handlePlateDragChanged(value: DragGesture.Value, plateRect: CGRect) {
        let currentNorm = normalizedPoint(from: value.location, in: plateRect)
        if draggingTarget == nil {
            let startNorm = normalizedPoint(from: value.startLocation, in: plateRect)
            gestureInitialStrike = facade.strikePoint
            gestureInitialPickup = facade.pickupPoint

            let distStrike = hypot(startNorm.x - facade.strikePoint.x, startNorm.y - facade.strikePoint.y)
            let distPickup = hypot(startNorm.x - facade.pickupPoint.x, startNorm.y - facade.pickupPoint.y)
            // 当起始点击靠近拾音准星（且比敲击准星更近）时拖动拾音器，否则直接移动主琴槌敲击点
            draggingTarget = (distPickup < 0.14 && distPickup < distStrike) ? .pickupCrosshair : .strikeCrosshair
        }

        switch draggingTarget {
        case .pickupCrosshair:
            facade.scrubStrikeAndPickupLive(strike: gestureInitialStrike, pickup: currentNorm)
        case .strikeCrosshair, .none:
            facade.scrubStrikeAndPickupLive(strike: currentNorm, pickup: gestureInitialPickup)
        }
    }

    private func handlePlateDragEnded(value: DragGesture.Value, plateRect: CGRect) {
        let endNorm = normalizedPoint(from: value.location, in: plateRect)
        let finalStrike = (draggingTarget == .pickupCrosshair) ? gestureInitialStrike : endNorm
        let finalPickup = (draggingTarget == .pickupCrosshair) ? endNorm : gestureInitialPickup
        draggingTarget = nil

        do {
            try facade.commitStrikeAndPickupGesture(
                fromStrike: gestureInitialStrike,
                fromPickup: gestureInitialPickup,
                toStrike: finalStrike,
                toPickup: finalPickup
            )
        } catch {
            // 满环瞬态由会话层统一处理
        }
    }
}
