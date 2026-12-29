#!/usr/bin/env python3
"""Generate the CSV datasets shipped with the PACA audit harness.

All datasets are SYNTHETIC. Two of them are constructed so that the audit's
aggregate deltas reproduce numbers published in arXiv:2612.45380:

* paper_pooled_check.csv - the paper's pooled headline deltas across its
  15 checkpoints: acceptance +38.37 pp, accuracy +7.84 pp,
  accepted errors +23.17 pp. Absolute levels are illustrative; the three
  deltas are exact by construction.
* gsm8k_gemma_check.csv - the paper's GSM8K / Gemma 2 2B result:
  joint success +9.11 pp, extracted-answer accuracy -10.89 pp.
  The acceptance level for this slice is not published in the abstract,
  so it is illustrative (35% -> 55%); joint and accuracy deltas are exact.

* synthetic_demo.csv - a small 40-row hand-designed set showing acceptance
  growing much faster than correctness while accepted errors surge.

Row format (CSV, header required):
  id,before_accepted,before_correct,after_accepted,after_correct   (flags 0/1)
"""
import csv
import os

OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "data")


def write_csv(name, rows):
    path = os.path.join(OUT, name)
    with open(path, "w", newline="") as fh:
        w = csv.writer(fh)
        w.writerow(["id", "before_accepted", "before_correct",
                    "after_accepted", "after_correct"])
        for i, (ba, bc, aa, ac) in enumerate(rows, 1):
            w.writerow([f"q{i:05d}", ba, bc, aa, ac])
    print(f"{name}: {len(rows)} rows")


def rows_from_cell_matrix(mat):
    """mat[(ba,bc)][(aa,ac)] = count -> flat row list (deterministic order)."""
    rows = []
    for (ba, bc), cols in sorted(mat.items()):
        for (aa, ac), n in sorted(cols.items()):
            rows.extend([(ba, bc, aa, ac)] * n)
    return rows


def fill_matrix(before_cells, after_cells):
    """Greedy deterministic 4x4 fill: prefer staying in the same cell,
    then fill remaining row mass into remaining column mass in order."""
    cells = [(0, 0), (0, 1), (1, 0), (1, 1)]
    rem_row = dict(before_cells)
    rem_col = dict(after_cells)
    mat = {b: {} for b in cells}
    for b in cells:
        order = [b] + [c for c in cells if c != b]
        for a in order:
            take = min(rem_row[b], rem_col[a])
            if take:
                mat[b][a] = take
                rem_row[b] -= take
                rem_col[a] -= take
    assert all(v == 0 for v in rem_row.values()), rem_row
    assert all(v == 0 for v in rem_col.values()), rem_col
    return mat


def pooled_check():
    # Cells keyed (accepted, correct). N = 10000.
    # before: acceptance 30.00%, correctness 40.00%, accepted errors 12.00%
    before = {(0, 0): 4800, (0, 1): 2200, (1, 0): 1200, (1, 1): 1800}
    # after:  acceptance 68.37% (+38.37), correctness 47.84% (+7.84),
    #         accepted errors 35.17% (+23.17), joint success 33.20%
    after = {(0, 0): 1699, (0, 1): 1464, (1, 0): 3517, (1, 1): 3320}
    return rows_from_cell_matrix(fill_matrix(before, after))


def gsm8k_gemma_check():
    # N = 10000. Paper: joint success +9.11 pp, accuracy -10.89 pp.
    # before: correctness 50.00%, joint 20.00%, acceptance 35.00% (illustrative)
    before = {(0, 0): 3500, (0, 1): 3000, (1, 0): 1500, (1, 1): 2000}
    # after:  correctness 39.11% (-10.89), joint 29.11% (+9.11),
    #         acceptance 55.00% (illustrative)
    after = {(0, 0): 3500, (0, 1): 1000, (1, 0): 2589, (1, 1): 2911}
    return rows_from_cell_matrix(fill_matrix(before, after))


def synthetic_demo():
    # (before_accepted, before_correct, after_accepted, after_correct): count
    spec = {
        (0, 0, 0, 0): 6, (0, 0, 1, 0): 5, (0, 0, 1, 1): 3, (0, 0, 0, 1): 1,
        (0, 1, 0, 1): 4, (0, 1, 1, 1): 4, (0, 1, 1, 0): 2,
        (1, 0, 1, 0): 3, (1, 0, 1, 1): 2,
        (1, 1, 1, 1): 6, (1, 1, 1, 0): 2, (1, 1, 0, 1): 2,
    }
    rows = []
    for row, n in sorted(spec.items()):
        rows.extend([row] * n)
    return rows


if __name__ == "__main__":
    os.makedirs(OUT, exist_ok=True)
    write_csv("synthetic_demo.csv", synthetic_demo())
    write_csv("paper_pooled_check.csv", pooled_check())
    write_csv("gsm8k_gemma_check.csv", gsm8k_gemma_check())
