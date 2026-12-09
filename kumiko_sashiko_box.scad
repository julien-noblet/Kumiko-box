// ============================================================================
// Coffret Kumiko style Kiribako pour Gabarits Sashiko (Zéro charnière, sans supports)
// ============================================================================
// Conçu pour une impression ultra facile, propre et solide en 0,2 mm sans supports
// sur Prusa CORE One (plateau 250x220 mm) :
//   - 3 pièces imprimées séparément à plat (corps, façade avant, couvercle)
//   - Zéro charnière qui dépasse : façade avant amovible aimantée + couvercle
//     emboîtable aimanté guidé par 2 pions de centrage coniques
//   - Motif Kumiko Asanoha + textes sur le dessus (compatible bicolore à Z=2,2 mm)
// ============================================================================

include <lib/kumiko_asanoha.scad>
include <closures/magnets.scad>

/* [Dimensions des gabarits] */
// Largeur du gabarit (mm)
stencil_w = 120; // [60:1:200]
// Profondeur du gabarit (mm)
stencil_d = 120; // [60:1:200]
// Hauteur de la pile de gabarits (mm)
stack_h = 30; // [10:1:100]
// Jeu latéral autour des gabarits, par côté (mm)
inner_clearance = 1.0; // [0.5:0.1:3.0]

/* [Disposition et export] */
// true = pièces à plat prêtes pour l'impression ; false = aperçu coffret fermé
print_layout = true;
// Pièce à afficher ("all", "base", "front", "lid", "none")
render_part = "all"; // ["all", "base", "front", "lid", "none"]
// Décalage d'ouverture du couvercle en mode aperçu (mm)
preview_lid_lift = 0; // [0:5:60]
// Décalage d'ouverture de la façade en mode aperçu (mm)
preview_front_pull = 0; // [0:5:60]

/* [Paramètres d'impression] */
// Épaisseur du fond plein des parois (mm)
backing_t = 2.0; // [1.2:0.2:4.0]
// Épaisseur du relief Kumiko (mm)
relief_t = 1.2; // [0.6:0.2:2.4]
// Épaisseur du fond de la boîte (mm)
bottom_t = 2.4; // [1.6:0.2:4.0]
// Jeu entre pièces assemblées (mm)
pip_gap = 0.45; // [0.3:0.05:0.8]

/* [Motif Kumiko Asanoha] */
// Taille d'une cellule triangulaire Asanoha (mm)
kumiko_cell_s = 22; // [14:1:36]
// Largeur des nervures Kumiko (mm)
kumiko_rib_w = 1.4; // [1.0:0.1:2.4]
// Largeur du cadre autour du motif (mm)
kumiko_frame_w = 4.0; // [2.5:0.5:8.0]

/* [Gravure texte] */
// Afficher le cartouche avec texte en relief sur la façade avant
show_label = true;
// Texte japonais (façade avant)
label_text = "刺し子";
// Furigana en Hiragana au-dessus du 1er texte (laisser vide pour masquer)
label_furigana = "さしこ";
// Taille du 1er texte (mm)
label_size = 7.0; // [4.0:0.5:14.0]
// Afficher le 2nd texte gravé
show_label2 = true;
// 2nd texte japonais
label2_text = "乃衣美";
// Furigana en Katakana au-dessus du 2nd texte (laisser vide pour masquer)
label2_furigana = "ノエミ";
// Taille du 2nd texte (mm)
label2_size = 12.0; // [4.0:0.5:24.0]
// Emplacement du 2nd texte : "bottom" (fond intérieur) ou "back" (paroi arrière)
label2_place = "bottom"; // ["bottom", "back"]
// Police installée sur le système
label_font = "Noto Serif CJK JP:style=Bold";

/* [Aimants] */
// Diamètre de la poche aimant (mm, ex: 8.2 pour aimant Ø8 mm renforcé, ou 6.2 pour Ø6 mm)
magnet_d = 8.2; // [4.0:0.1:10.5]
// Profondeur de la poche aimant (mm, ex: 2.2 pour aimant 2 mm)
magnet_h = 2.2; // [1.2:0.1:4.0]

/* [Paramètres dérivés] */
wall_t = backing_t + relief_t;
inner_w = stencil_w + 2 * inner_clearance;
inner_d = stencil_d + 2 * inner_clearance;
inner_h = stack_h + (magnet_d + 4.2) + (magnet_d + 2.4 - wall_t + 2.6) + 1.0;
outer_w = inner_w + 2 * wall_t;
outer_d = inner_d + 2 * wall_t;
box_h = bottom_t + inner_h;

y_mid = inner_d / 2;

// ============================================================================
// 1. Corps principal de la boîte (fond + parois gauche, droite, arrière)
// ============================================================================
module base_box() {
    difference() {
        union() {
            // Fond plein (s'étend sous la façade avant jusqu'à y = -wall_t)
            translate([-outer_w / 2, -wall_t, 0])
                cube([outer_w, inner_d + 2 * wall_t, bottom_t]);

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
                c2_h = min(box_h * 0.62, max(10.0, label2_size * (has_f2 ? 2.40 : 1.65)));
                translate([-c2_w / 2, inner_d, box_h / 2 - c2_h / 2])
                    cube([c2_w, wall_t, c2_h]);
            }

            // Plots aimants (avant pour façade + latéraux pour couvercle)
            closure_magnet_box_add(inner_w, inner_d, wall_t, box_h, pip_gap, magnet_d, magnet_h);

            // 2 pions coniques de centrage du couvercle sur la paroi arrière
            for (sx = [-1, 1]) {
                translate([sx * (outer_w * 0.25), inner_d + backing_t / 2, box_h])
                    cylinder(h = 1.6, r1 = 1.6, r2 = 0.9, $fn = 24);
            }
        }

        // Chanfrein d'accès avant sur le fond pour saisir le dernier gabarit
        translate([-inner_w / 2 + 14, 1.0, bottom_t - 0.8])
            rotate([-6, 0, 0])
                cube([inner_w - 28, 7, 2]);

        // Gravure du 2nd texte ("乃衣美" + furigana Katakana "ノエミ")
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
                c2_h = min(box_h * 0.62, max(10.0, label2_size * (has_f2 ? 2.40 : 1.65)));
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

        // Poches aimants sur le corps
        closure_magnet_box_sub(inner_w, inner_d, wall_t, box_h, pip_gap, magnet_d, magnet_h);

        // 3 logements ronds borgnes (cachés par dessous et devant, z = 0.6..bottom_t)
        for (px = [-40, 0, 40]) {
            translate([px, -1.4, 0.6])
                cylinder(h = bottom_t - 0.55, d = 2.8, $fn = 28);
        }
    }
}

// ============================================================================
// 2. Façade avant coulissante (imprimée à plat, zéro surplomb, zéro pont)
// ============================================================================
module front_wall_closed() {
    fw_w = inner_w - 2 * pip_gap;
    fw_z_start = bottom_t + 0.1;
    fw_h = box_h - fw_z_start - 0.3;
    has_f1 = (label_furigana != "");
    cartouche_w = min(fw_w * 0.70, max(24.0, label_size * len(label_text) * 2.0));
    cartouche_h = min(fw_h * 0.64, max(10.0, label_size * (has_f1 ? 2.40 : 1.65)));
    cartouche_z = fw_z_start + fw_h / 2;

    difference() {
        union() {
            // Panneau Kumiko en bas-relief vers -Y (sur le dessus quand imprimé à plat)
            translate([0, 0, fw_z_start + fw_h / 2])
                rotate([90, 0, 0])
                    kumiko_panel(
                        fw_w, fw_h,
                        backing_t, relief_t,
                        kumiko_cell_s, kumiko_rib_w, kumiko_frame_w,
                        deboss = false
                    );

            // Plaque de base du cartouche
            if (show_label) {
                translate([0, -backing_t / 2, cartouche_z])
                    cube([cartouche_w, backing_t, cartouche_h], center = true);
            }

            // Renforts pleins aux 2 angles pour sceller le fond des poches aimants
            closure_magnet_front_add(inner_w, wall_t, box_h, pip_gap, magnet_d, magnet_h);
        }

        // Évidement du relief Asanoha dans la zone du cartouche
        if (show_label) {
            translate([0, -backing_t - relief_t / 2 - 0.1, cartouche_z])
                cube([cartouche_w - 2.0, relief_t + 0.2, cartouche_h - 2.0], center = true);
        }

        // Poches aimants encastrées à plat dans la façade
        closure_magnet_front_sub(inner_w, wall_t, box_h, pip_gap, magnet_d, magnet_h);
    }

    // 3 goupilles rondes / tétines sous la façade avant (centrées en y=-1.2 -> z_min=0 à plat)
    for (px = [-40, 0, 40]) {
        translate([px, -1.2, fw_z_start]) {
            rotate([180, 0, 0]) {
                cylinder(h = 1.1, d = 2.4, $fn = 28);
                translate([0, 0, 1.1])
                    cylinder(h = 0.5, d1 = 2.4, d2 = 1.6, $fn = 28);
            }
        }
    }

    // Cadre et texte "刺し子" + furigana "さしこ" en relief sur le cartouche
    if (show_label) {
        f1_size = max(3.1, label_size * 0.42);
        translate([0, -backing_t + 0.05, cartouche_z])
            rotate([90, 0, 0])
                linear_extrude(height = relief_t + 0.05) {
                    difference() {
                        square([cartouche_w, cartouche_h], center = true);
                        square([cartouche_w - 2.4, cartouche_h - 2.4], center = true);
                    }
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

// ============================================================================
// 3. Couvercle amovible aimanté (imprimé à plat, relief sur le dessus)
// ============================================================================
module lid_closed() {
    lid_y_start = -wall_t;
    lid_y_end = inner_d + wall_t;
    lid_d = lid_y_end - lid_y_start;
    lid_cy = (lid_y_start + lid_y_end) / 2;

    difference() {
        union() {
            // Panneau Kumiko complet en relief sur le dessus (z = box_h + 0.2 .. box_h + wall_t)
            translate([0, lid_cy, box_h + 0.2])
                kumiko_panel(
                    outer_w, lid_d,
                    backing_t - 0.2, relief_t,
                    kumiko_cell_s, kumiko_rib_w, kumiko_frame_w
                );

            // Renforts pleins côté plateau pour sceller le fond des poches aimants
            closure_magnet_lid_add(inner_w, inner_d, wall_t, box_h, pip_gap, magnet_d);
        }

        // Poches aimants sur la face inférieure du couvercle (z = 0 sur le plateau)
        closure_magnet_lid_sub(inner_w, inner_d, wall_t, box_h, pip_gap, magnet_d, magnet_h);

        // Trous borgnes de centrage pour les 2 pions arrière de la boîte
        for (sx = [-1, 1]) {
            translate([sx * (outer_w * 0.25), inner_d + backing_t / 2, box_h + 0.15])
                cylinder(h = 2.0, r1 = 2.0, r2 = 1.2, $fn = 24);
        }
    }
}

// ============================================================================
// Modules de positionnement (impression à plat vs aperçu coffret)
// ============================================================================
module placed_front_wall() {
    if (print_layout) {
        y_off = (render_part == "front") ? 0 : -(box_h + 12);
        translate([0, y_off, 0])
            rotate([-90, 0, 0])
                front_wall_closed();
    } else {
        translate([0, -0.2 - preview_front_pull, 0])
            front_wall_closed();
    }
}

module placed_lid() {
    if (print_layout) {
        x_off = (render_part == "lid") ? 0 : outer_w + 15;
        y_off = (render_part == "lid") ? -y_mid : 0;
        translate([x_off, y_off, -(box_h + 0.2)])
            lid_closed();
    } else {
        translate([0, 0, preview_lid_lift])
            lid_closed();
    }
}

// ============================================================================
// Assemblage final
// ============================================================================
if (render_part == "all" || render_part == "base")
    base_box();

if (render_part == "all" || render_part == "front")
    placed_front_wall();

if (render_part == "all" || render_part == "lid")
    placed_lid();
