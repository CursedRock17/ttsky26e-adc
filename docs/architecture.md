# Block architecture: 8-bit SAR ADC, sky130A, TT 1x2 analog tile

This splits the ADC into blocks, fixes each block's interface and budget,
and records why. The numbers come from the research sweep in `sim/sweeps/`:

- `device_sweep.py`: switch Ron, MIM value and MOS-cap density measured on
  the installed sky130A models (`libs.tech/ngspice`) at tt/ss/ff/sf/fs.
  Output: `sim/sweeps/results/device_sweep.txt`.
- `arch_sweep.py`: Monte-Carlo of the CDAC with the PDK's MIM mismatch
  model, run through the SAR search, plus area, kT/C and settling budgets.
  Output: `sim/sweeps/results/arch_sweep.txt`.

Re-run both with `PDK_ROOT=... python3 sim/sweeps/<script>.py`.

## Target spec

| Item | Target | Basis |
|---|---|---|
| Resolution | 8 bit | |
| Input | single-ended, VIN on ua[0], 0 V to VREF | pinout |
| Reference | VREF on ua[1], 1.8 V nominal (1.2 V to 1.8 V allowed) | PMOS bottom-plate switch to VREF is 4x weaker at 1.2 V (device sweep §2) |
| Clock | 10 MHz (exact on the demo board) | design-notes caution 9 |
| Conversion | 4 sample + 16 bit + 1 = 21 clocks, 476 kS/s | arch sweep: 2 sample clocks track only 5.8 tau at ss, 4 give 11.6 tau |
| DNL | below 0.5 LSB on 99.7 % of parts, no missing codes | arch sweep, 3x3 um unit |
| INL | below 0.3 LSB on 99.7 % of parts (cap mismatch only) | arch sweep |
| Offset | below 4 LSB (static code shift) | comparator offset does not affect DNL/INL here, see below |
| Supply | VDPWR 1.8 V only, no VAPWR | info.yaml |

## Conversion scheme

**Bottom-plate sampling onto a binary MIM array, top plate held at VCM,
pseudo-differential reference.**

```
 track (sample=1):  top  <- VCM   (TG, opens first)
                    refh <- VCM   (TG, opens at the same instant)
                    b[i] <- VIN   (all 8 bit groups + dummy, TG per slice)
 hold:              top, refh float; b[i] released after a ~3 ns delay
 bit k:             b[i] <- VREF if dac[i] else GND
                    Vtop - Vrefh = (Ctot / (Ctot + Cpar)) * (DAC(code) - VIN)
                    cmp = (Vrefh > Vtop) = (VIN > DAC)  -> keep bit
```

Why this one, and not top-plate sampling with a bootstrapped switch (Wulff):

1. **The comparator always decides at the same common mode.** The top plate
   converges to VCM, so the LSB decisions are made at VCM no matter what VIN
   is. Comparator offset becomes a constant code shift, not nonlinearity,
   and the input pair stays at a CM (0.9 V) where an NMOS StrongARM works.
   Top-plate sampling single-ended puts the comparator CM at VIN.
2. **Charge injection is signal independent.** The top-plate switch opens
   first, at a constant VCM, so its charge is a fixed offset. No bootstrap
   circuit is needed (fewer devices, no node above VDD; design-notes
   caution 2).
3. **Top-plate parasitic only scales the residue** (`Ctot/(Ctot+Cpar)`),
   which does not move the zero crossing. Gain and linearity don't depend
   on it.
4. **VCM noise cancels.** `top` and `refh` sample the same VCM node through
   matched-timing switches at the same instant, and the comparator compares
   those two held nodes. So VCM only needs to be roughly 0.9 V. It can be a
   cheap resistor divider off VDPWR, and the error from `top` pulling current
   through the divider while VIN moves (about `Ctot * dVIN/dt * R`, tens of mV
   with a 100 kHz input) is common to both sides. With `refh` tied straight
   to VCM instead, that error would go straight into the result.

Cost: VIN must charge all 5.1 pF through a switch per bit slice, so the
sample window is 4 clocks.

## Block list

| # | Block | Kind | Ports | Key sizing (from sweep) |
|---|---|---|---|---|
| 1 | `sar_digital` | digital, hardened with LibreLane | clk, rst_n, ui_in[1:0] -> uo_out, uio_out, uio_oe; sample, cmp_clk, dac[7:0] out; cmp in | `sar_logic` with SAMPLE_CYCLES=4 |
| 2 | `cdac_array` | MIM array | top, b[7:0], bd (dummy), vss | 256 units 3x3 um (20 fF), Ctot 5.1 pF, 16x16 common centroid + 1 ring of dummies |
| 3 | `cdac_slice` (x9) | switches + gates | vin, vref, d, sb, sb_n -> bp | VIN TG 4/8 um; PMOS to VREF W=2; NMOS to GND W=1; one size for all 9 slices |
| 4 | `top_switch` | 2 TGs | vcm, ts, ts_n -> top, refh | TG 8/16 um on top, 2/4 um on refh |
| 5 | `cref` | MOS cap | refh, vss | ~2 pF nfet gate cap (7.5 fF/um2, ~270 um2) |
| 6 | `vcm_gen` | poly divider + decap | vdd, vss -> vcm | 2 x 50 kOhm xhigh_po, 1 pF MOS decap |
| 7 | `comparator` | StrongARM + SR latch | inp=refh, inn=top, clk -> out | NMOS input W=4 L=0.5 |
| 8 | `phase_gen` | gates | sample, cmp_clk -> ts/ts_n, sb/sb_n, clk_c | sb = sample delayed ~3 ns (top opens first) |
| 9 | `tt_um_cursedrock17_adc` | top | TT template pins | ties unused outputs, wires the above |

### 1. sar_digital

`src/digital/sar_logic.v` already passes the cocotb tests in `test/`. The
only change is `SAMPLE_CYCLES = 4`. The wrapper `sar_digital` maps the TT
pins: `uo_out = result`, `uio_out[0] = busy`, `uio_out[1] = done`,
`uio_oe = 8'b0000_0011`, the rest tied low. It is hardened as a macro (the
TT analog flow takes GDS as is) and placed along the top edge, next to the
digital pins.

Timing per bit (from the RTL): the DAC changes on the clock where the
previous decision is read, the comparator is strobed one clock later, and
it is read one clock after that. That gives 100 ns of DAC settling and
100 ns of comparator evaluation at 10 MHz.

### 2. cdac_array

| Unit WxL | Cu | sigma_u | Ctot | Area (tile %) | DNL 99.7 % | INL 99.7 % | P(DNL<0.5) |
|---|---|---|---|---|---|---|---|
| 2.0 | 9.3 fF | 1.40 % | 2.4 pF | 11.8 % | 0.67 | 0.39 | 97.7 % |
| 2.5 | 14.1 fF | 1.12 % | 3.6 pF | 15.3 % | 0.53 | 0.30 | 99.4 % |
| **3.0** | **20.0 fF** | **0.93 %** | **5.1 pF** | **19.2 %** | **0.47** | **0.27** | **99.85 %** |
| 3.5 | 26.8 fF | 0.80 % | 6.9 pF | 23.6 % | 0.38 | 0.24 | 100 % |

3.0 um is the smallest unit that keeps DNL below 0.5 LSB at 99.7 %. kT/C
is 28 uV, far below the 7 mV LSB, so matching sets the size, not noise.
The mismatch model is the PDK's (`2.8 % / sqrt(W*L)`, global sigma 2.8 %
of value), which is probably pessimistic. If area runs short, 2.5 um still
has no missing codes in 2000 runs.

MIM is `sky130_fd_pr__cap_mim_m3_1` (capm between met3 and met4). The
**top plate (met4 side) is the comparator node**; it is farther from the
substrate than met3. Bottom plates run in met3/met2 to the slices. Metal 5
is left alone (power grid).

### 3. cdac_slice

One slice per bit group (b7..b0) and one for the dummy (data tied 0), all
the same size so the layout is 9 copies of one cell.

```
 bp = sb ? VIN : (d ? VREF : GND)
   VIN TG    : n gate = sb, p gate = sb_n          (W 4 / 8)
   VREF PMOS : gate = NAND(d, sb_n)                (W 2)
   GND NMOS  : gate = NOR(d, sb)                   (W 1)
```

Worst slice is b7 (2.56 pF): TG rmax 8.5 kOhm at ss (device sweep §1), so
tracking tau, including the 500 Ohm TT pin and the top switch, is about
34 ns. 0.5 LSB needs 6.24 tau = 215 ns, inside the 400 ns window. Bit-cycle
DAC settling is a 3.5 ns tau (VREF 1.8 V) or 12 ns (VREF 1.2 V) against a
100 ns step.

### 4. top_switch / 5. cref / 6. vcm_gen

- The top TG carries all of Ctot, so it is the widest (8/16 um: under 2 kOhm
  at 0.9 V, ss). The refh TG is smaller, scaled to Cref.
- Charge injection from both switches is constant (both at VCM), so it is
  a fixed offset.
- `cref` is about 2 pF of nfet gate cap. A MOS cap is fine here: refh just
  holds a voltage near 0.9 V, well above Vth, so the nonlinearity doesn't
  matter. Making it comparable to Ctot keeps comparator kickback on both
  inputs about the same.
- `vcm_gen` is a VDPWR/2 divider: 2 x 50 kOhm (about 18 uA) with a 1 pF
  decap. Its noise and droop at the sampling instant cancel (scheme item 4).

### 7. comparator

StrongARM latch with an NMOS input pair, followed by a NAND SR latch that
holds the decision while the StrongARM resets. Budget:

- Noise below LSB/4 = 1.76 mV rms.
- Offset below about 4 LSB (28 mV) at 3 sigma. This only shifts codes.
- Decision well inside 100 ns at 0.1 LSB overdrive, ss.
- Kickback lands on `top` (5.1 pF) and `refh` (~2 pF) and settles out
  before the next decision.

Sign-off uses the `tt_mm` corner on `libs.tech/ngspice` (design-notes
cautions 4 and 5).

### 8. phase_gen

- `ts`/`ts_n` (top and refh switches) follow `sample` with a short delay.
- `sb`/`sb_n` (slice VIN switches) follow `sample` with about 3 ns more on
  the falling edge, so the top plate is already floating when the bottom
  plates leave VIN. That is bottom-plate sampling.
- `clk_c` is the buffered `cmp_clk`.

The delay is an inverter chain with long-L devices and needs no bias.

## Floorplan (161 x 225.76 um, origin bottom left)

```
 y=225 +----------------------------------------------------------+  <- digital pins (x 20..150)
       | sar_digital macro (hardened)          ~140 x 40 um       |
 y=180 +----------------------------------------------------------+
       |        |                                      |          |
       | power  |   cdac_array 16x16 + dummy ring      | cdac_    |
       | straps |   ~83 x 83 um, top plate in met4     | slice x9 |
       |        |                                      | (column) |
 y=85  +--------+--------------------------------------+----------+
       | vcm_gen  cref   top_switch   comparator   phase_gen      |
       |                                                          |
 y=0   +----------------------------------------------- ua[1] ua[0]
                                                    x=133  x=152
```

The analog inputs come in at the bottom right (ua[0] VIN at x=152,
ua[1] VREF at x=133). The comparator, which sees the highest-impedance
nodes, sits between the array and the pins, away from the digital macro.

## Verification plan per block

| Block | Testbench | Pass criteria |
|---|---|---|
| sar_logic | `test/` cocotb | all 256 codes, continuous mode, reset mid conversion |
| comparator | `sim/comparator` | correct decision at +/-1 mV, delay < 10 ns at ss; offset sigma on tt_mm |
| cdac_slice + array | `sim/cdac` | bottom plate settles within 0.5 LSB in 100 ns at ss/sf; DAC levels match code |
| tracking | `sim/sample_hold` | top-plate residue within 0.5 LSB after 4 clocks for a full-scale step, ss |
| whole ADC | `sim/sar_top` | transistor-level with gate-level SAR logic (sky130_fd_sc_hd): codes for a ramp within +/-1 LSB of ideal at tt, ss, ff |

## Risks and open items

1. **Timeline.** The shuttle closes Nov 30, 2026, 3 PM ET. Layout and LVS
   for all nine blocks is the long pole. The placeholder GDS stays in
   place until a real layout passes precheck.
2. **MIM matching data.** The PDK model is the only source used. Measured
   sky130 MIM matching may be better; if so, a 2.5 um unit saves 1,400 um2.
3. **VREF pin.** The 500 Ohm TT analog path plus board loading is in the
   reference path. The bit-cycle budget above includes it. An on-chip VREF
   decap isn't in the plan.
4. **Self-timed SAR (Wulff).** Not used. The clocked loop has a 100 ns
   decision window and costs nothing at 476 kS/s.
