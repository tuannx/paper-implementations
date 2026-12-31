#!/usr/bin/env bash
# Gate: tree packing must fall below the fractional bound on triangle
# (33.33%) and ring (16.67%), meet it on K4 and star (0%), and the
# O(N^8) vs O(N*m) complexity ratio must match the exact integer counts.
set -uo pipefail
cd "$(dirname "$0")"
ALIEN_RUN="${ALIEN_RUN:-alien-run}"
fail=0
check() {
  if grep -qF -- "$2" "$1"; then echo "pass: $3"; else echo "BLOCK: $3 -- expected: $2"; fail=1; fi
}
tmp="$(mktemp -d)"
"$ALIEN_RUN" collective_packing.aln > "$tmp/out.txt" || fail=1
check "$tmp/out.txt" "triangle C3: N=3, edges=3, tree-packing=1, fractional bound=1.5, gap=33.33%" "triangle gap 33.33%"
check "$tmp/out.txt" "ring C6: N=6, edges=6, tree-packing=1, fractional bound=1.2, gap=16.67%" "ring gap 16.67%"
check "$tmp/out.txt" "complete K4: N=4, edges=6, tree-packing=2, fractional bound=2.0, gap=0.0%" "K4 meets bound"
check "$tmp/out.txt" "star S5: N=5, edges=4, tree-packing=1, fractional bound=1.0, gap=0.0%" "star meets bound"
check "$tmp/out.txt" "N=64: prior O(N^8) ops=281474976710656, new O(N*m) ops=129024, ratio=2181570690x" "complexity ratio N=64"
rm -rf "$tmp"
if [ "$fail" -eq 0 ]; then echo "ALL CHECKS PASS"; else echo "GATE: BLOCK"; fi
exit "$fail"
