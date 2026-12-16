"""Draws the whole of Nowhere: buildings, pieces, ground tiles, interiors and map.
    python art_source/nowhere.py [preview.svg]
then Godot --import, python art_source/import_settings.py and --import again.
"""
import json
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).parent))
import nowhere_buildings  # noqa: E402
import nowhere_city  # noqa: E402
import nowhere_props  # noqa: E402
import nowhere_rooms  # noqa: E402
import nowhere_town  # noqa: E402
from nowhere_kit import ROOT  # noqa: E402

art = {}
(ROOT / "resources" / "world").mkdir(parents=True, exist_ok=True)
nowhere_buildings.build(art)
nowhere_props.build(art)
rooms = nowhere_rooms.build(art)
(ROOT / "resources" / "world").mkdir(parents=True, exist_ok=True)
(ROOT / "resources" / "world" / "nowhere_art.json").write_text(json.dumps(art, separators=(",", ":")), encoding="utf-8")
data = nowhere_city.build(art, Path(sys.argv[1]) if len(sys.argv) > 1 else None, rooms)
# Drawn after the city so that its pieces and ground keep the same clip names.
nowhere_town.build(art)
(ROOT / "resources" / "world" / "nowhere_art.json").write_text(json.dumps(art, separators=(",", ":")), encoding="utf-8")
if len(sys.argv) > 2:
    nowhere_rooms.preview(Path(sys.argv[2]), art, nowhere_city.inline)
print(f"{len(art)} pieces, {len(data['tiles'])} ground tiles, {len(data['sprites'])} placed, {len(data['rects'])} blocks, {len(data['segments'])} edges")
