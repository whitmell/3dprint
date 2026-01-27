// Parametric 9g servo dropper (Option 1): mount bracket + horn-mounted pin arm
// Units: mm
// Export:
//  - Bracket: set part="bracket", Render (F6), File -> Export -> STL
//  - Pin arm: set part="pinarm", Render (F6), File -> Export -> STL

part = "pinarm"; // "bracket" or "pinarm"

// ------------------------
// Servo / fit parameters
// ------------------------
servoBodyLen = 23.2;
servoBodyWid = 12.2;
servoBodyHgt = 24.0;

clearXY = 0.30;  // clearance per side
clearZ  = 0.30;  // vertical clearance

// Ears (tabs) and holes
earsOverallLen = 32.0;     // tip-to-tip including ears (typical 9g)
earThickness   = 2.0;
earSlotClear   = 0.20;

earHoleSpacing = 28.0;     // center-to-center (typical 9g)
earHoleDia     = 2.2;      // bracket clearance
earShelfZTop   = 18.0;     // from servo bottom to top of ear shelf (VERIFY on your servo)
earSlotDepth   = 3.0;
earSlotLen     = 6.0;

// ------------------------
// Bracket parameters
// ------------------------
wall = 2.0;
base = 2.5;

cableNotchW = 6.0;
cableNotchH = 3.0;

windowX = 14.0;
windowZ = 14.0;
windowRib = 3.0;

// Hook ledge (for Option 1)
hookLedgeW = 10.0;     // width (Y)
hookLedgeD = 7.0;      // depth (X forward)
hookLipH   = 1.5;      // anti-vibration lip height
hookHgtFromBase = 2.0; // ledge vertical placement above bracket bottom

// Pin gate relationship
pinClearFromLedge = 0.5;   // pin sits slightly below ledge top when "closed"

// ------------------------
// Pin arm parameters (mounts to INCLUDED servo horn)
// ------------------------
armPlateT = 3.0;
armLen    = 30.0; // from horn center outward
armWid    = 10.0;
rootFilletR = 3.0;

// Horn interface (universal slots)
centerClearDia = 6.0;
slotW = 2.2;
slotL = 6.0;
slotR1 = 8.0;
slotR2 = 12.0;

// Pin at tip
pinDia = 2.0;          // metal pin nominal
pinHoleDia = 2.2;      // print clearance
pinRadiusFromCenter = 24.0;
pinCollarOD = 5.0;
pinCollarT  = 2.0;

// ------------------------
// Derived dimensions
// ------------------------
pocketLen = servoBodyLen + 2*clearXY;
pocketWid = servoBodyWid + 2*clearXY;
pocketHgt = servoBodyHgt + clearZ;

outerLen = pocketLen + 2*wall;
outerWid = pocketWid + 2*wall;
outerHgt = pocketHgt + base;

// Place origin at bracket center on XY, bottom at Z=0
// Pocket centered on XY, starts at Z=base

if (part == "bracket") {
  bracket();
} else if (part == "pinarm") {
  pinarm();
} else {
  echo("Set part to \"bracket\" or \"pinarm\"");
}

// ------------------------
// Modules
// ------------------------

module bracket() {
  difference() {
    union() {
      // Main body block
      translate([-outerLen/2, -outerWid/2, 0])
        cube([outerLen, outerWid, outerHgt], center=false);

      // Hook ledge (front face, centered)
      // Front = +X direction
      hookZ = base + hookHgtFromBase;
      translate([outerLen/2 - wall, -hookLedgeW/2, hookZ])
        cube([hookLedgeD, hookLedgeW, 3.0], center=false);

      // Hook lip (small ridge at outer edge of ledge)
      translate([outerLen/2 - wall + hookLedgeD - 1.0, -hookLedgeW/2, hookZ + 3.0])
        cube([1.0, hookLedgeW, hookLipH], center=false);
    }

    // Servo pocket cutout
    translate([-pocketLen/2, -pocketWid/2, base])
      cube([pocketLen, pocketWid, pocketHgt], center=false);

    // Ear slots (left/right) - cut into side walls at ear height
    earSlotZ = base + earShelfZTop - (earThickness + earSlotClear)/2;
    earSlotH = earThickness + earSlotClear;

    // Left side slot
    translate([-earsOverallLen/2, -(pocketWid/2 + wall), earSlotZ])
      cube([earSlotLen, earSlotDepth, earSlotH], center=false);

    translate([earsOverallLen/2 - earSlotLen, -(pocketWid/2 + wall), earSlotZ])
      cube([earSlotLen, earSlotDepth, earSlotH], center=false);

    // Right side slot
    translate([-earsOverallLen/2, (pocketWid/2 + wall - earSlotDepth), earSlotZ])
      cube([earSlotLen, earSlotDepth, earSlotH], center=false);

    translate([earsOverallLen/2 - earSlotLen, (pocketWid/2 + wall - earSlotDepth), earSlotZ])
      cube([earSlotLen, earSlotDepth, earSlotH], center=false);

    // Ear screw through-holes (left/right along X) - go through entire bracket width (Y)
    holeZ = base + earShelfZTop - earSlotH/2;
    for (sx = [-earHoleSpacing/2, earHoleSpacing/2]) {
      translate([sx, 0, holeZ])
        rotate([90,0,0])
          cylinder(h=outerWid+2, d=earHoleDia, center=true, $fn=48);
    }

    // Cable notch (rear-bottom)
    // Rear = -X direction
    translate([-outerLen/2, -cableNotchW/2, 0])
      cube([wall + 1.0, cableNotchW, base + cableNotchH], center=false);

    // Side windows to reduce weight
    // Left window
    translate([-windowX/2, -outerWid/2 + windowRib, base + (pocketHgt - windowZ)/2])
      cube([windowX, wall + pocketWid + wall - 2*windowRib, windowZ], center=false);

    // Keep ribs by limiting window depth into walls:
    // Re-cut to only remove from side walls area (do two cuts, one per wall)
    // Left wall
    translate([-windowX/2, -outerWid/2, base + (pocketHgt - windowZ)/2])
      cube([windowX, wall, windowZ], center=false);
    // Right wall
    translate([-windowX/2, outerWid/2 - wall, base + (pocketHgt - windowZ)/2])
      cube([windowX, wall, windowZ], center=false);

    // Front opening (optional) - helps servo insertion; keep a front bridge
    // Comment this in if you want an open-front bracket:
    //translate([outerLen/2 - wall - 0.01, -pocketWid/2, base])
    //  cube([wall + 0.02, pocketWid, pocketHgt], center=false);
  }

  // Reference: pin should sit slightly below ledge top when closed:
  // Ledge top Z = base + hookHgtFromBase + 3.0
  // Target pin center ~ (ledge top - pinClearFromLedge)
  // You set that by choosing your servo horn orientation and pin arm length.
}

module pinarm() {
  difference() {
    union() {
      // Arm plate with a rounded root (fillet-ish)
      hull() {
        // root pad
        translate([0,0,0])
          cylinder(h=armPlateT, r=rootFilletR, center=false, $fn=64);
        // tip pad
        translate([armLen,0,0])
          cube([0.1, armWid, armPlateT], center=false);
      }

      // Make the arm rectangular body
      translate([0, -armWid/2, 0])
        cube([armLen, armWid, armPlateT], center=false);

      // Pin collar at tip
      translate([pinRadiusFromCenter, 0, armPlateT])
        cylinder(h=pinCollarT, d=pinCollarOD, center=false, $fn=64);
    }

    // Center clearance for horn screw boss
    translate([0,0,-1])
      cylinder(h=armPlateT+pinCollarT+2, d=centerClearDia, center=false, $fn=64);

    // Universal mounting slots (two radii)
    for (r = [slotR1, slotR2]) {
      translate([r,0,armPlateT/2])
        rotate([0,0,0])
          slot3d(slotL, slotW, armPlateT+2);
    }

    // Pin hole at tip
    translate([pinRadiusFromCenter, 0, -1])
      cylinder(h=armPlateT+pinCollarT+2, d=pinHoleDia, center=false, $fn=64);

    // Optional chamfer for pin hole entry (helps press-fit metal pin)
    translate([pinRadiusFromCenter, 0, armPlateT+pinCollarT-0.01])
      cylinder(h=1.0, d1=pinHoleDia+1.0, d2=pinHoleDia, center=false, $fn=64);
  }
}

// Simple 3D slot (capsule)
module slot3d(len, wid, h) {
  hull() {
    translate([-len/2,0,0]) cylinder(h=h, d=wid, center=true, $fn=48);
    translate([ len/2,0,0]) cylinder(h=h, d=wid, center=true, $fn=48);
  }
}