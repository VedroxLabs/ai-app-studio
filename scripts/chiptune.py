#!/usr/bin/env python3
"""Studio chiptune renderer: original music and SFX as WAV files, stdlib only.

    python3 scripts/chiptune.py apps/<slug>/audio/sounds.json --out apps/<slug>/app/assets/audio

The input is a JSON file that we write ourselves. It contains no samples, so every output is
original and owned by the studio (see docs/retro-audio.md). The output is deterministic:
the same JSON always gives byte-identical WAVs, so CI can check that assets match their source.

JSON format:

    {
      "sample_rate": 22050,          # optional, default 22050 Hz
      "bits": 8,                     # optional, 8 (default, smallest) or 16
      "sounds": {
        "music_shift": {             # song: up to 4 channels, mixed to mono
          "tempo": 140,              # beats per minute; 1 note length unit = 1 beat
          "channels": [
            {"wave": "pulse", "duty": 0.25, "volume": 0.4,
             "notes": "C4:1 E4:0.5 G4:0.5 R:1 C5:2"},       # R = rest
            {"wave": "triangle", "volume": 0.5, "notes": "C3:2 G2:2"},
            {"wave": "noise", "volume": 0.2, "notes": "x:0.5 R:0.5 x:0.5 R:0.5"}
          ]
        },
        "sfx_crank": {               # sweep: one voice, pitch glides start -> end
          "wave": "square", "duty": 0.5, "volume": 0.5,
          "start": "C5", "end": "C6", "length": 0.18,       # seconds (or Hz numbers)
          "attack": 0.005, "release": 0.05
        },
        "whistle": {                 # pitch set: one file per step, whistle_00 .. whistle_09
          "pitch_set": {"base": "A4", "steps": 10, "semitones_per_step": 1},
          "wave": "pulse", "duty": 0.125, "volume": 0.4, "length": 0.4
        }
      }
    }

Waves: square (duty 0.5), pulse (duty 0.125/0.25/0.5), triangle, noise (15-bit LFSR, like
classic 8-bit sound chips). Each note gets a short attack/release envelope to avoid clicks.
"""

from __future__ import annotations

import argparse
import json
import re
import struct
import sys
import wave
from pathlib import Path

WAVES = {"square", "pulse", "triangle", "noise"}
NOTE_RE = re.compile(r"^([A-Ga-g])([#b]?)(-?\d)$")
SEMITONE = {"C": 0, "D": 2, "E": 4, "F": 5, "G": 7, "A": 9, "B": 11}


def note_hz(note: str | float | int) -> float:
    """'A4' -> 440.0. Numbers are taken as Hz."""
    if isinstance(note, (int, float)):
        return float(note)
    m = NOTE_RE.match(note.strip())
    if not m:
        raise ValueError(f"bad note name: {note!r}")
    letter, accidental, octave = m.groups()
    semis = SEMITONE[letter.upper()] + {"#": 1, "b": -1, "": 0}[accidental]
    midi = 12 * (int(octave) + 1) + semis
    return 440.0 * 2 ** ((midi - 69) / 12)


class _Lfsr:
    """15-bit LFSR noise, deterministic."""

    def __init__(self) -> None:
        self.state = 1

    def step(self) -> float:
        bit = (self.state ^ (self.state >> 1)) & 1
        self.state = (self.state >> 1) | (bit << 14)
        return 1.0 if self.state & 1 else -1.0


def _osc(wave_name: str, phase: float, duty: float, lfsr: _Lfsr, noise_hold: list[float],
         prev_phase: float) -> float:
    frac = phase % 1.0
    if wave_name in ("square", "pulse"):
        return 1.0 if frac < duty else -1.0
    if wave_name == "triangle":
        return 4.0 * frac - 1.0 if frac < 0.5 else 3.0 - 4.0 * frac
    # noise: new random value once per period, like a chip's noise channel
    if int(phase) != int(prev_phase):
        noise_hold[0] = lfsr.step()
    return noise_hold[0]


def render_voice(wave_name: str, freq_start: float, freq_end: float, seconds: float, rate: int,
                 duty: float = 0.5, volume: float = 0.5, attack: float = 0.004,
                 release: float = 0.02, lfsr: _Lfsr | None = None) -> list[float]:
    if wave_name not in WAVES:
        raise ValueError(f"unknown wave {wave_name!r}; use one of {sorted(WAVES)}")
    if wave_name == "square":
        duty = 0.5
    n = max(0, int(round(seconds * rate)))
    lfsr = lfsr or _Lfsr()
    hold = [lfsr.step()]
    out: list[float] = []
    phase = 0.0
    att = max(1, int(attack * rate))
    rel = max(1, int(release * rate))
    for i in range(n):
        t = i / n if n else 0.0
        freq = freq_start * (freq_end / freq_start) ** t if freq_start > 0 and freq_end > 0 else 0
        prev = phase
        phase += freq / rate
        env = min(1.0, i / att, (n - i) / rel)
        out.append(_osc(wave_name, phase, duty, lfsr, hold, prev) * env * volume)
    return out


def parse_notes(text: str) -> list[tuple[str, float]]:
    out = []
    for tok in text.split():
        name, _, length = tok.partition(":")
        out.append((name, float(length or 1)))
    return out


def render_song(spec: dict, rate: int) -> list[float]:
    beat = 60.0 / float(spec.get("tempo", 120))
    channels = spec.get("channels", [])
    if not 1 <= len(channels) <= 4:
        raise ValueError("a song needs 1 to 4 channels")
    mixed: list[float] = []
    for ch in channels:
        wave_name = ch.get("wave", "square")
        lfsr = _Lfsr()
        buf: list[float] = []
        for name, length in parse_notes(ch.get("notes", "")):
            secs = length * beat
            if name.upper() == "R":
                buf.extend([0.0] * int(round(secs * rate)))
                continue
            # noise channel: any token plays a hit; a note name sets the noise "pitch"
            hz = 4000.0 if wave_name == "noise" and not NOTE_RE.match(name) else note_hz(name)
            buf.extend(render_voice(wave_name, hz, hz, secs, rate, ch.get("duty", 0.5),
                                    ch.get("volume", 0.4), ch.get("attack", 0.004),
                                    ch.get("release", 0.02), lfsr))
        if len(buf) > len(mixed):
            mixed.extend([0.0] * (len(buf) - len(mixed)))
        for i, s in enumerate(buf):
            mixed[i] += s
    return mixed


def render_sweep(spec: dict, rate: int, shift: int = 0) -> list[float]:
    ratio = 2 ** (shift / 12)
    start = note_hz(spec.get("start", spec.get("note", "A4"))) * ratio
    end = note_hz(spec.get("end", spec.get("start", spec.get("note", "A4")))) * ratio
    return render_voice(spec.get("wave", "square"), start, end, float(spec.get("length", 0.2)),
                        rate, spec.get("duty", 0.5), spec.get("volume", 0.5),
                        spec.get("attack", 0.004), spec.get("release", 0.03))


def write_wav(path: Path, samples: list[float], rate: int, bits: int) -> None:
    if bits not in (8, 16):
        raise ValueError("bits must be 8 or 16")
    path.parent.mkdir(parents=True, exist_ok=True)
    clipped = [max(-1.0, min(1.0, s)) for s in samples]
    if bits == 8:
        data = bytes(int(round(s * 127)) + 128 for s in clipped)
    else:
        data = struct.pack(f"<{len(clipped)}h", *(int(round(s * 32767)) for s in clipped))
    with wave.open(str(path), "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(bits // 8)
        w.setframerate(rate)
        w.writeframes(data)


def render_all(config: dict, out_dir: Path) -> list[Path]:
    rate = int(config.get("sample_rate", 22050))
    bits = int(config.get("bits", 8))
    written: list[Path] = []
    for name, spec in sorted(config.get("sounds", {}).items()):
        if not re.fullmatch(r"[a-z0-9_]+", name):
            raise ValueError(f"sound name {name!r} must be lower_snake_case")
        if "channels" in spec:
            jobs = [(name, render_song(spec, rate))]
        elif "pitch_set" in spec:
            ps = spec["pitch_set"]
            base = dict(spec, start=ps.get("base", "A4"))
            base.pop("end", None)
            step = int(ps.get("semitones_per_step", 1))
            jobs = [(f"{name}_{i:02d}", render_sweep(base, rate, i * step))
                    for i in range(int(ps.get("steps", 1)))]
        else:
            jobs = [(name, render_sweep(spec, rate))]
        for file_name, samples in jobs:
            path = out_dir / f"{file_name}.wav"
            write_wav(path, samples, rate, bits)
            written.append(path)
    return written


def main(argv: list[str] | None = None) -> int:
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("config", type=Path, help="sounds JSON file")
    ap.add_argument("--out", type=Path, required=True, help="output directory for .wav files")
    args = ap.parse_args(argv)
    config = json.loads(args.config.read_text(encoding="utf-8"))
    total = 0
    for path in render_all(config, args.out):
        size = path.stat().st_size
        total += size
        print(f"{path}  {size / 1024:.1f} KB")
    print(f"total {total / 1024:.1f} KB")
    return 0


if __name__ == "__main__":
    sys.exit(main())
