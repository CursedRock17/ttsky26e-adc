# SPDX-License-Identifier: Apache-2.0
# Build the top-level layout tt_um_cursedrock17_adc (1x2 analog tile, sky130A).
#
# Run from anywhere:
#   magic -dnull -noconsole -rcfile $PDK_ROOT/sky130A/libs.tech/magic/sky130A.magicrc \
#         scripts/layout/top.tcl
#
# Writes: mag/tt_um_cursedrock17_adc.mag, build/tt_um_cursedrock17_adc.gds,
#         build/tt_um_cursedrock17_adc.lef  (gds/ and lef/ are NOT touched)
#
# Frame: TT 1x2 template pins (scripts/tt_analog_1x2.def), VDPWR/VGND met4
# stripes (magic_init_project.tcl convention), the hardened sar_digital macro
# (real GDS, read-only) at (8.0, 185.76), and met3 power buses tying the macro
# straps to the tile stripes. Analog block cells in mag/ are placed when present
# (scripts/layout/top_blocks.tcl).

set ROOT [file normalize [file join [file dirname [info script]] .. ..]]
set TOP  tt_um_cursedrock17_adc
file mkdir $ROOT/build $ROOT/build/mag

drc off
snap internal
crashbackups stop

# ---------------------------------------------------------------------------
# 1. digital macro: real geometry, read-only (streamed out verbatim)
# ---------------------------------------------------------------------------
gds readonly true
gds rescale false
gds read $ROOT/digital/macro/sar_digital.gds
set dcells [cellname list allcells]

# ---------------------------------------------------------------------------
# 2. template pins (creates cell tt_um_template)
# ---------------------------------------------------------------------------
def read $ROOT/scripts/tt_analog_1x2.def
cellname rename tt_um_template $TOP
load $TOP
select top cell
# prBoundary for the whole tile
box 0 0 161um 225.76um
property FIXED_BBOX [box values]

# power stripes, same as magic_init_project.tcl
proc draw_power_stripe {name x} {
    box $x 5um $x 220.76um
    box width 2um
    paint met4
    label $name FreeSans 0.25u -met4
    port make
    port use [expr {$name eq "VGND" ? "ground" : "power"}]
    port class bidirectional
    port connections n s e w
}
draw_power_stripe VDPWR 1um
draw_power_stripe VGND  4um

# ---------------------------------------------------------------------------
# 3. place the macro: origin at (8.0, 185.76)
# ---------------------------------------------------------------------------
proc um {v} { return "${v}um" }
proc rect {layer x0 y0 x1 y1} {
    box [um $x0] [um $y0] [um $x1] [um $y1]
    paint $layer
}
box 8um 185.76um 8um 185.76um
getcell sar_digital child 0 0
identify u_digital
# Origin check: the cell's bbox must start where the LEF says (0,0)
set MX 8.0
set MY 185.76

# ---------------------------------------------------------------------------
# 4. macro power -> tile stripes
#    VPWR straps x = 19.72/69.72/119.72, VGND 23.02/73.02/123.02 (macro),
#    y 2.48..35.60. Extend each strap down in met4 to a met3 bus below the
#    macro and drop via3s. VDPWR bus y 182.6..184.2, VGND bus y 180.4..182.0.
# ---------------------------------------------------------------------------
set PBUS {182.6 184.2}
set GBUS {180.4 182.0}
lassign $PBUS py0 py1
lassign $GBUS gy0 gy1
# buses (met3), full span from the tile stripe to the last strap
rect metal3 1.0 $py0 [expr {$MX + 121.32}] $py1
rect metal3 4.0 $gy0 [expr {$MX + 124.62}] $gy1
# via3 on the tile stripes
rect via3 1.3 [expr {$py0 + 0.2}] 2.7 [expr {$py1 - 0.2}]
rect via3 4.3 [expr {$gy0 + 0.2}] 5.7 [expr {$gy1 - 0.2}]
foreach x {19.72 69.72 119.72} {
    set x0 [expr {$MX + $x}]
    set x1 [expr {$x0 + 1.6}]
    rect metal4 $x0 $py0 $x1 [expr {$MY + 3.0}]
    rect via3 [expr {$x0 + 0.2}] [expr {$py0 + 0.2}] [expr {$x1 - 0.2}] [expr {$py1 - 0.2}]
}
foreach x {23.02 73.02 123.02} {
    set x0 [expr {$MX + $x}]
    set x1 [expr {$x0 + 1.6}]
    rect metal4 $x0 $gy0 $x1 [expr {$MY + 3.0}]
    rect via3 [expr {$x0 + 0.2}] [expr {$gy0 + 0.2}] [expr {$x1 - 0.2}] [expr {$gy1 - 0.2}]
}

# ---------------------------------------------------------------------------
# 5. analog blocks + routing (only what exists in mag/)
# ---------------------------------------------------------------------------
set blocks_tcl [file join $ROOT scripts layout top_blocks.tcl]
if {[file exists $blocks_tcl]} { source $blocks_tcl }

# ---------------------------------------------------------------------------
# 6. save + export
# ---------------------------------------------------------------------------
select top cell
box 0 0 161um 225.76um
property FIXED_BBOX [box values]
# macro + std-cell views (GDS read-only abstracts) go to build/mag, not mag/
set dcells [lsearch -all -inline -not -exact $dcells "(UNNAMED)"]
foreach c $dcells { cellname filepath $c $ROOT/build/mag }
writeall force {*}$dcells
load $TOP
gds write $ROOT/build/$TOP.gds
lef write $ROOT/build/$TOP.lef -hide -pinonly
# last: saving under a path renames the cell in memory
save $ROOT/mag/$TOP.mag
puts "TOP_DONE"
quit -noprompt
