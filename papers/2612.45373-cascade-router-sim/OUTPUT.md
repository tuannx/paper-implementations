# Verified run output

Toolchain: Alien v0.1.1 (`alien-run`), 2026-12-30. Raw file: `results/sim_output.txt`.
Gate: `test.sh` — ALL CHECKS PASS (5/5).

```text
Adaptive LLM cascade router -- non-stationary stream simulation
Stream: A easy-old (student .90) -> B hard-new same surface (student .20) -> C easy-old; teacher .97/.95/.97; cost threshold 0.30

Policy VANILLA (eps floor = 0.0, 5 seeds x 450 steps)
  phase A easy-old      : teacher-call rate 13.33%, system success 91.07%
  phase B hard-new      : teacher-call rate 0.0%, system success 19.6%
  phase C easy-old again: teacher-call rate 0.0%, system success 88.53%
  phase B detection steps per seed (steps into phase B until gain estimate > 0.30; -1 = never): -1, -1, -1, -1, -1

Policy FLOOR (eps floor = 0.1, 5 seeds x 450 steps)
  phase A easy-old      : teacher-call rate 21.87%, system success 92.27%
  phase B hard-new      : teacher-call rate 89.6%, system success 86.93%
  phase C easy-old again: teacher-call rate 17.87%, system success 90.67%
  phase B detection steps per seed (steps into phase B until gain estimate > 0.30; -1 = never): 25, 7, 34, 16, 5
```

Verdict: **pass** — the simulation reproduces the paper's reported
failure mode (teacher-call collapse under a surface-identical hard task
type) and shows the authors' proposed minimum-exploration-rate fix
detecting the shift within 5–34 steps and recovering phase B success
from 19.6% to 86.93%, then re-adapting when the easy type returns.
