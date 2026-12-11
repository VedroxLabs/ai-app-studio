"""Tove Rundle, record-shop clerk (playable). Original pixel puppet, studio asset-art, 2026-12-06.

Rules from research/characters.md + spec [C2, C5]:
  * lanky adult; oversized colour-block windbreaker (teal / plum / mustard blocks), rolled cargo
    trousers, flat canvas shoes, mid-length hair tied back with a pencil through it, canvas tote
  * NO cap, hoodie, headphones, skates, red accents or blue-with-red pairing
  * the tote bag and the windbreaker hem move with the local wind (gameplay tell)
  * post vault = TWO hands on a bollard / crate stack; no one-arm swing, no spin, no dance pose

Posed by joints in a local frame (origin = hip centre, y down, facing +x) and rasterised at
pixel centres. Upright she is ~12 px wide x 24 px tall; cells are 32x32 so the lunge fits.
Every frame is drawn at 5 wind levels (-2..+2, + = wind blowing the way she faces).
"""
from __future__ import annotations

import math

from px import Canvas, rot

CELL = 32
FEET_AT = (12, 31)          # cell point under the shoes in upright frames
WINDS = (-2, -1, 0, 1, 2)


def draw(j: dict, wind: int = 0, flutter: int = 0, lean: float = 0.0, spin: float = 0.0,
         at: tuple[float, float] = (12, 31 - 9.0), ticket: tuple[float, float] | None = None) -> Canvas:
    c = Canvas(CELL, CELL)

    def U(x: float, y: float) -> tuple[float, float]:     # upper body: lean forward about the hip
        return rot(x, y, -lean)

    def T(x: float, y: float, upper: bool = False) -> tuple[float, float]:
        if upper:
            x, y = U(x, y)
        rx, ry = rot(x, y, spin)
        return at[0] + rx, at[1] + ry

    def limb(a, b, r, k, upper=False):
        c.capsule(T(*a, upper=upper), T(*b, upper=upper), r, k)

    # back arm (teal dark sleeve for depth)
    limb(j["sh_b"], j["el_b"], 0.95, "t", True)
    limb(j["el_b"], j["ha_b"], 0.9, "t", True)
    c.disc(*T(*j["ha_b"], upper=True), 0.85, "K")
    # back leg: cargo, cream rolled cuff, canvas flat
    def leg(side: str) -> None:
        hip, kn, ft = j[f"hip_{side}"], j[f"kn_{side}"], j[f"ft_{side}"]
        limb(hip, kn, 1.15, "X")
        cuff = (kn[0] + (ft[0] - kn[0]) * 0.72, kn[1] + (ft[1] - kn[1]) * 0.72)
        limb(kn, cuff, 1.0, "X")
        limb(cuff, ft, 0.8, "K")
        c.disc(*T(*cuff), 0.9, "c")
        limb((ft[0] - 0.6, ft[1] + 0.5), (ft[0] + 1.7, ft[1] + 0.5), 0.75, "c")
        c.set(*T(ft[0] + 1.9, ft[1] + 1.0), "s")
    leg("b")
    # windbreaker body: oversized, three colour blocks (teal / plum / mustard)
    sh = j.get("sh_y", -10.0)
    body = [(-3.0, sh), (3.0, sh), (3.5, 1.6), (-3.5, 1.6)]
    c.poly([T(*p, upper=True) for p in body], "T")

    def band(y0, y1, k):
        def xat(y, s):
            t = (y - sh) / (1.6 - sh)
            return s * (3.0 + 0.5 * t)
        c.poly([T(xat(y0, -1), y0, True), T(xat(y0, 1), y0, True), T(xat(y1, 1), y1, True), T(xat(y1, -1), y1, True)], k)
    band(-6.3, -2.6, "P")
    band(-2.6, 1.6, "M")
    # hem flutter (the wind tell on the jacket)
    a = abs(wind)
    if a:
        s = 1 if wind > 0 else -1
        f = 0.6 if flutter else 0.0
        c.poly([T(s * 3.0, -1.2, True), T(s * (3.4 + 1.3 * a), 1.0 + f + 0.3 * a, True), T(s * 2.2, 1.6, True)], "M")
    # collar (stand collar, not a hood) and zip
    limb((-1.4, sh - 0.2), (1.8, sh - 0.2), 0.7, "t", True)
    limb((2.6, sh + 1.5), (3.0, 1.0), 0.45, "t", True)
    # front leg
    leg("f")
    # head: hair tied back, pencil through the knot, deadpan
    hx, hy = j.get("head", (0.9, -12.6))
    c.disc(*T(hx, hy, True), 2.6, "K")
    for yy in range(-6, 7):
        for xx in range(-6, 7):
            lx, ly = hx + xx * 0.45, hy + yy * 0.45
            if (lx - hx) ** 2 + (ly - hy) ** 2 <= 2.65 ** 2:
                if ly < hy - 0.9 or lx < hx - 0.7:
                    c.set(*T(lx, ly, True), "H")
    c.disc(*T(hx - 2.7, hy - 0.3, True), 1.15, "H")                    # knot
    limb((hx - 3.9, hy - 2.1), (hx - 1.9, hy + 1.0), 0.4, "M", True)  # pencil
    c.set(*T(hx - 1.8, hy + 1.2, True), "I")                           # pencil tip
    c.set(*T(hx + 1.3, hy - 0.3, True), "I")                           # eye
    c.set(*T(hx + 2.5, hy + 0.3, True), "K")                           # nose
    c.set(*T(hx - 0.6, hy + 0.2, True), "k")                           # ear
    # tote: strap from the front shoulder, bag at the hip pushed by the wind
    bx = -2.4 + 1.7 * wind + (0.5 if flutter and wind else 0.0)
    by = 2.4 - 0.6 * a
    limb((1.6, sh + 0.4), (bx + 0.6, by - 1.6), 0.45, "t", True)
    bag = [(bx - 1.3, by - 1.6), (bx + 1.5, by - 1.6), (bx + 1.7 + 0.4 * wind, by + 1.8), (bx - 1.5 + 0.4 * wind, by + 1.8)]
    c.poly([T(*p, upper=True) for p in bag], "c")
    c.set(*T(bx, by, True), "s")
    # front arm (teal sleeve) + hand
    limb(j["sh_f"], j["el_f"], 0.95, "T", True)
    limb(j["el_f"], j["ha_f"], 0.9, "T", True)
    c.disc(*T(*j["ha_f"], upper=True), 0.85, "K")
    if ticket is not None:
        tx, ty = T(*ticket, upper=True)
        c.rect(int(tx) - 2, int(ty) - 1, 4, 3, "p")
        c.set(int(tx) + 1, int(ty) - 1, "c")
        c.set(int(tx) + 1, int(ty) + 1, "c")
    c.outline("I")
    return c


def base(**kw) -> dict:
    j = dict(
        sh_f=(1.6, -9.0), el_f=(2.2, -5.0), ha_f=(2.0, -1.8),
        sh_b=(-1.6, -9.0), el_b=(-1.8, -5.0), ha_b=(-1.2, -1.8),
        hip_f=(1.0, 0.8), kn_f=(1.4, 4.6), ft_f=(1.0, 8.3),
        hip_b=(-1.0, 0.8), kn_b=(-1.2, 4.6), ft_b=(-1.6, 8.3),
    )
    j.update(kw)
    return j


def stride(phase: float, length: float, lift: float, arm: float) -> dict:
    """Run-cycle joints at phase (radians)."""
    j = base()
    for side, ph in (("f", phase), ("b", phase + math.pi)):
        fx = length * math.sin(ph)
        up = max(0.0, -math.cos(ph)) * lift
        j[f"ft_{side}"] = (fx, 8.3 - up)
        j[f"kn_{side}"] = (fx * 0.5 + 1.0 + up * 0.5, 4.4 - up * 0.6)
    for side, ph in (("f", phase + math.pi), ("b", phase)):
        hx = arm * math.sin(ph)
        j[f"el_{side}"] = (hx * 0.5 + (0.6 if side == "f" else -0.6), -5.4)
        j[f"ha_{side}"] = (hx + 1.0, -2.6 - abs(hx) * 0.3)
    return j


def poses() -> list[tuple[str, dict, dict]]:
    """(name, joints, draw kwargs + meta)"""
    P: list[tuple[str, dict, dict]] = []
    P.append(("idle_0", base(), {}))
    P.append(("idle_1", base(sh_y=-9.6, head=(0.9, -12.3), sh_f=(1.6, -8.6), sh_b=(-1.6, -8.6)), {}))
    for i in range(6):
        ph = 2 * math.pi * i / 6
        bob = -0.6 * abs(math.cos(ph))
        P.append((f"run_{i}", stride(ph, 3.4, 2.4, 2.6), {"lean": 6, "dy": bob}))
    for i in range(6):
        ph = 2 * math.pi * i / 6
        P.append((f"sprint_{i}", stride(ph, 4.8, 3.4, 4.0), {"lean": 16, "dy": -0.8 * abs(math.cos(ph))}))
    P.append(("jump_0", base(kn_f=(2.6, 3.4), ft_f=(1.4, 7.0), kn_b=(0.6, 4.0), ft_b=(-1.8, 7.4),
                              el_f=(3.0, -10.4), ha_f=(3.6, -13.6), el_b=(0.6, -10.6), ha_b=(1.6, -13.4)), {}))
    P.append(("jump_1", base(kn_f=(3.6, 2.6), ft_f=(1.8, 5.6), kn_b=(2.6, 3.0), ft_b=(-0.2, 6.0),
                              el_f=(3.4, -9.6), ha_f=(4.6, -12.0), el_b=(-2.4, -9.0), ha_b=(-3.4, -11.6)), {}))
    P.append(("jump_2", base(kn_f=(2.4, 4.2), ft_f=(2.6, 8.0), kn_b=(-0.4, 4.6), ft_b=(-1.4, 8.2),
                              el_f=(3.6, -6.8), ha_f=(5.4, -7.6), el_b=(-3.2, -6.8), ha_b=(-4.8, -7.8)), {}))
    # post vault: both hands on the post top ("hands" = their midpoint, local), body rises over
    vault = [
        base(el_f=(4.2, -5.8), ha_f=(5.6, -1.0), el_b=(3.4, -5.6), ha_b=(4.8, -1.0),
             kn_f=(2.2, 3.8), ft_f=(0.6, 7.6), kn_b=(0.2, 4.4), ft_b=(-2.2, 7.8)),
        base(el_f=(3.8, -4.0), ha_f=(4.6, 1.4), el_b=(3.0, -4.0), ha_b=(3.8, 1.4),
             kn_f=(4.4, 1.0), ft_f=(1.6, 3.4), kn_b=(3.8, 1.8), ft_b=(1.0, 4.0)),
        base(el_f=(2.4, -3.2), ha_f=(1.6, 2.6), el_b=(1.6, -3.0), ha_b=(0.8, 2.6),
             kn_f=(5.4, -0.2), ft_f=(7.6, 2.4), kn_b=(5.0, 0.6), ft_b=(7.0, 3.2)),
        base(el_f=(0.0, -4.6), ha_f=(-1.6, -0.6), el_b=(-0.8, -4.4), ha_b=(-2.6, -0.4),
             kn_f=(3.6, 3.0), ft_f=(4.2, 7.0), kn_b=(2.6, 3.6), ft_b=(3.0, 7.6)),
    ]
    vault_lean = [18, 10, 4, -4]
    for i, (v, ln) in enumerate(zip(vault, vault_lean)):
        hands = ((v["ha_f"][0] + v["ha_b"][0]) / 2, (v["ha_f"][1] + v["ha_b"][1]) / 2)
        P.append((f"vault_{i}", v, {"lean": ln, "hands": hands, "dy": [0, -4, -6, -3][i]}))
    P.append(("drop_0", base(kn_f=(2.4, 3.6), ft_f=(1.6, 7.4), kn_b=(0.2, 4.0), ft_b=(-1.4, 7.8),
                              el_f=(3.2, -8.0), ha_f=(4.6, -9.6), el_b=(-3.0, -8.0), ha_b=(-4.4, -9.4)), {}))
    P.append(("drop_1", base(kn_f=(2.8, 4.6), ft_f=(1.4, 8.3), kn_b=(0.8, 5.0), ft_b=(-1.4, 8.3),
                              el_f=(3.0, -6.0), ha_f=(4.6, -5.6), el_b=(-2.8, -6.0), ha_b=(-4.2, -5.4)), {"dy": 1.0}))
    # lunge: full-body reach, BOTH arms forward (catch hands), back leg long
    l0 = base(kn_f=(3.0, 3.8), ft_f=(2.6, 8.3), kn_b=(-1.2, 4.8), ft_b=(-3.4, 8.3),
              el_f=(3.0, -7.2), ha_f=(3.8, -4.4), el_b=(2.2, -7.0), ha_b=(3.0, -4.2))
    l1 = base(kn_f=(5.4, 3.4), ft_f=(6.4, 8.3), kn_b=(-3.4, 4.4), ft_b=(-7.6, 8.3),
              el_f=(3.0, -13.0), ha_f=(3.6, -17.4), el_b=(2.0, -13.2), ha_b=(2.6, -17.6))
    l2 = base(kn_f=(5.4, 3.6), ft_f=(6.2, 8.3), kn_b=(-3.2, 4.6), ft_b=(-7.2, 8.3),
              el_f=(3.6, -12.2), ha_f=(4.6, -16.2), el_b=(2.6, -12.4), ha_b=(3.6, -16.4))
    for i, (p, ln) in enumerate(((l0, 12), (l1, 62), (l2, 58))):
        P.append((f"lunge_{i}", p, {"lean": ln, "reach": True, "dy": [0.6, 2.4, 2.4][i]}))
    P.append(("recover_0", base(kn_f=(3.2, 3.8), ft_f=(3.0, 8.3), kn_b=(-1.4, 4.6), ft_b=(-3.6, 8.3),
                                el_f=(3.4, -5.6), ha_f=(5.0, -3.2), el_b=(1.0, -5.4), ha_b=(2.6, -2.6)), {"lean": 30, "dy": 1.2}))
    P.append(("recover_1", base(kn_f=(2.2, 4.2), ft_f=(1.8, 8.3), kn_b=(-1.0, 4.6), ft_b=(-2.4, 8.3)), {"lean": 12, "dy": 0.4}))
    P.append(("stumble_0", base(el_f=(3.2, -11.0), ha_f=(4.4, -13.6), el_b=(-3.4, -10.2), ha_b=(-5.6, -11.2),
                                kn_f=(2.4, 4.4), ft_f=(3.6, 8.0), kn_b=(-1.4, 4.8), ft_b=(-2.0, 8.3)), {"lean": -14}))
    P.append(("stumble_1", base(el_f=(3.6, -8.6), ha_f=(5.8, -10.0), el_b=(-3.4, -8.8), ha_b=(-5.4, -11.8),
                                kn_f=(1.6, 4.6), ft_f=(1.0, 8.3), kn_b=(-0.4, 4.4), ft_b=(-1.0, 8.3)), {"lean": -8}))
    P.append(("catch_0", base(el_f=(3.0, -6.4), ha_f=(3.6, -8.0), el_b=(1.4, -6.2), ha_b=(2.4, -8.0)),
              {"ticket": (3.2, -8.4)}))
    P.append(("catch_1", base(el_f=(3.2, -7.4), ha_f=(4.0, -10.0), el_b=(1.6, -7.2), ha_b=(3.0, -10.0)),
              {"ticket": (3.6, -10.4)}))
    return P


def frames() -> tuple[list[list[tuple[str, Canvas]]], dict]:
    """rows[w_index] = [(name, canvas)...]; meta per frame (anchors in cell px)."""
    rows = []
    meta: dict[str, dict] = {}
    P = poses()
    for wi, w in enumerate(WINDS):
        row = []
        for idx, (name, j, kw) in enumerate(P):
            dy = kw.get("dy", 0.0)
            at = (FEET_AT[0], FEET_AT[1] - 9.0 + dy)
            c = draw(j, wind=w, flutter=idx % 2, lean=kw.get("lean", 0.0), at=at, ticket=kw.get("ticket"))
            row.append((name, c))
            if wi == 0:
                m: dict = {"feet": list(FEET_AT)}
                if "hands" in kw:
                    hx, hy = rot(*kw["hands"], -kw.get("lean", 0.0))
                    m["vault_hands"] = [round(at[0] + hx), round(at[1] + hy)]
                if kw.get("reach"):
                    hx, hy = rot(*j["ha_f"], -kw.get("lean", 0.0))
                    m["reach_hand"] = [round(at[0] + hx), round(at[1] + hy)]
                meta[name] = m
        rows.append(row)
    return rows, meta


ANIMS = {
    "idle": {"frames": ["idle_0", "idle_1"], "fps": 2, "loop": True},
    "run": {"frames": [f"run_{i}" for i in range(6)], "fps": 10, "loop": True},
    "sprint": {"frames": [f"sprint_{i}" for i in range(6)], "fps": 14, "loop": True},
    "jump": {"frames": ["jump_0", "jump_1", "jump_2"], "note": "0 take-off, 1 rising/apex, 2 falling"},
    "vault": {"frames": [f"vault_{i}" for i in range(4)], "fps": 12, "loop": False,
              "note": "two-hand post vault; align the post top (bollard or crate stack) with vault_hands"},
    "drop": {"frames": ["drop_0", "drop_1"], "fps": 10, "loop": False},
    "lunge": {"frames": ["lunge_0", "lunge_1", "lunge_2"], "fps": 12, "loop": False,
              "note": "0.35 s active: lunge_0 0.05 s, lunge_1 0.15 s, lunge_2 0.15 s; reach_hand = catch point"},
    "recover": {"frames": ["recover_0", "recover_1"], "fps": 4, "loop": False, "note": "0.5 s"},
    "stumble": {"frames": ["stumble_0", "stumble_1"], "fps": 5, "loop": False, "note": "0.4 s"},
    "catch": {"frames": ["catch_0", "catch_1"], "fps": 4, "loop": False},
}
