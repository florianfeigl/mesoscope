// Turntable Mount Concept — schematic massing draft (parametric)
// ---------------------------------------------------------------
// Rotary variant of the "Halterung" milestone (re-design 2026-11-24,
// REVISED 2026-11-25): the tilted mesoscope sits on a CENTRAL TURNTABLE
// and rotates about a vertical yaw axis; the bioreactors stand on a FIXED
// RING and hang hochkant, facing inward. The optical axis stays horizontal
// and sweeps radially from station to station. "Only the microscope moves"
// still holds — the scan motion is rotary (angular pitch 360/n).
//
// REVISION 2026-11-25 (user, phase 4); mounting REVISED 2026-11-27:
//   (1) A real MICROSCOPE STAND stands UPRIGHT on its foot base on the
//       turntable platform, housing the Pi 5 + AI HAT+ + Sangaboard electronics
//       drawer and rising by the stand height (~91 mm) so the drawer fits. A
//       SEPARATE PRINTABLE "Befestigungsebene" ADAPTER
//       (turntable_mount_plate_mesoscope.stl) sits on the stand top: a wedge
//       whose horizontal base bolts to the stand and whose TILTED top face is
//       coplanar with the body's Z-motor mount plane, carrying two screw EARS
//       bolted to the Z-motor's OWN two screws (motor_screw_pos = [±17.5,-12.2],
//       the old cable-tidy pair). The body keeps its tilted pose (optical axis
//       horizontal); its baked-in 28BYJ-48 Z-motor protrudes forward-and-down
//       through a central AUSSPARUNG in the adapter into the open stand shell.
//       The adapter is single-sourced from the body's own mount modules so the
//       bolt holes + motor bore co-register with the printed body BY
//       CONSTRUCTION.
//   (2) The ring is carried from a true CENTRAL COLUMN on the yaw axis
//       (cap + spokes), NOT an off-centre service mast. To open a clear zone
//       on the axis for that column, the YAW AXIS IS MOVED BEHIND THE BODY
//       (pivot_y < 0): the body is pushed radially outward so its back face
//       stands off the axis, leaving a central Ø~60 mm shaft free for the
//       column. Cost: a larger ring (bigger lever -> heavier counterweight),
//       but the ring is now SYMMETRIC (every station usable, no service gap)
//       and the holder is central and plug-and-play.
//
// The illumination is the STOCK OpenFlexure condenser, clipped into the body's
// own illumination dovetail; tilted 90 deg it rides on the rotating head and
// its tip reaches the OUTER face of the chip in view for trans-illumination
// (light outside -> through the 16 mm chip -> objective inside). Nothing
// supports the ring from outside, so that orbit stays free.
//
// This is a MASSING model (blocks/cylinders), NOT print-ready geometry.
// Companion to rail_mount_mesoscope.scad; see docs/RAIL_MOUNT_CONCEPT.md §9.
//
// World axes:
//   Z = vertical = the yaw rotation axis (gravity acts in -Z)
//   X/Y = horizontal plane; station 0 points along +Y
//   The microscope's optical axis is HORIZONTAL and RADIAL.
//
// === KEY GEOMETRIC FINDINGS (measured from main_body_mesoscope.stl, native +Z) ===
// The body STL is the NATIVE upright body: optical axis = body +Z, Z-motor
// (resting) face at native Z = 0, body top at native Z = 63. microscope()
// tilts it with rotate([-90,0,0]) so native +Z -> world +Y (horizontal radial):
//   world_x = native_x,  world_y = native_z - pivot_y,  world_z = oa_z - native_y.
//  * Body bounding box (native coords): X -42.01..42.01, Y 9.30..81.07,
//    Z 0..63. Optical axis at native (x=0, y=0) (the optics is symmetric there).
//    (Skeleton re-design 2026-12-01 dropped the X/Y wall box: X shrank from
//    +-60.57 to +-42.01 and the native-Y floor rose from -33.16 to 9.30. The
//    §9.2 stand flange was then removed 2026-12-01 (the adapter now bolts to the
//    Z-motor's own screws), dropping native-Y max from 88.32 to 81.07. The
//    Z range, swept radius (67.78) and objective reach (model_front_y) are all
//    UNCHANGED -- the casing top, condenser arm and objective dovetail are fixed
//    by the Z geometry and the flange sat behind the objective in +native-Y.)
//  * Sample plane at native Z = 75 (upstream sample_z); stock objective tip at
//    native Z ~= 71.65 (sample_z - 3.35 mm working distance) -> model_front_y.
//  * Swept radius about the model origin (pivot_y = 0) = max sqrt(x^2+z^2) =
//    67.78 mm (native vertex (25,*,63)); with pivot_y = -32 the body sweeps a
//    circle of r ~= 98 mm about the yaw axis -> the chip ring (R_window ~= 107)
//    clears it by ~9 mm, and the objective (R_tip ~= 104) reaches the chip.
//  * The stock OpenFlexure condenser (tip ~= objective tip + 20.85 mm) then
//    brackets the 16 mm chip with ~1.5 mm clearance -- STANDARD geometry, only
//    tilted 90 deg. Earlier drafts inherited model_front_y/model_swept_r0 from
//    the PRE-TILTED complete_microscope_rms.stl (optical axis +Y, with XY stage
//    and stand), which put the ring ~80 mm too far out and needed a custom
//    dovetail extension; that is gone now.
//  * The body is CANTILEVERED off the axis -> a COUNTERWEIGHT on the -radial
//    side is required (massed in, parametric).
//  * Nearest body material stands ~32 mm off the yaw axis (native Z=0 face ->
//    world y = 32), so the central column (r = 22) still fits.

// Upstream OpenFlexure libraries (resolved from the gitignored hq_camera clone,
// same clone the build scripts use). They supply the STOCK illumination module:
// illumination_dovetail()/condenser()/condenser_lid() (illumination.scad),
// default_params() (microscope_parameters.scad), condenser_pos()/condenser_z()
// (librender/assembly_parameters.scad) and place_part() (librender/render_utils.scad).
use <../../../sources/openflexure-microscope/openscad/libs/microscope_parameters.scad>
use <../../../sources/openflexure-microscope/openscad/libs/illumination.scad>
use <../../../sources/openflexure-microscope/rendering/librender/assembly_parameters.scad>
use <../../../sources/openflexure-microscope/rendering/librender/render_utils.scad>

$fn = 64;

// ===================== MICROSCOPE MODEL =====================
// The body is the Z-focus-only mesoscope body (main_body_mesoscope.stl), built
// from the SAME body modules the adapter is single-sourced from, so it mounts
// on the adapter's motor-screw ears BY CONSTRUCTION (see microscope() below). It is a
// NATIVE (upright) body STL: optical axis = body +Z. The scene tilts it into
// the horizontal-optical-axis pose with the body's own mount-plane transform.
// Earlier drafts used complete_microscope_rms.stl, a PRE-TILTED full RMS
// microscope (old XY body + optics) — wrong instrument and not co-registered
// with the printable adapter.
real_model     = true;
model_file     = "../../stl/models/main_body_mesoscope.stl";
optics_file    = "../../stl/models/optics_hq_125_rms_threaded.stl"; // HQ optics module (body frame)
model_base_dz  = -90.78; // resting (Z-motor) face offset below the optical axis -> oa_z; keep (the adapter STL co-registers with this)
model_top_dz   =  47.13; // body-top headroom above the optical axis (ring-board height); conservative
// Objective tip along the optical axis = native +Z of the stock objective tip
// (upstream sample_z = 75 minus the 3.35 mm working distance). Drives R_tip.
model_front_y  = 71.65;
// Planar swept radius of the body about the model origin (pivot_y = 0) =
// max sqrt(native_x^2 + native_z^2) over main_body_mesoscope.stl (vertex ~(25,63)).
model_swept_r0 = 67.78;

// ===================== TURNTABLE / SCAN PARAMS =====================
// Yaw axis crosses the optical axis at model y = pivot_y. NEGATIVE pivot_y
// moves the axis BEHIND the body (body pushed out along +radial), opening a
// central clear shaft for the column. pivot_y = -32 -> back face at world
// y ~= +32, nearest body material ~30 mm off the axis.
pivot_y    = -32;
travel_gap = 3.35; // stock working distance: objective tip -> chip optical window

R_tip    = model_front_y - pivot_y;     // objective-tip radius from the yaw axis (178.65)
R_window = R_tip + travel_gap;          // reactor optical-window radius, FIXED ring (188.65)
// Body swept radius for the chosen pivot (approx: shift the measured corner).
swept_r  = model_swept_r0 - pivot_y;    // 185.1
corner_clear = R_window - swept_r;      // body-corner clearance to the ring (+3.55)

// ===================== REACTOR RING =====================
// Real chip dims (hochkant, hanging), from hardware/bioreactors/ — on a FIXED
// RING facing inward, hung from a raised board. SYMMETRIC: every station has
// a chip (no service sector, the holder is central now).
n_reactors = 6;                         // angular stations around the ring
station_deg = 360 / n_reactors;         // angular pitch
reactor_w  = 70;   // tangential (chip width, along the local ring chord)
reactor_t  = 16;   // radial (chip thickness, imaged through)
reactor_h  = 40;   // vertical (chip height, hanging)
window_w   = 18;   // tangential extent of optical window
window_h   = 8;    // vertical extent of optical window
port_d     = 4.5;  // 4 fluidic ports on the TOP edge (tubes up)
port_dx    = 30;

// ===================== STRUCTURE HEIGHTS =====================
gp_t      = 8;     // base plate (Grundplatte) thickness, top face at z = 0
hub_top   = 40;    // z of the rotating turntable platform top
// Microscope stand: a full-height UPRIGHT stand on the platform that HOUSES the
// electronics drawer (Pi 5 + AI HAT+ + Sangaboard). stand_h = the real upstream
// stand height (microscope_stand_height for the Pi 5 / AI-HAT stack). A
// separate printable Befestigungsebene ADAPTER (bracket_t thick at its base)
// sits on the stand top and carries the tilted body on its motor-screw ears.
stand_h   = 91;    // platform top -> stand top (real upstream stand height)
bracket_t = 8;     // adapter base-slab thickness on the stand top
stand_top = hub_top + stand_h;         // world z of the stand top (131)
rest_z    = stand_top + bracket_t;      // body resting-face reference height (139)
oa_z      = rest_z - model_base_dz;    // world z of the optical axis (229.78)
body_top_z = oa_z + model_top_dz;      // world z of the body top (276.91)

// Central column / slewing bearing. The COLUMN is FIXED (carries the ring);
// the hub + platform rotate AROUND it, so their bores must clear it.
col_r      = 22;   // fixed central column outer radius
col_gap    = 6;    // running clearance: column -> rotating bore
hub_bore_r = col_r + col_gap;          // rotating bore (28) -> clears the column
hub_bearing_r = 70;                    // slewing-ring outer radius
platform_r = max(90, swept_r * 0.62);  // rotating platform disc under the microscope

// Reactor ring board — RAISED above the body; chips hang DOWN to the axis.
ring_gap    = 14;                       // clear gap: body top -> ring board underside
bridge_t    = 8;
board_z0    = body_top_z + ring_gap;    // ring board underside (290.91)
board_top   = board_z0 + bridge_t;      // (298.91)
bridge_in_r = R_window - 4;             // inner edge (just inside the window face)
bridge_out_r= R_window + reactor_t + 8; // outer edge (past the chip back)

// Central column reaching the ring board + a hub cap with spokes to the ring.
col_top     = board_top + 10;           // column top, above the ring board (308.91)
cap_r       = col_r + 6;                // hub cap radius at the top of the column
cap_h       = 12;
spoke_w     = 14;                       // spoke bar width (tangential)
spoke_h     = 10;                       // spoke bar thickness (vertical)

// The Z-motor-screw ear mount (M4 into the motor's own two screws) is carried
// by the separate printable Befestigungsebene adapter
// (turntable_mount_plate_mesoscope.stl), single-sourced from the body's own
// motor modules — see build_mount_plate.sh.

// Head-mounted illumination: the STOCK OpenFlexure condenser module, clipped
// straight into the body's own female illumination dovetail (NO custom arm). It
// rides with the rotating head; tilted 90 deg its tip reaches ~20.85 mm past the
// objective tip, so the beam runs condenser -> through the 16 mm chip -> working
// gap -> objective (light on the chip's OUTER face, objective on the INNER
// face). Same stock stack as body_illumination() in the exploded scenes.
body_params = default_params();

// Counterweight (balances the cantilevered microscope); on the -radial side.
cw_enable = true;
cw_block  = [120, 44, 64];
cw_r      = 72;

// Base plate disc radius: clear the whole ring.
base_r = bridge_out_r + 25;

// Current station the microscope points at (massing shows one pose).
carousel_angle = 0;

echo(pivot_y = pivot_y, R_tip = R_tip, R_window = R_window, swept_r = swept_r, corner_clear = corner_clear);
echo(n_reactors = n_reactors, station_deg = station_deg, oa_z = oa_z, rest_z = rest_z);
echo(body_top_z = body_top_z, board_z0 = board_z0, col_top = col_top);

// ===================== MODULES =====================
module base_plate() {
    color([0.55,0.55,0.58])
    translate([0,0,-gp_t]) cylinder(r = base_r, h = gp_t);
}

// Rotating slewing hub (bore clears the fixed central column).
module hub_bearing() {
    color([0.4,0.4,0.45])
    difference() {
        cylinder(r = hub_bearing_r, h = hub_top);
        translate([0,0,-1]) cylinder(r = hub_bore_r, h = hub_top + 2);
    }
}

module turntable_platform(theta) {
    rotate([0,0,theta])
    color([0.85,0.75,0.2])
    difference() {
        translate([0,0,hub_top]) cylinder(r = platform_r, h = 6);
        translate([0,0,hub_top-1]) cylinder(r = hub_bore_r, h = 8);
    }
}

// Microscope stand: a full-height UPRIGHT C-frame on the platform that HOUSES
// the electronics drawer, plus the separate printable Befestigungsebene ADAPTER
// on the stand top. The adapter STL is modelled in WORLD / turntable-scene
// coords (it depends on pivot_y, oa_z, stand_top), so it is imported with NO
// transform beyond the shared carousel rotation — it co-registers with the body
// automatically. The exploded scene (exploded_turntable.scad) replaces the
// C-frame + drawer slabs with the REAL stand + drawer STLs.
module microscope_stand(theta) {
    rotate([0,0,theta]) {
        // REAL upstream microscope stand STL (foot-mount), base seated on the
        // turntable platform top (z = hub_top), offset to the body side by
        // -pivot_y — same placement as exploded_turntable.scad/exploded_view.scad.
        color([0.62,0.42,0.28])
            translate([0, -pivot_y, hub_top])
                import("../../stl/models/microscope_stand_mesoscope.stl", convexity=6);
        // printable Befestigungsebene adapter: horizontal base on the stand top,
        // tilted motor-screw-ear top carrying the body, central Aussparung for the
        // protruding Z-motor. Modelled in world coords -> import as-is.
        color([0.90,0.60,0.30]) import("../../stl/models/turntable_mount_plate_mesoscope.stl", convexity=8);
        // massed electronics drawer inside the stand: Pi 5 / AI HAT+ /
        // Sangaboard slabs (same sizes/colours as exploded_view.scad), stacked
        // at the real board heights above the platform floor.
        dz = hub_top + 4;
        translate([0, -pivot_y, dz + 5.5])  color("ForestGreen")    cube([85, 56, 1.6], center=true);
        translate([0, -pivot_y, dz + 18.4]) color("ForestGreen")    cube([65, 56, 1.6], center=true);
        translate([0, -pivot_y, dz + 34.2]) color("DarkOliveGreen") cube([65, 57, 1.6], center=true);
    }
}

module microscope(theta) {
    // NATIVE body STL (optical axis = body +Z). rotate([-90,0,0]) tilts it into
    // the horizontal-optical-axis pose (native +Z -> world +Y), the SAME frame
    // the adapter builds its motor-flange plane in (on_mount_face does
    // translate([0,-pivot_y,oa_z]) rotate([-90,0,0]) z_motor_mount_plane). The
    // body's 28BYJ-48 Z-motor (and its own two screws) is baked into this STL,
    // so the adapter's ears seat on those screws BY CONSTRUCTION. The HQ optics module + stock RMS
    // objective share the body STL frame (same place as in exploded_view.scad),
    // so the objective reaches along +native-Z toward the chip window at R_tip.
    rotate([0,0,theta])
    translate([0, -pivot_y, oa_z]) rotate([-90, 0, 0]) {
        if (real_model)
            color([0.30,0.55,0.85,0.90]) import(model_file, convexity=8);
        else
            color([0.30,0.55,0.85,0.6]) translate([-60.6,-33.2,0]) cube([121.2, 121.5, 63]);
        // printed HQ-camera optics module (125 mm tube lens), body-frame origin
        color([0.85,0.85,0.88,0.95]) import(optics_file, convexity=8);
        // stock RMS objective (bought): barrel from the optics top (native z=40)
        // to the objective tip (native z = model_front_y) on the optical axis
        color([0.15,0.15,0.17]) translate([0,0,40]) cylinder(h = model_front_y - 40, d = 20);
    }
}

module swept_envelope() {
    color([0.9,0.3,0.3,0.07])
    translate([0,0,oa_z - 70]) cylinder(r = swept_r, h = 140);
}

module optical_axis_line(theta) {
    color([0.9,0.1,0.1])
    rotate([0,0,theta])
    translate([0, R_tip, oa_z]) rotate([-90,0,0]) cylinder(h = travel_gap + reactor_t + 10, d = 1.2);
}

// --- STOCK OpenFlexure illumination module on the rotating head ---
// The body's own female illumination dovetail + the STOCK condenser + lid at
// their stock in-body placement (condenser_pos()), inside the SAME body tilt
// transform (translate([0,-pivot_y,oa_z]) rotate([-90,0,0])), so they track the
// body pose BY CONSTRUCTION and bracket the chip. No custom collimator arm.
module body_illumination(theta) {
    rotate([0, 0, theta])
    translate([0, -pivot_y, oa_z]) rotate([-90, 0, 0]) {
        color([0.75, 0.75, 0.78]) illumination_dovetail(body_params, h = 40);
        place_part(condenser_pos()) {
            color([0.30, 0.55, 0.85, 0.95]) condenser();
            color([0.20, 0.40, 0.65])       condenser_lid();
        }
    }
}

module reactor(theta) {
    rotate([0,0,theta]) {
        color([0.75,0.85,0.9,0.9])
        translate([-reactor_w/2, R_window, oa_z - reactor_h/2])
            cube([reactor_w, reactor_t, reactor_h]);
        color([0.1,0.6,0.9])
        translate([-window_w/2, R_window - 0.6, oa_z - window_h/2])
            cube([window_w, 0.8, window_h]);
        color([0.15,0.15,0.15])
        for (dx = [-port_dx, -port_dx+12, port_dx-12, port_dx])
            translate([dx, R_window + reactor_t/2, oa_z + reactor_h/2]) cylinder(h = 16, d = port_d);
    }
}

// --- FIXED reactor ring: raised board + per-station cutouts, SYMMETRIC
module reactor_ring_board() {
    color([0.8,0.55,0.3])
    difference() {
        translate([0,0,board_z0])
            difference() {
                cylinder(r = bridge_out_r, h = bridge_t);
                translate([0,0,-1]) cylinder(r = bridge_in_r, h = bridge_t + 2);
            }
        // per-station chip cutouts (front-open notches), every station
        for (i = [0 : n_reactors-1])
            rotate([0,0,i*station_deg])
                translate([-reactor_w/2 - 1, R_window - 1, board_z0 - 1])
                    cube([reactor_w + 2, reactor_t + 2, bridge_t + 2]);
    }
}

// --- FIXED central column on the yaw axis + hub cap with spokes to the ring.
// This is the plug-and-play CENTRAL holder: it rises through the clear shaft
// opened by moving the axis behind the body (pivot_y < 0) and carries the
// whole ring from the centre, so nothing obstructs the orbiting LED arm.
module central_column() {
    color([0.5,0.5,0.55]) {
        // column from the base up past the ring board
        translate([0,0,-gp_t])
            cylinder(r = col_r, h = col_top + gp_t);
        // hub cap at the top
        translate([0,0,col_top - cap_h])
            cylinder(r = cap_r, h = cap_h);
    }
}

module ring_hub_cap() {
    color([0.52,0.52,0.56])
    // spokes fan from the cap out to the ring board (one per station gap)
    for (i = [0 : n_reactors-1])
        rotate([0,0,i*station_deg + station_deg/2])
            translate([-spoke_w/2, cap_r - 2, board_top - spoke_h])
                cube([spoke_w, bridge_in_r - cap_r + 4, spoke_h]);
}

module counterweight(theta) {
    if (cw_enable)
    rotate([0,0,theta])
    color([0.3,0.3,0.32])
    translate([-cw_block[0]/2, -cw_r - cw_block[1], hub_top + 6])
        cube(cw_block);
}

// ===================== ASSEMBLY =====================
// Rotating group (microscope + stand + counterweight + stock illumination):
base_plate();
hub_bearing();
turntable_platform(carousel_angle);
microscope_stand(carousel_angle);
microscope(carousel_angle);
counterweight(carousel_angle);
body_illumination(carousel_angle);
swept_envelope();
optical_axis_line(carousel_angle);

// FIXED group (do NOT rotate): central column, hub cap, raised ring, chips
central_column();
ring_hub_cap();
reactor_ring_board();
for (i = [0 : n_reactors-1]) reactor(i * station_deg);
