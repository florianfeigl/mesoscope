// Mesoscope — exploded view of the TURNTABLE stack (central Drehteller)
// ---------------------------------------------------------------
// Re-uses the massing modules of hardware/mount/openscad/turntable_mount_mesoscope.scad
// (via `use`, so its own assembly section is NOT emitted) and pulls the layers
// apart along +Z. The reactor ring is RAISED above the body and carried by a
// true CENTRAL COLUMN on the yaw axis (cap + spokes), reachable because the axis
// sits BEHIND the body + HQ camera (pivot_y = -75). Since 2026-12-15 there is NO
// stand: the printable Befestigungsebene adapter bolts straight onto the
// rotating platform, and the electronics drawer (Pi 5 + AI HAT+ + Sangaboard)
// sits in its own housing BEHIND the column (also the counterweight). The ring
// is SYMMETRIC (no service sector); the real OpenFlexure illumination module
// (dovetail arm + condenser) rides on the body head.
//   base plate -> slewing hub/bearing -> rotating platform
//     -> electronics-drawer housing (behind the column) + drawer
//     -> Befestigungsebene adapter (printed in one piece with the platform; Aufhängung on the Z-motor screws)
//     -> tilted microscope (+ OpenFlexure illumination module)
//     -> fixed central group (column + hub cap + raised ring board)
//     -> bioreactor chips hanging inward (every station).
// Copied into the upstream rendering/ directory by build_exploded.sh; the
// `use` paths below are relative to that location. The microscope STL path
// inside turntable_mount_mesoscope.scad resolves relative to that file; the
// housing + drawer STLs are imported here with the upstream render library
// (same pattern as exploded_view.scad / exploded_drawer.scad).
//
// `use` imports modules (they read their own file's globals); only the few
// numbers used in THIS file's own top-level math are MIRRORED (keep in sync):
//   n_reactors = 6, gp_t = 8, oa_z = 149.78, reactor_h = 40,
//   R_window = 150, reactor_t = 16 (chip optical-window radius + thickness,
//   used to place the trans-illumination condenser past the chip's outer face).

use <../../../hardware/mount/openscad/turntable_mount_mesoscope.scad>
use <../../../hardware/mount/openscad/turntable_lift_mesoscope.scad>
// upstream render library for the real stand + electronics drawer
use <../openscad/libs/utilities.scad>
use <../openscad/libs/microscope_parameters.scad>
use <../openscad/libs/illumination.scad>
use <../openscad/libs/lib_microscope_stand.scad>
use <librender/assembly_parameters.scad>
use <librender/render_utils.scad>
use <librender/render_settings.scad>
use <librender/electronics.scad>

// 0 = assembled, 1 = fully exploded
explode = 1;

// 1 = render ONLY the mesoscope instrument stack (drawer housing + electronics
// drawer -> printable Befestigungsebene adapter -> tilted body), dropping the
// turntable infrastructure (base plate, slewing hub, platform, central column,
// hub cap, reactor ring, chips) and the ring-specific accessories (counterweight,
// head LED arm). Used for the "mesoscope only" exploded figure.
mesoscope_only = 0;

// --- mirrored layout parameters (for this file's own expressions) ---
n_reactors    = 6;                         // angular stations (= mount n_reactors)
station_deg   = 360 / n_reactors;
gp_t          = 8;
oa_z          = 149.78;                    // optical axis z (adapter straight on the platform)
plat_top      = 48;                        // turntable platform top (= mount plat_top)
reactor_h     = 40;
reactor_t     = 16;                        // chip radial thickness (imaged through)
R_window      = 150;                       // chip optical-window radius (inner face, = mount R_window)
carousel      = 0;                         // microscope pose (points +Y)
pivot_y       = -75;                       // yaw axis behind the body (= mount pivot_y)

// --- housing + drawer sources (relative to upstream rendering/) ---
STL         = "../../../hardware/stl/models/";
HOUSING_STL = str(STL, "turntable_drawer_housing_mesoscope.stl");
DR_PLACE    = [-(-5.5 + 91) / 2, -103, plat_top + 3];   // drawer frame in world
DRAWER_STL  = str(STL, "electronics_drawer_mesoscope.stl");
ADAPTER_STL = str(STL, "turntable_mount_plate_mesoscope.stl");
PLATFORM_STL = str(STL, "turntable_platform_mesoscope.stl");   // with the head-lift rod sockets
CARRIAGE_STL = str(STL, "turntable_lift_carriage_mesoscope.stl");
LIFT_BRACKET_STL = str(STL, "turntable_lift_bracket_mesoscope.stl");
params     = render_params();

// board heights inside the drawer (hardware/stand/openscad/microscope_stand_readme.md)
pi5_z   = 5.5;
aihat_z = 18.4;
sanga_z = 34.2;
drawer_slide = 90;   // mm the drawer is pulled out of its housing (+X)

// explosion offsets (mm, scaled by `explode`), bottom -> top. The chips HANG
// DOWN from the ring, so they explode to a level BELOW the ring board
// (ex_chips < ex_fixed) — otherwise they would poke up through the ring.
ex_hub      = 35;
ex_platform = 80;
ex_stand    = 140;   // drawer housing + drawer (behind the column)
ex_boards   = 12;    // per-board separation inside the exploded drawer
ex_bracket  = 160;   // printable Befestigungsebene adapter (its own layer)
ex_scope    = 250;
ex_illum    = 330;   // OpenFlexure illumination module (dovetail arm + condenser)
ex_chips    = 420;   // chips hang below the ring (kept under ex_fixed)
ex_fixed    = 540;   // central column + hub cap + raised ring board (topmost)

function ez(v) = [0, 0, v * explode];

// Body-native params for the illumination module geometry (below).
body_params = default_params();

// STOCK OpenFlexure illumination module for TRANS-ILLUMINATION ACROSS the chip.
// This is the standard condenser, clipped straight into the body's own female
// illumination dovetail (NO custom extension): its lens focuses at the sample
// plane (native Z = sample_z = 75) and its tip reaches ~20.85 mm past the
// objective tip, so the beam runs condenser -> through the 16 mm chip -> working
// gap -> objective. With the chip ring pulled in to R_window = 107 (= objective
// tip radius + 3.35 mm working distance), the objective sits on the chip's INNER
// face and the condenser on the OUTER face — the chip is bracketed between them,
// exactly as in the upright OpenFlexure, only tilted 90 deg. The condenser is
// placed at its STOCK position (condenser_pos()) inside the SAME body transform
// (translate([0,-pivot_y,oa_z]) rotate([-90,0,0])), so it tracks the body pose BY
// CONSTRUCTION. Shown in BOTH the mesoscope-only instrument figure and the full
// turntable figure, so the trans-illumination optics read consistently.
module body_illumination(theta) {
    rotate([0, 0, theta])
    translate([0, -pivot_y, oa_z]) rotate([-90, 0, 0]) {
        // the body's own female illumination dovetail
        coloured_render([0.75, 0.75, 0.78]) illumination_dovetail(body_params, h = 40);
        // the STOCK condenser + lid, at their stock in-body placement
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

// turntable infrastructure (dropped for the mesoscope-only figure)
if (!mesoscope_only) {
    base_plate();
    translate(ez(ex_hub))      { hub_bearing(); turntable_drive(carousel); }
    // real platform STL: disc + head-lift rod sockets
    translate(ez(ex_platform)) rotate([0, 0, carousel])
        coloured_render([0.85, 0.75, 0.20]) import(PLATFORM_STL, convexity = 8);
}
// drawer housing + drawer behind the column (world-coord STL, on the platform top)
translate(ez(ex_stand)) rotate([0, 0, carousel]) housing_and_drawer();
// Head lift (2026-12-15): rods, lead screw, coupler + 28BYJ bracket stay on the
// platform layer; the CARRIAGE (Aufhängung + beam + LM8UU housings) gets its own
// layer below the body. The mesoscope-only cut keeps the plain adapter.
if (mesoscope_only)
    translate(ez(ex_bracket))
        rotate([0, 0, carousel])
            coloured_render([0.90, 0.60, 0.30]) import(ADAPTER_STL, convexity=8);
else {
    translate(ez(ex_platform)) rotate([0, 0, carousel]) {
        coloured_render([0.35, 0.35, 0.40]) import(LIFT_BRACKET_STL, convexity = 6);
        lift_hardware(bearings = false);
    }
    translate(ez(ex_bracket)) rotate([0, 0, carousel]) {
        coloured_render([0.90, 0.60, 0.30]) import(CARRIAGE_STL, convexity = 8);
        lift_hardware(fixed = false);
    }
}
// tilted body (+ optical-axis guide)
translate(ez(ex_scope)) {
    microscope(carousel);
    optical_axis_line(carousel);
}
// real OpenFlexure illumination module (dovetail arm + condenser) on the body —
// shown in BOTH the mesoscope-only and the full turntable figures (its own
// explosion layer). It replaces the earlier custom head LED arm in the ring
// scene so the trans-illumination optics read consistently across all figures.
translate(ez(ex_illum)) body_illumination(carousel);
// ring-specific accessories + fixed central group + chips: full scene only
if (!mesoscope_only) {
    translate(ez(ex_fixed)) {
        central_column();
        ring_hub_cap();
        reactor_ring_board();
    }
    translate(ez(ex_chips))
        for (i = [0 : n_reactors - 1]) reactor(i * station_deg);
}

// central assembly guide line along the yaw axis
if (explode > 0) {
    model_top_dz = 47.13;                              // body max-Z rel. to optical axis (mirrored)
    guide_top = mesoscope_only
        ? oa_z + model_top_dz + ex_illum * explode     // illumination module tops the cut
        : oa_z + reactor_h + ex_fixed * explode;
    color("Gray", 0.5) translate([0, 0, -gp_t])
        cylinder(d = 1, h = guide_top + gp_t, $fn = 16);
}
