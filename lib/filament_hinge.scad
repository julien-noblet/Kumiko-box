// ============================================================================
// Module Charnière à axe filament 1,75 mm (impression séparée ultra solide)
// ============================================================================
// Charnière à nœuds alternés (A = segments pairs, B = segments impairs)
// avec alésage traversant pour tige en filament standard 1,75 mm.
// ============================================================================

module filament_hinge_x(
    len = 84,
    r_outer = 3.2,
    pin_hole_d = 2.1,
    axial_gap = 0.45,
    segments = 5,
    part = "A",
    arm_dir = [0, 1],
    arm_len = 3.5,
    arm_thick = 2.8
) {
    total_gaps = (segments - 1) * axial_gap;
    seg_len = (len - total_gaps) / segments;

    norm_d = sqrt(arm_dir[0] * arm_dir[0] + arm_dir[1] * arm_dir[1]);
    uy = arm_dir[0] / norm_d;
    uz = arm_dir[1] / norm_d;

    rotate([0, 90, 0])
    translate([0, 0, -len / 2])
    for (i = [0 : segments - 1]) {
        z_start = i * (seg_len + axial_gap);
        is_A = (i % 2 == 0);

        if ((part == "A" && is_A) || (part == "B" && !is_A)) {
            translate([0, 0, z_start]) {
                difference() {
                    union() {
                        cylinder(h = seg_len, r = r_outer, $fn = 32);
                        hull() {
                            cylinder(h = seg_len, r = min(r_outer * 0.85, arm_thick / 2), $fn = 24);
                            translate([-uz * arm_len, uy * arm_len, 0])
                                cylinder(h = seg_len, r = arm_thick / 2, $fn = 24);
                        }
                    }
                    // Alésage traversant pour filament 1,75 mm
                    translate([0, 0, -0.05])
                        cylinder(h = seg_len + 0.1, d = pin_hole_d, $fn = 24);
                }
            }
        }
    }
}

// Dégagement continu à soustraire des parois pour laisser tourner les nœuds opposés
module filament_hinge_clearance_x(
    len = 84,
    r_outer = 3.2,
    gap = 0.45
) {
    rotate([0, 90, 0])
        cylinder(h = len + 0.8, r = r_outer + gap, center = true, $fn = 32);
}
