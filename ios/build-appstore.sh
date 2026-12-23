#!/usr/bin/env bash
# Builds an App Store IPA without needing a registered device or an Apple ID.
#   ios/build-appstore.sh            -> build/ios/export/*.ipa
#   ios/build-appstore.sh --upload   -> builds and uploads to App Store Connect
# Signing uses the API key (Admin role) described in ios/asc_api.env (git-ignored, see asc_api.env.example).
set -euo pipefail
export LANG=en_US.UTF-8 LC_ALL=en_US.UTF-8

cd "$(dirname "$0")/.."
source ios/asc_api.env
VERSION=$(awk '/^version:/ {print $2}' pubspec.yaml)
DEST=export
[[ ${1:-} == --upload ]] && DEST=upload

echo "==> Building $VERSION (unsigned archive)"
flutter build ipa --release --no-codesign --obfuscate --split-debug-info="release/symbols-$VERSION-ios"

OPTIONS=$(mktemp -d)/ExportOptions.plist
cp ios/ExportOptions-AppStore.plist "$OPTIONS"
plutil -replace destination -string "$DEST" "$OPTIONS"

echo "==> Signing for App Store Connect ($DEST)"
rm -rf "build/ios/$DEST"
xcodebuild -exportArchive \
  -archivePath build/ios/archive/Runner.xcarchive \
  -exportOptionsPlist "$OPTIONS" \
  -exportPath "build/ios/$DEST" \
  -allowProvisioningUpdates \
  -authenticationKeyPath "${ASC_KEY_PATH/#\~/$HOME}" \
  -authenticationKeyID "$ASC_KEY_ID" \
  -authenticationKeyIssuerID "$ASC_ISSUER_ID"
echo "==> Done: $VERSION ($DEST)"
