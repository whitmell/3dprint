// =====================================
// Double cup-holder insert
// Concave profile with true inset walls
// Rounded convex corners + blade fins
// Units: mm
// =====================================

$fn = 32;

// -----------------------------
// Main dimensions
// -----------------------------
baseLength = 190;
topLength  = 200;
height     = 70;

// Width of the two larger cup zones
baseEndWidth = 70;
topEndWidth  = 85;

// Width of the center rectangular neck
baseMidWidth = 35;
topMidWidth  = 42.5;

// Length of each large end zone
baseEndLen = 63.5;
topEndLen  = 73;

// Length of the center rectangular neck
baseMidLen = 31;
topMidLen  = 34.17;

// Shell thickness
wallThickness   = 1.0;
bottomThickness = 1.5;

// Corner rounding
cornerRadius = 6.0;
innerCornerRadius = max(0.4, cornerRadius - wallThickness);
cornerSegments = 10;

// -----------------------------
// Blade fin settings
// -----------------------------
// TPU-friendly first pass
finHeight = 38;              // vertical height of fin
finBottomZ = 10;             // start above bottom
finThickness = 1.0;          // spring thickness
finWidth = 12;               // width along wall
finDepth = 7;                // inward reach
finLeanDeg = 8;              // tilt inward

// Placement margin from wall
finWallInset = wallThickness + 0.2;

// Cup center positions along Y
baseCupCenterOffset = (baseLength/2 + baseEndLen/2) / 2;   // ~63.375

// Lobe half-sizes at base for placement
baseCupHalfX = baseEndWidth / 2;
baseCupHalfY = (baseLength/2 - baseEndLen/2) / 2;

// -----------------------------
// Base profile points
// Long axis = Y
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
        [-halfEndW,  halfL],
        [ halfEndW,  halfL],
        [ halfEndW,  halfEndLen],
        [ halfMidW,  halfMidLen],
        [ halfMidW, -halfMidLen],
        [ halfEndW, -halfEndLen],
        [ halfEndW, -halfL],
        [-halfEndW, -halfL],
        [-halfEndW, -halfEndLen],
        [-halfMidW, -halfMidLen],
        [-halfMidW,  halfMidLen],
        [-halfEndW,  halfEndLen]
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

// For clockwise polygons, inward normal is [dy, -dx] / len
function inwardNormal(p1, p2) =
    let(
        e = vSub(p2, p1),
        L = vLen(e)
    )
    [e[1] / L, -e[0] / L];

// 2D line intersection of infinite lines AB and CD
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

// True inward offset polygon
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

// -----------------------------
// Corner rounding for convex corners only
// Keeps the inward neck corners sharp
// -----------------------------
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
// Convert 2D points to 3D
// -----------------------------
function ptsAtZ(pts, z) = [ for (p = pts) [p[0], p[1], z] ];
function reversedIndices(n) = [ for (i = [n-1 : -1 : 0]) i ];

// -----------------------------
// Loft between two equal-point profiles
// -----------------------------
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
                let(
                    j = (i + 1) % n,
                    bi = i,
                    bj = j,
                    ti = n + i,
                    tj = n + j
                )
                [bi, bj, tj, ti]
        ]
    );

    polyhedron(points = points, faces = faces, convexity = 10);
}

// -----------------------------
// Outer profiles
// -----------------------------
outerBottomPtsRaw = doubleHolderPoints(
    baseLength,
    baseEndWidth,
    baseMidWidth,
    baseEndLen,
    baseMidLen
);

outerTopPtsRaw = doubleHolderPoints(
    topLength,
    topEndWidth,
    topMidWidth,
    topEndLen,
    topMidLen
);

// -----------------------------
// Inner profiles as true inset
// -----------------------------
innerBottomPtsRaw = insetPolygon(outerBottomPtsRaw, wallThickness);
innerTopPtsRaw    = insetPolygon(outerTopPtsRaw, wallThickness);

// -----------------------------
// Rounded profiles
// -----------------------------
outerBottomPts = roundedPolygonPoints(outerBottomPtsRaw, cornerRadius, cornerSegments);
outerTopPts    = roundedPolygonPoints(outerTopPtsRaw,    cornerRadius, cornerSegments);

innerBottomPts = roundedPolygonPoints(innerBottomPtsRaw, innerCornerRadius, cornerSegments);
innerTopPts    = roundedPolygonPoints(innerTopPtsRaw,    innerCornerRadius, cornerSegments);

// -----------------------------
// Fin geometry
// -----------------------------
// A thin blade attached to a wall plane at x=0.
// Depth extends in +X. Width runs along Y.
// The top is shifted inward a little to create lean.
module bladeFin(depth, width, thickness, bladeHeight, leanDeg) {
    leanShift = bladeHeight * tan(leanDeg);

    polyhedron(
        points = [
            // bottom rectangle
            [0,         -width/2, 0],
            [0,          width/2, 0],
            [depth,      width/2, 0],
            [depth,     -width/2, 0],

            // top rectangle shifted inward
            [leanShift,          -width/2, bladeHeight],
            [leanShift,           width/2, bladeHeight],
            [leanShift + thickness, width/2, bladeHeight],
            [leanShift + thickness,-width/2, bladeHeight]
        ],
        faces = [
            [0,1,2,3],
            [4,7,6,5],
            [0,4,5,1],
            [1,5,6,2],
            [2,6,7,3],
            [3,7,4,0]
        ],
        convexity = 5
    );
}

// One fin mounted to one wall.
// dir:
//   "east"  = right wall, points left
//   "west"  = left wall, points right
//   "north" = far outer wall of top cup, points downward
//   "south" = far outer wall of bottom cup, points upward
module mountedBladeFin(centerY, dir="east") {
    if (dir == "east") {
        translate([baseCupHalfX - finWallInset, centerY, finBottomZ])
            rotate([0,0,180])
                bladeFin(finDepth, finWidth, finThickness, finHeight, finLeanDeg);
    }
    else if (dir == "west") {
        translate([-baseCupHalfX + finWallInset, centerY, finBottomZ])
            bladeFin(finDepth, finWidth, finThickness, finHeight, finLeanDeg);
    }
    else if (dir == "north") {
        translate([0, centerY + baseCupHalfY - finWallInset, finBottomZ])
            rotate([0,0,-90])
                bladeFin(finDepth, finWidth, finThickness, finHeight, finLeanDeg);
    }
    else if (dir == "south") {
        translate([0, centerY - baseCupHalfY + finWallInset, finBottomZ])
            rotate([0,0,90])
                bladeFin(finDepth, finWidth, finThickness, finHeight, finLeanDeg);
    }
}

// 3 fins per cup:
// left, right, and outer end wall
module cupFins(centerY, isTopCup=true) {
    mountedBladeFin(centerY, "east");
    mountedBladeFin(centerY, "west");

    if (isTopCup)
        mountedBladeFin(centerY, "north");
    else
        mountedBladeFin(centerY, "south");
}

module allFins() {
    cupFins( baseCupCenterOffset, true);
    cupFins(-baseCupCenterOffset, false);
}

// -----------------------------
// Final model
// -----------------------------
union() {
    difference() {
        loftShape(outerBottomPts, outerTopPts, 0, height);
        loftShape(innerBottomPts, innerTopPts, bottomThickness, height);
    }

    allFins();
}

// -----------------------------
// Optional 2D debug views
// -----------------------------
// polygon(points = outerBottomPtsRaw);
// translate([250,0,0]) polygon(points = outerBottomPts);
// translate([0,-250,0]) polygon(points = innerBottomPtsRaw);
// translate([250,-250,0]) polygon(points = innerBottomPts);