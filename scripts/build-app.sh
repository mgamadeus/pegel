#!/bin/bash
# Builds Pegel.app into build/app.noindex/ (a folder Spotlight skips) for Apple silicon.
# The AirPlay sender (scripts/fetch-cliairplay.sh) is a separate program under GPL-3.0, put next to the app with its licence.
#   scripts/build-app.sh              for this Mac: own architecture, no signed timestamp
#   RELEASE=1 scripts/build-app.sh    for Apple's notary service: hardened runtime, signed timestamp
# CODESIGN_IDENTITY names an identity in the keychain; default: the first "Developer ID Application".
set -euo pipefail
cd "$(dirname "$0")/.."
scripts/fetch-cliairplay.sh
archs=(--arch arm64)
swift build -c release "${archs[@]}"
binary="$(swift build -c release "${archs[@]}" --show-bin-path)/Pegel"

app="build/app.noindex/Pegel.app"; logo="design/logo"; icon="build/icon"
version="$(cat VERSION)"
build="$(git rev-list --count HEAD)"
commit="$(git rev-parse --short HEAD)"; [ -z "$(git status --porcelain)" ] || commit="$commit+"
rm -rf build/app.noindex/Pegel.app build/icon
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources" "$icon"
cp "$binary" "$app/Contents/MacOS/Pegel"
cp vendor/cliairplay "$app/Contents/MacOS/cliairplay"
cp vendor/cliairplay-LICENSE "$app/Contents/Resources/cliairplay-LICENSE"
cp vendor/cliairplay-THIRD_PARTY_NOTICES.md "$app/Contents/Resources/cliairplay-THIRD_PARTY_NOTICES.md"
# Absolute paths: actool's background service resolves relative ones against the folder it was started in.
xcrun actool "$PWD/$logo/Pegel.icon" --compile "$PWD/$icon" --app-icon Pegel --platform macosx \
    --minimum-deployment-target 14.4 --output-partial-info-plist "$PWD/$icon/partial.plist" >"$icon/actool.plist" \
    || { cat "$icon/actool.plist" >&2; exit 1; }
cp "$icon/Assets.car" "$icon/Pegel.icns" "$app/Contents/Resources/"
sed -e "s/@VERSION@/$version/" -e "s/@BUILD@/$build/" -e "s/@COMMIT@/$commit/" support/Info.plist.in > "$app/Contents/Info.plist"
plutil -lint -s "$app/Contents/Info.plist"

identity="${CODESIGN_IDENTITY:-$(security find-identity -v -p codesigning | grep "Developer ID Application" | head -1 | awk '{print $2}')}"
timestamp=--timestamp=none; [ -z "${RELEASE:-}" ] || timestamp=--timestamp
codesign --force --options runtime "$timestamp" --sign "${identity:--}" --identifier net.gerdan.Pegel.cliairplay "$app/Contents/MacOS/cliairplay"
# With the hardened runtime, capturing the system's sound needs the audio input entitlement.
codesign --force --options runtime "$timestamp" --sign "${identity:--}" --entitlements support/Pegel.entitlements "$app"
codesign --verify --deep --strict "$app"
echo "Built: $PWD/$app ($version, build $build, $commit)"
