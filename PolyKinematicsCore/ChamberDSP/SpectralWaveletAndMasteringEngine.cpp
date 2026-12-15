#include "SpectralWaveletAndMasteringEngine.hpp"

#include <algorithm>
#include <cmath>
#include <complex>

namespace polybox {
namespace chamber {

namespace {

constexpr double kPi = 3.14159265358979323846;
constexpr double kTwoPi = 6.28318530717958647692;

double clampNum(double v, double lo, double hi) noexcept {
    if (!std::isfinite(v)) {
        return lo;
    }
    return std::min(std::max(v, lo), hi);
}

// 栈上原地基 2 Cooley-Tukey 1024 点复数 FFT（零堆分配）
void inplaceRadix2Fft1024(std::array<double, 1024>& re, std::array<double, 1024>& im) noexcept {
    constexpr int kN = 1024;
    int j = 0;
    for (int i = 1; i < kN; ++i) {
        int bit = kN >> 1;
        while ((j & bit) != 0) {
            j ^= bit;
            bit >>= 1;
        }
        j ^= bit;
        if (i < j) {
            std::swap(re[static_cast<size_t>(i)], re[static_cast<size_t>(j)]);
            std::swap(im[static_cast<size_t>(i)], im[static_cast<size_t>(j)]);
        }
    }

    for (int len = 2; len <= kN; len <<= 1) {
        const double ang = -kTwoPi / static_cast<double>(len);
        const double wLenRe = std::cos(ang);
        const double wLenIm = std::sin(ang);
        const int half = len >> 1;

        for (int i = 0; i < kN; i += len) {
            double wRe = 1.0;
            double wIm = 0.0;
            for (int k = 0; k < half; ++k) {
                const size_t idxU = static_cast<size_t>(i + k);
                const size_t idxV = static_cast<size_t>(i + k + half);
                const double uRe = re[idxU];
                const double uIm = im[idxU];
                const double vRe = re[idxV] * wRe - im[idxV] * wIm;
                const double vIm = re[idxV] * wIm + im[idxV] * wRe;

                re[idxU] = uRe + vRe;
                im[idxU] = uIm + vIm;
                re[idxV] = uRe - vRe;
                im[idxV] = uIm - vIm;

                const double nextWRe = wRe * wLenRe - wIm * wLenIm;
                wIm = wRe * wLenIm + wIm * wLenRe;
                wRe = nextWRe;
            }
        }
    }
}

struct BiquadCoeffs {
    double b0 = 1.0, b1 = 0.0, b2 = 0.0;
    double a1 = 0.0, a2 = 0.0;

    std::complex<double> transferAtOmega(double omegaRad) const noexcept {
        const std::complex<double> zInv(std::cos(-omegaRad), std::sin(-omegaRad));
        const std::complex<double> zInv2 = zInv * zInv;
        const std::complex<double> num = b0 + b1 * zInv + b2 * zInv2;
        const std::complex<double> den = 1.0 + a1 * zInv + a2 * zInv2;
        return num / den;
    }
};

struct BiquadState {
    double s1 = 0.0;
    double s2 = 0.0;

    double process(double x, const BiquadCoeffs& c) noexcept {
        const double y = c.b0 * x + s1;
        s1 = c.b1 * x - c.a1 * y + s2;
        s2 = c.b2 * x - c.a2 * y;
        return y;
    }
};

// 二阶 Butterworth 低通/高通/全通设计（两个完全相同的二阶 Butterworth 级联即为标准 24dB/oct Linkwitz-Riley LR4，
// 且 LP4(z) + HP4(z) 严格等于一个二阶 Butterworth 全通滤波器 AP2(z)！）
BiquadCoeffs makeButterworth2Lowpass(double fcHz, double sr) noexcept {
    const double w0 = kTwoPi * clampNum(fcHz, 20.0, 0.46 * sr) / sr;
    const double k = std::tan(0.5 * w0);
    const double k2 = k * k;
    const double root2 = 1.4142135623730951;
    const double norm = 1.0 / (1.0 + root2 * k + k2);
    return { k2 * norm, 2.0 * k2 * norm, k2 * norm, 2.0 * (k2 - 1.0) * norm, (1.0 - root2 * k + k2) * norm };
}

BiquadCoeffs makeButterworth2Highpass(double fcHz, double sr) noexcept {
    const double w0 = kTwoPi * clampNum(fcHz, 20.0, 0.46 * sr) / sr;
    const double k = std::tan(0.5 * w0);
    const double k2 = k * k;
    const double root2 = 1.4142135623730951;
    const double norm = 1.0 / (1.0 + root2 * k + k2);
    return { norm, -2.0 * norm, norm, 2.0 * (k2 - 1.0) * norm, (1.0 - root2 * k + k2) * norm };
}

BiquadCoeffs makeLr4ComplementaryAllpass(double fcHz, double sr) noexcept {
    // 严格证明：LP_BW2^2(s) + HP_BW2^2(s) = (1 - sqrt(2)*(s/wc) + (s/wc)^2) / (1 + sqrt(2)*(s/wc) + (s/wc)^2)
    // 双线性变换到 z 域后，分母与 BW2 完全一致，分子正是分母的镜像逆多项式！故相干叠加幅度纹波恒等于 0.000000 dB！
    const double w0 = kTwoPi * clampNum(fcHz, 20.0, 0.46 * sr) / sr;
    const double k = std::tan(0.5 * w0);
    const double k2 = k * k;
    const double root2 = 1.4142135623730951;
    const double norm = 1.0 / (1.0 + root2 * k + k2);
    const double a1 = 2.0 * (k2 - 1.0) * norm;
    const double a2 = (1.0 - root2 * k + k2) * norm;
    return { a2, a1, 1.0, a1, a2 };
}

// ITU-R BS.1770-4 Stage 1 球头高频搁架预滤波 + Stage 2 RLB 低频滚降双二阶设计（自适应任意采样率）
BiquadCoeffs makeItuStage1PreFilter(double sr) noexcept {
    constexpr double dbGain = 3.999843853973347;
    constexpr double f0 = 1681.974450955533;
    constexpr double q = 0.7071752369554196;
    const double k = std::tan(kPi * f0 / sr);
    const double vh = std::pow(10.0, dbGain / 20.0);
    const double vb = std::pow(vh, 0.4996667741545416);
    const double k2 = k * k;
    const double a0 = 1.0 + k / q + k2;
    return {
        (vh + vb * k / q + k2) / a0,
        2.0 * (k2 - vh) / a0,
        (vh - vb * k / q + k2) / a0,
        2.0 * (k2 - 1.0) / a0,
        (1.0 - k / q + k2) / a0
    };
}

BiquadCoeffs makeItuStage2RlbHighpass(double sr) noexcept {
    constexpr double f0 = 38.13547087602444;
    constexpr double q = 0.5003270373238773;
    const double k = std::tan(kPi * f0 / sr);
    const double k2 = k * k;
    const double a0 = 1.0 + k / q + k2;
    return {
        1.0 / a0,
        -2.0 / a0,
        1.0 / a0,
        2.0 * (k2 - 1.0) / a0,
        (1.0 - k / q + k2) / a0
    };
}

} // namespace

SpectralAndLoudnessReport SpectralWaveletAndMasteringEngine::analyzeSpectrumPitchAndItuLoudness(
    const float* leftSamples,
    const float* rightSamples,
    size_t frameCount,
    double sampleRateHz
) noexcept {
    SpectralAndLoudnessReport rep{};
    rep.logSpectrumBinsDbfs.fill(-120.0);
    rep.trackedPeakMagnitudesDbfs.fill(-120.0);

    if (leftSamples == nullptr || frameCount == 0) {
        return rep;
    }

    const double sr = clampNum(sampleRateHz, 16000.0, 192000.0);
    const float* rightPtr = (rightSamples != nullptr) ? rightSamples : leftSamples;

    // 1. ITU-R BS.1770-4 K 加权积分响度（LUFS）与 4x 多相立方 Hermite/Catmull-Rom 过采样真实峰值（True-Peak dBTP）
    const BiquadCoeffs kStage1 = makeItuStage1PreFilter(sr);
    const BiquadCoeffs kStage2 = makeItuStage2RlbHighpass(sr);
    BiquadState st1L{}, st2L{}, st1R{}, st2R{};

    double sumKWeightedEnergy = 0.0;
    double maxTruePeakLinear = 1.0e-12;
    std::array<double, 4> histL{};
    std::array<double, 4> histR{};

    for (size_t n = 0; n < frameCount; ++n) {
        const double xL = clampNum(static_cast<double>(leftSamples[n]), -8.0, 8.0);
        const double xR = clampNum(static_cast<double>(rightPtr[n]), -8.0, 8.0);

        const double kL = st2L.process(st1L.process(xL, kStage1), kStage2);
        const double kR = st2R.process(st1R.process(xR, kStage1), kStage2);
        sumKWeightedEnergy += (kL * kL + kR * kR);

        // 更新 4 抽头滑动历史并以 4x 相位（u = 0.0, 0.25, 0.50, 0.75）评估过采样真实包络峰值
        histL[0] = histL[1]; histL[1] = histL[2]; histL[2] = histL[3]; histL[3] = xL;
        histR[0] = histR[1]; histR[1] = histR[2]; histR[2] = histR[3]; histR[3] = xR;

        maxTruePeakLinear = std::max(maxTruePeakLinear, std::max(std::fabs(xL), std::fabs(xR)));
        if (n >= 3) {
            for (int ph = 1; ph <= 3; ++ph) {
                const double u = 0.25 * static_cast<double>(ph);
                auto interp4 = [u](const std::array<double, 4>& h) noexcept -> double {
                    const double c0 = h[1];
                    const double c1 = 0.5 * (h[2] - h[0]);
                    const double c2 = h[0] - 2.5 * h[1] + 2.0 * h[2] - 0.5 * h[3];
                    const double c3 = 0.5 * (h[3] - h[0]) + 1.5 * (h[1] - h[2]);
                    return ((c3 * u + c2) * u + c1) * u + c0;
                };
                maxTruePeakLinear = std::max(maxTruePeakLinear, std::fabs(interp4(histL)));
                maxTruePeakLinear = std::max(maxTruePeakLinear, std::fabs(interp4(histR)));
            }
        }
    }

    const double meanSquareStereo = sumKWeightedEnergy / static_cast<double>(frameCount);
    rep.integratedLoudnessLufs = (meanSquareStereo > 1.0e-14)
        ? clampNum(-0.691 + 10.0 * std::log10(meanSquareStereo), -70.0, 12.0)
        : -70.0;
    rep.truePeakDbtp = clampNum(20.0 * std::log10(maxTruePeakLinear), -96.0, 18.0);

    // 2. 1024 点四项 92dB Blackman-Harris 加窗 FFT + QIFFT 对数幅度抛物线峰值亚频箱插值
    constexpr size_t kFftSize = 1024;
    std::array<double, kFftSize> fftRe{};
    std::array<double, kFftSize> fftIm{};
    std::array<double, kFftSize> monoBuf{};

    const size_t copyCount = std::min(frameCount, kFftSize);
    double windowCoherentGain = 0.0;

    for (size_t i = 0; i < kFftSize; ++i) {
        const double mono = (i < copyCount)
            ? (0.5 * (static_cast<double>(leftSamples[i]) + static_cast<double>(rightPtr[i])))
            : 0.0;
        monoBuf[i] = mono;
        const double phase = (kTwoPi * static_cast<double>(i)) / static_cast<double>(kFftSize - 1);
        const double bhWin = 0.35875 - 0.48829 * std::cos(phase) + 0.14128 * std::cos(2.0 * phase) - 0.01168 * std::cos(3.0 * phase);
        windowCoherentGain += bhWin;
        fftRe[i] = mono * bhWin;
        fftIm[i] = 0.0;
    }

    inplaceRadix2Fft1024(fftRe, fftIm);

    constexpr size_t kHalfBins = kFftSize / 2;
    std::array<double, kHalfBins> magLin{};
    std::array<double, kHalfBins> magDb{};
    const double invWinNorm = 2.0 / std::max(1.0, windowCoherentGain);

    double weightedFreqSum = 0.0;
    double linearMagSum = 0.0;
    double logPowerSum = 0.0;
    double linearPowerSum = 0.0;
    const double binHz = sr / static_cast<double>(kFftSize);

    for (size_t k = 1; k < kHalfBins; ++k) {
        const double mag = std::sqrt(fftRe[k] * fftRe[k] + fftIm[k] * fftIm[k]) * invWinNorm;
        const double pwr = std::max(1.0e-18, mag * mag);
        magLin[k] = mag;
        magDb[k] = clampNum(20.0 * std::log10(std::max(1.0e-9, mag)), -120.0, 12.0);

        const double fHz = static_cast<double>(k) * binHz;
        weightedFreqSum += fHz * mag;
        linearMagSum += mag;
        logPowerSum += std::log(pwr);
        linearPowerSum += pwr;
    }
    magDb[0] = -120.0;

    rep.spectralCentroidHz = (linearMagSum > 1.0e-12) ? (weightedFreqSum / linearMagSum) : 0.0;
    const double geomMeanPwr = std::exp(logPowerSum / static_cast<double>(kHalfBins - 1));
    const double arithMeanPwr = linearPowerSum / static_cast<double>(kHalfBins - 1);
    rep.spectralFlatnessWiener = (arithMeanPwr > 1.0e-18) ? clampNum(geomMeanPwr / arithMeanPwr, 0.0, 1.0) : 0.0;

    // 映射 64 个对数频率显示频段（25 Hz .. 20 kHz）
    const double logMin = std::log(25.0);
    const double logMax = std::log(std::min(20000.0, 0.48 * sr));
    for (size_t b = 0; b < 64; ++b) {
        const double fLo = std::exp(logMin + (logMax - logMin) * (static_cast<double>(b) / 64.0));
        const double fHi = std::exp(logMin + (logMax - logMin) * (static_cast<double>(b + 1) / 64.0));
        const size_t kLo = std::max<size_t>(1, std::min(kHalfBins - 1, static_cast<size_t>(std::floor(fLo / binHz))));
        const size_t kHi = std::max<size_t>(kLo, std::min(kHalfBins - 1, static_cast<size_t>(std::ceil(fHi / binHz))));
        double peakBinDb = -120.0;
        for (size_t k = kLo; k <= kHi; ++k) {
            peakBinDb = std::max(peakBinDb, magDb[k]);
        }
        rep.logSpectrumBinsDbfs[b] = peakBinDb;
    }

    // QIFFT（Quadratic Interpolated FFT，Smith & Serra 1987）提取最强前 8 个分音峰值
    struct PeakCand {
        double freqHz;
        double db;
    };
    std::array<PeakCand, 64> candidates{};
    size_t candCount = 0;

    for (size_t k = 2; k + 2 < kHalfBins && candCount < 64; ++k) {
        if (magDb[k] > -85.0 && magDb[k] > magDb[k - 1] && magDb[k] >= magDb[k + 1]) {
            const double alpha = magDb[k - 1];
            const double beta = magDb[k];
            const double gamma = magDb[k + 1];
            const double denom = alpha - 2.0 * beta + gamma;
            const double pOffset = (std::fabs(denom) > 1.0e-9)
                ? clampNum(0.5 * (alpha - gamma) / denom, -0.5, 0.5)
                : 0.0;
            const double interpFreq = (static_cast<double>(k) + pOffset) * binHz;
            const double interpDb = beta - 0.25 * (alpha - gamma) * pOffset;
            candidates[candCount++] = { interpFreq, interpDb };
        }
    }

    std::sort(candidates.begin(), candidates.begin() + candCount, [](const PeakCand& a, const PeakCand& b) {
        return a.db > b.db;
    });
    const size_t keepPeaks = std::min<size_t>(8, candCount);
    for (size_t p = 0; p < keepPeaks; ++p) {
        rep.trackedPeakFrequenciesHz[p] = candidates[p].freqHz;
        rep.trackedPeakMagnitudesDbfs[p] = candidates[p].db;
    }

    // 按频率升序重排已捕获的前 keepPeaks 个有效分音以符合泛音列顺序
    if (keepPeaks > 1) {
        std::sort(candidates.begin(), candidates.begin() + keepPeaks, [](const PeakCand& a, const PeakCand& b) {
            return a.freqHz < b.freqHz;
        });
        for (size_t p = 0; p < keepPeaks; ++p) {
            rep.trackedPeakFrequenciesHz[p] = candidates[p].freqHz;
            rep.trackedPeakMagnitudesDbfs[p] = candidates[p].db;
        }
    }

    // 3. de Cheveigné & Kawahara (JASA 2002) YIN 累积均值归一化差分亚音分音高检测（搜索窗 45 Hz .. 2400 Hz）
    const size_t yinWindow = std::min<size_t>(512, copyCount / 2);
    const size_t minTau = std::max<size_t>(4, static_cast<size_t>(std::floor(sr / 2400.0)));
    const size_t maxTau = std::min<size_t>(511, static_cast<size_t>(std::ceil(sr / 45.0)));

    if (yinWindow >= 32 && maxTau > minTau + 2 && copyCount > maxTau + yinWindow) {
        std::array<double, 512> cmndf{};
        cmndf[0] = 1.0;
        double runningSum = 0.0;

        for (size_t tau = 1; tau <= maxTau; ++tau) {
            double diff = 0.0;
            for (size_t j = 0; j < yinWindow; ++j) {
                const double d = monoBuf[j] - monoBuf[j + tau];
                diff += d * d;
            }
            runningSum += diff;
            cmndf[tau] = (runningSum > 1.0e-15)
                ? (diff * static_cast<double>(tau) / runningSum)
                : 1.0;
        }

        // 绝对阈值法（threshold = 0.12）寻找首个深谷防止八度倍频误判
        size_t bestTau = 0;
        double bestVal = 1.0;
        for (size_t tau = minTau; tau < maxTau; ++tau) {
            if (cmndf[tau] < 0.12) {
                while (tau + 1 < maxTau && cmndf[tau + 1] < cmndf[tau]) {
                    ++tau;
                }
                bestTau = tau;
                bestVal = cmndf[tau];
                break;
            }
            if (cmndf[tau] < bestVal) {
                bestVal = cmndf[tau];
                bestTau = tau;
            }
        }

        if (bestTau >= minTau && bestTau + 1 <= maxTau && bestVal < 0.45) {
            const double y0 = cmndf[bestTau - 1];
            const double y1 = cmndf[bestTau];
            const double y2 = cmndf[bestTau + 1];
            const double denom = y0 - 2.0 * y1 + y2;
            const double shift = (std::fabs(denom) > 1.0e-12) ? clampNum(0.5 * (y0 - y2) / denom, -0.5, 0.5) : 0.0;
            const double exactTau = static_cast<double>(bestTau) + shift;
            rep.yinEstimatedPitchHz = sr / std::max(1.0, exactTau);
            rep.yinAperiodicityRatio = clampNum(bestVal, 0.0, 1.0);
        }
    }

    return rep;
}

MorletWaveletScalogramReport SpectralWaveletAndMasteringEngine::computeMorletTransientScalogram(
    const float* monoSamples,
    size_t frameCount,
    double sampleRateHz
) noexcept {
    MorletWaveletScalogramReport rep{};
    rep.scalogramMagnitudeDb.fill(-60.0);

    const double sr = clampNum(sampleRateHz, 16000.0, 96000.0);
    // 构建从 80 Hz 到 11200 Hz 的 24 个对数中心频率母小波
    const double fMin = 80.0;
    const double fMax = std::min(11200.0, 0.42 * sr);
    for (size_t b = 0; b < 24; ++b) {
        const double frac = static_cast<double>(b) / 23.0;
        rep.bandCenterFrequenciesHz[b] = fMin * std::pow(fMax / fMin, frac);
    }

    if (monoSamples == nullptr || frameCount < 16) {
        return rep;
    }

    const size_t usableFrames = std::min<size_t>(frameCount, 4096);
    constexpr double kMorletCyclesOmega0 = 5.5; // Morlet 中心振荡波数（平衡高频瞬态时间分辨率与低频音高分辨率）
    double globalMaxMag = 1.0e-12;
    std::array<double, 384> rawMag{};

    for (size_t b = 0; b < 24; ++b) {
        const double fc = rep.bandCenterFrequenciesHz[b];
        // 高斯包络标准差 sigma_t = omega_0 / (2 * pi * fc)
        const double sigmaSec = kMorletCyclesOmega0 / (kTwoPi * fc);
        const int halfRadiusSamples = std::max(4, std::min(192, static_cast<int>(std::ceil(2.6 * sigmaSec * sr))));
        const double invTwoSigmaSq = 1.0 / std::max(1.0e-12, 2.0 * sigmaSec * sigmaSec);

        double bandPeakMag = 0.0;
        double bandPeakMs = 0.0;

        for (size_t slice = 0; slice < 16; ++slice) {
            const int centerIdx = static_cast<int>((slice * (usableFrames - 1)) / 15);
            double sumRe = 0.0;
            double sumIm = 0.0;
            double winNorm = 0.0;

            const int nStart = std::max(0, centerIdx - halfRadiusSamples);
            const int nEnd = std::min(static_cast<int>(usableFrames) - 1, centerIdx + halfRadiusSamples);

            for (int n = nStart; n <= nEnd; ++n) {
                const double dtSec = static_cast<double>(n - centerIdx) / sr;
                const double gauss = std::exp(-(dtSec * dtSec) * invTwoSigmaSq);
                const double phase = kTwoPi * fc * dtSec;
                const double x = static_cast<double>(monoSamples[static_cast<size_t>(n)]);
                sumRe += x * gauss * std::cos(phase);
                sumIm -= x * gauss * std::sin(phase);
                winNorm += gauss;
            }

            const double mag = std::sqrt(sumRe * sumRe + sumIm * sumIm) / std::max(1.0e-6, winNorm);
            rawMag[b * 16 + slice] = mag;
            globalMaxMag = std::max(globalMaxMag, mag);

            if (mag > bandPeakMag) {
                bandPeakMag = mag;
                bandPeakMs = (static_cast<double>(centerIdx) / sr) * 1000.0;
            }
        }

        rep.bandPeakArrivalTimeMs[b] = bandPeakMs;
    }

    // 弯曲波色散超前时间：低频带（索引 3 ~ 160 Hz）峰值时刻减去高频带（索引 21 ~ 8000 Hz）峰值时刻
    rep.dispersivePrecursorLeadMs = rep.bandPeakArrivalTimeMs[3] - rep.bandPeakArrivalTimeMs[21];

    for (size_t idx = 0; idx < 384; ++idx) {
        rep.scalogramMagnitudeDb[idx] = clampNum(
            20.0 * std::log10(std::max(1.0e-9, rawMag[idx]) / globalMaxMag),
            -60.0,
            0.0
        );
    }

    return rep;
}

LinkwitzRileyMasteringReport SpectralWaveletAndMasteringEngine::processAndAuditLr4MultibandStage(
    float* inOutLeft,
    float* inOutRight,
    size_t frameCount,
    double lowCrossHz,
    double midCrossHz,
    double highCrossHz,
    double ceilingDbfs,
    double sampleRateHz
) noexcept {
    LinkwitzRileyMasteringReport rep{};

    const double sr = clampNum(sampleRateHz, 24000.0, 96000.0);
    const double f1 = clampNum(lowCrossHz, 40.0, 400.0);
    const double f2 = clampNum(midCrossHz, f1 + 120.0, 3200.0);
    const double f3 = clampNum(highCrossHz, f2 + 400.0, 0.42 * sr);
    rep.crossoverFrequenciesHz = { f1, f2, f3 };

    // 构建树状全通相位对齐四段 LR4 分频系数：
    // 先在 f2 处分为低半树（Sub + LowMid）和高半树（Presence + Air）：
    //   - 低半树由 f1 分为 Sub (LP_f1^2) 与 LowMid (HP_f1^2)，同时高半树必须串接 f1 的互补全通 AP_f1 以对齐群延迟；
    //   - 高半树由 f3 分为 Presence (LP_f3^2) 与 Air (HP_f3^2)，同时低半树必须串接 f3 的互补全通 AP_f3 以对齐群延迟！
    // 如此：H_total(z) = [LP_f2^2 * AP_f3 * (LP_f1^2 + HP_f1^2)] + [HP_f2^2 * AP_f1 * (LP_f3^2 + HP_f3^2)]
    //                 = LP_f2^2 * AP_f3 * AP_f1 + HP_f2^2 * AP_f1 * AP_f3
    //                 = AP_f1 * AP_f3 * (LP_f2^2 + HP_f2^2) = AP_f1 * AP_f2 * AP_f3 -> 全频带严格单位增益纯全通（理论纹波 0.0000 dB）！
    const BiquadCoeffs bwLp1 = makeButterworth2Lowpass(f1, sr);
    const BiquadCoeffs bwHp1 = makeButterworth2Highpass(f1, sr);
    const BiquadCoeffs ap1   = makeLr4ComplementaryAllpass(f1, sr);

    const BiquadCoeffs bwLp2 = makeButterworth2Lowpass(f2, sr);
    const BiquadCoeffs bwHp2 = makeButterworth2Highpass(f2, sr);

    const BiquadCoeffs bwLp3 = makeButterworth2Lowpass(f3, sr);
    const BiquadCoeffs bwHp3 = makeButterworth2Highpass(f3, sr);
    const BiquadCoeffs ap3   = makeLr4ComplementaryAllpass(f3, sr);

    // 1. 解析验证 64 个对数频点（20 Hz .. 20 kHz）上的四段相干复数求和幅度响应纹波
    double maxRippleAbsDb = 0.0;
    for (size_t k = 0; k < 64; ++k) {
        const double freq = 20.0 * std::pow(1000.0, static_cast<double>(k) / 63.0);
        if (freq >= 0.48 * sr) {
            rep.summedMagnitudeResponseDb[k] = 0.0;
            continue;
        }
        const double w = kTwoPi * freq / sr;

        const auto hLp1 = bwLp1.transferAtOmega(w) * bwLp1.transferAtOmega(w);
        const auto hHp1 = bwHp1.transferAtOmega(w) * bwHp1.transferAtOmega(w);
        const auto hAp1 = ap1.transferAtOmega(w);

        const auto hLp2 = bwLp2.transferAtOmega(w) * bwLp2.transferAtOmega(w);
        const auto hHp2 = bwHp2.transferAtOmega(w) * bwHp2.transferAtOmega(w);

        const auto hLp3 = bwLp3.transferAtOmega(w) * bwLp3.transferAtOmega(w);
        const auto hHp3 = bwHp3.transferAtOmega(w) * bwHp3.transferAtOmega(w);
        const auto hAp3 = ap3.transferAtOmega(w);

        const auto lowBranch = hLp2 * hAp3;
        const auto highBranch = hHp2 * hAp1;

        const auto band0 = lowBranch * hLp1;
        const auto band1 = lowBranch * hHp1;
        const auto band2 = highBranch * hLp3;
        const auto band3 = highBranch * hHp3;

        const auto totalH = band0 + band1 + band2 + band3;
        const double db = 20.0 * std::log10(std::max(1.0e-9, std::abs(totalH)));
        rep.summedMagnitudeResponseDb[k] = db;
        maxRippleAbsDb = std::max(maxRippleAbsDb, std::fabs(db));
    }
    rep.flatSumMaxRippleDb = maxRippleAbsDb;

    if (inOutLeft == nullptr || inOutRight == nullptr || frameCount == 0) {
        return rep;
    }

    // 2. 时域四段动态处理 + < f1 椭圆低频单声道化（Elliptical Mono-Maker）+ 砖墙安全限幅
    BiquadState lp2La{}, lp2Lb{}, ap3L{}, lp1La{}, lp1Lb{}, hp1La{}, hp1Lb{};
    BiquadState hp2La{}, hp2Lb{}, ap1L{}, lp3La{}, lp3Lb{}, hp3La{}, hp3Lb{};

    BiquadState lp2Ra{}, lp2Rb{}, ap3R{}, lp1Ra{}, lp1Rb{}, hp1Ra{}, hp1Rb{};
    BiquadState hp2Ra{}, hp2Rb{}, ap1R{}, lp3Ra{}, lp3Rb{}, hp3Ra{}, hp3Rb{};

    std::array<double, 4> envSq = { 0.0, 0.0, 0.0, 0.0 };
    std::array<double, 4> gainRedAccDb = { 0.0, 0.0, 0.0, 0.0 };
    const std::array<double, 4> threshLin = { 0.35, 0.40, 0.38, 0.32 };
    const std::array<double, 4> compRatioSlope = { 0.50, 0.42, 0.45, 0.55 }; // (1 - 1/ratio)

    const double envAlpha = std::exp(-1.0 / (0.012 * sr));
    const double ceilingLin = std::pow(10.0, clampNum(ceilingDbfs, -18.0, 0.0) / 20.0);
    double limiterGain = 1.0;
    const double limRelease = std::exp(-1.0 / (0.035 * sr));

    double subLRSum = 0.0, subLLSum = 0.0, subRRSum = 0.0;
    double peakPostLimiter = 1.0e-12;

    for (size_t n = 0; n < frameCount; ++n) {
        const double xL = clampNum(static_cast<double>(inOutLeft[n]), -4.0, 4.0);
        const double xR = clampNum(static_cast<double>(inOutRight[n]), -4.0, 4.0);

        const double lowTreeL = ap3L.process(lp2Lb.process(lp2La.process(xL, bwLp2), bwLp2), ap3);
        const double highTreeL = ap1L.process(hp2Lb.process(hp2La.process(xL, bwHp2), bwHp2), ap1);

        const double lowTreeR = ap3R.process(lp2Rb.process(lp2Ra.process(xR, bwLp2), bwLp2), ap3);
        const double highTreeR = ap1R.process(hp2Rb.process(hp2Ra.process(xR, bwHp2), bwHp2), ap1);

        std::array<double, 4> bL = {
            lp1Lb.process(lp1La.process(lowTreeL, bwLp1), bwLp1),
            hp1Lb.process(hp1La.process(lowTreeL, bwHp1), bwHp1),
            lp3Lb.process(lp3La.process(highTreeL, bwLp3), bwLp3),
            hp3Lb.process(hp3La.process(highTreeL, bwHp3), bwHp3)
        };
        std::array<double, 4> bR = {
            lp1Rb.process(lp1Ra.process(lowTreeR, bwLp1), bwLp1),
            hp1Rb.process(hp1Ra.process(lowTreeR, bwHp1), bwHp1),
            lp3Rb.process(lp3Ra.process(highTreeR, bwLp3), bwLp3),
            hp3Rb.process(hp3Ra.process(highTreeR, bwHp3), bwHp3)
        };

        // 椭圆单声道化：将 Sub-Bass 频段的 Side 差信号衰减 88%，保留全部 Mid 能量
        const double subMid = 0.5 * (bL[0] + bR[0]);
        const double subSide = 0.12 * 0.5 * (bL[0] - bR[0]);
        bL[0] = subMid + subSide;
        bR[0] = subMid - subSide;

        subLRSum += bL[0] * bR[0];
        subLLSum += bL[0] * bL[0];
        subRRSum += bR[0] * bR[0];

        double sumL = 0.0;
        double sumR = 0.0;
        for (size_t b = 0; b < 4; ++b) {
            const double instPwr = 0.5 * (bL[b] * bL[b] + bR[b] * bR[b]);
            envSq[b] = envAlpha * envSq[b] + (1.0 - envAlpha) * instPwr;
            const double rms = std::sqrt(std::max(1.0e-14, envSq[b]));

            double gain = 1.0;
            if (rms > threshLin[b]) {
                const double overRatio = rms / threshLin[b];
                gain = std::pow(overRatio, -compRatioSlope[b]);
                gainRedAccDb[b] += 20.0 * std::log10(gain);
            }
            sumL += bL[b] * gain;
            sumR += bR[b] * gain;
        }

        // 瞬时攻击平滑释放砖墙限幅器（严格保证峰值 <= ceilingLin）
        const double framePeak = std::max(std::fabs(sumL), std::fabs(sumR));
        const double neededGain = (framePeak > ceilingLin) ? (ceilingLin / framePeak) : 1.0;
        if (neededGain < limiterGain) {
            limiterGain = neededGain;
        } else {
            limiterGain = limRelease * limiterGain + (1.0 - limRelease) * neededGain;
            limiterGain = std::min(limiterGain, neededGain);
        }

        const double outL = clampNum(sumL * limiterGain, -ceilingLin, ceilingLin);
        const double outR = clampNum(sumR * limiterGain, -ceilingLin, ceilingLin);
        peakPostLimiter = std::max(peakPostLimiter, std::max(std::fabs(outL), std::fabs(outR)));

        inOutLeft[n] = static_cast<float>(outL);
        inOutRight[n] = static_cast<float>(outR);
    }

    for (size_t b = 0; b < 4; ++b) {
        rep.bandGainReductionDb[b] = gainRedAccDb[b] / static_cast<double>(frameCount);
    }
    const double corrDenom = std::sqrt(std::max(1.0e-18, subLLSum * subRRSum));
    rep.subBassStereoCorrelation = (corrDenom > 1.0e-12) ? clampNum(subLRSum / corrDenom, -1.0, 1.0) : 1.0;
    rep.postLimiterPeakDbfs = 20.0 * std::log10(std::max(1.0e-9, peakPostLimiter));

    return rep;
}

} // namespace chamber
} // namespace polybox
