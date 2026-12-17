"""Import presets for the vector art. Run after Godot has imported new files once.

Small sprites drawn at their own size become DPITexture, which Godot re-rasterises
for the window. Supersampled art and sheets stay ordinary textures with mipmaps.
"""
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
ASSETS = ROOT / "assets"
DPI = ("combat", "region", "roots", "nowhere", "wilds", "beasts", "dens")
DPI_ILLUSTRATED = ("room_",)

DPI_TEXT = '''[remap]

importer="svg"
type="DPITexture"
uid="{uid}"
path="res://.godot/imported/{name}.svg-{hash}.dpi"

[deps]

source_file="res://assets/{rel}"
dest_files=["res://.godot/imported/{name}.svg-{hash}.dpi"]

[params]

base_scale=1.0
saturation=1.0
color_map={{}}
'''

for svg in sorted(ASSETS.rglob("*.svg")):
    rel = svg.relative_to(ASSETS).as_posix()
    cfg = svg.with_name(svg.name + ".import")
    if not cfg.exists():
        continue
    text = cfg.read_text(encoding="utf-8")
    dpi = rel.split("/")[0] in DPI or (rel.startswith("illustrated/") and svg.name.startswith(DPI_ILLUSTRATED))
    if dpi:
        uid = re.search(r'uid="([^"]+)"', text).group(1)
        digest = re.search(r"svg-([0-9a-f]+)", text).group(1)
        cfg.write_text(DPI_TEXT.format(uid=uid, name=svg.stem, hash=digest, rel=rel), encoding="utf-8", newline="\n")
    else:
        text = text.replace("mipmaps/generate=false", "mipmaps/generate=true")
        cfg.write_text(text, encoding="utf-8", newline="\n")
print("import presets written")
