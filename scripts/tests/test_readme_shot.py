#!/usr/bin/env python3
"""Unit tests for scripts/readme_shot.py."""
import importlib.util
import json
from pathlib import Path
import subprocess
import sys
import tempfile
import unittest
from unittest import mock

SCRIPTS = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(SCRIPTS))
SPEC = importlib.util.spec_from_file_location("readme_shot", SCRIPTS / "readme_shot.py")
readme_shot = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(readme_shot)


class Draw(unittest.TestCase):
    def setUp(self):
        folder = tempfile.TemporaryDirectory()
        self.addCleanup(folder.cleanup)
        self.output = Path(folder.name) / "new/hero.avif"
        self.wallpapers = Path(folder.name) / "wallpapers"
        (self.wallpapers / "1").mkdir(parents=True)
        (self.wallpapers / "1/clip.mp4").write_bytes(b"clip")
        self.encoded = None

    def draw(self, frames=(), status=0, encoder="/bin/ffmpeg"):
        def run(command, env=None, check=False):
            if command[0] == encoder:
                self.encoded = command
                self.output.write_bytes(b"avif")
                return subprocess.CompletedProcess(command, 0)
            self.assertTrue((Path(env["WALLPAPER_MACHINE_README_SHOT"]) / "wallpapers/1/clip.mp4").exists())
            for name in frames:
                (Path(env["WALLPAPER_MACHINE_README_SHOT"]) / name).write_bytes(b"png")
            return subprocess.CompletedProcess(command, status)

        with mock.patch.object(readme_shot.shutil, "which", return_value=encoder), \
                mock.patch.object(readme_shot.subprocess, "run", side_effect=run), \
                mock.patch("sys.stdout"), mock.patch("sys.stderr"):
            return readme_shot.draw(self.output, self.wallpapers)

    def test_the_frames_are_encoded(self):
        self.assertEqual(self.draw(["000.png", "001.png"]), 0)
        self.assertIn("%03d.png", [Path(part).name for part in self.encoded])
        self.assertTrue(self.output.exists())

    def test_nothing_is_written_without_an_encoder_a_passing_test_or_frames(self):
        for case in ({"encoder": None}, {"status": 65, "frames": ["000.png"]}, {"frames": []}):
            with self.subTest(case=case):
                self.assertNotEqual(self.draw(**case), 0)
                self.assertFalse(self.output.exists())

    def test_nothing_is_written_without_a_wallpaper_to_play(self):
        (self.wallpapers / "1/clip.mp4").unlink()
        self.assertNotEqual(self.draw(["000.png"]), 0)
        self.assertFalse(self.output.exists())


class Record(unittest.TestCase):
    def test_the_clip_holds_the_settled_frames_in_order(self):
        with tempfile.TemporaryDirectory() as folder:
            source, into = Path(folder) / "42", Path(folder) / "wallpapers"
            source.mkdir()
            (source / "preview.gif").write_bytes(b"gif")
            (source / "project.json").write_text(
                '{"title": "Rain", "type": "scene", "preview": "preview.gif", "description": "x"}')
            clip = []

            def run(command, env=None, input=None, check=False):
                if env:
                    for frame in range(2, 690, 3):
                        (Path(env["WE_TEST_OUTPUT"]) / f"42-frame-{frame}.ppm").write_bytes(b"%d " % frame)
                else:
                    clip.extend(map(int, input.split()))
                return subprocess.CompletedProcess(command, 0)

            with mock.patch.object(readme_shot.subprocess, "run", side_effect=run), mock.patch("sys.stdout"):
                self.assertEqual(readme_shot.record(str(source), into), 0)
            self.assertEqual(clip, list(range(452, 690, 3)))
            self.assertEqual((into / "42/preview.gif").read_bytes(), b"gif")
            self.assertEqual(json.loads((into / "42/project.json").read_text()),
                             {"title": "Rain", "type": "scene", "preview": "preview.gif"})


if __name__ == "__main__":
    unittest.main()
