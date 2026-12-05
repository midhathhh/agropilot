# AgroPilot – Under-Canopy Rover CAD

**AgroPilot: Autonomous Under-Canopy Rover for Crop Health Assessment** is a final-year engineering project. A small 4WD rover drives between wheat rows and photographs the lower leaves so a YOLO model can detect **stripe rust (yellow rust)**.

This repository holds the rover's **fully parametric 3D model in OpenSCAD**. It's built like a real hobby-grade RC crawler, and every part is a named module that says what it is, why it's there and how it's attached.

![Frame and suspension](docs/images/frame_and_suspension.png)

## Key numbers

| | Value | Requirement |
|---|---|---|
| Width outside tyres | **180 mm** | ≤ 200 mm (lane between wheat rows) |
| Wheelbase | 220 mm | 220 mm |
| Overall length | 350 mm | – |
| Wheels | 130 × 35 mm | 120–140 mm dia. |
| Ground clearance (lowest point = differential) | **50 mm** | ≥ 50 mm |
| Deck top | 180 mm | ≈ 180 mm |
| Camera lens height (side-facing, right) | 250 mm | 250 mm, tilt ±20° |
| Max height (incl. camera) | 285 mm | < 300 mm |
| Suspension travel | +30 / −20 mm per wheel | one wheel up 30 mm with no contact |
| Steering lock | **25°** inner wheel, Ackermann | see *Known limits* |

## Design overview

- **Frame:** two 30 × 10 mm aluminium C-channel rails in a low-centre-of-gravity (LCG) layout. The rails sit low between the axles and stop short of both, so the axles can never reach them. Joined by a block crossmember and two top-plate crossmembers. All joints use M3 screws.
- **Suspension:** solid front and rear axles, each with a **4-link** setup (two lower links under the frame, two triangulated upper links) and **two coilover oil shocks**. The shocks hang from **shock hoops** bolted to the frame towers, which hold the shock tops inboard so the springs clear the tyres when the axle tilts.
- **Steering:** **C-hub knuckles** turn about vertical kingpins, so the wheels stay upright at lock. Ackermann arms and a low tie rod sit inside the hollow rims. An **axle-mounted MG996R servo** with a short drag link moves with the axle, so suspension travel never changes the steering.
- **Wheels:** tyre with tread, 2.2" style rim open on the inner side, 12 mm hex hub, M4 nut.
- **Body:** 3 mm acrylic deck with a 20 mm M3 grid, carried **only** by four M3 standoffs on the shock hoops. Electronics box, side camera mast and kill switch sit on top.
- **Crop guard:** curved 3D-printed shield on two aluminium arms from the front shock hoop.

![Steering at full lock](docs/images/steering_lock.png)

## Open and use the model

1. Install [OpenSCAD](https://openscad.org) (2021.01 or newer).
2. Open `cad/agropilot_rover.scad`.
3. Every dimension is a named variable at the top of the file. Change one, press **F5**, and the whole model updates.
4. Useful switches:
   - `show_frame`, `show_suspension`, `show_steering`, `show_deck`, … show or hide each system
   - `steer` (−25…25): steering angle
   - `front_bump`, `front_roll`, `rear_bump`, `rear_roll`: pose the suspension
   - `show_legend = 1`: colour legend
   - `show_attach = 1`: mark every joint (magenta) and unattached parts (red)
   - `dims_view = "side"` / `"top"` / `"front"`: labelled dimensions
5. The console prints the clearance, length and width, plus warnings for poses the shocks can't reach.

### Colours by system

<img src="docs/images/colour_legend.png" width="260" alt="Colour legend">

## Checks

The model checks itself:

```bash
python tools/run_checks.py          # everything
python tools/run_checks.py attach   # floating-parts / attachment check
python tools/run_checks.py clash    # collisions at full lock, compression, droop and flex
```

- **Attachment check:** every part is listed in `attach_list` with what holds it and the screw or joint location. The check confirms the joint point touches both parts. Current result: **50/50 joints verified**, with 3 known placeholders flagged. See [docs/attachment_check.md](docs/attachment_check.md).
- **Collision check:** 13 poses × 6 part groups, including full left and right lock combined with full compression and droop, and one wheel lifted 30 mm.

![Attachment points](docs/images/attachment_points.png)

## Known limits

- **Steering lock is 25° (target was 30°).** With a 180 mm track, a steered tyre swings deep inboard. Past 25° it reaches the lower links.
- **When a front wheel is lifted 30 mm and steered the same way, lock is limited to about 10°.** The model prints a warning. Limit the steering in firmware when the suspension is heavily flexed.
- **Clean axle twist is about 14°.** At the full +30/−20 mm travel extreme, a tilted tyre can touch the shock hoop.
- **The 30 mm differential** is needed for 50 mm clearance with 130 mm wheels. Typical RC crawler diffs are 40–45 mm, so a bought axle would need portal hubs or 140 mm wheels.

## Status / roadmap

| Step | Sub-system | Status |
|---|---|---|
| 1 | Chassis frame | ✅ |
| 2 | Suspension (4-link, shocks, flex) | ✅ |
| 3 | Drivetrain: 540 motor, gearbox, U-joint driveshafts | ⏳ placeholder |
| 4 | Ackermann steering | ✅ |
| 5 | Wheels (hub, hex, nut, tread) | ✅ |
| 6 | Body posts and deck | ✅ |
| 7 | Electronics: battery tray and strap, ESC, ESP32-S3, buck, fuse, switch | ⏳ placeholders |
| 8 | Wiring and grommets | ⏳ |
| 9 | Enclosure: removable lid, vents, glands, cutaway | ⏳ |
| 10 | Camera tilt bracket and cable | ⏳ |
| 11 | Skid plate and crop guard | ⏳ guard done |
| – | BOM, wiring diagram, mass and centre of gravity, exploded view | ⏳ |

## Repository layout

```
cad/agropilot_rover.scad     full parametric assembly
docs/attachment_check.md     every part, what holds it, how – and the check result
docs/images/                 renders
tools/run_checks.py          runs the checks headless (needs OpenSCAD on PATH)
tools/check_clashes.scad     collision test harness
tools/check_attachments.scad attachment test harness
.github/workflows/           CI: compiles the model and runs the attachment check on every push
```

## Author

Midhat Fatima (EE-1645)

## License

Released under the MIT License, see [LICENSE](LICENSE). Change it before publishing if your university or sponsor needs something else.
