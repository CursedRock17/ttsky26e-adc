#!/bin/sh
# Regenerate mag/tt_um_cursedrock17_adc.mag + build/tt_um_cursedrock17_adc.{gds,lef}
R=$(cd "$(dirname "$0")/../.." && pwd); PDK_ROOT=${PDK_ROOT:-/home/cursedrock17/.ciel}
mkdir -p "$R/build"
magic -dnull -noconsole -rcfile $PDK_ROOT/sky130A/libs.tech/magic/sky130A.magicrc "$R/scripts/layout/top.tcl" > "$R/build/top.log" 2>&1
grep "TOPBLK\|TOP_DONE" "$R/build/top.log"
