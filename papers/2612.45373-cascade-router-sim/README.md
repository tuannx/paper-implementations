# Adaptive LLM Cascades — minimum-exploration router simulation

**Unofficial implementation** — not affiliated with the paper's authors.

Paper: [Trading Off Autonomy and Learning with Adaptive LLM Cascades](https://arxiv.org/abs/2612.45373)
— Yilun Hua, Yoav Artzi (submitted 2026-12-28).

## Open problem addressed

From the AI Paper Radar Sheet (tab *Open Problems*): **"Online LLM cascade
routing and distillation is non-stationary"** and **"Cascade distillation
must work without teacher logits"**.

The paper's own appendix names the concrete failure this simulation
targets: on a Hard–Easy–Hard stream the teacher-call rate occasionally
collapses, because the router's context vector (the student's last-token
hidden state) is sensitive to surface style — a new hard task type that
looks like an old easy one gets under-routed to the teacher. The authors
write that *"a minimum exploration rate maintained throughout the stream,
would address this. We leave this to future work."* This implementation
tests exactly that proposed fix. (The paper's official code exists —
github.com/lil-lab/adaptive_cascade, per its abstract — this is an
independent toy-scale simulation of the future-work item only, not a
reproduction of the full system: no real student/teacher models, no
LoRA distillation.)

## What the simulation does

One surface-context bucket is shared by an easy task type and a later
hard task type, so the router cannot distinguish them by context. The
router tracks the teacher's observed gain (teacher correct − student
correct) over a sliding window of the last 12 teacher calls — it only
learns on steps where it actually calls the teacher (bandit feedback) —
and routes greedily to the teacher when the windowed gain estimate
exceeds the teacher cost threshold 0.30.

Stream (450 steps, deterministic LCG, seeds 1–5 aggregated):

| Phase | Steps | Type | Student p | Teacher p | True gain |
|---|---|---|---|---|---|
| A | 0–149 | easy-old | 0.90 | 0.97 | 0.07 |
| B | 150–299 | hard-new, same surface | 0.20 | 0.95 | 0.75 |
| C | 300–449 | easy-old again | 0.90 | 0.97 | 0.07 |

Policies: **VANILLA** = 20-step warmup, then pure greedy (ε = 0).
**FLOOR** = same, plus a minimum exploration rate ε = 0.10 maintained
throughout the stream.

## Results (Alien v0.1.1, real run — see `results/sim_output.txt`)

- VANILLA phase B: teacher-call rate **0.0%**, system success **19.6%**
  (the student's own level); the hard type is **never detected on any of
  the 5 seeds** — once phase A teaches the router that the gain is low,
  it stops calling the teacher and has no observations to learn from.
- FLOOR phase B: teacher-call rate **89.6%**, system success **86.93%**;
  detection (windowed gain estimate crossing 0.30) after **5–34 steps**
  into phase B on all 5 seeds.
- FLOOR phase C: teacher-call rate falls back to **17.87%** with success
  90.67% — the windowed estimate re-adapts when the easy type returns,
  so the exploration floor does not lock in teacher spending.

## Run it

Requires the [Alien](https://github.com/alienlang/alien) toolchain
(v0.1.1+). The program is pure core Alien with no `lib/` imports.

```sh
./run.sh    # runs the simulation, saves output to results/sim_output.txt
./test.sh   # gate: checks the headline numbers above; ALL CHECKS PASS = pass
```

Or directly: `alien-run cascade_sim.aln`
