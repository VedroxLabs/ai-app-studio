#!/usr/bin/env python3
"""Writes apps/cable-harp/audio/sounds.json (input for scripts/chiptune.py).

Original composition and sound design, studio asset-art, 2026-12-06. No samples, no quoted tunes.
The three loops are bass-and-drum grooves only (no melody), written for this app; the melody is
whatever the player plucks. No struck-metal or ringing sounds anywhere [spec C2].

    python3 apps/cable-harp/audio/compose.py
    python3 scripts/chiptune.py apps/cable-harp/audio/sounds.json --out apps/cable-harp/art/assets/audio
"""
from __future__ import annotations

import json
from pathlib import Path

HERE = Path(__file__).resolve().parent
NAMES = ["C", "C#", "D", "D#", "E", "F", "F#", "G", "G#", "A", "A#", "B"]


def midi(n: str) -> int:
    letter = n[:-1]
    octave = int(n[-1])
    return 12 * (octave + 1) + NAMES.index(letter)


def name(m: int) -> str:
    return f"{NAMES[m % 12]}{m // 12 - 1}"


def scale(root: str, steps: list[int], count: int) -> list[int]:
    out, m, i = [], midi(root), 0
    while len(out) < count:
        out.append(m + 12 * (i // len(steps)) + steps[i % len(steps)])
        i += 1
    return out


# Mode tables (also used by the game: index 0 = longest mid-span cable = lowest note).
MODES = {
    "pen": ("C3", [0, 2, 4, 7, 9], 15),          # C major pentatonic, C3..A5
    "dor": ("D3", [0, 2, 3, 5, 7, 9, 10], 21),   # D Dorian, D3..C6
    "mix": ("G3", [0, 2, 4, 5, 7, 9, 10], 21),   # G Mixolydian, G3..F6
}


def drums(grid: str) -> tuple[str, str, str]:
    """16-step bar grid -> (kick, snare, hat) note strings. K kick, S snare, h hat, B kick+hat."""
    k, s, h = [], [], []
    for ch in grid:
        k.append("A1:0.25" if ch in "KB" else "R:0.25")
        s.append("x:0.25" if ch == "S" else "R:0.25")
        h.append("E7:0.25" if ch in "hB" else "R:0.25")
    return " ".join(k), " ".join(s), " ".join(h)


def loop(tempo: int, bass_bars: list[str], drum_bars: list[str]) -> dict:
    kk, ss, hh = [], [], []
    for g in drum_bars:
        a, b, c = drums(g)
        kk.append(a)
        ss.append(b)
        hh.append(c)
    return {
        "tempo": tempo,
        "channels": [
            {"wave": "triangle", "volume": 0.40, "release": 0.04, "notes": " ".join(bass_bars)},
            {"wave": "square", "volume": 0.28, "release": 0.09, "notes": " ".join(kk)},
            {"wave": "noise", "volume": 0.20, "release": 0.10, "notes": " ".join(ss)},
            {"wave": "noise", "volume": 0.07, "release": 0.03, "notes": " ".join(hh)},
        ],
    }


def main() -> None:
    sounds: dict[str, dict] = {}
    # -- plucks + chord tones: one file per scale degree -------------------------------------
    for mode, (root, steps, count) in MODES.items():
        notes = scale(root, steps, count + 2)
        for i in range(count):
            sounds[f"pluck_{mode}_{i:02d}"] = {
                "wave": "pulse", "duty": 0.25, "volume": 0.42,
                "start": name(notes[i]), "length": 0.36, "attack": 0.002, "release": 0.34}
            sounds[f"chord_{mode}_{i:02d}"] = {   # diatonic third above, softer and thinner
                "wave": "pulse", "duty": 0.125, "volume": 0.20,
                "start": name(notes[i + 2]), "length": 0.40, "attack": 0.01, "release": 0.36}
    # -- title whistle: chromatic C4..F7 (one octave above any pluck), smooth triangle ---------
    sounds["whistle"] = {"pitch_set": {"base": "C4", "steps": 42, "semitones_per_step": 1},
                         "wave": "triangle", "volume": 0.38, "length": 0.28,
                         "attack": 0.025, "release": 0.08}
    # -- loops (8 bars each, bass + drums, no melody) -----------------------------------------
    pen_bass = [
        "C2:1 R:0.5 C2:0.5 G2:1 E2:1", "A1:1 R:0.5 A1:0.5 E2:1 G2:1",
        "D2:1 R:0.5 D2:0.5 A2:1 G2:1", "G1:1 R:0.5 G1:0.5 D2:1 E2:1",
        "C2:1 R:0.5 C2:0.5 G2:1 E2:1", "A1:1 R:0.5 A1:0.5 E2:1 G2:1",
        "D2:1 R:0.5 D2:0.5 A2:0.5 G2:0.5 E2:1", "G1:1 A1:1 C2:0.5 D2:0.5 E2:1",
    ]
    pen_drum = ["K...S...K.K.S..."] * 7 + ["K...S...K.K.S.SS"]
    sounds["loop_pen"] = loop(92, pen_bass, pen_drum)

    dor_a = "D2:0.75 D2:0.25 R:0.5 A2:0.5 D3:0.5 R:0.5 C3:0.5 A2:0.5"
    dor_b = "G1:0.75 G1:0.25 R:0.5 D2:0.5 G2:0.5 R:0.5 B2:0.5 G2:0.5"
    dor_bass = [dor_a, dor_b, dor_a, dor_b, dor_a, dor_b,
                "C2:0.75 C2:0.25 R:0.5 G2:0.5 C3:0.5 R:0.5 E2:0.5 G2:0.5",
                "A1:0.75 A1:0.25 R:0.5 E2:0.5 A2:0.5 R:0.5 C3:0.5 E2:0.5"]
    dor_drum = ["B.h.S.hKh.B.S.h."] * 3 + ["B.h.S.hKh.B.S.SS"]
    sounds["loop_dor"] = loop(104, dor_bass, dor_drum * 2)

    def eighths(r: str, o: str, f: str) -> str:
        return f"{r}:0.5 {r}:0.5 {o}:0.5 {r}:0.5 {f}:0.5 {r}:0.5 {o}:0.5 {f}:0.5"
    mix_bass = [eighths("G1", "G2", "D2"), eighths("F1", "F2", "C2"), eighths("C2", "C3", "G2"),
                eighths("G1", "G2", "D2"), eighths("G1", "G2", "D2"), eighths("F1", "F2", "C2"),
                eighths("C2", "C3", "G2"), "D2:0.5 D2:0.5 A2:0.5 D2:0.5 F2:0.5 E2:0.5 D2:0.5 C2:0.5"]
    mix_drum = ["K.h.S.h.K.hKS.h.", "K.h.S.h.K.hKS.hS"] * 4
    sounds["loop_mix"] = loop(116, mix_bass, mix_drum)

    # -- SFX (plucked / noise; nothing struck or ringing) ----------------------------------------------
    sounds.update({
        "sfx_grab": {"wave": "noise", "volume": 0.22, "start": 3200, "end": 1400, "length": 0.07,
                     "attack": 0.002, "release": 0.05},
        "sfx_release": {"wave": "noise", "volume": 0.16, "start": 700, "end": 2600, "length": 0.18,
                        "attack": 0.04, "release": 0.10},
        "sfx_tuck": {"wave": "pulse", "duty": 0.25, "volume": 0.25, "start": "C5", "end": "C6",
                     "length": 0.12, "attack": 0.003, "release": 0.05},
        "sfx_fall": {"wave": "pulse", "duty": 0.5, "volume": 0.28, "start": "G4", "end": "C3",
                     "length": 0.45, "attack": 0.005, "release": 0.12},
        "sfx_lanyard_catch": {"wave": "square", "volume": 0.32, "start": "D2", "end": "G1", "length": 0.12,
                              "attack": 0.002, "release": 0.08},
        "sfx_reel": {"tempo": 120, "channels": [
            {"wave": "noise", "volume": 0.16, "release": 0.02,
             "notes": " ".join(["C7:0.0625 R:0.1875"] * 8)}]},
        "sfx_gust": {"wave": "noise", "volume": 0.15, "start": 420, "end": 1700, "length": 1.0,
                     "attack": 0.40, "release": 0.50},
        "sfx_cradle_roll": {"wave": "noise", "volume": 0.10, "start": 160, "end": 150, "length": 0.8,
                            "attack": 0.08, "release": 0.08},
        "sfx_span_clear": {"tempo": 150, "channels": [
            {"wave": "pulse", "duty": 0.25, "volume": 0.34, "release": 0.22,
             "notes": "C5:0.5 E5:0.5 G5:0.5 C6:1.5"},
            {"wave": "triangle", "volume": 0.34, "release": 0.3, "notes": "C3:1.5 G2:1.5"}]},
        "sfx_star": {"tempo": 180, "channels": [
            {"wave": "pulse", "duty": 0.25, "volume": 0.32, "release": 0.2, "notes": "G5:0.5 D6:1"}]},
        "sfx_keep": {"tempo": 160, "channels": [
            {"wave": "pulse", "duty": 0.25, "volume": 0.32, "release": 0.2, "notes": "C5:0.5 G5:1"}]},
        "sfx_share": {"tempo": 160, "channels": [
            {"wave": "pulse", "duty": 0.25, "volume": 0.32, "release": 0.2, "notes": "G4:0.5 D5:0.5 G5:1"}]},
        "sfx_delete": {"wave": "pulse", "duty": 0.25, "volume": 0.26, "start": "E4", "end": "A3",
                       "length": 0.16, "attack": 0.003, "release": 0.1},
        "ui_tap": {"wave": "pulse", "duty": 0.25, "volume": 0.26, "start": "A4", "length": 0.06,
                   "attack": 0.002, "release": 0.05},
        "ui_back": {"wave": "pulse", "duty": 0.25, "volume": 0.26, "start": "E4", "length": 0.06,
                    "attack": 0.002, "release": 0.05},
        "calib_tick": {"wave": "noise", "volume": 0.30, "start": 1200, "length": 0.03,
                       "attack": 0.001, "release": 0.02},
    })
    cfg = {"sample_rate": 22050, "bits": 8, "sounds": sounds}
    (HERE / "sounds.json").write_text(json.dumps(cfg, indent=1) + "\n", encoding="utf-8")
    print(f"{len(sounds)} sound entries")


if __name__ == "__main__":
    main()
