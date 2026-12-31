#!/usr/bin/env bash
# test.sh — HALGEN test entry point (used locally and by CI)
#
# 1. Runs the XCTest unit tests (SwiftAVRGeneratorTests and SwiftARMGeneratorTests).
# 2. Runs Scripts/golden.sh (AVR golden baseline + ATmega328P host typecheck).
# 3. Runs Scripts/golden-arm.sh (ARM golden baseline).
# 4. Runs Scripts/check-arm-compile.sh (generated ARM output compiled for
#    armv6m-none-none-eabi), unless HALGEN_SKIP_ARM_COMPILE=1. This needs a Swift
#    toolchain with Embedded Swift support; set SWIFTC to choose one.
#
# Exit status is nonzero if any step fails. All steps always run so the
# summary shows everything.

set -uo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

UNIT_RC=0
GOLDEN_RC=0
ARM_GOLDEN_RC=0
ARM_COMPILE_RC=0
ARM_COMPILE_SKIPPED=0

echo "== Unit tests (SwiftAVRGeneratorTests, SwiftARMGeneratorTests) =="
LOG="$(mktemp "${TMPDIR:-/tmp}/halgen-unit.XXXXXX")"
swift test > "$LOG" 2>&1 || UNIT_RC=$?
grep -E "Test Case '.*' (passed|failed|skipped)|error:" "$LOG" || true
if [ "$UNIT_RC" != "0" ]; then
  echo "Unit tests FAILED (swift test exit $UNIT_RC). End of test log:"
  tail -60 "$LOG" | sed 's/^/  /'
else
  echo "Unit tests passed"
fi
rm -f "$LOG"

echo
echo "== AVR golden baseline =="
Scripts/golden.sh || GOLDEN_RC=$?

echo
echo "== ARM golden baseline (curated) =="
HALGEN_SKIP_BUILD=1 Scripts/golden-arm.sh || ARM_GOLDEN_RC=$?

echo
echo "== ARM golden baseline (generated-only) =="
ARM_GEN_GOLDEN_RC=0
HALGEN_SKIP_BUILD=1 Scripts/golden-arm.sh --generated-only || ARM_GEN_GOLDEN_RC=$?

echo
echo "== ARM Embedded Swift compile (armv6m) =="
if [ "${HALGEN_SKIP_ARM_COMPILE:-0}" = "1" ]; then
  echo "Skipped (HALGEN_SKIP_ARM_COMPILE=1)"
  ARM_COMPILE_SKIPPED=1
else
  HALGEN_SKIP_BUILD=1 Scripts/check-arm-compile.sh || ARM_COMPILE_RC=$?
  ARM_GEN_COMPILE_RC=0
  HALGEN_SKIP_BUILD=1 Scripts/check-arm-compile.sh --generated-only || ARM_GEN_COMPILE_RC=$?
  [ "$ARM_GEN_COMPILE_RC" = 0 ] || ARM_COMPILE_RC=$ARM_GEN_COMPILE_RC
fi

echo
echo "== Summary =="
echo "  unit tests: $([ "$UNIT_RC" = 0 ] && echo PASS || echo FAIL)"
echo "  AVR golden: $([ "$GOLDEN_RC" = 0 ] && echo PASS || echo FAIL)"
echo "  ARM golden: $([ "$ARM_GOLDEN_RC" = 0 ] && echo PASS || echo FAIL)"
echo "  ARM generated-only golden: $([ "$ARM_GEN_GOLDEN_RC" = 0 ] && echo PASS || echo FAIL)"
if [ "$ARM_COMPILE_SKIPPED" = 1 ]; then
  echo "  ARM compile: SKIPPED"
else
  echo "  ARM compile: $([ "$ARM_COMPILE_RC" = 0 ] && echo PASS || echo FAIL)"
fi
[ "$UNIT_RC" = 0 ] && [ "$GOLDEN_RC" = 0 ] && [ "$ARM_GOLDEN_RC" = 0 ] && [ "$ARM_GEN_GOLDEN_RC" = 0 ] && [ "$ARM_COMPILE_RC" = 0 ]
