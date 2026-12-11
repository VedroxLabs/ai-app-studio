#!/usr/bin/env python3
"""Flyaway Ticket art build. Original work, studio asset-art, 2026-12-06. Pillow + stdlib, deterministic.

Every pixel is placed by code in this folder (px.py primitives, tove.py puppet). No third-party
art, fonts or references were traced. Outputs (relative to apps/flyaway-ticket/):

  art/assets/images/{tove,ticket,tells,street,districts,ui,font}.png + .json atlases
  art/assets/images/ticket_card_text.png   THE ONLY place the band name is drawn (own layer)
  art/assets/images/bg_sky.png, bg_far_<district>.png
  art/assets/ticket_text.json              band name + show time (for runtime text)
  art/assets/palette.json, art/lib/theme/ft_palette.dart, art/lib/theme/ft_ticket_text.dart
  art/assets/icon/icon-{foreground,background}-54.png
  art/android/app/src/main/res/mipmap-*/ic_launcher*.png + mipmap-anydpi-v26/ic_launcher.xml
  art/design/preview.png                   review sheet (not bundled)
  store/icon-512.png, store/feature-graphic.png

usage: python3 apps/flyaway-ticket/art/tools/make_art.py
"""
from __future__ import annotations

import json
import math
import random
import sys
from pathlib import Path

from PIL import Image

sys.path.insert(0, str(Path(__file__).resolve().parent))
import px  # noqa: E402
import tove  # noqa: E402
from px import Canvas  # noqa: E402

# ---------------------------------------------------------------------------------------------
# The fictional act on the ticket. Change it HERE ONLY (web check: research/characters.md).
# Fallback if ever needed: "MARROWLARK" (needs the same two web searches first).
# ---------------------------------------------------------------------------------------------
BAND_NAME = "QUILLFEN"
SHOW_TIME = "9 PM"

APP = Path(__file__).resolve().parents[2]
ART = APP / "art"
IMG = ART / "assets/images"
STORE = APP / "store"

PALETTE = [
    ("V", "#2B2140", "dusk violet (lead; letterbox, sky top)"),
    ("v", "#4A3766", "violet mid (far buildings, shade)"),
    ("P", "#7A3E6E", "plum (windbreaker block, awnings)"),
    ("p", "#F25C8A", "ticket pink (lead)"),
    ("q", "#B8406A", "pink dark (ticket border/perforation)"),
    ("c", "#F4E9D0", "lamp cream (ticket stub, canvas, lamps)"),
    ("T", "#5EC4C9", "sky teal (secondary; windbreaker block, glass)"),
    ("t", "#2F7F89", "teal dark (river, trams, collar)"),
    ("M", "#D9A52B", "mustard (windbreaker block, pencil, leaves; NEVER on the ticket)"),
    ("K", "#E3AE8B", "skin"),
    ("k", "#A9705A", "skin shade"),
    ("H", "#3E2A24", "hair dark brown"),
    ("X", "#8C8466", "cargo khaki"),
    ("R", "#8E5A4B", "brick"),
    ("s", "#77708A", "stone grey"),
    ("I", "#170F21", "ink (outlines)"),
]
PAL = {k: h for k, h, _ in PALETTE}
DISTRICTS = ["market", "tram", "arcade", "dock", "ferry"]


# ---------------------------------------------------------------------------------------------
# Tove
# ---------------------------------------------------------------------------------------------
def build_tove() -> list[list[tuple[str, Canvas]]]:
    rows, meta = tove.frames()
    names = [n for n, _ in rows[0]]
    cw = ch = tove.CELL
    im = Image.new("RGBA", (cw * len(names), ch * len(rows)), (0, 0, 0, 0))
    for r, row in enumerate(rows):
        for i, (_, c) in enumerate(row):
            im.alpha_composite(c.image(PAL), (i * cw, r * ch))
    info = {
        "cell": [cw, ch],
        "figure": "about 12 x 24 px upright (lanky adult); 32x32 cells so the lunge and vault fit",
        "facing": "right (flip horizontally for left)",
        "layout": "column = frame (see 'columns'); row = local wind level relative to facing: "
                  "row 0 = -2 (strong headwind) ... row 2 = 0 (calm) ... row 4 = +2 (strong tailwind). "
                  "Tote bag and windbreaker hem move with the row (gameplay tell, characters.md rule 2); "
                  "odd columns carry the flutter variant",
        "rows_wind": list(tove.WINDS),
        "columns": names,
        "frames": {n: {"col": i, **meta[n]} for i, n in enumerate(names)},
        "anchors": "feet = shoe soles on the lane surface; vault_hands = put the bollard / crate-stack top "
                   "here (two hands); reach_hand = lunge catch point (reach ring 1.5 tiles around it)",
        "animations": tove.ANIMS,
        "colour_rule": "teal / plum / mustard blocks; no red, no cap, hoodie, headphones or skates",
    }
    px.save_sheet(im, info, IMG, "tove")
    return rows


def tove_checks(rows) -> dict:
    keys = set()
    for row in rows:
        for _, c in row:
            keys |= c.keys()
    banned = {"R", "q"} & keys        # brick and pink-dark read as red accents on the hero
    assert not banned, banned
    return {"tove_keys": "".join(sorted(keys))}


# ---------------------------------------------------------------------------------------------
# Ticket [C3]: pink and cream, perforated stub, never gold / yellow, no face.
# ---------------------------------------------------------------------------------------------
def ticket_flip(i: int) -> Canvas:
    """In-game ticket, 12x8 cell, 8 flip frames (front pink, back cream)."""
    c = Canvas(12, 8)
    w = [10, 9, 6, 2, 2, 6, 9, 10][i]
    h = [6, 5, 4, 3, 3, 4, 5, 6][i]
    front = i in (0, 1, 2, 7)
    x0, y0 = (12 - w) // 2, (8 - h) // 2
    if w <= 2:
        c.rect(x0, y0, w, h, "q")
        c.set(x0, y0 + h // 2, "c")
        return c
    c.rect(x0, y0, w, h, "p" if front else "c")
    stub = max(2, w // 3)
    sx = x0 + w - stub
    if front:
        c.rect(sx, y0, stub, h, "c")
        for y in range(y0, y0 + h, 2):
            c.set(sx, y, "q")
        if h >= 5:
            c.hline(x0 + 1, sx - 2, y0 + 2, "c")
    else:
        c.rect(x0, y0, w - stub, h, "c")
        c.rect(sx, y0, stub, h, "p")
        for y in range(y0, y0 + h, 2):
            c.set(sx, y, "q")
    c.hline(x0, x0 + w - 1, y0 + h - 1, "q")
    return c


def ticket_card() -> Canvas:
    """64x28 card (Title, Results, fail screen). No text here: see ticket_card_text."""
    c = Canvas(64, 28)
    c.rect(1, 0, 62, 28, "p")
    c.rect(0, 1, 64, 26, "p")
    c.rect(46, 1, 17, 26, "c")
    c.rect(46, 0, 17, 1, "c")
    c.rect(46, 27, 17, 1, "c")
    for y in range(0, 28, 2):                # perforation
        c.set(45, y, "q")
    # notches at the tear line
    for y in (0, 27):
        c.set(45, y, None)
        c.set(44, y, None)
        c.set(46, y, None)
    # border line
    c.hline(2, 43, 1, "q")
    c.hline(2, 43, 26, "q")
    c.vline(1, 2, 25, "q")
    # wind-swirl print motif on the body (cream) and serial dashes on the stub
    for x in range(4, 42):
        y = 22 + 1.2 * math.sin(x * 0.45)
        if x % 7 != 6:
            c.set(x, y, "c")
    for i, y in enumerate(range(5, 24, 3)):
        c.hline(50, 50 + (8 if i % 2 else 5), y, "q")
    return c


def ticket_card_text() -> Canvas:
    """Own layer, drawn over ticket_card at (0, 0). The band name lives only here + ticket_text.json."""
    c = Canvas(64, 28)
    line1 = BAND_NAME
    line2 = f"· {SHOW_TIME}"
    x = 4 + max(0, (40 - len(line1) * 5) // 2)
    for ch in line1:
        g = px.glyph_canvas(ch, "V", shear=True)
        c.blit(g, x, 5)
        x += 5 if ch in "I" else 6
    x = 4 + max(0, (40 - len(line2) * 6) // 2)
    for ch in line2:
        c.blit(px.glyph_canvas(ch, "V", shear=True), x, 14)
        x += 6
    return c


def ticket_float(i: int) -> Canvas:
    """Fail screen: the ticket floating off on the river ."""
    c = Canvas(20, 10)
    c.blit(ticket_flip(0), 4, 0 + (1 if i == 1 else 0))
    for x in range(20):
        y = 7 + (1 if (x + i * 2) % 6 < 3 else 0)
        c.set(x, y, "T")
    c.hline(2 + i, 6 + i, 9, "c")
    return c


def splash(i: int) -> Canvas:
    c = Canvas(16, 10)
    drops = [[(7, 6), (8, 5), (6, 7), (9, 7)], [(5, 3), (10, 3), (7, 2), (8, 4), (4, 6), (11, 6)],
             [(3, 5), (12, 5), (6, 8), (9, 8)]][i]
    for x, y in drops:
        c.set(x, y, "c" if (x + y) % 2 else "T")
    c.hline(4 - i, 11 + i, 9, "T")
    return c


def build_ticket() -> None:
    frames = [(f"flip_{i}", ticket_flip(i)) for i in range(8)]
    frames += [(f"float_{i}", ticket_float(i)) for i in range(2)]
    frames += [(f"splash_{i}", splash(i)) for i in range(3)]
    frames += [("card", ticket_card())]
    im, rects = px.pack_free(frames, 128, PAL)
    keys = set()
    for n, c in frames:
        if n.startswith(("flip", "card")):
            keys |= c.keys()
    assert "M" not in keys, "ticket must never use mustard (no gold)"
    meta = {"frames": rects, "notes": {
        "flip": "in-game ticket, 12x8 cells, 8-frame flip (0 front ... 4 back ... 7); speed from wind magnitude",
        "card": "64x28 card for Title / Results / fail; draw ticket_card_text.png on top at the same origin",
        "float": "fail screen: ticket bobbing on the river, 2 frames at 2 fps",
        "splash": "ticket touching the river line, 3 frames at 10 fps",
        "colours": "pink #F25C8A + cream #F4E9D0 + pink dark #B8406A only; never gold or yellow; no face",
    }}
    px.save_sheet(im, meta, IMG, "ticket")
    txt = ticket_card_text()
    txt.image(PAL).save(IMG / "ticket_card_text.png", optimize=True)
    (ART / "assets").mkdir(parents=True, exist_ok=True)
    (ART / "assets/ticket_text.json").write_text(json.dumps(
        {"band": BAND_NAME, "time": SHOW_TIME, "line": f"{BAND_NAME} · {SHOW_TIME}",
         "note": "fictional act (web-checked, research/characters.md); change only in art/tools/make_art.py"},
        indent=1, ensure_ascii=False) + "\n", encoding="utf-8")


# ---------------------------------------------------------------------------------------------
# Wind tells: laundry, smoke, awning flap, leaves (drawn for wind blowing to +x; flip for -x)
# ---------------------------------------------------------------------------------------------
def laundry(state: int) -> Canvas:
    c = Canvas(32, 14)
    for x in range(32):
        c.set(x, 1 + (1 if 6 < x < 26 else 0), "c")
    push = [0, 2, 5, 4][state]
    short = [0, 0, 3, 2][state]
    for x0, w, h, k in ((3, 6, 9, "T"), (12, 8, 10, "c"), (23, 5, 7, "P")):
        top = 2 if 6 < x0 < 26 else 1
        hh = h - short
        poly = [(x0, top), (x0 + w, top), (x0 + w + push, top + hh), (x0 + push, top + hh)]
        if state >= 2:
            f = 1 if state == 2 else -1
            poly = [(x0, top), (x0 + w, top), (x0 + w + push, top + hh + f), (x0 + push + w // 2, top + hh - f),
                    (x0 + push, top + hh + f)]
        c.poly(poly, k)
        c.set(x0 + 1, top, "s")              # pegs
        c.set(x0 + w - 1, top, "s")
    return c


def smoke(state: int) -> Canvas:
    c = Canvas(14, 20)
    bend = [0.0, 0.25, 0.6, 0.7][state]
    for i in range(7):
        y = 18 - i * 2.6
        x = 2 + bend * (i ** 1.6) + (0.5 if (i + state) % 2 else 0)
        r = 0.9 + i * 0.25
        c.disc(x, y, r, "s" if i % 2 else "c")
    return c


def awning(state: int, colours: tuple[str, str]) -> Canvas:
    a, b = colours
    c = Canvas(24, 10)
    lift = [0, 2, 3][state]
    for x in range(24):
        k = a if (x // 3) % 2 == 0 else b
        edge = 6 - int(lift * x / 23)
        for y in range(1, edge + 1):
            c.set(x, y, k)
        if state == 2 and x % 4 == 0:
            c.set(x, edge + 1, k)
        elif state < 2 and x % 3 == 1:
            c.set(x, edge + 1, k)       # scallop
    c.hline(0, 23, 0, "s")
    return c


def leaves(state: int) -> Canvas:
    c = Canvas(10, 10)
    pts = [[(1, 8), (4, 9), (7, 8)], [(2, 6), (5, 7), (8, 5)], [(4, 3), (7, 5), (2, 2)], [(6, 1), (8, 3), (3, 4)]][state]
    for (x, y), k in zip(pts, ("M", "R", "P")):
        c.set(x, y, k)
        c.set(x + 1, y, k)
    return c


def build_tells() -> None:
    frames = [(f"laundry_{i}", laundry(i)) for i in range(4)]
    frames += [(f"smoke_{i}", smoke(i)) for i in range(4)]
    for name, cols in (("pink", ("p", "c")), ("teal", ("T", "c")), ("plum", ("P", "c"))):
        frames += [(f"awning_{name}_{i}", awning(i, cols)) for i in range(3)]
    frames += [(f"leaves_{i}", leaves(i)) for i in range(4)]
    im, rects = px.pack_free(frames, 160, PAL)
    meta = {"frames": rects, "notes": {
        "direction": "drawn for wind blowing toward +x; flip horizontally for -x",
        "laundry": "0 still, 1 sway, 2/3 snapping (alternate 8 fps) = gust coming (lead 1.0-2.0 s)",
        "smoke": "0 straight up, 1 slight bend, 2/3 strong bend (alternate); chimney updrafts: use smoke_0 stretched",
        "awning": "per colourway: 0 flat, 1 lifting, 2 flapping (tell)",
        "leaves": "leaves_0 resting -> 3 lifted; play 0..3 as the tell, then drift",
    }}
    px.save_sheet(im, meta, IMG, "tells")


# ---------------------------------------------------------------------------------------------
# Street life: faceless pedestrians, pigeons, tram, market cart
# ---------------------------------------------------------------------------------------------
def pedestrian(a: str, b: str, frame: int, tall: int = 0) -> Canvas:
    """Faceless two-tone figure (tone a: head + coat, tone b: legs + arms). No eyes, no mouth."""
    c = Canvas(10, 22)
    top = 2 - tall
    c.disc(5, top + 2.5, 2.2, a)
    c.poly([(2.5, top + 5), (7.5, top + 5), (8.2, 15), (1.8, 15)], a)
    sw = 1.6 if frame else -1.6
    c.capsule((4, 15), (4 + sw, 20.5), 0.9, b)
    c.capsule((6, 15), (6 - sw, 20.5), 0.9, b)
    c.capsule((7.2, top + 6.5), (7.6 - sw * 0.4, 13), 0.7, b)
    c.outline("I")
    return c


def pigeon(i: int) -> Canvas:
    """Faceless: no eye pixel, no beak colour accent."""
    c = Canvas(9, 8)
    if i in (0, 1):
        c.poly([(1, 4), (6, 3), (7, 6), (2, 7)], "s")
        hx, hy = (7, 2) if i == 0 else (8, 5)
        c.disc(hx, hy, 1.2, "s")
        c.hline(2, 5, 4, "v")
        c.set(4, 7, "v")
    else:
        c.poly([(2, 4), (7, 4), (6, 6), (3, 6)], "s")
        wy = 0 if i == 2 else 7
        c.line(4, 4, 1, wy, "v")
        c.line(5, 4, 8, wy, "v")
        c.disc(7.5, 4, 1.0, "s")
    return c


def tram() -> Canvas:
    c = Canvas(56, 28)
    c.rect(2, 8, 52, 16, "t")
    c.rect(2, 10, 52, 6, "c")
    for x in range(5, 52, 8):
        c.rect(x, 11, 6, 4, "T")
    c.rect(1, 23, 54, 2, "I")
    for x in (10, 18, 38, 46):
        c.disc(x, 25, 2.2, "s")
        c.set(x, 25, "I")
    c.hline(4, 51, 7, "s")
    c.line(24, 7, 30, 1, "s")       # pantograph
    c.line(30, 1, 34, 7, "s")
    c.hline(26, 34, 1, "s")
    c.rect(52, 17, 2, 2, "c")       # headlamp
    c.outline("I")
    return c


def cart(i: int) -> Canvas:
    c = Canvas(26, 18)
    c.rect(2, 8, 20, 6, "R")
    c.hline(2, 21, 8, "c")
    for x in (5, 11, 17):
        c.rect(x, 5, 4, 3, ["p", "T", "c"][(x // 6 + i) % 3])
    c.disc(6, 15, 2.2, "s")
    c.disc(18, 15, 2.2, "s")
    c.set(6 + (i % 2), 15, "I")
    c.set(18 + (i % 2), 15, "I")
    c.line(22, 10, 25, 7, "R")      # handle
    c.outline("I")
    return c


def build_street() -> None:
    frames = []
    tones = [("v", "P"), ("t", "s"), ("s", "v"), ("P", "X"), ("R", "s"), ("X", "t")]
    for n, (a, b) in enumerate(tones):
        frames += [(f"ped_{n}_{f}", pedestrian(a, b, f, tall=n % 2)) for f in range(2)]
    frames += [(f"pigeon_{i}", pigeon(i)) for i in range(4)]
    frames += [("tram", tram())]
    frames += [(f"cart_{i}", cart(i)) for i in range(2)]
    im, rects = px.pack_free(frames, 160, PAL)
    meta = {"frames": rects, "notes": {
        "pedestrians": "faceless two-tone (6 tone pairs x 2 walk frames, 4 fps); contact = 0.4 s stumble",
        "pigeons": "faceless; 0 stand, 1 peck, 2/3 flap when scattered",
        "tram": "Tram Depot only; no logo, number or operator name",
        "cart": "market cart, wheel frames 0/1",
    }}
    px.save_sheet(im, meta, IMG, "street")


# ---------------------------------------------------------------------------------------------
# District tile sets (8x8). Fictional; no landmark, no arcade cabinet, no marquee, no logo.
# ---------------------------------------------------------------------------------------------
SCHEMES = {
    #           wall  mortar trim  awning (a, b)   special
    "market": ("R", "k", "c", ("p", "c"), "stall"),
    "tram": ("s", "v", "c", ("T", "c"), "rail"),
    "arcade": ("c", "s", "P", ("P", "c"), "glass"),
    "dock": ("t", "v", "c", ("c", "T"), "mooring"),
    "ferry": ("v", "V", "s", ("p", "c"), "steps"),
}


def tiles_for(d: str) -> list[tuple[str, Canvas]]:
    wall, mortar, trim, (aw1, aw2), special = SCHEMES[d]
    out = []

    def t() -> Canvas:
        return Canvas(8, 8)

    w = t()
    w.rect(0, 0, 8, 8, wall)
    if d in ("market", "ferry", "tram"):
        w.hline(0, 7, 3, mortar)
        w.hline(0, 7, 7, mortar)
        w.vline(2, 0, 2, mortar)
        w.vline(6, 4, 6, mortar)
    elif d == "dock":
        for x in (0, 3, 6):
            w.vline(x, 0, 7, mortar)
    else:
        w.vline(0, 0, 7, mortar)
        w.hline(0, 7, 0, mortar)
    out.append(("wall", w))
    w2 = t()
    w2.blit(w, 0, 0)
    w2.set(4, 5, trim)
    w2.set(1, 1, mortar)
    out.append(("wall_alt", w2))
    for name, glass in (("window_lit", "c"), ("window_dark", "v")):
        win = t()
        win.rect(0, 0, 8, 8, wall)
        win.rect(1, 1, 6, 6, trim)
        win.rect(2, 2, 4, 5, glass)
        win.vline(4, 2, 6, trim)
        out.append((name, win))
    door = t()
    door.rect(0, 0, 8, 8, wall)
    door.rect(1, 1, 6, 7, trim)
    door.rect(2, 2, 4, 6, "V")
    door.set(5, 5, "c")
    out.append(("door", door))
    ledge = t()
    ledge.rect(0, 0, 8, 3, trim)
    ledge.hline(0, 7, 3, "I")
    out.append(("ledge", ledge))
    for name, x0, x1 in (("awning_l", 1, 7), ("awning_m", 0, 7), ("awning_r", 0, 6)):
        a = t()
        for x in range(x0, x1 + 1):
            k = aw1 if (x // 2) % 2 == 0 else aw2
            for y in range(1, 6):
                a.set(x, y, k)
            if x % 2 == 0:
                a.set(x, 6, k)
        a.hline(x0, x1, 0, "s")
        a.hline(x0, x1, 1, "I")
        out.append((name, a))
    roof_e = t()
    roof_e.rect(0, 2, 8, 6, "V")
    roof_e.hline(0, 7, 1, trim)
    roof_e.hline(0, 7, 0, "I")
    out.append(("roof_edge", roof_e))
    roof = t()
    roof.rect(0, 0, 8, 8, "V")
    roof.set(2, 3, "v")
    roof.set(6, 6, "v")
    out.append(("roof_fill", roof))
    ch_top = t()
    ch_top.rect(1, 2, 6, 6, "R" if d != "dock" else "s")
    ch_top.hline(0, 7, 1, "s")
    ch_top.rect(2, 1, 4, 1, "I")
    out.append(("chimney_top", ch_top))
    street = t()
    street.rect(0, 0, 8, 8, "v")
    street.set(1, 3, "s")
    street.set(5, 6, "s")
    out.append(("street", street))
    kerb = t()
    kerb.rect(0, 0, 8, 8, "v")
    kerb.rect(0, 0, 8, 2, "s")
    kerb.hline(0, 7, 0, "c")
    out.append(("kerb", kerb))
    bol_t = t()
    bol_t.rect(2, 2, 4, 6, "s")
    bol_t.rect(1, 1, 6, 2, "s")
    bol_t.hline(2, 5, 1, "c")
    bol_t.outline("I")
    out.append(("bollard_top", bol_t))
    bol_b = t()
    bol_b.rect(2, 0, 4, 8, "s")
    bol_b.hline(2, 5, 3, "v")
    bol_b.vline(1, 0, 7, "I")
    bol_b.vline(6, 0, 7, "I")
    out.append(("bollard_base", bol_b))
    crate = t()
    crate.rect(0, 0, 8, 8, "X")
    crate.hline(0, 7, 0, "c")
    crate.line(0, 7, 7, 0, "R")
    crate.vline(0, 0, 7, "I")
    crate.vline(7, 0, 7, "I")
    crate.hline(0, 7, 7, "I")
    out.append(("crate", crate))
    # lamp post: SCENERY ONLY, never interactive (spec C2)
    lt = t()
    lt.rect(2, 1, 4, 4, "c")
    lt.hline(1, 6, 0, "s")
    lt.vline(3, 5, 7, "s")
    lt.outline("I")
    out.append(("lamp_top_scenery", lt))
    lp = t()
    lp.vline(3, 0, 7, "s")
    lp.vline(4, 0, 7, "v")
    out.append(("lamp_pole_scenery", lp))
    sp = t()
    if special == "stall":
        for x in range(8):
            sp.vline(x, 0, 3, "p" if x % 4 < 2 else "c")
        sp.rect(0, 4, 8, 4, "R")
        sp.hline(0, 7, 4, "c")
    elif special == "rail":
        sp.rect(0, 0, 8, 8, "v")
        sp.hline(0, 7, 2, "s")
        sp.hline(0, 7, 3, "c")
        for x in (1, 5):
            sp.rect(x, 4, 2, 3, "R")
    elif special == "glass":
        sp.rect(0, 0, 8, 8, "T")
        sp.line(0, 7, 7, 0, "c")
        sp.hline(0, 7, 0, "P")
        sp.vline(0, 0, 7, "P")
    elif special == "mooring":
        sp.rect(0, 0, 8, 8, wall)
        for x in (0, 3, 6):
            sp.vline(x, 0, 7, mortar)
        sp.disc(4, 4, 2.0, "s")
        sp.disc(4, 4, 0.9, wall)
    else:  # steps
        for i in range(4):
            sp.rect(i * 2, 6 - i * 2, 8 - i * 2, 2, "s")
            sp.hline(i * 2, 7, 6 - i * 2, "c")
    out.append((special, sp))
    return out


def river(i: int) -> Canvas:
    c = Canvas(8, 8)
    c.rect(0, 0, 8, 8, "t")
    for x, y in ((1 + i, 2), (5 + i, 5), (3 + i, 7)):
        c.hline(x % 8, (x + 1) % 8 if (x + 1) % 8 > x % 8 else x % 8, y, "T")
    if i == 1:
        c.set(6, 1, "c")
    return c


def river_line() -> Canvas:
    c = Canvas(8, 8)
    for y in range(0, 8, 2):
        c.set(3, y, "c")
        c.set(4, y, "p")
    return c


def build_districts() -> None:
    frames = []
    names_per = None
    for d in DISTRICTS:
        ts = tiles_for(d)
        names_per = [n for n, _ in ts]
        frames += [(f"{d}/{n}", c) for n, c in ts]
    frames += [(f"river_{i}", river(i)) for i in range(3)] + [("river_line", river_line())]
    cols = len(names_per)
    im, rects = px.pack(frames, cols, PAL)
    meta = {"tile": [8, 8], "districts": DISTRICTS, "row_per_district": True, "tiles": names_per,
            "frames": rects,
            "district_names": {"market": "Market Row", "tram": "Tram Depot", "arcade": "Old Arcade Street",
                               "dock": "Dockside", "ferry": "Ferry Steps"},
            "notes": {
                "vault": "post vault starts only at bollard_top/bollard_base or a crate stack",
                "lamp": "lamp_*_scenery tiles are scenery only: no collision, no interaction (spec C2)",
                "arcade": "Old Arcade Street is a covered shopping gallery: glass roof tiles; no cabinets, marquees or logos",
                "river": "river_0..2 animate at 3 fps; river_line marks the escape line",
                "special": "market=stall, tram=rail, arcade=glass, dock=mooring, ferry=steps (last column)",
            }}
    px.save_sheet(im, meta, IMG, "districts")


# ---------------------------------------------------------------------------------------------
# Backgrounds: dry dusk sky, always clear + fictional far rooftops per district
# ---------------------------------------------------------------------------------------------
def bg_sky() -> Canvas:
    c = Canvas(320, 176)
    bands = [(0, "V"), (60, "v"), (104, "P"), (140, "q"), (162, "p")]
    for y in range(176):
        cur = [k for y0, k in bands if y >= y0][-1]
        nxt = [k for y0, k in bands if y0 > y]
        nb = [y0 for y0, k in bands if y0 > y]
        for x in range(320):
            k = cur
            if nb and nb[0] - y <= 4 and (x + y) % 2 == 0 and (nb[0] - y <= 2 or x % 4 == 0):
                k = nxt[0]
            c.set(x, y, k)
    rnd = random.Random(7)
    for _ in range(5):                       # thin dusk clouds (dry)
        cx, cy, w = rnd.randrange(320), rnd.randrange(20, 100), rnd.randrange(24, 60)
        for x in range(cx, cx + w):
            c.set(x % 320, cy, "P" if cy < 60 else "q")
            if (x - cx) % 3 and x - cx > 4 and x - cx < w - 4:
                c.set(x % 320, cy - 1, "P" if cy < 60 else "q")
    for _ in range(24):
        c.set(rnd.randrange(320), rnd.randrange(0, 50), "c" if rnd.random() < 0.3 else "s")
    return c


def bg_far(d: str) -> Canvas:
    rnd = random.Random(DISTRICTS.index(d) * 97 + 5)
    c = Canvas(320, 72)
    x = 0
    while x < 320:
        w = rnd.randrange(14, 34)
        h = rnd.randrange(24, 60)
        roof = rnd.choice(["flat", "flat", "gable", "step"])
        top = 72 - h
        c.rect(x, top, w, h, "v")
        if roof == "gable":
            c.poly([(x, top), (x + w / 2, top - 7), (x + w, top)], "v")
        elif roof == "step":
            c.rect(x + 3, top - 4, w - 6, 4, "v")
        if rnd.random() < 0.5:
            cx = x + rnd.randrange(2, max(3, w - 4))
            c.rect(cx, top - 6, 3, 6, "v")
        if d == "dock" and rnd.random() < 0.3:
            c.vline(x + w // 2, top - 18, top, "v")        # crane mast (generic)
            c.hline(x + w // 2 - 8, x + w // 2 + 3, top - 18, "v")
        for wy in range(top + 4, 70, 6):
            for wx in range(x + 2, x + w - 2, 5):
                if rnd.random() < 0.18:
                    c.rect(wx, wy, 2, 2, "c" if rnd.random() < 0.7 else "p")
        x += w + rnd.randrange(0, 4)
    return c


# ---------------------------------------------------------------------------------------------
# UI
# ---------------------------------------------------------------------------------------------
def ui_frames() -> list[tuple[str, Canvas]]:
    out = []

    def icon(name, rows, key="c"):
        c = Canvas(16, 16)
        c.grid(0, 0, rows, {"#": key})
        out.append((name, c))

    icon("btn_left", ["................", "................", "........#.......", ".......##.......",
                      "......###.......", ".....#########..", "....##########..", "...###########..",
                      "....##########..", ".....#########..", "......###.......", ".......##.......",
                      "........#.......", "................", "................", "................"])
    icon("btn_right", ["................", "................", ".......#........", ".......##.......",
                       ".......###......", "..#########.....", "..##########....", "..###########...",
                       "..##########....", "..#########.....", ".......###......", ".......##.......",
                       ".......#........", "................", "................", "................"])
    icon("btn_up", ["................", "................", ".......##.......", "......####......",
                    ".....######.....", "....########....", "...##########...", "..############..",
                    "......####......", "......####......", "......####......", "......####......",
                    "......####......", "................", "................", "................"])
    icon("btn_down", ["................", "................", "................", "......####......",
                      "......####......", "......####......", "......####......", "......####......",
                      "..############..", "...##########...", "....########....", ".....######.....",
                      "......####......", ".......##.......", "................", "................"])
    # lunge: an open reaching hand toward a ticket outline
    icon("btn_lunge", ["................", "..........#####.", "..........#...#.", "..........#####.",
                       "................", "...#.#.#........", "...#.#.#.#......", "...#.#.#.#......",
                       "...#######.#....", "...#########....", "...########.....", "....######......",
                       "....######......", ".....####.......", "................", "................"])
    icon("btn_pause", ["................", "................", "....###..###....", "....###..###....",
                       "....###..###....", "....###..###....", "....###..###....", "....###..###....",
                       "....###..###....", "....###..###....", "....###..###....", "....###..###....",
                       "....###..###....", "................", "................", "................"])
    icon("lock", ["................", "................", "......####......", ".....#....#.....",
                  ".....#....#.....", ".....#....#.....", "....########....", "....########....",
                  "....###..###....", "....###..###....", "....####.###....", "....########....",
                  "....########....", "................", "................", "................"], "s")
    for name, k1 in (("star_full", "p"), ("star_empty", "v")):
        s = Canvas(14, 12)
        s.grid(0, 0, ["......##......", ".....####.....", ".....####.....", "##############",
                      ".############.", "..##########..", "...########...", "...########...",
                      "..##########..", "..####..####..", ".###......###.", ".#..........#."], {"#": k1})
        out.append((name, s))
    # gap meter: a ticket glyph and a Tove-marker pip, plus bar segments
    gm = Canvas(8, 6)
    gm.blit(ticket_flip(0).__class__(8, 6), 0, 0)
    gm.rect(0, 1, 6, 4, "p")
    gm.rect(4, 1, 2, 4, "c")
    out.append(("gap_ticket", gm))
    pip = Canvas(5, 5)
    pip.grid(0, 0, [".TTT.", "TTTTT", "TTTTT", ".TTT.", "..T.."])
    out.append(("gap_tove", pip))
    for name, k in (("bar_fill", "p"), ("bar_empty", "v"), ("bar_river", "t")):
        b = Canvas(4, 4)
        b.rect(0, 0, 4, 4, k)
        b.hline(0, 3, 0, "c" if name != "bar_empty" else "s")
        out.append((name, b))
    wave = Canvas(8, 6)
    for x in range(8):
        wave.set(x, 2 + (1 if x % 4 < 2 else 0), "T")
        wave.set(x, 4 + (1 if (x + 2) % 4 < 2 else 0), "t")
    out.append(("river_icon", wave))
    # reach ring (1.5 tiles = 12 px radius), 2 frames: idle dashed / glowing
    for i in range(2):
        r = Canvas(27, 27)
        for a in range(96):
            th = 2 * math.pi * a / 96
            if i == 1 or a % 6 < 3:
                r.set(13.5 + 12 * math.cos(th), 13.5 + 12 * math.sin(th), "p" if i == 0 else "c")
        out.append((f"reach_ring_{i}", r))
    # gust-ghost marker: where a missed tell was (teal dashed ring + exclamation)
    gh = Canvas(15, 15)
    for a in range(48):
        th = 2 * math.pi * a / 48
        if a % 4 < 2:
            gh.set(7.5 + 6.5 * math.cos(th), 7.5 + 6.5 * math.sin(th), "T")
    gh.vline(7, 4, 8, "T")
    gh.set(7, 10, "T")
    out.append(("ghost_marker", gh))
    # map pin (ticket-stub shaped) and card panel 9-slice
    pin = Canvas(10, 14)
    pin.rect(1, 0, 8, 8, "p")
    pin.rect(5, 0, 4, 8, "c")
    for y in range(0, 8, 2):
        pin.set(5, y, "q")
    pin.poly([(3, 8), (7, 8), (5, 13)], "p")
    pin.outline("I")
    out.append(("map_pin", pin))
    panel = Canvas(24, 24)
    panel.rect(1, 1, 22, 22, "c")
    panel.hline(2, 21, 0, "V")
    panel.hline(2, 21, 23, "V")
    panel.vline(0, 2, 21, "V")
    panel.vline(23, 2, 21, "V")
    panel.hline(2, 21, 22, "q")
    out.append(("panel", panel))
    return out


def build_ui() -> None:
    im, rects = px.pack_free(ui_frames(), 160, PAL)
    meta = {"frames": rects, "notes": {
        "buttons": "16x16 glyphs for the side-gutter controls; draw at >= 3.5x inside >= 56 dp targets",
        "reach_ring": "radius 12 px = 1.5 tiles; frame 1 when the ticket is inside the ring",
        "ghost_marker": "gust-ghost replay: marks each tell the player missed",
        "panel": "9-slice, corners 8 px (Results card, offer sheets)",
        "gap": "gap meter shows TRUE distance (no rubber-banding): gap_tove pip -> gap_ticket",
    }}
    px.save_sheet(im, meta, IMG, "ui")


# ---------------------------------------------------------------------------------------------
# Font: "Ticket 5x7" (studio glyphs in the slanted cut, 6 px cells, 1 px tracking).
# ---------------------------------------------------------------------------------------------
def build_font() -> None:
    chars = list(px.GLYPHS.keys())
    frames = [(f"u{ord(ch):04X}", px.glyph_canvas(ch, "W", shear=True)) for ch in chars]
    im, rects = px.pack(frames, 16, {"W": "#FFFFFF"})
    meta = {"name": "Ticket 5x7 (slanted)", "cell": [6, 7], "advance": 6, "line_height": 9,
            "case": "upper case only: upper-case strings before drawing",
            "tint": "white source; tint at draw time (cream for text, pink for highlights)",
            "glyphs": {ch: rects[f"u{ord(ch):04X}"] for ch in chars}}
    px.save_sheet(im, meta, IMG, "font")


def big_text(c: Canvas, s: str, x: int, y: int, key: str, scale: int, shadow: str | None = None) -> None:
    for ch in s.upper():
        g = px.glyph_canvas(ch, key, shear=True)
        for (gx, gy), k in g.p.items():
            if shadow:
                c.rect(x + gx * scale + 1, y + gy * scale + 1, scale, scale, shadow)
        for (gx, gy), k in g.p.items():
            c.rect(x + gx * scale, y + gy * scale, scale, scale, key)
        x += 6 * scale


# ---------------------------------------------------------------------------------------------
# Icon [C2, C7]: pink ticket mid-flip on violet with three motion lines. No character, no vault.
# ---------------------------------------------------------------------------------------------
def icon_layers() -> tuple[Canvas, Canvas]:
    bg = Canvas(54, 54)
    for y in range(54):
        for x in range(54):
            d = (x - 27) ** 2 + (y - 27) ** 2
            k = "V"
            if d < 15 ** 2 and (x + y) % 2 == 0:
                k = "v" if d > 10 ** 2 else "V"
            if d < 10 ** 2:
                k = "v" if (x + y) % 2 == 0 else "V"
            bg.set(x, y, k)
    fg = Canvas(54, 54)
    # motion lines trailing down-left (cream, then teal tips)
    for i, (x0, y0, ln) in enumerate(((14, 31, 8), (15, 36, 9), (19, 40, 6))):
        for j in range(ln):
            fg.set(x0 + j, y0 - j * 0.45, "c" if j > 2 else "T")
    # ticket: tilted and foreshortened (mid-flip): a quad rotated about the centre
    ang = math.radians(-24)
    cx, cy = 30, 24

    def P(u, v):  # u along the ticket, v across (foreshortened by the flip)
        v *= 0.72
        return cx + u * math.cos(ang) - v * math.sin(ang), cy + u * math.sin(ang) + v * math.cos(ang)
    hw, hh, stub = 11.0, 6.5, 3.2
    fg.poly([P(-hw, -hh), P(hw, -hh), P(hw, hh), P(-hw, hh)], "p")
    fg.poly([P(hw - 2 * stub, -hh), P(hw, -hh), P(hw, hh), P(hw - 2 * stub, hh)], "c")
    for t in range(-6, 7, 2):
        fg.set(*P(hw - 2 * stub, t), "q")
    # printed lines on the body (no text) and the far edge of the flip in pink dark
    for t in range(-9, 2):
        fg.set(*P(t, -2.5), "c")
        fg.set(*P(t, 1.5), "c")
    for t in range(-11, 11):
        fg.set(*P(t + 0.5, hh + 0.4), "q")
    fg.outline("I")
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
    comp.crop((9, 9, 45, 45)).resize((512, 512), Image.NEAREST).convert("RGB").save(STORE / "icon-512.png")
    far = max(math.hypot(x + 0.5 - 27, y + 0.5 - 27) for (x, y) in fg.p)
    return {"mipmaps": files, "fg_max_radius_px": round(far, 2)}


# ---------------------------------------------------------------------------------------------
# Feature graphic: full-bleed Market Row at dusk; the title is printed ON a big ticket in the
# centre that is blowing away over laundry lines; Tove small at lower left, running (not
# vaulting). Not the dark-ground / text-left / picture-right layout.
# ---------------------------------------------------------------------------------------------
def build_feature(rows) -> None:
    W, H, S = 256, 125, 4
    c = Canvas(W, H)
    sky = bg_sky()
    for (x, y), k in sky.p.items():
        if x < W and y < H:
            c.set(x, y, k)
    far = bg_far("market")
    for (x, y), k in far.p.items():
        if x < W:
            c.set(x, y + 34, k)
    ts = dict(tiles_for("market"))
    # building fronts, awning lane, street
    for bx, bw, bh in ((0, 56, 64), (60, 48, 72), (176, 40, 60), (220, 36, 70)):
        top = 112 - bh
        for ty in range(top, 104, 8):
            for tx in range(bx, bx + bw, 8):
                key = "wall"
                if (ty - top) // 8 % 2 == 1 and (tx - bx) // 8 % 2 == 1:
                    key = "window_lit" if (tx + ty) % 3 else "window_dark"
                c.blit(ts[key], tx, ty)
        for tx in range(bx, bx + bw, 8):
            c.blit(ts["roof_edge"], tx, top - 8)
        for tx in range(bx, bx + bw, 8):
            c.blit(ts["awning_m"], tx, 80)
    for tx in range(0, W, 8):
        c.blit(ts["kerb"], tx, 104)
        c.blit(ts["street"], tx, 112)
        c.blit(ts["street"], tx, 120)
    c.blit(ts["bollard_top"], 140, 96)
    c.blit(ts["crate"], 150, 96)
    c.blit(ts["crate"], 158, 96)
    c.blit(ts["crate"], 154, 88)
    # laundry lines strung across (snapping = gust)
    c.blit(laundry(2), 110, 70)
    c.blit(laundry(3), 142, 76)
    c.blit(smoke(2), 70, 2)
    c.blit(leaves(3), 190, 70)
    for i, (a, b, x) in enumerate((("v", "P", 196), ("t", "s", 30))):
        c.blit(pedestrian(a, b, i), x, 83)
    c.blit(pigeon(2), 120, 40)
    c.blit(pigeon(3), 132, 34)
    # Tove sprinting at lower left (wind +2 row = tailwind)
    tv = [cv for n, cv in rows[4] if n == "sprint_1"][0]
    c.blit(tv, 40, 104 - 31 + 0)
    # the big ticket with the title: card scaled 2x, tilted look via offset rows
    card = Canvas(156, 50)
    card.rect(2, 0, 152, 50, "p")
    card.rect(0, 2, 156, 46, "p")
    card.rect(118, 0, 38, 50, "c")
    card.rect(118, 0, 36, 2, "c")
    for y in range(0, 50, 3):
        card.rect(116, y, 2, 2, "q")
    card.hline(4, 112, 3, "q")
    card.hline(4, 112, 46, "q")
    for x in range(6, 110):
        y = 41 + 1.5 * math.sin(x * 0.25)
        if x % 9 != 8:
            card.set(x, y, "c")
    big_text(card, "FLYAWAY", 10, 6, "V", 2)
    big_text(card, "TICKET", 22, 24, "V", 2)
    for i, y in enumerate(range(8, 42, 5)):
        card.hline(124, 124 + (20 if i % 2 else 12), y, "q")
    card.outline("I")
    # skew: shift each row so the ticket leans as if caught by the wind
    ox, oy = 50, -6
    for (x, y), k in card.p.items():
        c.set(ox + x, oy + y - x // 14 + 10, k)
    # motion lines behind the ticket
    for i, (x0, y0, ln) in enumerate(((22, 30, 22), (18, 40, 28), (26, 50, 18))):
        for j in range(ln):
            c.set(x0 + j, y0 - j * 0.3, "c" if j > 4 else "T")
    im = c.image(PAL).convert("RGB").resize((W * S, H * S), Image.NEAREST).crop((0, 0, 1024, 500))
    im.save(STORE / "feature-graphic.png", optimize=True)


# ---------------------------------------------------------------------------------------------
def build_palette() -> None:
    (ART / "assets").mkdir(parents=True, exist_ok=True)
    (ART / "assets/palette.json").write_text(json.dumps(
        {k: {"hex": h, "name": n} for k, h, n in PALETTE}, indent=1) + "\n", encoding="utf-8")
    names = {"V": "duskViolet", "v": "violetMid", "P": "plum", "p": "ticketPink", "q": "pinkDark",
             "c": "lampCream", "T": "skyTeal", "t": "tealDark", "M": "mustard", "K": "skin", "k": "skinShade",
             "H": "hairBrown", "X": "cargoKhaki", "R": "brick", "s": "stoneGrey", "I": "ink"}
    lines = ["// Generated by art/tools/make_art.py (asset-art). Do not edit by hand.",
             "// Flyaway Ticket 16-colour palette. Mustard is never used on the ticket.",
             "import 'dart:ui';", "", "abstract final class FtPalette {"]
    for k, h, n in PALETTE:
        lines.append(f"  /// {n}")
        lines.append(f"  static const Color {names[k]} = Color(0xFF{h[1:].upper()});")
    lines += ["", "  /// Letterbox colour around the 320 x 176 play field.",
              "  static const Color letterbox = duskViolet;", "}", ""]
    d = ART / "lib/theme"
    d.mkdir(parents=True, exist_ok=True)
    (d / "ft_palette.dart").write_text("\n".join(lines), encoding="utf-8")
    (d / "ft_ticket_text.dart").write_text(
        "// Generated by art/tools/make_art.py (asset-art). Do not edit by hand.\n"
        "// The fictional act printed on the ticket (web-checked; see research/characters.md).\n"
        "// To change it, edit BAND_NAME in art/tools/make_art.py and re-run; never hard-code it elsewhere.\n\n"
        f"const String kTicketBand = '{BAND_NAME}';\n"
        f"const String kTicketTime = '{SHOW_TIME}';\n"
        f"const String kTicketLine = '{BAND_NAME} · {SHOW_TIME}';\n", encoding="utf-8")


def build_preview() -> None:
    sheets = ["tove", "ticket", "ticket_card_text", "tells", "street", "districts", "ui", "font", "bg_sky",
              "bg_far_market"]
    ims = [Image.open(IMG / f"{s}.png") for s in sheets]
    sc = 2
    w = max(i.width for i in ims) * sc + 16
    h = sum(i.height * sc + 10 for i in ims) + 8
    out = Image.new("RGBA", (w, h), px.rgba("#5A5466"))
    y = 8
    for i in ims:
        out.alpha_composite(i.resize((i.width * sc, i.height * sc), Image.NEAREST), (8, y))
        y += i.height * sc + 10
    (ART / "design").mkdir(parents=True, exist_ok=True)
    out.save(ART / "design/preview.png", optimize=True)


def main() -> None:
    rows = build_tove()
    chk = tove_checks(rows)
    build_ticket()
    build_tells()
    build_street()
    build_districts()
    bg_sky().image(PAL).save(IMG / "bg_sky.png", optimize=True)
    for d in DISTRICTS:
        bg_far(d).image(PAL).save(IMG / f"bg_far_{d}.png", optimize=True)
    build_ui()
    build_font()
    build_palette()
    ic = build_icon()
    build_feature(rows)
    build_preview()
    print(json.dumps({"checks": chk, "icon_fg_max_radius_px": ic["fg_max_radius_px"]}, indent=1))


if __name__ == "__main__":
    main()
