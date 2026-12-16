#!/usr/bin/env bash
# Build the printable turntable carousel (Drehteller) part STLs for the mesoscope.
#
# STANDALONE (the head-lift CARRIAGE, which carries the Aufhängung, is built by
# build_mount_plate.sh carriage in the upstream clone): like
# hardware/rails/openscad/build_rack.sh and
# hardware/gears/openscad/build_gears.sh, this needs NO upstream OpenFlexure
# clone. turntable_carousel_mesoscope.scad has no upstream dependency.
#
# Prerequisites:
#   - OpenSCAD >= 2021.01 in PATH (or set OPENSCAD to the binary)
#
# Usage:
#   ./build_carousel.sh            # builds all five parts
#   ./build_carousel.sh base       # only the Grundplatte
#   ./build_carousel.sh hub        # only the plain-bearing hub
#   ./build_carousel.sh platform   # only the Drehteller platform
#   ./build_carousel.sh column     # only the central column
#   ./build_carousel.sh ring       # only the reactor ring + cap + spokes
#   ./build_carousel.sh drawer_housing  # electronics-drawer housing behind the column
#                                       # (turntable_drawer_housing_mesoscope.scad)
#   ./build_carousel.sh drive      # GT2 drive: fixed ring, motor bracket, pinion, hall holder
#   ./build_carousel.sh lift       # head-lift 28BYJ bracket (turntable_lift_mesoscope.scad)
#                                  # (turntable_drive_mesoscope.scad)
#
# Output: hardware/stl/models/turntable_{base,hub,platform,column,ring,drawer_housing}_mesoscope.stl

set -euo pipefail

WHICH="${1:-all}"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
OUTPUT_DIR="$(cd "${SCRIPT_DIR}/../../stl/models" && pwd)"
SCAD_FILE="${SCRIPT_DIR}/turntable_carousel_mesoscope.scad"

mkdir -p "${OUTPUT_DIR}"

OPENSCAD_CMD="openscad"
if [ -n "${OPENSCAD:-}" ]; then
    OPENSCAD_CMD="${OPENSCAD}"
fi

echo "=== Mesoscope Turntable Carousel Builder (standalone) ==="
echo "SCAD:     ${SCAD_FILE}"
echo "OpenSCAD: ${OPENSCAD_CMD}"
echo "Build:    ${WHICH}"
echo ""

build_part() {   # part [scad_file [scad_part]]
    local part="$1"
    local scad="${2:-${SCAD_FILE}}"
    local spart="${3:-${part}}"
    local out="${OUTPUT_DIR}/turntable_${part}_mesoscope.stl"
    echo "--- ${part} -> ${out}"
    "${OPENSCAD_CMD}" -o "${out}" \
        -D "part=\"${spart}\"" \
        "${scad}" 2>&1 || {
        echo "ERROR: OpenSCAD build failed for part=${part}."
        exit 1
    }
    echo "    done: $(du -h "${out}" | cut -f1)"
}

case "${WHICH}" in
    base)     build_part base ;;
    hub)      build_part hub ;;
    # platform with the head-lift rod sockets (standalone; lift = true)
    platform) build_part platform ;;
    lift)     build_part lift_bracket "${SCRIPT_DIR}/turntable_lift_mesoscope.scad" bracket ;;
    column)   build_part column ;;
    ring)     build_part ring ;;
    drawer_housing) build_part drawer_housing "${SCRIPT_DIR}/turntable_drawer_housing_mesoscope.scad" housing ;;
    drive)    for p in ring bracket pulley hall; do build_part "drive_$p" "${SCRIPT_DIR}/turntable_drive_mesoscope.scad" "$p"; done ;;
    all)      for p in base hub platform column ring; do build_part "$p"; done
              build_part lift_bracket "${SCRIPT_DIR}/turntable_lift_mesoscope.scad" bracket
              build_part drawer_housing "${SCRIPT_DIR}/turntable_drawer_housing_mesoscope.scad" housing
              for p in ring bracket pulley hall; do build_part "drive_$p" "${SCRIPT_DIR}/turntable_drive_mesoscope.scad" "$p"; done ;;
    *) echo "ERROR: unknown argument '${WHICH}' (use: all | base | hub | platform | column | ring | drawer_housing | drive | lift)"; exit 1 ;;
esac

echo ""
echo "=== Build complete ==="
