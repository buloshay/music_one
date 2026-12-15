import SwiftUI

/// 【职责说明】：渲染二维 5-Limit 欧拉与 7-Limit 自然七度纯律和声晶格（`TonnetzLatticeCanvas`），支持点按任意节点或纯律和弦三角形并发试听纯整数比模态和弦，并实时高亮 `3:2` / `5:4` / `6:5` / `7:4` 连接边。
/// 【设计模式】：预计算单纯形拓扑画布与直接点选交互视图（Precomputed Simplicial Harmonic Lattice Canvas）。
/// 【设计原则】：遵循单一职责原则（SRP）与零标签越界铁律，所有节点均位于安全内缩视区内，支持 5-Limit 与 7-Limit 无缝切换，触控按钮热区不低于 `44×44pt`。
public struct TonnetzLatticeCanvas: View {
    @Environment(\.polyThemeFactory) private var themeFactory
    private let facade: MicrotonalForgeFacade
    private let isCompactViewport: Bool

    /// 【业务意图】：绑定微音律门面构造二维纯律音网点按试听画布。
    /// 【边界条件】：自动适配紧凑与宽屏画布高度，四周保留安全防裁切内边距。
    /// 【副作用说明】：纯视图构造。
    public init(facade: MicrotonalForgeFacade, isCompactViewport: Bool) {
        self.facade = facade
        self.isCompactViewport = isCompactViewport
    }

    /// 渲染 5-Limit/7-Limit 谐波维度切换头、纯律晶格交互画布与当前高亮音程轴图例
    public var body: some View {
        let palette = themeFactory.palette
        let topo = facade.tonnetzTopology
        let sel = facade.tonnetzSelection

        VStack(spacing: isCompactViewport ? 5 : 8) {
            HStack(spacing: 6) {
                Text(sel.headlineReadout)
                    .font(PolyLayoutTokens.telemetryReadoutFont(size: 11.0, weight: .bold))
                    .foregroundStyle(palette.inkPrimary.swiftUIColor)
                    .lineLimit(1)

                Spacer(minLength: 4)

                ForEach(TonnetzLimitMode.allCases) { mode in
                    let isSelected = (facade.tonnetzLimitMode == mode)
                    Button {
                        facade.setTonnetzLimitMode(mode)
                    } label: {
                        Text(mode == .fiveLimitEuler ? "5-Limit" : "7-Limit")
                            .font(PolyLayoutTokens.telemetryReadoutFont(size: 10.5, weight: .bold))
                            .foregroundStyle(
                                isSelected ? palette.onBrassInk.swiftUIColor : palette.inkPrimary.swiftUIColor
                            )
                            .padding(.horizontal, 10)
                            .frame(minHeight: PolyLayoutTokens.minimumHitTargetDimension)
                            .horologicalChipSurface(isSelected: isSelected, cornerRadius: 9)
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("microtonal.tonnetzMode.\(mode == .fiveLimitEuler ? "5limit" : "7limit")")
                }
            }

            GeometryReader { proxy in
                ZStack {
                    Canvas { context, size in
                        drawTonnetzSimplicialGraph(
                            context: &context,
                            size: size,
                            topology: topo,
                            selection: sel,
                            palette: palette
                        )
                    }
                    .allowsHitTesting(false)

                    Color.clear
                        .contentShape(Rectangle())
                        .accessibilityIdentifier("microtonal.tonnetzTapArea")
                        .gesture(
                            DragGesture(minimumDistance: 0.0)
                                .onEnded { value in
                                    let nx = min(max(value.location.x / max(1.0, proxy.size.width), 0.0), 1.0)
                                    let ny = min(max(value.location.y / max(1.0, proxy.size.height), 0.0), 1.0)
                                    facade.handleTonnetzTap(at: CGPoint(x: nx, y: ny))
                                }
                        )
                }
            }
            .frame(minHeight: isCompactViewport ? 146 : 238)
            .horologicalChipSurface(
                isSelected: true,
                activeFill: palette.chassisVoid,
                activeStroke: palette.bezelHairline,
                cornerRadius: 12
            )

            HStack(spacing: 6) {
                Text("EDGES · \(sel.highlightedIntervalsReadout)")
                    .font(PolyLayoutTokens.telemetryReadoutFont(size: 9.2, weight: .semibold))
                    .foregroundStyle(palette.accentCeladonPhosphor.swiftUIColor)
                    .lineLimit(1)
                    .minimumScaleFactor(0.65)
                    .accessibilityIdentifier("microtonal.tonnetzActiveEdgesLabel")

                Spacer(minLength: 4)

                Text("TAP TRIAD")
                    .font(PolyLayoutTokens.telemetryReadoutFont(size: 9.2, weight: .semibold))
                    .foregroundStyle(palette.inkPrimary.swiftUIColor.opacity(0.80))
                    .lineLimit(1)
                    .fixedSize(horizontal: true, vertical: false)
                    .layoutPriority(1)
            }
        }
        .horologicalBezel(
            isElevatedCard: false,
            cornerRadius: PolyLayoutTokens.instrumentBezelCornerRadius,
            innerPadding: isCompactViewport ? 6 : 10
        )
    }

    private func drawTonnetzSimplicialGraph(
        context: inout GraphicsContext,
        size: CGSize,
        topology: TonnetzTopologySnapshot,
        selection: TonnetzSelectionSnapshot,
        palette: PolyThemePalette
    ) {
        let padX: CGFloat = isCompactViewport ? 18.0 : 22.0
        let padY: CGFloat = isCompactViewport ? 25.0 : 28.0
        let innerW = max(20.0, size.width - padX * 2.0)
        let innerH = max(20.0, size.height - padY * 2.0)
        let isDaylight = (palette.mode == .ceramicDaylight)

        var nodeScreenMap: [String: CGPoint] = [:]
        nodeScreenMap.reserveCapacity(topology.nodes.count)
        for node in topology.nodes {
            nodeScreenMap[node.id] = CGPoint(
                x: padX + node.normalizedPosition.x * innerW,
                y: padY + node.normalizedPosition.y * innerH
            )
        }

        // 1. 绘制可点按纯律和弦三角形面片（4:5:6 大三、10:12:15 小三与 4:5:6:7 自然七和弦）
        for tri in topology.triangles where tri.vertexPositions.count == 3 {
            let p0 = CGPoint(x: padX + tri.vertexPositions[0].x * innerW, y: padY + tri.vertexPositions[0].y * innerH)
            let p1 = CGPoint(x: padX + tri.vertexPositions[1].x * innerW, y: padY + tri.vertexPositions[1].y * innerH)
            let p2 = CGPoint(x: padX + tri.vertexPositions[2].x * innerW, y: padY + tri.vertexPositions[2].y * innerH)

            var triPath = Path()
            triPath.move(to: p0)
            triPath.addLine(to: p1)
            triPath.addLine(to: p2)
            triPath.closeSubpath()

            let isActiveTri = (selection.activeTriangleID == tri.id)
            let isSeptimalTri = tri.id.hasPrefix("tri_sep7")
            let baseTint = isSeptimalTri ? palette.accentCopperHarmonic : palette.accentTourbillonBrass

            context.fill(
                triPath,
                with: .color(baseTint.swiftUIColor.opacity(isActiveTri ? 0.24 : 0.045))
            )
        }

        // 2. 绘制并按音程轴分类高亮纯五度 (3:2)、大三度 (5:4)、小三度 (6:5) 与自然七度 (7:4) 连接边
        for edge in topology.edges {
            guard let p0 = nodeScreenMap[edge.fromNodeID],
                  let p1 = nodeScreenMap[edge.toNodeID] else {
                continue
            }
            let isHighlighted = selection.highlightedEdgeIDs.contains(edge.id)
            let edgeColor: Color
            switch edge.axisKind {
            case .pureFifth3To2:
                edgeColor = palette.accentTourbillonBrass.swiftUIColor
            case .majorThird5To4:
                edgeColor = palette.accentCeladonPhosphor.swiftUIColor
            case .minorThird6To5:
                edgeColor = palette.accentCobaltGear.swiftUIColor
            case .harmonicSeventh7To4:
                edgeColor = palette.accentCopperHarmonic.swiftUIColor
            }

            var line = Path()
            line.move(to: p0)
            line.addLine(to: p1)

            let style = (edge.axisKind == .harmonicSeventh7To4 && !isHighlighted)
                ? StrokeStyle(lineWidth: 1.4, lineCap: .round, dash: [4, 3])
                : StrokeStyle(lineWidth: isHighlighted ? 2.8 : (isDaylight ? 1.35 : 1.15), lineCap: .round)

            context.stroke(
                line,
                with: .color(isHighlighted ? edgeColor : edgeColor.opacity(isDaylight ? 0.62 : 0.48)),
                style: style
            )
        }

        // 3. 绘制零裁切纯律有理音高节点圆盘（音名 + 加大加粗整数分数比，兼顾深浅双主题移动端清晰度）
        let nodeRadius: CGFloat = isCompactViewport ? 15.2 : 18.0
        for node in topology.nodes {
            guard let center = nodeScreenMap[node.id] else { continue }
            let isLit = selection.highlightedNodeIDs.contains(node.id)
            let isSeptimalNode = (node.septimalAxisStep != 0)
            let ringTint = isSeptimalNode ? palette.accentCopperHarmonic : palette.accentTourbillonBrass

            let circleRect = CGRect(
                x: center.x - nodeRadius,
                y: center.y - nodeRadius,
                width: nodeRadius * 2.0,
                height: nodeRadius * 2.0
            )
            let circlePath = Path(ellipseIn: circleRect)

            context.fill(
                circlePath,
                with: .color(
                    isLit
                        ? ringTint.swiftUIColor
                        : palette.cardElevated.swiftUIColor
                )
            )
            context.stroke(
                circlePath,
                with: .color(isLit ? ringTint.swiftUIColor : palette.bezelHairline.swiftUIColor),
                lineWidth: isLit ? 2.1 : (isDaylight ? 1.45 : 1.15)
            )

            let textColor = isLit ? palette.onBrassInk.swiftUIColor : palette.inkPrimary.swiftUIColor
            let ratioColor = isLit ? textColor : palette.inkPrimary.swiftUIColor.opacity(isDaylight ? 0.96 : 0.94)
            let noteText = Text(node.noteNameLabel)
                .font(PolyLayoutTokens.telemetryReadoutFont(size: isCompactViewport ? 9.8 : 10.5, weight: .bold))
                .foregroundColor(textColor)
            let ratioText = Text(node.rationalLabel)
                .font(PolyLayoutTokens.telemetryReadoutFont(size: isCompactViewport ? 10.0 : 10.5, weight: .bold))
                .foregroundColor(ratioColor)

            context.draw(noteText, at: CGPoint(x: center.x, y: center.y - 5.4), anchor: .center)
            context.draw(ratioText, at: CGPoint(x: center.x, y: center.y + 5.6), anchor: .center)
        }
    }
}
