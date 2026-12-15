// Mesoscope — exploded view of the TILTED instrument (standalone, no turntable)
// ---------------------------------------------------------------
// Revised 2026-11-30: this scene now shows the real mesoscope INSTRUMENT in its
// horizontal-optical-axis pose (the same arrangement as the `mesoscope_only`
// cut of exploded_turntable.scad), dropping the old vertical/upright stack and
// its placeholder LED. Exploded bottom -> top along +Z:
//   electronics-drawer housing (+ drawer: Pi 5 + AI HAT+ + Sangaboard), which on
//   the turntable sits behind the central column (no stand since 2026-12-15)
//     -> printable Befestigungsebene adapter (Bodenplatte + Aufhängung on the Z-motor screws)
//     -> body tilted 90 deg (+ optics module + objective)
//     -> stock OpenFlexure illumination module (dovetail + condenser) bracketing
//        the sample plane for trans-illumination (light outside, objective inside).
// No turntable infrastructure (base plate, slewing hub, platform, central
// column, reactor ring, chips) and no counterweight — this is the instrument on
// its own. The full turntable scene lives in exploded_turntable.scad.
//
// COPIED into the upstream clone's rendering/ directory by build_exploded.sh, so
// the `use` paths below resolve from that location (same pattern as
// exploded_turntable.scad). The mount file supplies the tilt transform via
// microscope()/optical_axis_line(); housing/drawer/adapter come from our STLs;
// the stock condenser is built from the body's own illumination.scad modules.

use <../../../hardware/mount/openscad/turntable_mount_mesoscope.scad>
use <../openscad/libs/utilities.scad>
use <../openscad/libs/microscope_parameters.scad>
use <../openscad/libs/illumination.scad>
use <../openscad/libs/lib_microscope_stand.scad>
use <librender/assembly_parameters.scad>
use <librender/render_utils.scad>
use <librender/render_settings.scad>
use <librender/electronics.scad>

$fn = 48;

// 0 = assembled, 1 = fully exploded (override with -D explode=0.5 etc.)
explode = 1;

// 0 = labels face the default (front) camera; 1 = mirror + reposition the labels
// so they read correctly from the opposite (back) camera (-D label_back=1).
label_back = 0;

// 1 = draw the text labels; 0 = geometry + guide line only (-D show_labels=0).
show_labels = 1;

// --- mirrored layout parameters (keep in sync with turntable_mount_mesoscope.scad) ---
oa_z        = 149.78;   // optical axis z (adapter straight on the platform)
plat_top    = 48;       // platform top z (= mount plat_top; keeps oa_z consistent)
carousel    = 0;        // microscope pose (points +Y)
pivot_y     = -75;      // yaw axis behind the body (= mount pivot_y)
model_top_dz = 47.13;   // body max-Z rel. to optical axis (mirrored)

// --- housing + drawer + adapter sources (relative to upstream rendering/) ---
STL         = "../../../hardware/stl/models/";
HOUSING_STL = str(STL, "turntable_drawer_housing_mesoscope.stl");
DR_PLACE    = [-(-5.5 + 91) / 2, -103, plat_top + 3];   // drawer frame in world
DRAWER_STL  = str(STL, "electronics_drawer_mesoscope.stl");
ADAPTER_STL = str(STL, "turntable_mount_plate_mesoscope.stl");
params      = render_params();

// board heights inside the drawer (hardware/stand/openscad/microscope_stand_readme.md)
pi5_z   = 5.5;
aihat_z = 18.4;
sanga_z = 34.2;
drawer_slide = 90;   // mm the drawer is pulled out of its housing (+X)

// explosion offsets (mm, scaled by `explode`), bottom -> top
ex_stand   = 0;      // drawer housing + drawer base
ex_boards  = 12;     // per-board separation inside the exploded drawer
ex_bracket = 90;     // printable Befestigungsebene adapter
ex_scope   = 170;    // tilted body + optics + objective
ex_illum   = 250;    // stock OpenFlexure illumination module (dovetail + condenser)

function ez(v) = [0, 0, v * explode];

// Body-native params for the illumination module geometry.
body_params = default_params();

// STOCK OpenFlexure illumination module for TRANS-ILLUMINATION ACROSS the chip.
// Standard condenser clipped straight into the body's own female illumination
// dovetail (NO custom extension): its lens focuses at the sample plane and its
// tip reaches ~20.85 mm past the objective tip, so the beam runs condenser ->
// sample -> working gap -> objective, exactly as in the upright OpenFlexure,
// only tilted 90 deg. Placed at its STOCK position inside the SAME body
// transform, so it tracks the body pose by construction.
module body_illumination(theta) {
    rotate([0, 0, theta])
    translate([0, -pivot_y, oa_z]) rotate([-90, 0, 0]) {
        coloured_render([0.75, 0.75, 0.78]) illumination_dovetail(body_params, h = 40);
        place_part(condenser_pos()) {
            color([0.30, 0.55, 0.85, 0.95]) condenser();
            color([0.20, 0.40, 0.65])       condenser_lid();
        }
    }
}

// Electronics-drawer HOUSING behind the central column (world-coord STL) with the
// real drawer + board stack, pulled out tangentially (+X) when exploded. Drawer
// placement mirrors turntable_drawer_housing_mesoscope.scad::in_drawer_frame.
module housing_and_drawer() {
    coloured_render([0.35, 0.35, 0.40]) import(HOUSING_STL, convexity=6);
    translate(DR_PLACE + [drawer_slide * explode, 0, 0]) {
        coloured_render(extras_colour()) import(DRAWER_STL, convexity=6);
        inset = electronics_drawer_board_inset();
        // Raspberry Pi 5 (85 x 56 board)
        translate(inset + [0, 0, pi5_z] + ez(ex_boards)){
            color("ForestGreen") cube([85, 56, 1.6]);
            color("#404040") translate([22, 22, 1.6]) cube([15, 15, 2.5]); // BCM2712
            color("#303030") translate([70, 5, 1.6]) cube([14, 13, 15]);   // USB stack
            color("#303030") translate([70, 22, 1.6]) cube([14, 13, 15]);
            color("#303030") translate([70, 40, 1.6]) cube([14, 15, 13]);  // Ethernet
        }
        // AI HAT+ (Hailo-8) — HAT+ outline 65 x 56
        translate(inset + [0, 0, aihat_z] + ez(2*ex_boards)){
            color("ForestGreen") cube([65, 56, 1.6]);
            color("#202020") translate([25, 20, 1.6]) cube([14, 14, 1.5]);  // Hailo-8
            color("black") translate([0, 3, 1.6]) cube([51, 5, 8.5]);       // 40-pin header
        }
        // Sangaboard v0.5 (65 x 57) — motor controller
        translate(inset + [0, 0, sanga_z] + ez(3*ex_boards)){
            color("DarkOliveGreen") cube([65, 57, 1.6]);
        }
    }
}

// ===================== ASSEMBLY =====================
// drawer housing + drawer (behind where the column runs on the turntable)
translate(ez(ex_stand)) rotate([0, 0, carousel]) housing_and_drawer();
// printable Befestigungsebene adapter (world-coord STL, own explosion layer)
translate(ez(ex_bracket))
    rotate([0, 0, carousel])
        coloured_render([0.90, 0.60, 0.30]) import(ADAPTER_STL, convexity=8);
// tilted body (+ optics + objective) + optical-axis guide
translate(ez(ex_scope)) {
    microscope(carousel);
    optical_axis_line(carousel);
}
// stock OpenFlexure illumination module (dovetail + condenser) bracketing sample
translate(ez(ex_illum)) body_illumination(carousel);

// ===================== GUIDE LINE + LABELS =====================
if (explode > 0) {
    guide_top = oa_z + model_top_dz + ex_illum * explode;
    color("Gray", 0.5) translate([0, 0, -8]) cylinder(d = 1, h = guide_top + 8, $fn = 16);
    if (show_labels)
        for (t = [[ "drawer housing", plat_top + 30],
                  [ "adapter",        oa_z - 60 + ex_bracket * explode],
                  [ "body + optics",  oa_z + ex_scope * explode],
                  [ "condenser",      oa_z + ex_illum * explode]])
            color("DimGray")
            translate([label_back ? -110 : 110, 0, t[1]]) rotate([90, 0, 0])
                linear_extrude(0.5)
                    if (label_back) mirror([1, 0, 0]) text(t[0], size=8, halign="left");
                    else text(t[0], size=8, halign="left");
}
