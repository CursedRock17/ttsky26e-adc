# SPDX-License-Identifier: Apache-2.0
"""Tiny ngspice runner for the research sweeps.

run(deck, corner) writes the deck with the corner .lib line in front, runs
ngspice in batch mode and returns {name: value} for every `.meas` result and
`print` of a scalar, plus the raw log.
"""

import os
import re
import subprocess
import tempfile

PDK_ROOT = os.environ.get("PDK_ROOT", "/foss/pdks")
PDK = os.environ.get("PDK", "sky130A")
MODEL_TREE = os.environ.get("MODEL_TREE", "ngspice")
LIB = f"{PDK_ROOT}/{PDK}/libs.tech/{MODEL_TREE}/sky130.lib.spice"
HD_SPICE = f"{PDK_ROOT}/{PDK}/libs.ref/sky130_fd_sc_hd/spice/sky130_fd_sc_hd.spice"

_MEAS = re.compile(r"^\s*([a-z_][a-z0-9_]*)\s*=\s*([-+0-9.eE]+)", re.I | re.M)


def run(deck, corner="tt", timeout=900, keep=None):
    text = f"* sweep\n.lib {LIB} {corner}\n" + deck
    with tempfile.TemporaryDirectory() as d:
        path = os.path.join(d, "deck.spice")
        open(path, "w").write(text)
        p = subprocess.run(["ngspice", "-b", path], capture_output=True, text=True,
                           timeout=timeout, cwd=d)
        log = p.stdout + p.stderr
        if keep:
            open(keep, "w").write(text + "\n\n**** LOG\n" + log)
    vals = {}
    for m in _MEAS.finditer(log):
        try:
            vals[m.group(1).lower()] = float(m.group(2))
        except ValueError:
            pass
    return vals, log
