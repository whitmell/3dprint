// Dimensions (mm)
baseX = 69;
baseY = 59.5;

topX = 85;
topY = 69.5;

height = 71;

wallThickness = 1.0;
bottomThickness = 1.5;

cornerRadius = 5; // 0.3 cm = 3 mm

// Rounded rectangle helper
module roundedRect(x, y, r) {
    offset(r = r)
        offset(delta = -r)
            square([x, y], center = true);
}

// Outer shell
module outerShell() {
    linear_extrude(height = height, scale = [topX/baseX, topY/baseY])
        roundedRect(baseX, baseY, cornerRadius);
}

// Inner cavity
module innerCavity() {
    translate([0, 0, bottomThickness])
    linear_extrude(
        height = height - bottomThickness,
        scale = [
            (topX - 2*wallThickness)/(baseX - 2*wallThickness),
            (topY - 2*wallThickness)/(baseY - 2*wallThickness)
        ]
    )
    roundedRect(baseX - 2*wallThickness, baseY - 2*wallThickness, cornerRadius - wallThickness);
    
    roundedRect(baseX - 2*wallThickness, baseY - 2*wallThickness, cornerRadius);
}

// Final
difference() {
    outerShell();
    innerCavity();
}