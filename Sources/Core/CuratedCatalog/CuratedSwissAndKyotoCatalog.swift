import Foundation

/// 【职责说明】：承载编号 `#01 ~ #16` 的瑞士同心陀飞轮家族（Swiss Concentric Tourbillon）与京都水琴窟陶瓮家族（Kyoto Suikinkutsu Cistern）出厂机芯。
/// 【设计模式】：静态领域数据分区切片（Curated Mechanism Partition I）。
/// 【设计原则】：遵循单一职责原则（SRP），每套机芯参数均与 `MaterialMechanicsCatalog` 真实杨氏模量及历史钟表/庭院声学原型严格对齐。
public enum CuratedSwissAndKyotoCatalog {
    /// 编号 `#01 ~ #08`：瑞士同心陀飞轮与三问报时音簧机芯组
    public static let swissTourbillonPresets: [HorologyMechanismPreset] = [
        HorologyMechanismPreset(
            id: "horology-01-kyoto-tourbillon", number: 1, title: "Kyoto Tourbillon",
            subtitle: "3 : 4 : 5 Concentric Borosilicate & Shigaraki Mist", family: .swissTourbillon, materialID: "mat-14-kyoto-borosilicate",
            provenance: "Flagship concentric three-cage escapement uniting 5-Limit pure intonation with Kyoto furin glass plate modes and subtle garden drip resonance.",
            tempo: 96.0, rootMidi: 60, temperament: .fiveLimitJust, topology: 0,
            sides: (3, 4, 5, 0, 0), motionRate: 1.00, tilt: (0.04, 0.34), vortexWell: 0.75,
            bodyKind: 1, modulus: 0.68, aspect: 1.38, mallet: 0.62, strike: (0.31, 0.43), decaySec: 2.40,
            bubbleMix: 0.18, boxSize: 0.52, wetMix: 0.32, masterGain: 0.85,
            marbles: [
                MechanismMarbleOrbitSpec(rotor: 0, profile: 1, px: 0.24, py: 0.16, vx: 0.88, vy: 0.62, spin: 4.5),
                MechanismMarbleOrbitSpec(rotor: 1, profile: 2, px: -0.22, py: 0.18, vx: -0.82, vy: 0.68, spin: -6.0),
                MechanismMarbleOrbitSpec(rotor: 2, profile: 3, px: 0.19, py: -0.14, vx: 0.86, vy: -0.58, spin: 5.2)
            ]
        ),
        HorologyMechanismPreset(
            id: "horology-02-geneva-minute-repeater", number: 2, title: "Geneva Minute Repeater",
            subtitle: "3 : 5 : 8 Phosphor-Bronze Cathedral Gongs", family: .swissTourbillon, materialID: "mat-18-phosphor-bronze-comb",
            provenance: "Modeled after 19th-century Vallee de Joux cathedral-gong pocket repeaters where hardened steel hammers strike tempered free-free bronze bars.",
            tempo: 88.0, rootMidi: 62, temperament: .werckmeisterIII, topology: 0,
            sides: (3, 5, 8, 0, 0), motionRate: 0.94, tilt: (-0.06, 0.29), vortexWell: 0.82,
            bodyKind: 0, modulus: 0.85, aspect: 1.16, mallet: 0.78, strike: (0.22, 0.37), decaySec: 3.35,
            bubbleMix: 0.00, boxSize: 0.21, wetMix: 0.22, masterGain: 0.84,
            marbles: [
                MechanismMarbleOrbitSpec(rotor: 0, profile: 3, px: 0.08, py: -0.06, vx: 0.54, vy: 0.29, spin: 8.0),
                MechanismMarbleOrbitSpec(rotor: 1, profile: 3, px: -0.18, py: 0.14, vx: -0.49, vy: -0.37, spin: -7.5),
                MechanismMarbleOrbitSpec(rotor: 2, profile: 4, px: 0.26, py: 0.18, vx: -0.36, vy: 0.51, spin: 6.4)
            ],
            edges: [MechanismEdgeModeOverride(rotor: 2, edge: 3, mode: 2), MechanismEdgeModeOverride(rotor: 2, edge: 7, mode: 1)]
        ),
        HorologyMechanismPreset(
            id: "horology-03-neuchatel-guilloche-trio", number: 3, title: "Neuchatel Guilloche",
            subtitle: "4 : 5 : 6 C36000 Watchmaker Brass Case", family: .swissTourbillon, materialID: "mat-17-horological-brass",
            provenance: "Tight 60-pulse major-triad polymeter housed inside a shallow engine-turned brass pocket enclosure with brisk early reflections.",
            tempo: 108.0, rootMidi: 65, temperament: .fiveLimitJust, topology: 0,
            sides: (4, 5, 6, 0, 0), motionRate: 1.12, tilt: (0.09, 0.31), vortexWell: 0.79,
            bodyKind: 1, modulus: 0.81, aspect: 1.52, mallet: 0.71, strike: (0.26, 0.39), decaySec: 1.75,
            bubbleMix: 0.02, boxSize: 0.16, wetMix: 0.19, masterGain: 0.86,
            marbles: [
                MechanismMarbleOrbitSpec(rotor: 0, profile: 3, px: -0.07, py: 0.09, vx: 0.57, vy: -0.31, spin: 5.0),
                MechanismMarbleOrbitSpec(rotor: 1, profile: 1, px: 0.15, py: -0.13, vx: -0.46, vy: 0.43, spin: -4.2),
                MechanismMarbleOrbitSpec(rotor: 2, profile: 2, px: -0.22, py: -0.19, vx: 0.42, vy: 0.48, spin: 7.1)
            ]
        ),
        HorologyMechanismPreset(
            id: "horology-04-breguet-hairspring-quartet", number: 4, title: "Blued Hairspring Quartet",
            subtitle: "3 : 4 : 7 : 9 Four-Cage High-Carbon Steel", family: .swissTourbillon, materialID: "mat-23-blued-clock-spring-steel",
            provenance: "Four concentric cages spinning over blued high-carbon spring steel chimes with crisp high-partial brilliance and minimal internal loss.",
            tempo: 92.0, rootMidi: 59, temperament: .pythagorean, topology: 0,
            sides: (3, 4, 7, 9, 0), motionRate: 0.96, tilt: (0.02, 0.38), vortexWell: 0.84,
            bodyKind: 0, modulus: 0.98, aspect: 1.24, mallet: 0.83, strike: (0.19, 0.34), decaySec: 3.80,
            bubbleMix: 0.00, boxSize: 0.28, wetMix: 0.25, masterGain: 0.82,
            marbles: [
                MechanismMarbleOrbitSpec(rotor: 0, profile: 4, px: 0.04, py: 0.06, vx: 0.51, vy: -0.36, spin: 10.5),
                MechanismMarbleOrbitSpec(rotor: 1, profile: 3, px: -0.12, py: 0.12, vx: -0.47, vy: 0.38, spin: -8.8),
                MechanismMarbleOrbitSpec(rotor: 2, profile: 3, px: 0.21, py: -0.15, vx: 0.41, vy: 0.44, spin: 6.2),
                MechanismMarbleOrbitSpec(rotor: 3, profile: 1, px: -0.29, py: 0.22, vx: -0.38, vy: -0.45, spin: -5.4)
            ],
            edges: [MechanismEdgeModeOverride(rotor: 3, edge: 2, mode: 2), MechanismEdgeModeOverride(rotor: 3, edge: 6, mode: 1)]
        ),
        HorologyMechanismPreset(
            id: "horology-05-schaffhausen-rosewood-regulator", number: 5, title: "Schaffhausen Regulator",
            subtitle: "3 : 5 : 6 Honduran Rosewood & Felt Hammers", family: .swissTourbillon, materialID: "mat-09-honduran-rosewood",
            provenance: "Railway master-clock regulator voiced with soft wool-felt hammers striking quarter-sawn rosewood bars inside an alpine spruce cabinet.",
            tempo: 84.0, rootMidi: 55, temperament: .fiveLimitJust, topology: 0,
            sides: (3, 5, 6, 0, 0), motionRate: 0.90, tilt: (-0.03, 0.33), vortexWell: 0.77,
            bodyKind: 0, modulus: 0.43, aspect: 1.44, mallet: 0.28, strike: (0.36, 0.47), decaySec: 1.95,
            bubbleMix: 0.04, boxSize: 0.41, wetMix: 0.29, masterGain: 0.88,
            marbles: [
                MechanismMarbleOrbitSpec(rotor: 0, profile: 0, px: 0.06, py: -0.07, vx: 0.45, vy: 0.33, spin: 3.2),
                MechanismMarbleOrbitSpec(rotor: 1, profile: 2, px: -0.16, py: -0.11, vx: 0.48, vy: -0.35, spin: -3.8),
                MechanismMarbleOrbitSpec(rotor: 2, profile: 0, px: 0.23, py: 0.17, vx: -0.41, vy: -0.43, spin: 2.9)
            ]
        ),
        HorologyMechanismPreset(
            id: "horology-06-glashutte-crystal-chronometer", number: 6, title: "Saxon Crystal Chronometer",
            subtitle: "4 : 7 : 9 Lead-Crystal Armonica Bowls", family: .swissTourbillon, materialID: "mat-13-lead-crystal-harmonica",
            provenance: "Pairs marine chronometer escapement ratios with high-density Franklin armonica lead crystal plates yielding luminous sustain.",
            tempo: 78.0, rootMidi: 64, temperament: .sevenLimitJust, topology: 0,
            sides: (4, 7, 9, 0, 0), motionRate: 0.86, tilt: (0.07, 0.27), vortexWell: 0.86,
            bodyKind: 1, modulus: 0.64, aspect: 1.29, mallet: 0.49, strike: (0.29, 0.41), decaySec: 4.20,
            bubbleMix: 0.08, boxSize: 0.47, wetMix: 0.36, masterGain: 0.83,
            marbles: [
                MechanismMarbleOrbitSpec(rotor: 0, profile: 1, px: -0.05, py: 0.08, vx: 0.46, vy: -0.39, spin: 9.4),
                MechanismMarbleOrbitSpec(rotor: 1, profile: 5, px: 0.17, py: 0.13, vx: -0.43, vy: 0.42, spin: -11.2),
                MechanismMarbleOrbitSpec(rotor: 2, profile: 1, px: -0.25, py: 0.20, vx: 0.37, vy: 0.49, spin: 7.8)
            ],
            edges: [MechanismEdgeModeOverride(rotor: 1, edge: 4, mode: 2)]
        ),
        HorologyMechanismPreset(
            id: "horology-07-jura-grand-sonnerie-five", number: 7, title: "Jura Grande Sonnerie",
            subtitle: "3 : 4 : 5 : 6 : 8 Full Five-Rotor Westminster", family: .swissTourbillon, materialID: "mat-20-carillon-cast-bronze",
            provenance: "All five concentric cages active simultaneously in a 120-pulse grand sonnerie carillon architecture cast in Flemish high-tin bell bronze.",
            tempo: 102.0, rootMidi: 58, temperament: .werckmeisterIII, topology: 0,
            sides: (3, 4, 5, 6, 8), motionRate: 1.04, tilt: (-0.05, 0.36), vortexWell: 0.88,
            bodyKind: 1, modulus: 0.91, aspect: 1.61, mallet: 0.74, strike: (0.24, 0.36), decaySec: 3.60,
            bubbleMix: 0.00, boxSize: 0.56, wetMix: 0.34, masterGain: 0.80,
            marbles: [
                MechanismMarbleOrbitSpec(rotor: 0, profile: 3, px: 0.05, py: 0.05, vx: 0.52, vy: -0.32, spin: 6.0),
                MechanismMarbleOrbitSpec(rotor: 1, profile: 3, px: -0.11, py: 0.10, vx: -0.48, vy: 0.36, spin: -6.5),
                MechanismMarbleOrbitSpec(rotor: 2, profile: 2, px: 0.18, py: -0.14, vx: 0.44, vy: 0.41, spin: 5.5),
                MechanismMarbleOrbitSpec(rotor: 3, profile: 4, px: -0.27, py: -0.18, vx: 0.39, vy: -0.46, spin: -7.2),
                MechanismMarbleOrbitSpec(rotor: 4, profile: 1, px: 0.35, py: 0.24, vx: -0.35, vy: 0.48, spin: 8.4)
            ],
            edges: [MechanismEdgeModeOverride(rotor: 4, edge: 1, mode: 1), MechanismEdgeModeOverride(rotor: 4, edge: 5, mode: 2)]
        ),
        HorologyMechanismPreset(
            id: "horology-08-observatory-tuning-fork-chronograph", number: 8, title: "Observatory Reference Fork",
            subtitle: "5 : 7 : 11 High-Q Reference Alloy Standard", family: .swissTourbillon, materialID: "mat-24-beryllium-tuning-fork",
            provenance: "Prime-number 385-pulse non-repeating observatory chronometer exciting ultra-pure reference tuning-fork bars with crystal harmonics.",
            tempo: 114.0, rootMidi: 67, temperament: .fiveLimitJust, topology: 0,
            sides: (5, 7, 11, 0, 0), motionRate: 1.08, tilt: (0.03, 0.30), vortexWell: 0.90,
            bodyKind: 0, modulus: 1.00, aspect: 1.08, mallet: 0.67, strike: (0.21, 0.28), decaySec: 4.50,
            bubbleMix: 0.00, boxSize: 0.24, wetMix: 0.20, masterGain: 0.81,
            marbles: [
                MechanismMarbleOrbitSpec(rotor: 0, profile: 3, px: 0.07, py: -0.04, vx: 0.56, vy: 0.34, spin: 12.0),
                MechanismMarbleOrbitSpec(rotor: 1, profile: 4, px: -0.15, py: 0.12, vx: -0.50, vy: -0.39, spin: -9.5),
                MechanismMarbleOrbitSpec(rotor: 2, profile: 5, px: 0.24, py: -0.21, vx: 0.43, vy: 0.47, spin: 11.0)
            ]
        )
    ]

    /// 编号 `#09 ~ #16`：京都信乐烧水琴窟与竹林滴水陶瓮机芯组
    public static let kyotoSuikinkutsuPresets: [HorologyMechanismPreset] = [
        HorologyMechanismPreset(
            id: "horology-09-arashiyama-bamboo-cistern", number: 9, title: "Arashiyama Bamboo Cistern",
            subtitle: "3 : 5 : 7 In-Sen Stoneware & Upward Droplet Chirp", family: .kyotoSuikinkutsu, materialID: "mat-11-shigaraki-stoneware",
            provenance: "Buried inverted Shigaraki jar beneath river pebbles; jade marbles trigger sympathetic Minnaert bubbles in Japanese In-Sen pentatonic.",
            tempo: 72.0, rootMidi: 62, temperament: .japaneseInSen, topology: 0,
            sides: (3, 5, 7, 0, 0), motionRate: 0.85, tilt: (0.05, 0.28), vortexWell: 0.72,
            bodyKind: 1, modulus: 0.54, aspect: 1.32, mallet: 0.46, strike: (0.34, 0.45), decaySec: 3.20,
            bubbleMix: 0.74, boxSize: 0.68, wetMix: 0.52, masterGain: 0.86,
            marbles: [
                MechanismMarbleOrbitSpec(rotor: 0, profile: 2, px: 0.06, py: 0.07, vx: 0.42, vy: -0.33, spin: 5.8),
                MechanismMarbleOrbitSpec(rotor: 1, profile: 1, px: -0.15, py: 0.10, vx: -0.39, vy: 0.37, spin: -4.9),
                MechanismMarbleOrbitSpec(rotor: 2, profile: 2, px: 0.22, py: -0.17, vx: 0.36, vy: 0.41, spin: 6.3)
            ]
        ),
        HorologyMechanismPreset(
            id: "horology-10-ryoanji-moss-tsukubai", number: 10, title: "Ryoan-ji Moss Tsukubai",
            subtitle: "4 : 5 : 9 Iwato Dark Scale & Deep Earthen Cavern", family: .kyotoSuikinkutsu, materialID: "mat-11-shigaraki-stoneware",
            provenance: "Meditative wash-basin drip resonator tuned to the shadowy semitone intervals of Iwato scale inside a deep subterranean cistern.",
            tempo: 64.0, rootMidi: 57, temperament: .japaneseIwato, topology: 2,
            sides: (4, 5, 9, 0, 0), motionRate: 0.78, tilt: (-0.08, 0.26), vortexWell: 0.66,
            bodyKind: 2, modulus: 0.54, aspect: 1.18, mallet: 0.38, strike: (0.37, 0.42), decaySec: 4.10,
            bubbleMix: 0.82, boxSize: 0.84, wetMix: 0.58, masterGain: 0.85,
            marbles: [
                MechanismMarbleOrbitSpec(rotor: 0, profile: 2, px: -0.04, py: 0.09, vx: 0.38, vy: -0.31, spin: 4.1),
                MechanismMarbleOrbitSpec(rotor: 1, profile: 0, px: 0.14, py: -0.12, vx: -0.37, vy: 0.34, spin: -3.6),
                MechanismMarbleOrbitSpec(rotor: 2, profile: 1, px: -0.24, py: 0.18, vx: 0.33, vy: 0.39, spin: 5.0)
            ],
            edges: [MechanismEdgeModeOverride(rotor: 2, edge: 1, mode: 1), MechanismEdgeModeOverride(rotor: 2, edge: 5, mode: 2)]
        ),
        HorologyMechanismPreset(
            id: "horology-11-celadon-teahouse-rain", number: 11, title: "Celadon Teahouse Eaves",
            subtitle: "3 : 4 : 6 : 7 High-Fired Porcelain & Spring Rain", family: .kyotoSuikinkutsu, materialID: "mat-12-porcelain-celadon",
            provenance: "Crisp high-fired celadon porcelain plates catching roof-eave droplets across four nested polygons with glistening upper partials.",
            tempo: 86.0, rootMidi: 66, temperament: .japaneseInSen, topology: 0,
            sides: (3, 4, 6, 7, 0), motionRate: 0.95, tilt: (0.07, 0.32), vortexWell: 0.76,
            bodyKind: 1, modulus: 0.59, aspect: 1.47, mallet: 0.57, strike: (0.28, 0.38), decaySec: 2.85,
            bubbleMix: 0.64, boxSize: 0.58, wetMix: 0.45, masterGain: 0.84,
            marbles: [
                MechanismMarbleOrbitSpec(rotor: 0, profile: 1, px: 0.05, py: -0.05, vx: 0.47, vy: 0.32, spin: 7.2),
                MechanismMarbleOrbitSpec(rotor: 1, profile: 1, px: -0.13, py: 0.11, vx: -0.44, vy: -0.35, spin: -6.8),
                MechanismMarbleOrbitSpec(rotor: 2, profile: 2, px: 0.20, py: 0.15, vx: -0.38, vy: 0.43, spin: 5.9),
                MechanismMarbleOrbitSpec(rotor: 3, profile: 1, px: -0.30, py: -0.21, vx: 0.36, vy: 0.40, spin: -7.4)
            ]
        ),
        HorologyMechanismPreset(
            id: "horology-12-kiri-koto-water-pavilion", number: 12, title: "Paulownia Water Pavilion",
            subtitle: "3 : 5 : 8 Aged Kiri Soundboard over Pond Jar", family: .kyotoSuikinkutsu, materialID: "mat-05-sitka-spruce",
            provenance: "Combines low-density orthotropic tonewood resonance with gentle pond-surface droplet chirps in pure 5-Limit pentatonic harmony.",
            tempo: 80.0, rootMidi: 60, temperament: .japaneseInSen, topology: 0,
            sides: (3, 5, 8, 0, 0), motionRate: 0.92, tilt: (-0.04, 0.30), vortexWell: 0.74,
            bodyKind: 1, modulus: 0.27, aspect: 1.66, mallet: 0.35, strike: (0.39, 0.46), decaySec: 2.50,
            bubbleMix: 0.56, boxSize: 0.62, wetMix: 0.44, masterGain: 0.87,
            marbles: [
                MechanismMarbleOrbitSpec(rotor: 0, profile: 0, px: 0.07, py: 0.06, vx: 0.43, vy: -0.30, spin: 3.4),
                MechanismMarbleOrbitSpec(rotor: 1, profile: 2, px: -0.16, py: -0.12, vx: 0.41, vy: 0.36, spin: -4.5),
                MechanismMarbleOrbitSpec(rotor: 2, profile: 2, px: 0.24, py: -0.18, vx: -0.37, vy: 0.42, spin: 4.8)
            ],
            edges: [MechanismEdgeModeOverride(rotor: 2, edge: 2, mode: 2), MechanismEdgeModeOverride(rotor: 2, edge: 6, mode: 4)]
        ),
        HorologyMechanismPreset(
            id: "horology-13-enrian-shishi-odoshi-pendulum", number: 13, title: "Shishi-Odoshi Bamboo Rocker",
            subtitle: "3 : 4 : 7 Coupled Pendulum Tilt & Stone Basin Knock", family: .kyotoSuikinkutsu, materialID: "mat-10-african-blackwood",
            provenance: "Simulates the periodic tipping of a water-filled bamboo deer-scarer tube through Lissajous pendulum gravity modulation and dense wood clack.",
            tempo: 68.0, rootMidi: 53, temperament: .japaneseInSen, topology: 2,
            sides: (3, 4, 7, 0, 0), motionRate: 0.84, tilt: (0.24, 0.44), vortexWell: 0.58,
            bodyKind: 0, modulus: 0.48, aspect: 1.35, mallet: 0.54, strike: (0.32, 0.41), decaySec: 1.90,
            bubbleMix: 0.78, boxSize: 0.71, wetMix: 0.49, masterGain: 0.88,
            marbles: [
                MechanismMarbleOrbitSpec(rotor: 0, profile: 2, px: -0.06, py: 0.08, vx: 0.49, vy: -0.35, spin: 6.7),
                MechanismMarbleOrbitSpec(rotor: 1, profile: 0, px: 0.15, py: 0.12, vx: -0.42, vy: 0.39, spin: -5.1),
                MechanismMarbleOrbitSpec(rotor: 2, profile: 5, px: -0.23, py: -0.19, vx: 0.39, vy: 0.44, spin: 8.2)
            ]
        ),
        HorologyMechanismPreset(
            id: "horology-14-fused-quartz-zen-singing-jar", number: 14, title: "Fused Quartz Zen Bowl",
            subtitle: "5 : 6 : 9 Ultra-Low-Loss Silica & Mist Bubbles", family: .kyotoSuikinkutsu, materialID: "mat-15-fused-quartz-silica",
            provenance: "Optical fused-quartz Bessel shell floating above a subterranean water cistern with six-second crystalline modal bloom.",
            tempo: 60.0, rootMidi: 64, temperament: .fiveLimitJust, topology: 0,
            sides: (5, 6, 9, 0, 0), motionRate: 0.74, tilt: (0.01, 0.25), vortexWell: 0.85,
            bodyKind: 2, modulus: 0.73, aspect: 1.22, mallet: 0.42, strike: (0.27, 0.35), decaySec: 5.80,
            bubbleMix: 0.69, boxSize: 0.89, wetMix: 0.61, masterGain: 0.81,
            marbles: [
                MechanismMarbleOrbitSpec(rotor: 0, profile: 1, px: 0.05, py: 0.07, vx: 0.37, vy: -0.29, spin: 8.9),
                MechanismMarbleOrbitSpec(rotor: 1, profile: 2, px: -0.14, py: 0.13, vx: -0.35, vy: 0.34, spin: -7.6),
                MechanismMarbleOrbitSpec(rotor: 2, profile: 1, px: 0.23, py: -0.16, vx: 0.32, vy: 0.38, spin: 9.1)
            ]
        ),
        HorologyMechanismPreset(
            id: "horology-15-fushimi-furin-wind-corridor", number: 15, title: "Fushimi Furin Corridor",
            subtitle: "4 : 7 : 10 : 11 Wind-Bell Glass Polyrhythm", family: .kyotoSuikinkutsu, materialID: "mat-14-kyoto-borosilicate",
            provenance: "Hundreds of suspended borosilicate glass wind-chimes stirred by cross-breeze Magnus spin over wet courtyard flagstones.",
            tempo: 98.0, rootMidi: 69, temperament: .japaneseInSen, topology: 2,
            sides: (4, 7, 10, 11, 0), motionRate: 1.06, tilt: (-0.19, 0.31), vortexWell: 0.69,
            bodyKind: 1, modulus: 0.68, aspect: 1.41, mallet: 0.61, strike: (0.25, 0.37), decaySec: 3.10,
            bubbleMix: 0.61, boxSize: 0.64, wetMix: 0.47, masterGain: 0.82,
            marbles: [
                MechanismMarbleOrbitSpec(rotor: 0, profile: 1, px: 0.06, py: -0.05, vx: 0.50, vy: 0.35, spin: 14.5),
                MechanismMarbleOrbitSpec(rotor: 1, profile: 1, px: -0.15, py: 0.11, vx: -0.46, vy: -0.38, spin: -13.2),
                MechanismMarbleOrbitSpec(rotor: 2, profile: 5, px: 0.22, py: 0.16, vx: -0.40, vy: 0.45, spin: 15.0),
                MechanismMarbleOrbitSpec(rotor: 3, profile: 1, px: -0.31, py: -0.22, vx: 0.38, vy: -0.42, spin: -12.4)
            ],
            edges: [MechanismEdgeModeOverride(rotor: 2, edge: 3, mode: 1), MechanismEdgeModeOverride(rotor: 3, edge: 5, mode: 2)]
        ),
        HorologyMechanismPreset(
            id: "horology-16-philosophers-canal-nocturne", number: 16, title: "Philosopher's Canal Nocturne",
            subtitle: "3 : 5 : 6 : 9 Midnight Iwato & Dual Stone Jars", family: .kyotoSuikinkutsu, materialID: "mat-11-shigaraki-stoneware",
            provenance: "Late-autumn nocturnal water clock combining coupled Euclidean 5-in-8 syncopation with dual resonant Shigaraki cistern modes.",
            tempo: 74.0, rootMidi: 58, temperament: .japaneseIwato, topology: 0,
            sides: (3, 5, 6, 9, 0), motionRate: 0.88, tilt: (0.06, 0.29), vortexWell: 0.78,
            bodyKind: 1, modulus: 0.56, aspect: 1.50, mallet: 0.44, strike: (0.33, 0.44), decaySec: 3.65,
            bubbleMix: 0.86, boxSize: 0.79, wetMix: 0.55, masterGain: 0.84,
            marbles: [
                MechanismMarbleOrbitSpec(rotor: 0, profile: 2, px: -0.05, py: 0.06, vx: 0.41, vy: -0.32, spin: 5.3),
                MechanismMarbleOrbitSpec(rotor: 1, profile: 2, px: 0.13, py: -0.11, vx: -0.40, vy: 0.35, spin: -6.1),
                MechanismMarbleOrbitSpec(rotor: 2, profile: 0, px: -0.21, py: 0.15, vx: 0.37, vy: 0.39, spin: 4.4),
                MechanismMarbleOrbitSpec(rotor: 3, profile: 1, px: 0.29, py: -0.23, vx: -0.34, vy: -0.41, spin: -5.7)
            ],
            euclidean: [MechanismEuclideanRotorSpec(rotor: 1, pulses: 5, steps: 8, star: 0.14)]
        )
    ]
}
