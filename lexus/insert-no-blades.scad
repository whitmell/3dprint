// =====================================
// Neck + diagonal walls only
// Open at both cup-zone ends
// Uses the same insetPolygon approach as the full model
// for proper corner geometry, then builds only the
// 6 wall segments we need (skipping cup-zone end walls)
// Units: mm
// =====================================

$fn = 32;

// -----------------------------
// Dimensions from full model
// -----------------------------
baseLength = 191.5;
topLength  = 200;
height     = 70;

// Floor mode: true = full footprint, false = neck only
fullBase = false;

// -----------------------------
// Measured wall lengths — enter your tape-measure values here
// -----------------------------

// Neck
baseMidWidth = 37;
topMidWidth  = 50;
baseMidLen   = 32.5;
topMidLen    = 27;

// Cup A — top lobe (+Y end)
baseCupA_SideWall = 58;    // measured side wall length at base
topCupA_SideWall  = 67;    // measured side wall length at top
baseCupA_Width    = 71;
topCupA_Width     = 85;

// Cup B — bottom lobe (-Y end)
baseCupB_SideWall = 62.5;  // measured side wall length at base
topCupB_SideWall  = 70;    // measured side wall length at top
baseCupB_Width    = 71;
topCupB_Width     = 85;

// Computed from measurements — do not edit directly
baseCupA_Len = baseLength - 2 * baseCupA_SideWall;
topCupA_Len  = topLength  - 2 * topCupA_SideWall;
baseCupB_Len = baseLength - 2 * baseCupB_SideWall;
topCupB_Len  = topLength  - 2 * topCupB_SideWall;

wallThickness   = 1.5;
bottomThickness = 2;

// -----------------------------
// The 8 key vertices forming the neck + diagonal profile
// Same vertex ordering as points 2,3,4,5,8,9,10,11
// from the full model
// -----------------------------
function neckVerts(
    cupA_Width, cupA_Len,
    cupB_Width, cupB_Len,
    midWidth, midLen
) = [
    [ cupA_Width/2,  cupA_Len/2],    // 0 — cup A right
    [ midWidth/2,    midLen/2],       // 1 — neck right top
    [ midWidth/2,   -midLen/2],       // 2 — neck right bot
    [ cupB_Width/2, -cupB_Len/2],    // 3 — cup B right
    [-cupB_Width/2, -cupB_Len/2],    // 4 — cup B left
    [-midWidth/2,   -midLen/2],       // 5 — neck left bot
    [-midWidth/2,    midLen/2],       // 6 — neck left top
    [-cupA_Width/2,  cupA_Len/2]     // 7 — cup A left
];

// Wall segments to build (vertex index pairs):
//   0→1  right diagonal, cup A
//   1→2  right neck wall
//   2→3  right diagonal, cup B
//   4→5  left diagonal, cup B
//   5→6  left neck wall
//   6→7  left diagonal, cup A
// Edges 3→4 and 7→0 are cup openings — SKIPPED
wallEdges = [[0,1], [1,2], [2,3], [4,5], [5,6], [6,7]];

// -----------------------------
// Vector helpers
// -----------------------------
function vSub(a, b) = [a[0] - b[0], a[1] - b[1]];
function vAdd(a, b) = [a[0] + b[0], a[1] + b[1]];
function vMul(a, s) = [a[0] * s, a[1] * s];
function vLen(a) = sqrt(a[0]*a[0] + a[1]*a[1]);

function vNorm(a) =
    let(L = vLen(a))
    (L < 0.000001 ? [0,0] : [a[0]/L, a[1]/L]);
function vDot(a, b) = a[0]*b[0] + a[1]*b[1];
function cross2(a, b) = a[0]*b[1] - a[1]*b[0];
function clamp(x, lo, hi) = x < lo ? lo : (x > hi ? hi : x);

function inwardNormal(p1, p2) =
    let(e = vSub(p2, p1), L = vLen(e))
    [e[1] / L, -e[0] / L];

function lineIntersection(a, b, c, d) =
    let(
        x1=a[0], y1=a[1], x2=b[0], y2=b[1],
        x3=c[0], y3=c[1], x4=d[0], y4=d[1],
        den = (x1-x2)*(y3-y4) - (y1-y2)*(x3-x4)
    )
    [
        ((x1*y2-y1*x2)*(x3-x4) - (x1-x2)*(x3*y4-y3*x4)) / den,
        ((x1*y2-y1*x2)*(y3-y4) - (y1-y2)*(x3*y4-y3*x4)) / den
    ];

// True inward polygon inset — same as full model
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

// Corner rounding (convex corners only — preserves sharp neck corners)
cornerRadius = 6.0;
innerCornerRadius = max(0.4, cornerRadius - wallThickness);
cornerSegments = 10;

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

// -----------------------------
// Build outer and inner vertex sets at base and top
// Using insetPolygon for proper corner geometry
// -----------------------------
outerBase = neckVerts(baseCupA_Width, baseCupA_Len, baseCupB_Width, baseCupB_Len, baseMidWidth, baseMidLen);
outerTop  = neckVerts(topCupA_Width,  topCupA_Len,  topCupB_Width,  topCupB_Len,  topMidWidth,  topMidLen);
innerBase = insetPolygon(outerBase, wallThickness);
innerTop  = insetPolygon(outerTop,  wallThickness);

// -----------------------------
// Wall panel: loft between base and top edge with inner/outer faces
// Uses pre-computed inner vertices for proper corner intersections
// -----------------------------
module wallPanel(ob1, ob2, ib1, ib2, ot1, ot2, it1, it2) {
    points = [
        // Base (z=0)
        [ob1[0], ob1[1], 0],   // 0
        [ob2[0], ob2[1], 0],   // 1
        [ib2[0], ib2[1], 0],   // 2
        [ib1[0], ib1[1], 0],   // 3
        // Top (z=height)
        [ot1[0], ot1[1], height],  // 4
        [ot2[0], ot2[1], height],  // 5
        [it2[0], it2[1], height],  // 6
        [it1[0], it1[1], height]   // 7
    ];

    faces = [
        [3, 2, 1, 0],   // bottom
        [4, 5, 6, 7],   // top
        [0, 1, 5, 4],   // outer face
        [2, 3, 7, 6],   // inner face
        [0, 4, 7, 3],   // start cap
        [1, 2, 6, 5]    // end cap
    ];

    polyhedron(points = points, faces = faces, convexity = 4);
}

// -----------------------------
// Floor slab — full footprint including both cup zones
// -----------------------------
function fullBaseProfile() =
    let(
        halfL = baseLength / 2,
        halfAW = baseCupA_Width / 2, halfAL = baseCupA_Len / 2,
        halfBW = baseCupB_Width / 2, halfBL = baseCupB_Len / 2,
        halfMW = baseMidWidth / 2,   halfML = baseMidLen / 2
    )
    [
        [-halfAW,  halfL],
        [ halfAW,  halfL],
        [ halfAW,  halfAL],
        [ halfMW,  halfML],
        [ halfMW, -halfML],
        [ halfBW, -halfBL],
        [ halfBW, -halfL],
        [-halfBW, -halfL],
        [-halfBW, -halfBL],
        [-halfMW, -halfML],
        [-halfMW,  halfML],
        [-halfAW,  halfAL]
    ];

module fullFloor() {
    roundedBase = roundedPolygonPoints(fullBaseProfile(), cornerRadius, cornerSegments);
    linear_extrude(height = bottomThickness)
        polygon(roundedBase);
}

module neckFloor() {
    linear_extrude(height = bottomThickness)
        polygon([ for (v = outerBase) v ]);
}

// -----------------------------
// Center divider wall across the middle of the neck
// Runs along X axis at Y=0, from right neck wall to left
// 2mm thick, tapers with the neck width
// -----------------------------
centerWallThick = 2;

module centerDivider() {
    // Right-to-left across the neck at Y=0
    // Base: neck width = baseMidWidth, top: neck width = topMidWidth
    halfCWT = centerWallThick / 2;

    points = [
        // Base (z=0)
        [ baseMidWidth/2,  halfCWT, 0],    // 0
        [-baseMidWidth/2,  halfCWT, 0],    // 1
        [-baseMidWidth/2, -halfCWT, 0],    // 2
        [ baseMidWidth/2, -halfCWT, 0],    // 3
        // Top (z=height)
        [ topMidWidth/2,   halfCWT, height],  // 4
        [-topMidWidth/2,   halfCWT, height],  // 5
        [-topMidWidth/2,  -halfCWT, height],  // 6
        [ topMidWidth/2,  -halfCWT, height]   // 7
    ];

    faces = [
        [3, 2, 1, 0],   // bottom
        [4, 5, 6, 7],   // top
        [0, 1, 5, 4],   // front (+Y)
        [2, 3, 7, 6],   // back (-Y)
        [0, 4, 7, 3],   // right cap
        [1, 2, 6, 5]    // left cap
    ];

    polyhedron(points = points, faces = faces, convexity = 4);
}

// -----------------------------
// Vertical flex blades (from cup-full_005)
// -----------------------------
smallDrinkDiameter_A = 70;
smallDrinkDiameter_B = 70;
smallDrinkRadius_A   = smallDrinkDiameter_A / 2;
smallDrinkRadius_B   = smallDrinkDiameter_B / 2;
bladeThickness  = 1.2;
bladeHeight     = 50;
bladeBottomOff  = 0;
bladeReturnStart = 0.85;
bladesPerWall   = 2;
bladeSpacing    = 10;

module verticalBlade(depth, bHeight, thick) {
    steps = 8;
    returnZ = bHeight * bladeReturnStart;
    for (s = [0 : steps - 1]) {
        hull() {
            let(
                z0 = s * bHeight / steps,
                z1 = (s + 1) * bHeight / steps,
                reach0 = (z0 <= returnZ) ? depth :
                    depth * (1 - (z0 - returnZ) / (bHeight - returnZ)),
                reach1 = (z1 <= returnZ) ? depth :
                    depth * (1 - (z1 - returnZ) / (bHeight - returnZ)),
                r0 = max(0.01, reach0),
                r1 = max(0.01, reach1)
            )
            {
                translate([0, 0, z0])
                    cube([r0, thick, 0.01]);
                translate([0, 0, z1])
                    cube([r1, thick, 0.01]);
            }
        }
    }
}

function wallNormalAngle(p1, p2) =
    let(
        e = vSub(p2, p1),
        n = [e[1], -e[0]]
    )
    atan2(n[1], n[0]);

module placeBladesOnWall(p1, p2, cupCenter, targetRadius) {
    wallVec = vSub(p2, p1);
    wLen = vLen(wallVec);
    nAngle = wallNormalAngle(p1, p2);
    nx = cos(nAngle);
    ny = sin(nAngle);

    wMid = vMul(vAdd(p1, p2), 0.5);
    distToCenter = vLen(vSub(wMid, cupCenter));
    bladeDepth = max(3, distToCenter - targetRadius);

    embedOffset = wallThickness / 2;

    totalSpan = (bladesPerWall - 1) * bladeSpacing;
    startT = 0.5 - totalSpan / (2 * wLen);

    for (i = [0 : bladesPerWall - 1]) {
        t = startT + (i * bladeSpacing) / wLen;
        px = p1[0] + wallVec[0] * t;
        py = p1[1] + wallVec[1] * t;
        ox = px - embedOffset * nx;
        oy = py - embedOffset * ny;

        translate([ox, oy, bottomThickness + bladeBottomOff])
            rotate([0, 0, nAngle])
            translate([0, -bladeThickness/2, 0])
            verticalBlade(bladeDepth + embedOffset, bladeHeight, bladeThickness);
    }
}

// Cup zone centers (same calc as cup-full_005)
topLobeY_A = (topCupA_Len/2 + topLength/2) / 2;
topLobeY_B = (topCupB_Len/2 + topLength/2) / 2;
cupCenterA = [0,  topLobeY_A];
cupCenterB = [0, -topLobeY_B];

// Diagonal edge indices in the 8-point neck profile:
//   0→1 = right diag cup A    (full model 2→3)
//   2→3 = right diag cup B    (full model 4→5)
//   4→5 = left diag cup B     (full model 8→9)
//   6→7 = left diag cup A     (full model 10→11)

// -----------------------------
// Final model
// -----------------------------
union() {
    if (fullBase) fullFloor();
    else neckFloor();

    for (e = wallEdges) {
        wallPanel(
            outerBase[e[0]], outerBase[e[1]],
            innerBase[e[0]], innerBase[e[1]],
            outerTop[e[0]],  outerTop[e[1]],
            innerTop[e[0]],  innerTop[e[1]]
        );
    }

    centerDivider();


}
