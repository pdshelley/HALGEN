#!/usr/bin/env bash
# check-arm-mmio-widths.sh — verify that generated ARM code accesses each
# register at its native SVD width (8, 16 or 32 bits).
#
# 1. Generates the ARM output ("halgen arm", or --generated-only).
# 2. Checks at source level that every generated Swift file uses only the
#    single MMIO primitive (halgenMMIORead/WriteUInt8/16/32) and no
#    UnsafeMutablePointer or legacy _volatileRegister helpers.
# 3. Compiles the generated Swift for armv6m-none-none-eabi with Embedded Swift
#    at -Onone, together with a small probe that references known accessors so
#    they are not dead-stripped, and checks in the disassembly that each known
#    accessor calls the halgen_mmio_* function of the expected width.
# 4. Compiles the generated MMIO.c for armv6m and checks that each primitive
#    uses the matching instruction (ldrb/strb, ldrh/strh, ldr/str).
#
# Uses only the Swift toolchain, clang and objdump from Xcode. Nothing is flashed.
#
# Usage:
#   Scripts/check-arm-mmio-widths.sh [--generated-only]
#   SWIFTC=/path/to/swiftc   Embedded Swift compiler (default: xcrun swiftc)
#   HALGEN_SKIP_BUILD=1      reuse an already built CLI

set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BINARY="$ROOT/.build/release/halgen"
SWIFTC="${SWIFTC:-xcrun swiftc}"
GEN_ARGS=()
TIER="curated"

for arg in "$@"; do
  case "$arg" in
    --generated-only) GEN_ARGS=(--generated-only); TIER="generated-only" ;;
    -h|--help) sed -n '2,22p' "$0"; exit 0 ;;
    *) echo "error: unknown argument '$arg'" >&2; exit 2 ;;
  esac
done

WORK="$(mktemp -d "${TMPDIR:-/tmp}/halgen-arm-widths.XXXXXX")"
trap 'rm -rf "$WORK"' EXIT

if [ "${HALGEN_SKIP_BUILD:-0}" != "1" ]; then
  swift build --package-path "$ROOT" -c release --product halgen > "$WORK/build.log" 2>&1 || {
    echo 'Build FAILED'; cat "$WORK/build.log"; exit 1; }
fi

(cd "$ROOT" && "$BINARY" arm ${GEN_ARGS[@]+"${GEN_ARGS[@]}"} --output "$WORK/out") > "$WORK/gen.log" 2>&1 || {
  echo 'ARM generation FAILED'; cat "$WORK/gen.log"; exit 1; }

SRC="$WORK/out/ATSAMD21E18A/Sources/SAMD21"
FAILURES=0
fail() { echo "FAIL: $*"; FAILURES=$((FAILURES + 1)); }

# --- 2. Source-level: one primitive only -------------------------------------
if grep -rnE 'UnsafeMutablePointer|_volatileRegister' "$SRC" --include='*.swift'; then
  fail "generated Swift uses an access other than the halgenMMIO primitive"
fi
for f in MMIO.swift MMIO.c; do
  [ -f "$SRC/$f" ] || fail "missing generated $f"
done

# --- 3. Disassembly of known accessors ---------------------------------------
# Accessor|expected primitive suffixes (read_u8, write_u16, ...).
# Some accessor names differ between the curated and generated-only tiers.
if [ "$TIER" = "generated-only" ]; then
  USART_BAUD=baudRateRegister
  USART_DATA=dataRegister
  SPI_STATUS=statusRegister
  GCLK_ID=dfll48
  GCLK_GEN=gclk0
else
  USART_BAUD=baud
  USART_DATA=data
  SPI_STATUS=status
  GCLK_ID=sercom0Core
  GCLK_GEN=generator0
fi

EXPECT=(
  "PowerManager.interruptFlagRegister|read_u8 write_u8"
  "PowerManager.resetCauseRegister|read_u8"
  "SERCOM0.SPI.intflag|read_u8 write_u8"
  "SERCOM0.SPI.intflagTXC|write_u8"
  "SERCOM0.SPI.$SPI_STATUS|read_u16 write_u16"
  "SERCOM0.SPI.bufovf|write_u16"
  "SERCOM0.USART.$USART_BAUD|read_u16 write_u16"
  "SERCOM0.USART.$USART_DATA|read_u16 write_u16"
  "SERCOM0.I2CM.controlA|read_u32 write_u32"
  "GPIO.PORTA.inputAddress|read_u32"
  "GPIO.PORTA.writeConfiguration|write_u32"
  "GPIO.PORTA.setPeripheralMux|read_u8 write_u8"
  "DMAC.channelInterruptFlag|read_u8 write_u8"
  "DMAC.interruptPending|read_u16 write_u16"
  "GenericClockController.statusRegister|read_u8"
  "GenericClockController.routeGenerator|write_u16"
  "SERCOM0.reset|read_u32 write_u32"
)

PROBE="$WORK/probe.swift"
{
  echo '// CI probe: references known generated accessors so they are not dead-stripped.'
  echo '@_cdecl("halgen_width_probe")'
  echo 'func halgenWidthProbe(_ x: UInt32) -> UInt32 {'
  echo '    var r: UInt32 = 0'
  for entry in "${EXPECT[@]}"; do
    accessor="${entry%%|*}"
    case "$accessor" in
      GPIO.PORTA.setPeripheralMux) echo "    GPIO.PORTA.setPeripheralMux(pin: x, function: .a)" ;;
      GenericClockController.routeGenerator) echo "    GenericClockController.routeGenerator(id: .$GCLK_ID, generator: .$GCLK_GEN)" ;;
      SERCOM0.reset) echo "    SERCOM0.reset()" ;;
      GPIO.PORTA.writeConfiguration) echo "    GPIO.PORTA.writeConfiguration(x)" ;;
      *.intflagTXC|*.bufovf) echo "    $accessor = true" ;;
      *)
        echo "    r &+= $accessor"
        case "${entry#*|}" in *write*) echo "    $accessor = x" ;; esac
        ;;
    esac
  done
  echo '    return r'
  echo '}'
} > "$PROBE"

FILES=()
while IFS= read -r f; do FILES+=("$f"); done < <(find "$WORK/out" -name '*.swift' | LC_ALL=C sort)

# -Onone keeps each accessor as its own function, so relocations can be
# attributed to the accessor that performs the access.
if ! $SWIFTC \
    -target armv6m-none-none-eabi \
    -enable-experimental-feature Embedded \
    -wmo -parse-as-library -Onone \
    -c "${FILES[@]}" "$PROBE" -o "$WORK/probe.o" > "$WORK/compile.log" 2>&1; then
  echo "ARM compile [$TIER]: FAILED"
  cat "$WORK/compile.log"
  exit 1
fi

xcrun objdump --disassemble --reloc "$WORK/probe.o" > "$WORK/probe.dis" 2>/dev/null \
  || objdump -dr "$WORK/probe.o" > "$WORK/probe.dis"

awk '
  /^[0-9a-f]+ <.*>:/ { sym = $0; sub(/^[0-9a-f]+ </, "", sym); sub(/>:$/, "", sym); next }
  /R_ARM_/ { for (i = 1; i <= NF; i++) if ($i ~ /^halgen_mmio_/) print sym "\t" $i }
' "$WORK/probe.dis" > "$WORK/refs.tsv"

for entry in "${EXPECT[@]}"; do
  accessor="${entry%%|*}"
  expected="${entry#*|}"
  # Swift mangling: <length><Type>V for each dotted type, then <length><name>.
  pattern=""
  IFS='.' read -r -a parts <<< "$accessor"
  last=$(( ${#parts[@]} - 1 ))
  for i in "${!parts[@]}"; do
    part="${parts[$i]}"
    if [ "$i" -lt "$last" ]; then
      pattern="${pattern}${#part}${part}V"
    else
      pattern="${pattern}${#part}${part}"
    fi
  done
  actual="$(awk -F '\t' -v p="$pattern" 'index($1, p) { print $2 }' "$WORK/refs.tsv" | sed 's/^halgen_mmio_//' | LC_ALL=C sort -u | tr '\n' ' ' | sed 's/ $//')"
  want="$(echo "$expected" | tr ' ' '\n' | LC_ALL=C sort -u | tr '\n' ' ' | sed 's/ $//')"
  if [ -z "$actual" ]; then
    fail "$accessor: no halgen_mmio_* reference found (symbol pattern $pattern)"
  elif [ "$actual" != "$want" ]; then
    fail "$accessor: expected [$want], found [$actual]"
  else
    echo "ok: $accessor -> $actual"
  fi
done

# --- 4. MMIO.c instructions ---------------------------------------------------
clang -target armv6m-none-eabi -mcpu=cortex-m0plus -mthumb -Os -c "$SRC/MMIO.c" -o "$WORK/mmio.o"
xcrun objdump --disassemble "$WORK/mmio.o" > "$WORK/mmio.dis" 2>/dev/null || objdump -d "$WORK/mmio.o" > "$WORK/mmio.dis"

check_c() {
  local fn="$1" insn="$2"
  local body
  body="$(awk -v fn="<${fn}>:" 'index($0, fn) { inside = 1; next } /^$/ { inside = 0 } inside' "$WORK/mmio.dis")"
  if echo "$body" | grep -qE "[[:space:]]${insn}[[:space:]]"; then
    echo "ok: $fn uses $insn"
  else
    fail "$fn does not use $insn"
    echo "$body"
  fi
}
check_c halgen_mmio_read_u8 ldrb
check_c halgen_mmio_read_u16 ldrh
check_c halgen_mmio_read_u32 ldr
check_c halgen_mmio_write_u8 strb
check_c halgen_mmio_write_u16 strh
check_c halgen_mmio_write_u32 str

if [ "$FAILURES" -ne 0 ]; then
  echo "ARM MMIO width check [$TIER]: FAILED ($FAILURES problem(s))"
  exit 1
fi
echo "ARM MMIO width check [$TIER]: OK"
