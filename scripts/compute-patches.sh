#!/usr/bin/env bash
# compute-patches.sh — build verified bsdiff/xdelta3 patches (also used standalone for testing)
# Usage: ./compute-patches.sh <new.apk> <bases-dir> <out-dir> [bsdiff|xdelta3]
set -euo pipefail
NEW_APK="${1:?new apk}"; BASES="${2:?bases dir}"; OUT="${3:?out dir}"; TOOL="${4:-bsdiff}"
mkdir -p "$OUT"
NEW_SHA=$(sha256sum "$NEW_APK" | awk '{print $1}')
echo "new=$NEW_APK sha=$NEW_SHA"
: > "$OUT/patches.jsonl"
for BASE in "$BASES"/base-*.apk; do
  [ -f "$BASE" ] || continue
  BTAG=$(basename "$BASE" | sed 's/^base-//;s/\.apk$//')
  PATCH="$OUT/patch-${BTAG}.bin"
  if [ "$TOOL" = "xdelta3" ]; then xdelta3 -e -s "$BASE" "$NEW_APK" "$PATCH"
  else bsdiff "$BASE" "$NEW_APK" "$PATCH"; fi
  # verify immediately (fail closed)
  TMP="/tmp/verify-$BTAG.apk"
  if [ "$TOOL" = "xdelta3" ]; then xdelta3 -d -s "$BASE" "$PATCH" "$TMP"
  else bspatch "$BASE" "$TMP" "$PATCH"; fi
  GOT=$(sha256sum "$TMP" | awk '{print $1}'); rm -f "$TMP"
  if [ "$GOT" != "$NEW_SHA" ]; then echo "VERIFY FAILED for $BTAG" >&2; exit 1; fi
  PSHA=$(sha256sum "$PATCH" | awk '{print $1}'); PSIZE=$(stat -c%s "$PATCH")
  echo "{\"fromTag\":\"$BTAG\",\"file\":\"$(basename $PATCH)\",\"sha256\":\"$PSHA\",\"size\":$PSIZE,\"format\":\"$TOOL\"}" >> "$OUT/patches.jsonl"
  echo "OK $BTAG size=$PSIZE sha=$PSHA"
done
cat "$OUT/patches.jsonl" || echo "(no bases)"
