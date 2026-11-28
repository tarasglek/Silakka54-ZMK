// PSP thumbstick mount for a Silakka54-like split keyboard (right half)
// --------------------------------------------------------------------------
// A "C" clamp slides onto the inner edge of the keyboard beside H / N and
// carries a pedestal that stands on the desk next to the keyboard.  The
// joystick board lies flat on the pedestal, in plane with the keys, stick up.
//
//   side view (looking along the edge, keyboard on the right)
//
//          (O)  stick, top at keycap height
//      _   |_|   _           ___________  switch plate
//     | [=========] |board||==============   prong (in the gap)
//     |__#_____#____|deck ||________________ PCB
//     |      |      |     ||________________ bottom plate
//  ___|______|______|__   |'-----------------  tongue (under the bottom plate, taped)
//  foot: level with the   '-'  <- underside ramps down to the tongue at the clamp
//  keyboard's bottom plate
//
// The keyboard is three FR4 boards.  The bottom plate and the PCB share one
// edge; the switch plate on top is set back ~3 mm.  The clamp grabs the two
// aligned boards.  The board slides into the channel along Y, then 4 screws.
//
// MOUNTED coordinates: +X into the keyboard (x=0 is the edge of the PCB and
// bottom plate), Y along the edge (y=0 is the centre of the lane between the
// H and N rows, +Y toward H / the MCU), Z up, z=0 is the desk.
//
// PRINT: on its side.  The +Y face (the side the prong is on) is the bed face,
// and every feature is a straight extrusion up from the bed (screw holes and
// bosses have 45-degree roofs), so there are no overhangs and the layers run
// along the prong, tongue and foot (strong in bending).
// `orient = "print"` (default) exports the STL already lying that way.
//
// Values tagged MEASURE are estimates from the 2026-11-22 photos.

/* [Output] */
orient    = "print";   // [print, mounted, assembly, ghost, collide]
left_half = false;     // mirror for the left keyboard half

/* [Keyboard stack at the mounting spot] */
lower_t    = 6.0;   // MEASURE: underside of bottom plate -> top face of PCB (11 total - 1.6 plate - 3.4 gap)
gap_top    = 3.4;   // MEASURE: top face of PCB -> underside of switch plate (MX standard 5.0 - 1.6 plate)
top_offset = 3.0;   // MEASURE: how far the switch plate edge is set back from the PCB edge (user: ~3)
board_t    = 1.6;   // FR4 thickness (only used by the ghost keyboard)
felt_t     = 3.0;   // MEASURE: desk -> underside of bottom plate (felt/foam thickness)
jaw_clear  = 0.2;   // extra jaw opening at the root
preload    = 0.5;   // tongue tip is raised this much so the jaws pinch the boards
edge_below = 24.0;  // test print: 22 was 2 mm short. straight PCB edge from the H/N lane centre toward the thumb corner (photo ~23.5)

/* [Tongue: under the bottom plate] */
tongue_len = 35;    // how far it reaches under the keyboard
tongue_t   = 2.0;   // must be < felt_t; cut the felt away where it sits

/* [Prong: between PCB and switch plate, in the lane between the H and N switch bodies] */
prong_len  = 22;    // 0 = no prong (tongue + tape only). MEASURE: PCB edge -> J/M switch bodies, which are staggered and block the lane (photo ~23.7)
prong_w    = 4.4;   // lane between MX switch bodies is 19.05 - 14 = 5.05
prong_t    = 2.6;   // must be < gap_top - jaw_clear
switch_in  = 8.7;   // MEASURE: switch plate edge -> centre of the H switch (ghost only; photo ~8.5-9)

/* [Joystick module: MZ-YG blue PSP board, lying flat, stick up, header toward +Y] */
mod_w     = 25.0;   // measured: board 25 x 25 mm
mod_t     = 1.6;    // MEASURE: board thickness
stick_h   = 12.0;   // MEASURE: top face of the board -> top of the stick cap (photo ~12)
stick_top_z = 27.0; // MEASURE: desk -> top of the H keycap; the stick cap ends up at this height (photo ~27)
mod_clear = 0.4;    // total play across the board between the channel walls
groove_clear = 0.25;// extra on mod_t in the grooves (lower for a tighter friction fit)
groove_legs_extra = 1.0; // one groove is taller: room for the joystick's 3 fat legs on that edge (test fit)
legs_outer = true;  // true: legs edge away from the keyboard (header toward +Y, stick up); false: board turned 180 degrees
standoff  = 2.0;    // space under the board for solder joints
rail_w    = 3.0;    // board rests on this much of its underside at the two edges parallel to the keyboard edge
lip_over  = 1.0;    // lips overlap the top of the board by this much
lip_t     = 1.2;
chan_wall = 2.5;    // outer channel wall
// self-tapping screws through the board's 4 holes, down into the deck
hole_pitch = 21.0;  // test fit: 20 (from 17 mm inner gap) was slightly too close
pilot_d    = 2.9;   // test fits: 2.1 too tight, 2.6 tight, 3.1 slightly loose
head_d     = 5.0;   // MEASURE screw: pan head diameter (lips are relieved around it)
boss_r     = 3.5;   // half-diagonal of the 45-degree boss under each hole

/* [Pedestal: stands on the desk beside the keyboard] */
face_t    = 3.0;    // clamp back plate; it is also the inner channel wall
deck_t    = 3.0;    // slab the screws bite into
ped_wall  = 2.0;    // outer wall and centre web
foot_t    = 2.0;    // bottom slab thickness under the hollow cells and in the foot
ramp_len  = 8.0;    // the underside starts flush with the tongue underside at the clamp back plate and rises over this
                    // length to the level of the keyboard's bottom plate underside (z = felt_t); ~20 % of the add-on width
foot_ext  = 8.0;    // foot reaches this far out past the pedestal (away from the keyboard)

eps = 0.01;

// ---- derived --------------------------------------------------------------
y_bed   = prong_w/2;                           // bed plane (mounted Y)
plate_w = edge_below + y_bed;                  // print height
z0      = felt_t - tongue_t;                   // lowest point (desk clearance)
z_prong = felt_t + lower_t + jaw_clear;        // underside of prong
z_btop  = stick_top_z - stick_h;               // top face of the joystick board
z_board = z_btop - mod_t;                      // underside of the board = top of rails
z_deck  = z_board - standoff;                  // top of deck
x_b1    = -face_t - mod_clear/2;               // board edge nearest the keyboard
groove  = mod_t + groove_clear;
g_out   = groove + (legs_outer ? groove_legs_extra : 0);   // groove height, outer channel
g_in    = groove + (legs_outer ? 0 : groove_legs_extra);   // groove height, inner channel
x_b0    = x_b1 - mod_w;                        // outer board edge
x_c     = (x_b0 + x_b1)/2;                     // stick axis
x_out   = x_b0 - mod_clear/2 - chan_wall;                    // outer face of the pedestal
f_prong = max(0, min(top_offset - 0.5, 2.5));  // prong root fillet
z_top   = max(z_prong + prong_t + f_prong, z_board + g_in + lip_t);  // top of the clamp back plate
y_mid   = y_bed - plate_w/2;                   // board is centred on the plate along Y
holes   = [for (dx = [-1, 1], dy = [-1, 1])
           [x_c + dx*hole_pitch/2, y_mid + dy*hole_pitch/2]];

assert(ramp_len >= 2*tongue_t, "underside ramp steeper than 27 degrees: lengthen ramp_len");
assert(z0 >= 0.5, "tongue would touch the desk: tongue_t must be < felt_t - 0.5");
assert(prong_w < 5.05, "prong wider than the lane between MX switch bodies");
assert(prong_len == 0 || prong_t <= gap_top - jaw_clear - 0.2, "prong too thick for the gap under the switch plate");
assert(plate_w >= hole_pitch + pilot_d + 1.2, "plate too short for the hole pattern");
assert(z_deck - deck_t >= felt_t + foot_t + 2, "pedestal too low: raise stick_top_z or thin the deck/foot");
echo(plate_w = plate_w, underside_z = [z0, felt_t], ramp_deg = atan(tongue_t/ramp_len), back_plate_top_z = z_top, board_top_z = z_btop, deck_z = z_deck, stick_axis_x = x_c,
     footprint_x = [x_out - foot_ext, tongue_len], jaw_root = lower_t + jaw_clear,
     jaw_tip = lower_t + jaw_clear - preload, prong_play_above = gap_top - jaw_clear - prong_t);

// extrude an [x,z] profile along Y from y_bed down to y_bed - w
module ext(w) {
    translate([0, y_bed, 0]) rotate([90, 0, 0]) linear_extrude(w) children();
}

module profile_body() {
    // clamp back plate
    translate([-face_t, z0]) square([face_t, z_top - z0]);
    // tongue, tip raised by `preload`, lead-in chamfer on the top of the tip
    c = 1.0;
    polygon([[-eps, z0], [tongue_len, z0 + preload], [tongue_len, felt_t + preload - c],
             [tongue_len - 2*c, felt_t + preload*(tongue_len - 2*c)/tongue_len], [-eps, felt_t]]);
    // pedestal: bottom slab, outer wall, centre web, deck.  Its underside is level with the keyboard's
    // bottom plate (z = felt_t) and ramps down to the tongue underside (z0) at the clamp back plate.
    // The cell floor stays flat, so the slab is thickest over the ramp, where pedestal and clamp join.
    zf = felt_t + foot_t;
    zd = z_deck - deck_t;
    difference() {
        translate([x_out, z0]) square([-face_t - x_out + eps, z_deck - z0]);
        translate([x_out + ped_wall, zf]) square([x_c - ped_wall/2 - x_out - ped_wall, zd - zf]);
        translate([x_c + ped_wall/2, zf]) square([-face_t - x_c - ped_wall/2, zd - zf]);
        polygon([[-face_t, z0 - eps], [-face_t - ramp_len, felt_t], [x_out - eps, felt_t], [x_out - eps, z0 - eps]]);
    }
    // foot reaching outward, with a gusset up the outer wall
    g = min(foot_ext, zd - zf);
    polygon([[x_out + eps, felt_t], [x_out - foot_ext, felt_t], [x_out - foot_ext, zf],
             [x_out - g, zf], [x_out + eps, zf + g]]);
    // rails the board sits on
    translate([x_out, z_deck - eps]) square([x_b0 + rail_w - x_out, standoff + eps]);
    translate([x_b1 - rail_w, z_deck - eps]) square([-face_t - x_b1 + rail_w + eps, standoff + eps]);
    // outer channel wall + lip
    polygon([[x_out, z_board - eps], [x_out, z_board + g_out + lip_t], [x_b0 + lip_over, z_board + g_out + lip_t],
             [x_b0 + lip_over, z_board + g_out], [x_out + chan_wall, z_board + g_out], [x_out + chan_wall, z_board - eps]]);
    // inner lip, on the clamp back plate
    translate([x_b1 - lip_over, z_board + g_in]) square([-face_t - x_b1 + lip_over + eps, lip_t]);
}

module profile_prong() {
    c = 0.8;
    f = f_prong;                              // root fillet in the space left by the set-back switch plate
    zt = z_prong + prong_t;
    polygon([[-eps, z_prong], [prong_len - 2*c, z_prong], [prong_len, z_prong + c], [prong_len, zt - c/2],
             [prong_len - c, zt], [f, zt], [-eps, zt + f]]);
}

// prism along Z with a square cross-section turned 45 degrees in X-Y: in the print
// orientation Y is vertical, so every face is at 45 degrees (no supports)
module diamond_z(z_lo, z_hi, r) {
    translate([0, 0, z_lo]) linear_extrude(z_hi - z_lo) rotate(45) square(r*sqrt(2), center = true);
}

// horizontal hole in the print: circle with a 45-degree peak toward print-up (mounted -Y)
module teardrop_z(z_lo, z_hi, d) {
    translate([0, 0, z_lo]) linear_extrude(z_hi - z_lo)
        hull() { circle(d = d, $fn = 24); translate([0, -d/2*sqrt(2)]) rotate(45) square(eps, center = true); }
}

module adapter() {
    difference() {
        union() {
            ext(plate_w) profile_body();
            if (prong_len > 0) ext(prong_w) profile_prong();
            intersection() {                                    // bosses under the board, clipped to the deck
                for (h = holes) translate([h[0], h[1], 0]) diamond_z(z_deck - eps, z_board, boss_r);
                translate([x_out, y_bed - plate_w, z_deck - 1]) cube([-face_t - x_out, plate_w, standoff + 2]);
            }
        }
        // pilots: through the rail / boss and the deck into the hollow below (screws need no trimming)
        for (h = holes) translate([h[0], h[1], 0]) {
            teardrop_z(z_deck - deck_t - eps, z_board + eps, pilot_d);
            diamond_z(z_btop, z_board + g_out + lip_t + 1, head_d/2 + 0.3);   // relieve the lips around the screw head
        }
    }
}

// ---- ghost keyboard + joystick, only for checking the fit visually ---------
module ghost(with_module = true) {
    kx = 46; pitch = 19.05;
    hx = top_offset + switch_in;              // H / N switch centre
    stag = 2.7;
    ytop = pitch + 0.5; ybot = -edge_below - 1.5;
    z_pcb = felt_t + lower_t;                 // top face of PCB
    zt = z_pcb + gap_top + board_t;           // top face of switch plate
    translate([0, ybot, felt_t]) cube([kx, ytop - ybot, board_t]);                  // bottom plate
    translate([0, ybot, z_pcb - board_t]) cube([kx, ytop - ybot, board_t]);         // PCB
    translate([top_offset, ybot, zt - board_t]) cube([kx - top_offset, ytop - ybot, board_t]);  // switch plate, set back
    translate([tongue_len + 3, ybot, 0]) cube([kx - tongue_len - 3, ytop - ybot, felt_t]);  // felt (cut back)
    for (k = [[hx, pitch/2], [hx, -pitch/2], [hx + pitch, pitch/2 + stag], [hx + pitch, -pitch/2 + stag]])
        translate([k[0], k[1], zt]) {
            translate([-7, -7, -board_t - gap_top]) cube([14, 14, gap_top + board_t]);  // lower housing in the gap
            translate([-7.8, -7.8, 0]) cube([15.6, 15.6, 1]);                  // flange
            translate([-7, -7, 0]) cube([14, 14, 6.6]);                        // housing
            if (k[1] + 9.1 < ytop)
                translate([0, 0, 1.4]) difference() {                          // keycap, pressed
                    translate([-9.05, -9.05, 0]) cube([18.1, 18.1, 8]);
                    translate([-7.8, -7.8, -eps]) cube([15.6, 15.6, 6.5]);
                }
        }
    // joystick board + stick
    if (with_module) {
    translate([x_b0, y_mid - mod_w/2, z_board]) cube([mod_w, mod_w, mod_t]);
    translate([x_c, y_mid, z_btop]) {
        translate([-9, -9, 0]) cube([18, 18, 5]);
        cylinder(d = 5, h = stick_h - 2.5, $fn = 24);
        translate([0, 0, stick_h - 2.5]) cylinder(d = 12, h = 2.5, $fn = 32);
    }
    }
}

module handed() { if (left_half) mirror([0, 1, 0]) children(); else children(); }

if (orient == "print")
    // bed face (mounted +Y side) down on z = 0
    if (left_half) translate([0, 0, y_bed]) rotate([90, 0, 0]) handed() adapter();
    else           translate([0, 0, y_bed]) rotate([-90, 0, 0]) adapter();
else if (orient == "assembly") handed() { adapter(); ghost(); }
else if (orient == "ghost")    handed() ghost();
// must be empty: adapter (unsprung, preload = 0) vs. keyboard with H and N pressed
else if (orient == "collide")  intersection() { adapter(); ghost(false); }
else handed() adapter();
