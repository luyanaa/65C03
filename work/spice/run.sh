#!/bin/sh
# One command for the ABL/ABH ratio study: build the slice, emit the decks, run
# ngspice, sample every half cycle, rewrite work/out/spice_ratio_report.md.
#
# A system ngspice is used when present.  Machines without one (this repo has
# been run from checkouts that had ngspice removed) fall back to the nix package,
# which is how the committed numbers were regenerated:
#
#   sh work/spice/run.sh
#   NGSPICE=/path/to/ngspice sh work/spice/run.sh      # explicit binary
set -e
cd "$(dirname "$0")"
if [ -n "$NGSPICE" ] || command -v ngspice >/dev/null 2>&1; then
    exec python3 run_all.py "$@"
fi
if command -v nix-shell >/dev/null 2>&1; then
    exec nix-shell -p ngspice --run "python3 $(pwd)/run_all.py $*"
fi
echo "run.sh: no ngspice on PATH (set NGSPICE=...) and no nix-shell" >&2
exit 1
