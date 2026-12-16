// Turntable DRIVE (2026-12-15) — PRINTABLE, parametric, STANDALONE
// ---------------------------------------------------------------------------
// Rotates the platform with a 28BYJ-48 on the Sangaboard's free motor channel
// (Z uses one channel; OpenFlexure then sees the rotation as a stage axis).
//
// Principle: an "orbiting" belt drive. A large GT2 toothed RING is fixed to the
// base plate around the hub; the motor hangs UNDER the rotating platform and a
// closed GT2 belt runs from its pinion around the fixed ring. When the motor
// turns, it walks around the ring and takes the platform with it. Everything
// electrical (Pi, Sangaboard, camera, drive motor, home sensor) rotates
// together, so only POWER crosses the rotating joint (twist-limited service
// loop, 6 stations = 300 deg, no slip ring).
//
// Torque budget (estimate): rotating mass ~1.0-1.2 kg -> ~12 N. Friction of the
// printed plain bearing: hub thrust disc (r 22..70, PLA on PLA) ~0.30 N*m at
// mu 0.5 (dry, pessimistic) + radial column bearing from the cantilever
// ~0.13 N*m -> ~0.45 N*m worst case, ~0.13 N*m greased (mu ~0.15).
// 28BYJ-48 (5 V) pull-in ~34 mN*m x ratio 250/16 = 15.6 -> ~0.53 N*m.
// Resolution 2048 x 15.6 = ~32000 steps/rev (0.011 deg, ~0.03 mm at the chip);
// ~10 s per 60 deg station. Approach every station from the same direction to
// take up the 28BYJ gearbox backlash (~1 deg / 15.6 = ~0.06 deg).
//
// Parts (world coordinates, same frame as turntable_carousel_mesoscope.scad):
//   ring     FIXED  GT2 250T ring on a riser, countersunk M3×12 from below
//                   through the base into captive nuts (hex pockets on top of
//                   the foot flange); magnet pocket for homing
//   bracket  ROTATING  motor cradle hung under the platform (2x M3, radial
//                   slots = belt tension); 28BYJ tabs bolted on with 2x M3
//   pulley   ROTATING  printed GT2 16T pinion for the 28BYJ D-shaft (5 / 3 flat)
//   hall     ROTATING  holder for an A3144 / KY-003 hall sensor over the magnet
// Bought: closed GT2 6 mm loop of length belt_L, 6x3 mm magnet, A3144 sensor.
//
// Build: hardware/mount/openscad/build_carousel.sh drive

part = "all";   // ring | bracket | pulley | hall | all

$fn = 96;
EPS = 0.05;

// ========= KEEP IN SYNC with turntable_carousel_mesoscope.scad =========
hub_top     = 40;      // platform underside (hub top flange top)
plat_t      = 8;       // platform thickness
hub_thrust_r= 70;      // hub bottom thrust disc radius (z 0..6, rotating)
base_lighten_r = [100, 134];   // base lightening rings (radius of hole centres)

// ========= GT2 =========
gt2_pitch   = 2;
ring_T      = 250;                         // fixed ring teeth
pin_T       = 16;                          // motor pinion teeth
function gt2_pd(T) = T * gt2_pitch / PI;   // pitch diameter
function gt2_od(T) = gt2_pd(T) - 0.508;    // outside diameter (pulley)
ring_pr     = gt2_pd(ring_T) / 2;          // 79.58
pin_pr      = gt2_pd(pin_T) / 2;           // 5.09
belt_w      = 6;
belt_L      = 572;                         // closed GT2 loop length (check availability)
// centre distance for an open belt of length L between radii R, r
function belt_C(L, R, r) = let(b = L - PI * (R + r))
                           (b + sqrt(b*b - 8 * (R - r) * (R - r))) / 4;
drive_C     = belt_C(belt_L, ring_pr, pin_pr);   // ~132: shaft radius from the axis
drive_ang   = 0;                           // motor azimuth on the platform (+X, clear of adapter/housing)
tension     = 4;                           // +- radial slot travel

// belt plane
belt_z0     = 14;                          // tooth band z 14..22
band_h      = belt_w + 2;

// ========= 28BYJ-48 =========
can_d       = 28;
can_h       = 19;
shaft_off   = 8;       // shaft axis offset from the can axis
tab_sep     = 35;      // tab hole separation
tab_hole_d  = 4.2;
tab_w       = 7;
boss_d      = 9.2;  boss_h = 1.5;
shaft_d     = 5.0;  shaft_flat = 3.0;  shaft_len = 8;
tab_z       = 25;      // tab plane (can bottom when hanging shaft-down)

// ========= 1) FIXED RING =========
ring_in_r   = hub_thrust_r + 4;            // 74: clears the rotating thrust disc
foot_r      = 90;      // riser foot flange outer radius (inside base lightening r 100-16=84? -> see foot_holes)
foot_t      = 5;       // 5: room for a hex nut pocket from the top + 1.6 floor
ring_top_z  = belt_z0 + band_h + 3;        // solid top lip (magnet pocket) up to z 25
foot_holes  = [for (i = [0:5]) [82 * cos(15 + i*60), 82 * sin(15 + i*60)]];  // M3 from below
m3_clear_d  = 3.4;
m3_nut_r    = 5.8 / sqrt(3);   // M3 nut AF 5.5 + 0.3 (circumradius)
m3_nut_h    = 2.7;             // M3 nut 2.4 + 0.3
magnet_d    = 6.2;  magnet_h = 3.2;
home_ang    = 180;                          // magnet azimuth (hall sensor sits here at carousel 0)
hall_r      = ring_pr - 3;                  // 76.6 on the top lip

module gt2_teeth_2d(T, od) {
    // approximate GT2 pulley: OD disc minus T round grooves (r 0.555) on the OD
    difference() {
        circle(d = od, $fn = T * 2);
        for (i = [0:T-1]) rotate(i * 360 / T)
            translate([od/2 + 0.1, 0]) circle(r = 0.555 + 0.1, $fn = 12);
    }
}

module part_ring() {
    od = gt2_od(ring_T);
    difference() {
        union() {
            // foot flange on the base top (z 0..foot_t), outside the thrust disc
            difference() {
                cylinder(r = foot_r, h = foot_t);
                translate([0,0,-EPS]) cylinder(r = ring_in_r, h = foot_t + 2*EPS);
            }
            // riser tube up to the tooth band
            difference() {
                cylinder(r = ring_pr - 1.5, h = belt_z0);
                translate([0,0,-EPS]) cylinder(r = ring_in_r, h = belt_z0 + 2*EPS);
            }
            // lower belt flange, tooth band, upper lip
            translate([0,0,belt_z0 - 1.5]) cylinder(r = od/2 + 1.5, h = 1.5);
            translate([0,0,belt_z0]) linear_extrude(band_h) gt2_teeth_2d(ring_T, od);
            translate([0,0,belt_z0 + band_h]) cylinder(r = od/2 + 1.5, h = ring_top_z - belt_z0 - band_h);
        }
        // bore (clears the hub)
        translate([0,0,-1]) cylinder(r = ring_in_r, h = ring_top_z + 2);
        // M3 from below through the base into captive nuts dropped into hex
        // pockets from the top (nut z 1.6..4.0: M3×12 countersunk ends flush)
        for (p = foot_holes) translate([p.x, p.y, 0]) {
            translate([0, 0, -EPS]) cylinder(d = m3_clear_d, h = foot_t + 2*EPS, $fn = 24);
            translate([0, 0, 1.6]) rotate(30) cylinder(r = m3_nut_r, h = foot_t, $fn = 6);
        }
        // home magnet pocket in the top lip
        rotate(home_ang) translate([hall_r, 0, ring_top_z - magnet_h]) cylinder(d = magnet_d, h = magnet_h + EPS, $fn = 32);
    }
}

// ========= 2) MOTOR BRACKET (hangs under the platform) =========
// Local frame: origin on the motor SHAFT axis at the platform underside,
// +X radially outward, motor can centred inward (-X) so it stays under the
// platform edge. Placed at radius drive_C, azimuth drive_ang.
brk_w       = 2 * (tab_sep/2 + tab_w/2 + 3);   // tangential width ~48
brk_wall    = 3;
plate_t     = 3;
flange_t    = 4;
can_cx      = -shaft_off;                       // can centre (local x)
slot_y      = brk_w/2 - 5;                      // the two M3 slots, tangential +-
brk_x0      = can_cx - can_d/2 - 2;             // -24 (inner end, local x)
brk_len     = 32;                               // to +8: outer end at r drive_C + 8
module in_drive_frame() rotate(drive_ang) translate([drive_C, 0, hub_top]) children();

module part_bracket() in_drive_frame() {
    z_plate = tab_z - hub_top;                  // -15 (tab plane below the platform)
    difference() {
        union() {
            // tab plate under the 28BYJ tabs (tabs rest on its TOP face)
            translate([brk_x0, -brk_w/2, z_plate - plate_t]) cube([brk_len, brk_w, plate_t]);
            // two side walls up to the platform
            for (s = [-1, 1]) translate([brk_x0, s > 0 ? brk_w/2 - brk_wall : -brk_w/2, z_plate - plate_t])
                cube([brk_len, brk_wall, -z_plate + plate_t]);
            // top flange under the platform with the radial tension slots
            translate([brk_x0, -brk_w/2, -flange_t]) cube([brk_len, brk_w, flange_t]);
        }
        // can clearance through the flange (the can rises into the platform pocket)
        translate([can_cx, 0, z_plate - EPS]) cylinder(d = can_d + 1, h = -z_plate + 2);
        // shaft + boss + pinion clearance through the tab plate
        translate([0, 0, z_plate - plate_t - 1]) cylinder(d = gt2_od(pin_T) + 4, h = plate_t + 2);
        // tab screw holes (M3 self-tap into the plate)
        for (s = [-1, 1]) translate([can_cx, s * tab_sep/2, z_plate - plate_t - 1]) cylinder(d = 2.6, h = plate_t + 2, $fn = 24);
        // M3 radial slots (bolt from the platform top, nut below the flange)
        for (s = [-1, 1]) hull() for (dx = [-tension, tension])
            translate([can_cx + dx, s * slot_y, -flange_t - 1]) cylinder(d = 3.4, h = flange_t + 2, $fn = 24);
    }
}

// world positions of the platform cut-outs for the drive (used by the carousel)
module drive_platform_cuts() {
    in_drive_frame() {
        // pocket for the motor can (rises 4 mm into the platform), slotted for tension
        hull() for (dx = [-tension, tension])
            translate([can_cx + dx, 0, -EPS]) cylinder(d = can_d + 2, h = plat_t + 2*EPS);
        // bracket bolts (round; the slots are in the bracket)
        for (s = [-1, 1]) translate([can_cx, s * slot_y, -EPS]) cylinder(d = 3.4, h = plat_t + 2*EPS, $fn = 24);
    }
    // hall holder bolt
    rotate(home_ang) translate([hall_r, 0, hub_top - EPS]) cylinder(d = 3.4, h = plat_t + 2*EPS, $fn = 24);
}
// base plate holes for the fixed ring (M3 from below, countersunk heads)
module drive_base_cuts(plate_t_base) {
    for (p = foot_holes) translate([p.x, p.y, -plate_t_base - EPS]) {
        cylinder(d = 3.4, h = plate_t_base + 2*EPS, $fn = 24);
        cylinder(d1 = 6.6, d2 = 3.4, h = 1.6, $fn = 24);
    }
}

// ========= 3) MOTOR PINION (printed GT2 16T for the 28BYJ D-shaft) =========
module part_pulley() in_drive_frame() {
    od = gt2_od(pin_T);
    z_top = tab_z - hub_top - boss_h - 0.5;     // just below the boss
    translate([0, 0, z_top]) mirror([0,0,1]) difference() {
        union() {
            cylinder(d = od + 3, h = 1);                                  // flange
            translate([0,0,1]) linear_extrude(band_h - 1) gt2_teeth_2d(pin_T, od);
            translate([0,0,band_h]) cylinder(d = od + 3, h = 1);         // flange
        }
        // D-bore (press fit), 0.1 undersize
        translate([0,0,-1]) intersection() {
            cylinder(d = shaft_d - 0.1, h = band_h + 3, $fn = 32);
            translate([-shaft_d/2, -(shaft_flat - 0.1)/2, 0]) cube([shaft_d, shaft_flat - 0.1, band_h + 3]);
        }
    }
}

// ========= 4) HALL SENSOR HOLDER =========
hall_gap = 2;   // sensor face above the magnet
module part_hall() rotate(home_ang) translate([hall_r, 0, 0]) difference() {
    z0 = ring_top_z + hall_gap;
    translate([-6, -8, z0]) cube([12, 16, hub_top - z0]);
    // TO-92 A3144 face-down pocket + lead channel
    translate([-2.2, -2.6, z0 - EPS]) cube([4.4, 5.2, 3.2]);
    translate([-1, -8 - EPS, z0 + 1]) cube([2, 8, 2.5]);
    // M3×12 from the platform top into a captive nut; the hex pocket opens to
    // the +Y face (nut slides in sideways, as the Z motor lugs)
    translate([0, 5, hub_top - 6]) cylinder(d = m3_clear_d, h = 6 + EPS, $fn = 24);
    translate([0, 5, hub_top - 4]) hull() for (dy = [0, 6])
        translate([0, dy, 0]) rotate(30) cylinder(r = m3_nut_r, h = m3_nut_h, $fn = 6);
}

echo(drive_C = drive_C, ratio = ring_T / pin_T, ring_od = gt2_od(ring_T), belt_L = belt_L,
     steps_per_rev = 2048 * ring_T / pin_T);

if      (part == "ring")    part_ring();
else if (part == "bracket") part_bracket();
else if (part == "pulley")  part_pulley();
else if (part == "hall")    part_hall();
else {
    color([0.85,0.85,0.88]) part_ring();
    color([0.35,0.35,0.40]) part_bracket();
    color([0.9,0.6,0.3])    part_pulley();
    color([0.3,0.6,0.3])    part_hall();
    // ghost motor + belt band
    %in_drive_frame() translate([can_cx, 0, tab_z - hub_top]) cylinder(d = can_d, h = can_h);
    %hull() { translate([0,0,belt_z0]) cylinder(r = ring_pr, h = belt_w);
              rotate(drive_ang) translate([drive_C, 0, belt_z0]) cylinder(r = pin_pr, h = belt_w); }
}
