# Real run output — Alien v0.1.1, 2026-12-31

```text
Collective communications -- spanning-tree packing gap (toy)
Tree-only packing vs fractional bound total-capacity/(N-1):
  triangle C3: N=3, edges=3, tree-packing=1, fractional bound=1.5, gap=33.33%
  ring C6: N=6, edges=6, tree-packing=1, fractional bound=1.2, gap=16.67%
  complete K4: N=4, edges=6, tree-packing=2, fractional bound=2.0, gap=0.0%
  star S5: N=5, edges=4, tree-packing=1, fractional bound=1.0, gap=0.0%

Generation complexity: prior O(N^8) vs paper's O(N*m^(1+o(1))) scale:
  N=8: prior O(N^8) ops=16777216, new O(N*m) ops=224, ratio=74898x
  N=16: prior O(N^8) ops=4294967296, new O(N*m) ops=1920, ratio=2236962x
  N=32: prior O(N^8) ops=1099511627776, new O(N*m) ops=15872, ratio=69273666x
  N=64: prior O(N^8) ops=281474976710656, new O(N*m) ops=129024, ratio=2181570690x

Reading: on the triangle and the ring, integral spanning-tree packing
falls strictly below the fractional bound (gaps 33.33% and 16.67%);
on K4 and the star it meets the bound. Tree-only designs therefore
lose bandwidth on some topologies but not others -- the toy-scale
shadow of the paper's result that spanning trees alone have
systematic gaps and merge-copy graphs are needed for optimality.
The complexity ratio grows from 74898x at N=8 to 2181570690x at N=64;
the paper reports 2800x+ practical speedup at N=256 GPUs for its
full algorithm, which this toy does not implement.
```

test.sh: ALL CHECKS PASS (5/5)
