#!/usr/bin/env python3
"""Cable Harp art build. Original work, studio asset-art, 2026-12-06. Pillow + stdlib, deterministic.

Every pixel is placed by code in this folder (px.py primitives, halvard.py puppet). No third-party
art, fonts or references were traced. Outputs (relative to apps/cable-harp/):

  art/assets/images/{halvard,bridge,props,ui,font}.png + .json atlases
  art/assets/images/bg_far.png              distant shore + stars (parallax, 320x96)
  art/assets/palette.json, art/lib/theme/ch_palette.dart
  art/assets/icon/icon-{foreground,background}-54.png
  art/android/app/src/main/res/mipmap-*/ic_launcher*.png + mipmap-anydpi-v26/ic_launcher.xml
  art/design/preview.png                    review sheet at 4x (not bundled)
  store/icon-512.png, store/feature-graphic.png

usage: python3 apps/cable-harp/art/tools/make_art.py
"""
from __future__ import annotations

import colorsys
import json
import math
import random
import sys
from pathlib import Path

from PIL import Image

sys.path.insert(0, str(Path(__file__).resolve().parent))
import halvard  # noqa: E402
import px  # noqa: E402
from px import Canvas  # noqa: E402

APP = Path(__file__).resolve().parents[2]
ART = APP / "art"
IMG = ART / "assets/images"
STORE = APP / "store"

# 16 colours. Keys are single letters used by every sprite.
PALETTE = [
    ("N", "#101A2E", "night navy (letterbox, sky)"),
    ("n", "#1D2B47", "navy mid (water, far shore)"),
    ("f", "#4A5A78", "fog blue"),
    ("g", "#6E7480", "dusk grey (towers, steel)"),
    ("G", "#9AA1AC", "grey light (steel highlight, gulls)"),
    ("S", "#C9D1D9", "cable silver"),
    ("W", "#F3E6C4", "deck-lamp warm white"),
    ("L", "#A8D13B", "harness lime (hero straps + UI accents only)"),
    ("O", "#CDB98F", "oatmeal (Halvard jumper, dominant)"),
    ("o", "#9C8862", "oatmeal shade (knit)"),
    ("C", "#34343C", "charcoal (beanie, trousers)"),
    ("B", "#6E4B2E", "glove brown"),
    ("K", "#D9A684", "skin"),
    ("k", "#A87157", "skin shade"),
    ("D", "#2A211C", "beard dark (beard, boots)"),
    ("I", "#07090F", "ink (outlines)"),
]
PAL = {k: h for k, h, _ in PALETTE}


# ---------------------------------------------------------------------------------------------
# Halvard
# ---------------------------------------------------------------------------------------------
def build_halvard() -> list[tuple[str, Canvas, dict]]:
    fr = halvard.frames()
    im, rects = px.pack([(n, c) for n, c, _ in fr], 8, PAL)
    frames = {n: {"rect": rects[n], **meta} for n, _, meta in fr}
    meta = {
        "cell": [32, 32],
        "figure": "16 x 24 px upright (stocky, no hunch); 32x32 cells so swings and the tuck flip are not clipped",
        "facing": "right (flip horizontally for left)",
        "anchors": "feet = boot soles on the deck/ladder; grip = between both gloves (put it on the cable point); "
                   "centre = rotation centre of the tuck flip; lanyard = back of the harness belt (draw the "
                   "safety lanyard from here, colour cable silver)",
        "frames": frames,
        "animations": halvard.ANIMS,
        "colour_rule": "oatmeal #CDB98F dominant; lime #A8D13B only on the harness straps (spec AC 1)",
    }
    px.save_sheet(im, meta, IMG, "halvard")
    return fr


def hero_colour_check(fr) -> dict:
    """Spec AC 1: green/lime hues < 15 % of opaque pixels; most common colour not green."""
    counts: dict[str, int] = {}
    for _, c, _ in fr:
        for k in c.p.values():
            counts[k] = counts.get(k, 0) + 1
    total = sum(counts.values())
    green = 0
    for k, n in counts.items():
        r, g, b, _ = px.rgba(PAL[k])
        h, s, v = colorsys.rgb_to_hsv(r / 255, g / 255, b / 255)
        if 60 / 360 <= h <= 170 / 360 and s > 0.25 and v > 0.2:
            green += n
    top = max(counts, key=counts.get)
    res = {"opaque_px": total, "green_px": green, "green_pct": round(100 * green / total, 2),
           "most_common": f"{top} {PAL[top]}", "lime_px": counts.get("L", 0)}
    # Outline ink is the most common key in tiny sprites; the AC is about colour, so also
    # report the most common non-outline colour.
    fill = {k: n for k, n in counts.items() if k != "I"}
    res["most_common_fill"] = f"{max(fill, key=fill.get)} {PAL[max(fill, key=fill.get)]}"
    assert res["green_pct"] < 15, res
    assert max(fill, key=fill.get) == "O", res
    return res


# ---------------------------------------------------------------------------------------------
# Bridge: tower, anchorage, deck tiles, cable parts, water
# ---------------------------------------------------------------------------------------------
def tower() -> Canvas:
    """Fictional tower: two tapered steel legs, two UNEQUAL crossbeams, dusk grey.
    Not red, no stone or gothic arch, no art-deco recesses, no real-bridge silhouette."""
    w, h = 40, 152
    c = Canvas(w, h)
    base_l, base_r, top_l, top_r = 2, 37, 9, 30
    leg_w_base, leg_w_top = 7, 5
    for y in range(8, h):
        t = (y - 8) / (h - 9)
        xl = top_l + (base_l - top_l) * t
        xr = top_r + (base_r - top_r) * t
        lw = leg_w_top + (leg_w_base - leg_w_top) * t
        for x in range(int(round(xl)), int(round(xl + lw))):
            c.set(x, y, "g")
        for x in range(int(round(xr - lw)), int(round(xr))):
            c.set(x, y, "g")
        c.set(int(round(xl)), y, "G")                 # lit edge (lamp side)
        c.set(int(round(xr - lw)), y, "G")
        c.set(int(round(xl + lw)) - 1, y, "f")       # shade edge
        c.set(int(round(xr)) - 1, y, "f")
    # saddle cap on top (main cable seat) and a warm warning lamp
    c.rect(top_l - 1, 4, 7, 4, "g")
    c.rect(top_r - 6, 4, 7, 4, "g")
    c.hline(top_l - 1, top_l + 5, 4, "G")
    c.hline(top_r - 6, top_r, 4, "G")
    c.rect(top_l + 1, 1, 3, 3, "W")
    c.rect(top_r - 4, 1, 3, 3, "W")
    # crossbeam 1 (upper, deep) and crossbeam 2 (lower, slim): unequal on purpose
    for (y0, hh) in ((26, 9), (88, 4)):
        t0 = (y0 - 8) / (h - 9)
        xl = top_l + (base_l - top_l) * t0
        xr = top_r + (base_r - top_r) * t0
        c.rect(int(xl) + 2, y0, int(xr - xl) - 3, hh, "g")
        c.hline(int(xl) + 2, int(xr) - 2, y0, "G")
        c.hline(int(xl) + 2, int(xr) - 2, y0 + hh - 1, "f")
        # rivets
        for x in range(int(xl) + 4, int(xr) - 3, 3):
            c.set(x, y0 + hh // 2, "f")
    # ladder rungs on the right leg (Halvard starts span 1 on the ladder)
    for y in range(40, h - 4, 4):
        t = (y - 8) / (h - 9)
        xr = top_r + (base_r - top_r) * t
        lw = leg_w_top + (leg_w_base - leg_w_top) * t
        c.hline(int(round(xr - lw)) + 1, int(round(xr)) - 2, y, "S")
    c.outline("I")
    return c


def anchorage() -> Canvas:
    c = Canvas(48, 40)
    c.poly([(2, 40), (6, 10), (42, 4), (47, 40)], "g")
    c.poly([(6, 10), (42, 4), (43, 8), (7, 14)], "G")
    for y in range(16, 40, 6):
        c.hline(6, 44, y, "f")
    c.rect(36, 6, 5, 5, "n")      # cable socket
    c.set(38, 8, "S")
    c.outline("I")
    return c


def deck_tiles() -> list[tuple[str, Canvas]]:
    out = []
    # deck surface (road) with lit kerb
    t = Canvas(8, 8)
    t.rect(0, 0, 8, 8, "C")
    t.hline(0, 7, 0, "G")
    t.hline(0, 7, 1, "g")
    t.set(2, 4, "g")
    t.set(6, 5, "g")
    t.hline(0, 7, 7, "I")
    out.append(("deck_top", t))
    # girder truss under the deck (two variants so it never reads as a repeated bar)
    for i, (a, b) in enumerate((((0, 0), (7, 7)), ((0, 7), (7, 0)))):
        t = Canvas(8, 8)
        t.hline(0, 7, 0, "g")
        t.hline(0, 7, 7, "g")
        t.line(*a, *b, "f")
        t.vline(0, 0, 7, "f")
        out.append((f"deck_truss_{i}", t))
    # railing
    t = Canvas(8, 8)
    t.hline(0, 7, 2, "S")
    t.hline(0, 7, 5, "g")
    t.vline(1, 2, 7, "g")
    t.vline(5, 2, 7, "g")
    out.append(("deck_rail", t))
    # water 3 frames
    for i in range(3):
        t = Canvas(8, 8)
        t.rect(0, 0, 8, 8, "n")
        for j, (x, y) in enumerate(((1, 2), (5, 5), (3, 7))):
            t.hline(x + i, x + i + 1 + (j == 1), y, "f")
        if i == 1:
            t.set(6, 1, "W")
        out.append((f"water_{i}", t))
    return out


def deck_lamp() -> Canvas:
    c = Canvas(8, 24)
    c.vline(3, 4, 23, "g")
    c.vline(4, 4, 23, "f")
    c.rect(1, 0, 6, 4, "g")
    c.rect(2, 1, 4, 3, "W")
    c.rect(2, 22, 4, 2, "g")
    c.outline("I")
    return c


def cable_parts() -> list[tuple[str, Canvas]]:
    out = []
    clamp = Canvas(5, 5)
    clamp.rect(1, 1, 3, 3, "g")
    clamp.set(2, 1, "G")
    clamp.outline("I")
    out.append(("clamp", clamp))
    sock = Canvas(5, 4)
    sock.rect(0, 1, 5, 3, "g")
    sock.hline(1, 3, 0, "S")
    out.append(("hanger_foot", sock))
    # plucked-hanger ghost (vibration): 3 frames of a 5 x 32 sine, tiled along the hanger
    for i in range(3):
        g = Canvas(5, 32)
        amp = (2, 1, 2)[i]
        ph = (0, math.pi / 2, math.pi)[i]
        for y in range(32):
            x = 2 + amp * math.sin(2 * math.pi * y / 32 + ph)
            g.set(x + 0.5, y, "S")
            g.set(4 - x + 0.5, y, "f")
        out.append((f"pluck_{i}", g))
    return out


def build_bridge() -> None:
    frames = [("tower", tower()), ("anchorage", anchorage()), ("deck_lamp", deck_lamp())]
    frames += deck_tiles() + cable_parts()
    im, rects = px.pack_free(frames, 160, PAL)
    meta = {
        "frames": rects,
        "notes": {
            "tower": "fictional: tapered dusk-grey legs, upper crossbeam 9 px, lower 4 px (unequal by design); "
                     "saddle caps at y 4 carry the main cable; ladder rungs on the right leg; warm lamps on top",
            "main_cable": "draw at runtime as a 2-px polyline in cable silver S #C9D1D9 with ink I under it; "
                          "sag curve between saddle caps",
            "hangers": "draw at runtime as 1-px lines in S; clamp sprite at the main cable, hanger_foot at the deck",
            "pluck": "pluck_0..2 is a 5-px-wide vibration overlay; tile vertically along a caught hanger for 0.3 s",
            "water": "water_0..2 loop at 3 fps",
            "deck": "deck_top along the road edge, deck_truss_0/1 alternate below, deck_rail above",
        },
    }
    px.save_sheet(im, meta, IMG, "bridge")


# ---------------------------------------------------------------------------------------------
# Props: gulls, cradle, fog, pennant, lanyard hook
# ---------------------------------------------------------------------------------------------
def gull(i: int) -> Canvas:
    """Faceless: body + wings only, no eye pixel."""
    c = Canvas(9, 6)
    wing = [((0, 2), (4, 3), (8, 2)), ((0, 0), (4, 3), (8, 0)), ((0, 4), (4, 3), (8, 4))][i]
    c.line(*wing[0], *wing[1], "S")
    c.line(*wing[1], *wing[2], "S")
    c.hline(3, 5, 3, "G")
    c.set(6, 3, "G")
    return c


def cradle(i: int) -> Canvas:
    """Maintenance cradle (empty, faceless): trolley wheels, two hangers, a railed platform."""
    c = Canvas(22, 12)
    for x in (4, 16):
        c.disc(x + 0.5, 1.5, 1.4, "g")
        c.set(x + (i % 2), 1, "G")
        c.vline(x, 3, 7, "S")
    c.rect(1, 8, 20, 3, "g")
    c.hline(1, 20, 8, "G")
    c.hline(1, 20, 5, "S")
    c.vline(1, 5, 8, "S")
    c.vline(20, 5, 8, "S")
    c.set(10, 11, "W" if i == 0 else "f")   # blinking work lamp under the platform
    c.outline("I")
    return c


def fog_bank(i: int) -> Canvas:
    rnd = random.Random(1206 + i)
    c = Canvas(64, 32)
    for y in range(32):
        for x in range(64):
            dx, dy = (x - 32) / 32, (y - 16) / 16
            d = dx * dx + dy * dy * 1.6 + 0.15 * math.sin(x * 0.4 + i * 1.7 + y * 0.2)
            if d < 0.55:
                c.set(x, y, "G" if d < 0.25 and (x + y + i) % 2 == 0 else "f")
            elif d < 0.95 and (x + y) % 2 == (i % 2) and rnd.random() < 0.8:
                c.set(x, y, "f")
    return c


def fog_wisp(i: int) -> Canvas:
    c = Canvas(16, 6)
    for x in range(16):
        y = 3 + 1.6 * math.sin((x + i * 3) * 0.55)
        if (x + i) % 5 != 4:
            c.set(x, y, "G" if x % 3 else "f")
    return c


def pennant(i: int) -> Canvas:
    """Tower pennant = gust tell. 0 limp, 1 flutter, 2 stretched (gust in ~1 s)."""
    c = Canvas(10, 10)
    c.vline(0, 0, 9, "G")
    if i == 0:
        c.poly([(1, 1), (3, 1), (2, 7)], "W")
    elif i == 1:
        c.poly([(1, 1), (7, 2.5), (5, 3.5), (8, 5), (1, 5)], "W")
    else:
        c.poly([(1, 1), (10, 2.4), (1, 4)], "W")
    return c


def hook() -> Canvas:
    c = Canvas(4, 5)
    c.grid(0, 0, [".SS.", "S..S", "...S", "S..S", ".SS."])
    return c


def build_props() -> None:
    frames = []
    frames += [(f"gull_{i}", gull(i)) for i in range(3)]
    frames += [(f"cradle_{i}", cradle(i)) for i in range(2)]
    frames += [(f"pennant_{i}", pennant(i)) for i in range(3)]
    frames += [(f"wisp_{i}", fog_wisp(i)) for i in range(3)]
    frames += [("lanyard_hook", hook())]
    frames += [(f"fog_{i}", fog_bank(i)) for i in range(3)]
    im, rects = px.pack_free(frames, 200, PAL)
    meta = {"frames": rects, "notes": {
        "gull": "background only, faceless (no eye pixel); glide gull_0, flap gull_1/gull_2",
        "cradle": "empty maintenance cradle, slides along the main cable; wheels at x 4 and 16, y 1; lamp blinks 2 fps",
        "pennant": "gust tell on tower tops: 0 calm, 1 gust in ~2 s, 2 gust in ~1 s",
        "wisp": "fog wisps drift with the wind; gust tell together with the pennant",
        "fog": "fog bank, 3 frames, slow loop (2 fps); hides far cables (staff strip still shows their ticks)",
        "lanyard_hook": "hook at the reel target cable; lanyard line drawn at runtime in S",
    }}
    px.save_sheet(im, meta, IMG, "props")


# ---------------------------------------------------------------------------------------------
# UI: staff strip, notes, stars, buttons, panel
# ---------------------------------------------------------------------------------------------
def ui_frames() -> list[tuple[str, Canvas]]:
    out = []
    staff = Canvas(8, 13)                   # 5 lines, 3 px apart, tile horizontally
    for i in range(5):
        staff.hline(0, 7, 1 + i * 3, "f")
    out.append(("staff", staff))
    for name, k in (("note", "W"), ("note_clean", "L"), ("note_ghost", "f")):
        n = Canvas(5, 4)
        n.grid(0, 0, [".###.", "#####", "#####", ".###."], {"#": k})
        out.append((name, n))
    chord = Canvas(3, 3)
    chord.grid(0, 0, [".L.", "LLL", ".L."])
    out.append(("chord_dot", chord))
    rest = Canvas(5, 7)
    rest.grid(0, 0, ["..W..", ".WW..", "..WW.", ".WW..", "..W..", ".W...", "..W.."])
    out.append(("rest", rest))
    tick = Canvas(3, 3)
    tick.grid(0, 0, [".f.", "fff", ".f."])
    out.append(("fog_tick", tick))
    for name, rows in (
        ("star_full", ["......WW......", ".....WWWW.....", ".....WWWW.....", "WWWWWWWWWWWWWW",
                       ".WWWWWWWWWWWW.", "..WWWWWWWWWW..", "...WWWWWWWW...", "...WWWWWWWW...",
                       "..WWWWWWWWWW..", "..WWWW..WWWW..", ".WWW......WWW.", ".W..........W."]),
        ("star_empty", ["......ff......", ".....f..f.....", ".....f..f.....", "fffff....fffff",
                        ".f..........f.", "..f........f..", "...f......f...", "...f......f...",
                        "..f...ff...f..", "..f..f..f..f..", ".f.ff....ff.f.", ".ff........ff."]),
    ):
        s = Canvas(14, 12)
        s.grid(0, 0, rows)
        out.append((name, s))

    def icon(name, rows, key="S"):
        c = Canvas(16, 16)
        c.grid(0, 0, rows, {"#": key})
        out.append((name, c))

    icon("btn_pause", ["................", "................", "....###..###....", "....###..###....",
                       "....###..###....", "....###..###....", "....###..###....", "....###..###....",
                       "....###..###....", "....###..###....", "....###..###....", "....###..###....",
                       "....###..###....", "................", "................", "................"])
    icon("btn_play", ["................", "................", ".....#..........", ".....##.........",
                      ".....###........", ".....####.......", ".....#####......", ".....######.....",
                      ".....#####......", ".....####.......", ".....###........", ".....##.........",
                      ".....#..........", "................", "................", "................"])
    icon("btn_keep", ["................", "....########....", "....#......#....", "....#......#....",
                      "....#..##..#....", "....#.####.#....", "....#..##..#....", "....#......#....",
                      "....#......#....", "....#......#....", "....#..##..#....", "....#.#..#.#....",
                      "....##....##....", "....#......#....", "................", "................"], "L")
    icon("btn_share", ["................", ".......#........", "......###.......", ".....#.#.#......",
                       ".......#........", ".......#........", "...###.#.###....", "...#...#...#....",
                       "...#.......#....", "...#.......#....", "...#.......#....", "...#########....",
                       "................", "................", "................", "................"])
    icon("btn_delete", ["................", "......####......", "...##########...", "................",
                        "....########....", "....#.#..#.#....", "....#.#..#.#....", "....#.#..#.#....",
                        "....#.#..#.#....", "....#.#..#.#....", "....#.#..#.#....", "....########....",
                        "................", "................", "................", "................"])
    icon("btn_rename", ["................", "...........##...", "..........####..", ".........####...",
                        "........####....", ".......####.....", "......####......", ".....####.......",
                        "....####........", "....###.........", "....##..........", "...#............",
                        "..##########....", "................", "................", "................"])
    icon("lock", ["................", "................", "......####......", ".....#....#.....",
                  ".....#....#.....", ".....#....#.....", "....########....", "....########....",
                  "....###..###....", "....###..###....", "....####.###....", "....########....",
                  "....########....", "................", "................", "................"], "G")
    # bridge-map node: a small tower glyph
    icon("map_tower", ["................", "....#......#....", "...###....###...", "....#......#....",
                       "....########....", "....########....", "....#......#....", "....#......#....",
                       "...##......##...", "...#........#...", "...##########...", "...#........#...",
                       "..##........##..", "..#..........#..", "..#..........#..", "................"])
    # melody card panel 9-slice (24x24, corners 8)
    p = Canvas(24, 24)
    p.rect(1, 1, 22, 22, "n")
    p.hline(2, 21, 0, "S")
    p.hline(2, 21, 23, "S")
    p.vline(0, 2, 21, "S")
    p.vline(23, 2, 21, "S")
    for x, y in ((1, 1), (22, 1), (1, 22), (22, 22)):
        p.set(x, y, "S")
    p.hline(3, 20, 2, "f")
    out.append(("panel", p))
    # beat pulse ring (UI accent lime; shows the beat window on the staff strip)
    for i, r in enumerate((3.0, 4.5, 6.0)):
        b = Canvas(14, 14)
        for a in range(64):
            t = 2 * math.pi * a / 64
            b.set(7 + r * math.cos(t), 7 + r * math.sin(t), "L" if i < 2 else "f")
        out.append((f"beat_{i}", b))
    return out


def build_ui() -> None:
    im, rects = px.pack_free(ui_frames(), 160, PAL)
    meta = {"frames": rects, "notes": {
        "staff": "HUD staff strip, 8x13 tile, repeat across the top; note y = 12 - 1.5 * scale step",
        "note": "caught note (W); note_clean = on-beat catch (lime UI accent); note_ghost = fog tick preview",
        "rest": "a fall becomes a rest in the melody",
        "panel": "9-slice, corners 8 px (melody card, offer sheets)",
        "beat": "beat pulse ring, beat_0..2 over 0.2 s on each beat",
        "buttons": "16x16 glyphs, draw at 3x or 4x inside >= 48 dp touch targets",
    }}
    px.save_sheet(im, meta, IMG, "ui")


# ---------------------------------------------------------------------------------------------
# Font: "Harp 5x7" (the studio glyphs, upright cut, 1 px tracking). White; tint at draw time.
# ---------------------------------------------------------------------------------------------
FONT_KEY = "W"


def build_font() -> None:
    chars = list(px.GLYPHS.keys())
    frames = [(f"u{ord(ch):04X}", px.glyph_canvas(ch, FONT_KEY)) for ch in chars]
    im, rects = px.pack(frames, 16, {"W": "#FFFFFF"})
    meta = {"name": "Harp 5x7", "cell": [5, 7], "advance": 6, "line_height": 9,
            "case": "upper case only: upper-case strings before drawing",
            "tint": "white source, tint at draw time (W warm white for text, L lime for accents)",
            "glyphs": {ch: rects[f"u{ord(ch):04X}"] for ch in chars}}
    px.save_sheet(im, meta, IMG, "font")


def text(c: Canvas, s: str, x: int, y: int, key: str, shadow: str | None = None) -> int:
    for ch in s.upper():
        g = px.glyph_canvas(ch if ch in px.GLYPHS else "?", key)
        if shadow:
            sh = px.glyph_canvas(ch if ch in px.GLYPHS else "?", shadow)
            c.blit(sh, x + 1, y + 1)
        c.blit(g, x, y)
        x += 6
    return x


# ---------------------------------------------------------------------------------------------
# Background
# ---------------------------------------------------------------------------------------------
def bg_far() -> Canvas:
    rnd = random.Random(26)
    c = Canvas(320, 96)
    for _ in range(70):                      # stars
        c.set(rnd.randrange(320), rnd.randrange(56), rnd.choice("Gff"))
    for x in range(320):                     # low fictional shore hills, no skyline
        h = 70 + 6 * math.sin(x / 37.0) + 4 * math.sin(x / 13.0 + 1.3) + 2 * math.sin(x / 5.1)
        for y in range(int(h), 96):
            c.set(x, y, "n")
    for _ in range(26):                      # a few far windows
        x = rnd.randrange(320)
        y = rnd.randrange(82, 94)
        if c.get(x, y) == "n":
            c.set(x, y, "W" if rnd.random() < 0.4 else "o")
    return c


# ---------------------------------------------------------------------------------------------
# Icon [C5]: three hanger cables as a staff, the middle one plucked into a wave. No character,
# no text, not the Boiler Shift gauge composition.
# ---------------------------------------------------------------------------------------------
def icon_layers() -> tuple[Canvas, Canvas]:
    bg = Canvas(54, 54)
    for y in range(54):
        for x in range(54):
            bg.set(x, y, "N")
    for y in range(34, 54):                  # faint water band, dithered
        for x in range(54):
            if y > 40 or (x + y) % 2 == 0:
                bg.set(x, y, "n")
    fg = Canvas(54, 54)
    # Everything stays inside the 66 dp safe circle (r 16.5 px around (27, 27)).
    # Side view of one bridge bay: the main cable slopes down from the tower side (left) to
    # mid-span (right); three hangers of falling length drop to the deck, so the bay reads as
    # a harp frame. The middle hanger is plucked into a wave.
    def cab(x: float) -> float:
        return 15.0 + (x - 17) * 0.36 + 0.006 * (x - 17) ** 2
    for x in range(17, 41):
        y = cab(x + 0.5)
        fg.set(x, y + 1, "I")
        fg.set(x, y, "S")
        fg.set(x, y - 1, "S")
    xs = [19, 27, 35]
    deck = 37
    for i, x in enumerate(xs):
        y0 = int(cab(x + 0.5)) + 1
        fg.rect(x - 1, y0 - 1, 3, 3, "G")
        if i == 1:
            span = deck - (y0 + 2)
            for y in range(y0 + 2, deck):
                k = (y - y0 - 2) / span
                a = 3.2 * math.sin(k * 2 * math.pi * 1.5) * min(1, (y - y0 - 1) / 4, (deck - y) / 4)
                if y % 2 == 0:
                    fg.set(x + 1 - a, y, "f")          # sparse afterimage
                fg.set(x + 0.5 + a, y, "W")
                fg.set(x + 1.5 + a, y, "W")
        else:
            fg.rect(x, y0 + 2, 2, deck - y0 - 2, "S")
    fg.rect(16, deck, 22, 2, "g")
    fg.hline(16, 37, deck, "G")
    for x in xs:
        fg.rect(x - 1, deck - 1, 4, 1, "G")
    # lime UI accent: a small caught-note spark beside the pluck
    fg.rect(32, 21, 2, 2, "L")
    fg.set(33, 20, "L")
    return fg, bg


def build_icon() -> dict:
    fg, bg = icon_layers()
    fgi, bgi = fg.image(PAL), bg.image(PAL)
    d = ART / "assets/icon"
    d.mkdir(parents=True, exist_ok=True)
    fgi.save(d / "icon-foreground-54.png")
    bgi.save(d / "icon-background-54.png")
    files = px.write_mipmaps(fgi, bgi, ART / "android/app/src/main/res")
    comp = bgi.copy()
    comp.alpha_composite(fgi)
    STORE.mkdir(parents=True, exist_ok=True)
    # store icon: the 72 dp viewport region (36 px) scaled to 512 with an integer-ish nearest scale
    comp.crop((9, 9, 45, 45)).resize((512, 512), Image.NEAREST).convert("RGB").save(STORE / "icon-512.png")
    # safe-zone report (66 dp circle = r 16.5 px on the 54 grid)
    far = max(math.hypot(x + 0.5 - 27, y + 0.5 - 27) for (x, y) in fg.p)
    return {"mipmaps": files, "fg_max_radius_px": round(far, 2)}


# ---------------------------------------------------------------------------------------------
# Feature graphic: full-bleed bridge at dusk-night, Halvard mid-swing in the CENTRE, title spelled
# on the HUD staff strip across the TOP CENTRE. (Not the dark-ground / text-left / picture-right
# layout.)
# ---------------------------------------------------------------------------------------------
def build_feature(hframes) -> None:
    W, H, S = 256, 125, 4
    c = Canvas(W, H)
    c.rect(0, 0, W, H, "N")
    far = bg_far()
    for (x, y), k in far.p.items():
        c.set(x % W, y + 10, k) if x < W else None
    c.rect(0, 104, W, 21, "n")
    for x in range(0, W, 7):
        c.hline(x, x + 2, 110 + (x // 7) % 3 * 4, "f")
    # towers left and right, partly cropped (full bleed)
    tw = tower()
    c.blit(tw, -12, -10)
    c.blit(tw, W - 28, -10)
    # main cable sag between saddles
    x0, x1, ytop, ysag = 0, W - 1, 0, 58
    pts = []
    for x in range(x0, x1 + 1):
        t = (x - W / 2) / (W / 2)
        y = ysag - (ysag - ytop) * t * t
        pts.append((x, y))
        c.set(x, y + 1, "I")
        c.set(x, y, "S")
        c.set(x, y - 1, "S")
    deck_y = 92
    # hangers with irregular spacing (span rule: varied spacing)
    hx = [24, 37, 46, 61, 79, 90, 104, 126, 139, 151, 170, 184, 197, 214, 229]
    for i, x in enumerate(hx):
        y = int(pts[x][1]) + 1
        c.rect(x - 1, y, 3, 2, "g")
        if x == 126:
            for yy in range(y + 2, deck_y):
                a = 2 * math.sin((yy - y) * 2 * math.pi / 10) * min(1, (yy - y) / 6, (deck_y - yy) / 6)
                c.set(x + a, yy, "W")
                c.set(x - a, yy, "f")
        else:
            c.vline(x, y + 2, deck_y - 1, "S")
    # deck
    c.rect(0, deck_y, W, 3, "C")
    c.hline(0, W - 1, deck_y, "G")
    for x in range(0, W, 8):
        c.line(x, deck_y + 3, x + 7, deck_y + 9, "f")
        c.line(x, deck_y + 9, x + 7, deck_y + 3, "f")
    c.hline(0, W - 1, deck_y + 3, "g")
    c.hline(0, W - 1, deck_y + 9, "g")
    lamp = deck_lamp()
    for x in (52, 116, 180):
        c.blit(lamp, x, deck_y - 24)
    # gulls (faceless) and a fog wisp
    c.blit(gull(0), 70, 30)
    c.blit(gull(1), 190, 22)
    c.blit(fog_wisp(1), 150, 70)
    c.blit(fog_wisp(2), 30, 76)
    # Halvard mid-swing on hanger 104, released toward 126 (tuck pose rotated = cosmetic flip)
    swing = [f for f in hframes if f[0] == "swing_p36"][0][1]
    c.blit(swing, 104 - 16, 70 - 3)      # grip (16, 3) on hanger x 104 at y 70
    # title on a staff strip, top centre
    strip_w = 156
    sx = (W - strip_w) // 2
    c.rect(sx - 4, 2, strip_w + 8, 21, "N")
    for i in range(5):
        c.hline(sx, sx + strip_w - 1, 5 + i * 3, "f")
    tx = (W - 10 * 6 * 2) // 2
    big = Canvas(W, 20)
    x = 0
    for ch in "CABLE HARP":
        g = px.glyph_canvas(ch, "W")
        for (gx, gy), k in g.p.items():
            big.rect(x + gx * 2, gy * 2, 2, 2, k)
        x += 12
    for (bx, by), k in big.p.items():
        c.set(tx + bx + 1, 6 + by + 1, "I")
    for (bx, by), k in big.p.items():
        c.set(tx + bx, 6 + by, k)
    # a few caught notes trailing on the strip (one lime clean catch)
    for i, (nx, ny, k) in enumerate(((sx + 4, 15, "W"), (sx + 10, 12, "W"), (sx + strip_w - 14, 9, "L"), (sx + strip_w - 8, 6, "W"))):
        c.grid(nx, ny, [".###.", "#####", ".###."], {"#": k})
    im = c.image(PAL).convert("RGB").resize((W * S, H * S), Image.NEAREST)
    im = im.crop((0, 0, 1024, 500))
    im.save(STORE / "feature-graphic.png", optimize=True)


# ---------------------------------------------------------------------------------------------
# Palette + theme
# ---------------------------------------------------------------------------------------------
def build_palette() -> None:
    (ART / "assets").mkdir(parents=True, exist_ok=True)
    (ART / "assets/palette.json").write_text(json.dumps(
        {k: {"hex": h, "name": n} for k, h, n in PALETTE}, indent=1) + "\n", encoding="utf-8")
    lines = ["// Generated by art/tools/make_art.py (asset-art). Do not edit by hand.",
             "// Cable Harp 16-colour palette. Lime is for harness straps and UI accents only.",
             "import 'dart:ui';", "", "abstract final class ChPalette {"]
    names = {"N": "nightNavy", "n": "navyMid", "f": "fogBlue", "g": "duskGrey", "G": "greyLight",
             "S": "cableSilver", "W": "lampWhite", "L": "harnessLime", "O": "oatmeal", "o": "oatmealShade",
             "C": "charcoal", "B": "gloveBrown", "K": "skin", "k": "skinShade", "D": "beardDark", "I": "ink"}
    for k, h, n in PALETTE:
        lines.append(f"  /// {n}")
        lines.append(f"  static const Color {names[k]} = Color(0xFF{h[1:].upper()});")
    lines += ["", "  /// Letterbox colour around the 320 x 176 play field.",
              "  static const Color letterbox = nightNavy;", "}", ""]
    d = ART / "lib/theme"
    d.mkdir(parents=True, exist_ok=True)
    (d / "ch_palette.dart").write_text("\n".join(lines), encoding="utf-8")


def build_preview() -> None:
    sheets = ["halvard", "bridge", "props", "ui", "font", "bg_far"]
    ims = [Image.open(IMG / f"{s}.png") for s in sheets]
    w = max(i.width for i in ims) * 3 + 16
    h = sum(i.height * 3 + 12 for i in ims) + 8
    out = Image.new("RGBA", (w, h), px.rgba("#3A3F4A"))
    y = 8
    for i in ims:
        out.alpha_composite(i.resize((i.width * 3, i.height * 3), Image.NEAREST), (8, y))
        y += i.height * 3 + 12
    (ART / "design").mkdir(parents=True, exist_ok=True)
    out.save(ART / "design/preview.png", optimize=True)


def main() -> None:
    fr = build_halvard()
    check = hero_colour_check(fr)
    build_bridge()
    build_props()
    build_ui()
    build_font()
    bg_far().image(PAL).save(IMG / "bg_far.png", optimize=True)
    build_palette()
    ic = build_icon()
    build_feature(fr)
    build_preview()
    # every sprite uses only palette keys
    print(json.dumps({"hero_colour_check": check, "icon": ic["fg_max_radius_px"]}, indent=1))


if __name__ == "__main__":
    main()
