#!/usr/bin/env bash
# Build the mesoscope turntable mount plate STL — the printable "Befestigungsebene"
# adapter that sits on the upright electronics stand and carries the tilted body,
# bolted to the Z-motor's own two screws via two ears, with a central Aussparung
# for the 28BYJ-48 (the adapter replaces the cable tidies on those screws).
#
# Prerequisites:
#   - OpenSCAD >= 2021.01 installed and in PATH
#   - openflexure-microscope repo cloned at UPSTREAM_DIR
#     (hq_camera branch, git lfs pulled)
#
# The adapter REUSES the body motor-flange modules (z_motor_mount_plane,
# motor_screw_pos/motor_shaft_pos), so the body override
# (main_body_structure_mesoscope.scad) is copied into the clone before rendering
# (same single-source rationale as build_body.sh). Same override pattern as
# build_stand.sh / build_optics.sh.
#
# Usage:
#   ./build_mount_plate.sh

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
UPSTREAM_DIR="${SCRIPT_DIR}/../../../sources/openflexure-microscope"
BODY_DIR="${SCRIPT_DIR}/../../body/openscad"
OUTPUT_DIR="${SCRIPT_DIR}/../../../hardware/stl/models"

mkdir -p "${OUTPUT_DIR}"

OPENSCAD_CMD="openscad"
if [ -n "${OPENSCAD:-}" ]; then
    OPENSCAD_CMD="${OPENSCAD}"
fi

echo "=== Mesoscope Turntable Mount Plate Builder ==="
echo "Upstream repo: ${UPSTREAM_DIR}"

if [ ! -d "${UPSTREAM_DIR}/openscad/libs" ]; then
    echo "ERROR: Upstream repo not found at ${UPSTREAM_DIR}"
    echo "Clone it first: git clone --branch hq_camera https://gitlab.com/openflexure/openflexure-microscope.git"
    exit 1
fi

# reused §9.2 mount-plate modules (mount_plate_dx/dy, base_mounting_holes, ...)
cp "${BODY_DIR}/main_body_structure_mesoscope.scad" "${UPSTREAM_DIR}/openscad/libs/main_body_structure.scad"
# the adapter entry file
cp "${SCRIPT_DIR}/turntable_mount_plate_mesoscope.scad" "${UPSTREAM_DIR}/openscad/turntable_mount_plate.scad"
echo "Custom adapter + body override copied into upstream repo."

echo "Output dir:   ${OUTPUT_DIR}"
echo "OpenSCAD:     ${OPENSCAD_CMD}"
echo ""

OUTPUT_FILE="${OUTPUT_DIR}/turntable_mount_plate_mesoscope.stl"
echo "--- Building turntable_mount_plate ---"
echo "    Output: ${OUTPUT_FILE}"
"${OPENSCAD_CMD}" -o "${OUTPUT_FILE}" \
    "${UPSTREAM_DIR}/openscad/turntable_mount_plate.scad" 2>&1 || {
    echo "ERROR: OpenSCAD build failed for turntable_mount_plate."
    exit 1
}
echo "    Done: $(du -h "${OUTPUT_FILE}" | cut -f1)"
echo ""
echo "=== Build complete ==="
