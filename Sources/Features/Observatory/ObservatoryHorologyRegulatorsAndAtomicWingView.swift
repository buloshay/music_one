import SwiftUI

/// 【职责说明】：科学天文台第 15 翼视图，交互式展示天文台精密摆钟与原子钟引力红移、表壳 ISO 6425 静水压与 METAS 15,000 Gauss 抗磁屏蔽、三问报时打簧编排及计时表测速/航空 E6B 计算尺。
/// 【设计模式】：无物理计算纯展示视图 + 显式动作缓存快照（View-Model-Free State Cache）。
/// 【设计原则】：严禁在 `body` 内执行实时物理迭代求解，100% 纯英文 UI 标签，所有触控控件满足 `>= 44×44pt`。
public struct ObservatoryHorologyRegulatorsAndAtomicWingView: View {
    private let palette: PolyThemePalette
    private let isCompact: Bool

    @State private var selectedDepthMeters: Double = 300.0
    @State private var selectedMagneticFieldGauss: Double = 15_000.0
    @State private var selectedAntimagArchitecture: WatchAntimagneticArchitecture = .siliconNonFerromagnetic
    @State private var selectedRepeaterHour: Int = 12
    @State private var selectedRepeaterMinute: Int = 59
    @State private var selectedTachymeterSeconds: Double = 24.0
    @State private var selectedFlightKnots: Double = 140.0

    @State private var hydrostaticAudit: WatchCaseHydrostaticAudit
    @State private var magneticAudit: WatchMagnetismShieldingAudit
    @State private var repeaterReport: MinuteRepeaterSequenceReport
    @State private var tachymeterReading: ChronographScaleReading
    @State private var slideRuleSolution: AviationSlideRuleSolution

    /// 初始化第 15 翼精密钟表与抗磁实验视图并计算初始确定性快照。
    public init(palette: PolyThemePalette, isCompact: Bool) {
        self.palette = palette
        self.isCompact = isCompact
        let hydro = WatchCaseWaterResistanceGasketAndMagnetismShieldingEngine.evaluateHydrostaticCaseIntegrity(
            ratedDepthMeters: 300.0,
            standard: .iso6425Divers,
            crystalUnsupportedDiameterMm: 31.5,
            crystalThicknessMm: 3.4,
            gasketCrossSectionMm: 0.90,
            grooveDepthMm: 0.70,
            elastomer: .fluoroelastomerFKM
        )
        let mag = WatchCaseWaterResistanceGasketAndMagnetismShieldingEngine.evaluateMagnetismShielding(
            architecture: .siliconNonFerromagnetic,
            externalFieldGauss: 15_000.0
        )
        let rep = SonnerieMinuteRepeaterCentrifugalGovernorAndGongAcousticsEngine.compileMinuteRepeaterSequence(
            hour24: 12,
            minute: 59
        )
        let tachy = ChronographTachymeterTelemeterPulsometerScaleEngine.evaluateTachymeter(
            elapsedSeconds: 24.0
        )
        let e6b = ChronographTachymeterTelemeterPulsometerScaleEngine.solveAviationSlideRuleFlightLeg(
            groundSpeedKnots: 140.0,
            flightTimeMinutes: 45.0
        )
        self._hydrostaticAudit = State(initialValue: hydro)
        self._magneticAudit = State(initialValue: mag)
        self._repeaterReport = State(initialValue: rep)
        self._tachymeterReading = State(initialValue: tachy)
        self._slideRuleSolution = State(initialValue: e6b)
    }

    /// 渲染第 15 翼四大精密钟表工程模块卡片。
    public var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            sectionHeaderCard(
                title: "WING 15 · CASE METROLOGY, ANTIMAGNETISM & SONNERIE",
                subtitle: "ISO 6425 Sapphire Plate Deflection, METAS 15,000 G Shielding, Minute Repeater & E6B Slide Rule"
            )

            hydrostaticAndMagnetismCard
            minuteRepeaterCompilerCard
            chronographScaleAndSlideRuleCard
        }
    }

    private func sectionHeaderCard(title: String, subtitle: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.system(size: 13, weight: .bold, design: .monospaced))
                .foregroundStyle(palette.accentTourbillonBrass.swiftUIColor)
            Text(subtitle)
                .font(.system(size: 11, weight: .regular, design: .monospaced))
                .foregroundStyle(palette.inkSecondary.swiftUIColor)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(palette.panelSurface.swiftUIColor)
        .overlay(RoundedRectangle(cornerRadius: 10).stroke(palette.bezelHairline.swiftUIColor, lineWidth: 1))
        .clipShape(RoundedRectangle(cornerRadius: 10))
    }

    private var hydrostaticAndMagnetismCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("ISO 6425 HYDROSTATIC CASE & METAS SHIELDING")
                .font(.system(size: 12, weight: .bold, design: .monospaced))
                .foregroundStyle(palette.inkPrimary.swiftUIColor)

            HStack(spacing: 8) {
                ForEach([100.0, 300.0, 600.0, 1200.0], id: \.self) { depth in
                    let active = abs(selectedDepthMeters - depth) < 1.0
                    Button {
                        selectedDepthMeters = depth
                        recomputeHydrostaticAndMagnetic()
                    } label: {
                        Text("\(Int(depth))m")
                            .font(.system(size: 11, weight: .bold, design: .monospaced))
                            .foregroundStyle(active ? palette.onBrassInk.swiftUIColor : palette.inkPrimary.swiftUIColor)
                            .frame(maxWidth: .infinity, minHeight: 44)
                            .background(active ? palette.accentTourbillonBrass.swiftUIColor : palette.cardElevated.swiftUIColor)
                            .clipShape(RoundedRectangle(cornerRadius: 8))
                    }
                    .buttonStyle(.plain)
                }
            }

            HStack(spacing: 8) {
                ForEach(WatchAntimagneticArchitecture.allCases, id: \.self) { arch in
                    let active = selectedAntimagArchitecture == arch
                    Button {
                        selectedAntimagArchitecture = arch
                        recomputeHydrostaticAndMagnetic()
                    } label: {
                        Text(shortArchLabel(arch))
                            .font(.system(size: 10, weight: .bold, design: .monospaced))
                            .foregroundStyle(active ? palette.onCeladonInk.swiftUIColor : palette.inkPrimary.swiftUIColor)
                            .frame(maxWidth: .infinity, minHeight: 44)
                            .background(active ? palette.accentCeladonPhosphor.swiftUIColor : palette.cardElevated.swiftUIColor)
                            .clipShape(RoundedRectangle(cornerRadius: 8))
                    }
                    .buttonStyle(.plain)
                }
            }

            metricGrid(items: [
                ("TEST PRESSURE", String(format: "%.1f bar", hydrostaticAudit.testPressureBar)),
                ("CRYSTAL FLEX", String(format: "%.1f um", hydrostaticAudit.crystalCenterDeflectionMicrons)),
                ("SAFETY FACTOR", String(format: "%.2fx", hydrostaticAudit.crystalSafetyFactor)),
                ("O-RING SQUEEZE", String(format: "%.1f%%", hydrostaticAudit.gasketCompressionRatioPercent)),
                ("RESIDUAL FIELD", String(format: "%.1f G", magneticAudit.internalResidualFieldGauss)),
                ("MAG DRIFT", String(format: "%+.2f s/d", magneticAudit.estimatedResidualRateDriftSecPerDay))
            ])
        }
        .padding(12)
        .background(palette.panelSurface.swiftUIColor)
        .overlay(RoundedRectangle(cornerRadius: 10).stroke(palette.bezelHairline.swiftUIColor, lineWidth: 1))
        .clipShape(RoundedRectangle(cornerRadius: 10))
    }

    private var minuteRepeaterCompilerCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("MINUTE REPEATER CHIME SEQUENCE COMPILER")
                .font(.system(size: 12, weight: .bold, design: .monospaced))
                .foregroundStyle(palette.inkPrimary.swiftUIColor)

            HStack(spacing: 8) {
                ForEach([(1, 0), (6, 30), (10, 47), (12, 59)], id: \.1) { preset in
                    let active = selectedRepeaterHour == preset.0 && selectedRepeaterMinute == preset.1
                    Button {
                        selectedRepeaterHour = preset.0
                        selectedRepeaterMinute = preset.1
                        recomputeRepeater()
                    } label: {
                        Text(String(format: "%02d:%02d", preset.0, preset.1))
                            .font(.system(size: 11, weight: .bold, design: .monospaced))
                            .foregroundStyle(active ? palette.onBrassInk.swiftUIColor : palette.inkPrimary.swiftUIColor)
                            .frame(maxWidth: .infinity, minHeight: 44)
                            .background(active ? palette.accentTourbillonBrass.swiftUIColor : palette.cardElevated.swiftUIColor)
                            .clipShape(RoundedRectangle(cornerRadius: 8))
                    }
                    .buttonStyle(.plain)
                }
            }

            metricGrid(items: [
                ("HOURS", "\(repeaterReport.hourCount) low"),
                ("QUARTERS", "\(repeaterReport.quarterPairCount) pairs"),
                ("MINUTES", "\(repeaterReport.minuteCount) high"),
                ("TOTAL STRIKES", "\(repeaterReport.totalHammerStrikes) hits"),
                ("DURATION", String(format: "%.2f s", repeaterReport.totalChimeDurationSeconds)),
                ("SILENT GAP", repeaterReport.hasZeroQuarterSilentGap ? "PRESENT" : "SUPPRESSED")
            ])
        }
        .padding(12)
        .background(palette.panelSurface.swiftUIColor)
        .overlay(RoundedRectangle(cornerRadius: 10).stroke(palette.bezelHairline.swiftUIColor, lineWidth: 1))
        .clipShape(RoundedRectangle(cornerRadius: 10))
    }

    private var chronographScaleAndSlideRuleCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("TACHYMETER & E6B LOGARITHMIC SLIDE RULE")
                .font(.system(size: 12, weight: .bold, design: .monospaced))
                .foregroundStyle(palette.inkPrimary.swiftUIColor)

            HStack(spacing: 8) {
                ForEach([12.0, 24.0, 36.0, 45.0], id: \.self) { sec in
                    let active = abs(selectedTachymeterSeconds - sec) < 0.5
                    Button {
                        selectedTachymeterSeconds = sec
                        recomputeChronographScales()
                    } label: {
                        Text("\(Int(sec))s")
                            .font(.system(size: 11, weight: .bold, design: .monospaced))
                            .foregroundStyle(active ? palette.onBrassInk.swiftUIColor : palette.inkPrimary.swiftUIColor)
                            .frame(maxWidth: .infinity, minHeight: 44)
                            .background(active ? palette.accentTourbillonBrass.swiftUIColor : palette.cardElevated.swiftUIColor)
                            .clipShape(RoundedRectangle(cornerRadius: 8))
                    }
                    .buttonStyle(.plain)
                }
            }

            metricGrid(items: [
                ("TACHY SPEED", String(format: "%.1f u/h", tachymeterReading.primaryReadingValue)),
                ("1/5s STEP", String(format: "%.2f u/h", tachymeterReading.resolutionPerFifthSecond)),
                ("BEZEL ROT", String(format: "%.1f deg", slideRuleSolution.outerBezelRotationDegrees)),
                ("FLIGHT LEG", String(format: "%.1f NM", slideRuleSolution.nauticalMilesEquivalent)),
                ("METRIC DIST", String(format: "%.1f km", slideRuleSolution.kilometersEquivalent)),
                ("STATUTE DIST", String(format: "%.1f mi", slideRuleSolution.statuteMilesEquivalent))
            ])
        }
        .padding(12)
        .background(palette.panelSurface.swiftUIColor)
        .overlay(RoundedRectangle(cornerRadius: 10).stroke(palette.bezelHairline.swiftUIColor, lineWidth: 1))
        .clipShape(RoundedRectangle(cornerRadius: 10))
    }

    private func metricGrid(items: [(String, String)]) -> some View {
        let columns = Array(
            repeating: GridItem(.flexible(), spacing: 8),
            count: isCompact ? 2 : 3
        )
        return LazyVGrid(columns: columns, spacing: 8) {
            ForEach(items, id: \.0) { label, value in
                VStack(alignment: .leading, spacing: 3) {
                    Text(label)
                        .font(.system(size: 9, weight: .semibold, design: .monospaced))
                        .foregroundStyle(palette.inkSecondary.swiftUIColor)
                    Text(value)
                        .font(.system(size: 12, weight: .bold, design: .monospaced))
                        .foregroundStyle(palette.inkPrimary.swiftUIColor)
                        .lineLimit(1)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(8)
                .background(palette.cardElevated.swiftUIColor)
                .clipShape(RoundedRectangle(cornerRadius: 8))
            }
        }
    }

    private func shortArchLabel(_ arch: WatchAntimagneticArchitecture) -> String {
        switch arch {
        case .standardNivarox: return "ISO 764"
        case .softIronFaradayCage: return "Faraday"
        case .muMetalDualShield: return "Mu-Metal"
        case .siliconNonFerromagnetic: return "METAS Si"
        }
    }

    private func recomputeHydrostaticAndMagnetic() {
        let thickness = selectedDepthMeters >= 600.0 ? 4.8 : 3.4
        hydrostaticAudit = WatchCaseWaterResistanceGasketAndMagnetismShieldingEngine.evaluateHydrostaticCaseIntegrity(
            ratedDepthMeters: selectedDepthMeters,
            standard: selectedDepthMeters >= 300.0 ? .saturationDeepSea : .iso6425Divers,
            crystalUnsupportedDiameterMm: 31.5,
            crystalThicknessMm: thickness,
            gasketCrossSectionMm: 0.90,
            grooveDepthMm: 0.70,
            elastomer: .fluoroelastomerFKM
        )
        magneticAudit = WatchCaseWaterResistanceGasketAndMagnetismShieldingEngine.evaluateMagnetismShielding(
            architecture: selectedAntimagArchitecture,
            externalFieldGauss: selectedMagneticFieldGauss
        )
    }

    private func recomputeRepeater() {
        repeaterReport = SonnerieMinuteRepeaterCentrifugalGovernorAndGongAcousticsEngine.compileMinuteRepeaterSequence(
            hour24: selectedRepeaterHour,
            minute: selectedRepeaterMinute
        )
    }

    private func recomputeChronographScales() {
        tachymeterReading = ChronographTachymeterTelemeterPulsometerScaleEngine.evaluateTachymeter(
            elapsedSeconds: selectedTachymeterSeconds
        )
        slideRuleSolution = ChronographTachymeterTelemeterPulsometerScaleEngine.solveAviationSlideRuleFlightLeg(
            groundSpeedKnots: selectedFlightKnots,
            flightTimeMinutes: selectedTachymeterSeconds * 2.0
        )
    }
}
