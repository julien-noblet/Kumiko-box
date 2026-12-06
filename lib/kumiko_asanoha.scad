// ============================================================================
// Module Kumiko Asanoha (Feuille de chanvre) - Bas-relief & Gravure
// ============================================================================
// Génère un panneau rectangulaire (w x h) dans le plan XY (épaisseur selon Z)
// avec un cadre périphérique et un motif Asanoha en relief ou en creux.
// ============================================================================

// Segment 2D arrondi entre deux points p1 et p2 d'épaisseur rib_w
module _kumiko_rib_2d(p1, p2, rib_w) {
    hull() {
        translate(p1) circle(d = rib_w, $fn = 12);
        translate(p2) circle(d = rib_w, $fn = 12);
    }
}

// Cellule triangulaire équilatérale Asanoha (orientée verticalement pour
// limiter les porte-à-faux lors de l'impression verticale)
module _asanoha_triangle_2d(s, rib_w, inverted = false) {
    h = s * sqrt(3) / 2;
    A = inverted ? [0, h] : [0, 0];
    B = inverted ? [s, h] : [s, 0];
    C = inverted ? [s / 2, 0] : [s / 2, h];
    G = (A + B + C) / 3;
    M_AB = (A + B) / 2;
    M_BC = (B + C) / 2;
    M_CA = (C + A) / 2;

    // Arêtes du triangle
    _kumiko_rib_2d(A, B, rib_w);
    _kumiko_rib_2d(B, C, rib_w);
    _kumiko_rib_2d(C, A, rib_w);

    // Rayons vers les sommets
    _kumiko_rib_2d(G, A, rib_w);
    _kumiko_rib_2d(G, B, rib_w);
    _kumiko_rib_2d(G, C, rib_w);

    // Rayons vers les milieux des côtés
    _kumiko_rib_2d(G, M_AB, rib_w);
    _kumiko_rib_2d(G, M_BC, rib_w);
    _kumiko_rib_2d(G, M_CA, rib_w);
}

// Motif Asanoha 2D centré en (0, 0) couvrant une zone (w x h)
module kumiko_asanoha_pattern_2d(w, h, cell_s = 22, rib_w = 1.4, frame_w = 4.0) {
    tri_h = cell_s * sqrt(3) / 2;
    cols = ceil(w / cell_s) + 2;
    rows = ceil(h / tri_h) + 2;

    // Cadre extérieur
    difference() {
        square([w, h], center = true);
        square([max(1, w - 2 * frame_w), max(1, h - 2 * frame_w)], center = true);
    }

    // Grille Asanoha découpée proprement à l'intérieur du cadre
    intersection() {
        square([max(1, w - 2 * frame_w + 0.5), max(1, h - 2 * frame_w + 0.5)], center = true);
        // Rotation 90° pour éviter les longs ponts horizontaux en impression verticale
        rotate([0, 0, 90])
        translate([-cols * cell_s / 2, -rows * tri_h / 2])
        for (r = [0 : rows - 1]) {
            x_shift = (r % 2 == 1) ? cell_s / 2 : 0;
            for (c = [-1 : cols]) {
                translate([c * cell_s + x_shift, r * tri_h]) {
                    _asanoha_triangle_2d(cell_s, rib_w, inverted = false);
                    translate([cell_s / 2, 0])
                        _asanoha_triangle_2d(cell_s, rib_w, inverted = true);
                }
            }
        }
    }
}

// Panneau Kumiko 3D complet :
// - base_t : épaisseur du fond plein
// - relief_t : épaisseur du relief Asanoha
// - deboss : si true, grave le motif dans la face z=0 (utile pour les faces posées sur le plateau)
module kumiko_panel(
    w, h,
    base_t = 2.0,
    relief_t = 1.2,
    cell_s = 22,
    rib_w = 1.4,
    frame_w = 4.0,
    deboss = false
) {
    if (deboss) {
        // Face posée sur le plateau : gravure nette de depth = relief_t sur z = 0
        difference() {
            translate([-w / 2, -h / 2, 0])
                cube([w, h, base_t + relief_t]);
            // On évide les triangles entre les nervures pour laisser les nervures en relief au niveau du plateau
            translate([0, 0, -0.05])
            linear_extrude(height = relief_t + 0.05)
            difference() {
                square([w - 2 * frame_w, h - 2 * frame_w], center = true);
                kumiko_asanoha_pattern_2d(w, h, cell_s, rib_w, frame_w);
            }
        }
    } else {
        // Bas-relief classique sur le dessus (z = base_t .. base_t + relief_t)
        translate([-w / 2, -h / 2, 0])
            cube([w, h, base_t]);
        translate([0, 0, base_t - 0.05])
            linear_extrude(height = relief_t + 0.05)
                kumiko_asanoha_pattern_2d(w, h, cell_s, rib_w, frame_w);
    }
}
