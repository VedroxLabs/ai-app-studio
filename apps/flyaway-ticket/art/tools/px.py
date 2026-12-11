"""Tiny pixel-art toolkit (original, studio asset-art, 2026-12-06). Pillow + stdlib only.

A Canvas holds palette keys per pixel. Shapes are rasterised at pixel centres, so a figure can
be posed and rotated by moving its joints and re-rasterising (no resampling, no mixels).
The 5x7 glyphs below were drawn for the studio's retro line; each app styles them its own way.
"""
from __future__ import annotations

import json
import math
from pathlib import Path

from PIL import Image


class Canvas:
    def __init__(self, w: int, h: int) -> None:
        self.w, self.h = w, h
        self.p: dict[tuple[int, int], str] = {}

    # -- primitives -------------------------------------------------------------------------
    def set(self, x: float, y: float, k: str | None) -> None:
        xi, yi = int(math.floor(x)), int(math.floor(y))
        if 0 <= xi < self.w and 0 <= yi < self.h:
            if k is None:
                self.p.pop((xi, yi), None)
            else:
                self.p[(xi, yi)] = k

    def get(self, x: int, y: int) -> str | None:
        return self.p.get((x, y))

    def rect(self, x: int, y: int, w: int, h: int, k: str | None) -> None:
        for yy in range(y, y + h):
            for xx in range(x, x + w):
                self.set(xx, yy, k)

    def hline(self, x0: int, x1: int, y: int, k: str) -> None:
        for x in range(min(x0, x1), max(x0, x1) + 1):
            self.set(x, y, k)

    def vline(self, x: int, y0: int, y1: int, k: str) -> None:
        for y in range(min(y0, y1), max(y0, y1) + 1):
            self.set(x, y, k)

    def line(self, x0: float, y0: float, x1: float, y1: float, k: str) -> None:
        """1-px Bresenham between integer-rounded endpoints."""
        x0, y0, x1, y1 = int(round(x0)), int(round(y0)), int(round(x1)), int(round(y1))
        dx, dy = abs(x1 - x0), -abs(y1 - y0)
        sx, sy = (1 if x0 < x1 else -1), (1 if y0 < y1 else -1)
        err = dx + dy
        while True:
            self.set(x0, y0, k)
            if x0 == x1 and y0 == y1:
                break
            e2 = 2 * err
            if e2 >= dy:
                err += dy
                x0 += sx
            if e2 <= dx:
                err += dx
                y0 += sy

    def capsule(self, a: tuple[float, float], b: tuple[float, float], r: float, k: str) -> None:
        """Every pixel whose centre lies within r of segment ab."""
        (ax, ay), (bx, by) = a, b
        x0, x1 = int(math.floor(min(ax, bx) - r - 1)), int(math.ceil(max(ax, bx) + r + 1))
        y0, y1 = int(math.floor(min(ay, by) - r - 1)), int(math.ceil(max(ay, by) + r + 1))
        vx, vy = bx - ax, by - ay
        ll = vx * vx + vy * vy
        for y in range(y0, y1 + 1):
            for x in range(x0, x1 + 1):
                px, py = x + 0.5, y + 0.5
                t = 0.0 if ll == 0 else max(0.0, min(1.0, ((px - ax) * vx + (py - ay) * vy) / ll))
                dx, dy = px - (ax + t * vx), py - (ay + t * vy)
                if dx * dx + dy * dy <= r * r:
                    self.set(x, y, k)

    def disc(self, cx: float, cy: float, r: float, k: str) -> None:
        self.capsule((cx, cy), (cx, cy), r, k)

    def poly(self, pts: list[tuple[float, float]], k: str) -> None:
        xs, ys = [p[0] for p in pts], [p[1] for p in pts]
        for y in range(int(math.floor(min(ys))) - 1, int(math.ceil(max(ys))) + 1):
            for x in range(int(math.floor(min(xs))) - 1, int(math.ceil(max(xs))) + 1):
                if _inside(x + 0.5, y + 0.5, pts):
                    self.set(x, y, k)

    def grid(self, x: int, y: int, rows: list[str], keymap: dict[str, str] | None = None) -> None:
        for j, row in enumerate(rows):
            for i, ch in enumerate(row):
                if ch in ". ":
                    continue
                self.set(x + i, y + j, (keymap or {}).get(ch, ch))

    def outline(self, k: str, diagonal: bool = False) -> None:
        nb = [(1, 0), (-1, 0), (0, 1), (0, -1)]
        if diagonal:
            nb += [(1, 1), (1, -1), (-1, 1), (-1, -1)]
        add = []
        for y in range(self.h):
            for x in range(self.w):
                if (x, y) in self.p:
                    continue
                if any((x + dx, y + dy) in self.p for dx, dy in nb):
                    add.append((x, y))
        for x, y in add:
            self.p[(x, y)] = k

    def recolor(self, src: str, dst: str) -> None:
        for xy, k in list(self.p.items()):
            if k == src:
                self.p[xy] = dst

    def blit(self, other: "Canvas", ox: int, oy: int) -> None:
        for (x, y), k in other.p.items():
            self.set(x + ox, y + oy, k)

    def flipped(self) -> "Canvas":
        c = Canvas(self.w, self.h)
        for (x, y), k in self.p.items():
            c.p[(self.w - 1 - x, y)] = k
        return c

    def keys(self) -> set[str]:
        return set(self.p.values())

    def image(self, pal: dict[str, str]) -> Image.Image:
        im = Image.new("RGBA", (self.w, self.h), (0, 0, 0, 0))
        for (x, y), k in self.p.items():
            im.putpixel((x, y), rgba(pal[k]))
        return im


def _inside(x: float, y: float, pts: list[tuple[float, float]]) -> bool:
    inside = False
    n = len(pts)
    for i in range(n):
        (x1, y1), (x2, y2) = pts[i], pts[(i + 1) % n]
        if (y1 > y) != (y2 > y):
            xc = x1 + (y - y1) * (x2 - x1) / (y2 - y1)
            if x < xc:
                inside = not inside
    return inside


def rgba(hexs: str, a: int = 255) -> tuple[int, int, int, int]:
    h = hexs.lstrip("#")
    return int(h[0:2], 16), int(h[2:4], 16), int(h[4:6], 16), a


def rot(x: float, y: float, deg: float) -> tuple[float, float]:
    """Rotate (x, y) so that local 'down' (0, 1) points at angle deg toward +x."""
    t = math.radians(deg)
    c, s = math.cos(t), math.sin(t)
    return x * c + y * s, -x * s + y * c


# -- sheets / atlases --------------------------------------------------------------------------
def pack(frames: list[tuple[str, Canvas]], cols: int, pal: dict[str, str]) -> tuple[Image.Image, dict]:
    """Uniform-cell sheet. frames: (name, canvas) in order; all canvases the same size."""
    cw, ch = frames[0][1].w, frames[0][1].h
    rows = math.ceil(len(frames) / cols)
    im = Image.new("RGBA", (cw * cols, ch * rows), (0, 0, 0, 0))
    rects: dict[str, list[int]] = {}
    for i, (name, c) in enumerate(frames):
        x, y = (i % cols) * cw, (i // cols) * ch
        im.alpha_composite(c.image(pal), (x, y))
        rects[name] = [x, y, c.w, c.h]
    return im, rects


def pack_free(frames: list[tuple[str, Canvas]], width: int, pal: dict[str, str], pad: int = 1) -> tuple[Image.Image, dict]:
    """Shelf packing for mixed-size frames (row by row, in order)."""
    x = y = shelf = 0
    pos = []
    for name, c in frames:
        if x + c.w > width:
            x, y, shelf = 0, y + shelf + pad, 0
        pos.append((name, c, x, y))
        x += c.w + pad
        shelf = max(shelf, c.h)
    im = Image.new("RGBA", (width, y + shelf), (0, 0, 0, 0))
    rects = {}
    for name, c, px_, py_ in pos:
        im.alpha_composite(c.image(pal), (px_, py_))
        rects[name] = [px_, py_, c.w, c.h]
    return im, rects


def save_sheet(im: Image.Image, meta: dict, out_dir: Path, name: str) -> None:
    out_dir.mkdir(parents=True, exist_ok=True)
    im.save(out_dir / f"{name}.png", optimize=True)
    meta = dict({"image": f"{name}.png"}, **meta)
    (out_dir / f"{name}.json").write_text(json.dumps(meta, indent=1, ensure_ascii=False) + "\n", encoding="utf-8")


# -- 5x7 glyphs (drawn for the studio retro line) ---------------------------------------------------
GLYPHS: dict[str, list[str]] = {
    "A": [".###.", "#...#", "#...#", "#####", "#...#", "#...#", "#...#"],
    "B": ["####.", "#...#", "#...#", "####.", "#...#", "#...#", "####."],
    "C": [".###.", "#...#", "#....", "#....", "#....", "#...#", ".###."],
    "D": ["###..", "#..#.", "#...#", "#...#", "#...#", "#..#.", "###.."],
    "E": ["#####", "#....", "#....", "####.", "#....", "#....", "#####"],
    "F": ["#####", "#....", "#....", "####.", "#....", "#....", "#...."],
    "G": [".###.", "#...#", "#....", "#.###", "#...#", "#...#", ".###."],
    "H": ["#...#", "#...#", "#...#", "#####", "#...#", "#...#", "#...#"],
    "I": [".###.", "..#..", "..#..", "..#..", "..#..", "..#..", ".###."],
    "J": ["..###", "...#.", "...#.", "...#.", "...#.", "#..#.", ".##.."],
    "K": ["#...#", "#..#.", "#.#..", "##...", "#.#..", "#..#.", "#...#"],
    "L": ["#....", "#....", "#....", "#....", "#....", "#....", "#####"],
    "M": ["#...#", "##.##", "#.#.#", "#.#.#", "#...#", "#...#", "#...#"],
    "N": ["#...#", "##..#", "##..#", "#.#.#", "#..##", "#..##", "#...#"],
    "O": [".###.", "#...#", "#...#", "#...#", "#...#", "#...#", ".###."],
    "P": ["####.", "#...#", "#...#", "####.", "#....", "#....", "#...."],
    "Q": [".###.", "#...#", "#...#", "#...#", "#.#.#", "#..#.", ".##.#"],
    "R": ["####.", "#...#", "#...#", "####.", "#.#..", "#..#.", "#...#"],
    "S": [".####", "#....", "#....", ".###.", "....#", "....#", "####."],
    "T": ["#####", "..#..", "..#..", "..#..", "..#..", "..#..", "..#.."],
    "U": ["#...#", "#...#", "#...#", "#...#", "#...#", "#...#", ".###."],
    "V": ["#...#", "#...#", "#...#", "#...#", ".#.#.", ".#.#.", "..#.."],
    "W": ["#...#", "#...#", "#...#", "#.#.#", "#.#.#", "##.##", "#...#"],
    "X": ["#...#", "#...#", ".#.#.", "..#..", ".#.#.", "#...#", "#...#"],
    "Y": ["#...#", "#...#", ".#.#.", "..#..", "..#..", "..#..", "..#.."],
    "Z": ["#####", "....#", "...#.", "..#..", ".#...", "#....", "#####"],
    "0": [".###.", "#...#", "#..##", "#.#.#", "##..#", "#...#", ".###."],
    "1": ["..#..", ".##..", "..#..", "..#..", "..#..", "..#..", ".###."],
    "2": [".###.", "#...#", "....#", "...#.", "..#..", ".#...", "#####"],
    "3": ["####.", "....#", "....#", ".###.", "....#", "....#", "####."],
    "4": ["...#.", "..##.", ".#.#.", "#..#.", "#####", "...#.", "...#."],
    "5": ["#####", "#....", "####.", "....#", "....#", "#...#", ".###."],
    "6": ["..##.", ".#...", "#....", "####.", "#...#", "#...#", ".###."],
    "7": ["#####", "....#", "...#.", "..#..", ".#...", ".#...", ".#..."],
    "8": [".###.", "#...#", "#...#", ".###.", "#...#", "#...#", ".###."],
    "9": [".###.", "#...#", "#...#", ".####", "....#", "...#.", ".##.."],
    " ": ["....."] * 7,
    ".": [".....", ".....", ".....", ".....", ".....", ".##..", ".##.."],
    ",": [".....", ".....", ".....", ".....", ".##..", ".##..", ".#..."],
    ":": [".....", ".##..", ".##..", ".....", ".##..", ".##..", "....."],
    ";": [".....", ".##..", ".##..", ".....", ".##..", ".##..", ".#..."],
    "!": ["..#..", "..#..", "..#..", "..#..", "..#..", ".....", "..#.."],
    "?": [".###.", "#...#", "....#", "...#.", "..#..", ".....", "..#.."],
    "-": [".....", ".....", ".....", "####.", ".....", ".....", "....."],
    "+": [".....", "..#..", "..#..", "#####", "..#..", "..#..", "....."],
    "=": [".....", ".....", "#####", ".....", "#####", ".....", "....."],
    "'": ["..#..", "..#..", ".#...", ".....", ".....", ".....", "....."],
    '"': [".#.#.", ".#.#.", ".....", ".....", ".....", ".....", "....."],
    "/": ["....#", "....#", "...#.", "..#..", ".#...", "#....", "#...."],
    "(": ["...#.", "..#..", ".#...", ".#...", ".#...", "..#..", "...#."],
    ")": [".#...", "..#..", "...#.", "...#.", "...#.", "..#..", ".#..."],
    "%": ["##..#", "##..#", "...#.", "..#..", ".#...", "#..##", "#..##"],
    "#": [".#.#.", ".#.#.", "#####", ".#.#.", "#####", ".#.#.", ".#.#."],
    "&": [".##..", "#..#.", "#.#..", ".#...", "#.#.#", "#..#.", ".##.#"],
    "*": [".....", "#.#.#", ".###.", "#####", ".###.", "#.#.#", "....."],
    "<": ["...#.", "..#..", ".#...", "#....", ".#...", "..#..", "...#."],
    ">": [".#...", "..#..", "...#.", "....#", "...#.", "..#..", ".#..."],
    "_": [".....", ".....", ".....", ".....", ".....", ".....", "#####"],
    "·": [".....", ".....", ".....", ".##..", ".##..", ".....", "....."],
    "★": ["..#..", "..#..", "#####", ".###.", ".###.", "##.##", "#...#"],
    "☆": ["..#..", "..#..", "##.##", ".#.#.", ".#.#.", "##.##", "#...#"],
    "♪": ["..##.", "..#.#", "..#..", "..#..", ".##..", "###..", ".#..."],
    "◀": ["...#.", "..##.", ".###.", "####.", ".###.", "..##.", "...#."],
    "▶": [".#...", ".##..", ".###.", ".####", ".###.", ".##..", ".#..."],
    "▲": [".....", "..#..", ".###.", "#####", ".....", ".....", "....."],
    "▼": [".....", ".....", "#####", ".###.", "..#..", ".....", "....."],
    "×": [".....", "#...#", ".#.#.", "..#..", ".#.#.", "#...#", "....."],
}


def glyph_canvas(ch: str, key: str, shear: bool = False) -> Canvas:
    """One glyph. shear=True gives the slanted cut (top rows pushed right by one pixel)."""
    rows = GLYPHS[ch]
    c = Canvas(6 if shear else 5, 7)
    for y, row in enumerate(rows):
        dx = 1 if (shear and y <= 2) else 0
        for x, v in enumerate(row):
            if v == "#":
                c.set(x + dx, y, key)
    return c


def scaled(im: Image.Image, size: int) -> Image.Image:
    return im.resize((size, size), Image.NEAREST)


def write_mipmaps(fg: Image.Image, bg: Image.Image, res: Path) -> list[str]:
    """fg/bg are 54x54 pixel sources (54 px = 108 dp). Writes adaptive + legacy launcher icons."""
    out = []
    (res / "mipmap-anydpi-v26").mkdir(parents=True, exist_ok=True)
    (res / "mipmap-anydpi-v26/ic_launcher.xml").write_text(
        '<?xml version="1.0" encoding="utf-8"?>\n'
        '<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">\n'
        '    <background android:drawable="@mipmap/ic_launcher_background"/>\n'
        '    <foreground android:drawable="@mipmap/ic_launcher_foreground"/>\n'
        '    <monochrome android:drawable="@mipmap/ic_launcher_foreground"/>\n'
        '</adaptive-icon>\n', encoding="utf-8")
    out.append("mipmap-anydpi-v26/ic_launcher.xml")
    comp = bg.copy()
    comp.alpha_composite(fg)
    for name, k in [("mdpi", 1), ("hdpi", 1.5), ("xhdpi", 2), ("xxhdpi", 3), ("xxxhdpi", 4)]:
        d = res / f"mipmap-{name}"
        d.mkdir(parents=True, exist_ok=True)
        s = int(108 * k)
        fg.resize((s, s), Image.NEAREST).save(d / "ic_launcher_foreground.png", optimize=True)
        bg.resize((s, s), Image.NEAREST).convert("RGB").save(d / "ic_launcher_background.png", optimize=True)
        # legacy icon: the 72 dp visible viewport (36 px of the 54 px grid)
        comp.crop((9, 9, 45, 45)).resize((int(48 * k), int(48 * k)), Image.NEAREST).convert("RGB").save(
            d / "ic_launcher.png", optimize=True)
        out += [f"mipmap-{name}/{f}" for f in ("ic_launcher.png", "ic_launcher_foreground.png", "ic_launcher_background.png")]
    return out
