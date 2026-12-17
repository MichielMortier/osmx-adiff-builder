#!/usr/bin/env bash
# Regression: ways referencing nodes missing from the osmx db (regional extract borders)
# are dropped instead of crashing. Needs osmium, osmx and a python with the osmx module.
set -euo pipefail
cd "$(dirname "$0")"
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
osmium cat input.osm -o "$tmp/in.osm.pbf"
osmx expand "$tmp/in.osm.pbf" "$tmp/db.osmx" >/dev/null
"${PYTHON:-python3}" ../../augmented_diff.py "$tmp/db.osmx" edits.osc > "$tmp/out.adiff"
got=$(grep -oE '<(node|way) id="[0-9]+"' "$tmp/out.adiff" | sort -u | tr '\n' ' ')
[ "$got" = '<node id="2" <way id="11" ' ] || { echo "FAIL: got $got"; exit 1; }
echo PASS
