#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""Comparator input offset, Monte Carlo on the tt_mm models (local mismatch).

Each run draws new mismatch (ngspice rndseed before the circuit is sourced),
ramps the differential input from -40 mV to +40 mV in 0.25 mV steps, one
strobe per step at CM 0.9 V, and records the input where `out` first goes
high. That input is the offset (resolution 0.25 mV).

  python3 sim/comparator/comparator_mc.py [runs]     (default 30)

Target (docs/architecture.md): 3 sigma below 4 LSB = 28 mV. Offset is a static
code shift in this ADC, it does not affect DNL/INL.
"""

import os
import subprocess
import sys
import tempfile

import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, "..", "sweeps"))
from spice import HD_SPICE, LIB  # noqa: E402

NETLIST = os.path.normpath(os.path.join(HERE, "..", "..", "netlist", "comparator.spice"))
TCLK = 20e-9
STEPS = 320          # -40 mV .. +40 mV
VSTEP = 0.25e-3

CIRCUIT = f"""* comparator offset MC
.lib {LIB} tt_mm
.include {HD_SPICE}
.include {NETLIST}
Vdd vdd 0 1.8
* staircase: step k from k*TCLK, changes while clk is low
Vd vd 0 pwl({' '.join(f'{k*TCLK + 1e-9:.4e} {-40e-3 + k*VSTEP:.6f} {(k+1)*TCLK:.4e} {-40e-3 + k*VSTEP:.6f}' for k in range(STEPS))})
Ep inp 0 vol='0.9 + v(vd)/2'
En inn 0 vol='0.9 - v(vd)/2'
Vclk clk 0 pulse(0 1.8 {TCLK/2:.4e} 50p 50p {TCLK/2 - 100e-12:.4e} {TCLK:.4e})
X1 inp inn clk out outb vdd 0 comparator
Cl out 0 5f
.end
"""


def one(seed, d):
    cir = os.path.join(d, "c.cir")
    open(cir, "w").write(CIRCUIT)
    ctl = os.path.join(d, f"r{seed}.sp")
    open(ctl, "w").write(f"""* run {seed}
.control
set rndseed={seed}
source {cir}
tran 20p {STEPS*TCLK:.4e} 0 20p
meas tran tcross when v(out)=0.9 rise=1 td=100n
.endc
.end
""")
    p = subprocess.run(["ngspice", "-b", ctl], capture_output=True, text=True, cwd=d, timeout=1800)
    for line in (p.stdout + p.stderr).splitlines():
        if line.strip().startswith("tcross"):
            t = float(line.split("=")[1].split()[0])
            k = int(t // TCLK)
            return -40e-3 + k * VSTEP
    return None


def main():
    runs = int(sys.argv[1]) if len(sys.argv) > 1 else 30
    vos = []
    with tempfile.TemporaryDirectory() as d:
        for s in range(1, runs + 1):
            v = one(s, d)
            if v is not None:
                vos.append(v)
            print(f"  run {s:3d}: vos = {v*1e3 if v is not None else float('nan'):7.2f} mV", flush=True)
    vos = np.array(vos)
    print(f"== comparator offset, tt_mm, {len(vos)} runs: mean {vos.mean()*1e3:.2f} mV,"
          f" sigma {vos.std(ddof=1)*1e3:.2f} mV, 3 sigma {3*vos.std(ddof=1)*1e3:.1f} mV"
          f" (target < 28 mV)")
    print(f"  pass = {1 if 3*vos.std(ddof=1) + abs(vos.mean()) < 28e-3 else 0}")


if __name__ == "__main__":
    main()
