#!/usr/bin/env bash
# Regenerate every printable STL from the parametric OpenSCAD source and
# verify manifoldness. Run from the repo root: bash scripts/build.sh
set -euo pipefail
cd "$(dirname "$0")/.."

PARTS=(bracket_end far_end clamp)
mkdir -p stl

fail=0
for p in "${PARTS[@]}"; do
  echo "== rendering $p =="
  # Capture render report; OpenSCAD prints "Simple: yes" for manifold solids.
  report=$(openscad -D "part=\"$p\"" -o "stl/$p.stl" cad/gpu_mount.scad 2>&1)
  echo "$report" | grep -E "Simple:|Volumes:|WARNING|ERROR" || true
  if echo "$report" | grep -q "Simple:[[:space:]]*yes"; then
    echo "   [ok] $p is a manifold ('simple') solid"
  else
    echo "   [FAIL] $p is NOT manifold"
    fail=1
  fi
  if echo "$report" | grep -qiE "WARNING|ERROR"; then
    echo "   [FAIL] $p produced warnings/errors"
    fail=1
  fi
done

echo
echo "== bounding-box / build-volume check =="
python3 scripts/check_stl.py || fail=1

exit $fail
