#!/usr/bin/env python3
# Generates scripts/layout/phase_gen.tcl (Magic). Device metal1 geometry comes from
# phase_gen_devgeom.json (gencell output for the same parameters, parsed once).
# Structure: one device row; gate nets routed down to a met3 track channel below,
# S/D/body nets up to a met3 track channel above (met2 verticals, met3 tracks);
# nets present in both channels are linked by met2 verticals right of the row;
# std cells (inv/nor2 SR latch) sit in a row right of the links above the top channel.
import json, os
here = os.path.dirname(os.path.abspath(__file__))
G = json.load(open(os.path.join(here, 'phase_gen_devgeom.json')))
PAR = {'pM': ('nfet', 4, 4), 'pN': ('nfet', 0.42, 0.15), 'pP': ('pfet', 0.42, 4)}
ROW = [
 ('XMp', 'pP', 'x', 'sample', 'vdd', 'vdd', 0.3),
 ('XMn', 'pN', 'x', 'sample', 'vss', 'vss', 1.4),
 ('XMc', 'pM', 'vss', 'x', 'vss', 'vss', 0.3),
]
BOT = ['sample', 'x']
TOP = ['sample', 'x', 's_n', 'dly', 'sbi', 'sb_n', 'cmp_clk', 'ts', 'ts_n', 'sb', 'clk_c', 'vss', 'vdd']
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
    if n in TOP:
        vline(x, ybt[n], ytp[n]); v2(x, ybt[n]); v2(x, ytp[n]); x += P
# std cell row
xs = x + 0.6
ys = ytp[TOP[-1]] + 1.4
std = [('tapvpwrvgnd_1', 0.46), ('inv_2', 1.38), ('inv_4', 2.30), ('inv_4', 2.30), ('inv_1', 1.38),
       ('tapvpwrvgnd_1', 0.46), ('or2_1', 2.30), ('inv_4', 2.30), ('inv_4', 2.30), ('buf_4', 2.76), ('tapvpwrvgnd_1', 0.46)]
cells = []
xx = xs
for c, w in std:
    cells.append((c, xx)); xx += w
xend = xx + 0.5
def pinv(px, py, net, jog=None, horiz=False):
    rect('viali', px-0.085, py-0.085, px+0.085, py+0.085)
    v1(px, py, horiz)
    vline(px, py, ytp[net]); v2(px, ytp[net])
X = [c[1] for c in cells]
pinv(X[1]+0.23, ys+1.19, 'sample'); pinv(X[1]+0.69, ys+1.19, 's_n')          # Xa inv_2
pinv(X[2]+0.23, ys+1.19, 's_n'); pinv(X[2]+2.07, ys+1.19, 'ts')              # Xb inv_4
pinv(X[3]+0.23, ys+1.19, 'ts'); pinv(X[3]+2.07, ys+1.19, 'ts_n')             # Xc inv_4
pinv(X[4]+0.445, ys+1.19, 'x'); pinv(X[4]+0.905, ys+1.19, 'dly')             # Xd inv_1
pinv(X[6]+1.15, ys+1.19, 'sample'); pinv(X[6]+0.23, ys+1.19, 'dly'); pinv(X[6]+2.07, ys+1.87, 'sbi')  # Xo or2_1 A B X
pinv(X[7]+0.23, ys+1.19, 'sbi'); pinv(X[7]+2.07, ys+1.19, 'sb_n')            # Xe
pinv(X[8]+0.23, ys+1.19, 'sb_n'); pinv(X[8]+2.07, ys+1.19, 'sb')             # Xf
pinv(X[9]+0.235, ys+1.19, 'cmp_clk'); pinv(X[9]+1.615, ys+1.19, 'clk_c')     # Xk buf_4
xt1 = X[0]; xt2 = X[10]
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
ports = [('sample', 'B')] + [(n, 'T') for n in ('cmp_clk', 'ts', 'ts_n', 'sb', 'sb_n', 'clk_c', 'vdd', 'vss')]
pins = []
for n, ch in ports:
    y = ybt[n] if ch == 'B' else ytp[n]
    pins.append('pin %s m3 0 %s 0.42 %s' % (n, f(y-0.15), f(y+0.15)))
ytop = ys + 2.72 + 0.24
out = open(os.path.join(here, 'phase_gen.tcl'), 'w')
out.write('''# phase_gen layout (generated by phase_gen_gen.py -- edit that, not this)
# run from mag/: magic -dnull -noconsole -rcfile $PDK_ROOT/sky130A/libs.tech/magic/sky130A.magicrc ../scripts/layout/phase_gen.tcl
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
file delete -force phase_gen.mag
load phase_gen
''')
for name, t, ox, oy, xl in place:
    if t == 'rR':
        out.write('gcb phase_gen_%s %s %s sky130_fd_pr__res_xhigh_po_0p35 l 10 guard 1 glc 1 viagl 100\n' % (name, f(xl), f(ybot)))
    else:
        dv, w, l = PAR[t]
        out.write('gcb phase_gen_%s %s %s sky130_fd_pr__%s_01v8 w %s l %s nf 1 guard 1 topc 0 botc 1 viagl 100\n' % (name, f(xl), f(ybot), dv, w, l))
for i, (c, xx) in enumerate(cells):
    out.write('box %sum %sum %sum %sum\ngetcell sky130_fd_sc_hd__%s\n' % (f(xx), f(ys), f(xx), f(ys), c))
out.write('\n'.join(L) + '\n' + '\n'.join(pins) + '\n')
out.write('''puts "SIZE %s %s"
select top cell
drc on; drc check; drc catchup
puts "DRCCOUNT [drc listall count total]"
foreach ch [cellname list children phase_gen] {
  if {[string match sky130_fd_pr__* $ch]} { cellname rename $ch phase_gen_$ch }
}
writeall force
extract all
ext2spice lvs
ext2spice -o lvs/phase_gen.spice
foreach f [glob -nocomplain *.ext] { if {[string match phase_gen* $f]} { file rename -force $f lvs/$f } }
quit -noprompt
''' % (f(xend), f(ytop)))
print('size', xend, ytop)
