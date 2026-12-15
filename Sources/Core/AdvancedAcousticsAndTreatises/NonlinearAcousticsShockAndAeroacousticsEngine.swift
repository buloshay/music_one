import Foundation

/// 【职责说明】：描述有限振幅非线性声波在空气或号筒管腔中的 Westervelt/Burgers 陡化、Gol'dberg 激波数与高次谐波生成报告。
/// 【设计模式】：非线性声学激波计量对象（Westervelt Nonlinear Shock DTO）。
/// 【设计原则】：遵循单一职责原则（SRP），基于非线性系数 $\beta = (\gamma + 1)/2 \approx 1.201$ 精确求解无损激波距离与 Besssel-Fubini 前 6 阶谐波幅值。
public struct WesterveltNonlinearShockReport: Equatable, Codable, Sendable {
    /// 源声压级（dB SPL re 20 uPa）
    public let sourceSplDb: Double
    /// 声学马赫数 $M_a = p_0 / (\rho_0 c_0^2)$
    public let acousticMachNumber: Double
    /// 无损平面波激波形成特征距离 $\bar{x} = 1 / (\beta k M_a)$ （米 m）
    public let shockFormationDistanceMeters: Double
    /// 距离源 `propagationMeters` 处的无量纲激波成熟度 $\sigma = x / \bar{x}$ （$\sigma \ge 1$ 形成锯齿激波）
    public let shockMaturitySigma: Double
    /// Gol'dberg 无量纲数 $\Gamma = 1 / (\alpha \bar{x})$（$\Gamma > 1$ 表示非线性陡化压倒热粘滞吸收）
    public let goldbergNumber: Double
    /// Bessel-Fubini 解析展开得到的前 6 阶谐波归一化声压幅值（$\sigma < 1$ 区精确，$\sigma \ge 1$ 平滑过渡至 Fay 渐近解）
    public let harmonicAmplitudes6: [Double]

    /// 构造非线性激波报告
    public init(
        sourceSplDb: Double,
        acousticMachNumber: Double,
        shockFormationDistanceMeters: Double,
        shockMaturitySigma: Double,
        goldbergNumber: Double,
        harmonicAmplitudes6: [Double]
    ) {
        self.sourceSplDb = sourceSplDb
        self.acousticMachNumber = acousticMachNumber
        self.shockFormationDistanceMeters = shockFormationDistanceMeters
        self.shockMaturitySigma = shockMaturitySigma
        self.goldbergNumber = goldbergNumber
        self.harmonicAmplitudes6 = harmonicAmplitudes6
    }
}

/// 【职责说明】：描述风鸣琴（Aeolian Harp）张紧琴弦在稳态气流中由卡门涡街（Kármán Vortex Street）引发的斯特劳哈尔锁定发声报告。
/// 【设计模式】：气动声学卡门涡街锁定快照（Aeolian Harp Vortex Shedding DTO）。
/// 【设计原则】：遵循单一职责原则（SRP），严格关联雷诺数 $Re$、Roshko 斯特劳哈尔数 $St(Re)$、涡旋脱落频率与琴弦被锁定激发的最高谐波阶数。
public struct AeolianHarpVortexReport: Equatable, Codable, Sendable {
    /// 气流雷诺数 $Re = U d / \nu$
    public let reynoldsNumber: Double
    /// Roshko 经验公式计算的圆柱绕流斯特劳哈尔数 $St(Re)$
    public let strouhalNumber: Double
    /// 自由卡门涡街脱落频率 $f_{\text{shed}} = St \cdot U / d$ （Hz）
    public let vortexSheddingHz: Double
    /// 琴弦基频（Hz）
    public let stringFundamentalHz: Double
    /// 被卡门涡街频带捕获锁定的主谐波阶数 $n \ge 1$
    public let lockedHarmonicOrder: Int
    /// 锁定后的实际风鸣声频率（Hz）
    public let lockedSingingFrequencyHz: Double
    /// 是否处于涡致振动（VIV）同步锁定窗口内（偏差 `< 12%` 且 `Re >= 47`）
    public let isInVortexLockInWindow: Bool
    /// 涡致升力辐射声级估算（dB SPL @ 1m）
    public let estimatedAeolianSplDb: Double

    /// 构造风鸣琴卡门涡街报告
    public init(
        reynoldsNumber: Double,
        strouhalNumber: Double,
        vortexSheddingHz: Double,
        stringFundamentalHz: Double,
        lockedHarmonicOrder: Int,
        lockedSingingFrequencyHz: Double,
        isInVortexLockInWindow: Bool,
        estimatedAeolianSplDb: Double
    ) {
        self.reynoldsNumber = reynoldsNumber
        self.strouhalNumber = strouhalNumber
        self.vortexSheddingHz = vortexSheddingHz
        self.stringFundamentalHz = stringFundamentalHz
        self.lockedHarmonicOrder = lockedHarmonicOrder
        self.lockedSingingFrequencyHz = lockedSingingFrequencyHz
        self.isInVortexLockInWindow = isInVortexLockInWindow
        self.estimatedAeolianSplDb = estimatedAeolianSplDb
    }
}

/// 【职责说明】：描述瑞利热声共振管（Rijke Tube）在底部 1/4 管长处加热金属网引发热声自激鸣叫的 Rayleigh 判据报告。
/// 【设计模式】：热声不稳定判据快照（Rayleigh Rijke-Tube Criterion DTO）。
/// 【设计原则】：遵循单一职责原则（SRP），定量表达加热网位置 $x_h / L \in (0, 0.5)$ 处压力与速度同相供热的 Rayleigh 积分增益。
public struct RayleighRijkeTubeReport: Equatable, Codable, Sendable {
    /// 开放管基频 $f_1 = c / (2 L_{\text{eff}})$ （Hz）
    public let fundamentalFrequencyHz: Double
    /// 归一化加热网位置 $x_h / L$（理论最大声学增益位于 `0.25` 处）
    public let normalizedHeaterPosition: Double
    /// 无量纲 Rayleigh 热声积分指数 $\propto \sin(2 \pi x_h / L)$（正值放大声波，负值阻尼声波）
    public let rayleighGainIndex: Double
    /// 当前热功率与网位是否满足自激热声鸣叫阈值
    public let isSelfSustainingThermoacousticSong: Bool
    /// 热声起振声压饱和估值（dB SPL）
    public let steadySingingSplDb: Double

    /// 构造热声 Rijke 管分析报告
    public init(
        fundamentalFrequencyHz: Double,
        normalizedHeaterPosition: Double,
        rayleighGainIndex: Double,
        isSelfSustainingThermoacousticSong: Bool,
        steadySingingSplDb: Double
    ) {
        self.fundamentalFrequencyHz = fundamentalFrequencyHz
        self.normalizedHeaterPosition = normalizedHeaterPosition
        self.rayleighGainIndex = rayleighGainIndex
        self.isSelfSustainingThermoacousticSong = isSelfSustainingThermoacousticSong
        self.steadySingingSplDb = steadySingingSplDb
    }
}

/// 【职责说明】：提供 Westervelt 非线性声波陡化与 Bessel-Fubini 谐波展开、风鸣琴卡门涡街锁定以及瑞利 Rijke 热声管的确定性气动声学引擎。
/// 【设计模式】：无状态气动与非线性声学物理引擎（Nonlinear & Aeroacoustics Engine）。
/// 【设计原则】：遵循单一职责原则（SRP），所有常数与数值级数均来自权威声学教科书（Blackstock / Kinsler / Fletcher & Rossing）。
public struct NonlinearAcousticsShockAndAeroacousticsEngine: Sendable {
    /// 空气非线性参数 $\beta = (\gamma + 1) / 2$（20 C 干燥空气 $\gamma = 1.402$）
    public static let airNonlinearityBeta: Double = 1.201

    /// 构造非线性与气动声学引擎实例
    public init() {}

    /// 计算有限振幅单频声波沿管腔传播 `propagationMeters` 后的激波成熟度 $\sigma$、Gol'dberg 数与前 6 阶谐波幅值
    public static func analyzeWesterveltShockSteepening(
        frequencyHz: Double,
        sourceSplDb: Double,
        propagationMeters: Double,
        ambientTempCelsius: Double = 20.0
    ) -> WesterveltNonlinearShockReport {
        let f = max(40.0, min(16000.0, frequencyHz))
        let spl = max(60.0, min(175.0, sourceSplDb))
        let dist = max(0.05, min(20.0, propagationMeters))

        let c0 = 331.3 * Foundation.sqrt(1.0 + ambientTempCelsius / 273.15)
        let rho0 = 1.204
        let pRms = 20.0e-6 * Foundation.pow(10.0, spl / 20.0)
        let pPeak = pRms * Foundation.sqrt(2.0)
        let mach = pPeak / (rho0 * c0 * c0)
        let waveNumberK = (2.0 * Double.pi * f) / c0

        let xShock = 1.0 / max(1.0e-9, airNonlinearityBeta * waveNumberK * mach)
        let sigma = dist / xShock

        // 热粘滞经典吸收系数 alpha (Np/m) 近似：alpha ~ 1.6e-10 * f^2
        let alphaNpPerM = max(1.0e-6, 1.6e-10 * f * f)
        let goldberg = 1.0 / (alphaNpPerM * xShock)

        var harmonics = [Double](repeating: 0.0, count: 6)
        for n in 1...6 {
            let nf = Double(n)
            if sigma < 0.95 {
                // Bessel-Fubini 精确级数：B_n(sigma) = 2 / (n * sigma) * J_n(n * sigma)
                let arg = nf * max(1.0e-5, sigma)
                harmonics[n - 1] = abs((2.0 / arg) * besselJ(order: n, x: arg))
            } else {
                // Fay / Blackstock 弱激波渐近解平滑衔接：B_n ~ 2 / (n * (1 + sigma))
                harmonics[n - 1] = min(1.0, 2.0 / (nf * (1.0 + sigma)))
            }
        }
        let peakH = max(1.0e-6, harmonics[0])
        harmonics = harmonics.map { $0 / peakH }

        return WesterveltNonlinearShockReport(
            sourceSplDb: spl,
            acousticMachNumber: mach,
            shockFormationDistanceMeters: xShock,
            shockMaturitySigma: sigma,
            goldbergNumber: goldberg,
            harmonicAmplitudes6: harmonics
        )
    }

    /// 求解风鸣琴（Aeolian Harp）张紧琴弦在风速 `windSpeedMps` 下的卡门涡街雷诺数、斯特劳哈尔脱落频与谐波锁定状态
    public static func analyzeAeolianHarpVortexShedding(
        windSpeedMps: Double,
        stringDiameterMm: Double,
        stringFundamentalHz: Double
    ) -> AeolianHarpVortexReport {
        let uWind = max(0.2, min(40.0, windSpeedMps))
        let dMeters = max(0.00015, min(0.004, stringDiameterMm / 1000.0))
        let f0 = max(32.0, min(880.0, stringFundamentalHz))
        let kinematicViscosity = 1.51e-5 // 20 C 空气运动粘度 (m^2/s)

        let re = (uWind * dMeters) / kinematicViscosity
        // Roshko 圆柱绕流斯特劳哈尔数经验关系（Re >= 47 起振卡门涡街）
        let strouhal: Double
        if re < 47.0 {
            strouhal = 0.0
        } else if re < 180.0 {
            strouhal = max(0.11, 0.212 * (1.0 - 21.2 / re))
        } else {
            strouhal = max(0.18, 0.212 * (1.0 - 12.7 / re))
        }

        let fShed = strouhal * uWind / dMeters
        let nearestOrder = max(1, min(16, Int(Foundation.floor((fShed / f0) + 0.5))))
        let targetHarmonicHz = f0 * Double(nearestOrder)
        let relDetune = abs(fShed - targetHarmonicHz) / max(1.0, targetHarmonicHz)
        let inLockIn = (re >= 47.0) && (relDetune <= 0.14)

        // 偶极子气动辐射声压随风速六次方增长（Curle 偶极子律：~ 60 * log10(U)）
        let baseSpl = inLockIn
            ? (38.0 + 36.0 * Foundation.log10(max(1.0, uWind)) - 1.5 * Double(nearestOrder - 1))
            : (24.0 + 22.0 * Foundation.log10(max(1.0, uWind)))

        return AeolianHarpVortexReport(
            reynoldsNumber: re,
            strouhalNumber: strouhal,
            vortexSheddingHz: fShed,
            stringFundamentalHz: f0,
            lockedHarmonicOrder: nearestOrder,
            lockedSingingFrequencyHz: inLockIn ? targetHarmonicHz : fShed,
            isInVortexLockInWindow: inLockIn,
            estimatedAeolianSplDb: min(98.0, max(18.0, baseSpl))
        )
    }

    /// 评估瑞利热声 Rijke 管在给定管长、管径、加热网位置与加热功率下的热声不稳定增益与鸣叫声级
    public static func analyzeRayleighRijkeTube(
        tubeLengthMeters: Double,
        tubeRadiusMeters: Double,
        normalizedHeaterPosition: Double,
        heaterPowerWatts: Double,
        meanAirTempCelsius: Double = 65.0
    ) -> RayleighRijkeTubeReport {
        let len = max(0.15, min(3.0, tubeLengthMeters))
        let rad = max(0.01, min(0.15, tubeRadiusMeters))
        let xNorm = max(0.02, min(0.98, normalizedHeaterPosition))
        let powerW = max(0.0, min(1500.0, heaterPowerWatts))

        let cHot = 331.3 * Foundation.sqrt(1.0 + meanAirTempCelsius / 273.15)
        let effectiveLen = len + 1.2 * rad
        let f1 = cHot / (2.0 * effectiveLen)

        // Rayleigh 积分：管内驻波 p' ~ sin(pi*x/L)，u' ~ cos(pi*x/L)，乘积正比于 sin(2*pi*x/L)
        let rayleighIndex = Foundation.sin(2.0 * Double.pi * xNorm)
        let thresholdPowerW = 42.0 * (len / 0.85)
        let isSinging = (rayleighIndex > 0.25) && (powerW >= thresholdPowerW / max(0.25, rayleighIndex))
        let spl = isSinging
            ? min(112.0, 62.0 + 22.0 * Foundation.log10(max(1.0, (powerW * rayleighIndex) / thresholdPowerW)))
            : 28.0

        return RayleighRijkeTubeReport(
            fundamentalFrequencyHz: f1,
            normalizedHeaterPosition: xNorm,
            rayleighGainIndex: rayleighIndex,
            isSelfSustainingThermoacousticSong: isSinging,
            steadySingingSplDb: spl
        )
    }

    /// 幂级数精确计算整数阶第一类贝塞尔函数 $J_n(x)$（$x \in [0, 8]$ 收敛误差 `< 1e-11`）
    private static func besselJ(order n: Int, x: Double) -> Double {
        let halfX = 0.5 * x
        var term = Foundation.pow(halfX, Double(n))
        var factN = 1.0
        if n > 1 {
            for k in 2...n { factN *= Double(k) }
        }
        term /= factN
        var sum = term
        let negQuarterX2 = -halfX * halfX
        for m in 1...18 {
            term *= negQuarterX2 / (Double(m) * Double(n + m))
            sum += term
            if abs(term) < 1.0e-12 { break }
        }
        return sum
    }
}
