#!/usr/bin/env bash
# Gate for the Price-of-Proof audit harness: the three constructed check
# datasets must reproduce the three headline findings of arXiv:2612.49132:
#   1. price-list flip -- the model listed at 1.7x the per-token rate
#      delivers each accepted function 2.8x cheaper (6 accepted vs 2);
#   2. NL-only Lean "successes" all silently dropped the required theorem:
#      naive acceptance 50%, audited acceptance 0%;
#   3. repair ladder -- round 1 buys more acceptance per dollar than all
#      deeper rounds combined.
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
"$ALIEN_RUN" price_of_proof.aln data/lean_price_flip.csv  > "$tmp/flip.txt"   || fail=1
"$ALIEN_RUN" price_of_proof.aln data/lean_nl_dropped.csv  > "$tmp/nl.txt"     || fail=1
"$ALIEN_RUN" price_of_proof.aln data/repair_ladder.csv    > "$tmp/ladder.txt" || fail=1

check "$tmp/flip.txt"   "cost per audited-accepted function: \$2.8" "flip: modelA delivered cost \$2.8 per accepted function"
check "$tmp/flip.txt"   "cost per audited-accepted function: \$1.0" "flip: modelB delivered cost \$1.0 per accepted function"
check "$tmp/flip.txt"   "RANK FLIP"                                 "flip: list-price order != delivered-cost order"
check "$tmp/nl.txt"     "naive acceptance:   3/6 = 50.0%"           "nl: naive acceptance 50%"
check "$tmp/nl.txt"     "audited acceptance: 0/6 = 0.0%"            "nl: audited acceptance 0%"
check "$tmp/nl.txt"     "SPEC-INTEGRITY: 3 accepted"                "nl: 3 dropped-theorem successes flagged"
check "$tmp/ladder.txt" "acceptances per dollar 10.0"               "ladder: round 1 buys 10.0 acceptances per dollar"
check "$tmp/ladder.txt" "LADDER VERDICT: first repair round buys more acceptance per dollar" "ladder: cheap top rung verdict"

rm -rf "$tmp"
if [ "$fail" -eq 0 ]; then echo "ALL CHECKS PASS"; else echo "GATE: BLOCK"; fi
exit "$fail"
