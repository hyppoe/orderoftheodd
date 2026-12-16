"""Gives action sheets whose poses reach past their cell enough room on every side.

Padding is equal on opposite sides, so the drawing stays where it was on screen and
no pivot or frame number changes. Run last; an already padded sheet is left alone.
The sizes come from tests/009a/measure.gd, and tests/009a/sheets.gd fails on any
frame that still touches its cell edge.
"""
import re
from math import ceil
from pathlib import Path

ASSETS = Path("assets/illustrated")
# name: (columns, rows, furthest reach sideways, furthest reach up or down) in drawing units.
SHEETS = {
    "act_nobody": (4, 4, 32.0, 8.0), "act_puddle": (4, 4, 53.0, 13.0), "act_brick": (6, 11, 23.0, 5.0),
    "order_rat": (4, 9, 8.0, 7.5), "order_clown": (4, 9, 10.0, 5.0), "order_mole": (4, 11, 16.5, 12.0),
    "order_magician": (4, 9, 7.5, 2.0), "order_toaster": (4, 9, 31.0, 44.5), "order_turtle": (4, 9, 16.0, 13.0),
    "order_zombie": (4, 9, 39.0, 22.5), "order_pigeon": (4, 10, 16.5, 21.5), "order_mermaid": (4, 9, 13.0, 5.0),
    "order_ghost": (4, 10, 20.0, 5.0),
    "order_turtle_move": (8, 3, 0.0, 0.0),
}


def top_groups(text):
    depth, start = 0, 0
    for match in re.finditer(r"<g[ >]|</g>", text):
        if match.group() == "</g>":
            depth -= 1
            if depth == 0:
                yield start
        else:
            if depth == 0:
                start = match.start()
            depth += 1


def pad(name, cols, rows, reach_x, reach_y):
    path = ASSETS / f"{name}.svg"
    text = path.read_text(encoding="utf-8")
    head = text[:text.index(">") + 1]
    if "data-padded" in head:
        return False
    x, y, width, height = (float(v) for v in re.search(r'viewBox="([^"]*)"', head).group(1).split())
    scale = float(re.search(r' width="([0-9.]+)"', head).group(1)) / width
    cell_w, cell_h = width / cols, height / rows
    px, py = ceil(reach_x) + 2, ceil(reach_y) + 2
    wide, tall = cols * (cell_w + px * 2), rows * (cell_h + py * 2)

    def place(match):
        cx, cy = float(match.group(1)), float(match.group(2))
        col, row = round(cx / cell_w), round(cy / cell_h)
        return f'<g transform="translate({col * (cell_w + px * 2) + px:g} {row * (cell_h + py * 2) + py:g})"'

    out, last = [], len(head)
    for start in sorted(set(top_groups(text))):
        match = re.compile(r'<g transform="translate\(([-0-9.]+) ([-0-9.]+)\)"').match(text, start)
        if not match:
            raise ValueError(f"{name}: a frame is not placed by its cell")
        out += [text[last:start], place(match)]
        last = match.end()
    head = re.sub(r' width="[0-9.]+"', f' width="{wide * scale:g}"', head)
    head = re.sub(r' height="[0-9.]+"', f' height="{tall * scale:g}"', head)
    head = re.sub(r'viewBox="[^"]*"', f'viewBox="{x:g} {y:g} {wide:g} {tall:g}" data-padded="{px} {py}"', head)
    path.write_text(head + "".join(out) + text[last:], encoding="utf-8")
    return True


if __name__ == "__main__":
    print(sum(pad(name, *spec) for name, spec in SHEETS.items()), "sheets padded")
