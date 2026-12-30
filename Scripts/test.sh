#!/usr/bin/env bash
# test.sh — HALGEN test entry point (used locally and by CI)
#
# 1. Runs the XCTest unit tests (SwiftAVRGeneratorTests).
# 2. Runs Scripts/golden.sh (AVR golden baseline + ATmega328P host typecheck).
#
# Exit status is nonzero if either step fails. Both steps always run so the
# summary shows everything.

set -uo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

UNIT_RC=0
GOLDEN_RC=0

echo "== Unit tests (SwiftAVRGeneratorTests) =="
LOG="$(mktemp "${TMPDIR:-/tmp}/halgen-unit.XXXXXX")"
swift test --filter SwiftAVRGeneratorTests > "$LOG" 2>&1 || UNIT_RC=$?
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
echo "== Summary =="
echo "  unit tests: $([ "$UNIT_RC" = 0 ] && echo PASS || echo FAIL)"
echo "  golden:     $([ "$GOLDEN_RC" = 0 ] && echo PASS || echo FAIL)"
[ "$UNIT_RC" = 0 ] && [ "$GOLDEN_RC" = 0 ]
