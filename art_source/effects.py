"""Illustrated combat props: playing cards, juggling props, balloons, confetti,
toast, crumbs, electric arcs and hand-inked dust rings. SVG only.
    python art_source/effects.py
"""
from math import sin, cos, pi
from random import Random
import importlib.util
from pathlib import Path

spec = importlib.util.spec_from_file_location("base", Path(__file__).with_name("007b.py"))
base = importlib.util.module_from_spec(spec)
spec.loader.exec_module(base)
path, line, group, blob, closed, svg, INK = base.path, base.line, base.group, base.blob, base.closed, base.svg, base.INK

PAPER, CREAM = "#f3e8c8", "#fbf3dc"
RED, BLACK = "#b8473c", "#3a2b33"
CIRCUS = ["#d9604c", "#e5a83e", "#5b9aa0", "#8a6bb4", "#7ea152", "#d98aa6"]


def heart(x, y, s, c):
    return path(f"M{x} {y+s*.9} C{x-s*1.5} {y-s*.1} {x-s*.5} {y-s*1.1} {x} {y-s*.35} C{x+s*.5} {y-s*1.1} {x+s*1.5} {y-s*.1} {x} {y+s*.9}Z", c, 0)


def diamond(x, y, s, c):
    return path(f"M{x} {y-s} Q{x+s*.3} {y} {x+s*.8} {y} Q{x+s*.3} {y} {x} {y+s} Q{x-s*.3} {y} {x-s*.8} {y} Q{x-s*.3} {y} {x} {y-s}Z", c, 0)


def spade(x, y, s, c):
    return (path(f"M{x} {y-s} C{x-s*1.5} {y+s*.2} {x-s*.5} {y+s*.9} {x} {y+s*.3} C{x+s*.5} {y+s*.9} {x+s*1.5} {y+s*.2} {x} {y-s}Z", c, 0)
            + path(f"M{x} {y+s*.2} L{x-s*.35} {y+s*1.1} L{x+s*.35} {y+s*1.1}Z", c, 0))


def club(x, y, s, c):
    return (f'<circle cx="{x}" cy="{y-s*.55}" r="{s*.45}" fill="{c}"/><circle cx="{x-s*.5}" cy="{y+s*.1}" r="{s*.45}" fill="{c}"/>'
            f'<circle cx="{x+s*.5}" cy="{y+s*.1}" r="{s*.45}" fill="{c}"/>' + path(f"M{x} {y} L{x-s*.3} {y+s*1.1} L{x+s*.3} {y+s*1.1}Z", c, 0))


SUITS = {"h": (heart, RED), "d": (diamond, RED), "s": (spade, BLACK), "c": (club, BLACK)}


def card(rank, suit, seed):
    """A worn playing card, 36 x 48 units, drawn with a face of its own."""
    draw, colour = SUITS[suit]
    r = Random(seed)
    parts = [path("M5 3 Q18 0 31 3 Q36 4 35 9 L34 40 Q34 45 29 46 Q18 49 7 46 Q2 45 2 40 L3 9 Q3 4 5 3Z", CREAM, 2.6)]
    parts.append(path("M8 8 Q18 6 28 8 L28 40 Q18 42 8 40Z", PAPER, 1.1, "#b79f78"))
    if rank in "JQK":
        # A small court figure: crowned head and a robe, marked in the suit's colour.
        parts.append(path("M13 26 Q18 20 23 26 L25 40 L11 40Z", colour, 1.6))
        parts.append(f'<circle cx="18" cy="19" r="4.2" fill="#f0cfa0" stroke="{INK}" stroke-width="1.5"/>')
        parts.append(path("M13.5 16 L14.5 11 L16.5 14 L18 10 L19.5 14 L21.5 11 L22.5 16Z", "#e5a83e", 1.3))
    elif rank == "A":
        parts.append(draw(18, 25, 8, colour))
    else:
        n = int(rank)
        spots = [(12, 14), (24, 14), (12, 24), (24, 24), (12, 34), (24, 34), (18, 19), (18, 29), (18, 14), (18, 34)]
        order = {2: [8, 9], 3: [8, 0, 5], 4: [0, 1, 4, 5], 5: [0, 1, 4, 5, 6], 6: [0, 1, 2, 3, 4, 5], 7: [0, 1, 2, 3, 4, 5, 6], 8: [0, 1, 2, 3, 4, 5, 6, 7], 9: [0, 1, 2, 3, 4, 5, 6, 7, 8], 10: list(range(10))}
        for k in order[n]:
            parts.append(draw(spots[k][0], spots[k][1], 3.2, colour))
    parts.append(f'<text x="7.5" y="14" font-size="7.5" font-family="serif" font-weight="bold" fill="{colour}" stroke="none">{rank}</text>')
    parts.append(draw(10, 20, 2.0, colour))
    parts.append(f'<g transform="rotate(180 18 25)"><text x="7.5" y="14" font-size="7.5" font-family="serif" font-weight="bold" fill="{colour}" stroke="none">{rank}</text></g>')
    # A scuffed corner and a slight bend keep repeats from looking stamped.
    parts.append(line(f"M{30+r.uniform(-1,1):.1f} 44 Q{33} {41+r.uniform(-1,1):.1f} 33.6 38", "#b79f78", 1.0))
    return svg(f"fx_card{seed}", 36, 48, "".join(parts), 3)


def balloon(colour, seed):
    r = Random(seed)
    parts = [line("M30 52 Q24 58 30 64 Q36 70 30 76", INK, 1.6)]
    parts.append(path("M25 50 L35 50 L30 56Z", colour, 2))
    parts.append(path(f"M30 4 C44 4 52 16 50 30 C48 42 38 52 30 52 C22 52 12 42 10 30 C8 16 16 4 30 4Z", colour, 2.6))
    parts.append(path("M18 16 Q22 10 28 9 Q23 14 21 22Z", "#fff6e2", 0, opacity=.7))
    parts.append(path(f"M40 {40+r.uniform(-2,2):.1f} Q46 32 47 24", "#000000", 0, opacity=.1))
    svg(f"fx_balloon{seed}", 60, 80, "".join(parts), 3)


def prop(kind, colour, seed):
    """Juggling props: a ball, a club, a ring, a bowling pin and a striped cube."""
    if kind == "ball":
        body = [f'<circle cx="20" cy="20" r="14" fill="{colour}" stroke="{INK}" stroke-width="2.6"/>',
                line("M7 20 Q20 12 33 20", "#fff6e2", 2.2, .7), line("M9 27 Q20 33 31 27", "#00000033", 3),
                path("M12 12 Q15 8 20 7 Q16 11 15 16Z", "#fff6e2", 0, opacity=.65)]
    elif kind == "club":
        body = [path("M20 4 Q27 5 26 14 Q25 22 22 28 L23 46 Q23 50 20 50 Q17 50 17 46 L18 28 Q15 22 14 14 Q13 5 20 4Z", colour, 2.6),
                line("M15 14 Q20 17 25 14", "#fff6e2", 2, .8), line("M17 22 Q20 24 23 22", INK, 1.4)]
    elif kind == "ring":
        body = [f'<circle cx="20" cy="20" r="14" fill="none" stroke="{INK}" stroke-width="9" />', f'<circle cx="20" cy="20" r="14" fill="none" stroke="{colour}" stroke-width="5.4" />',
                line("M8 17 Q10 10 17 8", "#fff6e2", 2, .8)]
    elif kind == "pin":
        body = [path("M20 2 Q25 2 25 8 Q25 13 22 16 Q28 24 27 34 Q26 46 20 48 Q14 46 13 34 Q12 24 18 16 Q15 13 15 8 Q15 2 20 2Z", "#f6ecd4", 2.6),
                path("M14 22 Q20 26 26 22 L26 27 Q20 31 14 27Z", colour, 1.4)]
    else:
        body = [path("M6 12 L22 6 L36 12 L36 30 L22 36 L6 30Z", colour, 2.6), line("M6 12 L22 18 L36 12 M22 18 L22 36", INK, 1.8),
                path("M10 16 L18 19 L18 28 L10 25Z", "#fff6e2", 0, opacity=.35)]
    svg(f"fx_{kind}{seed}", 40, 52, "".join(body), 3)


def jack_in_box():
    parts = [path("M6 30 L38 30 L40 54 Q23 58 4 54Z", "#c9704f", 2.8), path("M4 30 L40 30 L40 36 L4 36Z", "#e5a83e", 2.4),
             line("M10 40 L16 52 M22 40 L28 52 M34 40 L36 50", "#f3e0a8", 2.2),
             line("M22 30 Q14 22 24 14 Q32 6 22 -2", INK, 3), line("M22 30 Q14 22 24 14 Q32 6 22 -2", "#aab0b6", 1.4),
             f'<circle cx="22" cy="-8" r="10" fill="#f6ead2" stroke="{INK}" stroke-width="2.6"/>',
             path("M13 -12 L16 -26 L22 -17 L28 -26 L31 -12Z", "#d9604c", 2.2),
             f'<circle cx="18" cy="-9" r="1.8" fill="{INK}"/><circle cx="26" cy="-9" r="1.8" fill="{INK}"/>',
             path("M18 -4 Q22 0 26 -4", "none", 1.8), f'<circle cx="22" cy="-5.5" r="2" fill="#d9604c"/>']
    svg("fx_box", 44, 80, f'<g transform="translate(0 28)">{"".join(parts)}</g>', 3)


def confetti(seed):
    r = Random(seed)
    colour = CIRCUS[seed % len(CIRCUS)]
    if seed % 3 == 0:
        body = path("M3 8 Q10 0 17 6 Q12 12 3 8Z", colour, 1.8)
    elif seed % 3 == 1:
        body = path("M4 3 L16 1 L17 8 L5 11Z", colour, 1.8)
    else:
        body = line(f"M2 {5+r.uniform(-1,1):.1f} Q8 -1 12 6 Q16 12 22 5", colour, 3.2) + line("M2 5 Q8 -1 12 6 Q16 12 22 5", INK, 1.0, .5)
    svg(f"fx_confetti{seed}", 24, 14, body, 3)


def toast():
    for k, c in enumerate(("#e2b66a", "#c98f4b")):
        body = [path("M6 18 Q4 6 16 8 Q20 2 28 8 Q40 6 38 18 Q42 24 38 30 L38 40 Q22 43 8 40 L8 30 Q2 24 6 18Z", c, 2.8),
                path("M12 16 Q22 12 33 16 L33 34 Q22 37 12 34Z", "#f4dba0" if k == 0 else "#d9a35a", 1.6),
                line("M16 20 L20 24 M26 22 L29 28 M17 30 L22 31", "#a8692e", 1.6, .8)]
        svg(f"fx_toast{k}", 44, 48, "".join(body), 3)


def crumb(seed):
    r = Random(seed)
    parts = [blob(8, 8, 5.4 + r.random() * 2, 4.4 + r.random() * 2, "#dcae62", 1.8, seed, .25, 7),
             path(f"M5 6 Q8 4 {10+r.random()*2:.1f} 6", "none", 1.0, "#f6dc9e")]
    svg(f"fx_crumb{seed}", 16, 16, "".join(parts), 3)


def zap(seed):
    """An inked lightning arc, 120 units long, with a forked twig."""
    r = Random(seed * 17 + 3)
    pts = [(2, 14)]
    x = 2
    while x < 112:
        x += r.uniform(10, 18)
        pts.append((min(x, 118), 14 + r.uniform(-9, 9)))
    d = "M" + " L".join(f"{a:.1f} {b:.1f}" for a, b in pts)
    fork = f"M{pts[3][0]:.1f} {pts[3][1]:.1f} L{pts[3][0]+10:.1f} {pts[3][1]+r.choice([-1,1])*11:.1f} L{pts[3][0]+18:.1f} {pts[3][1]+r.choice([-1,1])*13:.1f}"
    body = [line(d, INK, 8), line(fork, INK, 6), line(d, "#f7e08a", 4.2), line(fork, "#f7e08a", 2.8), line(d, "#fffbe8", 1.6)]
    svg(f"fx_zap{seed}", 120, 28, "".join(body), 3)


def dust_ring(seed):
    """Hand-inked puffs strung along an ellipse, the shockwave of a heavy landing."""
    r = Random(seed + 40)
    parts = []
    n = 13
    for i in range(n):
        a = i * 2 * pi / n + r.uniform(-.12, .12)
        rx, ry = 54, 24
        x, y = 60 + cos(a) * rx, 30 + sin(a) * ry
        s = r.uniform(5, 9) * (1.0 if sin(a) < 0 else 1.25)
        parts.append(blob(x, y, s, s * .8, "#f2e7cf", 2.2, seed * 31 + i, .25, 8))
        parts.append(path(f"M{x-s*.5:.1f} {y-s*.2:.1f} Q{x:.1f} {y-s*.7:.1f} {x+s*.3:.1f} {y-s*.35:.1f}", "none", 1.1, "#fffaf0"))
    svg(f"fx_dustring{seed}", 120, 60, "".join(parts), 3)


def swirl(seed):
    """A curved gust: a tapered inked trail that tails off into feather-like strands."""
    r = Random(seed + 7)
    d1 = f"M4 {30+r.uniform(-3,3):.1f} C30 {4+r.uniform(0,5):.1f} 70 {6+r.uniform(0,6):.1f} 96 {26+r.uniform(-2,2):.1f}"
    d2 = f"M12 {38+r.uniform(-2,2):.1f} C36 {18+r.uniform(0,4):.1f} 64 {20+r.uniform(0,4):.1f} 84 {34+r.uniform(-2,2):.1f}"
    body = [line(d1, INK, 6.4), line(d1, "#eef6f2", 3.4), line(d2, INK, 4.4), line(d2, "#d6e8e2", 2.2),
            line(f"M88 {26} Q100 {20} 106 {26} Q100 {30} 94 {27}", INK, 2.4)]
    svg(f"fx_gust{seed}", 112, 52, "".join(body), 3)


def limbs():
    """Severed pieces for the Zombie: a hand with a torn cuff, a forearm and a boot, each a little different."""
    skin, cuff, shoe = "#8fae79", "#7a3d4a", "#5d4033"
    for k, tone in enumerate((skin, "#9db98a")):
        hand = [path("M4 10 L12 8 L14 22 L6 24Z", cuff, 2.4),
                path("M12 6 Q14 -2 20 0 L40 2 Q44 3 43 7 L46 9 Q49 11 45 14 L47 17 Q48 21 43 21 L44 24 Q43 28 38 26 L22 26 Q13 27 12 18Z", tone, 2.6),
                line("M24 8 L42 9 M24 15 L43 16 M23 22 L40 22", INK, 1.8),
                path("M41 7 L45 7 M43 14 L46 14", "none", 1.2, "#e8dfc0"), line("M13 22 Q10 25 12 29 M9 21 L7 27", "#b24a58", 1.4)]
        svg(f"fx_hand{k}", 52, 34, "".join(hand), 3)
    arm = [path("M4 8 L14 4 L50 6 Q56 8 55 14 Q54 20 48 21 L14 22 L4 20Z", "#6a3a4a", 2.6), path("M44 7 Q56 6 56 14 Q56 20 46 21Z", skin, 2.4),
           path("M4 8 L8 12 L4 16 L9 20 L4 20", "#b24a58", 1.6)]
    svg("fx_arm", 60, 28, "".join(arm), 3)
    leg = [path("M4 6 L28 4 L34 6 Q46 8 48 18 L46 24 L8 24 Q4 20 4 6Z", shoe, 2.6), path("M2 4 L6 4 L6 24 L2 24Z", "#8f6b52", 2.2),
           path("M34 14 L46 14", "none", 1.4, "#e8dfc0"), line("M10 10 Q18 8 26 10", "#f2dcb8", 1.6, .6)]
    svg("fx_leg", 56, 30, "".join(leg), 3)


def sparkle():
    for k, c in enumerate(("#f7e08a", "#ffffff")):
        svg(f"fx_star{k}", 24, 24, path("M12 1 Q13 10 23 12 Q13 14 12 23 Q11 14 1 12 Q11 10 12 1Z", c, 1.8), 3)


def main():
    limbs()
    sparkle()
    cards = [("A", "s"), ("7", "h"), ("K", "d"), ("10", "c"), ("Q", "h"), ("3", "s"), ("J", "d"), ("9", "c")]
    for i, (rank, suit) in enumerate(cards):
        card(rank, suit, i)
    for i, c in enumerate(CIRCUS[:5]):
        balloon(c, i)
    for i, (kind, c) in enumerate([("ball", CIRCUS[0]), ("ball", CIRCUS[2]), ("club", CIRCUS[1]), ("club", CIRCUS[3]), ("ring", CIRCUS[4]), ("pin", CIRCUS[0]), ("cube", CIRCUS[5])]):
        prop(kind, c, i)
    jack_in_box()
    for i in range(9):
        confetti(i)
    toast()
    for i in range(4):
        crumb(i)
    for i in range(3):
        zap(i)
        dust_ring(i)
        swirl(i)
    print("effects written")


main()
