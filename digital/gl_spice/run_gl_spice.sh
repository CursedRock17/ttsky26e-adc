#!/bin/sh
# Regenerate sim/sar_top/sar_logic_gl.spice. Run from the repo root with
# PDK_ROOT set; needs yosys + python3 (e.g. inside ghcr.io/librelane/librelane:3.0.5).
set -e
HD=$PDK_ROOT/sky130A/libs.ref/sky130_fd_sc_hd
LIB=$HD/lib/sky130_fd_sc_hd__tt_025C_1v80.lib
python3 -c "import sys; print(open(sys.argv[1]).read().replace('LIBERTY', sys.argv[2]), end='')" \
    digital/gl_spice/synth_sar_logic.ys "$LIB" > /tmp/synth_sar_logic.ys
yosys -q -l digital/gl_spice/yosys.log -s /tmp/synth_sar_logic.ys
python3 digital/gl_spice/make_sar_logic_spice.py $HD/spice/sky130_fd_sc_hd.spice
