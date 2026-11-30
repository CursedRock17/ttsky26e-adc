#!/usr/bin/env python3
# Generates scripts/layout/comparator.tcl (Magic). Device metal1 geometry comes from
# comparator_devgeom.json (gencell output for the same parameters, parsed once).
# Structure: one device row; gate nets routed down to a met3 track channel below,
# S/D/body nets up to a met3 track channel above (met2 verticals, met3 tracks);
# nets present in both channels are linked by met2 verticals right of the row;
# std cells (inv/nor2 SR latch) sit in a row right of the links above the top channel.
import json, os
here = os.path.dirname(os.path.abspath(__file__))
G = json.load(open(os.path.join(here, 'comparator_devgeom.json')))
PAR = {'nA': ('nfet', 2, 1), 'nB': ('nfet', 2, 0.5), 'pC': ('pfet', 4, 0.5), 'nD': ('nfet', 2, 0.15),
       'nE': ('nfet', 1, 0.15), 'pF': ('pfet', 1, 0.15), 'pG': ('pfet', 0.5, 0.15)}
# name, type, d, g, s, b   (row order left->right; gap before)
ROW = [
 ('XRb', 'rR', 'vdd', None, 'nb', 'vss', 0.3),   # res: d=top, s=bottom (down), b=guard
 ('XMb', 'nA', 'nb', 'nb', 'vss', 'vss', 0.5),
 ('XMtp', 'nA', 'tp', 'nb', 'vss', 'vss', 0.3),
 ('XMa1a', 'nB', 'pa_n', 'inp', 'tp', 'vss', 0.3),
 ('XMa2a', 'nB', 'pa_p', 'inn', 'tp', 'vss', 0.3),
 ('XMa2b', 'nB', 'pa_p', 'inn', 'tp', 'vss', 0.3),
 ('XMa1b', 'nB', 'pa_n', 'inp', 'tp', 'vss', 0.3),
 ('XMta', 'nD', 'tail', 'clk', 'vss', 'vss', 0.3),
 ('XM1a', 'nB', 'xp', 'pa_p', 'tail', 'vss', 0.3),
 ('XM2a', 'nB', 'xn', 'pa_n', 'tail', 'vss', 0.3),
 ('XM2b', 'nB', 'xn', 'pa_n', 'tail', 'vss', 0.3),
 ('XM1b', 'nB', 'xp', 'pa_p', 'tail', 'vss', 0.3),
 ('XMtb', 'nD', 'tail', 'clk', 'vss', 'vss', 0.3),
 ('XM3', 'nE', 'on', 'op', 'xp', 'vss', 0.3),
 ('XM4', 'nE', 'op', 'on', 'xn', 'vss', 0.3),
 ('XMl1', 'pC', 'pa_n', 'pa_n', 'vdd', 'vdd', 1.4),
 ('XMl2', 'pC', 'pa_p', 'pa_p', 'vdd', 'vdd', 0.0),
 ('XM5', 'pF', 'on', 'op', 'vdd', 'vdd', 1.4),
 ('XR1', 'pF', 'on', 'clk', 'vdd', 'vdd', 0.0),
 ('XR2', 'pF', 'op', 'clk', 'vdd', 'vdd', 0.0),
 ('XM6', 'pF', 'op', 'on', 'vdd', 'vdd', 0.0),
 ('XR3', 'pG', 'xp', 'clk', 'vdd', 'vdd', 1.4),
 ('XR4', 'pG', 'xn', 'clk', 'vdd', 'vdd', 0.0),
]
BOT = ['inp', 'inn', 'clk', 'nb', 'pa_p', 'pa_n', 'op', 'on']
TOP = ['tp', 'tail', 'xp', 'xn', 'pa_n', 'pa_p', 'nb', 'on', 'op', 's', 'r', 'out', 'outb', 'vss', 'vdd']
P = 0.8
f = lambda v: '%.3f' % v
L = []
def rect(l, x1, y1, x2, y2): L.append('rect %s %s %s %s %s' % (l, f(x1), f(y1), f(x2), f(y2)))
def v1(x, y, horiz=False):
    # via1 with m1/m2 0.26x0.32 (vertical) or 0.32x0.26 (horizontal)
    a, b = (0.16, 0.13) if horiz else (0.13, 0.16)
    rect('m1', x-a, y-b, x+a, y+b); rect('m2', x-a, y-b, x+a, y+b); rect('via1', x-0.13, y-0.13, x+0.13, y+0.13)
V2 = []
def v2(x, y):
    V2.append((round(y, 3), x))
    rect('m2', x-0.21, y-0.21, x+0.21, y+0.21); rect('m3', x-0.21, y-0.21, x+0.21, y+0.21)
    rect('via2', x-0.16, y-0.16, x+0.16, y+0.16)
def vline(x, y1, y2): rect('m2', x-0.07, min(y1, y2), x+0.07, max(y1, y2))
ybt = {n: 0.5 + i*P for i, n in enumerate(BOT)}
ybot = ybt[BOT[-1]] + 0.8
hmax = max(G[t]['bbox'][3]-G[t]['bbox'][1] for t in PAR)
y0 = ybot + hmax + 0.8
ytp = {n: y0 + i*P for i, n in enumerate(TOP)}
need = {}  # net -> set of channels
x = 0.0
place = []
for name, t, d, g, s, b, gap in ROW:
    x += gap
    bb = G[t]['bbox']
    ox, oy = x - bb[0], ybot - bb[1]
    place.append((name, t, ox, oy, x))
    m1 = G[t]['m1']
    if t == 'rR':
        guard, bot, top = m1
        cx = ox + (top[0]+top[2])/2
        yt = oy + top[3] - 0.2; v1(cx, yt); vline(cx, yt, ytp[d]); v2(cx, ytp[d])
        yb = oy + bot[1] + 0.2; v1(cx, yb); vline(cx, yb, ybt[s]); v2(cx, ybt[s])
        need.setdefault(d, set()).add('T'); need.setdefault(s, set()).add('B')
    else:
        guard, sS, gp, sD = m1
        for strip, net in ((sS, s), (sD, d)):
            cx = ox + (strip[0]+strip[2])/2; cy = oy + (strip[1]+strip[3])/2
            v1(cx, cy); vline(cx, cy, ytp[net]); v2(cx, ytp[net]); need.setdefault(net, set()).add('T')
        cx = ox + (gp[0]+gp[2])/2; cy = oy + (gp[1]+gp[3])/2
        v1(cx, cy, horiz=True); vline(cx, cy, ybt[g]); v2(cx, ybt[g]); need.setdefault(g, set()).add('B')
    cx = ox + (guard[0]+guard[2])/2; cy = oy + guard[3] - 0.2
    v1(cx, cy); vline(cx, cy, ytp[b]); v2(cx, ytp[b]); need.setdefault(b, set()).add('T')
    x += bb[2]-bb[0]
xdev = x
# links
x += 0.8
for n in BOT:
    if n in TOP and 'T' in need.get(n, ()):
        vline(x, ybt[n], ytp[n]); v2(x, ybt[n]); v2(x, ytp[n]); x += P
# std cell row
xs = x + 0.6
ys = ytp[TOP[-1]] + 1.4
std = [('tapvpwrvgnd_1', 0.46), ('inv_1', 1.38), ('inv_1', 1.38), ('nor2_1', 1.38), ('nor2_1', 1.38), ('tapvpwrvgnd_1', 0.46)]
cells = []
xx = xs
for c, w in std:
    cells.append((c, xx)); xx += w
xend = xx + 0.5
def pinv(px, py, net, jog=None, horiz=False):
    rect('viali', px-0.085, py-0.085, px+0.085, py+0.085)
    v1(px, py, horiz)
    if jog is not None:
        rect('m2', px, py-0.13, jog+0.07, py+0.13); px = jog
    vline(px, py, ytp[net]); v2(px, ytp[net])
# inv_1: A (0.445,1.19) Y (0.905,1.19); nor2_1: B (0.23,1.19) A (1.15,1.19) Y (0.235,2.21)
_, xi1 = cells[1]; _, xi2 = cells[2]; _, xn1 = cells[3]; _, xn2 = cells[4]
pinv(xi1+0.445, ys+1.19, 'on'); pinv(xi1+0.905, ys+1.19, 's')
pinv(xi2+0.445, ys+1.19, 'op'); pinv(xi2+0.905, ys+1.19, 'r')
pinv(xn1+1.15, ys+1.19, 'r'); pinv(xn1+0.23, ys+1.19, 'outb'); pinv(xn1+0.235, ys+2.20, 'out', jog=xn1+0.69, horiz=True)
pinv(xn2+1.15, ys+1.19, 's'); pinv(xn2+0.23, ys+1.19, 'out'); pinv(xn2+0.235, ys+2.20, 'outb', jog=xn2+0.69, horiz=True)
# power drops from the taps
_, xt1 = cells[0]; _, xt2 = cells[5]
v1(xt1+0.23, ys+2.72-0.1); vline(xt1+0.23, ys+2.62, ytp['vdd']); v2(xt1+0.23, ytp['vdd'])
v1(xt2+0.23, ys+0.1); vline(xt2+0.23, ys+0.1, ytp['vss']); v2(xt2+0.23, ytp['vss'])
# fill notches between close via2 pads on the same track
from collections import defaultdict
byy = defaultdict(list)
for y, xv in V2: byy[y].append(xv)
for y, xl in byy.items():
    xl.sort()
    for a, b in zip(xl, xl[1:]):
        if b - a < 0.75: rect('m3', a, y-0.21, b, y+0.21)
        if b - a < 0.6: rect('m2', a, y-0.21, b, y+0.21)
# tracks (met3, 0.3 wide) from x=0 to the last user
for n, y in list(ybt.items()) + list(ytp.items()):
    rect('m3', 0, y-0.15, xend, y+0.15)
ports = [(n, 'B') for n in ('inp', 'inn', 'clk')] + [(n, 'T') for n in ('out', 'outb', 'vdd', 'vss')]
pins = []
for n, ch in ports:
    y = ybt[n] if ch == 'B' else ytp[n]
    pins.append('pin %s m3 0 %s 0.42 %s' % (n, f(y-0.15), f(y+0.15)))
ytop = ys + 2.72 + 0.24
out = open(os.path.join(here, 'comparator.tcl'), 'w')
out.write('''# comparator layout (generated by comparator_gen.py -- edit that, not this)
# run from mag/: magic -dnull -noconsole -rcfile $PDK_ROOT/sky130A/libs.tech/magic/sky130A.magicrc ../scripts/layout/comparator.tcl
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
proc pin {name layer x1 y1 x2 y2} {
  box ${x1}um ${y1}um ${x2}um ${y2}um; paint $layer
  label $name c $layer; port make; port use signal; port class inout
}
drc off
addpath $::env(PDK_ROOT)/sky130A/libs.ref/sky130_fd_sc_hd/mag
file delete -force comparator.mag
load comparator
''')
for name, t, ox, oy, xl in place:
    if t == 'rR':
        out.write('gcb comparator_%s %s %s sky130_fd_pr__res_xhigh_po_0p35 l 10 guard 1 glc 1 viagl 100\n' % (name, f(xl), f(ybot)))
    else:
        dv, w, l = PAR[t]
        out.write('gcb comparator_%s %s %s sky130_fd_pr__%s_01v8 w %s l %s nf 1 guard 1 topc 0 botc 1 viagl 100\n' % (name, f(xl), f(ybot), dv, w, l))
for i, (c, xx) in enumerate(cells):
    out.write('box %sum %sum %sum %sum\ngetcell sky130_fd_sc_hd__%s\n' % (f(xx), f(ys), f(xx), f(ys), c))
out.write('\n'.join(L) + '\n' + '\n'.join(pins) + '\n')
out.write('''puts "SIZE %s %s"
select top cell
drc on; drc check; drc catchup
puts "DRCCOUNT [drc listall count total]"
foreach ch [cellname list children comparator] {
  if {[string match sky130_fd_pr__* $ch]} { cellname rename $ch comparator_$ch }
}
writeall force
extract all
ext2spice lvs
ext2spice -o lvs/comparator.spice
foreach f [glob -nocomplain *.ext] { if {[string match comparator* $f]} { file rename -force $f lvs/$f } }
quit -noprompt
''' % (f(xend), f(ytop)))
print('size', xend, ytop)
