#!/bin/sh
# One command for the ABL/ABH ratio study: build the slice, emit the decks, run
# ngspice, sample every half cycle, rewrite work/out/spice_ratio_report.md.
set -e
cd "$(dirname "$0")"
exec python3 run_all.py "$@"
