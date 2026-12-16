"""The curios and the free-standing dungeon fixtures, redrawn by hand at their old
canvas sizes. They replace the flat cut-outs left from earlier milestones.
    python art_source/fixtures.py
"""
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).parent))
from world import (Art, spline, plank, pebble, tuft, leaf, INK, STONE, STONE_DARK, STONE_LIT, WOOD, WOOD_DARK,  # noqa: E402
                   WOOD_LIT, RED, RED_DARK, HONEY, HONEY_DARK, CREAM, CREAM_DARK, TEAL, TEAL_DARK, TEAL_LIT, GLOW,
                   LEAF, LEAF_DARK)

CLAY, CLAY_DARK = "#a5634d", "#7a4438"
PLUM, PLUM_DARK = "#8a6a8e", "#5f4668"
IRON, IRON_DARK = "#8d8078", "#605356"


def blob(a, pts, colour, shade=None, weight=None, lift=(-.1, -.15)):
    a.shape(spline(pts, step=1.3), colour, shade, lift, weight=weight)


def fill(a, pts, colour, opacity=1.0):
    a.fill(spline(pts, step=1.6), colour, opacity)


def curio():
    a = Art(72, 72, 1.8, 3)
    fill(a, [(14, 62), (28, 58), (48, 59), (60, 63), (44, 67), (24, 66)], "#2a1c26", .28)
    return a


def spoon():
    a = curio()
    blob(a, [(16, 57), (13, 52), (27, 40), (36, 34), (35, 27), (40, 14), (50, 9), (59, 15), (59, 27), (50, 37), (42, 39), (33, 47), (22, 60)], "#c9b79a", "#94806c")
    blob(a, [(41, 20), (48, 14), (55, 18), (53, 28), (45, 33), (40, 28)], "#ac9880", weight=1)
    a.stroke([(30, 44), (37, 39), (34, 36)], INK, 1.6)
    a.stroke([(43, 19), (47, 16), (51, 17)], CREAM, 1.8)
    return a


def spring():
    a = curio()
    coil = [(25, 58), (48, 53), (24, 47), (49, 41), (23, 36), (47, 30), (24, 25), (46, 19), (30, 13), (40, 8)]
    a.stroke(coil, INK, 6.6, .8, .5)
    a.stroke(coil, "#b9a48c", 3.4, .8, .45)
    a.stroke([(27, 57), (38, 55)], CREAM, 1.3)
    a.stroke([(30, 36), (38, 34)], CREAM, 1.3)
    blob(a, [(20, 58), (30, 55.5), (46, 57), (48, 62), (33, 65), (22, 63)], RED, RED_DARK, weight=1.3)
    return a


def boots():
    a = curio()
    blob(a, [(33, 14), (48, 12), (49, 29), (51, 37), (63, 43), (65, 52), (52, 55), (34, 53), (31, 40)], "#8d5a49", "#683f36")
    blob(a, [(12, 22), (29, 20), (30, 39), (32, 45), (46, 50), (49, 61), (34, 64), (12, 62), (9, 46)], "#a86b4e", "#7c4a3a")
    blob(a, [(11, 21), (21, 17), (31, 20), (21, 25)], CREAM_DARK, weight=1.2)
    a.stroke([(11, 57), (24, 59), (38, 58), (48, 59)], INK, 1.8)
    for y in (30, 36, 42):
        a.stroke([(20, y), (27, y + 2.6)], CREAM, 1.6)
    a.stroke([(37, 22), (45, 21)], "#d9a27e", 1.4)
    return a


def bandage():
    a = curio()
    blob(a, [(11, 49), (13, 40), (42, 14), (52, 11), (60, 19), (58, 28), (30, 55), (20, 59)], "#dcb98a", "#b48b65")
    blob(a, [(27, 34), (38, 26), (46, 34), (36, 44)], "#f1dbb4", "#d6b88e", weight=1.2)
    for x, y in ((19, 46), (23, 51), (16, 52), (48, 17), (53, 22), (47, 23)):
        a.stroke([(x, y), (x + 1.2, y + .6)], "#8a6148", 2.4)
    a.stroke([(31, 33), (35, 37), (40, 38)], RED, 2.2)
    blob(a, [(52, 29), (59, 33), (62, 43), (56, 40), (50, 33)], "#c9a577", weight=1)
    return a


def thunder():
    a = curio()
    blob(a, [(9, 34), (15, 23), (26, 22), (31, 13), (45, 12), (52, 22), (62, 26), (61, 37), (50, 43), (21, 43), (12, 41)], "#8e86a4", "#66607f")
    a.shape([(34, 34), (47, 33), (41, 44), (48, 44), (29, 65), (34, 50), (26, 50)], GLOW, weight=1.6)
    a.stroke([(34, 39), (33, 44), (30, 47)], CREAM, 1.5)
    a.stroke([(19, 28), (25, 26), (31, 27)], "#c7c1d8", 1.8)
    return a


def marble():
    a = curio()
    blob(a, [(16, 40), (18, 24), (30, 13), (46, 13), (57, 24), (59, 41), (50, 56), (34, 61), (21, 54)], "#8fa8b8", "#5f7590")
    blob(a, [(27, 45), (35, 33), (47, 30), (50, 39), (40, 50), (31, 52)], PLUM, PLUM_DARK, weight=0)
    a.stroke([(40, 14), (36, 25), (43, 30), (37, 40), (41, 46)], INK, 1.7)
    a.stroke([(43, 30), (52, 33)], INK, 1.2)
    a.stroke([(22, 30), (25, 22), (33, 18)], "#eef6f2", 3)
    return a


def button():
    a = curio()
    blob(a, [(10, 35), (20, 29), (19, 17), (29, 20), (37, 7, 1), (43, 20), (55, 15), (53, 29), (66, 35, 1), (53, 42), (57, 55), (43, 51), (37, 64, 1), (29, 51), (17, 56), (20, 43)], "#c8553f", "#96362f")
    blob(a, [(24, 34), (31, 24), (44, 25), (50, 36), (43, 47), (30, 47)], "#d9a15b", "#ab7240")
    for x, y in ((32, 33), (42, 33), (33, 41), (41, 41)):
        blob(a, [(x - 2.4, y), (x, y - 2.3), (x + 2.5, y), (x + .2, y + 2.4)], "#4a2a2b", weight=0)
    a.stroke([(32, 33), (41, 41)], CREAM, 1.3)
    a.stroke([(42, 33), (33, 41)], CREAM, 1.3)
    return a


def second():
    a = curio()
    blob(a, [(15, 38), (19, 23), (31, 16), (46, 18), (56, 29), (57, 44), (47, 57), (31, 59), (19, 52)], HONEY, HONEY_DARK)
    blob(a, [(22, 38), (26, 27), (36, 23), (47, 28), (50, 39), (44, 50), (32, 52), (24, 47)], CREAM, CREAM_DARK, weight=1.2)
    blob(a, [(31, 16), (30, 9), (39, 7), (43, 11), (41, 17)], HONEY, HONEY_DARK, weight=1.3)
    a.stroke([(36, 29), (35.5, 38), (44, 43)], INK, 2.4)
    for x, y in ((36, 26), (47, 38), (36, 49), (25, 38)):
        a.stroke([(x, y), (x + .5, y + .6)], "#8a5b36", 2.2)
    return a


def soap():
    a = curio()
    blob(a, [(10, 46), (15, 34), (36, 30), (56, 34), (61, 45), (55, 57), (35, 61), (15, 57)], "#a9cdb6", "#77a294")
    blob(a, [(20, 43), (33, 38), (48, 40), (51, 47), (36, 51), (23, 49)], "#c7e2c8", "#a9cdb6", weight=1)
    for x, y, r in ((23, 24, 8), (40, 17, 10), (53, 25, 5), (33, 32, 4.5)):
        blob(a, [(x - r, y + 1), (x - r * .6, y - r * .8), (x + r * .3, y - r), (x + r, y - r * .2), (x + r * .6, y + r * .8), (x - r * .4, y + r * .9)], "#e4f1e6", "#b9d8d2", weight=1)
        a.stroke([(x - r * .5, y - r * .1), (x - r * .2, y - r * .55)], "#ffffff", 1.5)
    return a


def acorn():
    a = curio()
    blob(a, [(20, 32), (36, 29), (53, 33), (50, 48), (41, 59), (36, 65, 1), (29, 58), (22, 46)], "#a8793f", "#7a5433")
    blob(a, [(14, 31), (18, 19), (31, 14), (46, 15), (57, 23), (59, 32), (41, 36), (24, 36)], "#7c5a45", "#573c34")
    a.stroke([(34, 14), (34, 8), (40, 5)], INK, 3.4, .9, .6)
    for x, y in ((23, 24), (32, 21), (42, 22), (50, 27), (28, 30), (39, 30)):
        a.stroke([(x - 2.5, y), (x, y + 2.6), (x + 3, y - .4)], "#3f2b28", 1.2)
    blob(a, [(36, 42), (42, 39), (45, 45), (40, 50), (35, 47)], "#5f6b3a", "#44502f", weight=1)
    a.stroke([(26, 41), (27, 48), (31, 53)], "#d3a766", 1.8)
    return a


def pebble_curio():
    a = curio()
    blob(a, [(9, 46), (15, 31), (27, 22), (44, 20), (57, 30), (63, 45), (55, 58), (32, 61), (15, 57)], STONE_LIT, STONE)
    a.stroke([(22, 37), (28, 34), (33, 36)], INK, 2.6)
    a.stroke([(41, 35), (46, 33), (51, 36)], INK, 2.6)
    a.stroke([(30, 48), (37, 45.5), (44, 48)], INK, 2)
    a.stroke([(17, 46), (21, 52), (28, 54)], STONE_DARK, 1.4)
    tuft(a, 49, 25, 4)
    return a


def thread():
    a = curio()
    blob(a, [(18, 18), (36, 12), (54, 17), (51, 24), (36, 27), (21, 24)], WOOD_LIT, WOOD)
    blob(a, [(22, 24), (36, 27), (49, 23), (52, 36), (49, 50), (36, 53), (23, 49), (20, 37)], RED, RED_DARK)
    for y in (31, 37, 43, 48):
        a.stroke([(23, y), (35, y + 3), (49, y - 2)], "#d97a62", 1.3)
    blob(a, [(19, 51), (36, 54), (52, 50), (54, 58), (36, 63), (18, 59)], WOOD_LIT, WOOD)
    a.stroke([(49, 40), (60, 43), (63, 54), (54, 62), (62, 66)], RED, 2.2, .5, .1)
    return a


def match():
    a = curio()
    a.stroke([(20, 62), (30, 47), (43, 29)], INK, 8, .9, .9)
    a.stroke([(20, 62), (30, 47), (43, 29)], WOOD_LIT, 4.6, .9, .9)
    blob(a, [(37, 33), (38, 25), (46, 21), (52, 26), (49, 34), (43, 36)], "#4a3436", "#2f2228")
    blob(a, [(41, 24), (40, 14), (48, 17, 1), (50, 5, 1), (57, 15), (58, 24), (50, 28)], HONEY, "#c2572f", weight=1.3)
    fill(a, [(45, 23), (48, 16), (53, 19), (52, 25), (47, 26)], GLOW)
    a.stroke([(25, 56), (29, 50)], CREAM, 1.3)
    return a


def cup():
    a = curio()
    a.stroke([(48, 30), (62, 29), (63, 41), (49, 48)], INK, 7.4, .9, .9)
    a.stroke([(48, 30), (62, 29), (63, 41), (49, 48)], TEAL, 3.8, .9, .9)
    blob(a, [(14, 22), (32, 26), (52, 21), (50, 44), (43, 56), (25, 57), (17, 46)], TEAL, TEAL_DARK)
    blob(a, [(14, 22), (31, 16), (52, 21), (34, 27)], "#8a5f46", "#63432f", weight=1.3)
    a.stroke([(36, 30), (33, 37), (38, 42), (36, 48)], INK, 1.5)
    a.stroke([(20, 30), (22, 42), (27, 50)], TEAL_LIT, 2.6)
    blob(a, [(37, 51), (41, 57), (41, 62), (36, 63), (34, 58)], "#8fc4d2", weight=1)
    return a


def shoe():
    a = curio()
    blob(a, [(16, 56), (9, 38), (13, 21), (27, 11), (45, 11), (58, 22), (62, 40), (54, 58), (43, 55), (49, 39), (45, 27), (36, 23), (26, 27), (23, 39), (28, 54)], IRON, IRON_DARK)
    for x, y in ((17, 46), (16, 31), (26, 18), (44, 18), (54, 31), (53, 47)):
        blob(a, [(x - 2, y), (x, y - 2.4), (x + 2.2, y + .2), (x, y + 2)], "#3b2d31", weight=0)
    a.stroke([(16, 28), (22, 19), (31, 15)], "#cfc0ad", 1.8)
    return a


# ---- fixtures (104 x 112, feet near y 101) ------------------------------------
def fixture():
    a = Art(104, 112, 2.4, 2)
    fill(a, [(14, 103), (32, 93), (66, 92), (92, 101), (72, 111), (34, 111)], "#281420", .45)
    return a


def lampstand():
    a = fixture()
    blob(a, [(32, 103), (38, 93), (52, 90), (68, 94), (73, 103), (52, 107)], WOOD, WOOD_DARK)
    for width, colour in ((10, INK), (5.6, HONEY_DARK)):
        a.stroke([(52, 95), (62, 66), (55, 52), (48, 40)], colour, width, .9, .7)
    blob(a, [(36, 44), (41, 62), (58, 64), (64, 42)], CREAM, CREAM_DARK)
    blob(a, [(14, 44), (24, 27), (38, 14), (55, 11), (68, 19), (80, 36), (90, 51), (68, 49), (48, 56), (30, 50)], "#e8953f", "#b9642f")
    blob(a, [(43, 13), (46, 4), (55, 5), (57, 13)], WOOD_LIT, WOOD)
    for x, y in ((45, 56), (57, 55)):
        blob(a, [(x - 2.6, y), (x, y - 3.6), (x + 2.8, y - .4), (x + .4, y + 3.4)], INK, weight=0)
    a.stroke([(27, 40), (37, 27), (50, 20)], "#ffd58c", 2.6)
    a.stroke([(30, 47), (33, 42)], "#8c4a2c", 1.6)
    a.stroke([(66, 44), (64, 33)], "#8c4a2c", 1.6)
    return a


def jar():
    a = fixture()
    blob(a, [(24, 34), (48, 29), (79, 33), (91, 52), (92, 78), (84, 99), (56, 105), (24, 101), (13, 82), (14, 54)], "#6f9c98", "#4a7377")
    blob(a, [(27, 70), (44, 62), (66, 64), (78, 76), (66, 88), (42, 90), (29, 84)], "#a9b866", "#7e8f4c", weight=1.6)
    for x in (44, 62):
        blob(a, [(x - 3.4, 74), (x, 69), (x + 3.6, 73), (x, 79)], INK, weight=0)
    a.stroke([(47, 82), (53, 84.5), (60, 81.5)], INK, 2)
    blob(a, [(18, 18), (48, 12), (85, 15), (88, 31), (52, 37), (17, 33)], "#c98b4a", "#99633a")
    a.stroke([(19, 30), (52, 33.5), (86, 28)], INK, 2)
    a.stroke([(23, 52), (21, 66), (23, 82)], "#cfe6da", 4)
    a.stroke([(30, 43), (38, 41)], "#cfe6da", 2.6)
    return a


def box(open_lid):
    a = fixture()
    blob(a, [(12, 55, 1), (50, 59), (91, 51, 1), (90, 74), (93, 95, 1), (58, 104), (19, 102, 1), (15, 80)], "#b4573a", "#83382f")
    if open_lid:
        blob(a, [(14, 20, 1), (49, 8), (89, 17, 1), (90, 40), (87, 52, 1), (50, 45), (16, 54, 1), (13, 37)], "#c96a43", "#99442f")
        blob(a, [(14, 56), (50, 47), (90, 52), (52, 65)], "#3a2229")
        fill(a, [(30, 56), (52, 51), (74, 55), (54, 61)], GLOW, .55)
    else:
        blob(a, [(8, 50, 1), (46, 37), (96, 45, 1), (93, 57), (52, 66), (11, 62, 1)], "#cf7146", "#a34c35")
    for x in (27, 76):
        a.stroke([(x, 64), (x + 1.4, 99)], HONEY_DARK, 5, .9, .9)
    for x in (38, 61):
        blob(a, [(x - 6, 76), (x - 1, 70), (x + 6, 74), (x + 3, 83), (x - 4, 83)], CREAM, CREAM_DARK, weight=1.6)
        blob(a, [(x - 1.8, 77), (x + .6, 74), (x + 2.6, 77.6), (x, 80)], INK, weight=0)
    a.stroke([(40, 92), (47, 89), (54, 93), (62, 90)], INK, 2)
    return a


def rake():
    a = fixture()
    for x, lean in ((17, -3), (31, -1.5), (45, -2.5), (60, -1), (74, -3.5), (88, -2)):
        a.stroke([(x, 82), (x + lean * .4, 95), (x + lean, 107)], INK, 8.4, .9, .4)
        a.stroke([(x, 82), (x + lean * .4, 95), (x + lean, 105)], "#a7a58c", 4.4, .9, .35)
    a.stroke([(55, 3), (52, 40), (53, 80)], INK, 12.5, .9, .9)
    a.stroke([(55, 3), (52, 40), (53, 80)], WOOD_LIT, 7.6, .9, .9)
    a.stroke([(52, 14), (50.5, 34), (51, 52)], "#d9a46c", 2)
    plank(a, 7, 77, 98, 80, 13, STONE_LIT, STONE)
    a.stroke([(18, 76), (30, 77)], "#8f6a50", 1.8)
    for x in (44, 63):
        blob(a, [(x - 2, 78), (x, 75.6), (x + 2.4, 78.4), (x, 80.4)], IRON_DARK, weight=0)
    return a


CURIOS = {"spoon": spoon, "spring": spring, "boots": boots, "bandage": bandage, "thunder": thunder, "marble": marble,
          "button": button, "second": second, "soap": soap, "acorn": acorn, "pebble": pebble_curio, "thread": thread,
          "match": match, "cup": cup, "shoe": shoe}

if __name__ == "__main__":
    for name, draw in CURIOS.items():
        draw().save("illustrated/curio_" + name)
    for name, drawing in (("lampstand", lampstand()), ("jar", jar()), ("box", box(False)), ("open", box(True)), ("rake", rake())):
        drawing.save("roots/" + name)
    print("curios and fixtures drawn")
