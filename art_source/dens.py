"""Art for the Discarded Woods descents and their dangers: assets/dens/."""
from math import cos, pi, sin
from random import Random

import dens_bosses
import dens_rooms
import nowhere_kit as kit
from nowhere_kit import INK, Pen, oval, spline

OUT = kit.ROOT / "assets" / "dens"


# ------------------------------------------------------------------ lingering dangers
def cloud(a, colours, seed, motes):
    """A low, lobed bank of bad air with seeds turning in it."""
    rng = Random(seed)
    for n, (cx, cy, rx, ry) in enumerate(((-4, 6, 58, 34), (-32, -6, 30, 22), (26, -10, 36, 25), (4, -18, 30, 20), (34, 12, 24, 17), (-36, 14, 22, 15))):
        lobes = []
        for k in range(11):
            t = k * 2 * pi / 11 + n
            r = 1 + .16 * sin(k * 2.7 + n * 1.9)
            lobes.append((cx + cos(t) * rx * r, cy + sin(t) * ry * r))
        a.fill(spline(lobes, step=4), colours[n % 2], .42)
    for k in range(5):
        x, y = rng.uniform(-44, 40), rng.uniform(-20, 16)
        a.stroke([(x, y), (x + 9, y - 7), (x + 19, y - 4), (x + 22, y + 3)], colours[2], 2.6, .1, .1, opacity=.75)
    for k in range(motes):
        x, y = rng.uniform(-52, 52), rng.uniform(-28, 26)
        r = rng.uniform(1.4, 3.6)
        a.glow(x, y, r * 3.4, r * 3.4, colours[2], .55)
        a.shape(oval(x, y, r, r * .85, turn=k), colours[3], w=0)


def cloud_poison(a):
    cloud(a, ("#8a9a3a", "#6c5a86", "#c8d860", "#eef0a0"), 4, 22)


def cloud_spore(a):
    cloud(a, ("#3a7a86", "#54467a", "#7ce0d0", "#d8fff2"), 11, 30)


def root_burst(a):
    """Three roots heaving up out of broken ground."""
    a.shape(spline([(-26, 2), (-14, -5), (2, -3), (18, -7), (28, 3), (12, 9), (-10, 8)], step=3), "#3a2830", "#2a1c26", w=1.2)
    for n, (base, tip, lean) in enumerate(((-13, -40, -9), (3, -58, 6), (17, -32, 12))):
        a.shape(spline([(base - 8, 2, 1), (base - 7, tip * .4), (base - 2 + lean * .4, tip * .7), (base + lean, tip, 1),
                        (base + 3 + lean * .5, tip * .62), (base + 4, tip * .3), (base + 8, 1, 1)], step=3), "#8a5c48", "#5c3a36", (-.2, -.04), w=1.8)
        a.stroke([(base - 2, -6), (base - 1 + lean * .3, tip * .45), (base + lean * .8, tip * .8)], "#c08a64", 2.0, .7, .1)
        a.stroke([(base - 4, tip * .45), (base - 12, tip * .55), (base - 13, tip * .68)], INK, 2.6, .8, .2)
    for x, y in ((-24, -8), (24, -12), (-6, -22), (30, -2)):
        a.shape(spline([(x - 3, y, 1), (x, y - 4, 1), (x + 4, y - 1, 1), (x + 1, y + 3, 1)], step=1.5), "#6a4a40", w=1.0)


def sunbeam(a):
    """A slanting shaft of daylight with a bright pool where it lands."""
    a.grad(spline([(-52, -150, 1), (8, -156, 1), (46, 4), (20, 24), (-16, 26), (-44, 8)], step=6),
           [(0, "#fff2c0", .06), (.55, "#ffe6a0", .28), (1, "#ffd878", .5)])
    for x in (-34, -12, 10):
        a.grad(spline([(x - 6, -150, 1), (x + 2, -151, 1), (x + 24, -2, 1), (x + 10, 2, 1)], step=8), [(0, "#fffbe0", 0), (1, "#fffbe0", .3)])
    a.glow(0, 4, 58, 34, "#ffe9a8", .7)
    rng = Random(3)
    for k in range(16):
        x, y = rng.uniform(-34, 34), rng.uniform(-110, 10)
        a.shape(oval(x, y, 1.4, 1.4), "#fff8da", w=0)


PIECES = {"cloud_poison": cloud_poison, "cloud_spore": cloud_spore, "root_burst": root_burst, "sunbeam": sunbeam}


def build():
    kit.OUT = OUT
    art = {}
    for name, draw in PIECES.items():
        pen = Pen()
        draw(pen)
        pen.save(name, art)
    count = len(art) + dens_rooms.build(OUT) + dens_bosses.build(OUT)
    print(f"{count} den pieces")


if __name__ == "__main__":
    build()
