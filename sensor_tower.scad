// ============================================================
//  Parametric Sensor Tower Base
//  Author : Elijah Adeyemo
//  Version: 1.0
//  License: MIT
//
//  Octagonal rotating platform for mounting sensors
//  (lidar, ultrasonic, camera, IMU).
//  Includes: base plate, centre bearing boss, 8 sensor faces,
//            cable routing channel, and bottom mount pattern.
// ============================================================

// ── Platform dimensions ──────────────────────────────────────
platform_r      = 50.0;  // mm  circumradius of octagon
platform_h      = 6.0;   // mm  platform thickness
wall            = 3.0;   // mm  wall thickness on sensor faces

// ── Centre bearing boss ──────────────────────────────────────
bearing_od      = 22.0;  // mm  boss outer diameter  (fits 608 bearing: 22mm OD)
bearing_id      = 8.0;   // mm  through-bore diameter
boss_h          = 12.0;  // mm  boss height above platform

// ── Sensor mounting faces ────────────────────────────────────
// Each octagon face gets a vertical wall with parametric holes
sensor_wall_h   = 20.0;  // mm  height of each sensor wall
sensor_hole_d   = 3.2;   // mm  M3 sensor mounting hole
sensor_hole_sep = 12.0;  // mm  hole separation (centre to centre)
active_faces    = [0,1,2,3,4,5,6,7]; // which faces get sensor walls (0–7)

// ── Cable channel ────────────────────────────────────────────
cable_channel   = true;
channel_w       = 8.0;   // mm
channel_d       = 3.0;   // mm  depth into platform

// ── Bottom mount pattern ─────────────────────────────────────
mount_hole_d    = 3.2;   // mm  M3
mount_circle_r  = 35.0;  // mm  bolt circle radius
mount_count     = 4;     // number of mounting holes

// ── Derived ──────────────────────────────────────────────────
sides      = 8;
face_angle = 360 / sides;             // 45°
face_w     = 2 * platform_r * sin(face_angle / 2); // flat face width
apothem    = platform_r * cos(face_angle / 2);      // centre to face midpoint
$fn        = 60;

// ============================================================
//  MODULES
// ============================================================

module octagon(r, h) {
    linear_extrude(h)
        circle(r = r, $fn = sides);
}

module sensor_wall(face_w, wall_h, wall_t, hole_d, hole_sep) {
    difference() {
        cube([face_w, wall_t, wall_h]);
        // Two mounting holes, centred vertically and separated by hole_sep
        for (x = [face_w/2 - hole_sep/2, face_w/2 + hole_sep/2])
            translate([x, -0.1, wall_h/2])
                rotate([-90, 0, 0])
                    cylinder(d = hole_d, h = wall_t + 0.2);
    }
}

module tower_base() {
    difference() {
        union() {
            // Octagonal platform
            octagon(platform_r, platform_h);

            // Centre bearing boss
            cylinder(d = bearing_od, h = platform_h + boss_h);

            // Sensor walls on active faces
            for (i = active_faces) {
                rotate([0, 0, i * face_angle + face_angle/2])
                    translate([apothem, -face_w/2, 0])
                        sensor_wall(face_w, sensor_wall_h, wall, sensor_hole_d, sensor_hole_sep);
            }
        }

        // Centre through-bore
        translate([0, 0, -0.1])
            cylinder(d = bearing_id, h = platform_h + boss_h + 0.2);

        // Cable channel from centre to edge (along 0° axis)
        if (cable_channel) {
            translate([-channel_w/2, 0, platform_h - channel_d])
                cube([channel_w, platform_r + 1, channel_d + 0.1]);
        }

        // Bottom mounting holes
        for (i = [0 : mount_count - 1])
            rotate([0, 0, i * 360/mount_count + 45])
                translate([mount_circle_r, 0, -0.1])
                    cylinder(d = mount_hole_d, h = platform_h + 0.2);
    }
}

// ============================================================
//  RENDER
// ============================================================
tower_base();
