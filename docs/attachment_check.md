# AgroPilot – floating-parts / attachment check

Every part in `agropilot_rover.scad` and what holds it. Each joint has a point (the screw or rod-end location) in the file's `attach_list`.
The check builds the two parts separately and confirms a 3.2 mm probe at that point touches **both**. `show_attach = 1` marks the points in OpenSCAD.
Checked at ride height, straight ahead. Left/right and front/rear twins use identical geometry, so one of each pair is listed.

| # | Part | Attached to | How | Status |
|---|---|---|---|---|
| 1 | rail_L | crossmember_rear | 2x M3 through web | ✅ verified |
| 2 | rail_R | crossmember_rear | 2x M3 through web | ✅ verified |
| 3 | crossmember_mid | rail_L | 2x M3 through top flange | ✅ verified |
| 4 | crossmember_mid | rail_R | 2x M3 through top flange | ✅ verified |
| 5 | crossmember_front | rail_L | 2x M3 through top flange | ✅ verified |
| 6 | crossmember_front | rail_R | 2x M3 through top flange | ✅ verified |
| 7 | battery_floor | rail_L | 2x M3 csk under flange | ✅ verified |
| 8 | battery_floor | rail_R | 2x M3 csk under flange | ✅ verified |
| 9 | battery | battery_floor | sits on floor (strap: step 7) | ✅ verified |
| 10 | tower_FL | rail_L | 2x M3 through web | ✅ verified |
| 11 | tower_FR | rail_R | 2x M3 through web | ✅ verified |
| 12 | tower_RL | rail_L | 2x M3 through web | ✅ verified |
| 13 | tower_RR | rail_R | 2x M3 through web | ✅ verified |
| 14 | hoop_front | tower_FL | 2x M3 | ✅ verified |
| 15 | hoop_front | tower_FR | 2x M3 | ✅ verified |
| 16 | hoop_rear | tower_RL | 2x M3 | ✅ verified |
| 17 | hoop_rear | tower_RR | 2x M3 | ✅ verified |
| 18 | clevis_FL | battery_floor | M3 into floor | ✅ verified |
| 19 | clevis_RR | battery_floor | M3 into floor | ✅ verified |
| 20 | upper_mount_F | crossmember_front | M3 into plate | ✅ verified |
| 21 | upper_mount_R | crossmember_mid | M3 into plate | ✅ verified |
| 22 | link_lower_FL | clevis_FL | rod end, M3 cross-bolt | ✅ verified |
| 23 | link_lower_FL | axle_front | rod end, M3 bolt | ✅ verified |
| 24 | link_upper_FL | upper_mount_F | rod end, M3 bolt | ✅ verified |
| 25 | link_upper_FL | axle_front | rod end, M3 bolt | ✅ verified |
| 26 | shock_FL | hoop_front | M3 bolt through top eye | ✅ verified |
| 27 | shock_FL | axle_front | M3 bolt through lower eye | ✅ verified |
| 28 | shock_RR | hoop_rear | M3 bolt through top eye | ✅ verified |
| 29 | shock_RR | axle_rear | M3 bolt through lower eye | ✅ verified |
| 30 | knuckle_L | axle_front | 2 kingpin screws (C-hub) | ✅ verified |
| 31 | knuckle_R | axle_front | 2 kingpin screws (C-hub) | ✅ verified |
| 32 | wheel_FL | knuckle_L | 12 mm hex + M4 nut | ✅ verified |
| 33 | wheel_RR | axle_rear | 12 mm hex + M4 nut | ✅ verified |
| 34 | tie_rod | knuckle_L | M3 rod-end ball | ✅ verified |
| 35 | tie_rod | knuckle_R | M3 rod-end ball | ✅ verified |
| 36 | servo_mount | axle_front | 2x M3 to axle lugs | ✅ verified |
| 37 | servo | servo_mount | 4x M3 through tabs | ✅ verified |
| 38 | drag_link | servo | M3 ball on horn | ✅ verified |
| 39 | drag_link | knuckle_L | M3 rod-end ball | ✅ verified |
| 40 | post_FL | hoop_front | M3 x 6 from below | ✅ verified |
| 41 | post_RR | hoop_rear | M3 x 6 from below | ✅ verified |
| 42 | deck | post_FL | M3 x 8 from above | ✅ verified |
| 43 | deck | post_RR | M3 x 8 from above | ✅ verified |
| 44 | box | deck | 4 tabs, M3 into deck | ✅ verified |
| 45 | estop | box | 22 mm panel nut in lid | ✅ verified |
| 46 | mast | deck | base flange, 4x M3 | ✅ verified |
| 47 | camera | mast | back face on mast (tilt bracket: step 10) | ✅ verified |
| 48 | bumper_arm_L | hoop_front | 2x M3 | ✅ verified |
| 49 | guard_bracket_L | bumper_arm_L | 2x M3 | ✅ verified |
| 50 | guard | guard_bracket_L | printed L-bracket, glued + M3 | ✅ verified |
| 51 | motor (placeholder) | NOTHING | motor mount + gearbox in step 3 | ❌ **FLAGGED – not attached** |
| 52 | driveshafts (placeholder) | NOTHING | U-joints to gearbox in step 3 | ❌ **FLAGGED – not attached** |
| 53 | ESC/ESP32/buck (placeholders) | deck | resting only – standoffs/velcro in step 7 | ⚠️ resting only (placeholder) |

## Extra checks

- **Deck support:** the only parts touching the deck underside are the 4 body posts (verified by intersection test). Shocks mount to the shock hoops/towers on the frame, not the deck.
- **Defects found and fixed by this check:** lower-link rod end had no cross-bolt (#22), wheels' stub axles stopped 2 mm short of the hex hubs (#32, #33), servo-mount lugs did not meet the plate (#36). Rear wheels had no axle shaft at all – added.

## Still flagged (fixed in later steps)

| Part | Why | Step |
|---|---|---|
| Motor + gearbox (placeholder) | No motor mount yet | 3 – Drivetrain |
| Driveshafts (placeholder) | No U-joints / gearbox outputs yet | 3 – Drivetrain |
| ESC, ESP32, buck, fuse/switch (placeholder blocks) | Resting on the deck, no standoffs/velcro | 7 – Electronics |
| Battery | Sits on the floor; strap not yet modelled | 7 – Electronics |
| Camera | Fixed to the mast; hinge + locking screw not yet modelled | 10 – Camera |
| Box lid | Box is one piece; removable lid + screws not yet modelled | 9 – Enclosure |
