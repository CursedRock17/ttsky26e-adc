# cref: refh MOS gate cap. Netlist: nfet L=4 W=8 nf=2 m=22 (704 um2).
# Drawn as 22 fingers W=8 L=4 (same total W*L) in 3 rows (8,7,7); gate=refh, S/D/B=vss.
# run from mag/: magic -dnull -noconsole -rcfile $PDK_ROOT/sky130A/libs.tech/magic/sky130A.magicrc ../scripts/layout/cref.tcl
proc rect {layer x1 y1 x2 y2} { box ${x1}um ${y1}um ${x2}um ${y2}um; paint $layer }
proc gc {name x y dev args} {
  box ${x}um ${y}um ${x}um ${y}um
  eval magic::gencell sky130::$dev $name $args
  select cell $name
  set b [select bbox]
  select clear
  return [list [expr {([lindex $b 0]+[lindex $b 2])*0.0025}] [expr {([lindex $b 1]+[lindex $b 3])*0.0025}] [expr {([lindex $b 2]-[lindex $b 0])*0.005}] [expr {([lindex $b 3]-[lindex $b 1])*0.005}]]
}
proc via {v x1 y1 x2 y2} {
  # v = via1 (m1-m2) or via2 (m2-m3); metals over the rect, cut inset 0.05
  if {$v eq "via1"} {set a m1; set b m2} elseif {$v eq "via2"} {set a m2; set b m3} else {set a li; set b m1}
  rect $a $x1 $y1 $x2 $y2; rect $b $x1 $y1 $x2 $y2
  rect $v [expr {$x1+0.05}] [expr {$y1+0.05}] [expr {$x2-0.05}] [expr {$y2-0.05}]
}
proc pin {name layer x1 y1 x2 y2} {
  box ${x1}um ${y1}um ${x2}um ${y2}um; paint $layer
  label $name c $layer; port make; port use signal; port class inout
}
drc off
file delete -force cref.mag
load cref
select top cell; erase *
set W 8; set L 4; set P [expr {$L + 0.29}]
set rows {8 7 7}
set hh 4.895
set y 0.0
set i 0
set gx2 0
foreach nf $rows {
  set s [expr {$nf * $P / 2.0}]
  set c [gc cref_c$i 0.3 [expr {$y+0.3}] sky130_fd_pr__nfet_01v8 w $W l $L nf $nf guard 1 botc 0 viagb 100]
  set cx [lindex $c 0]; set cy [lindex $c 1]; lappend cxs $cx; lappend cys $cy
  # gate bar (refh), extended right past the guard ring
  rect m1 [expr {$cx - $s + 0.165}] [expr {$cy + 4.005}] [expr {$cx + $s + 1.4}] [expr {$cy + 4.235}]
  # S/D strips joined to the bottom guard met1 (vss)
  rect m1 [expr {$cx - $s - 0.545}] [expr {$cy - 4.745}] [expr {$cx + $s + 0.545}] [expr {$cy - 4.095}]
  lappend gys [expr {$cy + 4.005}] [expr {$cy + 4.235}]
  lappend vy [expr {$cy - 4.745}]
  set y [expr {$y + 2*$hh}]
  incr i
}
set s0 [expr {8 * $P / 2.0}]
set xr1 [expr {2*$s0 + 0.835 + 0.0}]
# rows 1,2 are narrower: their gate bar extension must reach the common riser
set xr [expr {2*$s0 + 1.67 + 0.3}]
set i 0
set y 0.0
foreach nf $rows {
  set s [expr {$nf * $P / 2.0}]
  set cx [lindex $cxs $i]; set cy [lindex $cys $i]; incr i
  rect m1 [expr {$cx + $s}] [expr {$cy + 4.005}] [expr {$xr + 0.6}] [expr {$cy + 4.235}]
  set y [expr {$y + 2*$hh}]
}
set ytop $y
# refh riser on met1 right of the guard rings, then met2 port pad
rect m1 $xr [lindex $gys 0] [expr {$xr + 0.6}] [lindex $gys end]
rect m1 $xr [expr {$ytop - 0.8}] [expr {$xr + 0.6}] $ytop
rect m1 $xr [lindex $gys 0] [expr {$xr+0.6}] $ytop
via via1 $xr [expr {$ytop - 0.6}] [expr {$xr + 0.6}] $ytop
pin refh m2 $xr [expr {$ytop - 0.6}] [expr {$xr + 0.6}] $ytop
# vss port: via on bottom guard met1 of row 0, met2 pad on the bottom edge
set v0 [lindex $vy 0]
via via1 1.0 $v0 1.6 [expr {$v0 + 0.6}]
rect m2 1.0 0 1.6 [expr {$v0 + 0.6}]
pin vss m2 1.0 0 1.6 0.6
select top cell
drc on; drc check; drc catchup
puts "DRCCOUNT [drc listall count total]"
# prefix the generated device cells with the block name (avoids clashes in mag/)
foreach ch [cellname list children cref] {
  if {[string match sky130_fd_pr__* $ch]} { cellname rename $ch cref_$ch }
}
writeall force
extract all
ext2spice lvs
ext2spice -o lvs/cref.spice
foreach f [glob -nocomplain *.ext] { if {[string match cref* $f]} { file rename -force $f lvs/$f } }
quit -noprompt
