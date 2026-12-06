#!/usr/bin/env python3
"""Re-verify a palette colour's CIE76 distance from every other app's colours.

Sources compared (all from this repository):
  1. every hex in the `palette` column of studio/registry/concepts.csv (other slugs);
  2. every distinct fill/stroke hex in apps/*/app/assets/icon/*.svg and apps/*/art/assets/icon/*.svg;
  3. the dominant colours of apps/*/store/icon-512.png (adaptive median-cut, 8 colours,
     clusters covering >= 2 % of pixels).
Also prints CIEDE2000 for information. Exit 1 if any CIE76 value is below --min.

usage: python3 check_accent_de.py '#2E8B57' --self ghar-register [--min 20]
"""
from __future__ import annotations

import argparse
import csv
import math
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[4]
HEX = re.compile(r"#[0-9A-Fa-f]{6}\b")


def srgb_to_lab(hexstr: str) -> tuple[float, float, float]:
    h = hexstr.lstrip("#")
    rgb = [int(h[i:i + 2], 16) / 255 for i in (0, 2, 4)]
    lin = [c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4 for c in rgb]
    x = (0.4124564 * lin[0] + 0.3575761 * lin[1] + 0.1804375 * lin[2]) / 0.95047
    y = (0.2126729 * lin[0] + 0.7151522 * lin[1] + 0.0721750 * lin[2])
    z = (0.0193339 * lin[0] + 0.1191920 * lin[1] + 0.9503041 * lin[2]) / 1.08883
    f = lambda t: t ** (1 / 3) if t > 216 / 24389 else (24389 / 27 * t + 16) / 116
    fx, fy, fz = f(x), f(y), f(z)
    return 116 * fy - 16, 500 * (fx - fy), 200 * (fy - fz)


def de76(a: str, b: str) -> float:
    return math.dist(srgb_to_lab(a), srgb_to_lab(b))


def de2000(a: str, b: str) -> float:
    L1, a1, b1 = srgb_to_lab(a)
    L2, a2, b2 = srgb_to_lab(b)
    C1, C2 = math.hypot(a1, b1), math.hypot(a2, b2)
    Cb = (C1 + C2) / 2
    G = 0.5 * (1 - math.sqrt(Cb ** 7 / (Cb ** 7 + 25 ** 7)))
    a1p, a2p = (1 + G) * a1, (1 + G) * a2
    C1p, C2p = math.hypot(a1p, b1), math.hypot(a2p, b2)
    h1p = math.degrees(math.atan2(b1, a1p)) % 360
    h2p = math.degrees(math.atan2(b2, a2p)) % 360
    dLp, dCp = L2 - L1, C2p - C1p
    dh = h2p - h1p
    if C1p * C2p == 0:
        dh = 0
    elif dh > 180:
        dh -= 360
    elif dh < -180:
        dh += 360
    dHp = 2 * math.sqrt(C1p * C2p) * math.sin(math.radians(dh / 2))
    Lbp, Cbp = (L1 + L2) / 2, (C1p + C2p) / 2
    if C1p * C2p == 0:
        hbp = h1p + h2p
    elif abs(h1p - h2p) <= 180:
        hbp = (h1p + h2p) / 2
    elif h1p + h2p < 360:
        hbp = (h1p + h2p + 360) / 2
    else:
        hbp = (h1p + h2p - 360) / 2
    T = (1 - 0.17 * math.cos(math.radians(hbp - 30)) + 0.24 * math.cos(math.radians(2 * hbp))
         + 0.32 * math.cos(math.radians(3 * hbp + 6)) - 0.20 * math.cos(math.radians(4 * hbp - 63)))
    SL = 1 + 0.015 * (Lbp - 50) ** 2 / math.sqrt(20 + (Lbp - 50) ** 2)
    SC, SH = 1 + 0.045 * Cbp, 1 + 0.015 * Cbp * T
    RT = (-2 * math.sqrt(Cbp ** 7 / (Cbp ** 7 + 25 ** 7))
          * math.sin(math.radians(60 * math.exp(-(((hbp - 275) / 25) ** 2)))))
    return math.sqrt((dLp / SL) ** 2 + (dCp / SC) ** 2 + (dHp / SH) ** 2
                     + RT * (dCp / SC) * (dHp / SH))


def sources(self_slug: str) -> list[tuple[str, str, str]]:
    out: list[tuple[str, str, str]] = []
    with (ROOT / "studio/registry/concepts.csv").open(newline="") as f:
        for row in csv.DictReader(f):
            if row["slug"] == self_slug:
                continue
            for hx in HEX.findall(row["palette"]):
                out.append((row["slug"], "registry palette", hx.upper()))
    for svg in sorted(ROOT.glob("apps/*/*/assets/icon/*.svg")):
        slug = svg.relative_to(ROOT).parts[1]
        if slug == self_slug:
            continue
        for hx in sorted({h.upper() for h in HEX.findall(svg.read_text())}):
            out.append((slug, f"icon svg {svg.name}", hx))
    try:
        from PIL import Image
    except ImportError:
        print("Pillow missing: store icons skipped", file=sys.stderr)
        return out
    for png in sorted(ROOT.glob("apps/*/store/icon-512.png")):
        slug = png.relative_to(ROOT).parts[1]
        if slug == self_slug:
            continue
        im = Image.open(png).convert("RGB").resize((128, 128))
        q = im.quantize(colors=8, method=Image.Quantize.MEDIANCUT)
        pal = q.getpalette()
        total = 128 * 128
        for count, idx in sorted(q.getcolors(), reverse=True):
            if count / total < 0.02:
                continue
            r, g, b = pal[3 * idx:3 * idx + 3]
            out.append((slug, f"store icon {count * 100 // total}%", f"#{r:02X}{g:02X}{b:02X}"))
    return out


def main() -> int:
    p = argparse.ArgumentParser()
    p.add_argument("colour")
    p.add_argument("--self", required=True, dest="self_slug")
    p.add_argument("--min", type=float, default=20.0)
    a = p.parse_args()
    rows = sorted({(de76(a.colour, hx), de2000(a.colour, hx), s, src, hx)
                   for s, src, hx in sources(a.self_slug)})
    print(f"{a.colour} vs {len(rows)} colours from other apps (sorted by CIE76)")
    print(f"{'dE76':>6} {'dE00':>6}  {'app':<15} {'colour':<8} source")
    for d76, d00, s, src, hx in rows:
        flag = "  <-- below min" if d76 < a.min else ""
        print(f"{d76:6.1f} {d00:6.1f}  {s:<15} {hx:<8} {src}{flag}")
    bad = [r for r in rows if r[0] < a.min]
    print(f"\nminimum CIE76 {rows[0][0]:.1f} ({rows[0][2]} {rows[0][4]}); "
          f"{'FAIL' if bad else 'PASS'} at >= {a.min}")
    return 1 if bad else 0


if __name__ == "__main__":
    sys.exit(main())
