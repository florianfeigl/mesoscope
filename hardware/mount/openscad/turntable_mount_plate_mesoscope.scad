// Mesoscope turntable mount plate — "Befestigungsebene" (PRINTABLE adapter)
// ---------------------------------------------------------------------------
// Two plates joined by a short web (2026-12-11):
//   1. AUFHÄNGUNG — the plate fitted to the Z-motor's two mounting screws IN
//      PLACE OF the front (Z) cable tidy (details below).
//   2. BODENPLATTE — a flat horizontal bolt flange, since 2026-12-15 bolted
//      STRAIGHT onto the rotating turntable platform (no stand any more; the
//      electronics drawer moved behind the central column, see
//      turntable_drawer_housing_mesoscope.scad): four M3 on the upstream
//      base_mounting_holes pattern into captive nuts in the platform,
//      cap-head counterbores on top.
//   3. STEG — the plate's lower cross-bar (the bottom of the U, below the
//      wire-cover cut-out) ends only ~2.5 mm above the Bodenplatte and has no
//      body material underneath, so it is hulled straight down onto it. The
//      screw heads, motor can and wire cover stay free (they are all above the
//      cross-bar).
//
// AUFHÄNGUNG:
//
// Geometry is single-sourced from upstream cable_tidies.scad / z_axis.scad:
//   * frame: z_cable_tidy_frame(params, z_extra = motor_bracket_h()) — origin
//     on the motor axis in the plane of the TOP of the 28BYJ-48 mounting tabs,
//     +z outward along the motor axis (where the cable tidy sits under the
//     screw heads), screws at [±17.5, 12], motor can centred on [0, 12].
//   * outline: cable_tidy_body(h, curve_both = true) — the front cable tidy's
//     footprint, front edge cut back to the screw line. The printed body has
//     its own wall rising outward of the tab plane just beyond the screws (from
//     ~r 4.5 around each screw, y > ~13 in this frame), so only the tidy's d=8
//     screw bosses may reach past y = 12.
//   * cut-outs: motor can (d=29) and wire cover (connector), as the tidy.
// Unlike the tidy (1.5 mm under the screw heads) the plate is full plate_t
// thick everywhere, so it is stiff enough to carry the body. Screws: M3x12
// into CAPTIVE M3 NUTS in the body's motor lugs (nut traps ported from upstream
// master, 2026-12-15; hq_camera only had M4 self-tap holes -- the test print
// used M4 because M3 could not self-tap). Heads sit in a screw_cbore_h deep
// counterbore, leaving plate_t - screw_cbore_h = 3 mm under the head
// (3 + 0.8 tab + 9 lug down to the nut -> M3x12..14).
//
// INTEGRATED (default since 2026-12-15): the adapter is printed as part of the
// turntable platform -- turntable_platform_integrated_mesoscope.scad calls
// turntable_mount_plate(integrated = true) (NO Bodenplatte: the web stands directly on the platform top) next to
// the carousel's platform_disc(); build_mount_plate.sh builds it in the upstream
// clone (re-importing an exported STL/OFF fails in CGAL: "mesh not closed").
// The separate adapter stays buildable (build_mount_plate.sh adapter).
//
// Modelled in WORLD / turntable-scene coordinates (body placed with
// translate([0, -pivot_y, oa_z]) rotate([-90, 0, 0]), as in
// turntable_mount_mesoscope.scad), so the scene imports it with no transform
// and it co-registers with the body. Print it flat on its tab-side face.
//
// Copied into the upstream clone's openscad/ dir by build_mount_plate.sh so the
// `use` paths resolve.

use <libs/microscope_parameters.scad>
use <libs/main_body_structure.scad>
use <libs/utilities.scad>
use <libs/z_axis.scad>
use <cable_tidies.scad>
use <turntable_lift_mesoscope.scad>   // head-lift layout functions (lift_*)

$fn = 48;
params = default_params();

// --- turntable-scene layout constants (MUST match turntable_mount_mesoscope.scad) ---
pivot_y = -75;      // yaw axis behind the body + HQ camera (was -32: optics/camera hit the column)
plat_top = 48;      // world z of the turntable platform top (= Bodenplatte underside)
adapter_oa_dz = 101.78;  // Bodenplatte underside -> optical axis (fixed by this adapter + body)
oa_z    = plat_top + adapter_oa_dz;   // world z of the optical axis (149.78)

// --- plate parameters ---
integrated = false;  // true: variant printed as part of the platform (no Bodenplatte bolt holes)
part = "adapter";    // adapter | carriage (head-lift carriage, default on the turntable since 2026-12-15)

plate_t    = 6;     // plate thickness (upstream cable tidy height)
motor_screw_clear_d = 3.4;   // M3 clearance (motor tabs -> captive M3 nuts in the body's lugs, 2026-12-15)
screw_cbore_d    = 6.4;   // counterbore for the M3 head (d 5.5); opens into the can cut-out (tangent at 6.0 = non-manifold)
screw_cbore_h    = 3;     // counterbore depth -> 3 mm under the head, M3x12 into the nut
motor_d    = 29;    // 28BYJ-48 can (d=28) + Spiel (as the tidy)
conn_box   = [20, 100];  // wire-cover cut-out: x width, y reach from y=-6 (as the tidy)

screw_sep  = motor_screw_separation();   // 35
bar_y      = -6;    // the plate's lower cross-bar is y < bar_y (below the wire-cover cut-out)

// --- Bodenplatte (platform side) ---
m3_clear_d       = 3.4;    // M3 clearance
cbore_d          = 6.5;    // M3 cap-head counterbore
cbore_h          = 4;
stand_mate_z     = plat_top;                       // Bodenplatte underside on the platform
base_t           = 8;                              // Bodenplatte thickness
pad_r            = 5;                              // bolt-pad radius around each stand hole
nut_reach        = 1;                              // holes run 1 mm past the underside (clean cut; nuts are in the platform)

echo(stand_holes_world = [for (h = base_mounting_holes(params)) [h.x, h.y - pivot_y, stand_mate_z]]);

// Frame of the Z cable tidy, in world coords.
module in_tidy_frame(){
    translate([0, -pivot_y, oa_z])
        rotate([-90, 0, 0])
            z_cable_tidy_frame(params, z_extra = motor_bracket_h())
                children();
}

// The tidy outline with its front edge cut back to the screw line (y = 12):
// the hull between the two d=8 screw bosses would otherwise touch the body's
// wall that starts at y ~13-17 between/outside the screws. Only the bosses
// themselves (r 4, verified clear of the body) reach past the screw line.
module plate_outline(){
    intersection(){
        cable_tidy_body(plate_t, curve_both = true);
        translate([-50, -50, -1]) cube([100, 50 + 12, plate_t + 2]);
    }
    for (sx = [-0.5, 0.5])
        translate([sx * screw_sep, 12, 0])
            cylinder(d = 8, h = plate_t);
}

module mount_plate(){
    difference(){
        plate_outline();
        // motor can
        translate([0, 12, -1]) cylinder(d = motor_d, h = plate_t + 2);
        // wire cover / connector
        translate([-conn_box[0]/2, -6, -1]) cube([conn_box[0], conn_box[1], plate_t + 2]);
        // the two Z-motor screws
        for (sx = [-0.5, 0.5])
            translate([sx * screw_sep, 12, -1])
                cylinder(d = motor_screw_clear_d, h = plate_t + 2, $fn = 24);
        // head counterbores (head side = top, z = plate_t)
        for (sx = [-0.5, 0.5])
            translate([sx * screw_sep, 12, plate_t - screw_cbore_h])
                cylinder(d = screw_cbore_d, h = screw_cbore_h + 1, $fn = 32);
    }
}

// --- Bodenplatte -----------------------------------------------------------
module stand_pad_centres(){
    for (h = base_mounting_holes(params))
        translate([h.x, h.y - pivot_y, stand_mate_z]) children();
}
module base_plate(){
    hull() stand_pad_centres() cylinder(r = pad_r, h = base_t, $fn = 32);
}
module stand_holes(){
    stand_pad_centres(){
        translate([0, 0, -nut_reach])
            cylinder(d = m3_clear_d, h = base_t + nut_reach + 2, $fn = 24);
        translate([0, 0, base_t - cbore_h])
            cylinder(d = cbore_d, h = cbore_h + 2, $fn = 24);
    }
}

// --- Steg: the plate's lower cross-bar hulled straight down onto the base ----
module cross_bar(){
    in_tidy_frame()
        intersection(){
            plate_outline();
            translate([-50, -50, -1]) cube([100, 50 + bar_y, plate_t + 2]);
        }
}
module web(){
    hull(){
        cross_bar();
        translate([0, 0, stand_mate_z])
            linear_extrude(base_t) projection() cross_bar();
    }
}

module turntable_mount_plate(integrated = integrated){
    difference(){
        union(){
            in_tidy_frame() mount_plate();
            web();   // hulls the cross-bar straight down to plat_top
            // Bodenplatte only on the separate adapter: integrated, the web
            // roots directly in the platform top (2026-12-15)
            if (!integrated) base_plate();
        }
        if (!integrated) stand_holes();
    }
}

// --- HEAD-LIFT CARRIAGE (2026-12-15) -----------------------------------------
// The Aufhängung (unchanged, on the Z-motor screws) + a cross-beam under it +
// two LM8UU housings on the Ø8 rods + a tongue with a captive M5 nut on the
// lead screw. Modelled at the NOMINAL (mid-travel) position, so the optical
// axis is at oa_z; it moves +- lift_travel(). Layout: turntable_lift_mesoscope.scad.
// Clearances (checked on the STLs): beam/tongue below the body (body bottom
// z 68.7), end blocks x >= 40 (body |x| <= 38.9 below z 80), housings outside
// |x| 42, the Z motor can (x ±14, y >= 111) untouched.
lm_od   = lift_lm8uu()[0];
lm_len  = lift_lm8uu()[1];
hs_wall = 3;
module carriage_beam(){
    bz = lift_beam_z();
    translate([-43, 108, bz[0]]) cube([86, 16, bz[1] - bz[0]]);
    // end blocks rising to the housings
    for (sx = [-1, 1]) translate([sx > 0 ? 40 : -43, 108, bz[0]]) cube([3, 16, 80 - bz[0]]);
}
module carriage_housings(){
    z0 = lift_housing_z0();
    for (p = lift_rod_pos()) translate([p.x, p.y, z0])
        cylinder(d = lm_od + 2*hs_wall, h = lm_len + 3, $fn = 48);
}
module carriage_tongue(){
    bz = lift_beam_z(); sp = lift_screw_pos();
    // routed clear of the rod-socket boss on the platform (boss r 8; the
    // tongue keeps >= 9.2 mm from the rod axis, it dips below the boss top
    // at the lowest position)
    hull(){
        translate([30, 108, bz[0]]) cube([8, 4, bz[1] - bz[0]]);
        translate([sp.x, sp.y, bz[0]]) cylinder(d = 14, h = bz[1] - bz[0], $fn = 48);
    }
}
module lift_carriage(){
    bz = lift_beam_z(); sp = lift_screw_pos(); z0 = lift_housing_z0();
    difference(){
        union(){
            in_tidy_frame() mount_plate();
            hull(){ cross_bar(); translate([-21.5, 108, bz[0]]) cube([43, 16, bz[1] - bz[0]]); }
            carriage_beam();
            carriage_housings();
            carriage_tongue();
        }
        // LM8UU bores (pressed in from the top onto a 1.5 mm bottom lip) + rod clearance
        for (p = lift_rod_pos()) translate([p.x, p.y, 0]) {
            translate([0, 0, z0 + 1.5]) cylinder(d = lm_od + 0.2, h = 99, $fn = 48);
            translate([0, 0, z0 - 1]) cylinder(d = lift_rod_d() + 2, h = 99, $fn = 32);
        }
        // lead screw clearance + captive M5 nut, open from below (gravity preloads it)
        translate([sp.x, sp.y, bz[0] - 1]) cylinder(d = 6, h = 99, $fn = 24);
        translate([sp.x, sp.y, bz[0] - 0.05])
            cylinder(r = lift_nut()[0] / sqrt(3) + 0.25, h = lift_nut()[1] + 0.2, $fn = 6);
        // re-open the motor-screw counterbores / can cut-out that the beam hull may close
        in_tidy_frame() {
            translate([0, 12, -1]) cylinder(d = motor_d, h = plate_t + 2);
            for (sx = [-0.5, 0.5]) translate([sx * screw_sep, 12, -1])
                cylinder(d = motor_screw_clear_d, h = plate_t + 2, $fn = 24);
        }
    }
}

if (part == "carriage") lift_carriage();
else turntable_mount_plate();
