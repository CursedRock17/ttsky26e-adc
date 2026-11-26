<!---

This file is used to generate your project datasheet. Please fill in the information below and delete any unused
sections.

You can also include images in this folder and reference them in the markdown. Each image must be less than
512 kb in size, and the combined size of all images must be less than 1 MB.
-->

## How it works

An 8-bit successive-approximation (SAR) ADC in sky130, in one 1x2 analog slot.

- **Input:** VIN on ua[0], kept between 0 V and 1.8 V.
- **Reference:** VREF on ua[1], kept between 0 V and 1.8 V. TODO: nominal value.
- **Sample-and-hold:** bootstrapped switch samples VIN onto the top plates of
  the capacitor array. TODO: sample capacitance.
- **CDAC:** 8-bit binary-weighted capacitor array, bottom plates switched
  between VREF and VGND. TODO: unit cap, MIM or MOM.
- **Comparator:** StrongARM latch with an NMOS input pair. TODO: offset target.
- **SAR logic:** on-tile digital (`src/digital/sar_logic.v`), MSB first, two
  clocks per bit. The result appears on uo[7:0] when DONE pulses.

One conversion takes 19 clocks (2 sample + 16 bit cycles + 1). At 10 MHz that
is about 526 kS/s. TODO: final clock and sample rate.

## How to test

1. Select the project and pulse rst_n low. The tile is powered off while
   deselected, so it starts cold after every select.
2. Set the clock (TODO: frequency). Use an exact 1, 2, 5, 10, 16, 25 or 50 MHz.
3. Drive VREF on ua[1] and VIN on ua[0], each between 0 V and 1.8 V. Never
   drive an analog pin while the project is deselected.
4. Pulse START (ui[0]) for one conversion, or hold CONT (ui[1]) high to
   convert continuously.
5. BUSY (uio[0]) is high during a conversion. When DONE (uio[1]) pulses, read
   D0-D7 on uo[7:0].

## External hardware

Adjustable voltage sources for VIN and VREF, kept between 0 V and 1.8 V
(for example a buffered DAC on a PMOD).
