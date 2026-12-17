# The CPU pad export: `dout`/`oe` are driven again, and the data bus becomes measurable

**What was wrong.** Three separate defects in the pad export of `work/gen_seq.py`, each of which
alone breaks the data bus:

1. `pad_wire()` looked for `wire do_dn0 = ...;` in the flat core, but the flat core spells these
   `assign do_dn0 = nd[1072];   // db0 pull-down gates`. The pattern never matched, the `else`
   branch returned `"1'b0"`, and **every** pad export silently became a constant. This is the
   silent fallback that hid the other two bugs.
2. The export loop iterated over the pad *nodes* and used the node number as the bit index:
   `dout_r[82]`, `dout_r[1005]`, `dout_r[1591]`, … out-of-range writes into `reg [7:0] dout_r`,
   dropped by the simulator, so `dout`/`oe` stayed `x` for the whole run. The same 8 node numbers
   were also passed to `pad_wire()` as bit names (`dn82`), a second reason the export was `1'b0`.
3. The pad node itself was emitted as `v[db<b>] = din[k]` — the *external device's* level only.
   The CPU's own drive never reached the pin, so the eight `db` nodes echoed the testbench. The
   flat core's own equation is the wired-OR `dn ? 1'b0 : up ? 1'b1 : din[k]`, i.e.
   `oe ? dout : din[k]`.

**What changed.** `work/gen_seq.py` only (`gen/nl6502_seq.v` regenerated); no node id was
renumbered, no equation besides the eight pad nodes was touched, the schedule (`SEQ_MODE=4`,
`SETTLE_ITER=4`) and the `L1_BUS` path are untouched. The address chain is **not** fixed here (that
is the next task). Nothing committed, nothing pushed; `SPEC.md`, `README.md` and `MEMORY.md` are not
edited.

**The two rulers.** Teacher-forced `1829` → **1829**, byte-identical output
(`out/force_pair.csv` unchanged in git). Free-running `12694` → **10826**: the free ruler *moved*,
downwards, and §3.2 shows exactly which compared nodes moved and why — the eight `db` pads are not
leaves in the netlist, sixteen of the 1527 compared nodes are their direct readers.

**The contract gate.** 12026/16640 → **9641/16640** (72.27% → 57.94% wrong). The `ab` class is
*bit-identical* (7164/10240 at both ends). The `db` class went from `4843 = 4744 x + 99 definite`
to `2468 = 0 x + 2468 definite`: it is no longer an x-tautology, it is a measurement — and the
measurement is bad, as expected while the address chain is broken (§6).

---

## 0. Scope and method

* Repo `/home/debian/6503`, branch `main`, base commit `88255b6`.
* Edited: `work/gen_seq.py`. Regenerated: `work/gen/nl6502_seq.v` (`python3 gen_seq.py`, defaults,
  reproduces the committed file byte-for-byte before the patch — checked first).
* Not edited: `SPEC.md`, `README.md`, `MEMORY.md`, the three golden traces, the committed
  testbenches, the committed `out/pad_mismatch_*.csv` (they now describe a model that no longer
  exists — see §8), and `src/perfect6502` (already dirty before this task).
* Every number below is a log line or the stdout of a committed instrument; the log paths are in §7.

---

## 1. What the pad export really looked like (before)

Generator output (`gen/nl6502_seq.v`, old lines 6353-6368), all sixteen assignments:

```verilog
      dout_r[82] = ~(1'b0);
      oe_r[82] = (1'b0) | (1'b0);
      dout_r[175] = ~(1'b0);
      ...
      dout_r[1591] = ~(1'b0);
      oe_r[1591] = (1'b0) | (1'b0);
```

All sixteen writes (eight `dout`, eight `oe`) are out of range for `reg [7:0] dout_r, oe_r` — their
indices are the *node* numbers 82, 175, 650, 945, 1005, 1349, 1393, 1591 — so nothing is ever
written and `dout`/`oe` are `x` forever; and even with the right index the right-hand side would
have been the constant `1'b0`, because `pad_wire()` looked for the wrong declaration form.

And the pin itself:

```verilog
        v[1005] = din[0];          // db0, node 1005
```

`nd[1005]` is not a leaf. The flat core says
`assign nd[1005] = do_dn0 ? 1'b0 : do_up0 ? 1'b1 : din[0];   // pad`, and the cloud reads the pad:
`assign c_in[262] = nd[1005];`. In the seq model that became one assignment plus two readers
(`cn_718 = ~((v[1005])); cn_93 = ~((v[1005]));`), i.e. 16 nodes of the 1527-node compare list hang
directly off the eight pads (§3.2). So `v[db] = din[k]` did not merely make the *export* a tester
echo: it fed the tester's level into the CPU's own data path during every half in which the CPU was
supposed to be driving.

---

## 2. The fix (generator only)

`git diff --numstat`: `work/gen_seq.py` **+61 / −9**; the regenerated model,
`work/gen/nl6502_seq.v` **+41 / −36** (6371 → 6376 lines). Regeneration is deterministic (a second
`python3 gen_seq.py` is byte-identical).

Five changes, all inside the pad export path:

| # | where | change |
|---|---|---|
| 1 | `pad_wire()` | matches `assign do_<tag> = ...;` (the form the flat core actually uses) and **exits** when the wire does not exist, instead of returning `1'b0`. A missing pad bit is now a hard error, not a constant. |
| 2 | `rewrite()` | learns `nd[i]` (the flat core's node name) alongside `n[i]`, so `do_dn0 = nd[1072]` rewrites to `v[1072]` instead of leaking an undeclared `nd[...]` into the model. |
| 3 | pad node equation | `item['N<node>'] = "(dn) ? 1'b0 : ((up) ? 1'b1 : din[k])"` — the flat core's wired-OR, `k = pad[node]` from the flat core's own `do_dn<k>` line. |
| 4 | `db_pad` map | built from `gen/name_table.csv` (`db0..db7` → 1005, 82, 945, 650, 1393, 175, 1591, 1349) and **asserted** equal to the flat core's `do_dn<k>` bit; a node number can no longer be used as a bit index. |
| 5 | export loop | `for b in 0..7: dout_r[b] = ~(do_dn[b]); oe_r[b] = do_up[b] | do_dn[b];` with the node id in the comment. |

Nothing is renumbered: the eight node ids come from `gen/name_table.csv` and the eight bit indices
from the flat core, and the two are cross-checked at generation time. The pad equations moved
slightly later in the emitted body (line 1601 → 1618 for `v[1005]`) because the topological sort now
sees the dependency on the pad's own gate nodes — that is the only structural difference in the
model, and it is the point of the change.

Emitted code now (`gen/nl6502_seq.v`):

```verilog
        v[1005] = (v[1072]) ? 1'b0 : ((v[1325]) ? 1'b1 : din[0]);      // db0, node 1005
...
      // ---- data-bus pads db0..db7: the pin is one node (v[db<b>]), driven
      //      by the CPU when oe and by the external device otherwise:
      //      v[db<b>] = dn ? 1'b0 : (up ? 1'b1 : din[b]) = oe ? dout : din[b]
      dout_r[0] = ~(v[1072]);   // db0 = node 1005, dout = ~do_dn0
      oe_r[0] = (v[1325]) | (v[1072]);
      ...
      dout_r[7] = ~(v[1501]);   // db7 = node 1349, dout = ~do_dn7
      oe_r[7] = (v[298]) | (v[1501]);
```

The eight pins (node ids from `gen/name_table.csv`, gates from `gen/nl6502_flat.v`, unchanged):

| pin | node | `do_dn<b>` | `do_up<b>` |
|---|---|---|---|
| db0 | 1005 | 1072 | 1325 |
| db1 | 82 | 794 | 798 |
| db2 | 945 | 37 | 520 |
| db3 | 650 | 643 | 42 |
| db4 | 1393 | 147 | 1076 |
| db5 | 175 | 612 | 373 |
| db6 | 1591 | 471 | 7 |
| db7 | 1349 | 1501 | 298 |

`oe ? dout : din` is exactly the flat core's `dn ? 0 : up ? 1 : din` (contention — `up` and `dn`
both on — resolves to `0` in both, `dout = ~dn`).

---

## 3. Gate A — the two rulers

### 3.1 Numbers

```bash
# free-running ruler (1527 nodes, 80 halves, out/m2.nodes)
iverilog -g2012 -o /tmp/free.vvp -s tb gen/tb_cosim.v gen/nl6502_seq.v
vvp /tmp/free.vvp +dump=out/m2.nodes
# teacher-forced ruler (410 latch next-state bits, 80 records)
iverilog -g2012 -o /tmp/force.vvp -s tb gen/tb_force.v gen/nl6502_seq.v
vvp /tmp/force.vvp +dump=out/m2.nodes
```

| ruler | before | after | moved |
|---|---|---|---|
| free-running `gen/tb_cosim.v` + `gen/nl6502_seq.v` + `out/m2.nodes` | **12694** | **10826** | **−1868** (all of it downward, §3.2) |
| teacher forced `gen/tb_force.v` (`out/m2.nodes`) | **1829** | **1829** | no |

```
before:  cosim: half_cycles=80 errors=12694 first_bad_node=109
after :  cosim: half_cycles=80 errors=10826 first_bad_node=109
         cosim: nodes_with_errors=608 of 1725   -> 574 of 1725      (same instrument, nerr[] zeroed)

before:  force: records=80 latch_transitions=32800 errors=1829 (5.58%) first_bad_q=4
after :  force: records=80 latch_transitions=32800 errors=1829 (5.58%) first_bad_q=4
```

The teacher-forced ruler is not just numerically equal — `out/force_pair.csv` and
`out/force_val.csv` (both tracked) are **byte-identical** after the run (`git status` clean), i.e.
not one of the 32800 latch transitions changed. The fitted state machine is untouched.

### 3.2 The free ruler moved — which compared node, exactly

It moved because the eight `db` pads are **not** in the 1527-node compare list but sixteen nodes
that read them are. Per-node error counts (a copy of `gen/tb_cosim.v` with `nerr[]` zeroed and
dumped; the totals it prints are 12694/10826, identical to the committed instrument):

| | nodes with errors | total |
|---|---|---|
| before | 608 of 1527 | 12694 |
| after | 574 of 1527 | 10826 |

**210 of the 1527 compared nodes changed, every one of them downward** (improved −1868, worsened 0).
All 16 direct readers of the pads are in that set, each with 53-55 errors before and 25-44 after:

| pin | direct readers of the pad node |
|---|---|
| db0 (1005) | 93, 718 |
| db1 (82) | 213, 1319 |
| db2 (945) | 111, 1199 |
| db3 (650) | 896, 1281 |
| db4 (1393) | 490, 1075 |
| db5 (175) | 568, 1588 |
| db6 (1591) | 374, 1638 |
| db7 (1349) | 62, 588 |

The largest movers (name, node, before → after) are the data-bus read path and the instruction
decode that hangs off it:

```
  194 notir0         62 -> 20(-42)     93 n93            55 -> 25(-30)    758 pd0        55 -> 25(-30)
  310 n310           62 -> 20(-42)    116 notidl0        55 -> 25(-30)   1597 idl0       45 -> 15(-30)
  328 ir0            62 -> 20(-42)    718 n718           55 -> 25(-30)    145 op-sta/cmp 40 -> 12(-28)
  996 irline3        62 -> 20(-42)   1284 notidl3        55 -> 29(-26)   1601 op-sty/cpy-mem 40 -> 12(-28)
 1133 z_1133         62 -> 20(-42)    894 pd3            55 -> 29(-26)    464 idl3       45 -> 19(-26)
```

Attribution — the same generator output, split into its two halves, both measured on the free ruler:

| model | free (m2, 1527 nodes) |
|---|---|
| baseline | 12694 |
| export fixed only (`dout`/`oe` driven, pad still `din[k]`) | **10798** (−1896) |
| pad equation fixed only (`dout`/`oe` still `x`, so `mem[0xFFFF]` is still poisoned) | **12694** (±0) |
| both (= this fix) | **10826** (−1868) |

So the movement is the *stimulus*, not the schedule: in `gen/tb_cosim.v` the data bus is a closed
loop (`if (we) din = mem[ab]; else mem[ab] = dout;`), and with `dout = x` every write wrote `x`
into the memory model, which then fed `x` back into the model through `din` and the pad nodes —
`x` compared with `!==` is a guaranteed mismatch on all 210 nodes. Making `dout`/`oe` real
un-poisons the loop and those nodes stop being `x`. The pad equation on its own changes nothing
while `dout` is `x` (an `x` gate collapses the wired-OR to `din`, which is `x` again), and on top of
the un-poisoning it is worth a further 28 samples. **No node outside the pad read path moved** —
consistent with the teacher-forced run being bit-identical, where `din` comes from the trace instead
of from `dout`.

This is why the 12694 ruler cannot survive a *correct* pad export: it was itself partly an artefact
of the pad bug (210 of 1527 nodes were `x`-tautologies). If a stable node ruler is wanted from
here on, it has to be re-baselined at 10826 — that is a decision for the next milestone, not a
property this fix can preserve.

---

## 4. Gate B — `dout`/`oe` are driven, and the memory model is no longer poisoned

The same pad harness (`gen/tb_pad_cosim.v`) with one extra `$display` after the clock edge
(`/tmp/padfix/tb_probe2.v`, a copy of the committed testbench — the instrument is otherwise
untouched). `db0pad` is `nd_dbg[1005]`, `x` is `din[0]`.

Before — `dout`/`oe` are `x` on all 80 halves, `mem[0xFFFF]` is poisoned at the first write half
(h=27, `we=0`) and `din` goes `x` with it on the next read (h=30):

```
P h=1  we=1 ab=00ff din=00 dout=xx oe=xx memFFFF=00 db0pad=0 x=0
P h=27 we=0 ab=ffff din=00 dout=xx oe=xx memFFFF=00 db0pad=0 x=0
P h=28 we=0 ab=ffff din=00 dout=xx oe=xx memFFFF=xx db0pad=0 x=0     <- mem[0xFFFF] = x
P h=30 we=1 ab=ffff din=xx dout=xx oe=xx memFFFF=xx db0pad=x x=x     <- the bus is x from here on
```

After — `dout`/`oe` are real bits, `mem[0xFFFF]` holds the CPU's own byte:

```
P h=1  we=1 ab=00ff din=00 dout=ff oe=00 memFFFF=00 db0pad=0 x=0
P h=27 we=0 ab=ffff din=00 dout=ff oe=00 memFFFF=00 db0pad=0 x=0
P h=28 we=0 ab=ffff din=00 dout=ff oe=00 memFFFF=ff db0pad=0 x=0     <- mem[0xFFFF] = ff
P h=30 we=1 ab=ffff din=ff dout=43 oe=bc memFFFF=ff db0pad=1 x=1     <- read: a real byte comes back
```

and the CPU's drive now reaches the pin (pin ≠ device level when `oe` selects the CPU):

```
P h=29 we=1 ab=ffff din=00 dout=bc oe=43 memFFFF=ff db0pad=0 x=0
P h=53 we=1 ab=ffff din=ff dout=be oe=41 memFFFF=ff db0pad=0 x=1     <- oe bit0 set: pin = CPU = 0
P h=66 we=1 ab=ffff din=ff dout=ff oe=ff memFFFF=ff db0pad=1 x=1
P h=77 we=1 ab=ffff din=ff dout=fe oe=01 memFFFF=ff db0pad=0 x=1     <- oe bit0 set: pin = CPU = 0
```

Value census over the 80 halves of `m2`:

| | before | after |
|---|---|---|
| `oe` | `xx` on 80/80 | `00` on 71/80; `01 02 41 43 bc be fd fe ff` on 9/80 |
| `dout` | `xx` on 80/80 | `43 57 6f bc be eb fd fe` once each, `ff` on 72/80 |
| `mem[0xFFFF]` | `x` from h=28 on | `ff` (a real byte) from h=28 on |
| halves with any `x` on the 8 model `db` bits | 51/80 | **0/80** |

and on the two long traces, halves with an `x` anywhere in the model's `db` bits:
`klaus` 559/600 → **0/600**, `sweep256` 573/600 → **0/600**.

---

## 5. Gate C — the contract gate re-measured

Same instrument, unchanged: `gen_pad_cosim.py` → `gen/tb_pad_*.v` → `iverilog`/`vvp` →
`analyze_pad_cosim.py`. Nothing in the harness moved; only `gen/nl6502_seq.v` changed.
`klaus`/`sweep256` were run with `+max=600` (the committed runs' setting; the traces are 3001 and
3401 records long). The committed `m2` numbers reproduce exactly before the fix (650/1040,
5632/7800, 5744/7800), so the comparison is apples to apples.

### 5.1 Contract, 26 signals at phi2 halves, mismatches / samples

| trace | halves | phi2 halves | before | after |
|---|---|---|---|---|
| `m2` (AllSuiteA) | 80 | 40 | 650 / 1040 = 62.50% | **564 / 1040 = 54.23%** |
| `klaus` | 600 | 300 | 5632 / 7800 = 72.21% | **4582 / 7800 = 58.74%** |
| `sweep256` | 600 | 300 | 5744 / 7800 = 73.64% | **4495 / 7800 = 57.63%** |
| **total** | 1280 | 640 | **12026 / 16640 = 72.27%** | **9641 / 16640 = 57.94%** |

```
base m2   : pad: half_cycles=80  phi2_halves=40  ... contract_mismatch_phi2=650  contract_mismatch_all=1321  clean_phi2_halves=3 phase_err=0
new  m2   : pad: half_cycles=80  phi2_halves=40  ... contract_mismatch_phi2=564  contract_mismatch_all=1164  clean_phi2_halves=3 phase_err=0
base klaus: pad: half_cycles=600 phi2_halves=300 ... contract_mismatch_phi2=5632 contract_mismatch_all=11533 clean_phi2_halves=0 phase_err=0
new  klaus: pad: half_cycles=600 phi2_halves=300 ... contract_mismatch_phi2=4582 contract_mismatch_all=9436  clean_phi2_halves=0 phase_err=0
base sweep: pad: half_cycles=600 phi2_halves=300 ... contract_mismatch_phi2=5744 contract_mismatch_all=11643 clean_phi2_halves=3 phase_err=0
new  sweep: pad: half_cycles=600 phi2_halves=300 ... contract_mismatch_phi2=4495 contract_mismatch_all=9063  clean_phi2_halves=3 phase_err=0
```

### 5.2 The class breakdown (phi2 samples), old → new

| class | signals | before | after | verdict |
|---|---|---|---|---|
| `ab` | 16 | 7164 / 10240 = 69.96% | **7164 / 10240 = 69.96%** | **bit-identical** — untouched, as required |
| `db` | 8 | 4843 / 5120 = 94.59% | **2468 / 5120 = 48.20%** | now a measurement |
| — `db` model bit `x` | 8 | **4744 / 5120 = 92.66%** | **0 / 5120 = 0.00%** | the x-tautology is gone |
| — `db` definite-but-wrong | 8 | 99 / 5120 = 1.93% | **2468 / 5120 = 48.20%** | the actual measurement |
| `rw` | 1 | 13 / 640 = 2.03% | **4 / 640 = 0.63%** | slightly better (`sweep256` 13 → 4) |
| `sync` | 1 | 6 / 640 = 0.94% | **5 / 640 = 0.78%** | `sweep256` 1 → 0 |
| **total** | 26 | 12026 / 16640 = 72.27% | **9641 / 16640 = 57.94%** | |

Per trace, same classes (`analyze_pad_cosim.py <tag>` "per class (phi2)" and "db detail" lines):

| trace | `ab` | `db` | `db` as `x` | `db` definite | `rw` | `sync` |
|---|---|---|---|---|---|---|
| `m2` before | 431/640 | 219/320 | 208 | 11 | 0/40 | 0/40 |
| `m2` after | 431/640 | **133/320** | **0** | **133** | 0/40 | 0/40 |
| `klaus` before | 3303/4800 | 2324/2400 | 2240 | 84 | 0/300 | 5/300 |
| `klaus` after | 3303/4800 | **1274/2400** | **0** | **1274** | 0/300 | 5/300 |
| `sweep256` before | 3430/4800 | 2300/2400 | 2296 | 4 | 13/300 | 1/300 |
| `sweep256` after | 3430/4800 | **1061/2400** | **0** | **1061** | **4/300** | **0/300** |

The `db` misses split by the trace's own `rw` at the compared record (this is the split that
separates "the CPU is driving" from "the memory model is driving"):

| trace | phi2 read halves | phi2 write halves | `db` wrong on a read half | `db` wrong on a write half |
|---|---|---|---|---|
| `m2` before | 35 | 5 | 176 x + 11 definite = 187 / 280 | 32 x + 0 definite = 32 / 40 |
| `m2` after | 35 | 5 | 122 / 280 | **11 / 40** |
| `klaus` before | 297 | 3 | 2224 x + 79 = 2303 / 2376 | 16 x + 5 = 21 / 24 |
| `klaus` after | 297 | 3 | 1255 / 2376 | **19 / 24** |
| `sweep256` before | 271 | 29 | 2064 x + 4 = 2068 / 2168 | 232 x + 0 = 232 / 232 |
| `sweep256` after | 271 | 29 | 972 / 2168 | **89 / 232** |
| **total after** | 603 halves | 37 halves | **2349 / 4824 = 48.69%** | **119 / 296 = 40.20%** |

Two things to note about `rw`/`sync` moving on `sweep256` (13 → 4 and 1 → 0): the two are cloud
outputs that read the data bus internally (`nd[1005]` → `c_in[262]` → …), so once the pads carry a
definite level instead of `x` those nodes resolve too, and on that trace they resolve *better*.
This is the same 16-reader mechanism as §3.2, not a separate change.

---

## 6. What the `db` number now means (and what it does not)

`db` = **2468 / 5120 = 48.20%** of the phi2 samples wrong, **none of them `x`**. Under the old
instrument 92.66% of the `db` samples were the model saying `x`; that told us nothing about the CPU.
Now each one is a real level compared with the trace's pad, and it has to be read in two halves:

* **On a read half (35/40, 297/300, 271/300 phi2 halves — 2349 of the 2468 misses).** The level on
  the pin is the *memory model's*, `din = mem[ab]`, and `ab` is the broken class: it freezes and then
  reads `0xFFFF` on 34/40, 297/300, 294/300 phi2 halves. So the harness answers out of a one-byte
  memory (address `0xFFFF`) for every read, and the value it hands back is whatever the model last
  *wrote* there. A read-half `db` mismatch therefore means "the model read the wrong byte from the
  wrong address" — it is a genuine end-to-end measurement of the pins, but its cause is the address
  chain, not the data path. It will not become a data-path number until the `L1_BUS` precharge fix
  gives `ab` back.
* **On a write half (5, 3, 29 phi2 halves — 119 of the 296 samples, 40.20% wrong).** Here `oe`
  selects the CPU itself on the pin and the pin is directly the model's `dout`; the trace's `db` is
  the byte the real chip drove. **This is the first real measurement of the CPU's data output in
  this project**: 177 of 296 write-half pad samples (59.80%) are right. That number deserves the
  next milestone's attention — it is independent of the address chain.

So: the `db` class is now a measurement, and the measurement says the model drives the right byte on
about three writes in five and reads the wrong location on essentially all of them. The old number
(94.59%, 92.66% of it `x`) meant nothing at all.

The `ab` class is untouched to the sample (7164/10240, identical per trace) — the fix does not
pretend to move the address chain, and the next task starts from exactly the ruler it had.

---

## 7. Reproduction

```bash
cd /home/debian/6503/work

# --- generate (defaults: SEQ_MODE=4, SETTLE_ITER=4, L1_BUS=1), byte-reproducible
python3 gen_seq.py                              # wrote gen/nl6502_seq.v (6376 lines)

# --- Gate A: the two rulers
iverilog -g2012 -o /tmp/free.vvp  -s tb gen/tb_cosim.v gen/nl6502_seq.v
vvp /tmp/free.vvp  +dump=out/m2.nodes           # cosim: half_cycles=80 errors=10826 first_bad_node=109
iverilog -g2012 -o /tmp/force.vvp -s tb gen/tb_force.v gen/nl6502_seq.v
vvp /tmp/force.vvp +dump=out/m2.nodes           # force: ... errors=1829 (5.58%) first_bad_q=4

# --- Gate B: dout/oe driven + memory not poisoned (the probe of §4)
#     = gen/tb_pad_cosim.v with one extra $display after the clock edge
iverilog -g2012 -o /tmp/probe.vvp -s tb /tmp/padfix/tb_probe2.v gen/nl6502_seq.v
vvp /tmp/probe.vvp +dump=out/m2.nodes | grep '^P '

# --- Gate C: the contract gate (per-trace tb + memory image, then the analyzer)
python3 gen_pad_cosim.py --tb gen/tb_pad_cosim.v --mem gen/pad_mem.hex
iverilog -g2012 -o /tmp/pad_m2.vvp -s tb gen/tb_pad_cosim.v gen/nl6502_seq.v
vvp /tmp/pad_m2.vvp +dump=out/m2.nodes +rtl=/tmp/pad_m2.txt
#   pad: ... contract_mismatch_phi2=564 contract_mismatch_all=1164 clean_phi2_halves=3 phase_err=0

python3 gen_pad_cosim.py --image out/pad_klaus.bin     --base 0     --tb gen/tb_pad_klaus.v     --mem gen/pad_mem_klaus.hex
python3 gen_pad_cosim.py --image out/pad_sweep256.bin  --base 0x800 --tb gen/tb_pad_sweep256.v  --mem gen/pad_mem_sweep256.hex
iverilog -g2012 -o /tmp/pad_klaus.vvp -s tb gen/tb_pad_klaus.v    gen/nl6502_seq.v
iverilog -g2012 -o /tmp/pad_sweep.vvp -s tb gen/tb_pad_sweep256.v gen/nl6502_seq.v
vvp /tmp/pad_klaus.vvp +dump=out/pad_klaus.nodes    +max=600 +rtl=/tmp/pad_klaus.txt
vvp /tmp/pad_sweep.vvp +dump=out/pad_sweep256.nodes +max=600 +rtl=/tmp/pad_sweep256.txt

python3 analyze_pad_cosim.py m2 klaus sweep256 --dir /tmp/padfix/new   # after -> class breakdown of §5.2
python3 analyze_pad_cosim.py m2 klaus sweep256 --dir /tmp/padfix/base  # before
#   (the analyzer writes out/pad_mismatch_<tag>.csv next to the traces; here it was pointed at
#    /tmp/padfix/outdir, a directory of symlinks to out/*.nodes, so the tracked CSVs kept their
#    pre-fix content -- drop --outdir to refresh them)
```

Logs used for the numbers above (this session; `/tmp` is not part of the repo):

| file | what |
|---|---|
| `/tmp/padfix/base/free_m2.log`, `/tmp/padfix/new/final_free_m2.log` | free ruler, before / after |
| `/tmp/padfix/base/force_m2.log`, `/tmp/padfix/new/final_force_m2.log` | teacher-forced ruler, before / after |
| `/tmp/padfix/base/nodes_m2.log`, `/tmp/padfix/new/nodes_m2.log` | per-node counts behind §3.2 |
| `/tmp/padfix/new/free_exportonly.log`, `/tmp/padfix/new/free_padeqonly.log` | the attribution runs of §3.2 |
| `/tmp/padfix/base/pad_m2.log`, `/tmp/padfix/new/final_pad_m2.log` | contract, `m2` |
| `/tmp/padfix/base/pad_klaus.log`, `/tmp/padfix/new/pad_klaus.log` | contract, `klaus` |
| `/tmp/padfix/base/pad_sweep256.log`, `/tmp/padfix/new/pad_sweep256.log` | contract, `sweep256` |
| `/tmp/padfix/{base,new}/probe2_m2.log` | the `dout`/`oe`/`mem`/pin probe of §4 |
| `/tmp/padfix/base/pad_*.txt`, `/tmp/padfix/new/pad_*.txt` | per-half model bits (analyzer input) |

The per-node instrument of §3.2 is `gen/tb_cosim.v` with `nerr[kk]` zeroed before the run and every
non-zero count printed (`/tmp/padfix/tb_nodes.v`); it prints the same totals as the committed
testbench (12694 / 10826), so it is the same measurement with the per-node detail switched on.

---

## 8. What was deliberately *not* done

* **The address chain is untouched.** All 16 `ABL`/`ABH` bits still freeze at half 7 (`m2`,
  `sweep256`) / half 3 (`klaus`) and the pads still read `0xFFFF`; the `ab` class is 7164/10240
  before and after, to the sample. That needs the `L1_BUS` precharge/evaluate pair and is the next
  task.
* **`L1_BUS` is untouched** (still the committed default `L1_BUS=1`, `L1_ITER=1`, `L1_PRE=1`,
  `L1_HOLD=0`); no line of that code path changed, and `gen/l1_group.csv` is not regenerated.
* **The committed testbenches and traces are untouched** — `gen/tb_cosim.v`, `gen/tb_force.v`,
  `gen/tb_pad_*.v`, `out/m2.nodes`, `out/pad_klaus.nodes`, `out/pad_sweep256.nodes` are unchanged;
  the pad testbenches regenerate byte-identically.
* **The tracked mismatch lists `out/pad_mismatch_*.csv` were not overwritten.** They still hold the
  pre-fix run (they are the instrument's stdout for the old model). Re-running
  `analyze_pad_cosim.py <tag> --outdir out` refreshes them; that was left out of this change on
  purpose, since it is a committed artifact refresh, not part of the generator fix.
* **The free ruler is not preserved at 12694** (10826 now). §3.2 shows the 210 compared nodes that
  moved, all downward, all in the `db` pad read path, and attributes the movement to the harness
  loop becoming well-defined rather than to any change in the model's schedule or state — the
  teacher-forced ruler, which sees no `dout`, is bit-identical.
