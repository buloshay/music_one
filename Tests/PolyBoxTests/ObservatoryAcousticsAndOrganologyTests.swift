import Foundation
import XCTest
@testable import PolyBoxHost

/// 【职责说明】：全面验证科学天文台声学、录音棚物理、历史乐器学、非西方民族音律与精密钟表力学引擎的数值正确性与边界不变式。
/// 【设计模式】：参数化领域物理断言测试套件（Domain Physics Verification Suite）。
/// 【设计原则】：遵循独立可复现与零外部依赖原则，严格校验物理极限、国际标准常量与守恒关系。
final class ObservatoryAcousticsAndOrganologyTests: XCTestCase {
    /// 验证磁带机 NAB/IEC/AES 回放均衡、Wallace 间距损耗及 Dolby SR 降噪压扩逻辑。
    func testTapeMachineCalibrationAndDolbyCompanding() {
        let formulations = TapeMachineCalibrationBiasAndDolbyNoiseReductionEngine.classicFormulations
        XCTAssertGreaterThanOrEqual(formulations.count, 8)

        let eq1k = TapeMachineCalibrationBiasAndDolbyNoiseReductionEngine.playbackEqualizationGainDb(
            standard: .iec15Ips,
            frequencyHz: 1000.0
        )
        XCTAssertEqual(eq1k, 0.0, accuracy: 1e-6)

        let headLow = TapeMachineCalibrationBiasAndDolbyNoiseReductionEngine.evaluateHeadResponse(
            standard: .iec15Ips,
            formulation: formulations[0],
            frequencyHz: 1000.0
        )
        let headHigh = TapeMachineCalibrationBiasAndDolbyNoiseReductionEngine.evaluateHeadResponse(
            standard: .iec15Ips,
            formulation: formulations[0],
            frequencyHz: 15_000.0
        )
        XCTAssertLessThan(headHigh.spacingLossDb, headLow.spacingLossDb)
        XCTAssertLessThan(headHigh.gapLossDb, 0.0)

        let dolbySR = TapeMachineCalibrationBiasAndDolbyNoiseReductionEngine.evaluateDolbyCompanding(
            system: .dolbySR,
            frequencyHz: 5000.0,
            inputLevelDbRelDolby: -40.0
        )
        XCTAssertGreaterThan(dolbySR.encodeBoostDb, 15.0)
        XCTAssertGreaterThan(dolbySR.effectiveNoiseReductionDb, 15.0)
    }

    /// 验证表壳 ISO 6425 静水压、蓝宝石表镜安全系数、饱和潜水氦气积聚与 METAS 15,000 Gauss 抗磁屏蔽。
    func testWatchCaseHydrostaticAndMetasMagnetismShielding() {
        let diverAudit = WatchCaseWaterResistanceGasketAndMagnetismShieldingEngine.evaluateHydrostaticCaseIntegrity(
            ratedDepthMeters: 300.0,
            standard: .iso6425Divers,
            crystalUnsupportedDiameterMm: 31.0,
            crystalThicknessMm: 3.6,
            gasketCrossSectionMm: 0.90,
            grooveDepthMm: 0.70,
            elastomer: .fluoroelastomerFKM
        )
        XCTAssertGreaterThan(diverAudit.testPressureBar, diverAudit.hydrostaticGaugePressureBar)
        XCTAssertTrue(diverAudit.passesSealIntegrityGate)
        XCTAssertGreaterThan(diverAudit.crystalSafetyFactor, 3.0)

        let siliconMag = WatchCaseWaterResistanceGasketAndMagnetismShieldingEngine.evaluateMagnetismShielding(
            architecture: .siliconNonFerromagnetic,
            externalFieldGauss: 15_000.0
        )
        XCTAssertTrue(siliconMag.passesToleranceGate)
        XCTAssertFalse(siliconMag.isShieldSaturated)
        XCTAssertLessThan(siliconMag.estimatedResidualRateDriftSecPerDay, 5.0)

        let softIronOverloaded = WatchCaseWaterResistanceGasketAndMagnetismShieldingEngine.evaluateMagnetismShielding(
            architecture: .softIronFaradayCage,
            externalFieldGauss: 15_000.0
        )
        XCTAssertTrue(softIronOverloaded.isShieldSaturated)
        XCTAssertGreaterThan(softIronOverloaded.estimatedResidualRateDriftSecPerDay, siliconMag.estimatedResidualRateDriftSecPerDay)
    }

    /// 验证三问报时 12:59 最长 32 锤编译、零刻钟静默间隙消除及离心调速器低噪优势。
    func testMinuteRepeaterSequenceAndCentrifugalGovernor() {
        let maxChime = SonnerieMinuteRepeaterCentrifugalGovernorAndGongAcousticsEngine.compileMinuteRepeaterSequence(
            hour24: 12,
            minute: 59,
            suppressSilentQuarterGap: true
        )
        XCTAssertEqual(maxChime.hourCount, 12)
        XCTAssertEqual(maxChime.quarterPairCount, 3)
        XCTAssertEqual(maxChime.minuteCount, 14)
        XCTAssertEqual(maxChime.totalHammerStrikes, 32)
        XCTAssertFalse(maxChime.hasZeroQuarterSilentGap)

        let silentGov = SonnerieMinuteRepeaterCentrifugalGovernorAndGongAcousticsEngine.evaluateStrikeGovernorRegulation(
            barrelTorqueFactor: 1.0,
            isCentrifugalSilentGovernor: true
        )
        let anchorGov = SonnerieMinuteRepeaterCentrifugalGovernorAndGongAcousticsEngine.evaluateStrikeGovernorRegulation(
            barrelTorqueFactor: 1.0,
            isCentrifugalSilentGovernor: false
        )
        XCTAssertLessThan(silentGov.mechanicalNoiseFloorDba, anchorGov.mechanicalNoiseFloorDba)
    }

    /// 验证计时表测速计、声速测距计、脉搏计与航空 E6B 环形对数计算尺换算。
    func testChronographScalesAndAviationSlideRule() {
        let tachy30 = ChronographTachymeterTelemeterPulsometerScaleEngine.evaluateTachymeter(elapsedSeconds: 30.0)
        XCTAssertEqual(tachy30.primaryReadingValue, 120.0, accuracy: 1e-6)

        let tele10 = ChronographTachymeterTelemeterPulsometerScaleEngine.evaluateTelemeter(
            flashToSoundSeconds: 10.0,
            ambientTemperatureCelsius: 20.0
        )
        XCTAssertEqual(tele10.primaryReadingValue, 3.4342, accuracy: 0.01)

        let pulse = ChronographTachymeterTelemeterPulsometerScaleEngine.evaluateMedicalRateScale(
            elapsedSeconds: 25.0,
            graduationBaseCount: 30
        )
        XCTAssertEqual(pulse.primaryReadingValue, 72.0, accuracy: 1e-6)

        let e6b = ChronographTachymeterTelemeterPulsometerScaleEngine.solveAviationSlideRuleFlightLeg(
            groundSpeedKnots: 120.0,
            flightTimeMinutes: 30.0
        )
        XCTAssertEqual(e6b.nauticalMilesEquivalent, 60.0, accuracy: 1e-6)
        XCTAssertEqual(e6b.kilometersEquivalent, 111.12, accuracy: 0.05)
    }

    /// 验证陀飞轮重力位差匀化效率与精钢/钛合金框架惯量能耗权衡。
    func testTourbillonGravityAveragingAndCageInertia() {
        let steelSingle = TourbillonGravityAveragingCageInertiaAndBalanceSpringIsochronismEngine.evaluateTourbillonMechanics(
            architecture: .singleAxis60Sec,
            cageMaterial: .hardenedSteel
        )
        let tiTriAxial = TourbillonGravityAveragingCageInertiaAndBalanceSpringIsochronismEngine.evaluateTourbillonMechanics(
            architecture: .triAxialGyrotourbillon,
            cageMaterial: .grade5Titanium
        )
        XCTAssertGreaterThan(tiTriAxial.gravityAveragingEfficiencyPercent, steelSingle.gravityAveragingEfficiencyPercent)
        XCTAssertLessThan(tiTriAxial.residualPoiseErrorSecPerDay, steelSingle.residualPoiseErrorSecPerDay)
    }

    /// 验证早期电子乐器图谱、Hammond B-3 齿轮比 A4 音准及印度 22 Shruti / 72 Melakarta 解码。
    func testEarlyElectronicInstrumentsAndWorldMusicologyEngines() {
        let hammond = HistoricalEarlyElectronicSynthesizersAndThereminAtlas.auditHammondTonewheelGearRatios()
        XCTAssertEqual(hammond.count, 12)
        if let aWheel = hammond.first(where: { $0.pitchClassName == "A" }) {
            XCTAssertEqual(aWheel.actualFrequencyHz, 440.0, accuracy: 0.01)
            XCTAssertLessThan(abs(aWheel.centsDeviationFrom12TET), 0.1)
        } else {
            XCTFail("Expected pitch class A in Hammond tonewheel audit")
        }

        let shrutis = IndianHindustaniCarnaticGamakaAndMicrotonalShrutiEngine.all22Shrutis
        XCTAssertEqual(shrutis.count, 22)
        // Melakarta 29 (Dheerasankarabharanam) 严格对应西方自然大调 [0, 2, 4, 5, 7, 9, 11]
        let mela29 = IndianHindustaniCarnaticGamakaAndMicrotonalShrutiEngine.decodeMelakarta(number: 29)
        XCTAssertEqual(mela29.semitoneOffsets, [0, 2, 4, 5, 7, 9, 11])
        XCTAssertFalse(mela29.usesPratiMadhyama)

        // 安第斯 Siku 13 管 Ira(6)/Arka(7) 交替设计与乌干达 Amadinda 5-EDO 互锁编织
        let sikuTubes = AndeanPolynesianAndSubSaharanTuningSystemsAtlas.designAndeanSikuHocketTubes(
            baseScaleFrequenciesHz: [293.66, 329.63, 369.99, 392.0, 440.0, 493.88, 523.25, 587.33, 659.25, 739.99, 783.99, 880.0, 987.77]
        )
        XCTAssertEqual(sikuTubes.count, 13)
        XCTAssertEqual(sikuTubes.filter { $0.hocketHalfRole == "Arka" }.count, 7)
        XCTAssertEqual(sikuTubes.filter { $0.hocketHalfRole == "Ira" }.count, 6)

        let interlock = AndeanPolynesianAndSubSaharanTuningSystemsAtlas.weaveAmadindaInterlockPattern(
            okunagaDegrees: [0, 2, 4, 1],
            okwawulaDegrees: [3, 1, 0, 2]
        )
        XCTAssertEqual(interlock.count, 8)
    }

    /// 验证历史键盘赫兹琴槌接触时长随力度增大而缩短、以及耳机 Harman OE2018 目标响应与 1/8 阻尼法则。
    func testHistoricalKeyboardCollisionAndHeadphoneTargetMatching() {
        let steinway = HistoricalPianosHarpsichordsAndKeyboardActionMechanicsAtlas.landmarkKeyboards[8]
        let softStrike = HistoricalPianosHarpsichordsAndKeyboardActionMechanicsAtlas.evaluateHammerStringCollision(
            keyboard: steinway,
            keyVelocityNormalized: 0.15
        )
        let hardStrike = HistoricalPianosHarpsichordsAndKeyboardActionMechanicsAtlas.evaluateHammerStringCollision(
            keyboard: steinway,
            keyVelocityNormalized: 0.95
        )
        XCTAssertLessThan(hardStrike.contactDurationMs, softStrike.contactDurationMs)
        XCTAssertGreaterThan(hardStrike.spectralBrightnessCutoffHz, softStrike.spectralBrightnessCutoffHz)

        let harman50Hz = HeadphoneAcousticImpedanceDiffuseFieldAndHarmanTargetEngine.targetResponseDb(
            standard: .harmanOE2018,
            frequencyHz: 50.0
        )
        let diffuse50Hz = HeadphoneAcousticImpedanceDiffuseFieldAndHarmanTargetEngine.targetResponseDb(
            standard: .diffuseField,
            frequencyHz: 50.0
        )
        XCTAssertGreaterThan(harman50Hz, diffuse50Hz + 3.5)

        let solidStateMatch = HeadphoneAcousticImpedanceDiffuseFieldAndHarmanTargetEngine.evaluateAmplifierImpedanceMatching(
            topology: .dynamicOpenHighImpedance,
            frequencyHz: 95.0,
            amplifierOutputImpedanceOhms: 1.0
        )
        XCTAssertTrue(solidStateMatch.satisfiesOneEighthRule)
    }

    /// 验证科学天文台 22 项核心子系统全量校准基准测试台 22/22 全部通过公差阈值
    func testFull22SubsystemCalibrationBenchPassesAll22Probes() {
        let probes = MasterclassTreatiseLabRegistry.runFull22SubsystemCalibrationSuite()
        XCTAssertEqual(probes.count, 22)
        for probe in probes {
            XCTAssertTrue(
                probe.passesTolerance,
                "\(probe.id) \(probe.subsystemTitle) failed: \(probe.measuredReadout)"
            )
        }
    }
}
