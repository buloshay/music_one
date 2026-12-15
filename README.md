# PolyBox — Horological Polyrhythm, Modal Luthiery & Microtonal Studio

PolyBox is a native iOS/iPadOS (`17.0+`) physical-modeling acoustic instrument and rhythmic training studio combining a lock-free C++17 real-time DSP kernel (`PolyKinematicsCore`), 120Hz Metal visualization, a sandbox-safe AUv3 instrument plugin (`PolyBoxAUv3`), and interactive Home Screen widgets (`PolyBoxWidgetExtension`).

## Six Integrated Workbenches

1. **Kinetic Arena** — Rotating polygonal, epicycloid, and magnetic-dipole marble billiard polyrhythm engine rendered with Metal + haptic rim phase-locking.
2. **Modal Luthiery Lab** — 2D Kirchhoff nodal Chladni plate explorer, 8-mode isometric decay waterfall, contact hysteresis curve, and 24 calibrated materials.
3. **Euclidean & Microtonal Forge** — Computational geometry star-cavity forge `E(k, n)`, 5-Limit / 7-Limit Tonnetz harmonic lattice, Sethares roughness valley alignment, and 11 historical/world temperaments.
4. **Soundbox & Tape Looper** — Buried Shigaraki Suikinkutsu water-cistern acoustics, 8x8 Hadamard FDN Schroeder RT60 analyzer, 2D bilinear XY preset morph pad, and seamless zero-crossing WAV + Format-1 MIDI loop bounce.
5. **Polyrhythm Dojo** — Five-stage rhythmic internalization trainer with 360° polar phase coherence diagnostics, Murphy-Brier wagering calibration, and FSRS v4.5 mastery queue.
6. **Horology Vault** — 48 factory mechanisms, 36 interactive fault-diagnosis drills, CoreMIDI matrix routing, and CRC32/SHA-256 verified `.pbx` binary preset bundles.

## Architecture Overview

```text
├── PolyKinematicsCore/   # C++17 lock-free SPSC DSP, Modal Pool, Suikinkutsu bubble & FDN engines, ObjC++ bridge
├── Sources/
│   ├── Core/             # Clean Architecture domain models, FSRS/Brier pedagogy, Tunings, Storage, WidgetBridge
│   ├── DesignSystem/     # Smoked Obsidian & Ceramic Daylight themes, rotary knobs, horological decorators
│   ├── Features/         # Modular MVVM+Facade workbenches (Pieces 1–6) & shared chassis
│   ├── App/              # Lifecycle, DI container, deep links, adaptive iPhone/iPad viewport
│   └── Resources/        # Info.plist, Entitlements, PrivacyInfo.xcprivacy, Metal shaders, AppIcon
├── PolyBoxAUv3/          # AUv3 Instrument Extension (`aumu` / `pbxm` / `PyBx`, sandboxSafe)
├── WidgetExtension/      # WidgetKit gauges & App Intents shared via App Group
├── Tests/                # PolyBoxTests (unit/DSP) & PolyBoxUITests (XCUITest flows)
├── AppStore/             # Metadata, Privacy Policy, Review Notes, Screenshot automation, Submission Checklist
├── Config/               # SigningConfig.xcconfig
├── scripts/              # configure_apple_signing.sh
└── project.yml           # XcodeGen build specification (Swift 6.0 complete concurrency, -warnings-as-errors)
```

## Quick Build & Test

### 1. Codebase Quality & Compliance Audit
```bash
python3 .gauntlet/scripts/audit_codebase.py
```

### 2. Build & Run Dual-Simulator Tests
```bash
xcodebuild test \
  -project PolyBox.xcodeproj \
  -scheme PolyBoxHost \
  -destination 'platform=iOS Simulator,name=iPhone 17'
```

### 3. Capture Official App Store Screenshots
```bash
./AppStore/capture_store_screenshots.sh
```

### 4. Configure Apple Signing & Release Archive
```bash
./scripts/configure_apple_signing.sh <YOUR_10_CHAR_TEAM_ID>
```
Then see [`AppStore/SUBMISSION_CHECKLIST.md`](AppStore/SUBMISSION_CHECKLIST.md) for final Xcode Archive upload and App Store Connect steps.
