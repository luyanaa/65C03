# The 13 dynamic nodes: moved out of `if (load)` into the settle loop

Generator fix in `work/gen_seq.py` (uncommitted), RTL regenerated as `work/gen/nl6502_seq.v`
(md5 `6156f81135a5f4da22915bbfa401b556`, was `0ca4a4d1…`). Nothing was committed or pushed;
`SPEC.md` / `README.md` / `MEMORY.md` were not touched.

## Result

| | old | new | verdict |
|---|---|---|---|
| **(a)** free-running `out/m2.nodes`, 80 halves | `cosim: half_cycles=80 errors=17244 first_bad_node=65` | `cosim: half_cycles=80 errors=15557 first_bad_node=13` | **PASS**, −1687 (−9.8 %), 12.73 % of 122160 samples wrong |
| **(b)** teacher-forced `gen/tb_force.v` | `force: records=80 latch_transitions=32800 errors=1966 (5.99%) first_bad_q=4` | `force: records=80 latch_transitions=32800 errors=1878 (5.73%) first_bad_q=4` | **PASS**, −88 (−4.5 %) |
| **(c)** nodes_with_errors, free-running | `cosim: nodes_with_errors=643 of 1725` | `cosim: nodes_with_errors=618 of 1725` | −25 nodes |
|  (c) teacher-forced, latches with ≥1 wrong next state | 203 of 410 (`out/force_pair.csv`, 1966 rows) | 201 of 410 (1878 rows) | −2 |
|  (c) the 13 dynamic nodes alone, `out/m2.nodes` | 116 wrong halves (534:5 654:1 741:10 898:10 **1201:80** 1331:5 1698:5) | 26 (534:5 654:1 801:5 1331:5 1698:10) | −90 |
| **(d)** ten-trace RDY sweep, 400 halves | `errors=94115` (base) / `95228` (s1) / `98152` (s9) | `86657` / `86295` / `88289` | **FAIL on the strict criterion** (no address-level freeze; the mechanism is now live) — see below |
| **(e)** xc7 `syn_xc7.ys` | 409 FDRE / 1337 LUT / 118 MUXF | 409 FDRE / 1337 LUT / 118 MUXF | unchanged |
| **(e)** TR10 `syn_flat_asic.ys` | 3300 cells / 4.9570 mm² | 3300 cells / 4.9570 mm² | unchanged |
| **(f)** `gen_flat.py` vs HEAD | — | byte-identical, `3/3 identical` | unchanged |
| **(f)** `zw_gate.py` (FEAT=zw) | 11/11 pass | **9/11 pass**, 2 expected fails | see below |

Both rulers improved. What got worse: three of the 13 nodes (801, 1068, 1698), and one secondary
statistic — `nodes_with_errors` at the same total (643 → 618 here, but 550 in the "loop only"
variant below). Everything is under "what is still wrong".

## What moved, and the 3 that did not

`gen/loop_rule.csv` + `gen/dyn_init.csv` define exactly 13 dynamic nodes (the `loop_q` register file
of the flat core, `gen/nl6502_flat.v:2963`):

The fan-out that made this matter: in the generated RTL `v[248]` is read by **21** `en/dn/up` lines
of the latch array (943 by 458, 710 by 277 — the clock chain was never the problem), counted with
`grep -E '^\s+(en|dn|up)[0-9]+ = ' gen/nl6502_seq.v | grep -c 'v\[248\]'`.

**10 moved into the settle loop** (ordinary node equations, `item['N<node>']`, evaluated in
topological order in `task settle`, `SEQ_MODE=4` order unchanged):
`248 notRdy0`, `534 dpc23_SBAC`, `741 dpc31_PCHPCH`, `801 dpc0_YSB`, `898 dpc39_PCLPCL`,
`1068 dpc8_nDBADD`, `1201 dpc18_#DAA`, `1263 dpc2_XSB`, `1331 dpc26_ACDB`, `1698 dpc24_ACSB`.

**3 kept out, deliberately** (`rule=togg` in `gen/loop_rule.csv`): `654 dpc7_SS`, `710 cp1`,
`943 cclk`. These are not charge nodes that the cloud reads back — they are the clock chain itself:
their `nl_buf` equation *is* the cross-coupled inverter pair, i.e. the flip. They stay on the
explicit phase flip (`emit_flip`, one at a time with a `settle` between flips, `SEQ_MODE=4`) and
keep their `DYN_INIT` level, exactly as before.

The split is measured, not assumed: replacing the explicit flip with an in-loop equation for all 13
(`sed 's/if dyn_rule.get(n) == .togg.:/if False:/'` on a copy, `DYN_HOLD=0`) gives **free 15204**
(better!) but **forced 2450 = 7.47 %** (30 % worse than 1878 = 5.73 %). The teacher-forced ruler is
the one that measures the per-equation next-state function, while the free-running number is
dominated by accumulated trajectory divergence, so the 3 stay on the flip. Revisit only with both
rulers in hand.

Two smaller corrections came with it, and they are separable — both measured:

* **load level** now comes from `gen/dyn_init.csv` for all 13 (the file documents it as the charge
  state at the load record: *"state bits (charge), so the environment supplies them at load"*).
  The old code instead evaluated `dyn_expr` on the all-zero node vector, which gave 0 for all 13;
  `dyn_init[1201] = 1`. Node **1201 is fixed by the loop alone** (its equation yields 1 once it is
  evaluated at all), but the `DYN_INIT` level is what the rulers like: keeping the old all-zero
  load init costs **15850 free / 2007 forced (6.12 %)** against 15557 / 1878, at the price of
  `nodes_with_errors` 550 → 618 (fewer nodes ever wrong, wrong more often). Revert with
  `sed 's/_v = "1.b%d" % dyn_init\[n\]/_v = "1\'b0"/'` if the node count matters more than the rulers.
* **dead code removed**: `l_items` / `loop_q` / `loop_next` / `emit_loopq()` / the never-emitted
  `'L'` and `'G'` settle branches (the `'G'` one referenced an undefined `LOOP_PHASE`). The
  generator now prints
  `dynamic nodes: 10 in the settle loop [...] , 3 clock-chain (explicit flip) [654, 710, 943]`.

Header self-description updated in the generated RTL (rulers 1878/32800 and 15557/122160, node
ledger split 10 + 3, new hard constraint 4 = "the 10 must be in the loop, the 3 must stay out").

## Node-by-node, the 13 dynamic nodes (wrong halves)

`out/m2.nodes`, 80 halves, rdy tied high (`tb_cosim` semantics):

| node | 248 | 534 | 654 | 710 | 741 | 801 | 898 | 943 | 1068 | 1201 | 1263 | 1331 | 1698 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| old | 0 | 5 | 1 | 0 | 10 | 0 | 10 | 0 | 0 | **80** | 0 | 5 | 5 |
| new | 0 | 5 | 1 | 0 | **0** | 5 | **0** | 0 | 0 | **0** | 0 | 5 | 10 |

Ten RDY traces, 400 halves (`errors` / node 248 / node 1201):

| trace | errors old→new | nodes_err old→new | 248 old→new | 1201 old→new |
|---|---|---|---|---|
| base | 94115 → 86657 | 722 → 689 | 0 → 0 | 400 → 0 |
| s1_phi1_read | 95228 → 86295 | 792 → 727 | 10 → 0 | 400 → 0 |
| s2_phi2_read | 95609 → 87110 | 795 → 752 | 10 → 2 | 400 → 0 |
| s3_phi1_write | 95493 → 86781 | 807 → 723 | 10 → 0 | 400 → 0 |
| s4_phi2_write | 95164 → 86883 | 794 → 761 | 8 → 2 | 400 → 0 |
| s5_phi1_incwr | 95258 → 86414 | 790 → 741 | 10 → 0 | 400 → 0 |
| s6_phi2_incwr | 95282 → 86960 | 785 → 760 | 6 → 2 | 400 → 0 |
| s7_phi1_fetch | 94383 → 85501 | 788 → 729 | 10 → 0 | 400 → 0 |
| s8_phi2_fetch | 94902 → 86553 | 789 → 759 | 10 → 2 | 400 → 0 |
| s9_long_read | 98152 → 88289 | 792 → 748 | 40 → 2 | 400 → 0 |

Remaining errors on those nodes (new): 534 14–33, 654 1, 801 12–18, 1068 12–13, 1698 48–53,
1331 12–18 (unchanged from old); 741/898 66–76 → 0.

## (d) The freeze: fail on the address, pass on the mechanism

`analyze_rdy_cosim.py` (same arguments as before, `+max=0`, core tag `new`):

| trace | AB in window: trace / RTL | (AB,R/W) per phi2: trace / RTL | latches changing per half in the window: trace / old / new | bus resumes: trace / RTL |
|---|---|---|---|---|
| s1 | `4001` / `FFFF` | `4001,1` / `FFFF,1` | 13 / 13 / **6** | 31 / None |
| s2 | `0010` / `FFFF` | `0010,1` / `FFFF,1` | 14 / 7 / **6** | 33 / None |
| s3 | `4003` / `FFFF` | `4003,1` / `FFFF,1` | 16 / 12 / **13** | 37 / None |
| s4 | `0011`,`4004` / `FFFF` | `0011,0 / 4004,1` / `FFFF,0 / FFFF,1` | 6 / 10 / **6** | 39 / None |
| s5 | `0010` / `FFFF` | `0010,1` / `FFFF,1` | 10 / 10 / **10** | 49 / None |
| s6 | `0010`,`4006` / `FFFF` | `0010,0 / 4006,1` / `FFFF,0 / FFFF,1` | 6 / 7 / **6** | 47 / None |
| s7 | `FFFD` / `FFFF` | `FFFD,1` / `FFFF,1` | 20 / 11 / **17** | 27 / None |
| s8 | `4000` / `FFFF` | `4000,1` / `FFFF,1` | 6 / 10 / **6** | 29 / None |
| s9 | `0010` / `FFFF` | `0010,1` / `FFFF,1` | 14 / 7 / **6** | 63 / None |
| base | (no stall: `rdy=0` never occurs) | — | — | — |

* **One address for the window / same (AB,R/W) per phi2**: trivially true (`FFFF`), but it is the
  *wrong* address — the model's AB leaves the trace at half 7 and sticks at `FFFF` from half 14 in
  every run, ten half cycles before the first stall. This fix does not move that (`first_AB_diff=7`
  before and after). **The address-level freeze is therefore not demonstrated.**
* **Resume at the trace's half cycle**: no — releasing `rdy` never moves the RTL's AB.
* **What did change, and it is causal**: the stall now reaches the model.
  - `rdy` tied low for 80 halves over `trace_rdy_base`: `errors=21422 nodes_with_errors=818
    first_bad_node=16`, against `errors=15388 nodes_with_errors=684` with `rdy` driven from the
    trace. The old core moved by only +750 errors / +10 nodes for the same experiment.
  - In 6 of 10 traces the non-clock state stops advancing during the stall: the model drops to
    6 changes per half, which is exactly its own `latch_class=toggle` clock chain (6 of 410), and
    returns to 12–32 after the release. `+tie=1` on s1 keeps 13 per half, so it is `rdy` that does
    it. Where the golden trace's own churn is 6 (s4, s6, s8) the model now matches it exactly.
  - The traces where the model stays short (s1/s2/s9: model 6, trace 13–14) are the *golden clock
    chain* being 14 bits wide against the model's 6 — see "what is still wrong" item 2. It is not
    an effect of the stall.
  - s3 (12→13) and s7 (11→17) move towards the trace's 16 / 20.

Re-run on the final `gen/nl6502_seq.v` (`fin` tag) the whole sweep reproduces the table above
identically, and so do the controls quoted in the bullets (same `errors` / `nodes_with_errors`,
same per-trace summary line).

## Variants measured (all with `iverilog gen/tb_cosim.v` and `gen/tb_force.v`, `out/m2.nodes`)

| variant | free (want < 17244) | forced (want < 1966) | note |
|---|---|---|---|
| **shipped**: 10 in loop, `DYN_HOLD=0`, DYN_INIT load | **15557** | **1878 (5.73 %)** | 618 nodes with errors |
| `DYN_HOLD=1` (charge form `dn?0:up?1:hold`) | 25978 | 3602 (10.98 %) | much worse — the up/dn split is incomplete |
| all 13 in loop, no explicit flip | 15204 | 2450 (7.47 %) | better free, worse forced |
| old all-zero load init (loop only) | 15850 | 2007 (6.12 %) | 550 nodes with errors |
| `SETTLE_ITER=8` | 15557 | 1878 (5.73 %) | fixpoint already at 4 |
| `SEQ_MODE=0` | 15353 | 1873 (5.71 %) | schedule for a separate round |

## Exact commands (from `~/6503/work`)

```bash
# generator + RTL
python3 gen_seq.py                        # -> gen/nl6502_seq.v

# (a) free running
iverilog -g2012 -o /tmp/c.vvp -s tb gen/tb_cosim.v gen/nl6502_seq.v && vvp /tmp/c.vvp

# (b) teacher forced
python3 gen_force_tb.py
iverilog -g2012 -o /tmp/f.vvp -s tb gen/tb_force.v gen/nl6502_seq.v && vvp /tmp/f.vvp +dump=out/m2.nodes

# (c) per-node histogram.  The committed gen/tb_cosim.v never zeroes its nerr[] array, so it always
#     prints nodes_with_errors=0; these two edits make the same testbench report a usable histogram
#     (it is the same compare list, the same stimulus, the same 17244/15557 total):
sed -e 's/    errors = 0; badnode = -1; h = 0;/    errors = 0; badnode = -1; h = 0; for (kk = 0; kk < 1725; kk = kk + 1) nerr[kk] = 0;/' \
    -e 's/if (nerr\[kk\] != 0 && np < 25)/if (nerr[kk] != 0)/' gen/tb_cosim.v > /tmp/tb_cosim_nc.v
iverilog -g2012 -o /tmp/nc2.vvp -s tb /tmp/tb_cosim_nc.v gen/nl6502_seq.v && vvp /tmp/nc2.vvp +dump=out/m2.nodes
#     teacher-forced per-latch detail: distinct latch indices in out/force_pair.csv

# (d) ten-trace RDY sweep (all ten, 400 halves each, per-node log + per-half RTL dump)
python3 gen_rdy_cosim_tb.py
sed 's/if (nerr\[kk\] != 0 && np < 25)/if (nerr[kk] != 0)/' gen/tb_rdy_cosim.v > /tmp/tb_nodecount.v
iverilog -g2012 -o /tmp/nc.vvp -s tb /tmp/tb_nodecount.v gen/nl6502_seq.v
for T in base s1_phi1_read s2_phi2_read s3_phi1_write s4_phi2_write \
         s5_phi1_incwr s6_phi2_incwr s7_phi1_fetch s8_phi2_fetch s9_long_read; do
  vvp /tmp/nc.vvp +dump=out/trace_rdy_$T.nodes +max=0 +rtl=/tmp/rtl_$T.txt > /tmp/rdy_$T.log
done
python3 analyze_rdy_cosim.py new /tmp/logs /tmp/rtl_new
#     controls
vvp /tmp/nc.vvp +dump=out/trace_rdy_base.nodes +max=80 +tie=1
vvp /tmp/nc.vvp +dump=out/trace_rdy_base.nodes +max=80 +tie=0

# (e) synthesis (unchanged inputs -> unchanged netlist; re-run to prove it)
docker run --rm -v ~/6503:/work -v ~/TR10:/TR10 hpretl/iic-osic-tools:latest --skip yosys -s /work/work/syn_xc7.ys
docker run --rm -v ~/6503:/work -v ~/TR10:/TR10 hpretl/iic-osic-tools:latest --skip yosys -s /work/work/syn_flat_asic.ys
#     area = sum(count * liberty area) over gen/nl6502_flat_mapped.v = 4956985.4 um^2 = 4.9570 mm^2

# (f) other consumers
python3 gen_flat.py && git status --porcelain gen/         # no change
python3 zw_gate.py                                         # ~3 min
```

## What is still wrong

1. **The bus freeze is still not reproducible.** The model's address bus is wrong from half 7 and
   stuck at `FFFF` from half 14, long before any stall; `first_AB_diff=7` in all ten traces, before
   and after. Until the pre-half-7 divergence is fixed, no address-level RDY claim can be made.
2. **The freeze is partial.** 6 of 410 latches (the `latch_class=toggle` clock chain) keep changing
   every half while `rdy` is low; the golden trace shows 14. So even a correct stall would show
   churn in the high tens, not 0. The extracted clock chain is 6 bits, the netlist's is 14.
3. **`zw_gate.py` fails 2 of 11 checks — by design, not by breakage:**
   `[FAIL] baseline byte-identical` (it compares the regenerated RTL against `git HEAD`, and this
   fix is uncommitted) and
   `[FAIL] rulers with FEAT=zw  free 15557 (want 17244), forced 1878 (want 1966)`
   (`WANT_FREE, WANT_FORCED = 17244, 1966` in `work/zw_gate.py:65` must be updated with the new
   rulers). The other 9 pass, including `netlist nodes untouched 320/320`, the frame counter,
   the address formula, the reset pin and all four flat-core checks.
4. **Three of the 13 got worse** (wrong halves): `801` 0→5 on m2 and 0→12–18 on the rdy traces,
   `1068` 0→12–13 on the rdy traces, `1698` 5→10 on m2 and 13→48–53 on the rdy traces. They are now
   driven by an equation that was never evaluated before, so this is newly *visible* error rather
   than new breakage — but it is real, it costs more than 801/1068 were ever worth, and it is why
   the totals are 15557 / 1878 and not lower.
5. **The faithful charge form is worse.** `DYN_HOLD=1` (pull-down ? 0 : pull-up ? 1 : hold, which is
   what a charge node does) measures **25978 free / 3602 forced (10.98 %)** versus 15557 / 1878 for
   the bare `up & ~dn` term that ships as the default. Diagnosis: `gen/nl_buf_updn.v` has `f2=0` for
   all 13 nodes, i.e. the up/dn split of those nodes is not a complete transistor enumeration, so
   "neither path conducts" fires when it should not and the node freezes at a wrong level. Do not
   flip `DYN_HOLD` to 1 without first fixing that split.
6. **`SETTLE_ITER` is not a factor**: `SETTLE_ITER=8` gives exactly 15557 / 1878, so the in-loop
   equations are a fixpoint at 4 passes, not a delay chain. No tuning was left on the table there.
7. **Observation, not done**: with the dynamic nodes fixed, the old M23 schedule is now marginally
   better than the shipped one — `SEQ_MODE=0` gives `15353 / 1873 (5.71 %)` against
   `SEQ_MODE=4`'s `15557 / 1878`. The header's claim "flipping first costs 12.5 % vs 9.4 %" no
   longer holds; that is a schedule decision for a separate round.
8. **Stale tracked artifacts (pre-existing, not from this fix):** the committed
   `gen/stat_xc7.txt` / `gen/stat_flat_asic.txt` / `gen/nl6502_flat_mapped.v` are from an older
   Yosys (394 FDRE / 3108 cells / 410 DFF) and `gen/nl6502_flat_zw.v`, `gen/fpga/nl6502_fpga_zw.v`,
   `gen/flat_residual_zw.csv` are older than commit `20db8a2` (`c_in` 437 vs 438, `b_in` 183 vs
   198). I restored all of them rather than ship unrelated churn; re-running the documented
   commands rewrites them.
9. `gen_cosim_tb.py` does **not** reproduce the committed `gen/tb_cosim.v`: the script never writes
   the `nerr[]`/`nb`/`np`/`kk` block, so `python3 gen_cosim_tb.py` emits a testbench that does not
   compile, and its compare list is 1526 nodes where the committed tb has 1527 (node 89 became a
   pad input in `20db8a2`). (a) therefore used the committed `gen/tb_cosim.v` unchanged; the
   generator was not regenerated over it.

## Files changed in the working tree (nothing committed)

| file | why |
|---|---|
| `work/gen_seq.py` | the fix (10 nodes into the settle loop, `DYN_HOLD`, DYN_INIT load values, dead `loop_q` code removed, header text) |
| `work/gen/nl6502_seq.v` | regenerated |
| `work/gen/nl6502_seq_zw.v` | regenerated by `zw_gate.py` (FEAT=zw, same fix) |
| `work/gen/tb_rdy_cosim.v` | regenerated by the documented command; drift vs HEAD = node 89 no longer compared + missing name annotations (both from `20db8a2`, not from this fix) |
| `work/out/force_pair.csv`, `work/out/force_val.csv`, `work/out/resid_{bits,half,node,val}.csv` | measurement outputs rewritten by the runs above, now consistent with the new model |
