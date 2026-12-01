// Turntable carousel (Drehteller) — PRINTABLE parts (parametric, standalone)
// ---------------------------------------------------------------------------
// Printable derivation of the massing carousel in turntable_mount_mesoscope.scad.
// That scene draws the carousel only as blocks/cylinders; this file turns the
// five load-bearing parts into real printable solids (bores, bolt circles,
// registers) that CO-REGISTER with the massing scene (same world Z cascade and
// radii), so a later revision can import these STLs in place of the massing
// modules.
//
// STANDALONE: like hardware/rails/openscad/bioreactor_rack.scad and
// hardware/gears/openscad/gear_pair.scad, this needs NO upstream OpenFlexure
// clone — render it directly. Build with hardware/mount/openscad/build_carousel.sh.
//
// Design decisions (user, 2026-12-01):
//   * BEARING: printed PLAIN bearing — the rotating hub bore runs directly on
//     the fixed central column (hub_bore = col_r + bearing_clearance). No bought
//     Lazy-Susan, no captured-ball race.
//   * PRINT BED >= 400 mm: parts stay monolithic; only the tall central column
//     may be split by height via col_segments (laid side-by-side in one STL).
//   * DRIVE out of scope this round — bearing/support parts only (no ring gear).
//
// World axes (shared with turntable_mount_mesoscope.scad):
//   Z = vertical = yaw rotation axis (gravity -Z). X/Y horizontal; station 0 -> +Y.
// Parts are modelled in WORLD coordinates (co-registered); the slicer drops each
// to the bed. FIXED: base, column, ring. ROTATING: hub, platform (shown at 0 deg).
//
// ====================== PART SELECTOR ======================
// base | hub | platform | column | ring | all  (-D part="hub")
part = "all";

$fn = 96;
EPS = 0.05;

// ========= KEEP IN SYNC with turntable_mount_mesoscope.scad =========
// (driving geometry — change there first, mirror here)
pivot_y      = -32;
n_reactors   = 6;
station_deg  = 360 / n_reactors;
reactor_w    = 70;    // chip tangential width (station cutout width)
reactor_t    = 16;    // chip radial thickness (station cutout depth)
R_window     = 107;   // chip optical-window radius from the yaw axis

gp_t         = 8;     // base plate thickness (massing: top face z = 0)
hub_top      = 40;    // platform/hub top z
col_r        = 22;    // central column OUTER radius (= plain-bearing running surface)
hub_bearing_r= 70;    // slewing hub outer radius
platform_r   = 90;    // rotating platform radius
bridge_in_r  = R_window - 4;            // 103  ring board inner radius
bridge_out_r = R_window + reactor_t + 8;// 131  ring board outer radius
bridge_t     = 8;     // ring board thickness
cap_r        = col_r + 6;               // 28   hub cap radius
cap_h        = 12;    // hub cap height
spoke_w      = 14;    // spoke tangential width
spoke_h      = 10;    // spoke vertical thickness
base_r       = bridge_out_r + 25;       // 156  base plate radius (Ø312)
// Resolved height cascade from the massing scene (depends on the body; mirror):
board_z0     = 290.91;                   // ring board underside
board_top    = board_z0 + bridge_t;      // 298.91 ring board top
col_top      = board_top + cap_h - 2;    // 308.91 column/cap top (= massing col_top)

// ========= PRINTABLE-ONLY parameters =========
bearing_clearance = 0.4;   // radial gap: hub bore - column OD (plain bearing fit)
wall        = 4;           // generic wall
plate_t     = 8;           // base plate thickness (print)
plat_t      = 6;           // rotating platform thickness
bolt_d      = 4.2;         // M4 clearance hole
set_d       = 3.2;         // M3 set-screw / radial lock hole
col_wall    = 4;           // column tube wall -> bore for cable routing
col_bore_r  = col_r - col_wall; // 18  central cable channel radius
col_segments= 1;           // >1 : split the column by height, laid side-by-side
lighten     = true;        // lightening holes in the big discs
mem_t       = 2;           // ring: continuous base membrane (one-piece print floor)

// Derived fits
hub_bore_r  = col_r + bearing_clearance; // 22.4  plain-bearing bore
foot_bolt_r = 14;          // column-foot bolt circle (base <-> column)
foot_flange_r = 20;        // column foot flange radius
hub_bolt_r  = 50;          // hub-top <-> platform bolt circle
hub_flange_r= 60;          // hub top flange radius
sleeve_or   = col_r + bearing_clearance + wall; // 26.4  bearing sleeve OD radius
web         = 6;           // disc/flange web thickness

echo(part = part, hub_bore = hub_bore_r, col_od = 2*col_r,
     running_clearance = bearing_clearance, base_dia = 2*base_r,
     ring_dia = 2*bridge_out_r, col_height = col_top);

// ====================== HELPERS ======================
module bolt_ring(r, n, d, z0, h) {
    for (i = [0:n-1]) rotate([0,0,i*360/n])
        translate([r, 0, z0 - EPS]) cylinder(d = d, h = h + 2*EPS);
}

// Ring of circular lightening holes between the keep radii.
module lighten_holes(ring_r, hole_r, n, z0, h, phase = 0) {
    for (i = [0:n-1]) rotate([0,0,phase + i*360/n])
        translate([ring_r, 0, z0 - EPS]) cylinder(r = hole_r, h = h + 2*EPS);
}

// ====================== 1) BASE PLATE (Grundplatte, FIXED) ======================
// Flat disc, top face at world z = 0 (plate spans -plate_t..0). Central cable
// bore + column-foot bolt circle; the hub's lower face spins on the flat top
// (thrust zone r 0..~75 kept solid). Lightening holes only beyond the thrust zone.
module part_base() {
    difference() {
        translate([0,0,-plate_t]) cylinder(r = base_r, h = plate_t);
        // central cable channel (aligns with the column bore)
        translate([0,0,-plate_t-EPS]) cylinder(r = col_bore_r, h = plate_t + 2*EPS);
        // column-foot bolt circle (4x M4), through the plate
        bolt_ring(foot_bolt_r, 4, bolt_d, -plate_t, plate_t);
        // lightening beyond the hub thrust zone (keep solid out to r=78).
        // Two rings separated by a solid web (inner edge 116 vs 120) so the hole
        // circles never touch -> stays a single manifold solid.
        if (lighten) {
            lighten_holes(100, 16, 12, -plate_t, plate_t);
            lighten_holes(134, 14, 18, -plate_t, plate_t, phase = 10);
        }
    }
}

// ====================== 2) HUB — plain bearing (ROTATING) ======================
// Rotates on the fixed column. Bottom thrust disc rides on the base top (z=0);
// central sleeve carries the plain-bearing bore (col_r + clearance); top flange
// bolts to the platform; 6 ribs tie sleeve->flange. Spans z = 0..hub_top.
module part_hub() {
    n_ribs = 6; rib_w = 8;
    difference() {
        union() {
            cylinder(r = hub_bearing_r, h = web);                 // bottom thrust disc
            cylinder(r = sleeve_or, h = hub_top);                 // bearing sleeve
            translate([0,0,hub_top-web]) cylinder(r = hub_flange_r, h = web); // top flange
            for (i = [0:n_ribs-1]) rotate([0,0,i*360/n_ribs])     // ribs
                translate([0, -rib_w/2, 0]) cube([hub_flange_r, rib_w, hub_top]);
        }
        // plain-bearing bore (runs on the column OD)
        translate([0,0,-EPS]) cylinder(r = hub_bore_r, h = hub_top + 2*EPS);
        // platform bolt circle (6x M4) into the top flange
        bolt_ring(hub_bolt_r, 6, bolt_d, hub_top-web, web);
        // lighten the thrust disc between the ribs
        if (lighten) lighten_holes(hub_bearing_r-12, 9, 6, 0, web, phase = 30);
    }
}

// ====================== 3) PLATFORM (Drehteller, ROTATING) ======================
// Disc on the hub top flange (z = hub_top..hub_top+plat_t). Central bore clears
// the column; bolt circle matches the hub; a generic stand-foot bolt pattern at
// the stand offset (y = -pivot_y) + counterweight holes on the -radial side.
module part_platform() {
    z0 = hub_top;
    stand_cy = -pivot_y;   // +32 : stand foot centre offset (body side)
    difference() {
        translate([0,0,z0]) cylinder(r = platform_r, h = plat_t);
        // central clearance bore (clears column + sleeve top)
        translate([0,0,z0-EPS]) cylinder(r = sleeve_or + 1.5, h = plat_t + 2*EPS);
        // bolt circle to the hub top flange (6x M4)
        bolt_ring(hub_bolt_r, 6, bolt_d, z0, plat_t);
        // GENERIC stand-foot pattern (4x M4 rectangle at the stand offset)
        // NOTE: verify against the real microscope_stand_mesoscope.stl foot holes.
        for (sx = [-30, 30], sy = [stand_cy-25, stand_cy+25])
            translate([sx, sy, z0-EPS]) cylinder(d = bolt_d, h = plat_t + 2*EPS);
        // counterweight holes on the -radial side (2x M4)
        for (cx = [-20, 20])
            translate([cx, -62, z0-EPS]) cylinder(d = bolt_d, h = plat_t + 2*EPS);
        // lightening ring (avoid the bolt circle r=50 and the stand pattern)
        if (lighten) lighten_holes(72, 11, 10, z0, plat_t, phase = 18);
    }
}

// ====================== 4) CENTRAL COLUMN (Zentralsäule, FIXED) ======================
// Hollow tube (OD 2*col_r = bearing running surface; bore = cable channel),
// foot flange bolted to the base, top spigot that the ring cap slips over and is
// locked by set screws. One segment when col_segments == 1; otherwise split by
// height and laid side-by-side (slip-plug joints) so it prints on a shorter Z.
module column_segment(z_lo, z_hi, with_foot, with_spigot, with_plug) {
    h = z_hi - z_lo;
    difference() {
        union() {
            translate([0,0,z_lo]) cylinder(r = col_r, h = h);           // tube
            if (with_foot)                                              // foot flange
                translate([0,0,z_lo]) cylinder(r = foot_flange_r, h = web);
            if (with_spigot)                                            // top spigot (-> cap)
                translate([0,0,z_hi]) cylinder(r = 12, h = cap_h);
            if (with_plug)                                              // slip plug into segment above
                translate([0,0,z_hi]) cylinder(r = col_bore_r - 0.3, h = 15);
        }
        // cable channel all the way through (incl. foot + spigot + plug)
        translate([0,0,z_lo-EPS]) cylinder(r = col_bore_r, h = h + cap_h + 20 + 2*EPS);
        if (with_foot) bolt_ring(foot_bolt_r, 4, bolt_d, z_lo, web);   // foot bolts
    }
}

module part_column() {
    total = col_top;                 // world height 0..col_top
    seg_h = total / col_segments;
    pitch = 2*foot_flange_r + 20;    // side-by-side spacing when split
    if (col_segments <= 1) {
        column_segment(0, total, true, true, false);
    } else {
        for (s = [0:col_segments-1])
            translate([s*pitch, 0, -s*seg_h])       // bring each segment's base to z~0 row
                column_segment(s*seg_h, (s+1)*seg_h,
                               with_foot    = (s == 0),
                               with_spigot  = (s == col_segments-1),
                               with_plug    = (s <  col_segments-1));
    }
}

// ====================== 5) RING + CAP + SPOKES (FIXED) ======================
// Reactor-ring board with per-station cutouts, hub cap (a tube slipped over the
// column spigot from below, locked by 3 radial set screws) and n_reactors spokes
// tying the cap to the board. ONE-PIECE PRINT: the board annulus, the cap and the
// spokes are all grounded on a single base plane (z = board_z0) and fused by a
// thin continuous membrane across the inner zone (cap_r..bridge_in_r). That gives
// the wheel a continuous base surface so it slices/prints as one manifold solid
// (earlier the cap floated 6 mm above the board underside with only top spokes ->
// no continuous base -> print failed). Prints flat on a >=400 bed (Ø262).
module part_ring() {
    difference() {
        union() {
            // ring board annulus
            translate([0,0,board_z0])
                difference() {
                    cylinder(r = bridge_out_r, h = bridge_t);
                    translate([0,0,-EPS]) cylinder(r = bridge_in_r, h = bridge_t + 2*EPS);
                }
            // continuous base membrane: fuses cap + spokes + board inner edge on
            // the bed plane so the whole wheel has ONE flat base (one-piece print).
            translate([0,0,board_z0])
                difference() {
                    cylinder(r = bridge_in_r, h = mem_t);
                    translate([0,0,-EPS]) cylinder(r = cap_r - 2, h = mem_t + 2*EPS);
                }
            // hub cap TUBE, grounded on the base plane up to the column top
            // (slips over the spigot; its deep bore is cut below).
            translate([0,0,board_z0]) cylinder(r = cap_r, h = col_top - board_z0);
            // spokes cap -> board, grounded on the base plane (full board height)
            for (i = [0:n_reactors-1]) rotate([0,0,i*station_deg + station_deg/2])
                translate([-spoke_w/2, cap_r-2, board_z0])
                    cube([spoke_w, bridge_in_r - cap_r + 4, board_top - board_z0]);
        }
        // cap socket for the column spigot (slip fit from below, deep blind bore)
        translate([0,0,board_z0-EPS]) cylinder(r = 12 + 0.3, h = col_top - board_z0 + 2*EPS);
        // 3 radial set screws locking the cap to the spigot
        for (i = [0:2]) rotate([0,0,i*120])
            translate([0,0,col_top-cap_h/2]) rotate([0,90,0])
                cylinder(d = set_d, h = cap_r + 1);
        // per-station chip cutouts (front-open notches), every station
        for (i = [0:n_reactors-1]) rotate([0,0,i*station_deg])
            translate([-reactor_w/2 - 1, R_window - 1, board_z0 - 1])
                cube([reactor_w + 2, reactor_t + 2, bridge_t + 2]);
    }
}

// ====================== DISPATCH ======================
if      (part == "base")     part_base();
else if (part == "hub")      part_hub();
else if (part == "platform") part_platform();
else if (part == "column")   part_column();
else if (part == "ring")     part_ring();
else {
    // assembled preview (co-registration check): all parts at carousel angle 0
    part_base();
    part_hub();
    part_platform();
    part_column();
    part_ring();
    // ghost chips (background only) at the 6 stations to show cutout alignment
    for (i = [0:n_reactors-1]) rotate([0,0,i*station_deg])
        %translate([-reactor_w/2, R_window, (board_z0+board_top)/2 - 20])
            cube([reactor_w, reactor_t, 40]);
}
