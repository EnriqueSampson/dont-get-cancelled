"""A contestant: the figure the stage draws (scripts/ui/panels/stage_view.gd),
as a model. A boiler suit with a white bib for their number, darker legs, a
big round head, and one of three haircuts or none.

One file, assets/models/contestants/contestant.glb, serves every contestant.
The colours are not baked in: the parts keep materials named Suit, Legs,
Sleeve, Skin, Hair, Bib, Ink and White, and the game recolours them per
contestant (scripts/models/contestant_figure.gd). The haircuts (Hair0, Hair1,
Hair2) and the faces (FaceCalm, FaceLow, FaceScared, FaceStare, FaceOut,
FaceDead) are all in the file, and the game shows one of each.

Animations: idle, walk, run, brace (arms up while a roll spins), hit, low
(badly hurt), brink (on their knees at 1 HP), death, cheer, still.

Run from the repo root:

    /Applications/Blender.app/Contents/MacOS/Blender -b \
        --python tools/blender/contestant.py
"""

import math
import os
import sys

import bpy

sys.path.append(os.path.dirname(__file__))

import placeholder_common as common  # noqa: E402

# The drawn figure is about 100 units tall; one of its units, in metres.
U = 0.018
HEAD = 12.0


def u(x, y, z):
    return (x * U, y * U, z * U)


def smooth(obj):
    for polygon in obj.data.polygons:
        polygon.use_smooth = True
    return obj


def on_face(x, z, proud=0.0):
    """A point on the front of the head (the head's own space), `proud` units
    out from the surface."""
    return u(x, -(math.sqrt(HEAD * HEAD - x * x - z * z) + proud), z)


def build():
    common.reset_scene()
    suit = common.material("Suit", (1.0, 0.54, 0.24))
    legs = common.material("Legs", (0.55, 0.3, 0.13))
    sleeve = common.material("Sleeve", (0.85, 0.46, 0.2))
    skin = common.material("Skin", (0.85, 0.64, 0.47))
    hair = common.material("Hair", (0.17, 0.11, 0.09))
    bib = common.material("Bib", (0.96, 0.93, 1.0))
    ink = common.material("Ink", (0.03, 0.02, 0.05))
    white = common.material("White", (1.0, 1.0, 1.0))

    root = common.empty("Contestant")
    # The whole figure, with its pivot at the feet: knocked back, toppled.
    body = common.empty("Body", root)
    rest = {body: (0.0, 0.0, 0.0)}

    pivots = {}
    for name, side in (("L", -1), ("R", 1)):
        leg = common.empty("Leg" + name, body, u(side * 6, 0, 30))
        common.part("cube", "Thigh", legs, leg, u(0, 0, -7.5), scale=u(8, 9, 15), size=1)
        knee = common.empty("Knee" + name, leg, u(0, 0, -15))
        common.part("cube", "Shin", legs, knee, u(0, 0, -7.5), scale=u(8, 9, 15), size=1)
        common.part("cube", "Shoe", ink, knee, u(0, -1, -13.5), scale=u(8.6, 11, 3), size=1)
        pivots["leg" + name] = leg
        pivots["knee" + name] = knee
        rest[leg] = u(side * 6, 0, 30)
        rest[knee] = u(0, 0, -15)

    torso = common.empty("Torso", body, u(0, 0, 30))
    rest[torso] = u(0, 0, 30)
    common.part("cube", "Chest", suit, torso, u(0, 0, 20), scale=u(26, 15, 40), size=1)
    common.part("cube", "Number", bib, torso, u(0, -7.6, 25.5), scale=u(14, 1, 13), size=1)
    for name, side in (("L", -1), ("R", 1)):
        arm = common.empty("Arm" + name, torso, u(side * 16.5, 0, 38))
        common.part("cube", "Sleeve", sleeve, arm, u(0, 0, -10), scale=u(6.5, 7.5, 22), size=1)
        smooth(common.part("sphere", "Hand", skin, arm, u(0, 0, -23.5), radius=3.6 * U, segments=10, ring_count=6))
        pivots["arm" + name] = arm
        rest[arm] = u(side * 16.5, 0, 38)

    head = common.empty("Head", torso, u(0, 0, 53))
    rest[head] = u(0, 0, 53)
    smooth(common.part("sphere", "Skull", skin, head, (0, 0, 0), radius=HEAD * U, segments=20, ring_count=12))

    # Haircuts. The game shows one, or none.
    def cap(parent, flatten, raise_by):
        return smooth(common.part("sphere", "Cap", hair, parent, u(0, 1.5, raise_by), scale=(1.0, 1.0, flatten), radius=12.7 * U, segments=18, ring_count=10))

    flat_top = common.empty("Hair0", head)
    cap(flat_top, 0.62, 5.5)
    topknot = common.empty("Hair1", head)
    cap(topknot, 0.5, 6.5)
    smooth(common.part("sphere", "Bun", hair, topknot, u(0, 1, 14.5), radius=5.5 * U, segments=12, ring_count=8))
    long_hair = common.empty("Hair2", head)
    cap(long_hair, 0.62, 5.5)
    common.part("cube", "Curtain", hair, long_hair, u(0, 8, -4), scale=u(25, 8, 26), size=1)

    # Faces. The game shows one.
    def eye(parent, side, radius, mat=ink, proud=0.0):
        return smooth(common.part("sphere", "Eye", mat, parent, on_face(side * 5, 2, proud), scale=(1.0, 0.35, 1.0), radius=radius * U, segments=10, ring_count=6))

    def bar(parent, x, z, width, tilt):
        return common.part("cube", "Line", ink, parent, on_face(x, z, 0.2), scale=u(width, 1.2, 1.3), rotation=common.radians(0, tilt, 0), size=1)

    calm = common.empty("FaceCalm", head)
    low = common.empty("FaceLow", head)
    scared = common.empty("FaceScared", head)
    stare = common.empty("FaceStare", head)
    out = common.empty("FaceOut", head)
    dead = common.empty("FaceDead", head)
    for side in (-1, 1):
        eye(calm, side, 1.8)
        eye(low, side, 1.8)
        eye(scared, side, 2.8)
        eye(stare, side, 3.6, white)
        eye(stare, side, 1.4, ink, 0.9)
        bar(out, side * 5, 2, 4.5, 0)
        bar(dead, side * 5, 2, 5.5, 45)
        bar(dead, side * 5, 2, 5.5, -45)
    bar(calm, 0, -6, 7, 0)
    bar(low, 0, -6, 8, 12)
    bar(stare, 0, -6, 7, 0)
    bar(out, 0, -6, 5, 0)
    bar(dead, 0, -6, 6, 0)
    smooth(common.part("sphere", "Mouth", ink, scared, on_face(0, -6), scale=(1.0, 0.35, 1.0), radius=2.6 * U, segments=10, ring_count=6))

    animate(body, torso, head, pivots, rest)
    common.export_glb(os.path.join("contestants", "contestant.glb"), bake_colors=False, merge_tracks=True)


def animate(body, torso, head, pivots, rest):
    leg_l, leg_r = pivots["legL"], pivots["legR"]
    knee_l, knee_r = pivots["kneeL"], pivots["kneeR"]
    arm_l, arm_r = pivots["armL"], pivots["armR"]

    def rot(x, y=0, z=0):
        return {"rot": (x, y, z)}

    def at(obj, x=0.0, y=0.0, z=0.0, turn=(0, 0, 0)):
        base = rest[obj]
        return {"loc": (base[0] + x * U, base[1] + y * U, base[2] + z * U), "rot": turn}

    def make(name, keys):
        common.pose_action(name, keys, rest)

    make("still", [(0.0, {}), (0.2, {})])

    # Breathing, and a small sway of the arms.
    make("idle", [
        (0.0, {}),
        (1.3, {body: at(body, z=1.4), torso: rot(1.5), head: rot(-2), arm_l: rot(0, 0, 0), arm_r: rot(2)}),
        (2.6, {}),
    ])

    def stride(swing, bend, arms, lean, bob):
        left = {leg_l: rot(-swing), leg_r: rot(swing), knee_r: rot(bend), arm_l: rot(arms), arm_r: rot(-arms), torso: rot(lean)}
        right = {leg_l: rot(swing), leg_r: rot(-swing), knee_l: rot(bend), arm_l: rot(-arms), arm_r: rot(arms), torso: rot(lean)}
        passing = {body: at(body, z=bob), torso: rot(lean), knee_l: rot(bend * 0.4), knee_r: rot(bend * 0.4)}
        return left, passing, right

    left, passing, right = stride(26, 22, 22, 3, 2.5)
    make("walk", [(0.0, left), (0.15, passing), (0.3, right), (0.45, passing), (0.6, left)])
    left, passing, right = stride(42, 50, 48, 17, 4.0)
    make("run", [(0.0, left), (0.1, passing), (0.2, right), (0.3, passing), (0.4, left)])

    # Arms over the head, leaning away, shaking: the reel is spinning on them.
    def braced(shake):
        return {body: at(body, x=shake), torso: rot(-7), head: rot(9), arm_l: rot(-160, -14), arm_r: rot(-160, 14), knee_l: rot(8), knee_r: rot(8), leg_l: rot(-6), leg_r: rot(-6)}

    make("brace", [(0.0, braced(-0.7)), (0.06, braced(0.7)), (0.12, braced(-0.7)), (0.18, braced(0.7)), (0.24, braced(-0.7))])

    # Knocked back, arms flung up, and back to standing.
    make("hit", [
        (0.0, {}),
        (0.07, {body: at(body, y=6, turn=(-17, 0, 0)), head: rot(-14), arm_l: rot(-150, -20), arm_r: rot(-140, 20)}),
        (0.24, {body: at(body, y=4, turn=(-8, 0, 0)), head: rot(-4), arm_l: rot(-70, -10), arm_r: rot(-60, 10)}),
        (0.5, {}),
    ])

    # Badly hurt: hunched, one arm across the stomach.
    def hunched(sag):
        return {body: at(body, z=-sag), torso: rot(16 + sag), head: rot(10), arm_l: rot(-16), arm_r: rot(-58, 0, -30), knee_l: rot(10), knee_r: rot(10), leg_l: rot(-8), leg_r: rot(-8)}

    make("low", [(0.0, hunched(0.0)), (1.0, hunched(1.5)), (2.0, hunched(0.0))])

    # 1 HP: on their knees, trembling.
    def kneeling(shake):
        return {body: at(body, x=shake, z=-10), knee_l: rot(92), knee_r: rot(92), torso: rot(20), head: rot(12), arm_l: rot(-22, 6), arm_r: rot(-22, -6)}

    make("brink", [(0.0, kneeling(-0.5)), (0.08, kneeling(0.5)), (0.16, kneeling(-0.5)), (0.24, kneeling(0.5)), (0.32, kneeling(-0.5))])

    # Topples sideways and settles with a small bounce.
    def fallen(angle, lift):
        return {body: at(body, z=lift, turn=(0, angle, 0)), arm_l: rot(-35), arm_r: rot(25), head: rot(0, 0, 0), leg_r: rot(-14), knee_r: rot(20)}

    make("death", [(0.0, {}), (0.12, fallen(18, 2)), (0.42, fallen(90, 16)), (0.52, fallen(80, 18)), (0.62, fallen(88, 16))])

    # Still alive: both arms up, and a hop.
    def cheering(hop):
        return {body: at(body, z=hop), arm_l: rot(-168, -18), arm_r: rot(-168, 18), head: rot(-8), knee_l: rot(6 if hop == 0 else 0), knee_r: rot(6 if hop == 0 else 0)}

    make("cheer", [(0.0, cheering(0)), (0.25, cheering(6)), (0.5, cheering(0))])


build()
