// ============================================================
//  Parametric Wheel Hub with Encoder Disk
//  Author : Elijah Adeyemo
//  Version: 1.0
//  License: MIT
//
//  Generates a wheel hub with bolt circle and an integrated
//  optical encoder disk with evenly spaced slots.
// ============================================================

// ── Hub dimensions ───────────────────────────────────────────
hub_od          = 60.0;  // mm  hub outer diameter
hub_thickness   = 8.0;   // mm  hub total thickness
shaft_d         = 6.0;   // mm  motor shaft diameter (D-shaft or round)
d_shaft         = true;  // true = D-shaft flat, false = round bore
d_flat_offset   = 2.2;   // mm  flat cut from shaft centre (D-shaft)
keyway          = false; // add keyway slot
keyway_w        = 2.0;   // mm  keyway width
keyway_d        = 1.0;   // mm  keyway depth

// ── Spoke pattern ────────────────────────────────────────────
spoke_count     = 5;     // number of spokes
spoke_width     = 4.0;   // mm
spoke_fillet    = 1.5;   // mm  (cosmetic)

// ── Bolt circle ──────────────────────────────────────────────
bolt_count      = 4;     // mounting bolts
bolt_circle_d   = 40.0;  // mm  bolt circle diameter
bolt_hole_d     = 3.2;   // mm  M3 clearance

// ── Encoder disk ─────────────────────────────────────────────
encoder         = true;  // attach encoder disk to hub back face
encoder_od      = 80.0;  // mm  encoder disk outer diameter
encoder_id      = hub_od + 2; // mm  encoder disk inner diameter (fits over hub)
encoder_t       = 1.5;   // mm  encoder disk thickness
slot_count      = 20;    // number of encoder slots
slot_width_deg  = 6.0;   // degrees  width of each slot
slot_depth      = 6.0;   // mm  radial depth of each slot

// ── Derived ──────────────────────────────────────────────────
hub_r    = hub_od / 2;
shaft_r  = shaft_d / 2;
enc_r_o  = encoder_od / 2;
enc_r_i  = encoder_id / 2;
$fn      = 72;

// ============================================================
//  MODULES
// ============================================================

module d_bore(r, flat_offset, h) {
    difference() {
        cylinder(r = r, h = h);
        translate([-r, flat_offset, -0.1])
            cube([2*r, 2*r, h + 0.2]);
    }
}

module spoke_profile() {
    // Single spoke as a trapezoid hull between inner and outer circles
    inner_r = shaft_r + 3;
    outer_r = hub_r - 3;
    hull() {
        translate([0, -spoke_width/2, 0]) square([inner_r, spoke_width]);
        translate([0, -spoke_width*0.7, 0]) square([outer_r, spoke_width*1.4]);
    }
}

module hub_body() {
    difference() {
        union() {
            // Outer rim
            difference() {
                cylinder(d = hub_od, h = hub_thickness);
                translate([0, 0, -0.1])
                    cylinder(d = hub_od - 6, h = hub_thickness + 0.2);
            }

            // Centre boss
            cylinder(d = shaft_d + 8, h = hub_thickness);

            // Spokes
            for (i = [0 : spoke_count - 1])
                rotate([0, 0, i * 360 / spoke_count])
                    linear_extrude(hub_thickness)
                        spoke_profile();
        }

        // Shaft bore
        if (d_shaft) {
            translate([0, 0, -0.1])
                d_bore(shaft_r, d_flat_offset, hub_thickness + 0.2);
        } else {
            translate([0, 0, -0.1])
                cylinder(r = shaft_r, h = hub_thickness + 0.2);
        }

        // Keyway
        if (keyway) {
            translate([-keyway_w/2, shaft_r - 0.1, -0.1])
                cube([keyway_w, keyway_d + 0.1, hub_thickness + 0.2]);
        }

        // Bolt circle holes
        for (i = [0 : bolt_count - 1])
            rotate([0, 0, i * 360 / bolt_count])
                translate([bolt_circle_d/2, 0, -0.1])
                    cylinder(d = bolt_hole_d, h = hub_thickness + 0.2);
    }
}

module encoder_disk() {
    difference() {
        // Disk annulus
        cylinder(r = enc_r_o, h = encoder_t);
        translate([0, 0, -0.1])
            cylinder(r = enc_r_i, h = encoder_t + 0.2);

        // Encoder slots
        for (i = [0 : slot_count - 1])
            rotate([0, 0, i * 360 / slot_count])
                translate([enc_r_o - slot_depth, 0, -0.1])
                    rotate([0, 0, -slot_width_deg/2])
                        // slot as a thin pie-wedge approximated by hull of two cylinders
                        hull() {
                            cylinder(d = 1.5, h = encoder_t + 0.2);
                            translate([slot_depth - 1, 0, 0])
                                cylinder(d = slot_width_deg * 0.5, h = encoder_t + 0.2);
                        }
    }
}

// ============================================================
//  RENDER
// ============================================================

hub_body();

if (encoder) {
    translate([0, 0, -encoder_t])
        encoder_disk();
}
