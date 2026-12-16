#!/usr/bin/env bash
# Build the mesoscope turntable mount plate STL — the printable "Befestigungsebene".
# Aufhängung (a plate fitted to the Z-motor's own two screws IN PLACE OF the front
# (Z) cable tidy; outline + frame from upstream cable_tidies.scad /
# z_cable_tidy_frame) joined by a short web to a horizontal Bodenplatte that
# bolts straight onto the turntable platform (4x M3 on the upstream
# base_mounting_holes pattern into captive nuts; no stand since 2026-12-15).
#
# Prerequisites:
#   - OpenSCAD >= 2021.01 installed and in PATH
#   - openflexure-microscope repo cloned at UPSTREAM_DIR
#     (hq_camera branch, git lfs pulled)
#
# The plate `use`s upstream cable_tidies.scad + libs/z_axis.scad; the body
# override (main_body_structure_mesoscope.scad) is still copied into the clone so
# the libs match the printed mesoscope body. Same override pattern as
# build_stand.sh / build_optics.sh.
#
# Usage:
#   ./build_mount_plate.sh [all|adapter|carriage]   (carriage = head-lift carriage
#                                                   carrying the Aufhängung)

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

# body override, so the libs match the printed mesoscope body
cp "${BODY_DIR}/main_body_structure_mesoscope.scad" "${UPSTREAM_DIR}/openscad/libs/main_body_structure.scad"
# the adapter entry file + the lift layout it `use`s
cp "${SCRIPT_DIR}/turntable_mount_plate_mesoscope.scad" "${UPSTREAM_DIR}/openscad/turntable_mount_plate.scad"
cp "${SCRIPT_DIR}/turntable_lift_mesoscope.scad" "${UPSTREAM_DIR}/openscad/"
echo "Custom adapter + body override copied into upstream repo."

echo "Output dir:   ${OUTPUT_DIR}"
echo "OpenSCAD:     ${OPENSCAD_CMD}"
echo ""

TARGET="${1:-all}"

build() {  # build <entry scad in the clone> <output stl> [-D ...]
    local entry="$1" out="$2"; shift 2
    echo "--- Building $(basename "${out}") ---"
    "${OPENSCAD_CMD}" -o "${out}" "$@" "${UPSTREAM_DIR}/openscad/${entry}" 2>&1 || {
        echo "ERROR: OpenSCAD build failed for ${entry}."; exit 1; }
    echo "    Done: $(du -h "${out}" | cut -f1)"
}

# separate adapter (bench / upright use)
if [ "${TARGET}" = adapter ] || [ "${TARGET}" = all ]; then
    build turntable_mount_plate.scad "${OUTPUT_DIR}/turntable_mount_plate_mesoscope.stl"
fi
# head-lift carriage (default on the turntable since 2026-12-15): the
# Aufhängung + cross-beam + LM8UU housings + M5 nut tongue
if [ "${TARGET}" = carriage ] || [ "${TARGET}" = all ]; then
    build turntable_mount_plate.scad "${OUTPUT_DIR}/turntable_lift_carriage_mesoscope.stl" -D 'part="carriage"'
fi
echo ""
echo "=== Build complete ==="
