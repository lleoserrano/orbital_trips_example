#!/usr/bin/env bash
# Runs the test suite with coverage and enforces a minimum line coverage
# over lib/. No lcov/genhtml needed: coverage/lcov.info is summed with awk.
#
# Usage:
#   bash tool/coverage.sh               # requires 100% (default)
#   COVERAGE_MIN=90 bash tool/coverage.sh
#
# Exits non-zero when the tests fail or coverage is below COVERAGE_MIN.
set -euo pipefail

cd "$(dirname "$0")/.."

min="${COVERAGE_MIN:-100}"
lcov="coverage/lcov.info"

rm -f "$lcov"
if ! flutter test --coverage; then
  echo "coverage: tests failed" >&2
  exit 1
fi

if [[ ! -s "$lcov" ]]; then
  echo "coverage: $lcov was not produced" >&2
  exit 1
fi

# Sum LF (lines found) / LH (lines hit) for every source file under lib/,
# list files below 100%, then compare the total against the minimum.
awk -v min="$min" '
  /^SF:/ { file = substr($0, 4); in_lib = (file ~ /(^|\/)lib\//) }
  /^LF:/ && in_lib { lf = substr($0, 4) + 0; total_lf += lf }
  /^LH:/ && in_lib {
    lh = substr($0, 4) + 0; total_lh += lh
    if (lh < lf) { printf "  %-70s %d/%d\n", file, lh, lf }
  }
  END {
    if (total_lf == 0) { print "coverage: no lib/ lines found" > "/dev/stderr"; exit 1 }
    pct = 100 * total_lh / total_lf
    printf "Line coverage (lib/): %.2f%% (%d/%d lines), minimum %s%%\n",
      pct, total_lh, total_lf, min
    # Compare in integer hits to avoid float rounding at exactly the minimum.
    if (total_lh * 100 < min * total_lf) {
      print "coverage: below minimum" > "/dev/stderr"; exit 1
    }
  }
' "$lcov"
