// =====================================================================
//  AgroPilot – under-canopy wheat inspection rover
//  agropilot_rover.scad  ·  STAGE 3: real-crawler rework
//    Frame style: LCG (low centre of gravity) – the rails sit low between the
//    axles and stop short of both, so neither axle can ever reach them.
//    Step 1 done : spec fixes + CHASSIS FRAME (rails, crossmembers, screws)
//    Re-anchored : suspension now mounts to the frame
//    Still to do : drivetrain, steering, wheels detail, body mounts,
//                  electronics, wiring, enclosure, camera bracket, skid plate
//
//  Axes: +X = forward, +Y = LEFT, +Z = up. Origin = ground, centred.
//  RIGHT side of the rover is -Y. All dimensions in mm.
//
//  Every part below is a named module with a header saying:
//    WHAT  – the real component
//    WHY   – its job
//    JOINS – what it connects to, and how
// =====================================================================

/* ---------------- SHOW / HIDE (1 = show, 0 = hide) ---------------- */
show_frame       = 1;   // chassis frame: rails, crossmembers, screws
show_suspension  = 1;   // axles, 4-links, shocks, towers
show_wheels      = 1;
show_drivetrain  = 1;   // (placeholder until step 3)
show_steering    = 1;   // (placeholder until step 4)
show_battery     = 1;
show_deck        = 1;
show_box         = 1;
show_electronics = 1;   // (placeholders until step 7)
show_phase2      = 1;
show_mast        = 1;
show_bumper      = 1;
show_legend      = 0;   // colour legend beside the model
show_envelope    = 0;   // 200 mm width limit planes (debug)
dims_view        = "none"; // "top" | "side" | "front" : labelled dimensions

/* ---------------- SYSTEM COLOURS (one per system) ---------------- */
C_FRAME      = "#3f6fb0";   // chassis frame – blue anodised aluminium
C_FASTENER   = "#c8c8c8";   // screws, nuts, standoffs, link rods – silver
C_SUSP       = "#e3a21a";   // suspension – amber
C_SPRING     = "#d84a1b";   // shock springs (suspension, accent)
C_DRIVE      = "#9c2a2a";   // drivetrain – dark red
C_STEER      = "#7a4fc0";   // steering – purple
C_WHEEL      = "#2b2b2b";   // wheels & tyres – black
C_HUB        = "#9a9a9a";   // wheel hubs – grey
C_ELEC       = "#1f8a4c";   // electronics – green
C_BATT       = "#2456c9";   // battery (electronics, accent)
C_WIRE_PWR   = "#d01010";   // wiring + power
C_WIRE_GND   = "#111111";   // wiring – ground
C_WIRE_SIG   = "#f0d020";   // wiring – signal
C_DECK       = "#b8c7d9";   // deck & body mounts – clear acrylic
C_ENCL       = "#ff6a3d";   // enclosure – orange
C_CAMERA     = "#00a7c4";   // camera system – teal
C_PROTECT    = "#7cc242";   // protection (skid plate, crop guard) – lime
C_PHASE2     = "#bbbbbb";   // reserved phase-2 volumes – ghost grey

/* ---------------- 1. WIDTH ---------------- */
max_width        = 200;  // hard limit across outside of wheels / anything
target_width     = 180;  // outside of tyres

/* ---------------- 2. LENGTH / WHEELBASE ---------------- */
wheelbase        = 220;  // front axle to rear axle (spec: 220)

/* ---------------- 3. WHEELS ---------------- */
wheel_dia        = 130;  // tyre outside diameter (120–140)
tyre_w           = 35;   // tyre width
track            = target_width - tyre_w;  // tyre centre to tyre centre (=145)

/* ---------------- 4/5. HEIGHTS ---------------- */
diff_dia         = 30;   // diff housing diameter. Lowest point = axle_z - diff_dia/2.
                         // >=50 mm clearance with 130 mm wheels needs diff_dia <= 30.
deck_top_z       = 180;  // top surface of the deck plate
deck_t           = 3;    // deck plate thickness (3 mm acrylic)
box_h            = 55;   // electronics box height above the deck

/* ---------------- CHASSIS FRAME ---------------- */
rail_x_rear      = -88;  // rear end of the rails – stops ahead of the rear axle's travel zone (LCG layout)
rail_x_front     = 45;   // front end – stops behind the front tyres' steering sweep
rail_z0          = 62;   // underside of the rails
rail_h           = 30;   // C-channel height
rail_t           = 2.5;  // C-channel wall thickness (aluminium)
rail_flange      = 10;   // C-channel flange width (flanges point inward)
rail_y           = 30;   // outer face of each rail web, from centreline
xmember_x        = [-84, -55, 35];   // crossmember positions (rear, mid, front)
xmember_style    = ["block", "plate", "plate"];  // rear block; mid/front plates on top (battery passes under)
xmember_t        = 6;    // block crossmember thickness along X
xplate_w         = 20;   // plate crossmember width along X
xplate_t         = 3;    // plate crossmember thickness
floor_t          = 2;    // battery floor plate thickness
batt_x0          = -60;  // rear end of the battery (between mid and front crossmembers)
screw_d          = 3;    // M3
screw_head_d     = 5.7;  // M3 button head
screw_head_h     = 1.6;

/* ---------------- 6. SUSPENSION (4-link + coilover, per axle) ---------------- */
susp_bump_max    = 30;   // max upward wheel travel (compression); spec flex test = one wheel up 30 mm
susp_droop_max   = 20;   // max downward axle travel (droop)
// --- POSE: change to watch the suspension move (within the limits above)
front_bump       = 0;    // + = compressed, - = drooped (mm)
front_roll       = 0;    // axle articulation, deg (+ = left wheel up)
rear_bump        = 0;
rear_roll        = 0;
// --- links
link_d           = 6;    // link rod diameter
lower_link_y     = 24;   // lower links: distance from centreline (inboard, under the frame, clear of steered tyres)
lower_ax_dz      = -10;  // lower link axle end, below axle centre
lower_ch_x       = 30;   // lower link frame end, distance from car centre
lower_ch_z       = 55;   // lower link frame end height (clevis under the battery floor)
upper_ax_y       = 8;    // upper link axle end, from centreline (on diff top)
upper_ax_dz      = 16;   // upper link axle end, above axle centre
upper_ch_x_f     = 35;   // front upper links: frame end X (front crossmember)
upper_ch_x_r     = 55;   // rear upper links: frame end X (on the mid crossmember plate)
upper_ch_y       = 22;   // upper link frame end, from centreline (triangulated)
// --- shocks
shock_ax_y       = 44;   // shock lower eye on axle, from centreline
shock_ax_dz      = 8;    // shock lower eye above axle centre
shock_ax_dx      = 8;    // shock lower eye ahead of the axle centre (front axle; leaves room for the drag link)
shock_top_x_f    = 75;   // front shock top eye X (on the front shock hoop, above the tyres)
hoop_x0          = 31;   // front shock hoop: rear edge (sits on the front towers)
hoop_x1          = 84;   // front shock hoop: front edge
hoop_t           = 4;    // hoop plate thickness
shock_top_x_r    = 79;   // rear shock top eye X (distance behind centre)
shock_top_z      = 150;  // shock top eye height
shock_top_y      = 28;   // shock top eyes, from centreline (inboard on the hoops, clear of tilted tyres)
shock_body_d     = 12;
shock_body_len   = 42;
spring_d         = 15;
spring_wire      = 1.6;
spring_turns     = 8;
tower_t          = 4;    // shock tower plate thickness
tower_w          = 14;   // shock tower plate width (along X)

/* ---------------- STEERING (Ackermann, C-hub knuckles, chassis-mounted servo) ---------------- */
steer            = 0;    // steering input, deg: + = turn LEFT, - = turn RIGHT (inner-wheel angle)
steer_max        = 25;   // full lock (inner wheel) – set by tyre clearance, see checks
kp_y             = 58;   // kingpin axis distance from centreline (inside the hollow wheel dish)
kp_dz            = 18;   // C-hub kingpin bosses above/below axle centre
arm_len          = 24;   // tie-rod steering arm length (kingpin to ball) – sits inside the rim
arm_dz           = -5;   // tie-rod arms + tie rod height vs axle centre (low, IN FRONT of the axle)
arm_ack          = atan(kp_y / wheelbase);  // Ackermann: arm line passes through the rear-axle centre (~15 deg)
drag_arm_tip     = [14, -12, 33];  // left knuckle drag-link arm tip, relative to kingpin (fwd, inward, up)
servo_dx         = 6;    // AXLE-MOUNTED servo: body rear face ahead of the axle centre
servo_dz         = 10;   // servo body underside above the axle centre (on its bracket)
horn_len         = 20;   // servo horn length

/* ---------------- BODY POSTS ---------------- */
post_d           = 6;    // M3 hex standoff across flats (shown round)
post_xy          = [[50, 30], [50, -30], [-70, 30], [-70, -30]];  // on the front & rear shock hoops

/* ---------------- DECK & BOX ---------------- */
deck_len         = 330;
deck_w           = 170;  // must be <= target_width
box_len          = 175;
box_w            = 150;
box_x0           = -160; // rear end of box (ends behind the camera mast)
wall_t           = 3;
guard_R          = 100;  // plan radius of crop guard / deck nose
guard_halfw      = 26;   // half-width of central crop-guard nose (clear of steered + flexed tyres)
guard_bot_z      = 70;
guard_top_z      = 152;  // guard top – hangs from the bumper arms, clear of the deck
bumper_arm_y     = 20;   // bumper mount arms, from centreline
bumper_arm_t     = 4;

/* ---------------- 7. CAMERA ---------------- */
cam_lens_z       = 250;
cam_x_frac       = 1/3;
cam_tilt         = 0;    // ±20
gopro            = [71, 34, 50];
mast_sq          = 20;
cam_outer_y      = -80;

/* ---------------- COMPONENTS ---------------- */
batt   = [105, 35, 25];  // 2S 2200 mAh LiPo
esp32  = [70, 26, 15];
esc    = [45, 35, 20];
servo  = [41, 20, 43];
buck   = [52, 26, 15];
estop_d = 22;
pi5        = [85, 56, 25];
imu        = [30, 25, 10];
d435       = [90, 25, 25];
powerbank  = [140, 70, 16];

/* ---------------- DERIVED ---------------- */
wr         = wheel_dia/2;
axle_z     = wr;
front_x    = wheelbase/2 + wr;
overall_len_wheels = wheelbase + wheel_dia;
deck_bot_z = deck_top_z - deck_t;
cam_x      = front_x - cam_x_frac * overall_len_wheels;
rail_z1    = rail_z0 + rail_h;
diff_low_z = axle_z - diff_dia/2;

$fn = 40;

// =====================================================================
//  GENERIC HELPERS
// =====================================================================
module rod(a, b, d=link_d) hull() { translate(a) sphere(d=d, $fn=16); translate(b) sphere(d=d, $fn=16); }

// WHAT: M3 button-head screw (ISO 7380), shown as the head only.
// p = head seat position, dir = direction the screw points INTO the part.
module m3_head(p, dir=[0,1,0]) {
    a = dir[2]!=0 ? (dir[2]>0 ? [180,0,0] : [0,0,0])
                  : (dir[1]!=0 ? (dir[1]>0 ? [90,0,0] : [-90,0,0])
                               : (dir[0]>0 ? [0,-90,0] : [0,90,0]));
    color(C_FASTENER) translate(p) rotate(a) cylinder(d1=screw_head_d, d2=screw_head_d*0.7, h=screw_head_h, $fn=16);
}

// =====================================================================
//  SYSTEM 1 – CHASSIS FRAME
// =====================================================================

// WHAT : Side frame rail, 2.5 mm aluminium C-channel 30 x 10 mm
//        (laser-cut + bent sheet, or cut from 30x10 extruded channel).
// WHY  : Backbone of the rover. Every other system bolts to the two rails.
// JOINS: Crossmembers (2x M3 each end, through the web), shock towers,
//        link brackets and deck standoffs (M3 through web/flanges).
module frame_rail(side) {   // side = +1 left, -1 right
    L = rail_x_front - rail_x_rear;
    yo = side*rail_y;                 // outer web face
    yi = side*(rail_y - rail_flange); // inner flange edge
    color(C_FRAME)
    difference() {
        translate([rail_x_rear, min(yo,yi), rail_z0])
        difference() {
            cube([L, rail_flange, rail_h]);
            // hollow of the C (open side faces the centreline)
            translate([-1, side>0 ? -0.01 : rail_t, rail_t]) cube([L+2, rail_flange - rail_t + 0.01, rail_h - 2*rail_t]);
        }
        // M3 holes through the web at every crossmember
        for (i = [0:len(xmember_x)-1], dz = [rail_h*0.3, rail_h*0.7]) if (xmember_style[i]=="block")
            translate([xmember_x[i], yo, rail_z0+dz]) rotate([90,0,0]) cylinder(d=screw_d+0.2, h=10, center=true, $fn=12);
        // lightening slots (saves mass, standard on crawler rails)
        for (x = [rail_x_rear+30 : 40 : rail_x_front-30]) if (min([for (m=xmember_x) abs(x-m)]) > 22)
            hull() for (dx=[-8,8]) translate([x+dx, yo, rail_z0+rail_h/2]) rotate([90,0,0]) cylinder(d=10, h=10, center=true);
    }
}

// WHAT : Crossmember. Two styles:
//        "block" – 6 mm aluminium block between the rail webs (rear).
//        "plate" – 3 mm aluminium plate across the TOP flanges (mid, front),
//                  so the battery can pass underneath.
// WHY  : Ties the rails together square and stops the frame twisting; the
//        plates also carry the upper-link mounts.
// JOINS: block: 2x M3 x 8 button-head per side through the web.
//        plate: 2x M3 per side down through the top flange, nyloc nut below.
module crossmember(x, style) {
    w = 2*(rail_y - rail_t);
    if (style == "block") {
        color(C_FRAME)
        difference() {
            translate([x - xmember_t/2, -w/2, rail_z0 + rail_t]) cube([xmember_t, w, rail_h - 2*rail_t]);
            for (s=[-1,1], dz=[rail_h*0.3, rail_h*0.7])
                translate([x, s*(rail_y-rail_t), rail_z0+dz]) rotate([90,0,0]) cylinder(d=2.5, h=12, center=true, $fn=12);
        }
        for (s=[-1,1], dz=[rail_h*0.3, rail_h*0.7]) m3_head([x, s*rail_y, rail_z0+dz], [0,-s,0]);
    } else {
        color(C_FRAME) translate([x - xplate_w/2, -rail_y, rail_z1]) cube([xplate_w, 2*rail_y, xplate_t]);
        for (s=[-1,1], dx=[-xplate_w/4, xplate_w/4]) m3_head([x+dx, s*(rail_y - rail_flange/2), rail_z1 + xplate_t], [0,0,-1]);
    }
}

// WHAT : Battery floor, 2 mm aluminium plate.
// WHY  : Gives the battery a solid base at the lowest point between the axles.
// JOINS: Underside of both rail bottom flanges, 4x M3 countersunk screws.
module battery_floor() {
    w = 2*rail_y;
    x0 = max(batt_x0-4, rail_x_rear); x1 = min(batt_x0+batt[0]+4, rail_x_front);
    color(C_FRAME) translate([x0, -w/2, rail_z0-floor_t]) cube([x1-x0, w, floor_t]);
    for (x=[x0+6, x1-6], s=[-1,1]) m3_head([x, s*(rail_y-5), rail_z0-floor_t], [0,0,1]);
}

module frame() {
    frame_rail(1); frame_rail(-1);
    for (i = [0:len(xmember_x)-1]) crossmember(xmember_x[i], xmember_style[i]);
    battery_floor();
}

// =====================================================================
//  SYSTEM 2 – SUSPENSION (re-anchored to the frame; detail pass in step 2)
// =====================================================================
function rotx(p, a) = [p[0], p[1]*cos(a) - p[2]*sin(a), p[1]*sin(a) + p[2]*cos(a)];
function apose(xa, p, bump, roll) = [xa, 0, axle_z + bump] + rotx(p, roll);
module eye(p) color(C_SUSP) translate(p) sphere(d=link_d+3, $fn=16);

// Ackermann: inner wheel = steer, outer wheel turns less (both aim at one turn centre)
function ack_outer(a) = atan(wheelbase / (wheelbase/tan(a) + 2*kp_y));
function steer_ang(side) =            // side +1 left, -1 right
    steer == 0 ? 0 :
    (steer > 0 ? (side > 0 ? steer : ack_outer(steer))
               : (side < 0 ? steer : -ack_outer(-steer)));
// point p (in axle frame) carried by the knuckle on 'side', turned about the kingpin
function knuckle_pt(p, side) =
    let(a = steer_ang(side), q = p - [0, side*kp_y, 0])
    [q[0]*cos(a) - q[1]*sin(a), q[0]*sin(a) + q[1]*cos(a), q[2]] + [0, side*kp_y, 0];
function arm_end_local(side, L=arm_len) = [L*cos(arm_ack), side*(kp_y + L*sin(arm_ack)), arm_dz];   // forward-outward
function drag_tip_local() = [drag_arm_tip[0], kp_y + drag_arm_tip[1], drag_arm_tip[2]];        // left knuckle only

// WHAT : Solid axle housing with centre differential housing.
// WHY  : Carries both wheels; solid axles keep tyres planted on rough soil.
// JOINS: 4-links (rod ends, M3 shoulder bolts), shocks (M3), wheels (hex hubs).
module axle_assembly(xa, bump, roll) {
    translate([xa, 0, axle_z + bump]) rotate([roll, 0, 0]) {
        color(C_SUSP) {
            rotate([90,0,0]) cylinder(d=14, h=2*(kp_y-9), center=true);   // axle tube
            sphere(d=diff_dia);
            // C-hubs (front) / hub carriers (rear): carry the kingpin bosses
            for (s=[-1,1]) if (xa > 0) {
                translate([-6, s>0 ? kp_y-9 : -kp_y+5, -kp_dz-4]) cube([12, 4, 2*kp_dz+8]);
                for (z=[-kp_dz, kp_dz]) translate([-6, s>0 ? kp_y-9 : -kp_y-5, z-2.5]) cube([12, 14, 5]);
            } else {
                translate([0, s*(kp_y-7), 0]) rotate([90,0,0]) cylinder(d=20, h=6, center=true);
            }
        }
        // rear: axle shaft stub out to the wheel's hex hub (front: stub is on the knuckle)
        if (xa < 0) color(C_DRIVE) for (s=[-1,1])
            { translate([0, s*(kp_y-9), 0]) rotate([-s*90,0,0]) cylinder(d=10, h=track/2 - kp_y + 9 + tyre_w/2 - 14);
              translate([0, s*(kp_y-9), 0]) rotate([-s*90,0,0]) cylinder(d=4,  h=track/2 - kp_y + 9 + tyre_w/2 - 1); }
        color(C_SUSP) {
            for (s=[-1,1]) {
                translate([0, s*lower_link_y, lower_ax_dz/2]) cube([10, 6, -lower_ax_dz+10], center=true);
                translate([xa>0 ? shock_ax_dx/2 : 0, s*shock_ax_y, shock_ax_dz/2]) cube([10 + (xa>0 ? shock_ax_dx : 0), 6, shock_ax_dz+10], center=true);
            }
            translate([0, 0, upper_ax_dz-4]) cube([12, 2*upper_ax_y+8, 8], center=true);
        }
    }
}

// WHAT : 1/10-scale crawler wheel: 130 x 35 mm tyre on a 2.2" beadlock-style
//        rim (3D-printed or bought), 12 mm hex adapter, M4 nyloc wheel nut.
// WHY  : Big diameter rolls over clods; narrow width keeps the 180 mm track.
//        The rim is open on the inside so the steering knuckle sits in its dish.
// JOINS: Hex adapter on the stub axle (pin through the axle shaft), rim slides
//        onto the hex, wheel nut clamps it. Tyre glued/beadlocked to the rim.
rim_r = 38; tyre_r_in = 42;
module wheel_unit(side) {   // centred at the origin, outer face toward 'side'
    rotate([side>0 ? -90 : 90, 0, 0]) translate([0,0,-tyre_w/2]) {
        color(C_WHEEL) difference() {                                            // tyre carcass
            cylinder(r=wr-2, h=tyre_w, $fn=60);
            translate([0,0,-1]) cylinder(r=tyre_r_in, h=tyre_w+2, $fn=48);
        }
        color(C_WHEEL) for (i=[0:23]) rotate([0,0,i*15 + (i%2)*4])              // tread blocks
            translate([wr-3, -4, (i%2)*tyre_w/2 + 1]) cube([3, 8, tyre_w/2 - 2]);
        color(C_HUB) difference() { cylinder(r=tyre_r_in, h=tyre_w-1, $fn=48); translate([0,0,-1]) cylinder(r=rim_r, h=tyre_w+1, $fn=48); }  // rim barrel
        color(C_HUB) translate([0,0,tyre_w-6]) difference() {                   // rim face, 5 spokes
            cylinder(r=rim_r+0.5, h=4, $fn=48);
            for (i=[0:4]) rotate([0,0,i*72+36]) hull() { translate([16,0,-1]) cylinder(d=10,h=6); translate([30,0,-1]) cylinder(d=18,h=6); }
        }
        color(C_HUB) translate([0,0,tyre_w-10]) cylinder(r=9, h=8, $fn=24);              // hub boss
        color(C_FASTENER) translate([0,0,tyre_w-14]) cylinder(d=12/cos(30), h=6, $fn=6); // 12 mm hex adapter
        color(C_FASTENER) translate([0,0,tyre_w-2]) cylinder(d=7/cos(30), h=4, $fn=6);   // M4 nyloc nut
    }
}
module wheels() {
    for (xa=[wheelbase/2, -wheelbase/2], s=[-1,1]) {
        b = xa>0 ? front_bump : rear_bump; r = xa>0 ? front_roll : rear_roll;
        a = xa>0 ? steer_ang(s) : 0;     // front wheels steer about the vertical kingpin
        translate([xa, 0, axle_z + b]) rotate([r,0,0])
        translate([0, s*kp_y, 0]) rotate([0,0,a]) translate([0, s*(track/2 - kp_y), 0]) wheel_unit(s);
    }
}

// WHAT : 90–105 mm RC oil-filled coilover shock.
module coilover(top, bot) {
    v = bot - top; L = norm(v);
    b = acos(v[2]/L); c = atan2(v[1], v[0]);
    translate(top) rotate([0, b, c]) {
        color(C_SUSP)     cylinder(d=shock_body_d, h=min(shock_body_len, L-8));
        color(C_FASTENER) cylinder(d=4, h=L);
        color(C_SUSP)     translate([0,0,3]) cylinder(d=spring_d+2, h=2);
        color(C_SUSP)     translate([0,0,L-7]) cylinder(d=spring_d+2, h=2);
        color(C_SPRING)   translate([0,0,5])
            linear_extrude(height=max(L-12,1), twist=-360*spring_turns, slices=spring_turns*16)
                translate([spring_d/2 - spring_wire/2, 0]) circle(d=spring_wire, $fn=8);
    }
    eye(top); eye(bot);
}

function shock_top(xa, s) = [xa>0 ? shock_top_x_f : -shock_top_x_r, s*shock_top_y, shock_top_z];
function tower_x(xa) = xa>0 ? (hoop_x0 + 7) : -shock_top_x_r;   // front towers sit at the rail front, carry the hoop

module suspension_corner(xa, bump, roll) {
    sx = sign(xa);
    uch = xa>0 ? upper_ch_x_f : -upper_ch_x_r;
    for (s=[-1,1]) {
        la = apose(xa, [0, s*lower_link_y, lower_ax_dz], bump, roll);
        lc = [sx*lower_ch_x, s*lower_link_y, lower_ch_z];
        color(C_FASTENER) rod(la, lc); eye(la); eye(lc);
        ua = apose(xa, [0, s*upper_ax_y, upper_ax_dz], bump, roll);
        uc = [uch, s*upper_ch_y, rail_z1 + xplate_t + 3];
        color(C_FASTENER) rod(ua, uc); eye(ua); eye(uc);
        coilover(shock_top(xa, s), apose(xa, [xa>0 ? shock_ax_dx : 0, s*shock_ax_y, shock_ax_dz], bump, roll));
    }
}

// WHAT : Shock tower, 4 mm aluminium plate (laser-cut or CNC).
// WHY  : Holds the top of each shock high enough for full travel.
// JOINS: Outer face of the rail web, 2x M3 screws; shock top eye M3 bolt.
// Also: lower-link brackets (bolted under the rails) and upper-link
//       mounts on top of the crossmembers.
module susp_mounts() {
    for (xa=[wheelbase/2, -wheelbase/2], s=[-1,1]) {
        tx = tower_x(xa);
        color(C_FRAME) translate([tx-tower_w/2, s>0 ? rail_y : -rail_y-tower_t, rail_z0])
            cube([tower_w, tower_t, shock_top_z - rail_z0 + 6]);
        for (dz=[rail_h*0.3, rail_h*0.7]) m3_head([tx, s*(rail_y+tower_t), rail_z0+dz], [0,-s,0]);
        // lower link bracket: U-clevis hanging under the battery floor, M3 cross-bolt through the rod end
        lx = sign(xa)*lower_ch_x;
        color(C_FRAME) for (dy=[-6, 4]) translate([lx-6, s*lower_link_y + dy, lower_ch_z-4.5]) cube([12, 2, rail_z0-floor_t - (lower_ch_z-4.5)]);
        color(C_FRAME) translate([lx-6, s*lower_link_y-6, rail_z0-floor_t-2]) cube([12, 12, 2]);
        color(C_FASTENER) translate([lx, s*lower_link_y, lower_ch_z]) rotate([90,0,0]) cylinder(d=3, h=14, center=true, $fn=12);  // M3 cross-bolt
        m3_head([lx, s*lower_link_y + 6, lower_ch_z], [0,-1,0]);
        // upper link mount on top of crossmember
        uch = xa>0 ? upper_ch_x_f : -upper_ch_x_r;
        color(C_FRAME) translate([uch-5, s*upper_ch_y-3, rail_z1+xplate_t-0.01]) cube([10, 6, 6]);
    }
}

// WHAT : Shock hoop, 4 mm aluminium plate bridging a pair of shock towers
//        (one front, one rear).
// WHY  : Puts the shock top eyes INBOARD (y = +/-28) so the springs stay clear
//        of the tyres when the axle tilts. At the front it also reaches
//        forward ABOVE the tyres, because the rails stop at x=45 so the
//        steered tyres can swing in.
// JOINS: Top of both towers, 2x M3 each; shock top eyes hang from tabs
//        under the hoop on M3 bolts.
module shock_hoop() {
    w = 2*(rail_y + tower_t + 6);
    for (xa=[wheelbase/2, -wheelbase/2]) {
        hx0 = xa>0 ? hoop_x0 : tower_x(xa) - tower_w/2;
        hx1 = xa>0 ? hoop_x1 : tower_x(xa) + tower_w/2 + 8;   // rear hoop extended forward for the body posts
        color(C_FRAME) translate([hx0, -w/2, shock_top_z + 6]) cube([hx1 - hx0, w, hoop_t]);
        for (s=[-1,1]) {
            t = shock_top(xa, s);
            color(C_FRAME) translate([t[0]-5, t[1] - 1.5, shock_top_z]) cube([10, 3, 6]); // eye tab
            for (dx=[-4,4]) m3_head([tower_x(xa)+dx, s*(rail_y+tower_t/2), shock_top_z+6+hoop_t], [0,0,-1]);
        }
    }
}

module suspension() {
    axle_assembly( wheelbase/2, front_bump, front_roll);
    axle_assembly(-wheelbase/2, rear_bump,  rear_roll);
    suspension_corner( wheelbase/2, front_bump, front_roll);
    suspension_corner(-wheelbase/2, rear_bump,  rear_roll);
    susp_mounts();
    shock_hoop();
}

// =====================================================================
//  PLACEHOLDERS – replaced in later steps
// =====================================================================
module drivetrain_placeholder() {   // step 3
    color(C_DRIVE) translate([-30, 0, rail_z1+20]) rotate([0,90,0]) cylinder(d=36, h=55, center=true);
    color(C_DRIVE) {
        rod([ -2, 0, rail_z1+10], apose( wheelbase/2, [-diff_dia/2,0,0], front_bump, front_roll), 8);
        rod([-58, 0, rail_z1+10], apose(-wheelbase/2, [ diff_dia/2,0,0], rear_bump,  rear_roll), 8);
    }
}
// =====================================================================
//  SYSTEM 4 – STEERING (Ackermann)
// =====================================================================
fa = [wheelbase/2, 0, 0];   // front axle frame helper
module front_axle_frame() translate([wheelbase/2, 0, axle_z + front_bump]) rotate([front_roll,0,0]) children();
function fa_world(p) = [wheelbase/2, 0, axle_z + front_bump] + rotx(p, front_roll);

// WHAT : Steering knuckle (C-hub knuckle), aluminium or 3D-printed PETG/nylon.
// WHY  : Turns the front wheel about a VERTICAL kingpin so the wheel stays
//        upright while steering. Carries the stub axle and steering arms.
// JOINS: C-hub bosses on the axle via 2 kingpin screws (M3 shoulder bolts,
//        top + bottom); wheel hex on the stub axle; tie rod (low arm) and,
//        on the left knuckle, the drag link (top arm) via M3 rod-end balls.
module knuckle(side) {
    a = steer_ang(side);
    translate([0, side*kp_y, 0]) rotate([0,0,a]) {
        color(C_STEER) {
            translate([0,0,-kp_dz+2.5]) cylinder(d=12, h=2*kp_dz - 5);                          // knuckle body between the bosses
            translate([0,0,kp_dz+2.5]) cylinder(d=10, h=drag_arm_tip[2]-kp_dz);                 // upper extension (above top boss)
            rotate([-side*90,0,0]) cylinder(d=10, h=track/2 - kp_y + tyre_w/2 - 14);             // stub axle to hex hub
            rotate([-side*90,0,0]) cylinder(d=4,  h=track/2 - kp_y + tyre_w/2 - 1);              // threaded end through hex to the M4 nut
            hull() { translate([0,0,arm_dz]) cylinder(d=9, h=4, center=true);                  // tie-rod arm (inside the rim)
                     translate(arm_end_local(side) - [0, side*kp_y, 0]) cylinder(d=8, h=4, center=true); }
            if (side > 0) hull() { translate([0,0,drag_arm_tip[2]]) cylinder(d=9, h=4, center=true);   // drag-link arm
                                   translate(drag_tip_local() - [0, kp_y, 0]) cylinder(d=8, h=4, center=true); }
        }
        color(C_FASTENER) for (z=[-kp_dz-4, kp_dz+4]) translate([0,0,z]) cylinder(d=5.7, h=1.6, center=true);   // kingpin screw heads
    }
}

// WHAT : MG996R servo (40.7 x 19.7 x 42.9 mm, 11 kg·cm) on an axle servo mount
//        (AMS – axle-mounted servo, as on competition crawlers).
// WHY  : Steers the front wheels on command from the ESP32. Riding on the axle,
//        it moves WITH the wheels, so suspension travel never changes the
//        steering (no bump steer) and the drag link stays short.
// JOINS: Servo tabs to the mount with 4x M3; mount base plate to two lugs on the
//        axle tube with 2x M3. Horn on the 25T spline, M3 horn screw.
function horn_pivot() = [servo_dx + servo[1] - 6, servo[0]/2 - 10, servo_dz + servo[2]];   // shaft near the LEFT end
function horn_end()   = horn_pivot() + [horn_len*cos(steer), horn_len*sin(steer), 0];
module servo_and_mount() {   // drawn in the front-axle frame
    color(C_STEER) {
        translate([servo_dx, -servo[0]/2, servo_dz]) cube([servo[1], servo[0], servo[2]]);              // body (41 mm along Y)
        translate([servo_dx, -servo[0]/2-7, servo_dz+servo[2]-14]) cube([servo[1], servo[0]+14, 2.5]); // mounting tabs
    }
    color(C_FRAME) {                                                                                     // mount
        for (y=[-servo[0]/2-7, servo[0]/2+3]) translate([servo_dx, y, 4]) cube([servo[1], 4, servo_dz+servo[2]-14-4]);
        translate([15, -servo[0]/2-7, 4]) cube([servo_dx+servo[1]-15, servo[0]+14, 3]);                 // base plate, ahead of the diff
    }
    color(C_SUSP) for (s=[-1,1]) translate([4, s>0 ? 17 : -22, 0]) cube([18, 5, 4]);                     // mounting lugs welded to the axle tube
    for (s=[-1,1]) m3_head([18, s*19.5, 7], [0,0,-1]);
    for (y=[-servo[0]/2-5, servo[0]/2+5], x=[servo_dx+5, servo_dx+servo[1]-5]) m3_head([x, y, servo_dz+servo[2]-11.5], [0,0,-1]);
    color(C_FASTENER) hull() { translate(horn_pivot()) cylinder(d=10, h=3); translate(horn_end()) cylinder(d=6, h=3); }   // horn
}

module steering() {
    front_axle_frame() {
        knuckle(1); knuckle(-1);
        servo_and_mount();
        // tie rod: low, in front of the axle, ends inside the rims
        tl = knuckle_pt(arm_end_local( 1),  1);
        tr = knuckle_pt(arm_end_local(-1), -1);
        color(C_STEER) rod(tl, tr, 5);
        color(C_FASTENER) { translate(tl) sphere(d=8); translate(tr) sphere(d=8); }
        // drag link: servo horn -> left knuckle top arm
        dl = knuckle_pt(drag_tip_local() + [0,0,5], 1);
        color(C_STEER) rod(horn_end() + [0,0,1.5], dl, 5);
        color(C_FASTENER) { translate(dl) sphere(d=8); translate(horn_end()+[0,0,1.5]) sphere(d=8); }
    }
}

module battery() {
    // sits between the rails on the frame floor (tray + strap in step 7)
    color(C_BATT) translate([batt_x0, -batt[1]/2, rail_z0]) cube(batt);
}

// =====================================================================
//  OUR PARTS – deck, box, mast, guard (detail in steps 6, 9, 10, 11)
// =====================================================================
// =====================================================================
//  SYSTEM 6 – BODY POSTS
// =====================================================================
hoop_top_z = shock_top_z + 6 + hoop_t;
// WHAT : Body post – M3 x 17 mm aluminium hex standoff (female-female).
// WHY  : The ONLY support for the deck plate. Stands on the shock hoops,
//        which are bolted to the frame towers, so the deck rides on the frame.
// JOINS: M3 x 6 button-head from under the hoop into the bottom of the post;
//        M3 x 8 button-head down through the deck into the top of the post.
module body_posts() {
    for (p = post_xy) {
        color(C_DECK) translate([p[0], p[1], hoop_top_z]) cylinder(d=post_d, h=deck_bot_z - hoop_top_z, $fn=6);
        m3_head([p[0], p[1], hoop_top_z - hoop_t], [0,0,1]);   // under the hoop
        m3_head([p[0], p[1], deck_top_z], [0,0,-1]);           // on top of the deck
    }
}

module deck_2d() {
    cx = front_x - guard_R;
    intersection() {
        translate([-deck_len/2, -deck_w/2]) square([deck_len, deck_w]);
        union() {
            translate([cx, 0]) circle(r=guard_R, $fn=120);
            translate([-deck_len, -deck_w]) square([deck_len+cx, 2*deck_w]);
        }
    }
}
module deck() {
    color(C_DECK, 0.85)
    difference() {
        translate([0,0,deck_bot_z]) linear_extrude(deck_t) deck_2d();
        for (x=[-150 : 20 : 150], y=[-70 : 20 : 70])   // M3 grid, 20 mm pitch, centred
            translate([x, y, deck_bot_z-1]) cylinder(d=3.2, h=deck_t+2, $fn=12);
    }
}
module box() {
    color(C_ENCL, 0.35)
    difference() {
        translate([box_x0, -box_w/2, deck_top_z]) cube([box_len, box_w, box_h]);
        translate([box_x0+wall_t, -box_w/2+wall_t, deck_top_z-1]) cube([box_len-2*wall_t, box_w-2*wall_t, box_h-wall_t+1]);
    }
    // screw tabs: 4 printed L-tabs, M3 down into the deck grid
    for (x=[box_x0+10, box_x0+box_len-10], y=[-1,1]) {
        color(C_ENCL) translate([x-6, y>0 ? box_w/2 : -box_w/2-8, deck_top_z]) cube([12, 8, 3]);
        m3_head([x, y*(box_w/2+4), deck_top_z+3], [0,0,-1]);
    }
    color("Red")    translate([box_x0+30, 40, deck_top_z+box_h]) cylinder(d=estop_d, h=18);
    color("Yellow") translate([box_x0+30, 40, deck_top_z+box_h]) cylinder(d=40, h=2);
}
module electronics() {
    z = deck_top_z;
    color(C_ELEC) {
        translate([box_x0+5,  -70, z]) cube(esc);
        translate([box_x0+55, -70, z]) cube(buck);
        translate([box_x0+5,   42, z]) cube(esp32);
        translate([box_x0+120, 45, z]) cube([30,20,25]);
    }
}
module phase2() {
    z = deck_top_z;
    color(C_PHASE2, 0.3) {
        translate([box_x0+20, -25, z]) cube(pi5);
        translate([box_x0+140,-30, z]) cube([imu[1], imu[0], imu[2]]);
        translate([box_x0+30, -70, z+32]) cube([powerbank[1], powerbank[0], powerbank[2]]);
        translate([front_x-d435[1]-14, -d435[0]/2, z]) cube([d435[1], d435[0], d435[2]]);
    }
}
module mast() {
    cam_back_y = cam_outer_y + gopro[1];
    // mast base flange, 4x M3 into the deck
    color(C_CAMERA) translate([cam_x-18, cam_back_y-8, deck_top_z]) cube([36, 36, 3]);
    for (dx=[-13,13], dy=[-3,23]) m3_head([cam_x+dx, cam_back_y+dy, deck_top_z+3], [0,0,-1]);
    color(C_CAMERA) translate([cam_x-mast_sq/2, cam_back_y, deck_top_z+3])
        cube([mast_sq, mast_sq, cam_lens_z - deck_top_z + 7]);
    translate([cam_x, cam_back_y, cam_lens_z]) rotate([cam_tilt,0,0])
        translate([-gopro[0]/2, -gopro[1], -gopro[2]/2]) {
            color("#202020") cube(gopro);
            color(C_CAMERA) translate([gopro[0]*0.3, -2, gopro[2]*0.5]) rotate([90,0,0]) cylinder(d=18, h=2, center=true);
        }
}
// WHAT : Bumper mount arms, 2x 4 mm aluminium flat bar.
// WHY  : Carry the crop guard out in front of the front axle. They hang from
//        the front shock hoop (frame) and pass ABOVE the steered tyres.
// JOINS: Underside of the front hoop with 2x M3 each; guard bracket 2x M3.
// WHAT : Crop guard, 3D-printed PETG curved shield, 5 mm wall.
// WHY  : Pushes wheat leaves aside smoothly ahead of the rover.
// JOINS: Two printed L-brackets on its back face, each 2x M3 to the arms.
module bumper() {
    cx = front_x - guard_R;
    xg = cx + sqrt(pow(guard_R-5, 2) - pow(bumper_arm_y, 2));   // guard back face at the arm line
    az = hoop_top_z;                                              // arm sits on top of the hoop
    for (s=[-1,1]) {
        color(C_FRAME) translate([hoop_x1 - 14, s*bumper_arm_y - 4, az]) cube([xg - hoop_x1 + 14, 8, bumper_arm_t]);
        for (dx=[-10,-4]) m3_head([hoop_x1 + dx, s*bumper_arm_y, az + bumper_arm_t], [0,0,-1]);
        color(C_PROTECT) translate([xg - 12, s*bumper_arm_y - 5, guard_top_z - 10]) cube([12, 10, az - (guard_top_z - 10)]);  // L-bracket
        for (dx=[-8,-3]) m3_head([xg + dx, s*bumper_arm_y, az + bumper_arm_t], [0,0,-1]);
    }
    color(C_PROTECT, 0.9)
    translate([0,0,guard_bot_z]) linear_extrude(guard_top_z - guard_bot_z)
        intersection() {
            difference() { translate([cx,0]) circle(r=guard_R, $fn=120); translate([cx,0]) circle(r=guard_R-5, $fn=120); }
            translate([cx, -guard_halfw]) square([guard_R+1, 2*guard_halfw]);
        }
}
module envelope() {
    %for (s=[-1,1]) translate([-200, s*max_width/2 - (s>0?0:1), 0]) cube([400, 1, 320]);
}

// =====================================================================
//  COLOUR LEGEND
// =====================================================================
legend_items = [
    [C_FRAME, "Frame"], [C_FASTENER, "Fasteners / links"], [C_SUSP, "Suspension"],
    [C_SPRING, "Shock springs"], [C_DRIVE, "Drivetrain"], [C_STEER, "Steering"],
    [C_WHEEL, "Wheels"], [C_ELEC, "Electronics"], [C_BATT, "Battery"],
    [C_WIRE_PWR, "Wire: power +"], [C_WIRE_GND, "Wire: ground"], [C_WIRE_SIG, "Wire: signal"],
    [C_DECK, "Deck / body mounts"], [C_ENCL, "Enclosure"], [C_CAMERA, "Camera"],
    [C_PROTECT, "Protection"], [C_PHASE2, "Phase 2 (reserved)"]
];
module legend(origin=[-190, -230, 0], step=14) {
    for (i=[0:len(legend_items)-1]) translate(origin + [0, -i*step, 0]) {
        color(legend_items[i][0]) cube([10, 10, 2]);
        color("Black") translate([14, 1, 0]) linear_extrude(1) text(legend_items[i][1], size=8);
    }
}

// =====================================================================
//  ASSEMBLY
// =====================================================================
if (show_frame)       frame();
if (show_suspension)  suspension();
if (show_wheels)      wheels();
if (show_drivetrain)  drivetrain_placeholder();
if (show_steering)    steering();
if (show_battery)     battery();
if (show_deck)        { deck(); body_posts(); }
if (show_box)         box();
if (show_electronics) electronics();
if (show_phase2)      phase2();
if (show_mast)        mast();
if (show_bumper)      bumper();
if (show_envelope)    envelope();
if (show_legend)      legend();

// =====================================================================
//  ATTACHMENT REGISTER – every part, what holds it, how, and where.
//  [part, attached to, how, point (world mm, ride height, straight ahead)]
//  The point is the screw / joint location. The floating-parts check
//  confirms each point touches BOTH parts. show_attach=1 marks them.
// =====================================================================
show_attach = 0;
function fa_pt(p) = fa_world(p);
attach_list = [
  ["rail_L",          "crossmember_rear", "2x M3 through web",          [xmember_x[0],  rail_y-rail_t, rail_z0+9]],
  ["rail_R",          "crossmember_rear", "2x M3 through web",          [xmember_x[0], -rail_y+rail_t, rail_z0+9]],
  ["crossmember_mid", "rail_L",           "2x M3 through top flange",   [xmember_x[1],  25, rail_z1]],
  ["crossmember_mid", "rail_R",           "2x M3 through top flange",   [xmember_x[1], -25, rail_z1]],
  ["crossmember_front","rail_L",          "2x M3 through top flange",   [xmember_x[2],  25, rail_z1]],
  ["crossmember_front","rail_R",          "2x M3 through top flange",   [xmember_x[2], -25, rail_z1]],
  ["battery_floor",   "rail_L",           "2x M3 csk under flange",     [0,  25, rail_z0]],
  ["battery_floor",   "rail_R",           "2x M3 csk under flange",     [0, -25, rail_z0]],
  ["battery",         "battery_floor",    "sits on floor (strap: step 7)", [0, 0, rail_z0]],
  ["tower_FL",        "rail_L",           "2x M3 through web",          [tower_x(1),   rail_y, rail_z0+15]],
  ["tower_FR",        "rail_R",           "2x M3 through web",          [tower_x(1),  -rail_y, rail_z0+15]],
  ["tower_RL",        "rail_L",           "2x M3 through web",          [tower_x(-1),  rail_y, rail_z0+15]],
  ["tower_RR",        "rail_R",           "2x M3 through web",          [tower_x(-1), -rail_y, rail_z0+15]],
  ["hoop_front",      "tower_FL",         "2x M3",                      [tower_x(1),   rail_y+2, shock_top_z+6]],
  ["hoop_front",      "tower_FR",         "2x M3",                      [tower_x(1),  -rail_y-2, shock_top_z+6]],
  ["hoop_rear",       "tower_RL",         "2x M3",                      [tower_x(-1),  rail_y+2, shock_top_z+6]],
  ["hoop_rear",       "tower_RR",         "2x M3",                      [tower_x(-1), -rail_y-2, shock_top_z+6]],
  ["clevis_FL",       "battery_floor",    "M3 into floor",              [ lower_ch_x,  lower_link_y, rail_z0-floor_t]],
  ["clevis_RR",       "battery_floor",    "M3 into floor",              [-lower_ch_x, -lower_link_y, rail_z0-floor_t]],
  ["upper_mount_F",   "crossmember_front","M3 into plate",              [ upper_ch_x_f,  upper_ch_y, rail_z1+xplate_t]],
  ["upper_mount_R",   "crossmember_mid",  "M3 into plate",              [-upper_ch_x_r, -upper_ch_y, rail_z1+xplate_t]],
  ["link_lower_FL",   "clevis_FL",        "rod end, M3 cross-bolt",     [ lower_ch_x,  lower_link_y, lower_ch_z]],
  ["link_lower_FL",   "axle_front",       "rod end, M3 bolt",           apose( wheelbase/2, [0,  lower_link_y, lower_ax_dz], 0, 0)],
  ["link_upper_FL",   "upper_mount_F",    "rod end, M3 bolt",           [ upper_ch_x_f, upper_ch_y, rail_z1+xplate_t+3]],
  ["link_upper_FL",   "axle_front",       "rod end, M3 bolt",           apose( wheelbase/2, [0,  upper_ax_y, upper_ax_dz], 0, 0)],
  ["shock_FL",        "hoop_front",       "M3 bolt through top eye",    shock_top( 1, 1)],
  ["shock_FL",        "axle_front",       "M3 bolt through lower eye",  apose( wheelbase/2, [shock_ax_dx, shock_ax_y, shock_ax_dz], 0, 0)],
  ["shock_RR",        "hoop_rear",        "M3 bolt through top eye",    shock_top(-1,-1)],
  ["shock_RR",        "axle_rear",        "M3 bolt through lower eye",  apose(-wheelbase/2, [0, -shock_ax_y, shock_ax_dz], 0, 0)],
  ["knuckle_L",       "axle_front",       "2 kingpin screws (C-hub)",   [wheelbase/2,  kp_y, axle_z + kp_dz - 2.5]],
  ["knuckle_R",       "axle_front",       "2 kingpin screws (C-hub)",   [wheelbase/2, -kp_y, axle_z - kp_dz + 2.5]],
  ["wheel_FL",        "knuckle_L",        "12 mm hex + M4 nut",         [wheelbase/2,  track/2 + tyre_w/2 - 12, axle_z]],
  ["wheel_RR",        "axle_rear",        "12 mm hex + M4 nut",         [-wheelbase/2, -(track/2 + tyre_w/2 - 12), axle_z]],
  ["tie_rod",         "knuckle_L",        "M3 rod-end ball",            fa_pt(arm_end_local( 1))],
  ["tie_rod",         "knuckle_R",        "M3 rod-end ball",            fa_pt(arm_end_local(-1))],
  ["servo_mount",     "axle_front",       "2x M3 to axle lugs",         fa_pt([18, 19.5, 4])],
  ["servo",           "servo_mount",      "4x M3 through tabs",         fa_pt([servo_dx+5, servo[0]/2+3, servo_dz+servo[2]-14])],
  ["drag_link",       "servo",            "M3 ball on horn",            fa_pt(horn_end() + [0,0,1.5])],
  ["drag_link",       "knuckle_L",        "M3 rod-end ball",            fa_pt(drag_tip_local() + [0,0,2])],
  ["post_FL",         "hoop_front",       "M3 x 6 from below",          [post_xy[0][0], post_xy[0][1], hoop_top_z]],
  ["post_RR",         "hoop_rear",        "M3 x 6 from below",          [post_xy[3][0], post_xy[3][1], hoop_top_z]],
  ["deck",            "post_FL",          "M3 x 8 from above",          [post_xy[0][0]+2.4, post_xy[0][1], deck_bot_z]],
  ["deck",            "post_RR",          "M3 x 8 from above",          [post_xy[3][0]+2.4, post_xy[3][1], deck_bot_z]],
  ["box",             "deck",             "4 tabs, M3 into deck",       [box_x0+10, box_w/2+4, deck_top_z]],
  ["estop",           "box",              "22 mm panel nut in lid",     [box_x0+30, 40, deck_top_z+box_h]],
  ["mast",            "deck",             "base flange, 4x M3",         [cam_x, cam_outer_y+gopro[1]+10, deck_top_z]],
  ["camera",          "mast",             "back face on mast (tilt bracket: step 10)", [cam_x, cam_outer_y+gopro[1], cam_lens_z]],
  ["bumper_arm_L",    "hoop_front",       "2x M3",                      [hoop_x1-7,  bumper_arm_y, hoop_top_z]],
  ["guard_bracket_L", "bumper_arm_L",     "2x M3",                      [front_x - guard_R + sqrt(pow(guard_R-5,2)-pow(bumper_arm_y,2)) - 6, bumper_arm_y, hoop_top_z]],
  ["guard",           "guard_bracket_L",  "printed L-bracket, glued + M3", [front_x - guard_R + sqrt(pow(guard_R-5,2)-pow(bumper_arm_y,2)) + 0.5, bumper_arm_y, guard_top_z - 5]],
  // ---- known gaps, filled in later steps ----
  ["motor (placeholder)",       "NOTHING", "motor mount + gearbox in step 3", [-30, 0, rail_z1+20]],
  ["driveshafts (placeholder)", "NOTHING", "U-joints to gearbox in step 3",   [-30, 0, rail_z1+10]],
  ["ESC/ESP32/buck (placeholders)", "deck", "resting only – standoffs/velcro in step 7", [box_x0+5, -70, deck_top_z]]
];
if (show_attach) for (a = attach_list)
    color(a[1]=="NOTHING" ? "Red" : "Magenta") translate(a[3]) sphere(d=7, $fn=16);

// =====================================================================
//  DIMENSION ANNOTATIONS (preview images only)
// =====================================================================
dim_col = "Black"; dim_t = 1.2; txt = 9;
module dline(a, b) color(dim_col) hull() { translate(a) sphere(d=dim_t, $fn=8); translate(b) sphere(d=dim_t, $fn=8); }
module dtext(p, t, r=[0,0,0], h="center") color(dim_col) translate(p) rotate(r) linear_extrude(0.5) text(t, size=txt, halign=h, valign="center");
module dims() {
    W = track + tyre_w;
    if (dims_view == "top") {
        z = 300;
        dline([-front_x, -W/2-20, z], [front_x, -W/2-20, z]);
        dtext([0, -W/2-34, z], str("Length ", overall_len_wheels, " mm"));
        dline([-front_x-20, -W/2, z], [-front_x-20, W/2, z]);
        dtext([-front_x-34, 0, z], str("Width ", W, " (max ", max_width, ")"), [0,0,90]);
        dline([-wheelbase/2, W/2+20, z], [wheelbase/2, W/2+20, z]);
        dtext([0, W/2+34, z], str("Wheelbase ", wheelbase, " mm"));
        dtext([front_x+12, 0, z], "FRONT >", [0,0,90]);
    }
    if (dims_view == "side") {
        y = -200; r=[90,0,0];
        dline([front_x+25, y, 0], [front_x+25, y, cam_lens_z]);
        dtext([front_x+30, y, cam_lens_z], str("Lens ", cam_lens_z), r, "left");
        dline([front_x+5, y, cam_lens_z], [cam_x, y, cam_lens_z]);
        dtext([front_x+30, y, deck_top_z], str("Deck top ", deck_top_z), r, "left");
        dline([front_x+5, y, deck_top_z], [front_x+25, y, deck_top_z]);
        dtext([front_x+30, y, diff_low_z-6], str("Clearance ", diff_low_z, " (diff)"), r, "left");
        dline([wheelbase/2, y, diff_low_z], [front_x+25, y, diff_low_z]);
        dtext([front_x+30, y, rail_z0+10], str("Frame ", rail_z0), r, "left");
        dline([front_x+5, y, rail_z0], [front_x+25, y, rail_z0]);
        dline([-front_x-25, y, 0], [-front_x-25, y, 285]);
        dtext([-front_x-30, y, 285], "Max height 285", r, "right");
        dtext([-front_x-30, y, 140], str("Wheel ", wheel_dia), r, "right");
        dline([-front_x-25, y, 0], [front_x+25, y, 0]);
        dtext([0, y, -14], "< REAR          ground          FRONT >", r);
    }
    if (dims_view == "front") {
        x = 250; r=[90,0,90];
        dline([x, -W/2, -12], [x, W/2, -12]);
        dtext([x, 0, -26], str("Width ", W, " mm"), r);
        dline([x, -max_width/2, 0], [x, -max_width/2, 300]);
        dline([x,  max_width/2, 0], [x,  max_width/2, 300]);
        dtext([x, 0, 300], "200 mm limit", r);
        dtext([x, -W/2-10, cam_lens_z+40], "RIGHT", r);
        dtext([x,  W/2+10, cam_lens_z+40], "LEFT", r);
    }
}
dims();

// =====================================================================
//  CHECKS (printed in the console)
// =====================================================================
function wheel_travel(bump, roll, side) = bump + side*(track/2)*sin(roll);
for (ax=[["front", front_bump, front_roll], ["rear", rear_bump, rear_roll]], sd=[-1,1]) {
    t = wheel_travel(ax[1], ax[2], sd);
    if (t > susp_bump_max || t < -susp_droop_max)
        echo(str("WARNING: ", ax[0], (sd>0?" left":" right"), " wheel travel ", round(t),
                 " mm is outside the shock range (+", susp_bump_max, "/-", susp_droop_max, ")."));
}
for (sd=[-1,1]) {
    t = wheel_travel(front_bump, front_roll, sd);
    if (abs(steer_ang(sd)) > 10 && sign(steer)==sd && t > 20)
        echo(str("WARNING: ", sd>0?"left":"right", " front wheel is lifted ", round(t), " mm AND steered ", round(steer_ang(sd)),
                 " deg the same way – above ~10 deg its tyre can touch the front shock. Limit lock when flexed."));
}
if (abs(steer) > steer_max) echo(str("WARNING: steer ", steer, " exceeds full lock ", steer_max, " deg"));
echo(str("Ground clearance at diff = ", diff_low_z, " mm (spec >= 50)"));
echo(str("Frame underside          = ", rail_z0, " mm"));
echo(str("Overall length (wheels)  = ", overall_len_wheels, " mm"));
echo(str("Wheelbase                = ", wheelbase, " mm"));
echo(str("Width outside tyres      = ", track + tyre_w, " mm"));
echo(str("Camera X position        = ", round(cam_x*10)/10, " mm (front at ", front_x, ")"));
