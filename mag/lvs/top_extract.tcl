# Extract build/tt_um_cursedrock17_adc.gds to build/lvs/tt_um_cursedrock17_adc.spice
# magic -dnull -noconsole -rcfile $PDK_ROOT/sky130A/libs.tech/magic/sky130A.magicrc mag/lvs/top_extract.tcl
set ROOT [file normalize [file join [file dirname [info script]] .. ..]]
cd $ROOT/build/lvs
gds flatglob *_sky130_fd_pr__*
gds read $ROOT/build/tt_um_cursedrock17_adc.gds
load tt_um_cursedrock17_adc
select top cell
extract no all
extract do local
extract unique notopports
extract all
ext2spice lvs
ext2spice -o tt_um_cursedrock17_adc.spice
quit -noprompt
