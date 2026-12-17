#!/bin/sh
# schedule sweep: teach-forced per-latch accuracy of every SEQ_MODE variant
for mode in 1 2; do
  for cit in 1 2 3 4; do
    for st in 2 4 6; do
      SEQ_MODE=$mode COMMIT_ITER=$cit SETTLE_ITER=$st SEQ_OUT=/tmp/nl_$mode$cit$st.v \
        python3 gen_seq.py >/dev/null 2>&1 || { echo "gen fail $mode $cit $st"; continue; }
      iverilog -g2012 -o /tmp/s.vvp -s tb gen/tb_force.v /tmp/nl_$mode$cit$st.v 2>/dev/null || continue
      r=$(vvp /tmp/s.vvp +dump=out/m2.nodes | grep -o 'errors=[0-9]* ([0-9.]*%)')
      echo "mode=$mode citer=$cit settle=$st  $r"
    done
  done
done
