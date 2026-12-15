import SwiftUI

/// 【职责说明】：渲染 Piece 3 欧几里得异形/星形多边形谐振腔锻造盘（`EuclideanPolygonForgeCanvas`），可视化圆周 `n` 步分度槽、闭合无自交腔壁、单位外法线矢量 $\hat{n}_i$ 与声学平均自由程，并支持一键注入主舞台 `Rotor 0..4`。
/// 【设计模式】：预计算只读计算几何画布与可撤销注入操纵台（Precomputed Computational Geometry Forge Canvas）。
/// 【设计原则】：遵循单一职责原则（SRP）与 `Canvas` 零构造运算铁律，直接消费 `facade.forgedBlueprint` 预计算顶点与外法线，全部触控按钮热区不低于 `44×44pt`。
public struct EuclideanPolygonForgeCanvas: View {
    @Environment(\.polyThemeFactory) private var themeFactory
    private let facade: MicrotonalForgeFacade
    private let isCompactViewport: Bool
    @State private var archetypePage: Int = 0

    /// 【业务意图】：绑定微音律与锻造门面构造欧几里得异形腔锻造画布。
    /// 【边界条件】：自动适配紧凑 iPhone 单栏与宽屏 iPad 双栏画布高度。
    /// 【副作用说明】：纯视图构造。
    public init(facade: MicrotonalForgeFacade, isCompactViewport: Bool) {
        self.facade = facade
        self.isCompactViewport = isCompactViewport
    }

    /// 渲染项链公式与法线误差徽章、圆周异形腔几何画布、`k/n/Phase/Star` 步进盘、世界项链预设栅格及五转子一键注入栏
    public var body: some View {
        let palette = themeFactory.palette
        let bp = facade.forgedBlueprint
        let audit = facade.forgedGeometryAudit
        let allArchetypes = EuclideanCavityForgeEngine.curatedArchetypes
        let archetypePageCount = max(1, (allArchetypes.count + 5) / 6)
        let clampedArchetypePage = min(max(archetypePage, 0), archetypePageCount - 1)
        let pageStart = clampedArchetypePage * 6
        let displayedArchetypes = Array(allArchetypes[pageStart..<min(pageStart + 6, allArchetypes.count)])
        let chipColumns = Array(
            repeating: GridItem(.flexible(), spacing: isCompactViewport ? 4 : 5),
            count: 3
        )

        VStack(spacing: isCompactViewport ? 4 : 8) {
            HStack(spacing: 5) {
                Text("E(\(bp.pulses), \(bp.steps)) · [\(bp.binaryNecklaceNotation)]")
                    .font(PolyLayoutTokens.telemetryReadoutFont(size: 11.0, weight: .bold))
                    .foregroundStyle(palette.inkPrimary.swiftUIColor)
                    .lineLimit(1)
                    .minimumScaleFactor(0.76)

                Spacer(minLength: 3)

                Text(
                    audit.isSimpleNonSelfIntersecting
                        ? String(format: "CLOSED · |N| ERR %.0e", audit.maxUnitNormalNormError)
                        : "TOPOLOGY GUARD"
                )
                .font(PolyLayoutTokens.telemetryReadoutFont(size: 9.8, weight: .bold))
                .foregroundStyle(
                    audit.isSimpleNonSelfIntersecting
                        ? palette.accentCeladonPhosphor.swiftUIColor
                        : palette.accentCopperHarmonic.swiftUIColor
                )
                .lineLimit(1)
                .minimumScaleFactor(0.75)
                .horologicalTelemetryPill(horizontalPadding: 7, verticalPadding: isCompactViewport ? 3 : 4)
                .accessibilityIdentifier("microtonal.forgeAuditBadge")

                Button {
                    archetypePage = (clampedArchetypePage + 1) % archetypePageCount
                } label: {
                    Text("\(clampedArchetypePage + 1)/\(archetypePageCount)")
                        .font(PolyLayoutTokens.telemetryReadoutFont(size: 9.8, weight: .bold))
                        .foregroundStyle(palette.accentTourbillonBrass.swiftUIColor)
                        .monospacedDigit()
                        .horologicalTelemetryPill(horizontalPadding: 7, verticalPadding: isCompactViewport ? 3 : 4)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Cycle Euclidean Necklace Page")
                .accessibilityIdentifier("microtonal.archetypePageButton")
            }

            Canvas { context, size in
                drawEuclideanForgeReticle(
                    context: &context,
                    size: size,
                    blueprint: bp,
                    palette: palette
                )
            }
            .frame(minHeight: isCompactViewport ? 96 : 216)
            .horologicalChipSurface(
                isSelected: true,
                activeFill: palette.chassisVoid,
                activeStroke: palette.bezelHairline,
                cornerRadius: 12
            )
            .accessibilityIdentifier("microtonal.euclideanForgeCanvas")

            // 脉冲 k [2..12]、步数 n [3..16]、星形凹陷度精密微调条（内含比例游标槽）
            HStack(spacing: 8) {
                forgeStepperModule(
                    label: "PULSES k",
                    valueText: "\(facade.forgePulses)",
                    normalizedFill: Double(facade.forgePulses) / 12.0,
                    decrementID: "microtonal.pulsesMinus",
                    incrementID: "microtonal.pulsesPlus",
                    palette: palette,
                    onDecrement: {
                        facade.updateForgeParameters(pulses: max(2, facade.forgePulses - 1))
                    },
                    onIncrement: {
                        let cap = min(12, facade.forgeSteps)
                        if facade.forgePulses >= facade.forgeSteps && facade.forgeSteps < 16 {
                            facade.updateForgeParameters(pulses: min(12, facade.forgePulses + 1), steps: facade.forgeSteps + 1)
                        } else {
                            facade.updateForgeParameters(pulses: min(cap, facade.forgePulses + 1))
                        }
                    }
                )

                forgeStepperModule(
                    label: "STEPS n",
                    valueText: "\(facade.forgeSteps)",
                    normalizedFill: Double(facade.forgeSteps) / 16.0,
                    decrementID: "microtonal.stepsMinus",
                    incrementID: "microtonal.stepsPlus",
                    palette: palette,
                    onDecrement: {
                        facade.updateForgeParameters(steps: max(3, facade.forgeSteps - 1))
                    },
                    onIncrement: {
                        facade.updateForgeParameters(steps: min(16, facade.forgeSteps + 1))
                    }
                )

                forgeStepperModule(
                    label: "STAR",
                    valueText: String(format: "%.0f%%", facade.forgeStarIndentation * 100.0),
                    normalizedFill: facade.forgeStarIndentation / 0.42,
                    decrementID: "microtonal.starMinus",
                    incrementID: "microtonal.starPlus",
                    palette: palette,
                    onDecrement: {
                        facade.updateForgeParameters(starIndentation: max(0.0, facade.forgeStarIndentation - 0.07))
                    },
                    onIncrement: {
                        facade.updateForgeParameters(starIndentation: min(0.42, facade.forgeStarIndentation + 0.07))
                    }
                )
            }

            // 10 套世界传统打击乐与钟表擒纵欧几里得项链无裁切双行栅格（全平台统一 3 列 × 2 行分页，杜绝文字截断）
            LazyVGrid(columns: chipColumns, spacing: isCompactViewport ? 4 : 5) {
                ForEach(displayedArchetypes) { item in
                    let isMatched = (facade.forgePulses == item.pulses && facade.forgeSteps == item.steps)
                    Button {
                        facade.applyCuratedNecklace(item)
                    } label: {
                        Text(conciseArchetypeLabel(for: item))
                            .font(PolyLayoutTokens.telemetryReadoutFont(size: 9.8, weight: .semibold))
                            .foregroundStyle(
                                isMatched ? palette.onBrassInk.swiftUIColor : palette.inkPrimary.swiftUIColor
                            )
                            .lineLimit(1)
                            .minimumScaleFactor(0.72)
                            .padding(.horizontal, 5)
                            .frame(maxWidth: .infinity, minHeight: PolyLayoutTokens.minimumHitTargetDimension)
                            .horologicalChipSurface(isSelected: isMatched, cornerRadius: 9)
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("microtonal.archetype.\(item.id)")
                }
            }

            // 目标转子选择 R1..R5 与一键可撤销异形谐振腔注入动作条（单行自适应排布，绝不溢出裁切）
            HorologyFlowLayout(horizontalSpacing: 4, verticalSpacing: 6) {
                ForEach(RotorInjectionSlot.allCases) { slot in
                    let isTarget = (facade.targetInjectionRotor == slot)
                    let hasCustom = (facade.injectedRotorSpecs[slot] != nil)
                    Button {
                        facade.targetInjectionRotor = slot
                    } label: {
                        Text(slot.shortLabel)
                            .font(PolyLayoutTokens.telemetryReadoutFont(size: 11.0, weight: .bold))
                            .foregroundStyle(
                                isTarget
                                    ? palette.onBrassInk.swiftUIColor
                                    : (hasCustom ? palette.accentCeladonPhosphor.swiftUIColor : palette.inkPrimary.swiftUIColor)
                            )
                            .frame(
                                minWidth: PolyLayoutTokens.minimumHitTargetDimension,
                                minHeight: PolyLayoutTokens.minimumHitTargetDimension
                            )
                            .horologicalChipSurface(isSelected: isTarget, cornerRadius: 9)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Target \(slot.fullTitle)")
                    .accessibilityIdentifier("microtonal.targetRotor.\(slot.rawValue)")
                }

                Button {
                    do {
                        try facade.injectForgedCavityIntoRotor()
                    } catch {
                        // 满环瞬态由协调器统一提示
                    }
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "arrow.down.forward.and.arrow.up.backward.circle.fill")
                            .font(.system(size: 12.0, weight: .semibold))
                        Text(isCompactViewport ? "Inject" : "Inject \(facade.targetInjectionRotor.shortLabel)")
                            .font(PolyLayoutTokens.controlLabelFont(size: 11.2, weight: .semibold))
                            .lineLimit(1)
                            .minimumScaleFactor(0.80)
                    }
                    .foregroundStyle(palette.onBrassInk.swiftUIColor)
                    .padding(.horizontal, isCompactViewport ? 8 : 11)
                    .frame(minHeight: PolyLayoutTokens.minimumHitTargetDimension)
                    .horologicalChipSurface(isSelected: true, cornerRadius: 10)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Inject into \(facade.targetInjectionRotor.fullTitle)")
                .accessibilityIdentifier("microtonal.injectRotorButton")
            }

            HStack {
                Text(facade.lastForgeStatusReadout)
                    .font(PolyLayoutTokens.telemetryReadoutFont(size: 10.0, weight: .semibold))
                    .foregroundStyle(palette.accentCeladonPhosphor.swiftUIColor)
                    .lineLimit(1)
                Spacer()
                Text(String(format: "AREA %.2f · MFP %.2f", bp.enclosedArea, bp.billiardMeanFreePath))
                    .font(PolyLayoutTokens.telemetryReadoutFont(size: 10.0, weight: .semibold))
                    .foregroundStyle(palette.inkPrimary.swiftUIColor.opacity(0.84))
                    .lineLimit(1)
            }
        }
        .horologicalBezel(
            isElevatedCard: false,
            cornerRadius: PolyLayoutTokens.instrumentBezelCornerRadius,
            innerPadding: isCompactViewport ? 6 : 10
        )
        .onChange(of: facade.forgePulses) { _, _ in
            syncArchetypePageToActiveNecklace()
        }
        .onChange(of: facade.forgeSteps) { _, _ in
            syncArchetypePageToActiveNecklace()
        }
    }

    private func syncArchetypePageToActiveNecklace() {
        if let matchIdx = EuclideanCavityForgeEngine.curatedArchetypes.firstIndex(where: {
            $0.pulses == facade.forgePulses && $0.steps == facade.forgeSteps
        }) {
            let page = matchIdx / 6
            if archetypePage != page {
                archetypePage = page
            }
        }
    }

    private func conciseArchetypeLabel(for item: EuclideanNecklaceArchetype) -> String {
        switch item.id {
        case "euc-2-5-bipolar-aksak": return "E(2,5) Lens"
        case "euc-3-8-cuban-tresillo": return "E(3,8) Tresillo"
        case "euc-4-9-balkan-aksak": return "E(4,9) Aksak"
        case "euc-5-8-cinquillo-star": return "E(5,8) Cinquillo"
        case "euc-5-12-arabian-aghar": return "E(5,12) Samai"
        case "euc-5-16-bossa-clave": return "E(5,16) Clave"
        case "euc-7-12-west-african-bell": return "E(7,12) Bell"
        case "euc-7-16-samba-heptagon": return "E(7,16) Samba"
        case "euc-9-16-central-african": return "E(9,16) Ngbaka"
        case "euc-11-16-chronometer-crown": return "E(11,16) Crown"
        default: return item.englishTitle
        }
    }

    private func forgeStepperModule(
        label: String,
        valueText: String,
        normalizedFill: Double,
        decrementID: String,
        incrementID: String,
        palette: PolyThemePalette,
        onDecrement: @escaping () -> Void,
        onIncrement: @escaping () -> Void
    ) -> some View {
        let clampedFill = min(max(normalizedFill, 0.05), 1.0)
        return VStack(spacing: 4) {
            HStack(spacing: 3) {
                Text(label)
                    .font(PolyLayoutTokens.telemetryReadoutFont(size: 9.0, weight: .bold))
                    .foregroundStyle(palette.inkSecondary.swiftUIColor)
                Spacer(minLength: 2)
                Text(valueText)
                    .font(PolyLayoutTokens.telemetryReadoutFont(size: 10.0, weight: .bold))
                    .foregroundStyle(palette.accentTourbillonBrass.swiftUIColor)
                    .monospacedDigit()
                    .padding(.horizontal, 5)
                    .padding(.vertical, 1.5)
                    .background(Capsule(style: .continuous).fill(palette.cardElevated.swiftUIColor))
                    .overlay(
                        Capsule(style: .continuous)
                            .stroke(palette.bezelHairline.swiftUIColor.opacity(0.75), lineWidth: 0.7)
                    )
            }
            .lineLimit(1)

            GeometryReader { barGeo in
                ZStack(alignment: .leading) {
                    Capsule(style: .continuous)
                        .fill(palette.subtleGridLine.swiftUIColor)
                    Capsule(style: .continuous)
                        .fill(palette.accentTourbillonBrass.swiftUIColor)
                        .frame(width: max(4.0, barGeo.size.width * CGFloat(clampedFill)))
                }
            }
            .frame(height: 3.5)

            HStack(spacing: 3) {
                Button(action: onDecrement) {
                    Image(systemName: "minus")
                        .font(.system(size: 11.0, weight: .bold))
                        .foregroundStyle(palette.inkPrimary.swiftUIColor)
                        .frame(
                            maxWidth: .infinity,
                            minHeight: PolyLayoutTokens.minimumHitTargetDimension
                        )
                        .horologicalChipSurface(isSelected: false, cornerRadius: 8)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Decrease \(label)")
                .accessibilityIdentifier(decrementID)

                Button(action: onIncrement) {
                    Image(systemName: "plus")
                        .font(.system(size: 11.0, weight: .bold))
                        .foregroundStyle(palette.accentTourbillonBrass.swiftUIColor)
                        .frame(
                            maxWidth: .infinity,
                            minHeight: PolyLayoutTokens.minimumHitTargetDimension
                        )
                        .horologicalChipSurface(isSelected: false, cornerRadius: 8)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Increase \(label)")
                .accessibilityIdentifier(incrementID)
            }
        }
        .frame(maxWidth: .infinity)
    }

    private func drawEuclideanForgeReticle(
        context: inout GraphicsContext,
        size: CGSize,
        blueprint: EuclideanCavityBlueprint,
        palette: PolyThemePalette
    ) {
        let cx = size.width * 0.5
        let cy = size.height * 0.5
        let maxR = max(24.0, min(size.width, size.height) * 0.42)
        let ringRect = CGRect(x: cx - maxR, y: cy - maxR, width: maxR * 2.0, height: maxR * 2.0)

        // 1. 绘制外周等分相位刻度基准环与 n 个步进宝石销钉
        context.stroke(
            Path(ellipseIn: ringRect),
            with: .color(palette.subtleGridLine.swiftUIColor),
            style: StrokeStyle(lineWidth: 1.1, dash: [4, 4])
        )

        let stepCount = max(3, blueprint.stepPulseMask.count)
        for idx in 0..<stepCount {
            let angle = (Double(idx) / Double(stepCount)) * 2.0 * Double.pi
            let px = cx + CGFloat(Foundation.cos(angle)) * maxR
            let py = cy + CGFloat(Foundation.sin(angle)) * maxR
            let isPulse = blueprint.stepPulseMask[idx]
            let pinRadius: CGFloat = isPulse ? 4.8 : 2.6
            let pinRect = CGRect(x: px - pinRadius, y: py - pinRadius, width: pinRadius * 2.0, height: pinRadius * 2.0)

            if isPulse {
                context.fill(Path(ellipseIn: pinRect), with: .color(palette.accentTourbillonBrass.swiftUIColor))
            } else {
                context.stroke(Path(ellipseIn: pinRect), with: .color(palette.bezelHairline.swiftUIColor), lineWidth: 1.2)
            }
        }

        // 2. 绘制预计算闭合无自交异形/星形多边形腔壁与单位外法线矢量 (n_hat)
        let verts = blueprint.vertices
        guard verts.count >= 3 else { return }

        let scale = maxR / 0.84
        var polyPath = Path()
        for (i, pt) in verts.enumerated() {
            let sx = cx + pt.x * scale
            let sy = cy + pt.y * scale
            if i == 0 {
                polyPath.move(to: CGPoint(x: sx, y: sy))
            } else {
                polyPath.addLine(to: CGPoint(x: sx, y: sy))
            }
        }
        polyPath.closeSubpath()

        context.fill(
            polyPath,
            with: .color(palette.accentTourbillonBrass.swiftUIColor.opacity(0.14))
        )
        context.stroke(
            polyPath,
            with: .color(palette.accentTourbillonBrass.swiftUIColor),
            style: StrokeStyle(lineWidth: 2.2, lineJoin: .round)
        )

        // 绘制每条腔壁中点处的单位外法线短针
        var normalNeedles = Path()
        let normalLen: CGFloat = 11.0
        for i in 0..<min(verts.count, blueprint.outwardUnitNormals.count) {
            let v0 = verts[i]
            let v1 = verts[(i + 1) % verts.count]
            let midX = cx + (v0.x + v1.x) * 0.5 * scale
            let midY = cy + (v0.y + v1.y) * 0.5 * scale
            let nVec = blueprint.outwardUnitNormals[i]
            normalNeedles.move(to: CGPoint(x: midX, y: midY))
            normalNeedles.addLine(
                to: CGPoint(x: midX + nVec.dx * normalLen, y: midY + nVec.dy * normalLen)
            )
        }
        context.stroke(
            normalNeedles,
            with: .color(palette.accentCeladonPhosphor.swiftUIColor),
            style: StrokeStyle(lineWidth: 1.4, lineCap: .round)
        )
    }
}
