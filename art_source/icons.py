"""Ability icons: one medallion per ability, main attack, dodge and ultimate.

Each icon is a motif drawn in the game's inked style, sometimes with a small
badge motif beside it, on a tinted disc. 64 x 64 units, written as SVG:
    python art_source/icons.py
"""
from math import sin, cos, pi, atan2
from pathlib import Path
import importlib.util

spec = importlib.util.spec_from_file_location("base", Path(__file__).with_name("007b.py"))
base = importlib.util.module_from_spec(spec)
spec.loader.exec_module(base)
blob = base.blob

DEST = Path("assets/illustrated/icons")
INK = "#3b2a2b"
CREAM, BONE, SOIL, SAND = "#f6e7c3", "#eadfc4", "#8a5f3e", "#d9b878"
RED, ORANGE, GOLD, GREEN, TEAL, BLUE, VIOLET, PINK, GREY, DARK = (
    "#c8553d", "#e08a3c", "#e8b94e", "#7d9d4a", "#4f9a94", "#5a86b8", "#8a6bb4", "#d98aa6", "#9a9296", "#5a4a50")


def P(d, fill=CREAM, w=2.4, stroke=INK):
    return f'<path d="{d}" fill="{fill}" stroke="{stroke}" stroke-width="{w}"/>'


def L(d, color=INK, w=2.4, under=True):
    inner = f'<path d="{d}" fill="none" stroke="{color}" stroke-width="{w}"/>'
    if under and color != INK:
        return f'<path d="{d}" fill="none" stroke="{INK}" stroke-width="{w+2.4}"/>' + inner
    return inner


def C(x, y, r, fill=CREAM, w=2.2):
    return f'<circle cx="{x}" cy="{y}" r="{r}" fill="{fill}" stroke="{INK}" stroke-width="{w}"/>'


def E(x, y, rx, ry, fill=CREAM, w=2.2, rot=0):
    return f'<ellipse cx="{x}" cy="{y}" rx="{rx}" ry="{ry}" fill="{fill}" stroke="{INK}" stroke-width="{w}" transform="rotate({rot} {x} {y})"/>'


def star(x, y, r, fill=GOLD, points=5):
    pts = []
    for i in range(points * 2):
        a = -pi / 2 + i * pi / points
        k = r if i % 2 == 0 else r * .46
        pts.append(f"{x+cos(a)*k:.1f} {y+sin(a)*k:.1f}")
    return P("M" + " L".join(pts) + "Z", fill, 2)


def sparks(n=3, r=22, spin=0, color=GOLD):
    return "".join(star(32 + cos(spin + i * 2 * pi / n) * r, 32 + sin(spin + i * 2 * pi / n) * r, 3.6, color) for i in range(n))


# -------------------------------------------------------------------- motifs
def fist(c=CREAM):
    return (P("M17 33 Q16 21 27 21 L40 21 Q48 22 48 31 L48 41 Q48 49 40 49 L27 49 Q18 47 17 33Z", c)
            + L("M26 22 L26 34 M34 22 L34 34 M42 24 L42 34", INK, 2) + P("M17 34 Q10 34 11 41 Q13 46 20 44", c, 2.2))


def claw(c=CREAM):
    return "".join(P(f"M{x} 12 Q{x+10} 30 {x+4} 52 Q{x+1} 32 {x-6} 14Z", c, 2) for x in (20, 31, 42))


def bolt(c=GOLD):
    return P("M36 8 L18 35 L29 35 L24 57 L46 27 L34 27 L40 8Z", c)


def flame(c=ORANGE):
    return (P("M32 8 Q38 22 47 30 Q52 42 44 51 Q36 58 27 52 Q16 46 18 34 Q21 27 27 24 Q27 33 31 34 Q27 20 32 8Z", c)
            + P("M32 32 Q39 40 37 48 Q33 53 28 49 Q25 43 32 32Z", GOLD, 1.8))


def drop(c=BLUE, x=32, y=34, s=1.0):
    return f'<g transform="translate({x} {y}) scale({s}) translate(-32 -34)">' + P("M32 9 Q46 28 47 38 Q46 52 32 54 Q18 52 17 38 Q18 28 32 9Z", c) + L("M24 40 Q25 46 30 48", CREAM, 2.2, False) + "</g>"


def leaf(c=GREEN):
    return P("M14 48 Q12 22 34 12 Q54 14 50 36 Q44 52 14 48Z", c) + L("M16 46 Q32 34 44 20", INK, 2) + L("M28 36 L28 28 M36 29 L40 33", INK, 1.6)


def stones(c=GREY):
    return (blob(24, 40, 12, 9, c, 2.2, 3, .12) + blob(41, 38, 10, 12, "#aaa2a4", 2.2, 4, .12) + blob(32, 28, 9, 8, "#b9b1b2", 2.2, 5, .12)
            + L("M22 38 l4 2 M40 34 l3 4", INK, 1.4, False))


def wing(c=CREAM):
    return (P("M12 44 Q10 22 28 14 Q44 10 54 20 Q46 22 44 28 Q50 30 52 36 Q42 36 38 42 Q40 48 36 52 Q24 54 12 44Z", c)
            + L("M20 40 Q28 28 44 22 M24 46 Q34 36 46 32", INK, 1.8, False))


def feather(c=CREAM):
    return (P("M14 52 Q10 24 36 10 Q52 12 46 34 Q38 50 14 52Z", c) + L("M14 52 Q28 34 44 16", INK, 2.2)
            + L("M24 42 l-6 -3 M30 34 l-7 -4 M36 26 l-7 -4 M30 38 l6 2 M36 30 l6 1", INK, 1.6, False))


def moon(c=GOLD):
    return P("M40 10 Q22 14 20 32 Q20 52 42 56 Q28 48 30 32 Q32 18 40 10Z", c) + star(46, 22, 5, CREAM)


def eye(c=CREAM, iris=VIOLET):
    return (P("M8 32 Q32 8 56 32 Q32 56 8 32Z", c) + C(32, 32, 11, iris) + C(32, 32, 5, INK, 0) + C(36, 28, 2.4, CREAM, 0))


def bubble(c="#cfe6ee"):
    return C(30, 34, 17, c) + L("M20 30 Q22 22 30 20", CREAM, 2.4, False) + C(46, 20, 5, c, 2) + C(52, 32, 3, c, 1.8)


def chain(c=GREY):
    return E(22, 24, 9, 6, c, 2.4, -30) + E(32, 32, 9, 6, "#cdc5c6", 2.4, 30) + E(42, 41, 9, 6, c, 2.4, -30)


def lantern(c=GOLD):
    return (L("M26 14 Q32 6 38 14", INK, 2.4) + P("M22 16 L42 16 L44 24 L20 24Z", DARK) + P("M21 24 L43 24 L45 46 L19 46Z", c)
            + P("M28 28 Q32 36 36 28 Q38 40 32 43 Q26 40 28 28Z", CREAM, 1.6) + P("M18 46 L46 46 L44 52 L20 52Z", DARK))


def tophat(c=VIOLET):
    return P("M12 42 Q32 50 52 42 Q52 48 32 52 Q12 48 12 42Z", c) + P("M20 42 L21 16 Q32 12 43 16 L44 42 Q32 47 20 42Z", c) + P("M20.5 34 Q32 38 43.5 34 L43.8 40 Q32 45 20.2 40Z", RED, 1.8)


def toast(c=SAND):
    return P("M14 26 Q14 12 28 14 Q32 10 36 14 Q50 12 50 26 Q54 34 48 40 L48 52 Q32 55 16 52 L16 40 Q10 34 14 26Z", c) + P("M20 24 Q32 20 44 24 L44 44 Q32 47 20 44Z", "#f2d89a", 1.6)


def gear(c=GREY):
    pts = []
    for i in range(16):
        a = i * pi / 8
        r = 21 if i % 2 == 0 else 15
        pts.append(f"{32+cos(a)*r:.1f} {32+sin(a)*r:.1f}")
    return P("M" + " L".join(pts) + "Z", c) + C(32, 32, 7, "#5a4a50", 2)


def bricks(c="#b9694a"):
    return (P("M10 20 L54 20 L54 30 L10 30Z", c) + P("M10 30 L54 30 L54 40 L10 40Z", "#c97b58") + P("M10 40 L54 40 L54 50 L10 50Z", c)
            + L("M26 20 L26 30 M42 30 L42 40 M22 40 L22 50 M38 40 L38 50 M18 30 L18 40", INK, 2, False))


def shell(c="#8f7a43"):
    return P("M10 44 Q10 16 32 14 Q54 16 54 44 Q32 52 10 44Z", c) + L("M32 14 L32 47 M21 18 Q18 34 20 46 M43 18 Q46 34 44 46", INK, 2, False) + L("M12 38 Q32 46 52 38", INK, 2, False)


def bone(c=BONE):
    return (P("M16 44 Q8 42 10 36 Q6 32 12 28 Q18 28 20 32 L34 22 Q34 16 40 14 Q46 14 46 20 Q52 20 52 26 Q50 32 44 30 L30 42 Q30 48 24 50 Q18 50 16 44Z", c))


def skull(c=BONE):
    return (P("M13 30 Q12 10 32 10 Q52 10 51 30 Q51 38 44 42 L44 50 L20 50 L20 42 Q13 38 13 30Z", c)
            + C(24, 30, 5.4, INK, 0) + C(40, 30, 5.4, INK, 0) + P("M30 38 L32 34 L34 38Z", INK, 1) + L("M25 50 L25 44 M32 50 L32 44 M39 50 L39 44", INK, 1.8, False))


def heart(c=RED):
    return P("M32 54 Q8 38 10 24 Q12 12 24 14 Q30 15 32 22 Q34 15 40 14 Q52 12 54 24 Q56 38 32 54Z", c) + L("M18 22 Q20 18 24 18", CREAM, 2.4, False)


def shield(c=BLUE):
    return P("M32 8 L52 14 Q52 38 32 56 Q12 38 12 14Z", c) + P("M32 14 L46 18 Q45 36 32 48 Q19 36 18 18Z", CREAM, 1.8)


def boot(c=SOIL):
    return P("M20 10 L38 10 L38 34 Q52 36 54 46 L54 50 L16 50 L18 34Z", c) + L("M20 18 L38 18", INK, 2, False) + P("M16 50 L54 50 L54 54 L16 54Z", DARK, 2)


def spiral(c=TEAL):
    d = "M32 32"
    for i in range(1, 60):
        a = i * .32
        d += f" L{32+cos(a)*(i*.38):.1f} {32+sin(a)*(i*.38):.1f}"
    return L(d, c, 4.6)


def cloud(c="#e8e2d4"):
    return P("M16 46 Q6 46 8 36 Q10 28 20 30 Q22 18 34 18 Q46 18 46 30 Q58 30 56 40 Q54 46 46 46Z", c)


def key(c=GOLD):
    return C(22, 24, 10, c) + C(22, 24, 4, INK, 0) + P("M28 31 L52 52 L47 56 L44 52 L41 54 L38 50 L24 37Z", c)


def bell(c=GOLD):
    return P("M32 10 Q16 14 16 34 L12 46 L52 46 L48 34 Q48 14 32 10Z", c) + C(32, 50, 4.4, DARK) + L("M32 6 L32 10", INK, 3)


def note(c=VIOLET):
    return P("M26 12 L48 8 L48 40 Q48 48 40 48 Q34 46 36 40 Q40 36 44 38 L44 16 L30 19 L30 46 Q30 54 22 54 Q16 52 18 46 Q22 42 26 44Z", c)


def record(c=DARK):
    return C(32, 32, 20, c) + C(32, 32, 7, RED) + C(32, 32, 1.6, INK, 0) + L("M17 26 Q20 16 30 13 M47 38 Q44 48 34 51", CREAM, 1.8, False)


def card(c=CREAM, suit="s"):
    suits = {"s": P("M32 22 Q42 34 42 40 Q42 46 36 46 Q33 46 32 43 Q31 46 28 46 Q22 46 22 40 Q22 34 32 22Z", INK, 1),
             "h": heart(RED).replace("stroke-width=\"2.4\"", "stroke-width=\"1\""), "d": P("M32 20 L42 34 L32 48 L22 34Z", RED, 1.4)}
    inner = suits[suit] if suit != "h" else f'<g transform="translate(20 22) scale(.38)">{heart(RED)}</g>'
    return P("M18 10 L46 10 Q50 10 50 14 L50 50 Q50 54 46 54 L18 54 Q14 54 14 50 L14 14 Q14 10 18 10Z", c) + inner


def bunny(c=CREAM):
    return (P("M22 30 Q16 8 22 6 Q28 8 28 26Z", c) + P("M36 26 Q36 8 42 6 Q48 8 42 30Z", c) + E(32, 40, 17, 14, c)
            + C(26, 38, 2, INK, 0) + C(38, 38, 2, INK, 0) + P("M30 43 L34 43 L32 46Z", PINK, 1.2))


def ghost(c="#e9e8f0"):
    return P("M14 54 L14 28 Q14 8 32 8 Q50 8 50 28 L50 54 L43 48 L36 54 L28 48 L21 54Z", c) + C(25, 28, 4, INK, 0) + C(39, 28, 4, INK, 0) + E(32, 38, 3.4, 4.6, INK, 0)


def hand(c=BONE):
    return (P("M18 54 L18 36 Q10 30 14 24 Q18 24 22 30 L22 14 Q26 10 28 14 L29 26 L30 10 Q34 6 36 10 L36 26 L40 14 Q44 12 45 16 L42 30 L48 26 Q52 28 48 34 L46 40 Q46 50 42 54Z", c))


def balloon(c=RED):
    return E(32, 26, 15, 18, c) + P("M29 44 L35 44 L32 49Z", c, 2) + L("M32 49 Q26 54 32 58", INK, 1.8, False) + L("M23 18 Q25 12 31 11", CREAM, 2.4, False)


def jack(c=VIOLET):
    return P("M14 34 L50 34 L48 54 L16 54Z", c) + C(32, 22, 11, CREAM) + P("M20 16 L25 6 L32 14 L39 6 L44 16Z", RED, 2) + C(28, 21, 1.8, INK, 0) + C(36, 21, 1.8, INK, 0) + L("M27 27 Q32 31 37 27", INK, 1.8, False)


def magnet(c=RED):
    return P("M14 52 L14 28 Q14 8 32 8 Q50 8 50 28 L50 52 L38 52 L38 28 Q38 20 32 20 Q26 20 26 28 L26 52Z", c) + P("M14 44 L26 44 L26 52 L14 52Z", CREAM, 2) + P("M38 44 L50 44 L50 52 L38 52Z", CREAM, 2)


def crown(c=GOLD):
    return P("M10 46 L12 20 L24 32 L32 14 L40 32 L52 20 L54 46Z", c) + L("M12 46 L54 46", INK, 2.2, False) + C(32, 16, 2.4, RED, 1.4)


def cord(c=ORANGE):
    return L("M10 44 Q22 18 34 36 Q42 48 54 22", INK, 5) + L("M10 44 Q22 18 34 36 Q42 48 54 22", c, 2.4, False) + P("M48 14 L58 20 L52 28 L42 22Z", GREY, 2)


def bomb(c=DARK):
    return C(30, 38, 17, c) + L("M40 24 Q46 16 52 14", INK, 3) + star(52, 12, 5, ORANGE) + L("M22 34 Q24 30 28 29", CREAM, 2.2, False)


def crack(c=SOIL):
    return P("M8 44 L26 36 L20 28 L36 30 L32 18 L46 32 L54 28 L50 44 L38 40 L34 54 L28 42Z", c, 2.2) + L("M8 44 L26 36 L20 28 L36 30 L32 18", INK, 3, False)


def mound(c=SOIL):
    return blob(32, 42, 22, 12, c, 2.4, 6, .08) + blob(26, 32, 9, 6, "#a87850", 2.2, 7, .1) + blob(40, 34, 6, 4, "#a87850", 2, 8, .1) + stones("#9a9296").replace("<g", "<g")[0:0]


def needle(c=GREY):
    return L("M12 52 L46 12", INK, 5) + L("M12 52 L46 12", c, 2.2, False) + L("M44 14 Q54 20 46 28 Q38 36 50 46", RED, 2.4)


def plane(c=CREAM):
    return P("M8 30 L56 10 L42 54 L32 38Z", c) + L("M56 10 L32 38 L30 50 L28 36", INK, 1.8, False)


def wave(c=BLUE):
    return P("M6 44 Q14 28 26 36 Q30 18 44 14 Q54 20 48 30 Q58 32 58 44 Q40 50 6 44Z", c) + L("M16 42 Q22 34 30 38", CREAM, 2, False)


def cocoon(c="#efe9dc"):
    return E(32, 32, 14, 22, c) + L("M20 18 Q32 26 44 18 M18 30 Q32 40 46 30 M20 42 Q32 50 44 42", INK, 1.8, False)


def wisp(c="#b98ad0"):
    return P("M32 8 Q44 22 46 34 Q48 50 32 54 Q16 50 18 34 Q20 26 26 22 Q26 30 30 30 Q26 18 32 8Z", c) + C(28, 40, 2.2, INK, 0) + C(36, 40, 2.2, INK, 0)


def rune(c=PINK):
    return P("M32 8 L52 32 L32 56 L12 32Z", "#e8d5e4", 2.4) + L("M32 18 L32 46 M24 28 L32 22 L40 28 M24 38 L40 38", c, 3)


def crystal(c=PINK):
    return P("M32 6 L46 22 L40 56 L24 56 L18 22Z", c) + L("M32 6 L32 56 M18 22 L46 22", INK, 1.6, False) + L("M24 14 L22 24", CREAM, 2, False)


def coin(c=GOLD):
    return C(32, 32, 20, c) + C(32, 32, 13, c, 1.8) + star(32, 32, 8, CREAM)


def arrow(c=ORANGE):
    return P("M10 26 L36 26 L36 14 L56 32 L36 50 L36 38 L10 38Z", c)


def footprints(c=GREEN):
    return E(24, 24, 7, 10, c, 2.2, -14) + E(42, 42, 7, 10, c, 2.2, -14) + "".join(C(x, y, 2, c, 1.6) for x, y in [(19, 11), (23, 9), (27, 10), (37, 29), (41, 27), (45, 28)])


def jaws(c=BONE):
    return (P("M10 30 Q32 6 54 30 Q32 22 10 30Z", c) + P("M10 34 Q32 58 54 34 Q32 42 10 34Z", c)
            + "".join(P(f"M{x} 29 L{x+3} 36 L{x+6} 29Z", CREAM, 1.4) for x in (18, 28, 38)) + "".join(P(f"M{x} 40 L{x+3} 34 L{x+6} 40Z", CREAM, 1.4) for x in (22, 32)))


def jar(c=GREEN):
    return P("M20 14 L44 14 L44 20 Q52 26 50 44 Q48 54 32 54 Q16 54 14 44 Q12 26 20 20Z", "#cfe0c4", 2.4) + blob(32, 44, 14, 7, c, 0, 9, .06) + P("M18 10 L46 10 L46 16 L18 16Z", SOIL, 2)


def web(c=CREAM):
    pts = ""
    for i in range(8):
        a = i * pi / 4
        pts += f"M32 32 L{32+cos(a)*24:.1f} {32+sin(a)*24:.1f} "
    rings = "".join("M" + " L".join(f"{32+cos(i*pi/4)*r:.1f} {32+sin(i*pi/4)*r:.1f}" for i in range(9)) for r in (9, 17))
    return L(pts + rings, INK, 2.6) + L(pts + rings, c, 1, False)


def wing_dust(c="#e8c35a"):
    return wing(CREAM) + "".join(C(14 + i * 8, 52 - (i % 3) * 5, 2.2, c, 1.4) for i in range(6))


def tail(c=TEAL):
    return P("M30 8 Q42 14 38 30 Q34 42 44 50 Q52 54 56 50 Q54 60 44 58 Q28 54 30 40 Q30 28 26 20Z", c) + L("M34 22 Q38 28 36 34", INK, 1.6, False)


def pearl(c="#f0ecf4"):
    return P("M8 36 Q10 52 32 54 Q54 52 56 36 Q44 42 32 40 Q20 42 8 36Z", "#c9a0a6", 2.4) + C(32, 30, 11, c) + L("M26 26 Q28 22 33 22", "#ffffff", 2.4, False)


def sock(c=PINK):
    return P("M22 8 L40 8 L40 32 Q54 36 52 46 Q48 54 36 52 Q24 50 22 40Z", c) + L("M22 16 L40 16", INK, 2, False) + L("M30 36 l4 4 M26 40 l4 4", CREAM, 1.8, False)


def bat(c=DARK):
    return P("M8 30 Q16 20 28 24 L32 18 L36 24 Q48 20 56 30 Q48 28 44 34 Q40 30 36 36 L32 44 L28 36 Q24 30 20 34 Q16 28 8 30Z", c)


def puddle_splash(c=TEAL):
    return blob(32, 44, 22, 8, c, 2.4, 12, .08) + drop(c, 32, 26, .7)


def bunny_hat(c=VIOLET):
    return tophat(c).replace("translate", "translate") + "<g transform=\"translate(16 -4) scale(.56)\">" + bunny() + "</g>"


def dumbbell(c=GREY):
    return "".join(P(p, c) for p in ("M8 22 L16 22 L16 42 L8 42Z", "M48 22 L56 22 L56 42 L48 42Z", "M16 28 L48 28 L48 36 L16 36Z"))


def drum(c=RED):
    return E(32, 24, 20, 8, CREAM) + P("M12 24 L12 44 Q32 56 52 44 L52 24 Q32 34 12 24Z", c) + L("M14 28 L26 46 L36 30 L46 48", INK, 1.8, False)


def paper(c=CREAM):
    return P("M12 10 L40 10 L52 22 L52 54 L12 54Z", c) + P("M40 10 L40 22 L52 22Z", "#d6c79e", 1.8) + L("M18 30 L46 30 M18 38 L46 38 M18 46 L38 46", INK, 1.8, False)


def spiderweb_trail(c="#cfc7d4"):
    return web(c)


def sun(c=GOLD):
    rays = "".join(L(f"M{32+cos(i*pi/4)*17:.1f} {32+sin(i*pi/4)*17:.1f} L{32+cos(i*pi/4)*26:.1f} {32+sin(i*pi/4)*26:.1f}", GOLD, 3.2) for i in range(8))
    return rays + C(32, 32, 13, c)


def orbit(c=GREY):
    return L("M10 32 Q32 8 54 32 Q32 56 10 32Z", INK, 2, False) + stones(c).replace("translate", "translate") if False else (
        L("M8 34 Q32 6 56 34 Q32 62 8 34Z", INK, 2, False) + C(12, 34, 5, c) + C(32, 15, 5, "#aaa2a4") + C(52, 34, 5, c) + C(32, 53, 5, "#aaa2a4"))


def whistle(c=GOLD):
    return P("M10 30 L36 24 Q46 20 52 28 Q56 40 46 46 Q36 50 28 44 L10 40Z", c) + C(44, 34, 4, DARK, 1.8)


def broom(c=GOLD):
    return L("M12 54 L44 14", INK, 5) + L("M12 54 L44 14", SOIL, 2.4, False) + P("M38 12 L54 24 L48 34 L32 22Z", c)


def tag(c=SAND):
    return P("M14 20 L38 8 L54 24 L46 50 L22 54Z", c) + C(24, 20, 2.6, INK, 0) + L("M28 28 L44 30 M26 36 L42 38", INK, 1.8, False)


def star_badge():
    return star(32, 32, 20, GOLD)


def sparkle():
    return star(32, 30, 14, GOLD, 4) + star(46, 46, 6, CREAM, 4)


def hourglass(c=SAND):
    return P("M16 10 L48 10 Q48 28 34 32 Q48 36 48 54 L16 54 Q16 36 30 32 Q16 28 16 10Z", "#d9edf0") + P("M24 46 Q32 38 40 46 L40 54 L24 54Z", c, 1.8)


def cat_eye():
    return eye(CREAM, GOLD)


def scarecrow():
    return P("M14 54 L18 30 L10 22 L22 24 L26 8 L38 8 L42 24 L54 22 L46 30 L50 54Z", SAND)


MOTIFS = {k: v for k, v in globals().items() if callable(v) and k not in ("P", "L", "C", "E", "star", "sparks", "blob", "drop") and not k.startswith("_")}
MOTIFS["drop"] = drop

DECOR = {
    "": lambda: "", "sparks": lambda: sparks(3, 25, .5), "ring": lambda: L("M32 6 A26 26 0 1 1 31.9 6", GOLD, 2.2, False),
    "lines": lambda: L("M6 20 L18 20 M4 30 L14 30 M6 40 L18 40", INK, 2.4, False), "up": lambda: P("M46 14 L54 24 L49 24 L49 34 L43 34 L43 24 L38 24Z", GREEN, 1.8),
    "down": lambda: P("M46 34 L54 24 L49 24 L49 14 L43 14 L43 24 L38 24Z", RED, 1.8), "drops": lambda: "".join(drop(BLUE, 12 + i * 20, 12 + (i % 2) * 38, .26) for i in range(3)),
    "double": lambda: sparks(2, 26, 1.0), "shock": lambda: L("M8 54 Q32 40 56 54 M14 58 Q32 48 50 58", GOLD, 2.6),
}

# Each entry: id -> (motif, ground colour, badge motif or "", decoration)
TILE = {"a": ORANGE, "p": TEAL, "u": VIOLET, "m": "#c9a26a", "d": "#7aa3b8"}

ICONS = {
    # Nobody & Puddle
    "bash": ("fist", "a", "", "shock"), "burst": ("drop", "a", "sparkle", ""), "glob": ("puddle_splash", "a", "", ""),
    "seam": ("needle", "p", "", ""), "skate": ("wave", "p", "", "lines"), "lining": ("shield", "p", "", ""), "eddy": ("spiral", "p", "", ""),
    "stitch": ("sock", "p", "needle", ""), "stillwater": ("drop", "p", "moon", ""), "scrap_toss": ("paper", "a", "arrow", "lines"),
    "paper_whirl": ("plane", "a", "spiral", ""), "making_do": ("tag", "p", "gear", ""), "riptide": ("wave", "a", "arrow", ""),
    "fluid_form": ("drop", "p", "up", ""),
    # Rat
    "rotten_bite": ("jaws", "a", "", ""), "filthy_trail": ("footprints", "a", "", "drops"), "plague_bomb": ("bomb", "a", "cloud", ""),
    "scavenger": ("jar", "p", "coin", ""), "contamination": ("skull", "p", "drop", ""), "dirty_fighter": ("fist", "p", "footprints", ""),
    # Clown
    "jack_box": ("jack", "a", "", "sparks"), "punchline": ("balloon", "a", "fist", ""), "balloon_trouble": ("balloon", "a", "bomb", "double"),
    "last_laugh": ("heart", "p", "star_badge", ""), "practical_joke": ("key", "p", "bell", ""), "comedy_errors": ("sock", "p", "star_badge", ""),
    # Mole
    "surprise_excavation": ("mound", "a", "claw", "up"), "sinkhole": ("spiral", "a", "mound", ""), "fault_line": ("crack", "a", "", "shock"),
    "ambush_predator": ("eye", "p", "claw", ""), "aftershock": ("crack", "p", "wave", ""), "seismic_awareness": ("eye", "p", "mound", ""),
    # Magician
    "hat_trick": ("tophat", "a", "star_badge", ""), "rabbit_rally": ("bunny", "a", "arrow", "lines"), "big_bunny": ("bunny", "a", "up", "ring"),
    "multiplying_rabbits": ("bunny", "p", "double", ""), "strength_numbers": ("bunny", "p", "dumbbell", ""), "parting_gift": ("bunny", "p", "heart", ""),
    # Toaster
    "pop_bomb": ("toast", "a", "bomb", ""), "cord_arc": ("cord", "a", "bolt", ""), "crumb_spill": ("toast", "a", "stones", "drops"),
    "thermostat": ("flame", "p", "gear", ""), "conductive": ("bolt", "p", "cord", ""), "warm_welcome": ("toast", "p", "heart", ""),
    # Brick
    "demolition": ("bricks", "a", "fist", "shock"), "stone_orbit": ("orbit", "a", "", ""), "tremor_line": ("crack", "a", "bricks", "lines"),
    "mortar": ("bricks", "p", "drop", ""), "crumbling_blow": ("fist", "p", "stones", ""), "rubble": ("stones", "p", "shield", ""),
    # Turtle
    "shell_guard": ("shell", "a", "shield", ""), "lantern_ward": ("lantern", "a", "shield", ""), "shell_cannon": ("shell", "a", "arrow", "lines"),
    "elder_patience": ("hourglass", "p", "leaf", ""), "moss_mend": ("leaf", "p", "heart", ""), "thorned_ruins": ("leaf", "p", "claw", ""),
    # Zombie
    "grasping_hand": ("hand", "a", "arrow", ""), "limb_lob": ("bone", "a", "arrow", "lines"), "grave_waltz": ("boot", "a", "note", ""),
    "second_helping": ("jaws", "p", "heart", ""), "refuses_rest": ("heart", "p", "bone", ""), "desperate_manners": ("tophat", "p", "fist", ""),
    # Pigeon
    "dive_bomb": ("wing", "a", "arrow", "down"), "delivery": ("paper", "a", "wing", ""), "wing_gust": ("wing", "a", "cloud", "lines"),
    "lightweight": ("feather", "p", "up", ""), "shiny_things": ("coin", "p", "sparkle", ""), "royal_presence": ("crown", "p", "", "ring"),
    # Moth
    "hypnotic_dust": ("wing_dust", "a", "eye", ""), "guiding_light": ("lantern", "a", "sun", ""), "silk_cocoon": ("cocoon", "a", "", ""),
    "drawn_to_light": ("moon", "p", "arrow", ""), "lingering_dust": ("wing_dust", "p", "hourglass", ""), "soft_glow": ("sun", "p", "", ""),
    # Mermaid
    "sirens_call": ("note", "a", "wave", ""), "bubble_prison": ("bubble", "a", "chain", ""), "undertow": ("spiral", "a", "wave", ""),
    "resonance": ("note", "p", "double", ""), "encore": ("note", "p", "star_badge", "ring"), "pearl_diver": ("pearl", "p", "", ""),
    # Ghost
    "possession": ("ghost", "a", "hand", ""), "haunting": ("ghost", "a", "chain", "sparks"), "fright_wail": ("ghost", "a", "", "shock"),
    "between_worlds": ("ghost", "p", "moon", ""), "skittish": ("ghost", "p", "boot", "lines"), "long_shadow": ("moon", "p", "ghost", ""),
    # DJ
    "bass_drop": ("drum", "a", "", "shock"), "vinyl_shot": ("record", "a", "arrow", "lines"), "loop_station": ("record", "a", "spiral", ""),
    "in_the_groove": ("note", "p", "up", ""), "perfect_pitch": ("bell", "p", "note", ""), "feedback": ("whistle", "p", "wave", ""),
    # Necromancer
    "rise_again": ("hand", "a", "skull", "up"), "necessary_sacrifice": ("skull", "a", "bomb", ""), "miasma_cloud": ("cloud", "a", "skull", ""),
    "soul_collector": ("lantern", "p", "wisp", ""), "grave_hunger": ("jaws", "p", "wisp", ""), "wisp_release": ("wisp", "p", "arrow", ""),
    # Hyppoe
    "elemental_weave": ("rune", "a", "star_badge", "ring"), "spellcraft": ("crystal", "a", "double", ""), "cloud_burst": ("cloud", "a", "bolt", ""),
    "curiosity": ("eye", "p", "star_badge", ""), "soft_landing": ("cloud", "p", "feather", ""), "rune_memory": ("rune", "p", "hourglass", ""),
    # Main attacks (one per guest)
    "main_nobody": ("fist", "m", "", ""), "main_puddle": ("drop", "m", "lines", ""), "main_rat": ("jaws", "m", "", ""), "main_clown": ("balloon", "m", "", ""),
    "main_mole": ("claw", "m", "mound", ""), "main_magician": ("card", "m", "", ""), "main_toaster": ("toast", "m", "arrow", ""), "main_brick": ("bricks", "m", "fist", ""),
    "main_turtle": ("jaws", "m", "shell", ""), "main_zombie": ("bone", "m", "fist", ""), "main_pigeon": ("feather", "m", "", "lines"), "main_moth": ("wing_dust", "m", "", ""),
    "main_mermaid": ("note", "m", "wave", ""), "main_ghost": ("hand", "m", "ghost", ""), "main_dj": ("record", "m", "note", ""), "main_necromancer": ("skull", "m", "arrow", ""),
    "main_hyppoe": ("sparkle", "m", "rune", ""),
    # Dodges
    "roll": ("spiral", "d", "boot", ""), "surge": ("wave", "d", "arrow", ""), "scurry": ("footprints", "d", "", "lines"), "slapstick": ("boot", "d", "star_badge", ""),
    "scramble": ("claw", "d", "mound", "lines"), "vanishing_act": ("tophat", "d", "cloud", ""), "pop_up": ("toast", "d", "up", ""), "scatter": ("bricks", "d", "arrow", "lines"),
    "shell_spin": ("shell", "d", "spiral", ""), "lurch": ("boot", "d", "bone", ""), "flutter": ("feather", "d", "wing", "lines"), "wing_flicker": ("wing_dust", "d", "arrow", ""),
    "tidal_glide": ("tail", "d", "wave", ""), "phase_shift": ("ghost", "d", "arrow", "lines"), "beat_skip": ("note", "d", "boot", ""), "grave_mist": ("cloud", "d", "skull", ""),
    "blink": ("sparkle", "d", "cloud", ""),
    # Ultimates
    "flash_flood": ("wave", "u", "bolt", "ring"), "infestation": ("jaws", "u", "footprints", "ring"), "grand_finale": ("balloon", "u", "star_badge", "ring"),
    "underground_uprising": ("mound", "u", "claw", "ring"), "rabbitastrophe": ("bunny", "u", "bomb", "ring"), "breakfast_rush": ("toast", "u", "flame", "ring"),
    "cathedral_fall": ("bricks", "u", "arrow", "ring"), "sanctuary_bloom": ("shell", "u", "leaf", "ring"), "unrestful_night": ("hand", "u", "moon", "ring"),
    "birds_feather": ("wing", "u", "crown", "ring"), "lunar_bloom": ("moon", "u", "wing_dust", "ring"), "sea_song": ("note", "u", "pearl", "ring"),
    "other_side": ("ghost", "u", "eye", "ring"), "absolute_banger": ("record", "u", "star_badge", "ring"), "dead_remember": ("skull", "u", "hand", "ring"),
    "impossible_spell": ("crystal", "u", "sparkle", "ring"),
}


def medallion(name, spec):
    motif, kind, badge, deco = spec
    fill = TILE[kind]
    body = [C(32, 32, 29.5, fill, 3), blob(32, 31, 24.5, 24.5, "#ffffff", 0, hash(name) % 97, .01, 14).replace('fill="#ffffff"', 'fill="#ffffff" fill-opacity=".14"')]
    body.append(f'<g transform="translate(32 33) scale(.64) translate(-32 -32)">{MOTIFS[motif]()}</g>')
    if deco:
        body.append(f'<g transform="translate(32 32) scale(.82) translate(-32 -32)">{DECOR[deco]()}</g>')
    if badge:
        body.append(f'<g transform="translate(34 33) scale(.36) translate(0 0)">{MOTIFS[badge]() if badge in MOTIFS else DECOR[badge]()}</g>')
    return "".join(body)


if __name__ == "__main__":
    DEST.mkdir(parents=True, exist_ok=True)
    missing = []
    for name, spec in ICONS.items():
        for part in spec[:1] + spec[2:3]:
            if part and part not in MOTIFS and part not in DECOR:
                missing.append((name, part))
    if missing:
        raise SystemExit(f"unknown motifs {missing}")
    for name, spec in ICONS.items():
        (DEST / f"{name}.svg").write_text(
            f'<svg xmlns="http://www.w3.org/2000/svg" width="128" height="128" viewBox="0 0 64 64" stroke-linecap="round" stroke-linejoin="round">'
            f'{medallion(name, spec)}</svg>', encoding="utf-8")
    print(len(ICONS), "icons written")
