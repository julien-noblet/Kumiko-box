// ============================================================================
// Module de fermeture 2 : Poches pour aimants néodymes (ex: Ø6 × 2 mm)
// ============================================================================
// Intégration optimisée pour ne pas gêner le passage des gabarits :
//   1. Parois latérales <-> Façade avant :
//      - Côté boîte : aimant encastré À PLAT dans l'épaisseur de la paroi (0 mm de saillie)
//      - Côté façade : petit plot d'angle tout au bord (le centre reste 100% plat)
//   2. Façade avant <-> Avant des deux vantaux :
//      - Logé dans le même plot d'angle (ouverture vers +Z / -Z)
//   3. Paroi arrière <-> Fond des deux vantaux :
//      - Bossage en haut de la paroi arrière (au-dessus de la pile de gabarits)
// ============================================================================

module _magnet_pocket_cyl(mag_d = 6.2, mag_h = 2.2) {
    cylinder(h = mag_h, d = mag_d, $fn = 28);
}

// --- 1 & 3. Côté Boîte (parois latérales sans saillie + paroi arrière) ---
module closure_magnet_box_add(inner_w, inner_d, wall_t, box_h, pip_gap, mag_d = 6.2, mag_h = 2.2) {
    boss_s = mag_d + 2.4;

    // Aucun bossage en saillie sur les parois latérales avant :
    // l'aimant est encastré directement dans l'épaisseur de la paroi (wall_t = 3.2 mm).

    // Bossages au fond de la boîte (paroi arrière, au-dessus des gabarits, face aux vantaux)
    y_back = inner_d + wall_t - boss_s;
    for (sx = [-1, 1]) {
        hull() {
            translate([sx * 12 - boss_s / 2, y_back, box_h - boss_s])
                cube([boss_s, boss_s, boss_s]);
            // Console à 45° vers la paroi arrière (y = inner_d)
            translate([sx * 12 - boss_s / 2, inner_d - 0.2, box_h - boss_s - (boss_s - wall_t)])
                cube([boss_s, 0.2, boss_s]);
        }
    }
}

module closure_magnet_box_sub(inner_w, inner_d, wall_t, box_h, pip_gap, mag_d = 6.2, mag_h = 2.2) {
    boss_s = mag_d + 2.4;
    y_mag_front = -wall_t + boss_s / 2;
    z_side_mag = box_h - (mag_d / 2 + 2.7);

    // Poches encastrées à plat dans les parois gauche/droite (ouvrent vers l'intérieur ±X)
    for (sx = [-1, 1]) {
        translate([sx * (inner_w / 2 - 0.05), y_mag_front, z_side_mag])
            rotate([0, sx * 90, 0])
                _magnet_pocket_cyl(mag_d, mag_h + 0.05);
    }

    // Poches dans les bossages arrière (ouvrent sur z = box_h vers -Z)
    y_mag_back = inner_d + wall_t - boss_s / 2;
    for (sx = [-1, 1]) {
        translate([sx * 12, y_mag_back, box_h - mag_h])
            _magnet_pocket_cyl(mag_d, mag_h + 0.05);
    }
}

// --- 1 & 2. Côté Façade avant (plots d'angle uniquement, centre 100% plat) ---
module closure_magnet_front_add(inner_w, wall_t, box_h, pip_gap, mag_d = 6.2, mag_h = 2.2) {
    boss_s = mag_d + 2.4;
    boss_h = mag_d + 2.8;
    boss_w = mag_d + 3.2;

    for (sx = [-1, 1]) {
        x_edge = sx * (inner_w / 2 - pip_gap);
        x_start = (sx == -1) ? x_edge : x_edge - boss_w;
        translate([x_start, -wall_t, box_h - boss_h])
            cube([boss_w, boss_s, boss_h]);
    }
}

module closure_magnet_front_sub(inner_w, wall_t, box_h, pip_gap, mag_d = 6.2, mag_h = 2.2) {
    boss_s = mag_d + 2.4;
    y_mag_front = -wall_t + boss_s / 2;
    z_side_mag = box_h - (mag_d / 2 + 2.7);

    for (sx = [-1, 1]) {
        x_edge = sx * (inner_w / 2 - pip_gap);
        // Poche face à la paroi latérale (ouvre vers ±X)
        translate([x_edge + sx * 0.05, y_mag_front, z_side_mag])
            rotate([0, -sx * 90, 0])
                _magnet_pocket_cyl(mag_d, mag_h + 0.05);

        // Poche vers le haut (+Z) face au vantail (décalée vers l'intérieur pour ne pas croiser la poche latérale)
        x_door_mag = x_edge - sx * (mag_d / 2 + 2.8);
        translate([x_door_mag, y_mag_front, box_h - mag_h])
            _magnet_pocket_cyl(mag_d, mag_h + 0.05);
    }
}

// --- 2 & 3. Côté Vantaux (avant aux angles + fond au centre, dans l'épaisseur du vantail) ---
module closure_magnet_door_add(side, outer_w, inner_d, wall_t, box_h, mag_d = 6.2, mag_h = 2.2, inner_w = 122, pip_gap = 0.45) {
    boss_s = mag_d + 2.4;
    y_front = -wall_t;
    y_back = inner_d + wall_t - boss_s;
    x_door_mag = side * (inner_w / 2 - pip_gap - (mag_d / 2 + 2.8));

    // Renfort plein dans l'épaisseur du vantail (avant = angle, arrière = centre)
    translate([x_door_mag - boss_s / 2, y_front, box_h])
        cube([boss_s, boss_s, wall_t]);
    translate([side * 12 - boss_s / 2, y_back, box_h])
        cube([boss_s, boss_s, wall_t]);
}

module closure_magnet_door_sub(side, outer_w, inner_d, wall_t, box_h, mag_d = 6.2, mag_h = 2.2, inner_w = 122, pip_gap = 0.45) {
    boss_s = mag_d + 2.4;
    y_mag_front = -wall_t + boss_s / 2;
    y_mag_back = inner_d + wall_t - boss_s / 2;
    x_door_mag = side * (inner_w / 2 - pip_gap - (mag_d / 2 + 2.8));

    // Poche avant (angle)
    translate([x_door_mag, y_mag_front, box_h - 0.05])
        _magnet_pocket_cyl(mag_d, mag_h + 0.05);
    // Poche arrière (centre)
    translate([side * 12, y_mag_back, box_h - 0.05])
        _magnet_pocket_cyl(mag_d, mag_h + 0.05);
}
