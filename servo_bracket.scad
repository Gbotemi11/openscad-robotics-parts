// ============================================================
//  Parametric Servo Bracket
//  Author : Elijah Adeyemo
//  Version: 1.0
//  License: MIT
//
//  Compatible with standard MG996R / SG90 / MG90S servos.
//  Set servo_type to "MG996R" or "SG90" to auto-load dimensions,
//  or set custom_servo = true and fill in manual dimensions.
// ============================================================

// ── Servo type preset ────────────────────────────────────────
servo_type   = "MG996R"; // "MG996R" | "SG90"
custom_servo = false;

// ── Custom servo dimensions (used only if custom_servo=true) ─
custom_body_l = 40.0;  // mm  servo body length
custom_body_w = 20.0;  // mm  servo body width
custom_body_h = 37.0;  // mm  servo body height (below flange)
custom_flange_t = 2.5; // mm  flange thickness
custom_flange_w = 54.0;// mm  total flange width (incl. ears)
custom_shaft_x  = 10.0;// mm  shaft offset from front of body

// ── Presets ──────────────────────────────────────────────────
body_l   = custom_servo ? custom_body_l  : (servo_type == "MG996R" ? 40.0 : 22.5);
body_w   = custom_servo ? custom_body_w  : (servo_type == "MG996R" ? 20.0 : 11.8);
body_h   = custom_servo ? custom_body_h  : (servo_type == "MG996R" ? 37.0 : 22.7);
flange_t = custom_servo ? custom_flange_t: (servo_type == "MG996R" ? 2.5  : 2.0 );
flange_w = custom_servo ? custom_flange_w: (servo_type == "MG996R" ? 54.0 : 32.0);
shaft_x  = custom_servo ? custom_shaft_x : (servo_type == "MG996R" ? 10.0 : 6.0 );

// ── Bracket parameters ───────────────────────────────────────
wall          = 3.0;   // mm  bracket wall thickness
base_h        = 4.0;   // mm  base plate thickness
slot_clearance = 0.4;  // mm  clearance around servo body (each side)
mount_hole_d  = 3.2;   // mm  M3 mounting hole diameter
mount_hole_inset = 4.0;// mm  mounting hole inset from bracket edge
gusset        = true;  // add diagonal gussets for rigidity

// ── Derived ──────────────────────────────────────────────────
slot_l = body_l + 2 * slot_clearance;
slot_w = body_w + 2 * slot_clearance;
outer_l = slot_l + 2 * wall;
outer_w = slot_w + 2 * wall;
outer_h = body_h + flange_t + base_h;
flange_ear = (flange_w - body_w) / 2;
$fn = 48;

// ============================================================
//  MODULES
// ============================================================

module gusset_triangle(size, depth) {
    linear_extrude(depth)
        polygon([[0,0],[size,0],[0,size]]);
}

module bracket() {
    difference() {
        union() {
            // Main bracket body
            cube([outer_l, outer_w, outer_h]);

            // Flange ear supports (left and right of servo slot)
            translate([-flange_ear + slot_clearance, -flange_ear + slot_clearance,
                        outer_h - base_h - flange_t])
                cube([outer_l + 2*(flange_ear - slot_clearance),
                      outer_w + 2*(flange_ear - slot_clearance),
                      flange_t]);

            // Gussets on outer corners
            if (gusset) {
                g = min(outer_h * 0.4, 8);
                for (mx = [0,1], my = [0,1])
                    mirror([mx,0,0]) mirror([0,my,0])
                        translate([0, 0, 0])
                            gusset_triangle(g, wall);
            }
        }

        // Servo body slot (open at top)
        translate([wall - slot_clearance, wall - slot_clearance,
                   base_h])
            cube([slot_l, slot_w, outer_h]);

        // Flange slot cutout
        translate([wall - slot_clearance - flange_ear,
                   wall - slot_clearance - flange_ear,
                   outer_h - flange_t - 0.1])
            cube([slot_l + 2*flange_ear,
                  slot_w + 2*flange_ear,
                  flange_t + 0.2]);

        // Base mounting holes — 4 corners
        for (x = [mount_hole_inset, outer_l - mount_hole_inset])
            for (y = [mount_hole_inset, outer_w - mount_hole_inset])
                translate([x, y, -0.1])
                    cylinder(d = mount_hole_d, h = base_h + 0.2);

        // Servo wire exit slot in base (rear centre)
        translate([outer_l/2 - 4, wall/2, -0.1])
            cube([8, wall + 0.2, base_h + 0.2]);
    }
}

// ============================================================
//  RENDER
// ============================================================
bracket();
