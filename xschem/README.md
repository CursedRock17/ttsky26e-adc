# xschem

The reference netlists for the analog blocks are hand-written SPICE in
[`netlist/`](../netlist), one subcircuit per block from
[docs/architecture.md](../docs/architecture.md). The testbenches in `sim/`
include those files directly, and layout is LVS'd against them.

Schematics drawn here are for documentation and must match `netlist/`
(same subcircuit name, same pin order):

| Block | Netlist | Pins |
|---|---|---|
| comparator | `netlist/comparator.spice` | inp inn clk out outb vdd vss |
| cdac_slice | `netlist/cdac_slice.spice` | vin vref d sb sb_n bp vdd vss |
| cdac_array | `netlist/cdac_array.spice` | top b7 .. b0 bd |
| top_switch | `netlist/top_switch.spice` | vcm ts ts_n top refh vdd vss |
| cref | `netlist/cref.spice` | refh vss |
| vcm_gen | `netlist/vcm_gen.spice` | vcm vdd vss |
| phase_gen | `netlist/phase_gen.spice` | sample cmp_clk ts ts_n sb sb_n clk_c vdd vss |
| sar_analog | `netlist/sar_analog.spice` | vin vref sample cmp_clk d7 .. d0 cmp top refh vdd vss |

Model tree: xschem's sky130 setup points at `libs.tech/combined` by default.
For corner and Monte Carlo sign-off use `libs.tech/ngspice` (the `sim/run.sh`
default); see `docs/design-notes.md` for why.
