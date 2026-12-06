// ============================================================================
// Suite de vérifications géométriques pour kumiko_sashiko_box.scad
// ============================================================================
// Usage : openscad -o out.stl -D 'check="base_vs_front"' -D 'closure_type="snap"' tests/test_checks.scad
// ============================================================================

render_part = "none";
include <../kumiko_sashiko_box.scad>

check = "none";

// Volume occupé par la pile de gabarits à l'intérieur de la boîte (+0.01 pour éviter le contact coplanaire z=bottom_t)
module stencil_volume() {
    translate([-stencil_w / 2, hinge_r + inner_clearance, bottom_t + 0.01])
        cube([stencil_w, stencil_d, stack_h]);
}

if (check == "base_vs_front") {
    intersection() { base_box(); placed_front_wall(); }
} else if (check == "base_vs_door_left") {
    intersection() { base_box(); placed_door(-1); }
} else if (check == "base_vs_door_right") {
    intersection() { base_box(); placed_door(1); }
} else if (check == "front_vs_door_left") {
    intersection() { placed_front_wall(); placed_door(-1); }
} else if (check == "front_vs_door_right") {
    intersection() { placed_front_wall(); placed_door(1); }
} else if (check == "door_left_vs_door_right") {
    intersection() { placed_door(-1); placed_door(1); }
} else if (check == "stencil_clearance") {
    intersection() {
        stencil_volume();
        union() {
            base_box();
            placed_front_wall();
            placed_door(-1);
            placed_door(1);
        }
    }
}
