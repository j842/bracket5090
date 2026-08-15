// ============================================================================
//  Horizontal (fans-down) GPU mount for GIGABYTE AORUS RTX 5090 MASTER
//  Target printer: Bambu Lab A1 Mini (180 x 180 x 180 mm build volume)
//  Units: millimetres.  All dimensions parametric -- MEASURE YOUR CARD and
//  adjust the values in the CARD / CLEARANCE sections before printing.
//
//  Design intent (see README.md for the full rationale):
//    * The card lies flat, fan shroud pointing DOWN, backplate UP.
//    * Two SEPARATE end cradles carry the card at its extreme short ends,
//      leaving the entire fan area open to air below (no fan is obstructed).
//    * fan_clearance raises the card so the down-facing fans breathe and a
//      PCIe x16 riser/extension can plug into the gold edge connector.
//    * The bracket-end cradle adds a vertical BOLT WALL: the card's metal I/O
//      bracket is fastened to it with M3 bolts through the bracket's normal
//      screw holes. A field of vertical slots tolerates the exact hole layout.
//    * Each cradle is topped by a bolt-down CLAMP BAR that traps the card end
//      against the shelf so nothing can lift or slide.
//    * Every printed part fits inside 180 x 180 x 180 mm and prints flat on
//      its base with no support material.
//
//  Render one part at a time from the CLI, e.g.:
//    openscad -D 'part="bracket_end"' -o stl/bracket_end.stl cad/gpu_mount.scad
//  Valid parts: "bracket_end", "far_end", "clamp", "assembly" (preview only).
// ============================================================================

part = "assembly";   // overridden on the command line per exported STL

$fn = 48;

// ---------------------------------------------------------------------------
// CARD DIMENSIONS  (GIGABYTE AORUS RTX 5090 MASTER, published: 360x149x76 mm)
// ---------------------------------------------------------------------------
card_len    = 360;   // long dimension (X), bracket end -> far end
card_width  = 149;   // short dimension across the card (Y)
card_thick  = 76;    // slot thickness, i.e. height when fans point down (Z)

// ---------------------------------------------------------------------------
// CLEARANCE / FIT
// ---------------------------------------------------------------------------
fan_clearance   = 45;  // open air gap under the down-facing fans + riser room
end_support     = 18;  // depth (X) of card end resting on each cradle shelf.
                       //   Keep <= the fan-free margin at each end of the card.
side_fit        = 1.0; // per-side Y gap so the card drops in without forcing
top_fit         = 0.6; // Z slack so the clamp seats before bottoming out

// ---------------------------------------------------------------------------
// STRUCTURE
// ---------------------------------------------------------------------------
wall        = 8;   // side/back wall + boss thickness (heavy card -> stout)
base_thick  = 6;   // cradle base / rig-mount flange thickness
base_ext    = 34;  // rig-mount flange projecting past the shelf (X)
clamp_th    = 8;   // clamp bar thickness (Z)

// ---------------------------------------------------------------------------
// FASTENERS
// ---------------------------------------------------------------------------
m3_clear    = 3.4;   // M3 through-hole (clearance)
m3_pilot    = 2.7;   // pilot for a self-tapping M3 into a plastic boss
m3_head     = 6.4;   // M3 socket-cap head dia (counterbore)
m3_head_h   = 3.2;   // counterbore depth
rig_slot_w  = 5.5;   // rig-mount slot width (M5 bolt / zip tie)
rig_slot_l  = 16;    // rig-mount slot length

// ---------------------------------------------------------------------------
// Derived
// ---------------------------------------------------------------------------
chan_w   = card_width + 2*side_fit;          // channel width the card sits in
outer_w  = chan_w + 2*wall;                  // cradle outer width (Y)
shelf_z  = fan_clearance;                     // top of the pedestal (card rests)
wall_top = fan_clearance + card_thick + top_fit; // top of side walls (Z)
clamp_len = outer_w;                          // clamp bar spans wall-to-wall
bolt_y    = chan_w/2 + wall/2;               // side-wall bolt centre offset (Y)

// Sanity echoes (appear in the OpenSCAD console)
echo(str("outer_width(Y) = ", outer_w, " mm  (A1 Mini limit 180)"));
echo(str("cradle_height(Z) = ", wall_top, " mm  (A1 Mini limit 180)"));
echo(str("cradle_depth(X) = ", end_support + base_ext, " mm  (A1 Mini limit 180)"));
echo(str("clamp_bar_len = ", clamp_len, " mm"));

// ===========================================================================
// Helper modules
// ===========================================================================

// Vertical M3 boss with a pilot hole, sitting on top of a side wall.
module wall_bolt_pilot(depth) {
    translate([0,0,-0.1])
        cylinder(d=m3_pilot, h=depth+0.2);
}

// A rounded rig-mounting slot (through Z) for M5 bolt or zip-tie.
module rig_slot() {
    hull() {
        translate([-rig_slot_l/2+rig_slot_w/2,0,0]) cylinder(d=rig_slot_w,h=100,center=true);
        translate([ rig_slot_l/2-rig_slot_w/2,0,0]) cylinder(d=rig_slot_w,h=100,center=true);
    }
}

// ===========================================================================
// Core cradle
//   with_bolt_wall = true  -> bracket-end cradle (adds the I/O bolt wall)
//                    false -> far-end cradle
// Local frame: X = depth (shelf front at X=0), Y centred, Z up from bed.
// ===========================================================================
module cradle(with_bolt_wall=false) {
    shelf_depth = end_support;              // card contact strip (X)
    total_depth = shelf_depth + base_ext;   // full footprint depth (X)

    difference() {
        union() {
            // --- solid pedestal: card rests on its top face (Z=shelf_z) -----
            translate([0,-outer_w/2,0])
                cube([shelf_depth, outer_w, shelf_z]);

            // --- rig-mount base flange (thin, projects backward in +X) ------
            translate([shelf_depth,-outer_w/2,0])
                cube([base_ext, outer_w, base_thick]);
            // fillet-ish gusset joining flange to pedestal
            translate([shelf_depth,-outer_w/2,0])
                cube([base_ext*0.5, outer_w, base_thick+10]);

            // --- two side walls hugging the card's Y edges ------------------
            for (s=[-1,1])
                translate([0, s*(chan_w/2)+ (s<0? -wall:0), shelf_z])
                    cube([shelf_depth, wall, card_thick + top_fit]);

            // --- optional bracket-end BOLT WALL at X=0 ----------------------
            //     The full-height side walls share the X=0 plane with this
            //     wall at both Y edges, buttressing it; no extra gussets are
            //     added so the -X face stays clear for bolt/nut access.
            if (with_bolt_wall)
                translate([-wall,-outer_w/2,0])
                    cube([wall, outer_w, wall_top]);
        }

        // ---- subtractions -------------------------------------------------

        // side-wall bolt pilots for the clamp bar (vertical, into wall tops)
        for (sy=[-1,1])
            for (sx=[0.28,0.72])
                translate([shelf_depth*sx, sy*bolt_y, wall_top - 16])
                    wall_bolt_pilot(20);

        // rig-mount slots in the base flange (two, splayed in Y)
        for (sy=[-1,1])
            translate([shelf_depth + base_ext*0.6, sy*outer_w*0.28, 0])
                rig_slot();

        // I/O BRACKET bolt field: vertical slots through the bolt wall.
        // Columns across Y at PCI-ish spacing; each a tall slot so any bracket
        // hole height lines up. Bolt from outside (-X) with M3 + nut.
        if (with_bolt_wall) {
            slot_h   = wall_top - 34;          // usable vertical travel
            for (cy = [-2:1:2])                 // 5 columns across the width
                translate([-wall-1, cy*(card_width/5), 20 + slot_h/2])
                    rotate([0,90,0])
                        hull() {
                            translate([ slot_h/2-m3_clear/2,0,0]) cylinder(d=m3_clear,h=wall+2);
                            translate([-slot_h/2+m3_clear/2,0,0]) cylinder(d=m3_clear,h=wall+2);
                        }
        }
    }
}

// ===========================================================================
// Clamp bar -- one design used at both ends. Bolts down onto the side-wall
// tops and presses the card end against the shelf.
// Local frame printed flat: X = depth, Y = length, Z = thickness.
// ===========================================================================
module clamp() {
    difference() {
        union() {
            translate([0,-clamp_len/2,0])
                cube([end_support, clamp_len, clamp_th]);
            // down-pressing pad that reaches the card backplate between walls
            translate([0,-chan_w/2,-2])
                cube([end_support, chan_w, clamp_th+2]);
        }
        // counterbored clearance holes matching the four wall pilots
        for (sy=[-1,1])
            for (sx=[0.28,0.72])
                translate([end_support*sx, sy*bolt_y, -1]) {
                    cylinder(d=m3_clear, h=clamp_th+6);
                    translate([0,0,clamp_th+2-m3_head_h])
                        cylinder(d=m3_head, h=m3_head_h+2);
                }
    }
}

// ===========================================================================
// Assembly preview (NOT for printing) -- shows the two cradles + card ghost.
// ===========================================================================
module assembly() {
    // bracket-end cradle at X = 0
    cradle(with_bolt_wall=true);
    // far-end cradle mirrored at the other end of the card
    translate([card_len, 0, 0]) mirror([1,0,0]) cradle(with_bolt_wall=false);
    // clamps
    translate([0,0,wall_top]) clamp();
    translate([card_len,0,wall_top]) mirror([1,0,0]) clamp();
    // ghost card
    %translate([end_support, -card_width/2, shelf_z])
        cube([card_len - 2*end_support, card_width, card_thick]);
}

// ===========================================================================
// Dispatcher
// ===========================================================================
if      (part == "bracket_end") cradle(with_bolt_wall=true);
else if (part == "far_end")     cradle(with_bolt_wall=false);
else if (part == "clamp")       clamp();
else                            assembly();
