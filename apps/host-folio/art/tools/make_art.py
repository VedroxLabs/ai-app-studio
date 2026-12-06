#!/usr/bin/env python3
"""Host Folio art generator. Original work, studio (asset-art), 2026-12-06.

Everything is drawn by this script: SVG geometry written by hand in Python, text converted to
outlines from the bundled OFL fonts (Cormorant Garamond, Inter; see make_fonts.py) with fontTools,
rendered with cairosvg + Pillow. No third-party images, no crest/arms/club artwork.

Outputs (relative to apps/host-folio/):
  art/assets/icon/icon{,-foreground,-background}.svg
  art/android/app/src/main/res/mipmap-*/ic_launcher*.png + mipmap-anydpi-v26/ic_launcher.xml
  art/assets/crests/<style>.svg + crests.json            (10 monogram crest frames + text slots)
  art/assets/seals/{founding,guest,review}.svg + seals.json (edition seals + number slot)
  art/assets/cards/ornaments/*.svg + cards/layouts.json  (8 card layouts as data)
  art/assets/glyphs/<name>.svg + {,2.0x/,3.0x/}<name>.png (alpha masks)
  art/assets/sample/sample_table.json                    (fictional sample table)
  art/design/*.png                                       (design references, NOT bundled)
  store/icon-512.png, store/feature-graphic.png

usage: python3 apps/host-folio/art/tools/make_art.py
"""
from __future__ import annotations

import io
import json
import math
from pathlib import Path

import cairosvg
from fontTools.pens.boundsPen import BoundsPen
from fontTools.pens.svgPathPen import SVGPathPen
from fontTools.pens.transformPen import TransformPen
from fontTools.ttLib import TTFont
from PIL import Image

APP = Path(__file__).resolve().parents[2]
ART = APP / "art"
STORE = APP / "store"
FONTS = ART / "assets" / "fonts"

# ---------------------------------------------------------------- palette (see ASSETS.md)
LINEN = "#F5F1EA"      # Linen theme background, card paper
NAVY = "#1B2340"       # midnight navy: primary, text, engraving
GOLD = "#B08D57"       # antique gold: seals and Founding-only ornament only
GOLD_DEEP = "#7A5E32"  # gold text on linen (5.4:1)
PLATE = "#FCFAF6"      # plate porcelain / card stock highlight
WELL = "#EEE7DA"       # plate well, pressed linen
HAIR = "#9EA3B5"       # navy hairline at ~40 % on linen (decorative only)
MUTED = "#555B70"      # secondary text on linen (6.0:1)
SILVER = "#D9D3C6"     # cutlery on navy
NIGHT = "#11152A"      # Candlelight theme background
NIGHT_SURFACE = "#1B2340"
CANDLE_TEXT = "#F5F1EA"
CANDLE_MUTED = "#B8B2A6"
CANDLE_GOLD = "#C9A86F"


# ---------------------------------------------------------------- text as outlines
class Face:
    def __init__(self, file: str) -> None:
        self.font = TTFont(FONTS / file)
        self.gs = self.font.getGlyphSet()
        self.cmap = self.font.getBestCmap()
        self.upm = self.font["head"].unitsPerEm

    def g(self, ch: str) -> str:
        return self.cmap.get(ord(ch), self.cmap[ord("?")])

    def width(self, text: str, size: float, track: float = 0) -> float:
        s = size / self.upm
        return sum(self.gs[self.g(c)].width * s for c in text) + track * max(0, len(text) - 1)

    def bounds(self, text: str, size: float, track: float = 0) -> tuple[float, float, float, float]:
        """(xmin, ymin, xmax, ymax) in SVG coords relative to baseline start (y down)."""
        s, x, bb = size / self.upm, 0.0, None
        for c in text:
            bp = BoundsPen(self.gs)
            self.gs[self.g(c)].draw(bp)
            if bp.bounds:
                x0, y0, x1, y1 = bp.bounds
                b = (x + x0 * s, -y1 * s, x + x1 * s, -y0 * s)
                bb = b if bb is None else (min(bb[0], b[0]), min(bb[1], b[1]), max(bb[2], b[2]), max(bb[3], b[3]))
            x += self.gs[self.g(c)].width * s + track
        return bb or (0, 0, 0, 0)

    def _glyph(self, ch: str, t: tuple) -> str:
        pen = SVGPathPen(self.gs)
        self.gs[self.g(ch)].draw(TransformPen(pen, t))
        return pen.getCommands()

    def path(self, text: str, x: float, y: float, size: float, fill: str, anchor: str = "start",
             track: float = 0, opacity: float = 1.0) -> str:
        w = self.width(text, size, track)
        x -= {"start": 0, "middle": w / 2, "end": w}[anchor]
        s, d = size / self.upm, []
        for c in text:
            d.append(self._glyph(c, (s, 0, 0, -s, x, y)))
            x += self.gs[self.g(c)].width * s + track
        op = f' opacity="{opacity}"' if opacity < 1 else ""
        return f'<path fill="{fill}"{op} d="{" ".join(d)}"/>'

    def arc(self, text: str, cx: float, cy: float, r: float, size: float, fill: str,
            bottom: bool = False, track: float = 0) -> str:
        """Text on a circle, upright, centred on the top (baseline radius r, glyphs outward) or the
        bottom (baseline radius r, glyphs inward), reading left to right."""
        s, d = size / self.upm, []
        total = self.width(text, size, track)
        pos = -total / 2
        for c in text:
            w = self.gs[self.g(c)].width * s
            a = (pos + w / 2) / r
            if bottom:
                px, py, rho = cx + r * math.sin(a), cy + r * math.cos(a), -a
            else:
                px, py, rho = cx + r * math.sin(a), cy - r * math.cos(a), a
            co, si = math.cos(rho), math.sin(rho)
            d.append(self._glyph(c, (s * co, s * si, s * si, -s * co, px - co * w / 2, py - si * w / 2)))
            pos += w + track
        return f'<path fill="{fill}" d="{" ".join(d)}"/>'


SERIF = Face("CormorantGaramond-SemiBold.ttf")
SERIF_M = Face("CormorantGaramond-Medium.ttf")
ITALIC = Face("CormorantGaramond-MediumItalic.ttf")
SANS = Face("Inter-Regular.ttf")
SANS_B = Face("Inter-SemiBold.ttf")


def monogram(initials: str, cx: float, cy: float, max_w: float, max_h: float, fill: str) -> str:
    """Classic monogram: 1-2 letters at equal size; 3 letters with the middle (surname) letter larger."""
    initials = initials.upper()[:3]
    if len(initials) == 3:
        k = [0.72, 1.0, 0.72]
    else:
        k = [1.0] * len(initials)
    gap = 0.06
    probe = 100.0
    widths = [SERIF.width(c, probe * kk) for c, kk in zip(initials, k)]
    tw = sum(widths) + gap * probe * (len(initials) - 1)
    cap = -SERIF.bounds("H", probe)[1]
    size = probe * min(max_w / tw, max_h / cap)
    x = cx - tw * size / probe / 2
    out = []
    for c, kk, w in zip(initials, k, widths):
        sz = size * kk
        out.append(SERIF.path(c, x, cy + cap * sz / probe / 2, sz, fill))
        x += w * size / probe + gap * size
    return "".join(out)


# ---------------------------------------------------------------- shared geometry
def rosette(cx: float, cy: float, r: float, n: int, bulge: float = 1.08) -> str:
    pts = [(cx + r * math.sin(2 * math.pi * i / n), cy - r * math.cos(2 * math.pi * i / n)) for i in range(n)]
    chord = 2 * r * math.sin(math.pi / n)
    rr = chord / 2 * bulge
    d = f"M{pts[0][0]:.2f} {pts[0][1]:.2f} "
    for i in range(1, n + 1):
        x, y = pts[i % n]
        d += f"A{rr:.2f} {rr:.2f} 0 0 1 {x:.2f} {y:.2f} "
    return d + "Z"


def polygon(cx: float, cy: float, r: float, n: int, rot: float = 0) -> str:
    pts = [(cx + r * math.sin(rot + 2 * math.pi * i / n), cy - r * math.cos(rot + 2 * math.pi * i / n))
           for i in range(n)]
    return "M" + " L".join(f"{x:.2f} {y:.2f}" for x, y in pts) + " Z"


def star(cx: float, cy: float, r1: float, r2: float, n: int) -> str:
    pts = []
    for i in range(2 * n):
        r = r1 if i % 2 == 0 else r2
        a = math.pi * i / n
        pts.append((cx + r * math.sin(a), cy - r * math.cos(a)))
    return "M" + " L".join(f"{x:.2f} {y:.2f}" for x, y in pts) + " Z"


def dots(cx: float, cy: float, r: float, n: int, dr: float, fill: str) -> str:
    return "".join(f'<circle cx="{cx + r * math.sin(2 * math.pi * i / n):.2f}" '
                   f'cy="{cy - r * math.cos(2 * math.pi * i / n):.2f}" r="{dr}" fill="{fill}"/>' for i in range(n))


def svg_doc(w: float, h: float, body: str, pw: int | None = None, ph: int | None = None) -> str:
    pw, ph = pw or w, ph or h
    return (f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {w} {h}" width="{pw}" height="{ph}">'
            f"{body}</svg>")


def svg_png(svg: str, w: int, h: int | None = None) -> Image.Image:
    data = cairosvg.svg2png(bytestring=svg.encode(), output_width=w, output_height=h or w)
    return Image.open(io.BytesIO(data)).convert("RGBA")


def write(path: Path, data: str | bytes) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    if isinstance(data, str):
        path.write_text(data)
    else:
        path.write_bytes(data)


# ---------------------------------------------------------------- icon (108 x 108 dp canvas)
# Safe zone: circle r = 33 around (54, 54). Plate r 24, cutlery inside x 23..86, y 37..71.
BG_SVG = svg_doc(108, 108, f"""
  <rect width="108" height="108" fill="{NAVY}"/>
  <circle cx="54" cy="54" r="46" fill="#202A4B"/>
  <circle cx="54" cy="54" r="38" fill="#232E51"/>""")


def fork(x: float) -> str:
    tines = "".join(f'<rect x="{x - 3 + i * 2:.1f}" y="37" width="1" height="8" rx="0.5" fill="{SILVER}"/>' for i in range(4))
    return (tines + f'<path d="M{x - 3} 44.2 L{x + 3} 44.2 L{x + 3} 46 C{x + 3} 48.5 {x + 1.1} 49.4 {x + 1.1} 51 '
            f'L{x + 1.1} 70 Q{x + 1.1} 71.2 {x} 71.2 Q{x - 1.1} 71.2 {x - 1.1} 70 L{x - 1.1} 51 '
            f'C{x - 1.1} 49.4 {x - 3} 48.5 {x - 3} 46 Z" fill="{SILVER}"/>')


def knife(x: float) -> str:
    return (f'<path d="M{x - 1.2} 37.2 C{x + 2.2} 38 {x + 2.6} 45 {x + 2.2} 53 L{x - 1.2} 53 Z" fill="{SILVER}"/>'
            f'<path d="M{x - 1.2} 52.4 L{x + 1.3} 52.4 L{x + 1.3} 70 Q{x + 1.3} 71.2 {x} 71.2 '
            f'Q{x - 1.2} 71.2 {x - 1.2} 70 Z" fill="{SILVER}"/>')


def plate(cx: float, cy: float, r: float, initials: str, shadow: bool = True) -> str:
    k = r / 24
    out = ""
    if shadow:
        out += f'<circle cx="{cx + 0.6 * k}" cy="{cy + 1.2 * k}" r="{r + 0.4 * k}" fill="#0B0F1F" opacity="0.45"/>'
    out += (f'<circle cx="{cx}" cy="{cy}" r="{r}" fill="{PLATE}"/>'
            f'<circle cx="{cx}" cy="{cy}" r="{22.3 * k}" fill="none" stroke="{NAVY}" stroke-width="{0.45 * k}" opacity="0.55"/>'
            + dots(cx, cy, 20.4 * k, 40, 0.42 * k, HAIR)
            + f'<circle cx="{cx}" cy="{cy}" r="{17.2 * k}" fill="{WELL}" stroke="{NAVY}" stroke-width="{0.4 * k}" stroke-opacity="0.45"/>'
            + monogram(initials, cx, cy, 20 * k, 12.5 * k, NAVY))
    return out


def icon_seal(cx: float, cy: float, r: float) -> str:
    return (f'<path d="{rosette(cx, cy, r, 14)}" fill="{GOLD}"/>'
            f'<circle cx="{cx}" cy="{cy}" r="{r * 0.68}" fill="none" stroke="{LINEN}" stroke-width="{r * 0.07}"/>'
            f'<path d="{star(cx, cy, r * 0.38, r * 0.16, 5)}" fill="{LINEN}"/>')


FG_BODY = fork(25.5) + knife(82.5) + plate(54, 54, 24, "HF") + icon_seal(70, 70, 7.6)
FG_SVG = svg_doc(108, 108, FG_BODY)
ICON_SVG = BG_SVG.replace("</svg>", FG_BODY + "</svg>")
MONO_SVG = svg_doc(108, 108, f'<g fill="#000">{fork(25.5)}{knife(82.5)}</g>'
                   f'<circle cx="54" cy="54" r="24" fill="#000"/><circle cx="70" cy="70" r="8.6" fill="#000"/>')

ADAPTIVE_XML = """<?xml version="1.0" encoding="utf-8"?>
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="@mipmap/ic_launcher_background"/>
    <foreground android:drawable="@mipmap/ic_launcher_foreground"/>
    <monochrome android:drawable="@mipmap/ic_launcher_monochrome"/>
</adaptive-icon>
"""
DENSITIES = {"mdpi": 1, "hdpi": 1.5, "xhdpi": 2, "xxhdpi": 3, "xxxhdpi": 4}


def icons() -> None:
    write(ART / "assets/icon/icon.svg", ICON_SVG)
    write(ART / "assets/icon/icon-foreground.svg", FG_SVG)
    write(ART / "assets/icon/icon-background.svg", BG_SVG)
    write(ART / "assets/icon/icon-monochrome.svg", MONO_SVG)
    res = ART / "android/app/src/main/res"
    write(res / "mipmap-anydpi-v26/ic_launcher.xml", ADAPTIVE_XML)
    for name, k in DENSITIES.items():
        d = res / f"mipmap-{name}"
        d.mkdir(parents=True, exist_ok=True)
        s = int(108 * k)
        svg_png(FG_SVG, s).save(d / "ic_launcher_foreground.png")
        svg_png(MONO_SVG, s).save(d / "ic_launcher_monochrome.png")
        svg_png(BG_SVG, s).convert("RGB").save(d / "ic_launcher_background.png")
        full = svg_png(ICON_SVG, s * 4).convert("RGB")
        c = full.crop((18 * k * 4, 18 * k * 4, 90 * k * 4, 90 * k * 4))
        c.resize((int(48 * k), int(48 * k)), Image.LANCZOS).save(d / "ic_launcher.png")
    STORE.mkdir(parents=True, exist_ok=True)
    svg_png(ICON_SVG, 512).convert("RGB").save(STORE / "icon-512.png")


# ---------------------------------------------------------------- monogram crests (200 x 200)
def S(w: float = 2.0, col: str = NAVY) -> str:
    return f'fill="none" stroke="{col}" stroke-width="{w}" stroke-linejoin="round" stroke-linecap="round"'


def quatrefoil(r: float, off: float) -> str:
    dd = off * math.sqrt(2)
    h = math.sqrt(r * r - (dd / 2) ** 2)
    p = off / 2 + h / math.sqrt(2)
    a, b = 100 + p, 100 - p
    return (f"M{a:.2f} {b:.2f} A{r} {r} 0 0 1 {a:.2f} {a:.2f} A{r} {r} 0 0 1 {b:.2f} {a:.2f} "
            f"A{r} {r} 0 0 1 {b:.2f} {b:.2f} A{r} {r} 0 0 1 {a:.2f} {b:.2f} Z")


def cartouche(x0: float, y0: float, x1: float, y1: float, c: float) -> str:
    return (f"M{x0 + c} {y0} L{x1 - c} {y0} A{c} {c} 0 0 0 {x1} {y0 + c} L{x1} {y1 - c} "
            f"A{c} {c} 0 0 0 {x1 - c} {y1} L{x0 + c} {y1} A{c} {c} 0 0 0 {x0} {y1 - c} "
            f"L{x0} {y0 + c} A{c} {c} 0 0 0 {x0 + c} {y0} Z")


def wreath() -> str:
    """Two open sprigs of plain ellipse leaves on a circle, open at the top (no heraldic elements)."""
    out = (f'<path {S(1.3)} d="M93 181.7 A82 82 0 0 1 29 59"/>'
           f'<path {S(1.3)} d="M107 181.7 A82 82 0 0 0 171 59"/>')
    for i in range(9):
        for side in (1, -1):
            a = math.radians(190 + i * 14.5) if side > 0 else math.radians(170 - i * 14.5)
            x, y = 100 + 82 * math.sin(a), 100 - 82 * math.cos(a)
            t = math.degrees(a) + (180 if side < 0 else 0)
            lean = 32 if i % 2 == 0 else -32
            out += (f'<ellipse cx="{x:.2f}" cy="{y:.2f}" rx="8.5" ry="2.3" fill="{NAVY}" '
                    f'transform="rotate({t + lean * side:.1f} {x:.2f} {y:.2f}) translate(7 0)"/>')
    return out


CRESTS: dict[str, dict] = {
    "ring": {"body": f'<circle cx="100" cy="100" r="88" {S(2.2)}/><circle cx="100" cy="100" r="82" {S(0.8)}/>'
                     + dots(100, 100, 75.5, 60, 1.1, NAVY),
             "slot": [100, 100, 104, 56]},
    "lozenge": {"body": f'<path d="{polygon(100, 100, 92, 4)}" {S(2.2)}/><path d="{polygon(100, 100, 84, 4)}" {S(0.8)}/>'
                        + "".join(f'<circle cx="{x}" cy="{y}" r="2.2" fill="{NAVY}"/>' for x, y in
                                  ((100, 22), (178, 100), (100, 178), (22, 100))),
                "slot": [100, 100, 84, 44]},
    "octagon": {"body": f'<path d="{polygon(100, 100, 90, 8, math.pi / 8)}" {S(2.2)}/>'
                        f'<path d="{polygon(100, 100, 82, 8, math.pi / 8)}" {S(0.8)}/>'
                        f'<path d="{polygon(100, 100, 66, 8, math.pi / 8)}" {S(0.6)} stroke-dasharray="1 3"/>',
                "slot": [100, 100, 100, 54]},
    "wreath": {"body": wreath() + f'<path d="{polygon(100, 22, 4, 4)}" fill="{NAVY}"/>',
               "slot": [100, 104, 96, 52]},
    "cartouche": {"body": f'<path d="{cartouche(14, 44, 186, 156, 18)}" {S(2.2)}/>'
                          f'<path d="{cartouche(22, 52, 178, 148, 13)}" {S(0.8)}/>'
                          f'<path d="M8 100 L14 100 M186 100 L192 100" {S(2.2)}/>',
                  "slot": [100, 100, 128, 58]},
    "quatrefoil": {"body": f'<path d="{quatrefoil(52, 42)}" {S(2.2)}/><path d="{quatrefoil(45, 42)}" {S(0.8)}/>',
                   "slot": [100, 100, 92, 50]},
    "hexagon": {"body": f'<path d="{polygon(100, 100, 92, 6, math.pi / 6)}" {S(2.2)}/>'
                        f'<path d="{polygon(100, 100, 84, 6, math.pi / 6)}" {S(0.8)}/>'
                        + "".join(f'<path d="{polygon(x, y, 4, 3, r)}" fill="{NAVY}"/>' for x, y, r in
                                  ((100, 26, math.pi), (100, 174, 0))),
                "slot": [100, 100, 104, 54]},
    "sunburst": {"body": f'<circle cx="100" cy="100" r="64" {S(1.6)}/>'
                         + "".join(f'<line x1="{100 + 70 * math.sin(a):.2f}" y1="{100 - 70 * math.cos(a):.2f}" '
                                   f'x2="{100 + (90 if i % 2 == 0 else 80) * math.sin(a):.2f}" '
                                   f'y2="{100 - (90 if i % 2 == 0 else 80) * math.cos(a):.2f}" {S(1.2)}/>'
                                   for i, a in ((i, 2 * math.pi * i / 48) for i in range(48))),
                 "slot": [100, 100, 92, 50]},
    "scallop": {"body": f'<path d="{rosette(100, 100, 84, 22)}" {S(1.8)}/><circle cx="100" cy="100" r="70" {S(0.8)}/>',
                "slot": [100, 100, 96, 52]},
    "rule": {"body": f'<path d="M16 58 L184 58 M16 142 L184 142" {S(1.6)}/><path d="M40 52 L160 52 M40 148 L160 148" {S(0.7)}/>'
                     f'<path d="{polygon(100, 58, 5, 4)}" fill="{NAVY}" stroke="{LINEN}" stroke-width="2"/>'
                     f'<path d="{polygon(100, 142, 5, 4)}" fill="{NAVY}" stroke="{LINEN}" stroke-width="2"/>',
             "slot": [100, 100, 150, 62]},
}


def crests() -> None:
    out = ART / "assets/crests"
    meta = {"viewBox": [200, 200], "ink": NAVY, "font": "Cormorant Garamond SemiBold",
            "rule": "1-2 initials equal size; 3 initials with the middle letter 1.0 and outer letters 0.72; "
                    "letter gap 0.06 em; fit cap height to slot height and total width to slot width",
            "styles": {}}
    previews = []
    for i, (name, c) in enumerate(CRESTS.items()):
        write(out / f"{name}.svg", svg_doc(200, 200, c["body"]))
        cx, cy, w, h = c["slot"]
        meta["styles"][name] = {"file": f"assets/crests/{name}.svg", "slot": {"cx": cx, "cy": cy, "w": w, "h": h}}
        sample = ["EV", "PNA", "M", "JLR", "AK", "SHB", "TO", "CDW", "R", "LMG"][i]
        previews.append(c["body"] + monogram(sample, cx, cy, w, h, NAVY))
    write(out / "crests.json", json.dumps(meta, indent=2))
    # contact sheet (design reference)
    cells = "".join(f'<g transform="translate({20 + (i % 5) * 220} {20 + (i // 5) * 250})">'
                    f'<rect width="200" height="200" fill="{PLATE}"/>{b}'
                    f'{SANS_B.path(list(CRESTS)[i].upper(), 100, 228, 12, MUTED, "middle", 2)}</g>'
                    for i, b in enumerate(previews))
    svg_png(svg_doc(1120, 520, f'<rect width="1120" height="520" fill="{LINEN}"/>{cells}'), 1120, 520) \
        .convert("RGB").save(_mk(ART / "design/crests-sheet.png"))


# ---------------------------------------------------------------- edition seals (240 x 240)
def seal_body(kind: str) -> tuple[str, dict | None]:
    c = 120
    if kind == "founding":
        b = (f'<path d="{rosette(c, c, 112, 32, 1.12)}" fill="{GOLD}"/>'
             f'<circle cx="{c}" cy="{c}" r="101" fill="none" stroke="{LINEN}" stroke-width="1.6"/>'
             f'<circle cx="{c}" cy="{c}" r="70" fill="none" stroke="{LINEN}" stroke-width="1"/>'
             + dots(c, c, 66, 48, 0.9, LINEN)
             + SANS_B.arc("FOUNDING TABLE", c, c, 79, 14, LINEN, track=3.2)
             + f'<path d="{star(c - 82, c + 8, 4, 1.6, 4)}" fill="{LINEN}"/><path d="{star(c + 82, c + 8, 4, 1.6, 4)}" fill="{LINEN}"/>'
             + ITALIC.arc("of 300", c, c, 92, 17, LINEN, bottom=True, track=1)
             + SANS_B.path("NO.", c, c - 24, 10, LINEN, "middle", 2.5))
        return b, {"text": "{nnn}", "cx": c, "baseline": c + 18, "size": 46,
                   "font": "Cormorant Garamond SemiBold", "colour": LINEN}
    if kind == "guest":
        b = (f'<path d="{rosette(c, c, 112, 32, 1.12)}" fill="{PLATE}" stroke="{GOLD}" stroke-width="3"/>'
             f'<circle cx="{c}" cy="{c}" r="101" fill="none" stroke="{GOLD}" stroke-width="1.2"/>'
             f'<circle cx="{c}" cy="{c}" r="70" fill="none" stroke="{GOLD}" stroke-width="1"/>'
             + SANS_B.arc("FOUNDING TABLE", c, c, 79, 14, GOLD_DEEP, track=3.2)
             + f'<path d="{star(c - 82, c + 8, 4, 1.6, 4)}" fill="{GOLD}"/><path d="{star(c + 82, c + 8, 4, 1.6, 4)}" fill="{GOLD}"/>'
             + ITALIC.path("Guest of", c, c - 20, 20, NAVY, "middle"))
        return b, {"text": "No. {nnn}", "cx": c, "baseline": c + 22, "size": 34,
                   "font": "Cormorant Garamond SemiBold", "colour": NAVY}
    b = (f'<circle cx="{c}" cy="{c}" r="110" fill="{PLATE}" stroke="{NAVY}" stroke-width="2.4"/>'
         f'<circle cx="{c}" cy="{c}" r="102" fill="none" stroke="{NAVY}" stroke-width="0.8"/>'
         f'<circle cx="{c}" cy="{c}" r="68" fill="none" stroke="{NAVY}" stroke-width="0.8" stroke-dasharray="2 3"/>'
         + SANS_B.arc("FOUNDING TABLE", c, c, 79, 14, NAVY, track=3.2)
         + SANS_B.arc("REVIEW COPY", c, c, 94, 14, NAVY, bottom=True, track=3.2)
         + f'<path d="{star(c - 84, c + 2, 4, 1.6, 4)}" fill="{NAVY}"/><path d="{star(c + 84, c + 2, 4, 1.6, 4)}" fill="{NAVY}"/>'
         + f'<path d="{star(c, c, 30, 9, 8)}" fill="none" stroke="{NAVY}" stroke-width="1.2"/>'
         + f'<circle cx="{c}" cy="{c}" r="5" fill="{NAVY}"/>')
    return b, None


def seal_svg(kind: str, number: int | None = None) -> str:
    body, slot = seal_body(kind)
    if slot and number is not None:
        txt = slot["text"].replace("{nnn}", f"{number:03d}")
        body += SERIF.path(txt, slot["cx"], slot["baseline"], slot["size"], slot["colour"], "middle")
    return svg_doc(240, 240, body)


def seals() -> None:
    out = ART / "assets/seals"
    meta = {"viewBox": [240, 240], "kinds": {}}
    for k in ("founding", "guest", "review"):
        _, slot = seal_body(k)
        write(out / f"{k}.svg", seal_svg(k))
        meta["kinds"][k] = {"file": f"assets/seals/{k}.svg", "numberSlot": slot,
                            "a11yLabel": {"founding": "Founding Table, No. {n} of 300",
                                          "guest": "Guest of No. {n}, Founding Table",
                                          "review": "Founding Table, Review copy"}[k]}
    write(out / "seals.json", json.dumps(meta, indent=2))
    sheet = "".join(f'<g transform="translate({20 + i * 260} 20)">{seal_svg(k, 47)[seal_svg(k, 47).index(">") + 1:-6]}</g>'
                    for i, k in enumerate(("founding", "guest", "review")))
    svg_png(svg_doc(800, 280, f'<rect width="800" height="280" fill="{LINEN}"/>{sheet}'), 1600, 560) \
        .convert("RGB").save(_mk(ART / "design/seals-sheet.png"))


# ---------------------------------------------------------------- card layouts (mm units)
SAMPLE_MENU = [("Starter", ["Chilled cucumber and yoghurt soup", "Warm flatbread, za'atar butter"]),
               ("Main", ["Slow-roasted lamb shoulder", "Herbed freekeh, charred lemon"]),
               ("Sides", ["Green beans with toasted almonds"]),
               ("Dessert", ["Pear and cardamom tart"]),
               ("Coffee & tea", ["Mint tea, dark chocolate thins"])]
OCCASION, DATE, HOST = "An Autumn Supper", "Saturday, 14 November 2026", "EV"


def inner(svg: str) -> str:
    return svg[svg.index(">") + 1:-6]


def crest_at(style: str, x: float, y: float, size: float, initials: str = HOST) -> str:
    c = CRESTS[style]
    cx, cy, w, h = c["slot"]
    k = size / 200
    return (f'<g transform="translate({x - size / 2:.2f} {y - size / 2:.2f}) scale({k:.4f})">'
            f'{c["body"]}{monogram(initials, cx, cy, w, h, NAVY)}</g>')


def seal_at(kind: str, x: float, y: float, size: float, n: int = 47) -> str:
    k = size / 240
    return (f'<g transform="translate({x - size / 2:.2f} {y - size / 2:.2f}) scale({k:.4f})">'
            f'{inner(seal_svg(kind, n))}</g>')


def double_rule(x: float, y: float, w: float, h: float, col: str = NAVY) -> str:
    return (f'<rect x="{x}" y="{y}" width="{w}" height="{h}" {S(0.45, col)}/>'
            f'<rect x="{x + 1.3}" y="{y + 1.3}" width="{w - 2.6}" height="{h - 2.6}" {S(0.18, col)}/>')


def bead_border(x: float, y: float, w: float, h: float, step: float, r: float, col: str) -> str:
    out = []
    for i in range(int(w / step) + 1):
        out.append(f'<circle cx="{x + i * w / int(w / step):.2f}" cy="{y}" r="{r}" fill="{col}"/>')
        out.append(f'<circle cx="{x + i * w / int(w / step):.2f}" cy="{y + h}" r="{r}" fill="{col}"/>')
    for i in range(1, int(h / step)):
        out.append(f'<circle cx="{x}" cy="{y + i * h / int(h / step):.2f}" r="{r}" fill="{col}"/>')
        out.append(f'<circle cx="{x + w}" cy="{y + i * h / int(h / step):.2f}" r="{r}" fill="{col}"/>')
    return "".join(out)


def diamond(x: float, y: float, r: float, col: str = NAVY) -> str:
    return f'<path d="{polygon(x, y, r, 4)}" fill="{col}"/>'


def menu_centred(founding: bool = False) -> str:
    W, H = 148, 210
    b = f'<rect width="{W}" height="{H}" fill="{PLATE}"/>'
    if founding:
        b += double_rule(9, 9, W - 18, H - 18, NAVY) + bead_border(6, 6, W - 12, H - 12, 2.4, 0.42, GOLD)
    else:
        b += double_rule(8, 8, W - 16, H - 16)
    b += crest_at("ring" if not founding else "scallop", W / 2, 34, 28)
    b += ITALIC.path(OCCASION, W / 2, 59, 9, NAVY, "middle")
    b += SANS.path(DATE.upper(), W / 2, 66, 2.6, MUTED, "middle", 0.55)
    y = 80
    for i, (course, dishes) in enumerate(SAMPLE_MENU):
        b += SANS_B.path(course.upper(), W / 2, y, 2.5, MUTED, "middle", 0.8)
        y += 6.4
        for d in dishes:
            b += SERIF_M.path(d, W / 2, y, 5.4, NAVY, "middle")
            y += 6.2
        if i < len(SAMPLE_MENU) - 1:
            b += diamond(W / 2, y - 1.2, 0.9)
            y += 5.2
    if founding:
        b += seal_at("founding", W / 2, H - 27, 22)
    else:
        b += f'<path d="M{W / 2 - 12} {H - 22} L{W / 2 + 12} {H - 22}" {S(0.25)}/>'
    return svg_doc(W, H, b)


def menu_margin() -> str:
    W, H = 148, 210
    b = f'<rect width="{W}" height="{H}" fill="{PLATE}"/>'
    b += crest_at("lozenge", 26, 30, 22)
    b += ITALIC.path(OCCASION, 42, 29, 9, NAVY)
    b += SANS.path(DATE.upper(), 42, 36, 2.6, MUTED, track=0.55)
    b += f'<path d="M14 48 L134 48" {S(0.45)}/><path d="M14 196 L134 196" {S(0.45)}/>'
    b += f'<path d="M40 56 L40 188" {S(0.2)}/>'
    y = 64
    for course, dishes in SAMPLE_MENU:
        b += SANS_B.path(course.upper(), 36, y, 2.4, MUTED, "end", 0.6)
        for d in dishes:
            b += SERIF_M.path(d, 45, y + 0.4, 5.6, NAVY)
            y += 7.2
        y += 8
    return svg_doc(W, H, b)


def place_centred() -> str:
    W, H = 90, 55
    b = (f'<rect width="{W}" height="{H}" fill="{PLATE}"/><rect x="4" y="4" width="{W - 8}" height="{H - 8}" {S(0.25)}/>'
         + crest_at("octagon", W / 2, 15.5, 13) + SERIF.path("Priya", W / 2, 36, 11, NAVY, "middle")
         + f'<path d="M{W / 2 - 10} 41 L{W / 2 + 10} 41" {S(0.25)}/>')
    return svg_doc(W, H, b)


def corner_brackets(W: float, H: float, m: float, L: float, w: float, col: str = NAVY) -> str:
    return "".join(f'<path d="M{x0} {y0 + sy * L} L{x0} {y0} L{x0 + sx * L} {y0}" {S(w, col)}/>'
                   for x0, y0, sx, sy in ((m, m, 1, 1), (W - m, m, -1, 1), (m, H - m, 1, -1), (W - m, H - m, -1, -1)))


def place_corner() -> str:
    W, H = 90, 55
    b = (f'<rect width="{W}" height="{H}" fill="{PLATE}"/>' + corner_brackets(W, H, 5, 7, 0.35)
         + crest_at("cartouche", W - 21, 16, 18) + ITALIC.path("Daniel", 11, 40, 13, NAVY)
         + SANS.path("14 NOVEMBER", 11, 46.5, 2.2, MUTED, track=0.5))
    return svg_doc(W, H, b)


def thanks_note() -> str:
    W, H = 148, 105
    b = (f'<rect width="{W}" height="{H}" fill="{PLATE}"/>' + crest_at("quatrefoil", 26, 26, 22)
         + ITALIC.path("Thank you", 44, 30, 15, NAVY)
         + SANS.path("FOR JOINING US · 14 NOVEMBER 2026", 45, 37, 2.6, MUTED, track=0.5)
         + f'<path d="M14 48 L134 48" {S(0.25)}/>')
    for i, line in enumerate(["It was a joy to have you at the table.",
                              "We still talk about the pear and cardamom tart",
                              "and the long conversation over mint tea."]):
        b += SERIF_M.path(line, 14, 60 + i * 8, 5.6, NAVY)
    b += ITALIC.path("with love, Elena", W - 14, 92, 7, NAVY, "end")
    return svg_doc(W, H, b)


def thanks_fold() -> str:
    W, H = 105, 148
    b = (f'<rect width="{W}" height="{H}" fill="{PLATE}"/>' + crest_at("sunburst", W / 2, 58, 44)
         + ITALIC.path("With thanks", W / 2, 98, 12, NAVY, "middle")
         + diamond(W / 2, 106, 0.9)
         + SANS.path("14 · XI · 2026", W / 2, 114, 2.6, MUTED, "middle", 0.8))
    return svg_doc(W, H, b)


def place_founding() -> str:
    W, H = 90, 55
    b = (f'<rect width="{W}" height="{H}" fill="{PLATE}"/>'
         f'<rect x="4" y="4" width="{W - 8}" height="{H - 8}" {S(0.35, GOLD)}/>'
         f'<rect x="5.4" y="5.4" width="{W - 10.8}" height="{H - 10.8}" {S(0.15, NAVY)}/>'
         + "".join(diamond(x, y, 1.3, GOLD) for x, y in ((4, 4), (W - 4, 4), (4, H - 4), (W - 4, H - 4)))
         + seal_at("founding", 21, H / 2, 20) + f'<path d="M36 16 L36 39" {S(0.2)}/>'
         + SERIF.path("Asha", 41, 31, 12, NAVY) + crest_at("hexagon", W - 13, 13, 11))
    return svg_doc(W, H, b)


LAYOUTS = {
    "menu-salon": ("menu", False, (148, 210), menu_centred, "Centred: double hairline border, ring crest top, italic "
                   "occasion, tracked date, course labels in small sans caps, dishes centred serif, diamond separators."),
    "menu-margin": ("menu", False, (148, 210), menu_margin, "Left aligned: lozenge crest with occasion beside it, full-width "
                    "rules top and bottom, course labels right-aligned in a 36 mm margin column, hairline gutter."),
    "place-tent": ("place", False, (90, 55), place_centred, "Tent face: single hairline frame, small octagon crest above "
                   "a centred serif name and a short rule."),
    "place-corner": ("place", False, (90, 55), place_corner, "Tent face: corner brackets, cartouche crest top right, italic "
                     "name low left with a tracked date."),
    "thanks-note": ("thanks", False, (148, 105), thanks_note, "A6 landscape note: quatrefoil crest top left, italic "
                    "'Thank you', tracked dinner line, rule, host's message, italic sign-off right."),
    "thanks-fold": ("thanks", False, (105, 148), thanks_fold, "Folded card front: large sunburst crest centred, italic "
                    "'With thanks', diamond, tracked roman-numeral date."),
    "founding-menu": ("menu", True, (148, 210), lambda: menu_centred(True), "Founding only: gold bead border outside a "
                      "navy double hairline, scallop crest, Founding seal at the foot (Guest seal for Guest owners)."),
    "founding-place": ("place", True, (90, 55), place_founding, "Founding only: gold frame with diamond corners, seal "
                       "left, hairline divider, serif name, small rule crest."),
}


def cards() -> None:
    meta = {"units": "mm", "paper": {"A4": [210, 297], "Letter": [215.9, 279.4], "A5": [148, 210]},
            "fonts": {"serif": "Cormorant Garamond (Medium 500, SemiBold 600, Medium Italic)",
                      "sans": "Inter (Regular 400, SemiBold 600)"},
            "colours": {"paper": PLATE, "ink": NAVY, "muted": MUTED, "gold": GOLD},
            "notes": "Place cards print as tent folds: the face is drawn twice, the top copy rotated 180 deg, with "
                     "a dashed fold line between. Founding-only layouts need a verified Founding or Guest code; "
                     "they swap in the matching seal. Gold appears only on the seal and Founding-only layouts.",
            "layouts": {}}
    previews = []
    for name, (kind, founding, size, fn, desc) in LAYOUTS.items():
        svg = fn()
        meta["layouts"][name] = {"type": kind, "foundingOnly": founding, "face": list(size), "description": desc,
                                 "reference": f"art/design/cards/{name}.png"}
        svg_png(svg, size[0] * 8, size[1] * 8).convert("RGB").save(_mk(ART / f"design/cards/{name}.png"))
        previews.append((name, size, svg))
    # ornaments the builder can draw as SVG
    orn = ART / "assets/cards/ornaments"
    write(orn / "diamond.svg", svg_doc(10, 10, diamond(5, 5, 4)))
    write(orn / "corner-bracket.svg", svg_doc(20, 20, f'<path d="M2 18 L2 2 L18 2" {S(1.2)}/>'))
    write(orn / "bead.svg", svg_doc(10, 10, f'<circle cx="5" cy="5" r="4" fill="{GOLD}"/>'))
    write(orn / "corner-diamond-gold.svg", svg_doc(10, 10, diamond(5, 5, 4, GOLD)))
    write(ART / "assets/cards/layouts.json", json.dumps(meta, indent=2))
    # overview sheet
    x, body = 10, ""
    for name, (w, h), svg in previews:
        k = 0.95 if h > 100 else 1.0
        body += (f'<g transform="translate({x} {230 - h * k}) scale({k})"><rect x="1" y="1.5" width="{w}" height="{h}" '
                 f'fill="#000" opacity="0.12"/>{inner(svg)}</g>'
                 + SANS_B.path(name.upper(), x + w * k / 2, 240, 3, MUTED, "middle", 0.4))
        x += w * k + 10
    svg_png(svg_doc(x, 250, f'<rect width="{x}" height="250" fill="{LINEN}"/>{body}'), int(x * 3), 750) \
        .convert("RGB").save(_mk(ART / "design/cards-sheet.png"))


def _mk(p: Path) -> Path:
    p.parent.mkdir(parents=True, exist_ok=True)
    return p


# ---------------------------------------------------------------- UI glyphs (24 x 24, stroke 1.5)
G = 'fill="none" stroke="#000" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"'
GLYPHS = {
    "dinner": f'<circle {G} cx="12" cy="12" r="6.5"/><circle {G} cx="12" cy="12" r="3.8"/>'
              f'<path {G} d="M2.5 5 L2.5 9 M4 5 L4 19 M5.5 5 L5.5 9 M2.5 9 C2.5 10 5.5 10 5.5 9"/>'
              f'<path {G} d="M20.5 5 C22 7 22 11 20.5 12 L20.5 19"/>',
    "guests": f'<path {G} d="M3 18 L8 9 L13 18 Z"/><path {G} d="M11 18 L16 9 L21 18"/>'
              f'<path {G} d="M6 15 L10 15 M15 15 L18.5 15"/>',
    "table": f'<circle {G} cx="12" cy="12" r="5"/>'
             + "".join(f'<circle {G} cx="{12 + 8.5 * math.sin(a):.2f}" cy="{12 - 8.5 * math.cos(a):.2f}" r="1.6"/>'
                       for a in (2 * math.pi * i / 6 for i in range(6))),
    "cards": f'<rect {G} x="7" y="3.5" width="12" height="16" rx="1"/><path {G} d="M5 6.5 L5 20.5 L15 20.5"/>'
             f'<path {G} d="M10 8 L16 8 M10 11 L16 11 M10 14 L14 14"/>',
    "note": f'<path {G} d="M5 3.5 L15 3.5 L19 7.5 L19 20.5 L5 20.5 Z"/><path {G} d="M15 3.5 L15 7.5 L19 7.5"/>'
            f'<path {G} d="M9 11 L15 11 M9 14.5 L15 14.5 M9 18 L12 18"/>',
    "seal": f'<path {G} d="{rosette(12, 11, 7.5, 12, 1.1)}"/><circle {G} cx="12" cy="11" r="3.6"/>'
            f'<path {G} d="M8.5 17 L7 22 L9.5 21 L11 22.5 M15.5 17 L17 22 L14.5 21 L13 22.5"/>',
    "crest": f'<path {G} d="{polygon(12, 12, 9.5, 8, math.pi / 8)}"/><path {G} d="M9 8.5 L9 15.5 M15 8.5 L15 15.5 M9 12 L15 12"/>',
}


def glyphs() -> None:
    out = ART / "assets/glyphs"
    for name, body in GLYPHS.items():
        svg = svg_doc(24, 24, body)
        write(out / f"{name}.svg", svg)
        for sub, k in (("", 1), ("2.0x/", 2), ("3.0x/", 3)):
            svg_png(svg, 24 * k).save(_mk(out / f"{sub}{name}.png"))


# ---------------------------------------------------------------- sample table (fictional)
SAMPLE = {
    "note": "Fictional sample data for 'Try a sample table'. No real people, no alcohol.",
    "host": {"initials": "EV", "crest": "ring"},
    "guests": [
        {"id": "g1", "name": "Priya N.", "likes": "citrus desserts, long walks after dinner", "avoids": ["mushrooms"]},
        {"id": "g2", "name": "Daniel O.", "likes": "anything slow-roasted", "avoids": ["coriander"]},
        {"id": "g3", "name": "Asha R.", "likes": "spicy starters", "avoids": []},
        {"id": "g4", "name": "Tom A.", "likes": "bread in every form", "avoids": ["prefers tea after dinner"]},
        {"id": "g5", "name": "Mei L.", "likes": "green vegetables", "avoids": ["olives"]},
        {"id": "g6", "name": "Lucas B.", "likes": "cheese course", "avoids": []},
    ],
    "dinners": [
        {"id": "d1", "date": "2026-10-12", "occasion": "Harvest lunch", "guests": ["g1", "g2", "g3", "g4"],
         "menu": {"Starter": ["Roast squash soup"], "Main": ["Lemon and thyme chicken", "Crushed new potatoes"],
                  "Dessert": ["Pear and cardamom tart"], "Coffee & tea": ["Mint tea"]}},
        {"id": "d2", "date": "2026-11-14", "occasion": "An Autumn Supper", "guests": ["g2", "g4", "g5", "g6"],
         "menu": {"Starter": ["Chilled cucumber and yoghurt soup", "Warm flatbread, za'atar butter"],
                  "Main": ["Slow-roasted lamb shoulder", "Herbed freekeh, charred lemon"],
                  "Sides": ["Green beans with toasted almonds"], "Dessert": ["Pear and cardamom tart"],
                  "Coffee & tea": ["Mint tea, dark chocolate thins"]}},
        {"id": "d3", "date": "2027-01-03", "occasion": "New Year supper", "guests": ["g1", "g3", "g5", "g6"],
         "menu": {"Starter": ["Mushroom and chestnut tartlets"], "Main": ["Saffron fish stew"],
                  "Sides": ["Fennel and orange salad"], "Dessert": ["Pear and cardamom tart"]}},
    ],
    "guardExamples": [
        "Pear and cardamom tart: From your notes: Priya had this on 12 Oct 2026",
        "Mushroom and chestnut tartlets: Your note says: avoids mushrooms",
    ],
}


# ---------------------------------------------------------------- store graphics
def feature_graphic() -> None:
    W, H = 1024, 500
    b = f'<rect width="{W}" height="{H}" fill="{LINEN}"/>'
    # tablecloth weave: faint navy hairlines
    b += "".join(f'<line x1="0" y1="{y}" x2="{W}" y2="{y}" stroke="{NAVY}" stroke-width="0.6" opacity="0.05"/>'
                 for y in range(6, H, 12))
    # place setting, scaled from the icon geometry (k = 7.2), centred at (250, 250)
    k, ox, oy = 7.2, 250 - 54 * 7.2, 250 - 54 * 7.2
    b += (f'<g transform="translate({ox} {oy}) scale({k})">'
          f'<g opacity="0.92">{fork(25.5).replace(SILVER, "#C4BDAE")}{knife(82.5).replace(SILVER, "#C4BDAE")}</g>'
          f'<circle cx="54.5" cy="55.4" r="24.6" fill="{NAVY}" opacity="0.08"/>'
          f'{plate(54, 54, 24, "EV", shadow=False)}</g>')
    # a tent place card resting above the plate
    card = inner(place_centred())
    b += (f'<g transform="translate(330 46) rotate(8) scale(2.1)">'
          f'<rect x="0.8" y="1.6" width="90" height="55" fill="{NAVY}" opacity="0.14"/>{card}</g>')
    b += SERIF.path("Host Folio", 540, 232, 86, NAVY)
    b += f'<path d="M544 262 L700 262" {S(1.2, GOLD)}/>'
    b += ITALIC.path("Remember who had what", 542, 312, 36, NAVY)
    b += ITALIC.path("at your table.", 542, 352, 36, NAVY)
    b += SANS.path("GUESTS · DISHES · SEATING · MONOGRAM CARDS", 544, 406, 14, MUTED, track=2.2)
    svg_png(svg_doc(W, H, b), W, H).convert("RGB").save(_mk(STORE / "feature-graphic.png"))


def screenshot_direction() -> None:
    W, H = 1080, 1920
    b = (f'<rect width="{W}" height="{H}" fill="{LINEN}"/>'
         + ITALIC.path("Before you serve it again,", W / 2, 170, 64, NAVY, "middle")
         + ITALIC.path("Host Folio remembers.", W / 2, 245, 64, NAVY, "middle")
         + f'<path d="M{W / 2 - 60} 290 L{W / 2 + 60} 290" {S(2, GOLD)}/>'
         + f'<rect x="150" y="360" width="780" height="1480" rx="56" fill="{NAVY}"/>'
         + f'<rect x="174" y="384" width="732" height="1432" rx="36" fill="{PLATE}"/>'
         + SANS_B.path("REAL APP SCREEN HERE", W / 2, 1060, 30, HAIR, "middle", 6)
         + SANS.path("Dinner screen with the sample table: inline guard note on the tart", W / 2, 1110, 24, MUTED, "middle"))
    svg_png(svg_doc(W, H, b), 540, 960).convert("RGB").save(_mk(ART / "design/screenshot-direction.png"))


# ---------------------------------------------------------------- theme tokens (Dart)
DART = f"""// Host Folio design tokens. Generated by art/tools/make_art.py (asset-art, 2026-12-06). Do not edit by hand.
import 'package:flutter/painting.dart';

/// Linen (light) and Candlelight (dark) palettes. Gold is reserved for edition seals and
/// Founding-only card ornament; never use it for text smaller than 18 sp (use [goldDeep] on linen).
abstract final class HfColors {{
  // Linen theme
  static const linen = Color(0xFF{LINEN[1:]});       // background
  static const navy = Color(0xFF{NAVY[1:]});         // primary + text (13.7:1 on linen)
  static const gold = Color(0xFF{GOLD[1:]});         // seal only
  static const goldDeep = Color(0xFF{GOLD_DEEP[1:]});     // gold text on linen (5.4:1)
  static const porcelain = Color(0xFF{PLATE[1:]});    // cards, sheets, card paper
  static const pressed = Color(0xFF{WELL[1:]});      // pressed / selected fills
  static const muted = Color(0xFF{MUTED[1:]});        // secondary text (6.0:1 on linen)
  static const hairline = Color(0xFF{HAIR[1:]});     // dividers, decorative rules (not text)
  // Candlelight theme
  static const night = Color(0xFF{NIGHT[1:]});        // background
  static const nightSurface = Color(0xFF{NIGHT_SURFACE[1:]}); // cards, sheets
  static const candleText = Color(0xFF{CANDLE_TEXT[1:]});   // text (16.0:1 on night)
  static const candleMuted = Color(0xFF{CANDLE_MUTED[1:]});  // secondary text (8.6:1 on night)
  static const candleGold = Color(0xFF{CANDLE_GOLD[1:]});   // seal ring + accents on night
}}

/// Bundled font families (register in pubspec.yaml, see ASSETS.md).
abstract final class HfFonts {{
  static const serif = 'CormorantGaramond'; // 500, 600, 500 italic: titles, names, dishes, monograms
  static const sans = 'Inter';              // 400, 600: UI text, labels, small caps
}}

/// Motion and spacing tokens from the spec (premium craft).
abstract final class HfMotion {{
  static const short = Duration(milliseconds: 200);
  static const medium = Duration(milliseconds: 260);
  static const long = Duration(milliseconds: 300);
  static const curve = Cubic(0.2, 0.0, 0.0, 1.0);
}}

abstract final class HfSpace {{
  static const xs = 4.0, s = 8.0, m = 16.0, l = 24.0, xl = 40.0;
  static const radius = 6.0; // cards and sheets: quiet corners, no pills
}}
"""


def main() -> None:
    icons()
    crests()
    seals()
    cards()
    glyphs()
    write(ART / "assets/sample/sample_table.json", json.dumps(SAMPLE, indent=2))
    write(ART / "lib/theme/hf_palette.dart", DART)
    feature_graphic()
    screenshot_direction()


if __name__ == "__main__":
    main()
