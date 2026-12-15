# Privacy Policy — PolyBox: Horological Studio

**Effective Date:** December 13, 2026
**Applies To:** `PolyBox` (`com.polybox.horology`), `PolyBox Horology AUv3` (`com.polybox.horology.auv3`), and `PolyBox Horology Widget Extension` (`com.polybox.horology.widget`)

## Overview

PolyBox is a 100% offline physical-modeling acoustic synthesizer, horological polyrhythm workstation, and ear-training instrument. Protecting user privacy is built directly into the architecture: **PolyBox does not collect, store, transmit, sell, or share any personal data.**

## Data Collection & Network Usage

- **Data Collected:** None (`Data Not Collected` in App Store Connect).
- **Third-Party Analytics / Crash Reporting / Ads / SDKs:** None. PolyBox embeds zero third-party SDKs, telemetry frameworks, advertising identifiers (IDFA), or tracking libraries.
- **Internet & Server Transmission:** PolyBox makes no external network requests and requires no user account, login, or cloud backend. All DSP synthesis, modal physics, audio recording, loop export (WAV/MIDI), FSRS spaced-repetition ledgers, and custom presets stay strictly on your device.

## Local Storage & App Group Sharing

- Custom horological mechanism presets, practice mastery metrics (FSRS stability/Brier scores), and active widget telemetry snapshots are saved locally inside the user's app sandbox and shared local App Group container (`group.com.polybox.horology.shared`) strictly so your Home Screen widgets display accurate offline status.
- Exported `.pbx` binary preset files, `.wav` stereo loops, and `.mid` Format-1 MIDI files are written only when explicitly initiated by the user via system Share or File Exporter sheets.

## Apple Required Reason API Declaration (`PrivacyInfo.xcprivacy`)

In full compliance with Apple App Store Privacy Manifest guidelines:
- **`PolyBoxHost` (`Sources/Resources/PrivacyInfo.xcprivacy`)**:
  - `NSPrivacyTracking`: `false`
  - `NSPrivacyCollectedDataTypes`: empty (`Data Not Collected`)
  - `NSPrivacyAccessedAPITypes`: Declares `NSPrivacyAccessedAPICategorySystemBootTime` (`35F9.1`) solely for on-device non-tracking timing and initialization: `ProcessInfo.processInfo.systemUptime` (procedural RNG seeding for local stochastic physics in `SplitMix64RNG`) and `CACurrentMediaTime()` (Metal shader frame-delta timing in `MetalObservatoryShaderHostView`), as declared in `Sources/Resources/PrivacyInfo.xcprivacy`.
- **`PolyBoxAUv3` (`PolyBoxAUv3/PrivacyInfo.xcprivacy`) & `PolyBoxWidgetExtension` (`WidgetExtension/PrivacyInfo.xcprivacy`)**:
  - `NSPrivacyTracking`: `false`
  - `NSPrivacyCollectedDataTypes`: empty
  - `NSPrivacyAccessedAPITypes`: empty (zero restricted Required Reason APIs invoked inside either extension).

## Children's Privacy

PolyBox does not knowingly collect personal information from anyone, including children under 13 (or the applicable age in your jurisdiction), because no personal data is collected at all.

## Contact

For support, App Review inquiries, or questions about this policy, visit [https://demo2b.com/music_one/support.html](https://demo2b.com/music_one/support.html) or use the Support URL listed on the App Store product page.
