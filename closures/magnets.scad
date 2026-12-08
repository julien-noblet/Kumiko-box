// ============================================================================
// Module Aimants néodymes (ex: Ø6 × 2 mm) pour coffret Kiribako sans charnière
// ============================================================================
// Supports d'aimants avant fusionnés (confondus) pour la façade et le couvercle :
//   - 2 plots d'angle avant sur le corps : logent chacun l'aimant de la façade
//     (ouverture vers -Y) ET l'aimant avant du couvercle (ouverture vers +Z)
//   - 2 plots d'angle arrière sur le corps : logent l'aimant arrière du couvercle
// ============================================================================

module _magnet_pocket_cyl(mag_d = 6.2, mag_h = 2.2) {
    cylinder(h = mag_h, d = mag_d, $fn = 28);
}

// --- 1 & 2. Côté Boîte (4 plots d'angle au total, consoles 45° au-dessus de la pile) ---
module closure_magnet_box_add(inner_w, inner_d, wall_t, box_h, pip_gap, mag_d = 6.2, mag_h = 2.2) {
    boss_s = mag_d + 2.4;
    boss_h = mag_d + 4.2; // hauteur suffisante pour superposer les 2 poches sans croisement
    inward = boss_s - wall_t + 2.6; // englobe complètement la poche avant (r = 3.1 mm)

    // 2 plots avant confondus (façade + couvercle) et 2 plots arrière (couvercle)
    y_starts = [0.2, inner_d - 10.0 - boss_s];
    for (idx = [0, 1]) {
        y0 = y_starts[idx];
        bh = (idx == 0) ? boss_h : boss_s;
        inw = (idx == 0) ? inward : (boss_s - wall_t);
        for (sx = [-1, 1]) {
            hull() {
                translate([sx == -1 ? -inner_w / 2 : inner_w / 2 - inw, y0, box_h - bh])
                    cube([inw, boss_s, bh]);
                translate([sx == -1 ? -inner_w / 2 : inner_w / 2 - 0.2, y0, box_h - bh - inw])
                    cube([0.2, boss_s, bh]);
            }
        }
    }
}

module closure_magnet_box_sub(inner_w, inner_d, wall_t, box_h, pip_gap, mag_d = 6.2, mag_h = 2.2) {
    boss_s = mag_d + 2.4;
    y_front_mag = 0.2 + boss_s / 2;
    z_front_mag = box_h - (mag_d / 2 + mag_h + 1.0);

    // 1. Poches face à la façade avant (ouvrent sur y = 0.2 vers +Y)
    for (sx = [-1, 1]) {
        cx = sx * (inner_w / 2 - boss_s / 2 - pip_gap);
        translate([cx, 0.15, z_front_mag])
            rotate([-90, 0, 0])
                _magnet_pocket_cyl(mag_d, mag_h + 0.05);
    }

    // 2. Poches supérieures aux 4 coins (ouvrent sur z = box_h vers -Z, face au couvercle)
    for (y_lid_mag = [y_front_mag, inner_d - 10.0 - boss_s / 2]) {
        for (sx = [-1, 1]) {
            cx = sx * (inner_w / 2 + wall_t - boss_s / 2);
            translate([cx, y_lid_mag, box_h - mag_h])
                _magnet_pocket_cyl(mag_d, mag_h + 0.05);
        }
    }
}

// --- 1. Côté Façade avant amovible (poches encastrées à plat dans y = -wall_t..0, 0 saillie) ---
module closure_magnet_front_add(inner_w, wall_t, box_h, pip_gap, mag_d = 6.2, mag_h = 2.2) {
    boss_s = mag_d + 2.4;
    z_front_mag = box_h - (mag_d / 2 + mag_h + 1.0);
    // Renfort plein sur l'épaisseur wall_t aux 2 angles pour sceller le fond des poches
    for (sx = [-1, 1]) {
        cx = sx * (inner_w / 2 - boss_s / 2 - pip_gap);
        translate([cx - boss_s / 2, -wall_t, z_front_mag - boss_s / 2])
            cube([boss_s, wall_t, boss_s]);
    }
}

module closure_magnet_front_sub(inner_w, wall_t, box_h, pip_gap, mag_d = 6.2, mag_h = 2.2) {
    boss_s = mag_d + 2.4;
    z_front_mag = box_h - (mag_d / 2 + mag_h + 1.0);
    for (sx = [-1, 1]) {
        cx = sx * (inner_w / 2 - boss_s / 2 - pip_gap);
        translate([cx, 0.05, z_front_mag])
            rotate([90, 0, 0])
                _magnet_pocket_cyl(mag_d, mag_h + 0.05);
    }
}

// --- 2. Côté Couvercle amovible (dans l'épaisseur du couvercle, z = box_h+0.2..box_h+wall_t) ---
module closure_magnet_lid_add(inner_w, inner_d, wall_t, box_h, pip_gap, mag_d = 6.2) {
    boss_s = mag_d + 2.4;
    for (y_lid_start = [0.2, inner_d - 10.0 - boss_s]) {
        for (sx = [-1, 1]) {
            cx = sx * (inner_w / 2 + wall_t - boss_s / 2);
            translate([cx - boss_s / 2, y_lid_start, box_h + 0.2])
                cube([boss_s, boss_s, wall_t - 0.2]);
        }
    }
}

module closure_magnet_lid_sub(inner_w, inner_d, wall_t, box_h, pip_gap, mag_d = 6.2, mag_h = 2.2) {
    boss_s = mag_d + 2.4;
    for (y_lid_mag = [0.2 + boss_s / 2, inner_d - 10.0 - boss_s / 2]) {
        for (sx = [-1, 1]) {
            cx = sx * (inner_w / 2 + wall_t - boss_s / 2);
            translate([cx, y_lid_mag, box_h + 0.15])
                _magnet_pocket_cyl(mag_d, mag_h + 0.05);
        }
    }
}
