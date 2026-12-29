# Verified run output

Toolchain: Alien v0.1.1 (`alien-run`), 2026-12-29. Raw files in this folder: `synthetic_demo.txt`, `paper_pooled_check.txt`, `gsm8k_gemma_check.txt`.

## synthetic_demo.csv

```text
PACA paired audit -- 40 paired records

Layer 1-3 rates (paper recommendation: report separately, never merged):
  acceptance       : 37.5% -> 67.5%  (delta +30.0 pp, 15 -> 27 of 40)
  correctness      : 50.0% -> 55.0%  (delta +5.0 pp, 20 -> 22 of 40)
  joint success    : 25.0% -> 37.5%  (delta +12.5 pp, 10 -> 15 of 40)
  accepted errors  : 12.5% -> 30.0%  (delta +17.5 pp, 5 -> 12 of 40)

Paired transitions -- correctness:
  correct   -> correct  : 16 (40.0%)
  correct   -> incorrect: 4 (10.0%)
  incorrect -> correct  : 6 (15.0%)
  incorrect -> incorrect: 14 (35.0%)

Paired transitions -- acceptance:
  accepted -> accepted: 13 (32.5%)
  accepted -> rejected: 2 (5.0%)
  rejected -> accepted: 14 (35.0%)
  rejected -> rejected: 11 (27.5%)

No verdict flip: headline and correctness move in compatible directions.
```

## paper_pooled_check.csv

```text
PACA paired audit -- 10000 paired records

Layer 1-3 rates (paper recommendation: report separately, never merged):
  acceptance       : 30.0% -> 68.37%  (delta +38.37 pp, 3000 -> 6837 of 10000)
  correctness      : 40.0% -> 47.84%  (delta +7.84 pp, 4000 -> 4784 of 10000)
  joint success    : 18.0% -> 33.2%  (delta +15.2 pp, 1800 -> 3320 of 10000)
  accepted errors  : 12.0% -> 35.17%  (delta +23.17 pp, 1200 -> 3517 of 10000)

Paired transitions -- correctness:
  correct   -> correct  : 2120 (21.2%)
  correct   -> incorrect: 1880 (18.8%)
  incorrect -> correct  : 2664 (26.64%)
  incorrect -> incorrect: 3336 (33.36%)

Paired transitions -- acceptance:
  accepted -> accepted: 3000 (30.0%)
  accepted -> rejected: 0 (0.0%)
  rejected -> accepted: 3837 (38.37%)
  rejected -> rejected: 3163 (31.63%)

No verdict flip: headline and correctness move in compatible directions.
```

## gsm8k_gemma_check.csv

```text
PACA paired audit -- 10000 paired records

Layer 1-3 rates (paper recommendation: report separately, never merged):
  acceptance       : 35.0% -> 55.0%  (delta +20.0 pp, 3500 -> 5500 of 10000)
  correctness      : 50.0% -> 39.11%  (delta -10.89 pp, 5000 -> 3911 of 10000)
  joint success    : 20.0% -> 29.11%  (delta +9.11 pp, 2000 -> 2911 of 10000)
  accepted errors  : 15.0% -> 25.89%  (delta +10.89 pp, 1500 -> 2589 of 10000)

Paired transitions -- correctness:
  correct   -> correct  : 3000 (30.0%)
  correct   -> incorrect: 2000 (20.0%)
  incorrect -> correct  : 911 (9.11%)
  incorrect -> incorrect: 4089 (40.89%)

Paired transitions -- acceptance:
  accepted -> accepted: 3500 (35.0%)
  accepted -> rejected: 0 (0.0%)
  rejected -> accepted: 2000 (20.0%)
  rejected -> rejected: 4500 (45.0%)

VERDICT FLIP: joint success rises while correctness falls -- a single merged score would report a win where the paired audit shows a correctness regression.
```

## test.sh

```text
pass: demo: acceptance delta +30.0 pp
pass: demo: accepted-errors delta +17.5 pp
pass: paper pooled: acceptance delta +38.37 pp
pass: paper pooled: correctness delta +7.84 pp
pass: paper pooled: accepted-errors delta +23.17 pp
pass: paper GSM8K/Gemma: joint-success delta +9.11 pp
pass: paper GSM8K/Gemma: correctness delta -10.89 pp
pass: paper GSM8K/Gemma: verdict-flip flag raised
ALL CHECKS PASS
```
