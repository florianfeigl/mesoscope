// Mesoscope — exploded view of the TURNTABLE stack (central Drehteller)
// ---------------------------------------------------------------
// Re-uses the massing modules of hardware/mount/openscad/turntable_mount_mesoscope.scad
// (via `use`, so its own assembly section is NOT emitted) and pulls the layers
// apart along +Z:
//   base plate -> slewing hub/bearing -> rotating platform -> tilted microscope
//   (+ counterweight) -> fixed reactor ring bridge -> bioreactor chips.
// Copied into the upstream rendering/ directory by build_exploded.sh; the
// `use` path below is relative to that location. The microscope STL path
// inside turntable_mount_mesoscope.scad resolves relative to that file, so it
// still finds hardware/stl/models/complete_microscope_rms.stl.
//
// `use` does not export variables, so the few layout numbers needed here are
// MIRRORED from turntable_mount_mesoscope.scad (keep in sync):
//   n_reactors = 8, station_deg = 45, gp_t = 8, hub_top = 40,
//   model_base_dz = -90.78, oa_z = hub_top - model_base_dz = 130.78,
//   reactor_h = 40, carousel_angle = 0.

use <../../../hardware/mount/openscad/turntable_mount_mesoscope.scad>

// 0 = assembled, 1 = fully exploded
explode = 1;

// --- mirrored layout parameters ---
n_reactors    = 8;
station_deg   = 360 / n_reactors;
gp_t          = 8;
hub_top       = 40;
model_base_dz = -90.78;
oa_z          = hub_top - model_base_dz;   // 130.78
reactor_h     = 40;
carousel      = 0;                         // microscope pose (points +Y)

// explosion offsets (mm, scaled by `explode`), bottom -> top
ex_hub      = 35;
ex_platform = 80;
ex_scope    = 150;
ex_cw       = 150;   // counterweight rides with the platform group
ex_bridge   = 360;
ex_chips     = 430;

function ez(v) = [0, 0, v * explode];

base_plate();
translate(ez(ex_hub))      hub_bearing();
translate(ez(ex_platform)) turntable_platform(carousel);
translate(ez(ex_scope)) {
    microscope(carousel);
    optical_axis_line(carousel);
}
translate(ez(ex_cw))       counterweight(carousel);
translate(ez(ex_bridge))   reactor_ring_bridge();
translate(ez(ex_chips))    for (i = [0 : n_reactors - 1]) reactor(i * station_deg);

// central assembly guide line along the yaw axis
if (explode > 0)
    color("Gray", 0.5) translate([0, 0, -gp_t])
        cylinder(d = 1, h = oa_z + reactor_h + ex_chips * explode + gp_t, $fn = 16);
