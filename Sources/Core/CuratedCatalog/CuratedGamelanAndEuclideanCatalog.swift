import Foundation

/// 【职责说明】：承载编号 `#17 ~ #32` 的巴厘与爪哇青铜甘美兰家族（Balinese Gamelan Bronze）及欧几里得氮化钢手碟家族（Euclidean Nitride Shell）出厂机芯。
/// 【设计模式】：静态领域数据分区切片（Curated Mechanism Partition II）。
/// 【设计原则】：遵循单一职责原则（SRP），将拉伸伪八度 Slendro/Pelog 音律与 Bjorklund 最大均匀度异形多边形谐振腔有机融合。
public enum CuratedGamelanAndEuclideanCatalog {
    /// 编号 `#17 ~ #24`：巴厘与爪哇锻造高锡青铜甘美兰机芯组
    public static let balineseGamelanPresets: [HorologyMechanismPreset] = [
        HorologyMechanismPreset(
            id: "horology-17-ubud-kebyar-kotekan", number: 17, title: "Ubud Gong Kebyar",
            subtitle: "3 : 4 : 6 : 8 Interlocking Kotekan B22 Bronze", family: .balineseGamelanBronze, materialID: "mat-19-balinese-kerawang-bronze",
            provenance: "High-velocity interlocking polos and sangsih metallophone patterns forged in B22 kerawang bell bronze with stretched Slendro octaves.",
            tempo: 126.0, rootMidi: 61, temperament: .gamelanSlendroStretched, topology: 0,
            sides: (3, 4, 6, 8, 0), motionRate: 1.18, tilt: (0.08, 0.37), vortexWell: 0.81,
            bodyKind: 0, modulus: 0.88, aspect: 1.48, mallet: 0.76, strike: (0.23, 0.35), decaySec: 2.95,
            bubbleMix: 0.05, boxSize: 0.61, wetMix: 0.38, masterGain: 0.83,
            marbles: [
                MechanismMarbleOrbitSpec(rotor: 0, profile: 3, px: 0.06, py: 0.05, vx: 0.62, vy: -0.38, spin: 7.5),
                MechanismMarbleOrbitSpec(rotor: 1, profile: 4, px: -0.14, py: 0.11, vx: -0.58, vy: 0.42, spin: -8.2),
                MechanismMarbleOrbitSpec(rotor: 2, profile: 3, px: 0.21, py: -0.15, vx: 0.53, vy: 0.47, spin: 6.9),
                MechanismMarbleOrbitSpec(rotor: 3, profile: 2, px: -0.30, py: 0.22, vx: -0.49, vy: -0.44, spin: -7.1)
            ],
            edges: [MechanismEdgeModeOverride(rotor: 2, edge: 1, mode: 1), MechanismEdgeModeOverride(rotor: 3, edge: 3, mode: 2)]
        ),
        HorologyMechanismPreset(
            id: "horology-18-surakarta-court-pelog", number: 18, title: "Surakarta Court Pelog",
            subtitle: "4 : 6 : 9 Javanese Royal Bronze & Bamboo Resonators", family: .balineseGamelanBronze, materialID: "mat-19-balinese-kerawang-bronze",
            provenance: "Stately Javanese court colotomic cycle suspended above tuned bamboo tube resonators in heptatonic asymmetric Pelog intervals.",
            tempo: 76.0, rootMidi: 56, temperament: .gamelanPelog, topology: 0,
            sides: (4, 6, 9, 0, 0), motionRate: 0.88, tilt: (-0.04, 0.31), vortexWell: 0.84,
            bodyKind: 1, modulus: 0.86, aspect: 1.56, mallet: 0.48, strike: (0.31, 0.42), decaySec: 4.40,
            bubbleMix: 0.12, boxSize: 0.74, wetMix: 0.46, masterGain: 0.84,
            marbles: [
                MechanismMarbleOrbitSpec(rotor: 0, profile: 2, px: -0.05, py: 0.07, vx: 0.43, vy: -0.32, spin: 4.8),
                MechanismMarbleOrbitSpec(rotor: 1, profile: 3, px: 0.15, py: -0.13, vx: -0.41, vy: 0.36, spin: -5.4),
                MechanismMarbleOrbitSpec(rotor: 2, profile: 4, px: -0.24, py: -0.18, vx: 0.38, vy: 0.43, spin: 6.1)
            ]
        ),
        HorologyMechanismPreset(
            id: "horology-19-gender-wayang-shadow-duet", number: 19, title: "Gender Wayang Shadow",
            subtitle: "5 : 7 : 10 Suspended Bronze Plates & Hardwood Mallets", family: .balineseGamelanBronze, materialID: "mat-18-phosphor-bronze-comb",
            provenance: "Intimate four-mallet Balinese shadow-puppet quartet featuring 70-pulse Slendro counterpoint and crisp panggul wooden disc attacks.",
            tempo: 112.0, rootMidi: 63, temperament: .gamelanSlendroStretched, topology: 1,
            sides: (5, 7, 10, 0, 0), motionRate: 1.05, tilt: (0.06, 0.33), vortexWell: 0.79,
            bodyKind: 0, modulus: 0.84, aspect: 1.37, mallet: 0.69, strike: (0.26, 0.38), decaySec: 2.60,
            bubbleMix: 0.00, boxSize: 0.44, wetMix: 0.31, masterGain: 0.85,
            marbles: [
                MechanismMarbleOrbitSpec(rotor: 0, profile: 3, px: 0.07, py: -0.06, vx: 0.54, vy: 0.35, spin: 8.6),
                MechanismMarbleOrbitSpec(rotor: 1, profile: 2, px: -0.16, py: 0.12, vx: -0.49, vy: -0.39, spin: -7.9),
                MechanismMarbleOrbitSpec(rotor: 2, profile: 3, px: 0.25, py: 0.19, vx: -0.44, vy: 0.46, spin: 6.5)
            ],
            edges: [MechanismEdgeModeOverride(rotor: 2, edge: 2, mode: 1), MechanismEdgeModeOverride(rotor: 2, edge: 7, mode: 2)]
        ),
        HorologyMechanismPreset(
            id: "horology-20-besakih-temple-reyong-circle", number: 20, title: "Besakih Reyong Circle",
            subtitle: "3 : 4 : 5 : 8 : 12 Five-Rotor Bossed Kettle Gongs", family: .balineseGamelanBronze, materialID: "mat-20-carillon-cast-bronze",
            provenance: "Circular rack of bossed bronze kettle gongs modeled via Bessel shell dispersion across all five concentric colotomic rings.",
            tempo: 118.0, rootMidi: 59, temperament: .gamelanPelog, topology: 0,
            sides: (3, 4, 5, 8, 12), motionRate: 1.10, tilt: (-0.07, 0.35), vortexWell: 0.87,
            bodyKind: 2, modulus: 0.90, aspect: 1.42, mallet: 0.64, strike: (0.22, 0.33), decaySec: 3.50,
            bubbleMix: 0.08, boxSize: 0.78, wetMix: 0.49, masterGain: 0.79,
            marbles: [
                MechanismMarbleOrbitSpec(rotor: 0, profile: 4, px: 0.04, py: 0.06, vx: 0.55, vy: -0.34, spin: 6.2),
                MechanismMarbleOrbitSpec(rotor: 1, profile: 3, px: -0.12, py: 0.11, vx: -0.51, vy: 0.38, spin: -6.8),
                MechanismMarbleOrbitSpec(rotor: 2, profile: 3, px: 0.19, py: -0.14, vx: 0.47, vy: 0.43, spin: 7.4),
                MechanismMarbleOrbitSpec(rotor: 3, profile: 2, px: -0.28, py: -0.20, vx: 0.42, vy: -0.47, spin: -5.9),
                MechanismMarbleOrbitSpec(rotor: 4, profile: 4, px: 0.36, py: 0.25, vx: -0.39, vy: 0.50, spin: 9.0)
            ],
            edges: [MechanismEdgeModeOverride(rotor: 4, edge: 3, mode: 1), MechanismEdgeModeOverride(rotor: 4, edge: 9, mode: 2)]
        ),
        HorologyMechanismPreset(
            id: "horology-21-tirta-gangga-water-gamelan", number: 21, title: "Tirta Gangga Water Palace",
            subtitle: "3 : 5 : 9 Fountain Cistern & Slendro Bronze", family: .balineseGamelanBronze, materialID: "mat-19-balinese-kerawang-bronze",
            provenance: "Royal Karangasem water-garden fusion uniting shimmering Slendro bronze plates with sacred spring bubble upward chirps.",
            tempo: 84.0, rootMidi: 62, temperament: .gamelanSlendroStretched, topology: 0,
            sides: (3, 5, 9, 0, 0), motionRate: 0.93, tilt: (0.05, 0.29), vortexWell: 0.76,
            bodyKind: 1, modulus: 0.88, aspect: 1.51, mallet: 0.55, strike: (0.29, 0.40), decaySec: 3.75,
            bubbleMix: 0.54, boxSize: 0.72, wetMix: 0.50, masterGain: 0.83,
            marbles: [
                MechanismMarbleOrbitSpec(rotor: 0, profile: 2, px: 0.06, py: 0.07, vx: 0.46, vy: -0.33, spin: 6.4),
                MechanismMarbleOrbitSpec(rotor: 1, profile: 3, px: -0.15, py: 0.11, vx: -0.43, vy: 0.38, spin: -5.8),
                MechanismMarbleOrbitSpec(rotor: 2, profile: 1, px: 0.23, py: -0.17, vx: 0.39, vy: 0.44, spin: 7.1)
            ]
        ),
        HorologyMechanismPreset(
            id: "horology-22-selonding-archaic-iron-ritual", number: 22, title: "Gamelan Selonding Iron",
            subtitle: "4 : 5 : 7 : 8 Sacred Forged Iron Seven-Tone Pelog", family: .balineseGamelanBronze, materialID: "mat-22-nitrided-handpan-steel",
            provenance: "Ancient Tenganan village iron-plate ritual ensemble delivering dark, weighty inharmonic overtones and tungsten marble momentum.",
            tempo: 70.0, rootMidi: 52, temperament: .gamelanPelog, topology: 0,
            sides: (4, 5, 7, 8, 0), motionRate: 0.82, tilt: (-0.06, 0.34), vortexWell: 0.83,
            bodyKind: 1, modulus: 0.95, aspect: 1.72, mallet: 0.58, strike: (0.33, 0.44), decaySec: 4.05,
            bubbleMix: 0.06, boxSize: 0.67, wetMix: 0.43, masterGain: 0.84,
            marbles: [
                MechanismMarbleOrbitSpec(rotor: 0, profile: 4, px: -0.05, py: 0.06, vx: 0.42, vy: -0.31, spin: 5.0),
                MechanismMarbleOrbitSpec(rotor: 1, profile: 4, px: 0.14, py: -0.12, vx: -0.40, vy: 0.35, spin: -6.2),
                MechanismMarbleOrbitSpec(rotor: 2, profile: 3, px: -0.22, py: 0.16, vx: 0.37, vy: 0.40, spin: 4.7),
                MechanismMarbleOrbitSpec(rotor: 3, profile: 4, px: 0.31, py: -0.21, vx: -0.35, vy: -0.43, spin: -5.5)
            ]
        ),
        HorologyMechanismPreset(
            id: "horology-23-jegog-giant-bamboo-marimba", number: 23, title: "Jembrana Giant Jegog",
            subtitle: "3 : 4 : 7 Sub-Bass Padauk & Rubber Mallets", family: .balineseGamelanBronze, materialID: "mat-08-african-padauk",
            provenance: "West Balinese three-meter bamboo tube ensemble voiced in chest-resonating low register with warm soft-rubber Hertzian contact.",
            tempo: 104.0, rootMidi: 46, temperament: .gamelanSlendroStretched, topology: 0,
            sides: (3, 4, 7, 0, 0), motionRate: 1.02, tilt: (0.04, 0.38), vortexWell: 0.74,
            bodyKind: 0, modulus: 0.37, aspect: 1.84, mallet: 0.22, strike: (0.41, 0.48), decaySec: 2.15,
            bubbleMix: 0.03, boxSize: 0.59, wetMix: 0.35, masterGain: 0.90,
            marbles: [
                MechanismMarbleOrbitSpec(rotor: 0, profile: 0, px: 0.07, py: -0.06, vx: 0.51, vy: 0.36, spin: 3.5),
                MechanismMarbleOrbitSpec(rotor: 1, profile: 2, px: -0.15, py: 0.12, vx: -0.47, vy: -0.37, spin: -4.0),
                MechanismMarbleOrbitSpec(rotor: 2, profile: 0, px: 0.24, py: 0.18, vx: -0.42, vy: 0.45, spin: 3.1)
            ]
        ),
        HorologyMechanismPreset(
            id: "horology-24-semar-pegulingan-dream-pavilion", number: 24, title: "Semar Pegulingan Pavilion",
            subtitle: "5 : 6 : 8 : 9 Palace Evening Pelog & Vibraphone Shimmer", family: .balineseGamelanBronze, materialID: "mat-16-vibraphone-duralumin",
            provenance: "Silky palace bedchamber orchestra blending Pelog tuning with sweet duralumin vibraphone bars and gentle Euclidean 5-in-9 phrasing.",
            tempo: 88.0, rootMidi: 64, temperament: .gamelanPelog, topology: 0,
            sides: (5, 6, 8, 9, 0), motionRate: 0.94, tilt: (0.03, 0.30), vortexWell: 0.82,
            bodyKind: 0, modulus: 0.77, aspect: 1.33, mallet: 0.45, strike: (0.30, 0.41), decaySec: 3.45,
            bubbleMix: 0.22, boxSize: 0.55, wetMix: 0.40, masterGain: 0.83,
            marbles: [
                MechanismMarbleOrbitSpec(rotor: 0, profile: 2, px: 0.05, py: 0.06, vx: 0.45, vy: -0.32, spin: 6.8),
                MechanismMarbleOrbitSpec(rotor: 1, profile: 1, px: -0.13, py: 0.10, vx: -0.43, vy: 0.36, spin: -6.1),
                MechanismMarbleOrbitSpec(rotor: 2, profile: 2, px: 0.20, py: -0.15, vx: 0.39, vy: 0.42, spin: 5.4),
                MechanismMarbleOrbitSpec(rotor: 3, profile: 3, px: -0.29, py: 0.21, vx: -0.36, vy: -0.40, spin: -7.0)
            ],
            euclidean: [MechanismEuclideanRotorSpec(rotor: 3, pulses: 5, steps: 9, star: 0.12)]
        )
    ]

    /// 编号 `#25 ~ #32`：欧几里得异形星腔与氮化钢手碟薄壳机芯组
    public static let euclideanHandpanPresets: [HorologyMechanismPreset] = [
        HorologyMechanismPreset(
            id: "horology-25-bern-nitride-handpan-dome", number: 25, title: "Bern Nitride Handpan",
            subtitle: "E(3,8) + E(5,8) + E(7,12) Gas-Nitrided DC04 Shell", family: .euclideanHandpan, materialID: "mat-22-nitrided-handpan-steel",
            provenance: "Swiss gas-nitrided steel tonefields hammered into compound 1 : 2 : 3 dimple shells driven by three classic Bjorklund Euclidean polygons.",
            tempo: 100.0, rootMidi: 57, temperament: .fiveLimitJust, topology: 0,
            sides: (3, 5, 7, 0, 0), motionRate: 1.04, tilt: (0.04, 0.33), vortexWell: 0.80,
            bodyKind: 2, modulus: 0.96, aspect: 1.36, mallet: 0.39, strike: (0.28, 0.36), decaySec: 3.15,
            bubbleMix: 0.08, boxSize: 0.54, wetMix: 0.37, masterGain: 0.86,
            marbles: [
                MechanismMarbleOrbitSpec(rotor: 0, profile: 0, px: 0.06, py: 0.07, vx: 0.49, vy: -0.35, spin: 7.2),
                MechanismMarbleOrbitSpec(rotor: 1, profile: 2, px: -0.15, py: 0.11, vx: -0.46, vy: 0.39, spin: -8.0),
                MechanismMarbleOrbitSpec(rotor: 2, profile: 1, px: 0.23, py: -0.16, vx: 0.42, vy: 0.44, spin: 6.6)
            ],
            euclidean: [
                MechanismEuclideanRotorSpec(rotor: 0, pulses: 3, steps: 8, star: 0.16),
                MechanismEuclideanRotorSpec(rotor: 1, pulses: 5, steps: 8, star: 0.18),
                MechanismEuclideanRotorSpec(rotor: 2, pulses: 7, steps: 12, star: 0.20)
            ]
        ),
        HorologyMechanismPreset(
            id: "horology-26-titanium-aksak-star-forge", number: 26, title: "Titanium Aksak Star",
            subtitle: "E(4,9) + E(5,9) + E(7,16) Grade-5 Ti-6Al-4V Star Cavities", family: .euclideanHandpan, materialID: "mat-21-grade5-titanium-shell",
            provenance: "Balkan Aksak asymmetrical 9-step and 16-step star-indented titanium resonators scattering marbles at hyper-crisp grazing angles.",
            tempo: 116.0, rootMidi: 60, temperament: .sevenLimitJust, topology: 0,
            sides: (4, 5, 7, 0, 0), motionRate: 1.14, tilt: (-0.07, 0.35), vortexWell: 0.78,
            bodyKind: 2, modulus: 0.94, aspect: 1.49, mallet: 0.58, strike: (0.24, 0.33), decaySec: 2.90,
            bubbleMix: 0.04, boxSize: 0.48, wetMix: 0.33, masterGain: 0.84,
            marbles: [
                MechanismMarbleOrbitSpec(rotor: 0, profile: 3, px: -0.05, py: 0.08, vx: 0.57, vy: -0.37, spin: 11.4),
                MechanismMarbleOrbitSpec(rotor: 1, profile: 2, px: 0.16, py: -0.12, vx: -0.52, vy: 0.41, spin: -10.8),
                MechanismMarbleOrbitSpec(rotor: 2, profile: 5, px: -0.24, py: 0.18, vx: 0.47, vy: 0.48, spin: 12.6)
            ],
            euclidean: [
                MechanismEuclideanRotorSpec(rotor: 0, pulses: 4, steps: 9, star: 0.28),
                MechanismEuclideanRotorSpec(rotor: 1, pulses: 5, steps: 9, star: 0.26),
                MechanismEuclideanRotorSpec(rotor: 2, pulses: 7, steps: 16, star: 0.31)
            ]
        ),
        HorologyMechanismPreset(
            id: "horology-27-afro-cuban-tresillo-bembe", number: 27, title: "Tresillo & Bembe Bell",
            subtitle: "E(3,8) + E(5,12) + E(7,12) Bell-Bronze & Calfskin", family: .euclideanHandpan, materialID: "mat-01-calfskin-vellum",
            provenance: "Canonical West African and Afro-Cuban 12-pulse bell timeline E(7,12) paired with warm tuned calfskin membrane modes.",
            tempo: 122.0, rootMidi: 55, temperament: .pythagorean, topology: 0,
            sides: (3, 5, 7, 0, 0), motionRate: 1.16, tilt: (0.06, 0.36), vortexWell: 0.75,
            bodyKind: 2, modulus: 0.12, aspect: 1.28, mallet: 0.47, strike: (0.32, 0.40), decaySec: 1.65,
            bubbleMix: 0.00, boxSize: 0.39, wetMix: 0.26, masterGain: 0.89,
            marbles: [
                MechanismMarbleOrbitSpec(rotor: 0, profile: 0, px: 0.07, py: -0.05, vx: 0.59, vy: 0.38, spin: 5.5),
                MechanismMarbleOrbitSpec(rotor: 1, profile: 2, px: -0.15, py: 0.12, vx: -0.54, vy: -0.40, spin: -6.2),
                MechanismMarbleOrbitSpec(rotor: 2, profile: 3, px: 0.24, py: 0.17, vx: -0.48, vy: 0.49, spin: 7.0)
            ],
            euclidean: [
                MechanismEuclideanRotorSpec(rotor: 0, pulses: 3, steps: 8, star: 0.10),
                MechanismEuclideanRotorSpec(rotor: 1, pulses: 5, steps: 12, star: 0.15),
                MechanismEuclideanRotorSpec(rotor: 2, pulses: 7, steps: 12, star: 0.18)
            ]
        ),
        HorologyMechanismPreset(
            id: "horology-28-hijaz-star-dodecagon", number: 28, title: "Andalusian Star Lattice",
            subtitle: "E(5,11) + E(7,12) + E(9,16) Maqam Quarter-Tone Shell", family: .euclideanHandpan, materialID: "mat-22-nitrided-handpan-steel",
            provenance: "Moorish geometric star polygons indented into 11-step and 16-step Euclidean cavities quantized to neutral-third Arabic Maqam Rast.",
            tempo: 94.0, rootMidi: 58, temperament: .arabicMaqamRast, topology: 0,
            sides: (5, 7, 9, 0, 0), motionRate: 0.98, tilt: (-0.05, 0.32), vortexWell: 0.82,
            bodyKind: 2, modulus: 0.96, aspect: 1.44, mallet: 0.43, strike: (0.27, 0.37), decaySec: 3.40,
            bubbleMix: 0.19, boxSize: 0.63, wetMix: 0.42, masterGain: 0.85,
            marbles: [
                MechanismMarbleOrbitSpec(rotor: 0, profile: 2, px: -0.06, py: 0.06, vx: 0.48, vy: -0.34, spin: 8.8),
                MechanismMarbleOrbitSpec(rotor: 1, profile: 1, px: 0.15, py: -0.11, vx: -0.45, vy: 0.38, spin: -9.2),
                MechanismMarbleOrbitSpec(rotor: 2, profile: 5, px: -0.23, py: -0.17, vx: 0.41, vy: 0.45, spin: 10.1)
            ],
            euclidean: [
                MechanismEuclideanRotorSpec(rotor: 0, pulses: 5, steps: 11, star: 0.24),
                MechanismEuclideanRotorSpec(rotor: 1, pulses: 7, steps: 12, star: 0.22),
                MechanismEuclideanRotorSpec(rotor: 2, pulses: 9, steps: 16, star: 0.29)
            ]
        ),
        HorologyMechanismPreset(
            id: "horology-29-nordic-ice-duralumin-halo", number: 29, title: "Nordic Glacial Halo",
            subtitle: "E(3,7) + E(4,11) + E(6,13) + E(8,15) Prime Euclidean", family: .euclideanHandpan, materialID: "mat-16-vibraphone-duralumin",
            provenance: "Four prime-denominator Bjorklund rings creating an evolving aurora of anodized vibraphone harmonics inside a frosty stone chamber.",
            tempo: 88.0, rootMidi: 65, temperament: .fiveLimitJust, topology: 0,
            sides: (3, 4, 6, 8, 0), motionRate: 0.94, tilt: (0.03, 0.28), vortexWell: 0.85,
            bodyKind: 1, modulus: 0.77, aspect: 1.39, mallet: 0.51, strike: (0.26, 0.38), decaySec: 4.30,
            bubbleMix: 0.31, boxSize: 0.81, wetMix: 0.53, masterGain: 0.82,
            marbles: [
                MechanismMarbleOrbitSpec(rotor: 0, profile: 1, px: 0.05, py: 0.06, vx: 0.44, vy: -0.31, spin: 9.0),
                MechanismMarbleOrbitSpec(rotor: 1, profile: 1, px: -0.13, py: 0.10, vx: -0.42, vy: 0.35, spin: -8.4),
                MechanismMarbleOrbitSpec(rotor: 2, profile: 5, px: 0.20, py: -0.15, vx: 0.39, vy: 0.41, spin: 10.2),
                MechanismMarbleOrbitSpec(rotor: 3, profile: 2, px: -0.29, py: 0.21, vx: -0.36, vy: -0.40, spin: -9.6)
            ],
            euclidean: [
                MechanismEuclideanRotorSpec(rotor: 0, pulses: 3, steps: 7, star: 0.15),
                MechanismEuclideanRotorSpec(rotor: 1, pulses: 4, steps: 11, star: 0.20),
                MechanismEuclideanRotorSpec(rotor: 2, pulses: 6, steps: 13, star: 0.22),
                MechanismEuclideanRotorSpec(rotor: 3, pulses: 8, steps: 15, star: 0.18)
            ]
        ),
        HorologyMechanismPreset(
            id: "horology-30-bossa-necklace-marimba-shell", number: 30, title: " Carioca Euclidean Necklace",
            subtitle: "E(5,16) + E(7,16) + E(9,16) Rosewood & Soft Mallet", family: .euclideanHandpan, materialID: "mat-09-honduran-rosewood",
            provenance: "Three phase-interleaved 16-step Brazilian rhythm necklaces sculpted into warm Honduran rosewood plates with buoyant Magnus curves.",
            tempo: 110.0, rootMidi: 60, temperament: .equal12TET, topology: 0,
            sides: (5, 7, 9, 0, 0), motionRate: 1.08, tilt: (0.07, 0.34), vortexWell: 0.77,
            bodyKind: 1, modulus: 0.43, aspect: 1.54, mallet: 0.33, strike: (0.35, 0.45), decaySec: 2.05,
            bubbleMix: 0.10, boxSize: 0.45, wetMix: 0.30, masterGain: 0.87,
            marbles: [
                MechanismMarbleOrbitSpec(rotor: 0, profile: 0, px: 0.06, py: -0.06, vx: 0.53, vy: 0.36, spin: 8.1),
                MechanismMarbleOrbitSpec(rotor: 1, profile: 2, px: -0.15, py: 0.12, vx: -0.49, vy: -0.38, spin: -7.5),
                MechanismMarbleOrbitSpec(rotor: 2, profile: 0, px: 0.23, py: 0.17, vx: -0.44, vy: 0.46, spin: 6.9)
            ],
            euclidean: [
                MechanismEuclideanRotorSpec(rotor: 0, pulses: 5, steps: 16, star: 0.12),
                MechanismEuclideanRotorSpec(rotor: 1, pulses: 7, steps: 16, star: 0.16),
                MechanismEuclideanRotorSpec(rotor: 2, pulses: 9, steps: 16, star: 0.14)
            ]
        ),
        HorologyMechanismPreset(
            id: "horology-31-mylar-timpani-constellation", number: 31, title: "Orchestral Timpani Star",
            subtitle: "E(3,5) + E(5,7) + E(7,11) Biaxial Mylar Bessel Modes", family: .euclideanHandpan, materialID: "mat-02-mylar-timpani",
            provenance: "Exploits the 1 : 1.593 : 2.136 circular membrane Bessel eigenmodes struck near the 2/3 radial sweet spot for pitched kettle-drum resonance.",
            tempo: 96.0, rootMidi: 48, temperament: .pythagorean, topology: 0,
            sides: (3, 5, 7, 0, 0), motionRate: 1.00, tilt: (-0.04, 0.36), vortexWell: 0.76,
            bodyKind: 2, modulus: 0.09, aspect: 1.62, mallet: 0.31, strike: (0.18, 0.50), decaySec: 2.75,
            bubbleMix: 0.00, boxSize: 0.70, wetMix: 0.39, masterGain: 0.88,
            marbles: [
                MechanismMarbleOrbitSpec(rotor: 0, profile: 0, px: -0.05, py: 0.07, vx: 0.48, vy: -0.34, spin: 4.5),
                MechanismMarbleOrbitSpec(rotor: 1, profile: 2, px: 0.14, py: -0.12, vx: -0.45, vy: 0.37, spin: -5.2),
                MechanismMarbleOrbitSpec(rotor: 2, profile: 3, px: -0.22, py: 0.16, vx: 0.41, vy: 0.43, spin: 5.8)
            ],
            euclidean: [
                MechanismEuclideanRotorSpec(rotor: 0, pulses: 3, steps: 5, star: 0.20),
                MechanismEuclideanRotorSpec(rotor: 1, pulses: 5, steps: 7, star: 0.24),
                MechanismEuclideanRotorSpec(rotor: 2, pulses: 7, steps: 11, star: 0.26)
            ]
        ),
        HorologyMechanismPreset(
            id: "horology-32-pentagram-suikinkutsu-handpan", number: 32, title: "Kyoto Steel & Cistern Star",
            subtitle: "E(5,12) + E(7,15) + E(8,15) + E(11,16) Hybrid Nitride Jar", family: .euclideanHandpan, materialID: "mat-22-nitrided-handpan-steel",
            provenance: "Four deep-indented Euclidean star shells resonating in Japanese In-Sen tuning above an active Shigaraki water-droplet chamber.",
            tempo: 90.0, rootMidi: 61, temperament: .japaneseInSen, topology: 0,
            sides: (5, 7, 8, 11, 0), motionRate: 0.96, tilt: (0.05, 0.31), vortexWell: 0.83,
            bodyKind: 2, modulus: 0.96, aspect: 1.40, mallet: 0.44, strike: (0.29, 0.37), decaySec: 3.70,
            bubbleMix: 0.58, boxSize: 0.69, wetMix: 0.48, masterGain: 0.83,
            marbles: [
                MechanismMarbleOrbitSpec(rotor: 0, profile: 2, px: 0.05, py: 0.06, vx: 0.46, vy: -0.33, spin: 7.7),
                MechanismMarbleOrbitSpec(rotor: 1, profile: 1, px: -0.13, py: 0.11, vx: -0.43, vy: 0.37, spin: -8.3),
                MechanismMarbleOrbitSpec(rotor: 2, profile: 2, px: 0.21, py: -0.15, vx: 0.40, vy: 0.42, spin: 6.9),
                MechanismMarbleOrbitSpec(rotor: 3, profile: 5, px: -0.30, py: -0.21, vx: -0.37, vy: 0.44, spin: -9.1)
            ],
            euclidean: [
                MechanismEuclideanRotorSpec(rotor: 0, pulses: 5, steps: 12, star: 0.30),
                MechanismEuclideanRotorSpec(rotor: 1, pulses: 7, steps: 15, star: 0.32),
                MechanismEuclideanRotorSpec(rotor: 2, pulses: 8, steps: 15, star: 0.25),
                MechanismEuclideanRotorSpec(rotor: 3, pulses: 11, steps: 16, star: 0.34)
            ]
        )
    ]
}
