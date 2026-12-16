# Assembly / exploded views

Exploded-view ("Explosionsdarstellung") renders of the full mesoscope, for the thesis figures.

## Files

| File | What |
|------|------|
| `openscad/exploded_view.scad` | **Tilted** mesoscope instrument (standalone, no turntable infra), exploded along +Z: electronics-drawer housing + drawer (Pi 5 + AI HAT+ + Sangaboard; on the turntable it sits behind the central column — no stand since 2026-12-15) → printable Befestigungsebene adapter → body tilted 90° (+ optics module + objective) → **stock** OpenFlexure illumination module (dovetail + condenser) bracketing the sample plane for trans-illumination. Same arrangement as the `mesoscope_only` cut of `exploded_turntable.scad`; reuses `hardware/mount/openscad/turntable_mount_mesoscope.scad` for the tilt transform (`microscope()`/`optical_axis_line()`). |
| `openscad/exploded_rail.scad` | Rail-mount stack, exploded along Z: base plate → 2040 beam → MGN12 rail → carriage → adapter → tilted microscope → X drive → bridge → 4 chips. Reuses `hardware/mount/openscad/rail_mount_mesoscope.scad`. |
| `openscad/exploded_turntable.scad` | Turntable-mount stack (central Drehteller), exploded along the yaw (Z) axis: base plate → slewing hub/bearing + GT2 drive (fixed ring, 28BYJ-48 bracket under the platform) → rotating platform → **electronics-drawer housing behind the central column** with the real drawer (Pi 5 + AI HAT+ + Sangaboard; doubles as counterweight) → **head lift**: 28BYJ-48 bracket, Ø8 shafts and M5 lead screw on the platform layer, then the **lift carriage** (Befestigungsebene Aufhängung on the Z-motor's M3 screws + LM8UU housings) on its own layer → tilted microscope (+ optics + HQ camera envelope + objective + **stock** OpenFlexure illumination module: the standard condenser clipped straight into the body's own illumination dovetail, reaching ~20.85 mm past the objective tip to bracket the 16 mm chip at the stock working distance — light on the chip's outer face, objective on the inner face, the chip bracketed between) → fixed central group (central column + hub cap/spokes + reactor ring raised above the body) → chips hanging inward (all 6 stations, symmetric). Yaw axis sits behind the body **and the HQ camera** (`pivot_y = −75`) so the central column clears them. Reuses `hardware/mount/openscad/turntable_mount_mesoscope.scad` for the massing modules and imports the real `turntable_drawer_housing_mesoscope.stl` (build with `build_carousel.sh drawer_housing`), `electronics_drawer_mesoscope.stl`, `turntable_lift_carriage_mesoscope.stl` / `turntable_mount_plate_mesoscope.stl` (carriage / plain adapter for the mesoscope-only figure — build with `hardware/mount/openscad/build_mount_plate.sh`), `turntable_lift_bracket_mesoscope.stl` (`build_carousel.sh lift`) and the Z-only body `main_body_mesoscope.stl` (build with `hardware/body/openscad/build_body.sh`). The body is the **native (upright) mesoscope body**, tilted into the horizontal-optical-axis pose; the adapter's Aufhängung is placed in the upstream `z_cable_tidy_frame`, so it seats on the Z-motor screws by construction. |
| `openscad/exploded_drawer.scad` | Electronics drawer + tech stack **only**, exploded along Z: pull-out drawer → Raspberry Pi 5 → AI HAT+ (Hailo-8) → Sangaboard. A focused cut of `exploded_view.scad::drawer_with_boards()` with wider board spacing and per-board labels. |
| `build_exploded.sh` | Copies the scene + stand overrides into the upstream clone and renders the PNGs. |
| `exploded_view*.png` / `exploded_view_assembled.png` / `exploded_rail.png` | Rendered outputs (1600×1200, preview render). **Not committed / not LFS-tracked** — regenerate with the script. The tilted instrument is rendered in four variants: `exploded_view.png` (front, labelled), `exploded_view_back.png` (opposite side, rot_z 35° → 215°, labels mirrored to read correctly), and `_nolabels` versions of each (`exploded_view_nolabels.png`, `exploded_view_back_nolabels.png`) with the annotations removed (guide line kept). |
| `figures/*.png` | **Committed** copies of `exploded_mesoscope{,_assembled}.png`, `exploded_turntable{,_assembled}.png` and `exploded_drawer.png`, embedded in the root `README.md`. Whitespace-cropped (30 px margin, PIL `getbbox`); refresh them after re-rendering. |
| `exploded_drawer*.png` | Electronics-drawer-only outputs: `exploded_drawer.png` (labelled), `exploded_drawer_nolabels.png` (guide line only) and `exploded_drawer_assembled.png` (boards seated). The thesis uses `exploded_drawer_nolabels.png` (Fig. "electronics drawer"). |
| `exploded_turntable*.png` | Turntable-scene outputs, each from the front **and** the opposite side (rot_z 25° → 205°): `exploded_turntable.png` / `_back.png` (exploded) and `exploded_turntable_assembled.png` / `_assembled_back.png` (assembled). |
| `exploded_mesoscope*.png` | Mesoscope-instrument-only cut (`mesoscope_only=1`: drawer housing + drawer → adapter → tilted body → real OpenFlexure illumination module, turntable infrastructure dropped), each from the front **and** the opposite side: `exploded_mesoscope.png` / `_back.png` (exploded) and `exploded_mesoscope_assembled.png` / `_assembled_back.png` (assembled). The illumination module (condenser + lid, built from the body's own `illumination.scad` modules) is the **stock** OpenFlexure condenser clipped straight into the body's own female illumination groove — **no custom part**. The mechanics are identical to the upright OpenFlexure, only tilted 90°: the condenser tip reaches ~20.85 mm past the objective tip, so at the stock working distance (`travel_gap = 3.35 mm`) it brackets the 16 mm chip with ~1.5 mm clearance at the chip's **outer** face, objective on the **inner** face. The chip fits **between** objective lens and condenser, and reads consistently in both this figure and the full turntable figures. In the mesoscope-only cut there is no chip, so the condenser reaches to where the sample plane would be. |

## Rendering

```bash
./build_exploded.sh            # upright stack + electronics drawer: exploded + assembled
./build_exploded.sh rail       # also the rail stack
./build_exploded.sh turntable  # also the turntable stack (exploded + assembled)
EXPLODE=0.5 ./build_exploded.sh   # partial explosion (0 = assembled, 1 = full)
```

Needs OpenSCAD ≥ 2021.01, the upstream `hq_camera` clone at `sources/openflexure-microscope`
(see root `CLAUDE.md`), and the STLs in `hardware/stl/models/` (`git lfs pull`). Override the
binary with `OPENSCAD=…` and the image size with `IMGSIZE=…`.

## Placeholders (not print geometry)

`exploded_view.scad` imports the real STLs for drawer housing, drawer, main body, optics module and the
Befestigungsebene adapter, and builds the **stock** condenser from the body's own
`illumination.scad` modules (no placeholder LED). **Simplified boxes** stand in only for the
Pi 5 / AI HAT+ / Sangaboard PCBs inside the drawer. The objective is a short cylinder massed on
the optics module, not ZEISS geometry. Explosion offsets are hand-set (see the `ex_*`
constants); they are illustrative, not to scale.
