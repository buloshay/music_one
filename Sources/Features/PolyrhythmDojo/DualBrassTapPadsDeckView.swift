import SwiftUI

/// 【职责说明】：聚合渲染道场首屏核心交互控制台：受保护五阶训练状态机进度条（`Preview -> Synchronize -> GapAudiation -> PhaseAudit -> Calibrated`）、四档课前把握度投注胶囊（`25% / 50% / 75% / 95%`）、左右手双黄铜压感触觉敲击靶垫及主阶段推进 CTA 按钮。
/// 【设计模式】：首屏零遮挡精密打击控制台视图（Above-the-Fold Dual Brass Tap Deck View）。
/// 【设计原则】：遵循单一职责原则（SRP）与 Apple HIG 触控铁律，所有投注胶囊、敲击靶垫与主按钮热区严格不低于 `44×44pt`，紧凑排版确保 `iPhone 17`（`393pt`）竖屏首屏 100% 可视无裁切。
public struct DualBrassTapPadsDeckView: View {
    @Environment(\.polyThemeFactory) private var themeFactory
    private let facade: PolyrhythmDojoFacade
    private let isCompact: Bool

    /// 【业务意图】：绑定道场门面构造五阶进度条、把握度投注条与左右手双敲击靶垫面板。
    /// 【边界条件】：紧凑视口下自动采用精炼行距以严守首屏折叠线预算。
    /// 【副作用说明】：纯视图构造。
    public init(facade: PolyrhythmDojoFacade, isCompact: Bool) {
        self.facade = facade
        self.isCompact = isCompact
    }

    /// 预计算的 12 刻度钟表径向单位向量表（0° 起每 30° 顺时针排列，供敲击靶垫零三角函数绘制游标刻度）
    private static let twelveClockTickVectors: [CGVector] = [
        CGVector(dx: 0.0, dy: -1.0),
        CGVector(dx: 0.5, dy: -0.8660254),
        CGVector(dx: 0.8660254, dy: -0.5),
        CGVector(dx: 1.0, dy: 0.0),
        CGVector(dx: 0.8660254, dy: 0.5),
        CGVector(dx: 0.5, dy: 0.8660254),
        CGVector(dx: 0.0, dy: 1.0),
        CGVector(dx: -0.5, dy: 0.8660254),
        CGVector(dx: -0.8660254, dy: 0.5),
        CGVector(dx: -1.0, dy: 0.0),
        CGVector(dx: -0.8660254, dy: -0.5),
        CGVector(dx: -0.5, dy: -0.8660254)
    ]

    /// 渲染五阶指示条、四档元认知投注胶囊、左右手双黄铜压感敲击垫、iPad 相位网格条与五阶推进主操作栏
    public var body: some View {
        let palette = themeFactory.palette
        let activeStage = facade.activeDrillStage
        let spec = facade.activeCurriculum

        VStack(spacing: isCompact ? 5 : 9) {
            // 1. 受保护五阶内化训练进度指示轨
            fiveStageProgressStrip(activeStage: activeStage, palette: palette)

            // 2. 四档元认知把握度投注胶囊 (25% / 50% / 75% / 95%)
            confidenceBetCapsuleRow(palette: palette)

            // 3. 左右手双黄铜/青瓷压感触觉敲击靶垫（内嵌同心圆靶盘标线与 12 刻度钟表游标）
            HStack(spacing: 8) {
                brassPercussionTargetPad(
                    hand: .leftAnchor,
                    pulseDivision: spec.leftPulsesPerCycle,
                    accentToken: palette.accentTourbillonBrass,
                    pulseCount: facade.leftPadPulseCounter,
                    palette: palette,
                    identifier: "dojo.pad.left"
                )

                brassPercussionTargetPad(
                    hand: .rightCross,
                    pulseDivision: spec.rightPulsesPerCycle,
                    accentToken: palette.accentCeladonPhosphor,
                    pulseCount: facade.rightPadPulseCounter,
                    palette: palette,
                    identifier: "dojo.pad.right"
                )
            }

            // 3.5 非紧凑模式（iPad）下紧致整合复合拍点相位网格条，均衡左右双栏信息密度
            if !isCompact {
                polyrhythmPhasePulseMatrixStrip(spec: spec, palette: palette)
            }

            // 4. 五阶推进主操作 CTA 与重置按钮（严格位于首屏可视折叠线之内）
            HStack(spacing: 8) {
                Button {
                    facade.triggerPrimaryStageAction()
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: stageActionSymbol(for: activeStage))
                            .font(.system(size: 13.0, weight: .bold))
                        Text(facade.primaryStageButtonTitle)
                            .font(PolyLayoutTokens.controlLabelFont(size: 12.5, weight: .bold))
                            .lineLimit(1)
                            .minimumScaleFactor(0.85)
                    }
                    .foregroundStyle(palette.onBrassInk.swiftUIColor)
                    .frame(maxWidth: .infinity, minHeight: PolyLayoutTokens.minimumHitTargetDimension)
                    .horologicalChipSurface(isSelected: true, cornerRadius: 10)
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("dojo.primaryStageActionButton")

                Button {
                    facade.resetCurrentCurriculumDrill()
                } label: {
                    Image(systemName: "arrow.counterclockwise")
                        .font(.system(size: 13.0, weight: .bold))
                        .foregroundStyle(palette.inkSecondary.swiftUIColor)
                        .frame(
                            width: PolyLayoutTokens.minimumHitTargetDimension,
                            height: PolyLayoutTokens.minimumHitTargetDimension
                        )
                        .horologicalChipSurface(isSelected: false, cornerRadius: 10)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Reset Polyrhythm Drill")
                .accessibilityIdentifier("dojo.resetDrillButton")
            }
        }
        .horologicalBezel(
            isElevatedCard: true,
            cornerRadius: PolyLayoutTokens.instrumentBezelCornerRadius,
            innerPadding: isCompact ? 8 : 10
        )
    }

    private func polyrhythmPhasePulseMatrixStrip(
        spec: PolyrhythmRatioCurriculumSpec,
        palette: PolyThemePalette
    ) -> some View {
        let leftN = max(1, spec.leftPulsesPerCycle)
        let rightN = max(1, spec.rightPulsesPerCycle)

        return VStack(spacing: 4) {
            HStack(spacing: 6) {
                Text("PHASE PULSE GRID · \(spec.ratioCode)")
                    .font(PolyLayoutTokens.telemetryReadoutFont(size: 9.5, weight: .bold))
                    .foregroundStyle(palette.inkPrimary.swiftUIColor.opacity(0.82))
                Spacer(minLength: 4)
                Text("L×\(leftN) BRASS · R×\(rightN) CELADON")
                    .font(PolyLayoutTokens.telemetryReadoutFont(size: 9.2, weight: .semibold))
                    .foregroundStyle(palette.inkSecondary.swiftUIColor)
            }

            Canvas { ctx, size in
                let padX: CGFloat = 10.0
                let usableW = max(24.0, size.width - padX * 2.0)
                let topY = size.height * 0.30
                let botY = size.height * 0.72

                var tracks = Path()
                tracks.move(to: CGPoint(x: padX, y: topY))
                tracks.addLine(to: CGPoint(x: padX + usableW, y: topY))
                tracks.move(to: CGPoint(x: padX, y: botY))
                tracks.addLine(to: CGPoint(x: padX + usableW, y: botY))
                ctx.stroke(tracks, with: .color(palette.inkSecondary.swiftUIColor.opacity(0.28)), lineWidth: 0.9)

                // 绘制拍点 1 公共对齐参考竖线
                var lockLine = Path()
                lockLine.move(to: CGPoint(x: padX, y: 2.0))
                lockLine.addLine(to: CGPoint(x: padX, y: size.height - 2.0))
                ctx.stroke(lockLine, with: .color(palette.accentCopperHarmonic.swiftUIColor.opacity(0.75)), lineWidth: 1.2)

                for idx in 0..<leftN {
                    let frac = CGFloat(idx) / CGFloat(leftN)
                    let px = padX + frac * usableW
                    let r: CGFloat = idx == 0 ? 4.2 : 3.2
                    let dot = CGRect(x: px - r, y: topY - r, width: r * 2.0, height: r * 2.0)
                    ctx.fill(Path(ellipseIn: dot), with: .color(palette.accentTourbillonBrass.swiftUIColor))
                }

                for idx in 0..<rightN {
                    let frac = CGFloat(idx) / CGFloat(rightN)
                    let px = padX + frac * usableW
                    let r: CGFloat = idx == 0 ? 4.2 : 3.2
                    let dot = CGRect(x: px - r, y: botY - r, width: r * 2.0, height: r * 2.0)
                    ctx.fill(Path(ellipseIn: dot), with: .color(palette.accentCeladonPhosphor.swiftUIColor))
                }
            }
            .frame(height: 26)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .horologicalChipSurface(
            isSelected: false,
            inactiveIsPanelSurface: true,
            cornerRadius: 9
        )
    }

    private func fiveStageProgressStrip(
        activeStage: PolyrhythmDrillStage,
        palette: PolyThemePalette
    ) -> some View {
        let shortNames = ["1.PRE", "2.SYNC", "3.GAP", "4.ROSE", "5.FSRS"]
        let wideNames = ["1·LISTEN", "2·SYNC", "3·GAP", "4·AUDIT", "5·LOCK"]
        return HStack(spacing: 4) {
            ForEach(Array(PolyrhythmDrillStage.allCases.enumerated()), id: \.offset) { idx, stage in
                let isCurrent = (stage == activeStage)
                let isDone = (stage.ordinalStep < activeStage.ordinalStep)
                Text(isCompact ? shortNames[idx] : wideNames[idx])
                    .font(PolyLayoutTokens.telemetryReadoutFont(size: isCompact ? 9.5 : 9.8, weight: .bold))
                    .foregroundStyle(
                        isCurrent
                            ? palette.onBrassInk.swiftUIColor
                            : (isDone ? palette.accentCeladonPhosphor.swiftUIColor : palette.inkPrimary.swiftUIColor.opacity(0.78))
                    )
                    .lineLimit(1)
                    .minimumScaleFactor(0.80)
                    .frame(maxWidth: .infinity, minHeight: 28.0)
                    .horologicalChipSurface(
                        isSelected: isCurrent,
                        activeFill: palette.accentTourbillonBrass,
                        activeStroke: palette.accentTourbillonBrass,
                        inactiveIsPanelSurface: true,
                        cornerRadius: 7
                    )
                    .accessibilityIdentifier("dojo.stageBadge.\(stage.ordinalStep)")
            }
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("dojo.fiveStageProgressStrip")
    }

    private func confidenceBetCapsuleRow(palette: PolyThemePalette) -> some View {
        let currentBet = facade.drillStateMachine.activeConfidenceBet

        return HStack(spacing: 5) {
            Text("WAGER")
                .font(PolyLayoutTokens.telemetryReadoutFont(size: 9.8, weight: .bold))
                .foregroundStyle(palette.inkSecondary.swiftUIColor)
                .frame(width: 44, alignment: .leading)

            ForEach(MetacognitiveConfidenceBet.allCases) { bet in
                let isChosen = (currentBet == bet)
                Button {
                    facade.selectConfidenceBet(bet)
                } label: {
                    Text(bet.capsuleTitle)
                        .font(PolyLayoutTokens.telemetryReadoutFont(size: 11.5, weight: .bold))
                        .foregroundStyle(
                            isChosen ? palette.onBrassInk.swiftUIColor : palette.inkPrimary.swiftUIColor
                        )
                        .frame(
                            maxWidth: .infinity,
                            minHeight: PolyLayoutTokens.minimumHitTargetDimension
                        )
                        .horologicalChipSurface(
                            isSelected: isChosen,
                            activeFill: palette.accentCeladonPhosphor,
                            activeStroke: palette.accentCeladonPhosphor,
                            cornerRadius: 9
                        )
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Confidence Bet \(bet.capsuleTitle)")
                .accessibilityIdentifier("dojo.bet.\(bet.rawValue)")
            }
        }
    }

    private func brassPercussionTargetPad(
        hand: DualPadHandSide,
        pulseDivision: Int,
        accentToken: PolyRGBAColor,
        pulseCount: Int,
        palette: PolyThemePalette,
        identifier: String
    ) -> some View {
        let isDaylight = (palette.mode == .ceramicDaylight)
        return Button {
            facade.registerLivePadStrike(hand: hand, velocity: 0.88)
        } label: {
            ZStack {
                if isDaylight {
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .fill(
                            RadialGradient(
                                colors: [
                                    palette.cardElevated.swiftUIColor,
                                    palette.chassisVoid.swiftUIColor,
                                    accentToken.swiftUIColor.opacity(0.18)
                                ],
                                center: .center,
                                startRadius: 8,
                                endRadius: isCompact ? 82 : 112
                            )
                        )
                        .padding(3)
                } else {
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [
                                    palette.cardElevated.swiftUIColor,
                                    palette.panelSurface.swiftUIColor,
                                    accentToken.swiftUIColor.opacity(0.16)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .padding(3)
                }

                Canvas { ctx, size in
                    let center = CGPoint(x: size.width * 0.5, y: size.height * 0.5)
                    let minSide = min(size.width, size.height)
                    let outerR = max(18.0, minSide * 0.44)
                    let midR = outerR * 0.72
                    let innerR = outerR * 0.44

                    // 1. 同心圆靶盘标线（外实环 + 中虚环 + 内核准星环）
                    let outerRect = CGRect(x: center.x - outerR, y: center.y - outerR, width: outerR * 2.0, height: outerR * 2.0)
                    let midRect = CGRect(x: center.x - midR, y: center.y - midR, width: midR * 2.0, height: midR * 2.0)
                    let innerRect = CGRect(x: center.x - innerR, y: center.y - innerR, width: innerR * 2.0, height: innerR * 2.0)
                    ctx.stroke(
                        Path(ellipseIn: outerRect),
                        with: .color(accentToken.swiftUIColor.opacity(isDaylight ? 0.52 : 0.38)),
                        lineWidth: 1.15
                    )
                    ctx.stroke(
                        Path(ellipseIn: midRect),
                        with: .color(accentToken.swiftUIColor.opacity(isDaylight ? 0.34 : 0.24)),
                        style: StrokeStyle(lineWidth: 0.9, dash: [3, 3])
                    )
                    ctx.stroke(
                        Path(ellipseIn: innerRect),
                        with: .color(palette.inkSecondary.swiftUIColor.opacity(isDaylight ? 0.30 : 0.22)),
                        lineWidth: 0.8
                    )

                    // 2. 12 刻度径向钟表游标（3/6/9/12 主刻度加长加粗）
                    var majorTicks = Path()
                    var minorTicks = Path()
                    for (idx, vec) in Self.twelveClockTickVectors.enumerated() {
                        let isCardinal = (idx % 3 == 0)
                        let tickStartR = isCardinal ? (outerR - 6.0) : (outerR - 3.5)
                        let p0 = CGPoint(x: center.x + vec.dx * tickStartR, y: center.y + vec.dy * tickStartR)
                        let p1 = CGPoint(x: center.x + vec.dx * outerR, y: center.y + vec.dy * outerR)
                        if isCardinal {
                            majorTicks.move(to: p0)
                            majorTicks.addLine(to: p1)
                        } else {
                            minorTicks.move(to: p0)
                            minorTicks.addLine(to: p1)
                        }
                    }
                    ctx.stroke(majorTicks, with: .color(accentToken.swiftUIColor.opacity(isDaylight ? 0.72 : 0.62)), lineWidth: 1.35)
                    ctx.stroke(minorTicks, with: .color(accentToken.swiftUIColor.opacity(isDaylight ? 0.44 : 0.36)), lineWidth: 0.9)

                    // 3. 四角精密制表校准折角框
                    let inset: CGFloat = 7.0
                    let arm: CGFloat = 9.0
                    let strokeStyle = StrokeStyle(lineWidth: 1.4, lineCap: .round, lineJoin: .round)
                    var reticle = Path()
                    reticle.move(to: CGPoint(x: inset, y: inset + arm))
                    reticle.addLine(to: CGPoint(x: inset, y: inset))
                    reticle.addLine(to: CGPoint(x: inset + arm, y: inset))
                    reticle.move(to: CGPoint(x: size.width - inset - arm, y: inset))
                    reticle.addLine(to: CGPoint(x: size.width - inset, y: inset))
                    reticle.addLine(to: CGPoint(x: size.width - inset, y: inset + arm))
                    reticle.move(to: CGPoint(x: inset, y: size.height - inset - arm))
                    reticle.addLine(to: CGPoint(x: inset, y: size.height - inset))
                    reticle.addLine(to: CGPoint(x: inset + arm, y: size.height - inset))
                    reticle.move(to: CGPoint(x: size.width - inset - arm, y: size.height - inset))
                    reticle.addLine(to: CGPoint(x: size.width - inset, y: size.height - inset))
                    reticle.addLine(to: CGPoint(x: size.width - inset, y: size.height - inset - arm))
                    ctx.stroke(reticle, with: .color(accentToken.swiftUIColor.opacity(isDaylight ? 0.68 : 0.58)), style: strokeStyle)
                }
                .allowsHitTesting(false)

                VStack(spacing: 4) {
                    Text(hand == .leftAnchor ? "LEFT PAD" : "RIGHT PAD")
                        .font(PolyLayoutTokens.telemetryReadoutFont(size: 10.0, weight: .bold))
                        .foregroundStyle(accentToken.swiftUIColor)
                    Text("×\(pulseDivision) PULSE")
                        .font(PolyLayoutTokens.instrumentTitleFont(size: isCompact ? 16.0 : 18.5))
                        .foregroundStyle(palette.inkPrimary.swiftUIColor)
                    Text("STRIKES \(pulseCount)")
                        .font(PolyLayoutTokens.telemetryReadoutFont(size: 10.0, weight: .semibold))
                        .foregroundStyle(palette.inkSecondary.swiftUIColor)
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 8)
            }
            .frame(
                maxWidth: .infinity,
                minHeight: isCompact ? 86.0 : 112.0,
                maxHeight: isCompact ? 96.0 : 148.0
            )
            .contentShape(Rectangle())
            .horologicalChipSurface(
                isSelected: true,
                activeFill: isDaylight ? palette.cardElevated : palette.panelSurface,
                activeStroke: accentToken,
                cornerRadius: 12
            )
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(hand.padHeaderTitle) \(pulseDivision) Pulses")
        .accessibilityIdentifier(identifier)
    }

    private func stageActionSymbol(for stage: PolyrhythmDrillStage) -> String {
        switch stage {
        case .preview: return "play.fill"
        case .synchronize: return "metronome.fill"
        case .gapAudiation: return "speaker.slash.fill"
        case .phaseAudit: return "checkmark.seal.fill"
        case .calibrated: return "arrow.triangle.2.circlepath"
        }
    }
}
