# L1 for the address-output latch chain: scoped from the netlist, and the answer is no

Scope: extend the proven L1 two-step (precharge → settle → evaluate → settle) sub-phase of
`work/gen_seq.py` (`L1_BUS`, `out/l1_bus_report.md`) from the 32 precharged bus nodes to the
**address-output latch chain** — the class that owns 70 % of the contract misses. The group is
scoped from the netlist with the *same* criterion that produced the first group, behind a
sub-switch `L1_AB` that defaults to `L1_BUS`, and the off path is proven byte-identical by md5.

Nothing was committed or pushed; `SPEC.md` / `README.md` / `MEMORY.md` were not touched.

**Verdict: nothing joins — the mechanism is not in the chain, so nothing is shipped.
`L1_AB` resolves to `L1_BUS`, its generated group has 0 rows, and the model is byte-identical
(`md5 2d83a934…`) with the switch on, off, or absent. All five rulers are unmoved (free 10826,
forced 1829 = 5.58 %, nodes_with_errors 574, contract 9641/16640 = 57.94 %, area
3149 cells / 4.773 mm²).** The falsification experiment is included because "it does nothing"
has to be *measured*: transplanting the bus mechanism onto the 16 address latches anyway
trades a small free-ruler and contract gain (10826 → 10586, 9641 → 9193) for a **+852
regression on the teacher-forced ruler (1829 → 2681, +47 %)**, and the contract gain turns out
to be one pad bit stuck at the other constant. Gate fails; the switch stays where the netlist
puts it.

---

## 0. Rulers (all re-measured here, not copied)

| ruler | instrument | value |
|---|---|---|
| free-running node samples | `gen/tb_cosim.v` vs `gen/nl6502_seq.v` | **10826** of 122160 |
| teacher-forced latch transitions | `gen/tb_force.v +dump=out/m2.nodes` | **1829 (5.58 %)** of 32800 |
| nodes_with_errors / first divergence | `work/ab_probe.py` via `work/l1_probe.py` | **574** of 1527; half 2, node 109 `n_109` |
| contract gate (phi2, N=0) | `gen_pad_cosim.py --diag` → `analyze_pad_cosim.py`, 3 traces | **9641 / 16640 = 57.94 %** |
| area | yosys, `hpretl/iic-osic-tools:latest --skip`, `~/TR10` mounted | 409 FDRE / 1277 LUT / 107 MUXF; **3149 cells / 4.773 mm²** |

The first four reproduce the cited state exactly; the last two are read out of the existing
`work/synth_l1/{base,l1}/stat_*` files (base 3300 / 4.957 mm², L1 3149 / 4.773 mm², LUT sums
1337 → 1277 and MUXF 94+24=118 → 85+22=107), and the flow's inputs are byte-identical before
and after this work (§4), so no re-synthesis was needed or run.

Per trace the contract gate reproduces too — m2 564, klaus 4582, sweep256 4495 of 1040 / 7800 /
7800 — so the instrument is the same instrument.

---

## 1. The group, scoped from the netlist (generated, not hand-typed)

`work/gen_l1_ab_group.py` asks the netlist the only question that matters for this extension:
*is there a node in the chain that carries a device to a rail whose gate is a clock-chain
node* (`gen/loop_rule.csv`, `rule=togg`: `dpc7_SS` 654, `cp1` 710, `cclk` 943) *and has no
static pull-up of its own* — i.e. exactly the criterion of `work/gen_l1_group.py`? The chain
itself is discovered, not listed: start from the 16 nodes the flat core exports as
`ab[15:0]` (`assign ab[i] = nd[n]`), then walk two netlist steps outwards (a node's devices'
**gates** — the levels that force it — and the non-rail **partners** it can share charge
with). Step 1 is the pad driver stage, step 2 is the storage that drives it.

| | |
|---|---|
| pads | 16 (`ab0..ab15` = 268 451 1340 211 435 736 887 1493 230 148 1443 399 1237 349 672 195) |
| chain within 2 steps | **97 nodes** (16 pads + 32 at distance 1 + 49 at distance 2) |
| chain ∩ the existing bus group | **∅** (verified) |

### 1.1 The answer

| test | result |
|---|---|
| chain nodes with a device to a rail gated by a clock-chain node | **0 of 97** |
| — of those, a precharge (→ VCC, no static pull-up) | **0** |
| — of those, a clamp (→ VSS) | **0** |
| the same criterion over all **1725** netlist nodes | **32**, and they are bit-for-bit the 32 rows of `gen/l1_group.csv` |
| the 16 address latches: rail devices of any kind (VCC or VSS) | **0** |

The saturation check is the load-bearing one: the criterion is already **spent** — it returns
the bus group and nothing else, so there is no node left anywhere in the netlist for it to
apply to, chain or not. A hand-list could not have missed anything; a generated list proves it.

### 1.2 What the chain actually is

The 16 storage nodes that drive the pads are `ABL0..7` / `ABH0..7`
(`gen/name_table.csv`: 153 107 707 825 364 1513 1307 28 / 1062 907 768 92 668 1128 289 429 —
the same node ids the contract gate reports as the failing bits). Generated per-node table:

| name | node | q | slot | static pull-up | rail devices | cclk pass gate to | data pass gate |
|---|---|---|---|---|---|---|---|
| ABL0 | 153 | 41 | 2 | 0 | **0** | q_cclk_1100 | ADL/ABL → n246 |
| ABH0 | 1062 | 254 | 0 | 0 | **0** | q_cclk_381 | ADH/ABH → n705 |
| ABL1 | 107 | 31 | 2 | 0 | **0** | q_cclk_66 | ADL/ABL → n416 |
| ABH1 | 907 | 226 | 0 | 0 | **0** | n676 | ADH/ABH → n1298 |
| ABL2 | 707 | 175 | 2 | 0 | **0** | q_cclk_642 | ADL/ABL → n1636 |
| ABH2 | 768 | 189 | 0 | 0 | **0** | q_cclk_994 | ADH/ABH → n836 |
| ABL3 | 825 | 201 | 2 | 0 | **0** | q_cclk_138 | ADL/ABL → n864 |
| ABH3 | 92 | 25 | 0 | 0 | **0** | q_cclk_359 | ADH/ABH → n1667 |
| ABL4 | 364 | 88 | 2 | 0 | **0** | q_cclk_86 | ADL/ABL → n738 |
| ABH4 | 668 | 163 | 0 | 0 | **0** | q_cclk_999 | ADH/ABH → n1451 |
| ABL5 | 1513 | 356 | 2 | 0 | **0** | q_cclk_210 | ADL/ABL → n463 |
| ABH5 | 1128 | 270 | 0 | 0 | **0** | q_cclk_869 | ADH/ABH → n1353 |
| ABL6 | 1307 | 312 | 2 | 0 | **0** | q_cclk_1254 | ADL/ABL → n524 |
| ABH6 | 289 | 65 | 0 | 0 | **0** | q_cclk_635 | ADH/ABH → n1514 |
| ABL7 | 28 | 7 | 0 | 0 | **0** | q_cclk_171 | ADL/ABL → n577 |
| ABH7 | 429 | 107 | 0 | 0 | **0** | q_cclk_659 | ADH/ABH → n514 |

* **all 16 are latches** (model state), **9 in slot 0** (ABH0..7 + ABL7) and **7 in slot 2**
  (ABL0..6) — unlike the bus group, where all 31 sat in slot 0;
* **not one of them has a rail device at all**, let alone a clock-gated one. Their only two
  devices are pass gates: the data gate (`ADL/ABL`, `ADH/ABH`) and the `cclk` gate;
* the `cclk` gate does **not** land on a rail: it lands on a second charge node
  (`q_cclk_1100`, `q_cclk_381`, …), which is itself dynamic (no static pull-up) and is loaded
  by `abh*`/`abl*` and `z_*` devices. `ABH0` and `q_cclk_381` are wired **to each other** with
  the same clock: at `cclk`=1 each takes the other's level. That is a cross-gated **bistable
  (charge sharing), not a precharge** — there is no rail level to assert;
* 7 of the 16 **pads** are themselves model state (`ab6` q218, `ab7` q350, `ab8` q60, `ab11` q99, `ab12` q287,
  `ab13` q82, `ab14` q165 — all slot 0); the other 9 are buf/cloud nodes whose level is *ratioed*
  (a pull-up through one device plus a clock-gated pull-down chain), which is a static ratio,
  not a precharge either.

### 1.3 The same test, in the extracted model's own terms

A rail precharge appears in `gen/nl6502_synth_ff.v` as a **bare** term — the device asserting
a level on the node — which is the only form the sub-phase's first step can write:

```
adh6 (q4, bus group):  up4 = (gin[14] & gin[341]) | ... | gin[318]      <- gin[318] = nd[943] = cclk, bare
ABL0 (q41):            up41 = (gin[208] & d[62]) | (gin[318] & q[260])  <- cclk only ever ANDed with a partner
```

| group | latches | `cclk` bare in `up` | `cclk` bare in `en` | `cclk` present anywhere |
|---|---|---|---|---|
| bus (`gen/l1_group.csv`) | 31 | **31** | 31 | 31 |
| address latches | 16 | **0** | 16 | 16 |

The `cclk` device *is* in the address latches' equations (16/16) — so, exactly as with the bus,
nothing is missing from the equation. What is missing is a **rail level**: the clocked device
delivers `q[<partner>]`, which is itself an unknown of the same settle. The bus group's first
sub-phase step writes `1'b1` because the netlist says so (`cclk` → VCC); here the netlist says
"copy the partner", which is the two-hop charge-sharing case that `out/l1_bus_report.md` §6
already deferred (`pcl`/`pch`) and that this task's stop rule excludes.

### 1.4 Stop

> "If they are NOT precharged by that mechanism, say so and stop: do not invent a mechanism."

They are not: 0 of 97 chain nodes, 0 of 16 storage latches, and the criterion is saturated
netlist-wide at the 32 bus nodes. So no mechanism is invented: nothing is written into the
model, no new term, no partner-copy step, no slot change. What follows is the *measurement*
that this is a no-op — plus the falsification experiment that the no-op verdict is not laziness.

---

## 2. The model delta: one switch, zero emitted lines

`work/gen_seq.py` gains the sub-switch the task asked for and nothing else (2 hunks,
+45/-8, half of it the switch's own comment):

| var | meaning |
|---|---|
| `L1_AB` | 1 = emit the sub-phase for the rows of `gen/l1_ab_group.csv`; **default = `L1_BUS`** (inherits the parent) |
| `L1_AB_CSV` | the group file (default `gen/l1_ab_group.csv`) |

plus a refactor that lets both groups share one loader (`_l1_load`) and an emit guard
(`if (L1_BUS or L1_AB) and l1_eval:`), so an empty group cannot add a stray `settle`.

`gen/l1_ab_group.csv` is generated with the **same column format** as `gen/l1_group.csv` and,
by the criterion of §1, has a header and **0 rows**. The emitter therefore writes nothing:

```
$ python3 gen_seq.py
L1 sub-phase: 32 precharged nodes, 31 state bits (L1_ITER=1, L1_PRE=1)
L1_AB sub-phase: 0 nodes in gen/l1_ab_group.csv, 0 state bits -- nothing to emit, the chain is not precharged
```

### 2.1 Off path byte-identical (md5, five settings)

| setting | md5 of the generated model |
|---|---|
| `gen/nl6502_seq.v` as committed | `2d83a93486278fd16246267997f76551` |
| no environment at all (defaults) | `2d83a93486278fd16246267997f76551` |
| `L1_AB=0` | `2d83a93486278fd16246267997f76551` |
| `L1_AB=1` | `2d83a93486278fd16246267997f76551` |
| `L1_BUS=1 L1_AB=0` | `2d83a93486278fd16246267997f76551` |
| `L1_BUS=0 L1_AB=0` (the pre-L1 model, for reference) | `8c87452385c5089bfd328a71a1d75e9d` |
| `L1_BUS=0 L1_AB=1` (the sub-switch alone) | `8c87452385c5089bfd328a71a1d75e9d` |

The last two lines are the sharp ones: `L1_AB` neither adds nor removes a byte even when it is
the only switch on. Guards behave: `SEQ_MODE=0 L1_AB=1` exits with the sub-phase/schedule
message, and a missing group file is a hard `FileNotFoundError`, not a silent empty group.

---

## 3. Measurements, old → new

### 3.1 Shipped state (`L1_AB` resolving to `L1_BUS`, empty group)

| ruler | before this work | after (`L1_AB` on **and** off) | delta |
|---|---|---|---|
| free-running node samples | 10826 | **10826** | **0** |
| teacher-forced transitions | 1829 (5.58 %) | **1829 (5.58 %)** | **0** |
| nodes_with_errors (of 1527) | 574 | **574** | **0** |
| first divergent (half / node) | 2 / `n_109` | **2 / `n_109`** | 0 |
| contract, m2 / klaus / sweep256 | 564 / 4582 / 4495 | **564 / 4582 / 4495** | 0 |
| contract total (phi2) | 9641 / 16640 = 57.94 % | **9641 / 16640 = 57.94 %** | 0 |
| ASIC cells / area | 3149 / 4.773 mm² | **3149 / 4.773 mm²** | 0 (RTL byte-identical) |
| xc7 FDRE / LUT / MUXF | 409 / 1277 / 107 | **409 / 1277 / 107** | 0 |

The equality is not a re-run of an "equivalent" model: the generated Verilog has the same md5,
so the gate and both rulers are literally the same simulation (`l1_probe.py ab1` was run anyway
and printed 10826 / 1829 / 574 / 2-109 — the same four numbers).

### 3.2 The contract breakdown (phi2, N=0, all three traces)

| class | signals | before | after | first half per trace (ab) |
|---|---|---|---|---|
| `ab` | 16 | **7164 / 10240 = 69.96 %** | **7164 / 10240 = 69.96 %** | m2 8, klaus 2, sweep256 8 (pads); **latch bits: m2 7, klaus 3, sweep256 7** |
| `db` | 8 | 2468 / 5120 = 48.20 % | 2468 / 5120 = 48.20 % | db first: m2 16, klaus 2, sweep256 16 |
| `rw` | 1 | 4 / 640 = 0.63 % | 4 / 640 | sweep256 22 |
| `sync` | 1 | 5 / 640 = 0.78 % | 5 / 640 | klaus 58 |
| **total** | 26 | **9641 / 16640 = 57.94 %** | **9641 / 16640 = 57.94 %** | |

The `ab` class decomposition that matters (`work/l1_ab_probe.py`, which recomputes the counts
offline and asserts its total equals the testbench counter):

* the first **address-latch** bit leaves the trace at **half 7 (m2), half 3 (klaus), half 7
  (sweep256)** — the cited first divergence, reproduced;
* from there the model's 16 latch bits **collapse to zero and stay there**: at the last dumped
  half the model reads `ABL0..7 00000000 ABH0..7 00000000` on all three traces, while the trace
  reads `10100111 11111101` (m2), `11111100 11011111` (klaus), `01101100 11101111` (sweep256);
* per pad bit the misses are 289–619 of 640 (`ab14` 594, `ab8/ab15` 619) — i.e. the whole
  class is gone after half 7/3, not a scattering of single samples.

### 3.3 The falsification experiment (diagnostic only, **not** shipped)

Feeding the existing emitter the union of the bus group and the 16 address latches, with the
precharge level forced to 1 (`L1_CSV=<union>`, the only two things a borrowed rail precharge
could assert are 0 or 1; both measured):

| ruler | baseline | precharge level 1 | precharge level 0 |
|---|---|---|---|
| free-running node samples | 10826 | **10586 (-240)** | 11338 (+512) |
| teacher-forced transitions | 1829 (5.58 %) | **2681 (8.17 %, +852)** | 2689 (8.20 %, +860) |
| nodes_with_errors | 574 | 574 | 574 |
| first divergent (half / node) | 2 / `n_109` (cloud) | **1 / `#ABH3` (latch)** | 1 / `#ABH3` |
| contract total (phi2) | 9641 / 16640 | **9193 / 16640 (-448)** | — |
| — `ab` | 7164 / 10240 | **6248 / 10240 (-916)** | — |
| — `db` | 2468 / 5120 | 2936 / 5120 (+468) | — |
| — `rw` / `sync` | 4 / 5 | 4 / 5 | — |

**Where the +852 lands** (`out/force_pair.csv` per-latch, base vs counterfactual):

| family | base | counterfactual | delta |
|---|---|---|---|
| the 16 address latches | 84 | **936** | **+852** |
| the 31 bus latches | 571 | 571 | 0 |
| everything else | 1174 | 1174 | 0 |
| total | 1829 | 2681 | +852 |

Every single new forced error is inside the class the change was supposed to fix — each of the
16 latches goes from 1–12 wrong transitions to 42–76 of 80. The bus group is untouched
(571 → 571), which is the control that says the machinery still works and it is the 16 latches
that are being broken.

**Where the -916 `ab` gain comes from** (and why it is not a mechanism): it is essentially one
pad bit. `ab9` in the baseline is stuck at **1** (35/40, 300/300, 295/300 phi2 samples), while
the golden trace is mostly **0** (33/40, 292/300, 298/300) → 613/640 wrong. Under the
counterfactual `ab9` is stuck at **0** (40/40, 300/300, 300/300) — the *other* constant, which
happens to match the golden majority → 17/640. Every other bit moves between -51 and +18, and
two get worse (`ab1` +18, `ab4` +18). Of the 640 phi2 samples, 4 go from wrong to fully right
and 6 go from fully right to wrong: the "improvement" is a stuck bit landing on the luckier
constant, not a computed address.

---

## 4. Cost

The RTL did not change, so the area question does not arise — and that is verifiable rather
than asserted: `gen/nl6502_seq.v` (`2d83a934…`) and every file the yosys scripts read
(`gen/nl6502_synth_ff.v` `1b7ee4cc…`, `gen/nl6502_flat.v` `0d972bcb…`, `gen/nl_cloud.v`
`5fe39e3f…`, `gen/nl_buf.v` `b9366034…`, `gen/fpga/nl6502_fpga.v` `fb911ce9…`, and the L1
variant `work/synth_l1/l1/nl6502_synth_ff.v` `a9fd935b…`) are byte-identical before and after.
The switch is generator-side only: the emitter is never entered (0 rows), so not one line of
the synthesizable cone is produced differently.

| flow | value (unchanged, read from `work/synth_l1/*/stat_*`) |
|---|---|
| TR10 1 µm (`syn_flat_asic.ys`) | **3149 cells / 4 773 191 µm² = 4.773 mm²** |
| xc7 (`syn_xc7.ys`) | **409 FDRE / 1277 LUT (6+478+258+133+171+231) / 107 MUXF (85+22)** |

---

## 5. Gate

| condition | result |
|---|---|
| do the chain's nodes carry the mechanism? | **no** — 0 of 97, 0 of 16, and the criterion is saturated at the 32 bus nodes netlist-wide |
| does the extension change the off path? | no — `md5 2d83a934…` in five settings, `8c874523…` for the sub-switch alone |
| do both rulers improve? | **no change at all**: free 10826 → 10826, forced 1829 → 1829, nodes 574 → 574 |
| would shipping the borrowed mechanism pass the gate? | **no**: free -240 (improves) but forced **+852 (5.58 → 8.17 %)**, and the contract gain is one stuck bit; it is a trade, quantified in §3.3 |
| cost | zero (no RTL change, no cells, no area) |

**Verdict: the extension does nothing, and that is the result.** The `L1_BUS` mechanism is a
rail precharge; the address-output latch chain has no rail device on any of its 16 storage
nodes, only a `cclk` pass gate to a second dynamic node, so there is no first sub-phase step to
take. `L1_AB` exists, is tested, defaults to `L1_BUS`, and emits nothing because
`gen/l1_ab_group.csv` has 0 rows — so the model, both rulers, the contract gate and the area
are bit-for-bit what they were. No invented mechanism is enabled anywhere.

If the 70 % is to be attacked, the netlist says what the remaining candidates are, and none of
them is L1-shaped:

1. **the cross-gated pair itself** (`ABL0` ↔ `q_cclk_1100`): two dynamic nodes tied together
   while `cclk`=1, so the level is set by the *ratio* of the cross gates against the
   `z_*`/`abh*`/`abl*` loads — continuous time and a bistable resolution, not a schedule;
2. **the pad stage**: 9 of the 16 pads are ratioed (pull-up device + clock-gated pull-down
   chain through `q_cclk_*` virtual nodes), i.e. the same ratio problem one stage later;
3. **the capture slots**: 7 of the 16 latches sit in slot 2 while the pads they drive are
   committed from slot 0/1 — a slot question, and `out/ab_divergence_report.md` §3 already
   measured slot moves on this chain as losses (1827 / 15556 class results).

---

## 6. Reproduce

```bash
cd ~/6503/work

# --- 1. the group, from the netlist (writes gen/l1_ab_group.csv, out/l1_ab_group.txt)
python3 gen_l1_ab_group.py                     # 0 rows: "the criterion yields no node"

# --- 2. off path byte-identical
for v in "" "L1_AB=0" "L1_AB=1" "L1_BUS=1 L1_AB=0" "L1_BUS=0 L1_AB=1"; do
  env $v SEQ_OUT=/tmp/t.v python3 gen_seq.py >/dev/null; md5sum /tmp/t.v
done        # 2d83a934... (2d83a934 also for the committed file); 8c874523... for BUS=0 AB=1

# --- 3. both rulers + node accounting (the switch on and off)
python3 l1_probe.py base
python3 l1_probe.py ab1                          # identical: 10826 / 1829 / 574 / 2-109

# --- 4. the contract gate, three traces, with the address-latch diag dump
MODEL=gen/nl6502_seq.v /tmp/l1ab/run_gate.sh /tmp/l1ab/base
python3 analyze_pad_cosim.py m2 klaus sweep256 --dir /tmp/l1ab/base --outdir /tmp/l1ab/outdir
python3 l1_ab_probe.py /tmp/l1ab/base            # class table + first half per ab bit + collapse
python3 l1_ab_fam.py base:/tmp/ab_base.nd        # free ruler per family

# --- 5. the falsification experiment (diagnostic: writes /tmp, never gen/)
python3 gen_l1_ab_group.py --borrowed 1 --out /tmp/l1ab/cf1.csv
python3 gen_l1_ab_group.py --borrowed 0 --out /tmp/l1ab/cf0.csv
python3 l1_probe.py cf1 L1_CSV=/tmp/l1ab/cf1.csv      # 10586 / 2681 / 574 / 1-#ABH3
python3 l1_probe.py cf0 L1_CSV=/tmp/l1ab/cf0.csv      # 11338 / 2689 / 574 / 1-#ABH3
SEQ_OUT=/tmp/l1ab/nl_cf1.v L1_CSV=/tmp/l1ab/cf1.csv python3 gen_seq.py
MODEL=/tmp/l1ab/nl_cf1.v /tmp/l1ab/run_gate.sh /tmp/l1ab/cf1
python3 l1_ab_probe.py /tmp/l1ab/cf1
python3 l1_ab_fam.py base:/tmp/ab_base.nd cf1:/tmp/ab_cf1.nd
#   the forced-ruler attribution needs out/force_pair.csv, which gen/tb_force.v rewrites:
iverilog -g2012 -o /tmp/f.vvp -s tb gen/tb_force.v /tmp/l1ab/nl_cf1.v &&
  vvp /tmp/f.vvp +dump=out/m2.nodes && cp out/force_pair.csv /tmp/force_pair_cf1.csv &&
  git checkout -- out/force_pair.csv out/force_val.csv
```

Notes for whoever repeats this: `gen/tb_force.v` and `l1_probe.py` rewrite the tracked
`out/force_pair.csv` / `out/force_val.csv`; they were restored with
`git checkout -- out/force_pair.csv out/force_val.csv` and the tree is left clean apart from
`work/gen_seq.py`. The three traces (`out/m2.nodes`, `out/pad_klaus.nodes`,
`out/pad_sweep256.nodes`) are tracked and were only read. `analyze_pad_cosim.py` writes
`out/pad_mismatch_<tag>.csv`, so it is pointed at `--outdir` with symlinks instead.

Files added (untracked): `gen_l1_ab_group.py`, `l1_ab_probe.py`, `l1_ab_fam.py`,
`gen/l1_ab_group.csv` (0 rows), `out/l1_ab_group.txt`, `out/l1_ab_report.md`.
One tracked file is modified: `work/gen_seq.py` (the `L1_AB` sub-switch, 2 hunks; the diff
contains no mechanism, and reverting it changes no byte of any generated model).
