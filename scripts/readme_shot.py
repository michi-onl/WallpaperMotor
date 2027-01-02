#!/usr/bin/env python3
"""Draw the READMEs' picture: the app's window on a Mac desktop that moves between Workshop wallpapers.

The opt-in test `ReadmeShotTests` draws the real control panel inside the test host, never on
the desktop, and writes one PNG per frame; `ffmpeg` joins them into one looping AVIF.

    brew install ffmpeg
    python3 scripts/readme_shot.py                   # artifacts/readme/hero.avif
    python3 scripts/readme_shot.py --output out.avif

The wallpapers it shows are not in this repository, because their art belongs to their authors: they
are in `wallpapers/` on the `readme-assets` branch, and the READMEs credit them. Get them with

    git fetch origin readme-assets && mkdir -p artifacts/readme
    git archive FETCH_HEAD wallpapers | tar -x -C artifacts/readme

To show others, download them in the app and record them (needs a renderer built by
scripts/check_renderer.py), then replace `wallpapers/` on that branch and the READMEs' credits:

    python3 scripts/readme_shot.py --record 3626305963 3288938880

The README picture workflow (.github/workflows/readme-picture.yml) runs this after every release
and publishes the file on the `readme-assets` branch, which the READMEs link to.
"""
from __future__ import annotations

import argparse
import json
import os
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile
import time

from lib.glyphs import markers
from lib.paths import ROOT
from we_reference import ASSETS, BINARY, POSTER_TESTS, reference_tz, resolve

MARK = markers()
OUTPUT = ROOT / "artifacts/readme/hero.avif"
WALLPAPERS = ROOT / "artifacts/readme/wallpapers"
TEST = "ReadmeShotTests"
# 10 frames a second, as `ReadmeShotTests.framesPerSecond` draws them.
FRAME_MILLISECONDS = 100
# A clip covers one turn and the fade out of it (`turnSeconds` + `fadeSeconds` in the test), after
# the seconds in which a scene plays its intro or shows its author's notice. Scenes are drawn at 30 frames a second.
SETTLE_SECONDS, CLIP_SECONDS, SCENE_FPS = 15, 8, 30


def record(wallpaper: str, into: Path) -> int:
    """Record a downloaded scene offscreen as `into/<id>`: its clip, preview and title; the exit status."""
    source = resolve(wallpaper)
    project = json.loads((source / "project.json").read_text(encoding="utf-8-sig"))
    now = time.localtime()
    # A scene's own clock reads 9:41, as the picture's menu bar does.
    opened = time.mktime((*now[:3], 9, 41, 0, 0, 0, -1))
    every = SCENE_FPS * FRAME_MILLISECONDS // 1000
    with tempfile.TemporaryDirectory(prefix="wm-readme-") as folder:
        env = dict(os.environ, WE_TEST_ASSETS=str(ASSETS), WE_TEST_COMPARE_PROJECTS=str(source / "project.json"),
                   WE_TEST_COMPARE_SURFACE="1728x1117", WE_TEST_COMPARE_RESOLUTION="display",
                   WE_TEST_COMPARE_REALTIME="1", WE_TEST_COMPARE_HASH_EVERY=str(every),
                   WE_TEST_METAL_FRAMES=str((SETTLE_SECONDS + CLIP_SECONDS) * SCENE_FPS),
                   WE_TEST_METAL_FRAME_STEP=str(1 / SCENE_FPS), WE_TEST_RANDOM_SEED="1", WE_TEST_OUTPUT=folder,
                   TZ=reference_tz(round(opened * 1000), time.time(), now.tm_gmtoff))
        subprocess.run([str(BINARY), f"--gtest_filter={POSTER_TESTS}"], env=env, check=True)
        frames = sorted(Path(folder).glob("*-frame-*.ppm"), key=lambda path: int(path.stem.rsplit("-", 1)[1]))
        frames = frames[SETTLE_SECONDS * SCENE_FPS // every:]
        if not frames:
            print(f"{MARK.missing} {wallpaper}: the renderer drew no frames", file=sys.stderr)
            return 1
        target = into / source.name
        target.mkdir(parents=True, exist_ok=True)
        subprocess.run(["ffmpeg", "-v", "error", "-y", "-f", "image2pipe", "-c:v", "ppm",
                        "-framerate", str(1000 // FRAME_MILLISECONDS), "-i", "-", "-c:v", "libx264", "-crf", "16",
                        "-pix_fmt", "yuv420p", "-vf", "crop=trunc(iw/2)*2:trunc(ih/2)*2", str(target / "clip.mp4")],
                       input=b"".join(frame.read_bytes() for frame in frames), check=True)
    preview = Path(project["preview"]).name
    shutil.copyfile(source / project["preview"], target / preview)
    (target / "project.json").write_text(json.dumps(
        {"title": project["title"], "type": project["type"], "preview": preview}, ensure_ascii=False, indent=2) + "\n")
    print(f"{MARK.ok} {target}")
    return 0


def draw(output: Path, wallpapers: Path) -> int:
    """Draw the frames over `wallpapers` and encode them as `output`; the exit status."""
    encoder = shutil.which("ffmpeg")
    if not encoder:
        print(f"{MARK.missing} ffmpeg not found: brew install ffmpeg", file=sys.stderr)
        return 1
    if not any(wallpapers.glob("*/clip.mp4")):
        print(f"{MARK.missing} no wallpapers in {wallpapers}; see --help", file=sys.stderr)
        return 1
    with tempfile.TemporaryDirectory(prefix="wm-readme-") as folder:
        (Path(folder) / "wallpapers").symlink_to(wallpapers)
        env = dict(os.environ, WALLPAPER_MACHINE_README_SHOT=folder)
        test = subprocess.run([sys.executable, str(ROOT / "scripts/test.py"), "--only", TEST], env=env)
        if test.returncode:
            return test.returncode
        frames = sorted(Path(folder).glob("*.png"))
        if not frames:
            print(f"{MARK.missing} {TEST} drew no frames; see the test log above", file=sys.stderr)
            return 1
        output.parent.mkdir(parents=True, exist_ok=True)
        subprocess.run([encoder, "-v", "error", "-y", "-framerate", str(1000 // FRAME_MILLISECONDS),
                        "-i", str(Path(folder) / "%03d.png"), "-c:v", "libsvtav1", "-crf", "30", "-preset", "6",
                        "-g", "60", "-pix_fmt", "yuv420p", "-loop", "0", str(output)], check=True)
    print(f"{MARK.ok} {output} ({len(frames)} frames, {output.stat().st_size / 1e6:.2f} MB)")
    return 0


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--output", type=Path, default=OUTPUT, help="Where the AVIF goes (default: artifacts/readme/hero.avif).")
    parser.add_argument("--wallpapers", type=Path, default=WALLPAPERS,
                        help="The wallpapers to show (default: artifacts/readme/wallpapers).")
    parser.add_argument("--record", nargs="+", metavar="ID", help="Record these downloaded scenes into --wallpapers instead.")
    args = parser.parse_args()
    if args.record:
        return max([record(wallpaper, args.wallpapers) for wallpaper in args.record])
    return draw(args.output.resolve(), args.wallpapers.resolve())


if __name__ == "__main__":
    raise SystemExit(main())
