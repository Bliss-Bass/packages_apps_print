#!/bin/bash
# Build the unsigned Print APK for the Apps & Features catalog.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
OUT_DIR="${OUT_DIR:-$ROOT/packaging/out}"
UNSIGNED="$OUT_DIR/org.billthefarmer.print-unsigned.apk"

if [ -z "${JAVA_HOME:-}" ]; then
    JAVA_HOME="/home/electrikjesus/.jdks/temurin-17"
fi
export JAVA_HOME
export ANDROID_HOME="${ANDROID_HOME:-/bbd041/Projects/artcraft-android/android-sdk}"
export ANDROID_SDK_ROOT="${ANDROID_SDK_ROOT:-$ANDROID_HOME}"
export PATH="$JAVA_HOME/bin:$PATH"

mkdir -p "$OUT_DIR"
if [ ! -f "$ROOT/local.properties" ]; then
    printf 'sdk.dir=%s\n' "$ANDROID_HOME" > "$ROOT/local.properties"
fi

echo "[print] assembling unsigned release"
(
    cd "$ROOT"
    ./gradlew assembleRelease
)

BUILT=""
for candidate in \
    "$ROOT/build/outputs/apk/release/print-release-unsigned.apk" \
    "$ROOT/build/outputs/apk/release/print-release.apk" \
    "$ROOT/build/outputs/apk/release/"*.apk
do
    if [ -f "$candidate" ]; then
        BUILT="$candidate"
        break
    fi
done
if [ -z "$BUILT" ]; then
    echo "[print] ERROR: Gradle did not produce a release APK" >&2
    find "$ROOT/build/outputs/apk" -name '*.apk' 2>/dev/null || true
    exit 1
fi

cp -f "$BUILT" "$UNSIGNED"
zip -q -d "$UNSIGNED" 'META-INF/*' >/dev/null 2>&1 || true
cp -f "$ROOT/packaging/catalog.json" "$OUT_DIR/org.billthefarmer.print.json"
echo "[print] unsigned APK: $UNSIGNED"
