#pragma once
#include <Foundation/Foundation.h>
#include <stdbool.h>
#include <stdint.h>

NS_ASSUME_NONNULL_BEGIN

#ifdef __cplusplus
extern "C" {
#endif

/// 【职责说明】：描述单个旋转音腔暴露给 Swift / Metal 层的定长 C 兼容视觉快照切片。
/// 【设计模式】：跨语言平面数据传输结构（C ABI Flat DTO）。
/// 【设计原则】：遵循接口隔离原则（ISP），杜绝 C++ 标准库内存布局跨语言泄露。
typedef struct {
    uint8_t isActive;
    uint8_t numSides;
    uint8_t isEuclideanCustom;
    uint8_t reservedPad;
    float centerX;
    float centerY;
    float circumradius;
    float rotationRadians;
    float angularVelocityRadPerSec;
    uint8_t edgeModes[16];
    float edgeStandingWaveEnergy[16];
    float customVertexAnglesRadians[16];
} PolyRotorVisualC;

/// 【职责说明】：描述单颗声学刚体弹珠暴露给 Swift / Metal 层的定长 C 兼容运动学快照。
/// 【设计模式】：跨语言平面数据传输结构（C ABI Flat DTO）。
/// 【设计原则】：遵循单一职责原则（SRP），零指针连续内存可直接拷入 Metal Uniform 缓冲区。
typedef struct {
    uint8_t isActive;
    uint8_t rotorIndex;
    uint8_t massProfile;
    uint8_t lastEdgeHit;
    float posX;
    float posY;
    float velX;
    float velY;
    float spinRadPerSec;
    float impactFlashEnvelope;
    float trailX[4];
    float trailY[4];
} PolyMarbleVisualC;

/// 【职责说明】：音频线程向 120Hz Metal 舞台与 SwiftUI 仪表发布的整帧 C 兼容遥测快照。
/// 【设计模式】：原子全量快照值结构（C ABI Frame Snapshot）。
/// 【设计原则】：遵循迪米特法则（LoD），单次值拷贝即可获得完整帧状态。
typedef struct {
    uint64_t frameSequence;
    uint64_t renderedSampleCount;
    uint8_t topologyKind;
    uint8_t activeVoiceCount;
    uint8_t activeMarbleCount;
    uint8_t reservedFlags;
    float masterRmsLeft;
    float masterRmsRight;
    float masterPeakLevel;
    float suikinkutsuBubbleEnergy;
    float effectiveGravityX;
    float effectiveGravityY;
    float magneticWellBlend;
    float currentRootFrequencyHz;
    PolyRotorVisualC rotors[5];
    PolyMarbleVisualC marbles[16];
    float activeModalEnergies[8];
} PolyArenaTelemetryFrameC;

/// 【职责说明】：描述从无锁打击环弹出的 C 兼容采样级撞壁音符与冲量事件。
/// 【设计模式】：跨语言实时事件包（C ABI Event Packet）。
/// 【设计原则】：遵循接口隔离原则（ISP），供 CoreMIDI、CoreHaptics 与节奏道场直接消费。
typedef struct {
    uint8_t rotorIndex;
    uint8_t edgeIndex;
    uint8_t midiChannel;
    uint8_t midiNote;
    uint8_t velocity127;
    uint8_t marbleProfile;
    uint16_t sampleOffsetInSlice;
    float exactFrequencyHz;
    float normalizedImpulse;
    uint64_t monotonicSampleTimestamp;
} PolyOutgoingStrikeEventC;

/// 【职责说明】：封装一次音律频率量化结果的 C 兼容结构。
/// 【设计模式】：纯值返回包（C ABI Pitch Value）。
/// 【设计原则】：遵循单一职责原则（SRP），供 Swift 层与测试套件直接复用 C++17 音律表。
typedef struct {
    float frequencyHz;
    uint8_t nearestMidiNote;
    float centsOffsetFrom12Tet;
} PolyQuantizedPitchC;

/// 【职责说明】：暴露给 Swift 制琴工坊与测试套件的赫兹琴槌接触脉冲定量物理测量包。
/// 【设计模式】：跨语言物理遥测结构（C ABI Hertzian Pulse DTO）。
/// 【设计原则】：遵循单一职责原则（SRP），统一暴露接触采样数、微秒时长、牛顿峰值力与频谱能量质心。
typedef struct {
    uint32_t contactDurationSamples;
    float contactDurationMicroseconds;
    float peakContactForceNewtons;
    float peakIndentationMeters;
    float spectralCentroidHz;
} PolyHertzianPulseTelemetryC;

/// 【职责说明】：暴露给 Swift 制琴工坊与测试套件的 8 阶连续介质本征模态解结构。
/// 【设计模式】：跨语言模态本征解包（C ABI Continuum Eigen DTO）。
/// 【设计原则】：遵循单一职责原则（SRP），零堆分配传递 8 阶频率比、空间节点增益与阻尼系数。
typedef struct {
    float frequencyRatios[8];
    float spatialGains[8];
    float decayMultipliers[8];
} PolyContinuumModalSolutionC;

/// 【职责说明】：暴露给物理动量守恒单元测试的双弹珠二维碰撞前后速度与动量结果包。
/// 【设计模式】：确定性力学验证载荷（C ABI Pairwise Collision DTO）。
/// 【设计原则】：遵循接口隔离原则（ISP），供 XCTest 直接验证质量加权二维弹性碰撞守恒律。
typedef struct {
    float outVelAX;
    float outVelAY;
    float outVelBX;
    float outVelBY;
    float totalMomentumBeforeX;
    float totalMomentumBeforeY;
    float totalMomentumAfterX;
    float totalMomentumAfterY;
} PolyPairwiseCollisionResultC;

/// 【职责说明】：暴露给 Swift 空间声学舱与测试套件的水琴窟单气泡 STFT 向上频率啁啾验证结构。
/// 【设计模式】：跨语言声学遥测结构（C ABI Bubble Chirp DTO）。
/// 【设计原则】：遵循单一职责原则（SRP），直接传递早、中、晚三段窗口频谱质心与严格单调性判定。
typedef struct {
    float initialMinnaertFreqHz;
    float earlyWindowCentroidHz;
    float midWindowCentroidHz;
    float lateWindowCentroidHz;
    float peakAmplitude;
    uint8_t isStrictlyMonotonicUpward;
} PolyBubbleChirpReportC;

/// 【职责说明】：暴露给 Swift 磁带导出器与单元测试的标准 SMF Format-1 `.mid` 解析校验摘要结构。
/// 【设计模式】：跨语言二进制校验报告（C ABI SMF Parse Summary DTO）。
/// 【设计原则】：遵循接口隔离原则（ISP），零指针传递音轨数、PPQ 分辨率、速度与 NoteOn/Off 计数。
typedef struct {
    uint8_t isValidHeader;
    uint16_t midiFormat;
    uint16_t trackCount;
    uint16_t ticksPerQuarterNote;
    float detectedTempoBpm;
    uint32_t totalNoteOnEvents;
    uint32_t totalNoteOffEvents;
} PolyMidiFileParseSummaryC;

/// 【业务意图】：供 AVAudioSourceNode 与 AUv3 internalRenderBlock 按整数地址零 ARC 调用的纯 C 实时渲染入口。
/// 【边界条件】：rawContextAddress 为 0 或输出指针为空时安全立即返回静音，零动态分配、零锁。
/// 【副作用说明】：排空 SPSC 指令环、推进 32 采样亚帧多腔运动学、24×8 模态池、水琴窟气泡与 8x8 FDN 共鸣箱并发布视觉快照。
void PolyEngineRenderRealtimeByAddress(
    uintptr_t rawContextAddress,
    float* _Nonnull outLeft,
    float* _Nonnull outRight,
    uint32_t numFrames
);

/// 【业务意图】：供 AUv3 参数观察回调或实时 MIDI 回调按整数地址直接无锁压入参数更新的纯 C 入口。
/// 【边界条件】：rawContextAddress 为 0 时安全忽略；内部执行参数边界钳位。
/// 【副作用说明】：向 SpscCommandQueue 压入一条 SetParameter 指令。
bool PolyEnginePushParameterRealtimeByAddress(
    uintptr_t rawContextAddress,
    uint16_t parameterAddress,
    float rawValue
);

/// 【业务意图】：仅供 AUv3 `internalRenderBlock` 在高优音频消费线程零 ARC、零锁直接触发外接 MIDI 音符撞击声，彻底规避 SPSC 队列多生产者竞争。
/// 【边界条件】：仅允许从实时音频渲染线程在 `PolyEngineRenderRealtimeByAddress` 同周期前调用。
/// 【副作用说明】：直接向内部 `modalPool` 分配瞬态模态声部。
void PolyEngineTriggerExternalMidiNoteOnRenderThreadByAddress(
    uintptr_t rawContextAddress,
    uint8_t midiNote,
    float normalizedVelocity
);

/// 【业务意图】：返回单个 C++17 `PolyRealtimeContext` 实例的编译期静态内存占用字节数（用于门禁断言 `< 512 KB`）。
/// 【边界条件】：编译期常量，无运行时开销。
/// 【副作用说明】：纯函数无副作用。
uint32_t PolyQueryRealtimeContextStaticBytesC(void);

/// 【业务意图】：暴露 C++17 HarmonicScaleTable 供 Swift 微音律引擎与 XCTest 确定性调用。
/// 【边界条件】：temperamentIndex 自动限制在 [0, 10] 合法枚举区间。
/// 【副作用说明】：纯函数无状态计算。
PolyQuantizedPitchC PolyQuantizeScaleDegreeC(
    uint8_t temperamentIndex,
    int32_t degreeIndex,
    int32_t octaveShift,
    float rootNoteMidi,
    float referenceA4Hz
);

/// 【业务意图】：暴露 C++17 Plomp-Levelt / Sethares 双正弦分音拍频粗糙度核函数。
/// 【边界条件】：输入频率低于 16Hz 或幅值非正时安全返回 0.0f。
/// 【副作用说明】：纯函数无状态计算。
float PolyComputePairRoughnessC(
    float freq1Hz,
    float amp1,
    float freq2Hz,
    float amp2
);

/// 【业务意图】：调用底层 C++17 HertzianMalletExciter 定量测量指定撞击力度与槌刚度下的接触脉冲时长与频谱质心。
/// 【边界条件】：采样率自动限制在 [22050, 96000] Hz，velocity 限制在 [0.05, 1.0]。
/// 【副作用说明】：纯栈上无状态计算。
PolyHertzianPulseTelemetryC PolyAnalyzeHertzianPulseC(
    float sampleRate,
    float normalizedVelocity,
    float malletHardnessNormalized,
    uint8_t marbleProfileRaw
);

/// 【业务意图】：调用底层 C++17 ContinuumEigenModeSolver 求解自由梁、正交各向异性板或贝塞尔圆膜的 8 阶模态解。
/// 【边界条件】：bodyKindRaw 限制在 [0, 2]，敲击与拾音坐标限制在 [0.05, 0.95]。
/// 【副作用说明】：纯函数无状态计算。
PolyContinuumModalSolutionC PolySolveContinuumEigenModesC(
    uint8_t bodyKindRaw,
    float youngsModulusNormalized,
    float aspectOrTensionRatio,
    float strikePosX,
    float strikePosY,
    float pickupPosX,
    float pickupPosY
);

/// 【业务意图】：直接调用底层 C++17 MarbleCollisionSolver::resolvePairwiseElasticCollision 执行双球二维碰撞解析验证。
/// 【边界条件】：restitution 钳位在 [0.0, 1.0]。
/// 【副作用说明】：纯无状态力学验证入口。
PolyPairwiseCollisionResultC PolySimulatePairwiseCollisionC(
    uint8_t profileARaw,
    float posAX,
    float posAY,
    float velAX,
    float velAY,
    uint8_t profileBRaw,
    float posBX,
    float posBY,
    float velBX,
    float velBY,
    float restitution
);

/// 【业务意图】：在零重力无边界自由场中推进带自旋弹珠的轨迹并返回末端横向坐标（用于验证马格努斯自旋偏转方向与幅度）。
/// 【边界条件】：steps 限制在 [1, 4096]，dtSec 限制在 [1e-4, 0.02]。
/// 【副作用说明】：纯栈上确定性积分。
void PolySimulateFreeFlightMagnusC(
    float initialVelX,
    float initialVelY,
    float spinRadPerSec,
    float dtSec,
    uint32_t steps,
    float* _Nonnull outFinalPosX,
    float* _Nonnull outFinalPosY
);

/// 【业务意图】：离线合成单颗水琴窟水滴气泡完整生命周期并在早/中/晚三段 STFT 窗口上定量校验单调向上频率啁啾。
/// 【边界条件】：sampleRate 钳位在 [22050, 96000]，bubbleRadiusMm 钳位在 [1.35, 5.40]。
/// 【副作用说明】：纯栈上无状态计算，不触碰实时引擎实例。
PolyBubbleChirpReportC PolyVerifySuikinkutsuBubbleChirpC(
    float sampleRate,
    float bubbleRadiusMm
);

/// 【业务意图】：将水琴窟气泡脉冲馈入 8x8 Hadamard FDN 共鸣箱与母带软限幅链路，定量验证极端满腔体反馈下的能量有界性与零 NaN/Inf 稳定性。
/// 【边界条件】：numFrames 钳位在 [256, 192000]，chamberSize 与 wetMix 自动覆盖极端高反馈边界。
/// 【副作用说明】：纯离线测试副本执行，输出峰值电平与全样本有限数布尔判定。
void PolyVerifyBubbleIntoFdnStabilityC(
    float sampleRate,
    float bubbleRadiusMm,
    float chamberSize,
    float wetMix,
    uint32_t numFrames,
    float* _Nonnull outPeakAmplitude,
    bool* _Nonnull outAllFinite
);

/// 【业务意图】：离线采集 8x8 FDN 共鸣箱在给定腔体尺寸下的单位冲激均方能量衰减直方图（供 Schroeder 反向积分计算 EDT / RT60 / C80）。
/// 【边界条件】：numBins 限制在 [32, 512]，durationSeconds 限制在 [0.25, 12.0]。
/// 【副作用说明】：写入 outEnergyBins 连续浮点缓冲。
void PolyCaptureFdnDecayHistogramC(
    float sampleRate,
    float chamberSize,
    float durationSeconds,
    float* _Nonnull outEnergyBins,
    uint32_t numBins
);

/// 【业务意图】：离线采集带显式木质/石材壁面高频阻尼系数的 8x8 FDN 单位冲激能量衰减直方图。
/// 【边界条件】：wallDampingCoeff 传负值时使用尺寸默认阻尼；durationSeconds 最长支持 12.0 秒。
/// 【副作用说明】：写入 outEnergyBins 连续浮点缓冲。
void PolyCaptureFdnDampedDecayHistogramC(
    float sampleRate,
    float chamberSize,
    float wallDampingCoeff,
    float durationSeconds,
    float* _Nonnull outEnergyBins,
    uint32_t numBins
);

/// 【业务意图】：直接按滑动短时均方根能量包络测量 8x8 FDN 立体声脉冲响应跌落至听感尾音阈值（T30 外推 -60 dB）的真实秒数。
/// 【边界条件】：用于定量检验 SchroederDecayAnalyzer RT60 与实际听感尾音时长误差 `< 8%`。
/// 【副作用说明】：纯栈上离线冲激测量。
float PolyMeasureDirectFdnAudibleRt60C(
    float sampleRate,
    float chamberSize,
    float wallDampingCoeff
);

/// 【业务意图】：按标准 SMF 大端序协议解析 `.mid` 字节流并校验 `MThd`、多条分转子 `MTrk` 与 NoteOn/NoteOff 配对完整性。
/// 【边界条件】：midiBytes 为空或长度不足 14 字节时安全返回 `isValidHeader = 0`。
/// 【副作用说明】：纯只读字节流解析。
PolyMidiFileParseSummaryC PolyVerifyStandardMidiDataC(
    const uint8_t* _Nullable midiBytes,
    uint32_t byteLength
);

#ifdef __cplusplus
}
#endif

/// 【职责说明】：管理底层 C++17 多拓扑旋转竞技场、24×8 模态合成池、水琴窟气泡引擎、8x8 FDN 共鸣箱与离线无缝磁带导出器的薄 Objective-C++ 桥接器。
/// 【设计模式】：桥接模式与外观模式（Bridge & Facade over C++17 Real-Time Core）。
/// 【设计原则】：遵循依赖倒置原则（DIP）与零 ARC 实时线程铁律，通过 uintptr_t 裸地址令牌向音频闭包解耦传递上下文。
@interface PolyAudioBridge : NSObject

/// 返回底层 C++ 上下文的无符号整数地址令牌（Swift 6 纯值类型 Sendable 捕获，零 ARC 引用计数开销）
@property (nonatomic, readonly) uintptr_t rawContextAddress;

/// 返回单生产者单消费者指令队列的最大可用容量（恒为 1023）
@property (nonatomic, readonly) NSUInteger commandQueueUsableCapacity;

/// 返回单个 `PolyRealtimeContext` 实例的编译期静态内存占用字节数（严格 `< 512 KB`）
@property (nonatomic, readonly) uint32_t realtimeContextStaticBytes;

- (instancetype)init NS_DESIGNATED_INITIALIZER;

/// 配置采样率与单次最大音频切片帧数（非实时配置阶段调用）
- (void)prepareWithSampleRate:(double)sampleRate maxFramesPerSlice:(uint32_t)maxFrames;

/// 重置实时状态、清空积压队列并恢复默认三腔初始轨道
- (void)resetRealtimeState;

/// 非阻塞压入参数变更指令；若队列未满返回 YES
- (BOOL)enqueueParameterAddress:(uint16_t)paramAddress value:(float)value;

/// 读取指定参数地址的当前原子镜像值
- (float)currentParameterValueForAddress:(uint16_t)paramAddress;

/// 非阻塞压入新弹珠投射指令
- (BOOL)enqueueSpawnMarbleInRotor:(uint8_t)rotorIndex
                      massProfile:(uint8_t)massProfile
                             posX:(float)posX
                             posY:(float)posY
                             velX:(float)velX
                             velY:(float)velY;

/// 非阻塞压入带显式自旋角速度的新弹珠投射指令
- (BOOL)enqueueSpawnSpinningMarbleInRotor:(uint8_t)rotorIndex
                              massProfile:(uint8_t)massProfile
                                     posX:(float)posX
                                     posY:(float)posY
                                     velX:(float)velX
                                     velY:(float)velY
                            spinRadPerSec:(float)spinRadPerSec;

/// 非阻塞压入按转子内槽位移除单颗弹珠指令（slotWithinRotor 传 254 表示精确移除该转子最新投入的一颗弹珠）
- (BOOL)enqueueRemoveMarbleInRotor:(uint8_t)rotorIndex slotWithinRotor:(uint8_t)slotWithinRotor;

/// 非阻塞压入清空指定转子（255 清空全部转子）弹珠指令
- (BOOL)enqueueClearMarblesInRotor:(uint8_t)rotorIndex;

/// 非阻塞压入欧几里得异形/星形多边形腔体配置指令
- (BOOL)enqueueEuclideanRotor:(uint8_t)rotorIndex
                       pulses:(uint8_t)pulses
                        steps:(uint8_t)steps
              starIndentation:(float)starIndentation;

/// 非阻塞压入腔壁边声学状态切换指令
- (BOOL)enqueueEdgeModeForRotor:(uint8_t)rotorIndex
                      edgeIndex:(uint8_t)edgeIndex
                           mode:(uint8_t)mode
                      cycleNext:(BOOL)cycleNext;

/// 非阻塞压入外圈切向搓盘角速度冲量指令
- (BOOL)enqueueRotorAngularImpulse:(uint8_t)rotorIndex
               deltaOmegaRadPerSec:(float)deltaOmega;

/// 非阻塞压入外部 MIDI 音符直接激发制琴模态池指令
- (BOOL)enqueueExternalMidiNote:(uint8_t)midiNote normalizedVelocity:(float)velocity;

/// 非阻塞压入精确微音律/纯律赫兹频率直接激发制琴模态池指令（支撑 Tonnetz 纯律和弦与协和凹槽试听）
- (BOOL)enqueueExternalFrequencyHz:(float)frequencyHz
                normalizedVelocity:(float)velocity
                         stereoPan:(float)stereoPan;

/// 非阻塞压入共鸣箱壁面木质/石材高频阻尼吸收系数（传负值恢复随容积自动耦合）
- (BOOL)enqueueChamberWallDamping:(float)wallDampingCoeff;

/// 非阻塞压入单颗水琴窟水滴坠落激发向上啁啾气泡指令（供 Piece 4 陶瓮剖面交互点按试听）
- (BOOL)enqueueSuikinkutsuDropletWithRadiusMm:(float)bubbleRadiusMm
                           normalizedVelocity:(float)velocity
                                    stereoPan:(float)stereoPan;

/// 查询当前 SPSC 指令环中尚未被音频线程消费的待处理指令条数
- (NSUInteger)pendingCommandCount;

/// 在离线单测或确定性基准测试中手动驱动 numFrames 帧实时物理与模态音频渲染
- (void)renderOfflineFrames:(uint32_t)numFrames
                    outLeft:(float* _Nonnull)outLeft
                   outRight:(float* _Nonnull)outRight;

/// 离线克隆当前引擎参数快照，执行预热与周期余弦微交叉淡化并同时导出无缝循环 `.wav` 与标准 Format-1 多轨 `.mid` 二进制数据
- (BOOL)exportOfflineSeamlessLoopWithBars:(uint32_t)barCount
                               sampleRate:(double)sampleRate
                           bitDepthFormat:(uint8_t)bitDepthRaw
                               outWavData:(NSData* _Nullable * _Nonnull)outWavData
                              outMidiData:(NSData* _Nullable * _Nonnull)outMidiData
                           outTotalFrames:(uint32_t* _Nonnull)outTotalFrames
                       outMaxBoundaryJump:(float* _Nonnull)outMaxBoundaryJump;

/// 从三槽位无锁原子快照总线拉取最新一帧 120Hz 视觉遥测数据
- (void)pullLatestTelemetryFrame:(PolyArenaTelemetryFrameC* _Nonnull)outFrame;

/// 从无锁打击事件环非阻塞弹出一条刚体撞壁 MIDI/触觉事件
- (BOOL)popOutgoingStrikeEvent:(PolyOutgoingStrikeEventC* _Nonnull)outEvent;

/// 执行底层 C++17 SPSC 满载容量与三缓冲交替读写自检（供 XCTest 断言底层无锁不变量）
- (BOOL)runLockFreeBusSelfVerificationWithIterations:(uint32_t)iterations;

@end

NS_ASSUME_NONNULL_END
