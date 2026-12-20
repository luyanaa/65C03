#!/bin/sh
# Run one of the repo's "docker-canonical" yosys flows outside the container.
#
#   sh work/syn_local.sh work/syn_flat_asic.ys     # CPU baseline, TR10
#   sh work/syn_local.sh work/syn_tri_asic.ys      # three-level chain, TR10
#
# The flows carry /work/... (the IIC-OSIC-TOOLS mount) and /TR10/... paths.  This
# rewrites them to this checkout and to ~/TR10 in a temp copy -- the committed
# files stay container-canonical, which is what the existing numbers were made
# with.  A yosys that can read the TR10 liberty is required: the system 0.52
# segfaults on it, so run under `nix-shell /opt/librelane` (0.62) e.g.
#
#   nix-shell /opt/librelane --run 'sh work/syn_local.sh work/syn_flat_asic.ys'
#
# Set TR10LIB to override the library path.
set -e
[ $# -eq 1 ] || { echo "usage: $0 <flow.ys>" >&2; exit 2; }
repo=$(cd "$(dirname "$0")/.." && pwd)
lib=${TR10LIB:-$HOME/TR10/libs.ref/TR10_cmp_sc/lib/TR10_cmp_sc__typ_5p0V_25C.lib}
tmp=$(mktemp /tmp/synlocal.XXXXXX.ys)
sed -e "s|/work/|$repo/|g" -e "s|/TR10/libs.ref/TR10_cmp_sc/lib/TR10_cmp_sc__typ_5p0V_25C.lib|$lib|g" "$1" > "$tmp"
echo "# $1 -> $tmp (repo $repo, lib $lib)" >&2
yosys -s "$tmp"
