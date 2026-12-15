import Foundation

/// 【职责说明】：承载编号 `#33 ~ #48` 的巴洛克行星齿轮家族（Baroque Planetary Epicycle）与微音律耦合摆场家族（Microtonal Coupled Pendulum），并提供统一的 48 机芯权威检索总表 `CuratedHorologyCatalog`。
/// 【设计模式】：静态领域数据分区切片与不可变注册表（Curated Mechanism Partition III & Master Registry）。
/// 【设计原则】：遵循单一职责原则（SRP）与开闭原则（OCP），对外提供零副作用的 48 套出厂机芯按 ID、编号、家族及关键词检索服务。
public enum CuratedBaroqueAndAvantCatalog {
    /// 编号 `#33 ~ #40`：巴洛克羽管键琴与 5 轮周转行星齿轮啮合机芯组（`topology == 1`）
    public static let baroquePlanetaryPresets: [HorologyMechanismPreset] = [
        HorologyMechanismPreset(
            id: "horology-33-leipzig-planetary-invention", number: 33, title: "Leipzig Epicyclic Invention",
            subtitle: "4 : 3 : 5 : 6 : 8 Willis Planetary & Werckmeister Spruce", family: .baroquePlanetary, materialID: "mat-04-engelmann-spruce",
            provenance: "Sun gear and four meshing planets orbit inside a fixed ring annulus, driving crisp plectrum strikes across an Alpine Engelmann spruce soundboard.",
            tempo: 104.0, rootMidi: 60, temperament: .werckmeisterIII, topology: 1,
            sides: (4, 3, 5, 6, 8), motionRate: 1.05, tilt: (0.04, 0.32), vortexWell: 0.81,
            bodyKind: 1, modulus: 0.19, aspect: 1.68, mallet: 0.81, strike: (0.19, 0.31), decaySec: 2.25,
            bubbleMix: 0.00, boxSize: 0.49, wetMix: 0.31, masterGain: 0.85,
            marbles: [
                MechanismMarbleOrbitSpec(rotor: 0, profile: 3, px: 0.04, py: 0.04, vx: 0.45, vy: -0.32, spin: 6.5),
                MechanismMarbleOrbitSpec(rotor: 1, profile: 1, px: 0.05, py: -0.04, vx: -0.44, vy: 0.35, spin: -7.0),
                MechanismMarbleOrbitSpec(rotor: 2, profile: 2, px: -0.05, py: 0.05, vx: 0.42, vy: 0.38, spin: 5.8),
                MechanismMarbleOrbitSpec(rotor: 3, profile: 3, px: 0.04, py: -0.05, vx: -0.40, vy: -0.37, spin: -6.2),
                MechanismMarbleOrbitSpec(rotor: 4, profile: 1, px: -0.05, py: -0.04, vx: 0.38, vy: 0.41, spin: 7.4)
            ]
        ),
        HorologyMechanismPreset(
            id: "horology-34-antwerp-ruckers-virginal", number: 34, title: "Antwerp Ruckers Virginal",
            subtitle: "3 : 4 : 5 : 7 : 9 Flemish Harpsichord & Quill Attack", family: .baroquePlanetary, materialID: "mat-05-sitka-spruce",
            provenance: "Modeled after 17th-century Antwerp double-virginal soundboards excited by bright crow-quill Hertzian impulses in epicyclic counter-rotation.",
            tempo: 112.0, rootMidi: 62, temperament: .werckmeisterIII, topology: 1,
            sides: (3, 4, 5, 7, 9), motionRate: 1.10, tilt: (-0.05, 0.30), vortexWell: 0.83,
            bodyKind: 1, modulus: 0.23, aspect: 1.78, mallet: 0.87, strike: (0.16, 0.29), decaySec: 1.95,
            bubbleMix: 0.00, boxSize: 0.43, wetMix: 0.28, masterGain: 0.84,
            marbles: [
                MechanismMarbleOrbitSpec(rotor: 0, profile: 1, px: 0.04, py: -0.03, vx: 0.49, vy: 0.34, spin: 8.2),
                MechanismMarbleOrbitSpec(rotor: 1, profile: 3, px: -0.04, py: 0.05, vx: -0.47, vy: -0.36, spin: -7.8),
                MechanismMarbleOrbitSpec(rotor: 2, profile: 1, px: 0.05, py: 0.04, vx: -0.43, vy: 0.39, spin: 6.9),
                MechanismMarbleOrbitSpec(rotor: 3, profile: 2, px: -0.05, py: -0.04, vx: 0.41, vy: -0.40, spin: -8.5),
                MechanismMarbleOrbitSpec(rotor: 4, profile: 3, px: 0.03, py: 0.05, vx: -0.39, vy: 0.43, spin: 7.1)
            ],
            edges: [MechanismEdgeModeOverride(rotor: 3, edge: 2, mode: 2), MechanismEdgeModeOverride(rotor: 4, edge: 4, mode: 1)]
        ),
        HorologyMechanismPreset(
            id: "horology-35-prague-astronomical-orrery", number: 35, title: "Prague Astronomical Orrery",
            subtitle: "5 : 3 : 4 : 7 : 11 Zodiac Gear Train & Carillon Brass", family: .baroquePlanetary, materialID: "mat-17-horological-brass",
            provenance: "Inspired by medieval Bohemian astronomical clockwork where planetary pinionsmesh against an external zodiac gear ring.",
            tempo: 92.0, rootMidi: 57, temperament: .pythagorean, topology: 1,
            sides: (5, 3, 4, 7, 11), motionRate: 0.96, tilt: (0.06, 0.34), vortexWell: 0.85,
            bodyKind: 0, modulus: 0.81, aspect: 1.26, mallet: 0.73, strike: (0.24, 0.36), decaySec: 3.25,
            bubbleMix: 0.00, boxSize: 0.65, wetMix: 0.39, masterGain: 0.82,
            marbles: [
                MechanismMarbleOrbitSpec(rotor: 0, profile: 4, px: 0.04, py: 0.05, vx: 0.44, vy: -0.31, spin: 7.0),
                MechanismMarbleOrbitSpec(rotor: 1, profile: 3, px: -0.04, py: 0.04, vx: -0.42, vy: 0.34, spin: -6.4),
                MechanismMarbleOrbitSpec(rotor: 2, profile: 3, px: 0.05, py: -0.04, vx: 0.40, vy: 0.36, spin: 5.9),
                MechanismMarbleOrbitSpec(rotor: 3, profile: 2, px: -0.04, py: -0.05, vx: -0.38, vy: -0.39, spin: -7.6),
                MechanismMarbleOrbitSpec(rotor: 4, profile: 4, px: 0.05, py: 0.03, vx: 0.37, vy: 0.42, spin: 8.3)
            ]
        ),
        HorologyMechanismPreset(
            id: "horology-36-cremona-archtop-lute-planetary", number: 36, title: "Cremona Archtop Theorbo",
            subtitle: "6 : 3 : 4 : 5 : 8 Bosnian Flamed Maple & Cedar Box", family: .baroquePlanetary, materialID: "mat-07-flamed-maple",
            provenance: "Warm Italian archtop maple and red cedar soundbox resonance driven by gentle cork and jade marbles inside a planetary carrier.",
            tempo: 84.0, rootMidi: 53, temperament: .fiveLimitJust, topology: 1,
            sides: (6, 3, 4, 5, 8), motionRate: 0.91, tilt: (-0.03, 0.29), vortexWell: 0.79,
            bodyKind: 1, modulus: 0.32, aspect: 1.58, mallet: 0.36, strike: (0.36, 0.45), decaySec: 2.45,
            bubbleMix: 0.06, boxSize: 0.51, wetMix: 0.34, masterGain: 0.87,
            marbles: [
                MechanismMarbleOrbitSpec(rotor: 0, profile: 0, px: 0.04, py: -0.04, vx: 0.41, vy: 0.30, spin: 4.2),
                MechanismMarbleOrbitSpec(rotor: 1, profile: 2, px: -0.05, py: 0.03, vx: -0.40, vy: -0.32, spin: -4.8),
                MechanismMarbleOrbitSpec(rotor: 2, profile: 0, px: 0.04, py: 0.05, vx: -0.38, vy: 0.35, spin: 3.9),
                MechanismMarbleOrbitSpec(rotor: 3, profile: 2, px: -0.04, py: -0.04, vx: 0.37, vy: -0.36, spin: -5.1),
                MechanismMarbleOrbitSpec(rotor: 4, profile: 0, px: 0.05, py: -0.03, vx: 0.35, vy: 0.38, spin: 4.5)
            ]
        ),
        HorologyMechanismPreset(
            id: "horology-37-versailles-automaton-clavichord", number: 37, title: "Versailles Automaton",
            subtitle: "4 : 5 : 6 : 7 : 10 Brass Tangent & Cedar Soundboard", family: .baroquePlanetary, materialID: "mat-03-western-red-cedar",
            provenance: "18th-century court musical automaton combining low-density red cedar plate warmth with metallic brass tangent strikes.",
            tempo: 98.0, rootMidi: 64, temperament: .werckmeisterIII, topology: 1,
            sides: (4, 5, 6, 7, 10), motionRate: 1.02, tilt: (0.05, 0.33), vortexWell: 0.82,
            bodyKind: 1, modulus: 0.14, aspect: 1.74, mallet: 0.72, strike: (0.22, 0.35), decaySec: 2.10,
            bubbleMix: 0.02, boxSize: 0.46, wetMix: 0.32, masterGain: 0.85,
            marbles: [
                MechanismMarbleOrbitSpec(rotor: 0, profile: 3, px: -0.04, py: 0.04, vx: 0.46, vy: -0.33, spin: 6.1),
                MechanismMarbleOrbitSpec(rotor: 1, profile: 1, px: 0.05, py: -0.03, vx: -0.44, vy: 0.36, spin: -6.7),
                MechanismMarbleOrbitSpec(rotor: 2, profile: 2, px: -0.04, py: -0.05, vx: 0.42, vy: 0.37, spin: 5.4),
                MechanismMarbleOrbitSpec(rotor: 3, profile: 3, px: 0.04, py: 0.04, vx: -0.40, vy: -0.38, spin: -7.2),
                MechanismMarbleOrbitSpec(rotor: 4, profile: 1, px: -0.05, py: 0.03, vx: 0.38, vy: 0.40, spin: 6.8)
            ],
            edges: [MechanismEdgeModeOverride(rotor: 4, edge: 2, mode: 1), MechanismEdgeModeOverride(rotor: 4, edge: 7, mode: 2)]
        ),
        HorologyMechanismPreset(
            id: "horology-38-delft-belfry-epicycle-carillon", number: 38, title: "Delft Belfry Epicycle",
            subtitle: "3 : 5 : 6 : 8 : 9 High-Tin Cast Carillon Tower", family: .baroquePlanetary, materialID: "mat-20-carillon-cast-bronze",
            provenance: "Pinned brass carillon barrel driving planetary bell clappers inside a lofty Dutch brick belfry with deep 8x8 FDN diffusion.",
            tempo: 88.0, rootMidi: 61, temperament: .werckmeisterIII, topology: 1,
            sides: (3, 5, 6, 8, 9), motionRate: 0.95, tilt: (-0.06, 0.35), vortexWell: 0.86,
            bodyKind: 2, modulus: 0.91, aspect: 1.31, mallet: 0.79, strike: (0.21, 0.32), decaySec: 4.65,
            bubbleMix: 0.00, boxSize: 0.87, wetMix: 0.51, masterGain: 0.80,
            marbles: [
                MechanismMarbleOrbitSpec(rotor: 0, profile: 4, px: 0.04, py: 0.03, vx: 0.45, vy: -0.32, spin: 7.9),
                MechanismMarbleOrbitSpec(rotor: 1, profile: 3, px: -0.04, py: 0.05, vx: -0.43, vy: 0.35, spin: -8.1),
                MechanismMarbleOrbitSpec(rotor: 2, profile: 4, px: 0.05, py: -0.04, vx: 0.41, vy: 0.37, spin: 6.6),
                MechanismMarbleOrbitSpec(rotor: 3, profile: 3, px: -0.05, py: -0.03, vx: -0.39, vy: -0.39, spin: -7.4),
                MechanismMarbleOrbitSpec(rotor: 4, profile: 2, px: 0.03, py: 0.05, vx: 0.37, vy: 0.41, spin: 8.7)
            ]
        ),
        HorologyMechanismPreset(
            id: "horology-39-vienna-blackwood-chalumeau-gear", number: 39, title: "Viennese Grenadilla Gear",
            subtitle: "5 : 4 : 6 : 7 : 8 Dense Mozambique Blackwood Bars", family: .baroquePlanetary, materialID: "mat-10-african-blackwood",
            provenance: "Woodwind-grade Mozambique grenadilla free-bars excited by planetary satellites in woody, articulate chamber acoustics.",
            tempo: 108.0, rootMidi: 59, temperament: .fiveLimitJust, topology: 1,
            sides: (5, 4, 6, 7, 8), motionRate: 1.07, tilt: (0.04, 0.31), vortexWell: 0.80,
            bodyKind: 0, modulus: 0.48, aspect: 1.40, mallet: 0.56, strike: (0.29, 0.41), decaySec: 1.85,
            bubbleMix: 0.04, boxSize: 0.37, wetMix: 0.27, masterGain: 0.86,
            marbles: [
                MechanismMarbleOrbitSpec(rotor: 0, profile: 2, px: 0.04, py: -0.04, vx: 0.48, vy: 0.34, spin: 5.5),
                MechanismMarbleOrbitSpec(rotor: 1, profile: 0, px: -0.04, py: 0.04, vx: -0.46, vy: -0.35, spin: -5.9),
                MechanismMarbleOrbitSpec(rotor: 2, profile: 2, px: 0.05, py: 0.03, vx: -0.43, vy: 0.38, spin: 6.3),
                MechanismMarbleOrbitSpec(rotor: 3, profile: 3, px: -0.04, py: -0.05, vx: 0.41, vy: -0.37, spin: -6.0),
                MechanismMarbleOrbitSpec(rotor: 4, profile: 2, px: 0.03, py: -0.04, vx: 0.39, vy: 0.40, spin: 5.2)
            ]
        ),
        HorologyMechanismPreset(
            id: "horology-40-venetian-glass-planetary-concerto", number: 40, title: "Murano Epicyclic Concerto",
            subtitle: "4 : 3 : 5 : 9 : 12 Crystal Sun & Four Euclidean Satellites", family: .baroquePlanetary, materialID: "mat-13-lead-crystal-harmonica",
            provenance: "Venetian crystal planetary mechanism with star-indented Euclidean satellite gears and sparkling 7-Limit baroque harmonic sevenths.",
            tempo: 100.0, rootMidi: 65, temperament: .sevenLimitJust, topology: 1,
            sides: (4, 3, 5, 9, 12), motionRate: 1.03, tilt: (-0.04, 0.32), vortexWell: 0.84,
            bodyKind: 1, modulus: 0.64, aspect: 1.46, mallet: 0.63, strike: (0.25, 0.37), decaySec: 3.30,
            bubbleMix: 0.24, boxSize: 0.58, wetMix: 0.41, masterGain: 0.83,
            marbles: [
                MechanismMarbleOrbitSpec(rotor: 0, profile: 1, px: 0.04, py: 0.04, vx: 0.47, vy: -0.33, spin: 9.2),
                MechanismMarbleOrbitSpec(rotor: 1, profile: 5, px: -0.05, py: 0.03, vx: -0.45, vy: 0.36, spin: -10.4),
                MechanismMarbleOrbitSpec(rotor: 2, profile: 1, px: 0.04, py: -0.05, vx: 0.43, vy: 0.38, spin: 8.8),
                MechanismMarbleOrbitSpec(rotor: 3, profile: 2, px: -0.04, py: -0.04, vx: -0.40, vy: -0.39, spin: -9.5),
                MechanismMarbleOrbitSpec(rotor: 4, profile: 5, px: 0.05, py: 0.03, vx: 0.38, vy: 0.42, spin: 11.0)
            ],
            euclidean: [
                MechanismEuclideanRotorSpec(rotor: 3, pulses: 5, steps: 9, star: 0.18),
                MechanismEuclideanRotorSpec(rotor: 4, pulses: 7, steps: 12, star: 0.20)
            ]
        )
    ]

    /// 编号 `#41 ~ #48`：微音律耦合摆场与奇异倍频先锋机芯组（`topology == 2` 及跨律制实验）
    public static let microtonalPendulumPresets: [HorologyMechanismPreset] = [
        HorologyMechanismPreset(
            id: "horology-41-bohlen-pierce-tritave-pendulum", number: 41, title: "Bohlen-Pierce 3:1 Tritave",
            subtitle: "3 : 5 : 7 : 9 Odd-Harmonic Free Bar & Lissajous Gravity", family: .microtonalPendulum, materialID: "mat-15-fused-quartz-silica",
            provenance: "Replaces the 2:1 octave with the 3:1 tritave (1902 cents), pairing 3-5-7-9 odd integer ratios with center-struck free bars that suppress even modes.",
            tempo: 92.0, rootMidi: 56, temperament: .bohlenPierceTritave, topology: 2,
            sides: (3, 5, 7, 9, 0), motionRate: 0.98, tilt: (0.22, 0.35), vortexWell: 0.67,
            bodyKind: 0, modulus: 0.73, aspect: 1.14, mallet: 0.59, strike: (0.50, 0.50), decaySec: 3.60,
            bubbleMix: 0.14, boxSize: 0.66, wetMix: 0.44, masterGain: 0.83,
            marbles: [
                MechanismMarbleOrbitSpec(rotor: 0, profile: 5, px: 0.06, py: 0.07, vx: 0.48, vy: -0.35, spin: 12.5),
                MechanismMarbleOrbitSpec(rotor: 1, profile: 1, px: -0.15, py: 0.11, vx: -0.45, vy: 0.39, spin: -11.8),
                MechanismMarbleOrbitSpec(rotor: 2, profile: 5, px: 0.22, py: -0.16, vx: 0.41, vy: 0.44, spin: 13.4),
                MechanismMarbleOrbitSpec(rotor: 3, profile: 3, px: -0.31, py: 0.21, vx: -0.38, vy: -0.42, spin: -10.9)
            ]
        ),
        HorologyMechanismPreset(
            id: "horology-42-partch-septimal-diamond-pendulum", number: 42, title: "Septimal Tonality Diamond",
            subtitle: "4 : 5 : 7 : 11 7-Limit Harmonic Seventh & Padauk Bars", family: .microtonalPendulum, materialID: "mat-08-african-padauk",
            provenance: "Homage to Harry Partch's 7-Limit diamond marimbas where subminor thirds (7/6) and harmonic sevenths (7/4) lock without equal-tempered beating.",
            tempo: 96.0, rootMidi: 54, temperament: .sevenLimitJust, topology: 2,
            sides: (4, 5, 7, 11, 0), motionRate: 1.02, tilt: (-0.18, 0.33), vortexWell: 0.71,
            bodyKind: 0, modulus: 0.37, aspect: 1.45, mallet: 0.41, strike: (0.31, 0.43), decaySec: 2.35,
            bubbleMix: 0.08, boxSize: 0.52, wetMix: 0.35, masterGain: 0.86,
            marbles: [
                MechanismMarbleOrbitSpec(rotor: 0, profile: 2, px: -0.05, py: 0.08, vx: 0.50, vy: -0.34, spin: 6.4),
                MechanismMarbleOrbitSpec(rotor: 1, profile: 0, px: 0.14, py: -0.11, vx: -0.46, vy: 0.38, spin: -5.8),
                MechanismMarbleOrbitSpec(rotor: 2, profile: 2, px: -0.23, py: 0.17, vx: 0.42, vy: 0.43, spin: 7.2),
                MechanismMarbleOrbitSpec(rotor: 3, profile: 3, px: 0.32, py: -0.22, vx: -0.39, vy: -0.41, spin: -6.9)
            ]
        ),
        HorologyMechanismPreset(
            id: "horology-43-cairo-rast-oud-pendulum", number: 43, title: "Cairo Maqam Rast Pendulum",
            subtitle: "3 : 4 : 7 : 10 Quarter-Tone Neutral Thirds & Cedar Plate", family: .microtonalPendulum, materialID: "mat-03-western-red-cedar",
            provenance: "Coupled 3:2 Lissajous pendulum field sweeping across quarter-tone Zalzalian neutral thirds (27/22) on a resonant cedar oud soundboard.",
            tempo: 88.0, rootMidi: 58, temperament: .arabicMaqamRast, topology: 2,
            sides: (3, 4, 7, 10, 0), motionRate: 0.94, tilt: (0.21, 0.31), vortexWell: 0.65,
            bodyKind: 1, modulus: 0.14, aspect: 1.62, mallet: 0.52, strike: (0.28, 0.39), decaySec: 2.55,
            bubbleMix: 0.26, boxSize: 0.57, wetMix: 0.39, masterGain: 0.86,
            marbles: [
                MechanismMarbleOrbitSpec(rotor: 0, profile: 0, px: 0.06, py: -0.06, vx: 0.45, vy: 0.33, spin: 7.5),
                MechanismMarbleOrbitSpec(rotor: 1, profile: 2, px: -0.14, py: 0.12, vx: -0.43, vy: -0.36, spin: -8.1),
                MechanismMarbleOrbitSpec(rotor: 2, profile: 1, px: 0.21, py: 0.16, vx: -0.39, vy: 0.42, spin: 6.8),
                MechanismMarbleOrbitSpec(rotor: 3, profile: 2, px: -0.30, py: -0.20, vx: 0.37, vy: 0.40, spin: -7.3)
            ],
            edges: [MechanismEdgeModeOverride(rotor: 3, edge: 2, mode: 4), MechanismEdgeModeOverride(rotor: 3, edge: 7, mode: 2)]
        ),
        HorologyMechanismPreset(
            id: "horology-44-foucault-obsidian-vortex", number: 44, title: "Foucault Obsidian Pendulum",
            subtitle: "5 : 7 : 9 : 12 High-Spin Magnus Deflection & Titanium", family: .microtonalPendulum, materialID: "mat-21-grade5-titanium-shell",
            provenance: "Ultra-high-spin obsidian marbles curve through curved Magnus trajectories inside a precessing Foucault gravity vector.",
            tempo: 106.0, rootMidi: 61, temperament: .sevenLimitJust, topology: 2,
            sides: (5, 7, 9, 12, 0), motionRate: 1.06, tilt: (-0.25, 0.36), vortexWell: 0.63,
            bodyKind: 2, modulus: 0.94, aspect: 1.47, mallet: 0.66, strike: (0.25, 0.34), decaySec: 3.85,
            bubbleMix: 0.16, boxSize: 0.76, wetMix: 0.47, masterGain: 0.82,
            marbles: [
                MechanismMarbleOrbitSpec(rotor: 0, profile: 5, px: 0.05, py: 0.06, vx: 0.54, vy: -0.36, spin: 22.0),
                MechanismMarbleOrbitSpec(rotor: 1, profile: 5, px: -0.14, py: 0.11, vx: -0.50, vy: 0.40, spin: -24.5),
                MechanismMarbleOrbitSpec(rotor: 2, profile: 5, px: 0.22, py: -0.16, vx: 0.46, vy: 0.45, spin: 21.0),
                MechanismMarbleOrbitSpec(rotor: 3, profile: 4, px: -0.32, py: 0.23, vx: -0.42, vy: -0.44, spin: -19.5)
            ]
        ),
        HorologyMechanismPreset(
            id: "horology-45-nancarrow-player-piano-canon", number: 45, title: "Temporal Convergence Canon",
            subtitle: "5 : 6 : 7 : 8 : 9 Five-Voice Super-Particular Tempo Study", family: .microtonalPendulum, materialID: "mat-23-blued-clock-spring-steel",
            provenance: "Inspired by Conlon Nancarrow's mechanical player-piano canons: five adjacent integer polygons converging every 2,520 subdivisions.",
            tempo: 120.0, rootMidi: 60, temperament: .equal12TET, topology: 0,
            sides: (5, 6, 7, 8, 9), motionRate: 1.15, tilt: (0.04, 0.35), vortexWell: 0.89,
            bodyKind: 0, modulus: 0.98, aspect: 1.21, mallet: 0.85, strike: (0.20, 0.31), decaySec: 1.60,
            bubbleMix: 0.00, boxSize: 0.34, wetMix: 0.24, masterGain: 0.81,
            marbles: [
                MechanismMarbleOrbitSpec(rotor: 0, profile: 3, px: 0.05, py: 0.05, vx: 0.58, vy: -0.36, spin: 7.0),
                MechanismMarbleOrbitSpec(rotor: 1, profile: 3, px: -0.12, py: 0.10, vx: -0.54, vy: 0.39, spin: -7.5),
                MechanismMarbleOrbitSpec(rotor: 2, profile: 4, px: 0.19, py: -0.14, vx: 0.50, vy: 0.44, spin: 8.0),
                MechanismMarbleOrbitSpec(rotor: 3, profile: 3, px: -0.28, py: -0.19, vx: 0.46, vy: -0.48, spin: -8.5),
                MechanismMarbleOrbitSpec(rotor: 4, profile: 4, px: 0.36, py: 0.25, vx: -0.43, vy: 0.51, spin: 9.0)
            ]
        ),
        HorologyMechanismPreset(
            id: "horology-46-ligeti-lydian-micropolyphony", number: 46, title: "Lydian Micropolyphony Cloud",
            subtitle: "7 : 8 : 9 : 11 : 12 Dense Cluster Shimmer & Quartz Cistern", family: .microtonalPendulum, materialID: "mat-15-fused-quartz-silica",
            provenance: "High-polygon concentric cloud blurring individual rhythmic attacks into an iridescent Lydian acoustic continuum inside a large FDN chamber.",
            tempo: 82.0, rootMidi: 66, temperament: .equal12TET, topology: 2,
            sides: (7, 8, 9, 11, 12), motionRate: 0.89, tilt: (0.16, 0.28), vortexWell: 0.74,
            bodyKind: 1, modulus: 0.73, aspect: 1.35, mallet: 0.47, strike: (0.31, 0.40), decaySec: 5.10,
            bubbleMix: 0.42, boxSize: 0.92, wetMix: 0.62, masterGain: 0.78,
            marbles: [
                MechanismMarbleOrbitSpec(rotor: 0, profile: 1, px: 0.05, py: -0.05, vx: 0.42, vy: 0.30, spin: 10.0),
                MechanismMarbleOrbitSpec(rotor: 1, profile: 1, px: -0.12, py: 0.10, vx: -0.40, vy: -0.33, spin: -10.5),
                MechanismMarbleOrbitSpec(rotor: 2, profile: 2, px: 0.19, py: 0.14, vx: -0.37, vy: 0.39, spin: 9.8),
                MechanismMarbleOrbitSpec(rotor: 3, profile: 5, px: -0.27, py: -0.19, vx: 0.35, vy: 0.38, spin: -11.2),
                MechanismMarbleOrbitSpec(rotor: 4, profile: 1, px: 0.35, py: -0.24, vx: -0.33, vy: -0.40, spin: 10.6)
            ]
        ),
        HorologyMechanismPreset(
            id: "horology-47-tritave-planetary-lambda-lattice", number: 47, title: "Planetary Lambda Tritave",
            subtitle: "3 : 5 : 7 : 9 : 11 Bohlen-Pierce Epicyclic Gear Train", family: .microtonalPendulum, materialID: "mat-16-vibraphone-duralumin",
            provenance: "Unites all five odd-integer polygons in a planetary epicyclic gear train quantized strictly to the 13-step Bohlen-Pierce tritave.",
            tempo: 98.0, rootMidi: 59, temperament: .bohlenPierceTritave, topology: 1,
            sides: (3, 5, 7, 9, 11), motionRate: 1.01, tilt: (-0.09, 0.32), vortexWell: 0.81,
            bodyKind: 0, modulus: 0.77, aspect: 1.19, mallet: 0.62, strike: (0.50, 0.48), decaySec: 3.05,
            bubbleMix: 0.15, boxSize: 0.59, wetMix: 0.38, masterGain: 0.83,
            marbles: [
                MechanismMarbleOrbitSpec(rotor: 0, profile: 3, px: 0.04, py: 0.04, vx: 0.46, vy: -0.33, spin: 8.4),
                MechanismMarbleOrbitSpec(rotor: 1, profile: 2, px: -0.04, py: 0.04, vx: -0.44, vy: 0.35, spin: -8.9),
                MechanismMarbleOrbitSpec(rotor: 2, profile: 5, px: 0.05, py: -0.04, vx: 0.42, vy: 0.37, spin: 9.3),
                MechanismMarbleOrbitSpec(rotor: 3, profile: 1, px: -0.05, py: -0.04, vx: -0.40, vy: -0.38, spin: -7.8),
                MechanismMarbleOrbitSpec(rotor: 4, profile: 3, px: 0.04, py: 0.05, vx: 0.38, vy: 0.41, spin: 8.6)
            ]
        ),
        HorologyMechanismPreset(
            id: "horology-48-chronos-grand-complication", number: 48, title: "Chronos Grand Complication",
            subtitle: "E(3,7) + E(5,9) + E(7,12) + E(9,16) + 11-Gon Masterpiece", family: .microtonalPendulum, materialID: "mat-24-beryllium-tuning-fork",
            provenance: "Culminating five-cage master horological complication merging Euclidean star rotors, Suikinkutsu droplets, and 7-Limit harmonic resonance.",
            tempo: 96.0, rootMidi: 60, temperament: .sevenLimitJust, topology: 0,
            sides: (3, 5, 7, 9, 11), motionRate: 1.00, tilt: (0.06, 0.33), vortexWell: 0.86,
            bodyKind: 1, modulus: 0.92, aspect: 1.43, mallet: 0.65, strike: (0.27, 0.39), decaySec: 3.90,
            bubbleMix: 0.36, boxSize: 0.68, wetMix: 0.44, masterGain: 0.82,
            marbles: [
                MechanismMarbleOrbitSpec(rotor: 0, profile: 3, px: 0.05, py: 0.06, vx: 0.50, vy: -0.34, spin: 9.5),
                MechanismMarbleOrbitSpec(rotor: 1, profile: 2, px: -0.13, py: 0.10, vx: -0.47, vy: 0.38, spin: -10.2),
                MechanismMarbleOrbitSpec(rotor: 2, profile: 1, px: 0.20, py: -0.15, vx: 0.44, vy: 0.42, spin: 8.8),
                MechanismMarbleOrbitSpec(rotor: 3, profile: 5, px: -0.28, py: -0.20, vx: 0.40, vy: -0.45, spin: -11.4),
                MechanismMarbleOrbitSpec(rotor: 4, profile: 4, px: 0.36, py: 0.24, vx: -0.37, vy: 0.47, spin: 10.6)
            ],
            euclidean: [
                MechanismEuclideanRotorSpec(rotor: 0, pulses: 3, steps: 7, star: 0.16),
                MechanismEuclideanRotorSpec(rotor: 1, pulses: 5, steps: 9, star: 0.20),
                MechanismEuclideanRotorSpec(rotor: 2, pulses: 7, steps: 12, star: 0.22),
                MechanismEuclideanRotorSpec(rotor: 3, pulses: 9, steps: 16, star: 0.24)
            ],
            edges: [MechanismEdgeModeOverride(rotor: 4, edge: 3, mode: 2), MechanismEdgeModeOverride(rotor: 4, edge: 8, mode: 4)]
        )
    ]
}

/// 【职责说明】：统一聚合全部 **48 套大师级精调出厂钟表机芯**，提供 O(1) 哈希索引、按六大声学家族筛选、全文关键词搜索与出厂不变量自检服务。
/// 【设计模式】：不可变领域目录注册表（Master Curated Mechanism Catalog）。
/// 【设计原则】：遵循单一职责原则（SRP）与开闭原则（OCP），确保 Piece 6 典藏馆、AppIntents 快捷指令与单元测试共享唯一权威数据源。
public enum CuratedHorologyCatalog {
    /// 按编号 `#01 ~ #48` 严格升序排列的完整 48 套出厂机芯静态列表
    public static let allMechanisms: [HorologyMechanismPreset] = (
        CuratedSwissAndKyotoCatalog.swissTourbillonPresets +
        CuratedSwissAndKyotoCatalog.kyotoSuikinkutsuPresets +
        CuratedGamelanAndEuclideanCatalog.balineseGamelanPresets +
        CuratedGamelanAndEuclideanCatalog.euclideanHandpanPresets +
        CuratedBaroqueAndAvantCatalog.baroquePlanetaryPresets +
        CuratedBaroqueAndAvantCatalog.microtonalPendulumPresets
    )

    private static let byIDLookup: [String: HorologyMechanismPreset] = {
        Dictionary(uniqueKeysWithValues: allMechanisms.map { ($0.id, $0) })
    }()

    /// 首屏冷启动默认挂载的 `#01 Kyoto Tourbillon (3:4:5)` 旗舰机芯
    public static var defaultFlagshipMechanism: HorologyMechanismPreset {
        allMechanisms[0]
    }

    /// 【业务意图】：按稳定字符串 ID 查询对应出厂机芯。
    /// 【边界条件】：未命中时安全返回 nil。
    /// 【副作用说明】：O(1) 只读字典查找。
    public static func mechanism(withID id: String) -> HorologyMechanismPreset? {
        byIDLookup[id]
    }

    /// 【业务意图】：按典藏馆序号 `1...48` 查询对应出厂机芯。
    /// 【边界条件】：越界编号安全返回 nil。
    /// 【副作用说明】：纯只读检索。
    public static func mechanism(numbered catalogNumber: Int) -> HorologyMechanismPreset? {
        guard catalogNumber >= 1 && catalogNumber <= allMechanisms.count else {
            return nil
        }
        return allMechanisms.first { $0.catalogNumber == catalogNumber }
    }

    /// 【业务意图】：按六大声学器乐家族过滤机芯列表（每大家族精确包含 8 套机芯）。
    /// 【边界条件】：传入 nil 时返回全部 48 套机芯。
    /// 【副作用说明】：纯函数过滤。
    public static func mechanisms(in family: HorologyAcousticFamily?) -> [HorologyMechanismPreset] {
        guard let family else { return allMechanisms }
        return allMechanisms.filter { $0.family == family }
    }

    /// 【业务意图】：按英文标题、副标题、律制徽章或复合拍比关键词检索出厂机芯。
    /// 【边界条件】：空查询词返回全部 48 套机芯。
    /// 【副作用说明】：大小写不敏感纯函数过滤。
    public static func searchMechanisms(query: String) -> [HorologyMechanismPreset] {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !trimmed.isEmpty else { return allMechanisms }
        return allMechanisms.filter { preset in
            preset.englishTitle.lowercased().contains(trimmed) ||
            preset.subtitle.lowercased().contains(trimmed) ||
            preset.polyrhythmRatioBadge.lowercased().contains(trimmed) ||
            preset.family.englishTitle.lowercased().contains(trimmed)
        }
    }
}
