include <../cad/agropilot_rover.scad>
show_frame=0; show_suspension=0; show_wheels=0; show_drivetrain=0; show_steering=0; show_battery=0; show_deck=0; show_box=0; show_electronics=0; show_phase2=0; show_mast=0; show_bumper=0; show_attach=0;
W_h = 2*(rail_y + tower_t + 6);
module tower(xa,s) translate([tower_x(xa)-tower_w/2, s>0 ? rail_y : -rail_y-tower_t, rail_z0]) cube([tower_w, tower_t, shock_top_z - rail_z0 + 6]);
module hoop(xa) { hx0 = xa>0 ? hoop_x0 : tower_x(xa)-tower_w/2; hx1 = xa>0 ? hoop_x1 : tower_x(xa)+tower_w/2+8;
  translate([hx0, -W_h/2, shock_top_z+6]) cube([hx1-hx0, W_h, hoop_t]);
  for (s=[-1,1]) { t=shock_top(xa,s); translate([t[0]-5, t[1]-1.5, shock_top_z]) cube([10,3,6]); } }
module clevis(xa,s) { lx = sign(xa)*lower_ch_x;
  for (dy=[-6,4]) translate([lx-6, s*lower_link_y+dy, lower_ch_z-4.5]) cube([12,2,rail_z0-floor_t-(lower_ch_z-4.5)]);
  translate([lx-6, s*lower_link_y-6, rail_z0-floor_t-2]) cube([12,12,2]); translate([lx, s*lower_link_y, lower_ch_z]) rotate([90,0,0]) cylinder(d=3, h=14, center=true, $fn=12); }
module upper_mount(xa,s) { uch = xa>0 ? upper_ch_x_f : -upper_ch_x_r; translate([uch-5, s*upper_ch_y-3, rail_z1+xplate_t-0.01]) cube([10,6,6]); }
module axlep(xa) { axle_assembly(xa,0,0); if (xa>0) front_axle_frame() for (s=[-1,1]) translate([4, s>0?17:-22, 0]) cube([18,5,4]); }
module wheelp(xa,s) translate([xa,0,axle_z]) translate([0,s*kp_y,0]) translate([0,s*(track/2-kp_y),0]) wheel_unit(s);
module servo_body() front_axle_frame() { translate([servo_dx,-servo[0]/2,servo_dz]) cube([servo[1],servo[0],servo[2]]);
  translate([servo_dx,-servo[0]/2-7,servo_dz+servo[2]-14]) cube([servo[1],servo[0]+14,2.5]);
  hull(){ translate(horn_pivot()) cylinder(d=10,h=3); translate(horn_end()) cylinder(d=6,h=3);} }
module servo_mountp() front_axle_frame() { for (y=[-servo[0]/2-7, servo[0]/2+3]) translate([servo_dx,y,4]) cube([servo[1],4,servo_dz+servo[2]-14-4]);
  translate([15,-servo[0]/2-7,4]) cube([servo_dx+servo[1]-15, servo[0]+14, 3]); }
module box_shell() { difference(){ translate([box_x0,-box_w/2,deck_top_z]) cube([box_len,box_w,box_h]);
  translate([box_x0+wall_t,-box_w/2+wall_t,deck_top_z-1]) cube([box_len-2*wall_t,box_w-2*wall_t,box_h-wall_t+1]); }
  for (x=[box_x0+10, box_x0+box_len-10], y=[-1,1]) translate([x-6, y>0?box_w/2:-box_w/2-8, deck_top_z]) cube([12,8,3]); }
xg = front_x - guard_R + sqrt(pow(guard_R-5,2)-pow(bumper_arm_y,2));
module part(n) {
  if (n=="rail_L") frame_rail(1);  if (n=="rail_R") frame_rail(-1);
  if (n=="crossmember_rear") crossmember(xmember_x[0], "block");
  if (n=="crossmember_mid") crossmember(xmember_x[1], "plate");
  if (n=="crossmember_front") crossmember(xmember_x[2], "plate");
  if (n=="battery_floor") battery_floor(); if (n=="battery") battery();
  if (n=="tower_FL") tower(1,1); if (n=="tower_FR") tower(1,-1); if (n=="tower_RL") tower(-1,1); if (n=="tower_RR") tower(-1,-1);
  if (n=="hoop_front") hoop(1); if (n=="hoop_rear") hoop(-1);
  if (n=="clevis_FL") clevis(1,1); if (n=="clevis_RR") clevis(-1,-1);
  if (n=="upper_mount_F") upper_mount(1,1); if (n=="upper_mount_R") upper_mount(-1,-1);
  if (n=="link_lower_FL") { la=apose(wheelbase/2,[0,lower_link_y,lower_ax_dz],0,0); lc=[lower_ch_x,lower_link_y,lower_ch_z]; rod(la,lc); eye(la); eye(lc); }
  if (n=="link_upper_FL") { ua=apose(wheelbase/2,[0,upper_ax_y,upper_ax_dz],0,0); uc=[upper_ch_x_f,upper_ch_y,rail_z1+xplate_t+3]; rod(ua,uc); eye(ua); eye(uc); }
  if (n=="axle_front") axlep(wheelbase/2); if (n=="axle_rear") axlep(-wheelbase/2);
  if (n=="shock_FL") coilover(shock_top(1,1), apose(wheelbase/2,[shock_ax_dx,shock_ax_y,shock_ax_dz],0,0));
  if (n=="shock_RR") coilover(shock_top(-1,-1), apose(-wheelbase/2,[0,-shock_ax_y,shock_ax_dz],0,0));
  if (n=="knuckle_L") front_axle_frame() knuckle(1); if (n=="knuckle_R") front_axle_frame() knuckle(-1);
  if (n=="wheel_FL") wheelp(wheelbase/2,1); if (n=="wheel_RR") wheelp(-wheelbase/2,-1);
  if (n=="tie_rod") front_axle_frame() { tl=knuckle_pt(arm_end_local(1),1); tr=knuckle_pt(arm_end_local(-1),-1); rod(tl,tr,5); translate(tl) sphere(d=8); translate(tr) sphere(d=8); }
  if (n=="drag_link") front_axle_frame() { dl=knuckle_pt(drag_tip_local()+[0,0,5],1); rod(horn_end()+[0,0,1.5],dl,5); translate(dl) sphere(d=8); translate(horn_end()+[0,0,1.5]) sphere(d=8); }
  if (n=="servo") servo_body(); if (n=="servo_mount") servo_mountp();
  if (n=="post_FL") translate([post_xy[0][0],post_xy[0][1],hoop_top_z]) cylinder(d=post_d, h=deck_bot_z-hoop_top_z, $fn=6);
  if (n=="post_RR") translate([post_xy[3][0],post_xy[3][1],hoop_top_z]) cylinder(d=post_d, h=deck_bot_z-hoop_top_z, $fn=6);
  if (n=="deck") deck(); if (n=="box") box_shell();
  if (n=="estop") translate([box_x0+30, 40, deck_top_z+box_h]) cylinder(d=estop_d, h=18);
  if (n=="mast") { translate([cam_x-18, cam_outer_y+gopro[1]-8, deck_top_z]) cube([36,36,3]); translate([cam_x-mast_sq/2, cam_outer_y+gopro[1], deck_top_z+3]) cube([mast_sq, mast_sq, cam_lens_z-deck_top_z+7]); }
  if (n=="camera") translate([cam_x, cam_outer_y+gopro[1], cam_lens_z]) translate([-gopro[0]/2,-gopro[1],-gopro[2]/2]) cube(gopro);
  if (n=="bumper_arm_L") translate([hoop_x1-14, bumper_arm_y-4, hoop_top_z]) cube([xg-hoop_x1+14, 8, bumper_arm_t]);
  if (n=="guard_bracket_L") translate([xg-12, bumper_arm_y-5, guard_top_z-10]) cube([12, 10, hoop_top_z-(guard_top_z-10)]);
  if (n=="guard") { cx=front_x-guard_R; translate([0,0,guard_bot_z]) linear_extrude(guard_top_z-guard_bot_z) intersection(){ difference(){ translate([cx,0]) circle(r=guard_R,$fn=120); translate([cx,0]) circle(r=guard_R-5,$fn=120);} translate([cx,-guard_halfw]) square([guard_R+1,2*guard_halfw]); } }
}
intersection() { translate(attach_list[idx][3]) sphere(r=1.6, $fn=12); part(attach_list[idx][which]); }
