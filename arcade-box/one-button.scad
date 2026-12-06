
// ============================================================
// Compact 6-Button Arcade Controller Enclosure
// Fixed bottom shell + removable TOP lid with 6 button holes
// Corner triangular screw tabs for lid attachment
//
// Units: millimeters
// ============================================================

$fn = 96;

// Export selector: "assembly", "shell", "top_lid"
part = "assembly";

// ----------------------------
// Compact body dimensions
// ----------------------------
button_hole_diameter = 28.0;
button_spacing_x = 38;
button_spacing_y = 38;
edge_margin = 30;

box_length = 2 * edge_margin; // 116mm
box_width  = 2 * edge_margin; // 78mm
box_height = 76.2; // 3 inches total assembled height

wall = 3;
bottom_thickness = 4;
lid_thickness = 4;
corner_radius = 8;
inside_corner_radius = max(corner_radius - wall, 1);

// Lid fit
lid_lip_depth = 6;
lid_lip_clearance = 0.35;

// Button-hole cosmetic bevel
button_bevel_diameter = 31;
button_bevel_depth = 1.2;

// ----------------------------
// Corner triangular screw tabs for TOP lid
// ----------------------------
corner_tab_leg = 28;
corner_tab_thickness = 6;
screw_offset = 11;
screw_hole_diameter = 2.8;     // pilot hole in shell tabs
lid_screw_clearance = 3.4;     // clearance through lid
screw_head_recess_diameter = 6.5;
screw_head_recess_depth = 2;

// Average of outside and inside corner radii
tab_corner_radius = corner_radius;

// Place screw tabs near the top opening so lid screws bite into them
corner_tab_z = box_height - lid_thickness - corner_tab_thickness - lid_lip_depth - 0.1;

// ----------------------------
// USB cutout
// ----------------------------
usb_cutout_width = 9;
usb_cutout_height = 3.3;
usb_cutout_radius = 1.4;
usb_cutout_z = 14;

// ----------------------------
// Pro Micro tapedown tray
// ----------------------------
tray_x = 40;
tray_y = 23;
tray_h = 3;
tray_wall_t = 2;
tray_wall_h = 7;

tray_pos_x = box_length / 2 - tray_x / 2;
tray_pos_y = 9;

// ----------------------------
// Helpers
// ----------------------------
module rounded_rect_2d(l, w, r) {
    hull() {
        for (x = [r, l-r])
        for (y = [r, w-r])
            translate([x, y]) circle(r = r);
    }
}

module rounded_box(l, w, h, r) {
    linear_extrude(height = h)
        rounded_rect_2d(l, w, r);
}

module button_positions() {
    for (i = [-1, 0, 1])
    for (j = [-0.5, 0.5])
        translate([
            box_length / 2 + i * button_spacing_x,
            box_width  / 2 + j * button_spacing_y,
            0
        ])
            children();
}

// ----------------------------
// Removable top lid with button holes
// ----------------------------
module top_lid() {
    difference() {
        union() {
            // Main top plate
            translate([0, 0, box_height - lid_thickness])
                rounded_box(box_length, box_width, lid_thickness, corner_radius);

            // Underside alignment lip that fits inside shell opening
            translate([
                wall + lid_lip_clearance,
                wall + lid_lip_clearance,
                box_height - lid_thickness - lid_lip_depth
            ])
                rounded_box(
                    box_length - 2*(wall + lid_lip_clearance),
                    box_width  - 2*(wall + lid_lip_clearance),
                    lid_lip_depth,
                    max(inside_corner_radius - lid_lip_clearance, 1)
                );
        }

        // Make the underside lip a perimeter lip instead of a solid plug
        translate([
            wall*2 + lid_lip_clearance,
            wall*2 + lid_lip_clearance,
            box_height - lid_thickness - lid_lip_depth - 1
        ])
            rounded_box(
                box_length - 2*(wall*2 + lid_lip_clearance),
                box_width  - 2*(wall*2 + lid_lip_clearance),
                lid_lip_depth + 2,
                max(inside_corner_radius - wall - lid_lip_clearance, 1)
            );

        // 6 top button cutouts
        button_positions()
            translate([0, 0, box_height - lid_thickness - 2])
                cylinder(h = lid_thickness + lid_lip_depth + 6, d = button_hole_diameter);

        // Bevels around holes on lid top
        button_positions()
            translate([0, 0, box_height - button_bevel_depth])
                cylinder(
                    h = button_bevel_depth + 0.3,
                    d1 = button_bevel_diameter,
                    d2 = button_hole_diameter
                );

        // Lid screw clearance holes
        corner_screw_holes(lid_screw_clearance, box_height - lid_thickness - lid_lip_depth - 1, lid_thickness + lid_lip_depth + 2);

        // Screw head recesses on top
        for (x = [screw_offset, box_length - screw_offset])
        for (y = [screw_offset, box_width - screw_offset])
            translate([x, y, box_height - screw_head_recess_depth + 0.1])
                cylinder(h = screw_head_recess_depth + 0.2, d = screw_head_recess_diameter);
    }
}

// ----------------------------
// Render selector
// ----------------------------
top_lid();
