#!/usr/bin/env bash
# golden-arm.sh — ARM golden-baseline check for HALGEN
#
# Builds the halgen CLI with SwiftPM, runs "halgen arm" (every SVD in svds/)
# twice into temporary directories, and compares the result against the
# committed baseline in Tests/Golden/ARM/:
#   - chips/: full generated output for every SVD device
#   - manifest.sha256: SHA-256 of every generated file
#
# The ARM generator does not stamp dates into its output, so files are compared
# byte for byte with no normalization.
#
# Usage:
#   Scripts/golden-arm.sh            check (exit 1 on any difference)
#   Scripts/golden-arm.sh --update   regenerate the committed baseline on purpose
#   Scripts/golden-arm.sh --generated-only
#                                    check the generated-only tier instead:
#                                    "halgen arm --generated-only" (no per-chip docs
#                                    JSON, shared naming dictionary, automatic
#                                    collision resolution) against
#                                    Tests/Golden/ARM-generated/
#   HALGEN_SKIP_BUILD=1              reuse an already built CLI

set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BINARY="$ROOT/.build/release/halgen"
GOLDEN="$ROOT/Tests/Golden/ARM"
UPDATE=0
GENERATED_ONLY=0
GEN_ARGS=()
TIER="curated"

for arg in "$@"; do
  case "$arg" in
    --update) UPDATE=1 ;;
    --generated-only) GENERATED_ONLY=1 ;;
    -h|--help) sed -n '2,17p' "$0"; exit 0 ;;
    *) echo "error: unknown argument '$arg'" >&2; exit 2 ;;
  esac
done

if [ "$GENERATED_ONLY" = "1" ]; then
  GOLDEN="$ROOT/Tests/Golden/ARM-generated"
  GEN_ARGS=(--generated-only)
  TIER="generated-only"
fi

WORK="$(mktemp -d "${TMPDIR:-/tmp}/halgen-golden-arm.XXXXXX")"
trap 'rm -rf "$WORK"' EXIT

write_manifest() {
  # $1 = output dir, $2 = manifest path
  (cd "$1" && find . -type f | sed 's|^\./||' | LC_ALL=C sort | while IFS= read -r f; do
    printf '%s  %s\n' "$(shasum -a 256 "$f" | cut -d' ' -f1)" "$f"
  done) > "$2"
}

if [ "${HALGEN_SKIP_BUILD:-0}" != "1" ]; then
  printf 'Building halgen (Release)... '
  if swift build --package-path "$ROOT" -c release --product halgen > "$WORK/build.log" 2>&1; then
    echo 'done'
  else
    echo 'FAILED'; cat "$WORK/build.log"; exit 1
  fi
fi
[ -x "$BINARY" ] || { echo "error: CLI not found at $BINARY" >&2; exit 1; }

(cd "$ROOT" && "$BINARY" arm ${GEN_ARGS[@]+"${GEN_ARGS[@]}"} --output "$WORK/run1") > "$WORK/run1.log" 2>&1
(cd "$ROOT" && "$BINARY" arm ${GEN_ARGS[@]+"${GEN_ARGS[@]}"} --output "$WORK/run2") > "$WORK/run2.log" 2>&1

# Per-chip generation reports are written next to the device directories.
# Check that each one is valid JSON, then leave them out of the golden comparison.
for run in run1 run2; do
  for svd in "$ROOT"/svds/*.svd; do
    device="$(basename "$svd" .svd)"
    report="$WORK/$run/$device.generation-report.json"
    if [ ! -f "$report" ] || ! python3 -m json.tool "$report" > /dev/null 2>&1; then
      echo "error: missing or invalid generation report $device.generation-report.json"
      exit 1
    fi
  done
  rm -f "$WORK/$run"/*.generation-report.json
done

SVD_COUNT="$(ls "$ROOT"/svds/*.svd | wc -l | tr -d ' ')"
DEVICES="$(find "$WORK/run1" -mindepth 1 -maxdepth 1 -type d | wc -l | tr -d ' ')"
FILE_COUNT="$(find "$WORK/run1" -type f | wc -l | tr -d ' ')"
echo "Tier: $TIER   SVD files in svds/: $SVD_COUNT   generated devices: $DEVICES   generated files: $FILE_COUNT"

STATUS=0
if [ "$DEVICES" != "$SVD_COUNT" ]; then
  echo "error: expected one output directory per SVD file"
  cat "$WORK/run1.log"
  STATUS=1
fi

if diff -r "$WORK/run1" "$WORK/run2" > "$WORK/determinism.diff" 2>&1; then
  echo 'Determinism: two generation runs are identical'
else
  echo 'Determinism: FAILED - two generation runs differ:'
  head -40 "$WORK/determinism.diff"
  STATUS=1
fi

mkdir -p "$WORK/new/chips"
for d in "$WORK/run1"/*/; do cp -R "${d%/}" "$WORK/new/chips/"; done
write_manifest "$WORK/run1" "$WORK/new/manifest.sha256"

if [ "$UPDATE" = "1" ]; then
  rm -rf "$GOLDEN"
  mkdir -p "$GOLDEN"
  cp -R "$WORK/new/." "$GOLDEN/"
  echo "Baseline updated in ${GOLDEN#$ROOT/} ($(find "$GOLDEN" -type f | wc -l | tr -d ' ') files)"
  exit "$STATUS"
fi

if [ ! -d "$GOLDEN" ]; then
  echo "error: no baseline at ${GOLDEN#$ROOT/} (run Scripts/golden-arm.sh --update)" >&2
  exit 1
fi

if diff -r "$GOLDEN" "$WORK/new" > "$WORK/golden.diff" 2>&1; then
  echo "Golden: output matches ${GOLDEN#$ROOT/}"
else
  STATUS=1
  echo "Golden: DIFFERENCES vs ${GOLDEN#$ROOT/}"
  if ! diff "$GOLDEN/manifest.sha256" "$WORK/new/manifest.sha256" > /dev/null 2>&1; then
    echo '  manifest.sha256 differs:'
    diff "$GOLDEN/manifest.sha256" "$WORK/new/manifest.sha256" | grep -E '^[<>]' | awk '{print "    " $1 " " $3}' | head -30 || true
  fi
  echo '  --- diff (first 80 lines) ---'
  head -80 "$WORK/golden.diff" | sed "s|$WORK/new|<new>|g; s|$GOLDEN|<golden>|g"
fi

exit "$STATUS"
