#!/usr/bin/env python3
"""Draw the READMEs' picture: the app's window over the bundled wallpaper as it plays.

The opt-in test `ReadmeShotTests` draws the real control panel inside the test host, never on
the desktop, and writes one PNG per frame; `img2webp` joins them into one looping WebP. The
library it shows is a sample made from pictures in this repository.

    brew install webp
    python3 scripts/readme_shot.py                   # artifacts/readme/hero.webp
    python3 scripts/readme_shot.py --output out.webp

The README picture workflow (.github/workflows/readme-picture.yml) runs this after every release
and publishes the file on the `readme-assets` branch, which the READMEs link to.
"""
from __future__ import annotations

import argparse
import os
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile

from lib.glyphs import markers
from lib.paths import ROOT

MARK = markers()
OUTPUT = ROOT / "artifacts/readme/hero.webp"
TEST = "ReadmeShotTests"
# 10 frames a second, as `ReadmeShotTests.framesPerSecond` draws them.
FRAME_MILLISECONDS = 100


def draw(output: Path) -> int:
    """Draw the frames and encode them as `output`; the exit status."""
    encoder = shutil.which("img2webp")
    if not encoder:
        print(f"{MARK.missing} img2webp not found: brew install webp", file=sys.stderr)
        return 1
    with tempfile.TemporaryDirectory(prefix="wm-readme-") as folder:
        env = dict(os.environ, WALLPAPER_MACHINE_README_SHOT=folder)
        test = subprocess.run([sys.executable, str(ROOT / "scripts/test.py"), "--only", TEST], env=env)
        if test.returncode:
            return test.returncode
        frames = sorted(Path(folder).glob("*.png"))
        if not frames:
            print(f"{MARK.missing} {TEST} drew no frames; see the test log above", file=sys.stderr)
            return 1
        output.parent.mkdir(parents=True, exist_ok=True)
        # Between key frames the encoder leaves out areas that changed little, and on the wallpaper's
        # smooth colours those errors add up to streaks: a key frame at least every 5 frames clears them.
        subprocess.run([encoder, "-loop", "0", "-kmin", "3", "-kmax", "5", "-lossy", "-q", "80", "-m", "2",
                        "-d", str(FRAME_MILLISECONDS), *map(str, frames), "-o", str(output)], check=True)
    print(f"{MARK.ok} {output} ({len(frames)} frames, {output.stat().st_size / 1e6:.2f} MB)")
    return 0


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--output", type=Path, default=OUTPUT, help="Where the WebP goes (default: artifacts/readme/hero.webp).")
    return draw(parser.parse_args().output.resolve())


if __name__ == "__main__":
    raise SystemExit(main())
