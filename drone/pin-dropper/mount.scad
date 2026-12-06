// Parametric 9g servo dropper (Option 1): mount bracket + horn-mounted pin arm
// Units: mm
// Export:
//  - Bracket: set part="bracket", Render (F6), File -> Export -> STL
//  - Pin arm: set part="pinarm", Render (F6), File -> Export -> STL

part = "bracket"; // "bracket", "pinarm", or "strap"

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

cableNotchW = 9.0;
cableNotchH = 3.0;
cableGrooveW = 3.6;
cableGrooveH = 6.5;
cableGrooveD = 0.5;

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
pinCollarOD = 8.0;
pinCollarT  = 2.0;

shaftD = 5.5;
shaftT = 2.0;

// ------------------------
// Derived dimensions
// ------------------------
pocketLen = servoBodyLen + 2*clearXY;
pocketWid = servoBodyWid + 2*clearXY;
pocketHgt = servoBodyHgt + clearZ;

outerLen = pocketLen + 2*wall;
outerWid = pocketWid + 2*wall;
outerHgt = pocketHgt + base;

//earNotchLen = 8.0;          // along X
//earNotchDepth = wall + 1.0; // how far into the rim
//earNotchZ = base + pocketHgt - 6.0; // approximate ear plane; adjust
//earNotchH = 8.0;            // vertical notch height

earNotchLen   = 12.0;          // along Y (width of notch)
earNotchDepth = wall + 1.0;   // how far into the rim
earNotchZ     = base + pocketHgt - 8.0;  // start a bit below the top rim
earNotchH     = 10.0;         // notch height

// Place origin at bracket center on XY, bottom at Z=0
// Pocket centered on XY, starts at Z=base

if (part == "bracket") {
  bracket();
} else if (part == "pinarm") {
  pinarm();
} else if (part == "strap") {
  strap();
}  else {
  echo("Set part to \"bracket\", \"pinarm\", or \"strap\"");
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
      hookZ = base + hookHgtFromBase;
      translate([outerLen/2 - wall, -hookLedgeW/2, hookZ])
        cube([hookLedgeD, hookLedgeW, 3.0], center=false);

      // Hook lip
      translate([outerLen/2 - wall + hookLedgeD - 1.0, -hookLedgeW/2, hookZ + 3.0])
        cube([1.0, hookLedgeW, hookLipH], center=false);
    }

    // Servo pocket cutout
    translate([-pocketLen/2, -pocketWid/2, base])
      cube([pocketLen, pocketWid, pocketHgt], center=false);

    // -------------------------
    // EAR PASS-THROUGH NOTCHES
    // -------------------------
    // These allow the servo to drop in from the top without ears catching.
    // Place them near the TOP rim so ears can pass.
    // Assumes ears protrude front/back (±X). If yours protrude left/right, swap to ±Y.
    // Define these params globally (or above): earNotchLen, earNotchDepth, earNotchZ, earNotchH

    // FRONT wall notch (+X)
    translate([outerLen/2 - earNotchDepth, -earNotchLen/2, earNotchZ])
      cube([earNotchDepth, earNotchLen, earNotchH], center=false);

    // BACK wall notch (-X)
    translate([-outerLen/2, -earNotchLen/2, earNotchZ])
      cube([earNotchDepth, earNotchLen, earNotchH], center=false);

    // -------------------------
    // CLAMP STRAP SCREW HOLES (M3)
    // -------------------------
    // Two vertical holes in the top rim to mount a strap that clamps the servo ears.
    // Strap sits on top, screws go down into nuts/heat-set inserts (recommended) or threaded plastic.
    strapHoleDia = 3.2;          // M3 clearance
    strapHoleX = 0;              // centered front/back
    strapHoleY = (outerWid/2) - (wall + 3.5); // near each side
    strapHoleZ0 = outerHgt - 10; // start below top surface for clean hole

    // Left strap hole (near -Y)
    translate([strapHoleX, -strapHoleY, 0])
      cylinder(h=outerHgt+1, d=strapHoleDia, center=false, $fn=48);

    // Right strap hole (near +Y)
    translate([strapHoleX, strapHoleY, 0])
      cylinder(h=outerHgt+1, d=strapHoleDia, center=false, $fn=48);

    // Cable notch (rear-bottom)
    translate([-outerLen/2, -cableNotchW/2, 0])
      cube([wall + 1.0, cableNotchW, base + cableNotchH], center=false);

    // Cable groove
    translate([-outerLen/2 + wall - cableGrooveD, -cableGrooveW/2, 0])
      cube([1.0, cableGrooveW, base + cableGrooveH], center=false);

    // Side windows to reduce weight (optional)
    // Left wall window
    translate([-windowX/2, -outerWid/2, base + (pocketHgt - windowZ)/2])
      cube([windowX, wall, windowZ], center=false);

    // Right wall window
    translate([-windowX/2, outerWid/2 - wall, base + (pocketHgt - windowZ)/2])
      cube([windowX, wall, windowZ], center=false);

    // Optional front opening for visibility/insertion
    // translate([outerLen/2 - wall - 0.01, -pocketWid/2, base])
    //   cube([wall + 0.02, pocketWid, pocketHgt], center=false);
  }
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
    
    
    // Shaft cutout
    translate([pinRadiusFromCenter, 0, -1.0])
        cylinder(h=shaftT + 1.0, d=shaftD, center=false, $fn=64);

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

module strap() {
  // ---- Match these to your bracket's strap hole placement ----
  strapHoleDia = 3.2;                 // M3 clearance
  strapHoleY   = (outerWid/2) - (wall + 3.5);  // MUST match bracket()
  holeSpacingY = 2 * strapHoleY;

  // ---- Strap geometry (tune as needed) ----
  strapT     = 3.0;   // thickness
  strapW     = 14.0;  // width (X direction)
  strapL     = holeSpacingY + 12.0; // overall length (Y direction), adds edge margin
  edgeMargin = 6.0;   // material past each hole center to strap end

  // Center cutout to avoid hitting the servo horn / case top
  // (this makes it a "bridge" that presses on ears, not the horn area)
  cutoutX = strapW - 2.0;   // leave small ribs on sides
  cutoutY = holeSpacingY - 6.0; // leave meat near holes
  cutoutZ = strapT + 0.2;

  // Optional "ear pads" that actually press on the servo ears.
  // These sit near the holes and increase contact area.
  padT = 1.5;
  padX = strapW;
  padY = 8.0;

  difference() {
    union() {
      // Main strap plate, centered at origin in XY
      translate([-strapW/2, -strapL/2, 0])
        cube([strapW, strapL, strapT], center=false);

      // Ear pads (underside) - presses on the ears more than the case
      translate([-padX/2, -strapHoleY - padY/2, -padT])
        cube([padX, padY, padT], center=false);

      translate([-padX/2,  strapHoleY - padY/2, -padT])
        cube([padX, padY, padT], center=false);
    }

    // Center cutout (keeps strap from touching horn/case top)
    translate([-cutoutX/2, -cutoutY/2, -0.1])
      cube([cutoutX, cutoutY, cutoutZ], center=false);

    // M3 holes
    translate([0, -strapHoleY, -1])
      cylinder(h=strapT + padT + 2, d=strapHoleDia, center=false, $fn=48);

    translate([0,  strapHoleY, -1])
      cylinder(h=strapT + padT + 2, d=strapHoleDia, center=false, $fn=48);

    // Optional countersink (comment in if you want flat-head screws)
    // csDiaTop = 6.2;
    // csDiaBot = strapHoleDia;
    // csH      = 1.8;
    // translate([0, -strapHoleY, strapT - csH])
    //   cylinder(h=csH+0.01, d1=csDiaTop, d2=csDiaBot, center=false, $fn=64);
    // translate([0,  strapHoleY, strapT - csH])
    //   cylinder(h=csH+0.01, d1=csDiaTop, d2=csDiaBot, center=false, $fn=64);
  }
}

// Simple 3D slot (capsule)
module slot3d(len, wid, h) {
  hull() {
    translate([-len/2,0,0]) cylinder(h=h, d=wid, center=true, $fn=48);
    translate([ len/2,0,0]) cylinder(h=h, d=wid, center=true, $fn=48);
  }
}