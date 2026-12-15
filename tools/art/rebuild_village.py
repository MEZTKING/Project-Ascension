"""Run from any directory. Stop before packing stale assets if Blender fails."""
import argparse
from pathlib import Path
import subprocess
import sys

import resvg_py


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--blender", default="blender")
    args = parser.parse_args()
    tools = Path(__file__).resolve().parent
    root = tools.parents[1]
    atlas = root / "art/village/Tidework.svg"
    atlas.with_suffix(".png").write_bytes(resvg_py.svg_to_bytes(svg_path=str(atlas)))
    subprocess.run([args.blender, "-b", "--factory-startup", "-t", "3",
                    "--python-exit-code", "1", "-P", str(tools/"village_blender.py")],
                   cwd=root, check=True)
    for step in ("validate_village.py", "pack_village.py"):
        subprocess.run([sys.executable, str(tools/step)], cwd=root, check=True)


if __name__ == "__main__":
    main()
