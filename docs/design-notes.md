# Design notes and tapeout cautions

Collected from research on the TTSKY26e analog shuttle and the sky130 model
trees (Nov 25-26, 2026). Check each against the current Tiny Tapeout docs and
your PDK version before you rely on it.

## Shuttle facts

- **Shuttle:** TTSKY26e, sky130A. Closes Mon Nov 30, 2026, 3 PM ET (20:00 UTC).
- **Slot:** an analog slot is 1x2 tiles. There are a limited number per
  shuttle; availability is on the shuttle status page.
- **Updating:** pushing to the repo is not enough. Re-run the GDS action and
  make a new submission in the Tiny Tapeout app with the latest version.
- **GDS action:** a project can't be submitted while its GDS action is failing.
- **Pins:** use ua pins in order from ua[0]; only ua[0..5] exist. Unused
  uo_out, uio_out and uio_oe must be tied to VGND (or conb cells).
- **Analog path:** under 500 ohm, under 5 pF, 4 mA max per pin. Metal 5 is
  reserved for the power grid.

## Cautions for this SAR

1. **Reset after every select.** The power gate discharges the tile rail when
   the project is deselected, so every select is a cold start. The SDK resets
   a design only on its first load since boot. The SAR needs a power-on reset
   or a safe idle state, or the host resets it after each select.
   `test/test_sar.py::test_reset_mid_conversion` covers reset at any point.
2. **Keep every ua pin between 0 V and 1.8 V.** PMOS switches with their
   nwell on the gated rail connect to the ua pins. Above 1.8 V, or driven
   during the select ramp, they can forward-bias. A deselected tile can't be
   back-powered.
3. **Run the RC corners, not only ss and ff.** Plain ss and ff keep resistor
   and MIM cap values nominal. Check RC-timed paths at ss_hh, ss_ll, ff_hh and
   ff_ll. `sim/run.sh` lists the corner sections your PDK defines if a name
   does not match.
4. **Comparator Monte Carlo on the tt_mm models.** xschem's default sky130
   tree (`libs.tech/combined`) understates mismatch: an nfet 5/0.5 pair gives
   sigma Vos about 3.4 mV there against 4.5 to 5.7 mV on `libs.tech/ngspice`
   tt_mm. pfet pairs in weak inversion roughly double it. Use
   `MODEL_TREE=ngspice sim/run.sh comparator tt_mm`.
5. **Run the latch and pfet switches at ss and sf on `libs.tech/ngspice`.**
   In the default tree three pfet corner knobs are commented out, so pfet
   Idsat drops only 7.7% (ss) and 12.4% (sf) against 19.3% and 21.1% on
   `libs.tech/ngspice`. In sky130, sf is the P-slow corner.
6. **Pin loading.** The demo board may put TVS diodes or 10 Mohm pulldowns on
   the analog pins. Don't hang a reference or bias node straight on a ua pin.
7. **Dielectric absorption.** Budget about 0.2 to 0.4 LSB in the S/H. It
   grows with the hold-to-sample ratio.
8. **CDAC extraction.** If you extract the CDAC hierarchically, check that no
   caps are dropped; prefer Magic 8.3.707 or newer.
9. **Clock.** Jitter won't limit an 8-bit SAR. The demo board firmware hits
   1, 2, 5, 10, 16, 25 and 50 MHz exactly; other frequencies are off by a
   few hundred ppm. Allow about 0.5 ns of duty error.

## Digital logic in an analog project

The analog flow takes your GDS as is: the Tiny Tapeout action does not harden
Verilog for you. `src/project.v` only declares the ports. The SAR logic in
`src/digital/sar_logic.v` has to end up inside your layout, for example by
hardening it as a small macro with LibreLane/OpenLane and placing it in Magic,
or by placing sky130 standard cells by hand. The cocotb tests in `test/` check
the logic before you do that.

## Architecture

The block architecture, with the numbers behind each choice, is in
[architecture.md](architecture.md). In short: bottom-plate sampling onto a
16x16 array of 3x3 um MIM units (5.1 pF), top plate held at VCM, a
pseudo-differential held reference so VCM noise cancels, and an NMOS
StrongARM comparator at a fixed 0.9 V common mode. It is clocked, 21 clocks
per conversion (476 kS/s at 10 MHz).

It started from Carsten Wulff's SAR (bootstrapped top-plate sampling,
self-timed). The research sweep moved away from that for a single-ended
input: with top-plate sampling the comparator common mode follows VIN, and
the bootstrap circuit puts a node above VDD next to the ua pins
(caution 2). See architecture.md, "Conversion scheme".
