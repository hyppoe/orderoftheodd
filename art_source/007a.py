"""Original 007A contours drawn for the 640 x 360 canvas."""
from pathlib import Path
from math import sin, pi

DEST = Path("assets/illustrated")
INK = "#342329"


def path(points, fill, width=2.6, ink=INK):
    return f'<path d="{points}" fill="{fill}" stroke="{ink if width else "none"}" stroke-width="{width}"/>'


def line(points, color=INK, width=2):
    return path(points, "none", width, color)


def group(parts, transform=""):
    return f'<g transform="{transform}">'+''.join(parts)+'</g>'


def rat(t, blink):
    return [
        line(f"M38 67 Q16 {77+t*3} 13 57 Q11 46 19 43 Q25 39 27 46 Q29 51 23 59", INK, 5),
        line(f"M38 67 Q16 {77+t*3} 13 57 Q11 46 19 43 Q25 39 27 46 Q29 51 23 59", "#bf807c", 2.8),
        path("M27 67 Q29 54 38 50 L57 51 Q66 58 68 70 L58 72 48 68 39 73Z", "#685361"),
        path("M32 66 Q25 68 25 72 L39 73 44 68 Q40 64 39 62Z", "#c08584"),
        path("M54 65 Q61 63 68 67 L70 72 57 72Z", "#765e69"),
        group([
            path("M54 37 Q60 30 56 22 Q53 12 59 8 Q67 4 73 12 Q80 20 71 32 L65 37Z", "#765b6a"),
            path("M60 26 Q57 15 63 11 Q70 9 73 18 Q73 25 67 30Z", "#cb8a8b", 1.3),
            path("M37 41 Q23 41 21 29 Q18 15 28 12 Q40 7 48 19 Q53 27 48 34Z", "#765b6a"),
            path("M27 31 Q24 21 30 16 Q39 13 44 22 Q47 28 43 34 Q36 39 27 31Z", "#cb8a8b", 1.3),
            path("M33 47 L30 44 37 39 35 36 42 32 44 28 50 29 53 26 Q62 27 71 34 L83 40 Q87 44 80 48 L68 51 59 54 48 58 38 55 40 51 32 52Z", "#816773"),
            path("M66 49 L77 48 Q79 54 74 56 L70 55 67 56Z", "#eee0bc", 1.6),
            path("M78 40 Q86 39 86 43 Q86 46 80 47 L77 44Z", "#503941", 1.8),
            line("M70 47 Q64 45 58 49", INK, 1.3),
            line("M51 36 Q57 38 63 34", INK, 2) if blink else path("M50 36 L64 33 Q64 44 56 44 Q51 43 50 36Z", "#eac681", 1.7),
            line("M55 36 L56 39", INK, 2.7) if not blink else "",
            line("M45 43 L41 45 M48 46 L43 48 M77 49 L84 50", "#5d4756", 1.6),
        ], f"translate(0 {t*1.3:.2f})"),
        path("M36 52 L31 57 39 56 35 63 44 60 53 66 64 54 58 52 46 57Z", "#9f4d48"),
        line("M44 58 L51 62", "#c36b5c", 1.4),
    ]


def clown(t, blink):
    return [
        path(f"M42 {61+t*2} L55 62 53 69 43 70Z", "#73516b", 2),
        path("M39 63 Q45 64 43 69 Q39 75 24 72 Q20 70 24 66 Q28 62 39 63Z", "#a34e48"),
        path("M53 64 Q61 62 65 65 Q72 68 67 73 Q58 76 48 72 L48 68Z", "#b96052"),
        line("M25 70 Q34 72 39 68 M52 72 Q60 73 66 70", "#d28566", 1.4),
        path("M37 44 L52 43 58 53 56 64 Q49 68 37 64 L33 57Z", "#b46152"),
        path("M38 45 L41 46 39 62 34 59 31 53Z", "#e4d1a7", 1.3),
        path("M51 45 L54 46 57 60 54 64 51 55Z", "#e4d1a7", 1.3),
        path("M42 50 L46 49 49 52 47 56 43 56 40 53Z", "#e6bb71", 1.5),
        path("M44 57 Q50 55 50 60 Q49 64 44 63 Q41 61 44 57Z", "#bea06c", 1.5),
        line("M43 52 L46 53 M45 60 L48 59", INK, 1.2),
        path(f"M33 49 Q28 50 26 {57+t*2} L22 57 Q18 62 23 64 L28 62 31 64 Q35 62 31 59 L37 54Z", "#e9d5aa", 2),
        path("M55 49 Q61 49 61 55 Q68 55 68 60 Q64 64 61 60 Q56 64 56 60 L52 55Z", "#e3cca3", 2),
        group([
            path("M33 37 Q21 37 27 45 Q31 49 38 45 Q40 52 48 47 Q55 50 60 44 Q66 40 60 38Z", "#c99053"),
            path("M30 30 Q20 15 13 37 L10 43 Q7 28 13 16 Q19 4 27 11 L39 20 Q48 5 57 9 Q59 11 55 17 L48 25Z", "#a85054"),
            path("M15 17 Q22 9 28 15 L32 20 26 21 19 18 14 28Z", "#cd8963", 0),
            path("M9 40 Q15 38 16 45 Q14 50 9 48 Q4 47 5 43Z", "#e8b976", 1.8),
            path("M56 6 Q60 3 65 7 Q67 10 63 14 Q59 17 55 12Z", "#edc181", 1.8),
            path("M29 23 Q37 15 49 19 Q60 21 62 33 Q59 42 48 44 Q36 46 28 40 Q23 34 29 23Z", "#e6cdad"),
            path("M54 28 Q64 23 68 30 Q71 35 63 38 Q56 40 53 35Z", "#b85d51", 2),
            path("M30 34 Q36 30 38 36 Q36 40 32 39Z", "#cf8879", 0),
            line("M35 26 L42 32 M41 25 L36 32 M48 23 L53 28 M52 22 L48 28", INK, 1.8) if not blink else line("M34 30 L41 32 M47 28 L52 28"),
            line("M39 36 Q45 41 52 36 M44 19 L44 22 46 23", "#65454a", 1.35),
        ], f"rotate({t*4:.2f} 44 44)"),
    ]


def mole(t, blink):
    return [
        path("M25 67 Q32 63 44 69 L40 74 23 74 20 72Z", "#735048"),
        path("M59 64 Q68 64 73 69 L72 74 53 73Z", "#735048"),
        path("M22 55 Q18 43 23 32 Q32 16 51 17 Q64 16 73 33 Q80 48 75 64 Q70 73 59 72 L45 73 Q28 72 22 64Z", "#845c48"),
        path("M25 62 Q46 70 68 61 L65 69 Q55 75 38 72 Q26 70 25 62Z", "#68483e", 0),
        path("M25 34 L39 29 43 36 23 41Z", "#60453c", 1.9),
        path("M41 65 L70 62 67 68 43 72 29 67 29 62Z", "#593d37", 1.9),
        path("M49 64 L57 63 59 69 49 72Z", "#bc8a55", 1.7),
        line("M52 66 L55 66", INK, 1.4),
        group([
            path("M36 30 Q39 24 46 26 Q53 30 52 40 Q50 49 43 49 Q35 45 34 39 Q33 34 36 30Z", "#624237", 2.3),
            path("M39 30 Q43 27 47 31 Q52 36 48 43 Q44 47 40 43 Q36 39 39 30Z", "#e9d6af", 1.3),
            path("M57 26 Q64 22 69 29 Q75 36 69 42 Q64 46 59 42 Q53 35 57 26Z", "#5f4139", 2),
            path("M59 29 Q64 25 68 30 Q72 34 68 39 Q64 42 61 39Z", "#e9d6af", 1.4),
            line("M51 33 L57 32 M42 39 L46 34 M62 35 L64 31", "#b78562", 1.4),
            path("M55 42 Q60 37 67 38 L84 32 Q86 32 82 38 L70 47 Q60 51 55 47Z", "#c68682", 2),
            path("M57 50 Q61 47 65 49 L65 53 Q60 56 57 53Z", "#cf9f78", 1.3),
        ], f"translate(0 {t*1.1:.2f})"),
        path("M32 51 Q39 49 44 55 Q48 61 49 67 L44 65 44 71 Q39 70 36 65 L37 71 Q30 68 28 62 Q26 56 32 51Z", "#d8ab82"),
        path("M65 48 Q70 45 76 48 Q84 54 84 63 L79 60 80 66 74 62 72 66 68 61 65 62 Q59 54 65 48Z", "#d9ad83"),
        line("M33 57 Q37 60 41 65 M69 52 Q74 56 77 60", "#aa7a5b", 1.4),
    ]


def magician(t, blink):
    return [
        group([
            path("M34 40 Q43 38 55 40 L63 49 Q62 60 70 70 Q64 69 59 66 L59 72 Q46 69 37 70 L25 73 Q27 61 27 55Z", "#684962"),
            path("M38 45 Q45 49 54 45 L57 66 Q50 69 39 68 L35 64Z", "#9f554f", 1.6),
            path("M57 43 Q60 47 60 54 Q63 63 68 68 L62 66 56 58Z", "#b46a5b", 0),
            path("M47 49 L49 54 54 55 49 57 47 62 45 58 41 56 45 54Z", "#e9b56c", 1),
            path("M29 15 Q39 9 50 10 Q61 11 67 16 L62 28 60 36 Q64 38 73 35 Q80 33 78 38 Q73 45 61 46 L60 47 Q58 55 48 54 L38 52 35 47 Q22 46 21 41 Q19 36 32 34 30 23Z", "#594057"),
            path("M32 30 Q46 24 61 29 L60 35 Q44 31 33 35Z", "#a05450", 1.8),
            path("M35 41 Q46 40 60 44 L59 47 Q57 54 48 53 L38 51Z", "#3e2a3c", 1.6),
            line("M25 39 Q34 33 43 36 Q58 42 70 39", "#846078", 2),
            line("M41 20 L39 17 M59 21 L60 18", "#9c726c", 1.2),
            line("M42 46 L44 46 M52 47 L54 47", "#f1cb89", 2.3) if blink else path("M42 43 Q45 42 45 46 Q45 51 42 50 Q40 49 42 43 M52 44 Q55 43 55 48 Q54 52 52 50 Q51 48 52 44", "#f6d18d", 0),
        ], f"translate(0 {t*2.3:.2f})"),
        path(f"M24 {48+t*3} Q16 46 12 51 Q9 55 13 56 L18 55 Q12 62 17 64 Q20 64 23 59 Q20 66 25 64 L30 56 Q33 51 27 48Z", "#ebd8ae", 2),
        path(f"M67 {48-t*3} Q73 47 80 50 Q86 54 82 56 L77 54 Q83 60 80 61 Q77 62 73 57 Q76 63 72 62 L65 56 Q61 52 67 48Z", "#ebd8ae", 2),
    ]


def bunny(t, blink):
    return [
        path("M30 65 Q23 58 34 56 Q43 44 54 53 Q66 54 67 65 L61 71 42 72 31 68Z", "#e7d6b0"),
        path("M38 54 Q27 37 34 31 Q40 27 46 49 Q49 26 55 30 Q61 34 55 51 Q64 55 61 63 Q57 70 45 67 Q35 66 34 60Z", "#f0dfb8"),
        line("M36 35 Q38 41 40 46 M54 35 L51 47", "#bf827f", 2),
        line("M43 56 L44 57 M54 55 L55 56", INK, 2.4),
        path("M46 59 L51 58 49 62Z", "#b97c76", 0),
        line("M48 62 L48 63 52 63", INK, 1.2),
    ]


def write(name, illustrations):
    width = 96 * min(len(illustrations), 4)
    height = 84 * ((len(illustrations)+3)//4)
    frames = ''.join(group(parts, f"translate({i%4*96} {i//4*84})") for i, parts in enumerate(illustrations))
    svg = f'<svg xmlns="http://www.w3.org/2000/svg" width="{width*2}" height="{height*2}" viewBox="0 0 {width} {height}" stroke-linecap="round" stroke-linejoin="round">{frames}</svg>'
    (DEST / f"order_{name}.svg").write_text(svg, encoding="utf-8")


for hero in (rat, clown, mole, magician, bunny):
    amplitudes = [1] if hero == bunny else [1, 1.75, 2.35]
    write(hero.__name__, [hero(sin(i*pi/2)*amplitude, i == 3 and amplitude == 1) for amplitude in amplitudes for i in range(4)])
    if hero != bunny:
        write(hero.__name__+"_portrait", [hero(0, False)])
