# App Store Review & Privacy Compliance Notes — PolyBox

## 1. Export Compliance (`ITSAppUsesNonExemptEncryption`)

- `Sources/Resources/PolyBoxHost-Info.plist` explicitly sets `<key>ITSAppUsesNonExemptEncryption</key><false/>`.
- CryptoKit (`SHA256`) and zlib CRC32 are used strictly for **local offline preset integrity verification** (`.pbx` binary mechanism presets and vault backup checksums), with **zero network cryptography** or proprietary cipher implementations.

## 2. Background Modes & Audio Session Justification

- `UIBackgroundModes` declares `audio` (`Sources/Resources/PolyBoxHost-Info.plist`).
- **Reviewer Test Guidance**: PolyBox is a continuous generative acoustic instrument and polyrhythmic synthesizer. Enabling `audio` background mode allows continuous escapement synthesis and practice click-tracks to remain audible if the performer locks the screen during tactile practice or switches briefly to read sheet music. Audio playback is active only when synthesis is running or explicitly auditioned.

## 3. Privacy Manifests Verification Summary

- `Sources/Resources/PrivacyInfo.xcprivacy`: Declares only `NSPrivacyAccessedAPICategorySystemBootTime` (`35F9.1`), covering `ProcessInfo.processInfo.systemUptime` in `Sources/Core/Architecture/SplitMix64RNG.swift` (local stochastic physics seeding) and `CACurrentMediaTime()` in `MetalObservatoryShaderHostView` (Metal shader frame-delta timing). `UserDefaults` API (`CA92.1`) and `FileTimestamp` (`C617.1`) APIs were audited and eliminated from runtime code, so unneeded reasons are NOT declared.
- `PolyBoxAUv3/PrivacyInfo.xcprivacy`: Empty `NSPrivacyAccessedAPITypes` (`<array/>`), `NSPrivacyTracking = false`.
- `WidgetExtension/PrivacyInfo.xcprivacy`: Empty `NSPrivacyAccessedAPITypes` (`<array/>`), `NSPrivacyTracking = false`.
- Zero `NSCameraUsageDescription`, `NSMicrophoneUsageDescription`, `NSLocation*`, `NSPhotoLibraryUsageDescription`, or `NSBluetooth*` permissions required or requested.

## 4. Reviewer Walkthrough Instructions (All 6 Workbenches + Extensions)

No sign-in, account creation, or network connection is needed (all features work 100% offline out of the box):

1. **Kinetic Arena (Tab 1)**:
   - Launches immediately into `#01 · Kyoto Tourbillon` at `96.0 BPM` with live rigid-body marbles striking concentric rotor walls.
   - Tap `Vortex` / `Epicycloid` / `Tourbillon`, toggle marble materials (`Glass` / `Tungsten` / `Ghost /2`), or drag any `DampedRotaryKnob` vertically to modulate speed, vortex attraction, mallet hardness, and decay.
   - Tap the `Sun/Moon` icon in the top-right bar to switch between **Obsidian Dark** and **Ceramic Daylight** themes, or tap the `Command` icon to open the Command Palette.
2. **Modal Luthiery (Tab 2)**:
   - Drag `(S)` Strike or `(P)` Pickup nodes inside the 2D Kirchhoff Plate canvas; tap `Snap Antinode` or `Strike Plate`.
   - Switch between `WATERFALL`, `MALLET LOOP`, `MATERIALS` (24 physical materials), and `DRILLS` (interactive fault-diagnosis verification).
3. **Microtonal (Tab 3)**:
   - Adjust Euclidean pulses/steps (`k`, `n`), tap presets (`E(5,8)`, `E(5,12)`), select a target rotor (`R1`–`R5`), and tap `Inject`.
   - Switch to `TONNETZ` (`5-Limit` / `7-Limit`), `ROUGHNESS` (`Snap Scale to Minima Valleys`), `TEMPERAMENTS` (11 world/historical scales), or `DRILLS`.
4. **Soundbox (Tab 4)**:
   - Select `1`, `2`, `4`, or `8` bars and `16-BIT`/`24-BIT`/`32-FLT`, then tap **Bounce 4-Bar WAV + MIDI** to generate a real zero-crossing stereo `.wav` + multi-track `.mid` file and reveal the system **Share** sheet button.
   - Switch between `CISTERN` (tap basin or `Drop` button for Suikinkutsu water droplet synthesis), `RT60 SPEC` (Schroeder decay + octave absorption), and `XY MORPH` (2D corner morph pad).
5. **Dojo (Tab 5)**:
   - Tap `LEFT PAD` and `RIGHT PAD` to log rhythmic transients on the 360° phase rose; use the `WAGER` (`25%..95%`) calibration pills and advance stages via the primary CTA button.
6. **Vault (Tab 6)**:
   - Tap `CATALOG` filters, preview any of 48 presets (`▶ Engage`), open `LESSONS` to run interactive `Inspect Fault` -> `Apply Reference Repair` verification, configure `MIDI MATRIX`, or use `ARCHIVE & PREFS` to export/import `.pbx` binary archives (both via system `.fileImporter` and Files app `Open In Place` on `.pbx`).
7. **AUv3 Audio Unit Extension (`PolyBoxAUv3`)**:
   - Open an iOS AUv3 host (e.g., GarageBand, AUM, or Logic Pro for iPad), instantiate an Audio Unit Instrument track, select **`PolyBox: Horological Polyrhythm Studio`** (`aumu` / `pbxm` / `PyBx`), and play MIDI notes to trigger real-time physical modal synthesis inside the host.
8. **WidgetKit Extension (`PolyBoxWidgetExtension`)**:
   - Long-press the iOS Home Screen, tap `+` -> `PolyBox`, and add the System Small or System Medium horological status widget.
9. **Scientific Observatory (16-Wing Acoustic & Horological Bench)**:
   - Tap the top-bar `LAB` (`scope`) icon in `PolyStageViewport` to open the 16-wing Scientific Observatory.
   - Explore all 16 horological, organological, psychoacoustic, and DSP wings, inspect the 176-mechanism vault and 64 interactive masterclass labs, and verify the `22/22 BENCH` calibration status across both Obsidian Dark and Ceramic Daylight themes.
