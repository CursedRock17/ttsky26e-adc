# top_switch: top <- vcm and refh <- vcm CMOS switches (ts / ts_n)
# Netlist: XN1/XN2 nfet L=0.15 W=7 nf=1 m=2, XP1/XP2 pfet L=0.15 W=7 nf=1 m=3.
# Drawn as multi-finger devices with the same per-finger W=7: nfet nf=2, pfet nf=3.
# Order left->right: N1 P1 P2 N2. Each device: gate strap on the right, body (guard met1) on the left.
# run from mag/: magic -dnull -noconsole -rcfile $PDK_ROOT/sky130A/libs.tech/magic/sky130A.magicrc ../scripts/layout/top_switch.tcl
proc rect {layer x1 y1 x2 y2} { box ${x1}um ${y1}um ${x2}um ${y2}um; paint $layer }
proc gc {name x y dev args} {
  box ${x}um ${y}um ${x}um ${y}um
  eval magic::gencell sky130::$dev $name $args
  select cell $name
  set b [select bbox]
  select clear
  return [list [expr {([lindex $b 0]+[lindex $b 2])*0.0025}] [expr {([lindex $b 1]+[lindex $b 3])*0.0025}] [expr {([lindex $b 2]-[lindex $b 0])*0.005}] [expr {([lindex $b 3]-[lindex $b 1])*0.005}]]
}
proc gcb {name x y dev args} {
  # place a generated device with its bounding box lower-left at (x,y) um
  set c [eval gc $name 0 0 $dev $args]
  set dx [expr {$x - ([lindex $c 0] - [lindex $c 2]/2.0)}]
  set dy [expr {$y - ([lindex $c 1] - [lindex $c 3]/2.0)}]
  select cell $name
  if {$dx >= 0} {move right ${dx}um} else {move left [expr {-$dx}]um}
  if {$dy >= 0} {move up ${dy}um} else {move down [expr {-$dy}]um}
  select clear
  return [list [expr {[lindex $c 0]+$dx}] [expr {[lindex $c 1]+$dy}] [lindex $c 2] [lindex $c 3]]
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
proc v1s {x y} { rect m1 [expr {$x-0.13}] [expr {$y-0.16}] [expr {$x+0.13}] [expr {$y+0.16}]
                 rect m2 [expr {$x-0.13}] [expr {$y-0.16}] [expr {$x+0.13}] [expr {$y+0.16}]
                 rect via1 [expr {$x-0.13}] [expr {$y-0.13}] [expr {$x+0.13}] [expr {$y+0.13}] }
proc stack {x y} { v1s $x $y
                 rect m2 [expr {$x-0.21}] [expr {$y-0.21}] [expr {$x+0.21}] [expr {$y+0.21}]
                 rect m3 [expr {$x-0.21}] [expr {$y-0.21}] [expr {$x+0.21}] [expr {$y+0.21}]
                 rect via2 [expr {$x-0.16}] [expr {$y-0.16}] [expr {$x+0.16}] [expr {$y+0.16}] }
file delete -force top_switch.mag
load top_switch
select top cell; erase *
set W 7
# per type: nf, strip pitch, gate pad top {x1 x2 y1 y2}, bottom pads, gate strap x, guard met1 x center
set dn [dict create dev sky130_fd_pr__nfet_01v8 nf 2 gs 0.795 gl -0.91]
set dp [dict create dev sky130_fd_pr__pfet_01v8 nf 3 gs 1.035 gl -1.15]
set x 0.6
set i 0
foreach {name d} [list N1 $dn P1 $dp P2 $dp N2 $dn] {
  set c [gcb top_switch_$name $x 0.3 [dict get $d dev] w $W l 0.15 nf [dict get $d nf] guard 1 viagl 100]
  set cx($name) [lindex $c 0]; set cy [lindex $c 1]
  set right [expr {[lindex $c 0] + [lindex $c 2]/2.0}]
  if {$name eq "P1"} {set gap 0.0} else {set gap 0.6}
  set x [expr {$right + $gap}]
  dict set d cx [lindex $c 0]; dict set d cy [lindex $c 1]; dict set d h [lindex $c 3]; set D($name) $d
  puts "DEV $name $c"
}
set xmax [expr {$right + 0.3}]
foreach name {N1 P1 P2 N2} {
  set d $D($name); set c [dict get $d cx]; set nf [dict get $d nf]; set cy [dict get $d cy]
  set gs [expr {$c + [dict get $d gs]}]
  # gate: join the top and bottom pads through a met1 strap on the right
  if {$nf == 2} {
    rect m1 [expr {$c+0.095}] [expr {$cy+3.66}] [expr {$gs+0.3}] [expr {$cy+3.89}]
    rect m1 [expr {$c-0.385}] [expr {$cy-3.89}] [expr {$gs+0.3}] [expr {$cy-3.66}]
    rect m1 $gs [expr {$cy-3.89}] [expr {$gs+0.3}] [expr {$cy+3.89}]
  } else {
    rect m1 [expr {$c-0.145}] [expr {$cy+3.705}] [expr {$gs+0.3}] [expr {$cy+3.935}]
    rect m1 [expr {$c-0.625}] [expr {$cy-3.935}] [expr {$gs+0.3}] [expr {$cy-3.705}]
    rect m1 $gs [expr {$cy-3.935}] [expr {$gs+0.3}] [expr {$cy+3.935}]
  }
  set gx($name) [expr {$gs+0.15}]
  # S/D: even strips = vcm (via at +1.2), odd strips = top/refh (via at -1.2)
  for {set k 0} {$k <= $nf} {incr k} {
    set sx [expr {$c + ($k - $nf/2.0)*0.48}]
    if {$k % 2 == 0} { v1s $sx [expr {$cy+1.2}]; lappend ax $sx } else { v1s $sx [expr {$cy-1.2}]; lappend bx($name) $sx }
  }
  # body via stack on the left guard met1
  set bxl [expr {$c + [dict get $d gl]}]
  if {[string index $name 0] eq "N"} { stack $bxl [expr {$cy+2.5}] } else { stack $bxl [expr {$cy-2.5}] }
}
# merge the two pfet nwells
set pcy [dict get $D(P1) cy]; set ph [expr {[dict get $D(P1) h]/2.0}]
# P1/P2 abut: their nwells touch and merge
#rect nwell [dict get $D(P1) cx] [expr {$pcy-$ph}] [dict get $D(P2) cx] [expr {$pcy+$ph}]
set cy [dict get $D(N1) cy]
# vcm met2 bar
set ytop [expr {$cy + 4.595 + 0.6 + 0.6}]
rect m2 0 [expr {$cy+1.04}] [lindex $ax end] [expr {$cy+1.36}]
# top bar (N1,P1) and refh bar (P2,N2)
rect m2 0 [expr {$cy-1.36}] [lindex $bx(P1) end] [expr {$cy-1.04}]
rect m2 [lindex $bx(P2) 0] [expr {$cy-1.36}] $xmax [expr {$cy-1.04}]
# ts: N1 and N2 gates, met2 at +3.2 ; ts_n: P1,P2 gates, met2 at -3.2
foreach n {N1 N2} { v1s $gx($n) [expr {$cy+3.2}] }
foreach n {P1 P2} { v1s $gx($n) [expr {$cy-3.2}] }
rect m2 $gx(N1) [expr {$cy+3.04}] $gx(N2) [expr {$cy+3.36}]
rect m2 $gx(P1) [expr {$cy-3.36}] $gx(P2) [expr {$cy-3.04}]
# ts port: stub up to the top edge from the middle of the ts bar; ts_n: stub down to y=0
set xm [expr {($gx(P1)+$gx(P2))/2.0}]
rect m2 [expr {$xm-0.2}] [expr {$cy+3.04}] [expr {$xm+0.2}] $ytop
pin ts m2 [expr {$xm-0.2}] [expr {$ytop-0.4}] [expr {$xm+0.2}] $ytop
rect m2 [expr {$xm-0.2}] 0 [expr {$xm+0.2}] [expr {$cy-3.04}]
pin ts_n m2 [expr {$xm-0.2}] 0 [expr {$xm+0.2}] 0.4
# power rails on met3: vss at +2.5, vdd at -2.5, full width
rect m3 0 [expr {$cy+2.29}] $xmax [expr {$cy+2.71}]
rect m3 0 [expr {$cy-2.71}] $xmax [expr {$cy-2.29}]
pin vss m3 0 [expr {$cy+2.29}] 0.42 [expr {$cy+2.71}]
pin vdd m3 0 [expr {$cy-2.71}] 0.42 [expr {$cy-2.29}]
pin vcm m2 0 [expr {$cy+1.04}] 0.4 [expr {$cy+1.36}]
pin top m2 0 [expr {$cy-1.36}] 0.4 [expr {$cy-1.04}]
pin refh m2 [expr {$xmax-0.4}] [expr {$cy-1.36}] $xmax [expr {$cy-1.04}]
puts "SIZE $xmax $ytop cy=$cy"
select top cell
drc on; drc check; drc catchup
puts "DRCCOUNT [drc listall count total]"
# prefix the generated device cells with the block name (avoids clashes in mag/)
foreach ch [cellname list children top_switch] {
  if {[string match sky130_fd_pr__* $ch]} { cellname rename $ch top_switch_$ch }
}
writeall force
extract all
ext2spice lvs
ext2spice -o lvs/top_switch.spice
foreach f [glob -nocomplain *.ext] { if {[string match top_switch* $f]} { file rename -force $f lvs/$f } }
quit -noprompt
