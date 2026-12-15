// Electronics-drawer housing for the turntable (2026-12-15) — PRINTABLE, STANDALONE
// ---------------------------------------------------------------------------
// On the turntable the upstream microscope stand is gone: the Befestigungsebene
// adapter (turntable_mount_plate_mesoscope.scad) bolts STRAIGHT onto the
// rotating platform, and the electronics drawer (Pi 5 + AI HAT+ + Sangaboard)
// moves BEHIND the fixed central column into this housing. Reason: the
// one-piece stand (~170 x 134 mm, drawer inside) sat across the yaw axis and cut
// through the central column (r 22) over its whole height.
//
// The drawer (unchanged electronics_drawer_mesoscope.stl) is an L: floor +
// port wall (drawer y 0) + front panel (drawer x 88.5..91). The housing adds
// floor, the far wall (column side), the back wall and the roof, and stays open
// where the drawer's own walls close it. The drawer slides out tangentially
// (+X); its port wall faces radially outward. It sits on the counterweight side,
// so the electronics balance the cantilevered body (replaces the counterweight).
//
// World axes as turntable_mount_mesoscope.scad / turntable_carousel_mesoscope.scad:
// Z = yaw axis, platform top at z = plat_top. Modelled in WORLD coordinates.
// Fastening: 4x M3 into heat-set inserts in the platform (same as the adapter).
// Cables (camera ribbon, Z motor) run from the body around the column into the
// housing: plan a 300-500 mm HQ camera ribbon (the stock 200 mm one is short).
//
// Build: hardware/mount/openscad/build_carousel.sh drawer_housing

part = "all";   // housing | all (assembled check, + ghost column/drawer)

$fn = 64;
EPS = 0.05;

// ========= KEEP IN SYNC with turntable_carousel_mesoscope.scad =========
col_r        = 22;     // fixed central column radius
hub_top      = 40;     // platform underside (hub top flange)
plat_t       = 8;      // printable platform thickness (heat-set inserts)
plat_top     = hub_top + plat_t;   // 48: parts stand here
col_clear_r  = 27.5;   // keep-out around the axis (column 22 + platform bore 27.9)

// ========= fasteners =========
m3_clear_d   = 3.4;
foot_w       = 12;     // foot tab diameter

// ========= 2) DRAWER HOUSING =========
// Drawer (electronics_drawer_mesoscope.stl, native frame): floor z 0..2,
// port wall y 0..2.5 (x -5.5..91, z 0..60), front panel x 88.5..91 (y 0..72),
// lock lug y 2.5..7.5, x -5..-0.6, z 27..38 with an M3 hole along Y at x -2.7, z 35.
dr_x0 = -5.5; dr_x1 = 88.5;   // housing interior in drawer x (panel closes x > 88.5)
dr_y1 = 72;                   // drawer depth (drawer y)
dr_h  = 60;                   // drawer height
gap   = 0.5;                  // sliding clearance
hw    = 3;                    // housing wall / floor / roof
// placement: drawer y = dr_y1 side faces the column, at world y = -col_clear_r
dr_wy0 = -col_clear_r - hw - gap - dr_y1;     // world y of drawer y = 0 (outer port wall)
dr_wx0 = -(dr_x0 + 91) / 2;                   // centre the drawer on x = 0
dr_wz0 = plat_top + hw;                       // drawer floor sits on the housing floor
module in_drawer_frame() translate([dr_wx0, dr_wy0, dr_wz0]) children();

module part_housing() {
    ix0 = dr_x0 - gap - hw;  ix1 = dr_x1;          // housing x extent (drawer frame)
    iy0 = 0;                 iy1 = dr_y1 + gap + hw;
    difference() {
        in_drawer_frame() union() {
            translate([ix0, iy0, -hw]) cube([ix1 - ix0, iy1 - iy0, hw]);                // floor
            translate([ix0, iy1 - hw, -hw]) cube([ix1 - ix0, hw, dr_h + gap + 2*hw]);   // inner wall (column side)
            translate([ix0, iy0, -hw]) cube([hw, iy1 - iy0, dr_h + gap + 2*hw]);        // back wall
            translate([ix0, iy0, dr_h + gap]) cube([ix1 - ix0, iy1 - iy0, hw]);         // roof
            // lock boss behind the drawer lug (M3 along Y through port wall + lug)
            translate([ix0, 7.5 + gap, 29]) cube([-0.6 - ix0, 7, 12]);   // tied to the back wall
            // floor guide rail along the port-wall side
            translate([ix0, -hw, -hw]) cube([ix1 - ix0, hw, hw + 2]);
            // foot tabs (M3 into platform heat-set inserts)
            for (fx = [ix0 + 6, ix1 - 6]) translate([fx, iy1 - hw + 6, -hw]) cylinder(d = foot_w, h = hw);
            for (fx = [ix0 + 6, ix1 - 6]) translate([fx, -hw - 6, -hw]) cylinder(d = foot_w, h = hw);
            for (fx = [ix0 + 6, ix1 - 6]) hull() {
                translate([fx, -hw - 6, -hw]) cylinder(d = foot_w, h = hw);
                translate([fx, 0, -hw]) cylinder(d = foot_w, h = hw);
            }
        }
        in_drawer_frame() {
            translate([-2.7, 0, 35]) rotate([-90, 0, 0]) cylinder(d = 2.6, h = 20, $fn = 24);  // self-tap M3
            for (fx = [ix0 + 6, ix1 - 6], fy = [-hw - 6, iy1 - hw + 6])
                translate([fx, fy, -hw - EPS]) cylinder(d = m3_clear_d, h = hw + 2*EPS, $fn = 24);
            // cable pass in the inner wall (towards the body)
            translate([30, iy1 - hw - EPS, 20]) cube([30, hw + 2*EPS, 25]);
        }
        // never into the column keep-out
        translate([0, 0, plat_top - 1]) cylinder(r = col_clear_r, h = 100);
    }
}

// world footprint of the platform foot holes (for turntable_carousel_mesoscope.scad)
function housing_foot_holes() = [for (fx = [dr_x0 - gap - hw + 6, dr_x1 - 6],
                                      fy = [-hw - 6, dr_y1 + gap + 6])
                                     [fx + dr_wx0, fy + dr_wy0]];
echo(housing_foot_holes = housing_foot_holes());

if (part == "housing") part_housing();
else {
    color([0.3, 0.3, 0.35]) part_housing();
    %cylinder(r = col_r, h = 300);
    %in_drawer_frame() import("../../stl/models/electronics_drawer_mesoscope.stl");
}
