#!/usr/bin/env python3
"""Writes apps/flyaway-ticket/audio/sounds.json (input for scripts/chiptune.py).

Original composition and sound design, studio asset-art, 2026-12-06. No samples, no quoted tunes.
Music: ONE original 8-bar tune ("Dusk Errand", F major / D minor colour) rendered at 120, 135 and
150 BPM; the game switches loops on loop boundaries as the gap closes (spec). Dry dusk only, no weather sounds [spec C2].

    python3 apps/flyaway-ticket/audio/compose.py
    python3 scripts/chiptune.py apps/flyaway-ticket/audio/sounds.json --out apps/flyaway-ticket/art/assets/audio
"""
from __future__ import annotations

import json
from pathlib import Path

HERE = Path(__file__).resolve().parent

# Lead (pulse 25 %), 8 bars of 4 beats. Written for this game.
LEAD = [
    "F5:0.5 A5:0.5 C6:0.75 A5:0.25 G5:0.5 F5:0.5 D5:1",
    "E5:0.5 G5:0.5 A#5:0.75 A5:0.25 G5:1 R:1",
    "D5:0.5 F5:0.5 A5:0.75 G5:0.25 F5:0.5 E5:0.5 C5:1",
    "D5:0.5 E5:0.5 F5:0.5 G5:0.5 A5:1.5 R:0.5",
    "F5:0.5 A5:0.5 C6:0.75 D6:0.25 C6:0.5 A5:0.5 F5:1",
    "G5:0.5 A#5:0.5 D6:0.75 C6:0.25 A#5:0.5 A5:0.5 G5:1",
    "A5:0.5 G5:0.5 F5:0.5 E5:0.5 D5:0.5 E5:0.5 F5:0.5 G5:0.5",
    "A5:1 C6:0.5 A5:0.5 F5:1.5 R:0.5",
]
# Counter line (pulse 12.5 %), sparse off-beat stabs.
HARM = [
    "R:0.5 A4:0.5 R:0.5 C5:0.5 R:0.5 A4:0.5 R:0.5 C5:0.5",
    "R:0.5 A#4:0.5 R:0.5 C5:0.5 R:0.5 A#4:0.5 R:0.5 E5:0.5",
    "R:0.5 F4:0.5 R:0.5 A4:0.5 R:0.5 F4:0.5 R:0.5 A4:0.5",
    "R:0.5 G4:0.5 R:0.5 A#4:0.5 R:0.5 C5:0.5 R:0.5 E5:0.5",
    "R:0.5 A4:0.5 R:0.5 C5:0.5 R:0.5 A4:0.5 R:0.5 C5:0.5",
    "R:0.5 A#4:0.5 R:0.5 D5:0.5 R:0.5 A#4:0.5 R:0.5 D5:0.5",
    "R:0.5 F4:0.5 R:0.5 A4:0.5 R:0.5 G4:0.5 R:0.5 A#4:0.5",
    "R:0.5 A4:0.5 R:0.5 C5:0.5 R:0.5 A4:0.5 R:0.5 R:0.5",
]
BASS = [
    "F2:0.5 F3:0.5 F2:0.5 C3:0.5 D2:0.5 D3:0.5 D2:0.5 A2:0.5",
    "A#1:0.5 A#2:0.5 A#1:0.5 F2:0.5 C2:0.5 C3:0.5 C2:0.5 G2:0.5",
    "D2:0.5 D3:0.5 D2:0.5 A2:0.5 A1:0.5 A2:0.5 A1:0.5 E2:0.5",
    "A#1:0.5 A#2:0.5 A#1:0.5 F2:0.5 C2:0.5 C3:0.5 E2:0.5 G2:0.5",
    "F2:0.5 F3:0.5 F2:0.5 C3:0.5 D2:0.5 D3:0.5 D2:0.5 A2:0.5",
    "G1:0.5 G2:0.5 G1:0.5 D2:0.5 A#1:0.5 A#2:0.5 C2:0.5 C3:0.5",
    "D2:0.5 D3:0.5 C2:0.5 C3:0.5 A#1:0.5 A#2:0.5 C2:0.5 E2:0.5",
    "F2:0.5 C3:0.5 F2:0.5 A2:0.5 F2:1 C2:1",
]
# noise: "C3" = low thump, "x" = snare, "C8" = closed hat (short)
DRUM_BAR = "C3:0.25 R:0.25 C8:0.25 R:0.25 x:0.25 R:0.25 C8:0.25 R:0.25 C3:0.25 R:0.25 C3:0.25 C8:0.25 x:0.25 R:0.25 C8:0.25 R:0.25"
DRUM_FILL = "C3:0.25 R:0.25 C8:0.25 R:0.25 x:0.25 R:0.25 C8:0.25 R:0.25 C3:0.25 R:0.25 x:0.25 x:0.25 x:0.25 R:0.25 x:0.25 x:0.25"


def song(tempo: int) -> dict:
    return {"tempo": tempo, "channels": [
        {"wave": "pulse", "duty": 0.25, "volume": 0.24, "release": 0.04, "notes": " ".join(LEAD)},
        {"wave": "pulse", "duty": 0.125, "volume": 0.12, "release": 0.05, "notes": " ".join(HARM)},
        {"wave": "triangle", "volume": 0.38, "release": 0.03, "notes": " ".join(BASS)},
        {"wave": "noise", "volume": 0.14, "release": 0.06, "notes": " ".join([DRUM_BAR] * 7 + [DRUM_FILL])},
    ]}


def main() -> None:
    sounds = {
        "music_chase_120": song(120),
        "music_chase_135": song(135),
        "music_chase_150": song(150),
        "sfx_flutter": {"wave": "noise", "volume": 0.12, "start": 5200, "end": 2600, "length": 0.09,
                        "attack": 0.004, "release": 0.05},
        "sfx_gust": {"wave": "noise", "volume": 0.16, "start": 380, "end": 1900, "length": 0.9,
                     "attack": 0.35, "release": 0.45},
        "sfx_laundry_snap": {"wave": "noise", "volume": 0.22, "start": 2600, "end": 900, "length": 0.07,
                             "attack": 0.001, "release": 0.05},
        "sfx_jump": {"wave": "pulse", "duty": 0.25, "volume": 0.22, "start": "A4", "end": "E5", "length": 0.1,
                     "attack": 0.003, "release": 0.04},
        "sfx_drop": {"wave": "pulse", "duty": 0.25, "volume": 0.22, "start": "E5", "end": "A4", "length": 0.1,
                     "attack": 0.003, "release": 0.04},
        "sfx_vault": {"wave": "square", "volume": 0.22, "start": "C4", "end": "G5", "length": 0.18,
                      "attack": 0.004, "release": 0.06},
        "sfx_lunge": {"wave": "pulse", "duty": 0.125, "volume": 0.24, "start": "D5", "end": "D6", "length": 0.12,
                      "attack": 0.002, "release": 0.05},
        "sfx_stumble": {"wave": "square", "volume": 0.24, "start": "D3", "end": "A2", "length": 0.16,
                        "attack": 0.002, "release": 0.08},
        "sfx_catch": {"tempo": 170, "channels": [
            {"wave": "pulse", "duty": 0.25, "volume": 0.3, "release": 0.12, "notes": "F5:0.5 A5:0.5 C6:0.5 F6:1.5"},
            {"wave": "triangle", "volume": 0.32, "release": 0.2, "notes": "F3:1.5 C3:1.5"}]},
        "sfx_splash": {"wave": "noise", "volume": 0.22, "start": 1800, "end": 220, "length": 0.55,
                       "attack": 0.01, "release": 0.35},
        "sfx_escape": {"tempo": 110, "channels": [
            {"wave": "pulse", "duty": 0.25, "volume": 0.26, "release": 0.12, "notes": "A5:0.5 F5:0.5 D5:0.5 A#4:1.5"}]},
        "sfx_star": {"tempo": 180, "channels": [
            {"wave": "pulse", "duty": 0.25, "volume": 0.28, "release": 0.15, "notes": "C6:0.5 F6:1"}]},
        "ui_tap": {"wave": "pulse", "duty": 0.25, "volume": 0.22, "start": "C5", "length": 0.05,
                   "attack": 0.002, "release": 0.04},
        "ui_back": {"wave": "pulse", "duty": 0.25, "volume": 0.22, "start": "G4", "length": 0.05,
                    "attack": 0.002, "release": 0.04},
    }
    cfg = {"sample_rate": 22050, "bits": 8, "sounds": sounds}
    (HERE / "sounds.json").write_text(json.dumps(cfg, indent=1) + "\n", encoding="utf-8")
    print(f"{len(sounds)} sound entries")


if __name__ == "__main__":
    main()
