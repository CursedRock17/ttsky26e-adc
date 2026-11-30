# cdac_slice: one bottom-plate switch of the CDAC (netlist/cdac_slice.spice).
# Nine identical copies stack vertically at the right of the CDAC array.
#
# Run from mag/:
#   magic -dnull -noconsole -rcfile $PDK_ROOT/sky130A/libs.tech/magic/sky130A.magicrc \
#         ../scripts/layout/cdac_slice.tcl
#
# Cell 33.2 x 6.8 um, origin at lower left; 9 copies stack at 6.8 um pitch.
# Layers: li1, met1, met2, met3 only (no met4/met5).
#   row N (y = 1.6):  XTn (nfet 5/0.15), XPd (nfet 1/1), rotated 90 deg
#   std cells (y0 = 0.44): nor2_1 (Xg2), nand2_1 (Xg1), tapvpwrvgnd_1
#   row P (y = 5.1):  XTp x2 (pfet 8/0.15), XPu (pfet 8/0.15), rotated 90 deg
# Pins:
#   vertical met3 rails, full height y 0-6.8 (abut when stacked):
#     vin 3.0-3.6, sb 7.3-7.95, vss 8.3-8.9, sb_n 13.84-14.44, vdd 15.2-15.8,
#     vref 27.3-27.9
#   bp: met3 x 0.0-0.6, y 1.3-5.6 on the left edge (toward the array)
#   d:  met2 x 32.7-33.2, y 0.86-1.14 on the right edge
# Writes mag/cdac_slice.mag (+ cdac_slice_sky130_fd_pr__* device cells) and
# mag/lvs/cdac_slice.spice. LVS:
#   netgen -batch lvs "lvs/cdac_slice.spice cdac_slice" "lvs/cdac_slice_ref.spice cdac_slice" \
#          $PDK_ROOT/sky130A/libs.tech/netgen/sky130A_setup.tcl lvs/cdac_slice.out
proc rect {layer x1 y1 x2 y2} { box ${x1}um ${y1}um ${x2}um ${y2}um; paint $layer }
# place a gencell device rotated 90 deg (W along x) centred at (cx, cy)
proc dev {name type cx cy args} {
  box 0 0 0 0
  eval magic::gencell sky130::$type $name $args
  select cell $name
  rotate 90
  set b [select bbox]
  set x0 [expr {([lindex $b 0]+[lindex $b 2])*0.0025}]
  set y0 [expr {([lindex $b 1]+[lindex $b 3])*0.0025}]
  set dx [expr {round(($cx - $x0)/0.005)*0.005}]
  set dy [expr {round(($cy - $y0)/0.005)*0.005}]
  if {$dx >= 0} {move e ${dx}um} else {move w [expr {-$dx}]um}
  if {$dy >= 0} {move n ${dy}um} else {move s [expr {-$dy}]um}
  select clear
}
proc sq {layer x y h} { rect $layer [expr {$x-$h}] [expr {$y-$h}] [expr {$x+$h}] [expr {$y+$h}] }
# via1 on a device strip (m1 strip widened locally) under an m2 strap
proc v1 {x y} {
  rect m1 [expr {$x-0.16}] [expr {$y-0.145}] [expr {$x+0.16}] [expr {$y+0.145}]
  sq via1 $x $y 0.13
}
# m2 -> m3 on a 0.28 um m2 strap (the strap gives the m2 enclosure)
proc s2s {x y} { sq via2 $x $y 0.14; sq m3 $x $y 0.185 }
# m1 -> m2 pad
proc s1 {x y} { rect m1 [expr {$x-0.16}] [expr {$y-0.16}] [expr {$x+0.16}] [expr {$y+0.16}]; sq via1 $x $y 0.13; sq m2 $x $y 0.185 }
# m2 -> m3 pad
proc s2 {x y} { sq m2 $x $y 0.185; sq via2 $x $y 0.14; sq m3 $x $y 0.185 }
# li pin -> m1 (mcon)
proc s0 {x y} { sq mcon $x $y 0.085; rect m1 [expr {$x-0.145}] [expr {$y-0.16}] [expr {$x+0.145}] [expr {$y+0.16}] }
proc pin {name layer x1 y1 x2 y2} {
  box ${x1}um ${y1}um ${x2}um ${y2}um
  label $name c $layer
  port make; port use signal; port class inout
}

drc off
snap internal
# start from scratch: an old cdac_slice.mag would bring back its gencell instances
foreach f [glob -nocomplain cdac_slice.mag cdac_slice_sky130_fd_pr__*.mag] { file delete $f }
load cdac_slice -force
select top cell; erase *

set H 6.8; set W 33.2
set yN 1.6; set yP 5.1; set y0 0.44

# ---- devices ----
dev cdac_slice_tn  sky130_fd_pr__nfet_01v8 4.85   $yN w 5 l 0.15 nf 1 guard 1 viagr 100
dev cdac_slice_pd  sky130_fd_pr__nfet_01v8 10.35  $yN w 1 l 1    nf 1 guard 1 viagr 100
dev cdac_slice_tp0 sky130_fd_pr__pfet_01v8 6.395  $yP w 8 l 0.15 nf 1 guard 1 viagl 100
dev cdac_slice_tp1 sky130_fd_pr__pfet_01v8 16.985 $yP w 8 l 0.15 nf 1 guard 1 viagl 100
dev cdac_slice_pu  sky130_fd_pr__pfet_01v8 27.575 $yP w 8 l 0.15 nf 1 guard 1 viagl 100

# ---- standard cells ----
addpath $::env(PDK_ROOT)/sky130A/libs.ref/sky130_fd_sc_hd/mag
box 12.5um ${y0}um 12.5um ${y0}um;   getcell sky130_fd_sc_hd__nor2_1
box 13.88um ${y0}um 13.88um ${y0}um; getcell sky130_fd_sc_hd__nand2_1
box 15.26um ${y0}um 15.26um ${y0}um; getcell sky130_fd_sc_hd__tapvpwrvgnd_1

# ---- wells ----
rect nwell 1.3 [expr {$yP-1.055}] 32.67 [expr {$yP+1.055}]
rect nwell 12.31 3.3 15.91 4.1

# ---- row N ----
# XTn: top strip = bp, bottom strip = vin; gate pads at x 1.96-2.19 / 7.51-7.74
set tT [expr {$yN+0.22}]; set tB [expr {$yN-0.22}]
foreach x {2.8 4.8 6.8} { v1 $x $tT }
foreach x {3.3 5.0 6.8} { v1 $x $tB }
rect m2 0.0 [expr {$tT-0.14}] 10.535 [expr {$tT+0.14}]
rect m2 2.35 [expr {$tB-0.14}] 7.35 [expr {$tB+0.14}]
# XPd (1/1): top strip (y+0.645) = bp, bottom strip (y-0.645) = vss; gate pad x 11.01-11.24
set pT [expr {$yN+0.645}]
v1 10.35 $pT
rect m2 9.9 [expr {$tT-0.14}] 10.535 [expr {$pT+0.185}]
rect m1 10.25 0.45 10.45 [expr {$yN-0.55}]
# vss: guard bars (bottom) + std-cell VGND
rect m1 8.0 0.27 9.2 0.925
rect m1 11.5 0.27 12.6 0.5
# ng: XPd gate pad -> nor2 Y (lower leg)
rect m1 11.01 0.92 13.35 1.24
sq mcon 13.18 1.04 0.085
# sb: XTn right gate pad up to the S track
rect m1 7.51 [expr {$yN-0.145}] 7.74 3.0
s1 7.625 2.95
s2 7.625 2.95

# ---- standard-cell pins ----
# nor2 (x 12.5): B = sb (12.76), A = d (13.62)
s0 12.76 1.64; s1 12.76 1.64
rect m2 12.62 1.64 12.90 3.09
rect m2 7.48 2.81 12.90 3.09
s0 13.62 1.64; s1 13.62 1.64
rect m2 13.48 0.86 13.76 1.64
# nand2 (x 13.88): B = sb_n (14.1425), A = d (14.9875), Y = pg (14.66, upper leg)
s0 14.1425 1.63; s1 14.1425 1.63; s2 14.1425 1.63
s0 14.9875 1.64; s1 14.9875 1.64
rect m2 14.85 0.86 15.13 1.64
s0 14.66 2.54; s1 14.66 2.54
rect m2 14.52 2.54 14.80 3.89
rect m2 14.52 3.61 23.40 3.89
# d bus to the right edge
rect m2 13.48 0.86 $W 1.14
# vdd: std-cell VPWR -> vdd rail
s1 15.5 3.16; s2 15.5 3.16
# vss: bridge -> vss rail
s1 8.6 0.6; s2 8.6 0.6

# ---- row P ----
set qT [expr {$yP+0.22}]; set qB [expr {$yP-0.22}]
foreach x {3.0 6.4 9.8 13.5 17.0 20.5 24.0 27.6 31.0} { v1 $x $qT }
foreach x {3.3 6.4 9.5 14.0 17.0 20.0 24.0 27.6 31.0} { v1 $x $qB }
rect m2 0.0 [expr {$qT-0.14}] 31.575 [expr {$qT+0.14}]
rect m2 2.395 [expr {$qB-0.14}] 20.985 [expr {$qB+0.14}]
rect m2 23.575 [expr {$qB-0.14}] 31.575 [expr {$qB+0.14}]
# vdd: guard bars (top) joined
rect m1 1.59 [expr {$yP+0.675}] 32.38 [expr {$yP+0.905}]
s1 15.5 [expr {$yP+0.79}]; s2 15.5 [expr {$yP+0.79}]
# sb_n: XTp gates joined across the gap, down to the T track, over to the rail
rect m1 10.6 [expr {$yP-0.145}] 12.78 [expr {$yP+0.145}]
rect m1 11.55 3.61 11.85 [expr {$yP}]
rect m1 11.55 3.61 14.30 3.89
s1 14.14 3.75; s2 14.14 3.75
# pg: XPu left gate pad down to the U track
rect m1 23.14 3.6 23.37 [expr {$yP}]
s1 23.255 3.75
# unused gate contacts (other end of the same poly): grow to met1 min area
rect m1 1.86 [expr {$yN-0.145}] 2.19 [expr {$yN+0.145}]
rect m1 1.86 [expr {$yP-0.145}] 2.19 [expr {$yP+0.145}]
rect m1 21.19 [expr {$yP-0.145}] 21.52 [expr {$yP+0.145}]
rect m1 31.78 [expr {$yP-0.145}] 32.11 [expr {$yP+0.145}]

# ---- rails and pins (met3) ----
set rails {vin 3.0 3.6  sb 7.3 7.95  vss 8.3 8.9  sb_n 13.84 14.44  vdd 15.2 15.8  vref 27.3 27.9}
foreach {n x1 x2} $rails { rect m3 $x1 0 $x2 $H }
s2s 3.3 $tB; s2s 3.3 $qB; s2s 27.6 $qB
rect m3 0.0 1.3 0.6 5.6
s2s 0.3 $tT; s2s 0.3 $qT
foreach {n x1 x2} $rails { pin $n metal3 $x1 0 $x2 $H }
pin bp metal3 0.0 1.3 0.6 5.6
pin d metal2 [expr {$W-0.5}] 0.86 $W 1.14
property FIXED_BBOX "0 0 [expr {round($W/0.005)}] [expr {round($H/0.005)}]"

select top cell
drc on
drc check
drc catchup
puts "DRC_COUNT [drc listall count total]"
foreach {w l} [drc listall why] { puts "DRC_WHY $w : [llength $l] : [lrange $l 0 3]" }
# prefix the generated device cells with the block name (avoids clashes in mag/)
set mine {cdac_slice}
foreach ch [cellname list children cdac_slice] {
  if {[string match sky130_fd_pr__* $ch]} { cellname rename $ch cdac_slice_$ch; lappend mine cdac_slice_$ch }
}
writeall force {*}$mine
file mkdir lvs
extract do local
extract all
ext2spice lvs
ext2spice -o lvs/cdac_slice.spice
foreach f [glob -nocomplain *.ext] { if {[string match cdac_slice* $f]} { file rename -force $f lvs/$f } }
# the std cells' .ext files land here too (extract do local): keep them with the slice LVS files
foreach c {nand2_1 nor2_1 tapvpwrvgnd_1} { if {[file exists sky130_fd_sc_hd__$c.ext]} { file rename -force sky130_fd_sc_hd__$c.ext lvs/cdac_slice_sky130_fd_sc_hd__$c.ext } }
quit -noprompt
