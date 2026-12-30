#!/usr/bin/env bash
# test.sh — HALGEN test entry point (used locally and by CI)
#
# 1. Runs the XCTest unit tests (SwiftAVRGeneratorTests; UI tests excluded).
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
xcodebuild test \
  -project SwiftAVRGenerator.xcodeproj \
  -scheme SwiftAVRGenerator \
  -destination "platform=macOS,arch=arm64" \
  -derivedDataPath .build \
  -only-testing:SwiftAVRGeneratorTests \
  CODE_SIGNING_ALLOWED=NO > "$LOG" 2>&1 || UNIT_RC=$?
grep -E "^Test case '.*' (passed|failed)|error:" "$LOG" | sed -E "s/ on '.*'\)$//" || true
if [ "$UNIT_RC" != "0" ]; then
  echo "Unit tests FAILED (xcodebuild exit $UNIT_RC). Failing tests:"
  grep -A50 '^Failing tests:' "$LOG" | tail -n +2 | sed '/^$/d' | sort -u | sed 's/^/  /' || true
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
