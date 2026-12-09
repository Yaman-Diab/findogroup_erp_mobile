#!/usr/bin/env bash
# One command, short output: format + analyze + test. Exit code != 0 if anything fails.
cd "$(dirname "$0")/.." || exit 1
dart format lib test > /dev/null 2>&1
echo "== analyze =="; flutter analyze --fatal-infos 2>&1 | tail -n 40; A=${PIPESTATUS[0]}
echo "== test ==";    flutter test 2>&1 | tail -n 25;                 T=${PIPESTATUS[0]}
if [ "$A" -eq 0 ] && [ "$T" -eq 0 ]; then echo "CHECK: PASS"; exit 0; else echo "CHECK: FAIL (analyze=$A test=$T)"; exit 1; fi
