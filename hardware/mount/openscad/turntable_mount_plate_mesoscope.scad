// Mesoscope turntable mount plate — "Befestigungsebene" (PRINTABLE adapter)
// ---------------------------------------------------------------------------
// A printed adapter that carries the TILTED microscope body on an upright
// electronics stand. The body keeps its tilted pose (optical axis HORIZONTAL),
// so its §9.2 Z-motor mount face is NOT horizontal — it stands ~66° off the
// horizontal (face normal = motor axis, which points forward and ~24° DOWN).
// The adapter therefore has TWO faces at a fixed relative angle:
//
//   * TOP (body side): a plate COPLANAR with the body §9.2 motor-flange plane,
//     carrying the compact §9.2 M3 pattern (mount_plate_dx/dy = 26/22) and a
//     central Aussparung through which the 28BYJ-48 Z-motor (baked into the
//     body STL) protrudes forward-and-down into open space. Built with the
//     body's OWN z_motor_mount_plane()/z_motor_face_mount_plate_positions()
//     modules, so the bolt holes + motor bore align with the printed body BY
//     CONSTRUCTION.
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

// --- reused interface geometry (single-sourced from the body §9.2 modules) ---
h      = key_lookup("actuator_h", params) + z_actuator_travel(params);
sp     = motor_screw_pos(h);          // motor screw ref (sp.y ~ -12.2, sp.z ~ 40.9)
tilt   = z_actuator_tilt(params);     // ~ -24.2°

// --- turntable-scene layout constants (MUST match turntable_mount_mesoscope.scad) ---
pivot_y    = -32;    // yaw axis behind the body; body placed at translate_y(-pivot_y)
oa_z       = 229.78; // world z of the optical axis
stand_top  = 131;    // world z of the upright stand top (adapter base sits here)


// --- adapter parameters ---
plate_t    = 8;      // §9.2 interface-plate thickness (grows OUTWARD from the face)
boss_r     = 5;      // interface-pad corner radius (== body mount_plate_boss_r)
pocket_r   = 21;     // motor Aussparung: matches body motor_clear_r(20) + Spiel
m3_clear_d = 3.4;    // M3 clearance
cbore_d    = 6.5;    // M3 cap-head counterbore
cbore_h    = 4;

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
pad_r            = 7;                              // bolt-pad radius around each stand hole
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

// --- solids -----------------------------------------------------------------
// TOP interface plate: the §9.2 mount-plate FOOTPRINT (rounded-rect hull of the
// four corner bosses, == the body's own flat flange pad) on the motor-flange
// plane, growing OUTWARD (+local z). Matching the body footprint keeps the pad
// coplanar/flush with the body face without overhanging into the casing.
module interface_plate_solid(){
    on_mount_face()
        translate([0, 0, sp.z])
            hull()
                z_motor_face_mount_plate_positions(sp)
                    cylinder(r = boss_r, h = plate_t, $fn = 32);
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
// motor Aussparung: a bore along the motor axis, long enough to clear the
// protruding 28BYJ-48 (through the plate, both directions).
module motor_pocket(){
    on_mount_face()
        translate([0, sp.y, sp.z - 20])
            cylinder(r = pocket_r, h = plate_t + 40);
}
// body-side bolts: M3 clearance through the interface plate into the body's
// captive §9.2 nut traps, with a cap-head counterbore on the adapter's OUTER
// face so the screw head seats (the body holds the nut, the screw comes from
// the adapter side). On the §9.2 pattern, along the plate normal.
module body_holes(){
    on_mount_face()
        z_motor_face_mount_plate_positions(sp)
            translate([0, 0, sp.z]){
                translate([0, 0, -2])
                    cylinder(d = m3_clear_d, h = plate_t + 4, $fn = 24);     // clearance
                translate([0, 0, plate_t - cbore_h])
                    cylinder(d = cbore_d, h = cbore_h + 2, $fn = 24);        // outer counterbore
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
