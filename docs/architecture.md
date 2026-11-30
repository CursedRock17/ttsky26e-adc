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
| 3 | `cdac_slice` (x9) | switches + gates | vin, vref, d, sb, sb_n -> bp | VIN TG nfet 5, pfet 8x2 um (single fingers); PMOS to VREF 8/0.15; NMOS to GND 1/1 (slew-limited, open item 1); one size for all 9 slices |
| 4 | `top_switch` | 2 TGs | vcm, ts, ts_n -> top, refh | same TG on both: nfet 7x2, pfet 7x3 um, single fingers (0.9 kOhm at 0.9 V, ss) |
| 5 | `cref` | MOS cap | refh, vss | ~5.3 pF nfet gate cap (704 um2), matched to the top plate |
| 6 | `vcm_gen` | poly divider + decap | vdd, vss -> vcm | 2 x 20 kOhm xhigh_po (45 uA), 1 pF MOS decap |
| 7 | `comparator` | static preamp + StrongARM + SR latch | inp=refh, inn=top, clk -> out | preamp NMOS pair 4/0.5, PMOS diode loads 4/0.5, ~15 uA tail |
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
   VIN TG    : n gate = sb, p gate = sb_n          (nfet 5/0.15, pfet 2 x 8/0.15)
   VREF PMOS : gate = NAND(d, sb_n)                (8/0.15)
   GND NMOS  : gate = NOR(d, sb)                   (1/1, long channel)
```

**Reference-switch ratio (open item 1, fixed).** On the MSB trial b7's
pull-up has to hold b7 at VREF while the pull-downs of all eight other
slices pull the other half of the array down through the top plate (and,
mirrored, the pull-downs have to hold their plates at ground while b7's
pull-up pushes them up). Uniform slices make the first case the hard one:
one pull-up against the sum of eight pull-downs. The fix is a weak,
slew-limited pull-down (1/1: the 64-unit b6 plate swings in ~10-20 ns) and a
4x stronger pull-up (8/0.15). Sweep at sf (top plate minimum on the release,
must stay above -0.2 V): 2/0.15 + 1/0.15 (old) -0.49 V; 8/0.15 + 1/0.15
-0.38 V; 6/0.15 + 0.52/0.15 -0.29 V; 8/0.15 + 0.42/0.15 -0.11 V;
4/0.15 + 0.42/0.5 +0.05 V (but 6 mV unsettled at ss/fs); 8/0.15 + 1/1
+0.06 V and settled at every corner. The mirror case (top_max) is at most
1.89 V (fs).

Layout: `mag/cdac_slice.mag` from `scripts/layout/cdac_slice.tcl`,
33.2 x 6.8 um, nine copies stack at 6.8 um pitch (61.2 um). Devices are
rotated so W runs along x; met3 rails vin, sb, vss, sb_n, vdd, vref run the
full height (x = 3.0-3.6, 7.3-7.95, 8.3-8.9, 13.84-14.44, 15.2-15.8,
27.3-27.9) and connect by abutment; bp is met3 on the left edge
(x 0-0.6, y 1.3-5.6), d is met2 on the right edge (y 0.86-1.14).
DRC 0 (also for 9 stacked copies, flattened, drc(full)); LVS matches
netlist/cdac_slice.spice (mag/lvs/cdac_slice.out).

Worst slice is b7 (2.56 pF): TG rmax 8.5 kOhm at ss (device sweep §1), so
tracking tau, including the 500 Ohm TT pin and the top switch, is about
34 ns. 0.5 LSB needs 6.24 tau = 215 ns, inside the 400 ns window. Bit-cycle
DAC settling is a 3.5 ns tau (VREF 1.8 V) or 12 ns (VREF 1.2 V) against a
100 ns step.

### 4. top_switch / 5. cref / 6. vcm_gen

- Top and refh switches are the same TG (nfet 7 um x 2, pfet 7 um x 3,
  single fingers: 0.9 kOhm at 0.9 V, ss), and cref matches the top plate,
  so both nodes follow VCM with the same ~5 ns time constant while VCM is
  still recovering at the end of the window.
- **Single fingers matter.** At L = 0.15, narrow fingers land in weaker
  sky130 model bins. The first cut (nfet 6/nf=2, pfet 16/nf=4) measured
  15.8 kOhm at 0.9 V ss against 0.9 kOhm for this one
  (`sim/sweeps/results/switch_fingers.txt`). It left the top plate 17 mV
  behind VCM at the end of sampling. nfet W/nf = 4 at L = 0.15 also hits a
  bin with negative Pclm, which ngspice treats as fatal.
- Charge injection from both switches is constant (both at VCM), so it is
  a fixed offset.
- `cref` is about 5.3 pF of nfet gate cap (704 um2), the same as the top
  plate. A MOS cap is fine here: refh just holds a voltage near 0.9 V, well
  above Vth, so the nonlinearity doesn't matter. The first cut was 2 pF; with
  unequal caps the comparator kickback was differential.
- `vcm_gen` is a VDPWR/2 divider: 2 x 20 kOhm (45 uA) with a 1 pF decap.
  Its noise and droop at the sampling instant cancel (scheme item 4), but
  **its level still has to recover inside the sample window.** A
  full-scale VIN step pulls `Ctot * dVIN` (about 9 pC) through the top
  switch into VCM. The first cut (2 x 50 kOhm) recovered with
  tau = 50 kOhm x 6.1 pF = 300 ns and was still at 0.52 V when sampling
  ended (sim/sar_analog). That is harmless to the difference, but it moves
  the comparator common mode, and on the MSB trial it pushes the top plate
  below ground (forward-biased junctions). 2 x 20 kOhm gives tau = 61 ns,
  6.5 tau in the 400 ns window. The research sweep missed this; it only
  budgeted the switch time constants.

### 7. comparator

A static preamp (NMOS pair, PMOS diode loads, ~15 uA tail from a poly
resistor bias) drives a StrongARM latch, followed by a NOR SR latch that
holds the decision while the StrongARM resets.

**Why the preamp (found in the rollout).** Without it the StrongARM kicks
straight into `top` and `refh`. At the decision instant (first ~0.3 ns) the
top plate is not a 5 pF cap to ground. It is the array in series with
bottom plates that hang on kOhm switches and the 500 Ohm VREF pin, while
`refh` is a MOS cap to ground. The kick was 9 mV on top against 1 mV on
refh and flipped a 3.6 mV decision, even with matched caps. The preamp
gives the latch two identical low-impedance nodes to kick, so the kick is
common mode. It costs ~30 uA of static current.

Budget:

- Noise below LSB/4 = 1.76 mV rms.
- Offset below about 4 LSB (28 mV) at 3 sigma. This only shifts codes.
- Decision well inside 100 ns at 0.5 mV, ss.

Sign-off uses the `tt_mm` corner on `libs.tech/ngspice` (design-notes
cautions 4 and 5).

### 8. phase_gen

- `ts`/`ts_n` (top and refh switches) follow `sample` with a short delay.
- `sb`/`sb_n` (slice VIN switches) follow `sample` with 18-28 ns (ff..ss)
  more on the falling edge, so the top plate is already floating, and the
  bottom plates have settled from the top switch's charge-injection kick,
  when they leave VIN. That is bottom-plate sampling.
- `clk_c` is the buffered `cmp_clk`.

The delay is a starved pull-up (pfet L=4) charging a MOS cap, squared up by
an inverter, ORed with `sample`; it needs no bias. The bit-cycle budget
keeps 72 ns of the first 100 ns window for DAC settling.

## Floorplan (161 x 225.76 um, origin bottom left)

```
 y=225.76 +--------------------------------------------------------+  <- digital pins (x 30..152)
          |   | sar_digital macro 150 x 40 um at x=8 (hardened,    |
          |   | pins under the TT pins, met1-met4, no met5)        |
 y=185.76 +---+----------------------------------------------------+  macro analog pins (met2, y=185.76):
          |   |                                       |            |  sample 83.1, cmp_clk 87.7, cmp 92.3,
          | p |   cdac_array 16x16 + dummy ring       | cdac_slice |  dac[7..0] 96.9 .. 129.1 (4.6 pitch)
          | w |   ~83 x 83 um, top plate in met4      |  x9        |
          | r |                                       | (column)   |
 y=95     +---+---------------------------------------+------------+
          |  vcm_gen  cref (5.3 pF, ~27x27)  top_switch            |
          |  comparator (preamp + StrongARM)   phase_gen           |
 y=0      +---------------------------------------- ua[1] -- ua[0]-+
                                                   x=133    x=152
```

- The macro's top-edge pins sit exactly at the TT pin x positions minus 8.0
  (`digital/sar_digital_template.def`). Its power straps are met4 (VPWR
  at macro x 19.7/69.7/119.7, VGND at 23.0/73.0/123.0, 1.6 um wide) and
  connect to the tile VDPWR/VGND.
- The analog inputs come in at the bottom right (ua[0] VIN at x=152,
  ua[1] VREF at x=133). The comparator, which sees the highest-impedance
  nodes, sits between the array and the pins, away from the macro.

## Verification plan per block

| Block | Testbench | Pass criteria |
|---|---|---|
| sar_logic | `test/` cocotb | all 256 codes, continuous mode, reset mid conversion |
| comparator | `sim/comparator` | correct decision at +/-1 mV, delay < 10 ns at ss; offset sigma on tt_mm |
| cdac_slice + array | `sim/cdac` | bottom plate settles within 0.5 LSB in 100 ns at ss/sf; DAC levels match code |
| tracking | `sim/sample_hold` | top-plate residue within 0.5 LSB after 4 clocks for a full-scale step, ss |
| whole ADC | `sim/sar_top` | transistor-level with gate-level SAR logic (sky130_fd_sc_hd): codes for a ramp within +/-1 LSB of ideal at tt, ss, ff |

## Rollout status (Nov 30, 2026)

Every block in the table above exists as a netlist in `netlist/` (analog)
or RTL + hardened macro (digital), and every row of the verification plan
has a bench that runs. Results on sky130A `libs.tech/ngspice`:

| Bench | Result |
|---|---|
| `test/` cocotb (sar_logic, sar_digital) | 6/6 pass |
| `digital/` LibreLane | 150 x 40 um macro: DRC 0 (Magic, KLayout), LVS clean, antenna 0, setup slack +75.8 ns at 10 MHz |
| comparator, tt/ss/ff/sf/fs | right decision at +/-0.5 mV; delay 0.9 ns (ff) to 4.7 ns (ss) |
| comparator offset, tt_mm, 40 runs | sigma 7.4 mV, 3 sigma 22 mV (target < 28 mV) |
| sar_analog, tt/ss/ff/sf/fs | pass at all five: threshold errors +0.50 to +0.55 mV at VIN = 0.05 V and -0.70 to -1.00 mV at 1.75 V (1.3-1.5 mV apart, limit 3.5), LSB step 7.030-7.032 mV (ideal 7.031), MSB step settled to 1.1 mV in 30 ns rising and 0.38 mV in 70 ns falling (worst ss/fs), top plate 0.065 to 1.89 V through the full-scale steps (limits -0.2 / 2.1 V). Was a fail at sf (-13.4 mV, top plate -0.50 V) before the open item 1 fix |
| sar_top closed loop, tt (transistor level + gate-level SAR, 10 conversions incl. both ends and the major carries) | pass: 9 exact, 1 off by one (254.5 LSB -> 253). Run with the 4-gate release delay; re-runs at tt and ss with the current phase_gen were in progress at commit time |

### What the rollout changed in the architecture

The research sweep budgeted switch time constants and cap matching. The
transistor-level benches found six things it missed. All six are fixed in
the netlists and described in the block sections above; the sixth is the
MSB-trial undershoot (open item 1).

1. VCM recovery after a full-scale step (vcm_gen: 2 x 100 kOhm -> 2 x 20 kOhm).
2. Fingered switches are much weaker at mid-rail (top_switch, cdac_slice:
   single fingers with m=).
3. `refh` must match the top plate in cap and switch (cref 2 pF -> 5.3 pF).
4. StrongARM kickback is differential because the top plate's impedance at
   the decision instant is not a cap to ground (comparator: static preamp).
5. `MF=` on the sky130 MIM model does not multiply the capacitance (`m=` does).
6. Fast pull-downs against a weak MSB pull-up let the top plate dip below
   ground on the MSB trial when VIN is near VREF (cdac_slice: pull-down
   1/0.15 -> 1/1 slew-limited, pull-up 2/0.15 -> 8/0.15; open item 1).

## Risks and open items

1. **MSB-trial undershoot of the top plate (VIN near VREF). Fixed** in
   `cdac_slice` (block 3): pull-down 1/0.15 -> 1/1 (slew-limited), pull-up
   2/0.15 -> 8/0.15, all nine slices still identical, port list unchanged.
   sim/sar_analog now checks the top plate (top_min > -0.2 V on the sample-B
   release, top_max < 2.1 V after the 00 -> 80 step) and the falling MSB
   settling (msb_fall, 70 ns). sf: top_min -0.49 -> +0.065 V, eb_mv
   -13.4 -> -0.73 mV; passes at tt/ss/ff/sf/fs. The original analysis:
   With VCM = VREF/2 the top plate's static range is exactly 0 to 1.8 V,
   and the MSB trial of VIN = VREF puts it at 0 V. On release from
   sampling, b7's pull-up and the pull-downs of the other half are joined
   through the series combination of the two halves of the array, so b7
   drops at once to about VREF * Rn / (Rp + Rn). Rp is b7's PMOS (2 um,
   ~2.3 kOhm at sf); Rn is the eight NMOS pull-downs in parallel, ~70 Ohm.
   At sf with VIN = 1.75 V, b7 sagged to 0.35 V and the top plate to
   -0.50 V. The top switch's n+ drain to substrate then conducts, and the
   top plate gains ~64 fC: a 13 mV (1.9 LSB) threshold error. The other
   corners pass, but they have the same dip with less margin.
   Ruled out on the way: switch leakage (< 5 pA), the comparator input
   (bisected), charge-injection split (same at sf and tt), and a later
   pull-down enable (tried, no effect, reverted).
   Fix options considered ((a) was taken, with one pull-up size for all
   slices instead of binary-scaled drivers):
   (a) slew-limit the pull-downs (long-L NMOS, ~20 ns full swing) and make
   the MSB pull-up much stronger than the rest (binary-scaled drivers,
   Rp(b7) under ~0.1 x Rn); re-check DAC settling in the 100 ns window;
   (b) restrict VIN to below about 0.9 x VREF (datasheet change only);
   (c) a switching scheme with a narrower top-plate range (VCM-based /
   merged-capacitor switching): a bigger change to the slices.
2. **Timeline.** The shuttle closes Nov 30, 2026, 3 PM ET. Layout and LVS
   for all nine blocks is the long pole. The placeholder GDS stays in
   place until a real layout passes precheck.
3. **MIM matching data.** The PDK model is the only source used. Measured
   sky130 MIM matching may be better; if so, a 2.5 um unit saves 1,400 um2.
4. **VREF pin.** The 500 Ohm TT analog path plus board loading is in the
   reference path. The bit-cycle budget above includes it. An on-chip VREF
   decap isn't in the plan.
5. **Power.** Static current: VCM divider 45 uA + comparator ~30 uA, about
   135 uW from VDPWR.
6. **Self-timed SAR (Wulff).** Not used. The clocked loop has a 100 ns
   decision window and costs nothing at 476 kS/s.
