# L1 for the precharged bus latches: the group, the sub-phase model, the measurement

Scope: reopen fidelity level **L1** (`SPEC.md` §7.1, "continuous-time charge, sub-phase
events") for the **precharged bus latches only**, as a switch in `work/gen_seq.py`, and
measure whether it moves the 5.73 % floor. Nothing was committed or pushed;
`SPEC.md` / `README.md` / `MEMORY.md` were not touched; `work/gen/nl6502_seq.v` is
untouched (md5 `6156f81135a5f4da22915bbfa401b556`, before and after this work).

**Verdict: shipped-worthy, switch `L1_BUS=1` (default `0`).** Both rulers improve
(free **15557 -> 12694**, forced **1878 -> 1829** = 5.73 % -> 5.58 %), the baseline is
byte-identical with the switch off, and the only synthesizable part of the change
*lowers* the cost (**3300 -> 3149 cells, 4.957 -> 4.773 mm²**). It does **not** lift the
floor to zero, and it does not move the address pads at all — both facts are measured
and explained below.

---

## 0. What is used as a ruler (unchanged, cited)

| ruler | instrument | baseline |
|---|---|---|
| free-running node samples | `gen/tb_cosim.v` vs `gen/nl6502_seq.v` (80 half cycles, 1527 nodes) | **15557** |
| teacher-forced latch transitions | `gen/tb_force.v` `+dump=out/m2.nodes` | **1878 (5.73 %)** of 32800 |
| nodes_with_errors / per-node counts / first divergence | `work/ab_probe.py` (dump read by `l1_probe.py`, same computation as `analyze_ab_first.py`) | **618**, first = half 2 / node 13 `adh6` |
| area | `yosys` in `hpretl/iic-osic-tools:latest` (`syn_xc7.ys`, `syn_flat_asic.ys` flow) | 409 FDRE / 1337 LUT / 118 MUXF; 3300 cells / 4.957 mm² |

All four baseline numbers reproduce exactly through the new driver
(`work/l1_probe.py base`, section 7), i.e. the measurement rig is the same rig.

---

## 1. The group, scoped from the netlist (generated, not hand-typed)

`work/gen_l1_group.py` reads `src/perfect6502/netlist_6502.h` (1725 nodes, 3288
transistors) and asks a single question:

> which nodes carry a device to a rail whose gate is a clock-chain node
> (`gen/loop_rule.csv`, `rule=togg`: `dpc7_SS`=654, `cp1`=710, `cclk`=943)
> **and** have no static pull-up of their own?

Answer, and the split that makes it precise:

| clock-gated rail devices | nodes | what they are |
|---|---|---|
| device to **VCC** (`cclk`), node is dynamic (no static pull-up) | **32** | **the precharge group** |
| device to **VSS** (`cclk` 30, `cp1` 6), node has a static pull-up | 36 | clamps: control lines held low in the phase, not buses |

The 32 precharge nodes are exactly `adh0..7` (8) + `adl0..7` (8) + `idb0..7` (8) +
`sb0..7` (8). The precharge device is **`cclk` (node 943) -> VCC, level 1, on every one
of the 32** — one gate, one rail, no exception. (Rows: `gen/l1_group.csv`,
summary: `out/l1_group.txt`.)

Of the 32 nodes:

* **31 are model state** (latches, `gen/nl6502_flat.v` `q[]`), `q` =
  4 16 33 44 72 101 103 120 121 169 203 220 242 245 264 275 277 281 288 302 305 310
  311 314 326 335 346 352 365 390 395;
* **1 is not state**: `sb0` (node 54) is a `residual` boundary input, i.e. the
  environment already supplies its golden level — nothing to model, nothing to fix
  (`sb` has 7 latches, which is why the bus-latch counts in the previous report read
  `idb 8 / sb 7`);
* **all 31 latches sit in capture slot 0** (`gen/latch_slot.csv`) — one more independent
  confirmation of the earlier finding that no slot assignment can help: the whole
  precharged bus is committed simultaneously, before the clock chain moves.

Per node the CSV carries the netlist devices and the model's own attribution:

| node | name | owner (q, slot) | precharge | keeper (anti-precharge clamp) | pass gates | model `en`/`up`/`dn` terms | precharge term already in the model | feeds |
|---|---|---|---|---|---|---|---|---|
| 13 | `adh6` | latch q4 s0 | `cclk` -> VCC | `dpc29_0ADH17` | 4: `DL/ADH`, `ADHPCH`, `SBADH`, `PCHADH` | 6 / 5 / 5 | `up` yes, `en` yes | q314, q367 |
| 413 | `adl0` | latch q103 s0 | `cclk` -> VCC | `0/ADL0` | 6: `ADLPCL`, `ADLADD`, `PCLADL`, `ADDADL`, `SADL`, `DL/ADL` | 8 / 7 / 7 | `up` yes, `en` yes | q273 |
| 1108 | `idb0` | latch q264 s0 | `cclk` -> VCC | – | 7: `PCHDB`, `PCLDB`, `DBADD`, `DL/DB`, `H1x1`, `SBDB`, `ACDB` | 8 / 8 / 7 | `up` yes, `en` yes | – |
| 54 | `sb0` | **residual** (input) | `cclk` -> VCC | – | 12: `ADDSB06`, `SBADH`, `SBY`, `SBAC`, `SBADD`, `YSB`, `SBS`, `SBDB`, `SBX`, `XSB`, `ACSB`, `SSB` | – (not state) | n/a | q101, q264 |

Aggregate: 4-12 pass gates per node, 5-13 `up` terms, 5-12 `dn` terms; **31 of 31
latches have the precharge device as a bare pull-up term inside `up` and inside `en`**.
That is the decisive structural fact of this whole exercise:

> the precharge is **already in the extracted equation**. What the model cannot express
> is *when in the half cycle* that term is read.

Consumers: the 32 nodes are read by **27 other latches** directly in their own
next-state expressions (`en`/`up`/`dn`, listed per node in the CSV) and by **21 cloud
items** (through 194 temporaries) of the emitted model.

Excluded, with the netlist reason: `pcl0..7` / `pch0..7` (no rail device of their own:
they are charged *through* a pass gate from another precharged node — a second-order
case, see §6), the 36 clamp nodes, and the AB pad latches (`abh`/`abl` have a static
pull-up, so they are ratioed, not precharged).

---

## 2. The design: one precharge step, one evaluate step, group only

### 2.1 The diagnostic that fixes the shape of the fix

`work/l1_oracle.py` (same instrument as `analyze_latch_rule.py`, evaluated on the golden
records) compares the model's own rule

```
A(e,d,u,h) = e ? (~d & u) : h
```

on the snapshot **before** the transition (`A@r`, what `gen_seq.py` does today) with the
same rule on the snapshot **after** it (`A@r+1`):

| group | n | A@r | A@r+1 |
|---|---|---|---|
| adh | 640 | 521 | **640** |
| adl | 640 | 546 | **640** |
| idb | 640 | 320 | **640** |
| sb | 560 | 452 | **560** |
| ab / pcl / pch | 560 / 640 / 640 | 537 / 583 / 639 | **560 / 640 / 640** |
| everything else | 28480 | 26327 | **28478** |
| **total** | 32800 | 29925 | **32798** |

Two readings, both used below:

1. the golden state is (to 2 samples in 32800) a **fixed point** of the model's own
   rule — so the group's residual is not a missing term (as `ab_divergence_report.md`
   §2a already concluded: `other = 0`), it is **the instant at which the drive is
   sampled**;
2. the group is where the deficit is largest (`idb` 50 % wrong at `@r`, `adh` 19 %), and
   it is the only place where the precharge device is a *bare* pull-up, i.e. the only
   place where the sub-phase is *precharge vs. evaluate* rather than *data vs. data*.

### 2.2 The model (smallest sub-phase that can express it)

At the end of the half cycle, after the existing slot schedule, and for the 31 latch
nodes of the group **only**:

```
      // ---- L1 sub-phase 1/1: precharge (cclk -> VCC device, level 1)
      v[13] = 1'b1;   // precharged bus bit            (x31)
      ...
      settle;
      // ---- L1 sub-phase 1/1: evaluate (drivers, charge retention)
      v[13] = d_4;                                    (x31, the latch's own rule)
      ...
      settle;
```

* the **precharge step** asserts the netlist device (`cclk`->VCC, level 1 from the CSV),
  the network settles on the precharged bus;
* the **evaluate step** re-emits each group latch's own extracted rule
  `d_k = en ? (~dn & up) : q`. `dn` (a conducting pull-down) wins over `up`, `up`
  (a conducting pull-up, which *includes* the `cclk` device) wins over charge, and the
  `hold` branch now keeps the **precharge level** — that is the charge retention, and it
  is the "last writer wins" of the physical sub-phases;
* nothing else is written, and no capture slot is added anywhere else (verified in §2.4).

Switches (`work/gen_seq.py`, all default 0 = baseline):

| var | meaning |
|---|---|
| `L1_BUS` | 1 = emit the sub-phase for the nodes of `gen/l1_group.csv` (needs `SEQ_MODE=4`, else the generator exits) |
| `L1_PRE` | 0 = no precharge step (pure re-evaluate); **1 = precharge step unconditional; 2 = precharge step gated by `v[cclk]`** |
| `L1_ITER` | number of (precharge, evaluate) rounds appended to the half cycle |
| `L1_HOLD` | 1 = the *synthesizable* half only: the group's hold branch becomes `1'b1` in its normal slot commit, no sub-phase |
| `L1_CSV` | group file (default `gen/l1_group.csv`) |

### 2.3 Byte-identical baseline (gate condition)

```
$ SEQ_OUT=/tmp/v1.v python3 gen_seq.py ; md5sum /tmp/v1.v gen/nl6502_seq.v
6156f81135a5f4da22915bbfa401b556  /tmp/v1.v
6156f81135a5f4da22915bbfa401b556  gen/nl6502_seq.v
```

Same md5 for: the committed file, two independent regenerations with no environment,
and one with `L1_BUS=0` explicitly. With the switch off, not one byte of the emitter
output changes (`'L1 sub-phase' not in` the baseline file); with it on the model grows by
66 lines (6305 -> 6371).

### 2.4 Nothing outside the group gets a slot (checked, not asserted)

Parsing the emitted block of the shipped variant:

```
precharge writes: 31  evaluate writes: 31
set(precharge) == set(evaluate) == the 31 group state bits: True
anything outside the group written: []
extra settles inside the block: 2
```

`sb0` (node 54) gets no write at all: it is a `resid_in` boundary input, and a write
would be overwritten by the settle that recomputes it.

### 2.5 What it is *not*

* not a slot move: the sub-phase runs **after** the whole slot schedule (slots 0..3 and
  the three clock-chain flips), it is not a fifth slot; the slot experiments of
  `ab_divergence_report.md` §3 (`ADH`+`IDB` -> slot 3 = 1827 / 15556) are a different
  thing and are not what is measured here.
* not a new state bit, not a new port, not a residual: the model's state is unchanged
  (410 latches, 183 residual inputs, 8 pads), only the *time* at which 31 of them are
  written changes, plus the hold branch.

---

## 3. Measurements (old -> new)

### 3.1 The table the task asks for

| ruler | baseline | `L1_BUS=1 L1_PRE=1 L1_ITER=1` | delta |
|---|---|---|---|
| free-running node samples | **15557** | **12694** | **-2863 (-18.4 %)** |
| teacher-forced state bits | **1878 (5.73 %)** | **1829 (5.58 %)** | **-49 (-2.6 %)** |
| nodes_with_errors (of 1527) | 618 | 608 | -10 |
| first divergent half cycle | 2 | 2 | unchanged |
| first divergent node | 13 `adh6` (latch) | **109 `n_109`** (cloud) | 48 of the 54 half-2 nodes gone |
| group node samples wrong (free) | 793 (5.1 % of residual) | **196 (1.5 %)** | **-597 (-75 %)** |
| group transitions wrong (forced) | 620 (33.0 % of 1878) | **571 (31.2 %)** | -49 |
| ASIC cells / area | 3300 / 4.957 mm² | **3149 / 4.773 mm²** | **-151 / -0.184 mm²** |
| xc7 FDRE / LUT / MUXF | 409 / 1337 / 118 | **409 / 1277 / 107** | 0 / -60 / -11 |

The forced delta is exactly the group's own delta (620 -> 571 = -49): in the forced rig
every transition is an independent reload of the golden record, and every consumer
latches *before* the sub-phase, so nothing outside the group can change in that rig.
The free-running delta is much larger because the bus state persists: -597 on the group
nodes, **-2266 on everything downstream**.

### 3.2 Attribution (same instruments, one knob at a time)

`out/l1_variants.csv` holds all of it; the four informative points:

| variant | free | forced | nodes | first | group errs |
|---|---|---|---|---|---|
| baseline | 15557 | 1878 (5.73 %) | 618 | 2 / `adh6` | 793 |
| `L1_HOLD=1` (synthesizable half only: no hold on a dynamic bus) | 15439 | 1878 (5.73 %) | 618 | 2 / `adh6` | 763 |
| `L1_BUS=1 L1_PRE=0` (re-evaluate only, no precharge step) | 14926 | 1861 (5.67 %) | 621 | 2 / `n_109` | 579 |
| `L1_BUS=1 L1_PRE=2` (precharge step gated by `v[cclk]`) | 12984 | 1861 (5.67 %) | 615 | 2 / `n_109` | 211 |
| **`L1_BUS=1 L1_PRE=1 L1_ITER=1` (shipped)** | **12694** | **1829 (5.58 %)** | **608** | **2 / `n_109`** | **196** |
| `L1_BUS=1 L1_PRE=1 L1_ITER=2` | 12694 | 1829 | 608 | 2 / `n_109` | 196 |
| `L1_BUS=1 L1_PRE=1` + `L1_HOLD=1` | 12694 | 1829 | 608 | 2 / `n_109` | 196 |

Readings: the sub-phase **converges in one round** (`L1_ITER=2` is identical — it is a
fixpoint, not a ripple), the unconditional precharge step is better than the
clock-gated one on both rulers (a precharged node *is* at VCC when nothing drives it;
`v[cclk]` is not a sufficient model of the device's history), and `L1_HOLD` is implied by
the sub-phase (identical numbers), which is what makes the area measurement in §4
legitimate.

### 3.3 Where the -2863 lands (free ruler, by name family)

| family | baseline errors | delta |
|---|---|---|
| unnamed internal nodes ("everything else", incl. `pclp*`/`pchp*` precharge pairs) | 11418 | **+1887** |
| IDB | 301 | +244 |
| PCL | 379 | +219 |
| SB | 238 | +173 |
| ADL | 174 | +128 |
| PCH | 107 | +92 |
| ALU operand bus | 262 | +68 |
| ADH | 80 | +52 |
| `#AB*`, ABH, ABL, AB pads | 866 + 460 + 406 + 866 | **0** |

So the win is *bus internals*, and the address output path is untouched: the AB pads are
**bit-identical before and after** (same 6 of 80 halves correct, same 7 first-wrong bits
`ab0..ab5,ab8` at half 7, same `$FFFF` from half 14). That confirms the previous
report's split: the pad divergence is a capture-phase defect of `ab8`/`#ABH`/`n_381`
plus its downstream, **not** L1 — this change neither fixes it nor breaks it.

### 3.4 Per-node counts for the group (free ruler, 80 half cycles)

| node | base | new | | node | base | new | | node | base | new | | node | base | new |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| adh0 | 3 | **0** | | adl0 | 38 | **13** | | idb0 | 29 | **4** | | sb0 | 0 | 0 |
| adh1 | 5 | 4 | | adl1 | 39 | **3** | | idb1 | 40 | **8** | | sb1 | 31 | **10** |
| adh2 | 4 | 4 | | adl2 | 30 | **2** | | idb2 | 37 | **7** | | sb2 | 36 | **8** |
| adh3 | 5 | 4 | | adl3 | 29 | **13** | | idb3 | 37 | **8** | | sb3 | 32 | **11** |
| adh4 | 4 | 4 | | adl4 | 31 | **13** | | idb4 | 41 | **6** | | sb4 | 41 | **7** |
| adh5 | 5 | 4 | | adl5 | 6 | **2** | | idb5 | 41 | **8** | | sb5 | 31 | **11** |
| adh6 | 49 | **4** | | adl6 | 1 | **0** | | idb6 | 35 | **7** | | sb6 | 34 | **8** |
| adh7 | 5 | 4 | | adl7 | 0 | 0 | | idb7 | 41 | **9** | | sb7 | 33 | **10** |
| **total** | 80 | **28** | | | 174 | **46** | | | 301 | **57** | | | 238 | **65** |

(group total 793 -> 196; `sb0` is the environment's, as always.) What is left is
concentrated in halves 6-12 and is *not* a stale-drive effect any more: it is a
whole-bus pattern in single halves (all 8 `adh` bits in halves 7 and 9), i.e. the
`0ADH*`/`0/ADL*` keeper fighting the precharge inside one sub-phase — a ratio effect
that a two-level (precharge, evaluate) model cannot order.

### 3.5 Regressions, stated plainly

57 nodes get worse by a total of **+151** samples (worst: `alua3` +7, `n_1345` +7,
`alua1`/`alua5`/`n_619`/`n_711` +6), while 172 nodes get better by **-3014**. No group
node regresses. Both rulers improve, which is the project gate; the per-node trade is
reported here rather than hidden.

---

## 4. Cost (yosys, docker `hpretl/iic-osic-tools:latest`, `~/TR10` mounted)

The sub-phase is a *schedule* property: it changes when the model writes 31 nodes, not
what the netlist is. The only part with hardware content is the hold branch it implies
(`d = en ? (~dn & up) : 1'b1`, because during the evaluate step the node's own level *is*
the precharge level) — `work/l1_synth_variant.py --bus` writes exactly that into
`work/synth_l1/l1/nl6502_synth_ff.v` (31 `assign d[]` lines; the "bus in the cone"
substitution it also tries rewired **0** `en`/`dn`/`up` terms, i.e. no group node
appears in the group's own cone, so nothing else can change).

| flow | baseline | L1 | delta |
|---|---|---|---|
| xc7 (`synth_xilinx`) | 409 FDRE / 1337 LUT / 118 MUXF | 409 / **1277** / **107** | **-60 LUT, -11 MUXF, 0 FDRE** |
| TR10 1 µm (`abc -liberty`) | 3300 cells / 4 956 985 µm² | **3149 cells / 4 773 191 µm²** | **-151 cells (-4.6 %), -0.184 mm² (-3.7 %)** |

So the L1 model does not cost area: it is a **saving**, and the saving is physical — a
dynamic bus has no hold, so the 31 feedback mux inputs disappear. Both baseline columns
reproduce the committed rulers exactly (409/1337/118 and 3300/4.957 mm²), which
validates the flow.

---

## 5. Gate

| condition | result |
|---|---|
| improves **both** rulers | yes: free -2863 (-18.4 %), forced -49 (5.73 -> 5.58 %) |
| off by default, baseline byte-identical | yes: `L1_BUS` default 0, md5 `6156f811…` unchanged in 4 checks |
| adds no slot outside the group | yes: 31 writes, all inside `gen/l1_group.csv`; 2 extra settles; nothing else written |
| fidelity bought must not cost cells/area | it does not: -151 cells, -0.184 mm², -60 LUT, -11 MUXF |
| does not disturb the previous verdict | AB pads bit-identical; the `ab8`/`#ABH` capture defect and the 5.73 % floor's other half are untouched |

**Verdict: shipped-worthy with switch `L1_BUS` (default `0`; the measured setting is
`L1_BUS=1 L1_PRE=1 L1_ITER=1`, and `L1_HOLD=1` is the synthesizable half).** The
remaining blocking item for the floor itself is *not* this change: 1829 forced
transitions still miss, 571 of them in this group, and they now need a third level
(ratio between the keeper and the precharge inside one sub-phase, §3.4) — that is L1
below the sub-phase granularity, i.e. continuous time, not a sub-phase schedule.

---

## 6. Can the current generator express it? Yes — and this is what it took

It fits `gen_seq.py` without touching the scheduler, the value representation or the
per-slot emit path:

* **scheduler**: unchanged (`SEQ_MODE=4`, 4 slots, 3 clock-chain flips, one commit per
  latch per half cycle). The sub-phase is appended *after* the schedule, so it cannot
  reorder a capture;
* **value representation**: unchanged (`reg [1724:0] v`, blocking assignments in
  topological order, `settle` task). The sub-phase is 2 extra `settle` calls and 62
  assignments — the same instructions the emitter already produces;
* **per-slot emit path**: unchanged (`emit_slot` writes the same `v[node] = d_k;`).
  The sub-phase is a new emitter (`emit_l1_subphase`) fed by a data file
  (`gen/l1_group.csv`), so the group is not a hard-coded list;
* the only two knobs that even touch an existing path are `L1_HOLD` (rewrites 31 lines
  of `emit_slot`) and the choice of where to append (end of the half cycle, before the
  output stage, so the pads see the evaluated bus).

What would have to change to go further (explicitly **not** done here, out of scope):

1. **consumers inside the same half cycle** — they commit in slots 0..3, i.e. *before*
   the sub-phase, so a consumer sees the bus one sub-phase stale. Fixing that means a
   second write for latches outside the group (a real second slot) or moving the group's
   commit before them — both violate "no slots outside the group" and both were
   measured as losses before (§3 of `ab_divergence_report.md`);
2. **`pcl`/`pch`** are precharged *through* a pass gate (no rail device), so they would
   need a two-hop charge model (the precharge of the source node), not a device assertion;
3. **the keeper/precharge ratio** (§3.4) needs a sub-sub-phase ordering inside the
   evaluate step, i.e. a level below the half cycle: that is L1 proper, and it is where
   the remaining 571 forced / 196 free group errors live.

---

## 7. Reproduce (exact commands)

```bash
cd ~/6503/work

# --- 1. the group, from the netlist (writes gen/l1_group.csv + out/l1_group.txt)
python3 gen_l1_group.py

# --- 2. the diagnostic (why a sub-phase, not a term)
python3 l1_oracle.py            # A@r 29925/32800 ; A@r+1 32798/32800

# --- 3. baseline byte identity with the switch off
SEQ_OUT=/tmp/v1.v python3 gen_seq.py && md5sum /tmp/v1.v gen/nl6502_seq.v
L1_BUS=0 SEQ_OUT=/tmp/v0.v python3 gen_seq.py && md5sum /tmp/v0.v gen/nl6502_seq.v

# --- 4. both rulers + node accounting, per variant (writes /tmp/l1_<tag>.json)
python3 l1_probe.py base                                    # 15557 / 1878 / 618 / 2-13
python3 l1_probe.py l1ship L1_BUS=1 L1_PRE=1 L1_ITER=1       # 12694 / 1829 / 608 / 2-109
python3 l1_probe.py l1hold L1_HOLD=1                         # 15439 / 1878 / 618 / 2-13
python3 l1_probe.py l1pre0 L1_BUS=1 L1_PRE=0                 # 14926 / 1861 / 621
python3 l1_probe.py l1pre2 L1_BUS=1 L1_PRE=2                 # 12984 / 1861 / 615

# --- 4b. the plain official commands on the shipped variant
L1_BUS=1 L1_PRE=1 L1_ITER=1 SEQ_OUT=/tmp/nl_l1.v python3 gen_seq.py
iverilog -g2012 -o /tmp/c.vvp -s tb gen/tb_cosim.v /tmp/nl_l1.v && vvp /tmp/c.vvp
iverilog -g2012 -o /tmp/f.vvp -s tb gen/tb_force.v /tmp/nl_l1.v && vvp /tmp/f.vvp +dump=out/m2.nodes
SEQ=/tmp/nl_l1.v python3 ab_probe.py

# --- 5. area (the synthesizable half of the change, and its baseline)
python3 l1_synth_variant.py --bus            # -> work/synth_l1/l1/nl6502_synth_ff.v
docker run --rm -v ~/6503:/work -v ~/TR10:/TR10 hpretl/iic-osic-tools:latest --skip \
  yosys -s /work/work/synth_l1/base/syn_xc7.ys
docker run --rm -v ~/6503:/work -v ~/TR10:/TR10 hpretl/iic-osic-tools:latest --skip \
  yosys -s /work/work/synth_l1/base/syn_asic.ys
docker run --rm -v ~/6503:/work -v ~/TR10:/TR10 hpretl/iic-osic-tools:latest --skip \
  yosys -s /work/work/synth_l1/l1/syn_xc7.ys
docker run --rm -v ~/6503:/work -v ~/TR10:/TR10 hpretl/iic-osic-tools:latest --skip \
  yosys -s /work/work/synth_l1/l1/syn_asic.ys
#   stats land in work/synth_l1/{base,l1}/stat_{xc7,asic,asic_area}.txt
```

Notes for whoever repeats this:
`gen/tb_force.v` rewrites the tracked `out/force_pair.csv` and `out/force_val.csv`;
`l1_probe.py` copies them to `/tmp/force_pair_<tag>.csv`, and the committed content was
restored with `git checkout -- out/force_pair.csv out/force_val.csv` afterwards.
`work/ab_probe.py` owns the untracked `out/ab_probe.{nd,txt}`; they are left holding the
baseline (committed-model) run.

Files added (untracked) by this work: `gen_l1_group.py`, `l1_probe.py`, `l1_oracle.py`,
`l1_synth_variant.py`, `gen/l1_group.csv`, `out/l1_group.txt`, `out/l1_variants.csv`,
`out/l1_bus_report.md`, `synth_l1/`. One tracked file is modified: `work/gen_seq.py`
(the switches). `work/gen/nl6502_seq.v` is unchanged.
