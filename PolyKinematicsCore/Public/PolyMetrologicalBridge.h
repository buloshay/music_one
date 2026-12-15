#ifndef POLY_METROLOGICAL_BRIDGE_H
#define POLY_METROLOGICAL_BRIDGE_H

#include <stdbool.h>
#include <stddef.h>
#include <stdint.h>

#ifdef __cplusplus
extern "C" {
#endif

/// C ABI 桥接结构：六类钟表擒纵 RK4 极限环与 ISO 3159 COSC 天文台计量摘要
typedef struct {
    double nominalFrequencyHz;
    double steadyAmplitudeDeg;
    double airyEscapementRateSecPerDay;
    double terminalCurveRateSecPerDay;
    double poiseGravityRateSecPerDay;
    double combinedDailyRateSecPerDay;
    double beatErrorMilliseconds;
    double mechanicalEfficiency;
    double coscMeanDailyRateM;
    double coscMeanVariationV;
    double coscThermalCoeffC;
    bool passesIso3159Chronometer;
    double phaseThetaRad[64];
    double phaseOmegaRadPerSec[64];
} PolyEscapementMetrologySummaryC;

/// C ABI 桥接结构：Stern-Brocot 复合轮齿分解、安提基特拉销槽变速与双摆李雅普诺夫混沌指标
typedef struct {
    int32_t stage1WheelTeeth;
    int32_t stage1PinionLeaves;
    int32_t stage2WheelTeeth;
    int32_t stage2PinionLeaves;
    double realizedRatio;
    double relativeErrorPpm;
    double carrierOmegaRadPerSec;
    double apsidalVelocityRatio;
    double maximalLyapunovExponentPerSec;
    double energyConservationDriftPercent;
    double foucaultPrecessionDegPerHour;
    bool isChaoticRegime;
    double antikytheraVelocityCurve[64];
} PolyGearAndChaosSummaryC;

/// C ABI 桥接结构：二维 Kirchhoff 正交各向异性薄板 FDTD、定音鼓釜腔耦合与冯·卡门非线性铜锣摘要
typedef struct {
    double plateCflStabilityNumber;
    double plateAnalyticalFundamentalHz;
    double timpaniVacuumMode01Hz;
    double timpaniCoupledMode01Hz;
    double timpaniPrincipalMode11Hz;
    double timpaniFifthDeviationCents;
    double gongPitchGlideSpanCents;
    double gongShimmerBloomDelayMs;
    double plateNormalizedField16x16[256];
    double timpaniModalRatios[8];
} PolyContinuumPlateAndTimpaniSummaryC;

/// C ABI 桥接结构：曾侯乙双音编钟/历史组钟、Stribeck 弓弦粘滑以及维也纳笛钟与瑞士八音盒音梳摘要
typedef struct {
    double bellDualToneIntervalCents;
    double bellOrthogonalSuppressionDb;
    double bellPartialsHz[10];
    double bellWarbleHz[10];
    double bowSchellengMinForceN;
    double bowSchellengMaxForceN;
    double bowStickDutyCycle;
    bool bowInHelmholtzWindow;
    double organPipeResonantHz;
    double musicBoxLoadedTineHz;
    double tipMassLoweringOctaves;
} PolyBellBowAndAutomataSummaryC;

/// C ABI 桥接结构：二阶 Ambisonic 双耳 HRTF 与三维四阶镜像源 ISO 3382 声线追踪摘要
typedef struct {
    double acnSn3dWeights[9];
    double interauralTimeDiffMicros;
    double interauralLevelDiffDb;
    double pinnaElevationNotchHz;
    double roomItdgMs;
    double roomEdtSec;
    double roomT30Sec;
    double roomClarityC80Db;
    double roomDefinitionD50;
    double roomLateralFractionLf80;
    double iso9613AirLoss4kHzDbPer100m;
    double echogramBinsDb[64];
    double schroederCurveDb[64];
} PolySpatialIso3382SummaryC;

/// C ABI 桥接结构：频谱/YIN/ITU-R BS.1770-4 响度、Morlet 小波、LR4 母带、零延迟分区卷积与相位锁定声码器摘要
typedef struct {
    double yinPitchHz;
    double integratedLoudnessLufs;
    double truePeakDbtp;
    double morletDispersiveLeadMs;
    double lr4FlatSumMaxRippleDb;
    double convolutionZeroLatencyErrorDb;
    double earlyVelvetIacc;
    double vocoderColaErrorDb;
    double bodeShiftedPeakHz;
    double bodeSidebandRejectionDb;
} PolySpectralMasteringAndVocoderSummaryC;

/// 执行钟表擒纵 RK4 极限环与 ISO 3159 COSC 六方位天文台模拟测量
void PolyEvaluateEscapementMetrologyC(
    uint8_t topologyIndex,
    double phillipsCompliance,
    double liftAngleDeg,
    double impulseMicroJoules,
    PolyEscapementMetrologySummaryC* outSummary
);

/// 生成 128 点宝玑 Phillips 终端曲线游丝二维归一化螺旋坐标
void PolyGeneratePhillipsHairspringSpiralC(
    double activeCoils,
    double phillipsCompliance,
    double deflectionDeg,
    double* outX128,
    double* outY128
);

/// 执行 Stern-Brocot 复合齿轮组综合、安提基特拉偏心销槽求解与拉格朗日双摆混沌李雅普诺夫分析
void PolyEvaluateGearTrainAndChaosC(
    double targetGearRatio,
    double pinSlotEccentricity,
    double initialPendulumAngleDeg,
    double latitudeDeg,
    PolyGearAndChaosSummaryC* outSummary
);

/// 执行二维正交各向异性 Kirchhoff 薄板 FDTD、定音鼓釜腔空气耦合与冯·卡门铜锣滑音级联求解
void PolyEvaluateContinuumPlateAndTimpaniC(
    uint8_t boundaryConditionIndex,
    double strikeNormX,
    double strikeNormY,
    double timpaniRadiusMeters,
    double gongDomeArchMm,
    PolyContinuumPlateAndTimpaniSummaryC* outSummary
);

/// 执行曾侯乙双音编钟/历史组钟、Stribeck 弓弦粘滑摩擦与维也纳笛钟/Sainte-Croix 八音盒求解
void PolyEvaluateBellBowAndAutomataC(
    uint8_t bellArchetypeIndex,
    double nominalPrimeHz,
    double strikeAngleDeg,
    double bowForceNewtons,
    double tipLeadMassRatio,
    PolyBellBowAndAutomataSummaryC* outSummary
);

/// 执行二阶 ACN/SN3D Ambisonic 双耳 HRTF 解算与三维鞋盒厅堂四阶镜像源 ISO 3382 声线追踪
void PolyEvaluateSpatialIso3382C(
    double sourceAzimuthDeg,
    double sourceElevationDeg,
    double roomWidthM,
    double roomLengthM,
    double roomHeightM,
    double meanWallAbsorption,
    PolySpatialIso3382SummaryC* outSummary
);

/// 执行 YIN/QIFFT/BS.1770-4 LUFS、复 Morlet 小波、LR4 分频纹波、零延迟分区卷积与相位声码器/Bode 移频自检审计
void PolyAuditSpectralMasteringAndVocoderC(
    double testToneHz,
    double bodeShiftHz,
    double targetReverbRt60Sec,
    PolySpectralMasteringAndVocoderSummaryC* outSummary
);

/// C ABI 桥接结构：韦伯斯特号筒 24 段声阻抗、唇簧/单簧激波、16 弦共鸣琴马与 12 阶非线性钹片级联摘要
typedef struct {
    double benadeBellCutoffHz;
    double firstImpedancePeakHz;
    double secondToFirstPeakRatio;
    double harmonicAlignmentRmsCents;
    double impedanceCurveDb[128];
    double reedThresholdPressurePa;
    bool reedIsSelfSustaining;
    double reedClosureDutyCycle;
    double brassinessSteepeningIndex;
    double highHarmonicBrillianceDb;
    double promptDecaySlopeDbPerSec;
    double aftersoundDecaySlopeDbPerSec;
    double sympatheticEnergyTransferRatio;
    double jawariCentroidBoostHz;
    double perStringSympatheticRms[16];
    double cymbalInitialCentroidHz;
    double cymbalBloomPeakCentroidHz;
    double cymbalCascadeRiseTimeMs;
    double cymbalSymplecticDriftPercent;
} PolyWebsterAndSympatheticSummaryC;

/// 联合评估韦伯斯特变截面号筒阻抗、唇簧激波波导、16 弦共鸣琴马与 12 阶非线性钹片波湍流级联
void PolyEvaluateWebsterAndSympatheticC(
    uint8_t boreProfileIndex,
    bool isOutwardLipReed,
    double blowingPressurePa,
    double bridgeCompliance,
    double jawariCurvature,
    double cymbalNonlinearity,
    PolyWebsterAndSympatheticSummaryC* outSummary
);

/// C ABI 桥接结构：钢琴 Hunt-Crossley 毡槌、大提琴狼音导纳、四元数双耳追踪与多轴陀飞轮/均时差摘要
typedef struct {
    double hammerPeakForceN;
    double hammerContactMs;
    int32_t hammerReboundCount;
    double hammerEighthStretchCents;
    double celloWolfBeatHz;
    double celloWolfMinBowForceN;
    double headTrackedAzimuthDeg;
    double headTrackedItdMicros;
    double headTrackedIld4kHzDb;
    double pinnaNotch1Hz;
    double tourbillonResidualRateSecPerDay;
    double tourbillonSuppressionRatio;
    double equationOfTimeMinutes;
    bool isGregorianLeapYear;
    int32_t daysInRequestedMonth;
} PolyGrandComplicationAndStringsSummaryC;

/// 联合评估钢琴毡槌接触、大提琴狼音导纳、四元数双耳追踪以及多轴陀飞轮与均时差万年历
void PolyEvaluateGrandComplicationAndStringsC(
    double pianoFundamentalHz,
    double hammerVelocityMps,
    double celloPlayedHz,
    double headYawDeg,
    int32_t tourbillonAxes,
    int32_t gregorianYear,
    int32_t month1To12,
    int32_t dayOfYear1To366,
    PolyGrandComplicationAndStringsSummaryC* outSummary
);

/// C ABI 桥接结构：16 段 Kelly-Lochbaum 声道、6 级弹簧色散混响、Koren 三极管与导柱轮计时离合/天文日出凸轮联合摘要
typedef struct {
    double vocalTractPeakAmplitude;
    double vocalTractOutputRms;
    double maxAbsReflectionCoeff;
    double springDispersionPeak;
    double springTankTailDecayDb;
    double triodeSaturationIndex;
    double cascadeEnvelope16[16];
    bool isVerticalClutch;
    double balanceAmplitudeDropDeg;
    double engagementStutterMs;
    double flybackHeartCamResetMs;
    double heartCamPeakResetTorqueMicroNm;
    double deadBeatSecondsPulseMicroJ;
    double solarDeclinationDeg;
    double localSolarSunriseHours;
    double localSolarSunsetHours;
    double daylightDurationHours;
    double annualSunriseCamRadii12[12];
} PolyVocalSpringAndChronographSummaryC;

/// 联合评估 16 段声道格型、螺旋弹簧色散、Koren 三极管以及导柱轮计时离合器与天文日出日落凸轮
void PolyEvaluateVocalSpringAndChronographC(
    int32_t vowelPresetIndex,
    double springFeedback,
    double triodeDriveGain,
    bool isVerticalClutch,
    double flybackStartAngleDeg,
    double latitudeDeg,
    int32_t dayOfYear1To365,
    PolyVocalSpringAndChronographSummaryC* outSummary
);

/// C ABI 桥接结构：ZDF 四极点梯形滤波器、施罗德 QRD 扩散体、恒星时五分潮与发条宝塔轮扭矩联合摘要
typedef struct {
    double zdfPeakAmplitude;
    double zdfRmsEnergy;
    double zdfTailEnergy;
    bool zdfSelfOscillating;
    double qrdMaxWellDepthMm;
    double qrdSpecularRejectionDb;
    double qrdDiffusionIndex;
    double julianDate;
    double gmstDegrees;
    double localSiderealDegrees;
    double equationOfTimeMinutes;
    double harmonicTideMeters;
    double tideRateMetersPerHour;
    double barrelTorqueNewtonMm;
    double escapementTorqueNewtonMm;
    double gearTrainEfficiency;
    double mainspringTorqueDroopPercent;
} PolyZdfQrdSiderealAndTorqueSummaryC;

/// 联合评估 ZDF 晶体管梯形滤波器、施罗德 QRD 散射、天文恒星时五分潮与机械发条宝塔轮扭矩
void PolyEvaluateZdfQrdSiderealAndTorqueC(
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
);

#ifdef __cplusplus
}
#endif

#endif /* POLY_METROLOGICAL_BRIDGE_H */
