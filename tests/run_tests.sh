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

# Vérifie qu'une intersection OpenSCAD est bien vide (aucune collision/fusion)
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

# Vérifie le manifold et les dimensions sur plateau Prusa CORE One (250x220x270)
assert_printable_and_bounds() {
    local label="$1"
    local max_x="$2"
    local max_y="$3"
    local max_z="$4"
    shift 4
    local out_stl="$TMP_DIR/full.stl"
    local log_file="$TMP_DIR/full.log"
    rm -f "$out_stl"
    if ! openscad -o "$out_stl" --export-format asciistl "$@" "$ROOT_DIR/kumiko_sashiko_box.scad" >"$log_file" 2>&1; then
        fail "$label (échec export STL : $(cat "$log_file" | tr '\n' ' '))"
        return
    fi

    if ! grep -q "Status:     NoError" "$log_file"; then
        fail "$label (maillage non-manifold !)"
        return
    fi

    # Calcul de la bounding box depuis les sommets ASCII STL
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
            printf "%.2f %.2f %.2f %.2f %.2f %.2f %.2f %.2f %.2f",
                xmax-xmin, ymax-ymin, zmax-zmin, xmin, xmax, ymin, ymax, zmin, zmax
        }' "$out_stl")

    read -r dx dy dz xmin xmax ymin ymax zmin zmax <<< "$bounds"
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

for closure in snap magnet latch; do
    echo "=== Test Print-in-Place (closure_type=$closure) ==="
    assert_printable_and_bounds "[$closure] Export STL + plateau CORE One (250x220x270)" 250 220 270 \
        -D 'print_layout=true' -D "closure_type=\"$closure\""
    assert_no_intersection "[$closure] Pas de fusion base <-> façade avant" \
        -D 'check="base_vs_front"' -D 'print_layout=true' -D "closure_type=\"$closure\""
    assert_no_intersection "[$closure] Pas de fusion base <-> vantail gauche" \
        -D 'check="base_vs_door_left"' -D 'print_layout=true' -D "closure_type=\"$closure\""
    assert_no_intersection "[$closure] Pas de fusion base <-> vantail droit" \
        -D 'check="base_vs_door_right"' -D 'print_layout=true' -D "closure_type=\"$closure\""
    assert_no_intersection "[$closure] Pas de fusion façade <-> vantaux" \
        -D 'check="front_vs_door_left"' -D 'print_layout=true' -D "closure_type=\"$closure\""

    echo "=== Test Boîte fermée & gabarit 120x120x30 (closure_type=$closure) ==="
    assert_no_intersection "[$closure] Dégagement gabarit 120x120x30" \
        -D 'check="stencil_clearance"' -D 'print_layout=false' -D "closure_type=\"$closure\""
    assert_no_intersection "[$closure] Pas de collision vantail gauche <-> vantail droit" \
        -D 'check="door_left_vs_door_right"' -D 'print_layout=false' -D "closure_type=\"$closure\""
done

echo "=== Test Paramétrique (100x100x15 et 150x140x50) ==="
assert_no_intersection "[param 100x100x15] Dégagement gabarit" \
    -D 'check="stencil_clearance"' -D 'print_layout=false' -D 'stencil_w=100' -D 'stencil_d=100' -D 'stack_h=15'
assert_no_intersection "[param 150x140x50] Dégagement gabarit" \
    -D 'check="stencil_clearance"' -D 'print_layout=false' -D 'stencil_w=150' -D 'stencil_d=140' -D 'stack_h=50'

echo ""
echo "Résultat : $PASS réussis, $FAIL échoués."
[ "$FAIL" -eq 0 ]
