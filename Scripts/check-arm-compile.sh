#!/usr/bin/env bash
# check-arm-compile.sh — compile the generated ARM (ATSAMD21E18A) output for
# armv6m-none-none-eabi with Embedded Swift.
#
# Generates the ARM output with "halgen arm", then compiles all generated Swift
# files into one object with the same flags FortyEight uses:
#   -target armv6m-none-none-eabi -enable-experimental-feature Embedded
#   -wmo -parse-as-library -Osize
# The generated code calls the C volatile helpers (_volatileRegisterReadUInt32
# etc.), which are declared in Tests/Support/arm-volatile-bridge.h.
#
# Needs a Swift compiler with Embedded Swift support (Swift 6.x). Override the
# compiler with SWIFTC=/path/to/swiftc. Uses the host clang as the C importer,
# so no ARM GCC is required.
#
# Usage:
#   Scripts/check-arm-compile.sh
#   HALGEN_SKIP_BUILD=1   reuse an already built CLI
#
# Options:
#   --generated-only      compile the generated-only tier output
#                         ("halgen arm --generated-only") instead of the curated output

set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BINARY="$ROOT/.build/release/halgen"
SWIFTC="${SWIFTC:-xcrun swiftc}"
BRIDGE="$ROOT/Tests/Support/arm-volatile-bridge.h"
GEN_ARGS=()
TIER="curated"

for arg in "$@"; do
  case "$arg" in
    --generated-only) GEN_ARGS=(--generated-only); TIER="generated-only" ;;
    -h|--help) sed -n '2,20p' "$0"; exit 0 ;;
    *) echo "error: unknown argument '$arg'" >&2; exit 2 ;;
  esac
done

WORK="$(mktemp -d "${TMPDIR:-/tmp}/halgen-arm-compile.XXXXXX")"
trap 'rm -rf "$WORK"' EXIT

if [ "${HALGEN_SKIP_BUILD:-0}" != "1" ]; then
  swift build --package-path "$ROOT" -c release --product halgen > "$WORK/build.log" 2>&1 || {
    echo 'Build FAILED'; cat "$WORK/build.log"; exit 1; }
fi

(cd "$ROOT" && "$BINARY" arm ${GEN_ARGS[@]+"${GEN_ARGS[@]}"} --output "$WORK/out") > "$WORK/gen.log" 2>&1 || {
  echo 'ARM generation FAILED'; cat "$WORK/gen.log"; exit 1; }

FILES=()
while IFS= read -r f; do FILES+=("$f"); done < <(find "$WORK/out" -name '*.swift' | LC_ALL=C sort)
echo "Compiling ${#FILES[@]} generated ARM file(s) [$TIER tier] for armv6m-none-none-eabi ($($SWIFTC --version 2>/dev/null | head -1))"

if $SWIFTC \
    -target armv6m-none-none-eabi \
    -enable-experimental-feature Embedded \
    -wmo -parse-as-library -Osize \
    -Xcc --target=armv6m-none-none-eabi -Xcc -mcpu=cortex-m0plus -Xcc -mthumb \
    -Xcc -fshort-enums -Xcc -nostdlib \
    -import-bridging-header "$BRIDGE" \
    -c "${FILES[@]}" -o "$WORK/arm.o" > "$WORK/compile.log" 2>&1; then
  echo "ARM compile [$TIER]: OK ($(wc -c < "$WORK/arm.o" | tr -d ' ') byte object)"
  grep -E 'warning:' "$WORK/compile.log" | head -20 || true
else
  echo "ARM compile [$TIER]: FAILED"
  cat "$WORK/compile.log"
  exit 1
fi
