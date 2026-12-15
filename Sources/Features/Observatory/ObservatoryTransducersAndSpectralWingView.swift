import SwiftUI

/// 【职责说明】：科学天文台第 12 翼交互工作台，集成电声换能器 Thiele-Small 箱体调谐、Jiles-Atherton 磁带磁滞回线、塔布拉加载膜/石磬模态、Xenakis 音筛/Forte 集合与 C++17 实时计时离合/天文日出凸轮遥测。
/// 【设计模式】：电声换能器、先锋音筛与复杂计时翼视图（Transducers, Spectral & Chronograph Wing）。
/// 【设计原则】：遵循单一职责原则（SRP），所有物理求解仅在初始化与用户控件事件触发，严禁在 `View.body` 中执行数值积分，保持 100% 纯英文 UI。
public struct ObservatoryTransducersAndSpectralWingView: View {
    private let palette: PolyThemePalette
    private let isCompact: Bool

    @State private var selectedDriverIndex: Int = 0
    @State private var selectedAlignment: LoudspeakerEnclosureAlignment = .ventedBassReflexHelmholtz
    @State private var speakerReport: ThieleSmallAlignmentReport
    @State private var tapeDrive: Double = 0.78
    @State private var analogReport: AnalogTapeSpringAndTubeReport

    @State private var selectedPercussion: PercussionPhysicsArchetype = .indianTablaSyahiMembrane
    @State private var percussionReport: MembraneLithophoneAndTablaReport

    @State private var selectedSieveIndex: Int = 0
    @State private var sieveReport: XenakisSieveEvaluationReport
    @State private var cBridgeSummary: PolyVocalSpringAndChronographSummaryC

    /// 构造第 12 翼电声换能器、音筛与计时离合翼视图并完成初始确定性求解
    public init(palette: PolyThemePalette, isCompact: Bool) {
        self.palette = palette
        self.isCompact = isCompact
        let drv0 = ElectroacousticTransducerAndAnalogModelingEngine.all12ReferenceDrivers[0]
        self._speakerReport = State(
            initialValue: ElectroacousticTransducerAndAnalogModelingEngine.solveThieleSmallAlignment(
                driver: drv0,
                alignment: .ventedBassReflexHelmholtz
            )
        )
        self._analogReport = State(
            initialValue: ElectroacousticTransducerAndAnalogModelingEngine.analyzeAnalogTapeSpringAndTube(
                tapeSpeedIps: 15.0,
                tapeDriveFluxNormalized: 0.78
            )
        )
        self._percussionReport = State(
            initialValue: MembraneLithophoneAndTablaPhysicsEngine.solveTablaSyahiLoadedMembrane()
        )
        let sieve0 = XenakisSievesAndSpectralHarmonyEngine.canonicalXenakisSieves[0]
        self._sieveReport = State(
            initialValue: XenakisSievesAndSpectralHarmonyEngine.evaluateXenakisSieve(formula: sieve0, spanLength: 36)
        )
        var cSum = PolyVocalSpringAndChronographSummaryC()
        PolyEvaluateVocalSpringAndChronographC(0, 0.62, 1.85, true, 128.0, 46.2044, 172, &cSum)
        self._cBridgeSummary = State(initialValue: cSum)
    }

    /// 渲染 Thiele-Small 频响曲线、Jiles-Atherton 磁滞回线、塔布拉/石磬模态及 Xenakis 音筛格点
    public var body: some View {
        let drivers = ElectroacousticTransducerAndAnalogModelingEngine.all12ReferenceDrivers
        let sieves = XenakisSievesAndSpectralHarmonyEngine.canonicalXenakisSieves

        VStack(alignment: .leading, spacing: 14) {
            LazyVGrid(
                columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: isCompact ? 2 : 4),
                spacing: 8
            ) {
                ObservatoryTelemetryBadge(
                    label: "Box F3 / Max SPL",
                    value: String(format: "%.1f Hz · %.0f dB", speakerReport.minus3dBCutoffF3Hz, speakerReport.maxLinearSplAt50HzDb),
                    accentColor: palette.accentTourbillonBrass.swiftUIColor,
                    palette: palette
                )
                ObservatoryTelemetryBadge(
                    label: "Tape H3 / Tube H2",
                    value: String(format: "%.1f%% · %.0f%% Even", analogReport.tapeThirdHarmonicPercent, analogReport.triodeEvenHarmonicWarmthRatio * 100.0),
                    accentColor: palette.accentCopperHarmonic.swiftUIColor,
                    palette: palette
                )
                ObservatoryTelemetryBadge(
                    label: "Chrono Drop / Reset",
                    value: String(format: "-%.1f deg · %.1f ms", cBridgeSummary.balanceAmplitudeDropDeg, cBridgeSummary.flybackHeartCamResetMs),
                    accentColor: palette.accentCeladonPhosphor.swiftUIColor,
                    palette: palette
                )
                ObservatoryTelemetryBadge(
                    label: "Geneva Solstice Day",
                    value: String(format: "%.2f h (SR %.2f)", cBridgeSummary.daylightDurationHours, cBridgeSummary.localSolarSunriseHours),
                    accentColor: palette.accentCobaltGear.swiftUIColor,
                    palette: palette
                )
            }

            // 模块 1：Thiele-Small 扬声器箱体调谐与 Jiles-Atherton 磁带磁滞回线
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Text("THIELE-SMALL ENCLOSURE & JILES-ATHERTON TAPE HYSTERESIS")
                        .font(.system(size: 11, weight: .bold, design: .monospaced))
                        .foregroundStyle(palette.accentTourbillonBrass.swiftUIColor)
                    Spacer()
                    Text(String(format: "Qtc %.2f · Port %.1f cm", speakerReport.closedSystemQtc, speakerReport.portLengthCm))
                        .font(.system(size: 10, weight: .semibold, design: .monospaced))
                        .foregroundStyle(palette.inkSecondary.swiftUIColor)
                }

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(Array(drivers.enumerated()), id: \.element.id) { idx, drv in
                            let selected = (idx == selectedDriverIndex)
                            Button {
                                selectedDriverIndex = idx
                                speakerReport = ElectroacousticTransducerAndAnalogModelingEngine.solveThieleSmallAlignment(
                                    driver: drv,
                                    alignment: selectedAlignment
                                )
                            } label: {
                                Text(drv.driverTitle)
                                    .font(.system(size: 11, weight: .semibold))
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

                HStack(spacing: 10) {
                    Canvas { context, size in
                        let bins = speakerReport.responseCurveDb32
                        guard bins.count > 1 else { return }
                        var path = Path()
                        for (idx, db) in bins.enumerated() {
                            let x = CGFloat(idx) / CGFloat(bins.count - 1) * size.width
                            let norm = (db + 36.0) / 44.0
                            let y = size.height - CGFloat(min(1.0, max(0.0, norm))) * (size.height - 14) - 7
                            if idx == 0 { path.move(to: CGPoint(x: x, y: y)) } else { path.addLine(to: CGPoint(x: x, y: y)) }
                        }
                        context.stroke(path, with: .color(palette.accentTourbillonBrass.swiftUIColor), lineWidth: 2.0)
                    }
                    .frame(height: 104)
                    .background(palette.chassisVoid.swiftUIColor)
                    .clipShape(RoundedRectangle(cornerRadius: 8))

                    Canvas { context, size in
                        let pts = analogReport.hysteresisLoop64
                        guard pts.count > 2 else { return }
                        var loop = Path()
                        for (idx, pt) in pts.enumerated() {
                            let x = size.width * 0.5 + CGFloat(pt.fieldH) * (size.width * 0.42)
                            let y = size.height * 0.5 - CGFloat(pt.fluxDensityB) * (size.height * 0.42)
                            if idx == 0 { loop.move(to: CGPoint(x: x, y: y)) } else { loop.addLine(to: CGPoint(x: x, y: y)) }
                        }
                        loop.closeSubpath()
                        context.stroke(loop, with: .color(palette.accentCopperHarmonic.swiftUIColor), lineWidth: 2.0)
                    }
                    .frame(height: 104)
                    .background(palette.chassisVoid.swiftUIColor)
                    .clipShape(RoundedRectangle(cornerRadius: 8))
                }

                ObservatoryPrecisionSliderRow(
                    title: "Magnetic Tape Flux Drive",
                    formattedValue: String(format: "%.2f · Head Bump %.0f Hz", tapeDrive, analogReport.tapeHeadBumpHz),
                    value: $tapeDrive,
                    range: 0.20...1.30,
                    step: 0.05,
                    palette: palette
                ) {
                    analogReport = ElectroacousticTransducerAndAnalogModelingEngine.analyzeAnalogTapeSpringAndTube(
                        tapeSpeedIps: 15.0,
                        tapeDriveFluxNormalized: tapeDrive
                    )
                }
            }
            .padding(12)
            .background(palette.panelSurface.swiftUIColor)
            .overlay(RoundedRectangle(cornerRadius: 12).stroke(palette.bezelHairline.swiftUIColor, lineWidth: 1))
            .clipShape(RoundedRectangle(cornerRadius: 12))

            // 模块 2：塔布拉加载膜、定音鼓、Timoshenko 石磬与钢鼓/颂钵模态台
            VStack(alignment: .leading, spacing: 10) {
                Text("MEMBRANE, LITHOPHONE, TABLA SYAHI & SINGING BOWL EIGENMODES")
                    .font(.system(size: 11, weight: .bold, design: .monospaced))
                    .foregroundStyle(palette.accentCeladonPhosphor.swiftUIColor)

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(PercussionPhysicsArchetype.allCases) { arch in
                            let selected = (arch == selectedPercussion)
                            Button {
                                selectedPercussion = arch
                                recomputePercussion(arch)
                            } label: {
                                Text(arch.rawValue)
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
                    let modes = percussionReport.eigenmodes
                    guard !modes.isEmpty else { return }
                    let maxR = max(3.0, modes.map(\.relativeFrequencyRatio).max() ?? 5.0)
                    for mode in modes {
                        let x = CGFloat(mode.relativeFrequencyRatio / maxR) * (size.width - 24) + 12
                        let h = CGFloat(min(1.0, max(0.12, mode.relativeAmplitude))) * (size.height - 18)
                        let rect = CGRect(x: x - 3, y: size.height - h - 6, width: 6, height: h)
                        context.fill(Path(rect), with: .color(palette.accentCeladonPhosphor.swiftUIColor))
                    }
                }
                .frame(height: 88)
                .background(palette.chassisVoid.swiftUIColor)
                .clipShape(RoundedRectangle(cornerRadius: 8))

                Text(percussionReport.physicsDiagnosticSummary)
                    .font(.system(size: 10, weight: .medium, design: .monospaced))
                    .foregroundStyle(palette.inkSecondary.swiftUIColor)
            }
            .padding(12)
            .background(palette.panelSurface.swiftUIColor)
            .overlay(RoundedRectangle(cornerRadius: 12).stroke(palette.bezelHairline.swiftUIColor, lineWidth: 1))
            .clipShape(RoundedRectangle(cornerRadius: 12))

            // 模块 3：Xenakis 布尔残差音筛格点台
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Text("XENAKIS RESIDUAL-CLASS BOOLEAN SIEVE LATTICE")
                        .font(.system(size: 11, weight: .bold, design: .monospaced))
                        .foregroundStyle(palette.accentCobaltGear.swiftUIColor)
                    Spacer()
                    Text("Period \(sieveReport.theoreticalPeriod) · Density \(String(format: "%.0f%%", sieveReport.activationDensity * 100.0))")
                        .font(.system(size: 10, weight: .semibold, design: .monospaced))
                        .foregroundStyle(palette.inkSecondary.swiftUIColor)
                }

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(Array(sieves.enumerated()), id: \.element.id) { idx, sv in
                            let selected = (idx == selectedSieveIndex)
                            Button {
                                selectedSieveIndex = idx
                                sieveReport = XenakisSievesAndSpectralHarmonyEngine.evaluateXenakisSieve(
                                    formula: sv,
                                    spanLength: 36
                                )
                            } label: {
                                Text("\(sv.id) \(sv.title)")
                                    .font(.system(size: 11, weight: .semibold))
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
                    let activeSet = Set(sieveReport.activeLatticePoints)
                    let cellW = size.width / 36.0
                    for step in 0..<36 {
                        let isOn = activeSet.contains(step)
                        let rect = CGRect(
                            x: CGFloat(step) * cellW + 1.5,
                            y: isOn ? 10 : size.height * 0.45,
                            width: max(3, cellW - 3),
                            height: isOn ? (size.height - 20) : (size.height * 0.14)
                        )
                        let col = isOn ? palette.accentCobaltGear.swiftUIColor : palette.subtleGridLine.swiftUIColor
                        context.fill(Path(rect), with: .color(col))
                    }
                }
                .frame(height: 64)
                .background(palette.chassisVoid.swiftUIColor)
                .clipShape(RoundedRectangle(cornerRadius: 8))
            }
            .padding(12)
            .background(palette.panelSurface.swiftUIColor)
            .overlay(RoundedRectangle(cornerRadius: 12).stroke(palette.bezelHairline.swiftUIColor, lineWidth: 1))
            .clipShape(RoundedRectangle(cornerRadius: 12))
        }
    }

    private func recomputePercussion(_ archetype: PercussionPhysicsArchetype) {
        switch archetype {
        case .indianTablaSyahiMembrane:
            percussionReport = MembraneLithophoneAndTablaPhysicsEngine.solveTablaSyahiLoadedMembrane()
        case .orchestralTimpaniKettle:
            percussionReport = MembraneLithophoneAndTablaPhysicsEngine.solveTimpaniKettleMembrane()
        case .chineseBianqingLithophone:
            percussionReport = MembraneLithophoneAndTablaPhysicsEngine.solveBianqingTimoshenkoLithophone()
        case .trinidadSteelpanNoteShell, .tibetanSingingBowlFaraday:
            percussionReport = MembraneLithophoneAndTablaPhysicsEngine.solveSteelpanOrSingingBowl(archetype: archetype)
        }
    }
}
