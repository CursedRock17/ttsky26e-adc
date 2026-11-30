#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""Write the pin template DEF for the sar_digital macro (FP_DEF_TEMPLATE).

Top edge: met4 pins 0.30 x 1.00 um at x = (TT tile pin x) - X0, so that with
the macro placed at tile x = X0 and its top edge on the tile top edge, every
macro pin sits exactly under the matching TT pin (read from the tile LEF).
Bottom edge: analog-side pins on met2, on met2 tracks, in the right half.

Usage: python3 digital/make_template_def.py   (from the repo root)
"""
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
TILE_LEF = ROOT / "lef" / "tt_um_cursedrock17_adc.lef"
OUT = ROOT / "digital" / "sar_digital_template.def"

DBU = 1000
X0 = 8.0            # macro x offset in the tile (um)
W, H = 150.0, 40.0  # macro die size (um); keep in sync with config.json DIE_AREA

TOP_PINS = (["clk", "rst_n", "ui_in[0]", "ui_in[1]"]
            + [f"uo_out[{i}]" for i in range(8)]
            + [f"uio_out[{i}]" for i in range(8)]
            + [f"uio_oe[{i}]" for i in range(8)])
DIRS = {"clk": "INPUT", "rst_n": "INPUT", "ui_in[0]": "INPUT", "ui_in[1]": "INPUT",
        "cmp": "INPUT"}

# bottom edge, left to right: met2 track pitch 0.46 um, offset 0.23 um
BOTTOM_PINS = ["sample", "cmp_clk", "cmp"] + [f"dac[{i}]" for i in range(7, -1, -1)]
BOTTOM_X0_TRACK = 163   # 0.23 + 0.46*163 = 75.21 um
BOTTOM_STEP_TRACKS = 10  # 4.60 um


def tile_pins():
    text = TILE_LEF.read_text()
    pins = {}
    for m in re.finditer(r"^\s*PIN (\S+).*?LAYER (\S+) ;\s*RECT ([\d. ]+);", text, re.S | re.M):
        x1, y1, x2, y2 = (float(v) for v in m.group(3).split())
        pins[m.group(1)] = (m.group(2), x1, y1, x2, y2)
    return pins


def main():
    tp = tile_pins()
    hdbu = round(H * DBU)
    lines = []
    for name in TOP_PINS:
        layer, x1, y1, x2, y2 = tp[name]
        assert layer == "met4" and abs((x2 - x1) - 0.30) < 1e-6 and abs(y2 - 225.76) < 1e-6
        cx = round(((x1 + x2) / 2 - X0) * DBU)
        lines.append((name, DIRS.get(name, "OUTPUT"), "met4", (-150, -500, 150, 500),
                      (cx, hdbu - 500)))
    for i, name in enumerate(BOTTOM_PINS):
        cx = 230 + 460 * (BOTTOM_X0_TRACK + i * BOTTOM_STEP_TRACKS)
        lines.append((name, DIRS.get(name, "OUTPUT"), "met2", (-140, -500, 140, 500),
                      (cx, 500)))

    out = [
        "VERSION 5.8 ;",
        'DIVIDERCHAR "/" ;',
        'BUSBITCHARS "[]" ;',
        "DESIGN sar_digital ;",
        f"UNITS DISTANCE MICRONS {DBU} ;",
        f"DIEAREA ( 0 0 ) ( {round(W * DBU)} {hdbu} ) ;",
        f"PINS {len(lines)} ;",
    ]
    for name, d, layer, (a, b, c, e), (x, y) in lines:
        out += [
            f"    - {name} + NET {name} + DIRECTION {d} + USE SIGNAL",
            "      + PORT",
            f"        + LAYER {layer} ( {a} {b} ) ( {c} {e} )",
            f"        + PLACED ( {x} {y} ) N ;",
        ]
    out += ["END PINS", "END DESIGN", ""]
    OUT.write_text("\n".join(out))
    for name, d, layer, (a, b, c, e), (x, y) in lines:
        print(f"{name:12s} {layer} x {(x + a) / DBU:8.3f}..{(x + c) / DBU:8.3f}"
              f"  y {(y + b) / DBU:7.3f}..{(y + e) / DBU:7.3f}")


if __name__ == "__main__":
    main()
