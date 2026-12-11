#!/usr/bin/env python3
"""Generate Meterless SFX (sfxr-style procedural synthesis, standard library only).

Original work, studio (asset-art), 2026-12-05. Deterministic: fixed random seed, so a rerun
reproduces the same files. Output: 22050 Hz, mono, 16-bit PCM WAV.
Usage: python3 make_sfx.py <out_dir>
"""
import math
import random
import struct
import sys
import wave
from pathlib import Path

RATE = 22050


def write(path: Path, samples: list[float]) -> None:
    peak = max(1e-9, max(abs(s) for s in samples))
    gain = 0.85 / peak
    with wave.open(str(path), "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(RATE)
        w.writeframes(b"".join(struct.pack("<h", int(max(-1, min(1, s * gain)) * 32767)) for s in samples))


def click(rng: random.Random, n: int, decay: float, tone: float, tone_mix: float) -> list[float]:
    out, lp = [], 0.0
    for i in range(n):
        t = i / RATE
        noise = rng.uniform(-1, 1)
        lp += 0.35 * (noise - lp)  # one-pole low-pass: duller, mechanical
        body = math.sin(2 * math.pi * tone * t)
        out.append(((1 - tone_mix) * lp + tone_mix * body) * math.exp(-t * decay))
    return out


def silence(sec: float) -> list[float]:
    return [0.0] * int(RATE * sec)


def shutter(rng: random.Random) -> list[float]:
    # two leaf-like clicks 38 ms apart (open, close)
    a = click(rng, int(RATE * 0.03), 160, 1900, 0.25)
    b = click(rng, int(RATE * 0.05), 110, 1400, 0.3)
    return a + silence(0.008) + b + silence(0.04)


def advance(rng: random.Random) -> list[float]:
    # ratchet: 7 short ticks speeding up slightly, then a soft stop thunk
    out: list[float] = []
    gap = 0.045
    for _ in range(7):
        out += click(rng, int(RATE * 0.012), 380, 2600, 0.15)
        out += silence(gap)
        gap *= 0.93
    out += click(rng, int(RATE * 0.06), 70, 420, 0.6)
    return out + silence(0.03)


def develop(rng: random.Random) -> list[float]:
    # soft rising two-tone swell (the sheet "developing"), no melody quoted from anything
    n = int(RATE * 0.9)
    out = []
    for i in range(n):
        t = i / RATE
        env = math.sin(math.pi * min(1.0, t / 0.9)) ** 2
        f1 = 330 + 110 * t
        f2 = 495 + 165 * t
        s = 0.6 * math.sin(2 * math.pi * f1 * t) + 0.3 * math.sin(2 * math.pi * f2 * t)
        s += 0.08 * rng.uniform(-1, 1) * (1 - t / 0.9)
        out.append(s * env)
    return out


def main() -> None:
    out = Path(sys.argv[1])
    out.mkdir(parents=True, exist_ok=True)
    rng = random.Random(20261205)
    write(out / "shutter.wav", shutter(rng))
    write(out / "advance.wav", advance(rng))
    write(out / "develop.wav", develop(rng))


if __name__ == "__main__":
    main()
