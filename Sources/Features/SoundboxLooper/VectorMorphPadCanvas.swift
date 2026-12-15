import SwiftUI

/// 【职责说明】：渲染四象限连续声学场景双线性平滑变形触控垫（`VectorMorphPadCanvas`），支持将 48 套出厂机芯或实时参数任意绑定至四角（`NW / NE / SW / SE`），快速拖拽零拉链噪声实时馈入 `SpscCommandQueue` 并在松手后自动记录可 Undo/Redo 命令。
/// 【设计模式】：二维双线性参数插值操纵垫（2D Bilinear Scene Morphing Pad View）。
/// 【设计原则】：遵循单一职责原则（SRP）与 `>= 44×44pt` 热区铁律，四角权重与张力连线均由门面层预计算驱动。
public struct VectorMorphPadCanvas: View {
    @Environment(\.polyThemeFactory) private var themeFactory
    private let facade: SoundboxLooperFacade
    private let isCompactViewport: Bool
    @State private var presetPageIndex: Int = 0

    /// 【业务意图】：绑定空间声学舱门面构造四象限 XY 矢量变形触控垫。
    /// 【边界条件】：自动适配紧凑与宽屏视口高度，边缘留出准星安全半径。
    /// 【副作用说明】：纯视图构造。
    public init(facade: SoundboxLooperFacade, isCompactViewport: Bool) {
        self.facade = facade
        self.isCompactViewport = isCompactViewport
    }

    /// 渲染四角权重遥测头、二维双线性触控垫、目标角落切换与 2×2 分页机芯快速绑定网格
    public var body: some View {
        let palette = themeFactory.palette
        let corners = facade.vectorMorphEngine.cornersOrdered
        let weights = facade.activeCornerWeights
        let presets = Array(CuratedHorologyCatalog.allMechanisms.prefix(16))
        let pageSize = 4
        let pageCount = max(1, (presets.count + pageSize - 1) / pageSize)
        let safePage = min(max(presetPageIndex, 0), pageCount - 1)
        let pagePresets = Array(presets.dropFirst(safePage * pageSize).prefix(pageSize))
        let currentCornerTitle = corners[facade.selectedCornerForBinding.rawValue].cornerTitle

        VStack(spacing: 8) {
            HStack(spacing: 6) {
                Text(String(format: "XY MORPH (%.2f, %.2f)", facade.morphCursorNormalized.x, facade.morphCursorNormalized.y))
                    .font(PolyLayoutTokens.telemetryReadoutFont(size: 11.0, weight: .bold))
                    .foregroundStyle(palette.inkPrimary.swiftUIColor)
                    .lineLimit(1)

                Spacer(minLength: 4)

                Text(
                    String(
                        format: "A %.0f%% · B %.0f%% · C %.0f%% · D %.0f%%",
                        (weights.indices.contains(0) ? weights[0] : 0) * 100.0,
                        (weights.indices.contains(1) ? weights[1] : 0) * 100.0,
                        (weights.indices.contains(2) ? weights[2] : 0) * 100.0,
                        (weights.indices.contains(3) ? weights[3] : 0) * 100.0
                    )
                )
                .font(PolyLayoutTokens.telemetryReadoutFont(size: 9.8, weight: .bold))
                .foregroundStyle(palette.accentCeladonPhosphor.swiftUIColor)
                .lineLimit(1)
                .horologicalTelemetryPill(horizontalPadding: 8, verticalPadding: 4)
                .accessibilityIdentifier("soundbox.morphWeightsBadge")
            }

            GeometryReader { proxy in
                let padInset: CGFloat = 18.0
                let activeRect = CGRect(
                    x: padInset,
                    y: padInset,
                    width: max(40.0, proxy.size.width - padInset * 2.0),
                    height: max(40.0, proxy.size.height - padInset * 2.0)
                )

                ZStack {
                    Canvas { context, _ in
                        drawVectorMorphReticle(
                            context: &context,
                            activeRect: activeRect,
                            cursor: facade.morphCursorNormalized,
                            corners: corners,
                            weights: weights,
                            palette: palette
                        )
                    }
                    .allowsHitTesting(false)

                    Color.clear
                        .contentShape(Rectangle())
                        .accessibilityIdentifier("soundbox.vectorMorphTouchArea")
                        .gesture(
                            DragGesture(minimumDistance: 0.0)
                                .onChanged { value in
                                    let pt = normalizedPoint(from: value.location, in: activeRect)
                                    do {
                                        try facade.scrubVectorMorphPad(normalizedPoint: pt, commitToHistory: false)
                                    } catch {}
                                }
                                .onEnded { value in
                                    let pt = normalizedPoint(from: value.location, in: activeRect)
                                    do {
                                        try facade.scrubVectorMorphPad(normalizedPoint: pt, commitToHistory: true)
                                    } catch {}
                                }
                        )
                }
            }
            .frame(minHeight: isCompactViewport ? 172 : 232)
            .horologicalChipSurface(
                isSelected: true,
                activeFill: palette.chassisVoid,
                activeStroke: palette.bezelHairline,
                cornerRadius: 12
            )

            // 四角槽位聚焦选择 (A·NW / B·NE / C·SW / D·SE) + 捕获实时场景按钮
            HStack(spacing: 5) {
                ForEach(VectorMorphCornerSlot.allCases) { slot in
                    let isSelected = (facade.selectedCornerForBinding == slot)
                    Button {
                        facade.selectedCornerForBinding = slot
                    } label: {
                        Text(slot.quadrantCode)
                            .font(PolyLayoutTokens.telemetryReadoutFont(size: 10.5, weight: .bold))
                            .foregroundStyle(
                                isSelected ? palette.onBrassInk.swiftUIColor : palette.inkPrimary.swiftUIColor
                            )
                            .frame(
                                maxWidth: .infinity,
                                minHeight: PolyLayoutTokens.minimumHitTargetDimension
                            )
                            .horologicalChipSurface(isSelected: isSelected, cornerRadius: 9)
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("soundbox.cornerSlot.\(slot.rawValue)")
                }

                Button {
                    facade.captureLiveSceneToCorner(facade.selectedCornerForBinding)
                } label: {
                    Text("Capture Live")
                        .font(PolyLayoutTokens.controlLabelFont(size: 11.0, weight: .semibold))
                        .foregroundStyle(palette.accentCeladonPhosphor.swiftUIColor)
                        .padding(.horizontal, 10)
                        .frame(minHeight: PolyLayoutTokens.minimumHitTargetDimension)
                        .horologicalChipSurface(isSelected: false, cornerRadius: 9)
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("soundbox.captureCornerButton")
            }

            // 16 套出厂机芯 2×2 分页快选网格（零右缘裁切、自动定位当前角落绑定页）
            SoundboxPagedSectionHeader(
                title: "BIND TO CORNER \(facade.selectedCornerForBinding.quadrantCode)",
                pageIndex: $presetPageIndex,
                pageCount: pageCount,
                identifierPrefix: "soundbox.presetPage"
            )

            LazyVGrid(
                columns: [
                    GridItem(.flexible(), spacing: 6),
                    GridItem(.flexible(), spacing: 6)
                ],
                spacing: 6
            ) {
                ForEach(pagePresets) { preset in
                    let isBound = (currentCornerTitle == preset.englishTitle)
                    Button {
                        facade.bindMechanismPreset(preset, toCorner: facade.selectedCornerForBinding)
                    } label: {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(String(format: "#%02d · %@", preset.catalogNumber, preset.polyrhythmRatioBadge))
                                .font(PolyLayoutTokens.telemetryReadoutFont(size: 9.0, weight: .bold))
                                .foregroundStyle(
                                    isBound
                                        ? palette.onBrassInk.swiftUIColor.opacity(0.86)
                                        : palette.inkSecondary.swiftUIColor
                                )
                                .lineLimit(1)
                            Text(preset.englishTitle)
                                .font(PolyLayoutTokens.controlLabelFont(size: 10.8, weight: .semibold))
                                .foregroundStyle(
                                    isBound ? palette.onBrassInk.swiftUIColor : palette.inkPrimary.swiftUIColor
                                )
                                .lineLimit(1)
                                .minimumScaleFactor(0.78)
                        }
                        .padding(.horizontal, 9)
                        .padding(.vertical, 6)
                        .frame(
                            maxWidth: .infinity,
                            minHeight: PolyLayoutTokens.minimumHitTargetDimension,
                            alignment: .leading
                        )
                        .horologicalChipSurface(isSelected: isBound, cornerRadius: 9)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Bind \(preset.numberedDisplayTitle)")
                    .accessibilityIdentifier("soundbox.bindPreset.\(preset.catalogNumber)")
                }
            }
        }
        .horologicalBezel(
            isElevatedCard: false,
            cornerRadius: PolyLayoutTokens.instrumentBezelCornerRadius,
            innerPadding: 10
        )
        .onAppear { syncPresetPageToSelectedCorner() }
        .onChange(of: facade.selectedCornerForBinding) { _, _ in syncPresetPageToSelectedCorner() }
    }

    private func syncPresetPageToSelectedCorner() {
        let title = facade.vectorMorphEngine.cornersOrdered[facade.selectedCornerForBinding.rawValue].cornerTitle
        let presets = Array(CuratedHorologyCatalog.allMechanisms.prefix(16))
        if let idx = presets.firstIndex(where: { $0.englishTitle == title }) {
            presetPageIndex = idx / 4
        }
    }

    private func normalizedPoint(from location: CGPoint, in rect: CGRect) -> CGPoint {
        let nx = (location.x - rect.minX) / max(1.0, rect.width)
        let ny = (location.y - rect.minY) / max(1.0, rect.height)
        return CGPoint(x: min(max(nx, 0.0), 1.0), y: min(max(ny, 0.0), 1.0))
    }

    private func drawVectorMorphReticle(
        context: inout GraphicsContext,
        activeRect: CGRect,
        cursor: CGPoint,
        corners: [VectorMorphCornerScene],
        weights: [Double],
        palette: PolyThemePalette
    ) {
        // 1. 绘制四象限等分十字准线与内框
        context.stroke(
            Path(roundedRect: activeRect, cornerRadius: 8),
            with: .color(palette.bezelHairline.swiftUIColor),
            lineWidth: 1.2
        )

        var axes = Path()
        axes.move(to: CGPoint(x: activeRect.midX, y: activeRect.minY))
        axes.addLine(to: CGPoint(x: activeRect.midX, y: activeRect.maxY))
        axes.move(to: CGPoint(x: activeRect.minX, y: activeRect.midY))
        axes.addLine(to: CGPoint(x: activeRect.maxX, y: activeRect.midY))
        context.stroke(
            axes,
            with: .color(palette.subtleGridLine.swiftUIColor),
            style: StrokeStyle(lineWidth: 1.0, dash: [4, 4])
        )

        let cursorPt = CGPoint(
            x: activeRect.minX + cursor.x * activeRect.width,
            y: activeRect.minY + cursor.y * activeRect.height
        )
        let cornerAnchors: [(CGPoint, Alignment)] = [
            (CGPoint(x: activeRect.minX, y: activeRect.minY), .topLeading),
            (CGPoint(x: activeRect.maxX, y: activeRect.minY), .topTrailing),
            (CGPoint(x: activeRect.minX, y: activeRect.maxY), .bottomLeading),
            (CGPoint(x: activeRect.maxX, y: activeRect.maxY), .bottomTrailing)
        ]

        let tetherAnchors: [CGPoint] = [
            CGPoint(x: activeRect.minX + 6.0, y: activeRect.minY + 6.0),
            CGPoint(x: activeRect.maxX - 6.0, y: activeRect.minY + 6.0),
            CGPoint(x: activeRect.minX + 6.0, y: activeRect.maxY - 6.0),
            CGPoint(x: activeRect.maxX - 6.0, y: activeRect.maxY - 6.0)
        ]

        // 2. 先统一绘制从光标向四角锚点辐射的权重张力连线与端节点，避免线条穿过铭牌文字
        for idx in 0..<min(4, corners.count) {
            let anchor = tetherAnchors[idx]
            let w = idx < weights.count ? weights[idx] : 0.25

            var tether = Path()
            tether.move(to: cursorPt)
            tether.addLine(to: anchor)
            context.stroke(
                tether,
                with: .color(palette.accentCeladonPhosphor.swiftUIColor.opacity(0.22 + 0.62 * w)),
                lineWidth: CGFloat(1.0 + 2.2 * w)
            )
            let anchorDot = CGRect(x: anchor.x - 2.8, y: anchor.y - 2.8, width: 5.6, height: 5.6)
            context.fill(Path(ellipseIn: anchorDot), with: .color(palette.accentCeladonPhosphor.swiftUIColor))
        }

        // 3. 在独立不透明胶囊底板内绘制四角机芯铭牌，彻底消除几何线穿字碰撞
        for idx in 0..<min(4, corners.count) {
            let cornerPt = cornerAnchors[idx].0
            let w = idx < weights.count ? weights[idx] : 0.25
            let isRight = (idx == 1 || idx == 3)
            let isBottom = (idx == 2 || idx == 3)
            let title = corners[idx].cornerTitle
            let pillWidth = min(activeRect.width * 0.44, max(62.0, CGFloat(title.count) * 5.6 + 14.0))
            let pillHeight: CGFloat = 17.0
            let pillX = isRight ? (cornerPt.x - 14.0 - pillWidth) : (cornerPt.x + 14.0)
            let pillY = isBottom ? (cornerPt.y - 6.0 - pillHeight) : (cornerPt.y + 6.0)
            let badgeRect = CGRect(x: pillX, y: pillY, width: pillWidth, height: pillHeight)
            let badgePath = Path(roundedRect: badgeRect, cornerRadius: 5.0)
            context.fill(badgePath, with: .color(palette.chassisVoid.swiftUIColor.opacity(0.92)))
            context.stroke(
                badgePath,
                with: .color(
                    w > 0.35
                        ? palette.accentTourbillonBrass.swiftUIColor.opacity(0.75)
                        : palette.bezelHairline.swiftUIColor
                ),
                lineWidth: 0.9
            )
            let txt = Text(title)
                .font(PolyLayoutTokens.telemetryReadoutFont(size: 8.6, weight: .bold))
                .foregroundColor(w > 0.35 ? palette.accentTourbillonBrass.swiftUIColor : palette.inkPrimary.swiftUIColor)
            context.draw(txt, at: CGPoint(x: badgeRect.midX, y: badgeRect.midY), anchor: .center)
        }

        // 3. 绘制中心双环矢量变形操纵准星
        let outerRing = CGRect(x: cursorPt.x - 12.0, y: cursorPt.y - 12.0, width: 24.0, height: 24.0)
        let innerDot = CGRect(x: cursorPt.x - 4.5, y: cursorPt.y - 4.5, width: 9.0, height: 9.0)
        context.fill(Path(ellipseIn: outerRing), with: .color(palette.accentTourbillonBrass.swiftUIColor.opacity(0.22)))
        context.stroke(Path(ellipseIn: outerRing), with: .color(palette.accentTourbillonBrass.swiftUIColor), lineWidth: 2.0)
        context.fill(Path(ellipseIn: innerDot), with: .color(palette.accentCeladonPhosphor.swiftUIColor))
    }
}
