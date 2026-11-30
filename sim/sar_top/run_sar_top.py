#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""Closed-loop transistor-level test of the whole ADC.

netlist/sar_analog.spice (all analog blocks) + sim/sar_top/sar_logic_gl.spice
(sar_logic synthesized to sky130_fd_sc_hd cells), clocked at 10 MHz in
continuous mode. VIN steps to a new value for every conversion; the script
reads `result` at each `done` pulse and compares with the ideal code.

  python3 sim/sar_top/run_sar_top.py [corner ...]      (default: tt)
  env: PDK_ROOT, PDK, MODEL_TREE (as sim/run.sh), VREF (default 1.8)

Pass: every code within +/-1 of ideal (floor(VIN/LSB)).
"""

import os
import sys

import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, "..", "sweeps"))
from spice import HD_SPICE, run  # noqa: E402

NETLIST = os.path.normpath(os.path.join(HERE, "..", "..", "netlist"))
TCLK = 100e-9
PERIOD = 20 * TCLK          # continuous mode: 4 sample + 16 bit clocks
VREF = float(os.environ.get("VREF", "1.8"))
LSB = VREF / 256
# test inputs: near both ends, the major carries, and a few code centres
CODES = [0.5, 3.5, 63.5, 64.2, 127.3, 127.7, 128.4, 191.5, 200.5, 254.5]


def deck(corner_tag):
    vins = [c * LSB for c in CODES]
    # conversion k samples while sample is high; change VIN mid-conversion of k-1
    t0 = 2 * TCLK + 1 * TCLK          # first sample edge (after reset release)
    pwl = ["0", f"{vins[0]:.6f}"]
    for k, v in enumerate(vins[1:], start=1):
        t = t0 + k * PERIOD - 10 * TCLK
        pwl += [f"{t:.4e}", f"{vins[k-1]:.6f}", f"{t + 2e-9:.4e}", f"{v:.6f}"]
    tstop = t0 + len(vins) * PERIOD + 4 * TCLK
    out = os.path.join(HERE, "out", f"sar_top_{corner_tag}.dat")
    os.makedirs(os.path.dirname(out), exist_ok=True)
    return f"""
.include {HD_SPICE}
.include {NETLIST}/sar_analog.spice
.include {HERE}/sar_logic_gl.spice
Vdd vdd 0 1.8
Vin vin_s 0 pwl({' '.join(pwl)})
Rin vin_s vin 500
Vrf vref_s 0 {VREF}
Rrf vref_s vref 500
Vclk clk 0 pulse(0 1.8 {TCLK/2} 100p 100p {TCLK/2 - 100e-12} {TCLK})
Vrst rst_n 0 pwl(0 0 {2*TCLK - 20e-9} 0 {2*TCLK - 19.9e-9} 1.8)
Vst start 0 0
Vct cont 0 1.8
Xlog clk rst_n start cont cmp sample cmp_clk d7 d6 d5 d4 d3 d2 d1 d0
+ r7 r6 r5 r4 r3 r2 r1 r0 busy done vdd 0 sar_logic
Xadc vin vref sample cmp_clk d7 d6 d5 d4 d3 d2 d1 d0 cmp top refh vdd 0 sar_analog
Cpt top 0 300f
.control
  tran 200p {tstop:.4e}
  wrdata {out} v(done) v(clk) v(r7) v(r6) v(r5) v(r4) v(r3) v(r2) v(r1) v(r0) v(vin)
.endc
.end
""", out, vins


def codes_from(datfile):
    a = np.loadtxt(datfile)
    t = a[:, 0]
    done, clk = a[:, 1], a[:, 3]
    bits = a[:, 5:21:2] > 0.9      # r7..r0
    vin = a[:, 21]
    res = []
    hi = done > 0.9
    rises = np.where(hi[1:] & ~hi[:-1])[0] + 1
    for i in rises:
        # read the bits halfway through the done pulse
        j = min(i + np.searchsorted(t[i:], t[i] + TCLK / 2), len(t) - 1)
        code = int("".join("1" if b else "0" for b in bits[j]), 2)
        res.append((t[i], code))
    return res


def main():
    corners = sys.argv[1:] or ["tt"]
    allok = True
    for c in corners:
        text, out, vins = deck(c)
        vals, log = run(text, c, timeout=3600,
                        keep=os.path.join(HERE, "out", f"sar_top_{c}.log"))
        if not os.path.exists(out):
            print(f"== sar_top @ {c}: simulation failed, see sim/sar_top/out/sar_top_{c}.log")
            allok = False
            continue
        got = codes_from(out)
        print(f"== sar_top @ {c} (VREF {VREF} V)")
        ok = len(got) >= len(vins)
        for k, v in enumerate(vins):
            ideal = int(np.floor(v / LSB))
            code = got[k][1] if k < len(got) else None
            good = code is not None and abs(code - ideal) <= 1
            ok &= good
            print(f"  vin {v*1e3:8.2f} mV  ideal {ideal:3d}  got {code!s:>4}  {'ok' if good else 'FAIL'}")
        print(f"  pass = {1 if ok else 0}")
        allok &= ok
    sys.exit(0 if allok else 1)


if __name__ == "__main__":
    main()
