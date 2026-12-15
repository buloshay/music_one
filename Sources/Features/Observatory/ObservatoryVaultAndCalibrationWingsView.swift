import SwiftUI

/// 【职责说明】：渲染科学天文台第 7 翼——176 机芯扩展典藏检索、8 锚点 Shepard 测地线二维变形盘、4 关键帧 Catmull-Rom 样条与盲眼钟表匠遗传育种台。
/// 【设计模式】：扩展典藏与进化变形交互工作台（176-Mechanism Vault & Genetic Morpher Wing）。
/// 【设计原则】：遵循单一职责原则（SRP），支持将任意扩展机芯或进化子代一键推送至主引擎加载，零 `View.body` 物理运算。
public struct ObservatoryExpansionVaultWingView: View {
    @Bindable private var viewModel: ObservatorySessionViewModel
    private let palette: PolyThemePalette
    private let isCompact: Bool
    private let onLoadMechanismPreset: (HorologyMechanismPreset) -> Void

    /// 构造第 7 翼扩展机芯典藏与遗传变形工作台
    public init(
        viewModel: ObservatorySessionViewModel,
        palette: PolyThemePalette,
        isCompact: Bool,
        onLoadMechanismPreset: @escaping (HorologyMechanismPreset) -> Void
    ) {
        self.viewModel = viewModel
        self.palette = palette
        self.isCompact = isCompact
        self.onLoadMechanismPreset = onLoadMechanismPreset
    }

    /// 渲染 8 锚点 Shepard 变形盘、Catmull-Rom 时间轴、盲眼钟表匠族群与 128 扩展机芯检索网格
    public var body: some View {
        let filtered = viewModel.filteredExpansionEntries
        let spline = viewModel.splineSnapshot

        VStack(alignment: .leading, spacing: 14) {
            // 顶部 4 格典藏与变形指标
            LazyVGrid(
                columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: isCompact ? 2 : 4),
                spacing: 8
            ) {
                ObservatoryTelemetryBadge(
                    label: "Unified Vault",
                    value: "\(StudioExpansionArchiveEngine.unified176Presets.count) Mechanisms",
                    accentColor: palette.accentTourbillonBrass.swiftUIColor,
                    palette: palette
                )
                ObservatoryTelemetryBadge(
                    label: "Filtered Results",
                    value: "\(filtered.count) Expansion",
                    accentColor: palette.accentCeladonPhosphor.swiftUIColor,
                    palette: palette
                )
                ObservatoryTelemetryBadge(
                    label: "Spline Velocity",
                    value: String(format: "Seg %d · %.2f", spline.activeSegmentIndex + 1, spline.normalizedVelocityNorm),
                    accentColor: palette.accentCobaltGear.swiftUIColor,
                    palette: palette
                )
                ObservatoryTelemetryBadge(
                    label: "Evolution Gen",
                    value: "Gen \(viewModel.evolutionGenerationIndex) · 6 Offspring",
                    accentColor: palette.accentCopperHarmonic.swiftUIColor,
                    palette: palette
                )
            }

            // Shepard 8 锚点二维变形盘 + 盲眼钟表匠遗传育种卡
            Group {
                if isCompact {
                    VStack(spacing: 12) {
                        shepardEightAnchorMorphPadCard()
                        blindWatchmakerEvolutionCard()
                    }
                } else {
                    HStack(alignment: .top, spacing: 12) {
                        shepardEightAnchorMorphPadCard()
                        blindWatchmakerEvolutionCard()
                    }
                }
            }

            // Catmull-Rom 4 关键帧连续样条控制卡
            VStack(alignment: .leading, spacing: 8) {
                Text("4-KEYFRAME CATMULL-ROM PARAMETER SPLINE")
                    .font(.system(size: 11, weight: .bold, design: .monospaced))
                    .foregroundStyle(palette.accentCobaltGear.swiftUIColor)

                ObservatoryPrecisionSliderRow(
                    title: "Spline Timeline Progress u",
                    formattedValue: String(format: "%.2f (Seg %d)", viewModel.splineProgressU, spline.activeSegmentIndex + 1),
                    value: $viewModel.splineProgressU,
                    range: 0.0...1.0,
                    step: 0.01,
                    palette: palette
                ) {
                    viewModel.recomputeMorphAndSpline()
                }
            }
            .padding(12)
            .background(palette.panelSurface.swiftUIColor)
            .overlay(RoundedRectangle(cornerRadius: 12).stroke(palette.bezelHairline.swiftUIColor, lineWidth: 1))
            .clipShape(RoundedRectangle(cornerRadius: 12))

            // 128 扩展机芯 8 卷过滤与加载卡片网格
            VStack(alignment: .leading, spacing: 10) {
                Text("128-MECHANISM EXPANSION ARCHIVE (VOLUMES I - VIII)")
                    .font(.system(size: 11, weight: .bold, design: .monospaced))
                    .foregroundStyle(palette.accentTourbillonBrass.swiftUIColor)

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        volumeFilterChip(title: "All 8 Volumes", volume: nil)
                        ForEach(StudioExpansionVolumeID.allCases) { vol in
                            volumeFilterChip(title: vol.englishVolumeTitle, volume: vol)
                        }
                    }
                }

                LazyVGrid(
                    columns: Array(repeating: GridItem(.flexible(), spacing: 10), count: isCompact ? 1 : 2),
                    spacing: 10
                ) {
                    ForEach(filtered.prefix(24)) { entry in
                        HStack(spacing: 10) {
                            VStack(alignment: .leading, spacing: 3) {
                                Text(entry.mechanismPreset.englishTitle)
                                    .font(.system(size: 13, weight: .semibold))
                                    .foregroundStyle(palette.inkPrimary.swiftUIColor)
                                    .lineLimit(1)
                                Text("\(entry.linkedEscapementID) · \(entry.linkedTreatiseID) · \(entry.linkedArchitecturalSpaceID)")
                                    .font(.system(size: 10, weight: .medium, design: .monospaced))
                                    .foregroundStyle(palette.inkSecondary.swiftUIColor)
                                    .lineLimit(1)
                            }
                            Spacer(minLength: 6)
                            Button {
                                onLoadMechanismPreset(entry.mechanismPreset)
                                viewModel.statusBannerMessage = "Loaded \(entry.mechanismPreset.englishTitle)"
                            } label: {
                                Text("LOAD")
                                    .font(.system(size: 11, weight: .bold, design: .monospaced))
                                    .foregroundStyle(palette.onBrassInk.swiftUIColor)
                                    .padding(.horizontal, 12)
                                    .frame(minHeight: 44)
                                    .background(palette.accentTourbillonBrass.swiftUIColor)
                                    .clipShape(RoundedRectangle(cornerRadius: 8))
                            }
                            .buttonStyle(.plain)
                        }
                        .padding(10)
                        .background(palette.cardElevated.swiftUIColor)
                        .overlay(RoundedRectangle(cornerRadius: 10).stroke(palette.bezelHairline.swiftUIColor, lineWidth: 1))
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                    }
                }
            }
            .padding(12)
            .background(palette.panelSurface.swiftUIColor)
            .overlay(RoundedRectangle(cornerRadius: 12).stroke(palette.bezelHairline.swiftUIColor, lineWidth: 1))
            .clipShape(RoundedRectangle(cornerRadius: 12))
        }
    }

    private func volumeFilterChip(title: String, volume: StudioExpansionVolumeID?) -> some View {
        let selected = (viewModel.selectedExpansionVolume == volume)
        return Button {
            viewModel.selectedExpansionVolume = volume
        } label: {
            Text(title)
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(selected ? palette.onBrassInk.swiftUIColor : palette.inkPrimary.swiftUIColor)
                .padding(.horizontal, 12)
                .frame(minHeight: 44)
                .background(selected ? palette.accentTourbillonBrass.swiftUIColor : palette.cardElevated.swiftUIColor)
                .overlay(RoundedRectangle(cornerRadius: 8).stroke(palette.bezelHairline.swiftUIColor, lineWidth: 1))
                .clipShape(RoundedRectangle(cornerRadius: 8))
        }
        .buttonStyle(.plain)
    }

    private func shepardEightAnchorMorphPadCard() -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("8-ANCHOR SHEPARD 2D GEODESIC MORPH PAD")
                    .font(.system(size: 11, weight: .bold, design: .monospaced))
                    .foregroundStyle(palette.accentCeladonPhosphor.swiftUIColor)
                Spacer()
                Text(String(format: "(%+.2f, %+.2f)", viewModel.shepardCursorPoint.x, viewModel.shepardCursorPoint.y))
                    .font(.system(size: 10, weight: .semibold, design: .monospaced))
                    .foregroundStyle(palette.inkSecondary.swiftUIColor)
            }

            GeometryReader { proxy in
                Canvas { context, size in
                    let center = CGPoint(x: size.width * 0.5, y: size.height * 0.5)
                    let radius = min(size.width, size.height) * 0.42
                    let ring = CGRect(x: center.x - radius, y: center.y - radius, width: radius * 2, height: radius * 2)
                    context.stroke(Path(ellipseIn: ring), with: .color(palette.subtleGridLine.swiftUIColor), lineWidth: 1)

                    let cursorPt = CGPoint(
                        x: center.x + viewModel.shepardCursorPoint.x * radius,
                        y: center.y - viewModel.shepardCursorPoint.y * radius
                    )

                    for anchor in viewModel.shepardAnchors {
                        let pt = CGPoint(
                            x: center.x + anchor.normalizedAnchorPoint.x * radius,
                            y: center.y - anchor.normalizedAnchorPoint.y * radius
                        )
                        var ray = Path()
                        ray.move(to: pt)
                        ray.addLine(to: cursorPt)
                        context.stroke(
                            ray,
                            with: .color(palette.accentTourbillonBrass.swiftUIColor.opacity(max(0.12, anchor.normalizedBlendWeight))),
                            lineWidth: CGFloat(1.0 + anchor.normalizedBlendWeight * 3.0)
                        )
                        let rDot: CGFloat = 4.0 + CGFloat(anchor.normalizedBlendWeight) * 6.0
                        let rect = CGRect(x: pt.x - rDot, y: pt.y - rDot, width: rDot * 2, height: rDot * 2)
                        context.fill(Path(ellipseIn: rect), with: .color(palette.accentTourbillonBrass.swiftUIColor))
                    }

                    let cRect = CGRect(x: cursorPt.x - 6, y: cursorPt.y - 6, width: 12, height: 12)
                    context.fill(Path(ellipseIn: cRect), with: .color(palette.accentCeladonPhosphor.swiftUIColor))
                }
                .contentShape(Rectangle())
                .gesture(
                    DragGesture(minimumDistance: 0)
                        .onChanged { value in
                            let cx = proxy.size.width * 0.5
                            let cy = proxy.size.height * 0.5
                            let rad = max(10.0, min(proxy.size.width, proxy.size.height) * 0.42)
                            let nx = max(-1.0, min(1.0, (value.location.x - cx) / rad))
                            let ny = max(-1.0, min(1.0, -(value.location.y - cy) / rad))
                            viewModel.shepardCursorPoint = CGPoint(x: nx, y: ny)
                            viewModel.recomputeMorphAndSpline()
                        }
                )
            }
            .frame(height: 190)
            .background(palette.chassisVoid.swiftUIColor)
            .clipShape(RoundedRectangle(cornerRadius: 8))
        }
        .padding(12)
        .background(palette.panelSurface.swiftUIColor)
        .overlay(RoundedRectangle(cornerRadius: 12).stroke(palette.bezelHairline.swiftUIColor, lineWidth: 1))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private func blindWatchmakerEvolutionCard() -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("BLIND WATCHMAKER GENETIC BREEDER")
                    .font(.system(size: 11, weight: .bold, design: .monospaced))
                    .foregroundStyle(palette.accentCopperHarmonic.swiftUIColor)
                Spacer()
                Button {
                    viewModel.breedNextWatchmakerGeneration()
                } label: {
                    Text("BREED GEN \(viewModel.evolutionGenerationIndex + 1)")
                        .font(.system(size: 11, weight: .bold, design: .monospaced))
                        .foregroundStyle(palette.onBrassInk.swiftUIColor)
                        .padding(.horizontal, 12)
                        .frame(minHeight: 44)
                        .background(palette.accentTourbillonBrass.swiftUIColor)
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                }
                .buttonStyle(.plain)
            }

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 8) {
                ForEach(viewModel.evolutionOffspring) { child in
                    Button {
                        onLoadMechanismPreset(child.bredPreset)
                        viewModel.statusBannerMessage = "Loaded Offspring #\(child.offspringIndex + 1)"
                    } label: {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Offspring #\(child.offspringIndex + 1)")
                                .font(.system(size: 11, weight: .bold, design: .monospaced))
                                .foregroundStyle(palette.inkPrimary.swiftUIColor)
                            Text(String(format: "Fitness %.1f", child.acousticFitnessScore))
                                .font(.system(size: 10, weight: .semibold, design: .monospaced))
                                .foregroundStyle(palette.accentCeladonPhosphor.swiftUIColor)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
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
    }
}

/// 【职责说明】：渲染科学天文台第 8 翼——64 节物理声学大师课实战舱与 22 子系统全链路 Metrological 实时校准控制台。
/// 【设计模式】：教学实验舱与诊断控制台组合视图（64-Lab Masterclass & 22-Probe Calibration Wing）。
/// 【设计原则】：遵循单一职责原则（SRP），支持一键重跑 22 项核心物理与合约不变量探针并实时输出全英文检验单。
public struct ObservatoryMasterclassAndBenchWingView: View {
    @Bindable private var viewModel: ObservatorySessionViewModel
    private let palette: PolyThemePalette
    private let isCompact: Bool

    /// 构造第 8 翼大师课与 22 子系统校准台
    public init(
        viewModel: ObservatorySessionViewModel,
        palette: PolyThemePalette,
        isCompact: Bool
    ) {
        self.viewModel = viewModel
        self.palette = palette
        self.isCompact = isCompact
    }

    /// 渲染 64 节大师课浏览器、实验详情与 22 项 Metrological 校准探针清单
    public var body: some View {
        let allLabs = MasterclassTreatiseLabRegistry.all64MasterclassLabs
        let activeLab = allLabs[min(max(viewModel.selectedMasterclassIndex, 0), max(0, allLabs.count - 1))]
        let isCompleted = viewModel.completedMasterclassIDs.contains(activeLab.id)

        VStack(alignment: .leading, spacing: 14) {
            // 顶部 4 格校准与课程状态卡
            LazyVGrid(
                columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: isCompact ? 2 : 4),
                spacing: 8
            ) {
                ObservatoryTelemetryBadge(
                    label: "22-Probe Bench",
                    value: "\(viewModel.passedCalibrationCount)/\(viewModel.calibrationProbes.count) PASS",
                    accentColor: viewModel.passedCalibrationCount == viewModel.calibrationProbes.count
                        ? palette.accentCeladonPhosphor.swiftUIColor
                        : palette.accentCopperHarmonic.swiftUIColor,
                    palette: palette
                )
                ObservatoryTelemetryBadge(
                    label: "Masterclass Labs",
                    value: "\(allLabs.count) Treatise Labs",
                    accentColor: palette.accentTourbillonBrass.swiftUIColor,
                    palette: palette
                )
                ObservatoryTelemetryBadge(
                    label: "Completed Labs",
                    value: "\(viewModel.completedMasterclassIDs.count) / \(allLabs.count)",
                    accentColor: palette.accentCobaltGear.swiftUIColor,
                    palette: palette
                )
                ObservatoryTelemetryBadge(
                    label: "Active Lab ID",
                    value: activeLab.id,
                    accentColor: palette.inkPrimary.swiftUIColor,
                    palette: palette
                )
            }

            // 64 节大师课选择条与详情卡
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Text("64-LAB MASTERCLASS TREATISE CURRICULUM")
                        .font(.system(size: 11, weight: .bold, design: .monospaced))
                        .foregroundStyle(palette.accentTourbillonBrass.swiftUIColor)
                    Spacer()
                    Button {
                        viewModel.toggleMasterclassCompletion(labID: activeLab.id)
                    } label: {
                        Text(isCompleted ? "COMPLETED" : "MARK COMPLETE")
                            .font(.system(size: 11, weight: .bold, design: .monospaced))
                            .foregroundStyle(isCompleted ? palette.onCeladonInk.swiftUIColor : palette.inkPrimary.swiftUIColor)
                            .padding(.horizontal, 12)
                            .frame(minHeight: 44)
                            .background(isCompleted ? palette.accentCeladonPhosphor.swiftUIColor : palette.cardElevated.swiftUIColor)
                            .overlay(RoundedRectangle(cornerRadius: 8).stroke(palette.bezelHairline.swiftUIColor, lineWidth: 1))
                            .clipShape(RoundedRectangle(cornerRadius: 8))
                    }
                    .buttonStyle(.plain)
                }

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(Array(allLabs.enumerated()), id: \.element.id) { idx, lab in
                            let selected = (idx == viewModel.selectedMasterclassIndex)
                            Button {
                                viewModel.selectedMasterclassIndex = idx
                            } label: {
                                Text("\(lab.id) · \(lab.englishTitle)")
                                    .font(.system(size: 11, weight: .semibold))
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

                VStack(alignment: .leading, spacing: 6) {
                    Text(activeLab.englishTitle)
                        .font(.system(size: 15, weight: .bold))
                        .foregroundStyle(palette.inkPrimary.swiftUIColor)
                    Text(activeLab.historicalCitation)
                        .font(.system(size: 11, weight: .semibold, design: .monospaced))
                        .foregroundStyle(palette.accentTourbillonBrass.swiftUIColor)
                    Text(activeLab.governingEquationAscii)
                        .font(.system(size: 11, weight: .bold, design: .monospaced))
                        .foregroundStyle(palette.accentCeladonPhosphor.swiftUIColor)
                        .padding(8)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(palette.chassisVoid.swiftUIColor)
                        .clipShape(RoundedRectangle(cornerRadius: 6))
                    Text(activeLab.scientificBrief)
                        .font(.system(size: 12, weight: .regular))
                        .foregroundStyle(palette.inkSecondary.swiftUIColor)
                    Text("Protocol: \(activeLab.calibrationProtocol)")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(palette.inkPrimary.swiftUIColor)
                }
            }
            .padding(12)
            .background(palette.panelSurface.swiftUIColor)
            .overlay(RoundedRectangle(cornerRadius: 12).stroke(palette.bezelHairline.swiftUIColor, lineWidth: 1))
            .clipShape(RoundedRectangle(cornerRadius: 12))

            // 22 子系统全链路 Metrological 校准台
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Text("22-SUBSYSTEM LIVE METROLOGICAL CALIBRATION BENCH")
                        .font(.system(size: 11, weight: .bold, design: .monospaced))
                        .foregroundStyle(palette.accentCeladonPhosphor.swiftUIColor)
                    Spacer()
                    Button {
                        viewModel.rerun22SubsystemCalibrationBench()
                    } label: {
                        Text("RE-RUN 22 PROBES")
                            .font(.system(size: 11, weight: .bold, design: .monospaced))
                            .foregroundStyle(palette.onCeladonInk.swiftUIColor)
                            .padding(.horizontal, 12)
                            .frame(minHeight: 44)
                            .background(palette.accentCeladonPhosphor.swiftUIColor)
                            .clipShape(RoundedRectangle(cornerRadius: 8))
                    }
                    .buttonStyle(.plain)
                }

                LazyVGrid(
                    columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: isCompact ? 1 : 2),
                    spacing: 8
                ) {
                    ForEach(viewModel.calibrationProbes) { probe in
                        HStack(spacing: 10) {
                            Circle()
                                .fill(probe.passesTolerance ? palette.accentCeladonPhosphor.swiftUIColor : palette.accentCopperHarmonic.swiftUIColor)
                                .frame(width: 9, height: 9)
                            VStack(alignment: .leading, spacing: 2) {
                                Text("\(probe.id) · \(probe.subsystemTitle)")
                                    .font(.system(size: 11, weight: .bold, design: .monospaced))
                                    .foregroundStyle(palette.inkPrimary.swiftUIColor)
                                    .lineLimit(1)
                                Text(probe.measuredReadout)
                                    .font(.system(size: 10, weight: .medium, design: .monospaced))
                                    .foregroundStyle(palette.inkSecondary.swiftUIColor)
                                    .lineLimit(1)
                            }
                            Spacer(minLength: 4)
                            Text(probe.passesTolerance ? "PASS" : "FAIL")
                                .font(.system(size: 10, weight: .bold, design: .monospaced))
                                .foregroundStyle(probe.passesTolerance ? palette.accentCeladonPhosphor.swiftUIColor : palette.accentCopperHarmonic.swiftUIColor)
                        }
                        .padding(8)
                        .background(palette.cardElevated.swiftUIColor)
                        .overlay(RoundedRectangle(cornerRadius: 8).stroke(palette.bezelHairline.swiftUIColor, lineWidth: 1))
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                    }
                }
            }
            .padding(12)
            .background(palette.panelSurface.swiftUIColor)
            .overlay(RoundedRectangle(cornerRadius: 12).stroke(palette.bezelHairline.swiftUIColor, lineWidth: 1))
            .clipShape(RoundedRectangle(cornerRadius: 12))
        }
    }
}
