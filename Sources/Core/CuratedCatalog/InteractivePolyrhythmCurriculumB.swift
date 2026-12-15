import Foundation

/// 【职责说明】：承载第 19 ~ 36 节空间共鸣箱/水琴窟声学、同心复合拍相位与行星/欧几里得异形齿轮故障诊断课程，并提供统一 36 课权威题库 `InteractiveHorologyCurriculum`。
/// 【设计模式】：静态可执行教学题库分区 II 与不可变注册表（Curriculum Partition B & Master Registry）。
/// 【设计原则】：遵循单一职责原则（SRP）与开闭原则（OCP），支持自动化双向物理回归校验（确保全部 36 课故障态必败、参考修复态 100% 通过）。
public enum InteractivePolyrhythmCurriculumB {
    /// 第四章（Lessons 19 ~ 24）：水琴窟气泡混入与 8x8 FDN 共鸣箱 Schroeder C80 / RT60 明晰度修复
    public static let chapterFourChamberLessons: [InteractiveHorologyLesson] = [
        InteractiveHorologyLesson(
            id: "lesson-19-cavern-washout-c80-clarity-rescue", number: 19, chapter: .chamberSuikinkutsuAcoustics, tier: 2,
            title: "Rescuing Fast Kotekan Clarity from Cavern Reverb Washout",
            symptom: "126 BPM Balinese Gong Kebyar interlocking notes blur into an unintelligible wash of late reverberant mud.",
            physicsBrief: "Maxing out both Soundbox Cavity (0.99) and Chamber Wet Mix (0.98) collapses early-to-late energy ratio C80; brisk interlocking rhythms require moderate chamber size and balanced dry attack.",
            directive: "Reduce Soundbox Cavity into [0.35, 0.65] and pull Chamber Wet Mix down into [0.22, 0.42] so effective C80 clarity rises above +4.0 dB.",
            baseMechanismID: "horology-17-ubud-kebyar-kotekan",
            brokenOverrides: [.soundboxFDNSize: 0.99, .soundboxFDNWetMix: 0.98],
            referenceRepair: [.soundboxFDNSize: 0.56, .soundboxFDNWetMix: 0.34],
            constraints: [
                .schroederClarityC80AtLeast(minC80Db: 4.0, label: "Raise Effective Schroeder Clarity C80 >= +4.0 dB"),
                .parameterInWindow(address: .soundboxFDNWetMix, minVal: 0.20, maxVal: 0.44, label: "Balance Direct-to-Reverb Wet Mix [0.20, 0.44]")
            ]
        ),
        InteractiveHorologyLesson(
            id: "lesson-20-dry-suikinkutsu-drought-awakening", number: 20, chapter: .chamberSuikinkutsuAcoustics, tier: 1,
            title: "Re-Flooding a Dry Kyoto Suikinkutsu Earthen Jar",
            symptom: "Arashiyama Bamboo Cistern sounds bone-dry with zero upward-chirping water droplets and cramped pocket-case reflections.",
            physicsBrief: "A buried Shigaraki suikinkutsu relies on Suikinkutsu Drip >= 0.55 to excite Minnaert upward bubble chirps and a medium-large Helmholtz jar cavity [0.58, 0.80].",
            directive: "Open Suikinkutsu Drip into [0.60, 0.85] and expand Soundbox Cavity into [0.58, 0.80] with Wet Mix in [0.42, 0.60].",
            baseMechanismID: "horology-09-arashiyama-bamboo-cistern",
            brokenOverrides: [.suikinkutsuBubbleMix: 0.00, .soundboxFDNSize: 0.07, .soundboxFDNWetMix: 0.04],
            referenceRepair: [.suikinkutsuBubbleMix: 0.74, .soundboxFDNSize: 0.68, .soundboxFDNWetMix: 0.50],
            constraints: [
                .parameterInWindow(address: .suikinkutsuBubbleMix, minVal: 0.60, maxVal: 0.85, label: "Activate Suikinkutsu Minnaert Drip [0.60, 0.85]"),
                .parameterInWindow(address: .soundboxFDNSize, minVal: 0.58, maxVal: 0.80, label: "Size Buried Shigaraki Jar Cavity [0.58, 0.80]"),
                .parameterInWindow(address: .soundboxFDNWetMix, minVal: 0.42, maxVal: 0.60, label: "Restore Cistern Acoustic Wet Mix [0.42, 0.60]")
            ]
        ),
        InteractiveHorologyLesson(
            id: "lesson-21-pocket-watch-brass-enclosure-sizing", number: 21, chapter: .chamberSuikinkutsuAcoustics, tier: 2,
            title: "Pocket-Repeater Guilloche Brass Case RT60 Sizing",
            symptom: "Neuchatel pocket repeater echoes like a subterranean cathedral instead of an intimate palm-sized guilloche brass watch case.",
            physicsBrief: "Miniature horological enclosures exhibit rapid Schroeder RT60 decay (< 0.95 s) and zero water-bubble noise.",
            directive: "Shrink Soundbox Cavity into [0.10, 0.24] so Schroeder RT60 drops below 0.95 s, and mute Suikinkutsu Drip <= 0.05.",
            baseMechanismID: "horology-03-neuchatel-guilloche-trio",
            brokenOverrides: [.soundboxFDNSize: 0.96, .suikinkutsuBubbleMix: 0.75, .soundboxFDNWetMix: 0.72],
            referenceRepair: [.soundboxFDNSize: 0.16, .suikinkutsuBubbleMix: 0.00, .soundboxFDNWetMix: 0.19],
            constraints: [
                .schroederRt60Window(minSec: 0.10, maxSec: 0.95, label: "Constrain Pocket-Case Schroeder RT60 <= 0.95 s"),
                .parameterInWindow(address: .suikinkutsuBubbleMix, minVal: 0.00, maxVal: 0.05, label: "Eliminate Stray Bubble Noise [0.00, 0.05]")
            ]
        ),
        InteractiveHorologyLesson(
            id: "lesson-22-flemish-belfry-carillon-bloom", number: 22, chapter: .chamberSuikinkutsuAcoustics, tier: 3,
            title: "Delft Brick Belfry Long-Tail FDN Diffusion",
            symptom: "Delft carillon bells sound claustrophobic and clipped inside a tiny 8% wooden box.",
            physicsBrief: "Cast bronze carillon towers rely on long 8x8 Hadamard FDN reflection paths (Cavity >= 0.80) generating >= 1.60 s Schroeder RT60 bloom without metallic flutter.",
            directive: "Expand Soundbox Cavity into [0.80, 0.95] to achieve RT60 >= 1.60 s and set Chamber Wet Mix to [0.42, 0.58].",
            baseMechanismID: "horology-38-delft-belfry-epicycle-carillon",
            brokenOverrides: [.soundboxFDNSize: 0.08, .soundboxFDNWetMix: 0.08],
            referenceRepair: [.soundboxFDNSize: 0.87, .soundboxFDNWetMix: 0.50],
            constraints: [
                .schroederRt60Window(minSec: 1.60, maxSec: 6.00, label: "Achieve Belfry Schroeder RT60 >= 1.60 s"),
                .parameterInWindow(address: .soundboxFDNWetMix, minVal: 0.42, maxVal: 0.58, label: "Set Tower Spatial Blend [0.42, 0.58]")
            ]
        ),
        InteractiveHorologyLesson(
            id: "lesson-23-master-headroom-softclip-recovery", number: 23, chapter: .chamberSuikinkutsuAcoustics, tier: 2,
            title: "Master Output Gain & Dynamic Crest Headroom",
            symptom: "Five-rotor Grande Sonnerie outputs near-inaudible whisper level while drowning in excessive water-drip masking.",
            physicsBrief: "Balanced polyphonic crest factor requires Master Output Gain in [0.75, 0.92] ahead of the hyperbolic tangent soft-clipper, without water droplets masking dry gong attacks.",
            directive: "Restore Master Output Gain into [0.75, 0.92] and reduce unintended Suikinkutsu Drip below 0.10.",
            baseMechanismID: "horology-07-jura-grand-sonnerie-five",
            brokenOverrides: [.masterOutputGain: 0.06, .suikinkutsuBubbleMix: 0.92],
            referenceRepair: [.masterOutputGain: 0.82, .suikinkutsuBubbleMix: 0.00],
            constraints: [
                .parameterInWindow(address: .masterOutputGain, minVal: 0.75, maxVal: 0.92, label: "Calibrate Master Output Gain [0.75, 0.92]"),
                .parameterInWindow(address: .suikinkutsuBubbleMix, minVal: 0.00, maxVal: 0.10, label: "Clear Unintended Drip Masking <= 0.10")
            ]
        ),
        InteractiveHorologyLesson(
            id: "lesson-24-hybrid-handpan-cistern-equilibrium", number: 24, chapter: .chamberSuikinkutsuAcoustics, tier: 4,
            title: "Kyoto Steel Handpan & Shigaraki Jar Equilibrium",
            symptom: "Hybrid handpan-cistern preset loses both its sympathetic water-drop shimmer and midrange transient focus.",
            physicsBrief: "Coupling nitrided Bessel shells with a buried cistern requires moderate drip sympathy [0.45, 0.68], mid-large cavity [0.60, 0.76], and positive C80 clarity >= +2.0 dB.",
            directive: "Balance Suikinkutsu Drip in [0.45, 0.68], Soundbox Cavity in [0.60, 0.76], and Chamber Wet Mix in [0.38, 0.52].",
            baseMechanismID: "horology-32-pentagram-suikinkutsu-handpan",
            brokenOverrides: [.suikinkutsuBubbleMix: 0.02, .soundboxFDNSize: 0.98, .soundboxFDNWetMix: 0.95],
            referenceRepair: [.suikinkutsuBubbleMix: 0.58, .soundboxFDNSize: 0.68, .soundboxFDNWetMix: 0.46],
            constraints: [
                .parameterInWindow(address: .suikinkutsuBubbleMix, minVal: 0.45, maxVal: 0.68, label: "Tune Sympathetic Cistern Drip [0.45, 0.68]"),
                .schroederClarityC80AtLeast(minC80Db: 2.0, label: "Maintain Hybrid Chamber C80 >= +2.0 dB")
            ]
        )
    ]

    /// 第五章（Lessons 25 ~ 30）：同心陀飞轮互质复合拍比、Hemiola 错位与涡旋势阱校准
    public static let chapterFiveConcentricLessons: [InteractiveHorologyLesson] = [
        InteractiveHorologyLesson(
            id: "lesson-25-degenerate-unison-to-3-4-5-coprime", number: 25, chapter: .concentricPolyrhythmPhasing, tier: 1,
            title: "Breaking Monotonous 4:4:4 Unison into 3:4:5 Polyrhythm",
            symptom: "Kyoto Tourbillon has collapsed into three redundant squares hitting simultaneously every quarter beat (LCM = 4).",
            physicsBrief: "Pairwise coprime polygon counts (3, 4, 5) yield a 60-subdivision macro-cycle (3 x 4 x 5 = 60) where cross-accents weave continuously before converging on the downbeat.",
            directive: "Restore Rotor I = 3-Gon, Rotor II = 4-Gon, and Rotor III = 5-Gon to unlock the canonical 60-pulse polyrhythmic cycle.",
            baseMechanismID: "horology-01-kyoto-tourbillon",
            brokenOverrides: [.rotor0Sides: 4.0, .rotor1Sides: 4.0, .rotor2Sides: 4.0],
            referenceRepair: [.rotor0Sides: 3.0, .rotor1Sides: 4.0, .rotor2Sides: 5.0],
            constraints: [
                .polyrhythmCycleLcmRange(minLcm: 60, maxLcm: 60, label: "Achieve Exact 60-Pulse Coprime Cycle (3 : 4 : 5)"),
                .parameterInWindow(address: .rotor0Sides, minVal: 2.8, maxVal: 3.2, label: "Set Inner Rotor I to Triangle (3-Gon)")
            ]
        ),
        InteractiveHorologyLesson(
            id: "lesson-26-vortex-well-centrifugal-stall-fix", number: 26, chapter: .concentricPolyrhythmPhasing, tier: 2,
            title: "Curing Zero-Gravity Marble Drift via Vortex Well & Tilt",
            symptom: "Marbles float motionless near cavity centers with sporadic weak collisions because both gravity tilt and magnetic vortex well were zeroed.",
            physicsBrief: "Steady polyrhythmic wall impacts require restoring radial/gravitational restoring potential (Vortex Well >= 0.65 and Gravity Y >= 0.25 g).",
            directive: "Raise Vortex Well into [0.68, 0.88] and restore downward Gravity Y tilt into [0.26, 0.42] g.",
            baseMechanismID: "horology-03-neuchatel-guilloche-trio",
            brokenOverrides: [.magneticWellBlend: 0.00, .gravityTiltX: 0.00, .gravityTiltY: 0.00],
            referenceRepair: [.magneticWellBlend: 0.78, .gravityTiltX: 0.06, .gravityTiltY: 0.32],
            constraints: [
                .parameterInWindow(address: .magneticWellBlend, minVal: 0.68, maxVal: 0.88, label: "Engage Centripetal Vortex Well [0.68, 0.88]"),
                .parameterInWindow(address: .gravityTiltY, minVal: 0.26, maxVal: 0.42, label: "Restore Escapement Gravity Bias Y [0.26, 0.42] g")
            ]
        ),
        InteractiveHorologyLesson(
            id: "lesson-27-prime-observatory-385-pulse-cycle", number: 27, chapter: .concentricPolyrhythmPhasing, tier: 3,
            title: "Prime-Number 5 : 7 : 11 Non-Repeating Chronometer Cycle",
            symptom: "Observatory Reference Fork repeats every 10 pulses instead of generating its 385-pulse prime polymetric weave.",
            physicsBrief: "Selecting three distinct prime polygons (5, 7, 11) maximizes macro-cycle length to 5 x 7 x 11 = 385 subdivisions with only three active rotors.",
            directive: "Configure Rotor I = 5-Gon, Rotor II = 7-Gon, and Rotor III = 11-Gon (keeping Rotors IV & V OFF) for an exact 385-pulse LCM.",
            baseMechanismID: "horology-08-observatory-tuning-fork-chronograph",
            brokenOverrides: [.rotor0Sides: 5.0, .rotor1Sides: 10.0, .rotor2Sides: 5.0],
            referenceRepair: [.rotor0Sides: 5.0, .rotor1Sides: 7.0, .rotor2Sides: 11.0],
            constraints: [
                .polyrhythmCycleLcmRange(minLcm: 385, maxLcm: 385, label: "Lock Prime Macro-Cycle LCM == 385 Pulses"),
                .parameterInWindow(address: .rotor2Sides, minVal: 10.8, maxVal: 11.2, label: "Set Outer Rotor III to Hendecagon (11-Gon)")
            ]
        ),
        InteractiveHorologyLesson(
            id: "lesson-28-frozen-escapement-angular-rate-recovery", number: 28, chapter: .concentricPolyrhythmPhasing, tier: 1,
            title: "Restarting a Seized Tourbillon Escapement Train",
            symptom: "Rotors stand frozen at zero angular velocity while Master Tempo raced to an frantic 218 BPM.",
            physicsBrief: "Rotor angular speed omega scales with Master Tempo x Angular Rate Multiplier; setting Angular Rate to 0.0 halts polygon rotation completely.",
            directive: "Restore Angular Rate into [0.90, 1.15]x and calibrate Master Tempo to a composed horological [88, 104] BPM.",
            baseMechanismID: "horology-01-kyoto-tourbillon",
            brokenOverrides: [.motionRateMultiplier: 0.00, .masterTempoBpm: 218.0],
            referenceRepair: [.motionRateMultiplier: 1.00, .masterTempoBpm: 96.0],
            constraints: [
                .parameterInWindow(address: .motionRateMultiplier, minVal: 0.90, maxVal: 1.15, label: "Unfreeze Angular Rate Multiplier [0.90, 1.15]x"),
                .parameterInWindow(address: .masterTempoBpm, minVal: 88.0, maxVal: 104.0, label: "Stabilize Master Tempo [88, 104] BPM")
            ]
        ),
        InteractiveHorologyLesson(
            id: "lesson-29-nancarrow-2520-convergence-canon", number: 29, chapter: .concentricPolyrhythmPhasing, tier: 4,
            title: "Reconstructing the 5:6:7:8:9 Super-Particular Canon",
            symptom: "Temporal Convergence Canon lost its outer two voices, dropping macro-cycle convergence from 2,520 pulses down to 210.",
            physicsBrief: "Activating five consecutive polygons 5, 6, 7, 8, and 9 yields LCM(5,6,7,8,9) = 2,520—the smallest integer divisible by every digit from 1 to 10.",
            directive: "Re-enable Rotor IV = 8-Gon and Rotor V = 9-Gon alongside 5 : 6 : 7 to restore the 2,520-pulse temporal convergence canon.",
            baseMechanismID: "horology-45-nancarrow-player-piano-canon",
            brokenOverrides: [.rotor3Sides: 0.0, .rotor4Sides: 0.0],
            referenceRepair: [.rotor3Sides: 8.0, .rotor4Sides: 9.0],
            constraints: [
                .polyrhythmCycleLcmRange(minLcm: 2520, maxLcm: 2520, label: "Restore Full 2,520-Pulse Convergence Cycle"),
                .parameterInWindow(address: .rotor4Sides, minVal: 8.8, maxVal: 9.2, label: "Engage Rotor V Nonagon (9-Gon)")
            ]
        ),
        InteractiveHorologyLesson(
            id: "lesson-30-westminster-five-cage-sonnerie-balance", number: 30, chapter: .concentricPolyrhythmPhasing, tier: 3,
            title: "Five-Cage Grande Sonnerie 120-Pulse Westminster Lock",
            symptom: "Jura Grande Sonnerie drifts out of 4-bar phrase alignment because an errant 11-gon replaced the outer 8-gon.",
            physicsBrief: "Classic 3 : 4 : 5 : 6 : 8 carillon ratios share a clean 120-pulse LCM that resolves cleanly every 15 quarter-note beats without irrational drift.",
            directive: "Reset Rotor V from 11-Gon back to 8-Gon so the five-rotor LCM locks tightly onto 120 pulses.",
            baseMechanismID: "horology-07-jura-grand-sonnerie-five",
            brokenOverrides: [.rotor4Sides: 11.0],
            referenceRepair: [.rotor4Sides: 8.0],
            constraints: [
                .polyrhythmCycleLcmRange(minLcm: 120, maxLcm: 120, label: "Lock 5-Cage Westminster Cycle to 120 Pulses"),
                .parameterInWindow(address: .rotor4Sides, minVal: 7.8, maxVal: 8.2, label: "Restore Outer Rotor V Octagon (8-Gon)")
            ]
        )
    ]

    /// 第六章（Lessons 31 ~ 36）：5 轮周转行星齿轮啮合与耦合摆场拓扑调校
    public static let chapterSixPlanetaryLessons: [InteractiveHorologyLesson] = [
        InteractiveHorologyLesson(
            id: "lesson-31-engaging-willis-planetary-epicycle", number: 31, chapter: .planetaryEuclideanEscapement, tier: 2,
            title: "Engaging Willis Sun-Planet-Annulus Gear Meshing",
            symptom: "Leipzig Epicyclic Invention is stuck in static concentric cages instead of orbiting its four satellite planets around the sun gear.",
            physicsBrief: "Switching Gear Topology to Planetary (Mode 1) engages the Willis epicyclic constraint where planet gears counter-rotate while orbiting inside the ring annulus.",
            directive: "Switch Gear Topology to Planetary (1) and activate all four satellite pinions (Rotors II–V >= 3 sides).",
            baseMechanismID: "horology-33-leipzig-planetary-invention",
            brokenOverrides: [.arenaTopologyMode: 0.0, .rotor3Sides: 0.0, .rotor4Sides: 0.0],
            referenceRepair: [.arenaTopologyMode: 1.0, .rotor3Sides: 6.0, .rotor4Sides: 8.0],
            constraints: [
                .parameterInWindow(address: .arenaTopologyMode, minVal: 0.8, maxVal: 1.2, label: "Engage Planetary Gear Topology (Mode 1)"),
                .polyrhythmCycleLcmRange(minLcm: 120, maxLcm: 120, label: "Restore 4:3:5:6:8 Epicyclic 120-Pulse Mesh")
            ]
        ),
        InteractiveHorologyLesson(
            id: "lesson-32-foucault-coupled-pendulum-lissajous-activation", number: 32, chapter: .planetaryEuclideanEscapement, tier: 3,
            title: "Activating Lissajous Coupled Pendulum Gravity Precession",
            symptom: "Shishi-Odoshi Bamboo Rocker lacks its characteristic rhythmic tipping sway because topology was locked to Concentric with flat X tilt.",
            physicsBrief: "Coupled Pendulum Field (Mode 2) modulates effective 2D gravity along a 3:2 Lissajous figure, requiring horizontal Gravity X bias [0.16, 0.32] g to initiate rocking.",
            directive: "Select Coupled Pendulum Topology (Mode 2) and dial Gravity X into [0.16, 0.32] g.",
            baseMechanismID: "horology-13-enrian-shishi-odoshi-pendulum",
            brokenOverrides: [.arenaTopologyMode: 0.0, .gravityTiltX: 0.00],
            referenceRepair: [.arenaTopologyMode: 2.0, .gravityTiltX: 0.24],
            constraints: [
                .parameterInWindow(address: .arenaTopologyMode, minVal: 1.8, maxVal: 2.0, label: "Engage Coupled Pendulum Field (Mode 2)"),
                .parameterInWindow(address: .gravityTiltX, minVal: 0.16, maxVal: 0.32, label: "Apply Lateral Rocker Tilt X [0.16, 0.32] g")
            ]
        ),
        InteractiveHorologyLesson(
            id: "lesson-33-prague-zodiac-orrery-pinion-calibration", number: 33, chapter: .planetaryEuclideanEscapement, tier: 4,
            title: "Prague Astronomical Orrery 2,310-Pulse Zodiac Train",
            symptom: "Astronomical Orrery lost its prime 7-gon and 11-gon outer zodiac pinions and runs far too fast for celestial chime clarity.",
            physicsBrief: "Combining 5 : 3 : 4 : 7 : 11 in Planetary mode produces a 4,620-pulse zodiacal period requiring deliberate [86, 98] BPM pacing.",
            directive: "Restore Rotor IV = 7-Gon, Rotor V = 11-Gon, Planetary Topology (1), and pace Master Tempo within [86, 98] BPM.",
            baseMechanismID: "horology-35-prague-astronomical-orrery",
            brokenOverrides: [.arenaTopologyMode: 0.0, .rotor3Sides: 4.0, .rotor4Sides: 6.0, .masterTempoBpm: 168.0],
            referenceRepair: [.arenaTopologyMode: 1.0, .rotor3Sides: 7.0, .rotor4Sides: 11.0, .masterTempoBpm: 92.0],
            constraints: [
                .parameterInWindow(address: .arenaTopologyMode, minVal: 0.8, maxVal: 1.2, label: "Lock Planetary Orrery Topology (Mode 1)"),
                .polyrhythmCycleLcmRange(minLcm: 4620, maxLcm: 4620, label: "Achieve 4,620-Pulse Zodiacal Gear Cycle"),
                .parameterInWindow(address: .masterTempoBpm, minVal: 86.0, maxVal: 98.0, label: "Pace Celestial Tempo [86, 98] BPM")
            ]
        ),
        InteractiveHorologyLesson(
            id: "lesson-34-planetary-tritave-odd-gear-alignment", number: 34, chapter: .planetaryEuclideanEscapement, tier: 5,
            title: "Planetary Lambda 3:5:7:9:11 Odd-Integer Tritave Mesh",
            symptom: "Planetary Lambda Tritave includes even-sided 4-gon and 8-gon gears that disrupt its pure odd-harmonic 3,465-pulse symmetry.",
            physicsBrief: "All five odd polygons (3, 5, 7, 9, 11) yield an odd-only LCM of 3,465 pulses, mirroring the odd-harmonic 3:5:7:9 structure of Bohlen-Pierce tritave tuning.",
            directive: "Replace even gears so Rotors I–V read 3 : 5 : 7 : 9 : 11 under Planetary Topology (1) and Bohlen-Pierce Tuning (9).",
            baseMechanismID: "horology-47-tritave-planetary-lambda-lattice",
            brokenOverrides: [.rotor1Sides: 4.0, .rotor3Sides: 8.0, .temperamentIndex: 10.0],
            referenceRepair: [.rotor1Sides: 5.0, .rotor3Sides: 9.0, .temperamentIndex: 9.0],
            constraints: [
                .polyrhythmCycleLcmRange(minLcm: 3465, maxLcm: 3465, label: "Lock Odd-Harmonic Gear LCM == 3,465 Pulses"),
                .parameterInWindow(address: .temperamentIndex, minVal: 8.8, maxVal: 9.2, label: "Verify Bohlen-Pierce Tritave Tuning (Index 9)")
            ]
        ),
        InteractiveHorologyLesson(
            id: "lesson-35-aksak-titanium-shell-transient-focus", number: 35, chapter: .planetaryEuclideanEscapement, tier: 4,
            title: "Balkan Aksak Star Cavity Clarity & Titanium Voicing",
            symptom: "116 BPM Aksak star mechanism blurs its 4:5:7 asymmetric rebounds due to cavernous wet reverb and sluggish 7-second modal tails.",
            physicsBrief: "Fast 140-pulse Aksak Euclidean rebounds on Grade-5 titanium shells demand controlled modal decay [2.2, 3.3] s and positive Schroeder C80 >= +4.5 dB.",
            directive: "Trim Modal Decay into [2.20, 3.30] s, keep Chamber Wet Mix in [0.24, 0.38], and verify 4 : 5 : 7 (140-pulse) rotor geometry.",
            baseMechanismID: "horology-26-titanium-aksak-star-forge",
            brokenOverrides: [.modalDecaySeconds: 7.50, .soundboxFDNSize: 0.97, .soundboxFDNWetMix: 0.90, .rotor2Sides: 4.0],
            referenceRepair: [.modalDecaySeconds: 2.90, .soundboxFDNSize: 0.48, .soundboxFDNWetMix: 0.32, .rotor2Sides: 7.0],
            constraints: [
                .polyrhythmCycleLcmRange(minLcm: 140, maxLcm: 140, label: "Restore 4 : 5 : 7 Aksak 140-Pulse Cycle"),
                .parameterInWindow(address: .modalDecaySeconds, minVal: 2.20, maxVal: 3.30, label: "Control Titanium Shell Decay [2.20, 3.30] s"),
                .schroederClarityC80AtLeast(minC80Db: 4.5, label: "Ensure Crisp Rebound Clarity C80 >= +4.5 dB")
            ]
        ),
        InteractiveHorologyLesson(
            id: "lesson-36-chronos-grand-complication-master-exam", number: 36, chapter: .planetaryEuclideanEscapement, tier: 5,
            title: "Master Horologist Final Exam: Chronos Grand Complication",
            symptom: "The flagship 5-rotor Chronos Grand Complication suffered simultaneous nodal centering, 12-TET tuning drift, dry cistern drought, and collapsed gear sides.",
            physicsBrief: "Full-system synthesis mastery requires simultaneously aligning off-node plate excitation, 7-Limit Just harmony, active Suikinkutsu sympathy, C80 clarity, and the 3:5:7:9:11 (3,465-pulse) rotor train.",
            directive: "Restore 7-Limit Just (1), Strike X in [0.22, 0.34] on Plate (1), Suikinkutsu Drip in [0.28, 0.48], Wet Mix in [0.34, 0.50], and 3:5:7:9:11 rotors.",
            baseMechanismID: "horology-48-chronos-grand-complication",
            brokenOverrides: [
                .temperamentIndex: 10.0,
                .strikePositionX: 0.50,
                .suikinkutsuBubbleMix: 0.00,
                .soundboxFDNWetMix: 0.96,
                .rotor4Sides: 6.0
            ],
            referenceRepair: [
                .temperamentIndex: 1.0,
                .strikePositionX: 0.27,
                .suikinkutsuBubbleMix: 0.36,
                .soundboxFDNWetMix: 0.44,
                .rotor4Sides: 11.0
            ],
            constraints: [
                .modalSpatialGainAtLeast(modeIndex: 1, minGain: 0.32, label: "Eliminate Vertical Nodal Dead-Spot (Mode #2 >= 0.32)"),
                .parameterInWindow(address: .temperamentIndex, minVal: 0.8, maxVal: 1.2, label: "Lock 7-Limit Septimal Just Intonation (Index 1)"),
                .parameterInWindow(address: .suikinkutsuBubbleMix, minVal: 0.28, maxVal: 0.48, label: "Engage Balanced Suikinkutsu Drip [0.28, 0.48]"),
                .schroederClarityC80AtLeast(minC80Db: 2.5, label: "Preserve Polyphonic Clarity C80 >= +2.5 dB"),
                .polyrhythmCycleLcmRange(minLcm: 3465, maxLcm: 3465, label: "Complete 3 : 5 : 7 : 9 : 11 Master Cycle (3,465 Pulses)")
            ]
        )
    ]
}

/// 【职责说明】：统一聚合全部 **36 节渐进式复合律动与制琴声学故障诊断交互课程**，提供章节索引、难度梯度查询与全量双向物理可解性审计服务。
/// 【设计模式】：不可变教学题库总注册表（Master Interactive Curriculum Registry）。
/// 【设计原则】：遵循单一职责原则（SRP）与开闭原则（OCP），保证每节课程均引用真实存在的 48 出厂机芯且具备确定性物理修复闭环。
public enum InteractiveHorologyCurriculum {
    /// 按编号 `L01 ~ L36` 严格升序排列的完整 36 节交互故障诊断课程静态清单
    public static let allLessons: [InteractiveHorologyLesson] = (
        InteractiveAcousticsCurriculumA.chapterOneNodalLessons +
        InteractiveAcousticsCurriculumA.chapterTwoHertzianLessons +
        InteractiveAcousticsCurriculumA.chapterThreeMicrotonalLessons +
        InteractivePolyrhythmCurriculumB.chapterFourChamberLessons +
        InteractivePolyrhythmCurriculumB.chapterFiveConcentricLessons +
        InteractivePolyrhythmCurriculumB.chapterSixPlanetaryLessons
    )

    private static let byIDLookup: [String: InteractiveHorologyLesson] = {
        Dictionary(uniqueKeysWithValues: allLessons.map { ($0.id, $0) })
    }()

    /// 【业务意图】：按课程唯一字符串 ID 检索交互课程。
    /// 【边界条件】：未命中时返回 nil。
    /// 【副作用说明】：O(1) 只读哈希查找。
    public static func lesson(withID id: String) -> InteractiveHorologyLesson? {
        byIDLookup[id]
    }

    /// 【业务意图】：按教学章节过滤返回对应 6 节渐进式课程。
    /// 【边界条件】：传入 nil 时返回全部 36 节课程。
    /// 【副作用说明】：纯函数过滤。
    public static func lessons(in chapter: HorologyCurriculumChapter?) -> [InteractiveHorologyLesson] {
        guard let chapter else { return allLessons }
        return allLessons.filter { $0.chapter == chapter }
    }

    /// 【业务意图】：对单节课程执行自动化双向物理自检：验证其故障初态必定未通过（`!brokenEval.isFullyRepaired`）且大师参考修复态必定 100% 通过（`repairedEval.isFullyRepaired`）。
    /// 【边界条件】：同时检验 `baseMechanismID` 是否在 `CuratedHorologyCatalog` 中真实存在。
    /// 【副作用说明】：纯无状态物理求值，供 XCTest 对全部 36 节课程做零死角数学证明。
    public static func verifyLessonSolvability(_ lesson: InteractiveHorologyLesson) -> (
        hasValidBasePreset: Bool,
        brokenStateFailsAsExpected: Bool,
        referenceStatePassesAllRules: Bool
    ) {
        guard let basePreset = CuratedHorologyCatalog.mechanism(withID: lesson.baseMechanismID) else {
            return (false, false, false)
        }
        let brokenParams = lesson.resolvedParameterSnapshot(basePreset: basePreset, applyReferenceSolution: false)
        let repairedParams = lesson.resolvedParameterSnapshot(basePreset: basePreset, applyReferenceSolution: true)

        let brokenEval = InteractiveLessonRepairEvaluator.evaluate(lesson: lesson, parameters: brokenParams)
        let repairedEval = InteractiveLessonRepairEvaluator.evaluate(lesson: lesson, parameters: repairedParams)

        return (
            true,
            !brokenEval.isFullyRepaired,
            repairedEval.isFullyRepaired
        )
    }
}
