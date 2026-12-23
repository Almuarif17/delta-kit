#!/usr/bin/env bash
# check-signer.sh — fail closed if APK cert != expected (prevents breaking in-place updates)
# Usage: ./check-signer.sh <apk> <expected-sha256-hex-colons-ok>
set -euo pipefail
APK="${1:?apk}"; EXP_RAW="${2:?expected sha256}"
EXP=$(echo "$EXP_RAW" | tr -d ':' | tr 'a-f' 'A-F')
if command -v apksigner >/dev/null 2>&1; then APKSigner=apksigner
else APKSigner=$(find "${ANDROID_SDK_ROOT:-/opt/android-sdk}" -name apksigner -type f 2>/dev/null | head -1 || true); fi
[ -n "${APKSigner:-}" ] || { echo "apksigner not found — refusing to skip check in prod" >&2; exit 1; }
ACT=$("$APKSigner" verify --print-certs "$APK" 2>/dev/null | grep -i "SHA-256" | head -1 | sed 's/.*: //;s/ //g' | tr -d ':' | tr 'a-f' 'A-F')
echo "expected=$EXP actual=$ACT"
[ "$EXP" = "$ACT" ] || { echo "SIGNER MISMATCH — refusing to publish" >&2; exit 1; }
echo "signer OK"
