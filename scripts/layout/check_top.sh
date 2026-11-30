#!/bin/sh
# Run Tiny Tapeout precheck on build/tt_um_cursedrock17_adc.gds inside the
# librelane docker image (klayout + magic). Needs:
#   TT_TOOLS = checkout of github.com/TinyTapeout/tt-support-tools (main)
#   PYDEPS   = dir with cp313 manylinux gdstk + pyyaml + numpy unpacked
#              (pip3 download --only-binary=:all: --python-version 3.13
#               --platform manylinux_2_28_x86_64 gdstk pyyaml numpy; unzip)
# Usage: TT_TOOLS=... PYDEPS=... scripts/layout/check_top.sh
set -e
R=$(cd "$(dirname "$0")/../.." && pwd)
PDK_ROOT=${PDK_ROOT:-/home/cursedrock17/.ciel}
cp "$R/src/tt_um_cursedrock17_adc.v" "$R/build/tt_um_cursedrock17_adc.v"   # gds action does the same
NIXLIB=/nix/store/xm08aqdd7pxcdhm0ak6aqb1v7hw5q6ri-gcc-14.3.0-lib/lib:/nix/store/l7xwm1f6f3zj2x8jwdbi8gdyfbx07sh7-zlib-1.3.1/lib
docker run --rm -u "$(id -u):$(id -g)" -e HOME=/tmp -e PDK_ROOT="$PDK_ROOT" \
  -e LD_LIBRARY_PATH=$NIXLIB -e PYTHONPATH="$PYDEPS" \
  -v "$R:$R" -v "$PDK_ROOT:$PDK_ROOT" -v "$TT_TOOLS:$TT_TOOLS" -v "$PYDEPS:$PYDEPS" \
  -w "$TT_TOOLS/precheck" ghcr.io/librelane/librelane:3.0.5 \
  python3 precheck.py --gds "$R/build/tt_um_cursedrock17_adc.gds" || true
cp "$TT_TOOLS/precheck/reports/results.md" "$R/build/precheck_results.md"
cat "$R/build/precheck_results.md"
