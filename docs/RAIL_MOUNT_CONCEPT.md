# Rail Mount Concept — Tilted Microscope on Linear X-Rail

> **Status:** Concept + first schematic CAD draft (updated 2026-09-03 —
> motor-control architecture is now a **hybrid**: the Sangaboard stays for
> focus + illumination LED, the linear rail runs on a standalone TMC2209 at
> GPIO; this narrows the earlier 2026-09-02 "all-Python GPIO stage" to just the
> rail axis. See the decision box in §7.1; handoff list at the end of §8).
> Next milestone: the mount ("Halterung") that lays the mesoscope on its side
> and carries it along a linear X-rail past a series of bioreactors.
>
> **Schematic massing draft:** `hardware/mount/openscad/rail_mount_mesoscope.scad`
> (parametric block model — shared **base plate (Grundplatte)**, the rail beam +
> MGN12 guide under the moving microscope, NEMA17 + T8 leadscrew drive, and a
> **reactor bridge (Brücke)**: a continuous traverse board with per-station
> cutouts from which the chips hang **hochkant**). Previews:
> `rail_mount_preview.png` (3/4 from the objective side) and
> `rail_mount_top.png` (3/4 from the light-source side, full row). This is a
> massing model to make the layout discussable, **not** print-ready geometry.
>
> ✅ **Full mesoscope model embedded — registration CORRECTED (2026-08-25):**
> the real assembled geometry is `import()`ed into the draft
> (`real_model = true`) from `hardware/stl/models/complete_microscope_rms.stl`.
> The upstream render applies `rotate([-90,0,0])`, so in the STL the optical
> axis is the line `x=0, z=0` pointing **+Y** (objective toward the reactors).
> **Important correction:** the render scene includes the **stand**, which
> raises the microscope body frame by **75 mm** (`microscope_on_stand_pos`:
> lug_z 55 + lug 20). The sample plane therefore sits at **model y = 150**,
> *not* at `sample_z = 75` as previously assumed — that wrong registration
> placed the chip 75 mm *inside* the microscope and caused both rounds of
> visible clipping. Measured from the STL: **objective tip = y 146.65**
> (global foremost point, working distance 3.35 mm), condenser tip = y 167.5
> (17.5 mm above the sample plane — the earlier "2.5 mm" figure was an
> artifact of the wrong registration).
>
> ✅ **Illumination arm removed from the model (per decision):** the 16 mm chip
> would leave only ~1.5 mm nominal clearance under the stock condenser, and
> the illumination must be redesigned anyway for trans-illumination from
> behind the chip row. The model is now rendered **without sample clips AND
> without the illumination assembly** (dovetail, condenser, wiring):
> `hardware/mount/openscad/complete_microscope_rms_noclips_noillum.scad`, a
> variant of upstream `rendering/complete_microscope.scad` that re-composes
> `assembled_microscope_without_electronics` as motors +
> `mounted_microscope()` only. Copy into the upstream `rendering/` dir and
> render there to regenerate the STL. The custom light source ("Halterung
> unten") comes later as a separate part on the +Y side behind the chips.
>
> ✅ **10 mm working gap established (per decision):** the microscope is shifted
> back along the optical axis (`model_dy = (75 − 10) − 146.65 ≈ −81.7 mm`)
> so the objective tip stops **10 mm** before the chip window (world y = 65
> vs. window at y = 75). Since the tip is the model's foremost point, the
> **entire microscope stays at world y ≤ 65 at every rail position** —
> chips (y ≥ 75), traverse board (y ≥ 80) and pillars are cleared by
> construction; no separate travel-path check needed. **Optics consequence:**
> the stock focus plane lies 3.35 mm beyond the tip, so to focus at the chip
> window inner face the objective must protrude **~8 mm beyond stock** —
> more to reach deeper planes inside the 16 mm chip. This optics-module
> adaptation (longer nose/extension tube) is an accepted follow-up task.
>
> ✅ **Bridge clearance:** with the shifted microscope (everything ≤ y 65) the
> slim traverse board (24 mm, starting at y = 80, `bridge_y_clear = 5`) is
> trivially clear. The station cutouts are **front-open notches**: chips
> slide in from the objective side.
>
> ✅ **Bioreactor STL integrated:** `hardware/bioreactors/chip_senkrecht_mit_bodenplatte.stl`.
> Base plate (Bodenplatte) removed for the calculations per
> instruction → chip body **70 × 40 × 16 mm**, optical cutout (chip body)
> **18 × 8 mm**, with the actual **sample/culture window (imaging ROI) a round
> Ø5 mm** centred inside that cutout, 4 fluidic ports. Only the **series pitch**
> (reactor-to-reactor spacing along X) is still an assumption (80 mm) to confirm.
>
> ✅ **Hochkant + Brücke (2026-08-25):** the chips are now mounted **upright
> (hochkant)** and **hang from a bridge** — a continuous traverse board
> ("schmales Brett" in chip dimensions) with per-station cutouts
> (Aussparungen), carried by two end pillars on the Grundplatte. Imaging goes
> horizontally **through the 16 mm chip thickness**: light source on the +Y
> side → chip → objective on the −Y side. The fluidic ports + tubes
> (Schläuche) exit at the **top** — that is why top access is impossible and
> the chips must hang, keeping the space **below** free for the moving
> mesoscope. Pillar clearance at the end stops is confirmed: microscope
> half-width 85 mm vs. `bridge_x_clear = 120 mm` → ≥ 35 mm margin; the
> travel path under the hanging row is clear (microscope ≤ y 65 everywhere).

This document captures the geometry, the mechanical concept, open decisions, and
the reasoning behind them, so the next session can start from a shared picture.

---

## 1. Goal

Transform the microscope from a static inverted instrument into a **moving
imaging head** that scans a **row of bioreactors** arranged in series:

- Lay the whole OpenFlexure microscope on its side (**90° tilt**), resting on the
  face of the **Z-axis motor**, so the **optical axis becomes horizontal**.
- Bind a **linear rail under the microscope** so it rides on a **carriage** in
  **X** (90° to the optical path) — **only the microscope moves.**
- On the **same base plate (Grundplatte)**, a **fixed bridge (Brücke)** holds the
  **bioreactors in a stationary row** at a working-distance offset along the
  optical axis. The reactors do **not** move with the carriage.
- A **separate stepper drive** moves the microscope carriage in X so it travels
  **along the fixed row of reactors**; at each station it images the sample.

This matches the system architecture diagram in the root `README.md`
("montiert auf Schlitten" / "Linearschiene" / "Antrieb/Motor" / Bioreaktoren #1…#n).

---

## 2. Coordinate transformation (90° tilt)

**Before (current, inverted OpenFlexure):**
- Optical axis = Flexure **Z**, **vertical**. Objective below the sample.
- Gravity acts **along** the optical axis (Z) — the stage is designed for this.

**After (tilted onto the Z-motor face):**

| World axis | Direction | Role |
|---|---|---|
| World **Y** | horizontal, toward the reactors | optical axis = old Flexure **Z** (focus) |
| World **X** | horizontal, along the rail | scan direction (separate stepper drive) |
| World **Z** | vertical (gravity) | now **perpendicular** to the optical axis |

**Consequence for focus (good):** the old Flexure-Z (focus travel) is now
horizontal and points at the reactor → **autofocus/focus still works.**
Flexure-Z moves the **optics module**, which is part of the microscope — it
works regardless of where the sample sits.

**Consequence for framing (important insight, 2026-09-02):** the Flexure
**X/Y axes move the sample stage platform** — but the chips hang externally
from the bridge, **not** on the microscope's stage. In the tilted setup the
X/Y flexures are therefore **functionless** for framing. Fine positioning is
instead:
- **horizontal (world X):** the rail drive itself — Tr8×2 gives
  0.01 mm/microstep, precise enough for fine framing, not just station hops;
- **vertical (world Z):** open — baseline is a one-time manual height
  adjustment; a motorized lift stage is a documented expansion option (§7.1a);
  on the turntable it is built as the head lift (§9.9).

> TODO (fresh session): verify against the upstream OpenFlexure CAD which
> flexure axes move the stage platform vs. the optics module, to confirm this
> mapping before mechanical design.

**Consequence for gravity (risk — see §5):** gravity is now transverse to the
optical axis and loads the flexure joints in a direction they were not
pre-tensioned for.

> ⚠ The exact mapping of the two lateral flexure axes (which becomes vertical vs.
> horizontal) depends on **which face of the Z-motor** the microscope rests on.
> Confirm the physical resting face before CAD — it decides the gravity load
> direction on the flexure stage.

---

## 3. Mechanical concept — one shared base plate (Grundplatte)

**Key principle:** the **rail (with the moving microscope)** and the **fixed
reactor bridge (Brücke)** both mount to **one rigid base plate (Grundplatte)**.
Because both are referenced to the same foundation, the **optical-axis-to-sample
distance is fixed by construction** and cannot drift; the stationary row of
reactors stays coplanar and parallel to the rail. **Only the microscope
travels**; the reactors stand still and the imaging head drives along them.

The reactors **hang hochkant from above**: a continuous traverse board
("schmales Brett" in chip dimensions) spans the row on two end pillars, with a
cutout (Aussparung) per station from which each chip hangs. The tubes
(Schläuche) exit the chip tops through/above the board; the space **below** the
chips stays completely free so the moving mesoscope can reach every station
unobstructed (the stock illumination arm is removed from the model; a custom
light source behind the chips comes later as a separate part).

```
   (view along the rail, gravity ↓)      reactors FIXED & HANGING, microscope moves ⊙

   pillar ─┐  ┌───────────── traverse board (cutouts per station) ─────┐┌─ pillar
           ▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓
           ║        ║ tubes ↑↑            ║                             ║
           ║      ┌─┴─┐  chip hochkant    ║   ┌───────────┐             ║
           ║      │ R │◄── optical axis ──╫───│ Microscope│ (tilted)    ║
           ║      └───┘  (through 16 mm)  ║   │ objective─┘◄─ light arm ║
           ║   free space below ▼         ║   └────┬──────┘             ║
           ║                              ║   ═════╪═════ rail X        ║
   ▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓  base plate (Grundplatte) = shared foundation ▓▓▓▓▓▓▓▓▓▓▓
```

Sub-assemblies:
1. **Rail + carriage adapter** — the linear rail is bound under the microscope;
   the adapter interfaces the tilted microscope body (Z-motor face + an
   additional support) to the MGN12 carriage. Must resist the transverse gravity
   moment (long lever arm of the Pi5 + AI HAT + camera + optics tower).
2. **Reactor bridge (Brücke)** — a stationary traverse board with per-station
   cutouts, on two end pillars rising from the Grundplatte, holding the chips
   hanging hochkant at the correct height/spacing so each optical window lands
   on the optical axis. It is **not** attached to the carriage or the rail beam.
   The pillars stand `bridge_x_clear` beyond the end stations so the microscope
   body clears them at the end stops.

---

## 4. Rail & drive — recommendation

Decision was left open ("Empfehlungen?"). Recommendation:

| Element | Choice | Rationale |
|---|---|---|
| Foundation | **Base plate (Grundplatte)** | Shared reference for the rail and the fixed reactor bridge → fixed working distance. |
| Structural beam | **2040 V-Slot aluminium extrusion** | Stiff, cheap; carries the rail under the microscope, mounted on the Grundplatte. |
| Guide | **MGN12 profile rail + carriage** | Low play / high stiffness for the cantilevered microscope mass; clean mounting hole pattern. |
| Drive | **NEMA17 + T8 leadscrew (anti-backlash nut)** | Self-locking → holds position at each stop without current; no backlash for step-and-image. |
| Alt. drive | GT2 belt + NEMA17 | Faster, but slight backlash; only if scan speed matters more than repeatability. |

**Motor spec (decided 2026-09-02):** NEMA17 with **integrated Tr8×2 leadscrew**
("linear stepper", 3D-printer-Z style — no coupler, no shaft misalignment;
free spindle end gets a simple bearing in the 2040 profile end):
- 1.8°, ~40 Ncm holding torque, **rated current ≤ 1.5 A** (TMC2209 sustains
  ~1.2–1.4 A RMS; run at ~80 % of rated).
- **Tr8×2 lead (2 mm/rev)**, not the common Tr8×8: strongly self-locking
  (holds without current, guaranteed) and 0.01 mm/microstep — fine enough
  that the rail doubles as the horizontal fine-framing axis (§2). Speed
  ~5–10 mm/s is ample for 80 mm station hops.
- **Spindle length = scan length + ~60 mm** (nut + motor flange + end
  reserve); e.g. 5 reactors × 80 mm pitch → ~320 mm travel → 400 mm spindle.
- 0.9° versions unnecessary — final positioning is optical anyway.

**Why absolute rail repeatability is not critical:** the chip positions are
fixed by construction (shared Grundplatte), horizontal fine positioning is
done by the **rail drive itself** (Tr8×2, 0.01 mm/microstep — see §2), focus
by flexure-Z autofocus, and the vertical alignment is set once manually
(§7.1a). The rail only has to be **stiff** and repeat well enough to land
within the Tr8×2 fine-stepping range — which it trivially does.

**Alternatives considered:**
- *Fully printed dovetail guide* — rejected: not stiff enough for this mass over
  the required length.
- *MGN15* — viable if the loaded mass turns out higher than expected; heavier/costlier.

---

## 5. Gravity / flexure — the main risk

The OpenFlexure flexure stage is pre-tensioned for gravity **along** the optical
axis. Tilting 90° loads it **transversely**, which can cause sag, drift, or
changed backlash of the X/Y/Z flexures.

Mitigation ideas to evaluate at design/test time:
- Add a **secondary support** on the mount so the microscope body is clamped on
  **two faces**, not cantilevered off the Z-motor face alone.
- Check whether flexure **pre-load (O-rings / actuator tension)** needs adjusting
  for the new orientation.
- Empirically measure focus drift over a full X-scan before trusting positions.
- Consider counter-balancing or shortening the lever arm of the electronics tower.

This is the item most likely to force a design revision, so it is called out
explicitly and should be validated on a test print early.

---

## 6. Bioreactor chip — real geometry (STL integrated)

Source STL: `hardware/bioreactors/chip_senkrecht_mit_bodenplatte.stl` (ASCII/binary
STL, single chip). The file **includes a base plate (Bodenplatte)**; per
instruction the plate is **removed for the calculations** — it is a
mounting/handling feature, not part of the reactor envelope.

Measured (base plate excluded):

| Feature | Value | Axis in mount (hochkant, hanging) |
|---|---|---|
| Chip body width | **70 mm** | X (along rail) |
| Chip body thickness | **16 mm** | Y (**along the optical axis** — imaged through) |
| Chip body height | **40 mm** | Z (vertical, hanging from the bridge) |
| Optical cutout (chip body) | **18 × 8 mm**, centered on the objective-facing (−Y) face, on the optical axis | cutout on optical axis |
| Sample/culture window (imaging ROI) | **round Ø5 mm**, centred inside the 18 × 8 mm cutout — this is the area to be imaged | ROI on optical axis |
| Fluidic ports | 4 × ⌀ ~4.5 mm, exiting the **top** edge (tubes go up) | — |
| Base plate (removed) | 140 × 100 mm thin panel | ignored for calculations |

**Orientation rationale:** the chip is imaged in **trans-illumination through
its 16 mm thickness** — light source on +Y, objective on −Y. The tubes leave
the ports on the top edge, so the chip cannot be accessed or held from above
by anything bulky and cannot rest on a shelf below (the mesoscope needs that
space); hence it **hangs hochkant from the bridge cutout**.

These values are now hard-wired as defaults in the SCAD reactor block. The rack
stays **parametric** (`n_reactors`, `reactor_pitch`, `reactor_w/d/h`, window
size) so the row length and stop spacing update automatically.

**Still to confirm:** the **series pitch** (reactor-to-reactor center distance
along X). The STL contains one chip only, so pitch is currently assumed
`reactor_pitch = 80 mm` (70 mm chip + 10 mm gap). Set this to the real rack
spacing once the multi-reactor frame is defined.

### 6.1 Standalone parametric rack (earlier drop-in concept)

A standalone parametric rack already exists at
`hardware/rails/openscad/bioreactor_rack.scad` (render:
`hardware/rails/openscad/build_rack.sh [N]` → `hardware/stl/models/bioreactor_rack_n<N>.stl`;
**no upstream OpenFlexure clone needed**). It was designed for the **earlier
retention concept** — the chip held **with** its base plate via a vertical
**drop-in slot + removable clamp**, plate **back face as the focus datum**,
`PITCH ≈ 148 mm`, and an `OPTICAL_AXIS_H` placeholder (60 mm).

The hochkant/bridge decision above (base plate **removed**, chips **hanging**,
pitch ≈ 80 mm, imaged through the 16 mm thickness) **supersedes** that base-plate
retention approach. This rack therefore still needs updating to the
hanging-bridge geometry — but the parametric `build_rack.sh` stays the tooling
entry point (and is documented as standalone in `CLAUDE.md`).

### 6.2 Illumination — stock condenser brackets the chip ("Halterung unten")

The **stock OpenFlexure illumination arm** (dovetail + condenser) is **kept
unchanged** and clipped straight into the body's own female illumination groove —
no custom part. The mechanics are identical to the upright OpenFlexure, only
tilted 90°: the condenser tip reaches **~20.85 mm past the objective tip**, so at
the stock working distance (`travel_gap ≈ 3.35 mm`) it **brackets the 16 mm
chip** with ~1.5 mm clearance at the chip's outer (+Y) face. Light therefore
comes from the +Y side (condenser), passes through the 16 mm chip thickness, and
reaches the objective on −Y — the chip sits **between** objective lens (−Y) and
condenser lens (+Y), exactly as the sample sits between them in the upright
instrument. This is the arrangement shown in all exploded figures.

> Earlier revisions (up to 2026-11-29) wrongly assumed the stock condenser could
> not clear a 16 mm chip and introduced a bespoke `illumination_extension`
> dovetail riser to push the condenser further out. That part is **removed**: the
> apparent clearance problem was an artefact of a stale chip-ring radius
> (`R_window = 188.7 mm`, measured from the old XY-stage body STL) and an opened
> `travel_gap = 10 mm`. With the chip ring drawn in to `R_window = 107 mm` and
> `travel_gap` restored to the stock 3.35 mm, the stock condenser brackets the
> chip by construction.

The **light *source*** (the LED emitter feeding the condenser) is a separate
follow-up part: a fibre-coupled multi-wavelength source on the +Y side (see the
ModLight candidate below) that delivers a collimated beam to the condenser.

**Reference candidate: ModLight** (Gibson et al. 2023, *HardwareX* 13, e00385;
DOI [10.5281/zenodo.7385903](https://doi.org/10.5281/zenodo.7385903); article
CC BY-4.0, design files CC BY-SA-4.0; PDF in `resources/Gibson_etal_2023 ModLight.pdf`).
Modular 3D-printed LED light sources (R/G/B/W + NIR) that deliver a **collimated
beam through a fibre/light guide**; demonstrated **directly on OpenFlexure**
(Delta stage) with modified `Condenser_Holder` and `Fibre_Holder` parts, and
provided as **OpenSCAD + STL + STEP** (fits our `hardware/*/openscad/` override
workflow).

Why it fits the rail mount specifically:
- **Fibre-coupled output decouples the LED/driver from the optics** — on the
  tilted/horizontal setup the light can be led to the +Y side behind the chips
  without mounting the (hot, heavy) source on the moving carriage or kipping it
  with the microscope. The collimated fibre tip is the only part that needs to
  sit behind each chip window.
- Multi-wavelength (R/G/B/W, NIR via the mirror variant) → multi-channel
  contrast for the NPU cell-classification pipeline.

### ✅ Decision (2026-10-07) — mirror variant, fibre on the moving head

The earlier open question ("multi-channel/NIR vs. monochrome; fixed per station
vs. fibre on the head") is **resolved**, driven by the target application:
**calcification imaging**.

- **Variant: mirror-based (MLight Box), NOT the X-Cube prism.** We image one
  channel at a time (step-and-image per station), so the X-Cube's *simultaneous*
  wavelength mixing is unnecessary, and only the **mirror variant reaches NIR**.
- **Topology: a single fibre-coupled source on the moving head** (+Y side) —
  not N fixed per-station sources. One LED set, heat/weight off the carriage and
  off the Pi-5/Hailo thermal budget; the collimator tip rides behind the chip in
  view.
- **Channels: Green (~525–530 nm) + White + NIR** (Red/Blue optional). Rationale:
  - **Green** maximises brightfield contrast of **Alizarin-Red-S**-stained
    calcium (the red Ca complex absorbs ~528–560 nm → complementary green).
  - **White** for overview and von-Kossa (dark) deposits.
  - **NIR** penetrates the thick, turbid 16 mm chip with less scattering and
    gives a label-free scattering signal from the birefringent hydroxyapatite
    nodules.
- **Caveat:** the mirror is magnet-held / **manually switched** in the published
  design → one channel per full scan pass in the prototype; motorising the
  mirror is a documented later option.

Design files are mirrored under `sources/modlight/` (gitignored): mirror source
`ModLight_Mirror/.../OpenSCAD/MSource File_OpenSCAD.scad`, common fibre parts
(collimator/holder/mount, PMMA mount, heatsink), the LED driver Gerber +
schematic under `Electronics/`, and the OpenFlexure-adapted
`Condenser_Holder_Modified` / `Fibre_Holder_Modified` (**STL only** — no SCAD
source, so any parametric override must be re-authored). See the build-script
caveats in `CLAUDE.md` for how overrides layer onto the upstream clone.

Thesis: captured in §4.3 (optical), §6 illumination driver, and the appendix BOM
(`thesis/`), with citation `Gibson2023`.

---

## 7. Open decisions / questions for next session

1. ✅ **Motor control architecture — REVISED (2026-09-02): Sangaboard removed,
   all-Python GPIO stage.** Supersedes the earlier (2026-08-26) "TMC2209
   Phase A/B with Sangaboard 4th axis" decision. Rationale: the DIY
   Sangaboard's ULN2003 cannot drive a NEMA17 (unipolar Darlington,
   ~500 mA/channel; NEMA17 is bipolar, ~1.2–1.5 A, needs a chopper driver);
   the flexure X/Y axes are functionless in the tilted setup anyway (§2);
   and dropping the Sangaboard HAT removes the 3-story HAT stack
   (thermal/5 V-budget concerns) plus the Arduino firmware maintenance
   entirely. **All remaining axes are driven directly from Pi 5 GPIOs by a
   pure-Python OpenFlexure stage class** (no serial protocol, no firmware).

   | Axis (world) | Function | Motor | Driver | GPIOs | Supply |
   |---|---|---|---|---|---|
   | Y (optical) | Focus (flexure Z → optics module) | 28BYJ-48 | ULN2003 | 4 | Pi 5 V |
   | X (rail) | Scan + horizontal fine framing | NEMA17 Tr8×2 | TMC2209 (standalone STEP/DIR/EN) | 3 (+2 UART opt.) | **12–24 V external** (only external consumer) |
   | Z (vertical) | deferred — see §7.1a | — | — | — | — |

   GPIO budget: ~7–9 of 28 (plus 3 more if the lift stage comes). Electrical
   notes: TMC2209 **VIO = 3.3 V** (never 5 V), common ground between Pi and
   VMOT supply mandatory, 100 µF electrolytic across VMOT, standalone current
   via poti (Vref ≈ 0.7 × I_RMS on common stepsticks), motor current ~80 %
   of rated. **De-energize the 28BYJ-48 after every move** (all 4 ULN inputs
   low; the flexure holds via O-ring pre-tension) so the 5 V budget stays
   clean for the Hailo-8. **Pi 5 gotcha:** `RPi.GPIO` does not work (RP1 I/O
   chip) — use `lgpio` / `gpiozero`. Python-side step timing is fully
   sufficient for step-and-image; drive the NEMA17 with a soft ramp, and
   generate the 28BYJ-48 half-step sequence in software (~30 lines).

   **TMC2209 wiring — two separate power domains (never mix them):**
   the high current (12–24 V, ~1.2–1.4 A) enters at the driver's **VM/VMOT
   screw terminal only** and flows out through **A1/A2/B1/B2** into the
   NEMA17 — it **never touches the Pi**. The Pi supplies only 3.3 V logic +
   three signal wires + a shared ground. The breakout is **not** plugged onto
   the Pi; it sits beside it, jumpered to the 40-pin header.

   ```
        ┌──────────── LOGIC SIDE (weak, 3.3 V) ────────────┐
   Pi 5 ── 3.3 V ─────────────► VIO   (never 5 V)          │
   40pin ── GND  ──────┬──────► GND (logic)                │
        ── GPIO ───────│──────► STEP  (1 pulse = 1 µstep)  │
        ── GPIO ───────│──────► DIR   (high/low)           │
        ── GPIO ───────│──────► EN    (enable)             │
        (opt) GPIO ────│──────► UART  (1 wire + resistor)  │
                       │        TMC2209 breakout           │
        ┌──────────────┴──── MOTOR SIDE (STRONG, 12–24 V) ─┤
   12–24 V PSU ─ + ──► VM/VMOT ┐  (screw terminal)         │
              ─ − ──► GND(mot) ┘                           │
                       └─ common ground with Pi GND ◄──────┘
        VM ══ 100 µF electrolytic ══ GND  (close to board)
        A1 A2 B1 B2 (screw terminal) ──► NEMA17 coils
   ```

   Mandatory: **both grounds joined** (Pi GND + PSU minus at the breakout GND)
   or STEP/DIR floats; **100 µF across VM/GND before first power-on**;
   set **Vref (≈ 0.7 × I_RMS)** at the poti *before* connecting the motor.

   Integration path: implement as a custom OpenFlexure-v3 stage class
   (the stage is already selected via `ofm_config.json.j2`, Dummy vs.
   Sangaboard today), deployed as a small package/patch by the `openflexure`
   Ansible role (analogous to the pisp patch). The `motor-controller` role
   is repurposed: arduino-cli/firmware/udev out, GPIO stage package +
   config in.

   > **Decision 2026-09-03: the Sangaboard stays for now** ("Sangaboard bleibt
   > vorerst implementiert") as a
   > **hybrid** — Sangaboard drives **focus (28BYJ-48) + illumination LED**
   > (both natively supported: the firmware has a PWM LED output and
   > OpenFlexure already controls Sangaboard illumination + axes out of the
   > box), while the **rail NEMA17** runs on a **standalone TMC2209 at GPIO**
   > (the Sangaboard's ULN can't drive it, so the TMC2209 is needed either
   > way). Trade-off: this removes the bare-GPIO focus + LED-PWM work
   > entirely, at the cost of keeping the HAT stack (5 V/thermal budget next
   > to the Hailo) and the Arduino firmware. Motivation: wiring the focus
   > motor and a dimmable illumination LED directly to GPIO turned out fiddly,
   > and the Sangaboard already solves exactly those two. Consequence: §7.1's
   > "all-Python GPIO stage" narrows to just the TMC2209 rail axis; the
   > Sangaboard's X/Y outputs stay unused. The X/Y motors + stage have been
   > removed from the body model (§8, `hardware/body/openscad/`).

   1a. **Vertical axis (world Z) — deferred, keep on the radar.** Baseline:
   **one-time manual height adjustment** at the carriage adapter (slotted
   holes / fine-pitch adjustment screw, then clamped) — all chips hang at
   the same height by construction. Motorization becomes necessary only if
   the field-of-view **height turns out smaller than the Ø5 mm sample ROI**
   and vertical tiling is required → measure FOV at the chip window after the
   X-axis works. (The 8 mm is the chip-body cutout, **not** the imaged area;
   the area to cover is the round Ø5 mm culture window — see §6.) Note the
   computed FOV height (~0.92 mm at 10×/150, ~1.00 mm at 10×/125) is already
   **≪ 5 mm**, so vertical tiling — and thus a moving vertical axis — is
   expected to be needed *unless* a single horizontal strip / partial ROI
   suffices; the measurement settles it. Expansion option, documented for then: a **mini lift stage
   (Hubtisch)** between MGN12 carriage and mesoscope adapter — two short
   vertical guides (MGN7/9 or bushings on 8 mm rods), NEMA17 + vertical
   Tr8×2 (3D-printer-Z principle), ~20 mm travel, self-locking → holds the
   ~2 kg without current. Cost: ~40–50 mm build height, ~200 g on the
   carriage, a second TMC2209 on the same VMOT supply, 3 more GPIOs.
   **Provision now:** give the carriage adapter a bolt pattern so the lift
   stage can be inserted later without reprinting the adapter.
2. **Resting face** on the Z-motor (confirms gravity load direction — §2).
3. **Scan length** = n × reactor pitch → beam length + leadscrew length.
4. **Bioreactor STL** → fixes rack geometry (§6).
5. ✅ **X as OpenFlexure axis — resolved by §7.1 (2026-09-02):** X becomes a
   normal axis of the custom all-Python GPIO stage class, so OpenFlexure
   scan/tiling/API features see it natively. No independent motion controller.

---

## 8. Next steps

- [x] Bioreactor STL integrated (`hardware/bioreactors/`), base plate removed,
      real chip dims wired into the SCAD draft.
- [x] Parametric standalone rack — `hardware/rails/openscad/bioreactor_rack.scad`
      (build: `hardware/rails/openscad/build_rack.sh [N]`). Embodies the earlier
      drop-in-slot/clamp concept (§6.1); **to be updated** to the hochkant/bridge geometry.
- [ ] Confirm the **series pitch** (reactor-to-reactor spacing) for the rack.
- [ ] Confirm the Z-motor resting face and measure the microscope's mass/CoG in
      the tilted orientation → also fixes `OPTICAL_AXIS_H` in the rack.
- [x] Decide stepper control path (§7.1, revised 2026-09-03): **hybrid** —
      Sangaboard keeps focus (28BYJ-48/ULN2003) + illumination LED, standalone
      TMC2209 at GPIO drives the rail; vertical axis deferred (§7.1a).
- [ ] Update the standalone rack (`hardware/rails/openscad/bioreactor_rack.scad`,
      §6.1) from the drop-in-slot/clamp concept to the hochkant/bridge geometry.
- [ ] Carriage adapter to MGN12 (the other sub-assembly, §3.1) — still blocked on
      the Z-motor resting face; new entry point under `hardware/rails/openscad/`,
      **with a bolt pattern for the optional lift stage** (§7.1a).
- [x] **Simplify the OpenFlexure model:** the X/Y flexure legs, actuator
      columns, motor lugs/cable housings and the **sample stage platform
      (Tisch)** are removed from the body — `hardware/body/openscad/`
      (`build_body.sh` → `main_body_mesoscope.stl`; upstream originals backed
      up alongside). Only the Z focus actuator + casing, inner wall/base with
      optics cut-out, outer walls and the four base lugs remain. Done
      2026-09-03; test print pending. Config (`ofm_config.json.j2`) still
      declares 3 axes — X/Y just have no motor attached.

### Handoff — fresh session starts here (2026-09-02)

1. **Verify upstream flexure axis mapping** (which axes move the stage
   platform vs. the optics module in the OpenFlexure CAD) — confirms the
   §2 insight before any mechanical design.
2. **Implement the rail axis** (`lgpio`: TMC2209 STEP/DIR with soft ramp for
   X) and bind it alongside the Sangaboard focus + illumination as an
   OpenFlexure-v3 stage class (selected via `ofm_config.json.j2`). Focus + LED
   stay on the Sangaboard; only the rail is new GPIO code.
3. **Rework the `motor-controller` Ansible role:** keep the Sangaboard path
   (arduino-cli / firmware / udev) for focus + LED; add the standalone TMC2209
   rail driver (GPIO stage package + wiring config).
4. **Measure the field of view at the chip window** → decide lift stage
   yes/no (§7.1a: needed if the FOV height < 5 mm, i.e. it cannot cover the
   Ø5 mm sample ROI in one frame — see the FOV protocol in
   `hardware/optics/OPTICS_MODULE.md`).
5. **Parts check/order for the X axis:** NEMA17 Tr8×2 linear stepper
   (≤1.5 A, spindle = scan + 60 mm), 2040 V-Slot, MGN12 rail + carriage,
   12–24 V supply. TMC2209 stepsticks already on hand.

---

## 9. Re-design 2026-11-24 — Karussell (central turntable) + motor-face mount

Two linked decisions supersede parts of §3–§4. The **tilted-on-the-Z-motor-face
posture is unchanged** (optical axis horizontal, microscope resting on the motor
face); only the **scan motion** and the **microscope↔carrier interface** change.

### 9.1 Scan motion: linear X-rail → central turntable (Drehteller)

Decided with the user (2026-11-24): the chip holder becomes a **carousel**. The
bioreactors sit on a **fixed outer ring**, facing inward; the **mesoscope sits at
the centre and rotates about a vertical yaw axis**, so its horizontal optical
axis sweeps **radially** from station to station. This is the **rotary analogue
of the linear rail** — "only the microscope moves; the reactors stand still"
(§3) still holds; the step-and-image logic is identical, with angular stations
at `360° / n_reactors` instead of a linear pitch.

Consequences / what changes vs. §4:
- The **MGN12 rail + 2040 beam + T8 leadscrew** scan axis (§4) is **superseded**
  for the scan motion by a **rotary bearing + a central stepper** (slewing-ring /
  turntable). The drive still wants self-locking + repeatable-enough-for-optical
  final framing (same rationale as §4).
- The **shared Grundplatte** (§3) becomes a **central hub (rotary axis) + the
  fixed outer reactor ring**; the optical-axis-to-sample distance is now fixed by
  the **ring radius** instead of the rail-to-bridge offset.
- **Working distance** = ring radius − (microscope front envelope). Everything
  that §-level analysis fixed at `window_y = 75` becomes a **radius** to re-derive.
- New open points: ring radius, angular pitch, rotary drive choice, and
  **cabling across the rotating joint** (slip ring vs. a twist-limited service
  loop with a return-to-home). The reactor **bridge/hochkant** retention (§6)
  carries over — now curved along the ring instead of a straight traverse.

**Schematic massing draft:** `hardware/mount/openscad/turntable_mount_mesoscope.scad`
(standalone, parametric — central hub/slewing bearing, rotating platform + a
**stand on the body's Z-motor face** (housing the electronics drawer) carrying the real tilted mesoscope, a FIXED
reactor ring **raised above the body** and held by a **true central column** on
the yaw axis (cap + spokes — no outer columns, no service mast; see §9.3), the
chips hanging hochkant facing inward, a **head-mounted orbiting LED arm**, and a
translucent **swept-envelope cylinder** that makes the collision constraint
visible). Previews: `turntable_mount_preview.png` (3/4) and `turntable_mount_top.png`
(plan, full ring). Companion to the linear `rail_mount_mesoscope.scad`.

**Measured feasibility (from the reduced `main_body_mesoscope.stl` + optics
module, native +Z frame, 2026-11-30):** the Z-only body dropped the XY stage and
side housings, so its widest swept point about the yaw axis is now only
**`model_swept_r0 = 67.78 mm`** (native `max √(x²+z²)`), while the objective tip
reaches slightly **further** out at **`model_front_y = 71.65 mm`** (= sample_z 75
− 3.35 mm working distance). The limiting radius is therefore the **objective
tip**, not a body corner — the reverse of the old full-RMS body. With the stock
working distance `travel_gap = 3.35 mm`:

| pivot_y | R_tip = front_y−pivot_y | swept radius = swept_r0−pivot_y | R_window = R_tip+gap | body-corner clearance |
|---|---|---|---|---|
| **−32** | **103.65** | **99.78** | **107.0** | **+7.22 mm** (phase-4 central-column default) |
| 0  | 71.65 | 67.78 | 75.0 | +7.22 mm |
| 20 | 51.65 | 47.78 | 55.0 | +7.22 mm |

Clearance `corner_clear = R_window − swept_r = travel_gap + (front_y − swept_r0)
= travel_gap + 3.87` is **independent of `pivot_y`** (both R_window and swept
radius shift by −pivot_y), so moving the axis only trades reach vs. ring size,
not clearance. The microscope
is **cantilevered** off the axis → a **counterweight** on the −radial side is
required (massed in, parametric); a larger negative `pivot_y` lengthens the lever,
so the counterweight grows. **Phase 4 (§9.3) adopts `pivot_y = −32`**: a negative
pivot pushes the body *radially outward* so its back face stands ~32 mm off the
axis, opening a central Ø~60 mm shaft for a real floor-to-ring central column.

### 9.3 Ring raised above the body + central column + Z-motor-face stand (2026-11-26)

Decided with the user: the reactor ring must be **lifted above the mesoscope
body** and carried **without outer columns**, so the whole space **below and
radially outside** the chips stays free. Reason: the **illumination (LED)
structure rides on the rotating mesoscope head** and must reach **around to the
OUTER face of each chip from below** for trans-illumination (light outside →
through the 16 mm chip → objective inside). Outer support legs would block that
orbiting LED arm. This supersedes the leg-supported bridge of §3/§6 for the
turntable variant (the straight-rail variant keeps its legged bridge).

**Phase 4 (2026-11-26) — a truly central, plug-and-play holder.** An earlier
draft carried the ring from a **central overhead spider on a single off-centre
service mast** (one station sacrificed), because measured from
`complete_microscope_rms.stl` the body approaches the yaw axis to **r = 2.19 mm**
and fills `r < 15 mm` up to **world z ≈ 143 mm** — leaving no central shaft for a
floor-to-ring post *at `pivot_y = 0`*. The user asked instead for a **central**
holder (plug-and-play) and for the **Z-motor-face stand** to be modelled. Both are
now in the draft:

- **Yaw axis moved behind the body (`pivot_y = −32`).** A negative pivot pushes
  the body radially outward so its **back face stands ~32 mm off the axis**,
  opening a central **Ø~60 mm clear shaft**. This costs a modestly larger ring
  (`R_window = 107 mm` vs. 75 at `pivot_y = 0`) and hence a longer lever / heavier
  counterweight, but corner clearance is unchanged (**+7.22 mm**, see §9.1 table)
  and the ring becomes **symmetric** — every station carries a chip, no service
  sector.
- **Central column (`central_column`).** A real **floor-to-ring post on the yaw
  axis** (`col_r = 22 mm`) rises through that shaft from the base past the ring
  board to `col_top ≈ 308.9 mm`, topped by a **hub cap** (`cap_r = 28`). The
  rotating hub + platform are **annuli** whose bore (`hub_bore_r = col_r + col_gap
  = 28`) runs around the fixed column. Spokes (`ring_hub_cap`) fan from the cap
  out to the **raised ring board** (underside `board_z0 ≈ 290.9 mm`,
  `ring_gap = 14 mm` above the body top `body_top_z ≈ 276.9 mm`).
- **Upright stand + printable Befestigungsebene adapter (`microscope_stand`).** The
  **full-height stand** stands **upright on its foot base** on the platform
  (`hub_top = 40`) and rises to the stand top (`stand_top = hub_top + stand_h =
  131`, `stand_h = 91 mm` = the real upstream `microscope_stand_height`); it
  **houses the electronics drawer** (Pi 5 + AI HAT+ + Sangaboard) — the same stand
  used in the upright build. On the stand top sits a **separate printable
  "Befestigungsebene" adapter** (`turntable_mount_plate_mesoscope.stl`,
  `build_mount_plate.sh`), **re-designed 2026-12-11** as one print of three
  pieces:
  (1) **Aufhängung** — a plate fitted to the Z-motor's **own two mounting screws
  in place of the front (Z) cable tidy**. Frame and outline come straight from
  upstream (`z_cable_tidy_frame(params, z_extra = motor_bracket_h())`,
  `cable_tidy_body(h, curve_both = true)` in `cable_tidies.scad`): it lies on the
  motor tabs / the body's Z cable-housing top under the screw heads, screws at
  `[±17.5, 12]`, with the tidy's motor-can (Ø29) and wire-cover cut-outs. Unlike
  the tidy (1.5 mm under the heads) it is a full **6 mm** thick; the heads sit in a 3 mm counterbore, self-tapping into
  the body's selftap holes (upstream `m4_selftap_hole`). *Update 2026-12-15: M3
  did not hold; now **M4×10**, Ø8.4 counterbore — see §9.6.* Its front edge is cut back to the screw line: the printed body
  has its own wall rising outward of the tab plane from ~r 4.5 around each screw,
  so only the tidy's d = 8 screw bosses may reach past it.
  (2) **Bodenplatte** — a horizontal **bolt flange** (`bracket_t = 8 mm`) that
  bolts to the stand **exactly like a microscope would**: four vertical M3 on the
  stand's own `base_mounting_holes` lug pattern, dropping into the stand's top
  opening and resting on the **mounting-lug tops** (`stand_top − microscope_depth
  = 128`), screws straight down into the stand's **captive nut traps**, cap-head
  counterbores on top.
  (3) **Steg** — the Aufhängung's lower cross-bar (bottom of the U) ends only
  ~2.5 mm above the Bodenplatte with no body material beneath, so it is hulled
  straight down onto it.
  Checked against the STLs: no overlap with the body (only flush contact on the
  cable-housing top, as the tidy), the 28BYJ-48 can (Ø28 × 19) + wire cover, the
  screw heads + 40 mm driver access along the motor axis, or the stand (flush on
  the lug tops). The body hangs on the two motor screws through the 6 mm U-arms;
  if that proves too soft, side ribs from the Steg up under the screw bosses fit.
  The earlier versions are dropped: the tilted wedge coplanar with the ~66° motor
  flange (its r = 6 ears collided with the body wall around the screws) and a
  cradle/Formsitz under the whole body.
  Height cascade unchanged
  (`rest_z = stand_top + bracket_t = 139`, `oa_z = rest_z − model_base_dz ≈
  229.8 mm`). In `exploded_turntable.scad` the stand + drawer are the **real STLs**
  (`microscope_stand_mesoscope.stl`, `electronics_drawer_mesoscope.stl`) and the
  adapter imports as its **own explosion layer**.
- **Chips hang down** from the raised board on hangers to the **optical-axis
  height** (`oa_z ≈ 229.8 mm`) — they must stay at axis height for horizontal
  imaging; only the *support* is overhead. Ports/tubes exit the chip tops.
- **Head-mounted LED arm** (`illumination_arm`, rides with the microscope): a
  **low run under the chips** → an **outer riser** behind the chip → a
  **collimator head facing inward** at the chip's outer face
  (`led_out_r = R_window + reactor_t + 6`). As the head rotates it sweeps the
  sub-chip annulus — the LED "moves around the chips from below", which is why
  the space below + outside must be clear.

**Constraints flagged (massing-level):** the column needs the central Ø~60 shaft
clear — holds at `pivot_y = −32` for the current body (nearest body material ~30 mm
off the axis). With no service mast the **scan arc is now full 360°**; cabling
across the joint still wants a slip ring or a twist-limited service loop (§9.1),
but no station is sacrificed. Column/spoke/hanger/board dimensions are schematic;
a real ring need not be a full solid annulus.

### 9.4 No stand, drawer behind the column, axis behind the camera (2026-12-15)

Decided with the user after measuring the stand + drawer in the turntable frame:
the one-piece upright stand (~170 × 134 mm, drawer inside) sat **across the yaw
axis** and cut through the fixed central column (r 22) over its whole height
(z 40–131); it also reached r 119.5. Three linked changes:

- **No stand on the turntable.** The Befestigungsebene adapter bolts **straight
  onto the rotating platform** (Bodenplatte underside = platform top, z 48) with
  4× M3 into **heat-set inserts** in the platform (now 8 mm thick; *captive nuts since §9.8*). The whole
  head drops 80 mm: `oa_z` 229.8 → **149.8**, ring board 290.9 → **210.9**,
  column top 308.9 → **228.9**. Body/motor stay above the adapter (lowest point
  z ≈ 63–69 vs. Bodenplatte top 56). The upright stand stays only for the
  upright build.
- **Electronics drawer behind the column** in its own printable housing
  (`turntable_drawer_housing_mesoscope.scad`, `build_carousel.sh drawer_housing`):
  the unchanged drawer is an L (floor + port wall + front panel); the housing adds
  floor, far wall, back wall and roof, slides the drawer out tangentially (+X),
  ports facing outward, and also locks the drawer's lug. On the −radial side it
  **replaces the counterweight** (`cw_enable = false`). 4× M3 into platform inserts (*captive nuts since §9.8*).
  Plan a 300–500 mm HQ camera ribbon from the camera around the column.
- **Yaw axis behind the camera: `pivot_y = −32 → −75`.** The full-system check
  found the **optics module** reaching 22.3 mm and the **HQ camera** (+ ribbon,
  estimated ~29 mm behind the C-mount seat) reaching ~46 mm behind the body's back
  face — at `pivot_y = −32` both sat **in the column** (the earlier pivot was sized
  on the body alone; the translucent massing hid it). At −75 the camera envelope
  keeps **6.7 mm** to the column. Consequences: `R_window` 107 → **150**, ring
  **Ø348** (board r 146–174), base plate **Ø372** (fits a 400 mm bed), platform
  **r 138**; corner clearance unchanged (+7.22 mm). The massing scene now draws a
  camera envelope (`cam_face_z`, `cam_depth`, `cam_box`).

Also on 2026-12-15: the **ring hub cap** slides over the plain **column top**
(socket r = col_r + 0.3, 18 mm engagement, 3 set screws) — the earlier spigot
sat above the cap and was fully eaten by the cable channel (8.9 cm³ overlap);
and the body's **objective ring** (`internal_xy_structure`) is cut back to its
back segment (`objective_wall_anchor`), the only part the Z flexures and casing
anchor to.

Checked on the STLs (`turntable_mount_mesoscope.scad` cascade): adapter and
housing flush on the platform, no body/optics overlap with the adapter, drawer
free in the housing, column free in the ring cap, rotating parts ≤ r 140 at chip
height vs. chips from r 150, housing top z 114.5 below the chips (z 129.8–169.8).

### 9.5 Turntable drive — orbiting GT2 belt, 28BYJ-48 (2026-12-15)

`turntable_drive_mesoscope.scad` (`build_carousel.sh drive`). A **fixed GT2
ring (250 T, Ø159)** stands on the base around the hub (riser outside the hub's
thrust disc, 6× M3 from below into heat-set inserts, *captive nuts since §9.8*). A **28BYJ-48 hangs under
the rotating platform** at r ≈ 132 in a bracket (radial slots = belt tension,
can rises into a platform pocket) with a **printed 16 T pinion** on its D-shaft;
a **closed GT2 6 mm loop (572 mm)** runs from the pinion around the fixed ring,
so the motor walks round the ring and carries the platform. Everything electrical
rotates with the head (Pi, Sangaboard, camera, drive motor, home sensor) — only
**power** crosses the joint (twist-limited service loop, 6 stations = 300°, no
slip ring). The motor runs on the Sangaboard's free channel, so OpenFlexure sees
the rotation as a stage axis. **Homing:** 6×3 mm magnet in the ring's top lip,
A3144 hall sensor in a holder under the platform (at carousel 0).

Torque estimate: rotating mass ~1.0–1.2 kg; plain-bearing friction (hub thrust
disc r 22–70 PLA/PLA + radial column load from the cantilever) ~0.45 N·m dry
(μ 0.5, pessimistic), ~0.13 N·m greased. 28BYJ-48 pull-in ~34 mN·m × 15.6 =
**~0.53 N·m**. Resolution 32 000 steps/rev (0.011°, ~0.03 mm at the chip),
~10 s per 60° station; approach every station from the same side to take up the
gearbox backlash (~1° / 15.6). Fallback: NEMA17 + TMC2209 on the same bracket.

### 9.6 Adapter tested, printed in one piece with the platform (2026-12-15)

The adapter test print fits the body; only the screws had to be **M4** (as the
upstream `m4_selftap_hole` intends — M3 does not hold). The Aufhängung now has
Ø4.4 holes and a Ø8.4 × 3 mm counterbore (**M4×10**); the counterbore is wider
than the Ø8 screw boss, so past the screw line it just takes the boss top off and
the head bears on the full ring below. *Superseded the same day by §9.7: M3×12 into captive nuts.*

Since the fit is confirmed, the adapter is **printed as part of the rotating
platform**: its Bodenplatte merges into the platform top, the 4 M3 inserts and
screws go, and the optical-axis height is fixed by one part. The adapter needs
the upstream libs, so the printable platform comes from
`turntable_platform_integrated_mesoscope.scad` (carousel `platform_disc()` +
`turntable_mount_plate(integrated = true)`), built by
`build_mount_plate.sh platform` (`build_carousel.sh platform` delegates; the bare
disc is `build_carousel.sh platform_disc`). Re-importing an exported adapter
STL/OFF into the standalone carousel fails in CGAL ("mesh not closed"), hence the
direct module call. The separate adapter remains (`build_mount_plate.sh adapter`)
for bench use. Print the platform flat: the Aufhängung rises vertically (z 48–89). The integrated variant has **no Bodenplatte** at all — the web hulls the Aufhängung's cross-bar straight down into the platform top (the 8 mm flange only mattered as a bolt flange).

### 9.7 Z motor lugs with captive M3 nuts (2026-12-15)

The hq_camera branch our libs come from mounts the 28BYJ-48 with **M4 self-tapping**
screws into plain lugs (`m4_selftap_hole`) — that is why the M3 test failed and M4
"worked" in §9.6. Current OpenFlexure **master** (2026-12-14) instead has an **M3
nut trap with a side entry slot** in each motor lug (nut 9 mm below the lug top,
r 5 lugs, chamfered slot exit). The user's reference `main_body.stl` (master) has
them; ours did not. Ported into `main_body_structure_mesoscope.scad`
(`mesoscope_motor_lug_cylinders`, `mesoscope_motor_nut_traps`, slot clipped to
r 8 because it is cut from the whole body); cross-sections match the reference.
Also restored: the Z cable-housing pockets (`z_cable_housing_cutout`). The
Aufhängung goes back to **M3** (Ø3.4, Ø6.4 × 3 counterbore): **M3×12 + nut**,
shared by motor tab and adapter.

### 9.8 Captive M3 nuts instead of heat-set inserts (2026-12-16)

Decided with the user: the build keeps **one fastening technique**, the one
OpenFlexure itself uses: M3 screws into **captive nuts in printed hex pockets**.
No heat-set inserts, so no soldering iron. Nuts can be taken out again, and a
nut pocket only holds less than an insert, which is enough here (nothing is
screwed often or loaded hard). Pockets: M3 nut AF 5.5 + 0.3 (hex circumradius
5.8/√3), 2.7 high.

| Joint | Pocket | Screw |
|---|---|---|
| Drawer housing → platform (4) | hex from the platform **underside**, 3.4 deep (the screw pulls the nut up) | M3×10 |
| Drive ring → base (6) | hex from the **top** of the ring's foot flange (`foot_t` 4 → 5, nut z 1.6–4.0) | M3×12 countersunk from below |
| Hall holder → platform (1) | **side-entry** hex slot, opening to the outer face | M3×12 |
| Lift motor bracket → platform (4) | **side-entry** hex slots in the flanges, opening ±Y (nut z 34–36.7) | M3×12 |

The drive motor bracket already used loose nuts under its slotted flange, and the
28BYJ tabs still self-tap M3 into the plates (as upstream).

### 9.9 Head lift (Hubschlitten) — the vertical scan axis (2026-12-15/16)

Replaces the deferred lift stage of §7.1a for the turntable. One frame at the
chip is only ~1 mm tall and the culture window is Ø5 mm, so the head must move
**±4 mm vertically** (world Z); horizontal tiling is the turntable rotation.

- **Carriage** (`turntable_mount_plate_mesoscope.scad`, part `carriage`,
  `build_mount_plate.sh carriage` — needs the upstream libs): the Aufhängung on
  the Z-motor screws + a cross-beam (z 53–61 at mid travel) + two **LM8UU**
  housings (Ø15.2 press fit, 8×15×24) + a tongue with a captive **M5 nut**.
  The whole head (body, optics, camera, condenser, ~0.4–0.5 kg) rides on it.
  With the lift, the adapter is **no longer printed into the platform**.
- **Guides:** two hardened **Ø8 h6 shafts**, ≥56 mm, at (±52, 116), pressed
  into Ø7.9 sockets in bosses on the platform (z 40–96).
- **Drive:** a third **28BYJ-48** on the Sangaboard's free channel, hung under
  the platform **shaft up** at (48, 100) in its own bracket
  (`turntable_lift_mesoscope.scad`, `build_carousel.sh lift`; 4× M3×12 into
  captive nuts, §9.8), a **5→5 mm flexible coupler** (Ø19×25, through a Ø22
  platform hole) and an **M5 threaded rod** (~45 mm) into the carriage nut.
  The screw sits beside the body (x > 44), not in the middle, because the Z
  motor can occupies the centre and moves with the head.
- **Numbers:** M5 pitch 0.8 mm → 0.2 µm per half-step, ~0.2 mm/s, ~50–80 N push;
  self-locking, and gravity preloads the nut (no anti-backlash spring). At mid
  travel the optical axis stays at `oa_z` = 149.78 (cascade unchanged).
- **Why not T8:** its flange nut (Ø22) does not fit beside the body and lead 8
  is not self-locking — the head would sink when the motor is unpowered.
- **Checked on the STLs** at dz −4/−2/0/+2/+4: carriage free of platform,
  bosses, rods and screw; body, illumination and Z motor free of the lift parts;
  the carriage only touches the motor lugs (its contact face).

Open: homing (software stall against the end vs. hall sensor / microswitch).

### 9.2 Microscope↔carrier interface relocated to the Z-motor face (M3)

In the tilted pose the microscope rests on its **Z-motor face**, so the
stand/carrier must bolt to **that** face, not to the four XY-side base lugs. The
only pre-existing M3 features there are the **two Z-motor mounting screws**
(`motor_screw_pos`, **35 mm** separation) — too narrow a base for the transverse
gravity moment, and already occupied by the stepper.

**Implemented** (`hardware/body/openscad/main_body_structure_mesoscope.scad`,
`build_body.sh mesoscope`): two **outboard M3 captive-nut ears**, one beyond each
motor screw, widening the bolt base to **60 mm** (`mount_ear_x = 30`). Each ear is
`hull()`ed onto the existing motor-lug boss so it **cannot float** (the defect
that reverted the first motor-nut attempt, `5d4f0b1`); it shares the lug's
z-band and the motor-screw-face plane, so a flat carrier bracket seats **coplanar
with the stepper flange** and its screws run parallel to the motor screws. Same
captive-M3 pocket + Ø3.45 clearance as the proven motor-screw traps. Placement
frame is identical to `z_motor_cover_nut_traps` (the `motor_lugs` chain), so the
ears are registered to the real motor-screw geometry. Verified: single connected
manifold (CGAL Volumes: 2), ears outboard with open nut traps, clear of the
28BYJ-48 can and the cable housings.

This interface is **kinematics-agnostic** — the same 60 mm M3 pattern carries the
microscope whether the carrier is the linear carriage (§4) or the turntable hub
(§9.1).

### Handoff addition (2026-11-24, extended 2026-11-26)
- [x] Motor-face M3 mount ears (`z_motor_face_mount_ears_*`), 60 mm base — done.
- [x] Turntable massing draft: `turntable_mount_mesoscope.scad` — central hub,
      rotating platform, swept-envelope collision check, counterweight.
- [x] **Ring raised above the body, head-mounted orbiting LED arm** (§9.3).
- [x] **Phase 4 — central plug-and-play holder + Z-motor-face stand** (§9.3):
      yaw axis moved behind the body (`pivot_y = −32`) to open a central shaft;
      a real floor-to-ring **central column** (`central_column` + `ring_hub_cap`
      cap/spokes) replaces the off-centre service mast; a full-height **upright
      `microscope_stand`** **houses the electronics drawer** (Pi 5 + AI HAT+ +
      Sangaboard), raising the microscope ~77 mm (`rest_z` 62 → 139 via
      `stand_h = 91` + `bracket_t = 8`, `oa_z` → 229.8). Ring now **symmetric** (no
      service sector). Exploded scene imports the **real stand + drawer STLs** +
      build path updated (`exploded_turntable.scad`, `build_exploded.sh turntable`).
- [x] **Mounting revised (2026-11-27) — separate printable Befestigungsebene
      adapter with Z-motor Aussparung** (§9.3): the body keeps its tilted pose; a
      new printable part (`turntable_mount_plate_mesoscope.scad`,
      `build_mount_plate.sh` → `turntable_mount_plate_mesoscope.stl`) carries the
      body on a §9.2-coplanar tilted face and passes the protruding 28BYJ-48
      Z-motor through a central Aussparung into the open stand shell. Single-sourced
      from the body's own §9.2 mount modules (co-registers by construction).
- [x] **Adapter re-designed (2026-12-11)** (§9.3): Aufhängung in place of the front
      cable tidy (upstream `z_cable_tidy_frame` + `cable_tidy_body`, on the Z-motor's
      own screws) + horizontal Bodenplatte on the stand (4× M3) + short Steg;
      collision-checked against body, motor and stand STLs.
- [x] Print + test-fit the adapter (2026-12-15): fits; **M3 does not hold** in the
      body's `m4_selftap_hole` → M4 (§9.6), then M3 into captive nuts (§9.7).
- [x] Adapter integrated into the turntable platform (§9.6).
- [x] **No stand, drawer housing behind the column, `pivot_y = −75`** (§9.4, 2026-12-15).
- [ ] **Focus depth (test first, 2026-12-15):** the design focuses on the chip
      WINDOW face (sample plane = R_window 150); the samples sit at the chip
      CENTRE, 8 mm deeper. Reaching it needs the window ~8/n closer (n 1.33–1.52
      → 5.3–6.0 mm), i.e. a working distance > ~5.5–6 mm; the 10×/0.30 (≈5–5.6 mm,
      unverified) is at/over the limit and corrected for 0.17 mm glass. If the test
      fails: thin window in front of the sample chamber, or a long-WD objective
      (4×/0.10, 10× LWD) + ring moved in by depth/n.
- [ ] Measure the real HQ camera depth behind the C-mount seat (column clearance
      assumes ~29 mm; deeper → move `pivot_y` further back).
- [ ] Confirm the **real CoG** in the tilted pose (the drawer housing behind the
      column is the counterweight; lever grows at `pivot_y = −75`).
- [x] Rotary drive (§9.5): orbiting GT2 belt, 28BYJ-48, fixed 250 T ring + 16 T pinion.
- [ ] Print + test the drive: belt tension, torque reserve (grease the thrust face), hall homing.
- [x] Head lift (§9.9): carriage on 2× Ø8 shafts + LM8UU, 28BYJ-48 + M5 lead screw.
- [ ] Print + test the lift: LM8UU press fit, straightness over ±4 mm, step size, homing choice.
- [ ] Cabling across the rotating joint: slip ring vs. twist-limited service loop
      with return-to-home (bore `hub_bore_r = 28` around the fixed column). Scan
      arc is now full 360° (no station sacrificed).
- [ ] Confirm angular pitch / `n_reactors` against the real chip + tube spacing
      (all 6 stations now usable).
- [ ] Verify the LED arm clears neighbouring chips/hangers over the full scan arc
      and size the real collimator/fibre tip (ModLight, §6.2) on the head.
