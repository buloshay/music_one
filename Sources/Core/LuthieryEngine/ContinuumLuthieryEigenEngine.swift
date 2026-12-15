import CoreGraphics
import Foundation

/// 【职责说明】：描述连续介质制琴频响曲线上的单个对数频率采样点（Hz 与分贝响应）。
/// 【设计模式】：频谱绘图采样值对象（Frequency Response Plot Point DTO）。
/// 【设计原则】：遵循单一职责原则（SRP），由领域层预计算完毕后直接交付 Canvas 绘图层零计算渲染。
public struct LuthieryFrequencyResponsePoint: Sendable, Equatable, Codable {
    /// 探测频率（Hz）
    public let frequencyHz: Double
    /// 合成模态传递函数幅度（dB，归一化相对峰值）
    public let magnitudeDecibels: Double

    /// 【业务意图】：构造单点频响坐标。
    /// 【边界条件】：分贝值下界钳位在 -96.0 dB 防止负无穷导致绘图溢出。
    /// 【副作用说明】：纯值初始化。
    public init(frequencyHz: Double, magnitudeDecibels: Double) {
        self.frequencyHz = max(10.0, frequencyHz)
        self.magnitudeDecibels = magnitudeDecibels.isFinite ? max(-96.0, min(24.0, magnitudeDecibels)) : -96.0
    }
}

/// 【职责说明】：基于 C++17 `PolySolveContinuumEigenModesC` 实现两端自由欧拉-伯努利梁（`EulerBernoulliFreeBar`）的 8 阶模态求解策略。
/// 【设计模式】：策略模式具体实现（GoF Concrete Strategy — Free-Free Bending Beam）。
/// 【设计原则】：遵循开闭原则（OCP）与里氏替换原则（LSP），保证 Swift 制琴工作台与实时音频核共享严格一致的特征根与节线函数。
public struct EulerBernoulliFreeBarSolver: ModalEigenSolverStrategy, Sendable {
    /// 求解器标准英文学术名称
    public let solverTitle: String = "Euler-Bernoulli Free-Free Beam"

    /// 【业务意图】：构造自由梁本征模态求解策略。
    /// 【边界条件】：无外部状态依赖。
    /// 【副作用说明】：无。
    public init() {}

    /// 【业务意图】：求解自由梁在给定刚度、底切拱度比及敲击/拾音位置下的 8 阶模态谱。
    /// 【边界条件】：当 `strikePoint.x == 0.50` 时，反对称偶次模态（索引 1, 3, 5, 7）精确位于中心节线上而衰减 > 35 dB。
    /// 【副作用说明】：纯函数无状态计算。
    public func solveEigenSpectrum(
        fundamentalHz: Double,
        youngsModulusNormalized: Double,
        aspectOrTension: Double,
        strikePoint: CGPoint,
        pickupPoint: CGPoint
    ) -> ModalEigenSpectrum {
        ContinuumLuthieryAnalysisEngine.bridgeNativeSolution(
            bodyKindRaw: 0,
            fundamentalHz: fundamentalHz,
            youngsModulusNormalized: youngsModulusNormalized,
            aspectOrTension: aspectOrTension,
            strikePoint: strikePoint,
            pickupPoint: pickupPoint
        )
    }
}

/// 【职责说明】：实现基尔霍夫正交各向异性矩形薄板（`KirchhoffOrthotropicPlate`）的 8 阶二维弯曲-扭转模态求解策略。
/// 【设计模式】：策略模式具体实现（GoF Concrete Strategy — Orthotropic Rectangular Plate）。
/// 【设计原则】：遵循开闭原则（OCP），精确耦合顺纹/横纹刚度比与长宽比对二维节线分布的影响。
public struct KirchhoffOrthotropicPlateSolver: ModalEigenSolverStrategy, Sendable {
    /// 求解器标准英文学术名称
    public let solverTitle: String = "Kirchhoff Orthotropic Rectangular Plate"

    /// 【业务意图】：构造正交各向异性薄板本征模态求解策略。
    /// 【边界条件】：无外部状态依赖。
    /// 【副作用说明】：无。
    public init() {}

    /// 【业务意图】：求解二维矩形薄板在给定各向异性刚度、长宽比及二维敲击/拾音点下的 8 阶模态谱。
    /// 【边界条件】：当 `strikePoint.x == 0.50` 时，所有水平偶波数模态 (2,1), (2,2), (2,3) 振幅严格归零。
    /// 【副作用说明】：纯函数无状态计算。
    public func solveEigenSpectrum(
        fundamentalHz: Double,
        youngsModulusNormalized: Double,
        aspectOrTension: Double,
        strikePoint: CGPoint,
        pickupPoint: CGPoint
    ) -> ModalEigenSpectrum {
        ContinuumLuthieryAnalysisEngine.bridgeNativeSolution(
            bodyKindRaw: 1,
            fundamentalHz: fundamentalHz,
            youngsModulusNormalized: youngsModulusNormalized,
            aspectOrTension: aspectOrTension,
            strikePoint: strikePoint,
            pickupPoint: pickupPoint
        )
    }
}

/// 【职责说明】：实现第一类贝塞尔函数零点驱动的圆形张力膜与薄壳（`BesselCircularMembrane`）8 阶模态求解策略。
/// 【设计模式】：策略模式具体实现（GoF Concrete Strategy — Bessel Circular Membrane）。
/// 【设计原则】：遵循开闭原则（OCP），精确输出 `1 : 1.593 : 2.136 : 2.295` 圆膜解析本征比及薄壳色散拉伸。
public struct BesselCircularMembraneSolver: ModalEigenSolverStrategy, Sendable {
    /// 求解器标准英文学术名称
    public let solverTitle: String = "Bessel Circular Tension Membrane"

    /// 【业务意图】：构造贝塞尔圆膜本征模态求解策略。
    /// 【边界条件】：无外部状态依赖。
    /// 【副作用说明】：无。
    public init() {}

    /// 【业务意图】：求解圆形膜在给定刚度、张力色散系数及极坐标敲击位置下的 8 阶模态谱。
    /// 【边界条件】：当敲击中心 `(0.50, 0.50)` 时，所有非轴对称节径模态（m >= 1）因 J_m(0) == 0 而彻底消隐。
    /// 【副作用说明】：纯函数无状态计算。
    public func solveEigenSpectrum(
        fundamentalHz: Double,
        youngsModulusNormalized: Double,
        aspectOrTension: Double,
        strikePoint: CGPoint,
        pickupPoint: CGPoint
    ) -> ModalEigenSpectrum {
        ContinuumLuthieryAnalysisEngine.bridgeNativeSolution(
            bodyKindRaw: 2,
            fundamentalHz: fundamentalHz,
            youngsModulusNormalized: youngsModulusNormalized,
            aspectOrTension: aspectOrTension,
            strikePoint: strikePoint,
            pickupPoint: pickupPoint
        )
    }
}

/// 【职责说明】：统一调度三大连续介质模态策略，并提供节点抑制分贝量化、奈奎斯特防混叠有效阶次筛查与对数传递函数曲线预计算服务。
/// 【设计模式】：策略注册表与纯函数领域分析引擎（Strategy Registry & Spectral Transfer Analyzer）。
/// 【设计原则】：遵循单一职责原则（SRP）与开闭原则（OCP），将全部复频域传递函数求值收拢在领域引擎内。
public enum ContinuumLuthieryAnalysisEngine {
    /// 【业务意图】：按谐振体类别索引（0=FreeBar, 1=OrthotropicPlate, 2=CircularMembrane）解析对应 OCP 策略实例。
    /// 【边界条件】：越界索引默认回退至正交各向异性薄板求解器。
    /// 【副作用说明】：纯无状态策略选择。
    public static func solver(forBodyKindRaw rawKind: Int) -> any ModalEigenSolverStrategy {
        switch rawKind {
        case 0:
            return EulerBernoulliFreeBarSolver()
        case 2:
            return BesselCircularMembraneSolver()
        default:
            return KirchhoffOrthotropicPlateSolver()
        }
    }

    /// 【业务意图】：定量计算某阶模态在“节线敲击谱”相对“参考偏心腹点敲击谱”的分贝抑制量（正值表示被抑制衰减的分贝数）。
    /// 【边界条件】：对零振幅施加 1e-6 下界保护（上限返回 120.0 dB），避免 -log10(0) 产生无穷大。
    /// 【副作用说明】：纯数学比较计算。
    public static func computeNodalSuppressionDecibels(
        modeIndex: Int,
        nodalStrikeSpectrum: ModalEigenSpectrum,
        referenceOffCenterSpectrum: ModalEigenSpectrum
    ) -> Double {
        guard modeIndex >= 0,
              modeIndex < nodalStrikeSpectrum.spatialCouplingAmplitudes.count,
              modeIndex < referenceOffCenterSpectrum.spatialCouplingAmplitudes.count else {
            return 0.0
        }
        let refAmp = max(1.0e-6, referenceOffCenterSpectrum.spatialCouplingAmplitudes[modeIndex])
        let nodalAmp = max(1.0e-6, nodalStrikeSpectrum.spatialCouplingAmplitudes[modeIndex])
        return 20.0 * Foundation.log10(refAmp / nodalAmp)
    }

    /// 【业务意图】：筛查在给定采样率下满足严格奈奎斯特防混叠护栏（`modeFreq < 0.46 * sampleRate`）的有效发声泛音布尔掩码。
    /// 【边界条件】：与底层 C++17 `ModalVoiceSlot::triggerVoice` 的 `0.46 * sampleRate` 消隐阈值严格一致。
    /// 【副作用说明】：返回长度为 8 的布尔数组，false 代表该阶泛音已被硬件防混叠自动静音。
    public static func audibleModeMaskBelowNyquist(
        spectrum: ModalEigenSpectrum,
        sampleRate: Double
    ) -> [Bool] {
        let safeFs = min(max(sampleRate, 22_050.0), 96_000.0)
        let cutoffHz = 0.46 * safeFs
        return spectrum.partialRatios.map { ratio in
            let freq = spectrum.fundamentalHz * ratio
            return freq.isFinite && freq >= 18.0 && freq < cutoffHz
        }
    }

    /// 【业务意图】：在 [minHz, maxHz] 对数频率轴上预计算 8 阶并联模态谐振器组的稳态幅频响应曲线（供 Piece 2 频谱画布直接绘制）。
    /// 【边界条件】：pointCount 自动钳位在 [32, 512]，超过 `0.46 * sampleRate` 的混叠阶次在求和中自动剔除。
    /// 【副作用说明】：返回已归一化峰值附近的 `LuthieryFrequencyResponsePoint` 数组。
    public static func computeTransferFunctionCurve(
        spectrum: ModalEigenSpectrum,
        baseDecaySeconds: Double,
        sampleRate: Double = 48_000.0,
        pointCount: Int = 160
    ) -> [LuthieryFrequencyResponsePoint] {
        let count = min(max(pointCount, 32), 512)
        let safeFs = min(max(sampleRate, 22_050.0), 96_000.0)
        let nyquistCutoff = 0.46 * safeFs
        let minHz = max(25.0, spectrum.fundamentalHz * 0.5)
        let maxHz = min(nyquistCutoff, max(minHz * 4.0, spectrum.fundamentalHz * 16.0))
        let logMin = Foundation.log(minHz)
        let logSpan = Foundation.log(maxHz) - logMin
        let safeDecay = min(max(baseDecaySeconds, 0.05), 8.0)

        var rawMagnitudes = [Double](repeating: 1.0e-6, count: count)
        var freqs = [Double](repeating: minHz, count: count)
        var maxLinearMag = 1.0e-6

        let modeCount = min(
            spectrum.partialRatios.count,
            min(spectrum.spatialCouplingAmplitudes.count, spectrum.decayMultipliers.count)
        )

        for i in 0..<count {
            let frac = Double(i) / Double(max(1, count - 1))
            let probeHz = Foundation.exp(logMin + frac * logSpan)
            freqs[i] = probeHz

            var realSum = 0.0
            var imagSum = 0.0

            for m in 0..<modeCount {
                let modeHz = spectrum.fundamentalHz * spectrum.partialRatios[m]
                let amp = spectrum.spatialCouplingAmplitudes[m]
                if modeHz >= nyquistCutoff || amp <= 1.0e-6 {
                    continue
                }
                let t60 = max(0.025, safeDecay * spectrum.decayMultipliers[m])
                // 半功率带宽（Hz）：Delta_f = 2.20 / T60
                let bandwidthHz = max(0.8, 2.20 / t60)
                let detune = (probeHz - modeHz) / (0.5 * bandwidthHz)
                let denom = 1.0 + detune * detune
                realSum += amp / denom
                imagSum -= (amp * detune) / denom
            }

            let mag = (realSum * realSum + imagSum * imagSum).squareRoot()
            rawMagnitudes[i] = max(1.0e-6, mag)
            if mag > maxLinearMag {
                maxLinearMag = mag
            }
        }

        return (0..<count).map { idx in
            let db = 20.0 * Foundation.log10(rawMagnitudes[idx] / maxLinearMag)
            return LuthieryFrequencyResponsePoint(frequencyHz: freqs[idx], magnitudeDecibels: db)
        }
    }

    internal static func bridgeNativeSolution(
        bodyKindRaw: Int,
        fundamentalHz: Double,
        youngsModulusNormalized: Double,
        aspectOrTension: Double,
        strikePoint: CGPoint,
        pickupPoint: CGPoint
    ) -> ModalEigenSpectrum {
        let cSol = PolySolveContinuumEigenModesC(
            UInt8(min(max(bodyKindRaw, 0), 2)),
            Float(youngsModulusNormalized),
            Float(aspectOrTension),
            Float(strikePoint.x),
            Float(strikePoint.y),
            Float(pickupPoint.x),
            Float(pickupPoint.y)
        )
        let ratios = withUnsafeBytes(of: cSol.frequencyRatios) { rawBuf -> [Double] in
            let floats = rawBuf.bindMemory(to: Float.self)
            return floats.map { Double($0) }
        }
        let gains = withUnsafeBytes(of: cSol.spatialGains) { rawBuf -> [Double] in
            let floats = rawBuf.bindMemory(to: Float.self)
            return floats.map { Double($0) }
        }
        let decays = withUnsafeBytes(of: cSol.decayMultipliers) { rawBuf -> [Double] in
            let floats = rawBuf.bindMemory(to: Float.self)
            return floats.map { Double($0) }
        }
        return ModalEigenSpectrum(
            bodyKindRaw: bodyKindRaw,
            fundamentalHz: fundamentalHz,
            partialRatios: ratios,
            spatialCouplingAmplitudes: gains,
            decayMultipliers: decays
        )
    }
}
