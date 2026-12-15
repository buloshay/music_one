#!/usr/bin/env bash
# ==============================================================================
# PolyBox — Apple Developer Automatic Signing & Team ID Auto-Configurator
# Detects the bound Apple Developer Team ID from Xcode preferences or macOS
# Keychain (or accepts an explicit TEAM_ID argument), optionally sets a custom
# reverse-DNS Bundle ID prefix & App Group in Config/SigningConfig.xcconfig,
# updates WidgetBridge / CoreMIDI constants if prefix changed, and regenerates
# PolyBox.xcodeproj via XcodeGen.
# ==============================================================================
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
cd "${PROJECT_ROOT}"

TEAM_ID="${1:-}"
CUSTOM_BUNDLE_PREFIX="${2:-}"
XCCONFIG="${PROJECT_ROOT}/Config/SigningConfig.xcconfig"

if [[ -z "${TEAM_ID}" ]]; then
  TEAM_ID="$(defaults read com.apple.dt.Xcode IDEProvisioningTeamManagerLastSelectedTeamID 2>/dev/null || true)"
fi

if [[ -z "${TEAM_ID}" ]]; then
  TEAM_ID="$(defaults read com.apple.dt.Xcode IDEProvisioningTeams 2>/dev/null | grep -Eo 'teamID = "[A-Z0-9]{10}"|teamID = [A-Z0-9]{10}' | head -n 1 | grep -Eo '[A-Z0-9]{10}' || true)"
fi

if [[ -z "${TEAM_ID}" ]]; then
  TEAM_ID="$(security find-identity -v -p codesigning 2>/dev/null | grep -E 'Apple Development|Apple Distribution' | head -n 1 | sed -n 's/.*(\([A-Z0-9]\{10\}\)).*/\1/p' || true)"
fi

if [[ -z "${TEAM_ID}" ]]; then
  echo "Could not auto-detect a 10-character Apple Developer Team ID from Xcode or Keychain."
  echo "Usage: ./scripts/configure_apple_signing.sh <YOUR_10_CHAR_TEAM_ID> [optional.bundle.prefix]"
  exit 1
fi

echo "Detected Apple Developer Team ID: ${TEAM_ID}"
/usr/bin/perl -pi -e "s/^DEVELOPMENT_TEAM = .*\$/DEVELOPMENT_TEAM = ${TEAM_ID}/g" "${XCCONFIG}"

if [[ -n "${CUSTOM_BUNDLE_PREFIX}" ]]; then
  echo "Updating POLYBOX_BUNDLE_PREFIX to ${CUSTOM_BUNDLE_PREFIX} and POLYBOX_APP_GROUP_ID to group.${CUSTOM_BUNDLE_PREFIX}.shared"
  /usr/bin/perl -pi -e "s/^POLYBOX_BUNDLE_PREFIX = .*\$/POLYBOX_BUNDLE_PREFIX = ${CUSTOM_BUNDLE_PREFIX}/g" "${XCCONFIG}"
  /usr/bin/perl -pi -e "s/^POLYBOX_APP_GROUP_ID = .*\$/POLYBOX_APP_GROUP_ID = group.${CUSTOM_BUNDLE_PREFIX}.shared/g" "${XCCONFIG}"
  /usr/bin/perl -pi -e "s/group\\.com\\.polybox\\.horology\\.shared/group.${CUSTOM_BUNDLE_PREFIX}.shared/g" \
    "${PROJECT_ROOT}/Sources/Core/WidgetBridge/WidgetSnapshotBridge.swift"
fi

if command -v xcodegen >/dev/null 2>&1; then
  xcodegen generate
elif [[ -x "/opt/homebrew/bin/xcodegen" ]]; then
  /opt/homebrew/bin/xcodegen generate
else
  echo "Updated ${XCCONFIG}. Install xcodegen (brew install xcodegen) and run 'xcodegen generate'."
  exit 0
fi

echo "Successfully configured Apple signing (Team ID: ${TEAM_ID}) and regenerated PolyBox.xcodeproj."
