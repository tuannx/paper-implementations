# paper-implementations

Unofficial implementations of open problems from AI research papers,
written in the [Alien](https://github.com/alienlang/alien) programming
language.

Each entry takes **one specific open problem** that a paper names but
does not solve (or does not ship code for), implements the smallest
runnable piece that produces measurable output, and documents how the
output checks against the paper's published numbers.

## Rules of this repo

- **Unofficial, always.** Nothing here is affiliated with or endorsed by
  the papers' authors. Every entry says so, links the paper, and credits
  its authors by name.
- **Evidence over claims.** Every implementation ships a run/test script
  and its real captured output. If it doesn't run, it doesn't count.
- **One problem per folder.** `papers/<arxiv-id>-<slug>/` — code, README,
  data, results.

## Papers implemented

| Paper | Open problem | Implementation |
|---|---|---|
| [arXiv:2612.45380](https://arxiv.org/abs/2612.45380) — *Beyond Benchmark Scores: A Paired Audit of Acceptance and Correctness After Fine-Tuning Small Language Models* (Tshering et al.) | Benchmarks conflate acceptance with correctness after SFT; the paper recommends reporting acceptance, correctness, and paired transitions together but ships no tooling | [`papers/2612.45380-paca-audit/`](papers/2612.45380-paca-audit/) — PACA audit harness in Alien; reproduces the paper's published deltas (+38.37 / +7.84 / +23.17 pp pooled; +9.11 / −10.89 pp on GSM8K/Gemma) |
| [arXiv:2612.45373](https://arxiv.org/abs/2612.45373) — *Trading Off Autonomy and Learning with Adaptive LLM Cascades* (Hua & Artzi) | Cascade router's teacher-call rate collapses when a hard task type arrives under the same surface context as an old easy one; the authors propose a minimum exploration rate as future work | [`papers/2612.45373-cascade-router-sim/`](papers/2612.45373-cascade-router-sim/) — deterministic Alien simulation: vanilla greedy router never detects the hard type (phase B success 19.6%); a 10% exploration floor detects it in 5–34 steps and recovers success to 86.93% |

## License

MIT — see [LICENSE](LICENSE). The papers themselves belong to their
authors; this repo contains only original code written against their
published problem statements.
