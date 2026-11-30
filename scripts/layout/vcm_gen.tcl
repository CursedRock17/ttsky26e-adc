# vcm_gen: VDPWR/2 divider (two xhigh_po 0p35 L=3.5) + MOS decap (nfet L=4, W=8 x 4 fingers = netlist W=8 nf=2 m=4)
# run from mag/: magic -dnull -noconsole -rcfile $PDK_ROOT/sky130A/libs.tech/magic/sky130A.magicrc ../scripts/layout/vcm_gen.tcl
proc rect {layer x1 y1 x2 y2} { box ${x1}um ${y1}um ${x2}um ${y2}um; paint $layer }
proc gcb {name x y dev args} {
  box 0 0 0 0
  eval magic::gencell sky130::$dev $name $args
  select cell $name
  set b [select bbox]
  set dx [expr {$x - [lindex $b 0]*0.005}]
  set dy [expr {$y - [lindex $b 1]*0.005}]
  if {$dx >= 0} {move right ${dx}um} else {move left [expr {-$dx}]um}
  if {$dy >= 0} {move up ${dy}um} else {move down [expr {-$dy}]um}
  select clear
}
proc v1 {x y {h 0}} {
  if {$h} {set a 0.16; set b 0.13} else {set a 0.13; set b 0.16}
  rect m1 [expr {$x-$a}] [expr {$y-$b}] [expr {$x+$a}] [expr {$y+$b}]
  rect m2 [expr {$x-$a}] [expr {$y-$b}] [expr {$x+$a}] [expr {$y+$b}]
  rect via1 [expr {$x-0.13}] [expr {$y-0.13}] [expr {$x+0.13}] [expr {$y+0.13}]
}
proc v2 {x y} {
  rect m2 [expr {$x-0.21}] [expr {$y-0.21}] [expr {$x+0.21}] [expr {$y+0.21}]
  rect m3 [expr {$x-0.21}] [expr {$y-0.21}] [expr {$x+0.21}] [expr {$y+0.21}]
  rect via2 [expr {$x-0.16}] [expr {$y-0.16}] [expr {$x+0.16}] [expr {$y+0.16}]
}
proc pin {name layer x1 y1 x2 y2} {
  box ${x1}um ${y1}um ${x2}um ${y2}um; paint $layer
  label $name c $layer; port make; port use signal; port class inout
}
drc off
file delete -force vcm_gen.mag
load vcm_gen
# decap: bbox 18.83 x 9.79, origin = ll + (9.415, 4.895)
gcb vcm_gen_Md 0.3 0.3 sky130_fd_pr__nfet_01v8 w 8 l 4 nf 4 guard 1 botc 0 viagb 100
set ox 9.715; set oy 5.195
# resistors: bbox 2.01 x 9.32, origin = ll + (1.005, 4.66)
gcb vcm_gen_R1 19.53 0.3 sky130_fd_pr__res_xhigh_po_0p35 l 3.5 guard 1 glc 1 viagl 100
gcb vcm_gen_R2 21.94 0.3 sky130_fd_pr__res_xhigh_po_0p35 l 3.5 guard 1 glc 1 viagl 100
set r1 20.535; set r2 22.945; set ry 4.96
# decap gate bar (vcm) and S/D -> bottom guard (vss)
rect m1 [expr {$ox-8.415}] [expr {$oy+4.005}] [expr {$ox+9.6}] [expr {$oy+4.235}]
rect m1 [expr {$ox-9.125}] [expr {$oy-4.745}] [expr {$ox+9.125}] [expr {$oy-4.095}]
set gy [expr {$oy+4.12}]
v1 19.0 $gy 1
# vss: m1 bar along the bottom joining the decap guard and both resistor guards
rect m1 [expr {$ox-9.125}] [expr {$oy-4.745}] 23.9 [expr {$oy-4.445}]
# resistor terminals: top contact y ry+1.695..3.8, bottom ry-3.8..-1.695
set yt [expr {$ry+3.3}]; set yb [expr {$ry-3.3}]
v1 $r1 $yt; v2 $r1 $yt
v1 $r2 $yt
v1 $r1 $yb
v1 $r2 $yb
# vcm net on met2: x=19.0 riser from R1 bottom to the top, across to R2 top
rect m2 18.85 [expr {$yb-0.15}] 19.15 10.05
rect m2 18.85 [expr {$yb-0.15}] $r1 [expr {$yb+0.15}]
rect m2 18.85 9.75 [expr {$r2+0.13}] 10.05
rect m2 [expr {$r2-0.13}] $yt [expr {$r2+0.13}] 10.05
# vss: R2 bottom -> right, down to the m1 bar
v1 23.6 [expr {$oy-4.595}]
rect m2 $r2 [expr {$yb-0.15}] 23.75 [expr {$yb+0.15}]
rect m2 23.45 [expr {$oy-4.595}] 23.75 [expr {$yb+0.15}]
rect m2 23.45 0.0 23.75 [expr {$oy-4.595}]
# vdd: R1 top on met3 to the right edge
rect m3 $r1 [expr {$yt-0.15}] 24.2 [expr {$yt+0.15}]
pin vdd m3 23.8 [expr {$yt-0.15}] 24.2 [expr {$yt+0.15}]
pin vss m2 23.45 0.0 23.75 0.3
pin vcm m2 18.85 9.75 19.25 10.05
select top cell
drc on; drc check; drc catchup
puts "DRCCOUNT [drc listall count total]"
foreach ch [cellname list children vcm_gen] {
  if {[string match sky130_fd_pr__* $ch]} { cellname rename $ch vcm_gen_$ch }
}
writeall force
extract all
ext2spice lvs
ext2spice -o lvs/vcm_gen.spice
foreach f [glob -nocomplain *.ext] { if {[string match vcm_gen* $f]} { file rename -force $f lvs/$f } }
quit -noprompt
