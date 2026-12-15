import Foundation

/// 【职责说明】：承载第二卷（M23 .. M44：连续介质薄板制琴、编钟双音、马林巴变截面底切、56 历史律学文献、Wilson 多胞体与 Tymoczko 轨形声部导进）共 22 节可执行大师实验课。
/// 【设计模式】：静态实验课卷册分区（Masterclass Treatise Labs Volume II）。
/// 【设计原则】：遵循单一职责原则（SRP），所有实验课均锚定真实物理声学文献与定量本征/粗糙度验收断言。
public enum MasterclassTreatiseLabsVolumeTwo {

    /// 第二卷全部 22 节大师实验课（M23 .. M44）
    public static let labs23To44: [MasterclassTreatiseLab] = [
        MasterclassTreatiseLab(
            number: 23,
            slug: "chladni-1787-kirchhoff-orthotropic-nodal-lines",
            wing: .continuumLuthieryAndMetallurgy,
            citation: "Ernst Florens Friedrich Chladni, Entdeckungen uber die Theorie des Klanges (1787)",
            title: "2D Orthotropic Kirchhoff-Love Plate Nodal Avoidance",
            equation: "D_x * w_xxxx + 2 * H * w_xxyy + D_y * w_yyyy + rho * h * w_tt = F * delta(x - x_0)",
            brief: "Striking a spruce plate at its geometric center (0.50, 0.50) lies squarely on the nodal cross of antisymmetric modes (2,1) and (1,2), starving the tone of warm octave-fifth coloration.",
            protocolText: "Select 2D Plate resonator (bodyKind = 1) and move strike point to golden off-center coordinates [0.28..0.38, 0.38..0.46] so Mode #2 gain >= 0.30.",
            anchorMechanismID: "horology-081-stradivari-1715-cremonese-tap-tones",
            uncalibrated: [.resonatorBodyKind: 1.0, .strikePositionX: 0.50, .strikePositionY: 0.50],
            calibrated: [.resonatorBodyKind: 1.0, .strikePositionX: 0.33, .strikePositionY: 0.42],
            constraints: [
                .parameterInWindow(address: .resonatorBodyKind, minVal: 0.9, maxVal: 1.1, label: "2D Kirchhoff plate resonator active"),
                .modalSpatialGainAtLeast(modeIndex: 1, minGain: 0.30, label: "Antisymmetric Mode #2 coupling >= 0.30")
            ]
        ),
        MasterclassTreatiseLab(
            number: 24,
            slug: "schelleng-1963-spruce-radiation-ratio",
            wing: .continuumLuthieryAndMetallurgy,
            citation: "John C. Schelleng, The Violin as a Circuit, JASA 35, 326 (1963)",
            title: "Schelleng Acoustic Radiation Ratio R = c_L / rho",
            equation: "R = sqrt(E_L / rho^3);  Alpine Spruce ~ 14.6 vs Heavy Brass ~ 0.42 m^4/(kg*s)",
            brief: "Soundboard dipole radiation power scales with (c_L / rho)^2; low-density high-stiffness Val di Fiemme spruce and aged Japanese Paulownia maximize sound projection per gram.",
            protocolText: "Tune tonewood elastic modulus into [0.26, 0.44] and elongate orthotropic aspect ratio into [1.50, 1.75].",
            anchorMechanismID: "horology-094-song-dynasty-paulownia-guqin-silk-overtones",
            uncalibrated: [.youngsModulusNormalized: 0.96, .plateAspectOrTension: 0.72],
            calibrated: [.youngsModulusNormalized: 0.34, .plateAspectOrTension: 1.64],
            constraints: [
                .parameterInWindow(address: .youngsModulusNormalized, minVal: 0.26, maxVal: 0.44, label: "Coniferous/Kiri tonewood modulus [26%, 44%]"),
                .parameterInWindow(address: .plateAspectOrTension, minVal: 1.50, maxVal: 1.75, label: "Orthotropic grain aspect [1.50, 1.75]")
            ]
        ),
        MasterclassTreatiseLab(
            number: 25,
            slug: "rayleigh-ritz-marimba-1-4-10-parabolic-arch",
            wing: .continuumLuthieryAndMetallurgy,
            citation: "b. H. Orduña-Bustamante, Nonuniform Beams with Harmonically Related Overtones, JASA (1991)",
            title: "Marimba 1 : 4.00 : 10.00 Parabolic Arch Undercut Voicing",
            equation: "det( K[h(x)^3] - omega^2 * M[h(x)] ) = 0  =>  (f_1 : f_2 : f_3) = (1 : 4 : 10)",
            brief: "An uncut uniform bar rings anharmonically at 1 : 2.756 : 5.404; carving a deep central arch to 30% thickness lowers f1 faster than f2 and f3, locking triple-harmonic octaves!",
            protocolText: "Engage Free-Bar mode (bodyKind = 0), soften yarn mallet hardness into [0.24, 0.40], and avoid the 0.224Mode-1 node so Mode #1 gain >= 0.45.",
            anchorMechanismID: "horology-084-concert-marimba-triple-harmonic-arch",
            uncalibrated: [.resonatorBodyKind: 0.0, .malletHardness: 0.92, .strikePositionX: 0.22],
            calibrated: [.resonatorBodyKind: 0.0, .malletHardness: 0.33, .strikePositionX: 0.48],
            constraints: [
                .parameterInWindow(address: .malletHardness, minVal: 0.24, maxVal: 0.40, label: "Cord-yarn mallet voicing [24%, 40%]"),
                .modalSpatialGainAtLeast(modeIndex: 0, minGain: 0.45, label: "Center arch fundamental gain >= 0.45")
            ]
        ),
        MasterclassTreatiseLab(
            number: 26,
            slug: "rossing-1982-timpani-kettle-bessel-air-loading",
            wing: .continuumLuthieryAndMetallurgy,
            citation: "Thomas D. Rossing, The Physics of Kettledrums, Scientific American (1982)",
            title: "Symphony Timpani Bessel (1,1)-(2,1)-(3,1) Kettle Coupling",
            equation: "J_m(alpha_mn) = 0;  Air-mass loading shifts (1.59 : 2.14 : 2.65) -> (1.00 : 1.50 : 1.99)",
            brief: "An ideal circular drumhead in vacuum has no pitch! Enclosing a copper kettle stifles radial (0,1) breathing while air inertia compresses azimuthal (1,1), (2,1), (3,1) modes into a harmonic fifth and octave.",
            protocolText: "Select Membrane mode (bodyKind = 2) and strike in the classical 1/4-radius normal-beating zone (Strike X in [0.18, 0.28]) with felt mallet <= 0.36.",
            anchorMechanismID: "horology-085-dresden-pedal-timpani-kettle-bessel",
            uncalibrated: [.resonatorBodyKind: 0.0, .strikePositionX: 0.50, .malletHardness: 0.88],
            calibrated: [.resonatorBodyKind: 2.0, .strikePositionX: 0.24, .malletHardness: 0.29],
            constraints: [
                .parameterInWindow(address: .resonatorBodyKind, minVal: 1.9, maxVal: 2.0, label: "Circular Bessel membrane active"),
                .parameterInWindow(address: .strikePositionX, minVal: 0.18, maxVal: 0.28, label: "Quarter-radius timpani beating spot")
            ]
        ),
        MasterclassTreatiseLab(
            number: 27,
            slug: "zeng-hou-yi-433bce-almond-bianzhong-dual-tone",
            wing: .continuumLuthieryAndMetallurgy,
            citation: "Chen Tong & Zheng Rongda, Acoustic Structure of Zeng Hou Yi Bells, Chinese J. Acoustics (1980)",
            title: "Zeng Hou Yi Almond Shell Sui (0 deg) vs Gu (45 deg) Nodal Split",
            equation: "Phi_Sui(theta) ~ cos(2*theta) [Nodes at +-45 deg];  Phi_Gu(theta) ~ sin(2*theta) [Nodes at 0,90 deg]",
            brief: "Breaking rotational symmetry into a pointed almond cross-section splits degenerate quadrupole bell doublets into two distinct pitches a third apart, while 6% lead globules damp clash!",
            protocolText: "Set high-tin bronze modulus (>= 0.82), moderate lead-damped decay into [2.1, 3.0] s, and excite Gu off-axis coordinates.",
            anchorMechanismID: "horology-086-zeng-hou-yi-sui-gu-bianzhong-433bce",
            uncalibrated: [.youngsModulusNormalized: 0.25, .modalDecaySeconds: 7.40],
            calibrated: [.youngsModulusNormalized: 0.88, .modalDecaySeconds: 2.60],
            constraints: [
                .parameterInWindow(address: .youngsModulusNormalized, minVal: 0.82, maxVal: 0.96, label: "Cu-Sn14-Pb6 bronze stiffness [82%, 96%]"),
                .parameterInWindow(address: .modalDecaySeconds, minVal: 2.10, maxVal: 3.00, label: "Lead-globule articulated decay [2.1s, 3.0s]")
            ]
        ),
        MasterclassTreatiseLab(
            number: 28,
            slug: "foppl-von-karman-opera-gong-pitch-glide",
            wing: .continuumLuthieryAndMetallurgy,
            citation: "Cyril Touze & Antoine Chaigne, Nonlinear Axisymmetric Vibrations of Gongs, JASA (2000)",
            title: "Foppl-von Karman Cubic Hardening vs Snap-Through Pitch Glide",
            equation: "q_ddot + 2*gamma*q_dot + omega_0^2 * q + alpha_2 * q^2 + beta_3 * q^3 = F(t)",
            brief: "Geometric mid-plane stretching creates cubic hardening (upward pitch sweep in Xiaoluo), whereas a shallow conical dome exhibits quadratic snap-through softening (downward pitch roar in Daluo)!",
            protocolText: "Select Membrane/Shell body (bodyKind = 2), apply firm mallet velocity/hardness in [0.65, 0.82], and extend decay >= 3.4 s.",
            anchorMechanismID: "horology-088-peking-opera-xiaoluo-daluo-glide-gong",
            uncalibrated: [.resonatorBodyKind: 0.0, .malletHardness: 0.15, .modalDecaySeconds: 0.80],
            calibrated: [.resonatorBodyKind: 2.0, .malletHardness: 0.72, .modalDecaySeconds: 3.90],
            constraints: [
                .parameterInWindow(address: .malletHardness, minVal: 0.65, maxVal: 0.82, label: "Nonlinear geometric-regime strike [65%, 82%]"),
                .parameterInWindow(address: .modalDecaySeconds, minVal: 3.40, maxVal: 6.50, label: "Bronze wave-cascade sustain >= 3.4 s")
            ]
        ),
        MasterclassTreatiseLab(
            number: 29,
            slug: "hemony-1644-minor-third-vs-eindhoven-major-third-bell",
            wing: .continuumLuthieryAndMetallurgy,
            citation: "Andre Lehr & A. J. G. Schoofs, Major-Third Bell Optimization via FEM, Acustica (1987)",
            title: "Flemish Minor-Third (6:5) vs Bulged Major-Third (5:4) Carillon",
            equation: "Hemony Partials: (0.5 : 1.0 : 1.20 : 1.50 : 2.00)  vs  Bulged Waist: (0.5 : 1.0 : 1.25 : 1.50 : 2.00)",
            brief: "Traditional concave bells naturally produce a 6:5 minor-third tierce that clashes against major-key triads; an outward waist bulge shifts the (2,1) ring partial up 70 cents to a 5:4 major third!",
            protocolText: "Set 5-Limit Just Intonation (index = 0) and tune plate aspect/profile bulge into [1.36, 1.48] so degree-2 major-third dyad roughness <= 0.26.",
            anchorMechanismID: "horology-073-eindhoven-major-third-bell-shell",
            uncalibrated: [.temperamentIndex: 9.0, .plateAspectOrTension: 2.35],
            calibrated: [.temperamentIndex: 0.0, .plateAspectOrTension: 1.41],
            constraints: [
                .parameterInWindow(address: .plateAspectOrTension, minVal: 1.36, maxVal: 1.48, label: "FEM waist-bulge aspect [1.36, 1.48]"),
                .scaleDegreeRoughnessAtMost(degreeIndex: 2, maxRoughness: 0.26, label: "Consonant major-third tierce roughness <= 0.26")
            ]
        ),
        MasterclassTreatiseLab(
            number: 30,
            slug: "helmholtz-stribeck-bow-schelleng-diagram",
            wing: .continuumLuthieryAndMetallurgy,
            citation: "Hermann von Helmholtz (1862) & John Schelleng Bowing Force Limits (1973)",
            title: "Helmholtz Stick-Slip Corner & Schelleng Minimum/Maximum Bow Force",
            equation: "F_min ~ Z_0 * v_b / (2 * beta * R_rosin)  <  F_bow  <  F_max ~ 2 * Z_0 * v_b / (beta * delta_mu)",
            brief: "Too little bow force slips into ghostly surface whistle (Sul Ponticello harmonics); excessive bow force crushes Helmholtz corner release into raucous subharmonic crunch!",
            protocolText: "Balance wet-rim/rosin excitation hardness into the clean Helmholtz window [0.34, 0.52] so spectral centroid lands in [650, 1750] Hz.",
            anchorMechanismID: "horology-091-franklin-1761-wet-finger-glass-armonica",
            uncalibrated: [.malletHardness: 0.96],
            calibrated: [.malletHardness: 0.40],
            constraints: [
                .parameterInWindow(address: .malletHardness, minVal: 0.34, maxVal: 0.52, label: "Schelleng clean Helmholtz force [34%, 52%]"),
                .hertzianSpectralCentroidWindow(minHz: 650.0, maxHz: 1750.0, label: "Singing crystal spectral centroid [650, 1750] Hz")
            ]
        ),
        MasterclassTreatiseLab(
            number: 31,
            slug: "climatic-hygroscopic-wood-vs-pitch-carbon-drift",
            wing: .continuumLuthieryAndMetallurgy,
            citation: "Voichita Bucur, Acoustics of Wood, Springer Series in Wood Science (2006)",
            title: "Tropical Humidity Tonewood Pitch Droop vs Composite Immunity",
            equation: "Delta_cents(RH) ~ -14.5 cents / +10% RH (Spruce)  vs  0.0 cents (Pitch-Carbon / B20 Bronze)",
            brief: "Hygroscopic bound-water uptake in wood cell walls adds mass while plasticizing hemicellulose matrix stiffness, dropping spruce soundboards flat while metal vibraphones shift purely thermally.",
            protocolText: "Stabilize composite modulus in [0.72, 0.84] and configure 3 : 5 : 8 : 9 : 12 concert ensemble rings (LCM = 360).",
            anchorMechanismID: "horology-096-arctic-pitch-carbon-cello-wolf-tmd",
            uncalibrated: [.youngsModulusNormalized: 0.18, .rotor3Sides: 7.0, .rotor4Sides: 11.0],
            calibrated: [.youngsModulusNormalized: 0.78, .rotor0Sides: 3.0, .rotor1Sides: 5.0, .rotor2Sides: 8.0, .rotor3Sides: 9.0, .rotor4Sides: 12.0],
            constraints: [
                .parameterInWindow(address: .youngsModulusNormalized, minVal: 0.72, maxVal: 0.84, label: "Pitch-carbon sandwich stiffness [72%, 84%]"),
                .polyrhythmCycleLcmRange(minLcm: 350, maxLcm: 370, label: "3:5:8:9:12 ensemble cycle = 360 pulses")
            ]
        ),
        MasterclassTreatiseLab(
            number: 32,
            slug: "den-hartog-cello-wolf-note-eliminator-tmd",
            wing: .continuumLuthieryAndMetallurgy,
            citation: "J. P. Den Hartog, Mechanical Vibrations (1956) & Schelleng Wolf Note (1963)",
            title: "Cello F#3 Wolf-Note Split & Den Hartog Tuned-Mass Damper",
            equation: "f_TMD / f_body = 1 / (1 + mu),  zeta_opt = sqrt[ 3*mu / (8*(1 + mu)) ]",
            brief: "When bowed string pitch crosses a high-Q body resonance, coupled modes split and stutter cyclically at 6–10 Hz; a brass-rubber wolf tube splits the impedance spike into two damped plateaus.",
            protocolText: "Moderate resonance decay into [2.2, 3.2] s and balance chamber wet mix <= 0.36 so C80 clarity >= +2.0 dB.",
            anchorMechanismID: "horology-096-arctic-pitch-carbon-cello-wolf-tmd",
            uncalibrated: [.modalDecaySeconds: 7.80, .soundboxFDNWetMix: 0.85],
            calibrated: [.modalDecaySeconds: 2.75, .soundboxFDNWetMix: 0.32],
            constraints: [
                .parameterInWindow(address: .modalDecaySeconds, minVal: 2.20, maxVal: 3.20, label: "TMD-stabilized body decay [2.2s, 3.2s]"),
                .schroederClarityC80AtLeast(minC80Db: 2.0, label: "Stutter-free articulation C80 >= +2.0 dB")
            ]
        ),
        MasterclassTreatiseLab(
            number: 33,
            slug: "raman-1921-tanpura-jawari-grazing-precursor",
            wing: .continuumLuthieryAndMetallurgy,
            citation: "C. V. Raman, On Some Indian Stringed Instruments, Proc. Indian Assoc. Cult. Sci. (1921)",
            title: "C. V. Raman Parabolic Jawari Grazing-Bridge Harmonic Cascade",
            equation: "y_bridge(x) = -x^2 / (2 * R_jawari)  =>  Moving wrap boundary generates n = 8..24 partials",
            brief: "Unlike a sharp European knife-edge nut, a gently curved bone Jawari surface causes the vibrating string to wrap and unwrap continually, pumping energy endlessly into shimmering upper partials.",
            protocolText: "Select Free-Bar/String waveguide body (bodyKind = 0) and adjust strike point near [0.20, 0.26] to excite high-order partial modes (Mode #3 gain >= 0.25).",
            anchorMechanismID: "horology-095-jawari-parabolic-bridge-tanpura-santur",
            uncalibrated: [.resonatorBodyKind: 2.0, .strikePositionX: 0.50],
            calibrated: [.resonatorBodyKind: 0.0, .strikePositionX: 0.22],
            constraints: [
                .parameterInWindow(address: .resonatorBodyKind, minVal: 0.0, maxVal: 0.1, label: "1D stiff dispersive resonator active"),
                .modalSpatialGainAtLeast(modeIndex: 2, minGain: 0.25, label: "Upper Jawari Mode #3 coupling >= 0.25")
            ]
        ),
        MasterclassTreatiseLab(
            number: 34,
            slug: "vibraphone-rotating-vane-helmholtz-pulling",
            wing: .continuumLuthieryAndMetallurgy,
            citation: "henri Winterhoff Deagan Patent (1922) & Rossing Acoustics of Percussion",
            title: "Vibraphone Butterfly-Vane Radiation AM & Pitch Pulling",
            equation: "L_tube = c / (4 * f_0) - 0.6133 * r;  Open vane boosts radiation +7 dB & shortens decay 2.4x",
            brief: "When the rotating vane opens the quarter-wave resonator tube, air radiation surges (+7 dB tremolo) while reactive cavity loading pulls bar frequency downward by 3.5 cents—and steals ring energy faster!",
            protocolText: "Set 7075-T6 alloy sustain into [3.8, 5.2] s with soft cord mallet hardness in [0.35, 0.48].",
            anchorMechanismID: "horology-090-deagan-imperial-butterfly-vibraphone",
            uncalibrated: [.modalDecaySeconds: 0.70, .malletHardness: 0.90],
            calibrated: [.modalDecaySeconds: 4.45, .malletHardness: 0.41],
            constraints: [
                .parameterInWindow(address: .modalDecaySeconds, minVal: 3.80, maxVal: 5.20, label: "7075-T6 aluminum sustain [3.8s, 5.2s]"),
                .parameterInWindow(address: .malletHardness, minVal: 0.35, maxVal: 0.48, label: "Wound cord mallet hardness [35%, 48%]")
            ]
        ),
        MasterclassTreatiseLab(
            number: 35,
            slug: "pythagorean-comma-vs-syntonic-didymus-comma",
            wing: .microtonalTreatiseAndOrbifolds,
            citation: "Archytas of Tarentum (390 BCE) & Gioseffo Zarlino Istitutioni Harmoniche (1558)",
            title: "Pythagorean Ditonic Comma (23.46c) vs Syntonic Comma (21.51c)",
            equation: "Comma_Pyth = (3/2)^12 / 2^7 = 531441/524288;  Comma_Synt = (3/2)^4 / (4 * 5/4) = 81/80",
            brief: "Four pure 3:2 fifths yield an 81:64 Pythagorean major third beating furiously (+21.51 cents sharp) against a pure 5:4 harmonic third; quarter-comma meantone tempers each fifth by 1/4 of 81:80.",
            protocolText: "Switch from sharp Pythagorean chain (index = 2) to 5-Limit Just Intonation (index = 0) on Free-Bar harmonics so degree-2 roughness drops <= 0.18.",
            anchorMechanismID: "horology-113-vicentino-1555-archicembalo-36-key",
            uncalibrated: [.temperamentIndex: 2.0, .resonatorBodyKind: 1.0],
            calibrated: [.temperamentIndex: 0.0, .resonatorBodyKind: 0.0],
            constraints: [
                .parameterInWindow(address: .temperamentIndex, minVal: 0.0, maxVal: 0.1, label: "Pure 5:4 third intonation selected"),
                .scaleDegreeRoughnessAtMost(degreeIndex: 2, maxRoughness: 0.18, label: "Beatless 5:4 major third roughness <= 0.18")
            ]
        ),
        MasterclassTreatiseLab(
            number: 36,
            slug: "zhu-zaiyu-1584-24-digit-twelfth-root-abacus",
            wing: .microtonalTreatiseAndOrbifolds,
            citation: "Zhu Zaiyu, Lu Xue Xin Shuo (Ming Dynasty Zhengzhou, 1584)",
            title: "Zhu Zaiyu 24-Digit Abacus Extraction of 2^(1/12) & Pipe Correction",
            equation: "L_n = L_0 / 2^(n/12),   D_n = D_0 / 2^(n/24)   (Simultaneous length & bore scaling!)",
            brief: "Half a century before Mersenne, Prince Zhu Zaiyu not only extracted 2^(1/12) = 1.059463094... on giant abaci, he discovered open bamboo pipes require 2^(1/24) bore narrowing to avoid flat octaves!",
            protocolText: "Engage 12-TET equal temperament (index = 10) and align binary-ternary 3 : 4 : 6 : 9 : 12 pitchpipe polygons (LCM = 36).",
            anchorMechanismID: "horology-114-zhu-zaiyu-1584-abacus-12-root-bamboo",
            uncalibrated: [.temperamentIndex: 7.0, .rotor3Sides: 7.0, .rotor4Sides: 11.0],
            calibrated: [.temperamentIndex: 10.0, .rotor0Sides: 3.0, .rotor1Sides: 4.0, .rotor2Sides: 6.0, .rotor3Sides: 9.0, .rotor4Sides: 12.0],
            constraints: [
                .parameterInWindow(address: .temperamentIndex, minVal: 9.9, maxVal: 10.0, label: "1584 Equal Temperament active"),
                .polyrhythmCycleLcmRange(minLcm: 36, maxLcm: 36, label: "12-Lu duodecimal cycle = 36 pulses")
            ]
        ),
        MasterclassTreatiseLab(
            number: 37,
            slug: "vicentino-huygens-fokker-31-edo-meantone-closure",
            wing: .microtonalTreatiseAndOrbifolds,
            citation: "Nicola Vicentino (1555), Christiaan Huygens (1691) & Adriaan Fokker (1945)",
            title: "31-EDO Quarter-Comma Meantone Closure & 7:4 Harmonic Seventh",
            equation: "31-EDO Step = 38.71 cents;  10 steps = 387.1c (5:4 = 386.3c);  25 steps = 967.7c (7:4 = 968.8c!)",
            brief: "Extending quarter-comma meantone past 12 notes closes almost miraculously at 31 steps: eliminating the howling G#-Eb wolf fifth while gifting a 1.1-cent-accurate 7:4 septimal seventh!",
            protocolText: "Select 7-Limit Septimal Just Intonation (index = 1) and configure 4 : 5 : 7 : 11 Fokker console pipes (LCM = 1,540).",
            anchorMechanismID: "horology-115-fokker-haarlem-31-tone-pipe-console",
            uncalibrated: [.temperamentIndex: 10.0, .rotor2Sides: 6.0, .rotor3Sides: 8.0],
            calibrated: [.temperamentIndex: 1.0, .rotor0Sides: 4.0, .rotor1Sides: 5.0, .rotor2Sides: 7.0, .rotor3Sides: 11.0],
            constraints: [
                .parameterInWindow(address: .temperamentIndex, minVal: 0.9, maxVal: 1.1, label: "Septimal 7:4 consonance active"),
                .polyrhythmCycleLcmRange(minLcm: 1500, maxLcm: 1580, label: "4:5:7:11 Fokker organ LCM = 1540")
            ]
        ),
        MasterclassTreatiseLab(
            number: 38,
            slug: "werckmeister-vallotti-young-key-color-contrast",
            wing: .microtonalTreatiseAndOrbifolds,
            citation: "Andreas Werckmeister, Musicalische Temperatur (Quedlinburg, 1691)",
            title: "Well-Temperament Key-Color Variance Without Wolf Fifths",
            equation: "Sum_{k=1}^{12} Delta_fifth(k) = -23.46 cents;  C-Major Third = 390.2c vs F#-Major = 407.8c",
            brief: "Unlike uniform 12-TET (400c everywhere), Baroque circular well-temperaments distribute the Pythagorean comma unevenly across C-G-D-A and B-F#, painting home keys luminous and remote keys fiery.",
            protocolText: "Activate Werckmeister III (1691) well-temperament (index = 3) and tune baroque plectrum hardness into [0.58, 0.76].",
            anchorMechanismID: "horology-02-geneva-minute-repeater",
            uncalibrated: [.temperamentIndex: 10.0, .malletHardness: 0.16],
            calibrated: [.temperamentIndex: 3.0, .malletHardness: 0.68],
            constraints: [
                .parameterInWindow(address: .temperamentIndex, minVal: 2.9, maxVal: 3.1, label: "Werckmeister III circular tuning active"),
                .parameterInWindow(address: .malletHardness, minVal: 0.58, maxVal: 0.76, label: "Quill/brass plectrum brightness [58%, 76%]")
            ]
        ),
        MasterclassTreatiseLab(
            number: 39,
            slug: "erv-wilson-clough-myhill-moment-of-symmetry",
            wing: .microtonalTreatiseAndOrbifolds,
            citation: "Erv Wilson (1975) & John Clough / Gerald Myhill, J. Music Theory 30 (1986)",
            title: "Moment of Symmetry (MOS) & Myhill's Two-Size Property",
            equation: "Generator g mod P  ->  Scale sizes N where every generic interval spans <= 2 specific sizes (L, s)",
            brief: "Stacking a single generator modulo period produces a well-formed MOS scale (like 5-note pentatonic, 7-note diatonic, 12-note chromatic, 17-note Arabic, 19/31 meantone) only at Stern-Brocot denominators!",
            protocolText: "Engage Arabic Maqam Rast microtonal lattice (index = 8) across 3 : 5 : 7 : 8 : 11 MOS cardinalities.",
            anchorMechanismID: "horology-121-zalzal-baghdad-27-22-neutral-oud",
            uncalibrated: [.temperamentIndex: 10.0, .rotor2Sides: 4.0, .rotor4Sides: 0.0],
            calibrated: [.temperamentIndex: 8.0, .rotor0Sides: 3.0, .rotor1Sides: 5.0, .rotor2Sides: 7.0, .rotor3Sides: 8.0, .rotor4Sides: 11.0],
            constraints: [
                .parameterInWindow(address: .temperamentIndex, minVal: 7.9, maxVal: 8.1, label: "Maqam Rast microtonal MOS active"),
                .polyrhythmCycleLcmRange(minLcm: 9200, maxLcm: 9300, label: "3:5:7:8:11 MOS cycle = 9240 pulses")
            ]
        ),
        MasterclassTreatiseLab(
            number: 40,
            slug: "wilson-cps-octahedral-hexany-centerless-triads",
            wing: .microtonalTreatiseAndOrbifolds,
            citation: "Erv Wilson, The Hexany and Combination Product Sets (1965–1976)",
            title: "Octahedral CPS Hexany (4 Choose 2) Centerless Harmony",
            equation: "Factors {1, 3, 5, 7} -> {1*3, 1*5, 1*7, 3*5, 3*7, 5*7} = 6 Vertices, 8 Just Triad Faces",
            brief: "Multiplying k-tuples from n prime factors builds symmetric polytope scales where every Otonal triad shares three edges with Utonal mirror triads—dethroning a single hegemonic root note!",
            protocolText: "Select 7-Limit Septimal Just Intonation (index = 1) and set 3 : 5 : 6 : 7 Hexany rotor geometry (LCM = 210).",
            anchorMechanismID: "horology-117-erv-wilson-1-3-5-7-octahedral-hexany",
            uncalibrated: [.temperamentIndex: 10.0, .rotor0Sides: 4.0, .rotor1Sides: 4.0, .rotor2Sides: 4.0, .rotor3Sides: 0.0],
            calibrated: [.temperamentIndex: 1.0, .rotor0Sides: 3.0, .rotor1Sides: 5.0, .rotor2Sides: 6.0, .rotor3Sides: 7.0],
            constraints: [
                .parameterInWindow(address: .temperamentIndex, minVal: 0.9, maxVal: 1.1, label: "1-3-5-7 Septimal Hexany tuning active"),
                .polyrhythmCycleLcmRange(minLcm: 205, maxLcm: 215, label: "3:5:6:7 Hexany cycle = 210 pulses")
            ]
        ),
        MasterclassTreatiseLab(
            number: 41,
            slug: "harry-partch-11-limit-tonality-diamond-duality",
            wing: .microtonalTreatiseAndOrbifolds,
            citation: "Harry Partch, Genesis of a Music, 2nd Ed. (Da Capo Press, 1949/1974)",
            title: "Partch 11-Limit Otonality / Utonality Diamond & Pyrex Bowls",
            equation: "R(i, j) = Odd_i / Odd_j  mod 2,   Odd in {1, 3, 5, 7, 9, 11}  ->  29 Unique Pitch Classes",
            brief: "Partch arrayed overtone series (Otonalities) along NE diagonals and undertone reciprocals (Utonalities) along SE diagonals, forging 43-tone corporeal microtonality on cut Pyrex carboys.",
            protocolText: "Activate 5 : 7 : 9 : 11 odd-identity rotors (LCM = 3,465) over 2D Pyrex Plate modes (bodyKind = 1).",
            anchorMechanismID: "horology-116-partch-43-tone-cloud-chamber-diamond",
            uncalibrated: [.resonatorBodyKind: 0.0, .rotor0Sides: 4.0, .rotor1Sides: 6.0, .rotor2Sides: 8.0, .rotor3Sides: 0.0],
            calibrated: [.resonatorBodyKind: 1.0, .rotor0Sides: 5.0, .rotor1Sides: 7.0, .rotor2Sides: 9.0, .rotor3Sides: 11.0],
            constraints: [
                .parameterInWindow(address: .resonatorBodyKind, minVal: 0.9, maxVal: 1.1, label: "Pyrex Cloud-Chamber plate active"),
                .polyrhythmCycleLcmRange(minLcm: 3460, maxLcm: 3470, label: "5:7:9:11 odd-identity LCM = 3465")
            ]
        ),
        MasterclassTreatiseLab(
            number: 42,
            slug: "fokker-unison-vector-periodicity-block-hnf",
            wing: .microtonalTreatiseAndOrbifolds,
            citation: "Adriaan D. Fokker, Unison Vectors and Periodicity Blocks in the 3-D (3,5,7)-Lattice (1969)",
            title: "Fokker 2D/3D Unison-Vector Periodicity Block & HNF Determinant",
            equation: "N_pitches = |det([u_1, u_2])|;   e.g. Syntonic [4,-1] & Diesis [0,3] -> |det| = 12 Just Pitches!",
            brief: "Tempering out two unison-comma vectors quotients the infinite Euler (3,5) just-intonation lattice into a finite parallelogram tile containing exactly |det(U)| circulating pitches!",
            protocolText: "Lock 5-Limit Just Intonation (index = 0) and set 12-pitch block cycle rotors 3 : 4 : 6 : 12 (LCM = 12).",
            anchorMechanismID: "horology-03-neuchatel-guilloche-trio",
            uncalibrated: [.temperamentIndex: 9.0, .rotor0Sides: 5.0, .rotor1Sides: 7.0, .rotor2Sides: 11.0, .rotor3Sides: 0.0],
            calibrated: [.temperamentIndex: 0.0, .rotor0Sides: 3.0, .rotor1Sides: 4.0, .rotor2Sides: 6.0, .rotor3Sides: 12.0],
            constraints: [
                .parameterInWindow(address: .temperamentIndex, minVal: 0.0, maxVal: 0.1, label: "Euler (3,5) 5-Limit lattice active"),
                .polyrhythmCycleLcmRange(minLcm: 12, maxLcm: 12, label: "12-tile Periodicity Block LCM = 12")
            ]
        ),
        MasterclassTreatiseLab(
            number: 43,
            slug: "tymoczko-chord-orbifold-comma-pump-geodesic",
            wing: .microtonalTreatiseAndOrbifolds,
            citation: "Dmitri Tymoczko, The Geometry of Musical Chords, Science 313, 72–74 (2006)",
            title: "Tymoczko Mobius/Prism Chord Orbifold & Syntonic Comma Pump",
            equation: "d_min(A, B) = min_{sigma in S_N} || A - sigma(B) ||_{T^N};   C->F->Dm->G->C drifts -21.51c in JI!",
            brief: "N-note chords inhabit the quotient orbifold T^N / S_N twisted by permutation identifications; cycling pure triads C -> F -> Dm -> G -> C pumps pitch downward by one 81:80 comma per loop unless tempered!",
            protocolText: "Engage circular Werckmeister III (index = 3) to close the syntonic comma pump while keeping modal decay in [2.2, 3.6] s.",
            anchorMechanismID: "horology-058-breguet-marie-antoinette-perp-repeater",
            uncalibrated: [.temperamentIndex: 2.0, .modalDecaySeconds: 0.35],
            calibrated: [.temperamentIndex: 3.0, .modalDecaySeconds: 3.00],
            constraints: [
                .parameterInWindow(address: .temperamentIndex, minVal: 2.9, maxVal: 3.1, label: "Closed-orbit circular temperament active"),
                .parameterInWindow(address: .modalDecaySeconds, minVal: 2.20, maxVal: 3.60, label: "Balanced contrapuntal sustain [2.2s, 3.6s]")
            ]
        ),
        MasterclassTreatiseLab(
            number: 44,
            slug: "bohlen-pierce-sethares-spectrum-scale-duality",
            wing: .microtonalTreatiseAndOrbifolds,
            citation: "Heinz Bohlen (1972), John Pierce (1984) & William Sethares Tuning Timbre Spectrum Scale (1998)",
            title: "Bohlen-Pierce 3:1 Tritave & Odd-Harmonic Consonance Lock",
            equation: "Period = 3/1 (1901.96 cents),  13-EDT Step = 146.30 cents;  Odd Partials {f, 3f, 5f, 7f, 9f}",
            brief: "Standard 2:1 octaves clash fiercely when played with odd-harmonic clarinets or free bars stretched to 3:1; Bohlen-Pierce 3:5:7 triads lock directly into Plomp-Levelt consonance valleys of odd spectra!",
            protocolText: "Activate Bohlen-Pierce 3:1 Tritave (index = 9) on Free-Bar resonator (bodyKind = 0) across odd-prime 3 : 5 : 7 : 9 : 11 cages.",
            anchorMechanismID: "horology-119-bohlen-pierce-13-edt-lambda-clarinet",
            uncalibrated: [.temperamentIndex: 10.0, .resonatorBodyKind: 2.0],
            calibrated: [.temperamentIndex: 9.0, .resonatorBodyKind: 0.0],
            constraints: [
                .parameterInWindow(address: .temperamentIndex, minVal: 8.9, maxVal: 9.1, label: "Bohlen-Pierce 3:1 Tritave active"),
                .parameterInWindow(address: .resonatorBodyKind, minVal: 0.0, maxVal: 0.1, label: "Free-bar odd-mode resonator active")
            ]
        )
    ]
}
