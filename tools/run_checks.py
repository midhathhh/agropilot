#!/usr/bin/env python3
"""
AgroPilot CAD checks – runs OpenSCAD headless and reports problems.

  python tools/run_checks.py            # all checks
  python tools/run_checks.py attach     # floating-parts / attachment check only
  python tools/run_checks.py clash      # collision check only

Needs OpenSCAD on PATH (Windows: add "C:\\Program Files\\OpenSCAD" and the
script uses openscad.com automatically).

How the checks work
- clash:  for each pose (steering angle, suspension bump, axle roll) the model
          intersects moving parts with everything they could hit. An empty
          intersection = no contact.
- attach: every entry in attach_list (cad/agropilot_rover.scad) gives a part,
          what holds it, and the joint point. A 3.2 mm probe at that point must
          touch BOTH parts, otherwise the part is floating.
"""
import os, re, shutil, subprocess, sys, tempfile
from concurrent.futures import ThreadPoolExecutor

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
MODEL = os.path.join(ROOT, "cad", "agropilot_rover.scad")

def openscad_exe():
    for name in ("openscad.com", "openscad"):
        p = shutil.which(name)
        if p:
            return p
    sys.exit("OpenSCAD not found on PATH.")

EXE = openscad_exe()
FAST = ["-D", "$fn=14", "-D", "spring_turns=2"]

def run(scad, defs):
    out = os.path.join(tempfile.gettempdir(), f"agp_{os.getpid()}_{abs(hash(tuple(defs)))}.stl")
    args = [EXE] + FAST + sum((["-D", d] for d in defs), []) + ["-o", out, scad]
    r = subprocess.run(args, capture_output=True, text=True, timeout=600)
    msg = r.stdout + r.stderr
    if os.path.exists(out):
        os.remove(out)
    if "ERROR" in msg:
        return "ERROR"
    return "empty" if "empty" in msg.lower() else "solid"

# ------------------------------------------------------------------ clash
POSES = [  # steer, front_bump, front_roll
    (0, 0, 0), (25, 0, 0), (-25, 0, 0),
    (25, 30, 0), (-25, 30, 0), (25, -20, 0), (-25, -20, 0),
    (0, 30, 0), (0, -20, 0),
    (0, 15, 11.9), (0, 15, -11.9),          # one front wheel up 30 mm
    (10, 15, 11.9), (-10, 15, -11.9),       # flexed + steered (limit ~10 deg)
]
TESTS = ["wheels_vs_fixed", "wheels_vs_links", "wheels_vs_steer",
         "steer_vs_links", "steer_vs_fixed", "axle_vs_fixed"]

def clash():
    scad = os.path.join(HERE, "check_clashes.scad")
    jobs = [(p, t) for p in POSES for t in TESTS]
    def one(job):
        (s, b, r), t = job
        res = run(scad, [f'test="{t}"', f"steer={s}", f"front_bump={b}", f"front_roll={r}"])
        return job, res
    bad = 0
    with ThreadPoolExecutor(max_workers=os.cpu_count() or 4) as ex:
        for (pose, t), res in ex.map(one, jobs):
            if res != "empty":
                bad += 1
                print(f"  CLASH  steer={pose[0]:>4} bump={pose[1]:>4} roll={pose[2]:>5}  {t}  ({res})")
    print(f"clash: {len(jobs) - bad}/{len(jobs)} clear")
    return bad

# ------------------------------------------------------------------ attach
def attach():
    src = open(MODEL, encoding="utf-8").read()
    blk = src[src.index("attach_list = ["):]
    blk = blk[:blk.index("];")]
    rows = re.findall(r'\["([^"]+)",\s*"([^"]+)",\s*"([^"]+)"', blk)
    scad = os.path.join(HERE, "check_attachments.scad")
    jobs = [(i, w) for i, (p, par, how) in enumerate(rows) if par != "NOTHING" and "placeholder" not in p for w in (0, 1)]
    def one(job):
        i, w = job
        return job, run(scad, [f"idx={i}", f"which={w}"])
    res = {}
    with ThreadPoolExecutor(max_workers=os.cpu_count() or 4) as ex:
        for job, r in ex.map(one, jobs):
            res[job] = r
    bad = 0
    for i, (p, par, how) in enumerate(rows):
        if par == "NOTHING":
            print(f"  FLAG   {p:30s} not attached yet ({how})")
            continue
        if "placeholder" in p:
            print(f"  NOTE   {p:30s} {how}")
            continue
        a, b = res[(i, 0)], res[(i, 1)]
        if not (a == "solid" and b == "solid"):
            bad += 1
            print(f"  FAIL   {p:30s} -> {par:18s} part touches: {a == 'solid'}  holder touches: {b == 'solid'}")
    print(f"attach: {len(jobs)//2 - bad}/{len(jobs)//2} joints verified")
    return bad

if __name__ == "__main__":
    which = sys.argv[1] if len(sys.argv) > 1 else "all"
    fails = 0
    if which in ("all", "attach"): fails += attach()
    if which in ("all", "clash"):  fails += clash()
    sys.exit(1 if fails else 0)
