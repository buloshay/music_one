import SwiftUI

/// 【职责说明】：渲染支持 `1 / 2 / 4 / 8 Bars` 超高速离线并轨与实时小节量化内录的无缝循环磁带工作台（`SeamlessTapeLooperDeckView`），展示左右双声道波形包络、分转子 Format-1 MIDI 音符卷帘、`< 1e-4` 过零衔接误差读数及系统原生分享抽屉（`ShareLink`）。
/// 【设计模式】：受保护状态机驱动的母带传输与双声道示波器视图（Guarded Tape Transport & Dual-Channel Mastering Deck）。
/// 【设计原则】：遵循单一职责原则（SRP）与首屏零遮挡铁律，主导出 CTA 按钮位于首屏显眼位置且热区不低于 `44×44pt`，绝不被底部凸轮导航轨遮挡。
public struct SeamlessTapeLooperDeckView: View {
    @Environment(\.polyThemeFactory) private var themeFactory
    @Bindable private var facade: SoundboxLooperFacade
    private let isCompactViewport: Bool

    /// 【业务意图】：绑定空间声学与磁带门面构造无缝循环磁带导出台。
    /// 【边界条件】：自动按视口紧凑度适配双声道波形窗高度，保证首屏完整露出主导出 CTA。
    /// 【副作用说明】：纯视图构造。
    public init(facade: SoundboxLooperFacade, isCompactViewport: Bool) {
        self.facade = facade
        self.isCompactViewport = isCompactViewport
    }

    /// 渲染磁带状态遥测栏、1/2/4/8 小节与位深选择行、离线/实时主导出 CTA 按钮、双声道波形与系统分享链接
    public var body: some View {
        let palette = themeFactory.palette
        let stage = facade.tapeStateMachine.currentStage

        VStack(spacing: 7) {
            HStack(spacing: 6) {
                HStack(spacing: 4) {
                    Circle()
                        .fill(
                            stage == .liveRecording
                                ? palette.accentCopperHarmonic.swiftUIColor
                                : palette.accentCeladonPhosphor.swiftUIColor
                        )
                        .frame(width: 7, height: 7)
                    Text(stage == .idleReady ? "STANDBY" : stage.englishDisplayTitle.uppercased())
                        .font(PolyLayoutTokens.telemetryReadoutFont(size: 10.5, weight: .bold))
                        .foregroundStyle(palette.inkPrimary.swiftUIColor)
                        .lineLimit(1)
                }

                Spacer(minLength: 4)

                Text(facade.tapeStatusReadout)
                    .font(PolyLayoutTokens.telemetryReadoutFont(size: 10.0, weight: .semibold))
                    .foregroundStyle(
                        facade.tapeStatusReadout.hasPrefix("ERR")
                            ? palette.accentCopperHarmonic.swiftUIColor
                            : palette.accentCeladonPhosphor.swiftUIColor
                    )
                    .lineLimit(1)
                    .minimumScaleFactor(0.82)
                    .horologicalTelemetryPill(horizontalPadding: 8, verticalPadding: 4)
                    .accessibilityIdentifier("soundbox.tapeStatusBadge")
            }

            // 1 / 2 / 4 / 8 Bars 小节跨度拨片 + 位深循环切换拨片（全部热区 >= 44×44pt）
            HStack(spacing: 5) {
                ForEach(TapeLoopBarSpan.allCases) { span in
                    let isSelected = (facade.selectedLoopBarSpan == span)
                    Button {
                        facade.selectedLoopBarSpan = span
                    } label: {
                        Text(span.buttonTitle)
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
                    .accessibilityIdentifier("soundbox.barSpan.\(span.rawValue)")
                }

                Button {
                    let allDepths = WavExportBitDepth.allCases
                    if let idx = allDepths.firstIndex(of: facade.selectedBitDepth) {
                        facade.selectedBitDepth = allDepths[(idx + 1) % allDepths.count]
                    }
                } label: {
                    Text(bitDepthCompactBadge(facade.selectedBitDepth))
                        .font(PolyLayoutTokens.telemetryReadoutFont(size: 10.0, weight: .bold))
                        .foregroundStyle(palette.accentTourbillonBrass.swiftUIColor)
                        .padding(.horizontal, 8)
                        .frame(minHeight: PolyLayoutTokens.minimumHitTargetDimension)
                        .horologicalChipSurface(isSelected: false, cornerRadius: 9)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Cycle WAV Bit Depth")
                .accessibilityIdentifier("soundbox.bitDepthCycleButton")
            }

            // 主磁带导出 CTA（< 1s 离线超高速导出 WAV + Format-1 MIDI）+ 实时小节走带内录按钮
            HStack(spacing: 6) {
                Button {
                    do {
                        _ = try facade.bounceSeamlessLoopOffline()
                    } catch {
                        facade.reportTapeDeckError(error)
                    }
                } label: {
                    HStack(spacing: 5) {
                        Image(systemName: "waveform.badge.plus")
                            .font(.system(size: 13.0, weight: .bold))
                        Text("Bounce \(facade.selectedLoopBarSpan.rawValue)-Bar WAV + MIDI")
                            .font(PolyLayoutTokens.controlLabelFont(size: 12.0, weight: .semibold))
                            .lineLimit(1)
                            .minimumScaleFactor(0.85)
                    }
                    .foregroundStyle(palette.onBrassInk.swiftUIColor)
                    .padding(.horizontal, 12)
                    .frame(
                        maxWidth: .infinity,
                        minHeight: PolyLayoutTokens.minimumHitTargetDimension
                    )
                    .horologicalChipSurface(isSelected: true, cornerRadius: 10)
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("soundbox.bounceLoopPrimaryButton")

                Button {
                    do {
                        try facade.toggleOrCompleteLiveLoopCapture()
                    } catch {
                        facade.reportTapeDeckError(error)
                    }
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: stage == .liveRecording ? "stop.circle.fill" : "record.circle")
                            .font(.system(size: 12.5, weight: .bold))
                        Text(stage == .liveRecording ? "Seal Loop" : "Live Rec")
                            .font(PolyLayoutTokens.controlLabelFont(size: 11.5, weight: .semibold))
                            .lineLimit(1)
                    }
                    .foregroundStyle(
                        stage == .liveRecording
                            ? palette.accentCopperHarmonic.swiftUIColor
                            : palette.inkPrimary.swiftUIColor
                    )
                    .padding(.horizontal, 10)
                    .frame(minHeight: PolyLayoutTokens.minimumHitTargetDimension)
                    .horologicalChipSurface(isSelected: false, cornerRadius: 10)
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("soundbox.liveCaptureButton")
            }

            // 双声道（L 上半轴黄铜 / R 下半轴青瓷）母带波形包络与分轨 MIDI 卷帘预览窗（零文字遮挡波形中心线）
            VStack(spacing: 4) {
                HStack(spacing: 6) {
                    Text("STEREO MASTER · L:WAV / R:MIDI")
                        .font(PolyLayoutTokens.telemetryReadoutFont(size: 8.8, weight: .bold))
                        .foregroundStyle(palette.inkSecondary.swiftUIColor)
                        .lineLimit(1)
                    Spacer(minLength: 4)
                    Text("\(facade.selectedLoopBarSpan.rawValue)-BAR SEAM <1e-4")
                        .font(PolyLayoutTokens.telemetryReadoutFont(size: 9.0, weight: .bold))
                        .foregroundStyle(palette.accentTourbillonBrass.swiftUIColor)
                        .lineLimit(1)
                        .horologicalTelemetryPill(horizontalPadding: 7, verticalPadding: 2)
                }

                Canvas { context, size in
                    drawStereoWaveformAndMidiTimeline(
                        context: &context,
                        size: size,
                        package: facade.latestMasterPackage,
                        palette: palette
                    )
                }
                .frame(height: facade.latestMasterPackage == nil ? (isCompactViewport ? 60 : 88) : (isCompactViewport ? 72 : 104))
                .horologicalChipSurface(
                    isSelected: true,
                    activeFill: palette.chassisVoid,
                    activeStroke: palette.bezelHairline,
                    cornerRadius: 10
                )
                .accessibilityIdentifier("soundbox.stereoWaveformCanvas")
            }

            if let pkg = facade.latestMasterPackage {
                HStack(spacing: 6) {
                    Text(
                        String(
                            format: "SEAM L %.5f / R %.5f · %d TRK MIDI (%d NOTES)",
                            pkg.wavMasteringAudit.seamBoundaryJumpLeft,
                            pkg.wavMasteringAudit.seamBoundaryJumpRight,
                            pkg.bounceArtifact.midiVerification.trackCount,
                            pkg.bounceArtifact.midiVerification.totalNoteOnCount
                        )
                    )
                    .font(PolyLayoutTokens.telemetryReadoutFont(size: 9.6, weight: .semibold))
                    .foregroundStyle(palette.inkSecondary.swiftUIColor)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                    .accessibilityIdentifier("soundbox.seamAuditReadout")

                    Spacer(minLength: 4)

                    ShareLink(
                        items: [pkg.exportedWavFileURL, pkg.exportedMidiFileURL],
                        subject: Text("PolyBox Seamless Loop Master"),
                        message: Text("Zero-crossing seamless stereo WAV and multi-track Format-1 MIDI loop.")
                    ) {
                        HStack(spacing: 4) {
                            Image(systemName: "square.and.arrow.up")
                                .font(.system(size: 11.5, weight: .semibold))
                            Text("Share")
                                .font(PolyLayoutTokens.controlLabelFont(size: 11.5, weight: .semibold))
                                .lineLimit(1)
                        }
                        .foregroundStyle(palette.accentCeladonPhosphor.swiftUIColor)
                        .padding(.horizontal, 10)
                        .frame(minHeight: PolyLayoutTokens.minimumHitTargetDimension)
                        .horologicalChipSurface(isSelected: false, cornerRadius: 9)
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("soundbox.shareLoopButton")
                }
            }
        }
        .horologicalBezel(
            isElevatedCard: false,
            cornerRadius: PolyLayoutTokens.instrumentBezelCornerRadius,
            innerPadding: 10
        )
    }

    private func bitDepthCompactBadge(_ depth: WavExportBitDepth) -> String {
        switch depth {
        case .pcm16BitInt: return "16-BIT"
        case .pcm24BitInt: return "24-BIT"
        case .ieee32BitFloat: return "32-FLT"
        }
    }

    /// 预计算的 48 槽对称待机谐波包络幅值表（两端与中点自然收敛过零，供待机态磁带窗零开销绘制）
    private static let standbyEnvelopeAmplitudes: [CGFloat] = [
        0.05, 0.12, 0.22, 0.34, 0.48, 0.62, 0.54, 0.70,
        0.82, 0.72, 0.56, 0.42, 0.30, 0.18, 0.26, 0.44,
        0.64, 0.78, 0.66, 0.48, 0.32, 0.18, 0.10, 0.04,
        0.04, 0.10, 0.20, 0.34, 0.50, 0.68, 0.80, 0.74,
        0.58, 0.44, 0.30, 0.20, 0.28, 0.46, 0.64, 0.72,
        0.58, 0.42, 0.30, 0.20, 0.14, 0.10, 0.07, 0.04
    ]

    private func drawStereoWaveformAndMidiTimeline(
        context: inout GraphicsContext,
        size: CGSize,
        package: CompletedTapeMasterPackage?,
        palette: PolyThemePalette
    ) {
        let midY = size.height * 0.5
        let padX: CGFloat = 10.0
        let usableW = max(32.0, size.width - padX * 2.0)
        let halfAmpH = max(14.0, size.height * 0.40)

        var zeroLine = Path()
        zeroLine.move(to: CGPoint(x: padX, y: midY))
        zeroLine.addLine(to: CGPoint(x: padX + usableW, y: midY))
        context.stroke(zeroLine, with: .color(palette.subtleGridLine.swiftUIColor), lineWidth: 0.9)

        guard let pkg = package else {
            // 在未导出前绘制精密双声道母带校准标尺、对称环境谐波预览包络与中心过零点垂直标尺线
            let railOffset = halfAmpH * 0.56
            var rails = Path()
            for railY in [midY - railOffset, midY + railOffset] {
                rails.move(to: CGPoint(x: padX, y: railY))
                rails.addLine(to: CGPoint(x: padX + usableW, y: railY))
            }
            context.stroke(
                rails,
                with: .color(palette.subtleGridLine.swiftUIColor),
                style: StrokeStyle(lineWidth: 0.7, dash: [3, 3])
            )

            // 绘制对称双声道环境谐波预览波形（L 轨黄铜色上半轴 / R 轨青瓷色下半轴）
            let previewBars = Self.standbyEnvelopeAmplitudes
            let barCount = previewBars.count
            let slotW = usableW / CGFloat(barCount)
            let barW = max(1.6, slotW * 0.58)
            let standbyMaxAmp = halfAmpH * 0.86

            var crestL = Path()
            var crestR = Path()
            for idx in 0..<barCount {
                let ampL = previewBars[idx] * standbyMaxAmp
                let ampR = previewBars[(idx + 4) % barCount] * standbyMaxAmp
                let bx = padX + CGFloat(idx) * slotW + (slotW - barW) * 0.5
                let centerX = bx + barW * 0.5

                let rectL = CGRect(x: bx, y: midY - ampL, width: barW, height: max(1.0, ampL))
                let rectR = CGRect(x: bx, y: midY, width: barW, height: max(1.0, ampR))
                context.fill(
                    Path(roundedRect: rectL, cornerRadius: 0.9),
                    with: .color(palette.accentTourbillonBrass.swiftUIColor.opacity(0.42))
                )
                context.fill(
                    Path(roundedRect: rectR, cornerRadius: 0.9),
                    with: .color(palette.accentCeladonPhosphor.swiftUIColor.opacity(0.38))
                )

                let ptL = CGPoint(x: centerX, y: midY - ampL)
                let ptR = CGPoint(x: centerX, y: midY + ampR)
                if idx == 0 {
                    crestL.move(to: ptL)
                    crestR.move(to: ptR)
                } else {
                    crestL.addLine(to: ptL)
                    crestR.addLine(to: ptR)
                }
            }
            context.stroke(crestL, with: .color(palette.accentTourbillonBrass.swiftUIColor.opacity(0.68)), lineWidth: 0.9)
            context.stroke(crestR, with: .color(palette.accentCeladonPhosphor.swiftUIColor.opacity(0.62)), lineWidth: 0.9)

            let barTotal = max(1, facade.selectedLoopBarSpan.rawValue)
            var barGrid = Path()
            for idx in 1..<barTotal {
                let bx = padX + (CGFloat(idx) / CGFloat(barTotal)) * usableW
                barGrid.move(to: CGPoint(x: bx, y: 6.0))
                barGrid.addLine(to: CGPoint(x: bx, y: size.height - 6.0))
            }
            context.stroke(
                barGrid,
                with: .color(palette.bezelHairline.swiftUIColor.opacity(0.70)),
                style: StrokeStyle(lineWidth: 0.8, dash: [2, 3])
            )

            // 绘制中心过零点垂直标尺线（ZERO-CROSS）与上下游标圆点
            let centerX = padX + usableW * 0.5
            var zeroCrossAxis = Path()
            zeroCrossAxis.move(to: CGPoint(x: centerX, y: 4.0))
            zeroCrossAxis.addLine(to: CGPoint(x: centerX, y: size.height - 4.0))
            context.stroke(
                zeroCrossAxis,
                with: .color(palette.accentCopperHarmonic.swiftUIColor.opacity(0.78)),
                lineWidth: 1.15
            )
            let topTick = CGRect(x: centerX - 2.2, y: 3.0, width: 4.4, height: 4.4)
            let botTick = CGRect(x: centerX - 2.2, y: size.height - 7.4, width: 4.4, height: 4.4)
            context.fill(Path(ellipseIn: topTick), with: .color(palette.accentCopperHarmonic.swiftUIColor))
            context.fill(Path(ellipseIn: botTick), with: .color(palette.accentCopperHarmonic.swiftUIColor))

            return
        }

        let leftBars = pkg.wavMasteringAudit.leftChannelEnvelopeBars
        let rightBars = pkg.wavMasteringAudit.rightChannelEnvelopeBars
        let barCount = min(leftBars.count, rightBars.count)
        let peakNorm = max(0.05, pkg.wavMasteringAudit.peakAmplitude)

        if barCount > 0 {
            let slotW = usableW / CGFloat(barCount)
            let barW = max(1.8, slotW * 0.66)

            for idx in 0..<barCount {
                let bx = padX + CGFloat(idx) * slotW + (slotW - barW) * 0.5
                let normL = CGFloat(min(1.0, leftBars[idx] / peakNorm)) * halfAmpH
                let normR = CGFloat(min(1.0, rightBars[idx] / peakNorm)) * halfAmpH

                let rectL = CGRect(x: bx, y: midY - normL, width: barW, height: max(1.2, normL))
                let rectR = CGRect(x: bx, y: midY, width: barW, height: max(1.2, normR))

                context.fill(Path(roundedRect: rectL, cornerRadius: 1.0), with: .color(palette.accentTourbillonBrass.swiftUIColor))
                context.fill(Path(roundedRect: rectR, cornerRadius: 1.0), with: .color(palette.accentCeladonPhosphor.swiftUIColor.opacity(0.85)))
            }
        }

        // 在中心轴叠加按转子分轨的 Format-1 MIDI 音符打击时间点标记
        let totalTicks = max(1, pkg.bounceArtifact.barCount * 4 * pkg.bounceArtifact.midiVerification.ticksPerQuarterNote)
        for span in pkg.previewMidiSpans {
            let nx = CGFloat(min(max(Double(span.startTick) / Double(totalTicks), 0.0), 1.0))
            let px = padX + nx * usableW
            let laneOffset = CGFloat((span.trackIndex % 5) - 2) * 4.5
            let dotRect = CGRect(x: px - 1.6, y: midY + laneOffset - 1.6, width: 3.2, height: 3.2)
            context.fill(Path(ellipseIn: dotRect), with: .color(palette.accentCopperHarmonic.swiftUIColor))
        }
    }
}
