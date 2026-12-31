# Collective Communications — spanning-tree packing gap (toy)

**Unofficial implementation** — not affiliated with the paper's author.

Paper: [A Theory of Collective Communications](https://arxiv.org/abs/2612.45381)
— Ryan Yang (submitted 2026-12-28). Subjects: cs.NI, cs.DC.

## Open problems addressed

From the AI Paper Radar Sheet (tab *Open Problems*, rows 350–351):

- **"Spanning trees alone have systematic gaps for collective design"**
- **"Bandwidth-optimal collective generation algorithms too slow at scale"**

The paper's abstract (verbatim claims this toy is measured against):
*"we introduce merge-copy graphs on collective design to reach bandwidth
optimality, and show that using only graph-theoretic spanning trees has
systematic gaps"* and it reduces bandwidth-optimal AllGather generation
*"from the state-of-the-art $O(N^8)$ to $O(Nm^{1+o(1)})$"*, reporting a
*"practical runtime speedup of 2800x+"* at $N = 256$ GPUs. It also gives
$O(m^{3+o(1)})$ for AllReduce with forward-only switches and
$O(m^{4+o(1)})$ for Scan, and proves maximal-bandwidth characterisations
for AllGatherV, AllReduce, and Scan.

## What this toy does — and does not do

This is a toy-scale exhibit, **not** a reproduction of the paper: it does
not implement merge-copy graphs, the bandwidth-optimal generation
algorithms, or any of the proofs, and it does not evaluate $N=256$.

It implements the tree-only side in pure core Alien:

- **Greedy spanning-tree packing**: repeated Kruskal scans (fixed edge
  order, union-find) extracting edge-disjoint spanning trees from
  unit-capacity graphs.
- **Fractional bound**: $\text{total capacity} / (N-1)$, the counting
  bound any tree packing must respect.
- **Gap** = (fractional bound − integral packing) / fractional bound.

| Graph | N | Edges | Tree packing | Fractional bound | Gap |
|---|---|---|---|---|---|
| Triangle C3 | 3 | 3 | 1 | 1.5 | **33.33%** |
| Ring C6 | 6 | 6 | 1 | 1.2 | **16.67%** |
| Complete K4 | 4 | 6 | 2 | 2.0 | 0.0% |
| Star S5 | 5 | 4 | 1 | 1.0 | 0.0% |

Reading: on sparse cyclic graphs the integral tree packing falls
strictly below the fractional bound, while on K4 and the star it meets
it — tree-only designs lose bandwidth on some topologies but not
others. That topology-dependent shortfall is the toy-scale shadow of
the paper's systematic-gap result (the paper's own gap is for
collective bandwidth under merge-copy vs spanning-tree designs, a
stronger statement than this fractional-vs-integral exhibit).

A second table computes the generation-complexity scale exactly in
integers (complete graph, $m = N(N-1)/2$): prior $O(N^8)$ vs the
$O(N\cdot m)$ backbone of the paper's new bound — ratio 74,898× at
$N=8$ growing to 2,181,570,690× at $N=64$. (The paper's 2800×+ figure
at $N=256$ is a measured runtime of its full algorithm, not this
operation count.)

## Run it

Requires the [Alien](https://github.com/alienlang/alien) toolchain
(v0.1.1+). Pure core Alien, no `lib/` imports.

```sh
./run.sh    # runs the toy, saves output to results/sim_output.txt
./test.sh   # gate: ALL CHECKS PASS = pass
```

Or directly: `alien-run collective_packing.aln`

Real run output: see `results/sim_output.txt` and `results/OUTPUT.md`.
