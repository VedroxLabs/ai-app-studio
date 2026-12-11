"""Tests for scripts/chiptune.py. Run: python3 -m unittest discover -s scripts/tests"""

from __future__ import annotations

import hashlib
import sys
import tempfile
import unittest
import wave
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))

import chiptune  # noqa: E402

CONFIG = {
    "sample_rate": 22050,
    "bits": 8,
    "sounds": {
        "music_loop": {"tempo": 120, "channels": [
            {"wave": "pulse", "duty": 0.25, "notes": "C4:1 E4:1 R:1 G4:1"},
            {"wave": "triangle", "notes": "C3:4"},
            {"wave": "noise", "volume": 0.2, "notes": "x:0.5 R:0.5 x:0.5 R:2.5"},
        ]},
        "sfx_crank": {"wave": "square", "start": "C5", "end": "C6", "length": 0.2},
        "whistle": {"pitch_set": {"base": "A4", "steps": 10}, "wave": "pulse", "duty": 0.125,
                    "length": 0.1},
    },
}


class ChiptuneTest(unittest.TestCase):
    def test_note_hz(self):
        self.assertAlmostEqual(chiptune.note_hz("A4"), 440.0)
        self.assertAlmostEqual(chiptune.note_hz("A5"), 880.0)
        self.assertAlmostEqual(chiptune.note_hz("C#4"), chiptune.note_hz("Db4"))
        with self.assertRaises(ValueError):
            chiptune.note_hz("H4")

    def test_render_all_outputs_and_is_deterministic(self):
        with tempfile.TemporaryDirectory() as a, tempfile.TemporaryDirectory() as b:
            first = chiptune.render_all(CONFIG, Path(a))
            second = chiptune.render_all(CONFIG, Path(b))
            names = sorted(p.name for p in first)
            self.assertEqual(len(names), 12)  # loop + crank + 10 whistle steps
            self.assertIn("whistle_09.wav", names)
            for p, q in zip(first, second):
                self.assertEqual(hashlib.sha256(p.read_bytes()).digest(),
                                 hashlib.sha256(q.read_bytes()).digest())
            with wave.open(str(Path(a) / "music_loop.wav")) as w:
                self.assertEqual(w.getnchannels(), 1)
                self.assertEqual(w.getsampwidth(), 1)
                self.assertEqual(w.getnframes(), 2 * 22050)  # 4 beats at 120 bpm = 2 s

    def test_rejects_bad_input(self):
        with tempfile.TemporaryDirectory() as d:
            with self.assertRaises(ValueError):
                chiptune.render_all({"sounds": {"Bad Name": {"start": "A4"}}}, Path(d))
            with self.assertRaises(ValueError):
                chiptune.render_all({"sounds": {"x": {"wave": "saw"}}}, Path(d))
            with self.assertRaises(ValueError):
                chiptune.render_all({"bits": 12, "sounds": {"x": {}}}, Path(d))


if __name__ == "__main__":
    unittest.main()
