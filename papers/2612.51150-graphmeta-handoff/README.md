# GraphMeta handoff-oracle toy — metamorphic origin-preservation check

**Unofficial implementation** of the idea proposed in:

> Ruiyang Huang, Chenxi Wang, Lei Wei, Fengrui Liu, Haoyu Wang,
> Junxiang Wu, Tinghe Zhang, Yifan Wu, Ying Li, *Can We Catch Silent
> Handoff Failures in Agent Teams Before Code Exists? A Metamorphic
> Testing Approach*, arXiv:2612.51150 —
> https://arxiv.org/abs/2612.51150

This is not the paper's official code and is not affiliated with the
authors. It is a **toy-scale demonstration of the check**, not a
reproduction of GraphMetaBench, MaDI-Bench, or the paper's experiments.
The paper reports that GraphMeta predicts 51 of 152 later SQL failures
on MaDI-Bench vs 8 for repeats, and finds 46 more faulty Python modules
than direct link checks; none of those numbers are re-measured here —
they are the paper's evidence that the oracle gap below is real.

## Open problem it addresses (AI Paper Radar sheet)

- "Intermediate agent handoffs lack test oracles"

Related pair from the same paper: handoff checks miss silent swaps
while name checks flag harmless renamings; prompt retries repeat the
same error.

## The check

A handoff item carries a stable `item_id`, a display `alias`, and an
`origin` (source / reachable module id). Equivalent rewrites may
rename aliases or reorder items; they must not change the
`item_id -> origin` mapping or drop an item. The GraphMeta-style
**origin-preservation check** verifies exactly that mapping, ignoring
alias names and item order.

Three checkers run on the same constructed cases (`data/handoff_cases.csv`,
regenerable with `tools/generate_cases.py`):

- **(a) name/literal** — order-sensitive alias-sequence comparison.
- **(b) repeat/retry** — pass if a second run (`obs2`) agrees with the
  first (`obs`); deterministic faults repeat identically.
- **(c) origin** — origin-preservation as above.

Cases: `harmless_rename` and `harmless_reorder` (clean; equivalent
rewrites), `silent_swap` (origins of items 101/102 swapped, aliases
unchanged — a fault) and `dropped_item` (item 103 dropped — a fault).

## Real output (Alien v0.1.1, 2027-01-02)

```
GraphMeta handoff-oracle toy -- 4 case(s), 34 handoff item row(s)
CASE harmless_rename expected=CLEAN name=FAIL repeat=PASS origin=PASS
CASE harmless_reorder expected=CLEAN name=FAIL repeat=PASS origin=PASS
CASE silent_swap expected=FAULT name=PASS repeat=PASS origin=FAIL
CASE dropped_item expected=FAULT name=FAIL repeat=PASS origin=FAIL
SUMMARY name TP=1 FP=2 FN=1 TN=0
SUMMARY repeat TP=0 FP=0 FN=2 TN=2
SUMMARY origin TP=2 FP=0 FN=0 TN=2
VERDICT origin: catches both faults (silent swap + dropped item) with 0 false positives on harmless rewrites.
VERDICT name: produces false positives on harmless rewrites.
VERDICT repeat: misses deterministic faults that repeat identically (including the silent swap).
```

Measured comparison: **origin TP=2 FP=0 FN=0 TN=2** (catches both
faults, no false positives); **name TP=1 FP=2 FN=1** (flags both
harmless rewrites, misses the silent swap); **repeat TP=0 FN=2**
(misses both faults, because the retry repeats the same error).
Full raw output: `results/` and `OUTPUT.md`. Gate: `./test.sh` →
**ALL CHECKS PASS (8/8)**.

## Run

```sh
export ALIEN_RUN=/path/to/alien-run   # or put alien-run on PATH
./run.sh        # writes results/*.txt
./test.sh       # gate
python3 tools/generate_cases.py   # regenerate data/handoff_cases.csv
```

## Alien gaps found while building

No new gaps beyond the ones already recorded in earlier rounds of this
repo: pure core has no boolean literals (`true`/`false`/`#t`/`#f` are
unbound; `not`/`and` over comparison results and `(= 1 1)` / `(= 1 0)`
are used where a literal would be natural), and there is no core
string→integer parser, so `parse-i64` is hand-rolled over digit
characters (same pattern as the PACA / Price-of-Proof harnesses).
