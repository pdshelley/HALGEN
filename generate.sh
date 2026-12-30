#!/usr/bin/env bash
# generate.sh — Build and run the HALGEN code generator
#
# Usage:
#   ./generate.sh [--all] [--output <path>]
#
#   (no args)          Generate for ATmega328P → Output/
#   --all              Generate for all chips in atdf/ → Output/
#   --output <path>    Override output directory

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BINARY="$SCRIPT_DIR/.build/release/halgen"
BUILD_LOG="$(mktemp)"

printf "\033[1mHALGEN\033[0m — Swift HAL Generator\n\n"

printf "  Building... "
if swift build --package-path "$SCRIPT_DIR" -c release --product halgen \
  >"$BUILD_LOG" 2>&1; then
  printf "\033[32mdone\033[0m\n\n"
else
  printf "\033[31mFAILED\033[0m\n\n"
  cat "$BUILD_LOG"
  rm -f "$BUILD_LOG"
  exit 1
fi
rm -f "$BUILD_LOG"

exec "$BINARY" "$@"
