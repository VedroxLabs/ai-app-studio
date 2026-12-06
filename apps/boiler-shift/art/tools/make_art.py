#!/usr/bin/env python3
"""Boiler Shift art build. Original work, studio (asset-art), 2026-12-06.

Renders every pixel asset from tools/sprites.py (hand-placed pixels, 16-colour palette) into
sprite sheets + JSON atlases, the adaptive launcher icon, the store icon and the feature graphic.
Pillow only. Deterministic.

Outputs (relative to apps/boiler-shift/):
  art/assets/images/{ebba,tiles,gauge,hazards,ui,font}.png + matching .json atlases
  art/assets/palette.json, art/lib/theme/bs_palette.dart
  art/assets/icon/icon-{foreground,background}-54.png (pixel sources, 54 px = 108 dp)
  art/android/app/src/main/res/mipmap-*/ic_launcher*.png + mipmap-anydpi-v26/ic_launcher.xml
  art/design/preview.png (all sprites at 4x, not bundled)
  store/icon-512.png
  art/design/feature-graphic-generated.png (draft only: the store feature graphic in
  store/feature-graphic.png is final and hand-finished; this script never writes it)

usage: python3 apps/boiler-shift/art/tools/make_art.py
"""
from __future__ import annotations

import json
import math
import sys
from pathlib import Path

from PIL import Image

sys.path.insert(0, str(Path(__file__).resolve().parent))
import sprites as sp  # noqa: E402

APP = Path(__file__).resolve().parents[2]
ART = APP / "art"
IMG = ART / "assets/images"
STORE = APP / "store"


def to_img(g: sp.Grid) -> Image.Image:
    im = Image.new("RGBA", (g.w, g.h), (0, 0, 0, 0))
    for y in range(g.h):
        for x in range(g.w):
            k = g.get(x, y)
            if k != ".":
                im.putpixel((x, y), sp.rgba(k))
    return im


def sheet(cells: list[tuple[str, int, sp.Grid]], cw: int, ch: int, cols: int) -> tuple[Image.Image, dict]:
    rows = math.ceil(len(cells) / cols)
    im = Image.new("RGBA", (cw * cols, ch * rows), (0, 0, 0, 0))
    frames = {}
    for i, (name, idx, g) in enumerate(cells):
        x, y = (i % cols) * cw, (i // cols) * ch
        im.alpha_composite(to_img(g), (x, y))
        frames.setdefault(name, []).append([x, y, g.w, g.h])
    return im, frames


def save(im: Image.Image, meta: dict, name: str) -> None:
    IMG.mkdir(parents=True, exist_ok=True)
    im.save(IMG / f"{name}.png")
    (IMG / f"{name}.json").write_text(json.dumps(meta, indent=1, ensure_ascii=False) + "\n")


FPS = {"idle": 3, "run": 12, "climb": 8, "jump": 0, "crank": 6, "stagger": 8, "hop": 10}


def build_ebba() -> list[sp.Grid]:
    fr = sp.ebba_frames()
    im = Image.new("RGBA", (16 * 6, 24 * len(fr)), (0, 0, 0, 0))
    anims = {}
    flat = []
    for row, (name, grids) in enumerate(fr.items()):
        for i, g in enumerate(grids):
            im.alpha_composite(to_img(g), (16 * i, 24 * row))
            flat.append(g)
        anims[name] = {"row": row, "frames": len(grids), "fps": FPS[name], "loop": name in ("idle", "run", "climb", "crank")}
    anims["jump"]["note"] = "frame 0 while rising, 1 while falling, 2 for 80 ms on landing"
    # Character rules (characters.md): no red, no teal/blue, no yellow on Ebba.
    used = {k for g in flat for row in g.rows() for k in row}
    assert not used & set("XTtY"), used
    # Crank invariant (AC 2): the wrench pixels are identical in every crank frame.
    crank = fr["crank"]
    for x, y, k in sp.CRANK_WRENCH:
        assert all(g.get(x, y) == k for g in crank), (x, y)
    save(im, {
        "image": "ebba.png", "cell": [16, 24], "facing": "right (flip horizontally for left)",
        "anchor": [8, 23], "anchor_note": "bottom-centre: feet rest on the catwalk top edge",
        "crank_wrench_jaw": list(sp.CRANK_JAW),
        "crank_note": "Ebba stands beside the valve; the open jaw (15, 20) sits on the valve nut; wrench head and shaft (x 11-15) are pixel-identical in all crank frames (asserted at build); gauntlets slide on the handle; only the valve tile turns",
        "climb_note": "back view; play while moving on a ladder, hold the current frame when still",
        "animations": anims,
    }, "ebba")
    return flat


def build_tiles() -> None:
    cells = [(n, 0, sp.tile(a)) for n, a in sp.TILES_ART.items()]
    cells += [(f"belt", i, g) for i, g in enumerate(sp.belt_frames())]
    cells += [(f"valve", i, g) for i, g in enumerate(sp.valve_frames())]
    im, frames = sheet(cells, 8, 8, 8)
    save(im, {"image": "tiles.png", "tile": 8, "frames": frames,
              "notes": {"catwalk_*": "flat only; there are no sloped tiles",
                        "belt": "4 frames, advance one per 1/12 s in the belt direction; coal is texture only",
                        "valve": "4 frames = wheel turned 0/22.5/45/67.5 deg; loop while cranking",
                        "vent_wall_r": "flip for a left-facing wall vent",
                        "fuse_*": "idle, 0.5 s telegraph, spark; at most 3 flashes per second"}}, "tiles")


def build_gauge() -> None:
    g = sp.gauge_frames()
    cells = [("needle", i, x) for i, x in enumerate(g["needle"])] + [("cracked", 0, g["cracked"][0]), ("burst", 0, g["burst"][0])]
    im, frames = sheet(cells, 16, 16, 13)
    save(im, {"image": "gauge.png", "cell": [16, 16], "frames": frames,
              "notes": "needle[i] = i*10 %; red zone 80-100 %; teal is used on gauge faces only"}, "gauge")


def build_hazards() -> None:
    j = sp.jet_frames()
    cells = ([("jet_h", i, x) for i, x in enumerate(j["jet_h"])] + [("jet_v", i, x) for i, x in enumerate(j["jet_v"])]
             + [("spark", i, x) for i, x in enumerate(sp.spark_frames())] + [("puff", i, x) for i, x in enumerate(sp.puff_frames())])
    im8, f8 = sheet(cells, 8, 8, 11)
    soot = sp.soot_frames()
    im = Image.new("RGBA", (max(im8.width, 32), 16), (0, 0, 0, 0))
    im.alpha_composite(im8, (0, 0))
    f8["soot"] = []
    for i, g in enumerate(soot):
        im.alpha_composite(to_img(g), (16 * i, 8))
        f8["soot"].append([16 * i, 8, 16, 8])
    save(im, {"image": "hazards.png", "frames": f8,
              "notes": {"jet_h": "horizontal jet segment, tile it along the catwalk; flip for leftward",
                        "jet_v": "upward jet segment from floor vents (steam hop)",
                        "soot": "drifts horizontally on a fixed lane",
                        "all": "faceless by design; no hazard ever moves downward"}}, "hazards")


def build_ui() -> None:
    gl = sp.ui_glyphs()
    im, frames = sheet([(n, 0, g) for n, g in gl.items()], 16, 16, len(gl))
    save(im, {"image": "ui.png", "cell": [16, 16], "frames": frames,
              "notes": "btn_* are steam white, tint freely; draw in the side gutters only"}, "ui")


def build_font() -> None:
    chars = list(sp.FONT_5X7)
    cols = 16
    im = Image.new("RGBA", (6 * cols, 8 * math.ceil(len(chars) / cols)), (0, 0, 0, 0))
    glyphs = {}
    for i, ch in enumerate(chars):
        x0, y0 = (i % cols) * 6, (i // cols) * 8
        for y, row in enumerate(sp.FONT_5X7[ch].split("|")):
            for x, v in enumerate(row):
                if v == "#":
                    im.putpixel((x0 + x, y0 + y), (255, 255, 255, 255))
        glyphs[ch] = [x0, y0]
    save(im, {"image": "font.png", "name": "Shift 5x7 (original)", "glyph": [5, 7], "advance": 6, "line": 9,
              "case": "upper only: draw lowercase as uppercase", "tint": "white glyphs, tint at draw time",
              "glyphs": glyphs}, "font")


def text(im: Image.Image, s: str, x: int, y: int, key: str, scale: int = 1) -> int:
    col = sp.rgba(key)
    for ch in s.upper():
        rows = sp.FONT_5X7.get(ch, sp.FONT_5X7["?"]).split("|")
        for gy, row in enumerate(rows):
            for gx, v in enumerate(row):
                if v == "#":
                    for yy in range(scale):
                        for xx in range(scale):
                            im.putpixel((x + gx * scale + xx, y + gy * scale + yy), col)
        x += 6 * scale
    return x


# ---------------------------------------------------------------- icon (54 px grid = 108 dp)
def icon_layers() -> tuple[sp.Grid, sp.Grid]:
    bg = sp.Grid(54, 54)
    bg.rect(0, 0, 53, 53, "K")
    for y in (6, 47):  # riveted plate seams
        bg.rect(0, y, 53, y, "I")
        for x in range(3, 54, 8):
            bg.set(x, y - 2, "I")
            bg.set(x, y + 2, "I")
    fg = sp.Grid(54, 54)
    c = 26.5
    for y in range(54):
        for x in range(54):
            d = math.hypot(x - c, y - c)
            ang = math.degrees(math.atan2(c - y, x - c)) % 360
            if d <= 14.6:  # copper bezel: lit upper-left, shaded lower-right
                fg.set(x, y, "r" if 105 <= ang <= 195 and d > 12.8 else ("D" if 285 <= ang or ang <= 15 else "R"))
            if d <= 12.0:
                fg.set(x, y, "D")  # inner lip
            if d <= 11.2:
                fg.set(x, y, "W")
    for i in range(0, 101):  # dial band: teal safe, teal dark mid, red zone
        a = math.radians(225 - 2.7 * i)
        for r in (9.0, 9.9):
            k = "X" if i >= 78 else ("T" if i < 50 else "t")
            fg.set(round(c + r * math.cos(a)), round(c - r * math.sin(a)), k)
    for i in range(0, 101, 10):  # tick marks
        a = math.radians(225 - 2.7 * i)
        fg.set(round(c + 7.8 * math.cos(a)), round(c - 7.8 * math.sin(a)), "K")
    a = math.radians(225 - 2.7 * 93)  # needle deep in the red
    for i in range(0, 10):
        x, y = c + i * math.cos(a), c - i * math.sin(a)
        fg.set(round(x), round(y), "X" if i >= 7 else "K")
        fg.set(round(x), round(y + 0.6), "X" if i >= 7 else "K")
    fg.rect(25, 25, 28, 28, "I")
    fg.rect(26, 26, 27, 27, "H")
    for x, y in ((17, 19), (18, 20), (19, 21), (19, 22), (20, 23), (21, 23), (22, 24), (18, 18), (17, 17),
                 (20, 21), (21, 20), (22, 20), (23, 19)):  # crack in the glass
        fg.set(x, y, "c")
    # copper wrench lying across the lower dial, soot-outlined so it reads against the bezel
    wrench = sp.Grid(54, 54)
    wrench.rect(18, 34, 34, 34, "r")  # straight shaft lying across the lower dial
    wrench.rect(18, 35, 34, 35, "R")
    wrench.rect(18, 36, 34, 36, "D")
    wrench.blit("""
RRRRR.
rr..RR
.....R
.....R
....RR
RRRRR.
""", 13, 32)  # open jaw facing left
    for y in range(29, 42):
        for x in range(33, 46):
            dd = math.hypot(x - 37, y - 35)
            if dd <= 3.4:
                wrench.set(x, y, "I" if dd <= 1.2 else ("r" if y < 34 else ("D" if y > 36 else "R")))  # ring end
    ring = wrench.copy()
    ring.outline()
    for y in range(54):
        for x in range(54):
            if ring.get(x, y) != ".":
                fg.set(x, y, ring.get(x, y))
    fg.outline()
    return bg, fg


def scaled(g_img: Image.Image, size: int) -> Image.Image:
    k = math.ceil(size / g_img.width)
    big = g_img.resize((g_img.width * k, g_img.height * k), Image.NEAREST)
    return big if big.width == size else big.resize((size, size), Image.LANCZOS)


def build_icon() -> None:
    bg, fg = icon_layers()
    bgi, fgi = to_img(bg), to_img(fg)
    (ART / "assets/icon").mkdir(parents=True, exist_ok=True)
    bgi.save(ART / "assets/icon/icon-background-54.png")
    fgi.save(ART / "assets/icon/icon-foreground-54.png")
    comp = bgi.copy()
    comp.alpha_composite(fgi)
    res = ART / "android/app/src/main/res"
    (res / "mipmap-anydpi-v26").mkdir(parents=True, exist_ok=True)
    (res / "mipmap-anydpi-v26/ic_launcher.xml").write_text(
        '<?xml version="1.0" encoding="utf-8"?>\n'
        '<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">\n'
        '    <background android:drawable="@mipmap/ic_launcher_background"/>\n'
        '    <foreground android:drawable="@mipmap/ic_launcher_foreground"/>\n'
        '    <monochrome android:drawable="@mipmap/ic_launcher_foreground"/>\n'
        '</adaptive-icon>\n')
    for name, k in {"mdpi": 1, "hdpi": 1.5, "xhdpi": 2, "xxhdpi": 3, "xxxhdpi": 4}.items():
        d = res / f"mipmap-{name}"
        d.mkdir(parents=True, exist_ok=True)
        s = int(108 * k)
        scaled(fgi, s).save(d / "ic_launcher_foreground.png")
        scaled(bgi, s).convert("RGB").save(d / "ic_launcher_background.png")
        scaled(comp.crop((9, 9, 45, 45)), int(48 * k)).convert("RGB").save(d / "ic_launcher.png")
    STORE.mkdir(parents=True, exist_ok=True)
    scaled(comp.crop((3, 3, 51, 51)), 512).convert("RGB").save(STORE / "icon-512.png")


# ---------------------------------------------------------------- feature graphic (1024 x 500)
def build_feature() -> None:
    W, H = 256, 125
    im = Image.new("RGBA", (W, H), sp.rgba("K"))
    t = {n: to_img(sp.tile(a)) for n, a in sp.TILES_ART.items()}
    valve = to_img(sp.valve_frames()[1])
    gauges = sp.gauge_frames()["needle"]
    for y in range(0, H, 8):  # wall panels on the right two-thirds, plain soot behind the title
        for x in range(96, W, 8):
            im.alpha_composite(t["wall_panel" if (x // 8 + y // 8) % 3 else "wall_plain"], (x, y))
    for y in range(64, 112, 8):  # boiler shell block, far right
        for x in range(216, W, 8):
            im.alpha_composite(t["boiler_rivets" if (y // 8) % 2 else "boiler_shell"], (x, y))
    def catwalk(x0: int, x1: int, y: int) -> None:
        for x in range(x0, x1, 8):
            n = "catwalk_l" if x == x0 else ("catwalk_r" if x + 8 >= x1 else "catwalk_m")
            im.alpha_composite(t[n], (x, y))
    catwalk(0, 256, 112)  # floor
    catwalk(104, 200, 72)
    catwalk(160, 256, 40)
    for y in range(72, 112, 8):
        im.alpha_composite(t["ladder_top" if y == 72 else "ladder"], (128, y))
    for y in range(40, 72, 8):
        im.alpha_composite(t["ladder_top" if y == 40 else "ladder"], (192, y))
    im.alpha_composite(t["vent_floor_open"], (136, 112))
    jets = sp.jet_frames()
    for i, y in enumerate(range(104, 76, -8)):
        im.alpha_composite(to_img(jets["jet_v"][i % 3]), (136, y))
    for x, y, p in ((120, 48, 9), (200, 16, 4), (148, 88, 6)):
        im.alpha_composite(to_img(gauges[p]), (x, y))
    # Ebba cranking the valve on the middle catwalk; jet fires away from her along the catwalk
    im.alpha_composite(valve, (175, 64))
    crank = to_img(sp.ebba_crank(0))
    im.alpha_composite(crank, (175 + 4 - sp.CRANK_JAW[0], 64 + 4 - sp.CRANK_JAW[1]))
    for i, x in enumerate(range(183, 200, 8)):
        im.alpha_composite(to_img(jets["jet_h"][i % 3]), (x, 61))
    soot = to_img(sp.soot_frames()[0])
    im.alpha_composite(soot, (100, 22))
    # title in the original 5x7 font, copper on soot with a copper-dark drop shadow
    for dx, dy, k in ((1, 1, "D"), (0, 0, "R")):
        text(im, "BOILER", 10 + dx, 30 + dy, k, 2)
        text(im, "SHIFT", 10 + dx, 50 + dy, k, 2)
    text(im, "BLEED THE GAUGES", 10, 76, "H", 1)
    text(im, "BEFORE THE WHISTLE", 10, 86, "H", 1)
    for i in range(3):
        im.alpha_composite(to_img(sp.ui_glyphs()["star_full"]), (10 + 18 * i, 94))
    # Draft only. store/feature-graphic.png is the hand-finished final; never overwrite it.
    (ART / "design").mkdir(parents=True, exist_ok=True)
    im.resize((W * 4, H * 4), Image.NEAREST).convert("RGB").save(ART / "design" / "feature-graphic-generated.png")


def build_palette() -> None:
    (ART / "assets").mkdir(parents=True, exist_ok=True)
    (ART / "assets/palette.json").write_text(json.dumps(
        {k: {"hex": v[0], "name": v[1]} for k, v in sp.PALETTE.items()}, indent=1) + "\n")
    lines = [
        "// Boiler Shift 16-colour palette. Original work, studio (asset-art), 2026-12-06.",
        "// Copy to apps/boiler-shift/app/lib/theme/ after scripts/new_app.py.",
        "// Every sprite in assets/images uses only these colours.",
        "import 'dart:ui' show Color;",
        "",
        "abstract final class BsPalette {",
    ]
    for k, (hx, name) in sp.PALETTE.items():
        ident = name.split(" (")[0].replace(" ", "_")
        parts = ident.split("_")
        ident = parts[0] + "".join(p.title() for p in parts[1:])
        lines.append(f"  static const {ident} = Color(0xFF{hx[1:]}); // {name}")
    lines += [
        "",
        "  /// Letterbox and UI ground.",
        "  static const letterbox = soot;",
        "  /// CRT scanline overlay: soot at 15 % (Settings toggle, on by default).",
        "  static const scanline = Color(0x2616161D);",
        "}",
        "",
    ]
    p = ART / "lib/theme/bs_palette.dart"
    p.parent.mkdir(parents=True, exist_ok=True)
    p.write_text("\n".join(lines))


def build_preview(ebba: list[sp.Grid]) -> None:
    parts = [Image.open(IMG / f"{n}.png") for n in ("ebba", "tiles", "gauge", "hazards", "ui", "font")]
    w = max(p.width for p in parts) + 8
    h = sum(p.height + 8 for p in parts)
    im = Image.new("RGBA", (w, h), (34, 36, 48, 255))
    y = 4
    for p in parts:
        im.alpha_composite(p, (4, y))
        y += p.height + 8
    (ART / "design").mkdir(parents=True, exist_ok=True)
    im.resize((w * 4, h * 4), Image.NEAREST).save(ART / "design/preview.png")


if __name__ == "__main__":
    flat = build_ebba()
    build_tiles()
    build_gauge()
    build_hazards()
    build_ui()
    build_font()
    build_palette()
    build_icon()
    build_feature()
    build_preview(flat)
    print("done")
