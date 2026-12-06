// =====================================
// Double cup-holder insert (TEST VERSION)
// Short print with correct taper
// Based on your original file
// =====================================

$fn = 32;

// -----------------------------
// Full dimensions (unchanged)
// -----------------------------
baseLength = 190;
topLength  = 200;
fullHeight = 70;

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

// -----------------------------
// TEST SETTINGS
// -----------------------------
testHeight = 20;   // <-- change to 10–20 mm

// interpolation factor
t = testHeight / fullHeight;

// lerp helper
function lerp(a, b, t) = a + (b - a) * t;

// interpolated top slice
testLength   = lerp(baseLength,   topLength,   t);
testEndWidth = lerp(baseEndWidth, topEndWidth, t);
testMidWidth = lerp(baseMidWidth, topMidWidth, t);
testEndLen   = lerp(baseEndLen,   topEndLen,   t);
testMidLen   = lerp(baseMidLen,   topMidLen,   t);

// -----------------------------
// Shell thickness
// -----------------------------
wallThickness   = 1.0;
bottomThickness = 0;   // faster test (no bottom)

// -----------------------------
// Corner rounding (unchanged)
// -----------------------------
cornerRadius = 6.0;
innerCornerRadius = max(0.4, cornerRadius - wallThickness);
cornerSegments = 10;

// -----------------------------
// Geometry functions (UNCHANGED)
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

function clamp(x, lo, hi) = x < lo ? lo : (x > hi ? hi : x);
function vAdd(a, b) = [a[0] + b[0], a[1] + b[1]];
function vSub(a, b) = [a[0] - b[0], a[1] - b[1]];
function vMul(a, s) = [a[0] * s, a[1] * s];
function vLen(a) = sqrt(a[0]*a[0] + a[1]*a[1]);
function vDot(a, b) = a[0]*b[0] + a[1]*b[1];
function vNorm(a) = let(L = vLen(a)) (L < 0.000001 ? [0,0] : [a[0]/L, a[1]/L]);
function cross2(a, b) = a[0]*b[1] - a[1]*b[0];

function inwardNormal(p1, p2) =
    let(e = vSub(p2, p1), L = vLen(e))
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
    (!convex) ? [pCurr] :
        [ for (s = [0:segs])
            let(a = a1 + (a2 - a1) * s / segs)
            [ center[0] + r * cos(a), center[1] + r * sin(a) ]
        ];

function roundedPolygonPoints(points, r, segs=6) =
    [ for (i = [0 : len(points)-1]) each roundedCornerChunk(points, i, r, segs) ];

function ptsAtZ(pts, z) = [ for (p = pts) [p[0], p[1], z] ];
function reversedIndices(n) = [ for (i = [n-1 : -1 : 0]) i ];

module loftShape(bottomPts2D, topPts2D, z0, z1) {
    n = len(bottomPts2D);

    bottom3D = ptsAtZ(bottomPts2D, z0);
    top3D    = ptsAtZ(topPts2D, z1);

    polyhedron(
        points = concat(bottom3D, top3D),
        faces = concat(
            [ reversedIndices(n) ],
            [ [ for (i = [0:n-1]) n + i ] ],
            [ for (i = [0:n-1])
                let(j = (i + 1) % n)
                [i, j, n + j, n + i]
            ]
        ),
        convexity = 10
    );
}

// -----------------------------
// Profiles
// -----------------------------
outerBottomPtsRaw = doubleHolderPoints(baseLength, baseEndWidth, baseMidWidth, baseEndLen, baseMidLen);
outerTopPtsRaw    = doubleHolderPoints(testLength, testEndWidth, testMidWidth, testEndLen, testMidLen);

innerBottomPtsRaw = insetPolygon(outerBottomPtsRaw, wallThickness);
innerTopPtsRaw    = insetPolygon(outerTopPtsRaw, wallThickness);

// Rounded
outerBottomPts = roundedPolygonPoints(outerBottomPtsRaw, cornerRadius, cornerSegments);
outerTopPts    = roundedPolygonPoints(outerTopPtsRaw,    cornerRadius, cornerSegments);

innerBottomPts = roundedPolygonPoints(innerBottomPtsRaw, innerCornerRadius, cornerSegments);
innerTopPts    = roundedPolygonPoints(innerTopPtsRaw,    innerCornerRadius, cornerSegments);

// -----------------------------
// Final
// -----------------------------
difference() {
    loftShape(outerBottomPts, outerTopPts, 0, testHeight);
    loftShape(innerBottomPts, innerTopPts, bottomThickness, testHeight);
}