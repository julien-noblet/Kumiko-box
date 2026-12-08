#!/usr/bin/env bash
set -uo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

PASS=0
FAIL=0

pass() {
    echo "  [PASS] $1"
    PASS=$((PASS + 1))
}

fail() {
    echo "  [FAIL] $1"
    FAIL=$((FAIL + 1))
}

assert_no_intersection() {
    local label="$1"
    shift
    local out_stl="$TMP_DIR/inter.stl"
    local log_file="$TMP_DIR/inter.log"
    rm -f "$out_stl"
    openscad -o "$out_stl" --export-format asciistl -D 'render_part="none"' "$@" "$ROOT_DIR/tests/test_checks.scad" >"$log_file" 2>&1
    local rc=$?
    if grep -q "Current top level object is empty" "$log_file"; then
        pass "$label"
    elif [ $rc -eq 0 ] && [ -f "$out_stl" ]; then
        local facets
        facets=$(grep -c "facet normal" "$out_stl" || true)
        if [ "$facets" -eq 0 ]; then
            pass "$label"
        else
            fail "$label (collision détectée : $facets facettes en intersection)"
        fi
    else
        fail "$label (erreur OpenSCAD inattendue : $(cat "$log_file" | tr '\n' ' '))"
    fi
}

assert_printable_and_bounds() {
    local label="$1"
    local max_x="$2"
    local max_y="$3"
    local max_z="$4"
    shift 4
    local out_stl="$TMP_DIR/part.stl"
    local log_file="$TMP_DIR/part.log"
    rm -f "$out_stl"
    if ! openscad -o "$out_stl" --export-format asciistl "$@" "$ROOT_DIR/kumiko_sashiko_box.scad" >"$log_file" 2>&1; then
        fail "$label (échec export STL : $(cat "$log_file" | tr '\n' ' '))"
        return
    fi

    if ! grep -q "Status:     NoError" "$log_file"; then
        fail "$label (maillage non-manifold !)"
        return
    fi

    local bounds
    bounds=$(awk '
        /^[ \t]*vertex[ \t]+/ {
            x=$2+0; y=$3+0; z=$4+0;
            if (!init) { xmin=xmax=x; ymin=ymax=y; zmin=zmax=z; init=1; }
            if (x<xmin) xmin=x; if (x>xmax) xmax=x;
            if (y<ymin) ymin=y; if (y>ymax) ymax=y;
            if (z<zmin) zmin=z; if (z>zmax) zmax=z;
        }
        END {
            printf "%.2f %.2f %.2f %.2f", xmax-xmin, ymax-ymin, zmax-zmin, zmin
        }' "$out_stl")

    read -r dx dy dz zmin <<< "$bounds"
    local ok
    ok=$(awk -v dx="$dx" -v dy="$dy" -v dz="$dz" -v zmin="$zmin" \
             -v mx="$max_x" -v my="$max_y" -v mz="$max_z" \
        'BEGIN { print (dx <= mx && dy <= my && dz <= mz && zmin >= -0.02) ? 1 : 0 }')

    if [ "$ok" -eq 1 ]; then
        pass "$label (dimensions ${dx}x${dy}x${dz} mm, z_min=${zmin} mm, manifold OK)"
    else
        fail "$label (hors limites ou sous Z=0 : ${dx}x${dy}x${dz} mm, z_min=${zmin} mm, max=${max_x}x${max_y}x${max_z})"
    fi
}

echo "=== Export STL & Plateau CORE One (250x220x270) par pièce ==="
for part in base front lid; do
    assert_printable_and_bounds "[part=$part] Export STL + plateau" 250 220 270 \
        -D 'print_layout=true' -D "render_part=\"$part\""
done

echo "=== Test Boîte fermée & gabarit 120x120x30 ==="
assert_no_intersection "Pas de collision base <-> façade avant" \
    -D 'check="base_vs_front"' -D 'print_layout=false'
assert_no_intersection "Pas de collision base <-> couvercle" \
    -D 'check="base_vs_lid"' -D 'print_layout=false'
assert_no_intersection "Pas de collision façade <-> couvercle" \
    -D 'check="front_vs_lid"' -D 'print_layout=false'
assert_no_intersection "Dégagement gabarit 120x120x30" \
    -D 'check="stencil_clearance"' -D 'print_layout=false'

echo "=== Test Paramétrique (100x100x15 et 150x140x50) ==="
assert_no_intersection "[param 100x100x15] Dégagement gabarit" \
    -D 'check="stencil_clearance"' -D 'print_layout=false' -D 'stencil_w=100' -D 'stencil_d=100' -D 'stack_h=15'
assert_no_intersection "[param 150x140x50] Dégagement gabarit" \
    -D 'check="stencil_clearance"' -D 'print_layout=false' -D 'stencil_w=150' -D 'stencil_d=140' -D 'stack_h=50'

echo ""
echo "Résultat : $PASS réussis, $FAIL échoués."
[ "$FAIL" -eq 0 ]
