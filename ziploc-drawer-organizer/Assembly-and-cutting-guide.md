# Ziploc drawer organizer

## Verify before printing or cutting

The model uses a **provisional 101.60 mm (4 in) overall height**, **6.35 mm (¼ in) plywood**, and outside depths of **139.70 mm (5½ in)** for gallon and **336.55 mm (13¼ in)** for the small module. Measure the plywood with calipers, check the drawer at its tightest point through its full travel, and test your actual bag stacks. Quart occupies the front 127 mm to the first divider centerline. Sandwich and snack split the remaining depth evenly. The slot sizes are starting dimensions. Test dispensing and lid removal before cutting both finished lids.

Both modules are **287.375 mm wide**. The gallon compartment is **282.575 mm clear**, and quart, sandwich, and snack are each **222.250 mm clear**. The undivided auxiliary cavity is **57.925 mm clear**, on the right under the small module lid. Base thickness is 3.2 mm. Walls and dividers are 2.4 mm, with a stepped wall at the top to seat the plywood flush inside the locating rim.

The front-to-back layout uses a 2 mm gap between modules and allows 2 mm at each drawer edge. That calls for at least **291.375 mm inside width, 482.25 mm inside depth, and 103.60 mm inside height plus compressed mounting tape thickness**. Enter measured drawer dimensions and tape thickness in OpenSCAD to check that layout. The modules are independent and can be positioned separately wherever they fit.

## Print and assemble

| STL | Position | Measured STL width × depth × height (mm) |
|---|---|---|
| G1 | Gallon left | 151.688 × 139.700 × 101.600 |
| G2 | Gallon right | 143.688 × 139.700 × 101.600 |
| S1 | Small front left, quart | 233.850 × 135.000 × 101.600 |
| S2 | Small rear left, sandwich and snack | 233.850 × 209.550 × 101.600 |
| S3 | Small rear right, auxiliary | 61.525 × 209.550 × 101.600 |
| S4 | Small front right, auxiliary | 61.525 × 135.000 × 101.600 |

1. Import the STLs as millimeters. Print base-down as supplied. Check your slicer's usable bed area, including any brim and machine exclusions. The widest part leaves 11.15 mm total across the nominal plate.
2. Dry-fit G1 to G2. On the small module, arrange S1 and S4 in front of S2 and S3, respectively. Dry-fit both modules on a flat surface. Gently dress any tight keys or first-layer flare. The keys extend 8 mm and their sockets provide 0.20 mm clearance per side and at the tip.
3. Use an adhesive compatible with your filament. Glue the floor keys and mating wall faces within each module, keeping bases flat and lid ledges level while the adhesive cures. Keep adhesive out of the lid recess. Fit the two boxes into the drawer independently with double-sided mounting tape.

## Cut the plywood lids

Dimensions are finished sizes in millimeters. Measure the assembled recess before cutting. The default lid gives 0.35 mm clearance at each edge. Ease the corners as required by the printed recess. Use the attached SVG outlines at 100% or transfer the measurements below. The SVGs are full scale, with the front edge at the bottom when viewed on screen. If tiling on paper, turn off fit-to-page scaling and verify the printed outline width with a ruler.

| Lid | Finished width | Finished depth |
|---|---:|---:|
| Gallon | 284.275 | 136.600 |
| Small module | 284.275 | 333.450 |

All slot dimensions are measured from the **left and front edges of the cut plywood**. Slots run left to right. Length includes the rounded ends.

| Slot | Center from left | Center from front | Length × width |
|---|---:|---:|---:|
| Gallon | 142.1375 | 68.300 | 203.20 × 25.40 |
| Quart | 111.975 | 62.550 | 152.40 × 25.40 |
| Sandwich | 111.975 | 177.8375 | 152.40 × 25.40 |
| Snack | 111.975 | 282.0125 | 152.40 × 25.40 |

For hand cutting, drill the two 25.40 mm round ends of each slot. Their centers are 88.90 mm to either side of the gallon slot center or 63.50 mm to either side of each smaller slot center. Join the holes with straight tangent cuts and sand the edges smooth. Lift the small lid through a slot to access the auxiliary cavity.

### Fit the glue-on tray corner supports

Print eight copies of `tray_corner_support.stl`, four per tray. Each is a triangular block with 12 mm legs and a height of 5 mm. Place a triangular face flat on the build plate and print without supports.

Once the tray is assembled, dry-fit one block into each inside corner, with its two square sides against the tray walls. Lay a straightedge across the plywood ledge and bring the block up until its top is flush with the ledge. Glue the two square sides to the walls at that height. Keep adhesive off the top face, let it cure, then check that the lid sits flat on all four supports.

## Update the model

Open `organizer.scad` and edit the inputs at the top. Use `part = "assembly"` and `show_lids = true` to inspect the layout with the lids. Select each segment by its filename stem, render with F6, and export STL. Select `gallon_lid` or `small_lid`, render, and export SVG for updated plywood patterns. Recheck segment bounds in your slicer after changing dimensions.
