import SwiftUI

/// 【职责说明】：提供 AUv3 8 槽位调制矩阵实时编辑、MIDI 2.0 UMP Q7.25 十六进制位域示波器与 Gauntlet 飞行记录仪帧时/音频负载监视面板。
/// 【设计模式】：实时调制与遥测诊断仪表盘视图（Modulation Matrix & Flight Recorder Deck）。
/// 【设计原则】：遵循单一职责原则（SRP），纯英文界面标签、零 `View.body` 物理运算、所有交互按钮满足 `>= 44×44pt`。
public struct ObservatoryTelemetryAndModulationDeckView: View {
    private let palette: PolyThemePalette
    private let isCompact: Bool

    @State private var lfoSpec: ModulationLfoSpec = ModulationLfoSpec(
        waveform: .balanceWheelCosine,
        rateHz: 1.6,
        isTempoSynced: false,
        slewSmoothingMs: 5.0
    )
    @State private var slots: [ModulationMatrixSlot] = AuV3ModulationMatrixAndLfoEngine.defaultHorologicalSlots
    @State private var lfoTrace64: [Double]
    @State private var umpSemitoneOffset: Double = 0.31831
    @State private var umpPacket: ExpressionMidi2UmpPacket64
    @State private var telemetrySamples: [FlightRecorderTelemetrySample]
    @State private var telemetrySummary: FlightRecorderDiagnosticSummary

    /// 构造调制矩阵与飞行记录仪监视面板并初始化确定性快照
    public init(palette: PolyThemePalette, isCompact: Bool) {
        self.palette = palette
        self.isCompact = isCompact
        let defaultSpec = ModulationLfoSpec(waveform: .balanceWheelCosine, rateHz: 1.6, isTempoSynced: false, slewSmoothingMs: 5.0)
        let samples = GauntletFlightRecorderAndLinearityBench.generateNominalBenchTelemetryTrace64()
        self._lfoTrace64 = State(initialValue: AuV3ModulationMatrixAndLfoEngine.sampleLfoTrace64(spec: defaultSpec))
        self._umpPacket = State(
            initialValue: Midi2UmpPerNoteExpressionEngine.encodePerNotePitchBendPacket(
                group: 0,
                channel: 0,
                noteNumber: 69,
                semitoneOffset: 0.31831
            )
        )
        self._telemetrySamples = State(initialValue: samples)
        self._telemetrySummary = State(initialValue: GauntletFlightRecorderAndLinearityBench.summarizeTelemetry(samples: samples))
    }

    /// 渲染飞行记录仪门禁仪表、LFO 波形示波器、8 槽位调制矩阵与 MIDI 2.0 UMP 位域检视器
    public var body: some View {
        let decodedUmp = Midi2UmpPerNoteExpressionEngine.decodePacket(umpPacket)
        let roundTripErrCents = abs((decodedUmp?.exactSemitoneOffset ?? 0.0) - umpSemitoneOffset) * 100.0

        VStack(alignment: .leading, spacing: 14) {
            // 顶部 4 格 Gauntlet 飞行记录仪发布门禁指标
            LazyVGrid(
                columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: isCompact ? 2 : 4),
                spacing: 8
            ) {
                ObservatoryTelemetryBadge(
                    label: "Realtime Gate",
                    value: telemetrySummary.passesRealtimeReleaseGate ? "GATE PASS" : "THROTTLED",
                    accentColor: telemetrySummary.passesRealtimeReleaseGate
                        ? palette.accentCeladonPhosphor.swiftUIColor
                        : palette.accentCopperHarmonic.swiftUIColor,
                    palette: palette
                )
                ObservatoryTelemetryBadge(
                    label: "UI Frame P95 / P99",
                    value: String(format: "%.2f / %.2f ms", telemetrySummary.p95UiFrameMs, telemetrySummary.p99UiFrameMs),
                    accentColor: palette.accentTourbillonBrass.swiftUIColor,
                    palette: palette
                )
                ObservatoryTelemetryBadge(
                    label: "Audio CPU P99",
                    value: String(format: "%.1f%% · %d XRun", telemetrySummary.p99AudioCpuLoadPercent, telemetrySummary.totalAudioXRunCount),
                    accentColor: palette.accentCobaltGear.swiftUIColor,
                    palette: palette
                )
                ObservatoryTelemetryBadge(
                    label: "Thermal Tier",
                    value: telemetrySummary.recommendedThermalTier.rawValue,
                    accentColor: palette.inkPrimary.swiftUIColor,
                    palette: palette
                )
            }

            // 9 波形 LFO 示波器与 8 槽位调制矩阵
            VStack(alignment: .leading, spacing: 10) {
                Text("AUV3 8-SLOT MODULATION MATRIX & 9-WAVEFORM LFO SCOPE")
                    .font(.system(size: 11, weight: .bold, design: .monospaced))
                    .foregroundStyle(palette.accentTourbillonBrass.swiftUIColor)

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(ModulationLfoWaveform.allCases) { wave in
                            let selected = (wave == lfoSpec.waveform)
                            Button {
                                lfoSpec.waveform = wave
                                lfoTrace64 = AuV3ModulationMatrixAndLfoEngine.sampleLfoTrace64(spec: lfoSpec)
                            } label: {
                                Text(wave.rawValue)
                                    .font(.system(size: 11, weight: .semibold, design: .monospaced))
                                    .foregroundStyle(selected ? palette.onBrassInk.swiftUIColor : palette.inkPrimary.swiftUIColor)
                                    .padding(.horizontal, 10)
                                    .frame(minHeight: 44)
                                    .background(selected ? palette.accentTourbillonBrass.swiftUIColor : palette.cardElevated.swiftUIColor)
                                    .clipShape(RoundedRectangle(cornerRadius: 8))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }

                Canvas { context, size in
                    guard lfoTrace64.count > 1 else { return }
                    let midY = size.height * 0.5
                    var zeroLine = Path()
                    zeroLine.move(to: CGPoint(x: 0, y: midY))
                    zeroLine.addLine(to: CGPoint(x: size.width, y: midY))
                    context.stroke(zeroLine, with: .color(palette.subtleGridLine.swiftUIColor), lineWidth: 1)

                    var wave = Path()
                    for (idx, val) in lfoTrace64.enumerated() {
                        let x = CGFloat(idx) / CGFloat(lfoTrace64.count - 1) * size.width
                        let y = midY - CGFloat(val) * (size.height * 0.42)
                        if idx == 0 {
                            wave.move(to: CGPoint(x: x, y: y))
                        } else {
                            wave.addLine(to: CGPoint(x: x, y: y))
                        }
                    }
                    context.stroke(wave, with: .color(palette.accentCeladonPhosphor.swiftUIColor), lineWidth: 2)
                }
                .frame(height: 95)
                .background(palette.chassisVoid.swiftUIColor)
                .clipShape(RoundedRectangle(cornerRadius: 8))

                LazyVGrid(
                    columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: isCompact ? 1 : 2),
                    spacing: 8
                ) {
                    ForEach(slots.indices, id: \.self) { idx in
                        let slot = slots[idx]
                        Button {
                            slots[idx].isEnabled.toggle()
                        } label: {
                            HStack(spacing: 8) {
                                Circle()
                                    .fill(slot.isEnabled ? palette.accentCeladonPhosphor.swiftUIColor : palette.inkDisabled.swiftUIColor)
                                    .frame(width: 8, height: 8)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text("S\(slot.slotIndex + 1): \(slot.source.rawValue) -> \(slot.destination.compactKnobLabel)")
                                        .font(.system(size: 11, weight: .bold, design: .monospaced))
                                        .foregroundStyle(palette.inkPrimary.swiftUIColor)
                                        .lineLimit(1)
                                    Text(String(format: "Depth %+.0f%% · %@", slot.depthNormalized * 100.0, slot.transferCurve.rawValue))
                                        .font(.system(size: 10, weight: .medium, design: .monospaced))
                                        .foregroundStyle(palette.inkSecondary.swiftUIColor)
                                }
                                Spacer(minLength: 4)
                                Text(slot.isEnabled ? "ON" : "BYP")
                                    .font(.system(size: 10, weight: .bold, design: .monospaced))
                                    .foregroundStyle(slot.isEnabled ? palette.accentCeladonPhosphor.swiftUIColor : palette.inkSecondary.swiftUIColor)
                            }
                            .padding(8)
                            .frame(minHeight: 44)
                            .background(palette.cardElevated.swiftUIColor)
                            .overlay(RoundedRectangle(cornerRadius: 8).stroke(palette.bezelHairline.swiftUIColor, lineWidth: 1))
                            .clipShape(RoundedRectangle(cornerRadius: 8))
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            .padding(12)
            .background(palette.panelSurface.swiftUIColor)
            .overlay(RoundedRectangle(cornerRadius: 12).stroke(palette.bezelHairline.swiftUIColor, lineWidth: 1))
            .clipShape(RoundedRectangle(cornerRadius: 12))

            // MIDI 2.0 UMP Q7.25 64-bit 协议报文检验器
            VStack(alignment: .leading, spacing: 8) {
                Text("MIDI 2.0 UMP TYPE-4 Q7.25 PER-NOTE PITCH INSPECTOR")
                    .font(.system(size: 11, weight: .bold, design: .monospaced))
                    .foregroundStyle(palette.accentCobaltGear.swiftUIColor)

                HStack(spacing: 12) {
                    Text(String(format: "WORD0 0x%08X", umpPacket.word0))
                    Text(String(format: "WORD1 0x%08X", umpPacket.word1))
                    Text(String(format: "ERR %.6f c", roundTripErrCents))
                }
                .font(.system(size: 11, weight: .bold, design: .monospaced))
                .foregroundStyle(palette.accentCeladonPhosphor.swiftUIColor)
                .padding(8)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(palette.chassisVoid.swiftUIColor)
                .clipShape(RoundedRectangle(cornerRadius: 6))

                ObservatoryPrecisionSliderRow(
                    title: "Per-Note Microtonal Offset (Semitones)",
                    formattedValue: String(format: "%+.5f st (%+.2f c)", umpSemitoneOffset, umpSemitoneOffset * 100.0),
                    value: $umpSemitoneOffset,
                    range: -2.0...2.0,
                    step: 0.005,
                    palette: palette
                ) {
                    umpPacket = Midi2UmpPerNoteExpressionEngine.encodePerNotePitchBendPacket(
                        group: 0,
                        channel: 0,
                        noteNumber: 69,
                        semitoneOffset: umpSemitoneOffset
                    )
                }
            }
            .padding(12)
            .background(palette.panelSurface.swiftUIColor)
            .overlay(RoundedRectangle(cornerRadius: 12).stroke(palette.bezelHairline.swiftUIColor, lineWidth: 1))
            .clipShape(RoundedRectangle(cornerRadius: 12))
        }
    }
}
