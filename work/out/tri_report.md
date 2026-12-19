# The three-level L2, scoped to the address chain: it works, and it costs more
# than the CPU

Instrument: `work/gen_tri.py` (the generator), `work/gen/tri/*.v` (the block),
`work/tri_report.py` (this file).  Regenerate with

```
python3 work/gen_tri.py --verify          # the tables + one replay (~5 s)
python3 work/tri_report.py                # all three replays + both synth runs (~3 min)
```

## 1. What the block is

SPEC 9.16 showed the 16 address latches are **autonomous**: replaying one bit in
isolation -- its five nodes (latch, bus-side node, cross partner, q, z) plus
(phi2, data rail, bus bit) -- reproduces the full 90-node model on 1280/1280
samples.  This block is that observation turned into hardware:

* state = 5 nodes per bit as **2-bit levels** (0 V / 4 V / 5 V) = 160 flops;
* next state = one 13-input table per bit, filled by running the *reference
  model* over all 1944 reachable (state, input) combinations.  The 6248 rows
  the model never visits default to *hold* -- that is where the charge state
  lives;
* nothing is hand-written: the generator is the proof, the table is the
  artifact, and `abc` minimises each table, so the area below is the
  **cheapest** implementation of this function, not a strawman.

## 2. It replays the traces (0 errors in the contract class)

| trace | halves | errors, all samples | errors at phi2 |
|---|---|---|---|
| `m2` | 80 | 8 | **0 / 40** |
| `m1` | 1599 | 170 | **0 / 799** |
| `t300` | 599 | 58 | **0 / 299** |

The non-phi2 misses are the same once-per-half forcing artefact the ngspice
slice, the strength model and this block all share (halves 1, 3, 17, 27, 39,
...): the reference record is a post-edge sample of a circuit whose data
arrives inside the half.

## 3. What it costs

| flow | three-level chain (16 bits) | shipped L2 (whole CPU) | ratio |
|---|---|---|---|
| xc7: FDRE / LUT / MUXF | 160 / 2327 / 1483 | 409 / 1277 / 107 | 1.8x LUT |
| TR10 1 um: cells / mm2 | 7543 / 10.11 | 3149 / 4.773 | 2.1x area |

So closing the `ab` class (7164 of the 9641 contract mismatches, SPEC 9.12)
with a faithful three-level model would cost **more than twice the entire CPU**
-- for 16 of the 1725 nodes.  The 160 flops alone are 39 %% of the CPU's 409.
That is not an implementation detail: a level ladder plus a charge state per
node is an *analog* state, and the area is what an analog state costs when you
force it into flip-flops.

## 4. The decision this settles

The three-level L2 is therefore **not shipped, and not scheduled**: it is the
right model for predicting the pins (SPEC 9.16, 0 errors on three traces) and
the wrong model for the synthesizable path.  What the project keeps is the
split it already has:

* `work/strength/` -- the reference model, exact at the pins, used to *judge*
  the boolean L2 and to explain the `ab` class;
* `work/gen/nl6502_seq.v` -- the shipped boolean L2, unchanged, with its 5.58 %%
  forced ruler and its 42.06 %% contract score, and the `ab` class documented as
  an abstraction limit rather than a bug.

If the `ab` class ever has to be closed in silicon, it must be closed by
changing the *circuit* (a static, ratio-latched address register with a real
keeper), not by modelling charge in RTL.  That is a chip change, and it is out
of scope for a netlist-to-RTL project.

