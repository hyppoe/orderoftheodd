"""Regenerate all vector art, in the order the steps depend on each other.

    python art_source/build.py
then `Godot --headless --path . --import`, `python art_source/import_settings.py`
and import once more.
"""
import subprocess
import sys

# vectorize re-emits the Pillow-era sheets; world and ground then replace the
# scenery with drawn art; inkline gives everything else its weighted line.
for step in ["vectorize", "007b", "007c", "007d", "007d_motion", "brick_act", "effects", "brush", "icons", "world", "sites", "rooms", "ground", "fixtures", "environment", "inkline", "pad", "nowhere", "wilds", "beasts", "dens"]:
    print("==", step, flush=True)
    subprocess.run([sys.executable, f"art_source/{step}.py"], check=True)
