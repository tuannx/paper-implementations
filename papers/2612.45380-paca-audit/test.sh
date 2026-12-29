#!/usr/bin/env bash
# Gate for the PACA audit harness: the audit of the two constructed check
# datasets must reproduce the aggregate deltas published in
# arXiv:2612.45380, and the GSM8K/Gemma slice must raise the verdict-flip
# flag. Exit 0 = pass, 1 = block.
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
"$ALIEN_RUN" paca_audit.aln data/synthetic_demo.csv    > "$tmp/demo.txt"   || fail=1
"$ALIEN_RUN" paca_audit.aln data/paper_pooled_check.csv > "$tmp/pooled.txt" || fail=1
"$ALIEN_RUN" paca_audit.aln data/gsm8k_gemma_check.csv  > "$tmp/gsm8k.txt"  || fail=1

check "$tmp/demo.txt"   "delta +30.0 pp"  "demo: acceptance delta +30.0 pp"
check "$tmp/demo.txt"   "delta +17.5 pp"  "demo: accepted-errors delta +17.5 pp"
check "$tmp/pooled.txt" "delta +38.37 pp" "paper pooled: acceptance delta +38.37 pp"
check "$tmp/pooled.txt" "delta +7.84 pp"  "paper pooled: correctness delta +7.84 pp"
check "$tmp/pooled.txt" "delta +23.17 pp" "paper pooled: accepted-errors delta +23.17 pp"
check "$tmp/gsm8k.txt"  "delta +9.11 pp"  "paper GSM8K/Gemma: joint-success delta +9.11 pp"
check "$tmp/gsm8k.txt"  "delta -10.89 pp" "paper GSM8K/Gemma: correctness delta -10.89 pp"
check "$tmp/gsm8k.txt"  "VERDICT FLIP"    "paper GSM8K/Gemma: verdict-flip flag raised"

rm -rf "$tmp"
if [ "$fail" -eq 0 ]; then echo "ALL CHECKS PASS"; else echo "GATE: BLOCK"; fi
exit "$fail"
