// ============================================================
//  Parametric Electronics Enclosure
//  Author : Oluwagbotemi Ogundipe
//  Version: 1.1
//  License: MIT
//
//  Usage:
//    Set RENDER to "box", "lid", or "both"
//    Adjust parameters below — everything else updates automatically.
// ============================================================

// ── Render control ──────────────────────────────────────────
RENDER = "both"; // "box" | "lid" | "both"

// ── Main dimensions (interior) ──────────────────────────────
int_length = 80;   // mm  internal length (X)
int_width  = 50;   // mm  internal width  (Y)
int_height = 30;   // mm  internal height (Z)  — box body only

// ── Wall & lid ──────────────────────────────────────────────
wall       = 2.0;  // mm  wall / floor / ceiling thickness
lid_height = 3.0;  // mm  lid panel thickness
lip_depth  = 3.0;  // mm  how far the lid lip inserts into the box
lip_fit    = 0.3;  // mm  clearance on each side of lid lip (print tolerance)

// ── Corner bosses ───────────────────────────────────────────
boss_od     = 6.0;  // mm  boss outer diameter
boss_id     = 2.5;  // mm  pilot hole diameter (M2.5 screw)
boss_height = int_height - wall;  // bosses run full interior height

// ── Cable cutout (on the -Y wall, centred) ──────────────────
cable_cutout    = true;   // set false to disable
cable_width     = 12.0;  // mm  cutout width
cable_height    = 8.0;   // mm  cutout height
cable_z_offset  = 3.0;   // mm  from interior floor

// ── Label recess (on lid top, centred) ──────────────────────
label_recess     = true;   // set false to disable
label_width      = 40.0;  // mm  recess width
label_length     = 20.0;  // mm  recess length
label_depth      = 0.8;   // mm  recess depth (keep < lid_height)
label_radius     = 1.5;   // mm  corner radius

// ── Derived (do not edit) ───────────────────────────────────
ext_length = int_length + 2 * wall;
ext_width  = int_width  + 2 * wall;
ext_height = int_height + wall;          // wall = floor thickness; lid is separate
lip_ext_l  = int_length - 2 * lip_fit;
lip_ext_w  = int_width  - 2 * lip_fit;
$fn = 48;

// ============================================================
//  MODULES
// ============================================================

// ── Mounting boss (solid post with pilot hole) ───────────────
module mounting_boss(h) {
    difference() {
        cylinder(d = boss_od, h = h);
        translate([0, 0, -0.1])
            cylinder(d = boss_id, h = h + 0.2);
    }
}

// ── Box body ─────────────────────────────────────────────────
module box() {
    difference() {
        // Outer shell
        cube([ext_length, ext_width, ext_height]);

        // Interior cavity (open top)
        translate([wall, wall, wall])
            cube([int_length, int_width, int_height + 0.1]);

        // Cable cutout on front wall (-Y face), centred
        if (cable_cutout) {
            translate([
                ext_length/2 - cable_width/2,
                -0.1,
                wall + cable_z_offset
            ])
            cube([cable_width, wall + 0.2, cable_height]);
        }
    }

    // Corner mounting bosses — inside the box, on the floor
    boss_inset = boss_od / 2 + 0.5;  // 0.5mm gap from interior walls
    translate([wall, wall, wall]) {
        positions = [
            [boss_inset,                  boss_inset                 ],
            [int_length - boss_inset,     boss_inset                 ],
            [boss_inset,                  int_width  - boss_inset    ],
            [int_length - boss_inset,     int_width  - boss_inset    ]
        ];
        for (p = positions)
            translate([p[0], p[1], 0])
                mounting_boss(boss_height);
    }
}

// ── Rounded rectangle (for label recess) ────────────────────
module rounded_rect(w, l, h, r) {
    hull() {
        for (x = [r, w - r])
            for (y = [r, l - r])
                translate([x, y, 0])
                    cylinder(r = r, h = h);
    }
}

// ── Lid ──────────────────────────────────────────────────────
module lid() {
    difference() {
        union() {
            // Top panel — same footprint as exterior box
            cube([ext_length, ext_width, lid_height]);

            // Lip that drops into the box opening
            translate([wall + lip_fit, wall + lip_fit, -lip_depth])
                cube([lip_ext_l, lip_ext_w, lip_depth + 0.01]);
        }

        // Label recess — centred on lid top surface
        if (label_recess) {
            translate([
                (ext_length - label_width)  / 2,
                (ext_width  - label_length) / 2,
                lid_height - label_depth
            ])
            rounded_rect(label_width, label_length, label_depth + 0.1, label_radius);
        }
    }
}

// ============================================================
//  RENDER
// ============================================================

if (RENDER == "box") {
    box();
}
else if (RENDER == "lid") {
    // Flip lid for printing (flat side down)
    translate([0, ext_width + 10, lid_height])
        rotate([180, 0, 0])
            lid();
}
else if (RENDER == "both") {
    // Box in place; lid exploded upward for preview
    box();
    translate([0, 0, ext_height + 10])
        lid();
}
