![](../../workflows/gds/badge.svg) ![](../../workflows/docs/badge.svg)

# 8-bit SAR ADC (Tiny Tapeout TTSKY26e, sky130)

![](../../workflows/test/badge.svg)

- [Project documentation](docs/info.md)
- [Block architecture and research sweep](docs/architecture.md)
- [Design notes and tapeout cautions](docs/design-notes.md)

## Layout of this repo

| Path | What |
|---|---|
| `info.yaml` | Tiny Tapeout project info: 1x2 analog tile, 2 analog pins (VIN, VREF), pinout |
| `src/tt_um_cursedrock17_adc.v` | Top-level port list |
| `src/digital/sar_logic.v` | SAR control logic |
| `test/` | cocotb tests for the SAR logic (`make -C test`) |
| `xschem/<block>/` | Schematics: comparator, cdac, sample_hold, sar_top |
| `sim/<block>/` | ngspice testbenches, run with `sim/run.sh <block> <corner>...` |
| `sim/sweeps/` | Research sweep behind the architecture (device + Monte-Carlo CDAC); results in `sim/sweeps/results/` |
| `mag/` | Magic layout |
| `gds/`, `lef/` | **Placeholder** layout (no devices) so the precheck passes; see `mag/README.md` |
| `scripts/make_placeholder_gds.py` | Regenerates the placeholder from the 1x2 template DEF |

## What is Tiny Tapeout?

Tiny Tapeout is an educational project that aims to make it easier and cheaper than ever to get your digital designs manufactured on a real chip.

To learn more and get started, visit https://tinytapeout.com.

## Analog projects

For specifications and instructions, see the [analog specs page](https://tinytapeout.com/specs/analog/).

## Enable GitHub actions to build the results page

- [Enabling GitHub Pages](https://tinytapeout.com/faq/#my-github-action-is-failing-on-the-pages-part)

## Resources

- [FAQ](https://tinytapeout.com/faq/)
- [Digital design lessons](https://tinytapeout.com/digital_design/)
- [Learn how semiconductors work](https://tinytapeout.com/siliwiz/)
- [Join the community](https://tinytapeout.com/discord)

## What next?

- [Submit your design to the next shuttle](https://app.tinytapeout.com/).
- Edit [this README](README.md) and explain your design, how it works, and how to test it.
- Share your project on your social network of choice:
  - LinkedIn [#tinytapeout](https://www.linkedin.com/search/results/content/?keywords=%23tinytapeout) [@TinyTapeout](https://www.linkedin.com/company/100708654/)
  - Mastodon [#tinytapeout](https://chaos.social/tags/tinytapeout) [@matthewvenn](https://chaos.social/@matthewvenn)
  - X (formerly Twitter) [#tinytapeout](https://twitter.com/hashtag/tinytapeout) [@tinytapeout](https://twitter.com/tinytapeout)
  - Bluesky [@tinytapeout.com](https://bsky.app/profile/tinytapeout.com)
