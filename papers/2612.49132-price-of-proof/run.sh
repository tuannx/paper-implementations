#!/usr/bin/env bash
# Run the Price-of-Proof audit harness on all bundled datasets and save
# the raw output as evidence under results/.
#
# Requires the Alien toolchain (alienlang/alien, v0.1.1+) on PATH, or set
# ALIEN_RUN to the alien-run binary path.
set -euo pipefail
cd "$(dirname "$0")"
ALIEN_RUN="${ALIEN_RUN:-alien-run}"
mkdir -p results
for name in lean_price_flip lean_nl_dropped repair_ladder; do
  echo "=== $name ==="
  "$ALIEN_RUN" price_of_proof.aln "data/$name.csv" | tee "results/$name.txt"
  echo
done
