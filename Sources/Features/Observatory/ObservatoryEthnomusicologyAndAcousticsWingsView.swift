import SwiftUI

/// 【职责说明】：渲染科学天文台第 5 翼——西非 28 条节奏项链几何圆盘、南印度 175 塔拉与丢番图 Tihai 求解器、巴厘岛 Kotekan 双声部交织与教堂编钟蓝线图。
/// 【设计模式】：民族音乐学与群论编钟组合视图（Ethnomusicology & Campanology Wing）。
/// 【设计原则】：遵循单一职责原则（SRP），零 `View.body` 物理运算，纯英文工程标注且全部触控按钮 `>= 44×44pt`。
public struct ObservatoryEthnomusicologyWingView: View {
    @Bindable private var viewModel: ObservatorySessionViewModel
    private let palette: PolyThemePalette
    private let isCompact: Bool

    /// 构造第 5 翼民族音乐学与编钟群论工作台
    public init(
        viewModel: ObservatorySessionViewModel,
        palette: PolyThemePalette,
        isCompact: Bool
    ) {
        self.viewModel = viewModel
        self.palette = palette
        self.isCompact = isCompact
    }

    /// 渲染西非圆盘项链、南印度塔拉/Tihai、巴厘岛 Kotekan 矩阵与编钟蓝线
    public var body: some View {
        let timelines = AfricanNecklaceAndEuclideanAlgebraEngine.all28Timelines
        let activeTimeline = timelines[min(max(viewModel.selectedAfricanTimelineIndex, 0), max(0, timelines.count - 1))]
        let audit = viewModel.necklaceAudit
        let tala = viewModel.compiledTalaCell
        let kotekan = viewModel.kotekanFrame
        let bell = viewModel.bellTouchReport

        VStack(alignment: .leading, spacing: 14) {
            // 西非 28 条经典节奏项链选择条
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("WEST AFRICAN & DIASPORA TIMELINE ATLAS (28 NECKLACES)")
                        .font(.system(size: 11, weight: .bold, design: .monospaced))
                        .foregroundStyle(palette.accentTourbillonBrass.swiftUIColor)
                    Spacer()
                    Text("\(activeTimeline.culturalOrigin) · E(\(audit.onsetCountK),\(audit.pulseCountN))")
                        .font(.system(size: 11, weight: .semibold, design: .monospaced))
                        .foregroundStyle(palette.inkSecondary.swiftUIColor)
                }

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(Array(timelines.enumerated()), id: \.element.id) { idx, item in
                            let selected = (idx == viewModel.selectedAfricanTimelineIndex)
                            Button {
                                viewModel.selectedAfricanTimelineIndex = idx
                                viewModel.recomputeEthnomusicologyLab()
                            } label: {
                                Text(item.englishName)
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
            }
            .padding(12)
            .background(palette.panelSurface.swiftUIColor)
            .overlay(RoundedRectangle(cornerRadius: 12).stroke(palette.bezelHairline.swiftUIColor, lineWidth: 1))
            .clipShape(RoundedRectangle(cornerRadius: 12))

            // 4 格代数与群论节奏指标
            LazyVGrid(
                columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: isCompact ? 2 : 4),
                spacing: 8
            ) {
                ObservatoryTelemetryBadge(
                    label: "Rhythm Oddity / Deep",
                    value: "\(audit.hasAromRhythmOddity ? "ODDITY" : "EVEN") · \(audit.hasErdosDeepnessProperty ? "DEEP" : "FLAT")",
                    accentColor: palette.accentCeladonPhosphor.swiftUIColor,
                    palette: palette
                )
                ObservatoryTelemetryBadge(
                    label: "Tala Matras",
                    value: "\(tala.totalAksharaBeats) Beats · \(tala.totalSubdivisionMatras) Matras",
                    accentColor: palette.accentTourbillonBrass.swiftUIColor,
                    palette: palette
                )
                ObservatoryTelemetryBadge(
                    label: "Kotekan Coverage",
                    value: String(format: "%.0f%% Interlock", kotekan.compositePulseCoverageRatio * 100.0),
                    accentColor: palette.accentCopperHarmonic.swiftUIColor,
                    palette: palette
                )
                ObservatoryTelemetryBadge(
                    label: "Change-Ringing",
                    value: "\(bell.generatedRows.count) Rows · \(bell.isMathematicallyTrueTouch ? "TRUE" : "FALSE")",
                    accentColor: palette.accentCobaltGear.swiftUIColor,
                    palette: palette
                )
            }

            // 圆形节奏项链 + 教堂编钟蓝线双画布
            Group {
                if isCompact {
                    VStack(spacing: 12) {
                        africanNecklaceDiskCard(entry: activeTimeline, audit: audit)
                        campanologyBlueLineCard(bell: bell)
                    }
                } else {
                    HStack(spacing: 12) {
                        africanNecklaceDiskCard(entry: activeTimeline, audit: audit)
                        campanologyBlueLineCard(bell: bell)
                    }
                }
            }

            // 南印度塔拉与丢番图 Tihai 终结句面板
            karnatakTalaAndTihaiCard(tala: tala)

            // 巴厘岛 Kotekan 双声部交织矩阵
            balineseKotekanCard(kotekan: kotekan)
        }
    }

    private func africanNecklaceDiskCard(
        entry: CanonicalAfricanTimelineEntry,
        audit: NecklaceAlgebraAuditReport
    ) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("CIRCULAR NECKLACE POLYGON")
                    .font(.system(size: 11, weight: .bold, design: .monospaced))
                    .foregroundStyle(palette.accentTourbillonBrass.swiftUIColor)
                Spacer()
                Text(String(format: "Sync %.2f", audit.syncopationComplexityScore))
                    .font(.system(size: 10, weight: .semibold, design: .monospaced))
                    .foregroundStyle(palette.inkSecondary.swiftUIColor)
            }

            Canvas { context, size in
                let center = CGPoint(x: size.width * 0.5, y: size.height * 0.5)
                let radius = min(size.width, size.height) * 0.40
                let n = max(1, entry.cyclePulseCount)

                let ringRect = CGRect(x: center.x - radius, y: center.y - radius, width: radius * 2, height: radius * 2)
                context.stroke(Path(ellipseIn: ringRect), with: .color(palette.subtleGridLine.swiftUIColor), lineWidth: 1.2)

                var poly = Path()
                for (order, pulse) in entry.onsetPositions.enumerated() {
                    let angle = (Double(pulse) / Double(n)) * 2.0 * Double.pi - Double.pi * 0.5
                    let pt = CGPoint(
                        x: center.x + CGFloat(cos(angle)) * radius,
                        y: center.y + CGFloat(sin(angle)) * radius
                    )
                    if order == 0 {
                        poly.move(to: pt)
                    } else {
                        poly.addLine(to: pt)
                    }
                }
                poly.closeSubpath()
                context.fill(poly, with: .color(palette.accentTourbillonBrass.swiftUIColor.opacity(0.22)))
                context.stroke(poly, with: .color(palette.accentTourbillonBrass.swiftUIColor), lineWidth: 2)

                let onsetSet = Set(entry.onsetPositions)
                for p in 0..<n {
                    let angle = (Double(p) / Double(n)) * 2.0 * Double.pi - Double.pi * 0.5
                    let pt = CGPoint(
                        x: center.x + CGFloat(cos(angle)) * radius,
                        y: center.y + CGFloat(sin(angle)) * radius
                    )
                    let isOnset = onsetSet.contains(p)
                    let rDot: CGFloat = isOnset ? 5.0 : 2.5
                    let rect = CGRect(x: pt.x - rDot, y: pt.y - rDot, width: rDot * 2, height: rDot * 2)
                    context.fill(
                        Path(ellipseIn: rect),
                        with: .color(isOnset ? palette.accentCeladonPhosphor.swiftUIColor : palette.inkSecondary.swiftUIColor.opacity(0.5))
                    )
                }
            }
            .frame(height: 175)
            .background(palette.chassisVoid.swiftUIColor)
            .clipShape(RoundedRectangle(cornerRadius: 8))

            Text("Necklace \(audit.canonicalNecklaceSignature) · Chiral: \(audit.isChiralAsymmetric ? "Yes" : "No")")
                .font(.system(size: 10, weight: .medium, design: .monospaced))
                .foregroundStyle(palette.inkSecondary.swiftUIColor)
        }
        .padding(12)
        .background(palette.panelSurface.swiftUIColor)
        .overlay(RoundedRectangle(cornerRadius: 12).stroke(palette.bezelHairline.swiftUIColor, lineWidth: 1))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private func campanologyBlueLineCard(bell: CampanologyPealTouchReport) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("CAMPANOLOGY CAYLEY BLUE LINE")
                    .font(.system(size: 11, weight: .bold, design: .monospaced))
                    .foregroundStyle(palette.accentCobaltGear.swiftUIColor)
                Spacer()
                Text("\(bell.stageBellCount) Bells")
                    .font(.system(size: 10, weight: .semibold, design: .monospaced))
                    .foregroundStyle(palette.inkSecondary.swiftUIColor)
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 6) {
                    ForEach(CampanologyChangeMethod.allCases) { method in
                        let selected = (method == viewModel.selectedBellMethod)
                        Button {
                            viewModel.selectedBellMethod = method
                            viewModel.recomputeEthnomusicologyLab()
                        } label: {
                            Text(method.rawValue)
                                .font(.system(size: 10, weight: .semibold, design: .monospaced))
                                .foregroundStyle(selected ? palette.onCobaltInk.swiftUIColor : palette.inkPrimary.swiftUIColor)
                                .padding(.horizontal, 10)
                                .frame(minHeight: 44)
                                .background(selected ? palette.accentCobaltGear.swiftUIColor : palette.cardElevated.swiftUIColor)
                                .clipShape(RoundedRectangle(cornerRadius: 8))
                        }
                        .buttonStyle(.plain)
                    }
                }
            }

            Canvas { context, size in
                let treble = bell.treblePathColumns
                let working = bell.workingBell2BlueLineColumns
                let count = min(treble.count, working.count)
                guard count > 1 else { return }
                let cols = max(2, bell.stageBellCount)

                var treblePath = Path()
                var bluePath = Path()
                for row in 0..<count {
                    let y = CGFloat(row) / CGFloat(count - 1) * (size.height - 16) + 8
                    let tx = (CGFloat(treble[row]) + 0.5) / CGFloat(cols) * size.width
                    let bx = (CGFloat(working[row]) + 0.5) / CGFloat(cols) * size.width
                    if row == 0 {
                        treblePath.move(to: CGPoint(x: tx, y: y))
                        bluePath.move(to: CGPoint(x: bx, y: y))
                    } else {
                        treblePath.addLine(to: CGPoint(x: tx, y: y))
                        bluePath.addLine(to: CGPoint(x: bx, y: y))
                    }
                }
                context.stroke(treblePath, with: .color(palette.accentCopperHarmonic.swiftUIColor), lineWidth: 1.6)
                context.stroke(bluePath, with: .color(palette.accentCobaltGear.swiftUIColor), lineWidth: 2.2)
            }
            .frame(height: 120)
            .background(palette.chassisVoid.swiftUIColor)
            .clipShape(RoundedRectangle(cornerRadius: 8))
        }
        .padding(12)
        .background(palette.panelSurface.swiftUIColor)
        .overlay(RoundedRectangle(cornerRadius: 12).stroke(palette.bezelHairline.swiftUIColor, lineWidth: 1))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private func karnatakTalaAndTihaiCard(tala: CompiledKarnatakTalaCell) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("KARNATAK SULADI TALA & DIOPHANTINE TIHAI (3P + 2G = N)")
                    .font(.system(size: 11, weight: .bold, design: .monospaced))
                    .foregroundStyle(palette.accentTourbillonBrass.swiftUIColor)
                Spacer()
                Text(tala.classicalDisplayName)
                    .font(.system(size: 11, weight: .semibold, design: .monospaced))
                    .foregroundStyle(palette.accentCeladonPhosphor.swiftUIColor)
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(KarnatakSuladiTalaFamily.allCases) { fam in
                        let selected = (fam == viewModel.selectedTalaFamily)
                        Button {
                            viewModel.selectedTalaFamily = fam
                            viewModel.recomputeEthnomusicologyLab()
                        } label: {
                            Text(fam.rawValue)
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

            if let firstTihai = viewModel.tihaiSolutions.first {
                Text("Tihai Solution: 3 x \(firstTihai.phraseLengthMatrasP) + 2 x \(firstTihai.gapLengthMatrasG) = \(firstTihai.availableMatrasBeforeSam) -> Sam at \(firstTihai.finalThamResolutionOffset)")
                    .font(.system(size: 11, weight: .semibold, design: .monospaced))
                    .foregroundStyle(palette.inkPrimary.swiftUIColor)
                Text("Konnakol: \(firstTihai.konnakolRecitationTokens.prefix(12).joined(separator: " · "))")
                    .font(.system(size: 11, weight: .regular, design: .monospaced))
                    .foregroundStyle(palette.inkSecondary.swiftUIColor)
            }
        }
        .padding(12)
        .background(palette.panelSurface.swiftUIColor)
        .overlay(RoundedRectangle(cornerRadius: 12).stroke(palette.bezelHairline.swiftUIColor, lineWidth: 1))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private func balineseKotekanCard(kotekan: WovenKotekanInterlockFrame) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("BALINESE KOTEKAN POLOS / SANGSIH INTERLOCK MATRIX")
                .font(.system(size: 11, weight: .bold, design: .monospaced))
                .foregroundStyle(palette.accentCopperHarmonic.swiftUIColor)

            Canvas { context, size in
                let steps = max(1, kotekan.stepCount)
                let cellW = size.width / CGFloat(steps)
                let halfH = size.height * 0.5
                for s in 0..<steps {
                    let hasPolos = s < kotekan.polosScaleDegreesByStep.count && !kotekan.polosScaleDegreesByStep[s].isEmpty
                    let hasSangsih = s < kotekan.sangsihScaleDegreesByStep.count && !kotekan.sangsihScaleDegreesByStep[s].isEmpty
                    if hasPolos {
                        let rect = CGRect(x: CGFloat(s) * cellW + 2, y: 6, width: max(3, cellW - 4), height: halfH - 10)
                        context.fill(Path(rect), with: .color(palette.accentTourbillonBrass.swiftUIColor))
                    }
                    if hasSangsih {
                        let rect = CGRect(x: CGFloat(s) * cellW + 2, y: halfH + 4, width: max(3, cellW - 4), height: halfH - 10)
                        context.fill(Path(rect), with: .color(palette.accentCeladonPhosphor.swiftUIColor))
                    }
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

/// 【职责说明】：渲染科学天文台第 6 翼——28 栋历史建筑声学空间 6 倍频程 RT60 对比曲线、ISO 532-1 Zwicker 24-Bark 响度图谱与 Farina 指数扫频解卷积示波器。
/// 【设计模式】：建筑声学与心理声学分析工作台（Spatial Acoustics & Psychoacoustics Wing）。
/// 【设计原则】：遵循单一职责原则（SRP），所有图谱仅消费缓存只读快照，纯英文标注并保持 WCAG AA 高对比度。
public struct ObservatorySpatialPsychoacousticsWingView: View {
    @Bindable private var viewModel: ObservatorySessionViewModel
    private let palette: PolyThemePalette
    private let isCompact: Bool

    /// 构造第 6 翼空间与心理声学工作台
    public init(
        viewModel: ObservatorySessionViewModel,
        palette: PolyThemePalette,
        isCompact: Bool
    ) {
        self.viewModel = viewModel
        self.palette = palette
        self.isCompact = isCompact
    }

    /// 渲染 28 栋建筑空间选择、6 倍频程 RT60 曲线、Zwicker 24-Bark 与 Farina 衰减图
    public var body: some View {
        let spaces = ArchitecturalSpacesHelmholtzAndFdnAtlas.all28Spaces
        let activeSpace = spaces[min(max(viewModel.selectedSpaceIndex, 0), max(0, spaces.count - 1))]
        let room = viewModel.roomMetrologyReport
        let zwicker = viewModel.zwickerReport
        let farina = viewModel.farinaReport

        VStack(alignment: .leading, spacing: 14) {
            // 28 栋历史建筑空间选择带
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("28 ARCHITECTURAL ACOUSTIC SPACES ATLAS")
                        .font(.system(size: 11, weight: .bold, design: .monospaced))
                        .foregroundStyle(palette.accentTourbillonBrass.swiftUIColor)
                    Spacer()
                    Text("\(activeSpace.cityAndYear) · \(String(format: "%.0f", activeSpace.volumeCubicMeters)) m3")
                        .font(.system(size: 11, weight: .semibold, design: .monospaced))
                        .foregroundStyle(palette.inkSecondary.swiftUIColor)
                }

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(Array(spaces.enumerated()), id: \.element.id) { idx, sp in
                            let selected = (idx == viewModel.selectedSpaceIndex)
                            Button {
                                viewModel.selectedSpaceIndex = idx
                                viewModel.recomputeSpatialPsychoacousticsLab()
                            } label: {
                                Text(sp.spaceTitle)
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
            }
            .padding(12)
            .background(palette.panelSurface.swiftUIColor)
            .overlay(RoundedRectangle(cornerRadius: 12).stroke(palette.bezelHairline.swiftUIColor, lineWidth: 1))
            .clipShape(RoundedRectangle(cornerRadius: 12))

            // 4 格空间与心理声学核心指标
            LazyVGrid(
                columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: isCompact ? 2 : 4),
                spacing: 8
            ) {
                ObservatoryTelemetryBadge(
                    label: "Schroeder / Bonello",
                    value: String(format: "%.0f Hz · %@", room.schroederCrossoverHz, room.passesBonelloMonotonicityCriterion ? "PASS" : "COLORED"),
                    accentColor: palette.accentCeladonPhosphor.swiftUIColor,
                    palette: palette
                )
                ObservatoryTelemetryBadge(
                    label: "Zwicker Loudness",
                    value: String(format: "%.1f sone · %.1f phon", zwicker.totalLoudnessSones, zwicker.loudnessLevelPhons),
                    accentColor: palette.accentTourbillonBrass.swiftUIColor,
                    palette: palette
                )
                ObservatoryTelemetryBadge(
                    label: "Sharpness / Rough",
                    value: String(format: "%.2f acum · %.2f", zwicker.auresSharpnessAcum, zwicker.vassilakisRoughnessScore),
                    accentColor: palette.accentCopperHarmonic.swiftUIColor,
                    palette: palette
                )
                ObservatoryTelemetryBadge(
                    label: "Farina ESS THD",
                    value: String(format: "%.2f%% · C80 %+.1f dB", farina.totalHarmonicDistortionPercent, farina.clarityC80Db),
                    accentColor: palette.accentCobaltGear.swiftUIColor,
                    palette: palette
                )
            }

            // 6 倍频程 RT60 对比曲线 + Zwicker 24-Bark 特定响度双画布
            Group {
                if isCompact {
                    VStack(spacing: 12) {
                        sixOctaveRt60Card(room: room)
                        zwicker24BarkCard(zwicker: zwicker)
                    }
                } else {
                    HStack(spacing: 12) {
                        sixOctaveRt60Card(room: room)
                        zwicker24BarkCard(zwicker: zwicker)
                    }
                }
            }

            // Farina Schroeder 衰减谱与心理声学测试滑块
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("FARINA ESS DECONVOLUTION & SCHROEDER DECAY")
                        .font(.system(size: 11, weight: .bold, design: .monospaced))
                        .foregroundStyle(palette.accentCobaltGear.swiftUIColor)
                    Spacer()
                    Text(String(format: "H2 %.1f dB · H3 %.1f dB · EDT %.2f s", farina.secondHarmonicRelativeDb, farina.thirdHarmonicRelativeDb, farina.earlyDecayTimeEdtSeconds))
                        .font(.system(size: 10, weight: .semibold, design: .monospaced))
                        .foregroundStyle(palette.inkSecondary.swiftUIColor)
                }

                Canvas { context, size in
                    let curve = farina.schroederDecayCurve64Db
                    guard curve.count > 1 else { return }
                    var path = Path()
                    for (idx, db) in curve.enumerated() {
                        let x = CGFloat(idx) / CGFloat(curve.count - 1) * size.width
                        let clamped = max(-65.0, min(0.0, db))
                        let y = CGFloat(-clamped / 65.0) * (size.height - 16) + 8
                        if idx == 0 {
                            path.move(to: CGPoint(x: x, y: y))
                        } else {
                            path.addLine(to: CGPoint(x: x, y: y))
                        }
                    }
                    context.stroke(path, with: .color(palette.accentCobaltGear.swiftUIColor), lineWidth: 2)
                }
                .frame(height: 95)
                .background(palette.chassisVoid.swiftUIColor)
                .clipShape(RoundedRectangle(cornerRadius: 8))

                ObservatoryPrecisionSliderRow(
                    title: "Psychoacoustic Test Fundamental",
                    formattedValue: String(format: "%.0f Hz", viewModel.psychoacousticBaseHz),
                    value: $viewModel.psychoacousticBaseHz,
                    range: 110.0...880.0,
                    step: 10.0,
                    palette: palette
                ) {
                    viewModel.recomputeSpatialPsychoacousticsLab()
                }

                ObservatoryPrecisionSliderRow(
                    title: "Stiff-String Inharmonicity B",
                    formattedValue: String(format: "%.4f", viewModel.psychoacousticInharmonicity),
                    value: $viewModel.psychoacousticInharmonicity,
                    range: 0.0...0.004,
                    step: 0.0002,
                    palette: palette
                ) {
                    viewModel.recomputeSpatialPsychoacousticsLab()
                }
            }
            .padding(12)
            .background(palette.panelSurface.swiftUIColor)
            .overlay(RoundedRectangle(cornerRadius: 12).stroke(palette.bezelHairline.swiftUIColor, lineWidth: 1))
            .clipShape(RoundedRectangle(cornerRadius: 12))
        }
    }

    private func sixOctaveRt60Card(room: ArchitecturalRoomMetrologyReport) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("6-OCTAVE RT60 (SABINE · EYRING · ARAU)")
                    .font(.system(size: 11, weight: .bold, design: .monospaced))
                    .foregroundStyle(palette.accentTourbillonBrass.swiftUIColor)
                Spacer()
                Text(String(format: "BR %.2f", room.beranekBassRatio))
                    .font(.system(size: 10, weight: .semibold, design: .monospaced))
                    .foregroundStyle(palette.inkSecondary.swiftUIColor)
            }

            Canvas { context, size in
                let pts = room.sixOctaveComparisons
                guard pts.count > 1 else { return }
                let maxRt = max(1.0, pts.map { max($0.sabineRt60Seconds, $0.eyringRt60Seconds) }.max() ?? 3.0)

                func trace(_ getter: (OctaveReverberationComparisonPoint) -> Double) -> Path {
                    var p = Path()
                    for (i, item) in pts.enumerated() {
                        let x = CGFloat(i) / CGFloat(pts.count - 1) * (size.width - 20) + 10
                        let y = size.height - CGFloat(getter(item) / maxRt) * (size.height - 20) - 10
                        if i == 0 { p.move(to: CGPoint(x: x, y: y)) } else { p.addLine(to: CGPoint(x: x, y: y)) }
                    }
                    return p
                }

                context.stroke(trace(\.sabineRt60Seconds), with: .color(palette.accentTourbillonBrass.swiftUIColor), lineWidth: 2)
                context.stroke(trace(\.eyringRt60Seconds), with: .color(palette.accentCeladonPhosphor.swiftUIColor), lineWidth: 1.8)
                context.stroke(trace(\.arauPuchadesRt60Seconds), with: .color(palette.accentCopperHarmonic.swiftUIColor), lineWidth: 1.5)
            }
            .frame(height: 150)
            .background(palette.chassisVoid.swiftUIColor)
            .clipShape(RoundedRectangle(cornerRadius: 8))

            Text("Bands: 125 · 250 · 500 · 1k · 2k · 4k Hz · Critical Dist \(String(format: "%.1f m", room.criticalDistanceMeters))")
                .font(.system(size: 10, weight: .medium, design: .monospaced))
                .foregroundStyle(palette.inkSecondary.swiftUIColor)
        }
        .padding(12)
        .background(palette.panelSurface.swiftUIColor)
        .overlay(RoundedRectangle(cornerRadius: 12).stroke(palette.bezelHairline.swiftUIColor, lineWidth: 1))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private func zwicker24BarkCard(zwicker: ZwickerPsychoacousticAuditReport) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("ISO 532-1 ZWICKER 24-BARK LOUDNESS")
                    .font(.system(size: 11, weight: .bold, design: .monospaced))
                    .foregroundStyle(palette.accentCeladonPhosphor.swiftUIColor)
                Spacer()
                if let topPitch = zwicker.virtualPitchCandidates.first {
                    Text(String(format: "VP %.1f Hz", topPitch.virtualPitchHz))
                        .font(.system(size: 10, weight: .semibold, design: .monospaced))
                        .foregroundStyle(palette.inkSecondary.swiftUIColor)
                }
            }

            Canvas { context, size in
                let bands = zwicker.barkBands24
                guard !bands.isEmpty else { return }
                let maxSone = max(0.5, bands.map(\.specificLoudnessSonePerBark).max() ?? 1.0)
                let colW = size.width / CGFloat(bands.count)
                for (i, band) in bands.enumerated() {
                    let h = CGFloat(band.specificLoudnessSonePerBark / maxSone) * (size.height - 16)
                    let rect = CGRect(
                        x: CGFloat(i) * colW + 1.5,
                        y: size.height - h - 6,
                        width: max(2.5, colW - 3.0),
                        height: max(2, h)
                    )
                    context.fill(Path(rect), with: .color(palette.accentCeladonPhosphor.swiftUIColor))
                }
            }
            .frame(height: 150)
            .background(palette.chassisVoid.swiftUIColor)
            .clipShape(RoundedRectangle(cornerRadius: 8))

            Text("24 Critical Bark Bands (20 Hz .. 15.5 kHz) · Terhardt Virtual Pitch Extractor")
                .font(.system(size: 10, weight: .medium, design: .monospaced))
                .foregroundStyle(palette.inkSecondary.swiftUIColor)
        }
        .padding(12)
        .background(palette.panelSurface.swiftUIColor)
        .overlay(RoundedRectangle(cornerRadius: 12).stroke(palette.bezelHairline.swiftUIColor, lineWidth: 1))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}
