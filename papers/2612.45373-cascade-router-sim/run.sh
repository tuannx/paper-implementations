#!/usr/bin/env bash
# Run the cascade router simulation and save the raw output as evidence
# under results/.
#
# Requires the Alien toolchain (alienlang/alien, v0.1.1+) on PATH, or set
# ALIEN_RUN to the alien-run binary path.
set -euo pipefail
cd "$(dirname "$0")"
ALIEN_RUN="${ALIEN_RUN:-alien-run}"
mkdir -p results
"$ALIEN_RUN" cascade_sim.aln | tee results/sim_output.txt
