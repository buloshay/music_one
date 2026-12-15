import SwiftUI

/// 【职责说明】：科学天文台第 14 翼交互界面，整合录音棚传声器指向性与近讲效应、施罗德 QRD 扩散与亥姆霍兹吸声体、大复杂馆藏机芯与天文恒星时潮汐表盘、以及 ZDF 梯形滤波与 FDN 波导矩阵。
/// 【设计模式】：观察者交互展翼视图（Observatory Interactive Wing View）。
/// 【设计原则】：遵循零物理积分在 `View.body`、纯英文用户文案、44pt 触控热区与高对比度准则。
public struct ObservatoryStudioMicQrdAndEphemerisWingView: View {
    private let palette: PolyThemePalette
    private let isCompact: Bool

    @State private var selectedMicIndex: Int = 2
    @State private var micDistanceMeters: Double = 0.25
    @State private var qrdPrimeOrder: Int = 13
    @State private var qrdDesignFrequencyHz: Double = 550.0
    @State private var selectedCaliberIndex: Int = 0
    @State private var longitudeDegrees: Double = 6.1432
    @State private var zdfCutoffHz: Double = 1400.0
    @State private var zdfResonanceK: Double = 2.6

    /// 初始化第 14 翼录音棚声学、QRD 扩散与天文表盘视图。
    public init(palette: PolyThemePalette, isCompact: Bool) {
        self.palette = palette
        self.isCompact = isCompact
    }

    /// 渲染传声器指向性、施罗德扩散体、馆藏机芯与 C++17 ZDF/恒星时联合仪表盘。
    public var body: some View {
        let patterns = MicrophonePolarPattern.allCases
        let activePattern = patterns[min(max(0, selectedMicIndex), max(0, patterns.count - 1))]
        let calibers = GrandComplicationCalibersAndMuseumsAtlas.all24MasterworkCalibers
        let activeCaliber = calibers[min(max(0, selectedCaliberIndex), max(0, calibers.count - 1))]

        let micAudit = MicrophoneCapsuleDirectivityPolarAndProximityEffectEngine.evaluateDirectivityAndProximity(
            pattern: activePattern,
            incidenceAngleDegrees: 0.0,
            frequencyHz: 100.0,
            sourceDistanceMeters: micDistanceMeters
        )
        let qrdBlueprint = ArchitecturalDiffusersSchroederQrdAndAbsorbersEngine.designOneDimensionalQrd(
            primeOrder: qrdPrimeOrder,
            designFrequencyHz: qrdDesignFrequencyHz,
            wellWidthMillimeters: 44.0
        )
        let fdnBlueprint = WaveguidePhysicalModelingScatteringAndFdnEngine.designFdnReverbArchitecture(
            topology: .walshHadamard,
            channelCount: 8,
            minDelayMilliseconds: 23.0,
            maxDelayMilliseconds: 71.0,
            lowFrequencyRt60Seconds: 2.4,
            highFrequencyRt60Seconds: 1.1
        )
        let ephemeris = AstronomicalEphemerisSiderealAndTideDialEngine.evaluateSiderealTideAndPlanisphere(
            year: 2026,
            month: 12,
            day: 14,
            utcHours: 12.0,
            latitudeDeg: 46.2044,
            longitudeEastDeg: longitudeDegrees
        )

        VStack(alignment: .leading, spacing: 14) {
            sectionHeader(
                title: "STUDIO MICROPHONES & SCHROEDER QRD DIFFUSERS",
                subtitle: "1st-Order Polar Patterns, Spherical Proximity Effect & Prime Well Arrays"
            )

            microphonePanel(patterns: patterns, active: activePattern, audit: micAudit)
            qrdAndFdnPanel(qrd: qrdBlueprint, fdn: fdnBlueprint)

            sectionHeader(
                title: "GRAND COMPLICATION CALIBERS & SIDEREAL EPHEMERIS",
                subtitle: "24 Museum Movements, Equation of Time & ZDF Ladder Telemetry"
            )

            caliberAndEphemerisPanel(calibers: calibers, active: activeCaliber, ephemeris: ephemeris)
        }
    }

    private func sectionHeader(title: String, subtitle: String) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(title)
                .font(.system(size: 13, weight: .bold, design: .monospaced))
                .foregroundStyle(palette.accentTourbillonBrass.swiftUIColor)
            Text(subtitle)
                .font(.system(size: 11, weight: .medium, design: .monospaced))
                .foregroundStyle(palette.inkSecondary.swiftUIColor)
        }
    }

    private func microphonePanel(
        patterns: [MicrophonePolarPattern],
        active: MicrophonePolarPattern,
        audit: MicrophoneDirectivityAndProximityAudit
    ) -> some View {
        let nullLabel = active.nullAngleDegrees.map { String(format: "%.0f deg", $0) } ?? "None"
        return VStack(alignment: .leading, spacing: 10) {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(Array(patterns.enumerated()), id: \.offset) { idx, pattern in
                        Button {
                            selectedMicIndex = idx
                        } label: {
                            Text(pattern.displayName)
                                .font(.system(size: 11, weight: .semibold, design: .monospaced))
                                .foregroundStyle(idx == selectedMicIndex ? palette.onBrassInk.swiftUIColor : palette.inkPrimary.swiftUIColor)
                                .padding(.horizontal, 12)
                                .frame(minHeight: 44)
                                .background(idx == selectedMicIndex ? palette.accentTourbillonBrass.swiftUIColor : palette.cardElevated.swiftUIColor)
                                .overlay(RoundedRectangle(cornerRadius: 8).stroke(palette.bezelHairline.swiftUIColor, lineWidth: 1))
                                .clipShape(RoundedRectangle(cornerRadius: 8))
                        }
                        .buttonStyle(.plain)
                    }
                }
            }

            HStack(spacing: 12) {
                metricTile(label: "PATTERN", value: active.displayName)
                metricTile(label: "DIST FACTOR", value: String(format: "%.2fx", audit.distanceFactor))
                metricTile(label: "PROX 100HZ", value: String(format: "%+.1f dB", audit.proximityLowFrequencyBoostDb))
                if !isCompact {
                    metricTile(label: "NULL ANGLE", value: nullLabel)
                }
            }

            HStack(spacing: 10) {
                Text("MIC DISTANCE: \(String(format: "%.2f", micDistanceMeters)) m")
                    .font(.system(size: 11, weight: .medium, design: .monospaced))
                    .foregroundStyle(palette.inkSecondary.swiftUIColor)
                Slider(value: $micDistanceMeters, in: 0.05...1.50, step: 0.05)
                    .tint(palette.accentTourbillonBrass.swiftUIColor)
            }
        }
        .padding(12)
        .background(palette.panelSurface.swiftUIColor)
        .overlay(RoundedRectangle(cornerRadius: 12).stroke(palette.bezelHairline.swiftUIColor, lineWidth: 1))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private func qrdAndFdnPanel(
        qrd: SchroederDiffuserBlueprint,
        fdn: FdnReverbArchitectureBlueprint
    ) -> some View {
        let primes = [7, 11, 13, 17, 19, 23]
        return VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                ForEach(primes, id: \.self) { prime in
                    Button {
                        qrdPrimeOrder = prime
                    } label: {
                        Text("QRD-\(prime)")
                            .font(.system(size: 11, weight: .bold, design: .monospaced))
                            .foregroundStyle(prime == qrdPrimeOrder ? palette.onCeladonInk.swiftUIColor : palette.inkPrimary.swiftUIColor)
                            .padding(.horizontal, 10)
                            .frame(minWidth: 44, minHeight: 44)
                            .background(prime == qrdPrimeOrder ? palette.accentCeladonPhosphor.swiftUIColor : palette.cardElevated.swiftUIColor)
                            .overlay(RoundedRectangle(cornerRadius: 8).stroke(palette.bezelHairline.swiftUIColor, lineWidth: 1))
                            .clipShape(RoundedRectangle(cornerRadius: 8))
                    }
                    .buttonStyle(.plain)
                }
            }

            HStack(spacing: 12) {
                metricTile(label: "MAX WELL DEPTH", value: String(format: "%.1f mm", qrd.maxWellDepthMillimeters))
                metricTile(label: "DIFFUSION", value: String(format: "%.2f", qrd.estimatedDiffusionCoefficient))
                metricTile(label: "FDN ORTHO ERR", value: String(format: "%.1e", fdn.orthogonalityFrobeniusError))
                if !isCompact {
                    metricTile(label: "MODAL DENSITY", value: String(format: "%.2f /Hz", fdn.modalDensityModesPerHz))
                }
            }

            HStack(spacing: 10) {
                Text("QRD F0: \(Int(qrdDesignFrequencyHz)) Hz")
                    .font(.system(size: 11, weight: .medium, design: .monospaced))
                    .foregroundStyle(palette.inkSecondary.swiftUIColor)
                Slider(value: $qrdDesignFrequencyHz, in: 250.0...1200.0, step: 25.0)
                    .tint(palette.accentCeladonPhosphor.swiftUIColor)
            }
        }
        .padding(12)
        .background(palette.panelSurface.swiftUIColor)
        .overlay(RoundedRectangle(cornerRadius: 12).stroke(palette.bezelHairline.swiftUIColor, lineWidth: 1))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private func caliberAndEphemerisPanel(
        calibers: [GrandComplicationCaliberEntry],
        active: GrandComplicationCaliberEntry,
        ephemeris: AstronomicalSiderealAndTideReport
    ) -> some View {
        let zdfDesign = ClassicalAnalogPrototypeFilterAndZdfLadderEngine.designDigitalLowPassFilter(
            family: .butterworth,
            order: 4,
            cutoffFrequencyHz: zdfCutoffHz,
            sampleRateHz: 48_000.0
        )

        return VStack(alignment: .leading, spacing: 10) {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(Array(calibers.enumerated()), id: \.offset) { idx, cal in
                        Button {
                            selectedCaliberIndex = idx
                        } label: {
                            Text(cal.caliberTitle)
                                .font(.system(size: 11, weight: .semibold, design: .monospaced))
                                .foregroundStyle(idx == selectedCaliberIndex ? palette.onBrassInk.swiftUIColor : palette.inkPrimary.swiftUIColor)
                                .padding(.horizontal, 12)
                                .frame(minHeight: 44)
                                .background(idx == selectedCaliberIndex ? palette.accentTourbillonBrass.swiftUIColor : palette.cardElevated.swiftUIColor)
                                .overlay(RoundedRectangle(cornerRadius: 8).stroke(palette.bezelHairline.swiftUIColor, lineWidth: 1))
                                .clipShape(RoundedRectangle(cornerRadius: 8))
                        }
                        .buttonStyle(.plain)
                    }
                }
            }

            HStack(spacing: 12) {
                metricTile(label: "COMPLICATIONS", value: "\(active.complicationCount) · \(active.componentCount) pts")
                metricTile(label: "GMST / LST", value: String(format: "%.2fh / %.2fh", ephemeris.greenwichMeanSiderealHours, ephemeris.localMeanSiderealHours))
                metricTile(label: "EQ OF TIME", value: String(format: "%+.2f min", ephemeris.totalEquationOfTimeMinutes))
                if !isCompact {
                    metricTile(label: "BW4 GRP DELAY", value: String(format: "%.2f ms", zdfDesign.cutoffGroupDelayMilliseconds))
                }
            }

            HStack(spacing: 10) {
                Text("ZDF CUTOFF: \(Int(zdfCutoffHz)) Hz · K=\(String(format: "%.1f", zdfResonanceK))")
                    .font(.system(size: 11, weight: .medium, design: .monospaced))
                    .foregroundStyle(palette.inkSecondary.swiftUIColor)
                Slider(value: $zdfCutoffHz, in: 120.0...8000.0, step: 40.0)
                    .tint(palette.accentTourbillonBrass.swiftUIColor)
            }

            HStack(spacing: 10) {
                Text("OBSERVER LON: \(String(format: "%+.1f°", longitudeDegrees))")
                    .font(.system(size: 11, weight: .medium, design: .monospaced))
                    .foregroundStyle(palette.inkSecondary.swiftUIColor)
                Slider(value: $longitudeDegrees, in: -180.0...180.0, step: 1.0)
                    .tint(palette.accentCeladonPhosphor.swiftUIColor)
            }
        }
        .padding(12)
        .background(palette.panelSurface.swiftUIColor)
        .overlay(RoundedRectangle(cornerRadius: 12).stroke(palette.bezelHairline.swiftUIColor, lineWidth: 1))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private func metricTile(label: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(label)
                .font(.system(size: 9, weight: .bold, design: .monospaced))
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
