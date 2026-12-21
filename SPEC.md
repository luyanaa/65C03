# SPEC — register and port contract

> **Measurement history.** The two yardsticks moved on purpose, twice: moving the 10 dynamic/charge-node
> equations out of the `if (load)` branch (they were frozen at their load value, and node 248 alone
> appears in 7 `en/dn/up` terms) took free running **17244 -> 15557** and teacher forced
> **1966 -> 1878**; then the narrow L1 precharge model (`L1_BUS`, now the default) took them to
> **15557 -> 12694** and **1878 -> 1829**, and the pad-export fix to **12694 -> 10826**. The current
> pair is **10826 free / 1829 forced (5.58%)**, synthesising **3149 cells / 4.773 mm2** on TR10 and
> **409 FDRE / 1277 LUT / 107 MUXF** on xc7. Earlier commits and commit messages quote the old
> numbers. Per item: `work/out/dyn_fix_report.md` (step 1) and `work/out/l1_bus_report.md`,
> `work/out/pad_export_fix.md` (steps 2-3).

Defines the **register/port boundaries** of the 6502 L2 model: which latch belongs to which
architectural register, how it is read and written, and the port contract when the model is
wrapped into modules. Data source: `work/gen/latch_attr.csv` (produced by `work/latch_attr.py`).

Note on method: node names in this netlist cover only a minority of architectural nodes
(`adh*/adl*/pcl*/pch*/ABH*/ABL*/sb*/idb*/ab*/p*`); most of the 410 latches are
`q_cclk*/q_cp1*/pipeUNK*/n_*`. That reflects the real chip: **A/X/Y/S are not four separate
registers but 8 vertical slices × 4 register cells**, and the slice nodes carry no names.
Two parts below: **confirmed (P1)** and **settled by experiment (§6)**.

---

## 1 P1 — confirmed register bodies

| Role | Bits | slot | Physical meaning / write condition |
|---|---|---|---|
| PCH/ADH | 24 | 0 | high address byte: `adh0..7` + `ABH0..7` + `pch0..7` (three copies: pre-drive / hold / output); only one set is real state |
| PCL/ADL | 24 | 0 (17) / 2 (7) | low address byte: `adl0..7` + `ABL0..7` + `pcl0..7`, same three copies |
| IDB (data in) | 8 | **all 0** | instruction/data bus latch (`idb0..7`), captured in slot 0 every half cycle |
| SB (ALU B side) | 7 | 0 | ALU B input bus (`sb0..7`; one bit is wired directly) |
| AB (address out) | 7 | 0 | address driver stage (7 of the `ab0..15` nodes; the rest are combinational drivers) |
| P (flags) | 6 | 0 (5) / 2 (1) | N V Z C D I (B is derived, not stored) |
| ALU result | 6 | 0 (1) / 3 (5) | ALU output hold nodes |
| S (stack pointer) | 5 | 0 (2) / 1 (3) | low 5 bits; the upper 3 are driven by combinational logic |
| decode/control | 6 | 0 | decode intermediate state |
| IR | 8 | — | instruction register (`notir` + `ir*`, counted with control) |
| **subtotal** | **87–95** | | |

The remaining **317 bits** are `internal (single gate)` 165 + `control` 116 + `pipeline/control` 36:
the T-state / TA-TM-TW / precharge control of the chip. By design they get **no** architectural port.

---

## 2 P2 — the A/X/Y/S slices (settled in §6, kept for the record)

Physically the chip has 8 vertical slices × 4 cells = 32 latches for A/X/Y/S. They are unnamed, so
identification had to be behavioural. The three criteria tried:

| Criterion | What was done | Outcome |
|---|---|---|
| unique write condition | `en` support sets, grouped by (slot, \|en sup\|, \|d sup\|, fan-out) | **no 8- or 32-member class**; all groups have fan-out 1 |
| read target | fan-out destination (SB bus vs index adder vs stack address) | not discriminating |
| single-instruction traces | `LDX #$AA` vs `LDY #$55` vs `LDA #$3C` vs `NOP`, per-cycle node dumps | see §6 |

---

## 3 Port contract (top level, implemented)

| Port | Dir | Width | Semantics |
|---|---|---|---|
| `clk` | in | 1 | model edge: one edge = one half cycle |
| `clk0` | in | 1 | external clock pad level (drives `nd[1171]`), used inverted from `clk` |
| `res` | in | 1 | reset (active low), drives `nd[159]` |
| `irq` `nmi` `rdy` `so` | in | 1 ×4 | drive `nd[103]` `nd[1297]` `nd[89]` `nd[1672]` |
| `din[7:0]` | in | 8 | data-bus pad inputs (`nd[1005, 82, 945, 650, 1393, …]`) |
| `dout[7:0]` | out | 8 | data-bus output value (`~do_dn_n`) |
| `oe[7:0]` | out | 8 | output enable (`do_up_n \| do_dn_n`) |
| `ab[15:0]` | out | 16 | address bus |
| `we` / `sync` | out | 1 ×2 | read/write, fetch sync |
| `resid_in[182:0]` | in | 183 | precharge/charge nodes (§4) |
| `q_init[409:0]`, `load`, `rst` | in | | state load (teacher forcing, cosim) |
| `q_dbg[409:0]`, `nd_dbg[1724:0]` | out | | observation only (not synthesisable) |

Suggested encapsulation for the P1 bodies: `pch_i/pch_o/pch_we`, `pcl_i/pcl_o/pcl_we`, …
each role = one data input, one data output, one write enable; the write enable is the OR of the
`en` expressions of that role's 8 latches.

---

## 4 The three untouchables (same as the RTL header)

1. **One commit per half cycle**, order = capture first, then flip the clock chain.
2. **The 183 `resid_in` bits and the 8 `din` bits are inputs**; never fold them to constants.
3. **Each latch's capture slot is fixed** (`LATCH_SLOT`); retiming must preserve it.

---

## 5 Known deviations (honest list)

- `PCH/ADH` and `PCL/ADL` are 24 bits each, not 8: `adh*`/`ABH*`/`pch*` are three stages of the same
  byte and only one is independent charge. Exporting all three would triple the register file.
- `S` has 5 bits, `P` 6, `ALU result` 6: the high bits are derived combinationally, not state.

---

## 6 P2 verdict: A/X/Y/S are **logical** registers; the physical storage is not exposed at L2

Experiment (`work/regtrace.c` + `work/trace.c`, reset window 8 cycles, per-cycle dumps):

| Check | Result |
|---|---|
| `readX` after `LDX #$AA` | **$AA** (tool trustworthy; `LDY`→$55, `LDA`→$3C likewise) |
| 8 latches carrying 10101010? | **No.** LDX vs NOP leaves exactly 8 latch differences, but the value is 11010110 and they are all decode/pipeline nodes (`n74`, `pd3`, `notidl3`, `q_cp1_158`, `q_dpc36_nIPC`) |
| 8 residual nodes carrying 10101010? | **No.** Only 2→7 differences (`notidl6`, `pd6`, `n1014`, `n1620`, `n1661`, `n1675`) |
| 8 same-prefix nodes carrying 10101010 anywhere? | **No** |

**Conclusion**: `$AA` does not exist as 8 static nodes at a cycle boundary. This matches the real
chip — A/X/Y/S are refreshed every phase and only valid inside a phase, i.e. L1 information.
The model therefore exposes registers as a **logical view**:

```
reg A [7:0]; reg X [7:0]; reg Y [7:0]; reg S [7:0];   // logical, not bound to netlist nodes
```

- read/write conditions still come from the `en` expressions in `gen/latch_attr.csv`;
- **do not** try to map registers onto specific latches — ruled out three ways (latch, residual,
  whole chip);
- for PPA this is good news: the register file can be implemented freely (flip-flops, latches, SRAM
  macros) as long as "one commit per half cycle" and the `LATCH_SLOT` phase relations are kept.

---

## 7 Design history and refuted hypotheses (read before changing the model)

### 7.1 Fidelity level

L2 = two non-overlapping phases + state bits + exact per-node boolean functions; L1 (continuous-time
charge, sub-phase events) is not modelled. Current: 94.01% of state-bit transitions exact
(1878/32800), free-running node agreement 85.9% (15557/122160).

### 7.2 The commit order is physical, not a tuning knob

`settle → commit → flip clock chain → settle → commit`. Reversing it (flip first, then ripple) costs
**12.45% vs 9.48%** teacher-forced error. Going from 2 to 4 commit points buys 0.1 pt.

### 7.3 Four refuted hypotheses (do not retry)

| Hypothesis | What was done | Result |
|---|---|---|
| not enough commit points | `SEQ_MODE` 3/4, flipping clock nodes one at a time | 9.36% / 9.39%, same as 9.48% |
| per-latch capture phase can be fitted independently | `fit_slot.py`, 1-of-K | oracle 91.92% but a real run 90.85%, **worse than uniform slot 3 (91.27%)** — latches feed each other |
| the enable is a narrow pulse, so `en_now \| en_start` suffices | `ENUNION=1` | **7.32% vs 5.73%, worse** |
| push-pull pull-downs can be completed by depth-3 re-enumeration | `buf_pullupdown.py`, all nodes | free-running 17265 → **20030, worse** (incomplete enumeration) |

Conclusion: **5.73% is the floor of the "one commit per half cycle" abstraction**; going below needs L1.

### 7.4 Real defects fixed

- `pp_extract.py`'s pull-up-only form (f1) drops the pull-down path → 4 permanently wrong nodes
  (59/574/1564/1666). Depth-1 pull-downs are exact, so `gen/pd1.json` restores 61 of them;
  those 4 nodes went from 80/80 wrong to 0/80.
- Clock-chain initial values: `gen/dyn_init.csv` (cclk=1, cp1=0, dpc7_SS=0); before that the phase
  was inverted and cclk was wrong 80/80.
- The teacher-forcing testbench once used the q index as a node number (error inflated 3×);
  that is why every number predating the fix is void.

### 7.5 Still open

**Where the remaining 5.73% actually lives (measured, `work/ab_probe.py`,
`work/out/ab_divergence_report.md`).** The bus is already wrong at half cycle 2: all 8 `idb` bits have
`en` high in 80/80 halves and every miss is a lost `up`/`dn` (160+160, 0 missing terms, 0 floating), and
the four candidate rules (eval / charge / gated / charge+en) are provably identical on the extracted
signals. That is sub-phase charge on the precharged bus -- L1, exactly as §7.1 says, not a bug: forcing
`idb`+`sb` externally removes 19.0% of the errors and the 54 bus latches alone account for 29.2%. No
slot refit helps (`adh6` is 66/80 wrong in *every* slot).

**The L1 charge model now exists for that bus (`L1_BUS`, default off).** `work/gen_l1_group.py` scopes
the group from the netlist instead of by hand -- 32 precharge nodes (`adh0..7`, `adl0..7`, `idb0..7`,
`sb0..7`), all precharged by the **same** device (`cclk` -> VCC, level 1), 31 of them latches and every
one of those in capture slot 0 (independent proof that no slot assignment could ever have helped), plus
`sb0` which is a residual input. Each already carries the precharge device as a bare pull-up inside
both `up` and `en`: **the term was never missing, only its time**. `work/l1_oracle.py` shows the golden
state is a fixed point of the model's own rule (`A@r+1` matches 32798/32800, group 2480/2480), so the
fix is a *two-step* settle per half cycle: precharge (`v[n] = 1`) -> settle -> evaluate
(`v[n] = en ? (~dn & up) : q`, the hold branch now keeping the precharge level) -> settle.

| ruler | off | on (`L1_BUS=1`) |
|---|---|---|
| free running | 15557 | **10826 (-18.4%)** |
| teacher forced | 1878 (5.73%) | **1829 (5.58%)** |
| nodes_with_errors | 618 | 608 |
| group errors (free) | 793 | **196** |
| ASIC (TR10) | 3300 cells / 4.957 mm2 | **3149 / 4.773 mm2** |
| xc7 | 409 FDRE / 1337 LUT / 118 MUXF | 409 / 1277 / 107 |

It *saves* area rather than costing it (the only synthesizable content is the implied hold branch:
`d = en ? (~dn & up) : 1'b1`), because the "bus in cone" substitution rewired zero terms. Off is
byte-identical to the committed file (md5-verified) for two no-env regenerations and an explicit
`L1_BUS=0`; on adds 66 lines and provably writes exactly the group's 31 state bits, nothing outside.
**Shipped as the default.** `L1_BUS=1` and `L1_PRE=1` are the defaults now (L1_PRE=2 defaults to the
clock-gated precharge and measures 12984 / 1861, so the shipped pair is the measured-best one). The
headline figures in this file are therefore **10826 free / 1829 forced (5.58%)**, synthesising
**3149 cells / 4.773 mm2** on TR10 and **409 FDRE / 1277 LUT / 107 MUXF** on xc7; `L1_BUS=0` restores
the previous 15557 / 1878 / 3300 / 4.957 / 118 exactly, and that is the switch to use when comparing
against anything measured before this commit.
The remaining 196 group errors are a keeper-vs-precharge *ratio* pattern (all 8 `adh` in halves 7 and
9) -- a level **below** the sub-phase, not a schedule defect.  Measured in 9.18: the `adh` node
settles at a **0.90 V** equilibrium (precharge W/L 3.29 against one W/L 1.75 pull-down), so those bits
have no boolean value at all; 30% of the `adh` samples sit on that rung.

**One genuine generator defect sits on top of it.** `ab8 == ~n_381 & n_826` in all 81 golden records --
the equation is exact, the *snapshot* is not: `ab8` is committed in slot 0 together with its two
drivers, and `emit_slot()` writes a group from one settle snapshot in q order, so it captures the
previous half's drivers. Moving `q60` to slot 3 fixes that node (free 15557 -> 15556, forced 1878
unchanged) but cannot move the address bus, because `ab0..ab5` ride on `#ABL0..5` which come from the
L1 charge divergence. So the rulers are L1-bound at 5.73%; the ordering fix is a correctness fix with
no measurable payoff until L1 is modelled, and it is **deliberately not applied** rather than smuggled
in as an unmeasurable "improvement".


- The branch-decision fanout (`v[1544]`) and the instruction-length outputs (`resid_in[2]`,
  `resid_in[52]`) are missing from the extraction, so the model cannot decide a branch or a length;
  see §9.9.5 item 0 for the measurements. This blocks every branch/"BRA"/BLT feature.


- Nodes 695 / 700 are charge nodes classified as combinational (`q_C34_619` is 100% wrong);
  the fix belongs in the extractor.
- ~~12 nodes are wrong in all 80 samples~~ -- **stale with the shipped netlist**: regenerating
  `out/resid_node.csv` (9.18) gives **no** node at 80 and a maximum of **71** (`ab8`), with 1151 nodes
  at zero, 120 at 2, 66 at 1.  The 12-at-80 list was a property of the pre-`L1_BUS` two-phase model.
- The `q60 -> slot 3` snapshot fix (7.5) was re-measured on the *shipped* netlist with
  `python3 try_slot.py slot q60=3`: **free 10826 -> 10825, forced 1829 unchanged, nodes 574**, i.e.
  still exactly one error, even though `ab8` now sits at the top of the budget with 71.  So `ab8`'s
  half-7 divergence is *not* the snapshot defect; the fix stays deliberately unapplied.

---

## 9 Enhancement interface (where new functionality goes)

Rule: **enhancements must not violate §4.** On this chip any new feature can only be a
*replacement of netlist node equations* — applied at generation time, not wrapped around the model.
Anything else invalidates §7.3 and makes the regression gates meaningless.

### 9.1 Mechanism: generation-time feature switches

```
work/gen_seq.py    reads FEAT (comma separated, e.g. FEAT=stz,bra)
                   each feature = a set of "node -> replacement equation" patches
                   emitted as localparam FEAT_<NAME> = 1 so synthesis can drop unused logic
```

Features must be **off by default**: with `FEAT=` empty the output is byte-identical to the baseline
and both yardsticks still read 15557 / 1878. An undeclared `FEAT` is a hard error, not a silent
no-op. `PLANNED` reserves names (`FEAT_STZ`, `FEAT_BRA` = 0) before their patch exists.

### 9.2 Candidate features (cheapest first)

| Feature | Approach | Cost | Risk |
|---|---|---|---|
| `STZ zp/abs` (65C02) | new PLA decode row + reuse the store path | small | low |
| `BRA rel` | reuse the branch path, condition always true | small | low |
| `INC A` / `DEC A` | ALU input select | small | low |
| `PHX/PHY/PLX/PLY` | stack path + X/Y read mux | medium | medium |
| `TSB/TRB/RMB/SMB` | new read-modify-write sequence | medium | medium |

Because A/X/Y are **logical** registers (§6), a feature such as "read X onto the bus" must add a
data path explicitly; there is no ready-made netlist node to hook onto.

`STZ` status: **superseded** -- with `MOVZ` in the coprocessor ISA (§9.9) a zero store is
`MOVZ` from a known-zero cell (or a `CLRZ` on a spare escape), so `$64` was released to `SUBZ`.
The original analysis is kept below because the *data side* diagnosis is still the reason no
instruction is patched into the netlist.
`STZ` status: the decode hook is identified — `v[925]` is the live `op-store` (`v[517]` is a
complementary output with no load) and the condition is
`~v[1328]·v[337]·v[1329]·~v[1112]·~v[1576]·v[1384]·~v[1626]·~v[328]`. The **data side is not
done**: the db pull-down gates are nodes `1072, 794, 37, 643, 147, 612, 471, 1501` (bits 0..7), and
five of them are *latches*, not combinational (`v[37]=q_init[9]`, `v[643]=q_init[155]`,
`v[147]=q_init[38]`, `v[612]=q_init[145]`, `v[1501]=q_init[351]`). Forcing a zero write therefore
requires changing the previous stage, and there is currently **no reference trace containing
`0x64`** to validate it — this netlist does not define that opcode. A second source (a 65C02
emulator or spec-derived vectors) is a prerequisite.

### 9.3 Gates every feature must ship with

1. a single-instruction case (in `work/gen/opcode_gold.csv` or its own tb) checking CPU and RAM side;
2. teacher-forced regression: 1878 with `FEAT=` off, and every change with it on must be explainable;
3. free-running regression: 15557 likewise;
4. synthesis regression: `yosys -s syn_xc7.ys` and the TR10 area — record the cost separately.

### 9.4 Division of labour with PPA

Commit enhancements and PPA separately, otherwise regressions cannot be attributed.
PPA may change register implementation, gate-level structure and the clock tree; it may not change
§4, the `LATCH_SLOT` phase relations, or the input nature of `resid_in` / `din`.

### 9.5 PLA literal table (prerequisite for new opcodes; 28/29 ready)

`gen/pla.v`'s `lit[28:0]` was previously undriven. It is now recovered by pairing
`gen/pla_table.csv`'s **`literal_ids` column** (node numbers) with the `lit[...]` references;
result in `gen/pla_literals.csv`:

```
lit0=26  lit7=660  lit14=971  lit21=1328   lit1=156  lit8=690  lit15=996  lit22=1329
lit2=194 lit9=702  lit16=1050 lit23=1384   lit3=328  lit10=790 lit17=1112 lit24=1394
lit4=337 lit11=791 lit18=1125 lit25=1536   lit5=517  lit12=895 lit19=1182 lit26=1567
lit6=603 lit13=909 lit20=1320 lit27=1576   lit28=UNRESOLVED
```

- Pairing must use `literal_ids` (nodes), **not** the `literals` names: `op-store` and
  `op-T3-branch` had their terms compressed on export, which shifts the order.
- `lit28` is the single unknown: `op-branch-done` reuses one node in six literal slots, so it cannot
  be recovered from names. **Do not use `lit28`** for new rows; it does not affect the existing 122
  lines, whose equivalence was verified.
- A literal is a product of IR bits / T-state / clock; the opcode enters through `ir0..ir7`.

IR bit nodes: `ir0=328 ir1=1626 ir2=1384 ir3=1576 ir4=1112 ir5=1329 ir6=337 ir7=1328`,
`notir0=194`. A new row (STZ `0x64` = `0110_0100`) is
`notir7 · ir6 · ir5 · notir4 · notir3 · ir2 · notir1 · notir0` × the relevant T-state,
attached to the `op-store` family (§9.2), then through the §9.3 gates.

### 9.6 `FEAT=zw`: zero-page windows (implemented; after hatsugai/Fenestra6502)

Motivation: the 6502 has no pointer register, so high-level stack frames need zero-page indirect
addressing plus Y. Per the Fenestra6502 README comparison, a 6502 prologue costs 18 clocks, an
epilogue 24, load/store 7 each; zero-page windows turn that into 0 / 6 (RTS only) / 3 / 3.

**Geometry** (same as Fenestra6502): the zero page is split into four segments, shifted by 128 bytes
per call level.

| Logical address | Segment | Shifted |
|---|---|---|
| `$00-$3F` | parameters in (= caller's `$80-$BF`) | yes |
| `$40-$7F` | this frame's locals | yes |
| `$80-$BF` | parameters out (= callee's `$00-$3F`) | yes |
| `$C0-$FF` | fixed (stack pointer / frame pointer live here) | no |

**Mapping** (SEL from `ADDR22.GAL` + a 74283 adder + 74257 multiplexers):

```
SEL  = (A15..A8 == 0) && !(A7 && A6)          // $0000-$00BF
RA   = SEL ? {fc + A7, A6..A0} : A15..A0
phys = {SEL, RA}                               // 17 bits: A16 = SEL, window region at $10000
```

`fc` is an 8-bit frame counter (two 74191, wrapping), so the window region is at most 32K+128 bytes
(physical `$10000-$1807F`). 128 levels are possible; each JSR pushes 2 bytes and the stack is 256
bytes, so 16K+128 is what can actually be used.

**Trigger**: the netlist's own instruction-end decode lines `op-T5-jsr` (node 776) /
`op-T5-rts` (node 0) on their **rising edge** → `fc ± 1`. In the switch-level trace `out/zw.nodes`
each line is high for 2 half cycles (the two phases of T5), so edge detection is required.

Difference from Fenestra: it counts with `SYNC * (DB == $20 / $60)` **at fetch time** (`INST22.GAL`);
here counting happens **at instruction end**. For normal code the two are equivalent — JSR/RTS access
only the stack page `$01xx` (fixed region) and the callee's first fetch already sees the new window.
The only divergence is code that lives inside the window region. Copying `SYNC * DB` at pad level was
rejected because in the L2 model `din` during the first fetch half cycle still holds the previous
instruction's data while `SYNC` is already high, which would double count.

**Implementation** (`_zw_feature()` in `work/gen_seq.py`): 10 state bits (`zw_fc[7:0]`, `zw_jsr_d`,
`zw_rts_d`), committed once per half cycle at the output stage; the counter clears while `res` is
low; a new output port `zw_sel`. **No netlist node equation is replaced**; `ab_r` is rewritten at
the output stage.

**Synthesisable baseline** (`_zw_feature()` in `work/gen_flat.py`, two flavours: ASIC
`gen/nl6502_flat_zw.v` and FPGA `gen/fpga/nl6502_fpga_zw.v`): the same semantics at the plane core's
output stage. The behavioural model can "let the network settle, then read the new nodes at the
output stage" inside one clock block; a synthesisable core cannot — the latch array samples on the
edge and the cloud settles after it. Hence:

```
zw_fc_n = !res ? 0 : (op-T5-jsr & ~zw_jsr_d) ? zw_fc + 1 : (op-T5-rts & ~zw_rts_d) ? zw_fc - 1 : zw_fc
always @(posedge clk) if (!load) begin zw_fc <= zw_fc_n; zw_jsr_d <= nd[776]; zw_rts_d <= nd[0]; end
assign ab = zw_sel_w ? {zw_fc_n + A7, A[6:0]} : A;      // A = the netlist's own ab nodes
```

`zw_fc_n` is computed combinationally from nodes already settled in the current half cycle and
registered on the next clock edge; the output uses `zw_fc_n` directly, so after every real clock edge
the combinational path sees the same state the behavioural model's output stage sees (equivalent
half-cycle by half-cycle in free running). The register only moves when `!load` — under teacher
forcing a `load` edge freezes the counter, otherwise every record would reset it (§9.1); in the FPGA
flavour the latch array's `load` is tied to `rst`, so the counter is frozen during core reset too.
**Still no netlist node equation is replaced**: every `assign nd[...] = ...` line in
`gen/nl6502_flat_zw.v` is byte-identical to the baseline.

**Gates** (`cd work && python3 zw_gate.py`, ~4 minutes; the plane-core part is a 10 s-per-record
switch-level simulation):

| Check | Result |
|---|---|
| `FEAT=` byte-identical to baseline | PASS (compared with git HEAD) |
| Both yardsticks with `FEAT=zw` | free 15557 / teacher 1878, same as baseline |
| Netlist node transparency | 320/320 records: `nd_dbg` bit-identical to baseline |
| Frame counter | golden 4 JSR / 4 RTS, model 4/4 pulses, off by at most one half cycle, final value 0 |
| Address mapping | 320/320 records match the formula; 168 agree with the golden address, 13 inside the window |
| Reset | pull `res` low for one edge after record 100 (fc=2): fc → 0 |
| Plane core `FEAT=` byte-identical | PASS (`nl6502_flat.v` / `fpga/nl6502_fpga.v` / `flat_residual.csv` match git HEAD) |
| Plane-core wiring | PASS (1723 `assign nd[...]` lines identical; `zw_a` takes the netlist's own ab nodes; decode lines 776/0) |
| Feature block ≡ behavioural model | PASS (block lifted verbatim from `nl6502_flat_zw.v`, clocked with the behavioural model's own nodes: 319/319 records identical `fc`/`zw_sel`/`ab`; a `load` edge does not move the counter) |
| Inside the plane core (records 41-48) | PASS (both the in-core and lifted blocks follow the formula; fc 0 → 1 = first JSR; `res` low → 0) |

The golden trace `out/zw.nodes` comes from `work/trace.c` running the three-level nested call program
in `zw_gate.py` (parameters `$80 → $00`, locals `$40`, fixed region `$C0/$C1`, plus one depth-0 call).
The gates are **teacher-forced**: the L2 model cannot free-run (183 residual nodes are fed from the
trace, so free-running error accumulates), so there is no "program + RAM closed loop" RTL demo;
closed-loop verification needs a bus-level window circuit attached to the switch-level simulator.

**Synthesis cost** (`FEAT=zw OUT_SUFFIX=_zw python3 gen_flat.py`, then `syn_xc7_zw.ys` /
`syn_flat_asic_zw.ys`; docker `hpretl/iic-osic-tools:latest`, Yosys 0.68, TR10 area from
`stat -liberty`):

| Flow | Baseline | `FEAT=zw` | Delta |
|---|---|---|---|
| xc7 (`synth_xilinx`) | 409 FDRE / 1337 LUT / 118 MUXF | 417 FDRE / 1502 LUT / 221 MUXF / 7 CARRY4 | +10 FDRE / +10 LUT / +16 MUXF / +7 CARRY4 |
| TR10 1 µm (`synth` + `abc`) | 3592 cells / 423 DFF / 5.307 mm² | 3690 cells / 433 DFF / 5.476 mm² | +98 cells / +10 DFF / +0.169 mm² (+3.2%) |

10 state bits + an 8-bit adder/subtracter + a 16-bit multiplexer, as expected.
**Note**: the 394 FDRE / 1064 LUT / 78 MUXF and 3108 cells / 4.87 mm² quoted in earlier reports
come from an older Yosys and cannot be reproduced with the current image (same RTL: 407 FDRE /
1492 LUT / 205 MUXF, 3300 cells / 4.957 mm²). The table above therefore reports **deltas within one
image**; do not mix them with the old absolute numbers.

**Known limitations**

- The counter **wraps** (as does the 74191); there is no window-overflow trap. More than 128 levels
  is a software bug.
- Only JSR/RTS change the mapping; IRQ/NMI/BRK/RTI **do not open a new window** (same as
  Fenestra6502), so interrupt handlers must save/restore the window bytes they use.
- The synthesisable baseline has no dedicated reset for `zw_fc`: ASIC power-up state is undefined and
  the counter clears through the `res` pin (on FPGA the `init` value goes into the bitstream).
- The synthesisable baseline is already covered (both flavours); `gen_synth.py`'s latch array needs
  **no** change — it has no access to `op-T5-jsr` / `op-T5-rts` / the ab nodes (those live in
  `nl_cloud` / `nl_buf`), so the feature can only sit at the plane core's output stage.

### 9.7 `MAC`: 8x8 multiply/accumulate peripheral (implemented; `work/mac/`)

**Why this is not a `FEAT=` feature.** §9's rule is that an *instruction-level* enhancement must be
a replacement of netlist node equations. A MAC is not: it is memory-mapped hardware **outside** the
die, wired onto the same bus as the RAM. `work/mac/nl6502_mac.v` therefore does not touch a single
node of the model — the netlist stays bit-exact by construction, and neither yardstick (15557 /
1878) can move. What it does change is the **memory map of the system**: `$C0-$C7` stops being RAM.
That is a board/SoC decision, not a model decision, and it has to be documented wherever a program
is built for this CPU.

**Window.** `$C0-$C7`, i.e. the fixed segment of zero page that `FEAT=zw` never translates
(`SEL = 0` because A7&A6 = 1, §9.6). So the same binaries work with and without zero-page windows,
and on a vanilla 6502 as well. Zero-page addressing keeps an access at 3 cycles instead of 4 for an
absolute address; a MAC (2 writes + 2 reads) therefore costs 12 cycles of bus traffic, not 16.

| Addr | Read | Write |
|---|---|---|
| `$C0` | MA | multiplicand |
| `$C1` | MB | multiplier; **this write starts the MAC** |
| `$C2` | ACCL | accumulator bits 7:0 |
| `$C3` | ACCH | accumulator bits 15:8 |
| `$C4` | STAT = `{5'b0, zf, busy, ovf}` | CTL = `{4'b0, sat, clr, signed, sub}` |
| `$C5` | 0 | any write clears the sticky `ovf` |
| `$C6,$C7` | 0 | - |

`ACC <- ACC +/- MA*MB` (16 bit, wrap). Software driver:

```
        LDA #lo    ; STA $C0      ; 2 x 3 cycles
        LDA #hi    ; STA $C1      ; triggers
        LDA $C2    ; STA dst      ; read back, or leave it accumulating
        LDA $C3    ; STA dst+1
```

**Arithmetic.** With `CTL.signed` the operands are two's complement and the product is exact modulo
2^16: the unsigned 8x8 product minus `(ma7 ? mb<<8 : 0)` and `(mb7 ? ma<<8 : 0)`. The `ma7*mb7*2^16`
term vanishes modulo 2^16, so **no 16x16 multiplier is built** — two conditional rows on top of one
8x8 array. `CTL.sat` clamps a signed overflow to `$7FFF`/`$8000`; the rail is chosen from the sign
bit of the *wrapped* sum, because `ACC - (negative product)` overflows positive (this was a real bug
caught by the unit test). `STAT.ovf` is sticky until `$C5` is written; unsigned mode reports
carry/borrow instead of signed overflow and is never saturated.

**Two implementations**, same ports and same software-visible behaviour except `busy`:

| `IMPL` | Structure | Latency | Use |
|---|---|---|---|
| `"array"` | one 8x8 array + correction rows | 1 cycle | sky130 / gf180mcu / ihp130 / FPGA |
| `"serial"` | one adder, 8 shift-add steps (16-bit register holds product high byte + multiplier low byte) | 9 cycles, `busy` high | 1 um TR10 |

`busy` is 0 in the array flavour, so a driver that polls it is correct on both.

**Verification** (`work/mac/`, iverilog):

| Test | Scope | Result |
|---|---|---|
| `tb_mac.v` | directed corner cases (sign rows, wrap, both saturation rails, borrow, sticky clear, STAT) + 300 random MACs, both impls side by side | `checks=317 errors=0` |
| `tb_mac_exh.v` | all 65536 operand pairs, unsigned **and** signed, both impls = 131072 MACs | `errors=0` (`MAC EXHAUSTIVE: PASS`) |
| `tb_soc.v` `-DGEN_ONLY` | the exact bus protocol of the CPU (window steal, `mem[$C0]` untouched, STAT/OVF, reserved addresses, readback outside the window), both impls | `checks=25 errors=0` for both |
| `tb_soc.v` CPU mode | `nl6502_flat` + RAM + MAC executing a hand-assembled program from `$4000` | **not runnable today** — see below |

The reference in the unit testbenches is Verilog integer arithmetic, not a copy of the RTL.

**Why there is no CPU-level program test.** The two yardsticks in §7 are not a free-running core: the
model is *seeded* through `load`/`q_init` from a golden record, and the 183 residual nodes are inputs
(SPEC §5, README §5). The trace-following run uses `gen/nl6502_seq.v` -- note that this file defines
the *same module name* as the gate-level plane core, so `gen/tb_cosim.v` compiles against either and
only the seq one reproduces 15557; the flat core gives 34590 because its 13 `loop_q` registers are
never loaded (123 of 410 latches are X, 79 of 80 halves have an undefined address bit) and `nl_buf`
lost node 248's depth-1 pull-down. Both cores run only with `resid_in` driven from the trace — there is no closed loop
"CPU + RAM + program" anywhere in this repo, and adding one would mean modelling the residue, which
is the L1 work that was deliberately out of scope. So the MAC is verified at the bus protocol level
(`tb_soc.v -DGEN_ONLY`, which drives the identical memory model, window decode and timing) and the
program-level test stays on the TODO list until the residue is modelled.

**Integration rule found by `tb_soc.v`:** the CPU never stalls (`rdy` is tied high by the system), so
with `IMPL="serial"` a program must poll `STAT.busy` before reading ACCL/ACCH — at the array's
1-cycle latency the same program is correct without polling. Either poll, or drive `rdy` from
`busy` in the SoC wrapper; the MAC does not pretend to be single-cycle when it is not.

**Cost.** The MAC is additive: the CPU keeps its own area (the netlist is untouched), so the numbers
below are simply added to the baseline of §9.6's table.

| Target | `IMPL=array` | `IMPL=serial` |
|---|---|---|
| xc7 (`synth_xilinx -family xc7`) | 37 FDRE / 79 LUT / 0 MUXF / 14 CARRY4 **+ 1 DSP48E1**; with `-nodsp`: 37 FDRE / 210 LUT / 27 MUXF / 14 CARRY4 | 74 FDRE / 105 LUT / 3 MUXF / 18 CARRY4, no DSP |
| TR10 1 um | **784 cells / 1.080 mm²** (13.2% sequential) = 20.4% of the 5.307 mm² CPU | **623 cells / 0.956 mm²** (29.8% sequential) = 18.0% of the CPU |

Flows: `work/syn_mac_xc7.ys`, `work/syn_mac_asic.ys` (wrappers `work/mac/mac_array.v` /
`mac_serial.v` fix `IMPL`). Yosys `check` reports 0 problems, no latch or memory is inferred, and
the inferred state matches the RTL bit for bit (37 / 74 registers).

**What the numbers change.** The `serial` variant was expected to be about a third of the array on
1 um; it is 11.5% smaller in cells and 11.5% in area, because its 37 extra flip-flops (3.85 kum²
each in this library) eat most of the multiplier saving. Its real advantage is the ~160 fewer
combinational cells (routing, and a shorter critical path), not silicon. So on 1 um the choice is
**software multiply vs. `serial`, not `array` vs. `serial`**: at 20% of the CPU area the MAC must be
justified by a measured DSP kernel, which is what `work/mac/` still owes (MEMORY.md).

### 9.8 Storage and multiplier policy per process (measured)

The zero page is **system memory, not CPU state**: §9.6 only translates addresses, it never stores a
byte. Keeping it off-die costs zero area and is free as long as there is a memory bus. The question
is what happens on the open PDKs, so all of it was measured (flows: `work/syn_pdk_compare.ys`,
`work/syn_mac_xc7.ys`, `work/syn_mac_asic.ys`; yosys 0.68, one fresh process per block because ABC
is not state-free across blocks).

| Block | TR10 1 um | sky130A `hd` | gf180mcuD `mcu7t5v0` | ihp-sg13g2 |
|---|---|---|---|---|
| CPU `nl6502_flat` | 3300 cells / 4.957 mm² | 3245 / 0.0261 mm² | 3410 / 0.0740 mm² | 3588 / 0.0479 mm² |
| MAC `array` | 784 / 1.080 mm² (**20.4%**) | 603 / 0.00500 (**19.2%**) | 783 / 0.0168 (**22.7%**) | 737 / 0.00891 (**18.6%**) |
| MAC `serial` | 623 / 0.956 mm² (18.0%) | 534 / 0.00431 (16.5%) | 581 / 0.0137 (18.5%) | 596 / 0.00864 (18.1%) |
| 256 B zero page as flip-flops | ~7.9 mm² (**150%**) | - | - | - |
| 256 B zero page as SRAM macro | no macro in PDK | 0.168 mm² (**640%**) | 0.147 mm² (**200%**) | 0.0176 mm² (**37%**) |

Measured sources of the last two rows: 2048 bits x 3849 um² (the TR10 DFF area, from the `serial`
MAC's 74 DFFs = 284833 um²) for the flip-flop form; the smallest >=256x8 macro of each PDK
(`sram_1rw1r_32_256_8_sky130` 376.48x446.235 um, `gf180mcu_fd_ip_sram__sram256x8m8wm1`
431.86x340.88 um, `RM_IHPSG13_1P_256x8_c3_bm_bist` 236.8x74.1 um; LEF `SIZE` cross-checked against
the `.lib` `area` of each top cell, they agree to the last digit).

**What the numbers say (and where the intuitive rule is wrong).**

- **"External above 0.5 um, on-die below" does not survive measurement.** The deciding quantity is
  `macro_area / CPU_area`, and it is not monotonic in feature size: the CPU is 5.3 mm² at 1 um and
  0.026 mm² at 130 nm, while SRAM macros scale much more slowly. On sky130 the smallest 1 kbyte
  OpenRAM macro is **6.4x the whole CPU**; on gf180mcu 2.0x; on ihp-sg13g2 (IHP's own compiler,
  236.8x74.1 um for 256x8) only 0.37x. Ironically the *1 um* die is the one where a 2 kbit macro
  would be cheapest relative to the CPU (~0.1 mm² of bitcells at 40-60 um²/bit, i.e. ~5%) - but
  TR10 ships no SRAM macro, and a hand-built one is a separate project.
- **Never build the zero page out of flops**, on any process: 1.5x the CPU on TR10, and the same
  order everywhere else.
- **If a macro is paid for, buy the width not the depth check**: the measured scaling is roughly
  proportional to bits, not periphery-dominated (sky130 32x256 -> 32x512 is 1.7x; sg13g2 256x8 ->
  512x8 is 1.5x, -> 1024x8 is 2.8x). An earlier claim in this file that the periphery dominates at
  2 kbit was wrong.
- **On-die zero page is a single-chip-DSP decision, not a PPA one.** It only makes sense where the
  whole system is one die and the macro ratio is below ~0.5 (measured: ihp-sg13g2 only). With a
  memory bus, external RAM wins by definition: it costs zero area.
- **The MAC is worth integrating on all four**, at 16-23% of the CPU with either implementation, and
  it does not scale the CPU at all (it is outside the netlist, §9.7). `serial` is 11-23% smaller than
  `array` depending on how expensive a flip-flop is in that library (TR10 11.5%, sky130 16%,
  gf180mcu 23%, sg13g2 3%) - the array's advantage is cycles, and on FPGA it costs no LUTs at all
  because `synth_xilinx` infers a DSP48E1.
- **Register-model fit**: the MAC is three 8-bit registers plus a 16-bit accumulator with a single
  read port, so it can sit directly on an `aw=8, dw=8` SRAM/register-file macro, and the coefficients
  can live in the same zero page that the CPU addresses - no second port, no dual-clock crossing.

### 9.9 Zero page as a register file: escape opcodes + bus stealing (implemented)

Motivation is a cycle count, not an idea: `ZP[$20] += ZP[$21]` costs 11 cycles on this CPU
(`LDA $20` 3 + `CLC` 2 + `ADC $21` 3 + `STA $20` 3), and a compiler emits that shape everywhere. But
§9.2 shows the price of the honest route: a *single* new instruction (`STZ`) needs a PLA row, a data
path and a golden trace that does not exist. So the new instructions live **outside the netlist**:

1. the CPU executes a legal **escape opcode** from the NOP family (2 bytes, reads its operand, never
   writes, measured below);
2. a coprocessor decodes it from `SYNC` + the data bus, the way §9.6's window sniffs JSR/RTS;
3. it pulls the CPU's `RDY` low and performs the operation with **its own bus cycles**;
4. it releases `RDY`; the CPU continues at the next opcode, having never seen a non-6502 instruction.

The model stays bit-exact by construction, so both yardsticks are untouched by definition. The cost is
a rule that must be written down: **these instructions are defined by the coprocessor's microcode, not
by the netlist, so they can never be validated by netlist cosim** -- only by the coprocessor's own
reference model plus a golden trace in which `RDY` actually moves (below).

**Flags cannot come from outside.** `P` lives inside the CPU and nothing on the pads writes it. A
comparison in the coprocessor would have to be read back with `BIT` (4 cycles) or `LDA` (3) before it
can affect a branch, i.e. `CMPZ $21` + `BIT` + `BMI` >= 11 cycles against 8 for the CPU's own
`LDA $20 / CMP $21 / BCC` -- and the 16-bit case is no better. Therefore **every flag-producing
instruction (`CMPZ`, `CMPW`, `BLT/BGE/BLE/BGT`) belongs inside the netlist** where `P` is, and the
coprocessor only does operations that produce a **memory** result. This split is the design rule, not
a preference.

#### 9.9.1 What `RDY` actually does (measured, `work/trace_rdy.c` + `analyze_rdy.py`)

Nine scenarios, each stalling a read, a write, an `INC zp` write pair and an opcode fetch, at both
phases (`out/trace_rdy_report.txt`). The trace format is byte-identical to `trace.c`'s (md5 match on
the same RAM), so these are ordinary `.nodes` records.

| Question | Measured |
|---|---|
| when does `RDY` low take effect | at a **phase boundary**: pulling it at phi1 stops that half; the address latch keeps the old value, and the same `(AB,R/W)` pair is presented again on every phi2. Pulling it at phi2 does not abort an access already on the bus. |
| is the bus stable while stalled | yes, one address, one R/W, repeated each phi2 (20 repeats in a 40-half stall). `cp1`/`clk2out` keep running: RDY stops the *state advance*, not the clock. |
| does internal state survive | yes: 0 of 410 latch bits change in 7 of 9 scenarios; the other two differ in 4 bits, all clock-phase / RDY-chain nodes (`n387`, `notalu0`, `notRdy0.delay_559`, `q_n1170_661`). No PC/IR/AB/R/W/S/P bit moves. `A`/`P` as *decoded from the bus* follow the repeated read -- a bus view, not a register write. |
| after release | the interrupted read **completes with the current bus data** and the instruction is not executed twice; a fetch stall re-presents the fetch (`SYNC` stays high, `IR` unchanged). |
| read vs write | a write already at phi2 lands and is not aborted (and a stalled write is re-issued once per phi2 -- idempotent for RAM); a write that has not reached phi2 is simply **deferred** until after release. |

So a peripheral *can* steal bus cycles, but it can only start a write; it cannot cancel one. That is
why the escape opcodes are NOPs: there is never a pending write to cancel.

#### 9.9.2 The escape opcodes (measured write-free, `work/opcode_bus.c` + `analyze_opcode_bus.py`)

All 65536 bytes of RAM diffed around each run, plus the cycle-by-cycle `(address, R/W)` list:

| opcode | shape | cycles | bus activity | writes |
|---|---|---|---|---|
| `$04 $44 $64` | NOP zp | 3 | fetch, operand fetch, **real read of `ZP[operand]`** | 0 |
| `$80 $82 $89 $C2 $E2` | NOP # | 2 | fetch, operand fetch (PC only) | 0 |

`$04/$44/$64` reading the operand address is a gift: the coprocessor gets the source byte **for free**
from the CPU's own cycle.

#### 9.9.3 Instruction set (v1)

Every instruction is 2 bytes: escape opcode + one zero-page operand. A destination pointer `D`
(8 bit, inside the coprocessor, set by `LDZ`) supplies the second address, so no instruction needs a
third byte -- the CPU would otherwise fetch it as an opcode.

| opcode | mnemonic | shape | semantics | program cycles (measured, §9.9.6) |
|---|---|---|---|---|
| `$04` | `LDZ zp` | NOP zp | `D <- zp` | 3 |
| `$44` | `ADDZ zp` | NOP zp | `ZP[D] <- ZP[D] + ZP[zp]` | 6 |
| `$64` | `SUBZ zp` | NOP zp | `ZP[D] <- ZP[D] - ZP[zp]` | 6 |
| `$80` | `MOVZ zp` | NOP # | `ZP[D] <- ZP[zp]` | 4 |
| `$82` | `INCW zp` | NOP # | `ZP16[zp] <- ZP16[zp] + 1` | 6 |
| `$89` | `DECW zp` | NOP # | `ZP16[zp] <- ZP16[zp] - 1` | 6 |
| `$C2` | `ADDW zp` | NOP # | `ZP16[D] <- ZP16[D] + ZP16[zp]` | 8 |
| `$E2` | `SUBW zp` | NOP # | `ZP16[D] <- ZP16[D] - ZP16[zp]` | 8 |

(The RTL and the C reference agree on this map; an earlier draft of this table had `MOVZ` on `$44`,
which is what the first RTL decode used -- the map above is the one that is implemented and measured.)

Against the software forms: `ADDZ` 6 vs 11, `MOVZ` 5 vs 6 (**and `A` stays live**, which is the real
win -- it removes the `PHA`/`PLA` pairs around a live accumulator), `INCW` 7 vs 13-16,
`ADDW` 9 vs ~24. The `*W` ops are **two 8-bit passes through one 9-bit adder with a registered
carry**; there is no 16-bit datapath.

`RDY_MODE` is the one unverified knob (see 9.9.5): 1 also stalls the operand cycle, 0 assumes `RDY`
acts in the cycle it is driven. The measured semantics (9.9.1) say a boundary effect, so the
`RDY_MODE=0` + dummy-read column is the predicted one; the parameter exists so the choice is a
constant, not a rewrite.

#### 9.9.4 Cost and verification

| | value |
|---|---|
| TR10 1 um (`work/syn_zpalu.ys`), `RDY_MODE=0` (default) | **439 cells / 0.685 mm²** = 12.2% / 12.9% of the CPU, 55 DFF |
| xc7, `RDY_MODE=0` | 55 FDRE, 89 LUT, 28 MUXF, 8 CARRY4 |
| structure | 8 states (3 bit), one 9-bit adder, `D`/`zp`/four operand bytes/carry = exactly the 55 inferred flops |
| TB (`work/mac/tb_zpalu.v`) | `checks=61889 errors=0` in 4 configurations (both `RDY_MODE`, with and without the dummy read); compares the **whole zero page after every instruction** and the exact bus transaction list |
| mutation check | 5 mutants (ADDZ writing `ZP[zp]`, dropped INCW carry, MOVZ clobbering `D`, `hold` tied low, inverted SUBW borrow) all FAIL -- and the first RTL version really did have a `hold` bug that the TB caught |
| yosys `check` | 0 problems, no latch, no memory |

#### 9.9.6 First golden trace: the coprocessor inside the C reference (implemented)

The verification chain §9.9.5 item 0 demands is now built: the coprocessor exists twice -- as RTL
(`work/mac/nl6502_zpalu.v`) and as a C state machine inside the switch-level simulator
(`work/zpalu_c.c`), attached through a 22-line hook in `perfect6502.c`
(`work/perfect6502_peripheral_hook.patch`, the clone under `src/` is not committed). The C side drives
`rdy` (node 89) itself, performs its accesses on the same `memory[]`, and logs every bus transaction.

**The stock simulator is untouched when the peripheral is off** (this is the rule that makes the
trace trustworthy):

```
fcc11df4d837f46b7c469ccf5043c145  work/out/a20k.nodes   (AllSuiteA, 20 k cycles, committed file)
fcc11df4d837f46b7c469ccf5043c145  pristine model + trace.c
fcc11df4d837f46b7c469ccf5043c145  patched  model + trace.c
fcc11df4d837f46b7c469ccf5043c145  patched  model + trace_zpalu --no-zpalu
```

and on the golden program's own image all four paths agree (`5d875627…`, 321 records x 216 B, `.arch`
also identical). With the coprocessor on, the trace differs (`5db59bc3…`) -- as it must.

**The cycle table in §9.9.3 is now measured on the netlist, not predicted**, and it settles the open
question: the freeze happens on the cycle in progress (**`RDY_MODE=0`**), the hold window is the steal
cycles only, and **two half cycles per stolen bus cycle** (one whole cycle) is the minimum that works
-- with one half cycle the CPU runs ahead and the instruction is skipped (`57 halves / 7 violations`
vs `56 halves / 0` for n=2; n=3/4 only cost more cycles). Both the RTL and the wrapper now default to
`RDY_MODE=0`; with `RDY_MODE=1` the C model latches the **opcode** as the operand and writes `$EA`
into the window (`dummy_read_bad=2`), so the old default was not conservative, it was wrong.

**The RTL replays the golden log exactly.** `work/mac/tb_zpalu_replay.v` reads
`out/zpalu_trans.txt` (`I`/`T`/`Z` lines) plus the program image and drives `nl6502_zpalu` through all
28 transactions of the reference: `ZPALU-REPLAY: PASS`, 456 checks, 0 errors, 6 coprocessor-written
bytes and 250 untouched bytes verified; corrupting one `T` byte makes it `MISMATCH … FAIL`.

Regenerate (also documented in `work/out/zpalu_report.txt`):

```bash
cd src/perfect6502 && make perfect6502.o netlist_sim.o && cd ../..
cd work && cc -O3 -I../src/perfect6502 -o /tmp/trace_zpalu trace_zpalu.c zpalu_c.c \
   ../src/perfect6502/perfect6502.o ../src/perfect6502/netlist_sim.o
/tmp/trace_zpalu - 0 160 out/zpalu 400 --log out/zpalu_trans.txt --save-image out/zpalu_prog.bin
cd mac && iverilog -g2012 -o /tmp/r.vvp -s tb_zpalu_replay tb_zpalu_replay.v nl6502_zpalu.v \\
  && vvp /tmp/r.vvp +log=../out/zpalu_trans.txt +image=../out/zpalu_prog.bin
```

Cost with the shipped default (`RDY_MODE=0`): **433 cells / 0.680 mm²** on TR10 (the identical
netlist elaborated through `chparam` instead of the wrapper gives 439 / 0.685 -- that +-1.4% is this
flow's own spread, not a design change); xc7 **55 FDRE / 89 LUT / 28 MUXF / 8 CARRY4**.

#### 9.9.5 Open items (honest)

0. **A new *branch* instruction cannot be modelled at L2 at all.** `work/branch_probe.py` located the
   whole condition network -- flags `N=v[69]`, `V=v[1625]`, `C=v[32]`, `Z=v[627]`; the selected-flag
   node `n[620]`; the branch-taken node `v[1544]` (`#BRtaken`, **active low**) = `flag XOR ir5`; PLA
   rows `op-T2/T3-branch`, `op-branch-done` -- and then showed that **`v[1544]` has no consumer the
   extraction resolves**: its only readers are `v[586]`, `v[1085]`, `v[1172]`, `q_n270_922`
   (latch 230), `q_notR0_1365` (latch 321), none of which feeds a latch that reaches the address bus.
   Forcing `v[1544] = 0` (taken) on a *not-taken* trace changes 38 records and **zero address-bus
   bits**; the model's address bus is `trace ab(k-1)` on 80/80 records. The reason is the same 183
   residual inputs as everywhere else: `pipeT2out = resid_in[2]` and `pipeT-SYNC = resid_in[52]` are
   the instruction-length/T-state outputs, and they are **trace inputs, not computed**. So
   `BLT/BGE/BLE/BGT` is an **extractor task, not a `FEAT=` task**: no node patch can reach the PC.
   Had it worked, the opcode cost was already unacceptable -- the branch decode class accepts *only*
   the eight legal branch opcodes, so signed branches would have to **replace** `BVC/BVS/BCC/BCS`
   and break every existing binary (`src/klaus`, `AllSuiteA`, the MAC test programs). Same blocker
   applies to the reserved `PLANNED` name `bra`. `CMPZ`/`CMPW` die with it (they only exist to feed a
   branch).
   Consequence for verification in general: **any feature that changes instruction length or the
   program counter must appear in both the RTL and the C reference at the same time** -- the golden
   trace has to be produced with the peripheral already in the simulator's memory handler
   (`perfect6502.c`'s `handleMemory`), not with the stock one. That is the next milestone for §9.9,
   not "model the residue".
1. **`RDY_MODE` is not settled.** Only the bus protocol is verified; the coprocessor has never been
   wired to the real core, and the core cannot execute a program (SPEC §9.7), so the integration test
   is the next milestone and needs the SoC harness, not just a TB.
2. **`SYNC`/`din` alignment** belongs to the SoC: `SYNC` is high a half cycle before `din` carries
   the opcode; the coprocessor assumes a whole-cycle view sampled at phi2.
3. **Opcode budget.** `$64` used to be reserved for `FEAT=stz` in §9.2; it is now `SUBZ`'s escape.
   This costs nothing: with `MOVZ` in the ISA, `STZ` is subsumed (`MOVZ` from a zero cell, or a
   `CLRZ` on one of the spare immediates), so that feature loses a customer rather than a slot.
   `$04/$44/$64/$80/$82/$89/$C2/$E2` are now taken and must not be reused.
4. **Deferred with numbers, not opinions.** `LDA (zp)+` is a wash: pointer write-back 2 cycles ~
   `INY` 2, so its value is freeing `Y` and dropping the 256-byte wrap epilogue, not cycles. A 16-bit
   `EAR` would cut `(zp),Y` from 5 to 4 in every sample fetch (about -15% on the FIR inner loop), but
   it changes cycle counts and the two yardsticks do not measure cycles, so it needs a reference
   model of its own -- after the coprocessor is integrated.

#### 9.9.7 The RTL model does **not** honour `RDY` -- measured, and it blocks CPU-side co-sim

The switch-level netlist does stall (9.9.1), and the C reference therefore implements the coprocessor
correctly (9.9.6). The **extracted L2 model cannot**, because the pad was never turned into a boundary
input:

```
gen/nl_cloud.v:2295   assign n[89] = ~1'b0;        // rdy: constant, not an input
gen/nl_cloud.v:931    assign n[958] = ~((n[89]));  // 958 = 0 forever
gen/nl6502_seq.v:1086 cn_89 = ~1'b0;               // v[89] = rdy exists at :3012 but no equation reads it
```

`work/gen_rdy_cosim_tb.py` + `work/analyze_rdy_cosim.py` drive `rdy` from the trace's own node 89 and
compare; the result is unambiguous:

| check | result |
|---|---|
| driving `rdy` from the trace vs tying it high, same trace, same `resid_in` | **exactly one node changes: 89 itself** (base 17025 vs 17105 = the 80 pad bits; s1 17886 vs 17896 = the 10 stalled pad bits) |
| force `rdy`=0 for a whole run | nothing but the pad moves (`+tie=1`: 17105 -> 17105 apart from the pad) |
| nodes 248/958 | wrong **exactly as many halves as `rdy` is low** (10/10, 40/40, 0 on the no-stall control) |
| address bus during the freeze | never the trace's value: the seq core leaves it at `$FFFF` from half 14 in *every* scenario including the control, so there is no resume point to compare; the flat core's is undefined |
| alignment (is the bench broken?) | no: node 89 has **0** mismatches in all ten runs, and the first divergence is at half 1, long before the first stall at half 16 |

So `nl6502_buf`-level RDY behaviour is **not modelled at all** -- the port only drives the observed pad
bit. To make CPU+coprocessor RTL co-simulation possible, the extractor must (a) classify node 89 as a
cloud/buf **boundary input** like `res/irq/nmi/so/clk0` instead of `~1'b0`, and (b) restore node 248's
depth-1 pull-down in `nl_buf` (the seq core still has it; the flat core lost it, which is the same
"115 of 123 push-pull nodes drop the pull-down" limitation as a concrete defect). That is an
**extractor task, not a testbench task**, and it is now the single blocker for CPU-side co-sim of
§9.9.

**RESOLVED for node 89 (extractor fix, `work/gen_cloud.py` + `work/nl.py`).** External control pads
(`clk0, irq, nmi, res, rdy, so`) are now boundary inputs by rule instead of computed nodes:
`nl_cloud.v:34 assign n[89] = st[29]` (was `~1'b0`), the seq core gets `v[89] = rdy` and the equation
that reads it, and the flat core's `c_in[29] = nd[89]`. Gates: with `rdy` high the behaviour is
**byte-identical** to the baseline -- 15557 / 1878 unchanged *and* the per-half RTL dump
(16 AB + 410 latch bits x 80 halves) md5-identical (`e3d49f75…`), `force_pair.csv` identical to HEAD.
With `rdy` driven from the trace, the model now **reproduces all nine golden stalls**: one address for
the whole window and the correct `(AB,R/W)` per phase (s1 4001/R, s2 0010/R, s3 4003/R, s4
0011/W then 4004/R, s5 0010/R, s6 0010/W then 4006/R, s7 FFFD/R, s8 4000/R, s9 0010/R). It still does
not freeze in the *free-running 80-half* co-sim, and that is not an RDY property: the PC/AB path is
already lost by half 14 with or without RDY (the documented 5.73%).

**Node 248's pull-down** (`work/pp_extract.py`): the missing depth-1 term is restored
(`y[24] = up & ~198`, and 248 == ~198 in 55721/55721 records across 22 dumps, so this is netlist truth,
not fitting). Effect: 248 wrong 80/80 -> **0/80** in the flat core; unchanged in the seq core because
248 sits in the frozen dynamic-node group (below); synthesis **-292 cells / -0.350 mm2 (-6.6%)** on
TR10 because the factor lets ABC drop dominated SOP terms (change 1 alone had cost +19 cells -- a real
pin is not free).

**Third defect, found and NOT yet fixed (the next task):** the 13 dynamic/charge nodes are assigned
only inside the `if (load)` branch, so `gen_seq.py`'s `l_items` list is always empty and the
`loop_q`/`emit_loopq` path is dead code; nodes 248, 534, 741, 801, 898, 1068, 1201, 1263, 1331, 1698
stay frozen at their load value for the whole run, and 248 appears in 7 enable/precharge terms of the
latch array, which is exactly why the sequencer never sees RDY. A throwaway probe that moves those ten
equations into the settle loop gives **free-running 15557 -> 15557** and **teacher-forced 1878 -> 1878
(5.73%)**, with 248 errors 10 -> 0 (s1) and 40 -> 2 (s9). That is a scheduler change and it is the
next commit, not part of this one.

Until then the honest status of the coprocessor is: **silicon semantics verified against the netlist'
s own C model (the authoritative reference), RTL verified transaction-by-transaction against that
model's log, but the RTL *pair* (CPU + coprocessor) cannot be co-simulated.**

### 9.10 Architectural contract vs node fidelity (gate 4, and a correction)

The "trust the synthesis" plan re-scoped the comparison from 1725 nodes to the 26 signals that any
system actually depends on: `ab0..15`, `db0..7`, `rw`, `sync`, sampled once per phi2 memory-access half
(each phi2 detected by the model's own `clk2out` node 421, which matched the trace in every half of
every trace). Instruments: `work/gen_pad_cosim.py`, `work/analyze_pad_cosim.py`,
`work/gen_pad_corpus.py`.

| trace | halves | phi2 samples | contract mismatches | contract % | node % |
|---|---|---|---|---|---|
| `m2` (AllSuiteA, 80 halves) | 80 | 1040 | 650 | 62.50% | 10.39% |
| `klaus` (functional test, 600 halves) | 600 | 7800 | 5632 | 72.21% | 12.58% |
| `sweep256` (230-opcode sweep, 600 halves) | 600 | 7800 | 5744 | 73.64% | 13.44% |
| **total** | 1280 | 16640 | **12026** | **72.27% wrong (27.73% correct)** | 12.85% wrong |

**This contradicts the prediction made when the gate was set up** ("contract fidelity will be far
better than 91.1%"). It is worse -- and it is worse for a specific, already-measured reason: the
first contract failure is the address latch holding the *previous* address (`m2` half 8, `ab0`, with 7
of 16 ABL/ABH bits stale, one per wrong pad), and the same instrument had already shown that on the
no-stall control `AB_rtl(h) == AB_trace(h-1)` in **399/399** halves. That suggested the model might be *registered one half cycle late*, which would have made most of the
72.27% an alignment artefact. **It has now been measured and refuted** (`--align N`, N = -2..+2):

| N | -2 | -1 | **0** | +1 | +2 |
|---|---|---|---|---|---|
| contract wrong / 16640 | 12491 | 12018 | **12026** | 12547 | 12549 |
| phase node 421 in phase | 1277/1277 | 0/1280 | **1280/1280** | 0/1280 | 1278/1278 |
| 1527-node wrong, `m2` | 23523 | 21470 | **10826** | 22471 | 24322 |

`N = 0` is the right convention, pinned three ways: the model's own `clk2out` is in phase in
**1280/1280** halves at 0 and **antiphase** at ±1; the node vector is twice as good at 0; and the `ab`
count is *provably immovable* by a half-cycle shift, because the golden address bus is identical at
`h` and `h-1` on every phi2 sample (the 6502 changes the address at the phi2→phi1 boundary). The
earlier "`AB_rtl(h) == AB_trace(h-1)` in 399/399" note does **not** reproduce and is withdrawn
(`399` is also the node id of `ab11` -- that figure was almost certainly that confusion).

**So the misses decompose by cause, and only one cause is the CPU:**

| class | wrong / samples | cause |
|---|---|---|
| `ab` (16 pads) | 7164 / 10240 (69.96%) | **real defect**: the 16 address-latch bits stop following at half 7 (`m2`, `sweep256`) / half 3 (`klaus`), collapse to all-zero, and the pads then read `0xFFFF` on 34/40, 297/300, 294/300 phi2 halves. Not a capture slot -- all 16 bits freeze and zero out; what the chain needs is the `L1_BUS` precharge/evaluate pair, not a new slot. |
| `db` (8 pads) | 4843 / 5120 (94.59%) | **instrument, not CPU**: the 8 db pad nodes are assigned `din[i]` (they echo the tester, the CPU's output is not in the compared set), and `gen/nl6502_seq.v` writes `dout_r[node]`/`oe_r[node]` into an 8-bit reg, so `dout`/`oe` are `x` forever and the harness poisons `mem[0xFFFF]`. From the first write half every later db sample is `x`. **This class currently measures the testbench.** |
| `rw`, `sync` | 19 / 1280 (1.48%) | `rw` exact on `m2`/`klaus`; `sync` is one half cycle late *as a waveform* (0/80 vs 24/80 over all halves at N=-1 vs 0) but that cannot move a phi2 sample. |

Actionable order from this: (1) fix the pad export in `gen_seq.py` so `dout`/`oe` come out of the node
numbers correctly and the db pads are a wired-OR, then the data bus becomes measurable at all; (2) give
the address-latch chain the L1 precharge model; (3) `sync`'s capture slot if its waveform matters.

Two facts that do survive the skew question: `rw`/`sync` are exact on `m2` (0/40, 0/40) but not on
`klaus` (`rw` 0/300 - i.e. no phi2 sample matches), which itself smells of the same offset; and the
`db` pads are **not in the 1725-node compare list at all** (they are model inputs, `v[db]=din`), so
this gate is the first one that measures them -- 208/219 of the `m2` db mismatches are `x`, i.e. the
model's data bus is undriven where the trace has a value.

### 9.11 Are the synthesised netlists what we simulated? (gates 1 and 2, answered)

**Gate 1 -- proven equivalent, all three blocks, in one SAT sweep each.** Each flow regenerates the
mapped netlist with the project's own commands (`synth -flatten`, `read_liberty -lib`, `dfflibmap`,
`abc -liberty`), miters it against the same RTL (`miter -equiv`, `chtype -set $eq t:$eqx` so no `x` can
match an `x`), and runs `sat -seq 4 -prove-skip 1`. Every input is a free miter input -- for the CPU
that is 610 bits including **all 183 `resid_in`** and all 410 `q_init`, no trace and no assumption about
the residue. Controls: gold-vs-gold passes, one flipped cell fails.

| block | cells (DFF) | vars / clauses | cones | verdict |
|---|---|---|---|---|
| CPU core | 3300 (423) | 444253 / 1158717 | 7/7 proven, 0 skipped | **equivalent** |
| MAC `array` | 802 (37) | 46136 / 122693 | 3/3 | **equivalent** |
| MAC `serial` | 615 (74) | 38681 / 101626 | 3/3 | **equivalent** |
| ZP-ALU | 431 (55) | 30680 / 80827 | 6/6 | **equivalent** |

So the answer to "can we trust what synthesis produces" is: **yes, the gate-level netlist is the plane
core we simulated, bit for bit** -- the risk was never in `abc`.

**Gate 2 -- the risk is X, and it is now measured.** In the shipped model (`nl6502_seq.v`) X never
reaches an output except `dout`/`oe` (see the bug below). In the flat plane core it does:

| model | X at half 1 | max X | ever-X of 410 | X on outputs | cosim errors |
|---|---|---|---|---|---|
| flat core | 146 | 224 (half 14) | **245** | `ab[15:8]`, `sync`, 8 db pads (78-80 of 80 halves) | 52091 |
| `nl6502_seq.v` (shipped) | 0 | 21 (half 57) | 44 | only `dout`/`oe` (model bug) | 10826 |

245 of 410 latches can be X, and the pads that carry them (`ab[15:8]`, `sync`, the data bus) are X in
almost every half. A two-valued netlist must pick 0/1 there; gate 1 proves the pick is the correct
two-valued function, so this is **information loss, not a mapping error** -- but it is exactly the
"simulation says one thing, silicon does another" failure mode, and it must be closed by `q_init`
constraints (FPGA) or a reset (ASIC). MAC and ZP-ALU are X-free from the reset edge on (0 state-X,
0 output-X, 0 RTL-vs-netlist differences in every cycle after it).

**Two real bugs found on the way, both recorded not fixed:**
1. `gen/nl6502_seq.v` uses *node numbers* as bit indices on `reg [7:0]` (`dout_r[82]`, `oe_r[1005]`),
   so `dout`/`oe` are X forever in the shipped model. Anything that reads the data bus through `dout`
   in that model is reading X.
2. The CPU model has 13 registers outside the load path (`loop_q`) and **two real combinational loops**
   (`nl_buf.v` 25 cells, `nl_cloud.v` 4 cells); a free-start miter fails gold-vs-gold because of them,
   which is why the proof needs the design's own `load` to establish the base state. No stronger
   statement than §2 exists for that model.
3. §7's X numbers (123 of 410, 34590) are stale: the shipped bench on the current files gives
   146 / 224 / 245 and 52091 for the flat core.

### 9.12 Pad export fixed: the data bus is measured for the first time

`gen_seq.py` had three defects stacked, and the first one hid the others: `pad_wire()` looked for
`wire do_dn0 = ...` but the flat core emits `assign do_dn0 = nd[1072];`, so the pattern never matched and
the `else` returned `1'b0` -- **every pad export was a constant**. On top of that the export loop used
the pad *node* as the bit index (`dout_r[82]`, ... `dout_r[1591]`: all 16 writes out of range for
`reg [7:0]`), and the pad node itself was `v[db<b>] = din[k]`, the device level only, instead of the
wired-OR the real pin is.

Now `dout_r[b] = ~do_dn<b>`, `oe_r[b] = do_up<b> | do_dn<b>`, `v[db<b>] = dn ? 0 : (up ? 1 : din[b])`,
with the bit indices taken from `name_table.csv` and **asserted** against the flat core's
`do_dn<k>`; `pad_wire()` exits instead of degrading to a constant.

| gate | before | after |
|---|---|---|
| free running | 12694 | **10826** |
| teacher forced | 1829 | **1829** (and `force_pair.csv` byte-identical: 0 of 32800 transitions moved) |
| contract wrong (3 traces, 16640 phi2 samples) | 12026 = 72.27% | **9641 = 57.94%** |
| `ab` | 7164 / 10240 | **7164 / 10240 (bit-identical -- untouched)** |
| `db` | 4843 / 5120 (92.7% of them `x`) | **2468 / 5120, 0 `x`** |
| `rw` / `sync` | 13 / 6 | **4 / 5** |

The free ruler moved and it is explained, not excused: 210 of 1527 nodes changed, **all downward, none
worse** (-1868), and splitting the patch shows the whole movement comes from the harness loop
(`mem[ab] = dout` -> `din = mem[ab]`) becoming well-defined: export-only gives 10798 (-1896), pad
equation only gives 12694 (+-0, because `mem` is still poisoned while `dout` is x). Those 210 nodes
were x-tautologies created by the bug.

**What `db` means now**: 0 `x`, a real level comparison. 2349 of the 2468 misses are on *read* halves
and are the address chain's fault (the harness answers every read out of `mem[0xFFFF]`); 119 of 296 on
*write* halves are wrong, i.e. **59.8% of the CPU-driven pad samples are right** -- the first genuine
measurement of the CPU's own data output in this project, and independent of the address chain.

### 9.13 The address-latch chain is not precharge-shaped: L1 stops here

Following 9.12 the obvious next target was the class that owns 70% of the contract misses: the 16
address-output latches (`ABL0..7` 153 107 707 825 364 1513 1307 28, `ABH0..7` 1062 907 768 92 668
1128 289 429), which leave the trace at half 7 (`m2`, `sweep256`) / half 3 (`klaus`) and collapse to
all-zero. `work/gen_l1_ab_group.py` scoped the chain from the netlist with the *same* criterion that
produced the 32-node bus group (rail device gated by a clock-chain node, no static pull-up):

| test | result |
|---|---|
| chain nodes (discovered from the 16 `ab` exports, 2 netlist steps = 97 nodes) with such a device | **0** |
| of the 16 storage latches: rail devices of any kind | **0** |
| the same criterion over all 1725 nodes | **32** -- bit-for-bit the existing bus group, i.e. **saturated** |

So there is no first sub-phase step to take: the latches' only two devices are pass gates (data gate
`ADL/ABL`, `ADH/ABH`, and the `cclk` gate), and the `cclk` gate lands on a *second dynamic node*
(`q_cclk_*`), which is cross-tied to the latch -- a charge-sharing bistable, not a precharge. In the
extracted equations the difference is visible in one line: the bus group has `cclk` **bare** in `up`
(31/31, so the sub-phase can write `1'b1`), the address latches have it 16/16 only **ANDed with a
partner** (`up41 = (gin[208] & d[62]) | (gin[318] & q[260])`), i.e. it copies an unknown.

`L1_AB` exists as a sub-switch defaulting to `L1_BUS`, its generated group has **0 rows**, and the
emitted model is byte-identical (`md5 2d83a934…`) in five switch settings -- both rulers, the contract
gate and the area are what they were (10826 / 1829 / 9641 of 16640 / 3149 cells).

**Falsification, because "it does nothing" must be measured, not assumed.** Forcing the borrowed
precharge onto the 16 latches anyway: free 10826 -> 10586 and contract 9641 -> 9193 *look* like a gain,
but the teacher-forced ruler goes **1829 -> 2681 (5.58% -> 8.17%)** and every one of the +852 new
errors is inside the class being "fixed" (each latch 1-12 wrong transitions -> 42-76 of 80). The
contract gain is one pad bit (`ab9`) moving from stuck-at-1 (613/640 wrong) to stuck-at-0 (17/640) --
the luckier constant, not a computed address. Gate fails, mechanism not shipped.

The remaining candidates for that 70%, in the netlist's own terms, are none of them L1-shaped: the
cross-gated `ABL`<->`q_cclk` pair is a *ratio* problem (continuous time, bistable resolution); 9 of the
16 pads are ratioed one stage later; and 7 of the 16 latches sit in slot 2 while the pads they drive are
committed from slot 0/1 (and slot moves on this chain already measured as losses, 9.10).

### 9.14 ASIC power-up: a POR that reuses the verified load mux (solved, and proven)

The problem (9.11): `nl6502_synth_ff.v` has **no reset on any of its 423 flops**; the only defined
state comes from the simulation hook `load` + the 410-bit `q_init`, which is not a mechanism in silicon.
The fix deliberately does **not** add 423 reset flops -- that would change the state function that
gate 1 proved equivalent. Instead `work/soc/nl6502_por.v` drives the core's **existing** `load` mux:

```
always @(posedge clk or negedge res) if (!res) cnt <= 0; else if (cnt != N) cnt <= cnt + 1;
assign done = (cnt == N);
assign load = res & ~done;          // N edges, then off for good
```

`load` is off while `res` is low, so the chip's own reset path runs exactly as it does today and the POR
only pins the state down at the end of it. `load` is combinational on the *pre-edge* counter, so no
deassertion race can skip it.

**The init vector is derived, not typed**: record 0 of `out/m2.nodes` (the state `initAndResetChip()`
reaches when it releases `res`), generated by `work/soc/gen_por_init.py` into `work/soc/por_init.v`.
Verified four ways -- 410/410 agreement with `map_synth.csv` and with the `q_init` literal already in
`gen/tb_cosim.v`; record 0 re-derived under **5 different memory images** is identical
(`md5 f8e638ff…`), so the vector does not depend on the program; and evaluated against the model's own
equations it is a **fixed point** (1534/1534 cloud outputs, 48/48 buffered outputs).

**Evidence.**

| check | result |
|---|---|
| 3 starting states (all-`x`, all-zero, pseudo-random 410 bits) x 2 init sources | state after POR **bit-identical** in all 8 runs, hamming distance 0 to the golden vector |
| smallest N | **1** (a synchronous constant write of 410 bits); N=2,4,8 give the same vector, SAT-checked. Default 4 is margin for the async `res` release, not function |
| formal, whole 410-bit state, **every** initial state and **every** free input at every step | N=1 `SUCCESS` (344558/909890), N=2, N=4, N=8 and `res`-low-5-steps all `SUCCESS`; controls (res never released, asserted early, complement) **FAIL** as required |
| the same proof on the **TR10-mapped gate netlist** (cell models from the liberty) | `SUCCESS`; control FAIL |
| executes afterwards | AB from the ABL/ABH state bits matches the trace on halves 1-6 (both sync-high halves of the vector read), and diverges exactly at half 7 -- i.e. at 9.13's known defect, not at the POR |

**Cost** (same flows): **+323 cells on TR10 (+12%), +19 LUT and +4 flops on xc7**. Against the *shipped*
RTL it is **304 cells smaller**, because a constant init vector folds the 410-bit `load` mux and `abc`
folds the 410 `q` flops whose next value becomes constant (410 -> 402). `res` asserted mid-run behaves
like the original path (the load is off while `res` is low) and re-forces the state on release; the
wrapper never writes memory (the post-reset state's `we` is *read*).

**What this does not solve**: it cannot invent a reset -- the counter is cleared by the `res` pin, so a
real POR cell (RC + Schmitt) is still a board/chip requirement; RAM contents are not initialised; the 13
`loop_q` registers are not on the load path (4 of 13 evaluate to the complement of the record, a
pre-existing dynamic-node defect, so the *423-bit* state never equals it exactly); `oe` is not forced, so
a device driving the bus during the window is unprotected; and the model's two 0-delay rings
(`nl_buf y[9]<->y[120]`, `nl_cloud n[206]`) block arbitrary-state simulation of the cloud -- which is
why the state claim is proven on POR + `nl6502_synth_ff` (where `gin` is free, so nothing is lost).

### 9.15 Transistor-level answer for the address chain: it is ratio-deterministic, L2 is the problem

Before writing any strength model, the 16 address latches were measured in ngspice: `work/spice/`
builds a 175-device slice (118 enhancement + 57 depletion, 90 solved nodes, each node carrying its
extracted capacitance) out of the pmonta SPICE extraction, whose node numbering maps onto
`netlist_6502.h` -- 2865 of 2869 resolvable devices land exactly on a transdef, and the 541
unmappable devices touch nothing in the slice, so the cut has no hole. Parameters are the extraction's
own (`.model efet NMOS level=1 vt0=1.0`, `.model dfet NMOS level=1 vt0=-3.0`, `scale=0.001u`,
`rshunt=1e12`), with `cp1`/`cclk` solved rather than driven, and the slice teacher-forced from
`out/m2.nodes` on the trace's own clock.

| question | answer |
|---|---|
| does it converge | **yes**, 80/80 halves, 41841 accepted points, zero warnings |
| are the levels clean | **yes**, 1280/1280: two populations only, 3.97-4.00 V (n=886) and -0.00-0.17 V (n=394), nothing between. The high is **VDD-VT0 = 4.0 V**, not 5 V -- the pass-gate source-follower limit, i.e. the design level of this node class (a 0.9*VDD rule would misread all 886) |
| does it agree with the golden records | **1222/1280 overall, and 640/640 of the phi2 samples** -- i.e. every sample the contract gate compares. `ABL0..7` exact in all 80 halves |
| what are the 58 disagreements | `ABH0..7` on halves 1,3,17,27,39,51,63,75, all **phi1**, all "SPICE 0 V / record 1": a once-per-half boundary forcing cannot express that `n_1668` rises *inside* the half the latch must take it. Applying it one half later flips the latch 0 -> 3.06 V in **20 ns** and it settles at 3.975 V. Slice artefact, not a ratio problem |

**The ratio itself**, measured with 0 V ammeters in the chains (cclk pass gate normalised to 1.0):

| quantity | ABL | ABH |
|---|---|---|
| cclk pass gate into the latch | 1.00 | 1.00 |
| data pass gate into the latch | 1.33 | 0.92 |
| cross-coupled pull-down of the latch | **9.0** | **6.3** |
| `q_cclk` depletion pull-up / pull-down | 1.13 / 14.7 | same |

Every decision is won by **>= 6:1** (peak currents corroborate: cross pull-down 0.23 mA vs data pass
gate 43 uA; `q_cclk` pull-down 0.92 mA vs pull-up 0.41 mA). So the real circuit *is*
ratio-deterministic at the phi2 sample, and the L2 collapse to zero is an abstraction failure, not a
netlist surprise: this node class needs **three** levels plus a charge state --
`hi-pg = VDD - VT0`, `lo-ratio ~ 0.17 V`, and `hi-float` (the no-rail charge state L2 has no fixed
point for). At half 7 the slice agrees with `out/m2.nodes`, i.e. **SPICE right, model wrong**.

Consequence for the plan: a discrete strength model (Bryant switch-level: max over forcing paths, tie
-> charge retained) is the right next step, and its constants are now measured rather than invented.
It belongs in a reference model, not in the synthesizable path -- silicon has the physics, we only need
the model to predict the pins.

### 9.16 The strength model: a level ladder and a charge state, fitted on one trace, validated on two

The instrument 9.15 asked for. `work/strength/swl.py` evaluates the same 175-device slice as a
switch-level network -- conducting devices **merge** their terminals into one equipotential region,
the region takes the level of its strongest path to a supply, and a tie leaves the region on its
charge -- once per half cycle. Nothing is fitted: the strength is `(W/L) * overdrive**P` with P = 2
(level 1) and the win threshold is tau = 1.

| check | result |
|---|---|
| fit trace `m2` (80 halves), vs the golden record | **0 / 640 phi2 samples wrong**; 58 / 1280 wrong on all halves |
| fit trace `m2`, vs ngspice, all 90 solved nodes | **0 / 1280** (16 nodes) and **0 / 7200** (90 nodes) |
| the 58 misses | the **same set** of halves as ngspice's own 58 (1, 3, 17, 27, 39, 51, 63, 75) -- the once-per-half forcing artefact of the instrument, not a model error |
| validation `m1` (1599 halves, never fitted) | **0 / 12784 phi2**; model-vs-ngspice **0 / 25584** (all halves) and **0 / 18000** (all 90 nodes, 200 halves) |
| validation `t300` (599 halves, never fitted) | **0 / 4784 phi2**; model-vs-ngspice **0 / 9584** and **0 / 18000** nodes |
| margin of the contest | **no contested decision is closer than 7.27:1** (479 decisions on `m2`, median 14.4) -- independent confirmation of 9.15's >= 6:1, now over a whole trace |
| falsification (the fit is not vacuous) | every tau from 0.5 to 7 is exact; at tau = 8 the same run breaks (`m2` 640 -> 98 phi2 errors at P = 2) |
| levels the model uses | 1280 samples: **886 at 4.0 V** (pass-gate high = VDD-VT0) and **394 at 0 V**, none in between -- the discrete counterpart of 9.15's two populations, with the same counts |

Why it works, in the three places the first attempts failed:

1. **A device at Vds = 0 still pins its node.** Evaluating the contest with the current at the
   present Vds makes a pull-down invisible exactly when it has won, and the engine oscillates with
   period 2. The overdrive must be `Vg - min(vd,vs) - VT0`.
2. **Merging, not tug-of-war.** `n1668 -> n705 -> ABH0` is two pass gates in series, all conducting
   during phi1: pairwise "pull toward the other node" leaves both at 0, while the circuit simply
   charges both to VDD-VT0 = 4.0 V. Union-find first, strongest-path-second fixes it.
3. **Two settles per half cycle, in the deck's own order**: the data bus moves at t = 0..20 ns, clk0
   only at 50..90 ns. ngspice shows the data gate charging ABH0 from 0 to 2.7 V while `cclk` is still
   low (`cclk` needs ~200 ns: 21.4 pF). One settle at the end-of-half configuration instead keeps the
   old state, because in that configuration `q` is already pulled down by `abh0` -- the same
   "one settle is not enough" lesson as `L1_BUS` (9.7), two levels down.

**What this settles**: the address chain is predictable at the pin level with a level ladder and a
charge state, on traces the model has never seen, at zero fitting cost. The L2 collapse (all 16 pads
to 0, then to `0xFFFF`) is an *abstraction* failure, not a netlist surprise -- 9.13 suspected it and
9.15 could only assert it from the ratio measurement.

The ladder also corrects 9.15 in one detail: it predicted *three* levels (`hi-pg`, `lo-ratio`,
`hi-float`). At the pins, two rungs plus charge are enough -- the 0.17 V ratio level *is* a 0, and
nothing in these 80 halves needs a distinct level for it. Three levels are needed only to predict the
analog value, not the bit.

**What it does not settle** (deliberately out of scope here): charge sharing when a region has no
path to a supply (each node keeps its own level instead of the C-weighted average, so this is a
reference model, not a charge-conservative one); the three regimes inside a half; `pcl`/`pch` and the
keeper/precharge ratio, which are outside these 90 nodes; and feeding three-level nodes back into the
synthesizable L2 generator, which would be a different netlist rather than a `FEAT=` switch.

Traces: `m2` (fit), `m1` and `t300` (validation). `d4` is excluded because it is the D=4 sub-phase
grid (four records per half cycle) and `short` because all six of its records are clk0-high, so
neither is a consecutive-half sequence.

### 9.17 The three-level L2, scoped and built: it works, and it costs more than the CPU

9.16 left one question open: *can* the synthesizable path carry the ladder? It can be built (that is
what `work/gen_tri.py` does) and the answer to "should it" is no -- measured, not argued.

The block: one cell per bit, state = the five nodes of that bit as 2-bit levels (0/4/5 V) = 160 flops,
next state = a 13-input table filled by running the *reference model* over all 1944 reachable
(state, input) rows; the 6248 rows the model never visits default to *hold*, which is where the charge
state lives. Nothing is hand-written: `abc` minimises every table, so the area is the cheapest
implementation of the model's function, not a strawman.

| check | result |
|---|---|
| why a per-bit cell is legitimate | one bit replayed in isolation (5 nodes + phi2 + rail + bus bit) reproduces the full 90-node model on **1280/1280** samples |
| replay `m2` (80 halves) | **0 / 40** phi2 samples wrong; 8 / 1280 on all halves (the usual forcing artefact) |
| replay `m1` (1599, never fitted) | **0 / 799** phi2; 170 / 25584 |
| replay `t300` (599, never fitted) | **0 / 299** phi2; 58 / 9584 |
| xc7 (`work/syn_tri_xc7.ys`) | **160 FDRE / 2327 LUT / 1483 MUXF** vs the shipped CPU's 409 / 1277 / 107 -- **1.8x the LUTs, 14x the MUXF** |
| TR10 1 um (`work/syn_tri_asic.ys`) | **7543 cells / 10.11 mm2** (0.62 mm2 sequential) vs the shipped CPU's 3149 cells / **4.773 mm2** -- **2.1x the area** |

The comparison is toolchain-independent even though the absolute numbers are not.  Re-running both
flows under the nix-shell the user pointed at (`nix-shell /opt/librelane`, yosys 0.62) moves the CPU
baseline 3149 -> 3879 cells and the three-level chain to 9216 cells / 12.03 mm2: the **ratio stays
2.4x**.  With yosys 0.70 (oss-cad-suite) the chain is 7543 cells / 10.11 mm2.  Always quote the ratio
with the tool; the repo's 3149 / 4.773 mm2 baseline is yosys 0.68 in the IIC-OSIC-TOOLS container.

So closing the `ab` class (7164 of the 9641 contract mismatches, 9.12) with a faithful three-level
model costs more than twice the whole CPU, for 16 of the 1725 nodes. The 160 flops alone are 39% of
the CPU's 409. A level ladder plus a charge state per node is an *analog* state, and that is what an
analog state costs when it is forced into flip-flops.

**Decision: not shipped, not scheduled.** The split the project already has is the right one --
`work/strength/` is the model that judges the pins, `gen/nl6502_seq.v` is the model that goes to
silicon. If the `ab` class ever has to be closed in hardware it must be closed by changing the
*circuit* (a static, ratio-latched address register with a real keeper), not by modelling charge in
RTL. That is a chip change, and it is outside a netlist-to-RTL project.

Traps for anyone regenerating this: the tables are trace-independent (only the vectors change, so one
`gen_tri.py` run serves every trace); the system yosys 0.52 **segfaults** reading the TR10 liberty --
use the 0.70+ one (`/opt/oss-cad-suite/bin/yosys`, `YOSYS_TR10`); and the block's clock is the *half
cycle*, not `clk0`, because the table already contains both settles of the half.

### 9.18 The second slice: PCL/PCH, and the keeper ratio measured (48 nodes, 1.38:1)

`probe_pcl.py` and `slice2.py` (`work/spice/`), `pc_run.py` (ngspice),
`pc_strength.py` (the strength model plus a margin instrument), report in
`work/out/pc_slice_report.md`.  Everything below regenerates with

```
python3 work/spice/slice2.py
python3 work/spice/pc_run.py --halves=80 --tag=pcadh --save=both
python3 work/strength/pc_strength.py --halves=80 --tag=pcadh --save=both
```

**A second cut was required, and the first cut proves it.** Slice 1 grows one channel hop out of the
16 address latches; walking *all* 3918 extracted devices (not the 175 inside the cut), the reachable
set is 16 + 32 + 16 = 64 nodes and hop 3 is empty.  None of the 48 `pcl*`/`pch*` nodes is reachable,
so "make slice 1 bigger" cannot see them.  Slice 2 seeds on the netlist's own `pcl`/`pch` names (48
nodes, 3 per bit) and grows the same way: hop 1 gives **90 solved nodes / 289 devices / 103 forced
sources** -- the same size as the address slice.  Hop 2 is *worse*, not better (57/960 phi2 vs 34/960
at hop 1), because the added nodes load the precharge nodes further.

| measurement (m2, 80 halves) | PC group (48 nodes, 3840 samples) | `adh` bus (8 nodes, 640) |
|---|---|---|
| ngspice wrong vs golden | 130 (3.4%) | 119 (18.6%) |
| strength model wrong vs golden | 142 (3.7%) | 115 (18.0%) |
| the two models agree with each other | 3697/3840 (96.3%) | 521/640 (81.4%) |
| wrong on the **same** sample in both | 129 | 115 |
| wrong only in ngspice / only in the model | 1 / 13 | 4 / 0 |

So 4462 of 4480 samples agree between an analog level-1 simulation and a Bryant strength ladder
(99.6%), and **244 of the 262** golden disagreements are the *same* samples in both.  On this group
the open question is not which level model is right; it is why `perfect6502` writes a different value
on a node both level models agree about.

**The answer is a level rung, and it is why the group is not digital.** No sample out of 4480 sits
within 0.2 V of the 2.5 V scoring threshold, so the bits are not coin flips; they land on four rungs:

| rung | PC | `adh` |
|---|---|---|
| 0.0 - 0.5 V | 38.9% | 30.8% |
| 0.5 - 1.5 V | 0.8% | 10.2% |
| 1.5 - 2.3 V | **18.0%** | **29.7%** |
| 3.5 - 4.5 V | 10.5% | 28.1% |
| 4.5 - 5.0 V | 31.9% | 1.2% |

The address chain's ladder was {0, 3, 4, 5} and every decision was won by >= 6:1.  Here the ~2 V rung
is a *ratio equilibrium* (18% of PC samples, 30% of `adh`): the strength model has no rung for it and
rounds it to its held charge (0 V x 2648, 4 V x 404, 5 V x 1428), which is exactly the population on
which the two level models and the golden trace part company.  The golden value there is a statement
about charge, not about a level, and a two-valued node cannot distinguish the two.

**The keeper/precharge ratio, as a number.** For every settle the margin instrument ranks the
strongest pull-up against the strongest pull-down on a watched node:

| | address chain (9.15) | PCL/PCH (here) |
|---|---|---|
| decisions scored | 479 | 534 |
| minimum ratio | 7.27:1 | **1.38:1** |
| median / p90 | -- / -- | **1.92** / 26.7 |
| decisions under 2:1 | 0 | **388 (73%)** |

The tightest fight is *not* the keeper: it is two pass gates writing one node at once --
`M5076 efet W/L 3.14` delivering from 5 V against `M4232 efet W/L 2.29` pulling to 0 V, both gates at
5 V, **1.37:1**, and the identical value recurs for every bit (the rungs 1.4/1.6/1.9/2.0 each appear
97 times in a 40-half run).  The self-gated depletion keeper (W/L 0.56-0.68, overdrive `v(node) - 2`)
is weaker than both and gives up as the node falls, which is why the cross-coupled 10.17 pull-downs
decide the pair.  Wrong bits are enriched in tight halves (5.1% of wrong samples are in a half whose
tightest margin is under 2:1, versus 1.0% of right ones) but 95% of them are decided above 2:1, so the
divergence is a regime difference, not a knife edge.

**`adh` has no boolean value, and that closes 7.5's question.** `adh0` is a 1179 fF bus precharged
through `M4464 efet cclk -> vcc, W/L 3.29` and pulled down by `M4474`/`M4481` (W/L 1.75) from the PC
pair.  With one pull-down asserted the equilibrium is `3.29*(4-v)^2 = 1.75*16`, i.e. **v ~ 1.1 V**;
the measured median of the sub-rail rung is 0.90 V.  The golden trace does not overlap the phases
(over its 40 cclk-high halves, exactly 0 or 1 pull-down gates are high -- 5 and 35 halves), so this is
a genuine precharge-vs-data fight and not a schedule artifact.  SPEC 7.5's "keeper-vs-precharge ratio
pattern ... a level below the sub-phase" is therefore confirmed *and* sharpened: the 196 group errors
are on bits that live at 0.9-2 V, so no two-valued function of the same inputs can be made to agree
with the golden trace on them.  Same verdict as 9.17, from the other end: not a modelling debt.  If
those bits ever have to be closed in hardware, they are closed by changing the circuit (a static,
ratio-latched precharge with a real keeper), not by modelling charge in RTL.

Caveats, kept on purpose: 103 boundary nodes are ideal 0/5 V sources, which on a 1.4:1 group is
stronger than any on-chip device -- so the shared 244 disagreements are reported as a fact about the
two models, not as a verdict on the silicon; the cut's frontier is not closed (32 nodes at hop 1);
and `m1`/`t300`/`a20k` share their first 81 records with `m2`, so "validated on m1" means "holds for
halves 81..200 of the same run" (255/4800 phi2, 109/4800 phi1 -- the same 5%/2%).  The address-chain
instrument is untouched: `ratio_slice_prev.cir` still regenerates byte-identically after the
`deck_names()` refactor (md5 `6adce3cca76f150b1afe5f6ca00f9c7f`).

**Joined to the RTL's budget (`work/analyze_rung.py`).** The shipped netlist's per-node free-running
error count was regenerated for the first time since `L1_BUS` shipped (`gen/tb_resid.py` is byte
reproducible, so the tables now sum to **10826 on 574 nodes** instead of the pre-`L1_BUS` 15557 on
618).  Against that, within slice 2's 56 nodes: the 28 nodes whose analog samples *always* end in the
clean band carry 31 errors (**1.38%** of their node-samples), the 26 nodes that spend most of their
time at 0.9-2 V carry 172 (**8.27%**) -- a **6.0x** error density on nodes that have no level.  The
group itself is only 203 of 10826 (1.9%), so this is a statement about *where* errors concentrate, not
about where the budget is: that is still `latch-phi2` 4710 (43.5%), `leaf` 2730 (25.2%), `cloud` 2490
(23.0%), `latch-phi1` 508, `buf` 370, `latch` 12, `dyn` 6 -- with **`pad` and `rail` at zero** (the
pad-export fix of 9.12 finally visible in the residual, node by node).

**And the level question does not predict the budget.** The same join run on slice 1 (the address chain,
80 nodes) gives **4330 errors = 40.0% of the whole budget**, split 67.5% per sample on nodes that always
end in the clean band and 71.4% on nodes that never do -- i.e. no discrimination at all.  The reason is
in the first-error column: a node that diverges stays diverged (`ABH0` first fails at half 7, then
mismatches 69 of the 73 remaining halves).  So the budget is a *divergence-duration* quantity: the 78
nodes with >= 50 errors carry 5033 (46.5%), half the budget is reached after 87 of the 574 nodes, and
244 nodes whose first error is at or before half 12 carry 6222 (57.5%).  The top of that list is the
address chain and it begins with `ab8` (71 errors, first at 7) whose two drivers, `n826` (70) and
`q_cclk_381` (70), are the next entries -- 7.5's snapshot-ordering defect, at the top of the budget.
Consequence: *whether* a divergence can be prevented is a level question, *how big* the budget is is a
duration question, and the leverage is in stopping the divergence in the 16 address latches.

**One defect left open.** `gen/tb_cosim.v` prints `nodes_with_errors=0` on a run with 10826 errors:
`nerr[]` is never initialised there, `nerr[i]+1` keeps X, and `if (X != 0)` is false (`vvp` shows
`nerr[0]=x`).  The instrument's owner (`gen_rdy_cosim_tb.py`) does initialise it, but writes
`gen/tb_rdy_cosim.v` by default, while `gen_cosim_tb.py` writes a different TB to the *same* filename
`gen/tb_cosim.v` -- so the committed file is a stale output of neither script and `l1_variants.csv`'s
"608 nodes" cannot be reproduced.  Not patched here: regenerating either TB rewrites artefacts several
documents quote.  The numbers above do not depend on it (they come from `gen/tb_resid.v`).

### 9.19 The branch-decision fanout is two charge nodes -- modelling them is necessary and not sufficient

SPEC 9.9.5 item 0 said `v[1544]` (`#BRtaken`) "has no consumer the extraction resolves".  That is
wrong in one word: the consumers are *there*, they are just not modelled.  Walking the extracted
devices with the right dependency rule (gate forces its channel; channel joins its two ends; d/s to
gate is not a dependency) gives a **10-hop** path from `#BRtaken` to `pcl0`:

```
BRtaken(1544,cloud) -M3539-> n586(cloud) -M3654-> pipeIPCrelated(832,RESID)
  -M3664-> n1275(cloud) -M3672-> q_cp1_1581(lat) -M4093-> dpc36_#IPC(379,cloud)
  -M4727-> n1500(cloud) -M4730-> q_cclk_526(526,RESID) -M4735-> pclp0_1227(cloud)
  -M4737-> pclp0_488(cloud) -M4762-> pcl0(lat)
```

Exactly **two** residue nodes sit on it, and both have the same shape -- a single enhancement pass gate
gated by `cclk` and nothing else: `pipeIPCrelated` (832, 88 fF, from n586) and `q_cclk_526` (526,
39.8 fF, from n1500).  So the "missing fanout" is two nodes, not a dead end.

**The knob.** `work/gen_seq.py` gained `DYN_PASS`, which turns such a residue into state with the
netlist's own form -- `dn ? 1'b0 : up ? 1'b1 : hold`, where `up` is the OR of the pass gates bringing a
one in (`gate & src`), `dn` the OR of those bringing a zero in (`gate & ~src`) plus direct pull-downs.
Unset it reproduces `gen/nl6502_seq.v` byte for byte (checked).  Measured, both yardsticks, m2:

| `DYN_PASS` | teacher-forced | free running |
|---|---|---|
| unset (shipped) | **1829 (5.58%)** | **10826** |
| `832,526` | **1817 (5.54%)** | 10925 |
| `40,537` | 1876 | 10826 |
| `40,537,967,832,526` | 1864 | 10925 |
| `967` | 1829 | 10826 |
| `all` (183 nodes) | 2863 | 27693 |

So modelling the two nodes on the path is *functionally* better (the best teacher-forced number in the
repo, -12) and *dynamically* worse (+99 free), and the blanket version is catastrophic -- the 183
residues are not a homogeneous class.  It therefore stays off by default, like every other variant.

**But the PC still does not move.** Forcing `cn_1544 = 1'b0` in the knobbed model changes **no address
bus bit** on either stimulus:

* on `m2`, forcing `#BRtaken` changes exactly one node, `1544` itself (22 records), and nothing else;
* on the probe's own BCC trace (`branch_probe.py --trace`), it changes `1544` and `922` only.

The reason is visible in the emitted equations:

```
cn_586  = ~((cn_1619) | (cn_967 & cn_1544));
cn_1085 = ~((cn_372 & cn_646) | (v[248] & cn_862) | (cn_372 & cn_967 & cn_1544));
```

the decision term is **masked**: it can only act while `nnT2BR` (967) is 1 *and* `z_1619` / `z_372` are
0.  (Correction to an earlier reading of this section: `967` is **not** a residue -- `flat_residual.csv`
gives it `cloud`, and the emitted model computes it as `cn_967 = ~cn_636`, `cn_636 = ~cn_1239`,
`cn_1239 = ~(cn_996 | cn_971 | cn_26 | cn_1576 | cn_1384)`.  The whole T-state cone on this path is
computed; it is simply wrong at the edges.  See below.)  So the branch cannot be decided at L2 for a second,
independent reason -- not a missing wire but a missing *timing* cone -- and any future attempt has to
model the PLA pipeline class (`pipeT2out` 40, `pipeT-SYNC` 537, `pipeUNK*`, `pipeIPCrelated` 832, ...)
as sampled charge nodes with a proper per-half-cycle seed, not the whole residue set (`all` measures
2863 / 27693).

Environment note found on the way: `src/perfect6502/perfect6502.o` was an **aarch64** object inside an
x86-64 tree, so `branch_probe.py --trace`, `sweep7` and any `trace.c` build failed to link with
"Relocations in generic ELF (EM: 183)".  `cc -O3 -c src/perfect6502/perfect6502.c -o
src/perfect6502/perfect6502.o` fixes it; the object is not tracked.

**The PLA pipeline class, modelled two ways (both worse than the residue).** `work/gen_seq.py` also
gained `DYN_SAMPLE`, which makes a single-pass residue a *sampled* charge node: it holds through the
half cycle (`N<n> = v[n]`) and samples at the end of it (`v[n] = v[cclk] ? v[src] : v[n]; settle;`),
i.e. a half-cycle-delayed sample -- the PLA's own pipeline delay, which the trace input cannot express.
Measured, m2, teacher-forced / free:

| model of the class | teacher-forced | free |
|---|---|---|
| residue (shipped) | **1829** | **10826** |
| `DYN_SAMPLE=40,537` (delayed) | 1875 | 10826 |
| `DYN_SAMPLE=832,526` (delayed) | 1876 | 10935 |
| `DYN_SAMPLE=pipe` (16 nodes, delayed) | 2813 | 19106 |
| `DYN_SAMPLE=cclk` (74 nodes, delayed) | 3486 | 21475 |
| `DYN_PASS=pipe` (16 nodes, transparent) | 1876 | -- |

So the class is best left as a residue: a delay is not what these nodes do, and transparency is only
useful for the two on the branch path (`DYN_PASS=832,526` = 1817, the best forced number, at +99 free).

**Where the branch is actually lost: two half cycles.** On the probe's BCC trace the branch window is
**halves 37 and 38**, the only two where `nnT2BR` (967) is 1 and `z_1619` (1619) is 0, i.e. the only two
where the mask opens. Comparing the model against that trace node by node:

| node | model != trace at halves |
|---|---|
| 967 nnT2BR | **37, 38** |
| 1544 #BRtaken | 32, 33 |
| 1619 z_1619 | 29, 30, 63, 64 |
| 586 n586 | 29, 30, 37, 38, 63, 64 |

Everything agrees except at the edges of the windows. The model is one settle behind there -- the same
`behind` class `work/analyze_resid.py` names -- and since 967 is *itself* wrong exactly in the window
that would carry a branch, no amount of modelling on `#BRtaken`'s side can help. The blocker is the
**phase alignment of the T-state cone**, not the fanout.

**The `behind` class on the branch path, quantified.** On the probe's BCC trace, per node, over 80 halves:

| node | name | match | behind | ahead | other |
|---|---|---|---|---|---|
| 971 | `t2` | **80** | 0 | 0 | 0 |
| 26 | `notir4` | **80** | 0 | 0 | 0 |
| 943 | `cclk` | 80 | 0 | 0 | 0 |
| 1670 | `pch0` | 80 | 0 | 0 | 0 |
| 1239 | `op-T2-branch` | 78 | 1 | 1 | 0 |
| 636 | (PLA row inverter) | 78 | 1 | 1 | 0 |
| 967 | `nnT2BR` | 78 | 1 | 1 | 0 |
| 1619 | `z_1619` | 76 | 2 | 0 | 2 |
| 586 | `n586` | 74 | 2 | 0 | 4 |
| 1139 | `pcl0` | **56** | **15** | 4 | 5 |

So the T-state inputs are exact, the PLA row is off by exactly one half cycle at the two records where
the branch window opens and closes, and everything downstream inherits it.  More settle iterations do
not help -- `SETTLE_ITER=6` and `=8` both measure 1829 / 10826, i.e. the sweep is already at its
fixpoint and the residual lag is a *schedule* property, not a convergence one.  `pcl0` is the node the
lag actually lives in (15 halves behind), which is also the node the branch would have to move.

**The phase lever is inert.** `PHI2_CONC` / `PHI2_MINFAIL` select the phi2 latch group out of
`gen/latch_phase.csv`.  Moving 191 latches into phi2 instead of the default 53 (`PHI2_MINFAIL=1`)
measures **exactly 1829 / 10826** -- the same as the shipped 53.  Together with the `SETTLE_ITER`
result above, that says the half cycle in SEQ_MODE=4 is a pure fixpoint of its inputs at the sample
point: commit order, capture slot and phase grouping cannot change a value, so the residual `behind`
class (pcl0 15 halves behind) is **structural** -- it is which nodes are state versus which are
combinational, not when they are captured.

**The whole lag census, not just the branch path.** The table above asks the question on 10 nodes.
`work/lag_census.py` (new instrument, SPEC 9.19) asks it on all 1725: it reuses `gen/tb_cosim.v` with
one inserted line -- `$display("F %0d %h", h, nd_dbg);` at the exact point where the golden record is
compared -- so the full 1725-bit state is visible per half cycle, and then classifies every node as
match / behind / ahead / other over the 80 halves.  It runs in 11 s:

```
python3 lag_census.py --model gen/nl6502_seq.v --dump /tmp/t_notaken.nodes            # the table
python3 lag_census.py --model gen/nl6502_seq.v --dump /tmp/t_notaken.nodes --nodes 413,414,488,898
```

On the shipped model (1725 nodes, 80 halves): **935 nodes are exact 80/80**, 615 have at least one
half cycle of lag, and only **5** have 15 or more:

| node | name | owner | match | behind | ahead | other |
|---|---|---|---|---|---|---|
| 539 | `sync` | lat | 58 | **22** | 0 | 0 |
| 1139 | `pcl0` | lat | 56 | **15** | 4 | 5 |
| 937 | `z_937` | cloud | 56 | **15** | 4 | 5 |
| 246 | `n246` | lat | 39 | **15** | 13 | 13 |
| 106 | `n106` | lat | 65 | **15** | 0 | 0 |
| 153 | `ABL0` | lat | 36 | 14 | 13 | 17 |
| 268 | `ab0` | buf | 36 | 14 | 13 | 17 |
| 1500 | `n1500` | cloud | 54 | 14 | 4 | 8 |

So the lag class the branch path lives in is a 5-node set, not a diffuse background: after `ABL0` and
`ab0` (14 halves, and they swing both ways) nothing in the chip is more than a few halves off.

**`n_937` is not a sixth node -- it is `pcl0`'s inverter.** `gen/nl6502_seq.v:1070` is
`cn_937 = ~((v[1139]));`, and the census row is pcl0's row exactly (15 behind, 4 ahead, 5 other).
`cloud` means *computed here*; a node computed from a lagging state inherits its lag bit for bit, and a
falling/rising edge inversion cannot hide it.  The real set is four **state nodes**, and the id a
sub-phase or an enable knob has to be given is the *latch* id, not the node id (this is the one place
where the two numbering schemes bite -- `v[106] = d_30` and `v[246] = d_62`, while `v[426] = d_106` and
`v[1008] = d_246` are the neighbouring latches and are *not* the lagging nodes):

| census node | name | latch id | q index | en |
|---|---|---|---|---|
| 539 | `sync` | 130 | 539 | `n417` or `z_445` |
| 1139 | `pcl0` | 273 | 1139 | `dpc40_ADLPCL` or `dpc39_PCLPCL` |
| 106 | `n106` | 30 | 106 | `z_715` or `z_1316` |
| 246 | `n246` | 62 | 246 | `n639` or `n710` |

Note that latch 246 -- whose `en` *is* `cclk` alone -- is the neighbour of the lagging node 246, not its
keeper: the lagging `n246` is latch 62, enabled by `n639 | n710`.  Mixing the two numbering schemes
here is what makes an experiment look inert when it was simply aimed at the wrong flop.

**The miss is not the enable.** `ENUNION_SET` (new `gen_seq.py` knob, default empty, byte-identical
when empty) commits one latch list in the enable-envelope form of 7.1, `v[k] = (en | ep) ? (~dn & up) :
v[k]` with `ep` sampled at the start of the half cycle:

```
ENUNION_SET=273 / =130 / =30 / =62 / =273,130,30,62          -> 1829 / 10826 each time
```

not merely the same score: for the four-latch run the forced trace `out/force_pair.csv` (32800
transitions) is **byte-identical** to the shipped one (`cmp` clean).  At the sample point `en_start`
already equals `en_now`, i.e. the clock pulse does not open and close inside one half cycle, so no
hold-branch form can recover these halves.  Note this does *not* rehabilitate the global switch:
`ENUNION=1` over all latches is still the 7.32% of 7.1, worse than 5.73%.

**And it is not the drive cone either, at least for `sync`.** Its factorization is
`en539 = n417 | z_445`, `dn539 = z_445`, `up539 = n417`, and all three inputs are **80/80 exact** in
the same census (`n417` is a buf node, `z_445` a cloud node).  A node with exact enable, exact
pull-down, exact pull-up and the right capture slot is still 22 halves late.  `n106` is the same shape
(`en = z_715 | z_1316`, both 79-80/80) and is the cleanest row in the table: 15 behind, 0 ahead,
0 other -- a pure one-half delay, nothing else wrong.

**`pcl0`'s own data input is late, but not one-for-one.** `en273 = dpc40_ADLPCL | dpc39_PCLPCL`, both
80/80 exact; `pclp0_488` 79/0/0/1; the data input `adl0` (413) is 66/6/4/4.  pcl0 is 15 halves behind,
adl0 only 6, so the bit does not simply echo its source -- but the region is right: the lag lives in the
PC/ADL chain and bottoms out at `adl0`, not at the branch.

**Verdict.** The `behind` class is not the enable (bit-identical), not the drive cone (`sync`), not the
commit order, the settle count or the phase grouping (measured inert, above), and not the fanout (9.19).
What is left is the model's floor: **one capture per state node per half cycle**, while the chip can
write a node on a pulse narrower than a half cycle.  Recovering those 4 nodes / 30 halves costs a
*sub-phase* per affected latch -- the shape `L1_BUS` already uses for the precharged buses (7.1), a
fidelity level rather than a knob -- and no measured lever exists today.  Item 0 of 9.9.5 therefore
closes as: the branch fanout was never the blocker; the blocker is a half-cycle sampling floor, and
this census is its evidence.

**A sub-phase does move them -- and it is the only lever that has.** The verdict above says the cost of
recovering these halves is a second sampling instant, so build it and measure it: `SUBPHASE_SET` (new
`gen_seq.py` knob, default empty, byte-identical when empty) gives each listed latch two instants -- the
network evaluated *before* the clock chain flips and the settled network *after* it -- and lets the
charge rule of 7.1 decide, which is the shape `L1_BUS` already uses for the precharged buses:

```
v[q] = (dn_start | dn_end) ? 1'b0 : (up_start | up_end) ? 1'b1 : v[q]
```

pulled down at either instant reads 0, pulled up at either instant and never down reads 1, held
otherwise.  Nothing outside the set is written and the commit schedule is untouched; the cost is 2 flops
per listed latch (`dna_k`, `upa_k`) and one extra settle pass per half cycle.

| `SUBPHASE_SET` | forced | free |
|---|---|---|
| empty (shipped) | 1829 (5.58%) | 10826 |
| `273` (`pcl0` only) | 1805 (5.50%) | 10759 |
| `130` (`sync` only) | 1817 (5.54%) | 10814 |
| `30,62` (`n106`, `n246`) | 1824 (5.56%) | 10819 |
| `273,130,30,62` (all four) | **1788 (5.45%)** | **10740** |
| `all` (all 410 latches -- the control) | 2075 (6.33%) | 13754 |

Both rulers move, the four contributions add up, and the control matters: applying the same sub-phase to
*every* latch is much worse (2075 / 13754), so this is not a generic "sample more" relaxation -- it pays
only where the write really is narrower than a half cycle.  The census after the change confirms it on
the nodes themselves:

| node | shipped | with `SUBPHASE_SET=273,130,30,62` |
|---|---|---|
| 539 `sync` | 58 / 22 / 0 / 0 | **69 / 11 / 0 / 0** |
| 106 `n106` | 65 / 15 / 0 / 0 | **73 / 7 / 0 / 0** |
| 1139 `pcl0` | 56 / 15 / 4 / 5 | 56 / **2** / 3 / **19** |
| 937 `z_937` | 56 / 15 / 4 / 5 | 56 / 2 / 3 / 19 |
| 246 `n246` | 39 / 15 / 13 / 13 | 39 / 15 / 13 / 13 |

(match / behind / ahead / other).  `sync` and `n106` convert lag into matches, `z_937` tracks `pcl0`
bit for bit as it must, and `pcl0` trades lag for scatter -- 15 behind becomes 2 behind but 19 other, so
its second instant is the right *idea* and the wrong *phase* for that bit (the `PCLPCL` increment needs
the pre-flip sample, the `ADLPCL` load the post-flip one, and one instant pair cannot tell them apart).
`n246` does not move at all: latch 62 remains exactly as it was, which is why the `30,62` row of the
table above gains only the `n106` half.

**Why this is a lever and not the shipped model.** `SUBPHASE_SET=census` is left off by default: every
number in 9.10, 9.18 and in this section is quoted against the 1829 / 10826 baseline, and switching the
default would invalidate all of them at once.  Turning it on is a two-line decision (`SUBPHASE_SET` ->
`census` in `gen_seq.py`) plus a re-measurement of the contract figures -- the entry point for whoever
picks this up.

**Splitting the two instants per pass path does not change anything, either.** `pcl0`'s scatter looked
like a phase-assignment problem -- `PCLPCL` increments from `pclp0`, `ADLPCL` loads from `adl0`, and one
instant pair cannot serve both -- so `SUBPHASE_SPLIT` (new knob, `latch:node`) restricts the *pre-flip*
sample to the terms of one path and leaves the other path to act only at the post-flip sample:

```
dn273 = (v[414] & ~v[413]) | (v[898] & ~v[488])     ADLPCL -> adl0
up273 = (v[414] &  v[413]) | (v[898] &  v[488])     PCLPCL -> pclp0

SUBPHASE_SPLIT=273:898 ->  dna_273 = (v[898] & ~v[488]); upa_273 = (v[898] & v[488]);
SUBPHASE_SPLIT=273:414 ->  dna_273 = (v[414] & ~v[413]); upa_273 = (v[414] & v[413]);
```

| configuration | forced | free |
|---|---|---|
| `SUBPHASE_SPLIT=273:898` (PCLPCL pre-flip) | 1805 (5.50%) | 10759 |
| `SUBPHASE_SPLIT=273:414` (ADLPCL pre-flip) | 1805 (5.50%) | 10759 |
| `SUBPHASE_SET=273` (union, no split) | 1805 (5.50%) | 10759 |
| `SUBPHASE_SET=census SUBPHASE_SPLIT=273:898` | 1788 (5.45%) | 10740 |
| `SUBPHASE_SET=census` (union) | 1788 (5.45%) | 10740 |

Three different assignments and one union, four identical scores.  So the two instants already agree on
both paths: for latch 273 the drive is the same before and after the clock-chain flip, which is the same
statement as the inert enable envelope above, seen from the other side.  `pcl0`'s 19 `other` halves are
therefore not a phase-assignment artefact -- they are the cost of the second instant being taken at all:
a sample the transistor netlist does not make, which sometimes overwrites a value the chip kept.  That is
the honest ceiling of this lever and the reason the remaining gap is not chased further here.

**The third ruler, pinned.** `work/contract_ruler.sh` now names the trace triple that 9.10 quotes, and it
is *not* m1/t300: it is the reference trace plus the two long ones, 600 halves each --

| trace | window | phi2 samples (26 signals x halves) |
|---|---|---|
| `out/m2.nodes` | whole (40 phi2 halves) | 1040 |
| `out/pad_klaus.nodes` | first 600 records | 7800 |
| `out/pad_sweep256.nodes` | first 600 records | 7800 |
| | | **16640** |

Taking the *phi2* field and multiplying by the 26 contract signals reproduces the published figure to
three samples: **9638 / 16640** against the 9641 of 9.10 (same three traces, `+max=600` on the long two,
`+align=0`).  The 3-sample residue is a window/align detail, not a different corpus.  Runtime 2 min 50 s.

**And the sub-phase does not move this ruler at all** -- `SUBPHASE_SET=census` measures 9638 / 16640 with
identical per-trace rows (564 / 4579 / 4495).  `sync` is one of the 26 contract signals and the sub-phase
does help it on the 80-half trace (22 behind -> 11), but these three windows run different programs
(AllSuiteA, Klaus, the 256-opcode sweep) and that improvement does not reach the pads there.  So the
lever is worth 41 forced / 86 free halves and **0 contract samples**: shipping it by default would move
the 9.10 headline number not at all and invalidate 26 SPEC + 17 MEMORY figures for nothing.  It stays a
knob; the default-flip question of the previous paragraph is answered **no**.
