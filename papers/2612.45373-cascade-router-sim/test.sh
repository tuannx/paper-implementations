#!/usr/bin/env bash
# Gate for the cascade router simulation: the VANILLA policy must fail to
# detect the hard task type in phase B on every seed (teacher-call rate
# 0.0%, success at the student's ~20% level), and the FLOOR policy
# (minimum exploration rate 0.10, the fix proposed in the paper's future
# work) must detect it on every seed and recover phase B success.
# Exit 0 = pass, 1 = block.
set -uo pipefail
cd "$(dirname "$0")"
ALIEN_RUN="${ALIEN_RUN:-alien-run}"
fail=0
check() { # file pattern label
  if grep -qF -- "$2" "$1"; then
    echo "pass: $3"
  else
    echo "BLOCK: $3 -- expected to find: $2"
    fail=1
  fi
}
tmp="$(mktemp -d)"
"$ALIEN_RUN" cascade_sim.aln > "$tmp/out.txt" || fail=1

check "$tmp/out.txt" "phase B hard-new      : teacher-call rate 0.0%, system success 19.6%" "vanilla: phase B collapse (0% teacher calls, success at student level)"
check "$tmp/out.txt" "-1, -1, -1, -1, -1" "vanilla: hard type never detected on any seed"
check "$tmp/out.txt" "phase B hard-new      : teacher-call rate 89.6%, system success 86.93%" "floor: phase B recovery (89.6% teacher calls, 86.93% success)"
check "$tmp/out.txt" "25, 7, 34, 16, 5" "floor: detection on all 5 seeds within 5-34 steps"
check "$tmp/out.txt" "phase C easy-old again: teacher-call rate 17.87%, system success 90.67%" "floor: phase C re-adapts down when easy type returns"

rm -rf "$tmp"
if [ "$fail" -eq 0 ]; then echo "ALL CHECKS PASS"; else echo "GATE: BLOCK"; fi
exit "$fail"
