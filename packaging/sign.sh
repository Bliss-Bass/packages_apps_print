#!/bin/bash
# Sign the Print catalog APK with the product release key.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
OUT_DIR="${OUT_DIR:-$ROOT/packaging/out}"
KEYS_DIR="${1:-${KEYS_DIR:-/bbd041/ax86-lite-los-24.0/vendor_ax86-lite/build/signing}}"
AOSP="${AOSP:-/bbd041/ax86-lite-los-24.0/aosp-workspace}"
HOSTLIB="$AOSP/out/host/linux-x86/lib64"
UNSIGNED="$OUT_DIR/org.billthefarmer.print-unsigned.apk"
SIGNED="$OUT_DIR/org.billthefarmer.print.apk"
CERT=releasekey
APKSIGNER="${APKSIGNER:-/bbd041/Projects/artcraft-android/android-sdk/build-tools/37.0.0/apksigner}"

if [ ! -f "$UNSIGNED" ]; then
    echo "[print] ERROR: missing $UNSIGNED (run packaging/package.sh first)" >&2
    exit 1
fi
if [ ! -f "$KEYS_DIR/${CERT}.pk8" ] || [ ! -f "$KEYS_DIR/${CERT}.x509.pem" ]; then
    echo "[print] ERROR: missing $CERT keys in $KEYS_DIR" >&2
    exit 1
fi

export JAVA_HOME="${JAVA_HOME:-/home/electrikjesus/.jdks/temurin-17}"
export PATH="$JAVA_HOME/bin:$PATH"

if [ -f "$AOSP/out/host/linux-x86/framework/signapk.jar" ]; then
    LD_LIBRARY_PATH="$HOSTLIB${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}" \
        java -Djava.library.path="$HOSTLIB" \
        -jar "$AOSP/out/host/linux-x86/framework/signapk.jar" \
        "$KEYS_DIR/${CERT}.x509.pem" "$KEYS_DIR/${CERT}.pk8" \
        "$UNSIGNED" "$SIGNED"
else
    "$APKSIGNER" sign --key "$KEYS_DIR/${CERT}.pk8" --cert "$KEYS_DIR/${CERT}.x509.pem" \
        --out "$SIGNED" "$UNSIGNED"
fi

"$APKSIGNER" verify --print-certs "$SIGNED"
echo "[print] signed APK: $SIGNED"
