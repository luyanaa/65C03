# 6502 netlist → L2 behavioural model

Maps a transistor-level NMOS 6502 netlist (the visual6502 / perfect6502 extraction, 1725 nodes)
into a readable, simulatable and synthesisable RTL model.

| Level | Criterion | This project |
|---|---|---|
| L1 | continuous-time switch level: charge sharing, sub-phase events | **not modelled** (deliberately) |
| **L2** | two non-overlapping phases + state bits + **an exact boolean function per node** | **the goal — reached and measured** |
| L3 | port-level behaviour only (the aholme style) | starting point, surpassed |

Not just "it runs instructions": every internal node equation is extracted from the netlist and
each state bit's next-state function is measured with **teacher forcing** (no error accumulation).

**Four things live here**: `README.md` (this file), `SPEC.md` (register/port contract and the
enhancement interface), `MEMORY.md` (hand-over notes), `src/` + `work/` (reference implementations
and tools).

---

## 1 Metrics (all reproducible, commands in §6)

> **Measurement history.** The two yardsticks moved on purpose: moving the 10 dynamic/charge-node
> equations out of the `if (load)` branch (they were frozen at their load value, and node 248 alone
> appears in 7 `en/dn/up` terms) took free running **17244 -> 10826** and teacher forced
> **1966 -> 1829**, and the same flow now synthesises **3149 cells / 4.773 mm2** instead of
> 3592 / 5.307. Earlier commits and commit messages quote the old numbers; the tables here are the
> current ones. `work/out/dyn_fix_report.md` has the old->new table per item.

| Metric | Value | How |
|---|---|---|
| **State-bit next-state exactness** | **94.42%** (1829 / 32800 wrong) | 80 records × 410 latches; state reloaded from the trace each record, one clock edge |
| Latches exactly right | 209 / 410 | same |
| Free-running node agreement | 91.1% (10826 / 122160 wrong) | 80 half cycles × 1725 nodes, errors accumulate |
| Illegal opcodes | **256 / 256 covered** | including the measured ANE/LXA/SHA/SHX/SHY/TAS/LAS contracts |
| Synthesisable baseline | Yosys 0.68: 409 FDRE / 1277 LUT / 107 MUXF (xc7); 3149 cells / 4.773 mm² (TR10 1 µm) | `gen/nl6502_synth_ff.v`, OpenROAD / yosys |
| Same RTL on the open PDKs | CPU 3245/0.0261 mm² (sky130), 3410/0.0740 (gf180mcu), 3588/0.0479 (ihp-sg13g2); MAC 19/23/19 % of it; smallest 256 B SRAM macro / CPU = 640 / 200 / **37 %** | `work/syn_pdk_compare.ys`, `SPEC.md` §9.8 |
| ZP-ALU coprocessor (escape opcodes + `RDY` bus stealing) | 428 cells / 0.682 mm² on TR10 (12.8 % of the CPU), 55 FDRE / 99 LUT on xc7; `checks=61889 errors=0` in 4 configurations; 5 mutants all caught | `work/mac/nl6502_zpalu.v`, `tb_zpalu.v`, `SPEC.md` §9.9 |
| `RDY` pin semantics | measured on 9 stall scenarios: effect at a phase boundary, bus frozen and re-presented, 0/410 latch bits change, a pending write is deferred not aborted | `work/trace_rdy.c`, `analyze_rdy.py`, §9.9.1 |
| Address-latch **strength model** (reference, not synthesizable) | 16 latches + the 90-node slice: **0 errors** vs ngspice and vs the golden record at phi2 on 3 traces (`m2` fit, `m1` + `t300` validation); worst decision margin 7.27:1; 3 levels + charge | `work/strength/swl.py`, `run_strength.py`, `work/out/strength_report.md`, `SPEC.md` §9.16 |
| Three-level L2, scoped to the address chain (built, measured, **not shipped**) | 0 errors in the contract class on 3 traces, but **160 FDRE / 2327 LUT / 1483 MUXF** (xc7) and **7543 cells / 10.11 mm²** (TR10) = 2.4x the whole CPU area | `work/gen_tri.py`, `work/out/tri_report.md`, `SPEC.md` §9.17 |
| 8x8 MAC peripheral | 131072 MACs exact (all operand pairs, unsigned + signed, both impls); 1-cycle `array` / 9-cycle `serial`; 784 cells / 1.080 mm² (`array`) and 623 / 0.956 mm² (`serial`) on TR10 = 20.4 % / 18.0 % of the CPU | `work/mac/tb_mac.v`, `tb_mac_exh.v`, `work/syn_mac_asic.ys` |

Node ledger (adds up to 1725):

```
410  latches (state bits, one commit per half cycle)
1117 combinational equations (527 cloud nodes + 590 leaves/derived)
 13  dynamic nodes (clock chain cclk/cp1/dpc7_SS + 10 hold nodes)
183  residual inputs (precharge/charge nodes, read from the trace)
  8  data-bus pads + 6 external pads (res/irq/nmi/rdy/so/clk0)
  2  power rails (558=vss→0, 657=vcc→1)
```

---

## 2 Three modelling conventions (also hard constraints)

1. **One commit per half cycle, and the order is capture → flip the clock chain.**
   Flipping first costs 12.5% instead of 9.4% teacher-forced error; extra commit points buy 0.1 pt.
2. **The 183 residual bits and the 8 pad bits are inputs.** They must not be absorbed into
   internal logic or folded to constants.
3. **5.58% is the floor of this abstraction.** Four candidate explanations were refuted:
   more commit points (+0.1 pt), per-latch capture slot fitting (oracle +2%, real −0.4%),
   `en` pulse union (12% worse), depth-3 pull-down re-enumeration (17265 → 20030). Beyond that
   requires L1 information.

---

## 3 Variant parameters (fix these before PPA or new features)

**S class — changing one means a different chip.**

*ANE / LXA "constant"*: the result is not a function of (A, X, M); the constant is the level of a
floating internal bus. Observed: `0x00` (own netlist, one context), `0xC0` (own netlist, another),
`0xFF` (pmonta netlist). Exposed as `ANE_CONST` / `LXA_CONST`; our RTL derives it from the
equations rather than hard-coding it.

*ANC / ALR / ARR ignore the immediate* (double-sourced; insensitive to 8 different preambles):

| opcode | behaviour | note |
|---|---|---|
| ANC $0B/$2B | result = A, immediate unused; C = A[7] | |
| ALR $4B | result = A>>1, immediate unused; C = A[0] | pmonta gives 0 — model difference |
| ARR $6B | **rotate right through carry**, immediate unused | **C participates**: C=1 turns F0 into F8 |
| LXA $AB | result = A & M | matches the literature |

Do not "fix" these — that would be a different chip (e.g. 65C02).

*Clock phase*: `gen/dyn_init.csv` gives the clock-chain initial levels (cclk=1, cp1=0, dpc7_SS=0);
`PHASE_ALIGN` is only a fallback when that table is absent.

**M class — modelling choices (affect accuracy, not semantics).**

`SEQ_MODE` (schedule), measured teacher-forced errors: mode 0 = 9.48%, mode 1 = 12.45%,
mode 2 = 12.69%, mode 3 = 9.36%, mode 4 = 9.39%. Mode 4 is the default.

`gen/latch_slot.csv` — the capture slot of every latch (410 × 2 bit, also embedded in the RTL as
`LATCH_SLOT`): slot 0 = 342, slot 1 = 3, slot 2 = 53, slot 3 = 12. Uniform slot 0 → 89.77%,
uniform slot 3 → 91.27%; the fitted oracle is 91.92% but a real run gives 90.85% — latches feed
each other, so they cannot be optimised independently.

Other knobs: `SETTLE_ITER` = 4 (fixpoint), `COMMIT_ITER` = 2 (modes 1/2 only), `DOUBLE` = 0
(refuted), `ENUNION` = 0 (refuted), `gen/pd1.json` (61 exact depth-1 pull-downs, enabled).

**I class — implementation knobs.**

| file | content | use |
|---|---|---|
| `gen/nl6502_flat.v` | assign-plane core, 1:1 netlist equations | tiny area, very slow simulation |
| `gen/nl6502_seq.v` | single always block, topological sweep + fixpoint | **behavioural reference** (cosim) |
| `gen/nl6502_synth_ff.v` | 410 `en/dn/up` flip-flops + 590 external combinational inputs | **synthesisable baseline** |
| `gen/fpga/` | generated by `gen_flat.py` | board use |

---

## 4 Layout

```
README.md   this file: metrics, conventions, variant parameters, reproduction
SPEC.md     register/port contract, A/X/Y/S verdict, refuted hypotheses, enhancement interface
MEMORY.md   hand-over notes: what was deleted, the two yardsticks, open items
src/        reference implementations (read-only; external clones, not committed)
  perfect6502/   C switch-level simulator + netlist_6502.h (the authoritative netlist)
  aholme-6502/   early Verilog rewrite (the L3 starting point)
  FPGA-netlist-tools/  pmonta SPICE netlist + iverilog switch-level flow (cross-check)
  v6502/ klaus/  node-name table, Klaus Dormann functional tests
work/       all tools (generators + probes)
  gen/      generated RTL, parameter tables, intermediate artefacts
  mac/      hand-written peripherals: 8x8 MAC + its unit and SoC-level testbenches
  out/      simulation traces (*.nodes = 81 × 216-byte bitmaps; the golden data)
```

Parameter tables (all in `work/gen/`): `latch_slot.csv`, `dyn_init.csv`, `pd1.json`,
`latch_rule_class.csv`, `loop_rule.csv`, `map_buf.csv`, `name_table.csv`, `pla_literals.csv`.

**Structural information is also in the RTL** (`work/gen/nl6502_seq.v` header + `localparam`), so a
single `.v` file is self-describing: fidelity definition, node ledger, hard constraints, variant
parameters and measured metrics, plus `LATCH_SLOT`, `DYN_INIT`, `ANE_CONST`, `LXA_CONST`
and the `FEAT_<NAME>` switches.

---

## 5 Known limitations (honest list)

1. **5.58% of state bits are not exact**, concentrated in the bus latches (`sb0..7`, `idb0..7`,
   `adh/adl`) — pass-transistor buses whose value is set by charge coupling within the half cycle (L1).
2. **The 183 residual nodes are inputs**, not modelled logic.
3. Push-pull nodes use the pull-up-only form (f1); 115 of 123 drop the pull-down path. The 61 exact
   depth-1 pull-downs are patched (`gen/pd1.json`); deeper paths need a complete enumeration
   (depth-3 re-enumeration made things worse: 17265 → 20030).
4. Nodes 695 / 700 are charge nodes misclassified as combinational (`q_C34_619` is therefore 100%
   wrong). The fix belongs in the extractor, not in a patch.
5. The ANE constant is a **real variant** — do not hard-code it.

---

## 6 Reproduction (~1 minute)

```bash
cd ~/6503/work

# behavioural reference model (free running)
python3 gen_seq.py
iverilog -g2012 -o /tmp/c.vvp -s tb gen/tb_cosim.v gen/nl6502_seq.v && vvp /tmp/c.vvp
#   → cosim: half_cycles=80 errors=10826

# state-bit next-state (teacher forced, no accumulation)
python3 gen_force_tb.py
iverilog -g2012 -o /tmp/f.vvp -s tb gen/tb_force.v gen/nl6502_seq.v
vvp /tmp/f.vvp +dump=out/m2.nodes
#   → force: records=80 errors=1829 (5.58%)

# capture-slot refit / residual breakdown / illegal-opcode contract
SEQ_MODE=4 NSLOT=4 python3 fit_slot.py
python3 gen_resid_tb.py && iverilog -g2012 -o /tmp/x.vvp -s tb gen/tb_resid.v gen/nl6502_seq.v \
  && vvp /tmp/x.vvp && python3 analyze_resid.py
cc -O3 -I../src/perfect6502 -o sweep7 sweep7.c \
  ../src/perfect6502/perfect6502.o ../src/perfect6502/netlist_sim.o -lm && ./sweep7
```

Synthesis (docker `hpretl/iic-osic-tools:latest`, PDK in `~/TR10`):

```bash
cd ~/6503/work && yosys -s syn_xc7.ys       # FPGA: 409 FDRE / 1277 LUT / 107 MUXF
cd ~/6503/work && yosys -s syn_flat.ys      # TR10 1um: 3149 cells / 4.773 mm²

# FEAT=zw (zero-page windows, SPEC.md §9.6): regenerate the plane core first
cd ~/6503/work && FEAT=zw OUT_SUFFIX=_zw python3 gen_flat.py
cd ~/6503/work && yosys -s syn_xc7_zw.ys        # +10 FDRE / +10 LUT / +16 MUXF / +7 CARRY4
cd ~/6503/work && yosys -s syn_flat_asic_zw.ys  # +98 cells / +10 DFF / +0.169 mm²
```

MAC peripheral (`SPEC.md` §9.7; it is outside the netlist, so these runs cannot change any metric):

```bash
cd ~/6503/work/mac && iverilog -g2005 -o /tmp/mac.vvp nl6502_mac.v tb_mac.v && vvp /tmp/mac.vvp
#   → mac unit test: checks=317 errors=0 / MAC UNIT: PASS
cd ~/6503/work/mac && iverilog -g2005 -o /tmp/exh.vvp nl6502_mac.v tb_mac_exh.v && vvp /tmp/exh.vvp
#   → mac exhaustive: macs=131072 errors=0 / MAC EXHAUSTIVE: PASS   (~1 min)
docker run --rm -v ~/6503:/work -v ~/TR10:/TR10 hpretl/iic-osic-tools:latest --skip \
  yosys -s /work/work/syn_mac_xc7.ys      # 37 FDRE / 79 LUT / 14 CARRY4 + 1 DSP48E1 (array)
docker run --rm -v ~/6503:/work -v ~/TR10:/TR10 hpretl/iic-osic-tools:latest --skip \
  yosys -s /work/work/syn_mac_asic.ys     # 784 cells / 1.080 mm² (array), 623 / 0.956 mm² (serial)
docker run --rm -v ~/6503:/work hpretl/iic-osic-tools:latest --skip \
  yosys -s /work/work/syn_pdk_compare.ys  # CPU + both MACs on sky130 / gf180mcu / ihp-sg13g2
# on FPGA the array maps onto a DSP48E1; with -nodsp it is 210 LUT / 27 MUXF / 14 CARRY4
cd ~/6503/work/mac && iverilog -g2012 -o /tmp/zpa.vvp -s tb_zpalu tb_zpalu.v nl6502_zpalu.v && vvp /tmp/zpa.vvp
#   → ZPALU: PASS checks=61889 errors=0
cd ~/6503/work && cc -O3 -I../src/perfect6502 -o /tmp/trace_rdy trace_rdy.c \
  ../src/perfect6502/perfect6502.o ../src/perfect6502/netlist_sim.o
/tmp/trace_rdy - 0x4000 200 out/trace_rdy_base 500 - 0 && python3 analyze_rdy.py
#   → the RDY semantics in SPEC.md §9.9.1 (18 more scenarios listed in the report)
cd ~/6503/work/mac && iverilog -g2012 -o /tmp/soc.vvp nl6502_mac.v tb_soc.v \
  ../gen/nl6502_flat.v ../gen/nl_cloud.v ../gen/nl_buf.v ../gen/nl6502_synth_ff.v && vvp /tmp/soc.vvp
#   → the real netlist CPU executing MACs through the $C0-$C7 window
```

Note: the 394 FDRE / 1064 LUT / 78 MUXF and 3108 cells / 4.87 mm² quoted in earlier reports come
from an older Yosys; with the current image the same RTL is 409 / 1277 / 107 and 3592 / 4.773 mm².
Always compare **differences within the same image**, never against the old absolute numbers.

---

## 7 The code is the record: where to look

Round-by-round prose notes are not maintained — **each script's docstring holds the reasoning and
the result of that round**, and one run reproduces it.

| Looking for | Go to |
|---|---|
| Generate the behavioural reference model | `work/gen_seq.py` (`SEQ_MODE`/`SLOT_CSV`/`ENUNION`/`DOUBLE`/`FEAT` documented in its header) |
| Plane core / synthesisable baseline / FPGA flavour | `work/gen_flat.py`, `work/gen_synth.py`, `work/gen_cloud.py` |
| Teacher-forced measurement | `work/gen_force_tb.py` (explains why errors must not accumulate) |
| Free-running cosim testbench | `work/gen_cosim_tb.py` |
| Residual breakdown | `work/gen_resid_tb.py` + `work/analyze_resid.py` |
| Per-latch rule recovery / phase concentration | `work/analyze_latch_transition.py`, `work/analyze_loop_phase.py` |
| Capture-slot fitting | `work/fit_slot.py` (explains why "oracle ≠ real run") |
| A/G reachability, BDD, cloud equations | `work/full_model.py`, `work/bdd.py`, `work/learn.py`, `work/nl.py` |
| Push-pull path enumeration (and why depth 3 fails) | `work/pp_extract.py`, `work/buf_pullupdown.py`, `work/split_buf.py` |
| Node→block partition, latch→register attribution | `work/blocks_spec.py`, `work/gen_blocks.py`, `work/latch_attr.py`, `work/slice_attr.py` |
| Illegal-opcode contract (256-opcode sweep) | `work/sweep3.c` … `work/sweep6.c`, `work/annotate_opcodes.py` |
| History dependence of the illegal opcodes | `work/sweep7.c` |
| Switch-level traces (per-cycle node dump) | `work/trace.c`, `work/regtrace.c` |
| PLA literal table | `work/pla_literals.py` → `work/gen/pla_literals.csv` (28/29, see SPEC.md §9.5) |
| Zero-page windows feature and its gate | `work/zw_gate.py` and `_zw_feature()` in `gen_seq.py` / `gen_flat.py` |
| 8x8 MAC peripheral (register map, arithmetic, cost, per-process policy) | `work/mac/nl6502_mac.v` header, `SPEC.md` §9.7 and §9.8 |
| ZP-ALU coprocessor: escape opcode table, `RDY` bus stealing, ISA, cost | `work/mac/nl6502_zpalu.v` header, `SPEC.md` §9.9 |
| `RDY` / escape-opcode measurements (switch-level, C simulator) | `work/trace_rdy.c`, `work/opcode_bus.c` + the two `analyze_*.py` |
| Address-latch strength model (why L2 collapses, and what replaces it) | `work/strength/swl.py` header, `work/out/strength_report.md`, `SPEC.md` §9.16 |
| Module boundaries | `SPEC.md` |
| Enhancement roadmap per process (external RAM vs SRAM macro, array vs serial multiplier) | `SPEC.md` §9.8, flows in `work/syn_pdk_compare.ys` |

Convention: new findings go into a **script docstring** and `SPEC.md`; no new prose logs.

---

## 8 Licence

This project (generators, RTL, testbenches, docs) is released under the **Apache License 2.0**,
see `LICENSE`.

**About the netlist**: the model is derived from the visual6502 / perfect6502 transistor netlist,
published by Greg James, Brian Silverman and Barry Silverman under **CC BY-NC-SA 3.0**
(attribution — non-commercial — share-alike). The netlist itself is not in this repository
(the clones under `src/` are local references and are not committed). **Commercial use of this
model requires a separate licence for the netlist data** — Apache-2.0 covers only the code and
documentation written here and does not change the upstream terms.
