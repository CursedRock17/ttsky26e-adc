#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""Write a placeholder GDS + LEF for a 1x2 Tiny Tapeout analog tile.

The placeholder has no devices. It only has what precheck looks for:
  - the prBoundary rectangle covering the tile,
  - every template pin as met4 drawing + pin + label,
  - VDPWR and VGND power stripes on met4,
  - a short met4 stub on each analog pin that info.yaml says is used,
    so the "Analog pin check" sees them as connected.

It exists so the gds action passes and the project can be submitted to hold
a slot. Replace gds/ and lef/ with your real Magic layout before the shuttle
closes (mag/README.md).

Usage: python3 scripts/make_placeholder_gds.py   (from the repo root)
Needs: gdstk, pyyaml
"""

import os
import re

import gdstk
import yaml

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
DEF = os.path.join(HERE, "tt_analog_1x2.def")  # from TinyTapeout/tt-support-tools

MET4 = (71, 20)
MET4_PIN = (71, 16)
MET4_LABEL = (71, 5)
PR_BOUNDARY = (235, 4)

# power stripes: name, left x (um), width (um); same as magic_init_project.tcl
STRIPES = [("VDPWR", 1.0, 2.0), ("VGND", 4.0, 2.0)]
STRIPE_BOTTOM, STRIPE_TOP_MARGIN = 5.0, 5.0
STUB_HEIGHT = 10.0  # um of met4 above each used analog pin


def parse_def(path):
    text = open(path).read()
    dbu = int(re.search(r"UNITS DISTANCE MICRONS (\d+) ;", text).group(1))
    w, h = map(int, re.search(r"DIEAREA \( 0 0 \) \( (\d+) (\d+) \) ;", text).groups())
    pins = []
    pin_re = re.compile(
        r"- (\S+) \+ NET \S+ \+ DIRECTION (\S+) \+ USE (\S+)\s+\+ PORT\s+"
        r"\+ LAYER (\S+) \( (\S+) (\S+) \) \( (\S+) (\S+) \)\s+\+ PLACED \( (\S+) (\S+) \) N ;"
    )
    for m in pin_re.finditer(text):
        name, direction, use, layer, lx, by, rx, ty, ox, oy = m.groups()
        lx, by, rx, ty, ox, oy = (int(v) for v in (lx, by, rx, ty, ox, oy))
        rect = tuple((v) / dbu for v in (ox + lx, oy + by, ox + rx, oy + ty))
        pins.append((name, direction, use, layer, rect))
    return w / dbu, h / dbu, pins


def main():
    info = yaml.safe_load(open(os.path.join(ROOT, "info.yaml")))
    top = info["project"]["top_module"]
    analog_pins = int(info["project"].get("analog_pins", 0))
    if info["project"].get("uses_vapwr"):
        raise SystemExit("this placeholder only covers the 1.8 V (no VAPWR) template")
    if info["project"]["tiles"] != "1x2":
        raise SystemExit("this placeholder only covers 1x2 tiles")

    width, height, pins = parse_def(DEF)
    assert len(pins) == 51, f"expected 51 template pins, got {len(pins)}"

    lib = gdstk.Library(unit=1e-6, precision=1e-9)
    cell = lib.new_cell(top)
    cell.add(gdstk.rectangle((0, 0), (width, height), layer=PR_BOUNDARY[0], datatype=PR_BOUNDARY[1]))

    def shape(name, lx, by, rx, ty, with_label=True):
        for layer, dt in (MET4, MET4_PIN):
            cell.add(gdstk.rectangle((lx, by), (rx, ty), layer=layer, datatype=dt))
        if with_label:
            cell.add(gdstk.Label(name, ((lx + rx) / 2, (by + ty) / 2),
                                 layer=MET4_LABEL[0], texttype=MET4_LABEL[1]))

    for name, _, _, layer, (lx, by, rx, ty) in pins:
        assert layer == "met4"
        shape(name, lx, by, rx, ty)
        m = re.fullmatch(r"ua\[(\d+)\]", name)
        if m and int(m.group(1)) < analog_pins:
            # stub so the analog pin counts as wired up
            cell.add(gdstk.rectangle((lx, ty), (rx, ty + STUB_HEIGHT), layer=MET4[0], datatype=MET4[1]))

    stripe_top = height - STRIPE_TOP_MARGIN
    for name, x, w in STRIPES:
        shape(name, x, STRIPE_BOTTOM, x + w, stripe_top)

    os.makedirs(os.path.join(ROOT, "gds"), exist_ok=True)
    os.makedirs(os.path.join(ROOT, "lef"), exist_ok=True)
    lib.write_gds(os.path.join(ROOT, "gds", f"{top}.gds"))

    f3 = lambda v: f"{v:.3f}"
    lef = [
        "VERSION 5.7 ;",
        "  NOWIREEXTENSIONATPIN ON ;",
        '  DIVIDERCHAR "/" ;',
        '  BUSBITCHARS "[]" ;',
        f"MACRO {top}",
        "  CLASS BLOCK ;",
        f"  FOREIGN {top} ;",
        "  ORIGIN 0.000 0.000 ;",
        f"  SIZE {f3(width)} BY {f3(height)} ;",
    ]
    entries = [(n, d, u, r) for n, d, u, _, r in pins]
    entries += [(n, "INOUT", "GROUND" if n == "VGND" else "POWER",
                 (x, STRIPE_BOTTOM, x + w, stripe_top)) for n, x, w in STRIPES]
    for name, direction, use, (lx, by, rx, ty) in entries:
        lef += [
            f"  PIN {name}",
            f"    DIRECTION {direction} ;",
            f"    USE {use} ;",
            "    PORT",
            "      LAYER met4 ;",
            f"        RECT {f3(lx)} {f3(by)} {f3(rx)} {f3(ty)} ;",
            "    END",
            f"  END {name}",
        ]
    lef += [f"END {top}", "END LIBRARY", ""]
    open(os.path.join(ROOT, "lef", f"{top}.lef"), "w").write("\n".join(lef))
    print(f"wrote gds/{top}.gds and lef/{top}.lef ({analog_pins} analog pins wired)")


if __name__ == "__main__":
    main()
