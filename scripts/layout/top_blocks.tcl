# SPDX-License-Identifier: Apache-2.0
# Sourced by scripts/layout/top.tcl inside the top cell (edit cell = top).
# Places the analog block cells that exist in mag/ and routes what can be routed.
# All coordinates in um, tile frame (0,0 bottom left).

set MAGDIR [file join $ROOT mag]
array set PLACED {}
addpath $MAGDIR

# --- helpers ---------------------------------------------------------------
proc um {v} { return "${v}um" }
proc rect {layer x0 y0 x1 y1} {
    if {$x0 > $x1} { lassign [list $x1 $x0] x0 x1 }
    if {$y0 > $y1} { lassign [list $y1 $y0] y0 y1 }
    box [um $x0] [um $y0] [um $x1] [um $y1]
    paint $layer
}
# horizontal / vertical wire of width w centred on the given line
proc hw {layer y x0 x1 {w 0.5}} {
    set h [expr {$w / 2.0}]
    rect $layer [expr {min($x0,$x1) - $h}] [expr {$y - $h}] [expr {max($x0,$x1) + $h}] [expr {$y + $h}]
}
proc vw {layer x y0 y1 {w 0.5}} {
    set h [expr {$w / 2.0}]
    rect $layer [expr {$x - $h}] [expr {min($y0,$y1) - $h}] [expr {$x + $h}] [expr {max($y0,$y1) + $h}]
}
# via stack at (x,y) between metal levels lo..hi (1..4), with landing pads
proc vstack {x y lo hi} {
    set pad {0 0 0.35 0.35 0.4}
    for {set m $lo} {$m < $hi} {incr m} {
        set n [expr {$m + 1}]
        foreach k [list $m $n] {
            set p [lindex $pad $k]
            rect metal$k [expr {$x - $p}] [expr {$y - $p}] [expr {$x + $p}] [expr {$y + $p}]
        }
        set c [expr {$m == 3 ? 0.2 : 0.15}]
        rect via$m [expr {$x - $c}] [expr {$y - $c}] [expr {$x + $c}] [expr {$y + $c}]
    }
}

# thin via stack: pads ~ via size (for tight 0.7 um track pitch)
proc tstack {x y lo hi} {
    for {set m $lo} {$m < $hi} {incr m} {
        if {$m == 3} { set c 0.16; set pl 0.25; set ph 0.25 } elseif {$m == 2} { set c 0.14; set pl 0.2; set ph 0.25 } else { set c 0.13; set pl 0.2; set ph 0.2 }
        set n [expr {$m + 1}]
        rect metal$m [expr {$x - $pl}] [expr {$y - $pl}] [expr {$x + $pl}] [expr {$y + $pl}]
        rect metal$n [expr {$x - $ph}] [expr {$y - $ph}] [expr {$x + $ph}] [expr {$y + $ph}]
        rect via$m [expr {$x - $c}] [expr {$y - $c}] [expr {$x + $c}] [expr {$y + $c}]
    }
}
# place cell (if mag/<cell>.mag exists) with its origin at (x,y)
proc place {cell inst x y} {
    global MAGDIR PLACED
    if {![file exists [file join $MAGDIR $cell.mag]]} {
        puts "TOPBLK: $cell missing, not placed"
        return 0
    }
    box [um $x] [um $y] [um $x] [um $y]
    getcell $cell child 0 0
    identify $inst
    set PLACED($inst) [list $cell $x $y [box values]]
    puts "TOPBLK: placed $cell as $inst at $x $y bbox(um)=[bbum]"
    return 1
}
proc bbum {} {
    set s [cif scale out]
    set r {}
    foreach v [box values] { lappend r [format %.3f [expr {$v * $s}]] }
    return $r
}
# port rect of an instance in tile um: {layer x0 y0 x1 y1}
proc pin {inst name} {
    global MAGDIR PLACED
    lassign $PLACED($inst) cell ox oy
    set f [open [file join $MAGDIR $cell.mag]]
    set scale 0.01
    set res {}
    set inlab 0
    while {[gets $f line] >= 0} {
        if {[regexp {^magscale (\d+) (\d+)} $line -> a b]} { set scale [expr {0.01 * $a / $b}] }
        if {[string match "<< labels >>" $line]} { set inlab 1; continue }
        if {[string match "<< *" $line]} { set inlab 0 }
        if {!$inlab} continue
        set t [split [regsub -all {\s+} [string trim $line] " "] " "]
        set kind [lindex $t 0]
        if {$kind ne "rlabel" && $kind ne "flabel"} continue
        if {[lindex $t end] ne $name} continue
        set i 2
        if {$kind eq "flabel" && [lindex $t 2] eq "s"} { set i 3 }
        lassign [lrange $t $i [expr {$i + 3}]] x0 y0 x1 y1
        set res [list [lindex $t 1] [expr {$ox + $x0 * $scale}] [expr {$oy + $y0 * $scale}] \
                     [expr {$ox + $x1 * $scale}] [expr {$oy + $y1 * $scale}]]
        break
    }
    close $f
    if {$res eq {}} { puts "TOPBLK: WARNING no port $name on $inst ($cell)" }
    return $res
}
proc pinc {inst name} {
    lassign [pin $inst $name] l x0 y0 x1 y1
    return [list $l [expr {($x0 + $x1) / 2.0}] [expr {($y0 + $y1) / 2.0}]]
}
proc lnum {layer} { return [string index $layer end] }

# --- used analog pins: met4 stubs so the precheck analog-pin check sees them
# (routes below extend them into the design)
rect metal4 151.81 1.0 152.71 6.0
rect metal4 132.49 1.0 133.39 6.0

# --- placement (floorplan in docs/architecture.md) -------------------------
place cdac_array  x_arr   10.0  88.0
set i 0
foreach b {7 6 5 4 3 2 1 0 d} {
    # slices stacked bottom (bd) .. top (b7) right of the array, filled later
    incr i
}
place cref        x_cref  10.0  50.0
place top_switch  x_sw    56.0  72.0
place comparator  x_cmp   75.0  50.0
place vcm_gen     x_vcm   14.0  34.0
place phase_gen   x_ph    80.5   6.0

# --- extra power: right-side met4 stripes tied to the met3 buses -------------
# (buses from top.tcl: VDPWR met3 y 182.6..184.2, VGND met3 y 180.4..182.0)
set RG {156.6 158.2}   ;# VGND met4 stripe x
set RP {158.9 160.5}   ;# VDPWR met4 stripe x
rect metal3 120 182.6 160.5 184.2
rect metal3 120 180.4 160.5 182.0
rect metal4 156.6 3.0 158.2 182.0
rect metal4 158.9 3.0 160.5 184.2
rect via3 156.9 180.7 157.9 181.7
rect via3 159.2 182.9 160.2 183.9
set XG 157.4 ;# centre of right VGND stripe
set XP 159.7 ;# centre of right VDPWR stripe
set XLG 5.0  ;# centre of left VGND stripe
set XLP 2.0  ;# centre of left VDPWR stripe

proc has {inst} { global PLACED; return [info exists PLACED($inst)] }

# met3 pin -> met3 horizontal to a met4 power stripe at x xs
proc pwr_h {inst pname xs} {
    lassign [pinc $inst $pname] l x y
    if {$l eq ""} return
    set m [lnum $l]
    if {$m < 3} { vstack $x $y $m 3 }
    hw metal3 $y $x $xs 0.42
    vstack $xs $y 3 4
}

# --- top plate: array bottom met4 pin -> met4 trunk down -> top_switch.top (met2)
if {[has x_arr] && [has x_sw]} {
    lassign [pinc x_arr top] l tx ty
    lassign [pinc x_sw top] l2 sx sy
    vw metal4 $tx $ty $sy 0.8
    vstack $tx $sy 2 4
    hw metal2 $sy $tx $sx 0.32
    set TOPX $tx
}
# --- refh: cref.refh (met2) -> up to y 85 -> met3 east -> met4 trunk at x XR
#     down past top_switch.refh (met2 stub) to the comparator inp (y of inp)
set XR 70.6
if {[has x_cref] && [has x_sw]} {
    lassign [pinc x_cref refh] l cx cy
    lassign [pinc x_sw refh] l sx sy
    set yr 85.0
    vw metal2 $cx $cy $yr 0.4
    vstack $cx $yr 2 3
    hw metal3 $yr $cx $XR 0.5
    vstack $XR $yr 3 4
    vstack $XR $sy 2 4
    hw metal2 $sy $sx $XR 0.32
    set ybot $sy
    if {[has x_cmp]} { set ybot [lindex [pinc x_cmp inp] 2] }
    vw metal4 $XR $yr $ybot 0.5
}
# --- top_switch power: met3 west only in the gap between cref and top_switch,
#     then met4 west over cref (blocks own met3, met4 is free) to the stripes
if {[has x_sw]} {
    set xg 48.2
    lassign [pinc x_sw vdd] l x y
    hw metal3 $y $xg $x 0.42
    vstack $xg $y 3 4
    hw metal4 $y $xg 7.6 0.6
    vstack 7.6 $y 3 4
    hw metal3 $y 7.6 $XLP 0.6
    vstack $XLP $y 3 4
    lassign [pinc x_sw vss] l x y
    hw metal3 $y $xg $x 0.42
    vstack $xg $y 3 4
    hw metal4 $y $xg $XLG 0.6
}
# --- cref vss: bottom met2 pin -> down 2 um -> met3 -> left VGND stripe
if {[has x_cref]} {
    lassign [pinc x_cref vss] l x y
    set y2 [expr {$y - 2.5}]
    vw metal2 $x $y $y2 0.4
    vstack $x $y2 2 3
    hw metal3 $y2 $x $XLG 0.5
    vstack $XLG $y2 3 4
}
# --- comparator (all pins met3 on its left edge, 0.8 um pitch) -------------
#   inp=refh, inn=top, clk=clk_c, out=cmp, vdd, vss
set XCK 74.2  ;# clk_c (from below) and cmp (upwards) met4
set XSS 73.0  ;# comparator vss met4 down
set XDD 71.8  ;# comparator vdd met4 down
set YGND 47.0 ;# met3 power runs below the comparator to the right stripes
set YPWR 48.0
if {[has x_cmp]} {
    # inp <- refh trunk
    lassign [pinc x_cmp inp] l px py
    if {[has x_cref] && [has x_sw]} {
        vstack $XR $py 3 4
        hw metal3 $py $XR $px 0.3
    }
    # inn <- top trunk (met4 at TOPX) : via down to met3, met3 east
    lassign [pinc x_cmp inn] l px py
    if {[info exists TOPX]} {
        lassign [pinc x_arr top] l tx ty
        vw metal4 $TOPX $ty $py 0.8
        vstack $TOPX $py 3 4
        hw metal3 $py $TOPX $px 0.3
    }
    # power
    lassign [pinc x_cmp vss] l px py
    hw metal3 $py $XSS $px 0.3
    vstack $XSS $py 3 4
    vw metal4 $XSS $py $YGND 0.5
    vstack $XSS $YGND 3 4
    hw metal3 $YGND $XSS $XG 0.5
    vstack $XG $YGND 3 4
    lassign [pinc x_cmp vdd] l px py
    hw metal3 $py $XDD $px 0.3
    vstack $XDD $py 3 4
    vw metal4 $XDD $py $YPWR 0.5
    vstack $XDD $YPWR 3 4
    hw metal3 $YPWR $XDD $XP 0.5
    vstack $XP $YPWR 3 4
    # out -> cmp: met4 up at XCK to y 86.5, east to channel, up to the macro
    lassign [pinc x_cmp out] l px py
    hw metal3 $py $XCK $px 0.3
    vstack $XCK $py 3 4
    set YC 86.5
    vw metal4 $XCK $py $YC 0.5
    set CMPX 102.0
    vstack $XCK $YC 3 4
    hw metal3 $YC $XCK $CMPX 0.5
    vstack $CMPX $YC 3 4
    set CMP_UP [list $CMPX $YC]
}

# --- macro analog pins -> channel right of the array ------------------------
# macro pins: met2 at tile y 185.76..186.76; centre x = 8 + left + 0.14
proc mpin {left} { return [expr {8.0 + $left + 0.14}] }
# name  macro-left  channel-y(met3)  channel-x(met4)
set LV {174.65 175.35 176.05 176.75 177.45 178.15 178.85 179.55}
set MROUTES [list \
    sample  75.07 [lindex $LV 2]  99.6 \
    cmp_clk 79.67 [lindex $LV 3] 100.8 \
    cmp     84.27 [lindex $LV 4] 102.0 ]
set MCH {}
foreach {n left yh xc} $MROUTES {
    set xm [mpin $left]
    vw metal2 $xm 186.2 $yh 0.3
    tstack $xm $yh 2 3
    hw metal3 $yh $xm $xc 0.3
    tstack $xc $yh 3 4
    dict set MCH $n [list $xc $yh]
}
# cmp: channel met4 down to the comparator route
if {[info exists CMP_UP]} {
    lassign [dict get $MCH cmp] xc yh
    vw metal4 $xc $yh [lindex $CMP_UP 1] 0.5
}

# --- CDAC slices: 9 copies right of the array, bp centred on the array b ports
#     slice 29.6 x 6.8 um; met3 rails (vin sb vss sb_n vdd vref) run through it
#     vertically; gaps between slices (8.4 pitch) are bridged with met3.
set XS 104.0
set SL {7 6 5 4 3 2 1 0 d}
set RAILS {vin sb vss sb_n vdd vref}
set SLY {}
if {[has x_arr] && [file exists [file join $MAGDIR cdac_slice.mag]]} {
    foreach k $SL {
        lassign [pinc x_arr b$k] l ax ay
        # bp centre in the slice: local y (1.3+5.6)/2 = 3.45 -> read from the file
        set PLACED(tmp) [list cdac_slice 0 0]
        lassign [pinc tmp bp] l bx by
        set oy [expr {$ay - $by}]
        place cdac_slice x_s$k $XS $oy
        dict set SLY $k $oy
        lassign [pinc x_s$k bp] l bx by
        hw metal3 $ay [expr {$ax - 0.2}] [expr {$bx + 0.1}] 0.4
    }
    # bridge rails between consecutive slices
    set ks [lreverse $SL] ;# bottom (d) .. top (7)
    for {set i 0} {$i < 8} {incr i} {
        set lo [lindex $ks $i]; set hi [lindex $ks [expr {$i + 1}]]
        foreach r $RAILS {
            lassign [pin x_s$lo $r] l x0 y0 x1 y1
            lassign [pin x_s$hi $r] l u0 v0 u1 v1
            rect metal3 $x0 $y1 $x1 $v0
        }
    }
    set YSB [lindex [pin x_sd vin] 2] ;# stack bottom
    proc rail {r} { global YSB; lassign [pin x_sd $r] l x0 y0 x1 y1; return [list $x0 $x1 [expr {($x0+$x1)/2.0}]] }
    # vin -> ua[0]: rail down to 97.0, met4 east to x 152.26, down to the pin
    lassign [rail vin] x0 x1 xc
    rect metal3 $x0 97.0 $x1 $YSB
    vstack $xc 97.0 3 4
    set XU0 152.26
    hw metal4 97.0 $xc $XU0 1.0
    vw metal4 $XU0 97.0 1.0 0.9
    # vref -> ua[1]: rail down to 92.0, met4 east to 132.94, down
    lassign [rail vref] x0 x1 xc
    rect metal3 $x0 92.0 $x1 $YSB
    vstack $xc 92.0 3 4
    set XU1 132.94
    hw metal4 92.0 $xc $XU1 1.0
    vw metal4 $XU1 92.0 1.0 0.9
    # vdd: rail down to 95.0, met2 east to the right VDPWR stripe
    lassign [rail vdd] x0 x1 xc
    rect metal3 $x0 95.0 $x1 $YSB
    vstack $xc 95.0 2 3
    hw metal2 95.0 $xc $XP 0.6
    vstack $XP 95.0 2 4
    # vss: rail down to 84.0, met3 east to right VGND; array vss joins at its port y
    lassign [rail vss] x0 x1 xc
    rect metal3 $x0 84.0 $x1 $YSB
    hw metal3 84.0 $xc $XG 0.6
    vstack $XG 84.0 3 4
    lassign [pinc x_arr vss] l ax ay
    hw metal3 $ay [expr {$ax - 0.2}] $xc 0.4
    # sb, sb_n: rail down to 95.5, met4 down to the phase_gen bottom levels
    foreach r {sb sb_n} {
        lassign [rail $r] x0 x1 xc
        rect metal3 $x0 95.5 $x1 $YSB
        vstack $xc 95.5 3 4
        dict set MCH $r [list $xc 95.5]
    }
    # data: macro dac[k] (met2) -> level L(k) met3 -> track T(k) met4 -> slice d (met2)
    set i 0
    foreach k {7 6 5 4 3 2 1 0} {
        set xm [mpin [expr {88.87 + 4.6 * $i}]]
        set yl [lindex $LV $i]
        set xt [expr {138.5 + 1.0 * $i}]
        vw metal2 $xm 186.2 $yl 0.3
        tstack $xm $yl 2 3
        hw metal3 $yl $xm $xt 0.3
        tstack $xt $yl 3 4
        lassign [pinc x_s$k d] l dx dy
        set dx 137.0 ;# the d met2 line runs to the slice's right edge (x 33.2 local)
        vw metal4 $xt $yl $dy 0.4
        tstack $xt $dy 2 4
        hw metal2 $dy $dx $xt 0.3
        incr i
    }
    # dummy slice d input tied to vss: d pin met2 -> short to the vss rail is
    # inside the slice area, so use a met2 stub east + via up to met4 + down to
    # the vss met3 line at y 84
    lassign [pinc x_sd d] l dx dy
    set xt 147.0
    hw metal2 $dy 137.0 $xt 0.3
    tstack $xt $dy 2 3
    vw metal3 $xt $dy 84.0 0.4
}

# --- vcm_gen: vcm (met2 top edge) -> met4 at y 47 -> x 52.5 up -> top_switch.vcm
if {[has x_vcm] && [has x_sw]} {
    lassign [pinc x_vcm vcm] l vx vy
    set yv 47.6
    vw metal2 $vx $vy $yv 0.4
    vstack $vx $yv 2 4
    set xv 52.5
    hw metal4 $yv $vx $xv 0.5
    lassign [pinc x_sw vcm] l sx sy
    vw metal4 $xv $yv $sy 0.5
    vstack $xv $sy 2 4
    hw metal2 $sy $xv $sx 0.32
}
if {[has x_vcm]} {
    # vdd (met3, right edge) -> east 1.3 -> down to y 31 -> west to VDPWR
    lassign [pinc x_vcm vdd] l x y
    set xe [expr {$x + 1.3}]
    hw metal3 $y $x $xe 0.4
    vw metal3 $xe $y 31.0 0.5
    hw metal3 31.0 $xe $XLP 0.5
    vstack $XLP 31.0 3 4
    # vss (met2, bottom) -> down to y 32.4 -> met3 west to VGND
    lassign [pinc x_vcm vss] l x y
    vw metal2 $x $y 32.4 0.3
    vstack $x 32.4 2 3
    hw metal3 32.4 $x $XLG 0.5
    vstack $XLG 32.4 3 4
}

# --- phase_gen: all pins met3 on its left edge ------------------------------
if {[has x_ph]} {
    proc phstub {n xt {lo 3}} {
        lassign [pinc x_ph $n] l px py
        hw metal3 $py $xt $px 0.3
        tstack $xt $py 3 4
        return $py
    }
    # power -> comparator power met4 verticals (XSS/XDD), which go to the stripes
    set y [phstub vss $XSS]; vw metal4 $XSS $y $YGND 0.5
    set y [phstub vdd $XDD]; vw metal4 $XDD $y $YPWR 0.5
    # clk_c -> comparator clk (met4 at XCK up, met3 stub east)
    if {[has x_cmp]} {
        set y [phstub clk_c $XCK]
        lassign [pinc x_cmp clk] l cx cy
        vw metal4 $XCK $y $cy 0.5
        tstack $XCK $cy 3 4
        hw metal3 $cy $XCK $cx 0.3
    }
    # ts_n -> top_switch ts_n (bottom edge, met2)
    if {[has x_sw]} {
        lassign [pinc x_sw ts_n] l tx ty
        set y [phstub ts_n $tx]
        set yb [expr {$ty - 1.0}]
        vw metal4 $tx $y $yb 0.5
        vstack $tx $yb 2 4
        vw metal2 $tx $yb $ty 0.4
        # ts -> top_switch ts (top edge, met2) via x 54 and y 84
        lassign [pinc x_sw ts] l tx ty
        set xts 54.2
        set y [phstub ts $xts]
        vw metal4 $xts $y 84.0 0.5
        hw metal4 84.0 $xts $tx 0.5
        vstack $tx 84.0 2 4
        vw metal2 $tx 84.0 $ty 0.4
    }
    # signals arriving from the east (met4 verticals) enter under phase_gen:
    # name  pin-channel-x  bottom-level-y
    lassign [lindex $PLACED(x_ph) 3] bx0 by0
    set yb0 [expr {[lindex $PLACED(x_ph) 2]}]
    foreach {n xch ylev} {sb_n 76.0 2.2  sb 77.0 3.0  cmp_clk 78.0 3.8  sample 79.0 4.6} {
        if {![dict exists $MCH $n]} continue
        lassign [dict get $MCH $n] xs ys
        vw metal4 $xs $ys $ylev 0.4
        hw metal4 $ylev $xch $xs 0.4
        set y [phstub $n $xch]
        vw metal4 $xch $ylev $y 0.4
    }
}
