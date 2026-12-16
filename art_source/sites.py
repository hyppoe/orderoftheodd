"""The Order's expedition keepsakes, as drawn objects. Anchor (32, 48) is the ground.

    python art_source/sites.py
"""
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).parent))
from world import (Art, spline, plank, pebble, tuft, leaf, INK, STONE, STONE_DARK, STONE_LIT, WOOD, WOOD_DARK,  # noqa: E402
                   RED, RED_DARK, HONEY, HONEY_DARK, CREAM, CREAM_DARK, TEAL, TEAL_DARK, TEAL_LIT, GLOW, LEAF, LEAF_DARK)

IRON, IRON_DARK = "#7b6863", "#56474a"
W = 1.35


def art():
    return Art(64, 64, W, 3)


def blob(a, pts, colour, shade=None, weight=None, lift=(-.1, -.16), step=1.4):
    a.shape(spline(pts, step=step), colour, shade, lift, weight=weight)


def soil(a, rx=19, ry=6, colour="#86704c"):
    a.fill(spline([(32 - rx, 49), (32 - rx * .55, 49 - ry), (32 + rx * .2, 48 - ry * .9), (32 + rx, 48), (32 + rx * .5, 49 + ry * .8), (32 - rx * .4, 50 + ry * .7)]), colour, .8)


def toaster(found):
    a = art(); soil(a)
    blob(a, [(36, 26), (36.5, 14), (38, 12.5, 1), (43, 13.5, 1), (42, 27)], IRON, IRON_DARK)
    blob(a, [(16, 52, 1), (17.5, 36), (20, 28), (31, 25), (43, 29), (47, 36), (47.5, 51, 1), (33, 53.5)], IRON, IRON_DARK)
    blob(a, [(23, 47, 1), (23.5, 40), (27, 35.5), (34, 35), (39.5, 39), (40, 47.5, 1), (31, 48.5)], "#3f2c30", weight=W * .8)
    if found:
        blob(a, [(26, 47), (27, 41), (30, 44, 1), (32, 37, 1), (34.5, 43), (37, 40, 1), (38, 47), (32, 48)], HONEY, HONEY_DARK, weight=0)
        blob(a, [(29, 47), (31, 43), (32.5, 45), (34.5, 43.5), (35, 47.5)], GLOW, weight=0)
    a.stroke([(19, 33), (30, 30.5), (44, 33.5)], IRON_DARK, W)
    for x, y in ((21, 40), (43.5, 42)):
        a.stroke([(x, y), (x + .6, y + 6)], IRON_DARK, W)
    return a


def brick(found):
    a = art(); soil(a)
    lean = 0 if found else 6.5
    blob(a, [(16, 50), (18, 42), (27, 39), (40, 40.5), (47.5, 46), (44, 53), (30, 54.5), (20, 54)], STONE, STONE_DARK)
    x = lean * .35
    blob(a, [(22 + x, 40), (23.5 + x, 32), (31 + x, 29.5), (41 + x, 31.5), (43 + x, 38), (36 + x, 41.5), (26 + x, 42)], "#9d7a6c", "#765850")
    x, y = lean, lean * .7
    blob(a, [(25.5 + x, 31 + y), (28 + x, 22.5 + y), (34 + x, 20 + y), (39.5 + x, 24 + y), (38 + x, 30.5 + y), (31 + x, 32 + y)], "#b0917c", "#8a6c5f")
    a.stroke([(21, 46.5), (27, 45), (31, 47)], STONE_DARK, W * .8)
    tuft(a, 17, 54, 3.2)
    return a


def turtle(found):
    a = art(); soil(a, 14, 5)
    plank(a, 32.5, 54, 31.2, 24, 6.2)
    blob(a, [(22.5, 13.5), (27, 9.5), (32.5, 5.5, 1), (37, 10), (43, 13, 1), (33, 16), (23.5, 16.5, 1)], "#94593c", "#683d2c")
    blob(a, [(25, 16.5, 1), (32, 15.5), (40, 16, 1), (39.5, 22), (37.5, 28.5, 1), (31, 30), (26.5, 28, 1), (24.5, 22)], GLOW if found else "#a3957c", HONEY if found else "#7d715f")
    a.stroke([(32, 16.5), (31.6, 23), (32.4, 29)], INK, W * .8)
    a.stroke([(25.5, 22.5), (32, 21.6), (39, 22.6)], INK, W * .6)
    tuft(a, 24, 55, 3.4)
    return a


def zombie(found):
    a = art(); soil(a, 18, 6)
    blob(a, [(20, 52, 1), (19, 34), (21.5, 24), (28, 19.5), (36, 20), (42, 24.5), (44.5, 34), (44, 51.5, 1), (32, 53.5)], STONE_LIT, STONE)
    a.stroke([(25.5, 32), (30, 30.8), (34, 31.4)], INK, W)
    a.stroke([(34, 34), (37, 33), (39.5, 34)], INK, W * .8)
    a.stroke([(27, 38.5), (33, 39.6), (37.5, 38.4)], INK, W * .8)
    a.stroke([(40, 24), (37.5, 28.5), (39, 31)], STONE_DARK, W * .8)
    if found:
        for k, (x, y, r) in enumerate(((22, 50, 3.6), (32, 53.5, 4.2), (43, 49.5, 3.2))):
            for i in range(5):
                leaf(a, x, y, r, i * 1.2566 + k * .7, "#d8938a")
            blob(a, [(x - 1.3, y), (x, y - 1.3), (x + 1.4, y + .2), (x, y + 1.3)], GLOW, weight=0)
    tuft(a, 18, 54, 3.4)
    return a


def pigeon(found):
    a = art(); soil(a, 14, 5)
    plank(a, 31.5, 54, 32.8, 28, 7)
    plank(a, 16, 28.5, 49, 27, 6.4, "#a8804f", "#7c5a38")
    if found:
        blob(a, [(22, 24), (26, 19), (33, 21), (39, 18.5), (44, 23), (40, 27), (31, 28), (24, 27)], HONEY, HONEY_DARK)
        for x, y, turn in ((25, 20, -1.9), (33, 19, -1.4), (41, 20, -1.0)):
            leaf(a, x, y, 9, turn, CREAM, True)
        a.stroke([(24, 24.5), (32, 22.5), (42, 24)], "#8a5a2c", W * .8)
    tuft(a, 39, 55, 3.2)
    return a


def moth(found):
    a = art()
    ink = GLOW if found else "#c4b3e2"
    for points in (
        [(12, 47), (15, 39), (19, 45), (17, 50), (14, 47.5), (17.5, 44)],
        [(27, 52), (31, 43), (33, 49), (36, 41), (37, 50)],
        [(46, 45), (50, 39), (53, 46), (48, 49), (48.5, 44), (55, 42)]):
        a.stroke(points, INK, 3.4, .5, .5)
        a.stroke(points, ink, 1.9, .5, .3)
    return a


def mermaid(found):
    a = art(); soil(a, 21, 6, "#6f8a82")
    for x, top, lean in ((16, 33, -.6), (47, 31, .7)):
        plank(a, x, 54, x + lean, top, 8.4, "#7f8b83", "#5a6664")
    lift = -15 if found else 0
    blob(a, [(20, 44 + lift, 1), (31, 42.8 + lift), (44, 43.4 + lift, 1), (43.6, 52 + lift * .72, 1), (32, 53 + lift * .72), (20.4, 52.5 + lift * .72, 1)], "#73a0b0", "#4f7889")
    a.stroke([(27, 44 + lift), (27.6, 51.5 + lift * .72)], INK, W * .7)
    a.stroke([(37, 43.8 + lift), (36.4, 51.5 + lift * .72)], INK, W * .7)
    if found:
        blob(a, [(21, 53), (23, 43), (27, 47), (32, 42), (37, 47), (42, 44), (44, 53), (33, 55)], "#a9d6dd", "#7fb4c4", weight=W * .6)
        a.stroke([(27, 48), (28, 52)], "#e8f6f4", W)
        a.stroke([(36, 47), (35.4, 52.5)], "#e8f6f4", W)
    return a


def ghost(found):
    a = art(); soil(a, 19, 5)
    if not found:
        a.fill(spline([(25, 52), (24.5, 30), (28, 23), (33, 20.5), (39, 24), (41, 32), (40.5, 52), (36, 49), (32, 53), (28, 49.5)]), "#c2dccb", .75)
    else:
        a.fill(spline([(25, 52), (24.5, 30), (28, 23), (33, 20.5), (39, 24), (41, 32), (40.5, 52), (36, 49), (32, 53), (28, 49.5)]), "#c2dccb", .28)
    blob(a, [(17, 53, 1), (16, 36), (17.5, 24), (23, 16), (31.5, 13), (41, 15.5), (47, 23.5), (48.5, 36), (47.5, 52.5, 1), (40, 53, 1),
             (40.5, 34), (38, 27), (32.5, 22.5), (26.5, 26.5), (24.5, 34), (25, 53, 1)], "#9a92a6", "#716a80")
    a.stroke([(17, 37), (21, 36.2), (24.4, 37.2)], INK, W * .7)
    a.stroke([(26, 16), (28.5, 23)], INK, W * .7)
    a.stroke([(40.5, 33), (44.5, 32.4), (48, 33)], INK, W * .7)
    tuft(a, 17.5, 54, 3)
    return a


def dj(found):
    a = art(); soil(a, 19, 5)
    if not found:
        a.fill(spline([(20, 50, 1), (20.5, 18, 1), (32, 16.5), (44, 18.5, 1), (43.5, 49, 1), (32, 50.5)]), "#c3e0e6", .72)
    plank(a, 17.5, 54, 16.5, 14, 6)
    plank(a, 46, 54, 47, 16, 6.6)
    if found:
        for pts in ([(23, 53), (27, 43), (30, 52)], [(31, 55), (36, 47), (38, 54)], [(39, 51), (41, 45), (44, 52)]):
            blob(a, [(x, y, 1) for x, y in pts], "#bfdde5", "#8fb8c4", weight=W * .6)
    else:
        a.stroke([(28, 18), (33, 30), (29.5, 37), (37, 49)], "#f4fbfc", 1.3, straight=True)
        a.stroke([(33, 30), (40, 27)], "#f4fbfc", .9)
        a.stroke([(24, 24), (22.5, 33)], "#f4fbfc", 1.1)
    return a


def necromancer(found):
    a = art(); soil(a, 16, 6)
    blob(a, [(24, 33), (19, 39), (19.5, 47), (24, 53), (33, 54.5), (41, 51.5), (44.5, 44), (43, 37), (37, 32.5)], "#967b6a", "#6e574c")
    blob(a, [(22, 33, 1), (21, 29), (29, 27.2), (42, 28.5), (42.5, 32.5), (33, 34.5)], "#775e50", "#553f38")
    blob(a, [(29.5, 27), (31, 23.5), (35, 24), (35.5, 27.5)], "#967b6a")
    a.stroke([(25, 42), (31, 45), (39, 41.5)], INK, W)
    a.stroke([(29, 47), (30.5, 50)], INK, W * .7)
    if found:
        leaf(a, 33, 24, 9, -1.1, LEAF, True)
    tuft(a, 43, 54, 3.2)
    return a


def plate(found, key):
    a = art()
    if key == "rat":
        blob(a, [(14, 49), (18, 40), (28, 36.5), (40, 38), (50, 45), (47, 53), (34, 56), (20, 54)], "#85684a", "#654c38")
        blob(a, [(20, 50), (23, 43), (31, 40.5), (40, 43), (44, 49), (36, 52), (26, 52.5)], "#3f2d2b", weight=W * .7)
        for x, y, r in ((15, 53, 3), (47, 54, 2.4), (43, 39, 2)):
            pebble(a, x, y, r * 1.3, r)
    elif key == "mole":
        blob(a, [(13, 52, 1), (17, 44), (23, 46), (28, 38), (35, 36.5), (40, 43), (46, 42), (51, 52, 1), (32, 55)], "#8a6446", "#684831")
        blob(a, [(25, 50), (28, 44.5), (33, 43), (39, 46.5), (40, 51), (32, 52)], "#3f2d2b", weight=W * .7)
        a.stroke([(19, 49), (23, 50.5)], "#4f382a", W)
        a.stroke([(42, 47), (46, 50)], "#4f382a", W)
    else:
        blob(a, [(15, 49, 1), (20, 41), (33, 39), (45, 42), (50, 49, 1), (44, 54), (30, 55.5), (19, 53.5)], "#96835c", "#705f43")
        blob(a, [(22, 47.5, 1), (26, 43.5), (39, 44), (43, 48, 1), (38, 51), (26, 50.5)], CREAM if key == "magician" else RED, CREAM_DARK if key == "magician" else RED_DARK, weight=W * .8)
        if key == "magician":
            blob(a, [(29, 47.5, 1), (32.5, 45, 1), (36, 47.5, 1), (32.5, 49.6, 1)], RED, weight=0)
        else:
            a.stroke([(26, 47), (32, 45.6), (39, 47.2)], CREAM, W)
    if found:
        leaf(a, 43, 42, 8, -1.3, LEAF, True)
        leaf(a, 43, 42, 6, -.5, "#96a055", True)
    return a


KEEPSAKES = {"toaster": toaster, "brick": brick, "turtle": turtle, "zombie": zombie, "pigeon": pigeon, "moth": moth,
             "mermaid": mermaid, "ghost": ghost, "dj": dj, "necromancer": necromancer}


def way():
    """The signpost out of the clearing, and the mug someone planted in the grove."""
    a = Art(80, 80, 1.6, 2)
    plank(a, 37, 74, 39.5, 34, 10)
    blob(a, [(10, 21, 1), (30, 17.5), (52, 19.5, 1), (53, 12.5, 1), (72, 29, 1), (56, 46, 1), (54, 38.5, 1), (32, 39.5), (12, 41.5, 1), (15.5, 31.5, 1)], "#dba85c", "#b07c3e", weight=1.8)
    a.stroke([(21, 31.5), (40, 29.6), (60, 30)], INK, 3.6, .7, .9)
    a.stroke([(50.5, 21.5), (58, 27), (62, 30.4)], INK, 3.4, .5, .9)
    a.stroke([(62, 30), (56.5, 34.5), (50.5, 39)], INK, 3.2, .9, .4)
    blob(a, [(33, 38, 1), (45, 37, 1), (46, 45), (44, 55, 1), (40.6, 50.5), (36, 54, 1), (34.6, 45)], RED, RED_DARK, weight=1.1)
    tuft(a, 28, 74, 5.5)
    tuft(a, 50, 75, 4.5)
    a.save("combat/way")
    a = Art(80, 80, 1.6)
    blob(a, [(55, 32), (66, 30), (72, 39), (68, 49), (55, 55, 1), (54.5, 49, 1), (62, 45), (64.5, 39), (61, 36), (55.5, 38, 1)], LEAF, LEAF_DARK)
    blob(a, [(15, 28, 1), (58, 26.5, 1), (57, 52), (52, 66), (38, 70), (23, 66.5), (18, 53)], "#cfae83", "#a98a66", weight=1.9)
    blob(a, [(15.5, 28), (24, 23.5), (37, 22), (50, 23), (58, 27), (48, 31.5), (35, 32.5), (22, 31)], "#6d4a3c", weight=1.4)
    a.stroke([(31, 36), (35.5, 45), (31, 51), (36.5, 61)], INK, 1.7, straight=True)
    for x, y, h, turn in ((27, 27, 10, -.5), (38, 28, 17, .02), (49, 27, 9, .45)):
        tip = (x + h * turn, y - h)
        a.stroke([(x, y), (x + h * turn * .3, y - h * .6), tip], LEAF_DARK, 2.6, .8, .6)
        for i in range(6):
            leaf(a, tip[0], tip[1], 7.2, i * 1.047 + turn, "#e79a45", True)
        blob(a, [(tip[0] - 2.4, tip[1]), (tip[0], tip[1] - 2.4), (tip[0] + 2.6, tip[1] + .2), (tip[0], tip[1] + 2.4)], RED_DARK, weight=0, step=1)
    leaf(a, 37, 24, 13, -2.6, LEAF, True)
    a.save("combat/cup")


def main():
    for found in (False, True):
        suffix = "_found" if found else ""
        for key, draw in KEEPSAKES.items():
            draw(found).save(f"illustrated/site_{key}{suffix}")
        for key in ("rat", "clown", "mole", "magician"):
            plate(found, key).save(f"illustrated/site_{key}{suffix}")
    way()
    print("site art written")


if __name__ == "__main__":
    main()
