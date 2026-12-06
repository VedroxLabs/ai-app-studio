"""Boiler Shift pixel art: palette, Ebba Fenwick frames, 8x8 tiles, hazards, UI glyphs, 5x7 font.

Original work, studio (asset-art), 2026-12-06. Every pixel is placed by this file: parts are
hand-drawn as ASCII grids or plotted with small integer rules below. No reference images, no
third-party sprites, no tracing. Imported by make_art.py.
"""
from __future__ import annotations

import math

# ---------------------------------------------------------------- 16-colour palette
PALETTE: dict[str, tuple[str, str]] = {
    # key: (hex, name)
    "K": ("#16161D", "soot"),
    "I": ("#2B2B36", "iron"),
    "C": ("#4D4F57", "slate (coat)"),
    "c": ("#6E7383", "slate light"),
    "H": ("#A7A9B0", "ash (hair, steel)"),
    "W": ("#E8E4DA", "steam white"),
    "D": ("#7A3B1A", "copper dark"),
    "R": ("#C26A2E", "copper"),
    "r": ("#E39A5B", "copper light"),
    "S": ("#D9A07A", "skin"),
    "s": ("#A86A4C", "skin shade"),
    "O": ("#F07A1A", "safety orange (gauntlets)"),
    "T": ("#3FA7A0", "gauge teal (gauge faces only)"),
    "t": ("#23615D", "teal dark (gauge faces only)"),
    "X": ("#C9302C", "alarm red (gauge red zone, needle tip only)"),
    "Y": ("#F2D45C", "spark yellow (sparks, lamps, stars)"),
}
assert len(PALETTE) == 16


def rgba(key: str) -> tuple[int, int, int, int]:
    h = PALETTE[key][0].lstrip("#")
    return int(h[0:2], 16), int(h[2:4], 16), int(h[4:6], 16), 255


class Grid:
    """A w x h grid of palette keys ('.' = transparent)."""

    def __init__(self, w: int, h: int) -> None:
        self.w, self.h = w, h
        self.px = [["."] * w for _ in range(h)]

    def set(self, x: int, y: int, k: str) -> None:
        if 0 <= x < self.w and 0 <= y < self.h and k != ".":
            self.px[y][x] = k

    def get(self, x: int, y: int) -> str:
        return self.px[y][x] if 0 <= x < self.w and 0 <= y < self.h else "."

    def blit(self, art: str, ox: int, oy: int) -> None:
        for y, row in enumerate(art.strip("\n").split("\n")):
            for x, k in enumerate(row):
                self.set(ox + x, oy + y, k)

    def rect(self, x0: int, y0: int, x1: int, y1: int, k: str) -> None:
        for y in range(y0, y1 + 1):
            for x in range(x0, x1 + 1):
                self.set(x, y, k)

    def line(self, x0: int, y0: int, x1: int, y1: int, k: str) -> None:
        n = max(abs(x1 - x0), abs(y1 - y0), 1)
        for i in range(n + 1):
            self.set(round(x0 + (x1 - x0) * i / n), round(y0 + (y1 - y0) * i / n), k)

    def outline(self, k: str = "K") -> None:
        """Add a 1-px outline (4-neighbour) round every filled pixel."""
        add = []
        for y in range(self.h):
            for x in range(self.w):
                if self.px[y][x] == "." and any(
                    self.get(x + dx, y + dy) not in (".", k) for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1))
                ):
                    add.append((x, y))
        for x, y in add:
            self.px[y][x] = k

    def copy(self) -> "Grid":
        g = Grid(self.w, self.h)
        g.px = [row[:] for row in self.px]
        return g

    def rows(self) -> list[str]:
        return ["".join(r) for r in self.px]


# ---------------------------------------------------------------- Ebba Fenwick (16 x 24, facing right)
# Older engineer: grey bob, round spectacles, knee-length slate coat, orange gauntlets, copper
# wrench carried over the shoulder, tea flask on the belt, brown boots. No hat or cap of any kind,
# no moustache, no overalls, no goggles, no bandana, no red, no blue.

HEAD_SIDE = """
..HHHH.
.HHHHHH
cHHHHHHH
cHHSIWS.
cHHSSSSS
cHcSSSs.
.c.sSs..
"""
HEAD_SIDE_NOGLINT = HEAD_SIDE.replace("SIWS", "SIIS")
HEAD_BACK = """
..HHHH..
.HHHHHH.
HHHHHHHH
HHHHHHHH
cHHHHHHc
.cHHHHc.
..sSSs..
"""

WRENCH_SHOULDER = [  # open-end jaw (a U opening up and back) above and behind the head, shaft down to the shoulder
    (1, 0, "R"), (4, 0, "R"), (1, 1, "r"), (4, 1, "R"), (1, 2, "R"), (2, 2, "r"), (3, 2, "R"), (4, 2, "R"),
    (3, 3, "R"), (4, 3, "D"), (4, 4, "R"), (5, 4, "D"), (5, 5, "R"), (6, 6, "R"), (7, 7, "R"),
]
WRENCH_SHOULDER_FRONT = [(10, 10, "R"), (11, 11, "R")]  # handle across the collar into the hand


def coat(g: Grid, x0: int, top: int, hem: int, flare: int, sway: int) -> None:
    """Knee-length coat: shoulders x0..x0+6, straight to the waist, then flaring to the hem."""
    for y in range(top, hem + 1):
        grow = 0 if y < top + 5 else min(flare, (y - top - 4 + 1) // 2)
        sh = sway if y >= hem - 2 else 0
        for x in range(x0 - grow + sh, x0 + 7 + grow + sh):
            g.set(x, y, "C")
        g.set(x0 + 6 + grow + sh, y, "c")  # lit front edge
    g.set(x0, top, "c")
    for x in range(x0, x0 + 7):  # belt
        g.set(x, top + 5, "D")
    g.set(x0 + 4, top + 5, "r")  # buckle


def flask(g: Grid, x: int, y: int) -> None:
    g.set(x, y, "R")
    g.rect(x - 1, y + 1, x, y + 3, "W")
    g.set(x - 1, y + 3, "H")


def leg(g: Grid, x: int, lift: int, bottom: int = 22) -> None:
    for y in (bottom - 2 - lift, bottom - 1 - lift):
        g.set(x, y, "I")
        g.set(x + 1, y, "I")
    for dx in range(3):
        g.set(x + dx, bottom - lift, "D")


def arm_hold_shoulder(g: Grid, dy: int) -> None:
    # front sleeve down from the shoulder, forearm up, gauntlet on the handle at the collar
    g.set(11, 11 + dy, "C")
    g.set(12, 12 + dy, "C")
    g.set(12, 13 + dy, "c")
    g.set(12, 11 + dy, "O")
    g.set(13, 11 + dy, "O")
    g.set(13, 12 + dy, "D")


def ebba_side(dy: int = 0, legs=((6, 0), (9, 0)), flare: int = 1, sway: int = 0, lean: int = 0,
              glint: bool = True, wrench: bool = True) -> Grid:
    g = Grid(16, 24)
    if wrench:
        for x, y, k in WRENCH_SHOULDER:
            g.set(x + lean, y + dy, k)
    hem = 19 + (1 if dy > 0 else 0)
    for x, lift in legs:
        leg(g, x, lift)
    coat(g, 5 + lean, 10 + dy, min(hem, 19), flare, sway)
    flask(g, 5 + lean - 1, 15 + dy)
    g.blit(HEAD_SIDE if glint else HEAD_SIDE_NOGLINT, 5 + lean, 3 + dy)
    if wrench:
        for x, y, k in WRENCH_SHOULDER_FRONT:
            g.set(x + lean, y + dy, k)
        arm_hold_shoulder(g, dy) if lean == 0 else None
        if lean:
            for x, y, k in ((11 + lean, 11 + dy, "C"), (12 + lean, 12 + dy, "O"), (12 + lean, 11 + dy, "O")):
                g.set(x, y, k)
    g.outline()
    return g


# Crank pose (revised after QA attempt 1): Ebba stands beside the valve (to its left when facing
# right) and reaches down with both gauntlets; the wrench runs diagonally down from her hands and
# its open jaw sits on the valve nut at knee height. Jaw centre is pixel (15, 20) of every crank
# frame (the nut shows through the open jaw), and the shaft and head (x 11-15) are identical in
# all four frames. The wrench is drawn after the body outline so it covers as little of the
# valve wheel as possible; only her body shifts (push, pull) and only the valve wheel turns.
CRANK_HANDLE = [(9, 15, "R"), (10, 16, "R")]  # under the gauntlets
CRANK_WRENCH = [(11, 17, "R"), (12, 18, "R"), (13, 19, "R"), (13, 20, "D"), (13, 21, "R"),
                (14, 19, "R"), (14, 21, "R"), (15, 19, "r"), (15, 21, "r")]
CRANK_JAW = (15, 20)


def ebba_crank(shift: int) -> Grid:
    g = Grid(16, 24)
    leg(g, 3 + shift, 0)
    leg(g, 6 + shift, 0)
    coat(g, 2 + shift, 10, 19, 1, 0)
    flask(g, 1 + shift, 15)
    g.blit(HEAD_SIDE, 2 + shift, 3)
    # both arms reach forward and down, both gauntlets on the handle
    for y in (11, 12, 13):
        g.set(8 + shift, y, "C")
    g.set(9 + shift, 13, "C")
    g.outline()
    for x, y, k in CRANK_HANDLE:
        g.set(x, y, k)
    g.set(8 + shift, 14, "O")
    g.set(9 + shift, 14, "O")
    g.set(9 + shift, 15, "O")
    for x, y, k in CRANK_WRENCH:
        g.set(x, y, k)
    return g


def ebba_climb(phase: int) -> Grid:
    """Back view on a ladder: wrench strapped across the back, hands alternate."""
    g = Grid(16, 24)
    up_l = phase in (0, 1)
    leg(g, 5, 2 if up_l else 0)
    leg(g, 9, 0 if up_l else 2)
    for y in range(10, 20):
        grow = 0 if y < 15 else (y - 14 + 1) // 2
        for x in range(4 - min(grow, 1), 12 + min(grow, 1)):
            g.set(x, y, "C")
    g.set(7, 10, "c")
    g.set(8, 10, "c")
    g.line(4, 17, 11, 11, "R")  # wrench strapped diagonally across the back
    g.set(11, 10, "r")
    g.set(12, 11, "r")
    g.set(4, 18, "D")
    g.blit(HEAD_BACK, 4, 3)
    lh, rh = (6, 9) if up_l else (9, 6)  # hand heights
    for x, hy in ((3, lh), (12, rh)):
        g.set(x, hy + 1, "C")
        g.set(x, hy + 2, "C")
        g.set(x, hy, "O")
    if phase in (1, 3):  # mid-reach: shift hands one pixel towards each other
        g.set(3, lh - 1, "O")
        g.set(12, rh - 1, "O")
    g.outline()
    return g


def ebba_frames() -> dict[str, list[Grid]]:
    stance = [(9, 0), (7, 0), (5, 0)]
    swing = [(4, 1), (6, 2), (8, 1)]
    run = []
    for i in range(6):
        a = (stance + swing)[i]
        b = (stance + swing)[(i + 3) % 6]
        run.append(ebba_side(dy=1 if i in (1, 4) else 0, legs=(a, b), flare=1, sway=-1 if i % 3 == 0 else 0))
    return {
        "idle": [ebba_side(), ebba_side(dy=1), ebba_side(), ebba_side(glint=False)],
        "run": run,
        "climb": [ebba_climb(i) for i in range(4)],
        "jump": [
            ebba_side(legs=((6, 2), (9, 2)), flare=2, sway=0),  # rise: knees tucked
            ebba_side(legs=((5, 0), (9, 1)), flare=2, sway=-1),  # fall: legs reach down
            ebba_side(dy=1, legs=((5, 0), (10, 0)), flare=1),  # land
        ],
        "crank": [ebba_crank(0), ebba_crank(-1), ebba_crank(-1), ebba_crank(0)],
        "stagger": [
            ebba_side(lean=-1, legs=((7, 0), (10, 0)), sway=-1, glint=False),
            ebba_side(lean=-2, dy=1, legs=((7, 0), (10, 0)), sway=-1, glint=False),
        ],
        "hop": [
            ebba_side(legs=((6, 1), (8, 1)), flare=3, sway=0),
            ebba_side(legs=((6, 2), (8, 2)), flare=3, sway=1),
        ],
    }


# ---------------------------------------------------------------- 8 x 8 tiles
def tile(art: str) -> Grid:
    g = Grid(8, 8)
    g.blit(art, 0, 0)
    return g


TILES_ART: dict[str, str] = {
    "catwalk_l": "\nHHHHHHHH\nccCcCcCc\nKCKCKCKC\nIIIIIIII\n.I......\n.I......\n.II.....\n..I.....",
    "catwalk_m": "\nHHHHHHHH\nCcCcCcCc\nKCKCKCKC\nIIIIIIII\n........\n........\n........\n........",
    "catwalk_r": "\nHHHHHHHH\nCcCcCcCc\nCKCKCKCK\nIIIIIIII\n......I.\n......I.\n.....II.\n.....I..",
    "catwalk_post": "\nHHHHHHHH\nCcCcCcCc\nKCKCKCKC\nIIIIIIII\n...II...\n...II...\n...II...\n...II...",
    "ladder": "\n.H....H.\n.HHHHHH.\n.c....c.\n.H....H.\n.H....H.\n.HHHHHH.\n.c....c.\n.H....H.",
    "ladder_top": "\n........\n.HHHHHH.\n.H....H.\n.H....H.\n.HHHHHH.\n.c....c.\n.H....H.\n.H....H.",
    "wall_panel": "\nIIIIIIII\nIcIIIIcI\nIIIIIIII\nIIIIIIII\nIIIIIIII\nIIIIIIII\nIcIIIIcI\nKKKKKKKK",
    "wall_plain": "\nIIIIIIIK\nIIIIIIIK\nIIIIIIIK\nIIIIIIIK\nIIIIIIIK\nIIIIIIIK\nIIIIIIIK\nKKKKKKKK",
    "boiler_shell": "\nDRRRRRRD\nRrRRRRRR\nRRRRRRRR\nRRRRRRRR\nDDDDDDDD\nRRrRRRrR\nRRRRRRRR\nDDDDDDDD",
    "boiler_rivets": "\nRRRRRRRR\nRrRRrRRr\nRRRRRRRR\nDDDDDDDD\nRRRRRRRR\nRRRRRRRR\nRrRRrRRr\nDDDDDDDD",
    "chute_hatch": "\nHHH..HHH\nCcK..KcC\nKCK..KCK\nIII..III\n..I..I..\n..I..I..\n..I..I..\n..I..I..",
    "chute_wall": "\n..I..I..\n..c..c..\n..I..I..\n..I..I..\n..I..I..\n..c..c..\n..I..I..\n..I..I..",
    "vent_floor_closed": "\nHHHHHHHH\nCIcIcIcC\nCIcIcIcC\nIIIIIIII\n........\n........\n........\n........",
    "vent_floor_open": "\nHHHHHHHH\nCKcKcKcC\nCKWKWKcC\nIIIIIIII\n........\n........\n........\n........",
    "vent_wall_r": "\nIIIII...\nIcHHc...\nIHKKH...\nIHKKHW..\nIHKKH...\nIcHHc...\nIIIII...\nKKKKK...",
    "fuse_idle": "\n.IIIIII.\n.IHHHHI.\n.IHIIHI.\n.IHKRHI.\n.IHKRHI.\n.IHHHHI.\n.IIIIII.\n..I..I..",
    "fuse_telegraph": "\n.IIIIII.\n.IHYYHI.\n.IHIIHI.\n.IHKRHI.\n.IHKRHI.\n.IHHHHI.\n.IIIIII.\n..I..I..",
    "fuse_spark": "\nY.IIII.Y\n.IHYYHI.\nYIHIIHIY\n.IHKRHI.\n.IHKRHI.\nWIHHHHIW\n.IIIIII.\nY.I..I.Y",
}


def belt_frames() -> list[Grid]:
    """Conveyor belt: moving tread with coal texture on top. Coal is texture only."""
    out = []
    for f in range(4):
        g = Grid(8, 8)
        coal = "..KI.K..KI.K..IK"
        for x in range(8):
            g.set(x, 0, coal[(x + 2 * f) % 16] if coal[(x + 2 * f) % 16] != "." else ".")
            g.set(x, 1, "I" if (x + 2 * f) % 4 else "c")
            g.set(x, 2, "C")
            g.set(x, 3, "I")
            g.set(x, 4, "I" if (x - 2 * f) % 4 else "c")
        g.rect(0, 5, 7, 5, "K")
        out.append(g)
    return out


def valve_frames() -> list[Grid]:
    """Copper valve wheel (8x8), four spokes; 4 frames = 0, 22.5, 45, 67.5 degrees."""
    out = []
    for f in range(4):
        g = Grid(8, 8)
        for y in range(8):
            for x in range(8):
                d = math.hypot(x - 3.5, y - 3.5)
                if 2.6 <= d <= 3.7:
                    g.set(x, y, "R" if (x + y) % 5 else "r")
        for k in range(4):
            a = math.radians(f * 22.5 + k * 90)
            for r in (1.2, 2.0):
                g.set(round(3.5 + r * math.cos(a)), round(3.5 + r * math.sin(a)), "D")
        g.rect(3, 3, 4, 4, "H")  # nut (the wrench seats here)
        out.append(g)
    return out


def gauge_frames() -> dict[str, list[Grid]]:
    """16x16 pressure gauge: copper bezel, steam-white dial, teal safe arc, red zone at 80-100 %.
    needle_00 .. needle_10 = 0 .. 100 % in 10 % steps; cracked + burst variants at 100 %."""
    def base() -> Grid:
        g = Grid(16, 16)
        for y in range(16):
            for x in range(16):
                d = math.hypot(x - 7.5, y - 7.5)
                if d <= 7.6:
                    g.set(x, y, "D" if x + y > 17 else ("r" if x + y < 11 else "R"))
                if d <= 5.9:
                    g.set(x, y, "W")
        for p in range(0, 101, 4):  # dial arc
            a = math.radians(225 - 2.7 * p)
            x, y = round(7.5 + 5.0 * math.cos(a)), round(7.5 - 5.0 * math.sin(a))
            g.set(x, y, "X" if p >= 80 else ("T" if p <= 50 else "t"))
        return g

    def needle(g: Grid, p: float) -> None:
        a = math.radians(225 - 2.7 * p)
        for r in (1, 2, 3, 4):
            g.set(round(7.5 + r * math.cos(a)), round(7.5 - r * math.sin(a)), "K" if r < 4 else "X")
        g.rect(7, 7, 8, 8, "I")

    needles = []
    for i in range(11):
        g = base()
        needle(g, i * 10)
        needles.append(g)
    cracked = base()
    needle(cracked, 100)
    for x, y in ((4, 4), (5, 5), (5, 6), (6, 6), (9, 4), (10, 5), (10, 6), (11, 7)):
        cracked.set(x, y, "c")
    burst = cracked.copy()
    for x, y in ((7, 1), (8, 1), (7, 0), (2, 3), (13, 3), (1, 7), (14, 7)):
        burst.set(x, y, "W")
    return {"needle": needles, "cracked": [cracked], "burst": [burst]}


def jet_frames() -> dict[str, list[Grid]]:
    """Steam jets: horizontal (wall vents, valve heads) and upward (floor vents). Faceless."""
    h, v = [], []
    for f in range(3):
        g = Grid(8, 8)
        for x in range(8):
            w = 1 + ((x + f) % 3 == 0) + (x > 4)
            for y in range(4 - w, 4 + w):
                g.set(x, y, "W" if (x + y + f) % 4 else "H")
        g.set((f * 3) % 8, 1, "W")
        h.append(g)
        gv = Grid(8, 8)
        for y in range(8):
            w = 1 + ((y + f) % 3 == 0) + (y < 3)
            for x in range(4 - w, 4 + w):
                gv.set(x, y, "W" if (x + y + f) % 4 else "H")
        v.append(gv)
    return {"jet_h": h, "jet_v": v}


def soot_frames() -> list[Grid]:
    """Drifting soot cloud, 16x8, two frames. Deliberately faceless: no paired dots, no mouth."""
    out = []
    for f in range(2):
        g = Grid(16, 8)
        for cx, cy, r in ((4, 4, 3.2), (8, 3, 3.6), (12, 4, 3.0)):
            for y in range(8):
                for x in range(16):
                    if math.hypot(x - cx - (f if cx == 8 else 0), (y - cy) * 1.2) <= r:
                        g.set(x, y, "I")
        for x in range(1, 15):  # lit top rim, irregular so it never reads as eyes
            for y in range(8):
                if g.get(x, y) == "I":
                    if (x + f) % 3:
                        g.set(x, y, "C")
                    break
        out.append(g)
    return out


def spark_frames() -> list[Grid]:
    arts = [
        "\n........\n...Y....\n..YWY...\n...Y....\n........\n........\n........\n........",
        "\n..Y.....\n.Y.Y..Y.\n...W.Y..\n..Y.W...\n.Y......\n....Y...\n........\n........",
        "\nY.......\n......Y.\n........\n..Y.....\n.....Y..\n........\n.Y....Y.\n........",
    ]
    return [tile(a) for a in arts]


def puff_frames() -> list[Grid]:
    arts = [
        "\n........\n..WW....\n.WHHW...\n.WHHWW..\n..WWHW..\n...WW...\n........\n........",
        "\n.W....W.\n........\n..H..H..\nW......W\n...HH...\n.W....W.\n........\n........",
    ]
    return [tile(a) for a in arts]


# ---------------------------------------------------------------- UI glyphs (16 x 16)
def ui_glyphs() -> dict[str, Grid]:
    out = {}

    def tri(direction: str) -> Grid:
        g = Grid(16, 16)
        for i in range(6):
            for j in range(-i, i + 1):
                x, y = {"right": (10 - i, 7 + j), "left": (5 + i, 7 + j), "up": (7 + j, 4 + i), "down": (7 + j, 11 - i)}[direction]
                g.set(x, y, "W")
        return g

    for d in ("right", "left", "up", "down"):
        out[f"btn_{d}"] = tri(d)
    jump = Grid(16, 16)
    jump.blit("\n.......W.......\n......WWW......\n.....WWWWW.....\n....WWWWWWW....\n.......W.......\n.......W.......\n.......W.......\n...............\n...WWWWWWWWW...", 0, 3)
    out["btn_jump"] = jump
    crank = Grid(16, 16)  # turning arrow: open ring with an arrowhead (crank = turn the valve)
    for y in range(16):
        for x in range(16):
            d = math.hypot(x - 7.5, y - 7.5)
            ang = math.degrees(math.atan2(7.5 - y, x - 7.5)) % 360
            if 4.3 <= d <= 6.2 and not (60 <= ang <= 110):
                crank.set(x, y, "W")
    for x, y in ((9, 0), (9, 1), (10, 1), (9, 2), (10, 2), (11, 2), (9, 3), (10, 3), (9, 4)):
        crank.set(x, y, "W")
    crank.rect(6, 6, 9, 9, "W")
    out["btn_crank"] = crank
    star = "\n.......Y.......\n.......Y.......\n......YYY......\nYYYYYYYYYYYYYYY\n..YYYYYYYYYYY..\n....YYYYYYY....\n....YYYYYYY....\n...YYYY.YYYY...\n...YY.....YY...\n..Y.........Y.."
    g = Grid(16, 16)
    g.blit(star, 0, 2)
    out["star_full"] = g
    e = Grid(16, 16)
    for y in range(16):
        for x in range(16):
            if g.get(x, y) == "Y" and any(g.get(x + dx, y + dy) != "Y" for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1))):
                e.set(x, y, "c")
    out["star_empty"] = e
    return out


# ---------------------------------------------------------------- original 5 x 7 pixel font
# Drawn for this game: squared shoulders, a notched A and a flat-topped 4, 5-px cap height x 7.
FONT_5X7: dict[str, str] = {
    "A": ".###.|#...#|#...#|#####|#...#|#...#|#...#", "B": "####.|#...#|#...#|####.|#...#|#...#|####.",
    "C": ".####|#....|#....|#....|#....|#....|.####", "D": "####.|#...#|#...#|#...#|#...#|#...#|####.",
    "E": "#####|#....|#....|####.|#....|#....|#####", "F": "#####|#....|#....|####.|#....|#....|#....",
    "G": ".####|#....|#....|#.###|#...#|#...#|.###.", "H": "#...#|#...#|#...#|#####|#...#|#...#|#...#",
    "I": "#####|..#..|..#..|..#..|..#..|..#..|#####", "J": "..###|....#|....#|....#|#...#|#...#|.###.",
    "K": "#...#|#..#.|#.#..|##...|#.#..|#..#.|#...#", "L": "#....|#....|#....|#....|#....|#....|#####",
    "M": "#...#|##.##|#.#.#|#.#.#|#...#|#...#|#...#", "N": "#...#|##..#|#.#.#|#..##|#...#|#...#|#...#",
    "O": ".###.|#...#|#...#|#...#|#...#|#...#|.###.", "P": "####.|#...#|#...#|####.|#....|#....|#....",
    "Q": ".###.|#...#|#...#|#...#|#.#.#|#..#.|.##.#", "R": "####.|#...#|#...#|####.|#.#..|#..#.|#...#",
    "S": ".####|#....|#....|.###.|....#|....#|####.", "T": "#####|..#..|..#..|..#..|..#..|..#..|..#..",
    "U": "#...#|#...#|#...#|#...#|#...#|#...#|.###.", "V": "#...#|#...#|#...#|#...#|.#.#.|.#.#.|..#..",
    "W": "#...#|#...#|#...#|#.#.#|#.#.#|##.##|#...#", "X": "#...#|.#.#.|..#..|..#..|..#..|.#.#.|#...#",
    "Y": "#...#|#...#|.#.#.|..#..|..#..|..#..|..#..", "Z": "#####|....#|...#.|..#..|.#...|#....|#####",
    "0": ".###.|#..##|#.#.#|#.#.#|##..#|#...#|.###.", "1": "..#..|.##..|..#..|..#..|..#..|..#..|.###.",
    "2": ".###.|#...#|....#|...#.|..#..|.#...|#####", "3": "####.|....#|....#|.###.|....#|....#|####.",
    "4": "#..#.|#..#.|#..#.|#####|...#.|...#.|...#.", "5": "#####|#....|####.|....#|....#|#...#|.###.",
    "6": ".###.|#....|#....|####.|#...#|#...#|.###.", "7": "#####|....#|...#.|..#..|..#..|..#..|..#..",
    "8": ".###.|#...#|#...#|.###.|#...#|#...#|.###.", "9": ".###.|#...#|#...#|.####|....#|....#|.###.",
    " ": ".....|.....|.....|.....|.....|.....|.....", ".": ".....|.....|.....|.....|.....|.##..|.##..",
    ",": ".....|.....|.....|.....|.##..|..#..|.#...", ":": ".....|.##..|.##..|.....|.##..|.##..|.....",
    "!": "..#..|..#..|..#..|..#..|..#..|.....|..#..", "?": ".###.|#...#|....#|...#.|..#..|.....|..#..",
    "'": "..#..|..#..|.#...|.....|.....|.....|.....", "-": ".....|.....|.....|.###.|.....|.....|.....",
    "+": ".....|..#..|..#..|#####|..#..|..#..|.....", "=": ".....|.....|#####|.....|#####|.....|.....",
    "/": "....#|...#.|...#.|..#..|.#...|.#...|#....", "%": "##..#|##.#.|...#.|..#..|.#...|.#.##|#..##",
    "(": "...#.|..#..|.#...|.#...|.#...|..#..|...#.", ")": ".#...|..#..|...#.|...#.|...#.|..#..|.#...",
    "#": ".#.#.|#####|.#.#.|.#.#.|.#.#.|#####|.#.#.", "×": ".....|#...#|.#.#.|..#..|.#.#.|#...#|.....",
    "★": "..#..|..#..|#####|.###.|.###.|##.##|#...#", "▶": ".#...|.##..|.###.|.####|.###.|.##..|.#...",
    "◀": "...#.|..##.|.###.|####.|.###.|..##.|...#.", "▲": ".....|..#..|.###.|#####|.....|.....|.....",
    "▼": ".....|.....|.....|#####|.###.|..#..|.....", "_": ".....|.....|.....|.....|.....|.....|#####",
    "&": ".##..|#..#.|#.#..|.#...|#.#.#|#..#.|.##.#", "\"": ".#.#.|.#.#.|.....|.....|.....|.....|.....",
    ";": ".....|.##..|.##..|.....|.##..|..#..|.#...", "@": ".###.|#...#|#.###|#.#.#|#.###|#....|.###.",
}
for _k, _v in FONT_5X7.items():
    assert len(_v.split("|")) == 7 and all(len(r) == 5 for r in _v.split("|")), _k
