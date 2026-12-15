import SwiftUI

/// 【职责说明】：渲染科学天文台第 3 翼——120Hz Metal GPU 物理场（克拉尼板/弯曲波/游丝/星历/球谐）、韦伯斯特 24 段号筒声阻抗、16 弦共鸣琴马与马林巴拱形切削台。
/// 【设计模式】：硬件加速物理场与连续介质制琴组合视图（Continuum Luthiery & Metal GPU Wing）。
/// 【设计原则】：遵循单一职责原则（SRP），所有图谱消费缓存快照，纯英文界面标签且全部触控热区 `>= 44×44pt`。
public struct ObservatoryLuthieryWingView: View {
    @Bindable private var viewModel: ObservatorySessionViewModel
    private let palette: PolyThemePalette
    private let isCompact: Bool

    private static let boreProfileNames: [String] = [
        "Cylindrical Clarinet",
        "Conical Oboe",
        "Bessel Trumpet Bell",
        "Catenoidal Horn",
        "Black Forest Wood Horn",
        "Exponential Acoustic"
    ]

    /// 构造第 3 翼连续介质制琴与 Metal 物理场视图
    public init(
        viewModel: ObservatorySessionViewModel,
        palette: PolyThemePalette,
        isCompact: Bool
    ) {
        self.viewModel = viewModel
        self.palette = palette
        self.isCompact = isCompact
    }

    /// 渲染 GPU 物理场视口、韦伯斯特阻抗曲线、16 弦共鸣柱状图与马林巴拱形剖面
    public var body: some View {
        let webster = viewModel.websterAndSympatheticSnapshot
        let materials = TonewoodMetallurgyAndArchVoicingAtlas.all36Materials
        let activeMat = materials[min(max(viewModel.selectedMaterialIndex, 0), max(0, materials.count - 1))]
        let arch = viewModel.tonebarBlueprint

        VStack(alignment: .leading, spacing: 14) {
            // Metal GPU 五大物理场模式切换条
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("GPU MULTIPHYSICS SHADER VIEWPORT (DRAG PROBE)")
                        .font(.system(size: 11, weight: .bold, design: .monospaced))
                        .foregroundStyle(palette.accentTourbillonBrass.swiftUIColor)
                    Spacer()
                    Button {
                        viewModel.isGpuFieldPaused.toggle()
                    } label: {
                        Text(viewModel.isGpuFieldPaused ? "RESUME GPU" : "PAUSE GPU")
                            .font(.system(size: 11, weight: .bold, design: .monospaced))
                            .foregroundStyle(palette.inkPrimary.swiftUIColor)
                            .padding(.horizontal, 12)
                            .frame(minHeight: 44)
                            .background(palette.cardElevated.swiftUIColor)
                            .overlay(RoundedRectangle(cornerRadius: 8).stroke(palette.bezelHairline.swiftUIColor, lineWidth: 1))
                            .clipShape(RoundedRectangle(cornerRadius: 8))
                    }
                    .buttonStyle(.plain)
                }

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(ObservatoryGpuFieldMode.allCases) { mode in
                            let selected = (mode == viewModel.gpuFieldMode)
                            Button {
                                viewModel.gpuFieldMode = mode
                            } label: {
                                Text(mode.englishTitle)
                                    .font(.system(size: 11, weight: .semibold, design: .monospaced))
                                    .foregroundStyle(selected ? palette.onBrassInk.swiftUIColor : palette.inkPrimary.swiftUIColor)
                                    .padding(.horizontal, 12)
                                    .frame(minHeight: 44)
                                    .background(selected ? palette.accentTourbillonBrass.swiftUIColor : palette.cardElevated.swiftUIColor)
                                    .overlay(RoundedRectangle(cornerRadius: 8).stroke(palette.bezelHairline.swiftUIColor, lineWidth: 1))
                                    .clipShape(RoundedRectangle(cornerRadius: 8))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }

                MetalObservatoryShaderHostView(
                    configuration: viewModel.currentGpuFieldConfiguration,
                    palette: palette
                ) { normalizedPoint in
                    viewModel.strikeProbePoint = normalizedPoint
                }
                .frame(height: isCompact ? 220 : 270)
            }
            .padding(12)
            .background(palette.panelSurface.swiftUIColor)
            .overlay(RoundedRectangle(cornerRadius: 12).stroke(palette.bezelHairline.swiftUIColor, lineWidth: 1))
            .clipShape(RoundedRectangle(cornerRadius: 12))

            // 顶部 4 格韦伯斯特与共鸣琴马核心指标
            LazyVGrid(
                columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: isCompact ? 2 : 4),
                spacing: 8
            ) {
                ObservatoryTelemetryBadge(
                    label: "Benade Bell Cutoff",
                    value: String(format: "%.0f Hz", webster.benadeBellCutoffHz),
                    accentColor: palette.accentTourbillonBrass.swiftUIColor,
                    palette: palette
                )
                ObservatoryTelemetryBadge(
                    label: "Peak2/Peak1 Ratio",
                    value: String(format: "%.3f · %.1f c", webster.secondToFirstPeakRatio, webster.harmonicAlignmentRmsCents),
                    accentColor: palette.accentCeladonPhosphor.swiftUIColor,
                    palette: palette
                )
                ObservatoryTelemetryBadge(
                    label: "Weinreich Dual Slope",
                    value: String(format: "%.1f / %.1f dB/s", webster.promptDecaySlopeDbPerSec, webster.aftersoundDecaySlopeDbPerSec),
                    accentColor: palette.accentCopperHarmonic.swiftUIColor,
                    palette: palette
                )
                ObservatoryTelemetryBadge(
                    label: "Cymbal Bloom Shift",
                    value: String(format: "%.0f -> %.0f Hz", webster.cymbalInitialCentroidHz, webster.cymbalBloomPeakCentroidHz),
                    accentColor: palette.accentCobaltGear.swiftUIColor,
                    palette: palette
                )
            }

            // 韦伯斯特 24 段声阻抗曲线 + 16 弦共鸣桥分布双画布
            Group {
                if isCompact {
                    VStack(spacing: 12) {
                        websterImpedanceCurveCard(webster: webster)
                        sympathetic16StringBridgeCard(webster: webster)
                    }
                } else {
                    HStack(spacing: 12) {
                        websterImpedanceCurveCard(webster: webster)
                        sympathetic16StringBridgeCard(webster: webster)
                    }
                }
            }

            // 马林巴 1:4:10 拱形切削剖面与 36 琴木/青铜材料选择
            marimbaArchVoicingCard(materials: materials, activeMat: activeMat, arch: arch)

            // 连续介质参数调节区
            VStack(alignment: .leading, spacing: 6) {
                Text("BORE, REED, SYMPATHETIC BRIDGE & PLATE CONTROLS")
                    .font(.system(size: 11, weight: .bold, design: .monospaced))
                    .foregroundStyle(palette.accentTourbillonBrass.swiftUIColor)

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(Array(Self.boreProfileNames.enumerated()), id: \.offset) { idx, name in
                            let selected = (idx == viewModel.websterBoreProfileIndex)
                            Button {
                                viewModel.websterBoreProfileIndex = idx
                                viewModel.recomputeContinuumLuthieryLab()
                            } label: {
                                Text(name)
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

                ObservatoryPrecisionSliderRow(
                    title: "Chladni Mode Order m",
                    formattedValue: String(format: "%.0f", viewModel.chladniModeM),
                    value: $viewModel.chladniModeM,
                    range: 1.0...7.0,
                    step: 1.0,
                    palette: palette
                ) { }

                ObservatoryPrecisionSliderRow(
                    title: "Chladni Mode Order n",
                    formattedValue: String(format: "%.0f", viewModel.chladniModeN),
                    value: $viewModel.chladniModeN,
                    range: 1.0...7.0,
                    step: 1.0,
                    palette: palette
                ) { }

                ObservatoryPrecisionSliderRow(
                    title: "Mouth Blowing Pressure",
                    formattedValue: String(format: "%.0f Pa", viewModel.blowingPressurePa),
                    value: $viewModel.blowingPressurePa,
                    range: 400.0...8500.0,
                    step: 100.0,
                    palette: palette
                ) {
                    viewModel.recomputeContinuumLuthieryLab()
                }

                ObservatoryPrecisionSliderRow(
                    title: "Sympathetic Bridge Compliance",
                    formattedValue: String(format: "%.2f", viewModel.bridgeCompliance),
                    value: $viewModel.bridgeCompliance,
                    range: 0.05...0.90,
                    step: 0.02,
                    palette: palette
                ) {
                    viewModel.recomputeContinuumLuthieryLab()
                }

                ObservatoryPrecisionSliderRow(
                    title: "Sitar Jawari Parabolic Curvature",
                    formattedValue: String(format: "%.2f", viewModel.jawariCurvature),
                    value: $viewModel.jawariCurvature,
                    range: 0.0...1.0,
                    step: 0.02,
                    palette: palette
                ) {
                    viewModel.recomputeContinuumLuthieryLab()
                }
            }
            .padding(12)
            .background(palette.panelSurface.swiftUIColor)
            .overlay(RoundedRectangle(cornerRadius: 12).stroke(palette.bezelHairline.swiftUIColor, lineWidth: 1))
            .clipShape(RoundedRectangle(cornerRadius: 12))
        }
    }

    private func websterImpedanceCurveCard(webster: WebsterAndSympatheticSnapshot) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("24-SEGMENT WEBSTER INPUT IMPEDANCE")
                    .font(.system(size: 11, weight: .bold, design: .monospaced))
                    .foregroundStyle(palette.accentCeladonPhosphor.swiftUIColor)
                Spacer()
                Text(webster.reedIsSelfSustaining ? "OSCILLATING" : "SUB-THRESHOLD")
                    .font(.system(size: 10, weight: .bold, design: .monospaced))
                    .foregroundStyle(webster.reedIsSelfSustaining ? palette.accentCeladonPhosphor.swiftUIColor : palette.accentCopperHarmonic.swiftUIColor)
            }

            Canvas { context, size in
                let pts = webster.impedanceCurveDb
                guard pts.count > 1 else { return }
                let minDb = pts.min() ?? -30.0
                let maxDb = max(minDb + 6.0, pts.max() ?? 30.0)
                var path = Path()
                for (i, db) in pts.enumerated() {
                    let x = CGFloat(i) / CGFloat(pts.count - 1) * size.width
                    let norm = (db - minDb) / (maxDb - minDb)
                    let y = size.height - CGFloat(norm) * (size.height * 0.84) - 8
                    if i == 0 {
                        path.move(to: CGPoint(x: x, y: y))
                    } else {
                        path.addLine(to: CGPoint(x: x, y: y))
                    }
                }
                context.stroke(path, with: .color(palette.accentCeladonPhosphor.swiftUIColor), lineWidth: 1.8)
            }
            .frame(height: 150)
            .background(palette.chassisVoid.swiftUIColor)
            .clipShape(RoundedRectangle(cornerRadius: 8))

            Text(
                String(
                    format: "f1 %.1f Hz · Reed Thresh %.0f Pa · Shock Sigma %.2f",
                    webster.firstImpedancePeakHz,
                    webster.reedThresholdPressurePa,
                    webster.brassinessSteepeningIndex
                )
            )
            .font(.system(size: 10, weight: .medium, design: .monospaced))
            .foregroundStyle(palette.inkSecondary.swiftUIColor)
        }
        .padding(12)
        .background(palette.panelSurface.swiftUIColor)
        .overlay(RoundedRectangle(cornerRadius: 12).stroke(palette.bezelHairline.swiftUIColor, lineWidth: 1))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private func sympathetic16StringBridgeCard(webster: WebsterAndSympatheticSnapshot) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("16-STRING SYMPATHETIC TARAF BRIDGE")
                    .font(.system(size: 11, weight: .bold, design: .monospaced))
                    .foregroundStyle(palette.accentTourbillonBrass.swiftUIColor)
                Spacer()
                Text(String(format: "Jawari +%.0f Hz", webster.jawariCentroidBoostHz))
                    .font(.system(size: 10, weight: .semibold, design: .monospaced))
                    .foregroundStyle(palette.inkSecondary.swiftUIColor)
            }

            Canvas { context, size in
                let rms = webster.perStringSympatheticRms
                guard !rms.isEmpty else { return }
                let maxVal = max(0.001, rms.max() ?? 1.0)
                let colW = size.width / CGFloat(rms.count)
                for (idx, v) in rms.enumerated() {
                    let h = CGFloat(v / maxVal) * (size.height - 16)
                    let rect = CGRect(
                        x: CGFloat(idx) * colW + 2,
                        y: size.height - h - 6,
                        width: max(3, colW - 4),
                        height: max(2, h)
                    )
                    let color = idx == 0
                        ? palette.accentCopperHarmonic.swiftUIColor
                        : palette.accentTourbillonBrass.swiftUIColor
                    context.fill(Path(rect), with: .color(color))
                }
            }
            .frame(height: 150)
            .background(palette.chassisVoid.swiftUIColor)
            .clipShape(RoundedRectangle(cornerRadius: 8))

            Text(
                String(
                    format: "Transfer %.1f%% · Cymbal Cascade %.1f ms · Symplectic Drift %.3f%%",
                    webster.sympatheticEnergyTransferRatio * 100.0,
                    webster.cymbalCascadeRiseTimeMs,
                    webster.cymbalSymplecticDriftPercent
                )
            )
            .font(.system(size: 10, weight: .medium, design: .monospaced))
            .foregroundStyle(palette.inkSecondary.swiftUIColor)
        }
        .padding(12)
        .background(palette.panelSurface.swiftUIColor)
        .overlay(RoundedRectangle(cornerRadius: 12).stroke(palette.bezelHairline.swiftUIColor, lineWidth: 1))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private func marimbaArchVoicingCard(
        materials: [MetallurgicalAndTonewoodEntry],
        activeMat: MetallurgicalAndTonewoodEntry,
        arch: TonebarArchVoicingBlueprint
    ) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("1:4:10 MARIMBA ARCH VOICER & 36-MATERIAL ATLAS")
                    .font(.system(size: 11, weight: .bold, design: .monospaced))
                    .foregroundStyle(palette.accentTourbillonBrass.swiftUIColor)
                Spacer()
                Text(String(format: "Tube %.0f mm", arch.stoppedResonatorTubeLengthMm))
                    .font(.system(size: 10, weight: .semibold, design: .monospaced))
                    .foregroundStyle(palette.inkSecondary.swiftUIColor)
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(Array(materials.prefix(12).enumerated()), id: \.element.id) { idx, mat in
                        let selected = (idx == viewModel.selectedMaterialIndex)
                        Button {
                            viewModel.selectedMaterialIndex = idx
                            viewModel.recomputeContinuumLuthieryLab()
                        } label: {
                            Text(mat.materialTitle)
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
                let prof = arch.thicknessProfile33Points
                guard prof.count > 1 else { return }
                var barShape = Path()
                barShape.move(to: CGPoint(x: 8, y: 12))
                barShape.addLine(to: CGPoint(x: size.width - 8, y: 12))
                for i in stride(from: prof.count - 1, through: 0, by: -1) {
                    let x = 8 + CGFloat(i) / CGFloat(prof.count - 1) * (size.width - 16)
                    let thickness = CGFloat(prof[i]) * (size.height - 24)
                    barShape.addLine(to: CGPoint(x: x, y: 12 + thickness))
                }
                barShape.closeSubpath()
                context.fill(barShape, with: .color(palette.accentTourbillonBrass.swiftUIColor.opacity(0.32)))
                context.stroke(barShape, with: .color(palette.accentTourbillonBrass.swiftUIColor), lineWidth: 1.8)
            }
            .frame(height: 80)
            .background(palette.chassisVoid.swiftUIColor)
            .clipShape(RoundedRectangle(cornerRadius: 8))

            Text(
                String(
                    format: "%@ · E_L %.1f GPa · 2nd Err %+.1f c · 3rd Err %+.1f c",
                    activeMat.materialTitle,
                    activeMat.longitudinalYoungsGPa,
                    arch.secondPartialTuningErrorCents,
                    arch.thirdPartialTuningErrorCents
                )
            )
            .font(.system(size: 10, weight: .medium, design: .monospaced))
            .foregroundStyle(palette.inkSecondary.swiftUIColor)
        }
        .padding(12)
        .background(palette.panelSurface.swiftUIColor)
        .overlay(RoundedRectangle(cornerRadius: 12).stroke(palette.bezelHairline.swiftUIColor, lineWidth: 1))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

/// 【职责说明】：渲染科学天文台第 4 翼——56 部微音律历史论著循环音差与 12 大三度调性色彩柱图、Erv Wilson CPS 多胞体晶格与 Harry Partch 奇限调性菱形。
/// 【设计模式】：微音律几何与历史律制分析视图（Microtonal 56-Treatise & CPS Polytope Wing）。
/// 【设计原则】：遵循单一职责原则（SRP），零 `View.body` 物理运算，纯英文工程标签并满足 `>= 44×44pt` 触控热区。
public struct ObservatoryMicrotonalWingView: View {
    @Bindable private var viewModel: ObservatorySessionViewModel
    private let palette: PolyThemePalette
    private let isCompact: Bool

    private static let keyNames12: [String] = ["C", "G", "D", "A", "E", "B", "F#", "Db", "Ab", "Eb", "Bb", "F"]

    /// 构造第 4 翼微音律与多胞体工作台
    public init(
        viewModel: ObservatorySessionViewModel,
        palette: PolyThemePalette,
        isCompact: Bool
    ) {
        self.viewModel = viewModel
        self.palette = palette
        self.isCompact = isCompact
    }

    /// 渲染 56 论著浏览器、12 调性色彩图、Wilson CPS 多胞体与 Partch 调性菱形
    public var body: some View {
        let allTreatises = BaroqueModernAndNonOctaveTreatises.all56Treatises
        let activeEntry = allTreatises[min(max(viewModel.selectedTreatiseIndex, 0), max(0, allTreatises.count - 1))]
        let audit = viewModel.treatiseCommaAudit
        let cps = viewModel.cpsPolytopeGraph
        let diamond = viewModel.partchDiamond

        VStack(alignment: .leading, spacing: 14) {
            // 56 部历史律制论著选择器
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("56-TREATISE HISTORICAL TUNING COMPENDIUM")
                        .font(.system(size: 11, weight: .bold, design: .monospaced))
                        .foregroundStyle(palette.accentTourbillonBrass.swiftUIColor)
                    Spacer()
                    Text("\(activeEntry.id) · \(activeEntry.theoristOrTradition), \(activeEntry.historicalYearLabel)")
                        .font(.system(size: 11, weight: .semibold, design: .monospaced))
                        .foregroundStyle(palette.inkSecondary.swiftUIColor)
                }

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(Array(allTreatises.enumerated()), id: \.element.id) { idx, entry in
                            let selected = (idx == viewModel.selectedTreatiseIndex)
                            Button {
                                viewModel.selectedTreatiseIndex = idx
                                viewModel.recomputeMicrotonalLab()
                            } label: {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(entry.englishTitle)
                                        .font(.system(size: 12, weight: .semibold))
                                        .foregroundStyle(selected ? palette.onBrassInk.swiftUIColor : palette.inkPrimary.swiftUIColor)
                                        .lineLimit(1)
                                    Text("\(entry.id) · \(entry.degreeCount)-Tone")
                                        .font(.system(size: 10, weight: .medium, design: .monospaced))
                                        .foregroundStyle(selected ? palette.onBrassInk.swiftUIColor.opacity(0.85) : palette.inkSecondary.swiftUIColor)
                                }
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .frame(minHeight: 44)
                                .background(selected ? palette.accentTourbillonBrass.swiftUIColor : palette.cardElevated.swiftUIColor)
                                .overlay(RoundedRectangle(cornerRadius: 8).stroke(palette.bezelHairline.swiftUIColor, lineWidth: 1))
                                .clipShape(RoundedRectangle(cornerRadius: 8))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }
            .padding(12)
            .background(palette.panelSurface.swiftUIColor)
            .overlay(RoundedRectangle(cornerRadius: 12).stroke(palette.bezelHairline.swiftUIColor, lineWidth: 1))
            .clipShape(RoundedRectangle(cornerRadius: 12))

            // 4 格微音律核心审计指标
            LazyVGrid(
                columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: isCompact ? 2 : 4),
                spacing: 8
            ) {
                ObservatoryTelemetryBadge(
                    label: "Circulating Status",
                    value: audit.isFullyCirculatingWithoutWolf ? "WOLF-FREE" : "HAS WOLF 5TH",
                    accentColor: audit.isFullyCirculatingWithoutWolf
                        ? palette.accentCeladonPhosphor.swiftUIColor
                        : palette.accentCopperHarmonic.swiftUIColor,
                    palette: palette
                )
                ObservatoryTelemetryBadge(
                    label: "Key Color StdDev",
                    value: String(format: "%.2f cents", audit.keyColorContrastStdDevCents),
                    accentColor: palette.accentTourbillonBrass.swiftUIColor,
                    palette: palette
                )
                ObservatoryTelemetryBadge(
                    label: "CPS Polytope",
                    value: "\(cps.polytopeName) (\(cps.vertices.count)V/\(cps.edges.count)E)",
                    accentColor: palette.accentCobaltGear.swiftUIColor,
                    palette: palette
                )
                ObservatoryTelemetryBadge(
                    label: "Partch Diamond",
                    value: "\(diamond.oddLimit)-Limit · \(diamond.uniqueSortedRatios.count) Ratios",
                    accentColor: palette.accentCeladonPhosphor.swiftUIColor,
                    palette: palette
                )
            }

            // 12 大三度调性色彩柱图
            VStack(alignment: .leading, spacing: 8) {
                Text("12 MAJOR-THIRD KEY COLOR DEVIATIONS FROM 5:4 JUST (CENTS)")
                    .font(.system(size: 11, weight: .bold, design: .monospaced))
                    .foregroundStyle(palette.accentCeladonPhosphor.swiftUIColor)

                Canvas { context, size in
                    let errs = audit.twelveMajorThirdErrorsFromJustCents
                    guard !errs.isEmpty else { return }
                    let maxAbs = max(25.0, errs.map { abs($0) }.max() ?? 30.0)
                    let colW = size.width / CGFloat(errs.count)
                    for (idx, val) in errs.enumerated() {
                        let norm = min(1.0, abs(val) / maxAbs)
                        let h = CGFloat(norm) * (size.height - 20)
                        let rect = CGRect(
                            x: CGFloat(idx) * colW + 4,
                            y: size.height - h - 10,
                            width: max(4, colW - 8),
                            height: max(3, h)
                        )
                        let barColor: Color = abs(val) < 8.0
                            ? palette.accentCeladonPhosphor.swiftUIColor
                            : (abs(val) < 16.0 ? palette.accentTourbillonBrass.swiftUIColor : palette.accentCopperHarmonic.swiftUIColor)
                        context.fill(Path(rect), with: .color(barColor))
                    }
                }
                .frame(height: 110)
                .background(palette.chassisVoid.swiftUIColor)
                .clipShape(RoundedRectangle(cornerRadius: 8))

                HStack(spacing: 4) {
                    ForEach(Self.keyNames12, id: \.self) { name in
                        Text(name)
                            .font(.system(size: 10, weight: .semibold, design: .monospaced))
                            .foregroundStyle(palette.inkSecondary.swiftUIColor)
                            .frame(maxWidth: .infinity)
                    }
                }
            }
            .padding(12)
            .background(palette.panelSurface.swiftUIColor)
            .overlay(RoundedRectangle(cornerRadius: 12).stroke(palette.bezelHairline.swiftUIColor, lineWidth: 1))
            .clipShape(RoundedRectangle(cornerRadius: 12))

            // Wilson CPS 多胞体晶格与 Partch 奇限切换
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Text("ERV WILSON CPS POLYTOPE & PARTCH TONALITY DIAMOND")
                        .font(.system(size: 11, weight: .bold, design: .monospaced))
                        .foregroundStyle(palette.accentTourbillonBrass.swiftUIColor)
                    Spacer()
                    HStack(spacing: 8) {
                        Button {
                            viewModel.cpsCombinationOrderK = (viewModel.cpsCombinationOrderK == 2) ? 3 : 2
                            viewModel.recomputeMicrotonalLab()
                        } label: {
                            Text(viewModel.cpsCombinationOrderK == 2 ? "HEXANY (2 OF 4)" : "EIKOSANY (3 OF 6)")
                                .font(.system(size: 11, weight: .bold, design: .monospaced))
                                .foregroundStyle(palette.onBrassInk.swiftUIColor)
                                .padding(.horizontal, 12)
                                .frame(minHeight: 44)
                                .background(palette.accentTourbillonBrass.swiftUIColor)
                                .clipShape(RoundedRectangle(cornerRadius: 8))
                        }
                        .buttonStyle(.plain)

                        Button {
                            viewModel.partchOddLimit = (viewModel.partchOddLimit == 11) ? 7 : (viewModel.partchOddLimit + 2)
                            viewModel.recomputeMicrotonalLab()
                        } label: {
                            Text("\(viewModel.partchOddLimit)-LIMIT")
                                .font(.system(size: 11, weight: .bold, design: .monospaced))
                                .foregroundStyle(palette.inkPrimary.swiftUIColor)
                                .padding(.horizontal, 12)
                                .frame(minHeight: 44)
                                .background(palette.cardElevated.swiftUIColor)
                                .overlay(RoundedRectangle(cornerRadius: 8).stroke(palette.bezelHairline.swiftUIColor, lineWidth: 1))
                                .clipShape(RoundedRectangle(cornerRadius: 8))
                        }
                        .buttonStyle(.plain)
                    }
                }

                Canvas { context, size in
                    let center = CGPoint(x: size.width * 0.5, y: size.height * 0.5)
                    let scale = min(size.width, size.height) * 0.36

                    func project(_ pos: [Double]) -> CGPoint {
                        let x = pos.count > 0 ? pos[0] : 0.0
                        let y = pos.count > 1 ? pos[1] : 0.0
                        let z = pos.count > 2 ? pos[2] : 0.0
                        let isoX = x * 0.86 - z * 0.50
                        let isoY = y * 0.88 + z * 0.35
                        return CGPoint(
                            x: center.x + CGFloat(isoX) * scale,
                            y: center.y - CGFloat(isoY) * scale
                        )
                    }

                    for edge in cps.edges {
                        guard edge.fromVertex < cps.vertices.count,
                              edge.toVertex < cps.vertices.count else { continue }
                        var line = Path()
                        line.move(to: project(cps.vertices[edge.fromVertex].position3D))
                        line.addLine(to: project(cps.vertices[edge.toVertex].position3D))
                        context.stroke(line, with: .color(palette.accentCobaltGear.swiftUIColor.opacity(0.65)), lineWidth: 1.4)
                    }

                    for vertex in cps.vertices {
                        let pt = project(vertex.position3D)
                        let rect = CGRect(x: pt.x - 4.5, y: pt.y - 4.5, width: 9, height: 9)
                        context.fill(Path(ellipseIn: rect), with: .color(palette.accentTourbillonBrass.swiftUIColor))
                    }
                }
                .frame(height: 195)
                .background(palette.chassisVoid.swiftUIColor)
                .clipShape(RoundedRectangle(cornerRadius: 8))
            }
            .padding(12)
            .background(palette.panelSurface.swiftUIColor)
            .overlay(RoundedRectangle(cornerRadius: 12).stroke(palette.bezelHairline.swiftUIColor, lineWidth: 1))
            .clipShape(RoundedRectangle(cornerRadius: 12))
        }
    }
}
