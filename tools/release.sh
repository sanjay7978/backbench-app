#!/usr/bin/env bash
# Builds the signed APK people download from GitHub Releases.
#
#   tools/release.sh            # build and check only -> dist/Backbench.apk
#   tools/release.sh --publish  # also create the GitHub release v<version>
#
# The release notes are the version's section in CHANGELOG.md, plus
# tools/release_footer.md.
#
# Raise `version:` in pubspec.yaml first: Android only updates an installed app
# when the number after the + goes up. The signing key must always be the same
# one, or everybody has to uninstall (and lose their data) to update.
set -euo pipefail
cd "$(dirname "$0")/.."

VERSION=$(sed -n 's/^version: *//p' pubspec.yaml | cut -d+ -f1)
TAG="v$VERSION"
OUT=dist/Backbench.apk # fixed name: the README links to releases/latest

# The text between this version's heading and the next one.
NOTES=$(awk -v v="$VERSION" '/^## /{on=($2==v); next} on' CHANGELOG.md)
[ -n "${NOTES//[[:space:]]/}" ] ||
  { echo "write what's new under \"## $VERSION (date)\" in CHANGELOG.md"; exit 1; }

if [ "${1:-}" = "--publish" ]; then
  [ -z "$(git status --porcelain)" ] || { echo "commit your changes first"; exit 1; }
  git fetch -q origin main
  [ "$(git rev-parse HEAD)" = "$(git rev-parse origin/main)" ] ||
    { echo "releases are made from an up-to-date main"; exit 1; }
  ! gh release view "$TAG" >/dev/null 2>&1 ||
    { echo "$TAG already exists: raise the version in pubspec.yaml"; exit 1; }
fi

# arm64 only: nearly every phone since about 2017, and half the download.
flutter build apk --release --split-per-abi --target-platform android-arm64 \
  --dart-define-from-file=config/backend.json
mkdir -p dist
cp build/app/outputs/flutter-apk/app-arm64-v8a-release.apk "$OUT"

SDK=${ANDROID_HOME:-$HOME/Library/Android/sdk}
SIGNER=$(ls -d "$SDK"/build-tools/*/apksigner | sort -V | tail -1)
CERT=$("$SIGNER" verify --print-certs "$OUT" | sed -n 's/^Signer #1 certificate DN: //p')
[ "$CERT" = "CN=Backbench" ] || { echo "wrong signing key: $CERT"; exit 1; }
(cd dist && shasum -a 256 Backbench.apk | tee Backbench.apk.sha256)
echo "built $TAG ($(du -h "$OUT" | cut -f1 | tr -d ' ')), signed with the release key"

if [ "${1:-}" = "--publish" ]; then
  gh release create "$TAG" "$OUT" "$OUT.sha256" --target main \
    --title "Backbench $VERSION" \
    --notes "$NOTES

$(cat tools/release_footer.md)"
fi
