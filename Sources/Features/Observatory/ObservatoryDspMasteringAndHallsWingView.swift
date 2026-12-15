import SwiftUI

/// 【职责说明】：科学天文台第 16 翼视图，交互式展示高阶 3rd-Order Ambisonics 球谐与 Gerzon 能量矢量定位、模拟磁带机偏磁与 Dolby SR 压扩、IEC 60268-16 语音清晰度 STI/STIPA 及耳蜗 DPOAE 临界频带掩蔽。
/// 【设计模式】：显式动作刷新缓存快照视图（Explicit-Action Cached Snapshot View）。
/// 【设计原则】：严禁在 `body` 内执行 DSP 或心理声学迭代，100% 纯英文 UI 字符串，所有交互按钮满足 `>= 44×44pt`。
public struct ObservatoryDspMasteringAndHallsWingView: View {
    private let palette: PolyThemePalette
    private let isCompact: Bool

    @State private var selectedAmbisonicsOrder: AmbisonicsOrder = .thirdOrder
    @State private var selectedDecodingMode: AmbisonicsDecodingWeightMode = .maxRE
    @State private var selectedTapeStandard: AnalogTapeEqualizationStandard = .iec15Ips
    @State private var selectedDolbySystem: DolbyNoiseReductionSystem = .dolbySR
    @State private var selectedRoomRt60: Double = 1.2

    @State private var gerzonAudit: GerzonLocalizationAudit
    @State private var tapeHeadAudit: TapeHeadResponseAudit
    @State private var dolbyAudit: DolbyCompandingTransferAudit
    @State private var stiReport: SpeechIntelligibilityAuditReport
    @State private var dpoaeAudit: OtoacousticEmissionProductAudit

    /// 初始化第 16 翼空间声场、磁带母带与耳蜗掩蔽实验视图并预计算初始快照。
    public init(palette: PolyThemePalette, isCompact: Bool) {
        self.palette = palette
        self.isCompact = isCompact

        let speakers = SpatialAmbisonicsHigherOrderSphericalHarmonicsEngine.generateUniformSphericalSpeakerLayout(count: 20)
        let target = SphericalAcousticDirection(azimuthDegrees: 35.0, elevationDegrees: 18.0)
        let gerzon = SpatialAmbisonicsHigherOrderSphericalHarmonicsEngine.auditGerzonLocalization(
            targetDirection: target,
            speakerDirections: speakers,
            order: .thirdOrder,
            mode: .maxRE
        )
        let formulation = TapeMachineCalibrationBiasAndDolbyNoiseReductionEngine.classicFormulations[0]
        let head = TapeMachineCalibrationBiasAndDolbyNoiseReductionEngine.evaluateHeadResponse(
            standard: .iec15Ips,
            formulation: formulation,
            frequencyHz: 12_000.0
        )
        let dolby = TapeMachineCalibrationBiasAndDolbyNoiseReductionEngine.evaluateDolbyCompanding(
            system: .dolbySR,
            frequencyHz: 5_000.0,
            inputLevelDbRelDolby: -36.0
        )
        let sti = SpeechIntelligibilityStiRastiAndArticulationIndexEngine.evaluateRoomSpeechIntelligibility(
            rt60ByOctaveSeconds: [1.5, 1.4, 1.2, 1.2, 1.1, 0.9, 0.7],
            snrByOctaveDb: [18.0, 20.0, 22.0, 22.0, 20.0, 18.0, 16.0]
        )
        let dpoae = CochlearOtoacousticEmissionsAndCriticalBandMaskingEngine.evaluateDistortionProductOtoacousticEmission(
            primaryF1Hz: 2000.0,
            primaryF2Hz: 2440.0
        )

        self._gerzonAudit = State(initialValue: gerzon)
        self._tapeHeadAudit = State(initialValue: head)
        self._dolbyAudit = State(initialValue: dolby)
        self._stiReport = State(initialValue: sti)
        self._dpoaeAudit = State(initialValue: dpoae)
    }

    /// 渲染第 16 翼高阶声场、磁带校准与心理声学模块卡片。
    public var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            sectionHeaderCard(
                title: "WING 16 · HOA AMBISONICS, TAPE CALIBRATION & STI",
                subtitle: "3rd-Order SN3D Gerzon Vectors, NAB/IEC Head Loss, Dolby SR, IEC 60268-16 STI & DPOAE"
            )

            ambisonicsGerzonCard
            tapeAndDolbyCard
            speechStiAndCochleaCard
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

    private var ambisonicsGerzonCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("HIGHER-ORDER AMBISONICS (ACN/SN3D) & GERZON AUDIT")
                .font(.system(size: 12, weight: .bold, design: .monospaced))
                .foregroundStyle(palette.inkPrimary.swiftUIColor)

            HStack(spacing: 8) {
                ForEach(AmbisonicsOrder.allCases, id: \.self) { order in
                    let active = selectedAmbisonicsOrder == order
                    Button {
                        selectedAmbisonicsOrder = order
                        recomputeAmbisonics()
                    } label: {
                        Text("O\(order.rawValue) (\(order.channelCount)ch)")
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
                ForEach(AmbisonicsDecodingWeightMode.allCases, id: \.self) { mode in
                    let active = selectedDecodingMode == mode
                    Button {
                        selectedDecodingMode = mode
                        recomputeAmbisonics()
                    } label: {
                        Text(mode.rawValue)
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
                ("VELOCITY |rV|", String(format: "%.3f", gerzonAudit.velocityVectorMagnitude)),
                ("ENERGY |rE|", String(format: "%.3f", gerzonAudit.energyVectorMagnitude)),
                ("ANGULAR ERR", String(format: "%.2f deg", gerzonAudit.energyAngularErrorDegrees)),
                ("PRESSURE DEV", String(format: "%+.2f dB", gerzonAudit.pressureGainDeviationDb))
            ])
        }
        .padding(12)
        .background(palette.panelSurface.swiftUIColor)
        .overlay(RoundedRectangle(cornerRadius: 10).stroke(palette.bezelHairline.swiftUIColor, lineWidth: 1))
        .clipShape(RoundedRectangle(cornerRadius: 10))
    }

    private var tapeAndDolbyCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("ANALOG TAPE HEAD LOSS & DOLBY COMPANDING")
                .font(.system(size: 12, weight: .bold, design: .monospaced))
                .foregroundStyle(palette.inkPrimary.swiftUIColor)

            HStack(spacing: 8) {
                ForEach([AnalogTapeEqualizationStandard.nab15Ips, .iec15Ips, .aes30Ips], id: \.self) { std in
                    let active = selectedTapeStandard == std
                    Button {
                        selectedTapeStandard = std
                        recomputeTapeAndDolby()
                    } label: {
                        Text(std.rawValue)
                            .font(.system(size: 10, weight: .bold, design: .monospaced))
                            .foregroundStyle(active ? palette.onBrassInk.swiftUIColor : palette.inkPrimary.swiftUIColor)
                            .frame(maxWidth: .infinity, minHeight: 44)
                            .background(active ? palette.accentTourbillonBrass.swiftUIColor : palette.cardElevated.swiftUIColor)
                            .clipShape(RoundedRectangle(cornerRadius: 8))
                    }
                    .buttonStyle(.plain)
                }
            }

            HStack(spacing: 8) {
                ForEach(DolbyNoiseReductionSystem.allCases, id: \.self) { sys in
                    let active = selectedDolbySystem == sys
                    Button {
                        selectedDolbySystem = sys
                        recomputeTapeAndDolby()
                    } label: {
                        Text(sys.rawValue)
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
                ("GAP LOSS 12k", String(format: "%.2f dB", tapeHeadAudit.gapLossDb)),
                ("WALLACE LOSS", String(format: "%.2f dB", tapeHeadAudit.spacingLossDb)),
                ("NET RESP 12k", String(format: "%+.2f dB", tapeHeadAudit.netResponseDb)),
                ("DOLBY BOOST", String(format: "+%.1f dB", dolbyAudit.encodeBoostDb)),
                ("EFFECTIVE NR", String(format: "%.1f dB", dolbyAudit.effectiveNoiseReductionDb)),
                ("WAVELENGTH", String(format: "%.1f um", tapeHeadAudit.recordedWavelengthMicrons))
            ])
        }
        .padding(12)
        .background(palette.panelSurface.swiftUIColor)
        .overlay(RoundedRectangle(cornerRadius: 10).stroke(palette.bezelHairline.swiftUIColor, lineWidth: 1))
        .clipShape(RoundedRectangle(cornerRadius: 10))
    }

    private var speechStiAndCochleaCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("IEC 60268-16 SPEECH STI & COCHLEAR DPOAE")
                .font(.system(size: 12, weight: .bold, design: .monospaced))
                .foregroundStyle(palette.inkPrimary.swiftUIColor)

            HStack(spacing: 8) {
                ForEach([0.4, 0.9, 1.6, 2.8], id: \.self) { rt in
                    let active = abs(selectedRoomRt60 - rt) < 0.05
                    Button {
                        selectedRoomRt60 = rt
                        recomputeSti()
                    } label: {
                        Text(String(format: "RT60 %.1fs", rt))
                            .font(.system(size: 10, weight: .bold, design: .monospaced))
                            .foregroundStyle(active ? palette.onBrassInk.swiftUIColor : palette.inkPrimary.swiftUIColor)
                            .frame(maxWidth: .infinity, minHeight: 44)
                            .background(active ? palette.accentTourbillonBrass.swiftUIColor : palette.cardElevated.swiftUIColor)
                            .clipShape(RoundedRectangle(cornerRadius: 8))
                    }
                    .buttonStyle(.plain)
                }
            }

            metricGrid(items: [
                ("FULL STI", String(format: "%.3f", stiReport.fullStiScore)),
                ("STIPA FAST", String(format: "%.3f", stiReport.stipaScore)),
                ("ALCONS LOSS", String(format: "%.1f%%", stiReport.articulationLossConsonantsPercent)),
                ("RATING", stiReport.rating.rawValue),
                ("DPOAE 2f1-f2", String(format: "%.0f Hz", dpoaeAudit.cubicDifferenceToneHz)),
                ("DPOAE LEVEL", String(format: "%+.1f dB", dpoaeAudit.estimatedDpoaeLevelDbSpl))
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

    private func recomputeAmbisonics() {
        let speakers = SpatialAmbisonicsHigherOrderSphericalHarmonicsEngine.generateUniformSphericalSpeakerLayout(count: 20)
        let target = SphericalAcousticDirection(azimuthDegrees: 35.0, elevationDegrees: 18.0)
        gerzonAudit = SpatialAmbisonicsHigherOrderSphericalHarmonicsEngine.auditGerzonLocalization(
            targetDirection: target,
            speakerDirections: speakers,
            order: selectedAmbisonicsOrder,
            mode: selectedDecodingMode
        )
    }

    private func recomputeTapeAndDolby() {
        let formulation = TapeMachineCalibrationBiasAndDolbyNoiseReductionEngine.classicFormulations[0]
        tapeHeadAudit = TapeMachineCalibrationBiasAndDolbyNoiseReductionEngine.evaluateHeadResponse(
            standard: selectedTapeStandard,
            formulation: formulation,
            frequencyHz: 12_000.0
        )
        dolbyAudit = TapeMachineCalibrationBiasAndDolbyNoiseReductionEngine.evaluateDolbyCompanding(
            system: selectedDolbySystem,
            frequencyHz: 5_000.0,
            inputLevelDbRelDolby: -36.0
        )
    }

    private func recomputeSti() {
        let rt = selectedRoomRt60
        stiReport = SpeechIntelligibilityStiRastiAndArticulationIndexEngine.evaluateRoomSpeechIntelligibility(
            rt60ByOctaveSeconds: [rt * 1.2, rt * 1.1, rt, rt, rt * 0.92, rt * 0.78, rt * 0.62],
            snrByOctaveDb: [18.0, 20.0, 22.0, 22.0, 20.0, 18.0, 16.0]
        )
    }
}
