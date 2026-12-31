#!/bin/bash
# Builds Prism as a moon for Orbit and packs it into build/prism.zip: scripts/build-moon.sh 1.0.1
# Orbit takes only numbers and dots, so the moon in 1.0.1-beta.1 is 1.0.1.
set -euo pipefail
cd "$(dirname "$0")/.."

version="${1:-}"
fail() { echo "error: $*" >&2; exit 1; }
[[ "$version" =~ ^[0-9]+(\.[0-9]+){1,2}(-beta\.[0-9]+)?$ ]] || fail "version must look like 1.0.1 or 1.0.1-beta.1, got '$version'"
version="${version%-beta.*}"

xcodebuild -project Prism.xcodeproj -scheme PrismMoon -configuration Release -destination "generic/platform=macOS" \
  -derivedDataPath build/DerivedData -quiet build CODE_SIGN_INJECT_BASE_ENTITLEMENTS=NO \
  MARKETING_VERSION="$version" CURRENT_PROJECT_VERSION="${BUILD_NUMBER:-1}"

# The last part of the moon's ID. Orbit looks for this exact name.
zip=build/prism.zip
rm -f "$zip"
ditto -c -k --keepParent build/DerivedData/Build/Products/Release/PrismMoon.moon "$zip"

unzipped=$(mktemp -d)
trap 'rm -rf "$unzipped"' EXIT
ditto -x -k "$zip" "$unzipped"
moon="$unzipped/PrismMoon.moon"
codesign --verify --strict "$moon" || fail "the moon has a broken signature"
[ "$(plutil -extract CFBundleShortVersionString raw "$moon/Contents/Info.plist")" = "$version" ] || fail "the moon has the wrong version"
echo "Done: $zip"
