#!/usr/bin/env bash
# Gate for the GraphMeta handoff-oracle toy (arXiv:2612.51150):
#   - origin-preservation check catches BOTH faults (silent swap,
#     dropped item) with 0 false positives on harmless rewrites;
#   - name/literal check produces false positives on harmless rewrites
#     and misses the silent swap;
#   - repeat/retry check misses the silent swap.
# Exit 0 = pass, 1 = block.
set -uo pipefail
cd "$(dirname "$0")"
ALIEN_RUN="${ALIEN_RUN:-alien-run}"
fail=0
check() { # file pattern label
  if grep -qF "$2" "$1"; then
    echo "pass: $3"
  else
    echo "BLOCK: $3 -- expected to find: $2"
    fail=1
  fi
}
tmp="$(mktemp -d)"
"$ALIEN_RUN" graphmeta_check.aln data/handoff_cases.csv > "$tmp/out.txt" || fail=1

check "$tmp/out.txt" "CASE harmless_rename expected=CLEAN name=FAIL repeat=PASS origin=PASS" "rename: name check false-positives, origin check passes"
check "$tmp/out.txt" "CASE harmless_reorder expected=CLEAN name=FAIL repeat=PASS origin=PASS" "reorder: name check false-positives, origin check passes"
check "$tmp/out.txt" "CASE silent_swap expected=FAULT name=PASS repeat=PASS origin=FAIL" "swap: name+repeat miss it, origin check catches it"
check "$tmp/out.txt" "CASE dropped_item expected=FAULT name=FAIL repeat=PASS origin=FAIL" "drop: origin check catches it, repeat misses it"
check "$tmp/out.txt" "SUMMARY origin TP=2 FP=0 FN=0 TN=2" "origin summary: TP=2 FP=0 FN=0 TN=2"
check "$tmp/out.txt" "SUMMARY name TP=1 FP=2 FN=1 TN=0" "name summary: FP=2, misses swap (FN=1)"
check "$tmp/out.txt" "SUMMARY repeat TP=0 FP=0 FN=2 TN=2" "repeat summary: misses both faults (FN=2)"
check "$tmp/out.txt" "VERDICT origin: catches both faults" "origin verdict line present"

rm -rf "$tmp"
if [ "$fail" -eq 0 ]; then echo "ALL CHECKS PASS"; else echo "GATE: BLOCK"; fi
exit "$fail"
