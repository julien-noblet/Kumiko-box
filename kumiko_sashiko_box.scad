// ============================================================================
// Boîte Kumiko Print-in-Place pour Gabarits Sashiko (120x120 mm par défaut)
// ============================================================================
// Conçue pour être imprimée en une seule pièce (Print-in-Place) sans supports
// sur une imprimante Prusa CORE One (plateau 250x220 mm) ou équivalent.
//
// Caractéristiques :
// - Dimensions des gabarits et hauteur de pile entièrement paramétrables
// - Couvercle à deux vantaux japonais imprimés à la verticale (90°)
// - Façade avant rabattable à plat pour glisser facilement les gabarits
// - Motif Kumiko Asanoha (feuille de chanvre) en bas-relief sur paroi pleine
// - 3 systèmes de fermeture modulaires sélectionnables ("snap", "magnet", "latch")
// ============================================================================

include <lib/kumiko_asanoha.scad>
include <lib/pip_hinge.scad>
include <closures/snap_fit.scad>
include <closures/magnets.scad>
include <closures/rotary_latch.scad>

/* [Dimensions des gabarits] */
// Largeur du gabarit (mm)
stencil_w = 120; // [60:1:200]
// Profondeur du gabarit (mm)
stencil_d = 120; // [60:1:200]
// Hauteur de la pile de gabarits (mm)
stack_h = 30; // [10:1:100]
// Jeu latéral autour des gabarits, par côté (mm)
inner_clearance = 1.0; // [0.5:0.1:3.0]

/* [Fermeture et disposition] */
// Système de fermeture : "snap" (clips), "magnet" (aimants), "latch" (loquet rotatif)
closure_type = "snap"; // ["snap", "magnet", "latch"]
// true = à plat prêt pour l'impression Print-in-Place ; false = aperçu boîte fermée
print_layout = true;
// Pièce à afficher ("all", "base", "front", "door_left", "door_right", "none")
render_part = "all"; // ["all", "base", "front", "door_left", "door_right", "none"]
// Angle d'ouverture des vantaux en mode aperçu (0 = fermé, 90 = vertical)
preview_door_angle = 0; // [0:5:90]
// Angle d'ouverture de la façade en mode aperçu (0 = fermé, 90 = à plat)
preview_front_angle = 0; // [0:5:90]

/* [Paramètres d'impression et tolérances] */
// Épaisseur du fond plein des parois (mm)
backing_t = 2.0; // [1.2:0.2:4.0]
// Épaisseur du relief Kumiko (mm)
relief_t = 1.2; // [0.6:0.2:2.4]
// Épaisseur du fond de la boîte (mm)
bottom_t = 2.4; // [1.6:0.2:4.0]
// Jeu radial des charnières Print-in-Place (mm)
hinge_clearance = 0.35; // [0.25:0.05:0.55]
// Jeu entre pièces mobiles adjacentes (mm)
pip_gap = 0.45; // [0.3:0.05:0.8]

/* [Motif Kumiko Asanoha] */
// Taille d'une cellule triangulaire Asanoha (mm)
kumiko_cell_s = 22; // [14:1:36]
// Largeur des nervures Kumiko (mm)
kumiko_rib_w = 1.4; // [1.0:0.1:2.4]
// Largeur du cadre autour du motif (mm)
kumiko_frame_w = 4.0; // [2.5:0.5:8.0]

/* [Gravure texte] */
// Afficher le cartouche avec texte gravé sur la façade avant
show_label = true;
// Texte japonais gravé (façade avant)
label_text = "刺し子";
// Furigana en Hiragana au-dessus du 1er texte (laisser vide pour masquer)
label_furigana = "さしこ";
// Taille du texte gravé (mm)
label_size = 7.0; // [4.0:0.5:14.0]
// Afficher le 2nd texte gravé (ex: prénom / dédicace)
show_label2 = true;
// 2nd texte japonais gravé
label2_text = "乃衣美";
// Furigana en Katakana au-dessus du 2nd texte (laisser vide pour masquer)
label2_furigana = "ノエミ";
// Taille du 2nd texte gravé (mm)
label2_size = 12.0; // [4.0:0.5:24.0]
// Emplacement du 2nd texte : "bottom" (fond intérieur) ou "back" (paroi arrière)
label2_place = "bottom"; // ["bottom", "back"]
// Police installée sur le système
label_font = "Noto Serif CJK JP:style=Bold";

/* [Aimants (si closure_type == "magnet")] */
// Diamètre de la poche aimant (mm, ex: 6.2 pour aimant Ø6 mm)
magnet_d = 6.2; // [4.0:0.1:10.5]
// Profondeur de la poche aimant (mm, ex: 2.2 pour aimant 2 mm)
magnet_h = 2.2; // [1.2:0.1:4.0]

/* [Paramètres dérivés] */
wall_t = backing_t + relief_t;
hinge_r = wall_t;
inner_w = stencil_w + 2 * inner_clearance;
inner_d = stencil_d + 2 * inner_clearance + hinge_r;
inner_h = stack_h + (closure_type == "magnet" ? 2 * (magnet_d + 2.4) - wall_t + 1.0 : hinge_r + 1.5);
outer_w = inner_w + 2 * wall_t;
outer_d = inner_d + 2 * wall_t;
box_h = bottom_t + inner_h;

y_mid = inner_d / 2;

// ============================================================================
// 1. Corps principal de la boîte (fond + parois gauche, droite, arrière)
// ============================================================================
module base_box() {
    front_hinge_len = min(84, inner_w - 16);
    door_hinge_len = min(100, outer_d - 16);

    difference() {
        union() {
            // Fond plein (de y = 0 à inner_d + wall_t)
            translate([-outer_w / 2, 0, 0])
                cube([outer_w, inner_d + wall_t, bottom_t]);

            // Paroi gauche (motif Kumiko vers -X)
            translate([-outer_w / 2 + wall_t, y_mid, box_h / 2])
                rotate([0, -90, 0])
                    kumiko_panel(box_h, outer_d, backing_t, relief_t, kumiko_cell_s, kumiko_rib_w, kumiko_frame_w);

            // Paroi droite (motif Kumiko vers +X)
            translate([outer_w / 2 - wall_t, y_mid, box_h / 2])
                rotate([0, 90, 0])
                    kumiko_panel(box_h, outer_d, backing_t, relief_t, kumiko_cell_s, kumiko_rib_w, kumiko_frame_w);

            // Paroi arrière (motif Kumiko vers +Y)
            translate([0, inner_d, box_h / 2])
                rotate([-90, 0, 0])
                    kumiko_panel(outer_w, box_h, backing_t, relief_t, kumiko_cell_s, kumiko_rib_w, kumiko_frame_w);

            // Cartouche plein sur la paroi arrière si le 2nd texte est placé à l'arrière
            if (show_label2 && label2_place == "back") {
                has_f2 = (label2_furigana != "");
                c2_w = min(outer_w * 0.70, max(24.0, label2_size * len(label2_text) * 2.0));
                c2_h = min(box_h * 0.62, max(10.0, label2_size * (has_f2 ? 2.15 : 1.65)));
                translate([-c2_w / 2, inner_d, box_h / 2 - c2_h / 2])
                    cube([c2_w, wall_t, c2_h]);
            }

            // Ajouts du module de fermeture choisi
            if (closure_type == "snap") {
                closure_snap_box_add(inner_w, wall_t, box_h, pip_gap);
            } else if (closure_type == "magnet") {
                closure_magnet_box_add(inner_w, inner_d, wall_t, box_h, pip_gap, magnet_d, magnet_h);
            } else if (closure_type == "latch") {
                closure_latch_box_add(inner_w, wall_t, box_h);
            }
        }

        // Chanfrein d'accès avant sur le fond pour glisser facilement un ongle sous le dernier gabarit
        translate([-inner_w / 2 + 14, hinge_r + 1.5, bottom_t - 0.8])
            rotate([-6, 0, 0])
                cube([inner_w - 28, 7, 2]);

        // Dégagements pour les segments mobiles (B) des charnières
        translate([0, 0, wall_t])
            pip_hinge_clearance_x(front_hinge_len, hinge_r, pip_gap, 0.4, 5, cut_part = "B");
        for (sx = [-1, 1]) {
            translate([sx * (outer_w / 2 - wall_t), y_mid, box_h])
                rotate([0, 0, 90])
                    pip_hinge_clearance_x(door_hinge_len, hinge_r, pip_gap, 0.4, 5, cut_part = "B");
        }

        // Gravure du 2nd texte ("乃衣美" + furigana Katakana "ノエミ" par défaut)
        if (show_label2) {
            has_f2 = (label2_furigana != "");
            f2_size = max(3.4, label2_size * 0.38);
            if (label2_place == "bottom") {
                translate([0, y_mid, bottom_t - 0.6])
                    linear_extrude(height = 0.65) {
                        translate([0, has_f2 ? -f2_size * 0.45 : 0])
                            text(
                                label2_text,
                                size = label2_size,
                                font = label_font,
                                halign = "center",
                                valign = "center",
                                $fn = 24
                            );
                        if (has_f2) {
                            translate([0, label2_size * 0.65])
                                text(
                                    label2_furigana,
                                    size = f2_size,
                                    font = label_font,
                                    halign = "center",
                                    valign = "center",
                                    $fn = 20
                                );
                        }
                    }
            } else if (label2_place == "back") {
                c2_w = min(outer_w * 0.70, max(24.0, label2_size * len(label2_text) * 2.0));
                c2_h = min(box_h * 0.62, max(10.0, label2_size * (has_f2 ? 2.15 : 1.65)));
                t2_size = min(label2_size, c2_h * (has_f2 ? 0.48 : 0.65));
                f2_back_size = max(3.2, t2_size * 0.42);
                deboss2_d = min(0.8, relief_t);
                translate([0, inner_d + wall_t + 0.05, box_h / 2])
                    rotate([90, 0, 0])
                        linear_extrude(height = deboss2_d + 0.05) {
                            difference() {
                                square([c2_w - 2.0, c2_h - 2.0], center = true);
                                square([c2_w - 3.6, c2_h - 3.6], center = true);
                            }
                            mirror([1, 0, 0]) {
                                translate([0, has_f2 ? -f2_back_size * 0.45 : 0])
                                    text(
                                        label2_text,
                                        size = t2_size,
                                        font = label_font,
                                        halign = "center",
                                        valign = "center",
                                        $fn = 24
                                    );
                                if (has_f2) {
                                    translate([0, t2_size * 0.68])
                                        text(
                                            label2_furigana,
                                            size = f2_back_size,
                                            font = label_font,
                                            halign = "center",
                                            valign = "center",
                                            $fn = 20
                                        );
                                }
                            }
                        }
            }
        }

        // Soustractions du module de fermeture choisi
        if (closure_type == "magnet") {
            closure_magnet_box_sub(inner_w, inner_d, wall_t, box_h, pip_gap, magnet_d, magnet_h);
        }
    }

    // Charnières fixes (partie A) ajoutées après les dégagements
    translate([0, 0, wall_t])
        pip_hinge_x(
            len = front_hinge_len,
            r_outer = hinge_r,
            clearance = hinge_clearance,
            segments = 5,
            part = "A",
            arm_dir = [1, -0.35],
            arm_len = 2.8,
            arm_thick = bottom_t
        );

    for (sx = [-1, 1]) {
        translate([sx * (outer_w / 2 - wall_t), y_mid, box_h])
            rotate([0, 0, 90])
                pip_hinge_x(
                    len = door_hinge_len,
                    r_outer = hinge_r,
                    clearance = hinge_clearance,
                    segments = 5,
                    part = "A",
                    arm_dir = [-sx, -1],
                    arm_len = 3.5,
                    arm_thick = wall_t
                );
    }
}

// ============================================================================
// 2. Façade avant rabattable (modélisée en position fermée)
// ============================================================================
module front_wall_closed() {
    front_hinge_len = min(84, inner_w - 16);
    fw_w = inner_w - 2 * pip_gap;
    fw_z_start = hinge_r + pip_gap;
    fw_h = box_h - fw_z_start;
    deboss_d = min(0.8, relief_t);
    has_f1 = (label_furigana != "");
    cartouche_w = min(fw_w * 0.70, max(24.0, label_size * len(label_text) * 2.0));
    cartouche_h = min(fw_h * 0.64, max(10.0, label_size * (has_f1 ? 2.40 : 1.65)));
    cartouche_z = (closure_type == "latch")
        ? max(fw_z_start + cartouche_h / 2 + 3.5, (fw_z_start + box_h - 15.5) / 2)
        : fw_z_start + fw_h / 2;

    difference() {
        union() {
            // Panneau Kumiko gravé sur la face avant (y = -wall_t, qui repose sur z = 0 à plat)
            translate([0, -wall_t, fw_z_start + fw_h / 2])
                rotate([-90, 0, 0])
                    kumiko_panel(
                        fw_w, fw_h,
                        backing_t, deboss_d,
                        kumiko_cell_s, kumiko_rib_w, kumiko_frame_w,
                        deboss = true
                    );

            // Cartouche plein sur la face avant pour accueillir la gravure "刺し子"
            if (show_label) {
                translate([-cartouche_w / 2, -wall_t, cartouche_z - cartouche_h / 2])
                    cube([cartouche_w, wall_t, cartouche_h]);
            }

            // Ajouts du module de fermeture choisi (hors loquet rotatif qui va dans la poche)
            if (closure_type == "snap") {
                closure_snap_front_add(inner_w, wall_t, box_h, pip_gap);
            } else if (closure_type == "magnet") {
                closure_magnet_front_add(inner_w, wall_t, box_h, pip_gap, magnet_d, magnet_h);
            }
        }

        // Dégagement pour les segments fixes (A) de la charnière avant
        translate([0, 0, wall_t])
            pip_hinge_clearance_x(front_hinge_len, hinge_r, pip_gap, 0.4, 5, cut_part = "A");

        // Soustractions du module de fermeture choisi
        if (closure_type == "snap") {
            closure_snap_front_sub(inner_w, wall_t, box_h, pip_gap);
        } else if (closure_type == "magnet") {
            closure_magnet_front_sub(inner_w, wall_t, box_h, pip_gap, magnet_d, magnet_h);
        } else if (closure_type == "latch") {
            closure_latch_front_sub(inner_w, wall_t, box_h, pip_gap);
        }

        // Gravure du texte "刺し子" + rainure de cadre sur le cartouche avant
        if (show_label) {
            translate([0, -wall_t - 0.05, cartouche_z])
                rotate([-90, 0, 0])
                    linear_extrude(height = deboss_d + 0.05) {
                        // Bordure gravée autour du cartouche
                        difference() {
                            square([cartouche_w - 2.0, cartouche_h - 2.0], center = true);
                            square([cartouche_w - 3.6, cartouche_h - 3.6], center = true);
                        }
                        // Texte centré + furigana Hiragana au-dessus (miroir Y pour compenser rotate([-90,0,0]))
                        f1_size = max(3.1, label_size * 0.42);
                        mirror([0, 1, 0]) {
                            translate([0, has_f1 ? -f1_size * 0.45 : 0])
                                text(
                                    label_text,
                                    size = label_size,
                                    font = label_font,
                                    halign = "center",
                                    valign = "center",
                                    $fn = 24
                                );
                            if (has_f1) {
                                translate([0, label_size * 0.68])
                                    text(
                                        label_furigana,
                                        size = f1_size,
                                        font = label_font,
                                        halign = "center",
                                        valign = "center",
                                        $fn = 20
                                    );
                            }
                        }
                    }
        }
    }

    // Charnière avant (partie B - mobile) ajoutée après le dégagement
    translate([0, 0, wall_t])
        pip_hinge_x(
            len = front_hinge_len,
            r_outer = hinge_r,
            clearance = hinge_clearance,
            segments = 5,
            part = "B",
            arm_dir = [-0.35, 1],
            arm_len = 4.0,
            arm_thick = 2.8
        );

    // Loquet rotatif ajouté après l'évidement de sa poche
    if (closure_type == "latch") {
        closure_latch_front_add(inner_w, wall_t, box_h, hinge_clearance);
    }
}

// ============================================================================
// 3. Vantail japonais gauche ou droit (modélisé en position fermée)
// ============================================================================
module door_closed(side = -1) {
    // side = -1 (gauche), +1 (droite)
    door_hinge_len = min(100, outer_d - 16);
    hinge_x = side * (outer_w / 2 - wall_t);
    door_x_start = abs(hinge_x) - 0.5; // petit jeu côté charnière
    door_w = door_x_start - pip_gap / 2;
    door_cx = side * (pip_gap / 2 + door_w / 2);

    difference() {
        union() {
            // Panneau Kumiko sur le dessus (relief vers +Z quand fermé)
            translate([door_cx, y_mid, box_h])
                rotate([0, 0, 90])
                    kumiko_panel(
                        outer_d, door_w,
                        backing_t, relief_t,
                        kumiko_cell_s, kumiko_rib_w, kumiko_frame_w
                    );

            // Ajouts du module de fermeture choisi
            if (closure_type == "snap") {
                closure_snap_door_add(side, outer_w, outer_d, wall_t, box_h, pip_gap);
            } else if (closure_type == "magnet") {
                closure_magnet_door_add(side, outer_w, inner_d, wall_t, box_h, magnet_d, magnet_h, inner_w, pip_gap);
            }
        }

        // Dégagement pour les segments fixes (A) de la charnière du vantail
        translate([hinge_x, y_mid, box_h])
            rotate([0, 0, 90])
                pip_hinge_clearance_x(door_hinge_len, hinge_r, pip_gap, 0.4, 5, cut_part = "A");

        // Soustractions du module de fermeture choisi
        if (closure_type == "magnet") {
            closure_magnet_door_sub(side, outer_w, inner_d, wall_t, box_h, magnet_d, magnet_h, inner_w, pip_gap);
        } else if (closure_type == "latch") {
            closure_latch_door_sub(side, outer_w, outer_d, wall_t, box_h, pip_gap);
        }
    }

    // Charnière du vantail (partie B - mobile) ajoutée après le dégagement
    translate([hinge_x, y_mid, box_h])
        rotate([0, 0, 90])
            pip_hinge_x(
                len = door_hinge_len,
                r_outer = hinge_r,
                clearance = hinge_clearance,
                segments = 5,
                part = "B",
                arm_dir = [side, 0.55],
                arm_len = 3.5,
                arm_thick = wall_t
            );
}

// ============================================================================
// Modules de positionnement (impression vs aperçu)
// ============================================================================
module placed_front_wall() {
    front_angle = print_layout ? 90 : preview_front_angle;
    translate([0, 0, wall_t])
        rotate([front_angle, 0, 0])
            translate([0, 0, -wall_t])
                front_wall_closed();
}

module placed_door(sx) {
    door_angle = print_layout ? 90 : preview_door_angle;
    hx = sx * (outer_w / 2 - wall_t);
    translate([hx, 0, box_h])
        rotate([0, sx * door_angle, 0])
            translate([-hx, 0, -box_h])
                door_closed(side = sx);
}

// ============================================================================
// Assemblage final
// ============================================================================
if (render_part == "all" || render_part == "base")
    base_box();

if (render_part == "all" || render_part == "front")
    placed_front_wall();

if (render_part == "all" || render_part == "door_left")
    placed_door(-1);

if (render_part == "all" || render_part == "door_right")
    placed_door(1);
