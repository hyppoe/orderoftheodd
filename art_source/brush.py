"""Drawn combat effects: swings in three frames per fighter, brush rings, drops and pools.

All are painted white so the engine can tint them; the ink line tints with them.
Swings are centred on the attacker and point along +x.
    python art_source/brush.py
"""
from math import cos, pi, radians, sin
from random import Random
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).parent))
from world import Art, spline  # noqa: E402

LINE, WHITE, SHADE, SOFT = "#3b2c35", "#ffffff", "#d6d2d6", "#ffffff"


def new(size=200):
    return Art(size, size, 1.6, 2)


def polar(r, deg, cx=100, cy=100):
    return (cx + cos(radians(deg)) * r, cy + sin(radians(deg)) * r)


def form(a, pts, colour=WHITE, shade=None, weight=None, step=2.0, opacity=1.0):
    if opacity < 1:
        a.fill(spline(pts, step=step), colour, opacity)
    else:
        a.shape(spline(pts, step=step), colour, shade, (-.03, -.06), ink=LINE, weight=weight)


def crescent(a, start, end, radius, thick, wobble=(1, 1.02, .985, 1.015, .99, 1), colour=WHITE, shade=None, weight=None, head=.7, cx=100, cy=100):
    """A swipe: pointed tail at `start`, fattest near the leading end."""
    n = 6
    outer, inner = [], []
    for i in range(n + 1):
        u = i / n
        deg = start + (end - start) * u
        swell = sin(pi * (u ** (1 / (.4 + head)) if u else 0))
        r = radius * (1 + (wobble[i % len(wobble)] - 1) * .28)
        outer.append(polar(r, deg, cx, cy))
        inner.append(polar(r - thick * swell, deg, cx, cy))
    pts = [outer[0] + (1,)] + outer[1:-1] + [outer[-1] + (1,)] + inner[1:-1][::-1]
    form(a, pts, colour, shade, weight)


def shard(a, deg, radius, length, thick, weight=1.1, colour=WHITE):
    crescent(a, deg - length / 2, deg + length / 2, radius, thick, colour=colour, weight=weight)


def chip(a, x, y, s, turn, colour=WHITE, shade=SHADE):
    pts = [(x + cos(turn + i * 1.35 + (i % 2) * .3) * s * (1 + .35 * (i % 3 == 0)), y + sin(turn + i * 1.35) * s * (.8 + .2 * (i % 2))) + (1,) for i in range(5)]
    form(a, pts, colour, shade, 1.0, 1.0)


def drop(a, x, y, s, deg):
    c, sn = cos(radians(deg)), sin(radians(deg))
    def at(u, v):
        return (x + c * u * s - sn * v * s, y + sn * u * s + c * v * s)
    form(a, [at(1.9, 0) + (1,), at(.2, -.85), at(-1, -.2), at(-.8, .7), at(.3, .8)], weight=1.0, step=1.0)


def feather(a, x, y, length, deg):
    c, sn = cos(radians(deg)), sin(radians(deg))
    def at(u, v):
        return (x + c * u * length - sn * v * length, y + sn * u * length + c * v * length)
    form(a, [at(-.5, 0) + (1,), at(-.2, -.19), at(.22, -.2), at(.55, -.02) + (1,), at(.26, .13), at(.05, .08) + (1,), at(-.02, .18), at(-.3, .13)], weight=.9, step=1.0)
    a.stroke([at(-.66, .02), at(-.1, -.02), at(.4, -.03)], LINE, 1.0, .5, .2)


def plate(a, deg, radius, size):
    pts = []
    for dx, dy in ((-1, 0), (-.55, -.85), (.45, -.95), (1.05, -.1), (.55, .8), (-.5, .75)):
        p = polar(radius + dx * size * .55, deg + dy * size * .55)
        pts.append(p)
    form(a, pts, WHITE, SHADE, 1.3, 1.5)
    a.stroke([polar(radius - size * .08, deg - 4.5), polar(radius + size * .34, deg - .5), polar(radius + size * .02, deg + 4.5)], LINE, 1.2, .3, .3)
    a.stroke([polar(radius + size * .34, deg - .5), polar(radius + size * .52, deg + .4)], LINE, 1.0, .5, .3)


def wisp(a, start, end, radius, thick, curl):
    crescent(a, start, end, radius, thick, wobble=(.94, 1.05, .95, 1.06, .96, 1.02))
    tip = polar(radius, start)
    a.stroke([tip, polar(radius - curl, start - 9), polar(radius - curl * 1.6, start - 1), polar(radius - curl, start + 3)], WHITE, 3.4, .1, .9)


def swing(style, frame):
    a = new()
    r = Random(sum(map(ord, style)) + frame * 7)
    grow, full, fade = frame == 0, frame == 1, frame == 2
    start, end = ((-72, -8) if grow else (-70, 68) if full else (-20, 76))
    if style == "plain":
        if fade:
            for deg, length in ((-6, 30), (38, 24), (70, 13)):
                shard(a, deg, 86 + r.uniform(-4, 3), length, 7)
        else:
            crescent(a, start, end, 90, 26 if full else 14)
            crescent(a, start + 6, end - 18, 58, 7, weight=1.0)
            a.stroke([polar(72, start + 4), polar(75, (start + end) / 2), polar(72, end - 14)], WHITE, 3.2, .2, .2)
    elif style == "brick":
        if not fade:
            crescent(a, start, end, 88, 34 if full else 18, wobble=(1, 1.06, .95, 1.07, .94, 1.01), shade=SHADE, weight=2.2)
        for i in range(3 if grow else 7):
            deg = start + (end - start) * r.uniform(.3, 1.05)
            chip(a, *polar(r.uniform(76, 96) + (9 if fade else 0), deg), r.uniform(4, 8.5) * (.75 if fade else 1), r.uniform(0, 6))
    elif style in ("zombie", "mole"):
        for i, radius in enumerate((92, 75, 58)):
            trim = (0, 7, 15)[i]
            if fade:
                shard(a, 22 + i * 19, radius, 24 - i * 3, 7)
            else:
                wob = (1, 1.07, .93, 1.06, .95, 1.02) if style == "zombie" else (1, 1.015, .99, 1.02, .99, 1)
                crescent(a, start + trim, end - trim * .4, radius, (13 if full else 8) - i, wobble=wob, head=.9)
        for i in range(2 if grow else 6):
            deg = start + (end - start) * r.uniform(.45, 1.1)
            at = polar(r.uniform(66, 98), deg)
            if style == "mole":
                chip(a, *at, r.uniform(3.5, 7.5), r.uniform(0, 6))
            else:
                drop(a, *at, r.uniform(2.2, 3.8), deg + 60)
    elif style == "pigeon":
        for i, radius in enumerate((93, 74, 57)):
            if fade:
                shard(a, 16 + i * 22, radius, 26, 5)
            else:
                crescent(a, start + i * 9, end - i * 5, radius, 9 if full else 6, head=1.2)
                tip = polar(radius, end - i * 5)
                if full:
                    a.stroke([tip, polar(radius + 2, end - i * 5 + 9), polar(radius - 7, end - i * 5 + 12), polar(radius - 9, end - i * 5 + 5)], WHITE, 2.8, .8, .2)
        for i, (deg, rad) in enumerate(((-30, 84), (16, 97), (52, 66), (68, 88))):
            if not grow or i < 2:
                feather(a, *polar(rad + (8 if fade else 0), deg + (16 if fade else 0)), 29 - i * 3, deg + 96 + (34 if fade else 0))
    elif style == "turtle":
        if not fade:
            crescent(a, start - 4, end, 88, 14 if full else 9, weight=1.4)
        for i in range(2 if grow else 5):
            deg = start + (end - start) * (i + .6) / (2.4 if grow else 5.2)
            plate(a, deg, 70 + r.uniform(-4, 4) + (15 if fade else 0), 15 - (4 if fade else 0))
    elif style == "ghost":
        if fade:
            for deg, rad in ((-4, 80), (34, 92), (66, 72)):
                wisp(a, deg - 14, deg + 12, rad, 8, 8)
        else:
            wisp(a, start, end, 90, 24 if full else 14, 17)
            wisp(a, start + 14, end - 10, 66, 11, 11)
    elif style == "water":
        if not fade:
            crescent(a, start, end, 90, 24 if full else 13, wobble=(.95, 1.05, .97, 1.06, .98, 1.03), shade=SHADE)
        for i in range(3 if grow else 9):
            deg = start + (end - start) * r.uniform(.2, 1.12)
            drop(a, *polar(r.uniform(82, 101) + (7 if fade else 0), deg), r.uniform(2.6, 5.4), deg + 40)
    a.save(f"combat/swing_{style}{frame}")


def bite(frame):
    """Jaws closing: two curved rows of uneven teeth."""
    a = new(96)
    gap = (21, 8, 1.5)[frame]
    for side in (-1, 1):
        for i, (x, h, lean) in enumerate(((17, 11, 3), (31, 17, 1), (47, 20, -1), (63, 16, -3), (77, 10, -4))):
            base = 48 + side * (gap + 18 - abs(x - 47) * .2)
            tip = 48 + side * (gap + 18 - abs(x - 47) * .2 - h)
            form(a, [(x - 7, base, 1), (x, base + side * 3), (x + 7, base, 1), (x + 2 + lean, (base + tip) / 2), (x + lean, tip, 1), (x - 3 + lean * .5, (base + tip) / 2)], weight=1.1, step=1.0)
    if frame == 2:
        for x, y, deg in ((8, 48, 180), (88, 46, -8), (80, 22, -48), (17, 76, 132)):
            drop(a, x, y, 3, deg)
    a.save(f"combat/bite{frame}")


def wave(frame):
    """A breaking wall of water seen from behind the swimmer, pointing along +x."""
    a = new()
    reach = (50, 74, 86)[frame]
    lift = (30, 46, 24)[frame]
    for side in (-1, 1):
        pts = [(100 - 44, 100 + side * 12, 1), (100 - 6, 100 + side * (lift * .9)), (100 + reach * .5, 100 + side * lift), (100 + reach, 100 + side * (lift * .45)),
               (100 + reach + 6, 100 + side * 4, 1), (100 + reach * .55, 100 + side * (lift * .36)), (100 - 2, 100 + side * 9)]
        form(a, pts, WHITE, SHADE, 1.5)
        for i, u in enumerate((.1, .42, .72)):
            x, y = 100 - 8 + reach * u, 100 + side * lift * (.86 + .1 * i % 2)
            form(a, [(x - 9, y, 1), (x - 2, y + side * 12), (x + 9, y + side * 11), (x + 7, y + side * 5), (x + 2, y + side * 7), (x + 4, y - side, 1)], weight=1.1, step=1.2)
        for i in range(4):
            drop(a, 70 + i * 26 + frame * 4, 100 + side * (lift + 14 + (i % 2) * 9), 3.2 - (i % 3) * .5, side * (30 + i * 9))
    a.save(f"combat/wave{frame}")


def surge(frame):
    """A crown of water bursting outward in a ring."""
    a = new()
    base = (34, 56, 72)[frame]
    r = Random(20 + frame)
    points = []
    tongues = 11
    for i in range(tongues):
        deg = i * 360 / tongues + r.uniform(-8, 8)
        tall = r.uniform(12, 25) * (1.0, 1.15, .7)[frame]
        points += [polar(base, deg - 13), polar(base + tall * .55, deg - 3), polar(base + tall, deg + 9) + (1,), polar(base + tall * .45, deg + 8), polar(base - 2, deg + 13)]
    inner = [polar(base - (20, 16, 9)[frame], d * 30 + 9) for d in range(12)]
    ring_d = spline(points, step=2.0)
    hole = spline(inner, step=3.0)
    from world import d_of
    a.parts.append(f'<path d="{d_of(ring_d)}{d_of(hole[::-1])}" fill="{WHITE}" fill-rule="evenodd"/>')
    a.stroke(ring_d + [ring_d[0]], LINE, 1.7, .9, .9, straight=True)
    a.stroke(hole + [hole[0]], LINE, 1.3, .9, .9, straight=True)
    for i in range(12):
        deg = i * 30 + r.uniform(-9, 9)
        drop(a, *polar(base + r.uniform(17, 27), deg), r.uniform(2.6, 4.6), deg)
    a.save(f"combat/surge{frame}")


def ring(index, thin):
    """A broken brush circle: three or four strokes of uneven weight."""
    a = new()
    r = Random(40 + index)
    width = 3.4 if thin else 7.5
    at = r.uniform(0, 360)
    for k, span in enumerate((132, 104, 78) if index % 2 == 0 else (96, 88, 70, 62)):
        pts = [polar(92 + r.uniform(-3.4, 3.4), at + span * i / 5) for i in range(6)]
        a.stroke(pts, WHITE, width * r.uniform(.8, 1.2), .12, .08)
        at += span + r.uniform(8, 20)
    for i in range(3):
        x, y = polar(92 + r.uniform(-7, 7), r.uniform(0, 360))
        form(a, [(x - width * .5, y), (x, y - width * .5), (x + width * .6, y + .4), (x - .4, y + width * .55)], weight=0, step=1)
    a.save(f"combat/brush_{'thin' if thin else 'ring'}{index}")


def bead(index):
    """A hand-inked droplet or mote."""
    a = Art(32, 32, 1.5, 3)
    r = Random(60 + index)
    pts = [polar(11.5 * (1 + r.uniform(-.14, .14)), i * 51.4 + r.uniform(-12, 12), 16, 16) for i in range(7)]
    a.shape(spline(pts, step=1.2), WHITE, SHADE, (-.12, -.16), ink=LINE, weight=2.6)
    a.fill(spline([(11, 12.5), (14.5, 9.6), (15.6, 12), (12.4, 15)], step=.8), WHITE)
    a.save(f"combat/bead{index}")


def pool(index):
    """A soft irregular stain on the ground, no ink line."""
    a = new()
    r = Random(80 + index)
    pts = [polar(84 * (1 + r.uniform(-.13, .12)), i * 32.7 + r.uniform(-9, 9)) for i in range(11)]
    a.fill(spline(pts, step=3), WHITE)
    for i in range(4):
        x, y = polar(r.uniform(92, 97), r.uniform(0, 360))
        a.fill(spline([(x - 5, y), (x, y - 4), (x + 5, y + 1), (x - 1, y + 4)], step=1), WHITE)
    a.save(f"combat/pool{index}")


def fan():
    """The Gardener's sweeping reach: a torn wedge of churned earth, centred, pointing +x."""
    a = new(260)
    r = Random(91)
    rim = [polar(116 * (1 + r.uniform(-.045, .035)), -60 + 120 * i / 10, 130, 130) for i in range(11)]
    a.fill(spline([(130, 130, 1)] + rim + [(130, 130, 1)], step=3), WHITE, .5)
    for i in range(10):
        a.stroke([rim[i], polar(118 + r.uniform(-2, 4), -54 + 12 * i, 130, 130), rim[i + 1]], WHITE, 6.5, .2, .2)
    for side in (-60, 60):
        a.stroke([polar(16, side, 130, 130), polar(64, side * .97, 130, 130), polar(112, side, 130, 130)], WHITE, 4.5, .1, .8)
    for i in range(14):
        x, y = polar(r.uniform(38, 104), r.uniform(-50, 50), 130, 130)
        a.stroke([(x - 6, y - 2), (x, y + 2.4), (x + 5, y - 3)], WHITE, 3, .2, .2)
    a.save("combat/fan")


def root(index):
    """A thorned root shoving up out of the ground; the foot sits at (32, 72)."""
    a = Art(64, 80, 1.8, 3)
    bend = (1, -1, .4)[index]
    top = (32 + 9 * bend, 8 + index * 3)
    a.shape(spline([(20, 73, 1), (25, 58), (24 + 4 * bend, 42), (27 + 7 * bend, 24), top + (1,), (38 + 6 * bend, 27), (36 + 2 * bend, 44), (40, 58), (45, 73, 1), (33, 76)]), "#9a6c46", "#6f4a35")
    for x, y, side in ((25 + 3 * bend, 50, -1), (36 + 4 * bend, 36, 1), (27 + 6 * bend, 26, -1)):
        a.shape(spline([(x, y + 4, 1), (x + side * 11, y - 3, 1), (x + side, y - 4, 1)], step=1), "#e0bd7e", None, weight=1.1)
    a.stroke([(30, 68), (29 + 3 * bend, 50), (33 + 6 * bend, 30), top], "#54362c", 1.6)
    for x, y, rx in ((17, 72, 7), (46, 73, 8), (33, 76, 6)):
        a.shape(spline([(x - rx, y + 2), (x - rx * .3, y - 4), (x + rx * .7, y - 2), (x + rx, y + 3), (x, y + 5)], step=1), "#8b7155", "#6a533f", weight=1.2)
    a.save(f"combat/root{index}")


def sprout():
    a = Art(48, 56, 1.6, 3)
    a.shape(spline([(22, 54, 1), (23, 40), (20, 27), (23.5, 18, 1), (27, 28), (26.5, 41), (28, 54, 1)]), "#748046", "#525c36")
    for tip, turn in (((45, 14), 1), ((5, 20), -1)):
        x, y = 24, 26 if turn > 0 else 33
        mid = ((x + tip[0]) / 2, (y + tip[1]) / 2)
        a.shape(spline([(x, y, 1), (mid[0] - turn * 2, mid[1] - 11), (tip[0], tip[1], 1), (mid[0] + turn * 4, mid[1] + 6)], step=1), "#a7ad66", "#7f8a4b")
        a.stroke([(x, y), mid, (tip[0] - turn * 5, tip[1] + 2)], "#59633a", 1.3)
    a.save("combat/sprout")


def main():
    fan()
    sprout()
    for index in range(3):
        root(index)
    for style in ("plain", "brick", "turtle", "zombie", "mole", "pigeon", "ghost", "water"):
        for frame in range(3):
            swing(style, frame)
    for frame in range(3):
        bite(frame)
        wave(frame)
        surge(frame)
    for index in range(3):
        ring(index, False)
        ring(index, True)
    for index in range(4):
        bead(index)
        pool(index)
    print("brush effects written")


if __name__ == "__main__":
    main()
