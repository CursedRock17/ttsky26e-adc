#!/bin/sh
# Top-level LVS: extract build/ GDS, compare with netlist_top/ reference.
R=$(cd "$(dirname "$0")/../.." && pwd)
PDK_ROOT=${PDK_ROOT:-/home/cursedrock17/.ciel}
mkdir -p "$R/build/lvs"
magic -dnull -noconsole -rcfile $PDK_ROOT/sky130A/libs.tech/magic/sky130A.magicrc "$R/mag/lvs/top_extract.tcl" > "$R/build/lvs/extract.log" 2>&1
cat > "$R/build/lvs/ref.spice" <<EOR
.include $PDK_ROOT/sky130A/libs.ref/sky130_fd_sc_hd/spice/sky130_fd_sc_hd.spice
.include $PDK_ROOT/sky130A/libs.ref/sky130_fd_sc_hd/spice/sky130_ef_sc_hd__decap_12.spice
.include $R/netlist_top/tt_um_cursedrock17_adc.spice
EOR
cd "$R/netlist_top"
netgen -batch lvs "$R/build/lvs/tt_um_cursedrock17_adc.spice tt_um_cursedrock17_adc" \
  "$R/build/lvs/ref.spice tt_um_cursedrock17_adc" \
  $PDK_ROOT/sky130A/libs.tech/netgen/sky130A_setup.tcl "$R/build/lvs/top_lvs.out" > "$R/build/lvs/netgen.log" 2>&1
tail -30 "$R/build/lvs/top_lvs.out"
