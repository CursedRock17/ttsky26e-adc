# xschem

One folder per block. Keep the schematic, its symbol and the exported
netlist together, so the testbenches in `sim/` can include them:

| Block | Schematic | Symbol | Netlist used by sim/ |
|---|---|---|---|
| Comparator (StrongARM latch, NMOS input) | `comparator/comparator.sch` | `comparator/comparator.sym` | `comparator/comparator.spice` |
| CDAC (8-bit binary-weighted, bottom-plate switched) | `cdac/cdac.sch` | `cdac/cdac.sym` | `cdac/cdac.spice` |
| Sample-and-hold (bootstrapped switch) | `sample_hold/sample_hold.sch` | `sample_hold/sample_hold.sym` | `sample_hold/sample_hold.spice` |
| Top level (all blocks + SAR logic) | `sar_top/sar_top.sch` | | `sar_top/sar_top.spice` |

Export each block as a subcircuit (Netlist > "Set top level is a subcircuit")
so `sim/<block>/tb_<block>.spice` can instantiate it.

Model tree: xschem's sky130 setup points at `libs.tech/combined` by default.
For corner and Monte Carlo sign-off use `libs.tech/ngspice` (the `sim/run.sh`
default); see `docs/design-notes.md` for why.
