// =========================
// Rectangular Cup Fit Rings
// Units: mm
// =========================

baseX = 69;
baseY = 63.5;

topX = 85;
topY = 78;

baseRingHeight = 10;
topRingHeight = 5;
wallThickness = 1.2;
cornerRadius = 4;
ringGap = 20;

$fn = 48;

module roundedRect(x, y, r) {
    safeRadius = min(r, x/2 - 0.01, y/2 - 0.01);
    offset(r = safeRadius)
        offset(delta = -safeRadius)
            square([x, y], center = true);
}

module rectangularRing(outerX, outerY, height, wall, outerRadius) {
    innerX = outerX - 2 * wall;
    innerY = outerY - 2 * wall;
    innerRadius = max(0.01, outerRadius - wall);

    difference() {
        linear_extrude(height = height)
            roundedRect(outerX, outerY, outerRadius);

        translate([0, 0, -0.05])
            linear_extrude(height = height + 0.1)
                roundedRect(innerX, innerY, innerRadius);
    }
}

leftOffset = -(topX/2 + ringGap/2);
rightOffset = (topX/2 + ringGap/2);

translate([leftOffset, 0, 0])
    rectangularRing(baseX, baseY, baseRingHeight, wallThickness, cornerRadius);

translate([rightOffset, 0, 0])
    rectangularRing(topX, topY, topRingHeight, wallThickness, cornerRadius);