#!/usr/bin/env bash
# golden.sh — AVR golden-baseline check for HALGEN
#
# Builds the SwiftAVRGeneratorCLI (unmodified generator), generates every chip in
# atdf/ into a temporary directory, and compares the result against the committed
# baseline in Tests/Golden/AVR/:
#   - chips/: full output of every chip the generator exports (representative set)
#   - manifest.sha256: SHA-256 of every generated file, for every chip
#   - chips.tsv: exported/skipped status of every chip in atdf/
#   - atmega328p-typecheck.txt: host swiftc -typecheck diagnostics for the
#     generated ATmega328P package (with shims for the CoreAVR.h intrinsics)
#
# The generator stamps "Created by Swift AVR Generator on MM/dd/yyyy." and
# "Copyright © yyyy" into file headers, so those two header lines are normalized
# before hashing/comparing. Everything else is compared byte for byte.
#
# Usage:
#   Scripts/golden.sh            check (exit 1 on any difference)
#   Scripts/golden.sh --update   regenerate the committed baseline on purpose
#   HALGEN_SKIP_BUILD=1          reuse an already built CLI

set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PROJECT="$ROOT/SwiftAVRGenerator.xcodeproj"
SCHEME="SwiftAVRGeneratorCLI"
DERIVED_DATA="$ROOT/.build"
BINARY="$DERIVED_DATA/Build/Products/Release/$SCHEME"
GOLDEN="$ROOT/Tests/Golden/AVR"
UPDATE=0

for arg in "$@"; do
  case "$arg" in
    --update) UPDATE=1 ;;
    -h|--help) sed -n '2,21p' "$0"; exit 0 ;;
    *) echo "error: unknown argument '$arg'" >&2; exit 2 ;;
  esac
done

WORK="$(mktemp -d "${TMPDIR:-/tmp}/halgen-golden.XXXXXX")"
trap 'rm -rf "$WORK"' EXIT

normalize() {
  # $1 = input file, $2 = output file
  sed -E -e 's|^(// Created by Swift AVR Generator on )[0-9]{2}/[0-9]{2}/[0-9]{4}\.$|\1<DATE>.|' \
         -e 's|^(// Copyright © )[0-9]{4}( Paul Shelley\. All rights reserved\.)$|\1<YEAR>\2|' "$1" > "$2"
}

normalize_tree() {
  # $1 = source dir, $2 = destination dir
  local src="$1" dst="$2" f rel
  mkdir -p "$dst"
  (cd "$src" && find . -type f | LC_ALL=C sort) | while IFS= read -r f; do
    rel="${f#./}"
    mkdir -p "$dst/$(dirname "$rel")"
    normalize "$src/$rel" "$dst/$rel"
  done
}

write_manifest() {
  # $1 = normalized output dir, $2 = manifest path
  (cd "$1" && find . -type f | sed 's|^\./||' | LC_ALL=C sort | while IFS= read -r f; do
    printf '%s  %s\n' "$(shasum -a 256 "$f" | cut -d' ' -f1)" "$f"
  done) > "$2"
}

write_chips() {
  # $1 = generated output dir, $2 = chips.tsv path
  {
    printf 'chip\tstatus\tfiles\n'
    local a chip
    for a in "$ROOT"/atdf/*.atdf; do
      chip="$(basename "$a" .atdf)"
      if [ -d "$1/$chip" ]; then
        printf '%s\texported\t%s\n' "$chip" "$(find "$1/$chip" -type f | wc -l | tr -d ' ')"
      else
        printf '%s\tskipped\t0\n' "$chip"
      fi
    done
  } > "$2"
}

typecheck_328p() {
  # $1 = generated output dir, $2 = diagnostics output path
  local pkg="$1/ATmega328P" tc="$WORK/typecheck"
  rm -rf "$tc"; mkdir -p "$tc"
  if [ ! -d "$pkg/Sources/CoreAVR" ]; then
    echo "error: ATmega328P output not found" > "$2"; return 0
  fi
  cp -R "$pkg/Sources/CoreAVR" "$tc/"
  cat > "$tc/CoreAVR/ZZZHostShims.swift" <<'EOF'
// Host-only shims for the inline C intrinsics declared in CoreAVR.h, so the
// generated Swift can be type-checked with the host compiler (no AVR toolchain).
@inlinable public func _volatileRegisterReadUInt8(_ address: UInt) -> UInt8 { 0 }
@inlinable public func _volatileRegisterWriteUInt8(_ address: UInt, _ value: UInt8) {}
@inlinable public func _volatileRegisterReadUInt16(_ address: UInt) -> UInt16 { 0 }
@inlinable public func _volatileRegisterWriteUInt16(_ address: UInt, _ value: UInt16) {}
@inlinable public func _noOperation() {}
@inlinable public func _noOpperation() {}
@inlinable public func _sei() {}
@inlinable public func _cli() {}
EOF
  local files=()
  while IFS= read -r f; do files+=("$f"); done < <(cd "$tc" && find CoreAVR -name '*.swift' | LC_ALL=C sort)
  local rc=0
  (cd "$tc" && xcrun swiftc -typecheck -parse-as-library "${files[@]}") > "$WORK/tc.log" 2>&1 || rc=$?
  {
    echo "exit_code: $rc"
    grep -E 'CoreAVR/.*: error:' "$WORK/tc.log" | sed -E 's|^.*CoreAVR/|CoreAVR/|' | LC_ALL=C sort || true
  } > "$2"
}

# ---- Build -----------------------------------------------------------------
if [ "${HALGEN_SKIP_BUILD:-0}" != "1" ]; then
  printf 'Building %s (Release)... ' "$SCHEME"
  if xcodebuild -project "$PROJECT" -scheme "$SCHEME" -configuration Release \
      -destination "platform=macOS,arch=arm64" -derivedDataPath "$DERIVED_DATA" \
      CODE_SIGNING_ALLOWED=NO -quiet > "$WORK/build.log" 2>&1; then
    echo 'done'
  else
    echo 'FAILED'; cat "$WORK/build.log"; exit 1
  fi
fi
[ -x "$BINARY" ] || { echo "error: CLI not found at $BINARY" >&2; exit 1; }

# ---- Generate twice and check determinism ----------------------------------
(cd "$ROOT" && "$BINARY" --all --output "$WORK/run1") > "$WORK/run1.log" 2>&1
(cd "$ROOT" && "$BINARY" --all --output "$WORK/run2") > "$WORK/run2.log" 2>&1
normalize_tree "$WORK/run1" "$WORK/n1"
normalize_tree "$WORK/run2" "$WORK/n2"

ATDF_COUNT="$(ls "$ROOT"/atdf/*.atdf | wc -l | tr -d ' ')"
EXPORTED="$(find "$WORK/run1" -mindepth 1 -maxdepth 1 -type d | wc -l | tr -d ' ')"
FILE_COUNT="$(find "$WORK/run1" -type f | wc -l | tr -d ' ')"
echo "Chips in atdf/: $ATDF_COUNT   exported: $EXPORTED   skipped: $((ATDF_COUNT - EXPORTED))   generated files: $FILE_COUNT"

STATUS=0
if diff -r "$WORK/n1" "$WORK/n2" > "$WORK/determinism.diff" 2>&1; then
  echo 'Determinism: two generation runs are identical'
else
  echo 'Determinism: FAILED - two generation runs differ:'
  head -40 "$WORK/determinism.diff"
  STATUS=1
fi

mkdir -p "$WORK/new/chips"
# Full output only for exported chips; logs.json and formatting-report.txt are
# covered by the manifest.
for d in "$WORK/n1"/*/; do cp -R "${d%/}" "$WORK/new/chips/"; done
write_manifest "$WORK/n1" "$WORK/new/manifest.sha256"
write_chips "$WORK/run1" "$WORK/new/chips.tsv"
typecheck_328p "$WORK/run1" "$WORK/new/atmega328p-typecheck.txt"

if [ "$UPDATE" = "1" ]; then
  rm -rf "$GOLDEN"
  mkdir -p "$GOLDEN"
  cp -R "$WORK/new/." "$GOLDEN/"
  echo "Baseline updated in Tests/Golden/AVR ($(find "$GOLDEN" -type f | wc -l | tr -d ' ') files)"
  exit "$STATUS"
fi

# ---- Compare ---------------------------------------------------------------
if [ ! -d "$GOLDEN" ]; then
  echo "error: no baseline at Tests/Golden/AVR (run Scripts/golden.sh --update)" >&2
  exit 1
fi

if diff -r "$GOLDEN" "$WORK/new" > "$WORK/golden.diff" 2>&1; then
  echo 'Golden: output matches Tests/Golden/AVR'
else
  STATUS=1
  echo 'Golden: DIFFERENCES vs Tests/Golden/AVR'
  echo "  files changed:            $(grep -c '^diff ' "$WORK/golden.diff" || true)"
  echo "  only in baseline:         $(grep -c "^Only in $GOLDEN" "$WORK/golden.diff" || true)"
  echo "  only in new output:       $(grep -c "^Only in $WORK/new" "$WORK/golden.diff" || true)"
  if ! diff "$GOLDEN/manifest.sha256" "$WORK/new/manifest.sha256" > /dev/null 2>&1; then
    echo '  manifest.sha256 differs:'
    diff "$GOLDEN/manifest.sha256" "$WORK/new/manifest.sha256" | grep -E '^[<>]' | awk '{print "    " $1 " " $3}' | head -30 || true
  fi
  if ! diff "$GOLDEN/chips.tsv" "$WORK/new/chips.tsv" > /dev/null 2>&1; then
    echo '  chips.tsv differs:'; diff "$GOLDEN/chips.tsv" "$WORK/new/chips.tsv" | grep -E '^[<>]' | head -20 | sed 's/^/    /' || true
  fi
  if ! diff "$GOLDEN/atmega328p-typecheck.txt" "$WORK/new/atmega328p-typecheck.txt" > /dev/null 2>&1; then
    echo '  ATmega328P typecheck diagnostics differ:'; diff "$GOLDEN/atmega328p-typecheck.txt" "$WORK/new/atmega328p-typecheck.txt" | grep -E '^[<>]' | sed 's/^/    /' || true
  fi
  echo '  --- diff (first 80 lines) ---'
  head -80 "$WORK/golden.diff" | sed "s|$WORK/new|<new>|g; s|$GOLDEN|<golden>|g"
fi

echo "ATmega328P host typecheck: $(head -1 "$WORK/new/atmega328p-typecheck.txt"), $(($(wc -l < "$WORK/new/atmega328p-typecheck.txt") - 1)) error line(s)"
exit "$STATUS"
