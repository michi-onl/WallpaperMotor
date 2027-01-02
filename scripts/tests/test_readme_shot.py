#!/usr/bin/env python3
"""Unit tests for scripts/readme_shot.py."""
import importlib.util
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
        self.output = Path(folder.name) / "new/hero.webp"
        self.encoded = None

    def draw(self, frames=(), status=0, encoder="/bin/img2webp"):
        def run(command, env=None, check=False):
            if command[0] == encoder:
                self.encoded = command
                self.output.write_bytes(b"webp")
                return subprocess.CompletedProcess(command, 0)
            for name in frames:
                (Path(env["WALLPAPER_MACHINE_README_SHOT"]) / name).write_bytes(b"png")
            return subprocess.CompletedProcess(command, status)

        with mock.patch.object(readme_shot.shutil, "which", return_value=encoder), \
                mock.patch.object(readme_shot.subprocess, "run", side_effect=run), \
                mock.patch("sys.stdout"), mock.patch("sys.stderr"):
            return readme_shot.draw(self.output)

    def test_frames_are_encoded_in_order(self):
        self.assertEqual(self.draw(["002.png", "000.png", "001.png"]), 0)
        names = [Path(part).name for part in self.encoded if part.endswith(".png")]
        self.assertEqual(names, ["000.png", "001.png", "002.png"])
        self.assertTrue(self.output.exists())

    def test_nothing_is_written_without_an_encoder_a_passing_test_or_frames(self):
        for case in ({"encoder": None}, {"status": 65, "frames": ["000.png"]}, {"frames": []}):
            with self.subTest(case=case):
                self.assertNotEqual(self.draw(**case), 0)
                self.assertFalse(self.output.exists())


if __name__ == "__main__":
    unittest.main()
