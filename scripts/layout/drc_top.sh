#!/bin/sh
# Magic full DRC of build/tt_um_cursedrock17_adc.gds (same script as TT precheck)
R=$(cd "$(dirname "$0")/../.." && pwd); PDK_ROOT=${PDK_ROOT:-/home/cursedrock17/.ciel}
cd "$R/build" && magic -noconsole -dnull -rcfile $PDK_ROOT/sky130A/libs.tech/magic/sky130A.magicrc \
  "$R/scripts/layout/magic_drc.tcl" "$R/build/tt_um_cursedrock17_adc.gds" tt_um_cursedrock17_adc $PDK_ROOT \
  "$R/build/magic_drc.txt" "$R/build/magic_drc.mag" > "$R/build/magic_drc.log" 2>&1
grep -v "^ \|^---" "$R/build/magic_drc.txt"
