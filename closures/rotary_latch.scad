// ============================================================================
// Module de fermeture 3 : Loquet rotatif japonais encastré (Print-in-Place)
// ============================================================================
// Fermoir mécanique affleurant inspiré des coffrets traditionnels japonais.
// - Ergots discrets pour maintenir la façade avant relevée
// - Verrou rotatif captif Print-in-Place encastré dans la façade avant
//   (affleure la face avant y = -wall_t pour imprimer à plat sur z = 0)
// - En position verticale, le verrou s'engage dans l'encoche des deux vantaux.
// ============================================================================

// Ergots de maintien latéraux sur la boîte
module closure_latch_box_add(inner_w, wall_t, box_h) {
    z_detent = box_h - 6.0;
    for (sx = [-1, 1]) {
        translate([sx * (inner_w / 2), -wall_t / 2, z_detent])
            scale([0.65, 1.0, 1.3])
                sphere(r = 1.0, $fn = 20);
    }
}

// Évidement dans la façade avant pour loger le loquet affleurant
module closure_latch_front_sub(inner_w, wall_t, box_h, pip_gap) {
    z_detent = box_h - 6.0;
    for (sx = [-1, 1]) {
        translate([sx * (inner_w / 2 - pip_gap), -wall_t / 2, z_detent])
            scale([0.9, 1.1, 1.4])
                sphere(r = 1.05, $fn = 20);
    }

    // Poche circulaire encastrée (profondeur 2.4 mm = 0.4 mm / 2 couches au-dessus de la barre)
    z_pivot = box_h - 4.5;
    translate([0, -wall_t - 0.05, z_pivot])
        rotate([-90, 0, 0])
            cylinder(h = 2.45, r = 10.8, $fn = 40);
}

// Axe captif + barre rotative Print-in-Place (imprimée horizontale, affleurante à y = -wall_t)
module closure_latch_front_add(inner_w, wall_t, box_h, clearance = 0.35) {
    z_pivot = box_h - 4.5;
    pin_r = 2.2;

    // Axe captif fixé au fond de la poche de la façade avant
    translate([0, -wall_t, z_pivot])
        rotate([-90, 0, 0]) {
            // Tige + tête évasée côté plateau (y = -wall_t -> z_bed = 0)
            cylinder(h = 2.8, r = pin_r, $fn = 24);
            cylinder(h = 1.4, r1 = pin_r + 1.0, r2 = pin_r, $fn = 24);
        }

    // Barre rotative Print-in-Place (horizontale = déverrouillée)
    translate([0, -wall_t, z_pivot])
        rotate([-90, 0, 0])
            difference() {
                hull() {
                    translate([-7.8, 0, 0]) cylinder(h = 2.0, r = 2.5, $fn = 24);
                    translate([ 7.8, 0, 0]) cylinder(h = 2.0, r = 2.5, $fn = 24);
                }
                // Alésage conique captif avec jeu `clearance`
                translate([0, 0, -0.05])
                    cylinder(h = 2.1, r = pin_r + clearance, $fn = 24);
                translate([0, 0, -0.05])
                    cylinder(h = 1.45, r1 = pin_r + 1.0 + clearance, r2 = pin_r + clearance, $fn = 24);
            }
}

// Encoche sur la tranche avant des deux vantaux pour recevoir le loquet en position verticale
module closure_latch_door_sub(side, outer_w, outer_d, wall_t, box_h, pip_gap) {
    // Lorsque le loquet tourne de 90°, son extrémité monte jusqu'à box_h + 7.6 mm
    // sur une largeur de ±2.9 mm autour de x = 0
    translate([side * 1.6, -wall_t - 0.05, box_h + wall_t / 2])
        cube([3.2, 2.5, wall_t + 1.0], center = true);
}
