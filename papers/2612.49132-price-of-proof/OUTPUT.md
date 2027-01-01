# Real output — Alien v0.1.1, 2027-01-01

## results/lean_nl_dropped.txt
```
Price-of-Proof audit -- 12 attempts in 2 group(s)
GROUP modelC-lean-nl (list rate 100 micro/ktok, 6 attempts, total $1.8)
  naive acceptance:   3/6 = 50.0%  (cost per naive-accepted function: $0.6)
  audited acceptance: 0/6 = 0.0%  (cost per audited-accepted function: n/a)
  SPEC-INTEGRITY: 3 accepted result(s) silently dropped the required theorem/spec -- naive acceptance hides them, the audit does not.
GROUP modelC-verus-nl (list rate 100 micro/ktok, 6 attempts, total $1.8)
  naive acceptance:   0/6 = 0.0%  (cost per naive-accepted function: n/a)
  audited acceptance: 0/6 = 0.0%  (cost per audited-accepted function: n/a)
  spec-integrity: no dropped-theorem successes.
```

## results/lean_price_flip.txt
```
Price-of-Proof audit -- 12 attempts in 2 group(s)
GROUP modelA-lean-spec (list rate 100 micro/ktok, 6 attempts, total $5.6)
  naive acceptance:   2/6 = 33.33%  (cost per naive-accepted function: $2.8)
  audited acceptance: 2/6 = 33.33%  (cost per audited-accepted function: $2.8)
  spec-integrity: no dropped-theorem successes.
GROUP modelB-lean-spec (list rate 170 micro/ktok, 6 attempts, total $6.0)
  naive acceptance:   6/6 = 100.0%  (cost per naive-accepted function: $1.0)
  audited acceptance: 6/6 = 100.0%  (cost per audited-accepted function: $1.0)
  spec-integrity: no dropped-theorem successes.
RANK FLIP: cheapest by list price is modelA-lean-spec, but cheapest per audited-accepted function is modelB-lean-spec -- the posted price list misleads delivered cost (paper finding reproduced).
```

## results/repair_ladder.txt
```
Price-of-Proof audit -- 25 attempts in 1 group(s)
GROUP modelD-repair (list rate 120 micro/ktok, 25 attempts, total $1.6)
  naive acceptance:   7/25 = 28.0%  (cost per naive-accepted function: $0.23)
  audited acceptance: 7/25 = 28.0%  (cost per audited-accepted function: $0.23)
  spec-integrity: no dropped-theorem successes.
REPAIR LADDER (marginal, per round):
  round 1: marginal audited acceptances 4, marginal cost $0.4, marginal cost per accepted $0.1, acceptances per dollar 10.0
  round 2: marginal audited acceptances 1, marginal cost $0.4, marginal cost per accepted $0.4, acceptances per dollar 2.5
  round 3: marginal audited acceptances 0, marginal cost $0.3, marginal cost per accepted n/a, acceptances per dollar 0.0
LADDER VERDICT: first repair round buys more acceptance per dollar than all deeper rounds combined -- cheap top rung (paper finding reproduced).
```

