#!/bin/bash
# Builds Prism and packs it into build/Prism-<version>.dmg: scripts/build-dmg.sh 1.0.1
# The release workflow runs this same script; BUILD_NUMBER sets the build number.
set -euo pipefail
cd "$(dirname "$0")/.."

version="${1:-}"
fail() { echo "error: $*" >&2; exit 1; }
[[ "$version" =~ ^[0-9]+(\.[0-9]+){1,2}(-beta\.[0-9]+)?$ ]] || fail "version must look like 1.0.1 or 1.0.1-beta.1, got '$version'"

# A plain build signs the app with com.apple.security.get-task-allow, for the debugger, which lets other processes
# take over the app. The app built here goes without it, as an archive does.
xcodebuild -project Prism.xcodeproj -scheme Prism -configuration Release -destination "generic/platform=macOS" \
  -derivedDataPath build/DerivedData -quiet build CODE_SIGN_INJECT_BASE_ENTITLEMENTS=NO \
  MARKETING_VERSION="$version" CURRENT_PROJECT_VERSION="${BUILD_NUMBER:-1}"

stage=$(mktemp -d)
mount=$(mktemp -d)
trap 'hdiutil detach -quiet "$mount" 2>/dev/null || true; rm -rf "$stage" "$mount"' EXIT
ditto build/DerivedData/Build/Products/Release/Prism.app "$stage/Prism.app"
ln -s /Applications "$stage/Applications"
# dmg/DS_Store holds the window layout Finder saved: size, icon positions and background.
# It finds the background by volume name, so the volume must be called Prism.
mkdir "$stage/.background"
cp dmg/background.tiff "$stage/.background/"
cp dmg/DS_Store "$stage/.DS_Store"

dmg="build/Prism-$version.dmg"
# hdiutil sometimes fails with "Resource busy" on CI machines; retries spaced out get through.
for attempt in 1 2 3 4 5; do
  rm -f "$dmg"
  hdiutil create -volname Prism -srcfolder "$stage" -fs HFS+ -format UDZO "$dmg" > /dev/null && break
  [ "$attempt" -lt 5 ] || fail "hdiutil could not create the disk image"
  sleep $((attempt * 10))
done

hdiutil attach -quiet -readonly -nobrowse -mountpoint "$mount" "$dmg"
codesign --verify --deep --strict "$mount/Prism.app" || fail "the app inside the disk image has a broken signature"
[ "$(readlink "$mount/Applications")" = /Applications ] || fail "the disk image has no Applications shortcut"
echo "Done: $dmg"
