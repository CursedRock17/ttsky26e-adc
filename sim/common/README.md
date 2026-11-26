# sim/common

`run.sh` writes `corner.spice` here before each run. It holds the `.lib` line
for the chosen model tree and corner, so every testbench can just do
`.include ../common/corner.spice`. It is regenerated each run and not
committed.
