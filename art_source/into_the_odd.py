from pathlib import Path
from math import pi, sin, exp
from random import Random
import struct
import wave

DEST = Path("assets/illustrated")
INK = "#49312d"


def path(d, fill="none", stroke=INK, width=2.8):
    return (f'<path d="{d}" fill="{fill}" stroke="{stroke}" stroke-width="{width}"'
            ' stroke-linecap="round" stroke-linejoin="round"/>')


def group(parts, transform):
    return f'<g transform="{transform}">{"".join(parts)}</g>'


def image(name, width, height, parts):
    (DEST / f"{name}.svg").write_text(
        f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {width} {height}" '
        f'width="{width*3}" height="{height*3}">{"".join(parts)}</svg>\n', encoding="utf-8"
    )


def roots(x, y, angle=0, scale=1):
    parts = [
        path("M-36 1 Q-14 -6 -6 -25 T22 -45 Q34 -50 38 -64 Q38 -45 27 -38 Q13 -28 13 -18 Q30 -29 38 -26 Q30 -21 27 -13 L39 -15 Q25 -5 6 0 Q-8 11 -36 1Z", "#76513a"),
        path("M-24 1 Q-8 -6 1 -20 Q8 -34 26 -43 M13 -14 Q20 -15 28 -21", "#a17549", "none"),
    ]
    return group(parts, f"translate({x} {y}) rotate({angle}) scale({scale})")


def pot(x, y, angle, scale=1):
    parts = [
        path("M-32 42 L-10 13 L20 12 L18 26Z", "#735441", "none"),
        path("M-19 -6 Q0 -15 21 -6 L12 19 Q-2 24 -12 18Z", "#b07455"),
        path("M-23 -7 Q-19 -16 4 -14 Q22 -13 23 -5 Q10 4 -18 0Z", "#d0946d"),
        path("M-16 -7 Q-4 -12 16 -7 Q9 -2 -14 -4Z", "#513c30", "none"),
        path("M2 3 L-3 11 L3 17 M-3 11 L-7 10", "none", "#774834", 1.6),
    ]
    return group(parts, f"translate({x} {y}) rotate({angle}) scale({scale})")


def mushroom(x, y, scale):
    return group([
        path("M-14 13 Q-4 6 0 6 Q6 -1 8 -1 Q6 7 4 13 Q0 17 -14 13Z", "#765740", "none"),
        path("M-2 12 Q-5 7 -2 -4 L3 -4 Q5 6 3 12Z", "#d9bf87", INK, 1.5),
        path("M-12 -3 Q-8 -14 2 -13 Q10 -14 14 -3 Q5 2 -12 -3Z", "#98675c", INK, 1.6),
        path("M-5 -7 Q-1 -11 2 -10 M7 -7 L9 -5", "none", "#d2a886", 1.8),
    ], f"translate({x} {y}) scale({scale})")


def room(name, terrain, accent):
    parts = [
        path("M0 0H640V360H0Z", "#46362f", "none"),
        path("M0 84 Q69 64 115 73 T231 70 Q293 47 353 72 Q415 86 463 68 T640 73 L640 323 Q542 316 458 334 Q399 345 341 327 Q298 312 252 333 Q184 344 115 324 Q73 318 0 333Z", "#584334", "none"),
        path("M42 111 Q77 98 113 107 Q154 114 179 102 Q214 87 261 101 Q301 109 334 100 Q366 93 405 103 Q452 114 486 99 Q525 97 551 108 Q583 117 603 109 L611 277 Q614 305 565 315 Q530 326 490 313 Q453 301 425 317 Q388 330 336 309 Q302 301 251 316 Q208 326 167 310 Q137 301 110 315 Q60 322 33 302 Q29 275 39 238 T42 168 Q28 125 42 111Z", terrain, "#69503d", 3),
        path("M53 128 Q98 147 169 130 Q215 113 260 126 T375 130 Q433 116 486 127 Q532 137 585 123 Q522 153 460 143 Q414 141 365 150 Q307 146 252 151 T109 151 Q75 151 53 128Z", accent, "none"),
        path("M48 294 Q116 277 173 288 Q222 300 264 288 Q314 277 365 299 Q412 311 463 295 Q516 280 580 293 Q525 287 484 309 Q408 334 352 310 Q303 293 260 307 T164 305 Q101 288 48 303Z", accent, "none"),
        roots(66, 146, -22, 1.52), roots(184, 124, -16, 1.13), roots(492, 112, 15, .85),
        roots(560, 146, -6, 1.29), roots(575, 316, 144, 1.2),
        roots(58, 307, -68, .82),
    ]
    if name == "garden":
        for x, y, a in [(99, 170, 8), (164, 188, 7), (478, 167, -10), (533, 189, -11)]:
            parts.append(group([
                path("M-36 -13 Q-25 -21 -13 -17 T15 -16 L39 -13 Q50 -3 33 4 Q10 7 -3 3 Q-18 -2 -32 4 Q-41 1 -36 -13Z", "#76523c", "#654833", 1.3),
                path("M-29 -9 Q-7 -13 26 -8 M-17 -3 Q-6 -8 13 -5", "none", "#a57652", 2),
            ], f"translate({x} {y}) rotate({a})"))
        parts.extend([
            pot(124,222,-29,1.06), pot(520,246,71,1.38), pot(484,257,8,.72),
            path("M66 264 Q111 249 143 235 L176 212 L184 214 L151 243 L71 276Z", "#705039", "none"),
            path("M112 247 Q159 222 193 199", "none", "#503c37", 10),
            path("M113 246 Q157 223 193 199", "none", "#ac8058", 5),
            path("M185 194 Q205 177 218 182 Q223 193 201 204 L193 205Z", "#86908a"),
            roots(485,291,34,.76),
        ])
    elif name == "box":
        parts.extend([
            path("M72 229 Q151 194 219 216 Q286 226 340 219 Q369 215 407 220 Q349 238 310 244 T198 233 Q152 226 72 248Z", "#827053", "none"),
            pot(472,210,56,.78), pot(509,202,-18,.55), roots(459,292,36,.9),
            path("M124 260 Q143 241 185 253 T217 267 Q194 285 156 279 Q125 280 124 260Z", "#74766a", "#625d4c", 2),
        ])
    else:
        parts.extend([
            path("M154 205 Q183 188 207 202 T246 203 Q275 205 257 221 Q246 235 193 232 Q157 237 141 221Z", "#78756a", "#665e4f", 2),
            path("M157 216 Q183 211 200 217 M188 225 Q203 219 220 223", "none", "#a4a194", 2),
            roots(378,169,51,1.02), roots(421,180,66,.82), roots(458,194,75,.75),
            roots(100,283,50,.67), pot(466,260,41,.8),
        ])
    for x, y, factor in [(79, 257, .84), (99, 247, .63), (555, 265, .76), (571, 274, .55), (248, 132, .59)]:
        parts.append(mushroom(x, y, factor))
    image(f"roots_{name}", 640, 360, parts)


def glove(pose, fingertips, transform):
    a, b, c, d, e = fingertips
    outline = (
        f"M41 100 Q34 87 30 80 Q23 75 {a[0]} {a[1]} Q{a[0]-2} {a[1]-9} {a[0]+5} {a[1]-10} "
        f"Q{a[0]+11} {a[1]-9} 35 61 L33 51 Q{b[0]-7} {b[1]+7} {b[0]} {b[1]} "
        f"Q{b[0]+8} {b[1]-3} {b[0]+11} {b[1]+8} L49 44 Q{c[0]-10} {c[1]+7} {c[0]} {c[1]} "
        f"Q{c[0]+8} {c[1]-2} {c[0]+11} {c[1]+8} L66 42 Q{d[0]-9} {d[1]+2} {d[0]} {d[1]} "
        f"Q{d[0]+8} {d[1]-1} {d[0]+9} {d[1]+10} L81 53 Q{e[0]-8} {e[1]+1} {e[0]} {e[1]} "
        f"Q{e[0]+8} {e[1]} {e[0]+8} {e[1]+10} Q98 66 95 82 Q94 99 85 106Z"
    )
    tinted = "#c58d62" if pose in ("phase", "hurt") else "#ae805c"
    body = [
        path(outline, tinted, INK, 4.4),
        path("M34 69 Q44 77 48 88 Q69 94 90 84 L86 105 L42 104Z", "#95664f", "none"),
        path("M39 96 Q54 95 64 98 Q77 95 90 100 L86 118 Q69 123 53 118 L40 121Z", "#777b62", INK, 4),
        path("M44 104 Q53 105 61 105 M66 106 L75 105 M80 105 L86 106", "none", "#c5ad83", 2),
        path("M37 66 Q45 67 50 76 M72 48 Q80 49 84 54 M51 56 L53 49", "none", "#704e41", 1.8),
        path("M33 76 Q41 75 44 82 Q43 88 36 86Z M76 88 Q79 80 88 81 L85 90Z", "#795643", "none"),
        path("M48 65 L57 65 M61 65 L62 64 M67 63 L73 62", "none", "#e2ba92", 1.6),
    ]
    if pose in ("hurt", "strike"):
        body.extend([path("M50 72L57 75L51 78 M78 72L70 75L78 78", "none", INK, 2.8),
                     path("M58 88 Q63 78 70 86 L68 90Z", INK, "none")])
    elif pose == "defeat":
        body.append(path("M49 75 Q53 80 58 76 M71 76 Q75 80 80 75 M62 86 Q66 88 71 85", "none", INK, 2.4))
    else:
        body.extend([path("M51 74 Q54 70 57 73 L57 78 Q53 81 51 77Z M72 73 Q76 68 79 72 L79 77 Q75 79 72 76Z", INK, "none"),
                     path("M59 86 Q63 82 69 84", "none", INK, 2.6)])
    parts = [roots(56, 121, 158, .71), roots(86, 119, 62, .62), group(body, transform)]
    image(f"gardener_{pose}", 128, 128, parts)


ICONS = {
    "spoon": "M10 31Q13 15 23 18Q35 19 32 32Q29 41 23 43L29 51L16 67L10 63L20 50L16 44Q8 44 10 31Z",
    "spring": "M20 24Q53 17 49 31Q47 38 22 38Q15 40 22 44Q32 49 49 42Q55 44 54 51Q52 62 18 63L13 56Q15 53 30 54Q40 54 42 51Q31 55 21 50Q12 45 14 40Q15 34 23 33Q52 34 38 27L20 33Z",
    "boots": "M21 16L43 19L39 38Q53 40 59 49L58 59Q39 64 14 57L14 44Z",
    "bandage": "M16 19Q30 14 41 29L60 49Q66 58 55 64Q45 70 35 59L16 37Q4 27 16 19Z",
    "thunder": "M39 14L19 43L34 43L26 65L55 35L41 35L49 17Z",
    "marble": "M14 31Q25 15 44 20Q60 25 61 43Q54 63 36 64Q17 61 11 48Z",
    "button": "M19 24L28 22L34 11L42 20L55 21L55 29L66 38L57 49L57 60L45 59L34 67L26 60L14 61L14 48L8 40L17 32Z",
    "second": "M28 15L46 14L46 22L41 24Q58 28 58 45Q55 63 38 65Q19 64 14 48Q14 31 29 25Z",
    "soap": "M12 37L28 24L50 29L56 45L43 58L16 54ZM48 16Q58 9 63 18Q65 25 56 27Q47 26 48 16Z",
    "acorn": "M16 35Q13 23 29 20L34 12L45 14L45 22Q57 24 60 35L54 42Q51 60 38 65Q22 61 21 44Z",
    "pebble": "M10 46L17 28L33 20L50 25L61 43L55 56L35 62L17 55Z",
    "thread": "M19 17L52 16L54 24L46 30L47 48L55 53L52 61L18 63L15 55L24 48L24 29L16 24Z",
    "match": "M16 60L44 26Q39 14 50 11Q63 10 62 22Q61 33 52 33L26 67Z",
    "cup": "M16 28L49 27L48 33Q65 29 64 42Q62 51 46 52L42 63L25 61Z M51 38L49 45Q57 43 57 39Z",
    "shoe": "M18 19L30 23Q18 37 29 49Q39 57 48 47Q54 36 44 24L56 18Q72 38 57 58Q47 72 29 65Q15 59 12 43Q10 30 18 19Z",
}


def icons():
    colors = ["#b2a084", "#b48c68", "#a38683", "#c8a277", "#e0b27a",
              "#9e839a", "#bba98c", "#bdab82", "#9cac8d", "#9c745f",
              "#92968d", "#ac5d56", "#c38a60", "#7b9b94", "#c0a477"]
    for index, (key, contour) in enumerate(ICONS.items()):
        parts = [path(contour, "#382d2d", "none"),
                 group([path(contour, colors[index], INK, 2.7)], "translate(0 -3)"),
                 path("M26 32Q32 29 37 29" if key not in ("match", "shoe") else "M46 18L50 16",
                      "none", "#f1d7a6", 2)]
        if key == "button":
            parts.append(path("M31 34L32 38 M43 41L44 45", "none", INK, 3))
        if key == "marble":
            parts.append(path("M21 38Q32 51 53 42", "none", "#664f67", 2.8))
        if key == "second":
            parts.append(path("M36 36L35 46L44 49", "none", INK, 2.8))
        if key == "acorn":
            parts.append(path("M18 34Q36 45 56 34", "none", INK, 2))
        if key == "thread":
            parts.append(path("M19 35Q34 38 52 31 M18 42Q31 45 52 38 M21 48Q35 51 51 45", "none", "#663633", 2))
        image("curio_" + key, 72, 72, parts)


def music():
    rate = 16000
    beat = .46
    length = round(32 * beat * rate)
    rhythm = [0, -5, 0, 3, 2, -5, -2, 0, 0, -5, 0, 5, 3, 2, -2, -5]
    with wave.open("assets/roots/gardener.wav", "wb") as wav:
        wav.setparams((1, 2, rate, 0, "NONE", "not compressed"))
        buf = bytearray()
        for frame in range(length):
            t = frame / rate / beat
            i = int(t)
            part = (t-i)*beat
            freq = 97.999 * 2**(rhythm[i % 16]/12)
            env = min(1, part*110) * exp(-part*11) * min(1, (beat-part)*90)
            tone = (sin(2*pi*freq*part) + .36*sin(4*pi*freq*part+.4))*env
            high = 0.0
            if i % 4 in (0, 3):
                high = sin(6*pi*freq*part)*env*.23
            buf += struct.pack("<h", int((tone*.57+high)*8700))
        wav.writeframes(buf)


def foley():
    rate = 16000
    rng = Random(501)
    for key, tone, duration in [("root_rise", 66, .36), ("glove_hit", 89, .25)]:
        samples = bytearray()
        for i in range(round(rate*duration)):
            t = i/rate
            envelope = min(1, t*260)*exp(-t/(duration*.21))
            edge = sin(2*pi*(tone*t-39*t*t))
            noise = rng.uniform(-1,1)*(.68 if key == "root_rise" else .31)
            samples += struct.pack("<h", round((edge*.74+noise)*envelope*10000))
        with wave.open(f"assets/roots/{key}.wav", "wb") as wav:
            wav.setparams((1, 2, rate, 0, "NONE", "not compressed"))
            wav.writeframes(samples)


def main():
    room("garden", "#ac8962", "#9b7956")
    room("box", "#a0865c", "#8e7651")
    room("accountant", "#a2926b", "#8f8059")
    image("shelfroot", 76, 61, [roots(37,48,10,.94),
          path("M8 47Q27 34 43 37Q60 34 68 44Q52 54 20 54Z", "#61583f", INK, 2.5),
          mushroom(32,48,.55), mushroom(48,45,.47)])
    image("accountant", 74, 88, [
        path("M14 74Q5 63 19 54Q5 44 16 27Q28 18 33 5Q44 20 53 22Q66 33 60 56L62 73L51 81L37 75L23 81Z", "#8e8066", INK, 3.5),
        path("M18 52L36 46L59 53L55 76L35 71L16 75Z", "#dac099", INK, 2.6),
        path("M35 49L35 70 M22 57L30 54 M23 64L29 61 M43 55L51 58 M43 61L51 64", "none", "#947655", 2),
        path("M22 38Q22 30 32 31Q40 33 35 41Q27 46 22 38Z M40 36Q40 29 49 30Q57 34 52 41Q43 46 40 36Z", "#ded0aa", INK, 2.5),
        path("M32 37L33 38 M47 36L48 37 M35 34L41 33", "none", INK, 2.3),
    ])
    for pose, fingers, transform in [
        ("idle", [(20,56),(34,19),(53,8),(75,12),(94,28)], "rotate(-2 64 108)"),
        ("walk", [(17,63),(31,22),(50,10),(74,14),(95,32)], "rotate(9 65 112)"),
        ("wind", [(17,53),(28,17),(51,5),(76,8),(98,31)], "translate(1 -2) rotate(-9 64 108)"),
        ("strike", [(12,68),(31,39),(51,31),(76,33),(99,47)], "rotate(14 64 111)"),
        ("recover", [(20,65),(35,37),(53,28),(74,23),(92,38)], "rotate(6 64 108)"),
        ("hurt", [(18,53),(32,18),(53,7),(77,14),(96,32)], "rotate(-13 64 108)"),
        ("phase", [(12,60),(28,15),(52,5),(77,11),(99,26)], "translate(0 -3)"),
        ("defeat", [(27,70),(42,51),(61,46),(78,43),(91,53)], "translate(11 29) rotate(23 64 109) scale(.9 .76)"),
    ]:
        glove(pose, fingers, transform)
    icons()
    image("gardener_sprout", 52, 58, [
        path("M3 54Q21 39 43 42L47 47L35 54Z", "#766446", "none"),
        path("M14 39Q27 34 38 39L34 55Q25 58 18 53Z", "#b77855", INK, 2.5),
        path("M12 38Q23 33 39 36Q42 41 35 42L14 42Z", "#966147", INK, 2.3),
        path("M28 39Q27 30 31 25Q36 19 35 11", "none", "#5d6c44", 2.8),
        path("M30 25Q16 25 16 18Q25 13 30 25Z M34 19Q35 7 45 8Q46 15 34 19Z",
             "#9b9d68", "#525939", 1.9),
    ])
    music()
    foley()


if __name__ == "__main__":
    main()
