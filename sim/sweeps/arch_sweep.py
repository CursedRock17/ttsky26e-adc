#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""Research sweep, part 2: pick the CDAC unit cap and the sample timing.

For each MIM unit size it Monte-Carlos the 8-bit binary CDAC with the PDK's own
mismatch model (sky130_fd_pr__cap_mim_m3_1: sigma(dC/C) = 2.8 % / sqrt(W*L)),
runs the SAR search on every array, and reports DNL/INL yield. It also adds up
area, total capacitance, kT/C noise and the sampling/bit-cycle settling with the
switch resistances measured in device_sweep.py (results/device_sweep.txt).

Usage: python3 sim/sweeps/arch_sweep.py > sim/sweeps/results/arch_sweep.txt
"""

import math

import numpy as np

N = 8
VREF = 1.8
LSB = VREF / 2**N
KT = 1.380649e-23 * 300

# MIM numbers from results/device_sweep.txt (tt) and the PDK mismatch model
MIM_C = {2.0: 9.30e-15, 2.5: 14.13e-15, 3.0: 19.96e-15, 3.5: 26.79e-15, 4.0: 34.62e-15}
CAPM_SPACE = 0.84   # capm.2a
ROUTE = 0.8         # extra pitch for bottom-plate vias and the met4 top-plate grid
TILE_AREA = 161.0 * 225.76

# worst-corner switch resistances (ohm) from results/device_sweep.txt
R_PIN = 500.0             # Tiny Tapeout analog path, spec maximum
R_TG_4_8_SS = 8549.0      # VIN switch per slice, rmax over 0..1.8 V at ss
R_TG_8_16_SS_MID = 3931.0 / 2  # top-plate switch at VCM=0.9 V, ss
R_P2_SS = 2264.0          # bottom-plate PMOS W=2 to VREF=1.8, sf (worst)
R_P2_SS_1V2 = 8953.0      # same, VREF=1.2 V
R_N1_SS = 825.0           # bottom-plate NMOS W=1 to GND, fs (worst)
R_VREF_PIN = 500.0


def sar_codes(weights, dummy, vin):
    """SAR result for each vin (array) with given cap weights (MSB first) + dummy.

    weights: (n_arrays, N) bit caps, MSB first; dummy: (n_arrays,) dummy cap.
    Returns codes (n_arrays, len(vin)).
    """
    n_arr = weights.shape[0]
    total = weights.sum(axis=1, keepdims=True) + dummy[:, None]
    code = np.zeros((n_arr, vin.size), dtype=np.int32)
    acc = np.zeros((n_arr, vin.size))
    for k in range(N):
        trial = acc + weights[:, k:k + 1]
        keep = vin[None, :] * total >= trial * VREF
        acc = np.where(keep, trial, acc)
        code |= keep.astype(np.int32) << (N - 1 - k)
    return code


def dnl_inl(codes, vin):
    """Endpoint-fit DNL/INL from the transition levels of monotonic codes."""
    n_arr = codes.shape[0]
    trans = np.empty((n_arr, 2**N - 1))
    for c in range(1, 2**N):
        idx = np.argmax(codes >= c, axis=1)
        trans[:, c - 1] = vin[idx]
    lsb = (trans[:, -1] - trans[:, 0]) / (2**N - 2)
    width = np.diff(trans, axis=1)
    dnl = width / lsb[:, None] - 1
    inl = (trans - trans[:, :1]) / lsb[:, None] - np.arange(2**N - 1)[None, :]
    return dnl, inl


def main():
    rng = np.random.default_rng(1)
    n_arr = 2000
    vin = np.linspace(0, VREF, 2**N * 64, endpoint=False) + LSB / 128

    print(f"# CDAC unit-cap sweep: {n_arr} Monte-Carlo arrays per size, PDK MIM mismatch")
    print("# DNL/INL are endpoint-fit, in LSB. Yield = fraction of arrays meeting the bound.")
    hdr = (f"{'unit':>7} {'Cu fF':>6} {'sig_u%':>6} {'Ctot pF':>7} {'area um2':>8} {'tile%':>5} "
           f"{'kTC uV':>6} {'DNL99.7':>7} {'INL99.7':>7} {'y|DNL|<.5':>9} {'NMC':>6}")
    print(hdr)
    for s, cu in MIM_C.items():
        sig = 0.028 / s
        # unit draws: bit k is 2**k units, dummy is one unit
        units = 1 + sig * rng.standard_normal((n_arr, 2**N))
        weights = np.empty((n_arr, N))
        pos = 0
        for k in range(N):
            nb = 2**(N - 1 - k)
            weights[:, k] = units[:, pos:pos + nb].sum(axis=1)
            pos += nb
        dummy = units[:, pos]
        dnl, inl = [], []
        for i in range(0, n_arr, 250):
            cds = sar_codes(weights[i:i + 250], dummy[i:i + 250], vin)
            d, l = dnl_inl(cds, vin)
            dnl.append(np.abs(d).max(axis=1))
            inl.append(np.abs(l).max(axis=1))
        dnl = np.concatenate(dnl)
        inl = np.concatenate(inl)
        ctot = 2**N * cu
        pitch = s + CAPM_SPACE + ROUTE
        area = (16 + 2) ** 2 * pitch**2     # 16x16 array + one ring of dummies
        print(f"{s:>3}x{s:<3} {cu*1e15:6.2f} {sig*100:6.2f} {ctot*1e12:7.2f} {area:8.0f} "
              f"{100*area/TILE_AREA:5.1f} {math.sqrt(KT/ctot)*1e6:6.1f} "
              f"{np.percentile(dnl, 99.7):7.3f} {np.percentile(inl, 99.7):7.3f} "
              f"{np.mean(dnl < 0.5):9.4f} {np.mean(dnl < 0.999):6.4f}")

    print("\n# Sampling settling (full-scale step, worst corner), chosen unit 3x3 um")
    cu = MIM_C[3.0]
    c_msb, c_tot = 128 * cu, 256 * cu
    tau = R_TG_4_8_SS * c_msb + (R_TG_8_16_SS_MID + R_PIN) * c_tot
    need = math.log(2 ** (N + 1))
    print(f"  tau_track ~ R_tg*C_msb + (R_top+R_pin)*C_tot = {tau*1e9:.1f} ns;"
          f" 0.5 LSB needs {need:.2f} tau = {need*tau*1e9:.0f} ns")
    for fclk in (5e6, 10e6, 16e6, 25e6):
        for ns in (2, 4, 6):
            ts = ns / fclk
            ntau = ts / tau
            conv = ns + 2 * N + 1
            ok = "ok " if ntau >= need else "NO "
            print(f"  fclk {fclk/1e6:4.0f} MHz, SAMPLE_CYCLES {ns}: t_s {ts*1e9:5.0f} ns ="
                  f" {ntau:5.1f} tau {ok}  -> {fclk/conv/1e3:6.0f} kS/s")

    print("\n# Bit-cycle DAC settling (one clock per DAC step), MSB step, worst corner")
    for vref, rp in ((1.8, R_P2_SS), (1.2, R_P2_SS_1V2)):
        tau_b = (max(rp, R_N1_SS) + R_VREF_PIN) * c_msb * 0.5  # C_msb in series with the rest
        print(f"  VREF {vref} V: tau ~ {tau_b*1e9:.1f} ns; 0.5 LSB in {need*tau_b*1e9:.0f} ns"
              f" (budget at 10 MHz: 100 ns)")

    print("\n# Comparator budget")
    print(f"  LSB = {LSB*1e3:.2f} mV. Noise target sigma < LSB/4 = {LSB/4*1e3:.2f} mV.")
    print("  Offset is a static code shift here (top plate converges to VCM, comparator")
    print("  CM fixed), so it does not hurt DNL/INL. Target |Vos| < 4 LSB at 3 sigma.")


if __name__ == "__main__":
    main()
