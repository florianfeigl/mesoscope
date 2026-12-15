# Mesoscope main body (bare motor/objective/condenser skeleton)

OpenSCAD override of the OpenFlexure `main_body` for the rail mount
(`docs/RAIL_MOUNT_CONCEPT.md`). In the tilted setup the sample chips hang
externally from the bridge, so the microscope's own X/Y stage is never used.
An earlier revision already removed that stage; the skeleton re-design
(2026-12-01) goes further and strips the whole enclosure too. The body now
holds only the three mounts the external-chip setup actually needs — the
Z-focus **motor**, the **objective**, and the **condenser** — plus the Z casing
and the turntable mount plate. The X/Y wall box and inner base plate are gone.

## Files

| File | Purpose |
|------|---------|
| `main_body_original.scad` | Byte-identical backup of upstream `openscad/main_body.scad` (hq_camera branch, commit `5e90e97`). |
| `main_body_structure_original.scad` | Byte-identical backup of upstream `openscad/libs/main_body_structure.scad`. |
| `main_body_mesoscope.scad` | Entry file (copied over `openscad/main_body.scad`). `VERSION_STRING = "Mesoscope"`. |
| `main_body_structure_mesoscope.scad` | Upstream structure lib + a mesoscope `main_body()` at the bottom. All upstream modules are kept unchanged so the rendering scenes still work. |
| `build_body.sh` | Copies the overrides into the upstream clone and renders. |

## What was removed vs. upstream

- `xy_stage_with_nut_traps` — the sample stage (Tisch) incl. nut traps
- `xy_legs_and_actuators` — the four flexure legs, both X/Y actuator columns and their screw seats / motor lugs
- `xy_flexures`, `xy_leg_ties` — flexures and print ties
- `side_housing` — the two X/Y motor cable housings on the outer walls
- `xy_actuator_cut_outs` — no columns left to clear from the walls
- `reflection_illuminator_cutout` — the epi/reflection-illuminator hole through the
  body (2026-11-29). The mesoscope images external chips with **trans-illumination**
  (condenser on the chip's outer face via the dovetail extension clipped into the
  `z_axis_casing` illumination dovetail), so no reflection illuminator passes through
  the body. The module definition is kept (the stand lib still `use`s it); only the
  call in `internal_xy_structure` was dropped.
- `mounting_hole_lugs` — the four M3 XY-side base lugs (2026-11-29). In the tilted
  pose the body hangs on the turntable Befestigungsebene adapter via the
  **Z-motor's own two screws** (in place of the front cable tidy); no real part bolts to the base lugs
  (the rail mount is massing on a generic adapter). Module definition kept (stand lib
  `use`s it); only the call in `mesoscope_walls_and_z_casing` was dropped.
- **Z motor nut traps** (2026-12-15) — ported from current OpenFlexure master:
  M3 nut trap + side entry slot in each Z motor lug (r 5 lugs), so the 28BYJ-48
  and the turntable adapter are held with M3×12 into captive nuts (hq_camera only
  had M4 self-tap holes). Cross-sections match the master `main_body.stl`.
- **Z cable-housing pockets restored** (2026-12-15) — `main_body()` now subtracts
  `z_cable_housing_cutout()` again, as upstream does. Without it the two wings
  beside the Z motor were solid, leaving no room for the 28BYJ-48's wire cover and
  connector, so the motor could not be seated on its lugs.
- **objective ring** (2026-12-15) — of `internal_xy_structure` (the inner wall
  ring around the objective) only its back segment is kept
  (`objective_wall_anchor`, |x| ≤ 12, y ≥ 22): measured from the rendered
  sub-parts, the Z flexures/struts and the casing touch the wall only there
  (y 26.9–29.3, |x| ≤ 8.4). The body stays one solid; tilted, it is 42.5 mm
  shorter at the top.
- `internal_xy_structure` — the inner wall + base plate with the central optics
  cut-out (skeleton re-design 2026-12-01). It only existed to close the X/Y stage
  cavity; with no stage and no enclosure there is nothing to wall in. Module
  definition kept (upstream scenes still `use` it); the call in `main_body()` was
  dropped.
- outer walls (`wall_inside/outside_xy_actuators`, `wall_between_actuators`) and the
  gap-filling `mesoscope_actuator_stub_wall` — the whole enclosure box (2026-12-01).
  The three mounts carry themselves on the `z_axis_casing` tube, so the box was dead
  weight. Dropped via `mesoscope_walls_and_z_casing` no longer being called.
- `body_logos` / version string (2026-12-01) — the logos lived on the now-removed
  outer walls, so there is no surface left to stamp them on.

## What is kept

The body is now a bare three-mount skeleton — no enclosure:

- `complete_z_actuator` — the Z-focus mechanism in one module: **Z-motor lugs**,
  the **objective** (optics module) dovetail mount, and the Z flexures / struts /
  actuator column.
- `z_axis_casing(condenser_mount=true)` — the self-contained casing around the
  z-struts plus the **condenser**/trans-illumination dovetail arm and cable channel.
- `z_motor_face_mount_plate` — the flat §9.2 plate on the Z-motor face with four M3
  captive-nut holes (the turntable adapter bolts here); fuses to the motor-lug/casing
  material that `complete_z_actuator` supplies.
- `add_hull_base` foot — a printable base skirt under the casing (stabilised further
  by the entry file's `exterior_brim`).

Removing the X/Y flexures also removes the X/Y gravity-sag risk of the tilted
microscope (RAIL_MOUNT_CONCEPT §5); only the Z flexure remains. The skeleton relies
on the `z_axis_casing` tube for stiffness (no extra stiffening webs, by design).

## Build

```bash
hardware/body/openscad/build_body.sh            # -> hardware/stl/models/main_body_mesoscope.stl
hardware/body/openscad/build_body.sh original   # -> hardware/stl/models/main_body_original.stl
hardware/body/openscad/build_body.sh all
```

Needs the upstream clone at `sources/openflexure-microscope` (same location
as `build_stand.sh`). After the run the upstream clone is left in the
*mesoscope* state, so `rendering/librender/rendered_main_body.scad` and the
full-microscope scenes (`hardware/mount/openscad/complete_microscope_*.scad`)
render the reduced body once `rendered_main_body.stl` is regenerated.

## Open points

- The Sangaboard stays for now (decision 2026-09-03); X/Y motor outputs are
  simply unused. `ofm_config.json.j2` still declares a 3-axis stage — OK for
  now, the X/Y axes just have nothing attached.
- Test print pending. Check that the bare casing + objective dovetail print
  cleanly on the `add_hull_base` foot / `exterior_brim`, and that the thin
  skeleton is rigid enough in hand before trusting it on the cantilevered mount.
