include <../cad/agropilot_rover.scad>
show_frame=0; show_suspension=0; show_wheels=0; show_drivetrain=0; show_steering=0; show_battery=0; show_deck=0; show_box=0; show_electronics=0; show_phase2=0; show_mast=0; show_bumper=0;
module linkage() { suspension_corner(wheelbase/2, front_bump, front_roll); suspension_corner(-wheelbase/2, rear_bump, rear_roll); }
module fixed() { frame(); susp_mounts(); shock_hoop(); battery(); bumper(); body_posts(); deck(); box(); }
module steer_links() { front_axle_frame() {
  rod(knuckle_pt(arm_end_local(1),1), knuckle_pt(arm_end_local(-1),-1), 5);
  rod(horn_end()+[0,0,1.5], knuckle_pt(drag_tip_local()+[0,0,5],1), 5); } }
module servo_m() front_axle_frame() servo_and_mount();
if (test=="wheels_vs_fixed")  intersection(){ wheels(); fixed(); }
if (test=="wheels_vs_links")  intersection(){ wheels(); linkage(); }
if (test=="wheels_vs_steer")  intersection(){ wheels(); union(){ steer_links(); servo_m(); } }
if (test=="steer_vs_links")   intersection(){ union(){ steer_links(); servo_m(); } linkage(); }
if (test=="steer_vs_fixed")   intersection(){ union(){ steer_links(); servo_m(); } fixed(); }
if (test=="axle_vs_fixed")    intersection(){ axle_assembly(wheelbase/2, front_bump, front_roll); axle_assembly(-wheelbase/2, rear_bump, rear_roll); fixed(); }
