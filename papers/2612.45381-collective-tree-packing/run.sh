#!/usr/bin/env bash
# Run the spanning-tree packing toy and save raw output as evidence.
# Requires Alien toolchain (v0.1.1+) on PATH, or ALIEN_RUN set.
set -euo pipefail
cd "$(dirname "$0")"
ALIEN_RUN="${ALIEN_RUN:-alien-run}"
mkdir -p results
"$ALIEN_RUN" collective_packing.aln | tee results/sim_output.txt
