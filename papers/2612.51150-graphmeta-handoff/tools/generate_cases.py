#!/usr/bin/env python3
"""Regenerate data/handoff_cases.csv deterministically.

Each case has base / obs / obs2 sides. obs2 is the deterministic retry
of obs (same output again), which is exactly why a repeat/retry check
cannot catch a systematic fault. Item identity is item_id; alias is a
display name that equivalent rewrites may rename; origin is the source
module id that must be preserved per item_id.
"""
import csv
import pathlib

BASE = [(101, "alpha", 1), (102, "beta", 2), (103, "gamma", 3)]
CASES = {
    # aliases renamed, item_id -> origin preserved
    "harmless_rename": [(101, "a1", 1), (102, "b1", 2), (103, "g1", 3)],
    # order reversed, item_id -> origin preserved
    "harmless_reorder": [(103, "gamma", 3), (102, "beta", 2), (101, "alpha", 1)],
    # aliases and order unchanged, origins of items 101/102 swapped
    "silent_swap": [(101, "alpha", 2), (102, "beta", 1), (103, "gamma", 3)],
    # item 103 dropped entirely
    "dropped_item": [(101, "alpha", 1), (102, "beta", 2)],
}

out = pathlib.Path(__file__).resolve().parent.parent / "data" / "handoff_cases.csv"
with out.open("w", newline="") as f:
    w = csv.writer(f)
    w.writerow(["case", "side", "item_id", "alias", "origin"])
    for case, obs in CASES.items():
        for side, rows in (("base", BASE), ("obs", obs), ("obs2", obs)):
            for item_id, alias, origin in rows:
                w.writerow([case, side, item_id, alias, origin])
print(f"wrote {out}")
