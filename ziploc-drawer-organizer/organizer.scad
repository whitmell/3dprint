// Ziploc drawer organizer. Dimensions in mm. F6 to render, then export.
// part: assembly, G1, G2, S1, S2, S3, S4, gallon_lid, small_lid, tray_corner_support
part = "assembly";
show_lids = false;
show_corner_supports = true;
inch = 25.4;

// Measure drawer and plywood before committing to the full print.
overall_height = 4 * inch;
plywood = 0.25 * inch;
gallon_depth = 5.5 * inch;
small_depth = 13.25 * inch;
quart_split = 5 * inch;  // Outside front edge to center of first divider
drawer_clearance = 2;   // Fit allowance per drawer edge, used by fit checks
module_gap = 2;        // Air gap between the independent modules in the layout
drawer_width = 0;      // 0 skips check. Modules shown front-to-back.
drawer_depth = 0;
drawer_height = 0;
mounting_tape = 0;     // Enter compressed thickness for vertical fit check

gallon_clear = 11.125 * inch;
small_clear = 8.75 * inch;
wall = 2.4;
base = 3.2;
rim = 1.2;
lid_gap = 0.35;       // Per edge
key_depth = 8;
key_width = 18;
glue_gap = 0.20;      // Per side of keys and at their tips
slot_width = 1 * inch;
gallon_slot_length = 8 * inch;
small_slot_length = 6 * inch;
corner_support_leg = 12;
corner_support_height = 5;

w = gallon_clear + 2*wall;
divider = wall + small_clear;
xs = divider + wall/2;
ys = quart_split;
snack_split = (ys + small_depth)/2;
seat = overall_height - plywood;
lid_inset = rim + lid_gap;
eps = 0.01;

assert(0 < rim && rim + lid_gap < wall);
assert(base > 0 && seat > base && plywood > 0);
assert(w - divider - 2*wall > key_width + 2*glue_gap);
assert(ys > base + wall && small_depth > ys + 4*wall);
assert(!drawer_width || drawer_width >= w + 2*drawer_clearance,
       "Insufficient drawer width");
assert(!drawer_depth || drawer_depth >= gallon_depth + small_depth + module_gap + 2*drawer_clearance,
       "Insufficient drawer depth");
assert(!drawer_height || drawer_height >= overall_height + mounting_tape + drawer_clearance,
       "Insufficient drawer height");

module block(x0, x1, y0, y1, z0, z1) {
    translate([x0,y0,z0]) cube([x1-x0,y1-y0,z1-z0]);
}

module tray(d, small) {
    difference() {
        cube([w,d,overall_height]);
        block(wall,w-wall,wall,d-wall,base,seat+eps);
        block(rim,w-rim,rim,d-rim,seat,overall_height+eps);
    }
    if (small) {
        block(divider,divider+wall,wall-eps,d-wall+eps,base-eps,seat);
        for (y = [ys,snack_split])
            block(wall-eps,divider+eps,y-wall/2,y+wall/2,base-eps,seat);
    }
}

// Keys are integrated into the floor and print flat. Lower-coordinate
// pieces carry the keys. Matching sockets have clearance for adhesive.
module key(axis, seam, center, socket=false) {
    fit = socket ? glue_gap : 0;
    reach = key_depth + fit;
    half = key_width/2 + fit;
    translate(axis == "x" ? [seam,center,0] : [center,seam,0])
        rotate([0,0,axis == "x" ? 0 : 90])
            block(-eps,reach,-half,half,socket ? -eps : 0,base+(socket ? eps : 0));
}

module segment(small, left, front=true) {
    d = small ? small_depth : gallon_depth;
    split = small ? xs : w/2;
    x0 = left ? 0 : split;
    x1 = left ? split : w;
    y0 = !small || front ? 0 : ys;
    y1 = small && front ? ys : d;
    centers = !small ? [0.28*d,0.72*d] :
        (front ? [0.30*ys,0.70*ys] :
         [ys+0.27*(d-ys),ys+0.73*(d-ys)]);
    cross_centers = left ? [0.27*xs,0.73*xs] : [(xs+w)/2];

    translate([-x0,-y0,0]) difference() {
        union() {
            intersection() {
                tray(d,small);
                block(x0,x1,y0,y1,-eps,overall_height+eps);
            }
            if (left)
                for (y = centers) key("x",split,y);
            if (small && front)
                for (x = cross_centers) key("y",ys,x);
        }
        if (!left)
            for (y = centers) key("x",split,y,true);
        if (small && !front)
            for (x = cross_centers) key("y",ys,x,true);
    }
}

module slot(length) {
    assert(length >= slot_width);
    hull()
        for (x = [-(length-slot_width)/2,(length-slot_width)/2])
            translate([x,0]) circle(d=slot_width,$fn=64);
}

// Lid geometry uses the module's outside front-left corner as origin.
module lid(d, small) {
    difference() {
        translate([lid_inset,lid_inset])
            square([w-2*lid_inset,d-2*lid_inset]);
        if (small)
            for (y = [(wall+ys-wall/2)/2,(ys+snack_split)/2,
                      (snack_split+wall/2+d-wall)/2])
                translate([wall+small_clear/2,y]) slot(small_slot_length);
        else
            translate([w/2,d/2]) slot(gallon_slot_length);
    }
}

module tray_corner_support() {
    assert(corner_support_leg > 0 && corner_support_height > 0);
    linear_extrude(corner_support_height)
        polygon([[0,0],[corner_support_leg,0],[0,corner_support_leg]]);
}

module fitted_corner_supports(d) {
    for (right = [0,1], rear = [0,1])
        color("steelblue")
            translate([right ? w-wall : wall, rear ? d-wall : wall,
                       seat-corner_support_height])
                scale([right ? -1 : 1,rear ? -1 : 1,1])
                    tray_corner_support();
}

if (part == "assembly") {
    tray(gallon_depth,false);
    translate([0,gallon_depth+module_gap,0]) tray(small_depth,true);
    if (show_corner_supports) {
        fitted_corner_supports(gallon_depth);
        translate([0,gallon_depth+module_gap,0]) fitted_corner_supports(small_depth);
    }
    if (show_lids) {
        color("burlywood") translate([0,0,seat])
            linear_extrude(plywood) lid(gallon_depth,false);
        color("burlywood") translate([0,gallon_depth+module_gap,seat])
            linear_extrude(plywood) lid(small_depth,true);
    }
} else if (part == "G1") segment(false,true);
else if (part == "G2") segment(false,false);
else if (part == "S1") segment(true,true,true);
else if (part == "S2") segment(true,true,false);
else if (part == "S3") segment(true,false,false);
else if (part == "S4") segment(true,false,true);
else if (part == "gallon_lid") lid(gallon_depth,false);
else if (part == "small_lid") lid(small_depth,true);
else if (part == "tray_corner_support") tray_corner_support();
else assert(false,str("Unknown part: ",part));
