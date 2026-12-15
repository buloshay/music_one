import SwiftUI

/// 【职责说明】：科学天文台第 11 翼交互工作台，集成 24 件克雷莫纳提琴短摆线拱度与油漆阻尼分析、东亚十二律/古琴十三徽/曾侯乙编钟求解器及 20 组元音/呼麦 16 段 Kelly-Lochbaum 声道共振峰仪。
/// 【设计模式】：复合乐器声学与语音物理翼视图（Organology & Vocal Phonetics Observatory Wing）。
/// 【设计原则】：遵循单一职责原则（SRP），严禁在 `View.body` 内执行任何物理积分计算，100% 纯英文界面文案且触控热区满足 `>= 44×44pt`。
public struct ObservatoryOrganologyAndPhoneticsWingView: View {
    private let palette: PolyThemePalette
    private let isCompact: Bool

    @State private var selectedViolinIndex: Int = 0
    @State private var selectedVarnish: HistoricalVarnishSystem = .cremoneseMineralOil
    @State private var humidityPercent: Double = 50.0
    @State private var violinReport: CremoneseAcousticBodyReport

    @State private var selectedLuSystem: EastAsianPitchPipeSystem = .sanfenSunyiTwelveLu
    @State private var luPipes: [PitchPipeLuMeasurement]
    @State private var luCommaCents: Double
    @State private var bianzhongAspect: Double = 1.46
    @State private var bianzhongReport: BronzeBianzhongAndBonshoReport

    @State private var selectedVowelIndex: Int = 0
    @State private var tractScale: Double = 1.0
    @State private var epilarynxBoost: Double = 0.25
    @State private var vocalReport: VocalTractKellyLochbaumReport

    /// 构造第 11 翼乐器声学与语音物理交互面板并初始化确定性物理快照
    public init(palette: PolyThemePalette, isCompact: Bool) {
        self.palette = palette
        self.isCompact = isCompact
        let v0 = CremoneseViolinArchingAndVarnishAtlas.all24HistoricalViolins[0]
        self._violinReport = State(
            initialValue: CremoneseViolinArchingAndVarnishAtlas.analyzeInstrumentAcoustics(
                entry: v0,
                varnishOverride: .cremoneseMineralOil,
                relativeHumidityPercent: 50.0
            )
        )
        let luInit = EastAsianAcousticsAndGuqinTreatiseEngine.computeTwelveLuPitchPipes(
            system: .sanfenSunyiTwelveLu
        )
        self._luPipes = State(initialValue: luInit.pipes)
        self._luCommaCents = State(initialValue: luInit.zhongluReturnCommaCents)
        self._bianzhongReport = State(
            initialValue: EastAsianAcousticsAndGuqinTreatiseEngine.analyzeBianzhongAndBonshoBronze(
                almondAspectRatio: 1.46
            )
        )
        let vow0 = VocalTractKellyLochbaumAndFormantsEngine.all20VocalTractEntries[0]
        self._vocalReport = State(
            initialValue: VocalTractKellyLochbaumAndFormantsEngine.evaluateVocalTractLattice(
                entry: vow0,
                tractLengthScale: 1.0,
                glottalF0Hz: 146.832,
                epilarynxConstrictionBoost: 0.25
            )
        )
    }

    /// 渲染克雷莫纳提琴拱度曲线、东亚十二律与编钟双音、以及 16 段声道共振峰传输谱
    public var body: some View {
        let violins = CremoneseViolinArchingAndVarnishAtlas.all24HistoricalViolins
        let currentViolin = violins[min(max(selectedViolinIndex, 0), max(0, violins.count - 1))]
        let vowels = VocalTractKellyLochbaumAndFormantsEngine.all20VocalTractEntries
        let currentVowel = vowels[min(max(selectedVowelIndex, 0), max(0, vowels.count - 1))]

        VStack(alignment: .leading, spacing: 14) {
            LazyVGrid(
                columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: isCompact ? 2 : 4),
                spacing: 8
            ) {
                ObservatoryTelemetryBadge(
                    label: "Violin A0 / B1+",
                    value: String(format: "%.0f / %.0f Hz", violinReport.a0HelmholtzHz, violinReport.b1PlusModeHz),
                    accentColor: palette.accentTourbillonBrass.swiftUIColor,
                    palette: palette
                )
                ObservatoryTelemetryBadge(
                    label: "Bridge Hill / Q",
                    value: String(format: "%.0f Hz · Q%.0f", violinReport.bridgeHillCenterHz, violinReport.effectivePlateQFactor),
                    accentColor: palette.accentCeladonPhosphor.swiftUIColor,
                    palette: palette
                )
                ObservatoryTelemetryBadge(
                    label: "Bianzhong Dual-Tone",
                    value: String(format: "+%.0f c (%@)", bianzhongReport.suiToGuIntervalCents, bianzhongReport.dualToneIntervalClassification),
                    accentColor: palette.accentCopperHarmonic.swiftUIColor,
                    palette: palette
                )
                ObservatoryTelemetryBadge(
                    label: "Singer's Formant",
                    value: String(format: "%+.1f dB · H%d", vocalReport.singersFormantClusterDb, vocalReport.lockedOvertoneHarmonicIndex),
                    accentColor: palette.accentCobaltGear.swiftUIColor,
                    palette: palette
                )
            }

            // 模块 1：24 件克雷莫纳名琴短摆线拱度与油漆湿度模态面板
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Text("24 CREMONESE VIOLINS · CURTATE CYCLOID & VARNISH METROLOGY")
                        .font(.system(size: 11, weight: .bold, design: .monospaced))
                        .foregroundStyle(palette.accentTourbillonBrass.swiftUIColor)
                    Spacer()
                    Text(String(format: "M5/M2 %.2f · Inflect %.0f%%", violinReport.m5ToM2OctaveRatio, violinReport.inflectionPointRatio * 100.0))
                        .font(.system(size: 10, weight: .semibold, design: .monospaced))
                        .foregroundStyle(palette.inkSecondary.swiftUIColor)
                }

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(Array(violins.enumerated()), id: \.element.id) { idx, item in
                            let selected = (idx == selectedViolinIndex)
                            Button {
                                selectedViolinIndex = idx
                                selectedVarnish = item.defaultVarnish
                                recomputeViolin()
                            } label: {
                                Text("\(item.id) \(item.instrumentTitle)")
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
                    let pts = violinReport.archProfilePoints
                    guard pts.count > 1 else { return }
                    let maxElev = max(12.0, pts.map(\.elevationMm).max() ?? 16.0)
                    let minLat = pts.first?.lateralMm ?? -100.0
                    let spanLat = max(1.0, (pts.last?.lateralMm ?? 100.0) - minLat)

                    var archPath = Path()
                    for (idx, p) in pts.enumerated() {
                        let x = CGFloat((p.lateralMm - minLat) / spanLat) * (size.width - 24) + 12
                        let y = size.height - 14 - CGFloat(p.elevationMm / maxElev) * (size.height - 28)
                        if idx == 0 {
                            archPath.move(to: CGPoint(x: x, y: y))
                        } else {
                            archPath.addLine(to: CGPoint(x: x, y: y))
                        }
                    }
                    context.stroke(archPath, with: .color(palette.accentTourbillonBrass.swiftUIColor), lineWidth: 2.2)
                }
                .frame(height: 104)
                .background(palette.chassisVoid.swiftUIColor)
                .clipShape(RoundedRectangle(cornerRadius: 8))

                ObservatoryPrecisionSliderRow(
                    title: "Workshop Relative Humidity",
                    formattedValue: String(format: "%.0f%% RH · %@", humidityPercent, currentViolin.luthierAndYear),
                    value: $humidityPercent,
                    range: 30.0...75.0,
                    step: 1.0,
                    palette: palette
                ) {
                    recomputeViolin()
                }
            }
            .padding(12)
            .background(palette.panelSurface.swiftUIColor)
            .overlay(RoundedRectangle(cornerRadius: 12).stroke(palette.bezelHairline.swiftUIColor, lineWidth: 1))
            .clipShape(RoundedRectangle(cornerRadius: 12))

            // 模块 2：东亚十二律管长与曾侯乙合瓦形双音编钟
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Text("EAST ASIAN 12-LU PITCH PIPES & BIANZHONG DUAL-TONE BRONZE")
                        .font(.system(size: 11, weight: .bold, design: .monospaced))
                        .foregroundStyle(palette.accentCeladonPhosphor.swiftUIColor)
                    Spacer()
                    Text(String(format: "Zhonglu Return %+.2f c", luCommaCents))
                        .font(.system(size: 10, weight: .semibold, design: .monospaced))
                        .foregroundStyle(palette.inkSecondary.swiftUIColor)
                }

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(EastAsianPitchPipeSystem.allCases) { sys in
                            let selected = (sys == selectedLuSystem)
                            Button {
                                selectedLuSystem = sys
                                let res = EastAsianAcousticsAndGuqinTreatiseEngine.computeTwelveLuPitchPipes(system: sys)
                                luPipes = res.pipes
                                luCommaCents = res.zhongluReturnCommaCents
                            } label: {
                                Text(sys.rawValue)
                                    .font(.system(size: 11, weight: .semibold, design: .monospaced))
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
                    guard !luPipes.isEmpty else { return }
                    let colW = size.width / CGFloat(luPipes.count)
                    for (idx, pipe) in luPipes.enumerated() {
                        let h = CGFloat(min(1.0, max(0.2, pipe.normalizedPipeLength))) * (size.height - 16)
                        let rect = CGRect(
                            x: CGFloat(idx) * colW + 3,
                            y: size.height - h - 6,
                            width: max(4, colW - 6),
                            height: h
                        )
                        let fillCol = (idx % 2 == 0)
                            ? palette.accentTourbillonBrass.swiftUIColor
                            : palette.accentCeladonPhosphor.swiftUIColor
                        context.fill(Path(rect), with: .color(fillCol))
                    }
                }
                .frame(height: 96)
                .background(palette.chassisVoid.swiftUIColor)
                .clipShape(RoundedRectangle(cornerRadius: 8))

                ObservatoryPrecisionSliderRow(
                    title: "Bianzhong Almond Aspect Ratio",
                    formattedValue: String(format: "%.2f · Sui %.0f Hz / Gu %.0f Hz", bianzhongAspect, bianzhongReport.suiFundamentalHz, bianzhongReport.guFundamentalHz),
                    value: $bianzhongAspect,
                    range: 1.15...1.68,
                    step: 0.01,
                    palette: palette
                ) {
                    bianzhongReport = EastAsianAcousticsAndGuqinTreatiseEngine.analyzeBianzhongAndBonshoBronze(
                        almondAspectRatio: bianzhongAspect
                    )
                }
            }
            .padding(12)
            .background(palette.panelSurface.swiftUIColor)
            .overlay(RoundedRectangle(cornerRadius: 12).stroke(palette.bezelHairline.swiftUIColor, lineWidth: 1))
            .clipShape(RoundedRectangle(cornerRadius: 12))

            // 模块 3：20 组元音/呼麦 16 段 Kelly-Lochbaum 声道共振峰仪
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Text("20-VOWEL KELLY-LOCHBAUM VOCAL TRACT & KHOOMEI FORMANT LOCK")
                        .font(.system(size: 11, weight: .bold, design: .monospaced))
                        .foregroundStyle(palette.accentCobaltGear.swiftUIColor)
                    Spacer()
                    Text(vocalReport.isStrictlyPassiveLattice ? "PASSIVE LATTICE" : "CLAMPED")
                        .font(.system(size: 10, weight: .bold, design: .monospaced))
                        .foregroundStyle(palette.accentCeladonPhosphor.swiftUIColor)
                }

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(Array(vowels.enumerated()), id: \.element.id) { idx, vow in
                            let selected = (idx == selectedVowelIndex)
                            Button {
                                selectedVowelIndex = idx
                                recomputeVocal()
                            } label: {
                                Text(vow.vowelLabel)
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
                    let bins = vocalReport.tractTransferResponseDb32
                    guard bins.count > 1 else { return }
                    let minDb = (bins.min() ?? -30.0) - 2.0
                    let maxDb = (bins.max() ?? 20.0) + 2.0
                    let span = max(1.0, maxDb - minDb)
                    var curve = Path()
                    for (idx, db) in bins.enumerated() {
                        let x = CGFloat(idx) / CGFloat(bins.count - 1) * size.width
                        let y = size.height - CGFloat((db - minDb) / span) * (size.height - 16) - 8
                        if idx == 0 {
                            curve.move(to: CGPoint(x: x, y: y))
                        } else {
                            curve.addLine(to: CGPoint(x: x, y: y))
                        }
                    }
                    context.stroke(curve, with: .color(palette.accentCobaltGear.swiftUIColor), lineWidth: 2.0)
                }
                .frame(height: 100)
                .background(palette.chassisVoid.swiftUIColor)
                .clipShape(RoundedRectangle(cornerRadius: 8))

                ObservatoryPrecisionSliderRow(
                    title: "Epilarynx Singer's Formant Boost",
                    formattedValue: String(format: "%.0f%% · F1 %.0f / F2 %.0f Hz", epilarynxBoost * 100.0, vocalReport.scaledFormantsHz[0], vocalReport.scaledFormantsHz[1]),
                    value: $epilarynxBoost,
                    range: 0.0...1.0,
                    step: 0.05,
                    palette: palette
                ) {
                    recomputeVocal()
                }

                Text(currentVowel.phoneticNote)
                    .font(.system(size: 10, weight: .medium, design: .monospaced))
                    .foregroundStyle(palette.inkSecondary.swiftUIColor)
            }
            .padding(12)
            .background(palette.panelSurface.swiftUIColor)
            .overlay(RoundedRectangle(cornerRadius: 12).stroke(palette.bezelHairline.swiftUIColor, lineWidth: 1))
            .clipShape(RoundedRectangle(cornerRadius: 12))
        }
    }

    private func recomputeViolin() {
        let all = CremoneseViolinArchingAndVarnishAtlas.all24HistoricalViolins
        let v = all[min(max(selectedViolinIndex, 0), max(0, all.count - 1))]
        violinReport = CremoneseViolinArchingAndVarnishAtlas.analyzeInstrumentAcoustics(
            entry: v,
            varnishOverride: selectedVarnish,
            relativeHumidityPercent: humidityPercent
        )
    }

    private func recomputeVocal() {
        let all = VocalTractKellyLochbaumAndFormantsEngine.all20VocalTractEntries
        let v = all[min(max(selectedVowelIndex, 0), max(0, all.count - 1))]
        vocalReport = VocalTractKellyLochbaumAndFormantsEngine.evaluateVocalTractLattice(
            entry: v,
            tractLengthScale: tractScale,
            glottalF0Hz: 146.832,
            epilarynxConstrictionBoost: epilarynxBoost
        )
    }
}
