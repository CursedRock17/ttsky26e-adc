#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""Research sweep, part 1: sky130 device facts the SAR architecture rests on.

  1. Transmission-gate Ron vs. signal level, sizes x corners (VIN sampling
     switches, top-plate switch).
  2. NMOS-to-GND and PMOS-to-VREF Ron (CDAC bottom-plate drivers).
  3. MIM cap value per unit size from the PDK model (capm, m3/m4).
  4. MOS cap density (reference hold cap / VCM decap).

Usage: python3 sim/sweeps/device_sweep.py  > sim/sweeps/results/device_sweep.txt
"""

import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from spice import run  # noqa: E402

CORNERS = ["tt", "ss", "ff", "sf", "fs"]


def tg_ron(wn, wp, corner, l=0.15):
    deck = f"""
Vdd vdd 0 1.8
Vs a 0 0.9
Vb b a -0.001
XN a vdd b 0 sky130_fd_pr__nfet_01v8 L={l} W={wn} nf=1
XP a 0 b vdd sky130_fd_pr__pfet_01v8 L={l} W={wp} nf=1
.control
dc vs 0.0 1.8 0.025
let ron = 0.001/abs(i(vb))
meas dc rmax max ron
meas dc rmin min ron
meas dc r_0v0 find ron at=0.05
meas dc r_0v9 find ron at=0.9
meas dc r_1v8 find ron at=1.75
.endc
.end
"""
    return run(deck, corner)[0]


def single_ron(kind, w, corner, vref=1.8):
    if kind == "n":
        dev = f"XN b vdd a 0 sky130_fd_pr__nfet_01v8 L=0.15 W={w} nf=1"
        node = "0"
    else:
        dev = f"XP b 0 a vdd sky130_fd_pr__pfet_01v8 L=0.15 W={w} nf=1"
        node = str(vref)
    deck = f"""
Vdd vdd 0 1.8
Va a 0 {node}
Vb b a 0.001
{dev}
.control
op
let ron = 0.001/abs(i(vb))
print ron
.endc
.end
"""
    return run(deck, corner)[0].get("ron")


def mim_c(w, l):
    deck = f"""
V1 a 0 dc 0 ac 1
X1 a 0 sky130_fd_pr__cap_mim_m3_1 W={w} L={l} MF=1
.control
ac lin 1 1Meg 1Meg
let c = abs(i(v1))/(2*3.14159265*1e6)
print c
.endc
.end
"""
    return run(deck, "tt")[0].get("c")


def moscap_density():
    deck = """
V1 g 0 dc 0.9 ac 1
X1 0 g 0 0 sky130_fd_pr__nfet_01v8 L=4 W=4 nf=1
.control
ac lin 1 1Meg 1Meg
let c = abs(i(v1))/(2*3.14159265*1e6)
print c
.endc
.end
"""
    c = run(deck, "tt")[0].get("c")
    return c, c / 16.0


def main():
    print("# 1. Transmission gate Ron (ohm), L=0.15, Vdd=1.8, over Vsig 0..1.8 V")
    print(f"{'wn/wp':>8} {'corner':>6} {"r@.05":>8} {"r@0.9":>8} {"r@1.75":>8} {'rmax':>8}")
    for wn, wp in [(0.5, 1), (1, 2), (2, 4), (4, 8)]:
        for c in CORNERS:
            v = tg_ron(wn, wp, c)
            print(f"{wn:>3}/{wp:<4} {c:>6} {v['r_0v0']:8.0f} {v['r_0v9']:8.0f} "
                  f"{v['r_1v8']:8.0f} {v['rmax']:8.0f}")

    print("\n# 2. Driver Ron (ohm): NMOS to GND, PMOS to VREF=1.8 and 1.2, L=0.15")
    print(f"{'W':>4} {'corner':>6} {'n->gnd':>8} {'p->1.8':>8} {'p->1.2':>8}")
    for w in [0.42, 1, 2]:
        for c in CORNERS:
            rn = single_ron("n", w, c)
            rp = single_ron("p", w, c)
            rp12 = single_ron("p", w, c, vref=1.2)
            print(f"{w:>4} {c:>6} {rn:8.0f} {rp:8.0f} {rp12:8.0f}")

    print("\n# 3. MIM (sky130_fd_pr__cap_mim_m3_1) value, tt")
    print(f"{'WxL um':>8} {'C fF':>7} {'sigma %':>8}   (PDK mismatch: 2.8%/sqrt(W*L))")
    for s in [2, 2.5, 3, 3.5, 4, 5]:
        c = mim_c(s, s)
        print(f"{s:>3}x{s:<4} {c*1e15:7.2f} {2.8/s:8.3f}")

    c, dens = moscap_density()
    print(f"\n# 4. NMOS cap 4x4 um at Vg=0.9 V: {c*1e15:.1f} fF -> {dens*1e15:.2f} fF/um^2")


if __name__ == "__main__":
    main()
