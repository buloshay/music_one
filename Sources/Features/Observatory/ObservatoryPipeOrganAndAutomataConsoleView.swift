import SwiftUI

/// 【职责说明】：提供历史管风琴 40 支音栓拉栓合唱台、16 套欧洲编钟/自动人偶滚筒插针蓝图及 Sethares 感觉不协和度曲谱的独立交互子面板。
/// 【设计模式】：复合声学仪器子工作台（Pipe Organ, Automaton Barrel & Consonance Sub-Console）。
/// 【设计原则】：遵循单一职责原则（SRP），所有声学求解在用户点击或滑动时触发，严禁在 `View.body` 内执行积分循环，纯英文界面且触控热区 `>= 44×44pt`。
public struct ObservatoryPipeOrganAndAutomataConsoleView: View {
    private let palette: PolyThemePalette
    private let isCompact: Bool

    @State private var activeStopIDs: Set<String> = ["ORG-02", "ORG-05", "ORG-07", "ORG-28"]
    @State private var inspectedStopIndex: Int = 1
    @State private var inspectedMidiNote: Double = 60.0
    @State private var selectedAutomatonIndex: Int = 0
    @State private var chorusReport: OrganRegistrationChorusReport
    @State private var pipePhysics: OrganPipeScalingPhysicsReport
    @State private var barrelReport: CompiledAutomatonBarrelReport
    @State private var dissonanceReport: TimbreConsonanceProfileReport

    /// 构造历史管风琴与编钟滚筒交互子面板并完成初始确定性求解
    public init(palette: PolyThemePalette, isCompact: Bool) {
        self.palette = palette
        self.isCompact = isCompact
        let defaultIDs = ["ORG-02", "ORG-05", "ORG-07", "ORG-28"]
        let initialStop = HistoricalPipeOrganStopsAndVoicingAtlas.all40HistoricalStops[1]
        let initialAuto = HistoricalMechanicalAutomataAndCarillonScoreAtlas.all16AutomatonScores[0]
        self._chorusReport = State(
            initialValue: HistoricalPipeOrganStopsAndVoicingAtlas.synthesizeRegistrationChorus(
                selectedStopIDs: defaultIDs
            )
        )
        self._pipePhysics = State(
            initialValue: HistoricalPipeOrganStopsAndVoicingAtlas.computePipeScalingPhysics(
                stop: initialStop,
                midiNote: 60
            )
        )
        self._barrelReport = State(
            initialValue: HistoricalMechanicalAutomataAndCarillonScoreAtlas.compileAndAuditBarrel(
                entry: initialAuto
            )
        )
        self._dissonanceReport = State(
            initialValue: PsychoacousticConsonanceAndTimbreSpaceEngine.computeSetharesConsonanceProfile(
                timbreTitle: "Zeng Hou Yi & Bronze Bell Partial Series",
                baseFrequencyHz: 261.6256,
                partialRatios: [1.0, 2.0, 2.4, 3.0, 4.0, 5.2],
                partialAmplitudes: [1.0, 0.78, 0.65, 0.50, 0.36, 0.24],
                scanSpanCents: 1200.0
            )
        )
    }

    /// 渲染管风琴拉栓台、16 阶合成频谱、滚筒插针展开图与 Sethares 协和曲谱
    public var body: some View {
        let allStops = HistoricalPipeOrganStopsAndVoicingAtlas.all40HistoricalStops
        let allAutomata = HistoricalMechanicalAutomataAndCarillonScoreAtlas.all16AutomatonScores
        let currentAuto = allAutomata[min(max(selectedAutomatonIndex, 0), max(0, allAutomata.count - 1))]

        VStack(alignment: .leading, spacing: 14) {
            // 顶部 4 格管风琴与滚筒综合遥测卡
            LazyVGrid(
                columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: isCompact ? 2 : 4),
                spacing: 8
            ) {
                ObservatoryTelemetryBadge(
                    label: "Organ Registration",
                    value: chorusReport.registrationCharacterLabel,
                    accentColor: palette.accentTourbillonBrass.swiftUIColor,
                    palette: palette
                )
                ObservatoryTelemetryBadge(
                    label: "Topfer Diameter",
                    value: String(format: "%.1f mm · %.0f mm", pipePhysics.pipeInnerDiameterMm, pipePhysics.acousticBodyLengthMm),
                    accentColor: palette.accentCeladonPhosphor.swiftUIColor,
                    palette: palette
                )
                ObservatoryTelemetryBadge(
                    label: "Jet Velocity / Wind",
                    value: String(format: "%.1f m/s · %.1f L/s", pipePhysics.bernoulliJetVelocityMps, chorusReport.estimatedWindDemandLitersPerSec),
                    accentColor: palette.accentCobaltGear.swiftUIColor,
                    palette: palette
                )
                ObservatoryTelemetryBadge(
                    label: "Barrel Clearance",
                    value: barrelReport.passesPinClearanceAxiom ? "CLEAR PASS" : "PIN CLASH",
                    accentColor: barrelReport.passesPinClearanceAxiom
                        ? palette.accentCeladonPhosphor.swiftUIColor
                        : palette.accentCopperHarmonic.swiftUIColor,
                    palette: palette
                )
            }

            // 管风琴 40 支历史音栓拉栓排与 16 阶合唱频谱
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Text("40-STOP HISTORICAL PIPE ORGAN DRAWKNOB CONSOLE")
                        .font(.system(size: 11, weight: .bold, design: .monospaced))
                        .foregroundStyle(palette.accentTourbillonBrass.swiftUIColor)
                    Spacer()
                    Text("\(activeStopIDs.count) Drawn · Centroid \(String(format: "%.0f Hz", chorusReport.spectralCentroidHz))")
                        .font(.system(size: 10, weight: .semibold, design: .monospaced))
                        .foregroundStyle(palette.inkSecondary.swiftUIColor)
                }

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(Array(allStops.enumerated()), id: \.element.id) { idx, stop in
                            let isDrawn = activeStopIDs.contains(stop.id)
                            Button {
                                if isDrawn {
                                    activeStopIDs.remove(stop.id)
                                } else {
                                    activeStopIDs.insert(stop.id)
                                }
                                inspectedStopIndex = idx
                                recomputeOrganState()
                            } label: {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(stop.stopName)
                                        .font(.system(size: 11, weight: .semibold))
                                        .foregroundStyle(isDrawn ? palette.onBrassInk.swiftUIColor : palette.inkPrimary.swiftUIColor)
                                        .lineLimit(1)
                                    Text("\(stop.footageLabel) · \(stop.family.rawValue)")
                                        .font(.system(size: 9, weight: .medium, design: .monospaced))
                                        .foregroundStyle(isDrawn ? palette.onBrassInk.swiftUIColor.opacity(0.85) : palette.inkSecondary.swiftUIColor)
                                }
                                .padding(.horizontal, 10)
                                .padding(.vertical, 6)
                                .frame(minHeight: 44)
                                .background(isDrawn ? palette.accentTourbillonBrass.swiftUIColor : palette.cardElevated.swiftUIColor)
                                .overlay(RoundedRectangle(cornerRadius: 8).stroke(palette.bezelHairline.swiftUIColor, lineWidth: 1))
                                .clipShape(RoundedRectangle(cornerRadius: 8))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }

                Canvas { context, size in
                    let bins = chorusReport.compositeSpectrum16
                    guard !bins.isEmpty else { return }
                    let colW = size.width / CGFloat(bins.count)
                    for (i, amp) in bins.enumerated() {
                        let h = CGFloat(min(1.0, max(0.0, amp))) * (size.height - 16)
                        let rect = CGRect(
                            x: CGFloat(i) * colW + 2,
                            y: size.height - h - 6,
                            width: max(3, colW - 4),
                            height: max(2, h)
                        )
                        context.fill(Path(rect), with: .color(palette.accentTourbillonBrass.swiftUIColor))
                    }
                }
                .frame(height: 110)
                .background(palette.chassisVoid.swiftUIColor)
                .clipShape(RoundedRectangle(cornerRadius: 8))

                ObservatoryPrecisionSliderRow(
                    title: "Inspected Pipe MIDI Key",
                    formattedValue: "MIDI \(Int(inspectedMidiNote)) · \(String(format: "%.1f Hz", pipePhysics.speakingFrequencyHz))",
                    value: $inspectedMidiNote,
                    range: 36.0...96.0,
                    step: 1.0,
                    palette: palette
                ) {
                    recomputeOrganState()
                }
            }
            .padding(12)
            .background(palette.panelSurface.swiftUIColor)
            .overlay(RoundedRectangle(cornerRadius: 12).stroke(palette.bezelHairline.swiftUIColor, lineWidth: 1))
            .clipShape(RoundedRectangle(cornerRadius: 12))

            // 16 套历史编钟与自动乐器滚筒插针展开蓝图
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Text("16 HISTORICAL AUTOMATON & CARILLON PINNED BARRELS")
                        .font(.system(size: 11, weight: .bold, design: .monospaced))
                        .foregroundStyle(palette.accentCeladonPhosphor.swiftUIColor)
                    Spacer()
                    Text(String(format: "Circ %.0f mm · Min Arc %.1f mm", barrelReport.barrelCircumferenceMm, barrelReport.measuredMinSameNoteArcMm))
                        .font(.system(size: 10, weight: .semibold, design: .monospaced))
                        .foregroundStyle(palette.inkSecondary.swiftUIColor)
                }

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(Array(allAutomata.enumerated()), id: \.element.id) { idx, item in
                            let selected = (idx == selectedAutomatonIndex)
                            Button {
                                selectedAutomatonIndex = idx
                                barrelReport = HistoricalMechanicalAutomataAndCarillonScoreAtlas.compileAndAuditBarrel(
                                    entry: item
                                )
                            } label: {
                                Text(item.title)
                                    .font(.system(size: 11, weight: .semibold))
                                    .foregroundStyle(selected ? palette.onCeladonInk.swiftUIColor : palette.inkPrimary.swiftUIColor)
                                    .padding(.horizontal, 10)
                                    .frame(minHeight: 44)
                                    .background(selected ? palette.accentCeladonPhosphor.swiftUIColor : palette.cardElevated.swiftUIColor)
                                    .clipShape(RoundedRectangle(cornerRadius: 8))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }

                Canvas { context, size in
                    let count = min(barrelReport.normalizedPinCoordsX.count, barrelReport.normalizedPinCoordsY.count)
                    for i in 0..<count {
                        let x = CGFloat(barrelReport.normalizedPinCoordsX[i]) * (size.width - 20) + 10
                        let y = size.height - CGFloat(barrelReport.normalizedPinCoordsY[i]) * (size.height - 20) - 10
                        let pinRect = CGRect(x: x - 3.5, y: y - 3.5, width: 7, height: 7)
                        context.fill(Path(ellipseIn: pinRect), with: .color(palette.accentTourbillonBrass.swiftUIColor))
                    }
                }
                .frame(height: 110)
                .background(palette.chassisVoid.swiftUIColor)
                .clipShape(RoundedRectangle(cornerRadius: 8))

                Text("\(currentAuto.makerAndYear) · \(currentAuto.provenanceLocation)")
                    .font(.system(size: 10, weight: .medium, design: .monospaced))
                    .foregroundStyle(palette.inkSecondary.swiftUIColor)
            }
            .padding(12)
            .background(palette.panelSurface.swiftUIColor)
            .overlay(RoundedRectangle(cornerRadius: 12).stroke(palette.bezelHairline.swiftUIColor, lineWidth: 1))
            .clipShape(RoundedRectangle(cornerRadius: 12))

            // Plomp-Levelt / Sethares 非谐青铜音色感觉不协和度曲谱
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("SETHARES SENSORY DISSONANCE & CONSONANCE VALLEYS")
                        .font(.system(size: 11, weight: .bold, design: .monospaced))
                        .foregroundStyle(palette.accentCopperHarmonic.swiftUIColor)
                    Spacer()
                    Text("\(dissonanceReport.discoveredConsonantScaleCents.count) Local Valleys")
                        .font(.system(size: 10, weight: .semibold, design: .monospaced))
                        .foregroundStyle(palette.inkSecondary.swiftUIColor)
                }

                Canvas { context, size in
                    let pts = dissonanceReport.curvePoints
                    guard pts.count > 1 else { return }
                    let maxD = max(0.1, pts.map(\.sensoryDissonanceScore).max() ?? 1.0)
                    var curve = Path()
                    for (idx, pt) in pts.enumerated() {
                        let x = CGFloat(idx) / CGFloat(pts.count - 1) * size.width
                        let y = size.height - CGFloat(pt.sensoryDissonanceScore / maxD) * (size.height - 18) - 8
                        if idx == 0 {
                            curve.move(to: CGPoint(x: x, y: y))
                        } else {
                            curve.addLine(to: CGPoint(x: x, y: y))
                        }
                        if pt.isLocalConsonanceValley {
                            let dot = CGRect(x: x - 3, y: y - 3, width: 6, height: 6)
                            context.fill(Path(ellipseIn: dot), with: .color(palette.accentCeladonPhosphor.swiftUIColor))
                        }
                    }
                    context.stroke(curve, with: .color(palette.accentCopperHarmonic.swiftUIColor), lineWidth: 1.8)
                }
                .frame(height: 110)
                .background(palette.chassisVoid.swiftUIColor)
                .clipShape(RoundedRectangle(cornerRadius: 8))
            }
            .padding(12)
            .background(palette.panelSurface.swiftUIColor)
            .overlay(RoundedRectangle(cornerRadius: 12).stroke(palette.bezelHairline.swiftUIColor, lineWidth: 1))
            .clipShape(RoundedRectangle(cornerRadius: 12))
        }
    }

    private func recomputeOrganState() {
        let stops = HistoricalPipeOrganStopsAndVoicingAtlas.all40HistoricalStops
        let chosenStop = stops[min(max(inspectedStopIndex, 0), max(0, stops.count - 1))]
        chorusReport = HistoricalPipeOrganStopsAndVoicingAtlas.synthesizeRegistrationChorus(
            selectedStopIDs: Array(activeStopIDs).sorted()
        )
        pipePhysics = HistoricalPipeOrganStopsAndVoicingAtlas.computePipeScalingPhysics(
            stop: chosenStop,
            midiNote: Int(inspectedMidiNote)
        )
    }
}
