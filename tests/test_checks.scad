// ============================================================================
// Suite de vérifications géométriques pour kumiko_sashiko_box.scad
// ============================================================================

render_part = "none";
include <../kumiko_sashiko_box.scad>

check = "none";

// Volume occupé par la pile de gabarits à l'intérieur de la boîte
module stencil_volume() {
    translate([-stencil_w / 2, front_boss_space + inner_clearance, bottom_t + 0.01])
        cube([stencil_w, stencil_d, stack_h]);
}

if (check == "base_vs_front") {
    intersection() { base_box(); placed_front_wall(); }
} else if (check == "base_vs_lid") {
    intersection() { base_box(); placed_lid(); }
} else if (check == "front_vs_lid") {
    intersection() { placed_front_wall(); placed_lid(); }
} else if (check == "stencil_clearance") {
    intersection() {
        stencil_volume();
        union() {
            base_box();
            placed_front_wall();
            placed_lid();
        }
    }
}
