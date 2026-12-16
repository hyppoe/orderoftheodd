"""Re-emit the Pillow-era illustrations as SVG, from their original strokes.

Run from the repository root:  python art_source/vectorize.py
"""
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "art_source" / "vector"))
sys.path.insert(1, str(ROOT / "art_source"))


def run(name, stop_at=None):
    source = (ROOT / "art_source" / name).read_text(encoding="utf-8-sig")
    if stop_at:
        source = source[:source.index(stop_at)]
    sys.argv = [name]
    exec(compile(source, name, "exec"), {"__name__": "__main__", "__file__": str(ROOT / "art_source" / name)})
    print("vectorized", name)


for script in sys.argv[1:] or ["illustrate.py", "grove.py", "roots.py", "region.py"]:
    # region.py's later rooms and ground were superseded by illustrate.py.
    run(script, "for j,id in enumerate(['library'" if script == "region.py" else None)
