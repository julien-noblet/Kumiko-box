// ============================================================================
// Module de fermeture 1 : Clips / Ergots souples intégrés (Snap-Fit)
// ============================================================================
// 100% imprimé en place, aucune quincaillerie requise.
// - Ergots hémisphériques sur les parois latérales pour retenir la façade avant
// - Languettes d'encliquetage sur les deux vantaux pour verrouiller le couvercle
// - Onglets de préhension élégants au centre des vantaux
// ============================================================================

// Géométrie ajoutée à la boîte (parois gauche/droite)
module closure_snap_box_add(inner_w, wall_t, box_h, pip_gap) {
    // Ergots de maintien de la façade avant (en haut des parois gauche/droite)
    z_detent = box_h - 6.0;
    for (sx = [-1, 1]) {
        translate([sx * (inner_w / 2), -wall_t / 2, z_detent])
            scale([0.7, 1.0, 1.3])
                sphere(r = 1.1, $fn = 20);
    }
    // Petit bourrelet d'accroche à l'arrière pour les vantaux
}

// Géométrie ajoutée à la façade avant (dans le repère local de la façade fermée :
// x in [-inner_w/2 + pip_gap, +inner_w/2 - pip_gap], y in [-wall_t, 0], z in [hinge_r, box_h])
module closure_snap_front_add(inner_w, wall_t, box_h, pip_gap) {
    // Petit bourrelet en haut à l'avant pour encliqueter les languettes des vantaux
    for (sx = [-1, 1]) {
        translate([sx * (inner_w * 0.22), -wall_t / 2, box_h - 0.2])
            rotate([0, 90, 0])
                cylinder(h = 10, r = 0.7, center = true, $fn = 16);
    }
}

// Géométrie soustraite de la façade avant (encoches pour les ergots latéraux)
module closure_snap_front_sub(inner_w, wall_t, box_h, pip_gap) {
    z_detent = box_h - 6.0;
    for (sx = [-1, 1]) {
        translate([sx * (inner_w / 2 - pip_gap), -wall_t / 2, z_detent])
            scale([0.9, 1.1, 1.4])
                sphere(r = 1.15, $fn = 20);
    }
}

// Géométrie ajoutée à chaque vantail (side = -1 pour gauche, +1 pour droite)
// Repère local du vantail fermé : z in [box_h, box_h + wall_t], x_seam = 0
module closure_snap_door_add(side, outer_w, outer_d, wall_t, box_h, pip_gap) {
    // Onglet de préhension semi-circulaire au centre du joint (côté du vantail)
    tab_r = 5.0;
    translate([side * (pip_gap / 2 + 0.15), outer_d / 2 - wall_t / 2, box_h + wall_t - 1.2]) {
        difference() {
            cylinder(h = 1.2, r = tab_r, $fn = 28);
            // Garde uniquement la moitié côté vantail
            translate([-side * tab_r, 0, 0.6])
                cube([2 * tab_r, 2 * tab_r + 1, 2], center = true);
        }
    }

    // Languette souple d'encliquetage sur la face avant du vantail (avec chanfrein 45° sans supports)
    latch_x = side * ((outer_w / 2 - wall_t) * 0.45);
    translate([latch_x, -wall_t / 2, box_h - 1.1]) {
        hull() {
            cube([9.0, 1.4, 2.2], center = true);
            // Élargissement côté vantail (+side * X en fermé = vers le bas en impression) pour pente 45°
            translate([side * 1.1, 0, 1.1])
                cube([9.0, 1.4, 0.2], center = true);
        }
    }
}
