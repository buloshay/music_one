#import "../Public/PolyMetrologicalBridge.h"

#include "../ChamberDSP/PartitionedConvolutionAndVocoderEngine.hpp"
#include "../ChamberDSP/SpatialAmbisonicAndRayTraceEngine.hpp"
#include "../ChamberDSP/SpectralWaveletAndMasteringEngine.hpp"
#include "../ChamberDSP/ZdfLadderAndSchroederQrdSolver.hpp"
#include "../Kinematics/HorologyEscapementMechanics.hpp"
#include "../Kinematics/SiderealTideAndMainspringTorqueSolver.hpp"
#include "../Kinematics/SternBrocotGearTrainAndChaosSolver.hpp"
#include "../LuthieryDSP/HistoricalBellBowAndFluteClockSolver.hpp"
#include "../LuthieryDSP/KirchhoffPlateAndTimpaniFdtdSolver.hpp"
#include "../ChamberDSP/BinauralHeadTrackingAndRoomEqualizer.hpp"
#include "../Kinematics/TourbillonDifferentialAndEquationOfTimeSolver.hpp"
#include "../Kinematics/ChronographClutchAndPerpetualCamSolver.hpp"
#include "../LuthieryDSP/BowedCelloAndPianoHammerCouplingEngine.hpp"
#include "../LuthieryDSP/KellyLochbaumVocalAndSpringReverbSolver.hpp"
#include "../LuthieryDSP/NonlinearBrassAndReedWebsterSolver.hpp"
#include "../LuthieryDSP/SympatheticHarpAndCymbalCouplingEngine.hpp"

#include <algorithm>
#include <array>
#include <cmath>

namespace {
constexpr double kDegToRadBridge = 3.14159265358979323846 / 180.0;
} // namespace

extern "C" void PolyEvaluateEscapementMetrologyC(
    uint8_t topologyIndex,
    double phillipsCompliance,
    double liftAngleDeg,
    double impulseMicroJoules,
    PolyEscapementMetrologySummaryC* outSummary
) {
    if (outSummary == nullptr) {
        return;
    }
    using namespace polybox::kinematics;

    const auto topo = static_cast<EscapementTopologyKind>(std::min<uint8_t>(topologyIndex, 5));
    HairspringBalanceConfig cfg{};
    cfg.phillipsTerminalCompliance = std::min(std::max(phillipsCompliance, 0.0), 1.0);
    cfg.liftAngleRad = std::min(std::max(liftAngleDeg, 24.0), 68.0) * kDegToRadBridge;
    cfg.impulseEnergyJoules = std::min(std::max(impulseMicroJoules, 0.25), 12.0) * 1.0e-6;

    const EscapementChronometryReport rep = HorologyEscapementMechanics::solveEscapementLimitCycle(topo, cfg, 0.008);
    const Iso3159CoscCertificate cosc = HorologyEscapementMechanics::simulateIso3159CoscTrial(topo, cfg);

    outSummary->nominalFrequencyHz = rep.nominalFrequencyHz;
    outSummary->steadyAmplitudeDeg = rep.steadyAmplitudeDeg;
    outSummary->airyEscapementRateSecPerDay = rep.airyEscapementRateSecPerDay;
    outSummary->terminalCurveRateSecPerDay = rep.terminalCurveRateSecPerDay;
    outSummary->poiseGravityRateSecPerDay = rep.poiseGravityRateSecPerDay;
    outSummary->combinedDailyRateSecPerDay = rep.combinedDailyRateSecPerDay;
    outSummary->beatErrorMilliseconds = rep.beatErrorMilliseconds;
    outSummary->mechanicalEfficiency = rep.mechanicalEfficiency;

    outSummary->coscMeanDailyRateM = cosc.meanDailyRateM;
    outSummary->coscMeanVariationV = cosc.meanVariationV;
    outSummary->coscThermalCoeffC = cosc.thermalCoefficientC;
    outSummary->passesIso3159Chronometer = cosc.passesIso3159Chronometer;

    for (size_t i = 0; i < 64; ++i) {
        outSummary->phaseThetaRad[i] = rep.limitCyclePortrait[i].thetaRad;
        outSummary->phaseOmegaRadPerSec[i] = rep.limitCyclePortrait[i].omegaRadPerSec;
    }
}

extern "C" void PolyGeneratePhillipsHairspringSpiralC(
    double activeCoils,
    double phillipsCompliance,
    double deflectionDeg,
    double* outX128,
    double* outY128
) {
    if (outX128 == nullptr || outY128 == nullptr) {
        return;
    }
    std::array<double, 128> xs{};
    std::array<double, 128> ys{};
    polybox::kinematics::HorologyEscapementMechanics::generatePhillipsOvercoilSpiral(
        activeCoils,
        phillipsCompliance,
        deflectionDeg * kDegToRadBridge,
        xs,
        ys
    );
    for (size_t i = 0; i < 128; ++i) {
        outX128[i] = xs[i];
        outY128[i] = ys[i];
    }
}

extern "C" void PolyEvaluateGearTrainAndChaosC(
    double targetGearRatio,
    double pinSlotEccentricity,
    double initialPendulumAngleDeg,
    double latitudeDeg,
    PolyGearAndChaosSummaryC* outSummary
) {
    if (outSummary == nullptr) {
        return;
    }
    using namespace polybox::kinematics;

    const CompoundGearTrainBlueprint gear = SternBrocotGearTrainAndChaosSolver::synthesizeCompoundGearTrain(targetGearRatio, 7, 180);
    const EpicyclicAndAntikytheraSnapshot epi = SternBrocotGearTrainAndChaosSolver::solveWillisAndAntikytheraMechanism(
        24, 96, 4.2, -1.4, pinSlotEccentricity
    );
    const double thRad = initialPendulumAngleDeg * kDegToRadBridge;
    const ChaosAndFoucaultAnalysisReport chaos = SternBrocotGearTrainAndChaosSolver::analyzeDoublePendulumChaosAndFoucault(
        1.2, 0.9, 0.45, 0.38, thRad, thRad * 0.85, latitudeDeg
    );

    outSummary->stage1WheelTeeth = gear.stage1WheelTeeth;
    outSummary->stage1PinionLeaves = gear.stage1PinionLeaves;
    outSummary->stage2WheelTeeth = gear.stage2WheelTeeth;
    outSummary->stage2PinionLeaves = gear.stage2PinionLeaves;
    outSummary->realizedRatio = gear.realizedRatio;
    outSummary->relativeErrorPpm = gear.relativeErrorPpm;
    outSummary->carrierOmegaRadPerSec = epi.carrierOmegaRadPerSec;
    outSummary->apsidalVelocityRatio = epi.apsidalVelocityRatio;
    outSummary->maximalLyapunovExponentPerSec = chaos.maximalLyapunovExponentPerSec;
    outSummary->energyConservationDriftPercent = chaos.energyConservationDriftPercent;
    outSummary->foucaultPrecessionDegPerHour = chaos.foucaultPrecessionDegPerHour;
    outSummary->isChaoticRegime = chaos.isChaoticRegime;

    for (size_t i = 0; i < 64; ++i) {
        outSummary->antikytheraVelocityCurve[i] = epi.antikytheraVelocityProfile[i];
    }
}

extern "C" void PolyEvaluateContinuumPlateAndTimpaniC(
    uint8_t boundaryConditionIndex,
    double strikeNormX,
    double strikeNormY,
    double timpaniRadiusMeters,
    double gongDomeArchMm,
    PolyContinuumPlateAndTimpaniSummaryC* outSummary
) {
    if (outSummary == nullptr) {
        return;
    }
    using namespace polybox::luthiery;

    OrthotropicPlateConfig plateCfg{};
    plateCfg.boundaryCondition = static_cast<PlateBoundaryCondition>(std::min<uint8_t>(boundaryConditionIndex, 3));
    const KirchhoffFdtdSnapshot plate = KirchhoffPlateAndTimpaniFdtdSolver::simulateOrthotropicPlateImpulse(
        plateCfg, strikeNormX, strikeNormY, 0.68, 0.61, 1.9, 96
    );
    const TimpaniKettleModalReport timp = KirchhoffPlateAndTimpaniFdtdSolver::solveTimpaniAirKettleCoupling(
        timpaniRadiusMeters, 3450.0, 0.262, 0.145, 21.0
    );
    const NonlinearGongCascadeReport gong = KirchhoffPlateAndTimpaniFdtdSolver::simulateVonKarmanGongCascade(
        146.8, gongDomeArchMm, 1.85, 85.0, 48000.0
    );

    outSummary->plateCflStabilityNumber = plate.cflStabilityNumber;
    outSummary->plateAnalyticalFundamentalHz = plate.analyticalFundamentalHz;
    outSummary->timpaniVacuumMode01Hz = timp.vacuumMode01Hz;
    outSummary->timpaniCoupledMode01Hz = timp.kettleCoupledMode01Hz;
    outSummary->timpaniPrincipalMode11Hz = timp.principalPitchMode11Hz;
    outSummary->timpaniFifthDeviationCents = timp.fifthIntervalDeviationCents;
    outSummary->gongPitchGlideSpanCents = gong.pitchGlideSpanCents;
    outSummary->gongShimmerBloomDelayMs = gong.shimmerBloomDelayMs;

    for (size_t i = 0; i < 256; ++i) {
        outSummary->plateNormalizedField16x16[i] = plate.normalizedDisplacementGrid[i];
    }
    for (size_t k = 0; k < 8; ++k) {
        outSummary->timpaniModalRatios[k] = timp.harmonicRatiosToMode11[k];
    }
}

extern "C" void PolyEvaluateBellBowAndAutomataC(
    uint8_t bellArchetypeIndex,
    double nominalPrimeHz,
    double strikeAngleDeg,
    double bowForceNewtons,
    double tipLeadMassRatio,
    PolyBellBowAndAutomataSummaryC* outSummary
) {
    if (outSummary == nullptr) {
        return;
    }
    using namespace polybox::luthiery;

    const auto arch = static_cast<BellArchetypeKind>(std::min<uint8_t>(bellArchetypeIndex, 7));
    const HistoricalBellModalProfile bell = HistoricalBellBowAndFluteClockSolver::computeBellModalProfile(
        arch, nominalPrimeHz, 0.0065, strikeAngleDeg
    );
    const BowStickSlipAnalysisReport bow = HistoricalBellBowAndFluteClockSolver::simulateStribeckBowWaveguide(
        220.0, 0.24, bowForceNewtons, 0.11, 0.65, 48000.0
    );
    const FluteClockAndMusicBoxReport autoRep = HistoricalBellBowAndFluteClockSolver::solveFluteClockPipeAndMusicBoxComb(
        0.31, 0.014, true, 485.0, 0.026, 0.00055, tipLeadMassRatio, 48000.0
    );

    outSummary->bellDualToneIntervalCents = bell.dualToneIntervalCents;
    outSummary->bellOrthogonalSuppressionDb = bell.orthogonalToneSuppressionDb;
    for (size_t i = 0; i < 10; ++i) {
        outSummary->bellPartialsHz[i] = bell.partialFrequenciesHz[i];
        outSummary->bellWarbleHz[i] = bell.doubletWarbleBeatHz[i];
    }
    outSummary->bowSchellengMinForceN = bow.schellengMinBowForceN;
    outSummary->bowSchellengMaxForceN = bow.schellengMaxBowForceN;
    outSummary->bowStickDutyCycle = bow.stickPhaseDutyCycle;
    outSummary->bowInHelmholtzWindow = bow.isInHelmholtzPlayableWindow;
    outSummary->organPipeResonantHz = autoRep.organPipeResonantHz;
    outSummary->musicBoxLoadedTineHz = autoRep.musicBoxLoadedTineFundamentalHz;
    outSummary->tipMassLoweringOctaves = autoRep.tipMassPitchLoweringOctaves;
}

extern "C" void PolyEvaluateSpatialIso3382C(
    double sourceAzimuthDeg,
    double sourceElevationDeg,
    double roomWidthM,
    double roomLengthM,
    double roomHeightM,
    double meanWallAbsorption,
    PolySpatialIso3382SummaryC* outSummary
) {
    if (outSummary == nullptr) {
        return;
    }
    using namespace polybox::chamber;

    const AmbisonicBinauralSnapshot ambi = SpatialAmbisonicAndRayTraceEngine::encodeRotateAndBinauralize2ndOrder(
        sourceAzimuthDeg * kDegToRadBridge,
        sourceElevationDeg * kDegToRadBridge,
        0.0,
        0.0875,
        48000.0
    );

    ArchitecturalRoomRayConfig roomCfg{};
    roomCfg.widthXMeters = roomWidthM;
    roomCfg.lengthYMeters = roomLengthM;
    roomCfg.heightZMeters = roomHeightM;
    const double alpha = std::min(std::max(meanWallAbsorption, 0.02), 0.92);
    roomCfg.wallAbsorptionAlpha1kHz = { alpha, alpha, alpha * 1.15, alpha * 0.90, alpha * 1.25, alpha * 0.88 };
    roomCfg.sourcePositionMeters = { 0.48 * roomWidthM, 0.22 * roomLengthM, std::min(1.6, 0.35 * roomHeightM) };
    roomCfg.listenerPositionMeters = { 0.52 * roomWidthM, 0.66 * roomLengthM, std::min(1.4, 0.30 * roomHeightM) };

    const Iso3382RayTraceReport ray = SpatialAmbisonicAndRayTraceEngine::traceShoeboxRoomIso3382(roomCfg);

    for (size_t i = 0; i < 9; ++i) {
        outSummary->acnSn3dWeights[i] = ambi.acnSn3dWeights[i];
    }
    outSummary->interauralTimeDiffMicros = ambi.interauralTimeDifferenceMicros;
    outSummary->interauralLevelDiffDb = ambi.interauralLevelDifferenceDb;
    outSummary->pinnaElevationNotchHz = ambi.pinnaElevationNotchHz;
    outSummary->roomItdgMs = ray.initialTimeDelayGapMs;
    outSummary->roomEdtSec = ray.earlyDecayTimeEdtSec;
    outSummary->roomT30Sec = ray.reverberationTimeT30Sec;
    outSummary->roomClarityC80Db = ray.musicClarityC80Db;
    outSummary->roomDefinitionD50 = ray.definitionD50Ratio;
    outSummary->roomLateralFractionLf80 = ray.lateralEnergyFractionLf80;
    outSummary->iso9613AirLoss4kHzDbPer100m = ray.iso9613AirAttenuation4kHzDbPer100m;

    for (size_t b = 0; b < 64; ++b) {
        outSummary->echogramBinsDb[b] = ray.echogramBinsDb[b];
        outSummary->schroederCurveDb[b] = ray.schroederBackwardCurveDb[b];
    }
}

extern "C" void PolyAuditSpectralMasteringAndVocoderC(
    double testToneHz,
    double bodeShiftHz,
    double targetReverbRt60Sec,
    PolySpectralMasteringAndVocoderSummaryC* outSummary
) {
    if (outSummary == nullptr) {
        return;
    }
    using namespace polybox::chamber;

    constexpr size_t kFrames = 1024;
    constexpr double kSr = 48000.0;
    constexpr double kTwoPiB = 6.28318530717958647692;
    const double f0 = std::min(std::max(testToneHz, 65.0), 1760.0);

    std::array<float, kFrames> sigL{};
    std::array<float, kFrames> sigR{};
    std::array<float, kFrames> dispersiveChirp{};

    for (size_t n = 0; n < kFrames; ++n) {
        const double t = static_cast<double>(n) / kSr;
        const float wave = static_cast<float>(
            0.55 * std::sin(kTwoPiB * f0 * t) +
            0.22 * std::sin(kTwoPiB * 2.0 * f0 * t) +
            0.11 * std::sin(kTwoPiB * 3.0 * f0 * t)
        );
        sigL[n] = wave;
        sigR[n] = wave;

        // 弯曲波色散先驱测试脉冲：8 kHz 高频波包在 t=2ms 率先到达，160 Hz 低频波包在 t=14ms 滞后到达
        const double envHi = std::exp(-((t - 0.002) * (t - 0.002)) / (2.0 * 0.0008 * 0.0008));
        const double envLo = std::exp(-((t - 0.014) * (t - 0.014)) / (2.0 * 0.0035 * 0.0035));
        dispersiveChirp[n] = static_cast<float>(0.65 * envHi * std::sin(kTwoPiB * 8000.0 * t) + 0.75 * envLo * std::sin(kTwoPiB * 160.0 * t));
    }

    const SpectralAndLoudnessReport spec = SpectralWaveletAndMasteringEngine::analyzeSpectrumPitchAndItuLoudness(
        sigL.data(), sigR.data(), kFrames, kSr
    );
    const MorletWaveletScalogramReport cwt = SpectralWaveletAndMasteringEngine::computeMorletTransientScalogram(
        dispersiveChirp.data(), kFrames, kSr
    );
    const LinkwitzRileyMasteringReport lr4 = SpectralWaveletAndMasteringEngine::processAndAuditLr4MultibandStage(
        sigL.data(), sigR.data(), kFrames, 140.0, 920.0, 4600.0, -0.3, kSr
    );
    const PartitionedConvolutionReport conv = PartitionedConvolutionAndVocoderEngine::synthesizeVelvetIrAndAuditPartitionedConvolution(
        sigL.data(), 256, targetReverbRt60Sec, 0.78, kSr
    );
    const PhaseVocoderAndBodeReport voc = PartitionedConvolutionAndVocoderEngine::runPhaseLockedVocoderAndBodeShifter(
        sigL.data(), 512, true, bodeShiftHz, kSr
    );

    outSummary->yinPitchHz = spec.yinEstimatedPitchHz;
    outSummary->integratedLoudnessLufs = spec.integratedLoudnessLufs;
    outSummary->truePeakDbtp = spec.truePeakDbtp;
    outSummary->morletDispersiveLeadMs = cwt.dispersivePrecursorLeadMs;
    outSummary->lr4FlatSumMaxRippleDb = lr4.flatSumMaxRippleDb;
    outSummary->convolutionZeroLatencyErrorDb = conv.reconstructionErrorVsDirectDb;
    outSummary->earlyVelvetIacc = conv.earlyInterauralCrossCorrelationIacc;
    outSummary->vocoderColaErrorDb = voc.colaUnityReconstructionErrorDb;
    outSummary->bodeShiftedPeakHz = voc.bodeShiftedPeakFrequencyHz;
    outSummary->bodeSidebandRejectionDb = voc.unwantedSidebandRejectionDb;
}

extern "C" void PolyEvaluateWebsterAndSympatheticC(
    uint8_t boreProfileIndex,
    bool isOutwardLipReed,
    double blowingPressurePa,
    double bridgeCompliance,
    double jawariCurvature,
    double cymbalNonlinearity,
    PolyWebsterAndSympatheticSummaryC* outSummary
) {
    if (outSummary == nullptr) {
        return;
    }
    using namespace polybox::luthiery;

    const auto boreKind = static_cast<BoreFlareProfileKind>(std::min<uint8_t>(boreProfileIndex, 5));
    const double boreLengthM = (boreKind == BoreFlareProfileKind::CatenoidalFrenchHornPavillon) ? 3.72 : 1.38;
    const double throatR = (boreKind == BoreFlareProfileKind::CylindricalClarinetGedackt) ? 0.0074 : 0.0058;
    const double bellR = (boreKind == BoreFlareProfileKind::CylindricalClarinetGedackt) ? 0.0095 : 0.064;

    const WebsterHornImpedanceReport imp = NonlinearBrassAndReedWebsterSolver::analyzeBoreInputImpedance(
        boreKind,
        boreLengthM,
        throatR,
        bellR,
        21.0
    );

    const double boreF0 = std::max(55.0, std::min(880.0, imp.firstImpedancePeakHz > 40.0 ? imp.firstImpedancePeakHz : 116.54));
    const double reedResHz = isOutwardLipReed ? (boreF0 * 1.04) : (boreF0 * 2.85);
    const NonlinearReedAndBrassShockReport reed = NonlinearBrassAndReedWebsterSolver::simulateLipOrReedWaveguide(
        isOutwardLipReed,
        boreF0,
        reedResHz,
        std::max(120.0, std::min(16000.0, blowingPressurePa)),
        boreLengthM,
        48000.0
    );

    const SympatheticStringBridgeReport harp = SympatheticHarpAndCymbalCouplingEngine::simulate16StringSympatheticBridge(
        130.8128,
        std::max(0.02, std::min(0.95, bridgeCompliance)),
        std::max(0.0, std::min(1.0, jawariCurvature)),
        0.00045,
        48000.0
    );

    const CymbalModalCascadeReport cymbal = SympatheticHarpAndCymbalCouplingEngine::simulate12ModeCymbalCascade(
        185.0,
        14.0,
        std::max(0.05, std::min(2.5, cymbalNonlinearity)),
        0.0004,
        48000.0
    );

    outSummary->benadeBellCutoffHz = imp.benadeBellCutoffHz;
    outSummary->firstImpedancePeakHz = imp.firstImpedancePeakHz;
    outSummary->secondToFirstPeakRatio = imp.secondToFirstPeakRatio;
    outSummary->harmonicAlignmentRmsCents = imp.harmonicAlignmentRmsCents;
    for (size_t i = 0; i < 128; ++i) {
        outSummary->impedanceCurveDb[i] = imp.impedanceCurve128Db[i];
    }

    outSummary->reedThresholdPressurePa = reed.oscillationThresholdPressurePa;
    outSummary->reedIsSelfSustaining = reed.isSelfSustainingOscillation;
    outSummary->reedClosureDutyCycle = reed.reedClosureDutyCycle;
    outSummary->brassinessSteepeningIndex = reed.brassinessSteepeningIndex;
    outSummary->highHarmonicBrillianceDb = reed.highHarmonicBrillianceDb;

    outSummary->promptDecaySlopeDbPerSec = harp.promptDecaySlopeDbPerSec;
    outSummary->aftersoundDecaySlopeDbPerSec = harp.aftersoundDecaySlopeDbPerSec;
    outSummary->sympatheticEnergyTransferRatio = harp.sympatheticEnergyTransferRatio;
    outSummary->jawariCentroidBoostHz = harp.jawariCentroidBoostHz;
    for (size_t s = 0; s < 16; ++s) {
        outSummary->perStringSympatheticRms[s] = harp.perStringSympatheticRms[s];
    }

    outSummary->cymbalInitialCentroidHz = cymbal.initialStrikeCentroidHz;
    outSummary->cymbalBloomPeakCentroidHz = cymbal.bloomPeakCentroidHz;
    outSummary->cymbalCascadeRiseTimeMs = cymbal.cascadeRiseTimeMs;
    outSummary->cymbalSymplecticDriftPercent = cymbal.symplecticEnergyDriftPercent;
}

extern "C" void PolyEvaluateGrandComplicationAndStringsC(
    double pianoFundamentalHz,
    double hammerVelocityMps,
    double celloPlayedHz,
    double headYawDeg,
    int32_t tourbillonAxes,
    int32_t gregorianYear,
    int32_t month1To12,
    int32_t dayOfYear1To366,
    PolyGrandComplicationAndStringsSummaryC* outSummary
) {
    if (outSummary == nullptr) {
        return;
    }
    const auto hammer = polybox::luthiery::BowedCelloAndPianoHammerCouplingEngine::simulateHuntCrossleyPianoHammer(
        pianoFundamentalHz,
        hammerVelocityMps,
        8.4,
        4.5e9,
        2.6,
        0.125,
        0.00035,
        96000.0
    );
    const auto cello = polybox::luthiery::BowedCelloAndPianoHammerCouplingEngine::analyzeCelloBridgeAdmittanceAndWolf(
        celloPlayedHz,
        310.0,
        65.4,
        174.6,
        2450.0,
        0.032
    );
    const double halfYaw = 0.5 * headYawDeg * kDegToRadBridge;
    const auto binaural = polybox::chamber::BinauralHeadTrackingAndRoomEqualizer::evaluateHeadTrackedBinauralCue(
        32.0,
        14.0,
        std::cos(halfYaw),
        0.0,
        0.0,
        std::sin(halfYaw),
        0.0875
    );
    const auto tourb = polybox::kinematics::TourbillonDifferentialAndEquationOfTimeSolver::analyzeMultiAxisTourbillon(
        tourbillonAxes,
        6.5,
        60.0,
        24.0,
        35.0
    );
    const auto eot = polybox::kinematics::TourbillonDifferentialAndEquationOfTimeSolver::solveEquationOfTimeAndCalendar(
        gregorianYear,
        month1To12,
        dayOfYear1To366
    );

    outSummary->hammerPeakForceN = hammer.peakContactForceNewtons;
    outSummary->hammerContactMs = hammer.contactDurationMs;
    outSummary->hammerReboundCount = hammer.multipleReboundCount;
    outSummary->hammerEighthStretchCents = hammer.eighthPartialStretchCents;
    outSummary->celloWolfBeatHz = cello.wolfNoteBeatFrequencyHz;
    outSummary->celloWolfMinBowForceN = cello.wolfSuppressionMinBowForceN;
    outSummary->headTrackedAzimuthDeg = binaural.relativeAzimuthDeg;
    outSummary->headTrackedItdMicros = binaural.woodworthItdMicros;
    outSummary->headTrackedIld4kHzDb = binaural.headShadowIld4kHzDb;
    outSummary->pinnaNotch1Hz = binaural.pinnaElevationNotch1Hz;
    outSummary->tourbillonResidualRateSecPerDay = tourb.residualAveragedRateErrorSecPerDay;
    outSummary->tourbillonSuppressionRatio = tourb.gravityErrorSuppressionRatio;
    outSummary->equationOfTimeMinutes = eot.totalEquationOfTimeMinutes;
    outSummary->isGregorianLeapYear = eot.isGregorianLeapYear;
    outSummary->daysInRequestedMonth = eot.daysInRequestedMonth;
}

extern "C" void PolyEvaluateVocalSpringAndChronographC(
    int32_t vowelPresetIndex,
    double springFeedback,
    double triodeDriveGain,
    bool isVerticalClutch,
    double flybackStartAngleDeg,
    double latitudeDeg,
    int32_t dayOfYear1To365,
    PolyVocalSpringAndChronographSummaryC* outSummary
) {
    if (outSummary == nullptr) {
        return;
    }
    polybox::luthiery::KellyLochbaumVocalAndSpringReverbSolver vocalSolver{};
    const auto dsp = vocalSolver.evaluateCascadeBenchmark(
        vowelPresetIndex,
        springFeedback,
        triodeDriveGain,
        48000.0
    );
    const auto chrono = polybox::kinematics::ChronographClutchAndPerpetualCamSolver::evaluateChronographAndAstronomyCam(
        isVerticalClutch,
        flybackStartAngleDeg,
        latitudeDeg,
        dayOfYear1To365
    );

    outSummary->vocalTractPeakAmplitude = dsp.vocalTractPeakAmplitude;
    outSummary->vocalTractOutputRms = dsp.vocalTractOutputRms;
    outSummary->maxAbsReflectionCoeff = dsp.maxAbsReflectionCoeff;
    outSummary->springDispersionPeak = dsp.springDispersionPeak;
    outSummary->springTankTailDecayDb = dsp.springTankTailDecayDb;
    outSummary->triodeSaturationIndex = dsp.triodeSaturationIndex;
    for (size_t i = 0; i < 16; ++i) {
        outSummary->cascadeEnvelope16[i] = dsp.cascadeEnvelope16[i];
    }
    outSummary->isVerticalClutch = chrono.isVerticalClutch;
    outSummary->balanceAmplitudeDropDeg = chrono.balanceAmplitudeDropDeg;
    outSummary->engagementStutterMs = chrono.engagementStutterMs;
    outSummary->flybackHeartCamResetMs = chrono.flybackHeartCamResetMs;
    outSummary->heartCamPeakResetTorqueMicroNm = chrono.heartCamPeakResetTorqueMicroNm;
    outSummary->deadBeatSecondsPulseMicroJ = chrono.deadBeatSecondsPulseMicroJ;
    outSummary->solarDeclinationDeg = chrono.solarDeclinationDeg;
    outSummary->localSolarSunriseHours = chrono.localSolarSunriseHours;
    outSummary->localSolarSunsetHours = chrono.localSolarSunsetHours;
    outSummary->daylightDurationHours = chrono.daylightDurationHours;
    for (size_t m = 0; m < 12; ++m) {
        outSummary->annualSunriseCamRadii12[m] = chrono.annualSunriseCamRadii12[m];
    }
}

extern "C" void PolyEvaluateZdfQrdSiderealAndTorqueC(
    double zdfCutoffHz,
    double zdfResonanceK,
    int32_t qrdPrimeOrder,
    double qrdDesignHz,
    int32_t year,
    int32_t month,
    int32_t day,
    double utcHour,
    double longitudeDeg,
    double stateOfWindNormalized,
    bool hasFuseeChain,
    PolyZdfQrdSiderealAndTorqueSummaryC* outSummary
) {
    if (outSummary == nullptr) {
        return;
    }
    const auto zdf = polybox::chamber_dsp::ZdfLadderAndSchroederQrdSolver::evaluateZdfLadderImpulse(
        zdfCutoffHz,
        zdfResonanceK,
        1.35,
        48000.0,
        512
    );
    const auto qrd = polybox::chamber_dsp::ZdfLadderAndSchroederQrdSolver::evaluateSchroederQrdScattering(
        qrdPrimeOrder,
        qrdDesignHz,
        45.0,
        qrdDesignHz * 2.0
    );
    const auto astro = polybox::kinematics::SiderealTideAndMainspringTorqueSolver::evaluateSiderealAndTide(
        year,
        month,
        day,
        utcHour,
        longitudeDeg,
        utcHour
    );
    const auto torque = polybox::kinematics::SiderealTideAndMainspringTorqueSolver::evaluateMainspringAndGearTrain(
        12.5,
        stateOfWindNormalized,
        4,
        0.92,
        hasFuseeChain
    );

    outSummary->zdfPeakAmplitude = zdf.peakAmplitude;
    outSummary->zdfRmsEnergy = zdf.rmsEnergy;
    outSummary->zdfTailEnergy = zdf.tailEnergy;
    outSummary->zdfSelfOscillating = zdf.selfOscillating;
    outSummary->qrdMaxWellDepthMm = qrd.maxWellDepthMm;
    outSummary->qrdSpecularRejectionDb = qrd.specularRejectionDb;
    outSummary->qrdDiffusionIndex = qrd.diffusionIndex;
    outSummary->julianDate = astro.julianDate;
    outSummary->gmstDegrees = astro.greenwichMeanSiderealDegrees;
    outSummary->localSiderealDegrees = astro.localSiderealDegrees;
    outSummary->equationOfTimeMinutes = astro.equationOfTimeMinutes;
    outSummary->harmonicTideMeters = astro.harmonicTideMeters;
    outSummary->tideRateMetersPerHour = astro.tideRateMetersPerHour;
    outSummary->barrelTorqueNewtonMm = torque.barrelTorqueNewtonMm;
    outSummary->escapementTorqueNewtonMm = torque.escapementTorqueNewtonMm;
    outSummary->gearTrainEfficiency = torque.cumulativeEfficiency;
    outSummary->mainspringTorqueDroopPercent = torque.torqueDroopPercent;
}
