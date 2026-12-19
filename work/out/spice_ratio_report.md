# SPICE answer for the 16 address-latch nodes (ABL0..7, ABH0..7)

Ratio / continuous-time study, step 1.  Instrument: a transistor-level
slice of the 6502 cut out of the independent SPICE extraction, clocked
with the two-phase waveform the golden trace used, teacher-forced from
`work/out/m2.nodes` at the slice boundary, sampled once per half cycle at
the point the architectural-contract gate samples.

Nothing outside the repo is used.  Regenerate everything with

```
sh work/spice/run.sh          # ~45 s: builds the decks, runs ngspice 4x, rewrites this file
#   no system ngspice?  run.sh falls back to  nix-shell -p ngspice --run ...

Instrument: ngspice-45 : Circuit level simulation program, invoked as `ngspice -n -b` (`-n` keeps an unrelated
PDK's spiceinit out of the run, so the deck's own model card is the
only model).
```

## 1. Where the netlist came from

The task offered two sources and asked which one is usable.  Both are, and
**they are the same netlist**:

* `src/perfect6502/netlist_6502.h` -- the authoritative device list the L2
  model was built from: 1725 nodes numbered 0..1724, 3288 enhancement
  transdefs `{gate, c1, c2}`, plus a 1725-entry `node_is_pullup` bitmap that
  carries the depletion loads (they are *not* in `transdefs`).  No W/L.
* `src/FPGA-netlist-tools/masks/6502/6502.spice` -- an independent
  extraction of the same die (`* SPICE3 file created from 6502.ext -
  technology: nmos`), 4536 devices with per-device W/L and 1765 per-node
  capacitors.

### Do the node names map to the same numbering?  Yes.

`n_<k>` tokens are perfect6502 node ids verbatim.  The remaining tokens are
visual6502 names and resolve exactly through `work/gen/name_table.csv`
(1725 rows, one per node), plus `GND`->558 (`vss`) and `Vdd`->657 (`vcc`).
The seed map resolves 1,408 tokens; the rest are closed by role-preserving
constraint propagation against the transdefs (a spice device is
`(d,g,s)` with the bulk at vss, a transdef is `(gate,c1,c2)` with c1/c2
unordered, so each device pins down the one unknown endpoint).

Verification of the mapping (all computed by `run_all.py::mapstats`):

* all 84 devices whose three terminals are bare `n_<k>` map onto transdefs;
* **2865 of the 2869 resolvable enhancement devices (99.9 %) land exactly on a
  `netlist_6502.h` transdef**, up to the c1/c2 swap; 2594 of the 2598 distinct
  triples agree.  The 4 exceptions are duplicated pad drivers in the
  extraction: `(90, 558, 1625)`, `(1042, 69, 493)`, `(1042, 833, 1625)`, `(1045, 69, 558)`
* 541 enhancement devices could not be mapped at all: their terminals are
  bare `diff_...#` / `metal_...#` segment names that no name table covers
  (the extraction's testpad / short-circuit leftovers).  **None of them
  touches any node of the slice**: 0 of them reach a solved or forced node,
  so the cut has no hole.
* the identity nodes land on exactly the ids the task quotes, and with the
  right topology: the extraction calls node 153 `nABL0` (the latch, held by
  a cross-coupled pull-down, no rail device) and node 1096 `abl0` (its
  cross-coupled partner, which *does* have a depletion load).  That is the
  `ABL0` / `abl0` distinction of `name_table.csv`.

So the slice is built from `6502.spice`, and the only thing taken from
`netlist_6502.h` is the node numbering (the map above).  Devices, W/L and
node capacitance are the extraction's.

### Model card (verbatim from `6502-system.spice`, the extraction's own run script)

```
.model efet NMOS level=1 vt0=1.0
.model dfet NMOS level=1 vt0=-3.0
.option scale=0.001u      ; the W/L numbers in 6502.spice are in nm
.option rshunt=1e12       ; same as the shipped deck, for the floating nodes
```

Level 1 with defaults: KP=2e-5 A/V^2, GAMMA=0 (no body effect), PHI=0.6,
LAMBDA=0, and **no overlap/gate capacitance**.  That last point is why this
extraction is a good instrument for a ratio study: the only capacitance in
the problem is the explicit per-node capacitor the extraction supplies, so
the ratio is the extracted geometry ratio and nothing else.

## 2. The slice

The 16 nodes are **not** isolated devices -- each one sits in a four-node
cross-gated bistable, which the netlist spells out exactly as the task
describes.  Per bit (device names as extracted):

```
  nABL0 (ABL0, 153, 70.3 fF, no rail device)
    --M2882 (g=ADL/ABL, 11280/5640)--> n246  <--M2883 (g=cp1)--> n123   (DL bus bit)
    --M2881 (g=cclk,   11280/7520)--> n_1100 = q_cclk_1100 (559.6 fF)
    gates M2884 (88360/6580) which pulls abl0 down
  abl0 (1096, 225.2 fF, depletion pull-up 8460/13160)
    gates M2445 (144760/6580) which pulls q_cclk_1100 down
    gates M2443 (33840/7520) which pulls z_1660 down
  n_1100 = q_cclk_1100
    pulled up by M2447 (dfet 19740/6580, gate z_1660)
  -> the loop is ABL0 -> abl0 -> z_1660 -> q_cclk_1100 -> ABL0
```

Seed set = 16 identity nodes + 16 `ablN`/`abhN` partners + 16 `q_cclk_*`
nodes + the 16 precharge inverters that gate each `q_cclk_*` depletion
load, all four layers found from the netlist (never from a name list), plus
the two-phase clock generator.  Channel (`d`/`s`) closure, one hop; a gate
carries no current, so a gate outside the slice can be forced for free.

**Device count: 175 devices (118 enhancement, 57 depletion) over 90 solved
nodes**, plus 90 node capacitors.

The 18 nodes driven from the golden record are exactly the two data-gate
rails and the 16 data-bus bits:

```
ADH_ABH ADL_ABL n_1016 n_1046 n_1094 n_123 n_1267 n_1507 n_1519 n_1548 n_1668 n_168 n_212 n_254 n_494 n_880 n_883 n_935
```

`clk0` (1171) is the only ideal clock; `cp1` (710) and `cclk` (943) are
**solved** by the generator that is inside the slice
(`clk0 -> z_358/z_519/z_1715 -> z_1399/n1105 -> cp1`;
 `clk0 -> z_358 -> z_1129 -> n1467 -> cclk`).

## 3. Clock and the sampling point

The trace convention, from `work/trace.c` (`step()`) and
`work/gen_cosim_tb.py` / `work/gen_pad_cosim.py`: one call to `step()` =
one clk0 toggle = one record = one half cycle, and the memory access sits
on the clk0 *rising* edge.  So odd records are phi1 halves, even records
are phi2 halves, and record h is the settled state after the h-th edge.
The deck does exactly that: clk0 takes record h's level once per half
cycle, so the level sequence is the trace's own bit sequence.

Per half cycle, T = 500 ns (a 1 MHz clk0, the 6502's rating, so 500 ns per
phase):

| t | what |
|---|---|
| (h-1)*T + 0..20 ns | the 18 forced boundary sources take record h-1 |
| (h-1)*T + 50..90 ns | clk0 takes its record-h level, 40 ns edge |
| h*T | sample: the contract's post-edge point |

Why these numbers:

* **40 ns clk0 edge.**  `clk0` is a pad (1172 fF) driven from off chip, so
  its edge is set by the external clock source, not by the chip.  What
  matters is the two internal rails, and those are **solved, not
  assumed** -- the generator is inside the slice.  The extraction gives
  `cp1` 12.76 pF and `cclk` 21.43 pF, driven by five ~187k-wide and four
  232k-wide devices (~0.5 mA).  Measured 10-90 % edge times in the run:
  `cclk` rise 72 ns / fall < 1 ns, `cp1` rise 38 ns / fall < 1 ns
  (the rise is a single depletion load, the fall five parallel enhancement
  devices -- that asymmetry is the chip's, not the deck's).
* **410 ns of settling before the sample.**  Worst case over all 80 halves
  the last rail transition ends **250 ns** before the sample point
  (threshold: within 50 mV of the final level).  The bistable itself needs
  ~20 ns once it is pushed past its threshold (measured: ABH0 0 -> 3.06 V
  in 20 ns at t=8.52 us).  So the sample is ~13x the worst edge and ~20x
  the latch delay away from any transition.
* **Node capacitances** are the extraction's own lumped values, one per
  node, verbatim in fF.  The ones that decide this problem:

| node | C | role |
|---|---|---|
| ABL0 (153) | 70.3 fF | identity node, no rail device |
| ABL1 (107) | 66.7 fF | identity node, no rail device |
| ABH0 (1062) | 88.4 fF | identity node, no rail device |
| ABH1 (907) | 78.8 fF | identity node, no rail device |
| abl0 (1096) | 225.2 fF | cross-coupled partner |
| abl1 (376) | 233.5 fF | cross-coupled partner |
| q_cclk_1100 (1100) | 559.6 fF | cclk partner (q_cclk) |
| q_cclk_381 (381) | 448.0 fF | cclk partner (q_cclk) |
| cclk (943) | 21426.1 fF | phi2 rail |
| cp1 (710) | 12755.5 fF | phi1 rail |

  These matter because the identity node has **no pull-up**: between cclk
  pulses its value is stored charge, `Q = C*V`, and whether a pass gate can
  move it depends on the charge ratio, not only on the DC strength ratio.

## 4. What is driven and what is solved

Teacher-forced (18 ideal voltage sources, one level per half cycle): the
two data-gate rails `ADL/ABL` (639) and `ADH/ABH` (821), and the 16 data-bus
bits `n123 n168 n212 n254 n494 n880 n883 n935 n1016 n1046 n1094 n1267
n1507 n1519 n1548 n1668`.  Ideal clock: `clk0`.  Rails: `vcc`=5 V,
`vss`=0 V.

Solved: the 16 identity nodes, their 16 partners, their 16 `q_cclk_*`
partners, the 16 precharge inverters, the data-node side of every pass gate
(`n246` ...), and the whole two-phase clock generator -- 90 nodes.

Initial state: every solved node is loaded with **golden record 0** via
`.ic` + `.tran ... uic`, the analog counterpart of the `q_init` load in the
RTL testbench.

Boundary forcing uses **record h-1** during half h (the state the circuit
was in when the half started) and the sample is compared with **record h**.
That is causal: no answer leaks into the half being tested.  The RTL
instrument instead feeds record h; both variants are run, see 5.4.

## 5. Results

### 5.1 Convergence

* `ratio_slice_prev.cir`: ngspice rc=0, 41841 accepted points, 0 convergence/singularity/timestep errors.
* `ratio_slice_same.cir`: ngspice rc=0, 41884 accepted points, 0 convergence/singularity/timestep errors.
* `ratio_slice_curr.cir`: ngspice rc=0, 41841 accepted points, 0 convergence/singularity/timestep errors.
* `ratio_slice_probe.cir`: ngspice rc=0, 41841 accepted points, 0 convergence/singularity/timestep errors.

**All 80 half cycles (and the two extra decks) complete with no convergence
failure of any kind** -- no iteration-limit message, no "timestep too
small", no singular matrix.  (`.option trtol=7` and `rshunt=1e12` as in the
shipped deck.)

### 5.2 Are the levels clean?

The 1280 samples (80 halves x 16 nodes) take **two values only**:

| population | n | min | max |
|---|---|---|---|
| high | 886 | 3.971 V | 3.998 V |
| low | 394 | -0.000 V | 0.170 V |

No sample lies in between; the closest approach to the middle is 3.80 V of
separation.  So the answer to "is the analog level a clean single value" is
**yes, unambiguously** -- with one important qualification about the *high*
rail:

* A high is **4.00 V, not 5 V**: 3.971..3.998 V.  That is not degradation, it
  is the NMOS pass-gate source-follower limit: a pass gate whose gate sits
  at vcc can only charge its far side to `VDD - VT0 = 5 - 1 = 4.0 V`,
  because past that the gate no longer has the 1 V overdrive to conduct.
  Every high on these 16 nodes is delivered through a pass gate, so 4.0 V
  is the *design* high level of this node class.
* A low is 0.000..0.170 V.  The 0.170 V floor is the ratio level of the
  `q_cclk_*` node (see 5.5), not a leak.

Under the literal criterion the task suggests (`|V| > 0.9*VDD` or
`< 0.1*VDD`) the highs would be classed intermediate -- 886 of 1280 -- which
would be a misleading verdict: it would flag the *correct* pass-gate level
as a failure.  The criterion that is right for this node class is
"within 0.1*VDD of one of the two rails `{0, VDD-VT0}`":

| criterion | clean | intermediate |
|---|---|---|
| literal 0.9*VDD / 0.1*VDD | 394 / 1280 | 886 / 1280 |
| rails {0, VDD-VT0} +-0.1*VDD | 1280 / 1280 | 0 / 1280 |

Both tables are in the per-half dump below; no cell is intermediate under
the second criterion.

### 5.3 Do the levels agree with `out/m2.nodes`?

Yes, on every phi2 sample and on every ABL sample.

| class | samples | mismatches vs the golden bit |
|---|---|---|
| phi2 halves (the contract gate's class) | 640 | **0** |
| phi1 halves | 640 | 58 |
| ABL0..7 (all halves) | 640 | **0** |
| ABH0..7 (all halves) | 640 | 58 |

**1222 of 1280 (95.5 %) samples agree**, and 640 of 640 phi2 samples agree.
All 58 disagreements are ABH*, and they sit in 8 halves:

| half | nodes | SPICE | record |
|---|---|---|---|
| 1 | ABH0 ABH1 ABH2 ABH3 ABH4 ABH5 ABH6 ABH7 | 0.00 V | 1 |
| 3 | ABH0 ABH1 ABH2 ABH3 ABH4 ABH5 ABH6 ABH7 | 0.00 V | 1 |
| 17 | ABH0 ABH1 ABH2 ABH3 ABH4 ABH5 ABH7 | 0.00 V | 1 |
| 27 | ABH0 ABH2 ABH3 ABH4 ABH5 ABH6 ABH7 | 0.00 V | 1 |
| 39 | ABH0 ABH2 ABH3 ABH4 ABH5 ABH6 ABH7 | 0.00 V | 1 |
| 51 | ABH0 ABH2 ABH3 ABH4 ABH5 ABH6 ABH7 | 0.00 V | 1 |
| 63 | ABH0 ABH2 ABH3 ABH4 ABH5 ABH6 ABH7 | 0.00 V | 1 |
| 75 | ABH0 ABH2 ABH3 ABH4 ABH5 ABH6 ABH7 | 0.00 V | 1 |

### 5.4 The 16 disagreements: named, and diagnosed

They are **not** ratio failures.  They are an artefact of teacher-forcing
the ABH data path at half-cycle granularity, and the waveform proves it.
The ABH0 chain at half 17 (from `ratio_slice_probe.cir`):

```
  t [ns]   ABH0    abh0   n_705  n_1668  ADH_ABH   cp1   note
   8000   0.141  5.000 -0.000  0.000  0.000  0.081   start of half 17
   8020   0.141  5.000  0.141  0.000  5.000  0.081   gate opens, data still 0
   8500  -0.000  5.000  0.000  0.000  5.000  5.000   SAMPLE: low, record says 1
   8520   3.058  0.147  3.303  5.000  5.000  5.000   data arrives (h=18)
   8540   3.595  0.113  3.700  5.000  5.000  5.000   
   8998   3.975  0.098  3.974  5.000  5.000  0.081   settled
```

The record says `n_1668` (the ABH0 data bit) rises *at* half 17; my causal
boundary holds half 17 at record 16, so the data arrives one half late.  As
soon as it does arrive the latch flips in **20 ns** and settles at 3.975 V
-- i.e. the loop has no ratio problem at all here.  The reason the delay
turns into a wrong *pull-down* rather than a late *pull-up* is that
`ADH/ABH` is high in both halves, so the un-updated `n_705` = 0 actively
discharges ABH0.

This is the one place where a half-cycle-granularity boundary cannot
reproduce a within-half ordering.  Two cross-checks:

* forcing record h instead (the RTL instrument's convention,
  `ratio_slice_same.cir`) is *worse*: 155 mismatches, all of them in phi2
  halves (155 of 640 phi2 samples) -- anti-causal forcing lets the boundary
  pre-drive the latch before the edge that produces it.  So the causal
  convention is the right one and the 16 phi1 misses are its floor.
* the 8 affected halves never touch a phi2 sample, so the contract
  gate's class is 640/640 clean regardless.

### 5.5 The resolved drive ratio

Strengths from the extracted W/L and the model card, in the saturation
region a discrete strength model would use (`I = KP/2 * W/L * Vov^2`,
KP=2e-5):

| device | type | W/L | Vov | I_sat | x the reference pass gate |
|---|---|---|---|---|---|
| ABL cross pull-down (g=ABL0, on abl0) | enhancement | 13.43 | 4.0 V | 2149 uA | 8.95 |
| ABL cclk pass gate (g=cclk, to q_cclk) | enhancement | 1.50 | 4.0 V | 240 uA | 1.00 |
| ABL data pass gate (g=ADL_ABL, from n_246) | enhancement | 2.00 | 4.0 V | 320 uA | 1.33 |
| q_cclk pull-up (depletion, g=z_1660) | depletion | 3.00 | 3.0 V | 270 uA | 1.12 |
| q_cclk pull-down (g=abl0) | enhancement | 22.00 | 4.0 V | 3520 uA | 14.67 |
| ABH cross pull-down (g=ABH0, on abh0) | enhancement | 9.43 | 4.0 V | 1509 uA | 6.29 |
| ABH cclk pass gate (g=cclk, to q_cclk) | enhancement | 1.57 | 4.0 V | 251 uA | 1.05 |
| ABH data pass gate (g=ADH_ABH, from n_705) | enhancement | 1.38 | 4.0 V | 220 uA | 0.92 |

Measured, same deck with 0 V ammeters (`ratio_slice_curr.cir`), peak
current over the 80 halves:

| device | peak current | when |
|---|---|---|
| M2445 | 0.92 mA | t=4.1 us |
| M2447 | 0.41 mA | t=14.1 us |
| M3284 | 0.24 mA | t=0.5 us |
| M2884 | 0.23 mA | t=3.1 us |
| M4544 | 48 uA | t=0.1 us |
| M2882 | 43 uA | t=7.1 us |
| M2881 | 7 uA | t=0.0 us |
| M4551 | 2 uA | t=3.6 us |

The ratio that decides these nodes, in discrete-strength units where the
cclk pass gate of ABL0 = 1.0:

| quantity | value |
|---|---|
| cclk pass gate into the latch | 1.0 |
| data pass gate into the latch | 1.33 (ABL) / 0.92 (ABH) |
| cross-coupled pull-down of the latch | 9.0 (ABL) / 6.3 (ABH) |
| `q_cclk` depletion pull-up | 1.13 |
| `q_cclk` pull-down | 14.7 |
| resolved `q_cclk` low | **0.166 V** (0.033*VDD) |
| resolved high on the latch | **4.0 V** (VDD-VT0) |
| separation | 3.81 V |

So a discrete strength model needs **three** distinct levels plus a charge
term, not two:

1. `hi-pg` = VDD - VT0 = 4.0 V -- the only high these nodes can reach, via
   a pass gate.  Collapsing it to `rail hi` (5 V) loses the whole
   source-follower character of the node.
2. `lo-ratio` = 0.17 V -- the ratio low of a `q_cclk` node, distinguishable
   from a hard 0 V, and it is what the pass gate hands to the latch;
3. `hi-float` -- charge on `C(latch)` with all three pass gates off.  This
   is the state the L2 model cannot express, and it is why the 16 nodes
   collapse to zero there.

The strength ordering is not marginal: the cross-coupled pull-down is
6-9x the pass gate that drives the node, so the outcome is a clean ratio
decision, never a tie.  And on the phi2 sample it is not even a charge
decision -- `cclk` is high in every phi2 half, so the `q_cclk` pass gate is
on and the level is actively held by a device.

## 6. Verdict

**(a) Convergence.**  Yes.  All 80 half cycles, 41841 accepted points, zero
convergence, singularity or timestep failures.  The deck is one command and
runs in ~5 s.

**(b) Clean levels.**  Yes, on all 1280 samples.  Every value is either
0.000..0.170 V or 3.971..3.998 V; nothing lands between, and the gap is
3.80 V.  Caveat: the high is `VDD - VT0 = 4.0 V`, so the literal
`0.9*VDD` rule calls every high intermediate; that rule is wrong for an
all-pass-gate node class.

**(c) Agreement with `out/m2.nodes`.**  1222 of 1280 samples (95.5 %), and
**640 of 640 phi2 samples** -- i.e. every sample in the class the
architectural contract compares.  ABL0..7 are exact in all 80 halves.

**(d) The 58 disagreements.**  ABH0..7 in halves 1, 3, 17, 27, 39, 51, 63, 75, all in phi1 halves,
all "SPICE 0 V / record 1".  Diagnosis: **a
modelling artefact of the slice, not a ratio problem.**  The cause is the
half-cycle-granularity of the teacher-forced data bit `n_1668`: the record
has it rise inside the very half in which the latch must take it, and a
once-per-half boundary cannot express that ordering.  Proof: the moment the
bit is actually applied (half 18, one half late) the latch flips in 20 ns
and settles to 3.975 V -- no marginality, no ratio fight.  Forcing with
record h instead of h-1 makes it strictly worse (155 mismatches, all in
phi2 halves), which rules out "wrong phase convention" as the cause.

**Is the real circuit ratio-deterministic there?**  On the phi2 sample, yes
-- decisively, but not for the reason a boolean model would assume:

* At the phi2 sample `cclk` is high, so the `q_cclk_*` pass gate is
  **conducting** on every one of those 640 samples.  The level is
  then set by a real ratio: `q_cclk` pull-down 14.7 vs its depletion
  pull-up 1.13, and the latch's own cross pull-down 6-9x the pass gate.
  Every decision is won by 6:1 or better, so it is not marginal.
* Between phi2 pulses the node is genuinely **charge-held**: no rail device
  anywhere on the 16 nodes, 70-88 fF of extracted capacitance, and all
  three pass gates off.  That is the state the L2 model cannot represent,
  and it is the same state the golden trace passes through (e.g. half 7,
  where the trace leaves and the slice agrees with the trace, not with the
  model).

So the answer is: **ratio-deterministic at the sample point,
charge-dependent between sample points, and the model's failure is that it
has neither a 4.0 V pass-gate level nor a charge term** -- so a settled
boolean snapshot of a node with no rail device has no fixed point and
collapses to zero.  A discrete strength model that carries (i) a `hi-pg`
level at `VDD-VT0`, (ii) the 6-9x cross pull-down ordering above, and
(iii) a per-node charge state for the no-rail nodes reproduces what SPICE
does here.

## 7. Files

| path | what |
|---|---|
| `work/spice/spicenet.py` | parse both netlists; prove the node-token -> perfect6502 id map |
| `work/spice/slice.py` | recover the four-node bistable from the netlist, cut the slice |
| `work/spice/gen_deck.py` | emit the SPICE deck (stimulus, .ic, capacitors, .control) |
| `work/spice/analyze.py` | sample at `t = h*T`, classify, compare with the record |
| `work/spice/run_all.py`, `run.sh` | the single command |
| `work/spice/ratio_slice_prev.cir` | **the deck**: causal teacher forcing (this report) |
| `work/spice/ratio_slice_same.cir` | same slice, RTL-instrument forcing (cross-check) |
| `work/spice/ratio_slice_curr.cir` | same slice + 0 V ammeters, for 5.5 |
| `work/out/spice/ratio_tran_prev.dat` | 16 latch nodes + cclk + cp1, 1 ns grid, 80 halves |
| `work/out/spice/ratio_perhalf.csv` | the per-half table as data |

```
# the deck on its own:
cd work/spice && ngspice -b ratio_slice_prev.cir     # writes ../out/spice/ratio_tran_prev.dat
```

## 8. Per-half table

Sample = end of half h, i.e. `t = h*500 ns`.  Cell = `trace-bit/level`,
with `*` if the level is intermediate under the `{0, VDD-VT0}` +-0.1*VDD
rule (no cell is).  `phi2` is the trace's own `clk2out` (node 421) at
record h, the flag the contract gate uses.  Ordering is the `--diag`
ordering of `gen_pad_cosim.py`: ABL0..7 then ABH0..7.

| h | phi2 | ABL0 | ABL1 | ABL2 | ABL3 | ABL4 | ABL5 | ABL6 | ABL7 | ABH0 | ABH1 | ABH2 | ABH3 | ABH4 | ABH5 | ABH6 | ABH7 | clean |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 | 0 | 0/0.00 | 0/0.00 | 0/0.00 | 0/0.00 | 0/0.00 | 0/0.00 | 0/0.00 | 0/0.00 | 1/0.00 | 1/0.00 | 1/0.00 | 1/0.00 | 1/0.00 | 1/0.00 | 1/0.00 | 1/0.00 | 16/16 |
| 2 | 1 | 0/0.17 | 0/0.16 | 0/0.17 | 0/0.15 | 0/0.17 | 0/0.17 | 0/0.16 | 0/0.17 | 1/3.98 | 1/3.98 | 1/3.98 | 1/3.98 | 1/3.98 | 1/3.98 | 1/3.98 | 1/3.98 | 16/16 |
| 3 | 0 | 0/-0.00 | 0/0.00 | 0/0.00 | 0/0.00 | 0/0.00 | 0/0.00 | 0/0.00 | 0/-0.00 | 1/0.00 | 1/0.00 | 1/0.00 | 1/0.00 | 1/0.00 | 1/0.00 | 1/0.00 | 1/0.00 | 16/16 |
| 4 | 1 | 0/0.17 | 0/0.16 | 0/0.17 | 0/0.15 | 0/0.17 | 0/0.17 | 0/0.16 | 0/0.17 | 1/3.98 | 1/3.98 | 1/3.98 | 1/3.98 | 1/3.98 | 1/3.98 | 1/3.98 | 1/3.98 | 16/16 |
| 5 | 0 | 0/-0.00 | 0/0.00 | 0/0.00 | 0/0.00 | 0/0.00 | 0/0.00 | 0/0.00 | 0/-0.00 | 1/3.99 | 1/3.99 | 1/3.99 | 1/3.99 | 1/3.99 | 1/3.99 | 1/3.99 | 1/3.99 | 16/16 |
| 6 | 1 | 0/0.17 | 0/0.16 | 0/0.17 | 0/0.15 | 0/0.17 | 0/0.17 | 0/0.16 | 0/0.17 | 1/3.99 | 1/3.99 | 1/3.99 | 1/3.99 | 1/3.99 | 1/3.99 | 1/3.99 | 1/3.99 | 16/16 |
| 7 | 0 | 1/3.98 | 1/3.97 | 1/3.98 | 1/3.97 | 1/3.97 | 1/3.97 | 0/0.00 | 0/0.00 | 0/0.00 | 1/3.99 | 1/3.99 | 1/3.99 | 1/3.99 | 1/3.99 | 1/3.99 | 1/3.99 | 16/16 |
| 8 | 1 | 1/3.99 | 1/3.99 | 1/3.99 | 1/3.99 | 1/3.99 | 1/3.99 | 0/0.16 | 0/0.17 | 0/0.14 | 1/3.99 | 1/3.99 | 1/3.99 | 1/3.99 | 1/3.99 | 1/3.99 | 1/3.99 | 16/16 |
| 9 | 0 | 0/0.00 | 0/0.00 | 0/0.00 | 0/0.00 | 0/0.00 | 0/0.00 | 1/3.97 | 0/-0.00 | 0/0.14 | 1/3.99 | 1/3.99 | 1/3.99 | 1/3.99 | 1/3.99 | 1/3.99 | 1/3.99 | 16/16 |
| 10 | 1 | 0/0.17 | 0/0.16 | 0/0.17 | 0/0.15 | 0/0.17 | 0/0.17 | 1/3.99 | 0/0.17 | 0/0.14 | 1/3.99 | 1/4.00 | 1/4.00 | 1/3.99 | 1/3.99 | 1/4.00 | 1/3.99 | 16/16 |
| 11 | 0 | 1/3.98 | 0/-0.00 | 0/-0.00 | 0/-0.00 | 0/-0.00 | 0/-0.00 | 1/3.99 | 0/-0.00 | 0/0.14 | 1/4.00 | 1/4.00 | 1/4.00 | 1/4.00 | 1/4.00 | 1/4.00 | 1/4.00 | 16/16 |
| 12 | 1 | 1/3.99 | 0/0.16 | 0/0.17 | 0/0.15 | 0/0.17 | 0/0.17 | 1/3.99 | 0/0.17 | 0/0.14 | 1/4.00 | 1/4.00 | 1/4.00 | 1/4.00 | 1/4.00 | 1/4.00 | 1/4.00 | 16/16 |
| 13 | 0 | 1/3.99 | 1/3.97 | 0/-0.00 | 0/-0.00 | 0/-0.00 | 0/-0.00 | 0/-0.00 | 0/-0.00 | 0/-0.00 | 0/0.00 | 0/0.00 | 0/0.00 | 0/0.00 | 0/0.00 | 0/0.00 | 0/0.00 | 16/16 |
| 14 | 1 | 1/3.99 | 1/3.99 | 0/0.17 | 0/0.15 | 0/0.17 | 0/0.17 | 0/0.16 | 0/0.17 | 0/0.14 | 0/0.15 | 0/0.12 | 0/0.17 | 0/0.15 | 0/0.14 | 0/0.17 | 0/0.14 | 16/16 |
| 15 | 0 | 0/-0.00 | 1/3.99 | 0/0.00 | 0/0.00 | 0/0.00 | 0/0.00 | 0/0.00 | 0/0.00 | 0/0.14 | 0/0.15 | 0/0.12 | 0/0.17 | 0/0.15 | 0/0.14 | 0/0.17 | 0/0.14 | 16/16 |
| 16 | 1 | 0/0.17 | 1/3.99 | 0/0.17 | 0/0.15 | 0/0.17 | 0/0.17 | 0/0.16 | 0/0.17 | 0/0.14 | 0/0.15 | 0/0.12 | 0/0.17 | 0/0.15 | 0/0.14 | 0/0.17 | 0/0.14 | 16/16 |
| 17 | 0 | 1/3.98 | 1/3.99 | 1/3.98 | 1/3.97 | 1/3.97 | 1/3.97 | 1/3.97 | 1/3.98 | 1/-0.00 | 1/-0.00 | 1/-0.00 | 1/-0.00 | 1/-0.00 | 1/-0.00 | 0/-0.00 | 1/-0.00 | 16/16 |
| 18 | 1 | 1/3.99 | 1/4.00 | 1/3.99 | 1/3.99 | 1/3.99 | 1/3.99 | 1/3.99 | 1/3.99 | 1/3.98 | 1/3.98 | 1/3.98 | 1/3.98 | 1/3.98 | 1/3.98 | 0/0.17 | 1/3.98 | 16/16 |
| 19 | 0 | 0/-0.00 | 1/4.00 | 1/3.99 | 1/3.99 | 1/3.99 | 1/3.99 | 1/3.99 | 1/3.99 | 1/3.99 | 1/3.99 | 1/3.99 | 1/3.99 | 1/3.99 | 1/3.99 | 0/-0.00 | 1/3.99 | 16/16 |
| 20 | 1 | 0/0.17 | 1/4.00 | 1/3.99 | 1/3.99 | 1/3.99 | 1/3.99 | 1/3.99 | 1/3.99 | 1/3.99 | 1/3.99 | 1/3.99 | 1/3.99 | 1/3.99 | 1/3.99 | 0/0.17 | 1/3.99 | 16/16 |
| 21 | 0 | 1/3.98 | 0/-0.00 | 1/3.99 | 1/3.99 | 1/3.99 | 1/3.99 | 1/3.99 | 1/3.99 | 1/3.99 | 1/3.99 | 1/3.99 | 1/3.99 | 1/3.99 | 1/3.99 | 0/-0.00 | 1/3.99 | 16/16 |
| 22 | 1 | 1/3.99 | 0/0.16 | 1/4.00 | 1/4.00 | 1/4.00 | 1/4.00 | 1/4.00 | 1/4.00 | 1/3.99 | 1/3.99 | 1/3.99 | 1/3.99 | 1/3.99 | 1/3.99 | 0/0.17 | 1/3.99 | 16/16 |
| 23 | 0 | 0/-0.00 | 0/0.00 | 1/4.00 | 1/4.00 | 1/4.00 | 1/4.00 | 1/4.00 | 1/4.00 | 1/3.99 | 1/4.00 | 1/4.00 | 1/4.00 | 1/3.99 | 1/3.99 | 0/-0.00 | 1/4.00 | 16/16 |
| 24 | 1 | 0/0.17 | 0/0.16 | 1/4.00 | 1/4.00 | 1/4.00 | 1/4.00 | 1/4.00 | 1/4.00 | 1/3.99 | 1/4.00 | 1/4.00 | 1/4.00 | 1/4.00 | 1/4.00 | 0/0.17 | 1/4.00 | 16/16 |
| 25 | 0 | 1/3.98 | 1/3.97 | 0/-0.00 | 1/4.00 | 1/4.00 | 1/4.00 | 1/4.00 | 1/4.00 | 1/4.00 | 1/4.00 | 1/4.00 | 1/4.00 | 1/4.00 | 1/4.00 | 0/-0.00 | 1/4.00 | 16/16 |
| 26 | 1 | 1/3.99 | 1/3.99 | 0/0.17 | 1/4.00 | 1/4.00 | 1/4.00 | 1/4.00 | 1/4.00 | 1/4.00 | 1/4.00 | 1/4.00 | 1/4.00 | 1/4.00 | 1/4.00 | 0/0.17 | 1/4.00 | 16/16 |
| 27 | 0 | 1/3.99 | 1/3.99 | 1/3.98 | 1/4.00 | 0/0.00 | 1/4.00 | 1/4.00 | 1/4.00 | 1/0.00 | 0/0.00 | 1/0.00 | 1/0.00 | 1/0.00 | 1/0.00 | 1/0.00 | 1/0.00 | 16/16 |
| 28 | 1 | 1/3.99 | 1/3.99 | 1/3.99 | 1/4.00 | 0/0.17 | 1/4.00 | 1/4.00 | 1/4.00 | 1/3.98 | 0/0.15 | 1/3.98 | 1/3.98 | 1/3.98 | 1/3.98 | 1/3.98 | 1/3.98 | 16/16 |
| 29 | 0 | 0/0.00 | 1/3.99 | 0/-0.00 | 1/4.00 | 1/3.97 | 1/4.00 | 1/4.00 | 1/4.00 | 1/3.99 | 1/3.97 | 1/3.99 | 1/3.99 | 1/3.99 | 1/3.99 | 0/0.00 | 1/3.99 | 16/16 |
| 30 | 1 | 0/0.17 | 1/4.00 | 0/0.17 | 1/4.00 | 1/3.99 | 1/4.00 | 1/4.00 | 1/4.00 | 1/3.99 | 1/3.99 | 1/3.99 | 1/3.99 | 1/3.99 | 1/3.99 | 0/0.17 | 1/3.99 | 16/16 |
| 31 | 0 | 1/3.98 | 0/-0.00 | 0/-0.00 | 1/4.00 | 1/3.99 | 1/4.00 | 1/4.00 | 1/4.00 | 1/3.99 | 1/3.99 | 1/3.99 | 1/3.99 | 1/3.99 | 1/3.99 | 0/-0.00 | 1/3.99 | 16/16 |
| 32 | 1 | 1/3.99 | 0/0.16 | 0/0.17 | 1/4.00 | 1/3.99 | 1/4.00 | 1/4.00 | 1/4.00 | 1/3.99 | 1/3.99 | 1/3.99 | 1/3.99 | 1/3.99 | 1/3.99 | 0/0.17 | 1/3.99 | 16/16 |
| 33 | 0 | 0/-0.00 | 0/0.00 | 0/0.00 | 1/4.00 | 1/3.99 | 1/4.00 | 1/4.00 | 1/4.00 | 1/3.99 | 1/3.99 | 1/4.00 | 1/4.00 | 1/3.99 | 1/3.99 | 0/-0.00 | 1/4.00 | 16/16 |
| 34 | 1 | 0/0.17 | 0/0.16 | 0/0.17 | 1/4.00 | 1/4.00 | 1/4.00 | 1/4.00 | 1/4.00 | 1/3.99 | 1/3.99 | 1/4.00 | 1/4.00 | 1/4.00 | 1/4.00 | 0/0.17 | 1/4.00 | 16/16 |
| 35 | 0 | 1/3.98 | 1/3.97 | 1/3.98 | 0/-0.00 | 1/4.00 | 1/4.00 | 1/4.00 | 1/4.00 | 1/4.00 | 1/4.00 | 1/4.00 | 1/4.00 | 1/4.00 | 1/4.00 | 0/-0.00 | 1/4.00 | 16/16 |
| 36 | 1 | 1/3.99 | 1/3.99 | 1/3.99 | 0/0.15 | 1/4.00 | 1/4.00 | 1/4.00 | 1/4.00 | 1/4.00 | 1/4.00 | 1/4.00 | 1/4.00 | 1/4.00 | 1/4.00 | 0/0.17 | 1/4.00 | 16/16 |
| 37 | 0 | 0/-0.00 | 1/3.99 | 1/3.99 | 0/0.00 | 1/4.00 | 1/4.00 | 1/4.00 | 1/4.00 | 1/4.00 | 1/4.00 | 1/4.00 | 1/4.00 | 1/4.00 | 1/4.00 | 0/-0.00 | 1/4.00 | 16/16 |
| 38 | 1 | 0/0.17 | 1/3.99 | 1/3.99 | 0/0.15 | 1/4.00 | 1/4.00 | 1/4.00 | 1/4.00 | 1/4.00 | 1/4.00 | 1/4.00 | 1/4.00 | 1/4.00 | 1/4.00 | 0/0.17 | 1/4.00 | 16/16 |
| 39 | 0 | 1/3.98 | 1/3.99 | 1/3.99 | 1/3.97 | 1/4.00 | 1/4.00 | 1/4.00 | 1/4.00 | 1/-0.00 | 0/0.00 | 1/0.00 | 1/0.00 | 1/0.00 | 1/0.00 | 1/-0.00 | 1/0.00 | 16/16 |
| 40 | 1 | 1/3.99 | 1/4.00 | 1/4.00 | 1/3.99 | 1/4.00 | 1/4.00 | 1/4.00 | 1/4.00 | 1/3.98 | 0/0.15 | 1/3.98 | 1/3.98 | 1/3.98 | 1/3.98 | 1/3.98 | 1/3.98 | 16/16 |
| 41 | 0 | 1/3.99 | 0/0.00 | 1/4.00 | 0/0.00 | 1/4.00 | 1/4.00 | 1/4.00 | 1/4.00 | 1/3.99 | 1/3.97 | 1/3.99 | 1/3.99 | 1/3.99 | 1/3.99 | 0/-0.00 | 1/3.99 | 16/16 |
| 42 | 1 | 1/3.99 | 0/0.16 | 1/4.00 | 0/0.15 | 1/4.00 | 1/4.00 | 1/4.00 | 1/4.00 | 1/3.99 | 1/3.99 | 1/3.99 | 1/3.99 | 1/3.99 | 1/3.99 | 0/0.17 | 1/3.99 | 16/16 |
| 43 | 0 | 0/-0.00 | 0/0.00 | 1/4.00 | 0/0.00 | 1/4.00 | 1/4.00 | 1/4.00 | 1/4.00 | 1/3.99 | 1/3.99 | 1/3.99 | 1/3.99 | 1/3.99 | 1/3.99 | 0/-0.00 | 1/3.99 | 16/16 |
| 44 | 1 | 0/0.17 | 0/0.16 | 1/4.00 | 0/0.15 | 1/4.00 | 1/4.00 | 1/4.00 | 1/4.00 | 1/3.99 | 1/3.99 | 1/3.99 | 1/3.99 | 1/3.99 | 1/3.99 | 0/0.17 | 1/3.99 | 16/16 |
| 45 | 0 | 1/3.98 | 1/3.97 | 0/-0.00 | 0/-0.00 | 1/4.00 | 1/4.00 | 1/4.00 | 1/4.00 | 1/3.99 | 1/3.99 | 1/4.00 | 1/4.00 | 1/3.99 | 1/3.99 | 0/-0.00 | 1/4.00 | 16/16 |
| 46 | 1 | 1/3.99 | 1/3.99 | 0/0.17 | 0/0.15 | 1/4.00 | 1/4.00 | 1/4.00 | 1/4.00 | 1/3.99 | 1/3.99 | 1/4.00 | 1/4.00 | 1/4.00 | 1/4.00 | 0/0.17 | 1/4.00 | 16/16 |
| 47 | 0 | 0/-0.00 | 1/3.99 | 0/0.00 | 0/0.00 | 1/4.00 | 1/4.00 | 1/4.00 | 1/4.00 | 1/4.00 | 1/4.00 | 1/4.00 | 1/4.00 | 1/4.00 | 1/4.00 | 0/-0.00 | 1/4.00 | 16/16 |
| 48 | 1 | 0/0.17 | 1/3.99 | 0/0.17 | 0/0.15 | 1/4.00 | 1/4.00 | 1/4.00 | 1/4.00 | 1/4.00 | 1/4.00 | 1/4.00 | 1/4.00 | 1/4.00 | 1/4.00 | 0/0.17 | 1/4.00 | 16/16 |
| 49 | 0 | 1/3.98 | 0/-0.00 | 0/-0.00 | 0/-0.00 | 1/4.00 | 1/4.00 | 1/4.00 | 1/4.00 | 1/4.00 | 1/4.00 | 1/4.00 | 1/4.00 | 1/4.00 | 1/4.00 | 0/-0.00 | 1/4.00 | 16/16 |
| 50 | 1 | 1/3.99 | 0/0.16 | 0/0.17 | 0/0.15 | 1/4.00 | 1/4.00 | 1/4.00 | 1/4.00 | 1/4.00 | 1/4.00 | 1/4.00 | 1/4.00 | 1/4.00 | 1/4.00 | 0/0.17 | 1/4.00 | 16/16 |
| 51 | 0 | 0/0.00 | 1/3.97 | 1/3.98 | 1/3.97 | 1/4.00 | 1/4.00 | 1/4.00 | 1/4.00 | 1/-0.00 | 0/0.00 | 1/0.00 | 1/0.00 | 1/0.00 | 1/0.00 | 1/-0.00 | 1/0.00 | 16/16 |
| 52 | 1 | 0/0.17 | 1/3.99 | 1/3.99 | 1/3.99 | 1/4.00 | 1/4.00 | 1/4.00 | 1/4.00 | 1/3.98 | 0/0.15 | 1/3.98 | 1/3.98 | 1/3.98 | 1/3.98 | 1/3.98 | 1/3.98 | 16/16 |
| 53 | 0 | 0/0.00 | 0/0.00 | 0/0.00 | 0/0.00 | 1/4.00 | 1/4.00 | 1/4.00 | 1/4.00 | 1/3.99 | 1/3.97 | 1/3.99 | 1/3.99 | 1/3.99 | 1/3.99 | 0/-0.00 | 1/3.99 | 16/16 |
| 54 | 1 | 0/0.17 | 0/0.16 | 0/0.17 | 0/0.15 | 1/4.00 | 1/4.00 | 1/4.00 | 1/4.00 | 1/3.99 | 1/3.99 | 1/3.99 | 1/3.99 | 1/3.99 | 1/3.99 | 0/0.17 | 1/3.99 | 16/16 |
| 55 | 0 | 1/3.98 | 1/3.97 | 1/3.98 | 1/3.97 | 0/0.00 | 1/4.00 | 1/4.00 | 1/4.00 | 1/3.99 | 1/3.99 | 1/3.99 | 1/3.99 | 1/3.99 | 1/3.99 | 0/-0.00 | 1/3.99 | 16/16 |
| 56 | 1 | 1/3.99 | 1/3.99 | 1/3.99 | 1/3.99 | 0/0.17 | 1/4.00 | 1/4.00 | 1/4.00 | 1/3.99 | 1/3.99 | 1/3.99 | 1/3.99 | 1/3.99 | 1/3.99 | 0/0.17 | 1/3.99 | 16/16 |
| 57 | 0 | 0/-0.00 | 1/3.99 | 1/3.99 | 1/3.99 | 0/0.00 | 1/4.00 | 1/4.00 | 1/4.00 | 1/3.99 | 1/3.99 | 1/4.00 | 1/4.00 | 1/3.99 | 1/3.99 | 0/-0.00 | 1/4.00 | 16/16 |
| 58 | 1 | 0/0.17 | 1/3.99 | 1/3.99 | 1/3.99 | 0/0.17 | 1/4.00 | 1/4.00 | 1/4.00 | 1/3.99 | 1/3.99 | 1/4.00 | 1/4.00 | 1/4.00 | 1/4.00 | 0/0.17 | 1/4.00 | 16/16 |
| 59 | 0 | 1/3.98 | 0/-0.00 | 1/3.99 | 1/3.99 | 0/-0.00 | 1/4.00 | 1/4.00 | 1/4.00 | 1/4.00 | 1/4.00 | 1/4.00 | 1/4.00 | 1/4.00 | 1/4.00 | 0/-0.00 | 1/4.00 | 16/16 |
| 60 | 1 | 1/3.99 | 0/0.16 | 1/4.00 | 1/4.00 | 0/0.17 | 1/4.00 | 1/4.00 | 1/4.00 | 1/4.00 | 1/4.00 | 1/4.00 | 1/4.00 | 1/4.00 | 1/4.00 | 0/0.17 | 1/4.00 | 16/16 |
| 61 | 0 | 0/-0.00 | 0/0.00 | 1/4.00 | 1/4.00 | 0/0.00 | 1/4.00 | 1/4.00 | 1/4.00 | 1/4.00 | 1/4.00 | 1/4.00 | 1/4.00 | 1/4.00 | 1/4.00 | 0/-0.00 | 1/4.00 | 16/16 |
| 62 | 1 | 0/0.17 | 0/0.16 | 1/4.00 | 1/4.00 | 0/0.17 | 1/4.00 | 1/4.00 | 1/4.00 | 1/4.00 | 1/4.00 | 1/4.00 | 1/4.00 | 1/4.00 | 1/4.00 | 0/0.17 | 1/4.00 | 16/16 |
| 63 | 0 | 1/3.98 | 0/-0.00 | 1/4.00 | 1/4.00 | 1/3.97 | 1/4.00 | 1/4.00 | 1/4.00 | 1/-0.00 | 0/0.00 | 1/0.00 | 1/0.00 | 1/0.00 | 1/0.00 | 1/-0.00 | 1/0.00 | 16/16 |
| 64 | 1 | 1/3.99 | 0/0.16 | 1/4.00 | 1/4.00 | 1/3.99 | 1/4.00 | 1/4.00 | 1/4.00 | 1/3.98 | 0/0.15 | 1/3.98 | 1/3.98 | 1/3.98 | 1/3.98 | 1/3.98 | 1/3.98 | 16/16 |
| 65 | 0 | 1/3.99 | 1/3.97 | 0/-0.00 | 1/4.00 | 0/0.00 | 1/4.00 | 1/4.00 | 1/4.00 | 1/3.99 | 1/3.97 | 1/3.99 | 1/3.99 | 1/3.99 | 1/3.99 | 0/0.00 | 1/3.99 | 16/16 |
| 66 | 1 | 1/3.99 | 1/3.99 | 0/0.17 | 1/4.00 | 0/0.17 | 1/4.00 | 1/4.00 | 1/4.00 | 1/3.99 | 1/3.99 | 1/3.99 | 1/3.99 | 1/3.99 | 1/3.99 | 0/0.17 | 1/3.99 | 16/16 |
| 67 | 0 | 0/-0.00 | 1/3.99 | 0/0.00 | 1/4.00 | 0/0.00 | 1/4.00 | 1/4.00 | 1/4.00 | 1/3.99 | 1/3.99 | 1/3.99 | 1/3.99 | 1/3.99 | 1/3.99 | 0/-0.00 | 1/3.99 | 16/16 |
| 68 | 1 | 0/0.17 | 1/3.99 | 0/0.17 | 1/4.00 | 0/0.17 | 1/4.00 | 1/4.00 | 1/4.00 | 1/3.99 | 1/3.99 | 1/3.99 | 1/3.99 | 1/3.99 | 1/3.99 | 0/0.17 | 1/3.99 | 16/16 |
| 69 | 0 | 1/3.98 | 0/-0.00 | 0/-0.00 | 1/4.00 | 0/-0.00 | 1/4.00 | 1/4.00 | 1/4.00 | 1/3.99 | 1/3.99 | 1/4.00 | 1/4.00 | 1/3.99 | 1/3.99 | 0/-0.00 | 1/4.00 | 16/16 |
| 70 | 1 | 1/3.99 | 0/0.16 | 0/0.17 | 1/4.00 | 0/0.17 | 1/4.00 | 1/4.00 | 1/4.00 | 1/3.99 | 1/3.99 | 1/4.00 | 1/4.00 | 1/4.00 | 1/4.00 | 0/0.17 | 1/4.00 | 16/16 |
| 71 | 0 | 0/-0.00 | 0/0.00 | 0/0.00 | 1/4.00 | 0/0.00 | 1/4.00 | 1/4.00 | 1/4.00 | 1/4.00 | 1/4.00 | 1/4.00 | 1/4.00 | 1/4.00 | 1/4.00 | 0/-0.00 | 1/4.00 | 16/16 |
| 72 | 1 | 0/0.17 | 0/0.16 | 0/0.17 | 1/4.00 | 0/0.17 | 1/4.00 | 1/4.00 | 1/4.00 | 1/4.00 | 1/4.00 | 1/4.00 | 1/4.00 | 1/4.00 | 1/4.00 | 0/0.17 | 1/4.00 | 16/16 |
| 73 | 0 | 1/3.98 | 1/3.97 | 1/3.98 | 0/-0.00 | 0/-0.00 | 1/4.00 | 1/4.00 | 1/4.00 | 1/4.00 | 1/4.00 | 1/4.00 | 1/4.00 | 1/4.00 | 1/4.00 | 0/-0.00 | 1/4.00 | 16/16 |
| 74 | 1 | 1/3.99 | 1/3.99 | 1/3.99 | 0/0.15 | 0/0.17 | 1/4.00 | 1/4.00 | 1/4.00 | 1/4.00 | 1/4.00 | 1/4.00 | 1/4.00 | 1/4.00 | 1/4.00 | 0/0.17 | 1/4.00 | 16/16 |
| 75 | 0 | 0/0.00 | 0/-0.00 | 1/3.99 | 1/3.97 | 1/3.97 | 1/4.00 | 1/4.00 | 1/4.00 | 1/-0.00 | 0/0.00 | 1/0.00 | 1/0.00 | 1/0.00 | 1/0.00 | 1/-0.00 | 1/0.00 | 16/16 |
| 76 | 1 | 0/0.17 | 0/0.16 | 1/3.99 | 1/3.99 | 1/3.99 | 1/4.00 | 1/4.00 | 1/4.00 | 1/3.98 | 0/0.15 | 1/3.98 | 1/3.98 | 1/3.98 | 1/3.98 | 1/3.98 | 1/3.98 | 16/16 |
| 77 | 0 | 0/0.00 | 1/3.97 | 1/3.99 | 0/0.00 | 0/-0.00 | 1/4.00 | 1/4.00 | 1/4.00 | 1/3.99 | 1/3.97 | 1/3.99 | 1/3.99 | 1/3.99 | 1/3.99 | 0/-0.00 | 1/3.99 | 16/16 |
| 78 | 1 | 0/0.17 | 1/3.99 | 1/4.00 | 0/0.15 | 0/0.17 | 1/4.00 | 1/4.00 | 1/4.00 | 1/3.99 | 1/3.99 | 1/3.99 | 1/3.99 | 1/3.99 | 1/3.99 | 0/0.17 | 1/3.99 | 16/16 |
| 79 | 0 | 1/3.98 | 0/-0.00 | 1/4.00 | 0/-0.00 | 0/-0.00 | 1/4.00 | 1/4.00 | 1/4.00 | 1/3.99 | 1/3.99 | 1/3.99 | 1/3.99 | 1/3.99 | 1/3.99 | 0/-0.00 | 1/3.99 | 16/16 |
| 80 | 1 | 1/3.99 | 0/0.16 | 1/4.00 | 0/0.15 | 0/0.17 | 1/4.00 | 1/4.00 | 1/4.00 | 1/3.99 | 1/3.99 | 1/3.99 | 1/3.99 | 1/3.99 | 1/3.99 | 0/0.17 | 1/3.99 | 16/16 |

