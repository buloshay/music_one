import Foundation

/// 【职责说明】：承载第 01 ~ 18 节物理模态制琴声学与微音律拍频故障诊断交互课程（覆盖克拉尼节线死点、赫兹琴槌整音与狼音粗糙度调律）。
/// 【设计模式】：静态可执行教学题库分区 I（Interactive Fault-Diagnosis Curriculum Partition A）。
/// 【设计原则】：遵循单一职责原则（SRP），每节课程均基于真实连续介质特征函数或接触力学异常构造故障初态，并由定量物理指标闭环验收。
public enum InteractiveAcousticsCurriculumA {
    /// 第一章（Lessons 01 ~ 06）：克拉尼驻波节线死点排查与腹点寻优
    public static let chapterOneNodalLessons: [InteractiveHorologyLesson] = [
        InteractiveHorologyLesson(
            id: "lesson-01-freebar-midpoint-deadspot", number: 1, chapter: .nodalLuthieryDiagnosis, tier: 1,
            title: "Free-Bar Midpoint Antisymmetric Cancellation",
            symptom: "Geneva Minute Repeater bronze bar sounds hollow and lacks its shimmering 2.756x second bending overtone.",
            physicsBrief: "On a free-free Euler-Bernoulli beam, all even-indexed antisymmetric bending modes (Modes #2, #4, #6) cross an exact zero-displacement node at x = 0.50.",
            directive: "Shift Strike Node X away from the 0.50 center node into the [0.18, 0.34] quarter-span antinode zone to restore Mode #2 energy.",
            baseMechanismID: "horology-02-geneva-minute-repeater",
            brokenOverrides: [.resonatorBodyKind: 0.0, .strikePositionX: 0.50, .strikePositionY: 0.50],
            referenceRepair: [.resonatorBodyKind: 0.0, .strikePositionX: 0.24, .strikePositionY: 0.37],
            constraints: [
                .modalSpatialGainAtLeast(modeIndex: 1, minGain: 0.26, label: "Restore Free-Bar Mode #2 Spatial Gain >= 0.26"),
                .parameterInWindow(address: .strikePositionX, minVal: 0.16, maxVal: 0.36, label: "Place Strike Node X inside Quarter-Span Antinode [0.16, 0.36]")
            ]
        ),
        InteractiveHorologyLesson(
            id: "lesson-02-freebar-fundamental-node-trap", number: 2, chapter: .nodalLuthieryDiagnosis, tier: 2,
            title: "Fundamental Node Trap at 0.224 Span",
            symptom: "Rosewood regulator chime produces thin upper clatter while its fundamental root pitch vanishes almost completely.",
            physicsBrief: "The first bending mode of a free-free bar (beta_1 = 4.730) rests on twin nodal suspension lines at x = 0.224 L and x = 0.776 L; striking directly over the suspension cord kills the fundamental.",
            directive: "Relocate Strike Node X toward the central fundamental belly [0.42, 0.58] so Mode #1 coupling exceeds 0.55.",
            baseMechanismID: "horology-05-schaffhausen-rosewood-regulator",
            brokenOverrides: [.resonatorBodyKind: 0.0, .strikePositionX: 0.224, .plateAspectOrTension: 1.00],
            referenceRepair: [.resonatorBodyKind: 0.0, .strikePositionX: 0.48, .plateAspectOrTension: 1.00],
            constraints: [
                .modalSpatialGainAtLeast(modeIndex: 0, minGain: 0.55, label: "Recover Fundamental Mode #1 Belly Gain >= 0.55"),
                .parameterInWindow(address: .strikePositionX, minVal: 0.40, maxVal: 0.60, label: "Target Central Fundamental Antinode [0.40, 0.60]")
            ]
        ),
        InteractiveHorologyLesson(
            id: "lesson-03-plate-vertical-axis-dipole-mute", number: 3, chapter: .nodalLuthieryDiagnosis, tier: 2,
            title: "Kirchhoff Plate (2,1) Longitudinal Seam Mute",
            symptom: "Kyoto borosilicate plate loses horizontal dipole stereo width because all even-mx modes are nulled along the vertical centerline.",
            physicsBrief: "For a rectangular Kirchhoff plate sin(m_x * pi * x) * sin(n_y * pi * y), striking x = 0.50 forces sin(2 * pi * 0.50) = 0 across modes (2,1), (2,2), and (2,3).",
            directive: "Move Strike Node X off the vertical bisector into [0.22, 0.36] while keeping Strike Node Y balanced in [0.35, 0.48].",
            baseMechanismID: "horology-01-kyoto-tourbillon",
            brokenOverrides: [.resonatorBodyKind: 1.0, .strikePositionX: 0.50, .strikePositionY: 0.44],
            referenceRepair: [.resonatorBodyKind: 1.0, .strikePositionX: 0.28, .strikePositionY: 0.42],
            constraints: [
                .modalSpatialGainAtLeast(modeIndex: 1, minGain: 0.32, label: "Excite Plate Mode (2,1) Spatial Coupling >= 0.32"),
                .parameterInWindow(address: .strikePositionX, minVal: 0.20, maxVal: 0.38, label: "Offset Strike X from Vertical Centerline [0.20, 0.38]")
            ]
        ),
        InteractiveHorologyLesson(
            id: "lesson-04-plate-crosshair-quadrupole-collapse", number: 4, chapter: .nodalLuthieryDiagnosis, tier: 3,
            title: "Orthotropic Soundboard Crosshair Dead Zone",
            symptom: "Spruce planetary soundboard struck at exact center (0.50, 0.50) drops both (2,1) and (1,2) cross-grain modes plus quadrupole (2,2).",
            physicsBrief: "Striking the geometric center of a rectangular plate simultaneously sits on both orthogonal nodal bisectors, collapsing four of the first eight eigenmodes.",
            directive: "Position the hammer diagonally into the golden luthier quadrant X in [0.20, 0.35] and Y in [0.20, 0.36] to awaken (1,2) and (2,2) torsion.",
            baseMechanismID: "horology-33-leipzig-planetary-invention",
            brokenOverrides: [.resonatorBodyKind: 1.0, .strikePositionX: 0.50, .strikePositionY: 0.50],
            referenceRepair: [.resonatorBodyKind: 1.0, .strikePositionX: 0.26, .strikePositionY: 0.28],
            constraints: [
                .modalSpatialGainAtLeast(modeIndex: 2, minGain: 0.30, label: "Awaken Cross-Grain Mode (1,2) Gain >= 0.30"),
                .modalSpatialGainAtLeast(modeIndex: 3, minGain: 0.24, label: "Awaken Torsional Quadrupole Mode (2,2) Gain >= 0.24")
            ]
        ),
        InteractiveHorologyLesson(
            id: "lesson-05-bessel-membrane-dead-center-thud", number: 5, chapter: .nodalLuthieryDiagnosis, tier: 3,
            title: "Timpani Bessel Membrane Dead-Center Thud",
            symptom: "Orchestral Mylar timpani sounds like an unpitched cardboard thud instead of a singing kettle-drum fifth.",
            physicsBrief: "At radial center r = 0 (Strike = 0.50, 0.50), only axisymmetric J_0 modes survive; every pitched azimuthal Bessel mode J_m(0) = 0 (m >= 1) vanishes.",
            directive: "Move Strike Node X radially outward to [0.16, 0.30] (the classic 2/3 radius timpani beating spot) so Bessel Mode (1,1) at 1.593x blooms.",
            baseMechanismID: "horology-31-mylar-timpani-constellation",
            brokenOverrides: [.resonatorBodyKind: 2.0, .strikePositionX: 0.50, .strikePositionY: 0.50],
            referenceRepair: [.resonatorBodyKind: 2.0, .strikePositionX: 0.21, .strikePositionY: 0.50],
            constraints: [
                .modalSpatialGainAtLeast(modeIndex: 1, minGain: 0.30, label: "Excite Bessel Azimuthal Mode (1,1) >= 0.30"),
                .modalSpatialGainAtLeast(modeIndex: 2, minGain: 0.22, label: "Excite Bessel Quadrupole Mode (2,1) >= 0.22")
            ]
        ),
        InteractiveHorologyLesson(
            id: "lesson-06-marimba-arch-undercut-tuning", number: 6, chapter: .nodalLuthieryDiagnosis, tier: 4,
            title: "Concert Marimba Arch Undercut & Rim Grazing",
            symptom: "Honduran rosewood bar struck too close to its extreme clamped edge (X = 0.94) sounds brittle with weak second-octave arch resonance.",
            physicsBrief: "Carving a parabolic undercut (Geometry Ratio < 0.75) tunes Free-Bar Mode #2 toward 4:1 double-octave consonance, while striking around X = 0.28 balances fundamental and octave.",
            directive: "Adjust Geometry Ratio into [0.52, 0.74] for arch harmonic carving and bring Strike Node X back from the rim into [0.22, 0.34].",
            baseMechanismID: "horology-05-schaffhausen-rosewood-regulator",
            brokenOverrides: [.resonatorBodyKind: 0.0, .plateAspectOrTension: 1.45, .strikePositionX: 0.94],
            referenceRepair: [.resonatorBodyKind: 0.0, .plateAspectOrTension: 0.62, .strikePositionX: 0.28],
            constraints: [
                .parameterInWindow(address: .plateAspectOrTension, minVal: 0.50, maxVal: 0.75, label: "Carve Parabolic Arch Ratio into [0.50, 0.75]"),
                .modalSpatialGainAtLeast(modeIndex: 1, minGain: 0.30, label: "Achieve Balanced Mode #2 Coupling >= 0.30")
            ]
        )
    ]

    /// 第二章（Lessons 07 ~ 12）：赫兹非线性琴槌接触刚度与频谱整音校准
    public static let chapterTwoHertzianLessons: [InteractiveHorologyLesson] = [
        InteractiveHorologyLesson(
            id: "lesson-07-waterlogged-felt-muffled-repeater", number: 7, chapter: .malletHertzianCalibration, tier: 1,
            title: "Over-Damped Felt Hammer on Minute Repeater",
            symptom: "Swiss bronze minute repeater lacks metallic transient definition because a mushy 2% felt mallet smears contact duration past 1 millisecond.",
            physicsBrief: "Under Hertzian F = k_H * delta^(3/2) mechanics, ultra-low contact stiffness widens pulse duration T_c and rolls off excitation energy above 2 kHz.",
            directive: "Harden Mallet Hardness into [0.70, 0.90] so Hertzian excitation centroid rises into the crisp [2200, 3400] Hz horological gong band.",
            baseMechanismID: "horology-02-geneva-minute-repeater",
            brokenOverrides: [.malletHardness: 0.02],
            referenceRepair: [.malletHardness: 0.80],
            constraints: [
                .hertzianSpectralCentroidWindow(minHz: 2200.0, maxHz: 3400.0, label: "Raise Hertzian Pulse Centroid into [2200, 3400] Hz"),
                .parameterInWindow(address: .malletHardness, minVal: 0.70, maxVal: 0.92, label: "Set Tempered Steel Hammer Hardness [0.70, 0.92]")
            ]
        ),
        InteractiveHorologyLesson(
            id: "lesson-08-harsh-steel-spike-on-bass-jegog", number: 8, chapter: .malletHertzianCalibration, tier: 2,
            title: "Harsh Steel Hammer on Sub-Bass Bamboo Jegog",
            symptom: "West Balinese sub-bass Jegog produces piercing metallic clicks instead of warm fundamental chest resonance.",
            physicsBrief: "A 98% hardened striker injects microsecond impulse energy into dissonant high bending modes, starving low padauk/bamboo warmth.",
            directive: "Soften Mallet Hardness down to wrapped rubber [0.10, 0.30] so contact spectral centroid settles into [600, 1500] Hz.",
            baseMechanismID: "horology-23-jegog-giant-bamboo-marimba",
            brokenOverrides: [.malletHardness: 0.98],
            referenceRepair: [.malletHardness: 0.20],
            constraints: [
                .hertzianSpectralCentroidWindow(minHz: 600.0, maxHz: 1500.0, label: "Tame Hertzian Centroid into [600, 1500] Hz"),
                .parameterInWindow(address: .malletHardness, minVal: 0.08, maxVal: 0.32, label: "Select Wrapped Rubber Mallet [0.08, 0.32]")
            ]
        ),
        InteractiveHorologyLesson(
            id: "lesson-09-harpsichord-quill-transient-restoration", number: 9, chapter: .malletHertzianCalibration, tier: 2,
            title: "Flemish Virginal Crow-Quill Attack Voicing",
            symptom: "Antwerp planetary virginal sounds sluggish and smeared during fast 112 BPM five-rotor counterpoint.",
            physicsBrief: "Baroque plectrum clarity relies on short Hertzian contact (< 260 microseconds) coupled with moderate spruce soundboard decay (1.5s – 2.4s).",
            directive: "Restore crisp quill Mallet Hardness [0.78, 0.94] and trim Modal Decay into [1.50, 2.40] seconds to prevent contrapuntal blur.",
            baseMechanismID: "horology-34-antwerp-ruckers-virginal",
            brokenOverrides: [.malletHardness: 0.08, .modalDecaySeconds: 6.80],
            referenceRepair: [.malletHardness: 0.86, .modalDecaySeconds: 1.95],
            constraints: [
                .hertzianSpectralCentroidWindow(minHz: 2500.0, maxHz: 3600.0, label: "Achieve Crisp Quill Pulse Centroid into [2500, 3600] Hz"),
                .parameterInWindow(address: .modalDecaySeconds, minVal: 1.50, maxVal: 2.40, label: "Tighten Spruce Soundboard Decay [1.50, 2.40] s")
            ]
        ),
        InteractiveHorologyLesson(
            id: "lesson-10-handpan-flesh-thumb-bloom", number: 10, chapter: .malletHertzianCalibration, tier: 3,
            title: "Nitrided Handpan Thumb-Strike Warmth Calibration",
            symptom: "Bern nitride handpan rings with harsh metallic clangor because both mallet hardness and internal stiffness damping are miscalibrated.",
            physicsBrief: "Handpan DC04 nitrided shells combine high elastic modulus (>= 0.90) for sustain with compliant fingertip/soft-mallet contact [0.30, 0.50] to avoid high-Bessel clatter.",
            directive: "Set Elastic Modulus >= 0.90 for nitride steel Q-factor while voicing Mallet Hardness smoothly within [0.30, 0.50].",
            baseMechanismID: "horology-25-bern-nitride-handpan-dome",
            brokenOverrides: [.youngsModulusNormalized: 0.18, .malletHardness: 0.96],
            referenceRepair: [.youngsModulusNormalized: 0.96, .malletHardness: 0.40],
            constraints: [
                .parameterInWindow(address: .youngsModulusNormalized, minVal: 0.90, maxVal: 1.00, label: "Restore Nitrided Steel Modulus [0.90, 1.00]"),
                .parameterInWindow(address: .malletHardness, minVal: 0.30, maxVal: 0.50, label: "Voice Fingertip Mallet Compliance [0.30, 0.50]")
            ]
        ),
        InteractiveHorologyLesson(
            id: "lesson-11-choked-quartz-singing-bowl-sustain", number: 11, chapter: .malletHertzianCalibration, tier: 3,
            title: "Choked Fused-Quartz Bowl Q-Factor Recovery",
            symptom: "Fused-quartz zen singing bowl dies out in 90 milliseconds like dry plastic instead of blooming across the 60 BPM cycle.",
            physicsBrief: "Optical fused silica exhibits tan(delta) < 0.0002; pairing high modulus [0.68, 0.82] with long modal decay [4.5, 6.5] s and suede striker [0.34, 0.52] unlocks singing sustain.",
            directive: "Extend Modal Decay into [4.50, 6.50] s, set Elastic Modulus to [0.68, 0.82], and voice suede Mallet Hardness in [0.34, 0.52].",
            baseMechanismID: "horology-14-fused-quartz-zen-singing-jar",
            brokenOverrides: [.modalDecaySeconds: 0.09, .youngsModulusNormalized: 0.12, .malletHardness: 0.94],
            referenceRepair: [.modalDecaySeconds: 5.60, .youngsModulusNormalized: 0.73, .malletHardness: 0.42],
            constraints: [
                .parameterInWindow(address: .modalDecaySeconds, minVal: 4.50, maxVal: 6.50, label: "Unlock Quartz Modal Bloom [4.50, 6.50] s"),
                .parameterInWindow(address: .youngsModulusNormalized, minVal: 0.68, maxVal: 0.82, label: "Match Fused-Silica Stiffness [0.68, 0.82]"),
                .parameterInWindow(address: .malletHardness, minVal: 0.34, maxVal: 0.52, label: "Calibrate Suede Striker [0.34, 0.52]")
            ]
        ),
        InteractiveHorologyLesson(
            id: "lesson-12-nyquist-high-register-aliasing-guard", number: 12, chapter: .malletHertzianCalibration, tier: 4,
            title: "High-Register Free-Bar Sub-Nyquist Voicing",
            symptom: "Observatory tuning-fork mechanism pitched at Root C6 (MIDI 84) drops upper bending modes into Nyquist mute cutoffs and sounds overly piercing.",
            physicsBrief: "Free-bar Mode #4 sits at 8.93x fundamental; above MIDI 72, upper modes exceed 0.46 * Fs and get muted while extreme mallet hardness accentuates harsh treble.",
            directive: "Transpose Root Pitch down into the full-bandwidth C4–G4 octave [60, 67] and balance Mallet Hardness within [0.58, 0.74].",
            baseMechanismID: "horology-08-observatory-tuning-fork-chronograph",
            brokenOverrides: [.rootNoteMidi: 84.0, .malletHardness: 0.99],
            referenceRepair: [.rootNoteMidi: 65.0, .malletHardness: 0.66],
            constraints: [
                .parameterInWindow(address: .rootNoteMidi, minVal: 60.0, maxVal: 67.0, label: "Anchor Root Pitch in Full-Modal Octave [C4, G4]"),
                .parameterInWindow(address: .malletHardness, minVal: 0.58, maxVal: 0.74, label: "Balance Reference Hammer Hardness [0.58, 0.74]")
            ]
        )
    ]

    /// 第三章（Lessons 13 ~ 18）：微音律狼音拍频消除与 Sethares 模态协和谷底调律
    public static let chapterThreeMicrotonalLessons: [InteractiveHorologyLesson] = [
        InteractiveHorologyLesson(
            id: "lesson-13-equal-temp-major-third-beating", number: 13, chapter: .microtonalBeatingResolution, tier: 2,
            title: "Eliminating 13.7-Cent Equal-Tempered Major Third Beating",
            symptom: "Neuchatel triad mechanism exhibits rapid restless amplitude beating on sustained major thirds over clean brass plates.",
            physicsBrief: "12-TET stretches the major third (400c) +13.69 cents sharper than the beatless 5:4 harmonic ratio (386.31c), increasing Plomp-Levelt sensory roughness.",
            directive: "Switch Temperament from 12-TET (10) to 5-Limit Just Intonation (0) to lock pure 5:4 thirds and drop Scale Degree #2 dyad roughness.",
            baseMechanismID: "horology-03-neuchatel-guilloche-trio",
            brokenOverrides: [.temperamentIndex: 10.0, .plateAspectOrTension: 2.45, .malletHardness: 0.95],
            referenceRepair: [.temperamentIndex: 0.0, .plateAspectOrTension: 1.52, .malletHardness: 0.65],
            constraints: [
                .parameterInWindow(address: .temperamentIndex, minVal: 0.0, maxVal: 0.4, label: "Engage 5-Limit Just Intonation (Index 0)"),
                .parameterInWindow(address: .plateAspectOrTension, minVal: 1.35, maxVal: 1.65, label: "Align Plate Aspect Ratio [1.35, 1.65]")
            ]
        ),
        InteractiveHorologyLesson(
            id: "lesson-14-septimal-harmonic-seventh-lock", number: 14, chapter: .microtonalBeatingResolution, tier: 3,
            title: "Septimal 7:4 Harmonic Seventh Diamond Alignment",
            symptom: "Partch diamond marimba sounds sour on dominant seventh chords because equal-tempered minor sevenths sit 31 cents sharper than 7:4.",
            physicsBrief: "7-Limit Septimal Just (Index 1) introduces the 968.8-cent 7:4 harmonic seventh and 266.9-cent 7:6 subminor third, resolving seventh-partial friction.",
            directive: "Switch Temperament to 7-Limit Septimal Just (Index 1) and keep Root Pitch in the warm marimba register [52, 58].",
            baseMechanismID: "horology-42-partch-septimal-diamond-pendulum",
            brokenOverrides: [.temperamentIndex: 10.0, .rootNoteMidi: 79.0],
            referenceRepair: [.temperamentIndex: 1.0, .rootNoteMidi: 54.0],
            constraints: [
                .parameterInWindow(address: .temperamentIndex, minVal: 0.8, maxVal: 1.2, label: "Lock 7-Limit Septimal Just Tuning (Index 1)"),
                .parameterInWindow(address: .rootNoteMidi, minVal: 52.0, maxVal: 58.0, label: "Set Warm Padauk Marimba Register [E3, Bb3]")
            ]
        ),
        InteractiveHorologyLesson(
            id: "lesson-15-balinese-slendro-stretched-pseudo-octave", number: 15, chapter: .microtonalBeatingResolution, tier: 3,
            title: "Matching Stretched Slendro Scale to Inharmonic Bronze Bars",
            symptom: "Ubud Gong Kebyar bronze bars sound flat and lifeless in Western 12-TET because stretched B22 bronze overtones clash with pure 2:1 octaves.",
            physicsBrief: "Thick forged bronze metallophones possess stretched partial ratios (> 2.02x); Balinese Slendro (Index 6) stretches its pseudo-octave (~2.035x) into Sethares' consonance valley.",
            directive: "Restore Balinese Gamelan Slendro tuning (Index 6) and set B22 Bell-Bronze Elastic Modulus within [0.84, 0.94].",
            baseMechanismID: "horology-17-ubud-kebyar-kotekan",
            brokenOverrides: [.temperamentIndex: 10.0, .youngsModulusNormalized: 0.22],
            referenceRepair: [.temperamentIndex: 6.0, .youngsModulusNormalized: 0.88],
            constraints: [
                .parameterInWindow(address: .temperamentIndex, minVal: 5.8, maxVal: 6.2, label: "Engage Balinese Stretched Slendro (Index 6)"),
                .parameterInWindow(address: .youngsModulusNormalized, minVal: 0.84, maxVal: 0.94, label: "Match B22 Bell-Bronze Modulus [0.84, 0.94]")
            ]
        ),
        InteractiveHorologyLesson(
            id: "lesson-16-bohlen-pierce-odd-harmonic-coupling", number: 16, chapter: .microtonalBeatingResolution, tier: 4,
            title: "Bohlen-Pierce 3:1 Tritave & Odd-Mode Bar Coupling",
            symptom: "Bohlen-Pierce 3:1 tritave pendulum clashes violently because off-center bar strikes inject strong even-indexed modes that fight 3:5:7:9 intervals.",
            physicsBrief: "Sethares proved that Bohlen-Pierce tritave scales achieve minimal roughness only when paired with odd-harmonic timbres—created naturally by striking a free bar at its x = 0.50 center node!",
            directive: "Lock Temperament to Bohlen-Pierce Tritave (Index 9), select Free Bar (Body 0), and strike the exact center node X in [0.48, 0.52] to suppress even modes.",
            baseMechanismID: "horology-41-bohlen-pierce-tritave-pendulum",
            brokenOverrides: [.temperamentIndex: 2.0, .resonatorBodyKind: 1.0, .strikePositionX: 0.22],
            referenceRepair: [.temperamentIndex: 9.0, .resonatorBodyKind: 0.0, .strikePositionX: 0.50],
            constraints: [
                .parameterInWindow(address: .temperamentIndex, minVal: 8.8, maxVal: 9.2, label: "Activate Bohlen-Pierce 3:1 Tritave (Index 9)"),
                .parameterInWindow(address: .resonatorBodyKind, minVal: 0.0, maxVal: 0.2, label: "Select Euler-Bernoulli Free Bar (Body 0)"),
                .parameterInWindow(address: .strikePositionX, minVal: 0.48, maxVal: 0.52, label: "Center Strike X at [0.48, 0.52] for Odd-Mode Purity")
            ]
        ),
        InteractiveHorologyLesson(
            id: "lesson-17-baroque-werckmeister-key-color-balance", number: 17, chapter: .microtonalBeatingResolution, tier: 3,
            title: "Resolving Pythagorean Wolf Fifth via Werckmeister III",
            symptom: "Leipzig planetary harpsichord suffers a howling 23.5-cent Pythagorean comma clash across multi-rotor modulations.",
            physicsBrief: "Pure 3:2 Pythagorean chains accumulate a 23.46-cent comma into an unusable wolf interval; Andreas Werckmeister's 1691 temperament distributes quarter-comma tempering smoothly.",
            directive: "Switch Temperament from Pythagorean (2) to Werckmeister III (Index 3) and keep dyad roughness on Degree #4 below 0.65.",
            baseMechanismID: "horology-33-leipzig-planetary-invention",
            brokenOverrides: [.temperamentIndex: 9.0, .plateAspectOrTension: 0.52],
            referenceRepair: [.temperamentIndex: 3.0, .plateAspectOrTension: 1.68],
            constraints: [
                .parameterInWindow(address: .temperamentIndex, minVal: 2.8, maxVal: 3.2, label: "Select Werckmeister III Well-Temperament (Index 3)"),
                .scaleDegreeRoughnessAtMost(degreeIndex: 4, maxRoughness: 0.75, label: "Keep Fifth-Degree Dyad Roughness <= 0.75")
            ]
        ),
        InteractiveHorologyLesson(
            id: "lesson-18-arabic-maqam-zalzalian-oud-resonance", number: 18, chapter: .microtonalBeatingResolution, tier: 4,
            title: "Cairo Maqam Rast Neutral-Third Cedar Voicing",
            symptom: "Cairo pendulum sounds metallic and Westernized, erasing the expressive 355-cent Zalzalian neutral third of Maqam Rast.",
            physicsBrief: "Maqam Rast (Index 8) places its third degree at the 27:22 quarter-tone inflection and pairs naturally with low-modulus Western red cedar soundboards [0.10, 0.24].",
            directive: "Engage Arabic Maqam Rast (Index 8) and soften Elastic Modulus into the cedar tonewood band [0.10, 0.24].",
            baseMechanismID: "horology-43-cairo-rast-oud-pendulum",
            brokenOverrides: [.temperamentIndex: 10.0, .youngsModulusNormalized: 0.95],
            referenceRepair: [.temperamentIndex: 8.0, .youngsModulusNormalized: 0.14],
            constraints: [
                .parameterInWindow(address: .temperamentIndex, minVal: 7.8, maxVal: 8.2, label: "Engage Arabic Maqam Rast Quarter-Tone (Index 8)"),
                .parameterInWindow(address: .youngsModulusNormalized, minVal: 0.10, maxVal: 0.24, label: "Restore Red Cedar Soundboard Stiffness [0.10, 0.24]")
            ]
        )
    ]
}
