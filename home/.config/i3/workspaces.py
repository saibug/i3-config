#!/usr/bin/python3
"""Put workspaces 1-5 on the external monitor and 6-10 on the laptop panel."""
import json, subprocess, time

def msg(*a):
    return subprocess.run(["i3-msg", *a], capture_output=True, text=True, timeout=5).stdout
def get(kind):
    return json.loads(msg("-t", kind))

# give i3 a moment to notice screens that were just switched on
for _ in range(10):
    names = [o["name"] for o in get("get_outputs") if o["active"]]
    laptop = next((n for n in names if n.startswith("eDP")), None)
    external = next((n for n in names if not n.startswith("eDP")), None)
    if laptop and external:
        break
    time.sleep(0.3)
else:
    raise SystemExit(0)  # one screen only: nothing to place

before = get("get_workspaces")
moved = False
for w in before:
    target = external if 1 <= w["num"] <= 5 else laptop if 6 <= w["num"] <= 10 else None
    if target and w["output"] != target:
        msg(f'workspace --no-auto-back-and-forth number {w["num"]}; move workspace to output {target}')
        moved = True
if moved:
    # show again what was visible, focused workspace last
    for w in sorted((w for w in before if w["visible"] and w["num"] > 0), key=lambda w: w["focused"]):
        msg(f'workspace --no-auto-back-and-forth number {w["num"]}')
