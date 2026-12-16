# Mesoscope — IDANA

**IDANA** is the mesoscope model built in this project: an automated cell-imaging
microscope (Raspberry Pi 5 + Hailo-8 NPU + HQ Camera, OpenFlexure stack).
*Formerly "CELLAIR".*

## Roadmap

### Phase 1: Infrastructure & Base Setup
- [x] **Hardware Setup (Raspberry Pi 5)**
    - [x] Install Raspberry Pi OS (Trixie, Python 3.13)
    - [x] Configure AI HAT (26 TOPS) drivers and dependencies
    - [x] Configure Pi HQ Camera (IMX477) integration
    - [ ] Configure RTC Module (DS3231) -- hardware not yet connected
- [x] **Ansible Configuration**
    - [x] Create Ansible Playbook/Role for base system setup
    - [x] Create Ansible Role for AI HAT & Camera (`rpicam-apps`, `hailo-all`, `python3-picamera2`)
    - [x] Create Ansible Role for OpenFlexure dependencies

### Phase 2: Application Layer (OpenFlexure Porting)
- [x] Port OpenFlexure Server (v3, 3.0.0-alpha4) to RPi5/Trixie (Python 3.13)
    - [x] Switch from legacy `master` branch (Python 3.7/Flask) to `v3` branch (Python >= 3.11/FastAPI)
    - [x] Resolve build dependencies (`libcap-dev`, `rpicam-apps` replacing `libcamera-apps`)
    - [x] Deploy configuration (`ofm_config.json`) with HQ Camera and DummyStage
    - [x] Download and integrate web app frontend from GitLab CI artifacts
    - [x] Verify server starts, web UI accessible on port 5000
- [x] Fix Pi 5 pisp ISP compatibility (vc4 tuning files incompatible with Pi 5 ISP)
- [x] Fix pipewire camera device conflict (pipewire holds /dev/media* preventing picamera2 access)
- [x] Fix systemd SupplementaryGroups for camera access (video, render)
- [x] Fix DKMS kernel module build ordering (reboot between apt upgrade and modprobe)
- [x] Fix camera black frame issue (manual exposure via API: 20 ms / gain 1.5 / colour gains 1.4,2.3)
- [ ] Create software list for OpenFlexure Suite
- [ ] Validate Autofocus with motorised stage

### Phase 3: HQ Camera (IMX477) Integration
> **Note:** The primary microscope camera is the Pi HQ Camera (IMX477, C-mount).
> OpenFlexure v3 supports the IMX477 natively via picamera2. A custom optics module
> with a 125-150mm tube lens is required to properly fill the larger IMX477 sensor
> (see `hardware/optics/OPTICS_MODULE.md`).

- [x] Deploy OpenFlexure with HQ Camera (IMX477) configuration
- [x] Test live preview via OpenFlexure web UI
- [x] Verify Hailo-8 NPU inference (see test results below)
- [x] Design and 3D-print custom optics module for IMX477 + 125-150mm tube lens (STLs generated)
- [ ] Assemble optics module with tube lens and IMX477
- [ ] Validate autofocus with motorised stage

### Phase 4: Integration Testing
- [x] **Hardware Verification**
    - [x] Hailo-8 AI Processor detected on PCIe (`lspci`)
    - [x] Pi HQ Camera (IMX477) detected: 4056x3040 @10fps / 2028x1520 @30fps
    - [x] I2C buses operational (bus 1, 6, 10, 13, 14)
    - [x] Hostname, timezone, NTP synchronization confirmed
- [x] **OpenFlexure Server**
    - [x] Server starts and responds on HTTP (port 5000)
    - [x] Web UI accessible
    - [x] HQ Camera (IMX477) initialised and streaming
    - [x] Fix camera black frame issue (manual exposure via API: 20 ms / gain 1.5 / colour gains 1.4,2.3)
    - [ ] Test stage control via sangaboard (if connected)
    - [ ] Verify smart scan and autofocus functionality
- [x] **AI Inference (Hailo-8 NPU)**
    - [x] Hailo-8 NPU firmware verified: v4.23.0, Hailo-8 architecture
    - [x] DKMS driver build automated in Ansible (`hailo_pci` kernel module)
    - [x] Hailo-8 NPU inference verified (YOLOv8s Pose, 91.5 inf/s, 10.9ms latency)
    - [x] Benchmark complete (see Inference Test Results section)
- [x] **System Stability (post-reboot verification 2026-03-04)**
    - [x] RTC (DS3231) keeps time across reboots (`hwclock -r` confirmed)
    - [x] Hailo PCIe driver loads automatically on boot (`hailo_pci` module, `/dev/hailo0`)
    - [x] OpenFlexure service starts on boot, camera streaming active
    - [x] HQ Camera (IMX477) detected after reboot
    - [x] Resource usage under load (see below)

#### Resource Profile (idle with camera streaming)
| Resource | Value |
|----------|-------|
| CPU | 4 cores, load avg 0.71 (OpenFlexure ~63% of one core) |
| RAM | 762 MB used / 15 GB total (5% utilisation) |
| Temperature | 48.3C |
| Disk | 11 GB used / 117 GB total (10%) |
| Swap | 0 B used |

### Phase 5: Mesoscope Build (tilted Z-only OpenFlexure on a turntable)

> **Optics design:** See [`hardware/optics/OPTICS_MODULE.md`](hardware/optics/OPTICS_MODULE.md)
> for the full optical calculation — tube lens selection, sensor-to-lens distance,
> C-mount offset, and printed module dimensions for the IMX477 + ≤10x objective.
>
> **Mechanics:** See [`docs/RAIL_MOUNT_CONCEPT.md`](docs/RAIL_MOUNT_CONCEPT.md) §9 — the
> microscope is tilted 90° (optical axis horizontal) and rotates on a central turntable
> (Drehteller) from chip to chip; the chips hang from a fixed ring above it.

- [ ] **Hardware Procurement**
    - [x] Pi HQ Camera (IMX477, C-mount)
    - [x] Objective: ZEISS Plan-Neofluar 10×/0.30 (160 mm finite conjugate)
    - [x] Tube lens 125 mm + 150 mm achromatic doublet (12.7 mm dia) — acquired 2026-06-20
    - [x] 3× 28BYJ-48 stepper motors + ULN2003 boards (1 used for Z focus)
    - [x] TMC2209 stepstick (bought for the rail axis; turntable drive still open)
    - [ ] Arduino Nano (DIY Sangaboard) for the Z motor
    - [ ] Turntable drive parts: closed GT2 6 mm belt 572 mm, 6×3 mm magnet, A3144 hall sensor (motor: spare 28BYJ-48)
    - [x] 2× LM8UU linear bearings (8×15×24) for the head lift
    - [ ] Head lift parts: 2× Ø8 h6 hardened shaft ≥56 mm, M5 threaded rod ~45 mm + M5 nut, flexible coupler 5×5 mm (Ø19×25) (motor: third 28BYJ-48)
- [ ] **3D Printing**
    - [x] Verify objective type (160 mm finite conjugate) and parfocal distance (see OPTICS_MODULE.md)
    - [x] Clone OpenFlexure repo (`hq_camera` branch) and set `CAMERA = "picamera_hq"` + tube lens params
    - [x] Generate custom optics module STLs with OpenSCAD (125mm and 150mm variants)
    - [x] Print optics module (`optics_hq_125_rms_threaded`, PETG) and electronics drawer
    - [x] Z-only main body (XY stage, enclosure and objective ring removed) — STL generated
    - [x] Befestigungsebene adapter (platform ↔ Z-motor screws) — test print fits; M3 into captive nuts in the body's motor lugs (2026-12-15). Since the head lift it rides on the lift carriage (`turntable_lift_carriage_mesoscope`)
    - [x] Turntable carousel parts (base, hub, platform, column, ring, drawer housing) — STLs generated (2026-12-15: no stand, axis behind the camera)
    - [ ] Print + test-fit body, drawer housing, platform, lift carriage + bracket
    - [ ] Print carousel parts
    - [ ] Assemble optics module with tube lens and IMX477
- [ ] **Assembly & Calibration**
    - [ ] Assemble the turntable head (platform → adapter + drawer housing → body + optics + condenser)
    - [ ] Measure the real HQ camera depth (column clearance assumes ~29 mm behind the C-mount)
    - [ ] Confirm the centre of gravity in the tilted pose (drawer housing behind the column is the counterweight)
    - [ ] Integrate with Ansible-deployed software stack
    - [ ] Calibrate flat-field correction and lens shading
    - [ ] Test Z focus + turntable stepping via OpenFlexure web UI

### Exploded views

Rendered from [`hardware/assembly/`](hardware/assembly/README.md) (`build_exploded.sh turntable`).

| Mesoscope instrument — exploded | Mesoscope instrument — assembled |
|:---:|:---:|
| ![Mesoscope exploded](hardware/assembly/figures/exploded_mesoscope.png) | ![Mesoscope assembled](hardware/assembly/figures/exploded_mesoscope_assembled.png) |
| Electronics-drawer housing (sits behind the central column) → Befestigungsebene adapter → body tilted 90° with optics module + HQ camera → stock condenser | |

| Turntable (Drehteller) — exploded | Turntable — assembled |
|:---:|:---:|
| ![Turntable exploded](hardware/assembly/figures/exploded_turntable.png) | ![Turntable assembled](hardware/assembly/figures/exploded_turntable_assembled.png) |
| Base → hub → rotating platform → mesoscope → central column with ring and 6 chips hanging inward | |

| Electronics drawer |
|:---:|
| ![Electronics drawer](hardware/assembly/figures/exploded_drawer.png) |
| Drawer → Raspberry Pi 5 → AI HAT+ (Hailo-8) → Sangaboard |

## Bill of Materials

State 2026-12-14. Prices are estimates; the itemised cost breakdown (with invoice TODOs and
the comparison against OpenFlexure reference builds) lives in
[`docs/BOM_COSTS.md`](docs/BOM_COSTS.md). STLs are in `hardware/stl/models/`.

### Computing & AI
| Component | Description | Est. Price | Status |
|-----------|-------------|-----------|--------|
| Raspberry Pi 5 (8GB) | Main computing unit | ~80 EUR | Installed |
| AI HAT+ (Hailo-8, 26 TOPS) | PCIe NPU for on-device inference (segmentation) | ~70 EUR | Installed |
| DS3231 RTC Module | Battery-backed real-time clock | ~5 EUR | Installed |
| GPIO Stacking Header | Pass-through for RTC under AI HAT | ~3 EUR | Installed |
| MicroSD Card (128GB) | OS and software storage | ~10 EUR | Installed |
| USB-C Power Supply (27W) | Official RPi5 PSU | ~15 EUR | Installed |

### Optics & Microscopy
| Component | Description | Est. Price | Status |
|-----------|-------------|-----------|--------|
| Pi HQ Camera (IMX477) | C-mount, 12.3 MP sensor — **primary microscopy camera** | ~35 EUR | Installed |
| ZEISS Plan-Neofluar 10×/0.30 | RMS objective, 160 mm finite conjugate (owned; ~150–350 EUR used) | 0 EUR | Installed |
| Tube lens f = 125 mm | Achromatic doublet, Ø12.7 mm (Taulab) | ~25 EUR | Installed |
| Tube lens f = 150 mm | Achromatic doublet, Ø12.7 mm (Taulab) | ~25 EUR | Spare |
| Condenser lens Ø13 mm f = 5 mm + LED | Stock OpenFlexure trans-illumination | ~3 EUR | Pending |
| 20x RMS Plan Achromat (0.40 NA) | Cell tracking, movement patterns (~0.7 µm resolution) | ~25-80 EUR | Optional |
| 40x RMS Plan Achromat (0.65 NA) | Subcellular detail, calcification | ~25-80 EUR | Optional |

### Motion & Drive
| Component | Description | Est. Price | Status |
|-----------|-------------|-----------|--------|
| 28BYJ-48 Stepper Motor | 5V geared stepper — **Z focus** (2 spare from the old XYZ plan) | ~2 EUR | On hand (3×) |
| ULN2003 Driver Board | Unipolar stepper driver (bundled with the motors) | ~1 EUR | On hand (3×) |
| Arduino Nano (ATmega328p) | Sangaboard-compatible controller (DIY, same firmware) | ~5 EUR | Pending |
| Jumper wires + USB cable (Mini-B) | Nano ↔ ULN2003, Pi 5 ↔ Nano | ~6 EUR | Pending |
| TMC2209 stepstick | Bought for the rail axis; fallback driver if the turntable needs a NEMA17 | ~4 EUR | On hand |
| Turntable drive | Spare 28BYJ-48 on the free Sangaboard channel, orbiting GT2 belt (fixed 250 T ring, 16 T pinion, 15.6:1) | — | Designed (STL) |
| GT2 closed belt 6 mm, 572 mm | Turntable drive belt | ~5 EUR | Pending |
| A3144 hall sensor + 6×3 mm magnet | Turntable homing | ~2 EUR | Pending |

> The XY flexure stage is gone (Z-only body), so only one motor channel is used for the
> microscope itself. The turntable bearing is a **printed plain bearing** (hub runs on the
> central column), so no slewing ring or Lazy-Susan is bought.

### 3D Printed Parts
| Component (STL) | Description | Est. Price | Status |
|-----------|-------------|-----------|--------|
| `main_body_mesoscope` | Z-only body: Z motor + objective + condenser mounts, no XY stage/enclosure | ~1.6 EUR | STL, test print pending |
| `optics_hq_125_rms_threaded` | Optics module: HQ Camera + 125 mm tube lens + RMS objective | ~0.5 EUR | Printed (PETG) |
| `optics_hq_150_rms_threaded` | Same for the 150 mm tube lens | ~0.5 EUR | STL (alternative) |
| `turntable_drawer_housing_mesoscope` | Housing for the electronics drawer, behind the central column (replaces the stand on the turntable) | — | STL |
| `electronics_drawer_mesoscope` | Drawer for Pi 5 + AI HAT+ + Sangaboard | ~0.7 EUR | Printed |
| `turntable_mount_plate_mesoscope` | Befestigungsebene adapter (Aufhängung on the Z-motor screws); on the turntable it is part of the **lift carriage** — the separate part is for bench use | — | Test print fits |
| `condenser`, `condenser_lid` | Stock OpenFlexure condenser in the body's illumination dovetail | — | STL |
| `gear_rad1`, `gear_rad2` | Z-motor gear pair | — | STL |
| `turntable_{base,hub,platform,column,ring}_mesoscope` | Carousel: base, rotating hub + platform, central column, raised reactor ring | — | STL |
| `turntable_drive_{ring,bracket,pulley,hall}_mesoscope` | Drive: fixed GT2 ring, 28BYJ-48 bracket, printed 16 T pinion, hall-sensor holder | — | STL |
| `turntable_lift_carriage_mesoscope` | Head lift carriage: Aufhängung + beam + 2 LM8UU housings + captive M5 nut | — | STL |
| `turntable_lift_bracket_mesoscope` | Head lift: 28BYJ-48 bracket under the platform (shaft up) | — | STL |

### Fasteners & Consumables
| Component | Description | Est. Price | Status |
|-----------|-------------|-----------|--------|
| 2× M3×12 + 2× M3 nut | Z motor + Aufhängung → body (captive nuts in the motor lugs, as current OpenFlexure master) | — | Pending |
| 15× M3 nut + M3 screws | Captive nuts in printed hex pockets — **no heat-set inserts** (OpenFlexure style): drawer housing → platform 4× M3×10, drive ring → base 6× M3×12 countersunk, hall holder 1× M3×12, lift motor bracket 4× M3×12 | ~2 EUR | Pending |
| 2× Ø8 h6 shaft ≥56 mm, 2× LM8UU, M5 rod ~45 mm + M5 nut, coupler 5×5 mm | Head lift guides + lead screw | ~15 EUR | Pending |
| M3×25 hex + brass nut + Viton O-ring | Z actuator (OpenFlexure standard; O-ring from Simply Bearings) | ~3 EUR | Pending |
| M4 bolts + M3 set screws | Carousel bolt circles and radial locks | ~5 EUR | Pending |

> **Estimated total (microscope as built, objective owned):** ≈ 306 EUR — breakdown in
> [`docs/BOM_COSTS.md`](docs/BOM_COSTS.md). Its §B still prices the superseded linear rail;
> the turntable costs follow once the drive is chosen.

### Phase 6: Research & Experimentation
- [ ] **Incubator Setup (37C)**
    - [ ] Design separation of computing unit (outside) and camera (inside)
    - [ ] Inverted geometry: objective below, sample on top (OpenFlexure default)
- [ ] **Experiments**
    - [ ] Acquire PFA-fixed chip preparations
    - [ ] Analyze significant movement pattern changes in cells during calcification
    - [ ] Investigate influence of pressure changes on calcification [in progress]
    - [ ] Test series: Test different medium flow rates [in progress]

## System Architecture

```
                              MESOSCOPE SYSTEM
═══════════════════════════════════════════════════════════════════════════════

                    ┌─────────────────────────────────────┐
                    │         Raspberry Pi 5 (8GB)        │
                    │   ┌─────────────┐  ┌─────────────┐  │
                    │   │  OFM Server │  │ AI HAT+     │  │
                    │   │   (FastAPI) │  │ Hailo-8     │  │
                    │   └─────────────┘  │ 26 TOPS     │  │
                    │                    └─────────────┘  │
                    └──────────────┬──────────────────────┘
                                   │ CSI
                    ┌──────────────▼──────────────────────┐
                    │      HQ Camera (IMX477, 12MP)       │
                    │      C-Mount │ 125mm Achromat       │
                    │      ZEISS 10x/0.30 Objektiv        │
                    └──────────────┬──────────────────────┘
                                   │
                    ┌──────────────▼──────────────────────┐
                    │ OpenFlexure Body (Z-only), 90°      │
                    │ 1× 28BYJ-48 Z-Fokus (Sangaboard)    │
                    │ optische Achse horizontal           │
                    └──────────────┬──────────────────────┘
                                   │  Adapter direkt auf dem Drehteller, Schublade hinter der Säule
                                   ▼
          Drehteller (Yaw-Achse, zentrale Säule) — Kopf rotiert von Station zu Station
                                   │
             ┌─────────────────────┼─────────────────────┐
             ▼                     ▼                     ▼
      ┌─────────────┐       ┌─────────────┐       ┌─────────────┐
      │ {Bioreaktor}│       │ {Bioreaktor}│       │ {Bioreaktor}│
      │  hFOB 1.19  │       │  hFOB 1.19  │       │   hMEC 1    │
      │  + hMEC 1   │       │  + hMEC 1   │       │ (Kontrolle) │
      └─────────────┘       └─────────────┘       └─────────────┘
            #1                    #2          …          #6
       Chips hängen am festen Ring über dem Mikroskop, nach innen gewandt
```

Das Mikroskop dreht sich auf dem Drehteller automatisch von Bioreaktor zu Bioreaktor,
nimmt Bilder auf, und der Hailo-8 läuft on-device Inferenz (Zellzählung,
Konfluenz, Segmentierung) — ohne externe Recheninfrastruktur. Die Reaktoren stehen
still; nur das Mikroskop bewegt sich.

> **Mechanik:** Karussell-Konzept (Drehteller, zentrale Säule, angehobener Reaktorring,
> Adapter am Z-Motor) in [`docs/RAIL_MOUNT_CONCEPT.md`](docs/RAIL_MOUNT_CONCEPT.md) §9;
> die ursprüngliche Linearschiene (§1–§8) ist dadurch abgelöst. Explosionsansichten
> siehe [Phase 5](#exploded-views).

### HQ Camera (IMX477) -- Microscopy

The Pi HQ Camera with C-mount and RMS objectives provides cell-level resolution:

| Objective | Resolution | Use Case |
|-----------|-----------|----------|
| 10x / 0.30 NA (ZEISS Plan-Neofluar, installed) | ~1.1 µm | Overview, colony counting |
| 20x / 0.40 NA | ~0.7 µm | Cell tracking, movement patterns |
| 40x / 0.65 NA | ~0.4 µm | Subcellular detail, calcification |

The custom 125-150mm tube lens (vs. standard 50mm) fills the larger IMX477 sensor
(7.86×5.89 mm vs. 3.68×2.76 mm for Pi Camera v2), achieving ~85-95% sensor utilization.
See [`hardware/optics/OPTICS_MODULE.md`](hardware/optics/OPTICS_MODULE.md) for details.

### Hailo-8 NPU -- Inference

The Hailo-8 AI HAT runs compiled HEF models for real-time cell segmentation at the microscope:

- **Cell segmentation** (osteoblast, epithelial, calcium classes): YOLO instance
  segmentation, fine-tuned and compiled to HEF. Candidates with official Hailo-8 HEFs in the
  Hailo Model Zoo (COCO mask mAP float/HW, FPS batch 1 on Hailo-8):

  | Model | mAP | FPS | Note |
  |-------|-----|-----|------|
  | `yolov8s_seg` | 36.6 / 36.4 | 107 | baseline, used by Hailo-apps (post-processing ready) |
  | `yolov11s_seg` | 37.7 / 37.1 | 91 | slightly more accurate, same Ultralytics training pipeline |
  | `yolo26s_seg` | 39.5 / 36.3 | 65 | newest; larger quantisation loss, Ultralytics' own Hailo export does not cover it yet |

  Plan: train v8s-seg and 11s-seg on the same CVAT data, compare after HEF quantisation,
  and keep Cellpose/StarDist as an off-NPU accuracy reference (see `docs/THESIS_ROADMAP.md`).
- **ByteTrack**: Cell tracking for migration velocity and calcium proximity analysis
- **Throughput**: 91.5 inf/s at 10.9ms latency (YOLOv8s Pose benchmark)

## Post-Deployment Verification

Run the following after a fresh boot to verify all subsystems:

```bash
# System basics
hostname && timedatectl

# RTC
sudo hwclock -r

# I2C - RTC at 0x68
sudo i2cdetect -y 1

# Hailo NPU
lsmod | grep hailo
ls /dev/hailo*
hailortcli fw-control identify

# Camera (HQ Camera IMX477)
rpicam-hello --list-cameras

# OpenFlexure
sudo systemctl status openflexure

# HTTP
curl -s http://localhost:5000/ | head -5
```

### Expected Results
| Check | Expected |
|-------|----------|
| Hostname | `mesoscope` |
| Timezone | `Europe/Berlin`, NTP synced |
| RTC | Current time, matches system clock |
| I2C bus 1 | `UU` at address `0x68` (DS3231) |
| Hailo module | `hailo_pci` loaded, `/dev/hailo0` present |
| Hailo firmware | v4.23.0, Hailo-8 architecture |
| Camera | `imx477` detected, 4056x3040 / 2028x1520 |
| OpenFlexure | `active (running)`, enabled on boot |
| HTTP | HTML response on port 5000 |

## Deployment

### Prerequisites (Client Side)
- **Ansible** (>= 2.10)
- **Python 3**
- **SSH Client** (e.g., OpenSSH)
- **Git**

### Target System Defaults
| Component       | Value                                |
|-----------------|--------------------------------------|
| Hostname        | `mesoscope`                          |
| Provision User  | `lab`                                |
| OS              | Raspberry Pi OS (Trixie)             |
| Python          | 3.13                                 |
| Hardware        | RPi5, AI HAT 26 TOPS, HQ Camera IMX477 |

### Step 1: Flash the SD Card
1. Download and install [Raspberry Pi Imager](https://www.raspberrypi.com/software/).
2. Select **Raspberry Pi OS (64-bit, Trixie)** as the operating system.
3. Click the **settings icon** (gear) and configure:
   - **Hostname:** `mesoscope`
   - **Username:** `lab`
   - **Password:** (choose a secure password)
   - **Enable SSH:** select "Allow public-key authentication only" and paste your public key (e.g., contents of `~/.ssh/id_ed25519.pub`)
   - **Timezone:** `Europe/Berlin`
   - **WiFi:** configure if not using Ethernet
4. Flash the SD card and insert it into the Raspberry Pi 5.

### Step 2: Verify SSH Connection
After the Pi has booted (allow ~1-2 minutes for first boot):
```bash
ssh lab@mesoscope.local
```

### Step 3: Run the Ansible Playbook
```bash
git clone git@github.com:florianfeigl/mesoscope.git
cd mesoscope/ansible
ansible-playbook site.yml --skip-tags motor-controller -v -K
```

> **Note:** The `motor-controller` tag is skipped until Sangaboard hardware is connected.
> The playbook includes Pi 5 compatibility patches (pisp ISP tuning, pipewire masking, etc.)
> applied automatically via the `patch_rpi5_pisp.sh` script.

### Step 4: Verify
Access OpenFlexure at `http://mesoscope.local:5000/`

### Customization
To use different credentials, update the following files:
- `ansible/inventory/hosts.yml` -- hostname, IP, and SSH user
- `ansible/group_vars/all.yml` -- hostname and application user
- `ansible/ansible.cfg` -- default remote user

## AI Models

### Hailo-8 NPU Models

Pre-installed HEF models at `/usr/share/hailo-models/` (installed via `hailo-models`).
These run on the Hailo-8 NPU (AI HAT, 26 TOPS) via PCIe for real-time cell analysis.

| Model | Task | File |
|-------|------|------|
| YOLOv8s Pose | Pose Estimation | `yolov8s_pose_h8.hef` |
| YOLOv5n Segmentation | Segmentation | `yolov5n_seg_h8.hef` |
| YOLOv5s PersonFace | Detection | `yolov5s_personface_h8l.hef` |
| SCRFD 2.5G | Face Detection | `scrfd_2.5g_h8l.hef` |

> See `ls /usr/share/hailo-models/` for the full list (18 models).
> The custom cellseg model (YOLOv8s-seg or YOLO11s-seg fine-tuned on osteoblast/epithelial/calcium classes)
> will be compiled to HEF and deployed at `model/models/compiled/cellseg.hef`.

## Inference Test Results

### Hailo-8 NPU via PCIe (tested 2026-03-03)
```
Firmware: v4.23.0 (release, app, extended context switch buffer)
Device: /dev/hailo0 on PCIe bus 0001:01:00.0
Model: YOLOv8s Pose (yolov8s_pose_h8.hef)
Input: 640x640x3
Output: 9 tensors (multi-scale detection + keypoints)
Throughput: 91.5 inferences/sec
Latency: 10.9ms avg
```

### Inference pipeline (planned)

The model is not trained yet; the pipeline below is the target design. Only the camera
path and the Hailo runtime are in place today (benchmark above).

```
HQ Camera (IMX477) ──CSI──▶ picamera2 / OpenFlexure server ──▶ captured frame (per station)
                                                                     │
                                                    resize / tile to 640×640
                                                                     ▼
                                        Hailo-8 NPU (PCIe) — cellseg.hef (YOLO-seg)
                                                                     │
                                         boxes + mask coefficients (output tensors)
                                                                     ▼
                                CPU (Pi 5): mask decoding + NMS → instance masks
                                                                     │
                                                    ByteTrack (across time points)
                                                                     ▼
                     per-chip metrics: cell count, confluence, migration speed,
                     distance to calcification — stored with station + timestamp
```

| Stage | Runs on | Status |
|-------|---------|--------|
| Capture (picamera2, OpenFlexure v3) | Pi 5 CPU / ISP | Working |
| Segmentation (`cellseg.hef`) | Hailo-8 | Planned — train on CVAT-labelled data, compile with DFC 3.x |
| Mask decoding, NMS, tracking | Pi 5 CPU | Planned |
| Metrics + storage | Pi 5 CPU | Planned |

## Suppliers

| Supplier | Parts |
|----------|-------|
| [BerryBase](https://www.berrybase.de/) | Raspberry Pi 5, AI HAT+ (Hailo-8), HQ Camera (IMX477), DS3231 RTC, GPIO stacking header, microSD, USB-C PSU |
| [Taulab](https://taulab.eu/3-openflexure) | 28BYJ-48 stepper motors + ULN2003 boards, achromatic tube lenses f = 125 / 150 mm (06/2026) |
| [Simply Bearings](https://simplybearings.co.uk/) | Viton O-rings (Z actuator) |
| Own stock | ZEISS Plan-Neofluar 10×/0.30 objective |

## License

This repository is multi-licensed per component type, declared machine-readably
via [REUSE](https://reuse.software/) in `REUSE.toml`; full texts live in `LICENSES/`:

| Component | License | Scope |
|---|---|---|
| Hardware design & manufacturing (`hardware/**` `.scad` `.stl` `.gcode` `.bgcode` `.png`) | **CERN-OHL-S-2.0** | Reciprocal; required as these derive from the OpenFlexure project (CERN-OHL-S). |
| Software (Ansible, templates, scripts, CI, repo config) | **GPL-3.0-only** | Copyleft, with an explicit patent grant. |
| Documentation, thesis & media (`*.md` `*.tex` `*.bib` `*.html`, `thesis/**`, `resources/**`) | **CC-BY-4.0** | Attribution. |

The gitignored upstream clone under `sources/` is not part of this repo and keeps
its own upstream license. See `NOTICE.md` for attribution details.
