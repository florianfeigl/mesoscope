// Turntable Mount Concept — schematic massing draft (parametric)
// ---------------------------------------------------------------
// Rotary variant of the "Halterung" milestone (re-design 2026-11-24):
// instead of a LINEAR X-rail, the tilted mesoscope sits on a CENTRAL
// TURNTABLE and rotates about a vertical yaw axis; the bioreactors stand
// on a FIXED OUTER RING, hanging hochkant and facing inward. The optical
// axis stays horizontal and sweeps radially from station to station.
// "Only the microscope moves" (as on the rail) still holds — the scan
// motion is now rotary (angular pitch 360/n) instead of linear.
//
// This is a MASSING model (blocks/cylinders), NOT print-ready geometry.
// Its job is to make the rotary arrangement discussable and to hold every
// open dimension as a variable. Companion to rail_mount_mesoscope.scad;
// see docs/RAIL_MOUNT_CONCEPT.md §9 for the reasoning.
//
// World axes:
//   Z = vertical = the yaw rotation axis (gravity acts in -Z)
//   X/Y = horizontal plane; station 0 points along +Y
//   The microscope's optical axis is HORIZONTAL and RADIAL.
//
// === KEY GEOMETRIC FINDING (measured from complete_microscope_rms.stl) ===
// The microscope body is ±70..85 mm wide over almost its whole length and
// narrows to only ±8.5 mm in the last 7 mm (the objective nose). So when it
// rotates in place, the limiting radius is NOT the objective tip (146.65)
// but the WIDE FRONT BODY CORNER at model (67.9, 137.1) -> radius 153.1 mm
// when the yaw axis sits at the model origin (pivot_y = 0). Consequences:
//   * the reactor ring must clear that corner: R_window > swept_radius;
//   * the yaw axis must sit NEAR THE BODY BACK (pivot_y <~ 20 mm) or the
//     body sweeps wider than the ring and collides (see the table in §9);
//   * therefore the microscope is CANTILEVERED off the axis -> a COUNTER-
//     WEIGHT on the opposite side is required (massed in below, parametric).

$fn = 64;

// ===================== MICROSCOPE MODEL =====================
// Same real assembled geometry and registration as rail_mount_mesoscope.scad.
real_model     = true;
model_file     = "../../stl/models/complete_microscope_rms.stl";
model_base_dz  = -90.78; // model min-Z (resting face) relative to optical axis
model_front_y  = 146.65; // model y of the objective tip = foremost point
// Measured planar swept radius of the WHOLE body about the model origin
// (pivot_y = 0). Driven by the front body corner (67.9, 137.1), not the tip.
model_swept_r0 = 153.1;

// ===================== TURNTABLE / SCAN PARAMS =====================
// Yaw axis crosses the optical axis at model y = pivot_y (0 = body back plane).
// Smaller pivot_y -> larger reach but also larger swept radius; pivot_y must
// stay <~ 20 for the body to clear the ring (see §9 table). Keep 0 by default.
pivot_y    = 0;
travel_gap = 10;   // free working gap: objective tip -> chip window

R_tip    = model_front_y - pivot_y;     // objective-tip radius from the yaw axis
R_window = R_tip + travel_gap;          // reactor optical-window radius (FIXED ring)
// Body swept radius for the chosen pivot (approx: shift the measured corner).
// Exact value re-measure if pivot_y changes; this linear proxy is fine for massing.
swept_r  = model_swept_r0 - pivot_y;
corner_clear = R_window - swept_r;      // body-corner clearance to the ring

// ===================== REACTOR RING =====================
// Real chip dims (hochkant, hanging), from hardware/bioreactors/ — identical to
// the rail draft, but now arranged on a RING facing inward.
n_reactors = 8;                         // stations around the ring
station_deg = 360 / n_reactors;         // angular pitch
reactor_w  = 70;   // tangential (chip width, along the local ring chord)
reactor_t  = 16;   // radial (chip thickness, imaged through: light outside -> objective inside)
reactor_h  = 40;   // vertical (chip height, hanging from the bridge)
window_w   = 18;   // tangential extent of optical window
window_h   = 8;    // vertical extent of optical window
port_d     = 4.5;  // 4 fluidic ports on the TOP edge (tubes up)
port_dx    = 30;

// ===================== STRUCTURE =====================
gp_t      = 8;     // base plate (Grundplatte) thickness, top face at z = 0
hub_top   = 40;    // z of the rotating turntable platform top (microscope rests here)
oa_h      = hub_top - model_base_dz;   // optical-axis height above z=0 (= hub_top + 90.78)
oa_z      = oa_h;                      // world z of the optical axis

// Central hub / slewing bearing (massing: two concentric cylinders + platform).
hub_bore_r   = 25;   // inner bore (cabling / slip ring passes here)
hub_bearing_r= 70;   // slewing-ring outer radius
platform_r   = max(90, swept_r * 0.65); // rotating platform disc under the microscope

// Reactor bridge (curved traverse board) — annular board the chips hang from.
bridge_t       = 8;
bridge_in_r    = R_window - 4;                 // inner edge (just inside the window face)
bridge_out_r   = R_window + reactor_t + 8;     // outer edge (past the chip back)
bridge_z0      = oa_z + reactor_h/2;           // board underside = chip top edge
bridge_leg_r   = 12;                           // support leg radius
n_legs         = n_reactors;                   // one leg between each pair of stations

// Counterweight (balances the cantilevered microscope); on the -Y side.
cw_enable = true;
cw_block  = [120, 40, 60];     // massing block; tune to the real CoG offset
cw_r      = 70;                // radial offset of the counterweight centre (-Y side)

// Base plate disc radius: clear the whole ring + bridge.
base_r = bridge_out_r + 25;

// Current station the microscope points at (massing shows one pose).
carousel_angle = 0;

echo(R_tip = R_tip, R_window = R_window, swept_r = swept_r, corner_clear = corner_clear);
echo(n_reactors = n_reactors, station_deg = station_deg, oa_z = oa_z);

// ===================== MODULES =====================
module base_plate() {
    color([0.55,0.55,0.58])
    translate([0,0,-gp_t]) cylinder(r = base_r, h = gp_t);
}

module hub_bearing() {
    // slewing-ring massing: fixed outer race to base, rotating platform on top
    color([0.4,0.4,0.45])
    difference() {
        cylinder(r = hub_bearing_r, h = hub_top);
        translate([0,0,-1]) cylinder(r = hub_bore_r, h = hub_top + 2);
    }
}

module turntable_platform(theta) {
    // rotating disc that carries the microscope (bolts to its motor-face M3 ears)
    rotate([0,0,theta])
    color([0.85,0.75,0.2])
    difference() {
        translate([0,0,hub_top]) cylinder(r = platform_r, h = 6);
        translate([0,0,hub_top-1]) cylinder(r = hub_bore_r, h = 8);
    }
}

module microscope(theta) {
    // Real assembled mesoscope, optical axis radial (+Y at theta=0), resting
    // face on the platform top. Yaw axis at the model origin shifted by pivot_y.
    rotate([0,0,theta])
    if (real_model) {
        color([0.30,0.55,0.85,0.90])
        translate([0, -pivot_y, oa_z]) import(model_file, convexity=8);
    } else {
        color([0.30,0.55,0.85,0.6])
        translate([0, -pivot_y, oa_z]) cube([170, model_front_y, 20], center=false);
    }
}

module swept_envelope() {
    // translucent cylinder = the body's rotation envelope; reactors must stay OUT
    color([0.9,0.3,0.3,0.15])
    translate([0,0,oa_z - 70]) cylinder(r = swept_r, h = 140);
}

module optical_axis_line(theta) {
    color([0.9,0.1,0.1])
    rotate([0,0,theta])
    translate([0, R_tip, oa_z]) rotate([-90,0,0]) cylinder(h = travel_gap + reactor_t + 10, d = 1.2);
}

module reactor(theta) {
    // chip hochkant on the ring, window on the INNER (-radial) face toward the axis
    rotate([0,0,theta]) {
        color([0.75,0.85,0.9,0.9])
        translate([-reactor_w/2, R_window, oa_z - reactor_h/2])
            cube([reactor_w, reactor_t, reactor_h]);
        // optical window on the inner face
        color([0.1,0.6,0.9])
        translate([-window_w/2, R_window - 0.6, oa_z - window_h/2])
            cube([window_w, 0.8, window_h]);
        // fluidic ports + tube stubs on the TOP edge
        color([0.15,0.15,0.15])
        for (dx = [-port_dx, -port_dx+12, port_dx-12, port_dx])
            translate([dx, R_window + reactor_t/2, oa_z + reactor_h/2]) cylinder(h = 16, d = port_d);
    }
}

module reactor_ring_bridge() {
    // fixed annular traverse board; chips hang hochkant from per-station cutouts
    color([0.8,0.55,0.3])
    difference() {
        translate([0,0,bridge_z0])
            difference() {
                cylinder(r = bridge_out_r, h = bridge_t);
                translate([0,0,-1]) cylinder(r = bridge_in_r, h = bridge_t + 2);
            }
        // per-station chip cutouts (front-open notches)
        for (i = [0 : n_reactors-1])
            rotate([0,0,i*station_deg])
                translate([-reactor_w/2 - 1, R_window - 1, bridge_z0 - 1])
                    cube([reactor_w + 2, reactor_t + 2, bridge_t + 2]);
    }
    // support legs down to the base plate, between stations
    color([0.8,0.45,0.25])
    for (i = [0 : n_legs-1])
        rotate([0,0,(i + 0.5)*station_deg])
            translate([0, (bridge_in_r + bridge_out_r)/2, 0])
                cylinder(r = bridge_leg_r, h = bridge_z0);
}

module counterweight(theta) {
    if (cw_enable)
    rotate([0,0,theta])
    color([0.3,0.3,0.32])
    translate([-cw_block[0]/2, -cw_r - cw_block[1], hub_top + 6])
        cube(cw_block);
}

// ===================== ASSEMBLY =====================
base_plate();
hub_bearing();
turntable_platform(carousel_angle);
microscope(carousel_angle);
counterweight(carousel_angle);
swept_envelope();
optical_axis_line(carousel_angle);

// FIXED reactor ring + bridge (do NOT rotate with the platform)
reactor_ring_bridge();
for (i = [0 : n_reactors-1]) reactor(i * station_deg);
