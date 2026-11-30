#!/bin/sh
# Full top-level flow: build (Magic) -> Magic DRC -> top LVS (netgen) -> TT precheck (docker, optional)
# Outputs in build/; nothing in gds/ or lef/ is touched.
#   PDK_ROOT (default /home/cursedrock17/.ciel)
#   TT_TOOLS, PYDEPS: see scripts/layout/check_top.sh (precheck skipped if TT_TOOLS unset)
D=$(cd "$(dirname "$0")" && pwd); R=$(cd "$D/../.." && pwd)
export PDK_ROOT=${PDK_ROOT:-/home/cursedrock17/.ciel}
echo "== build";   "$D/build_top.sh" | grep -v "^TOPBLK: placed"
echo "== magic DRC"; "$D/drc_top.sh" | grep COUNT
echo "== LVS";     "$R/mag/lvs/top_lvs.sh" > /dev/null; grep "Final result" "$R/build/lvs/top_lvs.out"
if [ -n "$TT_TOOLS" ]; then echo "== precheck"; "$D/check_top.sh" > "$R/build/precheck.log" 2>&1; grep "^| " "$R/build/precheck_results.md" | grep -v "✅\|Check \|---"; fi
