// Turntable HEAD LIFT (Hubschlitten, 2026-12-15) — PRINTABLE, parametric, STANDALONE
// ---------------------------------------------------------------------------
// Vertical (world Z) scan axis for the tilted mesoscope: one frame at the chip
// is only ~1 mm tall, the culture window is Ø5 mm, so the head must move
// ~6-8 mm vertically (horizontal tiling = the turntable rotation).
//
// The whole head (body + optics + HQ camera + condenser, ~0.4-0.5 kg) rides on
// a CARRIAGE (the Befestigungsebene Aufhängung + a cross-beam + two LM8UU
// housings + a nut tongue; built in turntable_mount_plate_mesoscope.scad,
// part "carriage", because it needs the upstream libs). Guides: two Ø8 steel
// rods in sockets on the rotating platform. Drive: a 28BYJ-48 on the
// Sangaboard's third channel, hung UNDER the platform shaft-up, a 5->5 mm
// coupler and an M5 threaded rod into a captive M5 nut in the carriage
// (0.8 mm pitch: self-locking, 4096 half-steps/rev -> 0.2 um/step,
// ~0.2 mm/s). Gravity preloads the nut, so no anti-backlash spring.
//
// The rods/screw sit beside the body (|x| > 42) and NOT under the Z motor
// (its can occupies x ±14, y 111..141, z 62..98 and moves with the head).
// At mid travel the optical axis stays at oa_z = 149.78 (no height cascade
// change).
//
// World coordinates (turntable frame, same as turntable_carousel_mesoscope.scad).
// This file holds the shared positions as FUNCTIONS (usable from the
// upstream-side carriage file) + the platform features + the motor bracket.
//
// Build: build_carousel.sh lift   (bracket; the platform features are in
//        build_carousel.sh platform; the carriage in build_mount_plate.sh)

part = "bracket";   // bracket | all

$fn = 64;
EPS = 0.05;

// ---------- shared layout (functions, so `use`rs can read them) ----------
function lift_plat_top()   = 48;                 // platform top (KEEP IN SYNC)
function lift_hub_top()    = 40;                 // platform underside
function lift_travel()     = 4;                  // +- mm about the nominal (mid) position
function lift_rod_d()      = 8;
function lift_rod_pos()    = [[-52, 116], [52, 116]];
function lift_rod_z()      = [lift_plat_top() - 8, 96];      // rod bottom (in socket) .. top
function lift_boss_h()     = 8;                  // rod socket boss above the platform
function lift_lm8uu()      = [15, 24];           // LM8UU OD, length
function lift_housing_z0() = 61;                 // housing bottom at NOMINAL (lowest: 57 > boss top 56)
function lift_beam_z()     = [53, 61];           // carriage cross-beam at NOMINAL (lowest bottom: 49)
function lift_screw_pos()  = [48, 100];          // M5 lead screw (x>44: clear of the body at any height)
function lift_screw_top()  = 80;
function lift_nut()        = [8.0, 4.0];         // M5 nut AF, thickness

// 28BYJ-48 under the platform, shaft UP at lift_screw_pos, can offset +X
lift_tab_z   = 21;        // tab plane (top of the bracket plate); can z 2..21
can_d = 28; can_h = 19; shaft_off = 8; tab_sep = 35; boss_d = 9.2; boss_h = 1.5;
coupler_d = 19; coupler_l = 25;   // 5->5 mm flexible coupler (z ~22.5..47.5)

sp = lift_screw_pos();
can_c = [sp.x + shaft_off, sp.y];
brk_x = [sp.x - 8, sp.x + 24];             // 40..72
brk_y = [sp.y - 24, sp.y + 24];            // 76..124
brk_wall = 3; brk_plate_t = 3; brk_flange_t = 4;
brk_bolts = [[brk_x[0] + 4, brk_y[0] + 4], [brk_x[1] - 4, brk_y[0] + 4],
             [brk_x[0] + 4, brk_y[1] - 4], [brk_x[1] - 4, brk_y[1] - 4]];
m3_clear_d = 3.4;
m3_nut_r = 5.8 / sqrt(3);   // M3 nut AF 5.5 + 0.3 (circumradius)
m3_nut_h = 2.7;
brk_nut_z = lift_hub_top() - 6;   // nut pocket z 34..36.7 (M3×12 from the top: tip at z 33)

// ---------- platform features (used by turntable_carousel_mesoscope.scad) ----------
module lift_platform_adds() {
    // rod socket bosses on the platform top (printable with the platform)
    for (p = lift_rod_pos()) translate([p.x, p.y, lift_plat_top() - EPS])
        cylinder(d = lift_rod_d() + 8, h = lift_boss_h() + EPS);
}
module lift_platform_cuts() {
    // rod sockets (press fit, through the boss + platform)
    for (p = lift_rod_pos()) translate([p.x, p.y, lift_rod_z()[0] - EPS])
        cylinder(d = lift_rod_d() - 0.1, h = lift_boss_h() + 8 + 2*EPS, $fn = 32);
    // coupler passage
    translate([sp.x, sp.y, lift_hub_top() - EPS]) cylinder(d = coupler_d + 3, h = 8 + 2*EPS);
    // bracket bolts (M3×12 from the top into captive nuts in the bracket flange)
    for (b = brk_bolts) translate([b.x, b.y, lift_hub_top() - EPS]) {
        cylinder(d = 3.4, h = 8 + 2*EPS, $fn = 24);
        translate([0, 0, 8 - 3]) cylinder(d = 6.4, h = 3 + 2*EPS, $fn = 24);
    }
}
// keep-out disc for the platform lightening holes (r around the lift features)
module lift_keepout() {
    for (p = lift_rod_pos()) translate(p) circle(r = 12);
    hull() for (b = brk_bolts) translate(b) circle(r = 6);
}

// ---------- 28BYJ bracket under the platform ----------
module part_bracket() {
    difference() {
        union() {
            // tab plate (tabs rest on its top face at lift_tab_z)
            translate([brk_x[0], brk_y[0], lift_tab_z - brk_plate_t])
                cube([brk_x[1] - brk_x[0], brk_y[1] - brk_y[0], brk_plate_t]);
            // two walls (|dy| = 24) up to the platform underside
            for (y0 = [brk_y[0], brk_y[1] - brk_wall])
                translate([brk_x[0], y0, lift_tab_z - brk_plate_t])
                    cube([brk_x[1] - brk_x[0], brk_wall, lift_hub_top() - lift_tab_z + brk_plate_t]);
            // flanges under the platform carrying the captive bolt nuts
            for (y0 = [brk_y[0], brk_y[1] - 8])
                translate([brk_x[0], y0, lift_hub_top() - brk_flange_t - 3])
                    cube([brk_x[1] - brk_x[0], 8, brk_flange_t + 3]);
        }
        // can hole
        translate([can_c.x, can_c.y, lift_tab_z - brk_plate_t - 1]) cylinder(d = can_d + 1, h = brk_plate_t + 2);
        // tab screws (M3 self-tap into the plate)
        for (s = [-1, 1]) translate([can_c.x, can_c.y + s * tab_sep/2, lift_tab_z - brk_plate_t - 1])
            cylinder(d = 2.6, h = brk_plate_t + 2, $fn = 24);
        // captive M3 nuts for the platform bolts: hex pockets slid in from the
        // outer (±Y) faces, as the Z motor lugs
        for (b = brk_bolts) {
            translate([b.x, b.y, lift_hub_top() - brk_flange_t - 3 - EPS])
                cylinder(d = m3_clear_d, h = brk_flange_t + 3 + 2*EPS, $fn = 24);
            out = b.y < sp.y ? -1 : 1;
            translate([b.x, b.y, brk_nut_z]) hull() for (dy = [0, 8 * out])
                translate([0, dy, 0]) rotate(30) cylinder(r = m3_nut_r, h = m3_nut_h, $fn = 6);
        }
    }
}

// massing of the bought parts (scenes)
module lift_hardware(dz = 0, fixed = true, bearings = true) {
    if (fixed) {
    // rods (fixed)
    color([0.75, 0.75, 0.78]) for (p = lift_rod_pos()) translate([p.x, p.y, lift_rod_z()[0]])
        cylinder(d = lift_rod_d(), h = lift_rod_z()[1] - lift_rod_z()[0]);
    // motor, coupler, lead screw (fixed)
    color([0.55, 0.55, 0.60]) translate([can_c.x, can_c.y, lift_tab_z - can_h]) cylinder(d = can_d, h = can_h);
    color([0.80, 0.70, 0.30]) translate([sp.x, sp.y, lift_tab_z + boss_h]) cylinder(d = coupler_d, h = coupler_l);
    color([0.70, 0.70, 0.72]) translate([sp.x, sp.y, lift_tab_z + boss_h + coupler_l - 12])
        cylinder(d = 5, h = lift_screw_top() - (lift_tab_z + boss_h + coupler_l - 12));
    }
    // LM8UU (move with the carriage)
    if (bearings) color([0.60, 0.62, 0.66]) for (p = lift_rod_pos())
        translate([p.x, p.y, lift_housing_z0() + 1.5 + dz]) cylinder(d = lift_lm8uu()[0], h = lift_lm8uu()[1]);
}

echo(lift_travel = lift_travel(), rods = lift_rod_pos(), screw = lift_screw_pos(),
     rod_len = lift_rod_z()[1] - lift_rod_z()[0],
     screw_len = lift_screw_top() - (lift_tab_z + boss_h + coupler_l - 12));

if (part == "bracket") part_bracket();
else { part_bracket(); lift_hardware(); }
