// =====================================
// Double cup-holder insert — TPU grip system v3
// Concave profile with true inset walls
// Rounded convex corners
// Grip mechanisms designed for TPU flexibility:
//   1. Vertical friction ribs on straight inner walls
//   2. Flex retention tabs on 4 diagonal walls,
//      sized to form a small-drink circle from above
//   3. Floor grip bumps for anti-slide + drainage
// Units: mm
// =====================================

$fn = 32;

// -----------------------------
// Main dimensions
// -----------------------------
baseLength = 190;
topLength  = 200;
height     = 70;

baseEndWidth = 70;
topEndWidth  = 85;

baseMidWidth = 35;
topMidWidth  = 42.5;

baseEndLen = 63.5;
topEndLen  = 73;

baseMidLen = 31;
topMidLen  = 34.17;

wallThickness   = 1.5;
bottomThickness = 2;

cornerRadius = 6.0;
innerCornerRadius = max(0.4, cornerRadius - wallThickness);
cornerSegments = 10;

// -----------------------------
// Grip system parameters
// -----------------------------

// Outer grip bumps — small nubs on exterior walls
// to grip the car's cup holder cavity
gripBumpR       = 1.5;    // mm — bump radius
gripBumpH       = 0.8;    // mm — bump protrusion height
gripColSpacing  = 12;     // mm — horizontal spacing along wall
gripRowSpacing  = 14;     // mm — vertical spacing
gripBottomOff   = 8;      // mm — clearance from base
gripRows        = 4;      // number of vertical rows

// Flex retention tabs — placed on diagonal walls
// Sized so tips form a circle for small drinks
smallDrinkDiameter = 70;   // mm — target circle diameter
smallDrinkRadius   = smallDrinkDiameter / 2;
tabThickness       = 1.0;  // mm — thin for TPU flex
tabArcHeight       = 18;   // mm — vertical arc extent
tabTopOffset       = 4;    // mm — gap below rim

// Floor raised text — runs full length of cavity
textHeight      = 1.5;    // mm — same as grip bump height
textSize        = 12;     // mm — font size, scaled to fill cavity length

// -----------------------------
// Base profile points (Long axis = Y)
// -----------------------------
function doubleHolderPoints(totalLength, endWidth, midWidth, endLen, midLen) =
    let(
        halfL = totalLength / 2,
        halfEndW = endWidth / 2,
        halfMidW = midWidth / 2,
        halfEndLen = endLen / 2,
        halfMidLen = midLen / 2
    )
    [
        [-halfEndW,  halfL],         // 0
        [ halfEndW,  halfL],         // 1
        [ halfEndW,  halfEndLen],    // 2
        [ halfMidW,  halfMidLen],    // 3
        [ halfMidW, -halfMidLen],    // 4
        [ halfEndW, -halfEndLen],    // 5
        [ halfEndW, -halfL],         // 6
        [-halfEndW, -halfL],         // 7
        [-halfEndW, -halfEndLen],    // 8
        [-halfMidW, -halfMidLen],    // 9
        [-halfMidW,  halfMidLen],    // 10
        [-halfEndW,  halfEndLen]     // 11
    ];

// -----------------------------
// Vector helpers
// -----------------------------
function clamp(x, lo, hi) = x < lo ? lo : (x > hi ? hi : x);
function vAdd(a, b) = [a[0] + b[0], a[1] + b[1]];
function vSub(a, b) = [a[0] - b[0], a[1] - b[1]];
function vMul(a, s) = [a[0] * s, a[1] * s];
function vLen(a) = sqrt(a[0]*a[0] + a[1]*a[1]);
function vDot(a, b) = a[0]*b[0] + a[1]*b[1];
function vNorm(a) =
    let(L = vLen(a))
    (L < 0.000001 ? [0,0] : [a[0]/L, a[1]/L]);
function cross2(a, b) = a[0]*b[1] - a[1]*b[0];

function inwardNormal(p1, p2) =
    let(
        e = vSub(p2, p1),
        L = vLen(e)
    )
    [e[1] / L, -e[0] / L];

function lineIntersection(a, b, c, d) =
    let(
        x1 = a[0], y1 = a[1],
        x2 = b[0], y2 = b[1],
        x3 = c[0], y3 = c[1],
        x4 = d[0], y4 = d[1],
        den = (x1 - x2)*(y3 - y4) - (y1 - y2)*(x3 - x4)
    )
    [
        ((x1*y2 - y1*x2)*(x3 - x4) - (x1 - x2)*(x3*y4 - y3*x4)) / den,
        ((x1*y2 - y1*x2)*(y3 - y4) - (y1 - y2)*(x3*y4 - y3*x4)) / den
    ];

function insetPolygon(points, d) =
    [
        for (i = [0 : len(points)-1])
            let(
                n = len(points),
                pPrev = points[(i - 1 + n) % n],
                pCurr = points[i],
                pNext = points[(i + 1) % n],
                n1 = inwardNormal(pPrev, pCurr),
                n2 = inwardNormal(pCurr, pNext),
                a1 = vAdd(pPrev, vMul(n1, d)),
                b1 = vAdd(pCurr, vMul(n1, d)),
                a2 = vAdd(pCurr, vMul(n2, d)),
                b2 = vAdd(pNext, vMul(n2, d))
            )
            lineIntersection(a1, b1, a2, b2)
    ];

// Corner rounding (convex corners only)
function roundedCornerChunk(points, i, r, segs) =
    let(
        n = len(points),
        pPrev = points[(i - 1 + n) % n],
        pCurr = points[i],
        pNext = points[(i + 1) % n],
        dirIn  = vNorm(vSub(pCurr, pPrev)),
        dirOut = vNorm(vSub(pNext, pCurr)),
        backDir = vNorm(vSub(pPrev, pCurr)),
        fwdDir  = vNorm(vSub(pNext, pCurr)),
        turn = cross2(dirIn, dirOut),
        convex = turn < -0.000001,
        alpha = acos(clamp(vDot(backDir, fwdDir), -1, 1)),
        trim = r / tan(alpha / 2),
        centerDist = r / sin(alpha / 2),
        bisector = vNorm(vAdd(backDir, fwdDir)),
        t1 = vAdd(pCurr, vMul(backDir, trim)),
        t2 = vAdd(pCurr, vMul(fwdDir, trim)),
        center = vAdd(pCurr, vMul(bisector, centerDist)),
        a1 = atan2(t1[1] - center[1], t1[0] - center[0]),
        a2raw = atan2(t2[1] - center[1], t2[0] - center[0]),
        a2 = (a2raw > a1) ? (a2raw - 360) : a2raw
    )
    (!convex || r <= 0.001 || alpha <= 0.001 || alpha >= 179.999) ?
        [pCurr] :
        [ for (s = [0:segs])
            let(a = a1 + (a2 - a1) * s / segs)
            [ center[0] + r * cos(a), center[1] + r * sin(a) ]
        ];

function roundedPolygonPoints(points, r, segs=6) =
    [ for (i = [0 : len(points)-1]) each roundedCornerChunk(points, i, r, segs) ];

// 2D→3D and loft
function ptsAtZ(pts, z) = [ for (p = pts) [p[0], p[1], z] ];
function reversedIndices(n) = [ for (i = [n-1 : -1 : 0]) i ];

module loftShape(bottomPts2D, topPts2D, z0, z1) {
    n = len(bottomPts2D);
    bottom3D = ptsAtZ(bottomPts2D, z0);
    top3D    = ptsAtZ(topPts2D, z1);
    points = concat(bottom3D, top3D);
    faces = concat(
        [ reversedIndices(n) ],
        [ [ for (i = [0:n-1]) n + i ] ],
        [
            for (i = [0:n-1])
                let(j = (i + 1) % n)
                [i, j, n + j, n + i]
        ]
    );
    polyhedron(points = points, faces = faces, convexity = 10);
}

// =============================================
// GRIP 1: Outer grip bumps on exterior walls
// Small hemispherical nubs that grip the car cavity
// =============================================
module gripNub(r, h) {
    // Flattened hemisphere
    scale([1, 1, h / r])
        sphere(r = r, $fn = 12);
}

// Place a grid of bumps on an outer wall face
// wallAxis: "x" for left/right walls, "y" for end walls
// wallSign: +1 or -1 indicating which side
module outerWallBumps(wallAxis, wallSign, zoneY) {
    margin = cornerRadius + gripBumpR;

    for (row = [0 : gripRows - 1]) {
        zOff = gripBottomOff + row * gripRowSpacing;
        // Interpolate outer dimensions at this Z
        t = zOff / height;
        halfW_z = baseEndWidth/2 + t * (topEndWidth/2 - baseEndWidth/2);
        halfL_z = baseLength/2   + t * (topLength/2   - baseLength/2);
        halfEL_z = baseEndLen/2  + t * (topEndLen/2   - baseEndLen/2);

        // Side walls ("x"): run from outer end corner to diagonal start
        // Usable Y span per cup zone = halfL - halfEL, minus corner at outer end
        sideUsable = (halfL_z - halfEL_z) - cornerRadius - gripBumpR;

        // End walls ("y"): run across the width, minus both corners
        endUsable = halfW_z * 2 - 2 * margin;

        spreadLen = (wallAxis == "x") ? sideUsable : endUsable;
        cols = max(1, floor(spreadLen / gripColSpacing));
        colStart = -(cols - 1) * gripColSpacing / 2;

        // Stagger odd rows
        rowShift = (row % 2 == 1) ? gripColSpacing / 2 : 0;
        for (col = [0 : cols - 1]) {
            spreadOff = colStart + col * gripColSpacing + rowShift;
            if (abs(spreadOff) <= spreadLen / 2) {
                if (wallAxis == "x") {
                    // Side wall: center bumps in the cup zone's Y span
                    // Cup zone center along Y between halfEL and halfL
                    cupMidY = (halfEL_z + halfL_z) / 2;
                    // Shift center toward outer end to avoid diagonal zone
                    bumpY = wallSign * zoneY > 0 ?
                        cupMidY + spreadOff :
                        -cupMidY + spreadOff;
                    // Use zoneY sign to pick correct lobe
                    actualY = (zoneY > 0) ?
                        (cupMidY + cornerRadius/2) + spreadOff :
                        -(cupMidY + cornerRadius/2) + spreadOff;

                    translate([wallSign * halfW_z, actualY, zOff])
                        rotate([0, wallSign > 0 ? 90 : -90, 0])
                        gripNub(gripBumpR, gripBumpH);
                } else {
                    // End wall: spread along X
                    translate([spreadOff, wallSign * halfL_z, zOff])
                        rotate([wallSign > 0 ? -90 : 90, 0, 0])
                        gripNub(gripBumpR, gripBumpH);
                }
            }
        }
    }
}

// =============================================
// GRIP 2: Flex retention tabs on diagonal walls
// Curved tab that bows inward toward cup center.
// Reach is computed so tips sit on the target circle.
// =============================================
module flexTab(tWidth, tThick, tReach, tArcH) {
    steps = 8;
    for (s = [0 : steps - 1]) {
        hull() {
            let(
                t0 = s / steps,
                t1 = (s + 1) / steps,
                // Parabolic inward curve: peak at t≈0.55
                curve0 = tReach * 4 * t0 * (1 - t0) * 1.15,
                curve1 = tReach * 4 * t1 * (1 - t1) * 1.15,
                z0 = t0 * tArcH,
                z1 = t1 * tArcH
            )
            {
                translate([min(curve0, tReach), -tWidth/2, z0])
                    cube([tThick, tWidth, 0.01]);
                translate([min(curve1, tReach), -tWidth/2, z1])
                    cube([tThick, tWidth, 0.01]);
            }
        }
    }
}

// =============================================
// FLOOR TEXT: "KEN GRIPPEY JR." running full cavity length
// Single text element spanning both lobes and neck
// =============================================
module floorText() {
    // Inner cavity length (top profile, wall-to-wall)
    cavityLen = topLength - 2 * wallThickness;

    translate([0, 0, bottomThickness])
        linear_extrude(height = textHeight)
        text("KEN GRIPPEY JR.",
             size = textSize,
             font = "Arial:style=Bold",
             halign = "center",
             valign = "center",
             spacing = 1.05);
}

// -----------------------------
// Build profiles
// -----------------------------
outerBottomPtsRaw = doubleHolderPoints(baseLength, baseEndWidth, baseMidWidth, baseEndLen, baseMidLen);
outerTopPtsRaw    = doubleHolderPoints(topLength, topEndWidth, topMidWidth, topEndLen, topMidLen);
innerBottomPtsRaw = insetPolygon(outerBottomPtsRaw, wallThickness);
innerTopPtsRaw    = insetPolygon(outerTopPtsRaw, wallThickness);

outerBottomPts = roundedPolygonPoints(outerBottomPtsRaw, cornerRadius, cornerSegments);
outerTopPts    = roundedPolygonPoints(outerTopPtsRaw,    cornerRadius, cornerSegments);
innerBottomPts = roundedPolygonPoints(innerBottomPtsRaw, innerCornerRadius, cornerSegments);
innerTopPts    = roundedPolygonPoints(innerTopPtsRaw,    innerCornerRadius, cornerSegments);

// -----------------------------
// Placement geometry
// -----------------------------
innerHalfEndW = (topEndWidth / 2) - wallThickness;
innerHalfL    = (topLength / 2) - wallThickness;

// Cup zone center Y (center of each lobe)
topLobeY = (topEndLen/2 + topLength/2) / 2;
botLobeY = -topLobeY;

// Outer wall positions (for exterior bumps)
outerHalfEndW = topEndWidth / 2;
outerHalfL    = topLength / 2;

// Usable wall lengths (for bump distribution)
sideWallLen   = (topLength/2 - topEndLen/2) * 2 + topEndLen - 2 * cornerRadius;
endWallUsable = topEndWidth - 2 * cornerRadius;

// Tab Z position
tabZ = height - tabTopOffset - tabArcHeight;

// -----------------------------
// Inner profile vertices at the top (wider) end
// Used to locate the 4 diagonal walls
// -----------------------------
innerTopRaw = insetPolygon(outerTopPtsRaw, wallThickness);
// Indices:  2→3 right-top diagonal
//          10→11 left-top diagonal
//           4→5  right-bottom diagonal
//           8→9  left-bottom diagonal

// Diagonal wall midpoints (inner top profile)
diagRT_mid = vMul(vAdd(innerTopRaw[2], innerTopRaw[3]), 0.5);   // right, top lobe
diagLT_mid = vMul(vAdd(innerTopRaw[10], innerTopRaw[11]), 0.5); // left, top lobe
diagRB_mid = vMul(vAdd(innerTopRaw[4], innerTopRaw[5]), 0.5);   // right, bottom lobe
diagLB_mid = vMul(vAdd(innerTopRaw[8], innerTopRaw[9]), 0.5);   // left, bottom lobe

// Diagonal wall angles (angle of the wall edge)
function wallAngle(p1, p2) = atan2(p2[1] - p1[1], p2[0] - p1[0]);

diagRT_angle = wallAngle(innerTopRaw[2], innerTopRaw[3]);
diagLT_angle = wallAngle(innerTopRaw[10], innerTopRaw[11]);
diagRB_angle = wallAngle(innerTopRaw[4], innerTopRaw[5]);
diagLB_angle = wallAngle(innerTopRaw[8], innerTopRaw[9]);

// Inward normal angles for each diagonal wall
diagRT_normal = wallNormalAngle(innerTopRaw[2], innerTopRaw[3]);
diagLT_normal = wallNormalAngle(innerTopRaw[10], innerTopRaw[11]);
diagRB_normal = wallNormalAngle(innerTopRaw[4], innerTopRaw[5]);
diagLB_normal = wallNormalAngle(innerTopRaw[8], innerTopRaw[9]);

// Diagonal wall lengths (for tab width sizing)
diagRT_len = vLen(vSub(innerTopRaw[2], innerTopRaw[3]));
diagLT_len = vLen(vSub(innerTopRaw[10], innerTopRaw[11]));
diagRB_len = vLen(vSub(innerTopRaw[4], innerTopRaw[5]));
diagLB_len = vLen(vSub(innerTopRaw[8], innerTopRaw[9]));

// Cup zone centers
cupCenterTop = [0, topLobeY];
cupCenterBot = [0, botLobeY];

// Compute tab reach for each diagonal wall:
// reach = distance from wall midpoint to cup center - target circle radius
function tabReachForWall(wallMid, cupCenter, targetR) =
    let(dist = vLen(vSub(wallMid, cupCenter)))
    max(3, dist - targetR);  // minimum 3mm reach

// Inward normal angle of a wall edge (perpendicular, pointing into cavity)
// For a clockwise polygon, inward normal of edge p1→p2 is [dy, -dx]
function wallNormalAngle(p1, p2) =
    let(
        e = vSub(p2, p1),
        n = [e[1], -e[0]]  // inward normal for clockwise winding
    )
    atan2(n[1], n[0]);

// Tab width: fraction of diagonal wall length
tabWidthFraction = 0.55;

// =============================================
// Place all grip features for one cup zone
// =============================================
module cupZoneGrip(zoneSign) {
    zoneY = zoneSign * topLobeY;
    cupCenter = [0, zoneY];

    // --- Outer grip bumps on left wall (-X) ---
    outerWallBumps("x", -1, zoneY);

    // --- Outer grip bumps on right wall (+X) ---
    outerWallBumps("x", 1, zoneY);

    // --- Outer grip bumps on outer end wall ---
    outerWallBumps("y", zoneSign, 0);

    // --- Flex tabs on diagonal walls ---
    if (zoneSign > 0) {
        _placeTab(diagRT_mid, diagRT_normal, diagRT_len, cupCenter);
        _placeTab(diagLT_mid, diagLT_normal, diagLT_len, cupCenter);
    } else {
        _placeTab(diagRB_mid, diagRB_normal, diagRB_len, cupCenter);
        _placeTab(diagLB_mid, diagLB_normal, diagLB_len, cupCenter);
    }

    // (floor text placed globally, not per zone)
}

// Place a single tab on a diagonal wall
// normalAngle: inward normal of the wall (perpendicular, into cavity)
// Tab root is shifted back into the wall by half wallThickness
// so the fin intersects the wall for a stronger bond
module _placeTab(wallMid, normalAngle, wLen, cupCenter) {
    reach = tabReachForWall(wallMid, cupCenter, smallDrinkRadius);
    tWidth = min(wLen * tabWidthFraction, 20);

    // Embed half wallThickness into the wall:
    // shift origin backward (opposite to normal) by wallThickness/2
    embedOffset = wallThickness / 2;
    ox = wallMid[0] - embedOffset * cos(normalAngle);
    oy = wallMid[1] - embedOffset * sin(normalAngle);

    translate([ox, oy, tabZ])
        rotate([0, 0, normalAngle])
        flexTab(tWidth, tabThickness, reach + embedOffset, tabArcHeight);
}

// -----------------------------
// Debug: visualize target circle (uncomment to check)
// -----------------------------
// Debug: uncomment to visualize target circle from above
// %translate([0, topLobeY, height - 1])
//     cylinder(r = smallDrinkRadius, h = 0.5, $fn = 64);
// %translate([0, botLobeY, height - 1])
//     cylinder(r = smallDrinkRadius, h = 0.5, $fn = 64);

// -----------------------------
// Final model
// -----------------------------
union() {
    // Shell
    difference() {
        loftShape(outerBottomPts, outerTopPts, 0, height);
        loftShape(innerBottomPts, innerTopPts, bottomThickness, height);
    }

    // Grip features — both cup zones
    cupZoneGrip(1);
    cupZoneGrip(-1);

    // Floor text — single run along the full cavity length (Y axis)
    rotate([0, 0, 90])
        floorText();
}
