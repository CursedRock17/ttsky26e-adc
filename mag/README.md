# mag

Magic layout goes here. Keep the hierarchy (do not flatten the top `.mag`).

The `gds` action reads, for top module `tt_um_cursedrock17_adc`:

- `gds/tt_um_cursedrock17_adc.gds`
- `lef/tt_um_cursedrock17_adc.lef` (write it with `lef write -hide -pinonly`)

## Right now: placeholder

`gds/` and `lef/` currently hold a **placeholder** made by
`scripts/make_placeholder_gds.py`: the 1x2 boundary, every template pin,
VDPWR/VGND stripes and a short met4 stub on ua[0] and ua[1]. It has no
devices. It exists so the precheck passes and the project can be submitted
to hold a slot. Re-run the script if you change `analog_pins`.

## Starting the real layout

Tiny Tapeout's starter script `magic_init_project.tcl` (tt-support-tools,
`tech/sky130A/def/analog/`) reads `scripts/tt_analog_1x2.def`, draws the
power stripes and exports GDS/LEF. Set `TOP_LEVEL_CELL` to
`tt_um_cursedrock17_adc`. Metal 5 is reserved for the power grid. Replace the
placeholder files with your own export, then make a new submission in the
Tiny Tapeout app.
