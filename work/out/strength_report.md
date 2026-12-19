# A discrete strength model for the address latch -- fitted on one trace,
# validated on two it has never seen

Instrument: `work/strength/swl.py` (the model) + `work/strength/run_strength.py`
(everything below).  Regenerate with

```
cd work/strength && python3 run_strength.py --spice      # ~10 min, runs ngspice too
cd work/strength && python3 run_strength.py              # ~1 min, model only
```

## 1. Why this exists

SPEC 9.13 measured that the 16 address latches are not precharge-shaped, and
SPEC 9.15 measured in ngspice that they are ratio-deterministic (every
decision won by >= 6:1, the high level is VDD-VT0 = 4.0 V, the low is a
ratio-decided 0..0.17 V).  So the L2 model does not fail because the netlist
is surprising; it fails because a two-valued node has no place to put
"charge held on 70 fF".  This model is the replacement SPEC 9.15 asked for:
a Bryant-style switch-level evaluator with a measured level ladder and a
strength per conducting path, once per half cycle.

## 2. The rules, in the order they are applied

1. A device conducts when `Vg - min(vd,vs) - VT0 > 0` (the lower terminal is
   the source).  Strength = `(W/L) * overdrive**P`, P = 2 (level 1).  KP
   cancels in every comparison, so strengths are in units of KP/2.
2. Conducting devices **merge** their terminals into one equipotential
   region.  This is what makes two pass gates in series charge both nodes to
   4.0 V instead of fighting each other (the first two versions of this
   engine evaluated them as independent tug-of-war contests and oscillated).
3. A region takes the level of its **strongest** path to a supply; the
   losing side of a tie leaves the region on its charge.  An enhancement
   pass gate delivers at most `Vg - VT0`; a depletion load delivers its rail.
4. One half cycle is **two** settles -- the data first (clock still at its
   previous level), then the edge -- because that is the order the deck
   applies them in, and it is not cosmetic: ngspice shows the data gate
   charging ABH0 from 0 to 2.7 V while cclk is still low (it needs ~200 ns:
   21 pF), and only then does the loop regenerate.

The only two numbers that could be called parameters are `P` (the exponent)
and `tau` (how much stronger the winner must be).  Section 3 shows the
measurement cannot identify either: the margin is 7.3:1 at worst.

## 3. Fit on `m2` (80 halves)

| P \ tau | 0.5 | 1 | 2 | 4 | 6 | 7 | 8 | 12 | 20 |
|---|---|---|---|---|---|---|---|---|---|
| **1** | **0** | **0** | **0** | **0** | **0** | **0** | **0** | 254 | 254 |
| **2** | **0** | **0** | **0** | **0** | **0** | **0** | **0** | 38 | 254 |
| **3** | **0** | **0** | **0** | **0** | **0** | **0** | **0** | 59 | 254 |
| **4** | **0** | **0** | **0** | **0** | **0** | **0** | **0** | 38 | 335 |

Errors are bit errors on the **phi2 samples** (16 nodes x 40 halves = 640),
the class the architectural contract reads; on all 1280 samples every cell of
the table carries the same constant 58, the once-per-half forcing artefact
that the ngspice slice shares (section 4).  Against the golden record
(`work/out/m2.nodes`).  The physical point (P = 2, tau = 1) is
exact, and so is every tau up to 7 -- because **no contested decision in the
whole trace is closer than 7.27:1** (median 14.4, 479 contested decisions out
of 80 halves).  The measured ratios of SPEC 9.15 (9.0 and 6.3 for the cross
pull-down, 1.33 and 0.92 for the data pass gate) come from the same W/L
numbers, so this is not a coincidence: the design has >= 6:1 margin by
construction, and any threshold inside that window reproduces the circuit.
The table is also the falsification test: past tau = 7 the model *breaks*,
which is what a model with content looks like.

## 4. Validation on two unseen traces

| trace | halves | record phi2 | record all halves | ngspice, all nodes,
| | | (the contract class) | (phi1 known-bad) | 200 halves |
|---|---|---|---|---|
| `m1` | 1599 | **0 / 12784** | 1027 / 25584 | **0 / 18000** |
| `t300` | 599 | **0 / 4784** | 353 / 9584 | **0 / 18000** |

The fit trace checked the same way: **0 / 7200** (all solved nodes, 80
halves).

The phi1 column is *not* a model failure: those samples are the once-per-half
forcing artefact of the instrument, and the next table shows that the model
misses exactly the same samples the transistor-level slice misses.

| trace | halves | model vs ngspice (16 nodes) | ngspice vs record | model vs
| | | | | record |
|---|---|---|---|---|
| `m2` | 80 | **0 / 1280** | 58 | 58 |
| `m1` | 1599 | **0 / 25584** | 1027 | 1027 |
| `t300` | 599 | **0 / 9584** | 353 | 353 |

* `m2`: model and ngspice miss the *same* set of halves vs the record (1, 3, 17, 27, 39, 51, 63, 75).
* `m1`: model and ngspice miss the *same* set of halves vs the record (1, 3, 17, 27, 39, 51, 63, 75, 87, 99, ...).
* `t300`: model and ngspice miss the *same* set of halves vs the record (1, 3, 17, 27, 39, 51, 63, 75, 87, 99, ...).

`m2` is the fit trace; `m1` (1599 halves) and `t300` (599 halves) were never
looked at during the fit.  `d4` is excluded because it is the D=4 sub-phase
grid (four records per half cycle) and `short` because all six of its
records are clk0-high, so neither is a consecutive-half sequence.

## 5. Which levels the model actually uses

| level | samples (`m2`, 16 nodes x 80 halves) | meaning |
|---|---|---|
| 4.0 V | 886 | pass-gate high = Vg - VT0 |
| 0.0 V | 394 | held low / charge |

No sample sits between the rungs, which is the discrete counterpart of the
ngspice finding (886 samples at 3.971-3.998 V, 394 at 0.000-0.170 V, none in
between).  The 0.17 V population is the one place the discrete model is
coarser than the circuit: it calls that node 0, and 0 is what the contract
reads.

## 6. What this settles, and what it does not

Settled: the address chain is *predictable* at the pin level with a level
ladder and a charge state, at zero fitting cost, on traces it has not seen.
Note what the ladder turned out to be -- **two rungs plus charge**, not the
three 9.15 predicted: the 0.17 V ratio level is a 0 at the pins (the model
calls it 0 and the contract agrees), so the third rung is not needed for the
pin prediction, only for the analog value.
The L2 collapse (all 16 pads to 0, then to 0xFFFF) is therefore an
abstraction failure, not a netlist surprise -- which is what SPEC 9.13
suspected and SPEC 9.15 could only assert from the ratio measurement.

Not settled, and deliberately not attempted here:

* **Charge sharing.** When a region has no path to a supply, each member
  keeps its own level instead of the C-weighted average.  That is why this
  is a *reference* model: it is not conservative about injected charge.
* **Time inside the half.** Two settles is the minimum that reproduces the
  deck; the real waveform has three regimes (data precharge, cclk rise,
  regenerate) and the model does not resolve them.
* **Nodes outside the slice.** `pcl`/`pch` are charged through a pass gate
  two hops from the slice, and the keeper/precharge ratio (SPEC 7.5, the 196
  remaining L2 group errors) is not in these 90 nodes.
* **Feeding this back into the synthesizable model** is a different task:
  the L2 generator would have to emit three-level nodes with a charge state,
  which is a different netlist, not a `FEAT=` switch.  That decision is not
  taken here.

