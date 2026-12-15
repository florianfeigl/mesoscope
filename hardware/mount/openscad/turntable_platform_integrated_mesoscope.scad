// Turntable PLATFORM with the Befestigungsebene adapter printed in one piece
// (2026-12-15). Built by build_mount_plate.sh platform inside the upstream
// clone (the adapter needs the OpenFlexure libs); output
// turntable_platform_mesoscope.stl. Print flat on the platform underside: the
// adapter's Aufhängung rises vertically from the platform top.
use <turntable_carousel_mesoscope.scad>
use <turntable_mount_plate.scad>

platform_disc();
turntable_mount_plate(integrated = true);
