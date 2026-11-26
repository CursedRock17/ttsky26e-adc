#!/usr/bin/env bash
# Run one ngspice testbench at one or more corners.
#
#   sim/run.sh <block> <corner> [<corner> ...]
#   sim/run.sh comparator tt ss ff sf fs
#   sim/run.sh comparator tt_mm            # Monte Carlo (see tb deck)
#
# Env:
#   PDK_ROOT    default /foss/pdks (IIC-OSIC-TOOLS)
#   PDK         default sky130A
#   MODEL_TREE  ngspice (default) or combined. Use ngspice for sign-off:
#               xschem's default "combined" tree understates mismatch and
#               leaves some pfet corner knobs off (docs/design-notes.md).
set -euo pipefail

block=${1:?usage: run.sh <block> <corner>...}
shift
[ $# -ge 1 ] || { echo "give at least one corner" >&2; exit 2; }

PDK_ROOT=${PDK_ROOT:-/foss/pdks}
PDK=${PDK:-sky130A}
MODEL_TREE=${MODEL_TREE:-ngspice}
lib="$PDK_ROOT/$PDK/libs.tech/$MODEL_TREE/sky130.lib.spice"
here=$(cd "$(dirname "$0")" && pwd)
tb="$here/$block/tb_$block.spice"

[ -f "$lib" ] || { echo "model lib not found: $lib" >&2; exit 1; }
[ -f "$tb" ]  || { echo "testbench not found: $tb" >&2; exit 1; }

mkdir -p "$here/$block/out"
for corner in "$@"; do
  # refuse corner names this PDK's lib file does not define
  if ! grep -qiE "^\.lib[[:space:]]+$corner\b" "$lib"; then
    echo "corner '$corner' is not a .lib section in $lib" >&2
    echo "sections available:" >&2
    grep -iE '^\.lib[[:space:]]' "$lib" | awk '{print "  " $2}' >&2
    exit 1
  fi
  echo ".lib $lib $corner" > "$here/common/corner.spice"
  echo "== $block @ $corner ($MODEL_TREE)"
  (cd "$here/$block" && ngspice -b "tb_$block.spice" -o "out/$corner.log")
  grep -iE '^[a-z_0-9]+ *= ' "$here/$block/out/$corner.log" | sed "s/^/  /" || true
done
