# The Price of Proof — cost-per-verifier-accepted-function audit

**Unofficial implementation** of the measurement proposed in:

> Aditi Patodiya, *The Price of Proof: A Pilot Study of API Cost and
> Verifier Acceptance in LLM Generation of Formally Verified Code*,
> arXiv:2612.49132 (cs.SE, 30 Dec 2026) —
> https://arxiv.org/abs/2612.49132

This is not the paper's official code and is not affiliated with the
author. It implements the paper's proposed *metric and audit* — cost per
verifier-accepted function, with a spec-integrity audit of acceptance —
as a small harness in the [Alien](https://github.com/alienlang/alien)
language, on constructed check datasets that reproduce the paper's three
headline findings. It does not re-run the paper's 30-task vericoding
pilot (Dafny / Verus / Lean 4, seven hosted models).

## Open problems it addresses (AI Paper Radar sheet)

- "Benchmarks report total cost, not cost per verifier-accepted function"
- "Acceptance rates alone miss silently dropped theorems"
- "Posted price lists mislead delivered cost of verified code"

## What the harness computes

Per group (one model × regime slice) in the input CSV:

- naive acceptance rate (verifier accepted),
- **audited acceptance rate** (accepted *and* the required theorem/spec
  intact),
- dropped-theorem successes (accepted but spec not intact),
- total billed cost, cost per naive-accepted function, and **cost per
  audited-accepted function** — the paper's proposed headline metric,
- a **repair ladder**: marginal audited acceptances, marginal cost, and
  acceptances-per-dollar per repair round,
- a **rank check**: cheapest group by list price vs cheapest by
  delivered cost per audited-accepted function.

## Input format

CSV with header:

```
group,rate_micro_per_ktok,round,cost_micro,accepted,spec_intact
```

One row per generation attempt. `cost_micro` is that attempt's billed
cost in micro-dollars (reasoning tokens included, as the paper
prescribes). `round` is 0 for the initial attempt, ≥1 for
verifier-feedback repair rounds. Flags are 1/0.

## Datasets and real output (Alien v0.1.1, 2027-01-01)

- `data/lean_price_flip.csv` — constructed to the paper's Lean slice:
  modelB is listed at 1.7× modelA's per-token rate (170 vs 100), yet
  accepts 6/6 vs 2/6, so delivered cost per audited-accepted function is
  **$1.0 vs $2.8 — 2.8× cheaper** → `RANK FLIP` printed.
- `data/lean_nl_dropped.csv` — NL-only prompting: Lean shows naive
  acceptance 50.0% but audited acceptance **0.0%** (all 3 apparent
  successes silently dropped the required theorem); Verus 0/6.
- `data/repair_ladder.csv` — round 1 buys 4 audited acceptances for
  $0.40 (**10.0 acceptances/$**); rounds 2+3 combined buy 1 for $0.70
  (1.43/$) → cheap-top-rung `LADDER VERDICT` printed.

Full raw output: `results/` and `OUTPUT.md`. Gate: `./test.sh` →
**ALL CHECKS PASS (8/8)**.

## Run

```sh
export ALIEN_RUN=/path/to/alien-run   # or put alien-run on PATH
./run.sh        # writes results/*.txt
./test.sh       # gate
```

## Alien gaps found while building

- Pure core Alien has **no boolean literals**: `true` / `false` /
  `#t` / `#f` are all unbound variables; booleans only come from
  comparisons (`equal`, `<`, …). Workaround used here: `(= 1 1)` /
  `(= 1 0)` where a literal is unavoidable.
- No core string→integer parser; `parse-i64` here is hand-rolled over
  digit characters (same pattern class as the PACA harness's CSV code).
