"""The showrunners at the other desks: a seated figure leaning over a desk,
with an "idle" loop (a slow lean in and out, and a glance along the wall) and
a "slump" loop for a desk that has been cancelled (folded over the desk,
head down, with a long slow sigh).

Three versions are exported to assets/models/showrunners/:
  generic.glb  a figure in a dark suit, for desks whose owner you don't know;
  wendell.glb  Desk 02: bald, a green cardigan, hunched after thirty-one years;
  dana.glb     Desk 05: upright, a plum suit, a sharp dark haircut.

The model is the person only (the chair is built in the room), sitting with
their hips at the pivot's height. Run from the repo root:

    /Applications/Blender.app/Contents/MacOS/Blender -b \
        --python tools/blender/showrunner.py
"""

import os
import sys

sys.path.append(os.path.dirname(__file__))

import placeholder_common as common  # noqa: E402

# Seat height: where the hips sit above the floor.
SEAT = 0.5

VERSIONS = {
    "generic": {"suit": (0.13, 0.12, 0.17), "skin": (0.20, 0.18, 0.22), "hair": (0.08, 0.07, 0.10), "lean": 6, "haircut": "short"},
    "wendell": {"suit": (0.33, 0.42, 0.30), "skin": (0.80, 0.66, 0.55), "hair": None, "lean": 20, "haircut": "none"},
    "dana": {"suit": (0.45, 0.16, 0.33), "skin": (0.86, 0.71, 0.59), "hair": (0.12, 0.07, 0.10), "lean": 2, "haircut": "bob"},
}


def build(name, look):
    common.reset_scene()
    suit = common.material("Suit", look["suit"])
    skin = common.material("Skin", look["skin"])
    dark = common.material("Trousers", tuple(c * 0.55 for c in look["suit"]))
    root = common.empty("Showrunner")

    # Legs: thighs forward along the seat, shins down to the floor. They
    # don't move, so they hang off the root.
    for side in (-1, 1):
        common.part("cube", "Thigh", dark, root, (side * 0.09, -0.17, SEAT), scale=(0.11, 0.38, 0.12), size=1)
        common.part("cube", "Shin", dark, root, (side * 0.09, -0.34, SEAT * 0.5), scale=(0.1, 0.1, SEAT), size=1)
        common.part("cube", "Shoe", dark, root, (side * 0.09, -0.4, 0.035), scale=(0.1, 0.2, 0.07), size=1)

    # Everything above the hips leans and turns as one.
    torso = common.empty("Torso", root, (0.0, 0.0, SEAT))
    common.part("cylinder", "Body", suit, torso, (0.0, 0.0, 0.29), radius=0.17, depth=0.56, vertices=12)
    common.part("sphere", "Shoulders", suit, torso, (0.0, 0.0, 0.52), scale=(1.25, 0.8, 0.5), radius=0.17, segments=12, ring_count=8)
    common.part("cylinder", "Neck", skin, torso, (0.0, -0.01, 0.62), radius=0.05, depth=0.08, vertices=8)
    common.part("sphere", "Head", skin, torso, (0.0, -0.02, 0.75), radius=0.115, segments=14, ring_count=10)
    for side in (-1, 1):
        # Upper arms down from the shoulders, forearms out onto the desk.
        common.part("cube", "UpperArm", suit, torso, (side * 0.21, -0.05, 0.4), scale=(0.08, 0.1, 0.28), rotation=common.radians(-20, 0, 0), size=1)
        common.part("cube", "Forearm", suit, torso, (side * 0.19, -0.24, 0.27), scale=(0.075, 0.3, 0.075), size=1)
        common.part("sphere", "Hand", skin, torso, (side * 0.18, -0.4, 0.27), radius=0.045, segments=8, ring_count=6)
    if look["haircut"] == "short":
        hair = common.material("Hair", look["hair"])
        common.part("sphere", "Hair", hair, torso, (0.0, 0.0, 0.79), scale=(1.0, 1.0, 0.75), radius=0.12, segments=12, ring_count=8)
    elif look["haircut"] == "bob":
        hair = common.material("Hair", look["hair"])
        common.part("sphere", "Hair", hair, torso, (0.0, 0.01, 0.8), scale=(1.05, 1.05, 0.7), radius=0.125, segments=12, ring_count=8)
        common.part("cube", "Bob", hair, torso, (0.0, 0.07, 0.72), scale=(0.26, 0.1, 0.2), size=1)

    # Idle: lean toward the monitors, settle back, glance along the wall.
    lean = look["lean"]
    common.keyframe_action(torso, "idle", "rotation_euler", [
        (0.0, common.radians(lean, 0, 0)),
        (1.6, common.radians(lean + 7, 0, 4)),
        (3.0, common.radians(lean + 2, 0, -3)),
        (4.4, common.radians(lean + 9, 0, -14)),
        (5.4, common.radians(lean + 4, 0, 6)),
        (7.0, common.radians(lean, 0, 0)),
    ])
    # Slump: cancelled. Folded over the desk, head turned on the arms,
    # breathing out slowly.
    common.keyframe_action(torso, "slump", "rotation_euler", [
        (0.0, common.radians(52, 0, 9)),
        (2.2, common.radians(56, 0, 11)),
        (4.6, common.radians(52, 0, 9)),
    ])
    torso.rotation_euler = common.radians(lean, 0, 0)
    common.export_glb(os.path.join("showrunners", "%s.glb" % name))


for version_name, version_look in VERSIONS.items():
    build(version_name, version_look)
