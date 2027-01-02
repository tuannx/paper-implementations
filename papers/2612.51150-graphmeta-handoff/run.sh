#!/usr/bin/env bash
# Run the GraphMeta handoff-oracle toy and save raw output as evidence.
# Requires Alien toolchain (alienlang/alien v0.1.1+) on PATH, or set
# ALIEN_RUN to the alien-run binary path.
set -euo pipefail
cd "$(dirname "$0")"
ALIEN_RUN="${ALIEN_RUN:-alien-run}"
mkdir -p results
echo "=== handoff_cases ==="
"$ALIEN_RUN" graphmeta_check.aln data/handoff_cases.csv | tee results/handoff_cases.txt
echo
