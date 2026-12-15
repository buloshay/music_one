# App Store Submission Readiness Checklist — PolyBox v1.0.0

## Automated Engineering & Verification Gates (Completed — Post-Wave 3D Hardening)

| Gate | Status | Verified Ground-Truth Evidence / Path |
| :--- | :--- | :--- |
| Static & Release-Gate Audit | [x] Verified PASS | `python3 .gauntlet/scripts/audit_codebase.py --release-gate` & `perl .gauntlet/scripts/audit_codebase.pl --release-gate` -> **`AUDIT VERDICT: PASS`**: **268 prod files \| 103,576 lines** (**82,939 code lines**), **19 test files \| 3,599 lines**, **287 combined files \| 107,175 lines**; CN 3-tag types **843/843 (100.0%)**, CN public members **4,188/4,188 (100.0%)**, 8-line dup **1.56%** (`< 2.0%`), `0` stubs (`<25`), `0` UI CJK leaks, `0` `@unchecked Sendable`, `0` silent `try?`, `0` forbidden tokens, `0` brace balance errors, `0` WCAG AA violations |
| All 3 Targets Build (`0` warnings / `0` errors) | [x] Verified PASS | `PolyBoxHost`, `PolyBoxAUv3`, `PolyBoxWidgetExtension` compiled cleanly with 0 warnings / 0 errors (`final_build.log`, `final_auv3.log`, `final_widget.log`) |
| Unit & Integration Tests (`PolyBoxTests`) | [x] Verified PASS | **58 / 58** passed (`0` failures) on both `iPhone 17` (`C59F4103-8676-44A3-8E7C-A24E962449EC`, `final_iphone17_test.log`) and `iPad (A16)` (`6471C963-F76E-4B58-BB09-5EAB150EA9C8`, `final_ipad_test.log`) |
| UI End-to-End Tests (`PolyBoxUITests`) | [x] Verified PASS | **9 / 9** passed (`0` failures) on both `iPhone 17` (`final_iphone17_test.log`) and `iPad (A16)` (`final_ipad_test.log`) |
| Blind Visual Convergence (`$gauntlet-loop` R8) | [x] Verified PASS | Round 6 (`0/24`, Obs `2/4`) -> Round 7 (`24/24`, Obs `2/4`) -> **Round 8**: **`24 / 24` blind PolyBox wins** (Critic 8A `12/12`, Critic 8B `12/12`) AND **`4 / 4` Observatory QA PASS** (`observatory_iphone_dark`, `observatory_iphone_light`, `observatory_ipad_dark`, `observatory_ipad_light`, `22/22 BENCH`) |
| App Store Pre-Audit (`appstore_preaudit_r8.md`) & W3D Hardening | [x] Verified PASS | Zero P0 blockers; 0 tracking/network/permission APIs; W3D hardening applied for Microtonal iPhone Tonnetz clearance & iPad 3×2 grid, Soundbox unobstructed waveform subheader, Observatory RK4 orbit inset, and `polybox://open?workbench=dojo` deep-link parity |
| Privacy Manifests (`PrivacyInfo.xcprivacy`) | [x] Verified PASS | Present in all 3 targets: Host (`SystemBootTime` `35F9.1` covering `systemUptime` & `CACurrentMediaTime()`), AUv3 (`<array/>`), Widget (`<array/>`); `6×` `plutil -lint: OK` |
| Info.plist & Export Compliance | [x] Verified PASS | `ITSAppUsesNonExemptEncryption = false`, `UIBackgroundModes = ["audio"]`, `.pbx` UTI declared, AUv3 `sandboxSafe = true` |
| App Icon (`1024×1024` RGB Opaque) | [x] Verified PASS | `Sources/Resources/Assets.xcassets/AppIcon.appiconset/` opaque `AppIcon` (`hasAlpha=no`) |
| Store Screenshots (`6.9"` iPhone + `13"` iPad) | [x] Verified PASS | `AppStore/capture_store_screenshots.sh` -> **12 / 12** opaque RGB PNGs verified via `sips`: 6 × `iPhone_6_9` (`1320×2868`, `hasAlpha=no`) + 6 × `iPad_13` (`2064×2752`, `hasAlpha=no`) |
| App Store Metadata, Privacy Policy & Review Notes | [x] Verified PASS | `AppStore/METADATA.md` (limits verified, Home Screen widgets & 16-Wing Observatory aligned), `AppStore/PRIVACY_POLICY.md` (`CACurrentMediaTime()` documented), `AppStore/PRIVACY_AND_REVIEW_NOTES.md` (Steps 1–9 including Scientific Observatory) |
| Unsigned Release Archive (`PolyBoxHost_Release.xcarchive`) | [x] Verified PASS | `.gauntlet/DerivedData/PolyBoxHost_Release.xcarchive` built via `CODE_SIGNING_ALLOWED=NO` -> **`** ARCHIVE SUCCEEDED **`**; contains `PolyBoxHost.app`, `PlugIns/PolyBoxAUv3.appex`, `PlugIns/PolyBoxWidgetExtension.appex`, `default.metallib`, `3×` `PrivacyInfo.xcprivacy`, `6×` `plutil -lint: OK`, `ITSAppUsesNonExemptEncryption = false`, opaque `AppIcon` (`hasAlpha=no`) |

---

## Human-Only Steps Remaining Before Pressing "Submit for Review"

Because App Store distribution and external web deployment require your Apple Developer credentials and hosting access, complete these 3 final steps on your Mac:

1. **Configure Apple Developer Signing & Upload Signed Release Archive**
   ```bash
   cd /Users/xia/mobile_project/music_one
   ./scripts/configure_apple_signing.sh <YOUR_10_CHAR_TEAM_ID> [optional.custom.bundle.prefix]
   ```
   - Open `PolyBox.xcodeproj` in Xcode, confirm Automatic Signing succeeds for all 3 targets (`PolyBoxHost`, `PolyBoxAUv3`, `PolyBoxWidgetExtension`) and shared App Group (`group.com.polybox.horology.shared`), create a signed Release `.xcarchive` (**Product -> Archive** with `Any iOS Device (arm64)`), and upload via Xcode Organizer or Transporter.

2. **Update & Redeploy Support / Privacy Web Pages (`demo2b.com`) — `[P1-2]` / Guideline 1.5**
   - Add a live developer contact email (`mailto:...`) to `AppStore/web/support.html` and (optionally) add the `CACurrentMediaTime()` clarity note to `AppStore/web/privacy.html`, then redeploy via:
     ```bash
     ./scripts/deploy_privacy_demo2b.sh
     ```

3. **Verify Live URLs & Complete App Store Connect Form**
   - Verify `https://demo2b.com/music_one/` and `https://demo2b.com/music_one/support.html` load cleanly in a browser.
   - In App Store Connect, copy metadata from `AppStore/METADATA.md`, upload the 12 screenshots (`6` iPhone 6.9" + `6` iPad 13"), paste Steps 1–9 from `AppStore/PRIVACY_AND_REVIEW_NOTES.md` into **App Review Notes**, set **App Privacy -> Data Not Collected**, **Age Rating -> `4+`**, **Pricing -> `$12.99 USD`**, and **Export Compliance -> `No`**, then submit for review.
