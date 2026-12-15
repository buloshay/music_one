#!/usr/bin/env bash
# ==============================================================================
# PolyBox — App Store Connect Official Screenshot Capture Pipeline
# Captures 6.9-inch iPhone (1320x2868) and 13-inch iPad Pro (2064x2752)
# showcases across all 6 studio workbenches (dark obsidian & warm ceramic
# daylight), normalizes clean 9:41 status bars, and flattens RGBA alpha into
# strictly opaque RGB PNGs (`hasAlpha: no`) ready for App Store Connect.
# ==============================================================================
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
APP_PATH="${1:-${PROJECT_ROOT}/.gauntlet/DerivedData/Build/Products/Debug-iphonesimulator/PolyBoxHost.app}"
BUNDLE_ID="com.polybox.horology"
RUNTIME_ID="com.apple.CoreSimulator.SimRuntime.iOS-26-5"
OUT_ROOT="${SCRIPT_DIR}/Screenshots"

if [[ ! -d "${APP_PATH}" ]]; then
  echo "Error: App bundle not found at ${APP_PATH}" >&2
  echo "Build first with xcodebuild -project PolyBox.xcodeproj -scheme PolyBoxHost ..." >&2
  exit 1
fi

prepare_sim() {
  local name="$1"
  local device_type="$2"
  local udid
  udid="$(xcrun simctl list devices | grep -F "${name} (" | head -n 1 | grep -Eo '[A-F0-9-]{36}' || true)"
  if [[ -z "${udid}" ]]; then
    udid="$(xcrun simctl create "${name}" "${device_type}" "${RUNTIME_ID}")"
  fi
  xcrun simctl boot "${udid}" 2>/dev/null || true
  xcrun simctl bootstatus "${udid}" -b >/dev/null 2>&1
  xcrun simctl status_bar "${udid}" override \
    --time "9:41" \
    --dataNetwork wifi \
    --wifiMode active \
    --wifiBars 3 \
    --cellularMode active \
    --cellularBars 4 \
    --batteryState charged \
    --batteryLevel 100 >/dev/null 2>&1 || true
  xcrun simctl install "${udid}" "${APP_PATH}"
  echo "${udid}"
}

capture_shot() {
  local udid="$1"
  local theme="$2"
  local screen="$3"
  local out_png="$4"

  xcrun simctl terminate "${udid}" "${BUNDLE_ID}" >/dev/null 2>&1 || true
  xcrun simctl ui "${udid}" appearance "${theme}"
  xcrun simctl launch "${udid}" "${BUNDLE_ID}" \
    -ui-theme "${theme}" \
    -ui-screen "${screen}" \
    -AppleLanguages "(en)" \
    -AppleLocale "en_US" >/dev/null

  sleep 2.6
  xcrun simctl io "${udid}" screenshot --type=png "${out_png}"
  xcrun simctl terminate "${udid}" "${BUNDLE_ID}" >/dev/null 2>&1 || true
}

capture_device_suite() {
  local udid="$1"
  local out_dir="$2"
  mkdir -p "${out_dir}"

  capture_shot "${udid}" dark  arena      "${out_dir}/01_kinetic_arena_dark.png"
  capture_shot "${udid}" light luthiery   "${out_dir}/02_modal_luthiery_light.png"
  capture_shot "${udid}" dark  microtonal "${out_dir}/03_microtonal_tonnetz_dark.png"
  capture_shot "${udid}" light soundbox   "${out_dir}/04_soundbox_looper_light.png"
  capture_shot "${udid}" dark  dojo       "${out_dir}/05_polyrhythm_dojo_dark.png"
  capture_shot "${udid}" light vault      "${out_dir}/06_horology_vault_light.png"
}

echo "=== Preparing iPhone 17 Pro Max (6.9-inch: 1320x2868) ==="
IPHONE_UDID="$(prepare_sim "PolyBox-Store-iPhone69" "com.apple.CoreSimulator.SimDeviceType.iPhone-17-Pro-Max")"
capture_device_suite "${IPHONE_UDID}" "${OUT_ROOT}/iPhone_6_9"
xcrun simctl status_bar "${IPHONE_UDID}" clear >/dev/null 2>&1 || true
xcrun simctl shutdown "${IPHONE_UDID}" 2>/dev/null || true

echo "=== Preparing iPad Pro 13-inch M5 (13-inch: 2064x2752) ==="
IPAD_UDID="$(prepare_sim "PolyBox-Store-iPad13" "com.apple.CoreSimulator.SimDeviceType.iPad-Pro-13-inch-M5-16GB")"
capture_device_suite "${IPAD_UDID}" "${OUT_ROOT}/iPad_13"
xcrun simctl status_bar "${IPAD_UDID}" clear >/dev/null 2>&1 || true
xcrun simctl shutdown "${IPAD_UDID}" 2>/dev/null || true

echo "=== Flattening RGBA Alpha Channels to Opaque RGB ==="
python3 - "${OUT_ROOT}" << 'PY'
import glob
import os
import sys
from PIL import Image

root = sys.argv[1]
files = sorted(glob.glob(os.path.join(root, "*", "*.png")))
for path in files:
    im = Image.open(path)
    if im.mode != "RGB":
        rgb = Image.new("RGB", im.size, (0, 0, 0))
        if "A" in im.getbands():
            rgb.paste(im, mask=im.split()[-1])
        else:
            rgb = im.convert("RGB")
        rgb.save(path, format="PNG", optimize=True)
print(f"Normalized {len(files)} RGB PNG screenshots.")
PY

echo "=== Verifying App Store Connect Dimensions & Alpha ==="
for f in "${OUT_ROOT}"/iPhone_6_9/*.png "${OUT_ROOT}"/iPad_13/*.png; do
  info="$(sips -g pixelWidth -g pixelHeight -g hasAlpha "${f}" | awk '/pixelWidth/{w=$2} /pixelHeight/{h=$2} /hasAlpha/{a=$2} END{printf "%sx%s hasAlpha=%s", w, h, a}')"
  echo "$(basename "$(dirname "${f}")")/$(basename "${f}"): ${info}"
done
