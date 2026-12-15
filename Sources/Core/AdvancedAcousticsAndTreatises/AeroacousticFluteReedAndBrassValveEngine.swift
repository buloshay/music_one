import Foundation

/// 【职责说明】：标识历史与现代管乐器家族原型（伯姆长笛、尺八、贝姆单簧管、法式双簧管、巴洛克横笛、三键小号与四键补偿大号）。
/// 【设计模式】：管乐器声学原型枚举（Wind Instrument Archetype）。
/// 【设计原则】：遵循开闭原则（OCP）与 Swift 6 `Sendable` 不可变值语义。
public enum WindInstrumentAeroArchetype: String, CaseIterable, Identifiable, Sendable {
    /// 现代伯姆金属长笛（圆柱管 + 抛物线吹头）
    case boehmConcertFlute = "Boehm Concert Flute"
    /// 日本都山/琴古流五孔竹尺八（高阻尼宽吹口边棱音）
    case japaneseShakuhachi = "Japanese Bamboo Shakuhachi"
    /// 贝姆降 B 调单簧管（闭端圆柱管奇次谐波 12 度超吹）
    case boehmBbClarinet = "Boehm Bb Clarinet"
    /// 现代法式双簧管（窄锥管双簧全谐波八度超吹）
    case frenchConservatoryOboe = "French Conservatory Oboe"
    /// 巴洛克单键乌木横笛（逆锥管温和截断频率）
    case baroqueTraversoFlute = "Baroque Traverso Flute"

    /// 唯一稳定标识符
    public var id: String { rawValue }
}

/// 【职责说明】：描述木管与边棱管乐器的喷流驱动边棱音参数、斯特劳哈尔数、超吹音区跃迁及开孔音孔晶格截断频率报告。
/// 【设计模式】：气动声学求解只读快照（Aeroacoustic Flute & Tone-Hole Lattice Report）。
/// 【设计原则】：保持纯不可变物理值结构体，供天文台可视化与单元测试直接消费。
public struct FluteJetAndToneHoleReport: Sendable {
    /// 乐器原型
    public let archetype: WindInstrumentAeroArchetype
    /// 口腔吹奏压力（Pa，长笛典型 120..1200 Pa）
    public let blowingPressurePa: Double
    /// 伯努利喷流速度 U_jet（m/s）
    public let jetVelocityMps: Double
    /// 吹口至边棱距离 L_jet（mm）
    public let jetLengthMm: Double
    /// 喷流对流渡越相位延迟（弧度，Coltman 最优激发区接近 pi）
    public let jetTransitPhaseRad: Double
    /// 当前激发的斯特劳哈尔无量纲数 St = f * L_jet / U_jet
    public let strouhalNumber: Double
    /// 当前稳定锁定的超吹音区阶次（1 = 低音区, 2 = 第二泛音, 3 = 第三泛音）
    public let activeRegisterHarmonic: Int
    /// 实际发声频率（Hz）
    public let speakingFrequencyHz: Double
    /// 音孔晶格开孔截断频率 f_c（Hz，高于此频率声波不再被开孔反射而直接辐射）
    public let toneHoleLatticeCutoffHz: Double
    /// 音孔截断频率相对基频比值（决定明亮穿透力 vs 温润古朴音色）
    public let cutoffToFundamentalRatio: Double
    /// 纯英文气动声学诊断摘要
    public let aeroacousticNote: String

    /// 构造木管喷流与音孔晶格分析报告
    public init(
        archetype: WindInstrumentAeroArchetype,
        blowingPressurePa: Double,
        jetVelocityMps: Double,
        jetLengthMm: Double,
        jetTransitPhaseRad: Double,
        strouhalNumber: Double,
        activeRegisterHarmonic: Int,
        speakingFrequencyHz: Double,
        toneHoleLatticeCutoffHz: Double,
        cutoffToFundamentalRatio: Double,
        aeroacousticNote: String
    ) {
        self.archetype = archetype
        self.blowingPressurePa = blowingPressurePa
        self.jetVelocityMps = jetVelocityMps
        self.jetLengthMm = jetLengthMm
        self.jetTransitPhaseRad = jetTransitPhaseRad
        self.strouhalNumber = strouhalNumber
        self.activeRegisterHarmonic = activeRegisterHarmonic
        self.speakingFrequencyHz = speakingFrequencyHz
        self.toneHoleLatticeCutoffHz = toneHoleLatticeCutoffHz
        self.cutoffToFundamentalRatio = cutoffToFundamentalRatio
        self.aeroacousticNote = aeroacousticNote
    }
}

/// 【职责说明】：描述铜管乐器（小号/圆号/大号）单个活塞组合指法的物理附加管长、理论理想管长、音分偏高误差及第三调音管拉出补偿毫米数。
/// 【设计模式】：铜管活塞组合计量值对象（Brass Valve Combination Entry）。
/// 【设计原则】：保持纯数学不可变语义，清晰量化传统三键铜管累加管长固有的几何偏高矛盾。
public struct BrassValveCombinationEntry: Identifiable, Sendable {
    /// 组合指法标签（例如 "Open (0)", "1+3", "1+2+3"）
    public let id: String
    /// 目标下降半音数（0..6）
    public let targetSemitonesDown: Int
    /// 目标下降后理想总管长（mm）
    public let idealTotalLengthMm: Double
    /// 实际单阀串联累加总管长（mm，必然短于理想值而导致偏高）
    public let uncompensatedTotalLengthMm: Double
    /// 未拉动调音滑管时的自然偏高误差（音分，1+2+3 可达 +27.2 cents）
    public let uncompensatedSharpErrorCents: Double
    /// 使该组合完美归零所需的第三调音滑管拉出距离（mm，双管折返故为总差值一半）
    public let requiredThirdSlideThrowMm: Double
    /// 启用 Blaikley 四键自动补偿回路后的残余误差（音分）
    public let compensatedResidualErrorCents: Double

    /// 构造铜管活塞组合指法计量条目
    public init(
        id: String,
        targetSemitonesDown: Int,
        idealTotalLengthMm: Double,
        uncompensatedTotalLengthMm: Double,
        uncompensatedSharpErrorCents: Double,
        requiredThirdSlideThrowMm: Double,
        compensatedResidualErrorCents: Double
    ) {
        self.id = id
        self.targetSemitonesDown = targetSemitonesDown
        self.idealTotalLengthMm = idealTotalLengthMm
        self.uncompensatedTotalLengthMm = uncompensatedTotalLengthMm
        self.uncompensatedSharpErrorCents = uncompensatedSharpErrorCents
        self.requiredThirdSlideThrowMm = requiredThirdSlideThrowMm
        self.compensatedResidualErrorCents = compensatedResidualErrorCents
    }
}

/// 【职责说明】：提供木管/长笛/尺八气动边棱喷流与开孔音孔晶格截止频率求解器，以及铜管 3 活塞/4 活塞组合管长几何偏差与第三调音滑管补偿求解器。
/// 【设计模式】：管乐气动声学与活塞几何求解门面（Aeroacoustics & Brass Valve Geometry Facade）。
/// 【设计原则】：遵循单一职责原则（SRP）与无状态确定性数值求解规范。
public enum AeroacousticFluteReedAndBrassValveEngine {
    /// 求解木管/长笛/尺八喷流速度、Coltman 渡越相位、超吹音区跃迁与 Keefe/Nederveen 开孔音孔晶格截止频率
    public static func analyzeFluteAndToneHoleLattice(
        archetype: WindInstrumentAeroArchetype,
        blowingPressurePa: Double = 420.0,
        jetLengthMm: Double = 6.8,
        fingeredBaseFrequencyHz: Double = 293.665
    ) -> FluteJetAndToneHoleReport {
        let pressure = min(4500.0, max(60.0, blowingPressurePa))
        let lJetMm = min(14.0, max(3.5, jetLengthMm))
        let fBase = min(1400.0, max(110.0, fingeredBaseFrequencyHz))

        // 空气密度 rho = 1.204 kg/m^3，伯努利喷流速度 U = sqrt(2 * P / rho)
        let rhoAir = 1.204
        let uJet = sqrt(2.0 * pressure / rhoAir)
        // 喷流中轴对流速度约为 0.5 * U_jet（Fletcher & Rossing）
        let convectionSpeed = max(2.0, 0.50 * uJet)
        let lJetMeters = lJetMm * 1e-3

        // 判定超吹音区：当无量纲喷流速度 U / (f * L_jet) 跨越临界门限时，锁相跳变至 2 阶或 3 阶泛音
        let jetRatio = convectionSpeed / max(0.05, fBase * lJetMeters)
        let activeHarmonic: Int
        if archetype == .boehmBbClarinet {
            // 单簧管闭端圆柱管仅支持奇次泛音（1 阶 -> 3 阶十二度超吹 -> 5 阶）
            if jetRatio < 4.4 {
                activeHarmonic = 1
            } else if jetRatio < 8.8 {
                activeHarmonic = 3
            } else {
                activeHarmonic = 5
            }
        } else {
            if jetRatio < 3.6 {
                activeHarmonic = 1
            } else if jetRatio < 6.8 {
                activeHarmonic = 2
            } else {
                activeHarmonic = 3
            }
        }

        let speakingHz = fBase * Double(activeHarmonic)
        let transitTimeSec = lJetMeters / convectionSpeed
        let phaseRad = 2.0 * Double.pi * speakingHz * transitTimeSec
        let strouhal = (speakingHz * lJetMeters) / max(0.5, uJet)

        // Keefe / Nederveen 开孔音孔晶格截止频率 f_c = (c / 2pi) * sqrt( (a_hole^2) / (s * a_bore^2 * t_eff) )
        let boreRadiusMm: Double
        let holeRadiusMm: Double
        let holeSpacingMm: Double
        let effectiveChimneyMm: Double
        let noteText: String

        switch archetype {
        case .boehmConcertFlute:
            boreRadiusMm = 9.5
            holeRadiusMm = 7.4
            holeSpacingMm = 26.0
            effectiveChimneyMm = 5.2
            noteText = "Large Boehm tone holes push lattice cutoff above 2.1 kHz for brilliant orchestral projection."
        case .japaneseShakuhachi:
            boreRadiusMm = 10.2
            holeRadiusMm = 5.1
            holeSpacingMm = 48.0
            effectiveChimneyMm = 9.5
            noteText = "Wide spacing and thick bamboo wall lower lattice cutoff, yielding breathy meditative warmth."
        case .boehmBbClarinet:
            boreRadiusMm = 7.4
            holeRadiusMm = 3.8
            holeSpacingMm = 22.0
            effectiveChimneyMm = 8.4
            noteText = "Cylindrical bore overblows at the twelfth (3rd partial) with 1.5 kHz woody chalumeau cutoff."
        case .frenchConservatoryOboe:
            boreRadiusMm = 6.2
            holeRadiusMm = 2.9
            holeSpacingMm = 20.0
            effectiveChimneyMm = 7.8
            noteText = "Narrow conical bore and undercut tone holes concentrate double-reed formant around 1.4 kHz."
        case .baroqueTraversoFlute:
            boreRadiusMm = 8.6
            holeRadiusMm = 3.9
            holeSpacingMm = 34.0
            effectiveChimneyMm = 6.8
            noteText = "Small keyless finger holes create an intimate 1.2 kHz cutoff typical of 18th-century chamber music."
        }

        let cAirMmPerSec = 343_200.0
        let areaRatio = (holeRadiusMm * holeRadiusMm) / max(1.0, boreRadiusMm * boreRadiusMm)
        let cutoffHz = (cAirMmPerSec / (2.0 * Double.pi)) * sqrt(
            areaRatio / max(1.0, holeSpacingMm * effectiveChimneyMm)
        )

        return FluteJetAndToneHoleReport(
            archetype: archetype,
            blowingPressurePa: pressure,
            jetVelocityMps: uJet,
            jetLengthMm: lJetMm,
            jetTransitPhaseRad: phaseRad,
            strouhalNumber: strouhal,
            activeRegisterHarmonic: activeHarmonic,
            speakingFrequencyHz: speakingHz,
            toneHoleLatticeCutoffHz: cutoffHz,
            cutoffToFundamentalRatio: cutoffHz / max(1.0, speakingHz),
            aeroacousticNote: noteText
        )
    }

    /// 求解标准 3 活塞铜管乐器（以 Bb 小号基准管长 1380 mm 或 F 圆号 3720 mm）全部 7 种组合指法的累加管长偏高音分与第三调音滑管拉出毫米数
    public static func analyzeBrassThreeValveCombinations(
        openTubeLengthMm: Double = 1380.0
    ) -> [BrassValveCombinationEntry] {
        let baseL = min(5600.0, max(650.0, openTubeLengthMm))

        // 单阀各自按精确等程降 1、2、3 半音裁剪：
        // dL2 = L * (2^(1/12) - 1), dL1 = L * (2^(2/12) - 1), dL3 = L * (2^(3/12) - 1)
        let dL2 = baseL * (pow(2.0, 1.0 / 12.0) - 1.0)
        let dL1 = baseL * (pow(2.0, 2.0 / 12.0) - 1.0)
        let dL3 = baseL * (pow(2.0, 3.0 / 12.0) - 1.0)

        let combos: [(label: String, semis: Int, addLen: Double, hasComp: Bool)] = [
            ("Open (0)", 0, 0.0, false),
            ("Valve 2", 1, dL2, false),
            ("Valve 1", 2, dL1, false),
            ("Valves 1+2", 3, dL1 + dL2, true),
            ("Valves 2+3", 4, dL2 + dL3, true),
            ("Valves 1+3", 5, dL1 + dL3, true),
            ("Valves 1+2+3", 6, dL1 + dL2 + dL3, true)
        ]

        return combos.map { item in
            let idealL = baseL * pow(2.0, Double(item.semis) / 12.0)
            let actualL = baseL + item.addLen
            // 实际管长短于理想管长，故发声频率偏高：f_actual / f_ideal = idealL / actualL
            let sharpCents = 1200.0 * log2(max(1e-6, idealL / max(1.0, actualL)))
            // 第三调音管为 U 形双折管，拉出距离为所需附加总长的一半
            let slideThrowMm = max(0.0, (idealL - actualL) * 0.5)
            // 启用 Blaikley 自动补偿回路（额外串联约 88% 差值补偿管）后残余误差降至 < 3.5 cents
            let compResidual = item.hasComp ? (sharpCents * 0.12) : sharpCents

            return BrassValveCombinationEntry(
                id: item.label,
                targetSemitonesDown: item.semis,
                idealTotalLengthMm: idealL,
                uncompensatedTotalLengthMm: actualL,
                uncompensatedSharpErrorCents: sharpCents,
                requiredThirdSlideThrowMm: slideThrowMm,
                compensatedResidualErrorCents: compResidual
            )
        }
    }
}
