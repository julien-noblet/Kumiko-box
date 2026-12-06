// ============================================================================
// Module Charnière Print-in-Place (Axe captif biconique)
// ============================================================================
// Conçue pour une impression sans support avec buse 0.4 mm / couches 0.2 mm.
// L'axe est aligné le long de l'axe X, centré en (0, 0, 0) sur la longueur `len`.
//
// Utilisation :
//   - Partie A (fixe) : attachée aux segments pairs (extérieurs et centraux)
//   - Partie B (mobile) : attachée aux segments impairs
//   - Des cônes à 45° assurent le centrage et l'impression sans support.
// ============================================================================

module _pip_hinge_socket_segment(seg_len, r_outer, r_pin, clearance, cone_h, axial_gap) {
    r_hole = r_pin + clearance;
    difference() {
        cylinder(h = seg_len, r = r_outer, $fn = 32);
        // Alésage traversant + cônes femelles aux extrémités
        translate([0, 0, -0.05])
            cylinder(h = seg_len + 0.1, r = r_hole, $fn = 32);
        translate([0, 0, -0.05])
            cylinder(h = cone_h + 0.05, r1 = r_pin * 0.45 + clearance, r2 = r_hole, $fn = 32);
        translate([0, 0, seg_len - cone_h])
            cylinder(h = cone_h + 0.05, r1 = r_hole, r2 = r_pin * 0.45 + clearance, $fn = 32);
    }
}

// Charnière complète alignée sur X de -len/2 à +len/2
// part = "A" (segments pairs) ou "B" (segments impairs)
// arm_dir : vecteur 2D [dy, dz] de raccordement vers la paroi correspondante
module pip_hinge_x(
    len = 40,
    r_outer = 3.0,
    clearance = 0.35,
    axial_gap = 0.4,
    segments = 3, // Doit être impair (3, 5, ...) : A aux extrémités, B entre les A
    part = "A",
    arm_dir = [0, 1],
    arm_len = 3.0,
    arm_thick = 3.2
) {
    r_pin = r_outer * 0.52;
    r_hole = r_pin + clearance;
    cone_h = r_pin * 0.85;
    total_gaps = (segments - 1) * axial_gap;
    seg_len = (len - total_gaps) / segments;

    // Vecteur unitaire de la patte de raccordement dans le plan YZ
    norm_d = sqrt(arm_dir[0] * arm_dir[0] + arm_dir[1] * arm_dir[1]);
    uy = arm_dir[0] / norm_d;
    uz = arm_dir[1] / norm_d;

    rotate([0, 90, 0])
    translate([0, 0, -len / 2])
    for (i = [0 : segments - 1]) {
        z_start = i * (seg_len + axial_gap);
        is_A = (i % 2 == 0);

        if (part == "A" && is_A) {
            translate([0, 0, z_start]) {
                // Tonneau extérieur
                cylinder(h = seg_len, r = r_outer, $fn = 32);
                // Cônes mâles vers les segments B adjacents
                if (i < segments - 1) {
                    translate([0, 0, seg_len - 0.01])
                        cylinder(h = cone_h + axial_gap, r1 = r_pin, r2 = r_pin * 0.35, $fn = 32);
                }
                if (i > 0) {
                    translate([0, 0, -cone_h - axial_gap + 0.01])
                        cylinder(h = cone_h + axial_gap, r1 = r_pin * 0.35, r2 = r_pin, $fn = 32);
                }
                // Patte de jonction vers la paroi A
                hull() {
                    cylinder(h = seg_len, r = min(r_outer * 0.85, arm_thick / 2), $fn = 24);
                    translate([-uz * arm_len, uy * arm_len, 0])
                        cylinder(h = seg_len, r = arm_thick / 2, $fn = 24);
                }
            }
        }

        if (part == "B" && !is_A) {
            translate([0, 0, z_start]) {
                difference() {
                    union() {
                        cylinder(h = seg_len, r = r_outer, $fn = 32);
                        // Patte de jonction vers la paroi B
                        hull() {
                            cylinder(h = seg_len, r = min(r_outer * 0.85, arm_thick / 2), $fn = 24);
                            translate([-uz * arm_len, uy * arm_len, 0])
                                cylinder(h = seg_len, r = arm_thick / 2, $fn = 24);
                        }
                    }
                    // Alésage traversant + cônes femelles (évasés vers l'extérieur pour épouser le cône mâle)
                    translate([0, 0, -0.05])
                        cylinder(h = seg_len + 0.1, r = r_hole, $fn = 32);
                    translate([0, 0, -0.05])
                        cylinder(h = cone_h + 0.05, r1 = r_hole, r2 = r_pin * 0.35 + clearance, $fn = 32);
                    translate([0, 0, seg_len - cone_h])
                        cylinder(h = cone_h + 0.05, r1 = r_pin * 0.35 + clearance, r2 = r_hole, $fn = 32);
                }
            }
        }
    }
}

// Volume de dégagement continu à soustraire des parois avant d'ajouter la charnière
module pip_hinge_clearance_x(
    len = 40,
    r_outer = 3.0,
    gap = 0.45,
    axial_gap = 0.4,
    segments = 3,
    cut_part = "B"
) {
    rotate([0, 90, 0])
        cylinder(h = len + 0.8, r = r_outer + gap, center = true, $fn = 32);
}
