
// ============================================================
// 6-Button Arcade Controller Enclosure
// One-piece TOP/BODY with button holes + removable BOTTOM plate
//
// Designed for:
// - Arduino Pro Micro ATmega32U4
// - 6 standard 30mm HAPP arcade buttons
// - 28mm button cutouts
// - Shared ground wiring
//
// Units: millimeters
// ============================================================

$fn = 96;

// ----------------------------
// Export selector
// ----------------------------
// Options:
// "assembly"     = show body and bottom plate separated
// "body"         = export top/body shell only
// "bottom_plate" = export removable bottom plate only
part = "assembly";

// ----------------------------
// Main dimensions
// ----------------------------
box_length = 183;        // ~7.2 inches
box_width  = 127;        // ~5.0 inches
box_height = 76.2;       // 3.0 inches overall body height

wall = 3;
top_thickness = 4;
corner_radius = 10;

// ----------------------------
// Button dimensions/layout
// ----------------------------
button_hole_diameter = 28.0;

// Optional small chamfer/visual bevel around holes
button_bevel_diameter = 31.0;
button_bevel_depth = 1.2;

button_spacing_x = 50;
button_spacing_y = 45;

button_origin_x = box_length / 2;
button_origin_y = box_width  / 2;

// ----------------------------
// Bottom plate
// ----------------------------
bottom_plate_thickness = 4;
bottom_plate_inset = 5;       // plate sits inside bottom opening
bottom_plate_clearance = 0.35;

// Screw holes/bosses
screw_boss_diameter = 11;
screw_hole_diameter = 3.0;    // good for M3 clearance / self-tapping pilot depending print
screw_head_recess_diameter = 6.5;
screw_head_recess_depth = 2;
screw_offset = 14;

// ----------------------------
// USB cutout
// ----------------------------
usb_cutout_width = 15;
usb_cutout_height = 10;
usb_cutout_z = 24;            // height from bottom
usb_cutout_y_extra = 5;

// ----------------------------
// Pro Micro tapedown tray
// ----------------------------
tray_x = 40;
tray_y = 23;
tray_h = 3;

tray_wall_t = 2;
tray_wall_h = 7;

// Position near rear USB opening
tray_pos_x = box_length / 2 - tray_x / 2;
tray_pos_y = 18;

// ----------------------------
// Rubber foot recesses on bottom plate
// ----------------------------
foot_diameter = 13;
foot_recess_depth = 1.2;
foot_offset = 18;


// ============================================================
// Utility modules
// ============================================================

module rounded_rect_2d(l, w, r) {
    hull() {
        for (x = [r, l-r])
        for (y = [r, w-r])
            translate([x, y])
                circle(r = r);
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
            button_origin_x + i * button_spacing_x,
            button_origin_y + j * button_spacing_y,
            0
        ])
            children();
}


// ============================================================
// Main body/top shell
// ============================================================

module body_shell() {
    difference() {
        // Solid rounded outer body
        rounded_box(box_length, box_width, box_height, corner_radius);

        // Hollow internal cavity from bottom, leaving solid top thickness
        translate([wall, wall, -1])
            rounded_box(
                box_length - 2*wall,
                box_width  - 2*wall,
                box_height - top_thickness + 1,
                max(corner_radius - wall, 1)
            );

        // SIX BUTTON HOLES THROUGH THE TOP SURFACE
        // These are cut from above down through the top.
        button_positions()
            translate([0, 0, box_height - top_thickness - 2])
                cylinder(
                    h = top_thickness + 6,
                    d = button_hole_diameter
                );

        // Small top bevel/recess around button holes for a cleaner production look
        button_positions()
            translate([0, 0, box_height - button_bevel_depth])
                cylinder(
                    h = button_bevel_depth + 0.2,
                    d1 = button_bevel_diameter,
                    d2 = button_hole_diameter
                );

        // USB cutout in rear wall
        translate([
            box_length/2 - usb_cutout_width/2,
            -usb_cutout_y_extra,
            usb_cutout_z
        ])
            cube([
                usb_cutout_width,
                wall + usb_cutout_y_extra + 1,
                usb_cutout_height
            ]);

        // Screw holes into bosses from bottom
        for (x = [screw_offset, box_length - screw_offset])
        for (y = [screw_offset, box_width - screw_offset]) {
            translate([x, y, -1])
                cylinder(h = box_height, d = screw_hole_diameter);
        }
    }

    // Internal screw bosses
    for (x = [screw_offset, box_length - screw_offset])
    for (y = [screw_offset, box_width - screw_offset]) {
        translate([x, y, 0])
            difference() {
                cylinder(
                    h = box_height - top_thickness - 2,
                    d = screw_boss_diameter
                );
                translate([0, 0, -1])
                    cylinder(
                        h = box_height,
                        d = screw_hole_diameter
                    );
            }
    }

    // Pro Micro tray for double-sided tape
    promicro_tray();
}


// ============================================================
// Pro Micro tape tray
// ============================================================

module promicro_tray() {
    // Raised tapedown platform
    translate([tray_pos_x, tray_pos_y, wall])
        cube([tray_x, tray_y, tray_h]);

    // Left retention wall
    translate([tray_pos_x, tray_pos_y, wall])
        cube([tray_wall_t, tray_y, tray_wall_h]);

    // Right retention wall
    translate([tray_pos_x + tray_x - tray_wall_t, tray_pos_y, wall])
        cube([tray_wall_t, tray_y, tray_wall_h]);

    // Back retention wall
    translate([tray_pos_x, tray_pos_y + tray_y - tray_wall_t, wall])
        cube([tray_x, tray_wall_t, tray_wall_h]);
}


// ============================================================
// Removable bottom plate
// ============================================================

module bottom_plate() {
    plate_l = box_length - 2*bottom_plate_inset - bottom_plate_clearance;
    plate_w = box_width  - 2*bottom_plate_inset - bottom_plate_clearance;
    plate_r = max(corner_radius - bottom_plate_inset, 1);

    difference() {
        translate([
            bottom_plate_inset + bottom_plate_clearance/2,
            bottom_plate_inset + bottom_plate_clearance/2,
            0
        ])
            rounded_box(
                plate_l,
                plate_w,
                bottom_plate_thickness,
                plate_r
            );

        // Screw clearance holes
        for (x = [screw_offset, box_length - screw_offset])
        for (y = [screw_offset, box_width - screw_offset]) {
            translate([x, y, -1])
                cylinder(
                    h = bottom_plate_thickness + 2,
                    d = screw_hole_diameter + 0.5
                );
        }

        // Screw head recesses on outside/bottom face
        for (x = [screw_offset, box_length - screw_offset])
        for (y = [screw_offset, box_width - screw_offset]) {
            translate([x, y, -0.1])
                cylinder(
                    h = screw_head_recess_depth,
                    d = screw_head_recess_diameter
                );
        }

        // Rubber foot recesses
        for (x = [foot_offset, box_length - foot_offset])
        for (y = [foot_offset, box_width - foot_offset]) {
            translate([x, y, bottom_plate_thickness - foot_recess_depth])
                cylinder(
                    h = foot_recess_depth + 0.2,
                    d = foot_diameter
                );
        }
    }
}


// ============================================================
// Render selector
// ============================================================

if (part == "body") {
    body_shell();
}
else if (part == "bottom_plate") {
    bottom_plate();
}
else {
    // Body in normal position
    body_shell();

    // Bottom plate shown below/offset so you can see it is removable
    translate([0, 0, -12])
        bottom_plate();
}
