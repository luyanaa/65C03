#!/bin/bash
# The third ruler: architectural contract mismatches on the phi2 samples.
#
# SPEC.md 9.10 quotes 9641 wrong of 16640 phi2 samples over three traces
# (m2, m1, t300).  Every other knob in gen_seq.py is judged on the forced/free
# pair (tb_force + tb_cosim, 80 half cycles each, ~25 s).  This script is what
# that third number needs, and it costs ~30 minutes of simulation: 16640 half
# cycles through the pad co-sim testbench.
#
# usage:
#     ./contract_ruler.sh                       # shipped model
#     ./contract_ruler.sh gen/nl6502_seq.v      # any model file with module nl6502_flat
#     MAX=400 ./contract_ruler.sh               # smoke test on a prefix of each trace
#
# Prints one line per trace plus the total, in the unit SPEC.md uses:
#   "<trace>: wrong=<n> phi2=<n>"  -> the total over the three traces is the
#   9641-of-16640 figure.  Compare `wrong` only; `phi2` is the sample count.
set -u
cd "$(dirname "$0")"
MODEL=${1:-gen/nl6502_seq.v}
MAX=${MAX:-0}
echo "# model: $MODEL   (max records per trace: $MAX)"
iverilog -g2012 -o /tmp/pad_ruler.vvp -s tb gen/tb_pad_cosim.v "$MODEL" || exit 1
tot_w=0; tot_n=0
for t in m2 m1 t300; do
  if [ ! -f "out/$t.nodes" ]; then echo "$t: no out/$t.nodes -- skipped"; continue; fi
  vvp /tmp/pad_ruler.vvp +dump="out/$t.nodes" +rtl="/tmp/pad_$t.txt" +max="$MAX" \
      > "/tmp/pad_$t.log" 2>&1
  # dump line: h phi2 cp1 nerr_all nerr_phi2 <26 model bits>
  read -r w n < <(awk '$2 == 1 {w += $4; n += 1} END {print w+0, n+0}' "/tmp/pad_$t.txt")
  echo "$t: wrong=$w phi2=$n"
  tot_w=$((tot_w + w)); tot_n=$((tot_n + n))
done
echo "TOTAL: wrong=$tot_w phi2=$tot_n"
