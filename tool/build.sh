#!/usr/bin/env bash
# Build a release artifact.
#
#   tool/build.sh apk                   # universal APK
#   tool/build.sh apk --split           # one APK per ABI (smaller downloads)
#   tool/build.sh appbundle             # Play Store bundle
#   tool/build.sh ipa                   # iOS App Store archive (macOS + Xcode)
#   tool/build.sh apk --build-number 42 --build-name 1.2.0
#
# Every build: release mode, obfuscated Dart with symbols saved under
# build/symbols/<target>/ (keep them — needed to read crash traces),
# and a copy of the artifact in dist/ named <name>-<version>.
set -euo pipefail

cd "$(dirname "$0")/.."

TARGET="${1:-}"
shift || true

SPLIT=false
EXTRA_ARGS=()

while [[ $# -gt 0 ]]; do
  case "$1" in
    --split)        SPLIT=true; shift ;;
    --build-number) EXTRA_ARGS+=(--build-number "$2"); shift 2 ;;
    --build-name)   EXTRA_ARGS+=(--build-name "$2"); shift 2 ;;
    --flavor)       EXTRA_ARGS+=(--flavor "$2"); shift 2 ;;
    --no-obfuscate) NO_OBFUSCATE=true; shift ;;
    *)              EXTRA_ARGS+=("$1"); shift ;;
  esac
done

usage() {
  sed -n '2,12p' "$0" | sed 's/^# \{0,1\}//'
  exit 1
}

[[ "$TARGET" =~ ^(apk|appbundle|ipa)$ ]] || usage

if [[ "$TARGET" != "ipa" && ! -f android/key.properties ]]; then
  echo "warning: android/key.properties missing - artifact will be signed with the DEBUG key" >&2
  echo "         (see android/key.properties.example)" >&2
fi

VERSION="$(grep -E '^version:' pubspec.yaml | awk '{print $2}')"
APP_NAME="$(grep -E '^name:' pubspec.yaml | awk '{print $2}')"
SYMBOLS_DIR="build/symbols/${TARGET}"

ARGS=(build "$TARGET" --release)
if [[ "${NO_OBFUSCATE:-false}" != true ]]; then
  ARGS+=(--obfuscate --split-debug-info="$SYMBOLS_DIR")
fi
[[ "$TARGET" == "apk" && "$SPLIT" == true ]] && ARGS+=(--split-per-abi)
ARGS+=("${EXTRA_ARGS[@]+"${EXTRA_ARGS[@]}"}")

echo "▶ flutter ${ARGS[*]}"
echo "  version=$VERSION"
flutter "${ARGS[@]}"

# Collect artifacts into dist/
mkdir -p dist
STAMP="${APP_NAME}-${VERSION}"
case "$TARGET" in
  apk)
    for f in build/app/outputs/flutter-apk/app-*release.apk; do
      abi="$(basename "$f" | sed -E 's/^app-(.*)release\.apk$/\1/; s/-$//')"
      out="dist/${STAMP}${abi:+-$abi}.apk"
      cp "$f" "$out"; echo "✔ $out"
    done ;;
  appbundle)
    out="dist/${STAMP}.aab"
    cp build/app/outputs/bundle/release/app-release.aab "$out"; echo "✔ $out" ;;
  ipa)
    for f in build/ios/ipa/*.ipa; do
      out="dist/${STAMP}.ipa"; cp "$f" "$out"; echo "✔ $out"
    done ;;
esac

[[ "${NO_OBFUSCATE:-false}" != true ]] && echo "ℹ symbols: $SYMBOLS_DIR (archive with the release)"
