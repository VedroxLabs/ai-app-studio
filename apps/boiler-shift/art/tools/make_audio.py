#!/usr/bin/env python3
"""Boiler Shift audio: SFX + one 4-channel chiptune loop, synthesised from scratch.

Original work, studio (asset-art), 2026-12-06. Python standard library only; no samples, no
third-party sounds, no sound fonts. Deterministic (fixed seed). The melody, bass line and drum
pattern below are composed for this game. Output: 22050 Hz mono 16-bit PCM WAV, plus the song as
note data (music_shift.json) so a runtime synth (platform-core option B) can play the same notes.

usage: python3 apps/boiler-shift/art/tools/make_audio.py
"""
from __future__ import annotations

import json
import math
import random
import struct
import wave
from pathlib import Path

RATE = 22050
OUT = Path(__file__).resolve().parents[1] / "assets/audio"
rng = random.Random(20261206)


def write(name: str, s: list[float], peak_to: float = 0.8) -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    peak = max(1e-9, max(abs(v) for v in s))
    g = peak_to / peak
    with wave.open(str(OUT / name), "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(RATE)
        w.writeframes(b"".join(struct.pack("<h", int(max(-1.0, min(1.0, v * g)) * 32767)) for v in s))


def n(sec: float) -> int:
    return int(RATE * sec)


def midi_hz(m: float) -> float:
    return 440.0 * 2 ** ((m - 69) / 12)


class Lfsr:
    """15-bit noise register, as in 8-bit sound chips (our own implementation)."""

    def __init__(self, short: bool = False) -> None:
        self.r, self.short = 1, short

    def step(self) -> int:
        bit = (self.r ^ (self.r >> (6 if self.short else 1))) & 1
        self.r = (self.r >> 1) | (bit << 14)
        return 1 if self.r & 1 else -1


def square(f: float, i: int, duty: float = 0.5) -> float:
    return 1.0 if (f * i / RATE) % 1.0 < duty else -1.0


def triangle(f: float, i: int) -> float:
    ph = (f * i / RATE) % 1.0
    v = 4 * ph - 1 if ph < 0.5 else 3 - 4 * ph
    return round(v * 7.5) / 7.5  # 4-bit stepped triangle


def env(i: int, total: int, a: float = 0.005, r: float = 0.03) -> float:
    t, T = i / RATE, total / RATE
    return min(1.0, t / a if a else 1.0, (T - t) / r if r else 1.0)


def noise_run(sec: float, period: int, short: bool = False) -> list[float]:
    lf, out, v = Lfsr(short), [], 0
    for i in range(n(sec)):
        if i % period == 0:
            v = lf.step()
        out.append(v)
    return out


def lowpass(s: list[float], a: float) -> list[float]:
    out, y = [], 0.0
    for v in s:
        y += a * (v - y)
        out.append(y)
    return out


# ---------------------------------------------------------------- SFX
def crank() -> list[float]:
    """0.6 s valve crank: eight ratchet ticks rising in pitch, then a soft seat."""
    out: list[float] = []
    for k in range(8):
        tick = noise_run(0.012, 2)
        f = 900 + 90 * k
        out += [(0.6 * t + 0.4 * square(f, i, 0.25)) * math.exp(-i / n(0.004)) for i, t in enumerate(tick)]
        out += [0.0] * n(0.06)
    seat = [triangle(140, i) * math.exp(-i / n(0.05)) for i in range(n(0.08))]
    return out + seat


def hiss(sec: float, cut: float, attack: float, tail: float) -> list[float]:
    raw = lowpass(noise_run(sec, 1), cut)
    total = len(raw)
    return [v * min(1.0, (i / RATE) / attack) * min(1.0, (total - i) / n(tail)) for i, v in enumerate(raw)]


def bleed() -> list[float]:
    """2.0 s steam jet: bright hiss that settles."""
    s = hiss(2.0, 0.55, 0.03, 0.6)
    return [v * (1.0 - 0.35 * i / len(s)) for i, v in enumerate(s)]


def hop() -> list[float]:
    """Steam hop: rising pulse sweep over a short hiss."""
    T = n(0.28)
    h = hiss(0.28, 0.4, 0.01, 0.1)
    return [0.5 * square(300 + 900 * i / T, i, 0.125) * env(i, T) + 0.5 * h[i] for i in range(T)]


def scald() -> list[float]:
    """Scald: sharp hiss + a falling buzz, 0.3 s."""
    T = n(0.3)
    h = hiss(0.3, 0.7, 0.002, 0.15)
    return [0.6 * h[i] + 0.4 * square(700 - 500 * i / T, i, 0.5) * math.exp(-i / n(0.12)) for i in range(T)]


def burst() -> list[float]:
    """Gauge burst: crack, low thump and a long hiss, 1.1 s."""
    crack = noise_run(0.05, 1)
    out = [v * math.exp(-i / n(0.01)) for i, v in enumerate(crack)]
    T = n(1.05)
    h = hiss(1.05, 0.3, 0.01, 0.6)
    out += [0.55 * h[i] + 0.45 * triangle(70 - 30 * i / T, i) * math.exp(-i / n(0.35)) for i in range(T)]
    return out


def spark() -> list[float]:
    """Fuse-box spark: a few irregular crackles, 0.25 s."""
    out = [0.0] * n(0.25)
    for _ in range(9):
        at = rng.randrange(0, n(0.22))
        for i, v in enumerate(noise_run(0.006, 1)):
            out[at + i] += v * math.exp(-i / n(0.0015))
    return out


def whistle(midi: float, sec: float, breath: float = 0.12) -> list[float]:
    """Steam whistle tone: triangle + a touch of square, slow vibrato, breathy noise."""
    T = n(sec)
    h = lowpass(noise_run(sec, 1), 0.25)
    f0 = midi_hz(midi)
    out, ph = [], 0.0
    for i in range(T):
        f = f0 * (1 + 0.006 * math.sin(2 * math.pi * 5.5 * i / RATE))
        ph += f / RATE
        tri = 4 * (ph % 1) - 1 if ph % 1 < 0.5 else 3 - 4 * (ph % 1)
        sq = 1.0 if ph % 1 < 0.5 else -1.0
        out.append((0.8 * tri + 0.12 * sq + breath * h[i]) * env(i, T, 0.04, 0.12))
    return out


def shift_end() -> list[float]:
    """End-of-shift whistle: two-tone chord blast, 1.2 s."""
    a, b = whistle(74, 1.2, 0.18), whistle(78, 1.2, 0.0)
    return [0.55 * x + 0.45 * y for x, y in zip(a, b)]


def star() -> list[float]:
    out: list[float] = []
    for m in (74, 78, 81, 86):
        T = n(0.07)
        out += [square(midi_hz(m), i, 0.25) * env(i, T, 0.002, 0.03) for i in range(T)]
    T = n(0.25)
    return out + [square(midi_hz(86), i, 0.25) * math.exp(-i / n(0.1)) for i in range(T)]


def ui_tick() -> list[float]:
    T = n(0.04)
    return [square(1320, i, 0.25) * env(i, T, 0.001, 0.02) for i in range(T)]


# ---------------------------------------------------------------- music: "Night Shift Loop"
BPM = 112
EIGHTH = 60 / BPM / 2
NOTE = {"C": 0, "C#": 1, "D": 2, "D#": 3, "E": 4, "F": 5, "F#": 6, "G": 7, "G#": 8, "A": 9, "A#": 10, "B": 11}


def m(name: str) -> int:
    """'D5' -> MIDI number."""
    return 12 * (int(name[-1]) + 1) + NOTE[name[:-1]]


# 8 bars, 8 eighths each. '-' holds the previous note, '.' is a rest. D dorian with an A-major turn.
CHORDS = ["D3 F3 A3", "C3 E3 G3", "G2 B2 D3", "A2 C3 E3", "D3 F3 A3", "F2 A2 C3", "C3 E3 G3", "A2 C#3 E3"]
LEAD = [
    "D5 . D5 F5 A5 - G5 F5",
    "E5 - C5 - E5 G5 - .",
    "D5 - B4 D5 G5 - F5 E5",
    "E5 - - . C5 D5 E5 .",
    "F5 - A5 - D6 - C6 A5",
    "G5 - E5 - C5 E5 G5 -",
    "G5 - E5 D5 C5 - E5 G5",
    "C#5 - E5 - A5 - - .",
]
DRUMS = "K.hSK.hS" * 1  # per bar: K kick, S snare, h hat


def song_events() -> dict:
    lead, bass, arp, drums = [], [], [], []
    for bar in range(8):
        t0 = bar * 8
        last = None
        for j, tok in enumerate(LEAD[bar].split()):
            if tok == "-":
                if last:
                    last[2] += 1
                continue
            last = None
            if tok != ".":
                last = [t0 + j, m(tok), 1]
                lead.append(last)
        ch = [m(x) for x in CHORDS[bar].split()]
        for j in range(8):
            bass.append([t0 + j, ch[0] - (0 if j % 2 == 0 else -12), 1])
        for j in range(16):  # sixteenth-note arpeggio
            arp.append([t0 * 2 + j, ch[j % 3] + 12, 1])
        for j, d in enumerate(DRUMS):
            if d != ".":
                drums.append([t0 + j, d, 1])
            if d == "S" and bar % 4 == 3 and j == 7:
                drums.append([t0 + j, "h", 1])
    return {"bpm": BPM, "bars": 8, "unit": "eighth (arp: sixteenth)", "lead": lead, "bass": bass, "arp": arp,
            "drums": drums, "channels": {"lead": "square 50 %", "arp": "pulse 25 %", "bass": "4-bit triangle",
                                          "drums": "LFSR noise"}}


def render_song(ev: dict) -> list[float]:
    total = n(EIGHTH * 64)
    out = [0.0] * total

    def tone(start: float, dur: float, f: float, gen, gain: float, rel: float = 0.02) -> None:
        a, T = n(start), n(dur)
        for i in range(T):
            if a + i < total:
                out[a + i] += gain * gen(f, i) * env(i, T, 0.004, rel)

    for s, note, d in ev["lead"]:
        tone(s * EIGHTH, d * EIGHTH * 0.92, midi_hz(note), lambda f, i: square(f, i, 0.5), 0.22)
    for s, note, d in ev["bass"]:
        tone(s * EIGHTH, d * EIGHTH * 0.85, midi_hz(note), triangle, 0.34)
    for s, note, d in ev["arp"]:
        tone(s * EIGHTH / 2, EIGHTH / 2 * 0.7, midi_hz(note), lambda f, i: square(f, i, 0.25), 0.07)
    kick = [triangle(110 - 70 * i / n(0.09), i) * math.exp(-i / n(0.04)) for i in range(n(0.09))]
    snare = [v * math.exp(-i / n(0.05)) for i, v in enumerate(noise_run(0.12, 2))]
    hat = [v * math.exp(-i / n(0.012)) for i, v in enumerate(noise_run(0.03, 1, short=True))]
    for s, d, _ in ev["drums"]:
        a = n(s * EIGHTH)
        smp, g = {"K": (kick, 0.4), "S": (snare, 0.2), "h": (hat, 0.07)}[d]
        for i, v in enumerate(smp):
            if a + i < total:
                out[a + i] += g * v
    return out


def main() -> None:
    write("crank.wav", crank())
    write("bleed.wav", bleed(), 0.6)
    write("hop.wav", hop(), 0.7)
    write("scald.wav", scald(), 0.7)
    write("burst.wav", burst(), 0.85)
    write("spark.wav", spark(), 0.5)
    for k in range(1, 11):  # whistle step k = gauge at k*10 %, one semitone per step from A4
        write(f"whistle_{k:02d}.wav", whistle(69 + k - 1, 0.45), 0.45)
    write("shift_end.wav", shift_end(), 0.75)
    write("star.wav", star(), 0.6)
    write("ui_tick.wav", ui_tick(), 0.5)
    ev = song_events()
    write("music_shift.wav", render_song(ev), 0.7)
    (OUT / "music_shift.json").write_text(json.dumps(ev, separators=(",", ":")) + "\n")
    print("done")


if __name__ == "__main__":
    main()
