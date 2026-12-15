import SwiftUI

/// 【职责说明】：科学天文台第 13 翼交互界面，整合历史键盘乐器（羽管键琴、击弦古钢琴、早期钢琴）、世界弹拨乐器（竖琴、鲁特琴、西塔琴）、阿拉伯玛卡姆/土耳其马卡姆/波斯达斯特加与印度拉格/塔拉引擎。
/// 【设计模式】：观察者交互展翼视图（Observatory Interactive Wing View）。
/// 【设计原则】：遵循零物理积分在 `View.body`、纯英文用户文案、44pt 触控热区与 WCAG AA 对比度准则。
public struct ObservatoryWorldMusicologyAndKeyboardsWingView: View {
    private let palette: PolyThemePalette
    private let isCompact: Bool

    @State private var selectedKeyboardIndex: Int = 0
    @State private var selectedPluckedIndex: Int = 0
    @State private var selectedMaqamIndex: Int = 0
    @State private var selectedRagaIndex: Int = 0
    @State private var selectedTalaIndex: Int = 0
    @State private var referenceSaHz: Double = 261.6256
    @State private var keyVelocityMps: Double = 1.65

    /// 初始化第 13 翼世界音乐学与历史键盘实验台视图。
    public init(palette: PolyThemePalette, isCompact: Bool) {
        self.palette = palette
        self.isCompact = isCompact
    }

    /// 渲染历史键盘弦张力、世界弹拨偏振、玛卡姆 53 音差圆环与印度 22 什鲁蒂拉格工作台。
    public var body: some View {
        let keyboards = HarpsichordClavichordAndFortepianoAtlas.all20HistoricalKeyboards
        let activeKeyboard = keyboards[min(max(0, selectedKeyboardIndex), max(0, keyboards.count - 1))]
        let pluckedList = HistoricalHarpLuteAndSitarOrganologyAtlas.all20PluckedInstruments
        let activePlucked = pluckedList[min(max(0, selectedPluckedIndex), max(0, pluckedList.count - 1))]
        let maqams = ArabicMaqamTurkishMakamAndPersianDastgahAtlas.all24MiddleEasternModes
        let activeMaqam = maqams[min(max(0, selectedMaqamIndex), max(0, maqams.count - 1))]
        let ragas = RagaThaatAndHindustaniTalaEngine.all24HindustaniRagas
        let activeRaga = ragas[min(max(0, selectedRagaIndex), max(0, ragas.count - 1))]
        let talas = RagaThaatAndHindustaniTalaEngine.all12HindustaniTalas
        let activeTala = talas[min(max(0, selectedTalaIndex), max(0, talas.count - 1))]

        VStack(alignment: .leading, spacing: 14) {
            sectionHeader(
                title: "HISTORICAL KEYBOARDS & PLUCKED ORGANOLOGY",
                subtitle: "Harpsichord Wire Safety, Clavichord Bebung & Dual-Polarization Decay"
            )

            keyboardPanel(keyboards: keyboards, active: activeKeyboard)
            pluckedPanel(instruments: pluckedList, active: activePlucked)

            sectionHeader(
                title: "MAQAM, MAKAM, DASTGAH & HINDUSTANI RAGA",
                subtitle: "53-Holdrian Comma Closure, 22-Shruti Just Intonation & Tala Cycles"
            )

            maqamPanel(maqams: maqams, active: activeMaqam)
            ragaAndTalaPanel(ragas: ragas, activeRaga: activeRaga, talas: talas, activeTala: activeTala)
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

    private func keyboardPanel(
        keyboards: [HistoricalKeyboardArchiveEntry],
        active: HistoricalKeyboardArchiveEntry
    ) -> some View {
        let report = HarpsichordClavichordAndFortepianoAtlas.analyzeKeyboardStringPhysics(
            entry: active,
            pitchShiftSemitones: 0.0,
            bebungFingerForceNewtons: keyVelocityMps * 1.8
        )

        return VStack(alignment: .leading, spacing: 10) {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(Array(keyboards.enumerated()), id: \.offset) { idx, item in
                        Button {
                            selectedKeyboardIndex = idx
                        } label: {
                            Text(item.instrumentTitle)
                                .font(.system(size: 11, weight: .semibold, design: .monospaced))
                                .foregroundStyle(idx == selectedKeyboardIndex ? palette.onBrassInk.swiftUIColor : palette.inkPrimary.swiftUIColor)
                                .padding(.horizontal, 12)
                                .frame(minHeight: 44)
                                .background(idx == selectedKeyboardIndex ? palette.accentTourbillonBrass.swiftUIColor : palette.cardElevated.swiftUIColor)
                                .overlay(RoundedRectangle(cornerRadius: 8).stroke(palette.bezelHairline.swiftUIColor, lineWidth: 1))
                                .clipShape(RoundedRectangle(cornerRadius: 8))
                        }
                        .buttonStyle(.plain)
                    }
                }
            }

            HStack(spacing: 12) {
                metricTile(label: "MAKER & YEAR", value: active.makerPlaceYear)
                metricTile(label: "WIRE SAFETY", value: String(format: "%.2fx", report.breakingStressSafetyFactor))
                metricTile(label: "INHARM B", value: String(format: "%.5f", report.inharmonicityCoefficientB))
                if !isCompact {
                    metricTile(label: "BEBUNG BEND", value: String(format: "+%.1f ct", report.clavichordBebungMaxBendCents))
                }
            }

            HStack(spacing: 10) {
                Text("TOUCH VELOCITY: \(String(format: "%.2f", keyVelocityMps)) m/s")
                    .font(.system(size: 11, weight: .medium, design: .monospaced))
                    .foregroundStyle(palette.inkSecondary.swiftUIColor)
                Slider(value: $keyVelocityMps, in: 0.4...3.8, step: 0.05)
                    .tint(palette.accentTourbillonBrass.swiftUIColor)
            }
        }
        .padding(12)
        .background(palette.panelSurface.swiftUIColor)
        .overlay(RoundedRectangle(cornerRadius: 12).stroke(palette.bezelHairline.swiftUIColor, lineWidth: 1))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private func pluckedPanel(
        instruments: [HistoricalPluckedInstrumentEntry],
        active: HistoricalPluckedInstrumentEntry
    ) -> some View {
        let report = HistoricalHarpLuteAndSitarOrganologyAtlas.analyzePluckedOrganology(
            entry: active
        )

        return VStack(alignment: .leading, spacing: 10) {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(Array(instruments.enumerated()), id: \.offset) { idx, item in
                        Button {
                            selectedPluckedIndex = idx
                        } label: {
                            Text(item.instrumentTitle)
                                .font(.system(size: 11, weight: .semibold, design: .monospaced))
                                .foregroundStyle(idx == selectedPluckedIndex ? palette.onCeladonInk.swiftUIColor : palette.inkPrimary.swiftUIColor)
                                .padding(.horizontal, 12)
                                .frame(minHeight: 44)
                                .background(idx == selectedPluckedIndex ? palette.accentCeladonPhosphor.swiftUIColor : palette.cardElevated.swiftUIColor)
                                .overlay(RoundedRectangle(cornerRadius: 8).stroke(palette.bezelHairline.swiftUIColor, lineWidth: 1))
                                .clipShape(RoundedRectangle(cornerRadius: 8))
                        }
                        .buttonStyle(.plain)
                    }
                }
            }

            HStack(spacing: 12) {
                metricTile(label: "PROMPT T60", value: String(format: "%.2f s", report.verticalPolarizationT60Sec))
                metricTile(label: "AFTERSOUND", value: String(format: "%.2f s", report.horizontalPolarizationT60Sec))
                metricTile(label: "JAWARI LIFT", value: String(format: "+%.0f Hz", report.grazingCentroidLiftHz))
                if !isCompact {
                    metricTile(label: "STRINGS", value: "\(active.totalStringCount) total")
                }
            }
        }
        .padding(12)
        .background(palette.panelSurface.swiftUIColor)
        .overlay(RoundedRectangle(cornerRadius: 12).stroke(palette.bezelHairline.swiftUIColor, lineWidth: 1))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private func maqamPanel(
        maqams: [MiddleEasternModalEntry],
        active: MiddleEasternModalEntry
    ) -> some View {
        let report = ArabicMaqamTurkishMakamAndPersianDastgahAtlas.analyzeModalEntry(
            entry: active,
            tonicFrequencyHz: 293.6648
        )
        return VStack(alignment: .leading, spacing: 10) {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(Array(maqams.enumerated()), id: \.offset) { idx, item in
                        Button {
                            selectedMaqamIndex = idx
                        } label: {
                            Text(item.modalTitle)
                                .font(.system(size: 11, weight: .semibold, design: .monospaced))
                                .foregroundStyle(idx == selectedMaqamIndex ? palette.onBrassInk.swiftUIColor : palette.inkPrimary.swiftUIColor)
                                .padding(.horizontal, 12)
                                .frame(minHeight: 44)
                                .background(idx == selectedMaqamIndex ? palette.accentTourbillonBrass.swiftUIColor : palette.cardElevated.swiftUIColor)
                                .overlay(RoundedRectangle(cornerRadius: 8).stroke(palette.bezelHairline.swiftUIColor, lineWidth: 1))
                                .clipShape(RoundedRectangle(cornerRadius: 8))
                        }
                        .buttonStyle(.plain)
                    }
                }
            }

            HStack(spacing: 12) {
                metricTile(label: "TRADITION", value: active.tradition.rawValue)
                metricTile(label: "53-COMMA SUM", value: "\(report.commaSumTotal) / 53")
                metricTile(label: "NEUTRAL TONES", value: "\(report.neutralMicrotoneDegreeCount) deg")
                if !isCompact {
                    metricTile(label: "LOWER JINS", value: active.lowerJinsName)
                }
            }
        }
        .padding(12)
        .background(palette.panelSurface.swiftUIColor)
        .overlay(RoundedRectangle(cornerRadius: 12).stroke(palette.bezelHairline.swiftUIColor, lineWidth: 1))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private func ragaAndTalaPanel(
        ragas: [HindustaniRagaArchiveEntry],
        activeRaga: HindustaniRagaArchiveEntry,
        talas: [HindustaniTalaCycleEntry],
        activeTala: HindustaniTalaCycleEntry
    ) -> some View {
        let report = RagaThaatAndHindustaniTalaEngine.analyzeRagaShrutiProfile(
            entry: activeRaga,
            tonicSaHz: referenceSaHz
        )
        let shrutiTable = RagaThaatAndHindustaniTalaEngine.twentyTwoShrutiRatios
        let vadiLabel = shrutiTable[min(max(0, activeRaga.vadiShrutiIndex), shrutiTable.count - 1)].name
        let samvadiLabel = shrutiTable[min(max(0, activeRaga.samvadiShrutiIndex), shrutiTable.count - 1)].name

        return VStack(alignment: .leading, spacing: 10) {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(Array(ragas.enumerated()), id: \.offset) { idx, raga in
                        Button {
                            selectedRagaIndex = idx
                        } label: {
                            Text(raga.ragaName)
                                .font(.system(size: 11, weight: .semibold, design: .monospaced))
                                .foregroundStyle(idx == selectedRagaIndex ? palette.onCeladonInk.swiftUIColor : palette.inkPrimary.swiftUIColor)
                                .padding(.horizontal, 12)
                                .frame(minHeight: 44)
                                .background(idx == selectedRagaIndex ? palette.accentCeladonPhosphor.swiftUIColor : palette.cardElevated.swiftUIColor)
                                .overlay(RoundedRectangle(cornerRadius: 8).stroke(palette.bezelHairline.swiftUIColor, lineWidth: 1))
                                .clipShape(RoundedRectangle(cornerRadius: 8))
                        }
                        .buttonStyle(.plain)
                    }
                }
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(Array(talas.enumerated()), id: \.offset) { idx, tala in
                        Button {
                            selectedTalaIndex = idx
                        } label: {
                            Text(tala.talaName)
                                .font(.system(size: 11, weight: .semibold, design: .monospaced))
                                .foregroundStyle(idx == selectedTalaIndex ? palette.onBrassInk.swiftUIColor : palette.inkPrimary.swiftUIColor)
                                .padding(.horizontal, 12)
                                .frame(minHeight: 44)
                                .background(idx == selectedTalaIndex ? palette.accentTourbillonBrass.swiftUIColor : palette.cardElevated.swiftUIColor)
                                .overlay(RoundedRectangle(cornerRadius: 8).stroke(palette.bezelHairline.swiftUIColor, lineWidth: 1))
                                .clipShape(RoundedRectangle(cornerRadius: 8))
                        }
                        .buttonStyle(.plain)
                    }
                }
            }

            HStack(spacing: 12) {
                metricTile(label: "THAAT & TIME", value: "\(activeRaga.thaat.rawValue) · \(activeRaga.prahar.rawValue)")
                metricTile(label: "VADI / SAMVADI", value: "\(vadiLabel) / \(samvadiLabel)")
                metricTile(label: "SWARAS", value: "\(report.arohaFrequenciesHz.count) · \(report.jatiClassificationLabel)")
                if !isCompact {
                    metricTile(label: "TALA VIBHAG", value: activeTala.vibhagPartition.map(String.init).joined(separator: "-"))
                }
            }

            HStack(spacing: 10) {
                Text("SA TONIC: \(String(format: "%.1f", referenceSaHz)) Hz")
                    .font(.system(size: 11, weight: .medium, design: .monospaced))
                    .foregroundStyle(palette.inkSecondary.swiftUIColor)
                Slider(value: $referenceSaHz, in: 130.0...440.0, step: 1.0)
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
