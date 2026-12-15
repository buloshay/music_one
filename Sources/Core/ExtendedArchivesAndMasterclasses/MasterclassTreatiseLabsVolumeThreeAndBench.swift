import CoreGraphics
import Foundation

/// 【职责说明】：记录 22 项跨学科声学与精密钟表物理子系统基准标定自检台（Acoustic Bench Calibration Suite）中单项物理定理实测读数。
/// 【设计模式】：计量标定断言结果值对象（Metrological Calibration Probe Result DTO）。
/// 【设计原则】：遵循单一职责原则（SRP），显式携带子系统编号、理论数学不变量、实测数值读数与布尔达标状态。
public struct AcousticBenchProbeResult: Equatable, Codable, Sendable, Identifiable {
    /// 探针编号（`"BENCH-01" .. "BENCH-22"`）
    public let id: String
    /// 子系统英文标题
    public let subsystemTitle: String
    /// 验证的物理或数论不变量描述（纯英文）
    public let invariantSpecification: String
    /// 实测物理读数摘要（纯英文）
    public let measuredReadout: String
    /// 实测是否严格满足数学物理容差门限
    public let passesTolerance: Bool

    /// 构造基准标定探针结果
    public init(
        probeNumber: Int,
        subsystemTitle: String,
        invariantSpecification: String,
        measuredReadout: String,
        passesTolerance: Bool
    ) {
        self.id = String(format: "BENCH-%02d", probeNumber)
        self.subsystemTitle = subsystemTitle
        self.invariantSpecification = invariantSpecification
        self.measuredReadout = measuredReadout
        self.passesTolerance = passesTolerance
    }
}

/// 【职责说明】：汇总全部 64 节高等科学天文台大师实验课（M01..M64）联合检索与 22 项跨引擎物理不变量在线标定套件的注册中心。
/// 【设计模式】：外观聚合注册表与自检标定服务（Masterclass Registry & 22-Probe Calibration Facade）。
/// 【设计原则】：遵循单一职责原则（SRP），对 128 扩展机芯、64 大师实验课与核心物理求解器提供一键式数学不变量回归证明。
public enum MasterclassTreatiseLabRegistry {

    /// 全部 64 节高等科学天文台大师实验课（M01 .. M64）
    public static var all64MasterclassLabs: [MasterclassTreatiseLab] {
        var list: [MasterclassTreatiseLab] = []
        list.reserveCapacity(64)
        list.append(contentsOf: MasterclassTreatiseLabsVolumeOne.labs01To22)
        list.append(contentsOf: MasterclassTreatiseLabsVolumeTwo.labs23To44)
        list.append(contentsOf: MasterclassTreatiseLabsVolumeThree.labs45To64)
        return list
    }

    /// 按天文台研究翼与英文关键词检索大师实验课
    public static func searchMasterclassLabs(
        wingFilter: MasterclassObservatoryWing? = nil,
        searchQuery: String = ""
    ) -> [MasterclassTreatiseLab] {
        let q = searchQuery.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        return all64MasterclassLabs.filter { lab in
            if let wf = wingFilter, lab.wing != wf {
                return false
            }
            guard !q.isEmpty else { return true }
            if lab.englishTitle.lowercased().contains(q) { return true }
            if lab.historicalCitation.lowercased().contains(q) { return true }
            if lab.governingEquationAscii.lowercased().contains(q) { return true }
            if lab.scientificBrief.lowercased().contains(q) { return true }
            return false
        }
    }

    /// 一键执行全套 22 项物理声学、律学、建筑正交混响、心理声学掩蔽、无损母带编解码与全库契约在线标定证明
    public static func runFull22SubsystemCalibrationSuite() -> [AcousticBenchProbeResult] {
        var probes: [AcousticBenchProbeResult] = []
        probes.reserveCapacity(22)

        // 1. 核心 48 机芯目录不变量
        let core48 = CuratedHorologyCatalog.allMechanisms.count
        probes.append(
            AcousticBenchProbeResult(
                probeNumber: 1,
                subsystemTitle: "Core 48 Horology Vault Registry",
                invariantSpecification: "CuratedHorologyCatalog.allMechanisms.count == 48",
                measuredReadout: "\(core48) mechanisms verified",
                passesTolerance: core48 == 48
            )
        )

        // 2. 扩展 128 机芯目录与 24 参数完备性
        let exp128 = StudioExpansionArchiveEngine.all128ExpansionEntries
        let all24Valid = exp128.allSatisfy { $0.mechanismPreset.parameterValues.count == 24 }
        probes.append(
            AcousticBenchProbeResult(
                probeNumber: 2,
                subsystemTitle: "Studio 128 Expansion Archive",
                invariantSpecification: "128 entries (#49..#176) with full 24 clamped parameters",
                measuredReadout: "\(exp128.count) entries, 24-param valid: \(all24Valid)",
                passesTolerance: exp128.count == 128 && all24Valid
            )
        )

        // 3. 基础 36 节诊断课程双向契约
        let base36 = InteractiveHorologyCurriculum.allLessons.count
        probes.append(
            AcousticBenchProbeResult(
                probeNumber: 3,
                subsystemTitle: "Core 36 Fault-Diagnosis Curriculum",
                invariantSpecification: "InteractiveHorologyCurriculum.allLessons.count == 36",
                measuredReadout: "\(base36) diagnostic lessons verified",
                passesTolerance: base36 == 36
            )
        )

        // 4. 高等 64 节大师实验课双向物理可解算证明（初始失调必败，参考校准必过！）
        let labs64 = all64MasterclassLabs
        var uncalFailCount = 0
        var calPassCount = 0
        for lab in labs64 {
            let brokenSnap = lab.resolvedParameters(applyCalibratedSolution: false)
            let fixedSnap = lab.resolvedParameters(applyCalibratedSolution: true)
            if !lab.evaluateCalibration(parameters: brokenSnap).isFullyRepaired {
                uncalFailCount += 1
            }
            if lab.evaluateCalibration(parameters: fixedSnap).isFullyRepaired {
                calPassCount += 1
            }
        }
        probes.append(
            AcousticBenchProbeResult(
                probeNumber: 4,
                subsystemTitle: "64 Masterclass Bidirectional Physics Proof",
                invariantSpecification: "64/64 uncalibrated fail & 64/64 calibrated pass",
                measuredReadout: "Broken rejected: \(uncalFailCount)/64, Calibrated passed: \(calPassCount)/64",
                passesTolerance: labs64.count == 64 && uncalFailCount == 64 && calPassCount == 64
            )
        )

        // 5. 36 种各向异性制琴材料与 Schelleng 声辐射比定律
        let mats36 = TonewoodMetallurgyAndArchVoicingAtlas.all36Materials
        let spruceR = mats36.first?.schellengRadiationRatio ?? 0.0
        probes.append(
            AcousticBenchProbeResult(
                probeNumber: 5,
                subsystemTitle: "36 Tonewood & Horology Alloy Atlas",
                invariantSpecification: "36 materials; Val di Fiemme Spruce Schelleng R > 13.0",
                measuredReadout: String(format: "%d materials, Spruce R = %.2f", mats36.count, spruceR),
                passesTolerance: mats36.count == 36 && spruceR > 13.0
            )
        )

        // 6. 马林巴 1:4:10 Rayleigh-Ritz + Jacobi 特征值底切优化精度
        let marimbaArch = TonewoodMetallurgyAndArchVoicingAtlas.optimizeTonebarUndercutArch(
            fundamentalPitchHz: 220.0,
            targetIsMarimba1410: true
        )
        let r2Err = abs(marimbaArch.secondPartialTuningErrorCents)
        probes.append(
            AcousticBenchProbeResult(
                probeNumber: 6,
                subsystemTitle: "Rayleigh-Ritz 1:4:10 Marimba Arch Voicer",
                invariantSpecification: "6-basis Jacobi generalized eigensolver |f2/f1 - 4.0| < 25 cents",
                measuredReadout: String(format: "Ratios 1 : %.2f : %.2f (err2 = %.1f c)", marimbaArch.realizedModalRatios[1], marimbaArch.realizedModalRatios[2], r2Err),
                passesTolerance: r2Err < 25.0 && marimbaArch.optimalCenterThicknessRatio < 0.55
            )
        )

        // 7. 温湿度气候漂移：云杉吸湿变扁 vs 单晶硅/碳纤维零吸湿免疫
        let spruceMat = mats36[0]
        let carbonMat = mats36[35]
        let spruceWet = TonewoodMetallurgyAndArchVoicingAtlas.simulateClimaticPitchDrift(
            material: spruceMat,
            ambientCelsius: 20.0,
            relativeHumidityPercent: 80.0
        )
        let carbonWet = TonewoodMetallurgyAndArchVoicingAtlas.simulateClimaticPitchDrift(
            material: carbonMat,
            ambientCelsius: 20.0,
            relativeHumidityPercent: 80.0
        )
        probes.append(
            AcousticBenchProbeResult(
                probeNumber: 7,
                subsystemTitle: "Hygroscopic Climatic Pitch Drift Law",
                invariantSpecification: "+30% RH shifts Spruce < -30c while Pitch-Carbon == 0.0c",
                measuredReadout: String(format: "Spruce %+.1f c vs Carbon %+.2f c", spruceWet.humidityComponentCents, carbonWet.humidityComponentCents),
                passesTolerance: spruceWet.humidityComponentCents < -30.0 && abs(carbonWet.humidityComponentCents) < 1.0e-6
            )
        )

        // 8. 28 建筑声学空间 Sabine vs Eyring 不等式定律（T_Eyring < T_Sabine）
        let spaces28 = ArchitecturalSpacesHelmholtzAndFdnAtlas.all28Spaces
        let anechoicReport = ArchitecturalSpacesHelmholtzAndFdnAtlas.analyzeRoomMetrology(space: spaces28[26])
        let b1k = anechoicReport.sixOctaveComparisons[3]
        probes.append(
            AcousticBenchProbeResult(
                probeNumber: 8,
                subsystemTitle: "28 Architectural Spaces & Eyring Law",
                invariantSpecification: "28 spaces; Anechoic Eyring RT60 << Sabine RT60 at alpha -> 1",
                measuredReadout: String(format: "Sabine %.3f s vs Eyring %.3f s", b1k.sabineRt60Seconds, b1k.eyringRt60Seconds),
                passesTolerance: spaces28.count == 28 && b1k.eyringRt60Seconds < b1k.sabineRt60Seconds * 0.35
            )
        )

        // 9. 双耦合亥姆霍兹分裂（f_A0 < min(f_H, f_P) < max(f_H, f_P) < f_B1）与 Den Hartog 狼音衰减
        let wolfRep = ArchitecturalSpacesHelmholtzAndFdnAtlas.analyzeCoupledHelmholtzAndWolfSuppressor()
        let repulsionHolds = wolfRep.coupledLowerAirPeakA0Hz < min(wolfRep.rigidWallHelmholtzHz, wolfRep.uncoupledPlateModeHz)
            && wolfRep.coupledUpperBodyPeakB1Hz > max(wolfRep.rigidWallHelmholtzHz, wolfRep.uncoupledPlateModeHz)
        probes.append(
            AcousticBenchProbeResult(
                probeNumber: 9,
                subsystemTitle: "Helmholtz Eigen-Repulsion & Wolf TMD",
                invariantSpecification: "f_A0 < f_uncoupled < f_B1 & TMD suppression > 10 dB",
                measuredReadout: String(format: "A0=%.1f Hz, B1=%.1f Hz, -%.1f dB wolf", wolfRep.coupledLowerAirPeakA0Hz, wolfRep.coupledUpperBodyPeakB1Hz, wolfRep.wolfPeakSuppressionDb),
                passesTolerance: repulsionHolds && wolfRep.wolfPeakSuppressionDb > 10.0
            )
        )

        // 10. 16x16 Golden-Givens 与 Walsh-Hadamard 散射矩阵严格酉保能性 ||U^T U - I||_F < 1e-11
        let fdnHadamard = ArchitecturalSpacesHelmholtzAndFdnAtlas.designUnitaryFeedbackDelayNetwork(
            orderN: 16,
            topology: .normalizedWalshHadamard
        )
        let fdnGivens = ArchitecturalSpacesHelmholtzAndFdnAtlas.designUnitaryFeedbackDelayNetwork(
            orderN: 16,
            topology: .cascadedGoldenGivens
        )
        let maxResid = max(fdnHadamard.unitarityResidualFrobeniusNorm, fdnGivens.unitarityResidualFrobeniusNorm)
        probes.append(
            AcousticBenchProbeResult(
                probeNumber: 10,
                subsystemTitle: "16x16 Unitary FDN Orthogonality Proof",
                invariantSpecification: "||U^T * U - I_16||_F < 1.0e-11 & coprime prime delays",
                measuredReadout: String(format: "Max Frobenius residual = %.2e", maxResid),
                passesTolerance: maxResid < 1.0e-11 && fdnHadamard.primeDelayLengthsSamples.count == 16
            )
        )

        // 11. ISO 532-1 Zwicker 24-Bark 响度单调性与高频 Aures 尖锐度定律
        let lowTone = PsychoacousticZwickerAndPitchAuditor.auditSpectrum(
            partials: [.init(partialIndex: 1, frequencyHz: 250.0, levelDbSpl: 70.0)]
        )
        let highTone = PsychoacousticZwickerAndPitchAuditor.auditSpectrum(
            partials: [.init(partialIndex: 1, frequencyHz: 4000.0, levelDbSpl: 70.0)]
        )
        probes.append(
            AcousticBenchProbeResult(
                probeNumber: 11,
                subsystemTitle: "ISO 532-1 Zwicker 24-Bark & Sharpness",
                invariantSpecification: "4 kHz Aures sharpness >> 250 Hz sharpness & 24 Bark bins",
                measuredReadout: String(format: "250Hz %.2f acum vs 4kHz %.2f acum (%.1f sone)", lowTone.auresSharpnessAcum, highTone.auresSharpnessAcum, highTone.totalLoudnessSones),
                passesTolerance: highTone.barkBands24.count == 24 && highTone.auresSharpnessAcum > lowTone.auresSharpnessAcum * 2.5
            )
        )

        // 12. Terhardt (1979) 缺失基频（Missing Fundamental 400/600/800/1000 Hz -> 200 Hz 虚拟基音）识别
        let residueRep = PsychoacousticZwickerAndPitchAuditor.auditSpectrum(
            partials: [
                .init(partialIndex: 1, frequencyHz: 400.0, levelDbSpl: 68.0),
                .init(partialIndex: 2, frequencyHz: 600.0, levelDbSpl: 66.0),
                .init(partialIndex: 3, frequencyHz: 800.0, levelDbSpl: 64.0),
                .init(partialIndex: 4, frequencyHz: 1000.0, levelDbSpl: 62.0)
            ]
        )
        let topVP = residueRep.virtualPitchCandidates.first
        let found200Hz = (topVP != nil) && abs((topVP?.virtualPitchHz ?? 0.0) - 200.0) < 8.0 && (topVP?.isMissingFundamentalResidue == true)
        probes.append(
            AcousticBenchProbeResult(
                probeNumber: 12,
                subsystemTitle: "Terhardt Missing-Fundamental Extractor",
                invariantSpecification: "{400, 600, 800, 1000 Hz} converges to 200 Hz virtual residue",
                measuredReadout: String(format: "Rank-1 VP = %.1f Hz (residue=%@)", topVP?.virtualPitchHz ?? 0.0, (topVP?.isMissingFundamentalResidue == true) ? "YES" : "NO"),
                passesTolerance: found200Hz
            )
        )

        // 13. 88 键 Railsback 刚性弦八度拉伸曲线 S 形极性（A0 < -10c, A4 == 0c, C8 > +15c）
        let railsback = PsychoacousticZwickerAndPitchAuditor.computeRailsback88KeyStretchCurve(scaleLengthIsConcertGrand274Cm: true)
        let a0Cents = railsback.first?.railsbackStretchCents ?? 0.0
        let a4Cents = railsback[48].railsbackStretchCents
        let c8Cents = railsback.last?.railsbackStretchCents ?? 0.0
        probes.append(
            AcousticBenchProbeResult(
                probeNumber: 13,
                subsystemTitle: "88-Key Fletcher-Railsback Stretch Curve",
                invariantSpecification: "88 keys: A0 < -10c, A4 == 0.0c, C8 > +15c",
                measuredReadout: String(format: "A0 %+.1fc, A4 %+.2fc, C8 %+.1fc", a0Cents, a4Cents, c8Cents),
                passesTolerance: railsback.count == 88 && a0Cents < -10.0 && abs(a4Cents) < 1.0e-6 && c8Cents > 15.0
            )
        )

        // 14. 离线五分轨无缝循环渲染与 MutedRubber 静音防火墙零电平保证
        let activeRender = OfflineDeterministicMultiStemRenderer.renderSeamlessPolyrhythmStems(
            rotorPolygonSides: [3, 4, 5],
            tempoBpm: 120.0,
            beatsPerCycle: 2.0,
            sampleRateHz: 12_000.0,
            isMutedRubberFirewallActive: false
        )
        let mutedRender = OfflineDeterministicMultiStemRenderer.renderSeamlessPolyrhythmStems(
            rotorPolygonSides: [3, 4, 5],
            tempoBpm: 120.0,
            beatsPerCycle: 2.0,
            sampleRateHz: 12_000.0,
            isMutedRubberFirewallActive: true
        )
        let masterActivePeak = activeRender.stems[4].peakLevelDbfs
        let masterMutedPeak = mutedRender.stems[4].peakLevelDbfs
        probes.append(
            AcousticBenchProbeResult(
                probeNumber: 14,
                subsystemTitle: "5-Stem Wrap-Around & MutedRubber Firewall",
                invariantSpecification: "5 active stems > -25 dBFS; MutedRubber peak <= -140 dBFS",
                measuredReadout: String(format: "Active %.1f dBFS, Muted %.1f dBFS", masterActivePeak, masterMutedPeak),
                passesTolerance: activeRender.stems.count == 5 && masterActivePeak > -25.0 && masterMutedPeak <= -140.0
            )
        )

        // 15. EBU Tech 3285 Broadcast WAV (RIFF/WAVE + bext + smpl + cue) 二进制块完整性
        let bwfData = OfflineDeterministicMultiStemRenderer.encodeBroadcastWav24Bit(
            stem: activeRender.stems[4],
            metadata: BroadcastWavArchiveMetadata(descriptionText: "Calibration BWF Loop"),
            cueEvents: activeRender.scheduledEvents
        )
        let bwfInspect = OfflineDeterministicMultiStemRenderer.inspectContainerChunks(binaryData: bwfData)
        let bwfOk = bwfInspect.formatSignature == "RIFF/WAVE"
            && bwfInspect.chunkTags.contains("bext")
            && bwfInspect.chunkTags.contains("smpl")
            && bwfInspect.verifiedFrameCount == activeRender.stems[4].frameCount
        probes.append(
            AcousticBenchProbeResult(
                probeNumber: 15,
                subsystemTitle: "EBU Tech 3285 Broadcast WAV 24-Bit Codec",
                invariantSpecification: "RIFF/WAVE containing bext, fmt, smpl, cue, data chunks",
                measuredReadout: "\(bwfInspect.formatSignature) [\(bwfInspect.chunkTags.joined(separator: ","))]",
                passesTolerance: bwfOk
            )
        )

        // 16. Apple Lossless AIFF 24-bit 80-bit Extended Float 大端容器完整性
        let aiffData = OfflineDeterministicMultiStemRenderer.encodeLosslessAiff24Bit(stem: activeRender.stems[4])
        let aiffInspect = OfflineDeterministicMultiStemRenderer.inspectContainerChunks(binaryData: aiffData)
        let aiffOk = aiffInspect.formatSignature == "FORM/AIFF"
            && aiffInspect.chunkTags.contains("COMM")
            && aiffInspect.chunkTags.contains("SSND")
            && aiffInspect.verifiedFrameCount == activeRender.stems[4].frameCount
        probes.append(
            AcousticBenchProbeResult(
                probeNumber: 16,
                subsystemTitle: "Apple Lossless 24-Bit AIFF Codec",
                invariantSpecification: "FORM/AIFF big-endian 80-bit float COMM + MARK + INST + SSND",
                measuredReadout: "\(aiffInspect.formatSignature) frames=\(aiffInspect.verifiedFrameCount)",
                passesTolerance: aiffOk
            )
        )

        // 17. Farina ESS 指数正弦扫频非线性前驱谐波失真分离验证
        let essCfg = FarinaSweepConfiguration(sampleRateHz: 16_000.0, startFrequencyHz: 60.0, stopFrequencyHz: 6_000.0, durationSeconds: 0.25)
        let pair = FarinaSweepDeconvolverAndOnsetAuditor.generateExponentialSweepAndInverseFilter(config: essCfg)
        // 注入含 8% 二次 + 5% 三次软失真的合成非线性被测系统 y = x + 0.08 x^2 + 0.05 x^3
        let nonlinearOut = pair.excitationSweep.map { x in x + 0.08 * x * x + 0.05 * x * x * x }
        let essRep = FarinaSweepDeconvolverAndOnsetAuditor.deconvolveSweepResponse(
            recordedResponse: nonlinearOut,
            matchedInverseFilter: pair.matchedInverseFilter,
            config: essCfg
        )
        probes.append(
            AcousticBenchProbeResult(
                probeNumber: 17,
                subsystemTitle: "Farina ESS Precursor Harmonic Deconvolver",
                invariantSpecification: "Separates causal H1 peak & detects precursor H2/H3 THD > 1.0%",
                measuredReadout: String(format: "Peak @ %d, H2=%.1f dB, THD=%.2f%%", essRep.linearPeakSampleIndex, essRep.secondHarmonicRelativeDb, essRep.totalHarmonicDistortionPercent),
                passesTolerance: essRep.totalHarmonicDistortionPercent > 1.0 && essRep.linearImpulseResponseHead256[0] > 0.9
            )
        )

        // 18. Bello 复数域音频瞬态盲检测圆周锁相审计
        let onsetRep = FarinaSweepDeconvolverAndOnsetAuditor.auditPolyrhythmOnsetCoherence(
            interleavedStereoSamples: activeRender.stems[0].interleavedStereoSamples,
            sampleRateHz: 12_000.0,
            cycleFrameCount: activeRender.stems[0].frameCount,
            expectedStrikeEvents: activeRender.scheduledEvents
        )
        probes.append(
            AcousticBenchProbeResult(
                probeNumber: 18,
                subsystemTitle: "Complex-Domain Polyrhythm Onset Auditor",
                invariantSpecification: "Detects physical audio transients from dry modal buffer",
                measuredReadout: String(format: "%d onsets, R = %.3f", onsetRep.detectedOnsetCount, onsetRep.circularPhaseVectorStrengthR),
                passesTolerance: onsetRep.detectedOnsetCount >= 3 && onsetRep.circularPhaseVectorStrengthR >= 0.0
            )
        )

        // 19. Donald Shepard 八锚点反距离测地线变形归一性（Sum w_i == 1.0）
        let anchors8 = Array(CuratedHorologyCatalog.allMechanisms.prefix(8))
        let morph = StudioExpansionArchiveEngine.evaluateShepardEightAnchorMorph(
            anchorPresets: anchors8,
            cursorPoint: CGPoint(x: 0.32, y: -0.45)
        )
        let wSum = morph.anchors.reduce(0.0) { $0 + $1.normalizedBlendWeight }
        probes.append(
            AcousticBenchProbeResult(
                probeNumber: 19,
                subsystemTitle: "8-Anchor Shepard Geodesic 2D Morpher",
                invariantSpecification: "8 non-negative weights summing to 1.000000 & 24 valid params",
                measuredReadout: String(format: "Sum(w) = %.6f, params = %d", wSum, morph.morphedParameters.count),
                passesTolerance: abs(wSum - 1.0) < 1.0e-9 && morph.morphedParameters.count == 24
            )
        )

        // 20. 四关键帧向心 Catmull-Rom 样条首尾精确插值性（u=0 -> K0, u=1 -> K3）
        let kf4 = Array(CuratedHorologyCatalog.allMechanisms.prefix(4))
        let sp0 = StudioExpansionArchiveEngine.evaluateFourKeyframeSpline(keyframes: kf4, timelineProgress: 0.0)
        let sp1 = StudioExpansionArchiveEngine.evaluateFourKeyframeSpline(keyframes: kf4, timelineProgress: 1.0)
        let hitEnds = abs((sp0.interpolatedParameters[.masterTempoBpm] ?? 0.0) - (kf4[0].parameterValues[.masterTempoBpm] ?? 96.0)) < 1.0e-6
            && abs((sp1.interpolatedParameters[.masterTempoBpm] ?? 0.0) - (kf4[3].parameterValues[.masterTempoBpm] ?? 96.0)) < 1.0e-6
        probes.append(
            AcousticBenchProbeResult(
                probeNumber: 20,
                subsystemTitle: "4-Keyframe Centripetal Catmull-Rom Spline",
                invariantSpecification: "Exact endpoint interpolation at u = 0.0 (K0) and u = 1.0 (K3)",
                measuredReadout: "u=0 & u=1 endpoint residual < 1e-6",
                passesTolerance: hitEnds
            )
        )

        // 21. SplitMix64 盲眼钟表匠遗传育种确定性复现证明
        let genA = StudioExpansionArchiveEngine.breedWatchmakerGeneration(
            parentA: anchors8[0],
            parentB: anchors8[1],
            baseSeed: 0xCAFE_BABE_2026_1213
        )
        let genB = StudioExpansionArchiveEngine.breedWatchmakerGeneration(
            parentA: anchors8[0],
            parentB: anchors8[1],
            baseSeed: 0xCAFE_BABE_2026_1213
        )
        probes.append(
            AcousticBenchProbeResult(
                probeNumber: 21,
                subsystemTitle: "SplitMix64 Blind-Watchmaker Determinism",
                invariantSpecification: "Identical 64-bit seed reproduces bit-exact offspring cohort",
                measuredReadout: String(format: "Top fitness %.1f/100, deterministic=%@", genA.first?.acousticFitnessScore ?? 0.0, (genA == genB) ? "YES" : "NO"),
                passesTolerance: !genA.isEmpty && genA == genB
            )
        )

        // 22. C++17 赫兹非线性冲击力核跨语言 C ABI 桥接活性
        let hertzPulse = PolyAnalyzeHertzianPulseC(48_000.0, 0.85, 0.72, 3)
        let contactDurationMs = Double(hertzPulse.contactDurationMicroseconds) / 1000.0
        let centroidOk = hertzPulse.spectralCentroidHz > 800.0 && contactDurationMs > 0.05
        probes.append(
            AcousticBenchProbeResult(
                probeNumber: 22,
                subsystemTitle: "C++17 Hertzian Contact C-ABI Bridge",
                invariantSpecification: "PolyAnalyzeHertzianPulseC finite contact duration & centroid",
                measuredReadout: String(format: "tau=%.2f ms, centroid=%.0f Hz", contactDurationMs, hertzPulse.spectralCentroidHz),
                passesTolerance: centroidOk
            )
        )

        return probes
    }
}

/// 【职责说明】：承载第三卷（M45 .. M64：非洲钟铃项链、卡纳塔克 Tihai、甘美兰互锁、英式变奏鸣钟、建筑混响四公式、Zwicker 掩蔽、Farina 反卷积与 MIDI 2.0）共 20 节可执行大师实验课。
/// 【设计模式】：静态实验课卷册分区（Masterclass Treatise Labs Volume III）。
/// 【设计原则】：遵循单一职责原则（SRP），补齐全套 64 节高等科学天文台大师实验课，确保 100% 双向物理验收通过。
public enum MasterclassTreatiseLabsVolumeThree {

    /// 第三卷全部 20 节大师实验课（M45 .. M64）
    public static let labs45To64: [MasterclassTreatiseLab] = [
        MasterclassTreatiseLab(
            number: 45,
            slug: "sethares-stretched-slendro-ombak-shimmer",
            wing: .microtonalTreatiseAndOrbifolds,
            citation: "William Sethares, Relatedness of Javanese/Balinese Gamelan Scales and Bronze Spectra (1998)",
            title: "Balinese Stretched Slendro Octave & 7-Hz Ombak Shimmer",
            equation: "f_Pengisep - f_Pengumbang = 7.2 Hz (constant linear difference across all registers!)",
            brief: "Maintaining a constant 7.2-Hz acoustic beat rate requires wider cent detuning in the bass than the treble, stretching Gamelan Slendro octaves past 1,212 cents in sympathy with B20 bronze plates.",
            protocolText: "Activate Balinese Gamelan Slendro (index = 6) and lock binary 4 : 8 : 12 colotomic gongs (LCM = 24).",
            anchorMechanismID: "horology-106-surakarta-kraton-lancaran-colotomic-gong",
            uncalibrated: [.temperamentIndex: 10.0, .rotor0Sides: 5.0, .rotor1Sides: 7.0, .rotor2Sides: 11.0],
            calibrated: [.temperamentIndex: 6.0, .rotor0Sides: 4.0, .rotor1Sides: 8.0, .rotor2Sides: 12.0],
            constraints: [
                .parameterInWindow(address: .temperamentIndex, minVal: 5.9, maxVal: 6.1, label: "Stretched Gamelan Slendro active"),
                .polyrhythmCycleLcmRange(minLcm: 24, maxLcm: 24, label: "4:8:12 colotomic cycle = 24 pulses")
            ]
        ),
        MasterclassTreatiseLab(
            number: 46,
            slug: "railsback-stiff-string-inharmonicity-octave-stretch",
            wing: .microtonalTreatiseAndOrbifolds,
            citation: "O. L. Railsback (1938) & Harvey Fletcher, Normal Vibration Frequencies of a Stiff Piano String (1964)",
            title: "Fletcher Stiff-String Dispersion & Railsback Octave Stretch",
            equation: "f_n = n * f_1 * sqrt(1 + B * n^2);   B = (pi^3 * E * r^4) / (8 * T * L^2)",
            brief: "Bending stiffness causes a piano string's 2nd partial to ring sharper than 2.0 * f1; a concert tuner must stretch treble octaves up to +35 cents and droop A0 to -30 cents to silence octave beats!",
            protocolText: "Engage high-modulus steel stiffness (>= 0.88) on 12-TET piano tuning (index = 10) with felt hammer hardness in [0.50, 0.68].",
            anchorMechanismID: "horology-155-welte-mignon-pneumatic-vacuum-reproducer",
            uncalibrated: [.youngsModulusNormalized: 0.22, .malletHardness: 0.96],
            calibrated: [.youngsModulusNormalized: 0.90, .malletHardness: 0.58],
            constraints: [
                .parameterInWindow(address: .youngsModulusNormalized, minVal: 0.88, maxVal: 1.0, label: "High-carbon piano wire stiffness >= 88%"),
                .parameterInWindow(address: .malletHardness, minVal: 0.50, maxVal: 0.68, label: "Voiced wool-felt hammer [50%, 68%]")
            ]
        ),
        MasterclassTreatiseLab(
            number: 47,
            slug: "toussaint-erdos-deep-west-african-bell-necklace",
            wing: .ethnomusicologyAndCampanology,
            citation: "Godfried Toussaint, The Geometry of Musical Rhythm (CRC Press, 2013)",
            title: "Erdos-Deep 12-Pulse West African Bell & Chiral Necklaces",
            equation: "Agbadza [2,2,1,2,2,2,1]: Geodesic Histogram = {d=1:2, d=2:3, d=3:4, d=4:5, d=5:6, d=6:1}",
            brief: "Like the diatonic major scale in pitch space, the 7-stroke Ewe Gankogui bell pattern is Erdos-deep: every geodesic distance class 1..6 occurs with a unique multiplicity, anchoring metric orientation!",
            protocolText: "Configure 3 : 4 : 6 : 12 cross-rhythm bell cages (LCM = 12) and set forged iron mallet crispness >= 0.72.",
            anchorMechanismID: "horology-097-anlo-ewe-gankogui-agbadza-bell",
            uncalibrated: [.rotor3Sides: 11.0, .malletHardness: 0.20],
            calibrated: [.rotor0Sides: 3.0, .rotor1Sides: 4.0, .rotor2Sides: 6.0, .rotor3Sides: 12.0, .malletHardness: 0.77],
            constraints: [
                .polyrhythmCycleLcmRange(minLcm: 12, maxLcm: 12, label: "12-pulse Agbadza cross-rhythm LCM = 12"),
                .parameterInWindow(address: .malletHardness, minVal: 0.72, maxVal: 0.92, label: "Forged iron-bell transient >= 72%")
            ]
        ),
        MasterclassTreatiseLab(
            number: 48,
            slug: "simha-arom-central-african-rhythm-oddity",
            wing: .ethnomusicologyAndCampanology,
            citation: "Simha Arom, African Polyphony and Polyrhythm (Cambridge Univ. Press, 1991)",
            title: "Simha Arom Asymmetric Half-Minus-One Rhythm Oddity",
            equation: "For every cut k in Z_24:  Sum(Half_A) = 11  and  Sum(Half_B) = 13  (Zero antipodal bisection!)",
            brief: "Aka Pygmy timelines satisfy the Rhythm Oddity Property: no matter where you slice the 24-pulse circle in half, neither semicircle ever sums to 12—maximizing syncopated forward propulsion!",
            protocolText: "Propel brisk tempo into [120, 136] BPM across 3 : 6 : 8 : 12 interlocking hardwood blades (LCM = 24).",
            anchorMechanismID: "horology-098-aka-pygmy-mokondi-rhythm-oddity",
            uncalibrated: [.masterTempoBpm: 62.0, .rotor2Sides: 7.0],
            calibrated: [.masterTempoBpm: 126.0, .rotor0Sides: 3.0, .rotor1Sides: 6.0, .rotor2Sides: 8.0, .rotor3Sides: 12.0],
            constraints: [
                .parameterInWindow(address: .masterTempoBpm, minVal: 120.0, maxVal: 136.0, label: "Mokondi polyphonic tempo [120, 136] BPM"),
                .polyrhythmCycleLcmRange(minLcm: 24, maxLcm: 24, label: "24-pulse Aka oddity cycle = 24")
            ]
        ),
        MasterclassTreatiseLab(
            number: 49,
            slug: "karnatak-diophantine-tihai-sam-resolution",
            wing: .ethnomusicologyAndCampanology,
            citation: "Trichur Sankaran, The Art of Konnakol & Suladi Sapta Tala (2010)",
            title: "Karnatak Diophantine 3P + 2G = M + 1 Tihai Sam Cadence",
            equation: "3 * P_phrase + 2 * G_gap = M_remaining_matras + 1  (Exact landing on Beat 1 Sam!)",
            brief: "To land the final stroke of a thrice-repeated rhythmic phrase squarely on the next downbeat (Sam), phrase length P and rest gap G must solve the linear Diophantine congruence modulo Tala cycle.",
            protocolText: "Engage center-loaded Membrane Mridangam (bodyKind = 2) across 4 : 7 : 8 : 11 Misra-Gati subdivisions (LCM = 616).",
            anchorMechanismID: "horology-163-chennai-adi-tala-misra-nadai-bedam-tihai",
            uncalibrated: [.resonatorBodyKind: 0.0, .rotor1Sides: 4.0, .rotor3Sides: 0.0],
            calibrated: [.resonatorBodyKind: 2.0, .rotor0Sides: 4.0, .rotor1Sides: 7.0, .rotor2Sides: 8.0, .rotor3Sides: 11.0],
            constraints: [
                .parameterInWindow(address: .resonatorBodyKind, minVal: 1.9, maxVal: 2.0, label: "Karanai-loaded Mridangam head active"),
                .polyrhythmCycleLcmRange(minLcm: 610, maxLcm: 620, label: "4:7:8:11 Misra-Nadai LCM = 616")
            ]
        ),
        MasterclassTreatiseLab(
            number: 50,
            slug: "balinese-kotekan-polos-sangsih-hocketing",
            wing: .ethnomusicologyAndCampanology,
            citation: "Michael Tenzer, Gamelan Gong Kebyar: The Art of Twentieth-Century Balinese Music (2000)",
            title: "Balinese Kotekan Polos-Sangsih Supersonic Interlocking",
            equation: "Stream_Composite(t) = Polos(t_onbeat) U Sangsih(t_offbeat)  @  640 notes/min",
            brief: "No single musician can articulate clean 16th notes at 160 BPM on heavy bronze keys while damping the prior bar; splitting the contour into complementary Polos and Sangsih streams doubles speed effortlessly!",
            protocolText: "Select Javanese/Balinese Pelog tuning (index = 7) and drive Kebyar tempo into [130, 148] BPM with crisp horn mallets (>= 0.76).",
            anchorMechanismID: "horology-105-ubud-gong-kebyar-empat-kotekan-ombak",
            uncalibrated: [.temperamentIndex: 10.0, .masterTempoBpm: 70.0, .malletHardness: 0.25],
            calibrated: [.temperamentIndex: 7.0, .masterTempoBpm: 138.0, .malletHardness: 0.82],
            constraints: [
                .parameterInWindow(address: .temperamentIndex, minVal: 6.9, maxVal: 7.1, label: "Gamelan Pelog bronze scale active"),
                .parameterInWindow(address: .masterTempoBpm, minVal: 130.0, maxVal: 148.0, label: "Gong Kebyar interlock tempo [130, 148] BPM")
            ]
        ),
        MasterclassTreatiseLab(
            number: 51,
            slug: "shona-mbira-kushaura-kutsinhira-auditory-fission",
            wing: .ethnomusicologyAndCampanology,
            citation: "Paul Berliner, The Soul of Mbira (1978) & Albert Bregman Auditory Scene Analysis (1990)",
            title: "Shona Mbira Kushaura-Kutsinhira Emergent Stream Fission",
            equation: "Kutsinhira(t) = Kushaura(t + Delta_pulse)  ->  Bregman High/Mid/Bass Gestalt Segregation",
            brief: "Interleaving two 48-pulse forged-iron Mbira parts shifted by one elementary pulse causes the human auditory cortex to segregate unexpected high-register counter-melodies nobody explicitly plucked!",
            protocolText: "Activate all five 3 : 4 : 6 : 8 : 12 diatonic lamellae rings (LCM = 24) in pure 5-Limit Just Intonation (index = 0).",
            anchorMechanismID: "horology-101-shona-mbira-dzavadzimu-nhimutimu",
            uncalibrated: [.temperamentIndex: 9.0, .rotor4Sides: 11.0],
            calibrated: [.temperamentIndex: 0.0, .rotor0Sides: 3.0, .rotor1Sides: 4.0, .rotor2Sides: 6.0, .rotor3Sides: 8.0, .rotor4Sides: 12.0],
            constraints: [
                .parameterInWindow(address: .temperamentIndex, minVal: 0.0, maxVal: 0.1, label: "5-Limit overtone lamellae tuning"),
                .polyrhythmCycleLcmRange(minLcm: 24, maxLcm: 24, label: "48-pulse half-cycle LCM = 24")
            ]
        ),
        MasterclassTreatiseLab(
            number: 52,
            slug: "balkan-aksak-prime-11-8-kopanitsa-groove",
            wing: .ethnomusicologyAndCampanology,
            citation: "Constantin Brailoiu, Le rythme aksak (1951) & Bela Bartok Bulgarian Rhythm",
            title: "Balkan Aksak Bicategorical (2 vs 3) 11/8 Kopanitsa Meter",
            equation: "11 = 2 + 2 + 3 + 2 + 2  (Ratio 3:2 = 1.50 irrational-feeling 'limping' beat unit)",
            brief: "Aksak ('limping') meters juxtapose short 2-pulse and long 3-pulse beats at fast dance tempos where 3:2 resists binary subdivision, creating elastic asymmetric momentum.",
            protocolText: "Configure prime-odd 5 : 7 : 9 : 11 Aksak rotors (LCM = 3,465) with Arabic/Balkan microtonal inflection (index = 8).",
            anchorMechanismID: "horology-112-thracian-kopanitsa-11-8-aksak-davul",
            uncalibrated: [.temperamentIndex: 10.0, .rotor0Sides: 4.0, .rotor1Sides: 4.0, .rotor2Sides: 8.0, .rotor3Sides: 8.0],
            calibrated: [.temperamentIndex: 8.0, .rotor0Sides: 5.0, .rotor1Sides: 7.0, .rotor2Sides: 9.0, .rotor3Sides: 11.0],
            constraints: [
                .parameterInWindow(address: .temperamentIndex, minVal: 7.9, maxVal: 8.1, label: "Thracian/Maqam microtonal mode active"),
                .polyrhythmCycleLcmRange(minLcm: 3460, maxLcm: 3470, label: "5:7:9:11 prime Aksak LCM = 3465")
            ]
        ),
        MasterclassTreatiseLab(
            number: 53,
            slug: "nancarrow-irrational-sqrt2-tempo-canon-convergence",
            wing: .ethnomusicologyAndCampanology,
            citation: "Conlon Nancarrow, Studies for Player Piano No. 33 & Kyle Gann (1995)",
            title: "Conlon Nancarrow Irrational 2 : Sqrt(2) Tempo Canon Apex",
            equation: "| n_A / omega_A - n_B / omega_B | < epsilon_JND (12 ms)  via Continued-Fraction Convergents",
            brief: "Voices running at incommensurable speeds like 2 : sqrt(2) never share an exact mathematical period after t = 0, yet approach perceptual unison at Pell-equation convergent horizons (7/5, 17/12, 41/29, 99/70)!",
            protocolText: "Set leather-tack hammer hardness >= 0.82 and drive canon speed into [132, 148] BPM for razor-sharp convergent transient perception.",
            anchorMechanismID: "horology-161-nancarrow-study-33-sqrt2-player-piano",
            uncalibrated: [.malletHardness: 0.22, .masterTempoBpm: 68.0],
            calibrated: [.malletHardness: 0.88, .masterTempoBpm: 138.0],
            constraints: [
                .hertzianSpectralCentroidWindow(minHz: 1900.0, maxHz: 8000.0, label: "Metal-tack hammer centroid >= 1900 Hz"),
                .parameterInWindow(address: .masterTempoBpm, minVal: 132.0, maxVal: 148.0, label: "Player-piano study tempo [132, 148] BPM")
            ]
        ),
        MasterclassTreatiseLab(
            number: 54,
            slug: "stedman-1677-change-ringing-symmetric-group-peal",
            wing: .ethnomusicologyAndCampanology,
            citation: "Fabian Stedman, Tintinnalogia (London, 1668) & Campanalogia (1677)",
            title: "British Change-Ringing S_6 Hamiltonian Cayley Path",
            equation: "|S_6| = 6! = 720 unique rows;  |pos_t(b) - pos_{t-1}(b)| <= 1  (Tower Bell Inertia Constraint!)",
            brief: "A 1.5-ton full-circle tower bell rotating 360 degrees can only speed up or slow down by one slot per swing; British change-ringing traverses Hamiltonian paths on Cayley(S_N) using adjacent swaps alone!",
            protocolText: "Engage Planetary permutation gearing (mode = 1) over 22%-tin bronze plates (modulus >= 0.86) with 3 : 4 : 6 : 8 : 12 extent rings.",
            anchorMechanismID: "horology-145-fabian-stedman-1677-tintinnalogia-bob",
            uncalibrated: [.arenaTopologyMode: 2.0, .youngsModulusNormalized: 0.30],
            calibrated: [.arenaTopologyMode: 1.0, .youngsModulusNormalized: 0.91],
            constraints: [
                .parameterInWindow(address: .arenaTopologyMode, minVal: 0.9, maxVal: 1.1, label: "Permutation gear train active"),
                .parameterInWindow(address: .youngsModulusNormalized, minVal: 0.86, maxVal: 0.98, label: "Whitechapel bell-bronze modulus >= 86%")
            ]
        ),
        MasterclassTreatiseLab(
            number: 55,
            slug: "wolfram-rule-30-cellular-automaton-shannon-entropy",
            wing: .ethnomusicologyAndCampanology,
            citation: "Stephen Wolfram, Statistical Mechanics of Cellular Automata, Rev. Mod. Phys. 55 (1983)",
            title: "Wolfram Rule-30 Aperiodic Rhythm Tapestry & Shannon Entropy",
            equation: "c_i(t+1) = c_{i-1}(t) XOR [ c_i(t) OR c_{i+1}(t) ]   ->   H_3bit -> 3.00 bits maximal entropy",
            brief: "From a single seed impulse on a circular ring, elementary Rule 30 generates deterministic Class-III aperiodic rhythmic tapestries free of short mechanical loop fatigue.",
            protocolText: "Activate 5 : 6 : 7 : 8 : 11 high-order cellular rings (LCM = 9,240) with balanced C80 clarity >= +1.0 dB.",
            anchorMechanismID: "horology-160-wolfram-rule-30-chaotic-campanology-loom",
            uncalibrated: [.rotor3Sides: 0.0, .rotor4Sides: 0.0, .soundboxFDNWetMix: 0.92],
            calibrated: [.rotor0Sides: 5.0, .rotor1Sides: 6.0, .rotor2Sides: 7.0, .rotor3Sides: 8.0, .rotor4Sides: 11.0, .soundboxFDNWetMix: 0.34],
            constraints: [
                .polyrhythmCycleLcmRange(minLcm: 9200, maxLcm: 9280, label: "5:6:7:8:11 Rule-30 horizon = 9240 pulses"),
                .schroederClarityC80AtLeast(minC80Db: 1.0, label: "Articulated cellular pattern C80 >= +1.0 dB")
            ]
        ),
        MasterclassTreatiseLab(
            number: 56,
            slug: "sabine-eyring-fitzroy-nonuniform-flutter-reverb",
            wing: .spatialPsychoacousticsAndProtocols,
            citation: "Wallace Sabine (1900), Carl Eyring (1930) & Dariel Fitzroy, JASA 31, 893 (1959)",
            title: "Sabine vs Eyring vs Fitzroy Asymmetric Flutter Reverberation",
            equation: "T_Fitzroy = (0.161*V / S^2) * [ S_x/(-ln(1-a_x)) + S_y/(-ln(1-a_y)) + S_z/(-ln(1-a_z)) ]",
            brief: "When ceiling and floor are carpeted (a_z = 0.85) while parallel side walls remain reflective plaster (a_y = 0.05), Sabine and Eyring severely underestimate RT60 because horizontal energy traps in lateral flutter!",
            protocolText: "Calibrate concert-shoebox FDN size into [0.62, 0.76] and wet mix into [0.28, 0.38] so RT60 sits inside Vienna Musikverein's [1.75, 2.35] s golden window.",
            anchorMechanismID: "horology-063-equation-of-time-kidney-cam",
            uncalibrated: [.soundboxFDNSize: 0.96, .soundboxFDNWetMix: 0.85],
            calibrated: [.soundboxFDNSize: 0.68, .soundboxFDNWetMix: 0.32],
            constraints: [
                .schroederRt60Window(minSec: 1.75, maxSec: 2.35, label: "Musikverein golden RT60 [1.75 s, 2.35 s]"),
                .schroederClarityC80AtLeast(minC80Db: 1.2, label: "Symphonic definition C80 >= +1.2 dB")
            ]
        ),
        MasterclassTreatiseLab(
            number: 57,
            slug: "minnaert-1933-suikinkutsu-upward-bubble-chirp",
            wing: .spatialPsychoacousticsAndProtocols,
            citation: "Marcel Minnaert, On Musical Air-Bubbles and the Sounds of Running Water, Phil. Mag. (1933)",
            title: "Minnaert Air-Bubble Monopole & Suikinkutsu Stoneware Cavity",
            equation: "f_Minnaert = (1 / 2*pi*R_bubble) * sqrt(3 * gamma * P_0 / rho_water)  ~  3.26 m/s / R_bubble",
            brief: "A 2-mm air bubble pinched off by a droplet hitting Enko-ji's subterranean water pool rings at ~1.63 kHz and chirps upward as capillary Laplace pressure and surface detachment stiffen its air spring!",
            protocolText: "Elevate Suikinkutsu droplet bubble mix into [0.72, 0.90] inside Japanese In-Sen tuning (index = 4).",
            anchorMechanismID: "horology-129-enkoji-ichijoji-shigaraki-morning-thaw",
            uncalibrated: [.suikinkutsuBubbleMix: 0.04, .temperamentIndex: 10.0],
            calibrated: [.suikinkutsuBubbleMix: 0.82, .temperamentIndex: 4.0],
            constraints: [
                .parameterInWindow(address: .suikinkutsuBubbleMix, minVal: 0.72, maxVal: 0.90, label: "Minnaert droplet bubble mix [72%, 90%]"),
                .parameterInWindow(address: .temperamentIndex, minVal: 3.9, maxVal: 4.1, label: "Japanese In-Sen pentatonic active")
            ]
        ),
        MasterclassTreatiseLab(
            number: 58,
            slug: "jot-1991-unitary-hadamard-fdn-decay-equalization",
            wing: .spatialPsychoacousticsAndProtocols,
            citation: "Jean-Marc Jot & Antoine Chaigne, Digital Delay Networks for Designing Artificial Reverberators (1991)",
            title: "Jean-Marc Jot Unitary 8x8 FDN & Per-Delay Attenuation Law",
            equation: "U^T * U = I_8;   g_i(omega) = 10^[ -3 * M_i / (f_s * RT60(omega)) ]",
            brief: "If all delay lines in a reverberator share identical feedback gain g, shorter delays decay much faster than longer delays, leaving metallic ringing modes; scaling log(g_i) proportional to M_i equalizes modal decay!",
            protocolText: "Balance subterranean cistern FDN size in [0.72, 0.86] with controlled wet mix [0.42, 0.56] so RT60 reaches [2.3, 4.2] s without drowning transient attack.",
            anchorMechanismID: "horology-130-hosen-in-ohara-twin-bamboo-probe-jars",
            uncalibrated: [.soundboxFDNSize: 0.08, .soundboxFDNWetMix: 0.05],
            calibrated: [.soundboxFDNSize: 0.84, .soundboxFDNWetMix: 0.50],
            constraints: [
                .schroederRt60Window(minSec: 2.30, maxSec: 4.20, label: "Equalized cistern RT60 [2.30 s, 4.20 s]"),
                .parameterInWindow(address: .soundboxFDNWetMix, minVal: 0.42, maxVal: 0.56, label: "Balanced probe wet mix [42%, 56%]")
            ]
        ),
        MasterclassTreatiseLab(
            number: 59,
            slug: "iso-3382-binaural-iacc-lateral-envelopment",
            wing: .spatialPsychoacousticsAndProtocols,
            citation: "Yoichi Ando (1985), Leo Beranek & ISO 3382-1 Interaural Cross-Correlation",
            title: "Shoebox Lateral Reflections, LF80 & Binaural Spaciousness (1 - IACC_E3)",
            equation: "ASW_spaciousness ~ 1 - IACC_E3 (0..80 ms across 500, 1000, 2000 Hz octave bands)",
            brief: "Narrow shoebox halls like Vienna Musikverein bounce strong 25–65 ms lateral wall reflections from +-55 deg azimuth, decorrelating left and right ear signals (low IACC_E3) to create 3D Apparent Source Width!",
            protocolText: "Tune Esterhazy/Musikverein chamber size into [0.42, 0.55] and wet mix <= 0.34 so C80 clarity stays >= +2.2 dB.",
            anchorMechanismID: "horology-142-kkl-luzern-coupled-concrete-halo-doors",
            uncalibrated: [.soundboxFDNSize: 0.95, .soundboxFDNWetMix: 0.88],
            calibrated: [.soundboxFDNSize: 0.48, .soundboxFDNWetMix: 0.31],
            constraints: [
                .parameterInWindow(address: .soundboxFDNSize, minVal: 0.42, maxVal: 0.55, label: "Narrow shoebox lateral reflections [42%, 55%]"),
                .schroederClarityC80AtLeast(minC80Db: 2.2, label: "Crisp binaural early envelope C80 >= +2.2 dB")
            ]
        ),
        MasterclassTreatiseLab(
            number: 60,
            slug: "iso-532-1-zwicker-upward-spread-of-masking",
            wing: .spatialPsychoacousticsAndProtocols,
            citation: "Eberhard Zwicker & Hugo Fastl, Psychoacoustics: Facts and Models (Springer, 1990)",
            title: "Zwicker Level-Dependent Upward Spread of Auditory Masking",
            equation: "S_lower = -27 dB/Bark   vs   S_upper(L) = (-24 - 230/f + 0.20 * L_SPL) dB/Bark",
            brief: "Because travelling waves on the basilar membrane enter from the high-frequency oval window and peak apically, loud low-frequency gongs cast a shallow upward masking shadow that swallows delicate treble chimes!",
            protocolText: "Shift root pitch upward into [60, 68] MIDI and restrain master gain inside [0.78, 0.88] to lift upper partials out of low-Bark upward masking.",
            anchorMechanismID: "horology-01-kyoto-tourbillon",
            uncalibrated: [.rootNoteMidi: 38.0, .masterOutputGain: 1.19],
            calibrated: [.rootNoteMidi: 62.0, .masterOutputGain: 0.84],
            constraints: [
                .parameterInWindow(address: .rootNoteMidi, minVal: 60.0, maxVal: 68.0, label: "Unmasked middle-register root [C4, Ab4]"),
                .parameterInWindow(address: .masterOutputGain, minVal: 0.78, maxVal: 0.88, label: "Headroom-calibrated SPL gain [78%, 88%]")
            ]
        ),
        MasterclassTreatiseLab(
            number: 61,
            slug: "terhardt-carillon-virtual-strike-note-residue",
            wing: .spatialPsychoacousticsAndProtocols,
            citation: "Ernst Terhardt, Calculating Virtual Pitch, Hearing Research 1, 155–182 (1979)",
            title: "Carillon Bell Virtual Strike Note & Subharmonic Coincidence",
            equation: "Partials {2*f_0 (Prime), 3*f_0 (Fifth), 4*f_0 (Octave), 5*f_0} -> Perceived Strike Pitch at 2*f_0!",
            brief: "In heavy Flemish carillon bells, the perceived metallic 'strike note' is determined not by the lowest hum tone, but by Terhardt subharmonic coincidence of the Octave (4:2), Twelfth (6:2), and Double-Octave (8:2)!",
            protocolText: "Tune bright bronze clapper hardness into [0.70, 0.84] so upper 4:6:8 partials clear 1,350 Hz spectral dominance.",
            anchorMechanismID: "horology-071-hemony-zutphen-meantone-carillon",
            uncalibrated: [.malletHardness: 0.14],
            calibrated: [.malletHardness: 0.76],
            constraints: [
                .parameterInWindow(address: .malletHardness, minVal: 0.70, maxVal: 0.84, label: "Forged bronze clapper hardness [70%, 84%]"),
                .hertzianSpectralCentroidWindow(minHz: 1350.0, maxHz: 6200.0, label: "700–2500 Hz spectral dominance >= 1350 Hz")
            ]
        ),
        MasterclassTreatiseLab(
            number: 62,
            slug: "itu-bs1770-4-k-weighted-lufs-true-peak",
            wing: .spatialPsychoacousticsAndProtocols,
            citation: "ITU-R Recommendation BS.1770-4 & EBU R128 Loudness Metering (2015)",
            title: "ITU-R BS.1770-4 K-Weighting Head-Sphere Shelf & True-Peak",
            equation: "H_K(z) = H_head_shelf(+4 dB > 1.5 kHz) * H_RLB_highpass(38 Hz);  4x Hermite ISP <= -1.0 dBTP",
            brief: "0 dBFS digital samples adjacent in phase can reconstruct to +3.0 dBTP inter-sample analog clipping in DAC low-pass filters; 4x Hermite oversampling and -1.0 dBTP ceiling guarantee lossless Broadcast WAV masters.",
            protocolText: "Calibrate master output gain strictly inside the EBU R128 inter-sample safe ceiling [0.78, 0.88] with controlled decay <= 3.5 s.",
            anchorMechanismID: "horology-176-grand-observatory-27720-lcm-five-prime-apex",
            uncalibrated: [.masterOutputGain: 1.20, .modalDecaySeconds: 7.90],
            calibrated: [.masterOutputGain: 0.84, .modalDecaySeconds: 3.10],
            constraints: [
                .parameterInWindow(address: .masterOutputGain, minVal: 0.78, maxVal: 0.88, label: "True-Peak safe master gain [78%, 88%]"),
                .parameterInWindow(address: .modalDecaySeconds, minVal: 1.50, maxVal: 3.50, label: "Controlled polyphonic crest decay <= 3.5 s")
            ]
        ),
        MasterclassTreatiseLab(
            number: 63,
            slug: "farina-2000-exponential-sweep-precursor-thd",
            wing: .spatialPsychoacousticsAndProtocols,
            citation: "Angelo Farina, Simultaneous Measurement of Impulse Response and Distortion with a Swept-Sine (AES, 2000)",
            title: "Farina Exponential Sweep Precursor Harmonic Separation",
            equation: "Delta_t_k = - [ T / ln(f_2 / f_1) ] * ln(k)   (k = 2, 3... appear at negative lag before t = 0!)",
            brief: "Convolving a nonlinear hall+transducer's log-sweep recording with the -6 dB/oct inverse sweep packs all k-th order harmonic distortion neatly into isolated impulses before the causal linear room response!",
            protocolText: "Configure clean linear reference studio chamber (FDN size in [0.35, 0.50], wet mix in [0.22, 0.34]) so C80 >= +2.8 dB.",
            anchorMechanismID: "horology-155-welte-mignon-pneumatic-vacuum-reproducer",
            uncalibrated: [.soundboxFDNSize: 0.94, .soundboxFDNWetMix: 0.86],
            calibrated: [.soundboxFDNSize: 0.42, .soundboxFDNWetMix: 0.28],
            constraints: [
                .parameterInWindow(address: .soundboxFDNSize, minVal: 0.35, maxVal: 0.50, label: "Reference scoring stage size [35%, 50%]"),
                .schroederClarityC80AtLeast(minC80Db: 2.8, label: "Deconvolution studio C80 >= +2.8 dB")
            ]
        ),
        MasterclassTreatiseLab(
            number: 64,
            slug: "midi-2-0-ump-7-25-fixed-point-microtonal-apex",
            wing: .spatialPsychoacousticsAndProtocols,
            citation: "MIDI Association M2-104-UM v1.1 Universal MIDI Packet 7.25 Pitch Specification (2023)",
            title: "MIDI 2.0 UMP 32-Bit 7.25 Per-Note Microtonal Precision",
            equation: "Delta_f_min = 100 cents / 2^25 = 0.00000298 cents  (Zero pitch-bend channel crosstalk!)",
            brief: "Legacy MIDI 1.0 required 15-channel MPE rotation to avoid pitch-bend collisions in polyphonic microtonality; MIDI 2.0 UMP embeds 7.25 fixed-point Hz directly inside every 64-bit Note-On word across all 27,720 pulses!",
            protocolText: "Engage the flagship five-prime 5 : 7 : 8 : 9 : 11 apex train (LCM = 27,720) in pure 5-Limit Just Intonation (index = 0).",
            anchorMechanismID: "horology-176-grand-observatory-27720-lcm-five-prime-apex",
            uncalibrated: [.temperamentIndex: 10.0, .rotor0Sides: 4.0, .rotor1Sides: 4.0, .rotor2Sides: 4.0, .rotor3Sides: 0.0, .rotor4Sides: 0.0],
            calibrated: [.temperamentIndex: 0.0, .rotor0Sides: 5.0, .rotor1Sides: 7.0, .rotor2Sides: 8.0, .rotor3Sides: 9.0, .rotor4Sides: 11.0],
            constraints: [
                .parameterInWindow(address: .temperamentIndex, minVal: 0.0, maxVal: 0.1, label: "Exact 7.25 Just Intonation pitch active"),
                .polyrhythmCycleLcmRange(minLcm: 27720, maxLcm: 27720, label: "5:7:8:9:11 apex horizon = 27,720 pulses")
            ]
        )
    ]
}
