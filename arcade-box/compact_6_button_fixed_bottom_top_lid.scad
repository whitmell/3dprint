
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

box_length = (2 * button_spacing_x) + (2 * edge_margin); // 116mm
box_width  = (1 * button_spacing_y) + (2 * edge_margin); // 78mm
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

module corner_triangle_2d(o) {
    if (o == 0)
        polygon(points=[[0,0], [corner_tab_leg,0], [0,corner_tab_leg]]);
    else if (o == 1)
        polygon(points=[[box_length,0], [box_length-corner_tab_leg,0], [box_length,corner_tab_leg]]);
    else if (o == 2)
        polygon(points=[[0,box_width], [corner_tab_leg,box_width], [0,box_width-corner_tab_leg]]);
    else
        polygon(points=[[box_length,box_width], [box_length-corner_tab_leg,box_width], [box_length,box_width-corner_tab_leg]]);
}

module corner_triangle_tab_rounded(o) {
    intersection() {
        linear_extrude(height = corner_tab_thickness)
            corner_triangle_2d(o);

        rounded_box(box_length, box_width, corner_tab_thickness, tab_corner_radius);
    }
}

module corner_triangle_tabs_solid() {
    for (o = [0:3])
        translate([0, 0, corner_tab_z])
            corner_triangle_tab_rounded(o);
}

module corner_screw_holes(d, zStart, h) {
    for (x = [screw_offset, box_length - screw_offset])
    for (y = [screw_offset, box_width - screw_offset])
        translate([x, y, zStart])
            cylinder(h = h, d = d);
}

module promicro_tray_solid() {
    translate([tray_pos_x, tray_pos_y, bottom_thickness])
        cube([tray_x, tray_y, tray_h]);

    translate([tray_pos_x, tray_pos_y, bottom_thickness])
        cube([tray_wall_t, tray_y, tray_wall_h]);

    translate([tray_pos_x + tray_x - tray_wall_t, tray_pos_y, bottom_thickness])
        cube([tray_wall_t, tray_y, tray_wall_h]);

    translate([tray_pos_x, tray_pos_y + tray_y - tray_wall_t, bottom_thickness])
        cube([tray_x, tray_wall_t, tray_wall_h]);
}

// ----------------------------
// Fixed-bottom shell, open at top
// ----------------------------
module shell() {
    difference() {
        union() {
            difference() {
                rounded_box(box_length, box_width, box_height - lid_thickness, corner_radius);

                // Hollow interior from top, leaving fixed bottom intact.
                translate([wall, wall, bottom_thickness])
                    rounded_box(
                        box_length - 2*wall,
                        box_width  - 2*wall,
                        box_height,
                        inside_corner_radius
                    );

                translate([
                    box_length / 2 - usb_cutout_width / 2,
                    wall,
                    usb_cutout_z
                ])
                    rotate([90, 0, 0])
                        rounded_box(usb_cutout_width, usb_cutout_height, wall + 2, usb_cutout_radius);
                    //cube([usb_cutout_width, wall + 2, usb_cutout_height]);
            }
            
            // USB cutout on rear wall
                

            // Lid screw tabs remain solid near top corners
            corner_triangle_tabs_solid();

            // Pro Micro tape tray on fixed bottom
            promicro_tray_solid();
        }

        // Pilot holes downward into the top corner tabs
        corner_screw_holes(screw_hole_diameter, corner_tab_z - 1, corner_tab_thickness + 2);
    }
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
if (part == "shell") {
    shell();
}
else if (part == "top_lid") {
    top_lid();
}
else {
    shell();

    // Show lid slightly lifted for preview
    translate([0, 0, 10])
        top_lid();
}
