// Mesoscope turntable mount plate — "Befestigungsebene" (PRINTABLE adapter)
// ---------------------------------------------------------------------------
// A printed adapter that carries the TILTED microscope body on an upright
// electronics stand. The body keeps its tilted pose (optical axis HORIZONTAL),
// so its §9.2 Z-motor mount face is NOT horizontal — it stands ~66° off the
// horizontal (face normal = motor axis, which points forward and ~24° DOWN).
// The adapter therefore has TWO faces at a fixed relative angle:
//
//   * TOP (body side): two screw EARS coplanar with the body motor-flange plane,
//     bolted to the Z-motor's OWN two mounting screws (the cable-tidy pair,
//     motor_screw_pos = [±17.5, -12.2]), with a central Aussparung through which
//     the 28BYJ-48 Z-motor (baked into the body STL) protrudes forward-and-down
//     into open space. The ears are placed with the body's OWN z_motor_mount_plane()
//     + motor_screw_pos(), so the bolt holes + motor bore align with the printed
//     body BY CONSTRUCTION. The adapter REPLACES the cable tidies on these screws;
//     there is no longer a body-fused §9.2 flange.
//   * BOTTOM (stand side): a flat HORIZONTAL bolt flange that drops into the
//     upright stand's top opening and bolts to it EXACTLY like a microscope —
//     four M3 screws on the stand's own base_mounting_holes lug pattern, resting
//     on the stand's mounting-lug tops (stand_top - microscope_depth) and
//     dropping straight down into the stand's captive nut traps. The four bolt
//     pads sit OUTSIDE the wedge footprint so the heads stay reachable from above.
//
// Both joints are real screw connections: the stand bolts (vertical, into the
// stand nut traps) and the body bolts (§9.2, into the body's captive nuts), each
// with a cap-head counterbore on the adapter's outer face. A structural wedge
// spine bridges the tilted top plate down to the centre of the bolt flange.
//
// The part is modelled in WORLD / turntable-scene coordinates (it is specific
// to this arrangement: it depends on pivot_y, oa_z and the stand-top height),
// so the massing scene can import it with no transform and it co-registers with
// the body automatically. For printing the slicer reorients it onto the bed.
//
// Copied into the upstream clone's openscad/ dir by build_mount_plate.sh so the
// `use` paths resolve (same pattern as microscope_stand_mesoscope.scad).

use <libs/microscope_parameters.scad>
use <libs/utilities.scad>
use <libs/libdict.scad>
use <libs/main_body_structure.scad>

$fn = 48;
params = default_params();

// --- reused interface geometry (single-sourced from the body motor modules) ---
h      = key_lookup("actuator_h", params) + z_actuator_travel(params);
sp     = motor_screw_pos(h);          // one motor screw ref (sp = [17.5, -12.2, sp.z])
shaft  = motor_shaft_pos(h);          // motor axis ([0, -20, ...]) -> Aussparung centre
tilt   = z_actuator_tilt(params);     // ~ -24.2°

// --- turntable-scene layout constants (MUST match turntable_mount_mesoscope.scad) ---
pivot_y    = -32;    // yaw axis behind the body; body placed at translate_y(-pivot_y)
oa_z       = 229.78; // world z of the optical axis
stand_top  = 131;    // world z of the upright stand top (adapter base sits here)


// --- adapter parameters ---
plate_t    = 8;      // ear thickness (grows OUTWARD from the motor-flange face)
ear_r      = 6;      // screw-ear radius around each M4 motor screw (M4 head + wall)
pocket_r   = 15;     // motor Aussparung: clears the 28BYJ-48 can (r~14) + Spiel,
                     // centred on the motor axis so the ±17.5 ears stay intact
m3_clear_d = 3.4;    // M3 clearance (stand side)
cbore_d    = 6.5;    // M3 cap-head counterbore (stand side)
cbore_h    = 4;
m4_clear_d = 4.5;    // M4 clearance (body side, Z-motor screws)
m4_cbore_d = 8.0;    // M4 cap-head counterbore (body side)
m4_cbore_h = 4;

// --- stand-side mounting interface ---------------------------------------
// The adapter bolts to the upright stand EXACTLY like a microscope would: four
// M3 screws on the stand's base_mounting_holes lug pattern, dropping straight
// DOWN into the stand's captive nut traps (compact_nut_seat: "screw from the
// top"). The stand's mounting lugs top out microscope_depth below the shell top
// (stand_lug_z + lug_height = stand_top - microscope_depth), so the adapter's
// bolt pads must rest there — NOT on the shell rim — or the screws reach nothing.
microscope_depth = 3;                              // part drop into the stand shell rim
stand_mate_z     = stand_top - microscope_depth;   // world z of the stand lug tops (128)
base_t           = 8;                              // stand bolt-pad / web thickness
pad_r            = 5;                              // bolt-pad radius around each stand hole
                                                   // (7->5: 2mm narrower outward so the part
                                                   // drops into the stand opening without bending)
nut_reach        = 12;                             // hole depth below the lug top (into the trap)

// echo the resolved interface numbers for the verification pass
echo(sp = sp, tilt = tilt);
echo(stand_mate_z = stand_mate_z);
echo(stand_holes_world = [for (h = base_mounting_holes(params)) [h.x, h.y - pivot_y, stand_mate_z]]);

// Place children on the body §9.2 motor-flange plane, in WORLD coords,
// co-registered to the tilted body (same transform chain the scene applies to
// the body STL, then the body's own z_motor_mount_plane).
module on_mount_face(){
    translate([0, -pivot_y, oa_z])
        rotate([-90, 0, 0])
            z_motor_mount_plane(params)
                children();
}

// The two Z-motor screw positions on the motor-flange plane ([±17.5, -12.2]).
module motor_screw_positions(){
    for (sx = [1, -1]) translate([sx*sp.x, sp.y, 0]) children();
}

// --- solids -----------------------------------------------------------------
// TOP interface: two screw EARS straddling the motor, bolted to the Z-motor's
// own two screws, on the motor-flange plane, growing OUTWARD (+local z). The
// hull makes a capsule bar between the ears; the central span is later removed
// by motor_pocket() so the motor can protrude through (the ears stay at ±17.5,
// outside the pocket).
module interface_plate_solid(){
    on_mount_face()
        translate([0, 0, sp.z])
            hull()
                motor_screw_positions()
                    cylinder(r = ear_r, h = plate_t, $fn = 32);
}
// BOTTOM stand interface: a flat bolt web resting on the stand's mounting-lug
// tops. One pad per base_mounting_holes position (shifted by -pivot_y into the
// turntable scene so it co-registers with the stand placement), hulled into a
// single trapezoidal web whose footprint matches the stand's own lug pattern.
module stand_pad_centres(){
    for (h = base_mounting_holes(params))
        translate([h.x, h.y - pivot_y, stand_mate_z]) children();
}
module stand_base_solid(){
    hull() stand_pad_centres() cylinder(r = pad_r, h = base_t, $fn = 32);
}

// --- negatives --------------------------------------------------------------
// motor Aussparung: a bore along the motor AXIS (centred on the shaft, not the
// screws), long enough to clear the protruding 28BYJ-48 (through the plate, both
// directions). Centred on the axis so the ±17.5 ears + their screw holes survive.
module motor_pocket(){
    on_mount_face()
        translate([shaft.x, shaft.y, sp.z - 20])
            cylinder(r = pocket_r, h = plate_t + 40);
}
// body-side bolts: M4 clearance through the two ears into the Z-motor's own
// self-tap screw holes (the adapter sits where the cable tidies did, under the
// screw heads), with a cap-head counterbore on the adapter's OUTER face so the
// head seats. On the motor-screw pattern, along the plate normal.
module body_holes(){
    on_mount_face()
        motor_screw_positions()
            translate([0, 0, sp.z]){
                translate([0, 0, -2])
                    cylinder(d = m4_clear_d, h = plate_t + 4, $fn = 24);     // clearance
                translate([0, 0, plate_t - m4_cbore_h])
                    cylinder(d = m4_cbore_d, h = m4_cbore_h + 2, $fn = 24);  // outer counterbore
            }
}
// stand-side bolts: vertical M3 clearance from above the web down past the lug
// top into the stand's captive nut trap, with a cap-head counterbore on the web
// top (screw dropped straight down, head seats flush on the adapter).
module stand_holes(){
    stand_pad_centres(){
        translate([0, 0, -nut_reach])
            cylinder(d = m3_clear_d, h = base_t + nut_reach + 2, $fn = 24);  // clearance
        translate([0, 0, base_t - cbore_h])
            cylinder(d = cbore_d, h = cbore_h + 2, $fn = 24);               // top counterbore
    }
}

// Central spine of the web the wedge rises from: a narrow x-band so the four
// stand bolt pads (|x| >= 37.7) stay OUTSIDE the wedge and their heads remain
// reachable straight from above for assembly.
spine_hw = 18;   // half-width of the wedge spine (< min |stand hole x| = 37.7)
module wedge_foot(){
    intersection(){
        stand_base_solid();
        translate([-spine_hw, -500, stand_mate_z]) cube([2 * spine_hw, 1000, base_t]);
    }
}

module turntable_mount_plate(){
    difference(){
        union(){
            // full stand bolt web (all four pads exposed on the stand top)
            stand_base_solid();
            // structural wedge: tilted body plate down to the central web spine
            hull(){
                interface_plate_solid();
                wedge_foot();
            }
        }
        motor_pocket();
        body_holes();
        stand_holes();
    }
}

turntable_mount_plate();
