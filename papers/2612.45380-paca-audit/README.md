# PACA — Paired Acceptance-Correctness Audit

**Unofficial implementation** of the audit proposed in the paper:

> **Beyond Benchmark Scores: A Paired Audit of Acceptance and Correctness After Fine-Tuning Small Language Models**
> Kinga Tshering, Sumon Das, Shahriyar Zaman Ridoy, Md. Samiul Alim, Azmine Toushik Wasi, Dong-Kyu Chae, Mohammad Ali Moni
> arXiv:2612.45380 — https://arxiv.org/abs/2612.45380

This code is not affiliated with or endorsed by the paper's authors. It
implements the paper's own recommendation — *"report acceptance,
correctness, and paired transitions together"* — as a runnable tool.

## The open problem

Benchmarks after fine-tuning (e.g. SFT) typically merge **acceptance**
(the evaluator accepts the response) and **correctness** (the answer is
actually right) into a single score. The paper shows that this hides
regressions: across 15 checkpoints, acceptance rose **+38.37** points
while accuracy rose only **+7.84**, and **accepted errors rose +23.17**
points. On GSM8K with Gemma 2 2B, joint success rose **+9.11** points
while extracted-answer accuracy **fell −10.89** points — the choice of
metric can flip the verdict on SFT. The missing piece is standardised
audit tooling that reports the layers separately; the paper publishes no
code. This harness is that tool, written in [Alien](https://github.com/alienlang/alien).

## What it does

Given paired before/after evaluation records, `paca_audit.aln` reports,
**separately and never merged**:

1. **Acceptance rate** — before → after, with delta in percentage points
2. **Correctness (accuracy)** — before → after, with delta
3. **Joint success** (accepted *and* correct) — before → after, with delta
4. **Accepted errors** (accepted *and* wrong) — before → after, with delta
5. **Paired transitions for correctness** — correct→correct, correct→incorrect, incorrect→correct, incorrect→incorrect
6. **Paired transitions for acceptance** — accepted→accepted, accepted→rejected, rejected→accepted, rejected→rejected
7. A **VERDICT FLIP** flag when joint success rises while correctness falls

## Input format

CSV with a header row, one row per evaluated item, pairing the same
item's response before and after the change under audit:

```csv
id,before_accepted,before_correct,after_accepted,after_correct
q00001,0,1,1,1
q00002,1,0,1,0
```

Flags are `1`/`0` (`true`/`false` also accepted). To audit real runs,
export one row per question from your evaluator: whether the response
was accepted and whether it was correct, for the base model and for the
fine-tuned model, matched by question id. (A JSONL export with the same
five fields converts to this CSV mechanically.)

## Datasets in `data/` — all synthetic

| File | What it is |
|---|---|
| `synthetic_demo.csv` | 40 hand-designed rows: acceptance +30.0 pp vs correctness +5.0 pp, accepted errors +17.5 pp |
| `paper_pooled_check.csv` | 10,000 rows constructed so the audit reproduces the paper's pooled deltas exactly: acceptance **+38.37**, correctness **+7.84**, accepted errors **+23.17** pp (absolute levels are illustrative; the deltas are the paper's) |
| `gsm8k_gemma_check.csv` | 10,000 rows constructed to reproduce the paper's GSM8K / Gemma 2 2B result: joint success **+9.11**, accuracy **−10.89** pp — triggers the VERDICT FLIP flag (acceptance levels for this slice are not published, so they are illustrative) |

Regenerate with `python3 tools/make_datasets.py`.

## Run

Requires the Alien toolchain (v0.1.1+). The harness is pure core Alien —
no `lib/` imports.

```bash
alien-run paca_audit.aln data/synthetic_demo.csv
./run.sh    # all datasets, output saved to results/
./test.sh   # gate: audits must reproduce the paper's published deltas
```

## Verified results (Alien v0.1.1, 2026-12-29)

Full raw output: [`results/`](results/) and [`OUTPUT.md`](OUTPUT.md).

- Pooled check — acceptance 30.0% → 68.37% (**+38.37 pp**), correctness 40.0% → 47.84% (**+7.84 pp**), accepted errors 12.0% → 35.17% (**+23.17 pp**): matches the paper's aggregates exactly.
- GSM8K/Gemma check — joint success 20.0% → 29.11% (**+9.11 pp**), correctness 50.0% → 39.11% (**−10.89 pp**), **VERDICT FLIP** raised: matches the paper.
- `test.sh`: ALL CHECKS PASS.

## Scope & limits

This harness implements the *audit*, not the paper's SFT experiments —
it does not train or run any language model. Feed it paired records from
your own evaluation runs to audit them the PACA way.
