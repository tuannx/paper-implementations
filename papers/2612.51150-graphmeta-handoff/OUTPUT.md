# Real output — Alien v0.1.1, 2027-01-02

## results/handoff_cases.txt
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

Gate: `./test.sh` → ALL CHECKS PASS (8/8).
