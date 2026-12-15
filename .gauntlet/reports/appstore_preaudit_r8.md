# App Store Connect & Apple Review Guidelines Pre-Audit Report (R8)

**Project**: `PolyBox: Horological Studio` (`/Users/xia/mobile_project/music_one`)  
**Targets Audited**: `PolyBoxHost` (`com.polybox.horology`), `PolyBoxAUv3` (`com.polybox.horology.auv3`), `PolyBoxWidgetExtension` (`com.polybox.horology.widget`), `PolyKinematicsCore` (C++17 static library)  
**Audit Date**: 2026-12-14  
**Audit Method**: Read-only evidence-based static & artifact inspection across all production source files, `project.yml`, `Info.plist`s, `PrivacyInfo.xcprivacy` manifests, built `.app`/`.appex` bundles in `.gauntlet/DerivedData`, `AppStore/` metadata/web pages/screenshots, and `r8` build/test/critic reports.

---

## 1. Top Executive Verdict

**VERDICT: `CONDITIONAL PASS (P1 local polish recommended)`**

- **Zero P0 Blockers**: No `P0_PRIVACY_GAP` (all 3 targets bundle valid `PrivacyInfo.xcprivacy` manifests matching every scanned Required Reason API), zero network/tracking/permission leaks, zero dead buttons/placeholders/crashes, `AppIcon.png` is strictly `1024x1024` opaque RGB (`hasAlpha: no`), and all 3 targets + iPhone/iPad test suites passed `r8` builds.
- **4 Recommended P1 Items Before App Store Submission**:
  1. **P1-1 (Guideline 2.3.1)**: Remove the unimplemented Lock Screen widget claim from `AppStore/METADATA.md` and `AppStore/PRIVACY_AND_REVIEW_NOTES.md` (or register `.accessoryCircular`/`.accessoryRectangular` in `PolyBoxWidgetBundle.swift`).
  2. **P1-2 (Guideline 1.5 / 2.3)**: Add an actionable developer contact email (`mailto:`) or support channel to `AppStore/web/support.html` and redeploy to `demo2b.com`.
  3. **P1-3 (Guideline 2.3)**: Sync `AppStore/PRIVACY_AND_REVIEW_NOTES.md` to document the top-bar `LAB` (`scope`) button that opens the 16-Wing Scientific Observatory.
  4. **P1-4 (Guideline 2.3.3)**: Polish residual screenshot clipping/truncation in `Microtonal` (iPhone bottom Tonnetz row clip; iPad Euclidean pill `...` truncation) and `Soundbox` (`L · WAV` / `R · MIDI` waveform label overlap) before final App Store Connect screenshot upload.

---

## 2. Structured Compliance Matrix by Apple Guideline

| Guideline | Audit Area | Verdict | Concrete Evidence & Exact Paths |
| :--- | :--- | :--- | :--- |
| **2.1** | 6 Core Workbenches, CommandPalette, 16-Wing Observatory Completeness | **PASS** | Full scan across `Sources/`, `PolyBoxAUv3/`, `WidgetExtension/`: **0** `TODO`/`FIXME`/`Coming Soon`/`Not Implemented`/`TBD` hits, **0** empty `Button {}` / `action: {}` stubs, **0** `fatalError`/`preconditionFailure`/`assertionFailure` calls. All 6 workbenches + `HorologyCommandPaletteSheet` + `ScientificObservatoryRootView` (16 wings in `ObservatoryWing.allCases`) are wired cleanly in `Sources/App/PolyStageViewport.swift`. |
| **2.1** | `PolyBoxAUv3` Extension Viability & Embed | **PASS** | `project.yml` embeds `PolyBoxAUv3` (`embed: true`, `APPLICATION_EXTENSION_API_ONLY: YES`). `PolyBoxAUv3/PolyBoxAudioUnit.swift` implements real `AUAudioUnit` (`aumu`/`pbxm`/`PyBx`, `sandboxSafe: true`), 24-param `AUParameterTree`, zero-ARC `internalRenderBlock` with live MIDI Note-On, `fullState` persistence, and `nonisolated createAudioUnit`. `.gauntlet/reports/r8_auv3.log`: `** BUILD SUCCEEDED **`. |
| **2.1** | `PolyBoxWidgetExtension` Viability & Embed | **PASS** | `project.yml` embeds `PolyBoxWidgetExtension` (`embed: true`). `WidgetExtension/PolyBoxWidgetBundle.swift` registers `DailyHorologyMechanismWidget` & `PolyrhythmDueRecallWidget` reading shared App Group (`group.com.polybox.horology.shared`) via `AppGroupWidgetSnapshotBridge`. `.gauntlet/reports/r8_widget.log`: `** BUILD SUCCEEDED **`. |
| **2.1** | Deep Links (`polybox://`) & Launch Flags (`-ui-theme`, `-ui-screen`) | **PASS (P2 note)** | `Sources/App/PolyBoxLaunchConfig.swift` safely parses `-ui-theme`, `-ui-screen`, `-ui-observatory`, `-ui-preset`, and `polybox://open?workbench=...&preset=...&theme=...` with nil-safe fallback (zero crash paths). Active widgets emit `polybox://open?workbench=arena&preset=...` and `polybox://open?workbench=dojo`. *(P2-1: unused `HorologyWidgetComplicationEngine.swift:203` emits path-style `"polybox://workbench/polyrhythm-dojo"`.)* |
| **2.3** | `AppStore/METADATA.md` Strict Character Limits | **PASS** | Exact UTF-8 character counts verified via `perl`: App Name `"PolyBox: Horological Studio"` = **27 / 30**; Subtitle `"Polyrhythm & Modal Synth Lab"` = **28 / 30**; Promotional Text = **158 / 170**; Keywords = **94 / 100**; Description = **3,242 / 4,000**; What's New = **292 / 4,000**. URLs (`https://demo2b.com/music_one/support.html`, `https://demo2b.com/music_one/`) are valid HTTPS. |
| **2.3** | Metadata Numerical Claims vs. `Sources/` Implementation | **P1** | Verified 1:1 matches: `48` mechanisms (`Sources/Core/CuratedCatalog/Curated*.swift` = **48**), `36` lessons (`Interactive*.swift` = **36**), `24` luthiery materials (`MaterialMechanicsCatalog.swift` = **24**), `11` temperaments (`MicrotonalTemperamentDescriptor` cases `0..10` = **11**), `16` architectural wall enclosures (`RoomMaterialAbsorptionCatalog.allWallMaterials` = **16**), `16` Observatory wings (`ObservatoryWing` cases `0..15` = **16**). **Mismatch (P1-1)**: `METADATA.md` & `PRIVACY_AND_REVIEW_NOTES.md` claim **Lock Screen** WidgetKit gauges, but `PolyBoxWidgetBundle.swift` only declares `.supportedFamilies([.systemSmall, .systemMedium])` (Home Screen only). |
| **2.3 / 1.5** | `PRIVACY_AND_REVIEW_NOTES.md` & Support URL (`demo2b.com`) | **P1** | **P1-2**: `AppStore/web/support.html` has no `mailto:` or contact channel (Guideline 1.5 risk). **P1-3**: `PRIVACY_AND_REVIEW_NOTES.md` Steps 1–8 omit the header `LAB` (`scope`) Scientific Observatory entry point (`PolyStageViewport.swift:152,245`). |
| **2.3.3** | Official Store Screenshots & `r8` Critic Findings | **P1** | All 12 PNGs in `AppStore/Screenshots/iPhone_6_9/` (`1320x2868`, `hasAlpha=no`) and `AppStore/Screenshots/iPad_13/` (`2064x2752`, `hasAlpha=no`) satisfy App Store Connect pixel/alpha specs and won 24/24 blind-critic matchups. **P1-4**: `r8_critic_a.json` & `r8_critic_b.json` flag minor clipping/truncation in `03_microtonal_tonnetz_dark.png` (iPhone bottom Tonnetz nodes clipped; iPad 5/8 Euclidean pills truncated with `...`) and `04_soundbox_looper_light.png` (`L · WAV`/`R · MIDI` overlap waveform edges). |
| **2.5.1 / 5.1.1** | Required Reason API Full-Codebase Scan | **PASS** | Scanned `Sources/`, `PolyBoxAUv3/`, `WidgetExtension/`, `PolyKinematicsCore/`:<br>• `UserDefaults` / `@AppStorage`: **0 hits**<br>• `FileTimestamp` (`fileModificationDate`, `creationDate`, `stat`, `fstat`, `getattrlist`): **0 hits**<br>• `DiskSpace` (`volumeAvailableCapacity`, `statfs`, `NSFileSystemFreeSize`): **0 hits**<br>• `ActiveKeyboards` (`activeInputModes`): **0 hits**<br>• `SystemBootTime`: **2 files** in `PolyBoxHost` only — `Sources/Core/Architecture/SplitMix64RNG.swift:107` (`ProcessInfo.processInfo.systemUptime`) and `Sources/Features/Observatory/MetalObservatoryShaderHostView.swift:214,268` (`CACurrentMediaTime()`). Both are covered by `NSPrivacyAccessedAPICategorySystemBootTime` (`35F9.1`) declared in `Sources/Resources/PrivacyInfo.xcprivacy`.<br>• Network/Tracking/Permissions (`URLSession`, `NWConnection`, `ASIdentifierManager`, `ATTrackingManager`, `CLLocationManager`, `AVCaptureDevice`, `CBCentralManager`, `PHPhotoLibrary`, `StoreKit`): **0 hits**.<br>• `CoreMotion`: `CMMotionManager` in `CoreMotionTiltDriver.swift` (accelerometer/gravity only — does NOT require `NSMotionUsageDescription`). |
| **5.1.1** | `PrivacyInfo.xcprivacy` Packaging Across All 3 Targets | **PASS** | Verified in both `PolyBox.xcodeproj/project.pbxproj` (lines 82, 202, 210, 1811, 1819, 1827) AND built `.gauntlet/DerivedData/.../PolyBoxHost.app`:<br>• `PolyBoxHost.app/PrivacyInfo.xcprivacy` (696 B): `NSPrivacyTracking=false`, `NSPrivacyCollectedDataTypes=[]`, `SystemBootTime` (`35F9.1`).<br>• `PlugIns/PolyBoxAUv3.appex/PrivacyInfo.xcprivacy` (397 B): `NSPrivacyTracking=false`, empty API types.<br>• `PlugIns/PolyBoxWidgetExtension.appex/PrivacyInfo.xcprivacy` (397 B): `NSPrivacyTracking=false`, empty API types. |
| **2.5.4 / 2.5.1** | `Info.plist`, Export Compliance, Background Audio, AppIcon | **PASS (P2 note)** | • `ITSAppUsesNonExemptEncryption = false` verified in `PolyBoxHost-Info.plist` & built `Info.plist`.<br>• `UIBackgroundModes = ["audio"]` justified by real continuous CoreAudio/C++17 synthesis.<br>• `AudioComponents`: `type=aumu`, `subtype=pbxm`, `manufacturer=PyBx`, `sandboxSafe=true`, `factoryFunction=PolyBoxAUv3.PolyBoxAUv3ViewController`.<br>• `UIDeviceFamily = [1, 2]`, iPhone Portrait+Landscape, iPad all 4 orientations.<br>• `AppIcon.png`: `1024x1024`, `hasAlpha: no`.<br>• *(P2-3: `Config/SigningConfig.xcconfig` has `DEVELOPMENT_TEAM =` blank — must be set before Archive.)* |
| **4.2 / 4.3** | Minimum Functionality, Design Craft & Anti-Spam Defense | **PASS** | Exceptional defense against 4.2/4.3: 101,783 production lines across 268 files, custom lock-free C++17 physical-modeling DSP (`PolyKinematicsCore`), 120Hz Metal shader/Canvas rendering, dual bespoke themes (Obsidian Darkroom & Ceramic Daylight), 6 workbenches + 16-Wing Scientific Observatory, native AUv3 instrument plugin + WidgetKit + AppIntents + `.pbx` document type + WAV/MIDI export. Zero generic template/WebView patterns. |

---

## 3. Numbered Finding List (Prioritized)

### P0 — Hard Blockers
*None identified.* All 3 Privacy Manifests, Info.plist declarations, AppIcon specs, and core functionalities pass App Review hard gates.

### P1 — Recommended Pre-Submission Fixes

1. **[P1-1] Guideline 2.3.1 — Lock Screen Widget Claimed in Metadata & Review Notes, Not Registered in `WidgetExtension`**
   - **Evidence**:
     - `AppStore/METADATA.md`: `"- Home Screen & Lock Screen WidgetKit status gauges plus App Intents"`
     - `AppStore/PRIVACY_AND_REVIEW_NOTES.md` (Step 8): `"(and interactive Lock Screen gauge on iOS 17+)"`
     - `WidgetExtension/PolyBoxWidgetBundle.swift` (lines 294, 312): Both `DailyHorologyMechanismWidget` and `PolyrhythmDueRecallWidget` only declare `.supportedFamilies([.systemSmall, .systemMedium])`. `WidgetExtension/HorologyComplicationCanvasViews.swift` is compiled but not registered in `PolyBoxWidgetBundle`.
   - **Impact**: If an Apple reviewer tests Lock Screen widget installation per Step 8, none will appear, risking a Guideline 2.3.1 rejection.
   - **Fix**: Either (a) remove `"& Lock Screen"` / `"(and interactive Lock Screen gauge on iOS 17+)"` from `AppStore/METADATA.md` and `AppStore/PRIVACY_AND_REVIEW_NOTES.md`, or (b) add `.accessoryCircular` / `.accessoryRectangular` support in `PolyBoxWidgetBundle.swift`.
   - **Involves `PrivacyInfo.xcprivacy` / `demo2b.com` redeploy?** `PrivacyInfo.xcprivacy`: No. `demo2b.com`: No (`support.html` already says "Home Screen widgets").

2. **[P1-2] Guideline 1.5 / 2.3 — Support URL (`demo2b.com/music_one/support.html`) Missing Direct Developer Contact Channel**
   - **Evidence**: `AppStore/web/support.html` contains a full User Guide and FAQ, but has **0** `mailto:` links, support email addresses, or contact forms. `AppStore/PRIVACY_POLICY.md` and `AppStore/web/privacy.html` refer users back to `support.html` for contact.
   - **Impact**: Apple reviewers routinely reject apps under Guideline 1.5 (Developer Information) when the Support URL does not provide a direct way for users to contact the developer.
   - **Fix**: Add a working contact email (e.g., `mailto:support@...`) or contact form link to `AppStore/web/support.html` and `AppStore/web/privacy.html`, then redeploy via `scripts/deploy_privacy_demo2b.sh`.
   - **Involves `PrivacyInfo.xcprivacy` / `demo2b.com` redeploy?** `PrivacyInfo.xcprivacy`: No. **`demo2b.com`: YES (redeploy required).**

3. **[P1-3] Guideline 2.3 — Review Notes & Metadata Do Not Document the 16-Wing Scientific Observatory (`LAB` Button)**
   - **Evidence**: `Sources/App/PolyStageViewport.swift` (lines 152–162, 245–253) adds a prominent top-right `LAB` (`scope` icon, `"Scientific Observatory"`) button launching `ScientificObservatoryRootView` (16 wings, 176-mechanism vault, 64 masterclass labs, 22-probe calibration bench). `AppStore/PRIVACY_AND_REVIEW_NOTES.md` Steps 1–8 and `AppStore/METADATA.md` do not mention it.
   - **Impact**: Reviewers tapping `LAB` enter a major 16-wing full-screen module with no walkthrough context in Review Notes.
   - **Fix**: Add a dedicated reviewer step in `AppStore/PRIVACY_AND_REVIEW_NOTES.md` describing the top-right `LAB` (`scope`) Scientific Observatory and its 16 wings; optionally highlight the 16-Wing Scientific Observatory in `AppStore/METADATA.md` (758 chars of headroom remain under the 4,000-char limit).
   - **Involves `PrivacyInfo.xcprivacy` / `demo2b.com` redeploy?** `PrivacyInfo.xcprivacy`: No. `demo2b.com`: Optional (if updating `support.html` / `index.html`).

4. **[P1-4] Guideline 2.3.3 — Residual Visual Clipping/Truncation in Captured Store Screenshots**
   - **Evidence**: `.gauntlet/reports/r8_critic_a.json` & `.gauntlet/reports/r8_critic_b.json` document:
     - `AppStore/Screenshots/iPhone_6_9/03_microtonal_tonnetz_dark.png`: Bottom row of Tonnetz nodes (`F#4, C#4, Ab4, Eb4, Bb4`) is clipped at the card bottom edge.
     - `AppStore/Screenshots/iPad_13/03_microtonal_tonnetz_dark.png`: 5 of 8 Euclidean preset pills truncate with `...` (`E(3,8) Tresi...`, `E(5,8) Cinqu...`, etc.).
     - `AppStore/Screenshots/iPhone_6_9/04_soundbox_looper_light.png` & `iPad_13/04_soundbox_looper_light.png`: `L · WAV`, `R · MIDI`, and `ZERO-CROSS` labels collide with stereo waveform edges.
     - Observatory (`observatory_*`): RK4 limit-cycle ellipse stroke intersects axis tick labels (`-5.85 rad`, `+5.85 rad`, `+115 s-1`, `-115 s-1`).
   - **Impact**: Unlikely to cause a hard rejection on its own, but fixing the Microtonal clip/truncation and re-running `AppStore/capture_store_screenshots.sh` improves first-impression polish for App Review and editorial consideration.
   - **Involves `PrivacyInfo.xcprivacy` / `demo2b.com` redeploy?** No.

### P2 — Minor Polish & Operational Pre-Upload Notes

5. **[P2-1] Guideline 2.1 — Legacy Deep Link Format in Unused Complication Engine**
   - **Evidence**: `Sources/Core/WidgetBridge/HorologyWidgetComplicationEngine.swift:203` produces `deepLinkRouteToken: "polybox://workbench/polyrhythm-dojo"`, while `Sources/App/PolyBoxLaunchConfig.swift:73` only parses query-parameter URLs (`polybox://open?workbench=...`). Currently unreachable from shipped widgets (`PolyBoxWidgetBundle.swift` uses `polybox://open?workbench=...`).
   - **Fix**: Align `deepLinkRouteToken` to `"polybox://open?workbench=dojo"` (or support path-based routing in `PolyBoxLaunchConfig.parseDeepLink(_:)`) before wiring `HorologyWidgetComplicationEngine` into any future Lock Screen complication.
   - **Involves `PrivacyInfo.xcprivacy` / `demo2b.com` redeploy?** No.

6. **[P2-2] Guideline 5.1.1 — Written Privacy Policy Precision for `CACurrentMediaTime()`**
   - **Evidence**: `Sources/Features/Observatory/MetalObservatoryShaderHostView.swift:214,268` calls `CACurrentMediaTime()` for Metal frame-delta timing. `Sources/Resources/PrivacyInfo.xcprivacy` already declares `NSPrivacyAccessedAPICategorySystemBootTime` (`35F9.1`), which legally covers elapsed-time measurement between events in `PolyBoxHost`. However, `AppStore/PRIVACY_POLICY.md` and `AppStore/web/privacy.html` only mention `ProcessInfo.processInfo.systemUptime`.
   - **Fix**: Optionally add `"and Metal frame-delta timing via CACurrentMediaTime()"` alongside `ProcessInfo.processInfo.systemUptime` in `AppStore/PRIVACY_POLICY.md`, `AppStore/web/privacy.html`, and `AppStore/web/index.html` when redeploying for P1-2.
   - **Involves `PrivacyInfo.xcprivacy` / `demo2b.com` redeploy?** `PrivacyInfo.xcprivacy`: No (already covered by `35F9.1`). `demo2b.com`: Yes, bundle with P1-2 redeploy.

7. **[P2-3] Operational Pre-Archive Gate — Empty `DEVELOPMENT_TEAM` in `SigningConfig.xcconfig`**
   - **Evidence**: `Config/SigningConfig.xcconfig` sets `DEVELOPMENT_TEAM =` (blank).
   - **Fix**: Run `scripts/configure_apple_signing.sh` with your Apple Developer Team ID before creating the Release `.xcarchive` for App Store Connect upload.
   - **Involves `PrivacyInfo.xcprivacy` / `demo2b.com` redeploy?** No.
