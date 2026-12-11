"""Halvard Nye, rigger (playable). Original pixel puppet, studio asset-art, 2026-12-06.

Rules from research/characters.md + spec [C1, C6]:
  * stocky, upright, no hunch, no tunic or hood, no hat brim, no grapple/line/web
  * oatmeal cable-knit jumper is the dominant colour; lime ONLY on the harness straps
  * charcoal rolled beanie, short dark beard, brown fingerless gloves
  * not Ebba (Boiler Shift): no slate coat, no copper, nothing carried on the shoulder

The figure is posed by joints in a local frame (origin = hip centre, y down, facing +x) and
rasterised at pixel centres, so swing frames are re-drawn at each angle rather than rotated
bitmaps. Upright he is 16 px wide x 24 px tall; cells are 32x32 so swings are not clipped.
"""
from __future__ import annotations

import math

from px import Canvas, rot

CELL = 32


def _jumper_knit(c: Canvas, T, top: float, bottom: float, xs: list[float]) -> None:
    # cable-knit: twisted vertical cables of shade pixels
    y = top + 1
    i = 0
    while y < bottom - 0.5:
        for x in xs:
            dx = 0.5 if i % 2 else -0.5
            c.set(*T(x + dx, y), "o")
        y += 1
        i += 1


def draw(pose: dict, deg: float = 0.0, pivot: tuple[float, float] = (0, 0),
         at: tuple[float, float] = (16, 28)) -> Canvas:
    """pose: joint dict in the local frame. deg rotates the whole figure about `pivot` (local),
    which is placed at cell point `at`."""
    c = Canvas(CELL, CELL)
    px_, py_ = pivot

    def T(x: float, y: float) -> tuple[float, float]:
        rx, ry = rot(x - px_, y - py_, deg)
        return at[0] + rx, at[1] + ry

    j = pose

    def limb(a, b, r, k):
        c.capsule(T(*a), T(*b), r, k)

    # back arm (sleeve + glove)
    limb(j["sh_b"], j["el_b"], 1.05, "o")
    limb(j["el_b"], j["ha_b"], 1.0, "o")
    c.disc(*T(*j["ha_b"]), 1.05, "B")
    # back leg
    limb(j["hip_b"], j["kn_b"], 1.25, "C")
    limb(j["kn_b"], j["ft_b"], 1.15, "C")
    fb = j["ft_b"]
    limb((fb[0] - 0.5, fb[1] + 0.3), (fb[0] + 1.6, fb[1] + 0.3), 0.9, "D")
    # torso (jumper)
    sh_y = j.get("sh_y", -9.0)
    lean = j.get("lean", 0.0)
    top = [(-4.0 + lean, sh_y), (3.9 + lean, sh_y)]
    bot = [(3.6, 0.8), (-3.6, 0.8)]
    c.poly([T(*p) for p in top + bot], "O")
    # back edge shade
    limb((-3.6 + lean, sh_y + 1), (-3.4, 0.2), 0.55, "o")
    # rib hem
    limb((-3.2, 0.6), (3.2, 0.6), 0.5, "o")
    _jumper_knit(c, T, sh_y, 0.0, [-1.2 + lean * 0.5, 1.6 + lean * 0.5])
    # harness: two shoulder straps + waist strap (lime), carabiner (silver)
    limb((2.6 + lean, sh_y + 0.5), (2.2, -0.6), 0.5, "L")
    limb((-3.3, -0.4), (3.3, -0.4), 0.5, "L")
    c.set(*T(3.6, 0.4), "S")
    c.set(*T(3.6, 1.4), "S")
    # front leg
    limb(j["hip_f"], j["kn_f"], 1.25, "C")
    limb(j["kn_f"], j["ft_f"], 1.15, "C")
    ff = j["ft_f"]
    limb((ff[0] - 0.5, ff[1] + 0.3), (ff[0] + 1.6, ff[1] + 0.3), 0.9, "D")
    # head: beanie over skin, beard, eye
    hx, hy = j.get("head", (0.6 + lean, -12.6))
    c.disc(*T(hx, hy), 3.15, "K")
    for yy in range(-4, 5):
        for xx in range(-4, 5):
            lx, ly = hx + xx * 0.5, hy + yy * 0.5
            d2 = (lx - hx) ** 2 + (ly - hy) ** 2
            if d2 <= 3.15 ** 2:
                if ly < hy - 0.6:
                    c.set(*T(lx, ly), "C")          # beanie
                elif ly > hy + 1.1 and lx > hx - 1.6:
                    c.set(*T(lx, ly), "D")          # beard
    limb((hx - 3.1, hy - 0.7), (hx + 3.1, hy - 0.7), 0.5, "C")  # rolled cuff
    c.set(*T(hx - 1.6, hy + 0.2), "k")              # ear
    c.set(*T(hx + 1.6, hy - 0.1), "I")              # eye
    c.set(*T(hx + 2.6, hy + 0.2), "K")              # nose tip
    # front arm
    limb(j["sh_f"], j["el_f"], 1.05, "O")
    limb(j["el_f"], j["ha_f"], 1.0, "O")
    c.disc(*T(*j["ha_f"]), 1.05, "B")
    c.set(*T(*j["ha_f"]), "K")                      # fingerless: bare finger tips
    c.outline("I")
    return c


def base(**kw) -> dict:
    j = dict(
        sh_f=(2.0, -8.0), el_f=(2.6, -4.2), ha_f=(2.4, -0.8),
        sh_b=(-2.0, -8.0), el_b=(-2.4, -4.2), ha_b=(-1.6, -0.8),
        hip_f=(1.2, 0.6), kn_f=(1.6, 4.4), ft_f=(1.2, 7.6),
        hip_b=(-1.2, 0.6), kn_b=(-1.4, 4.4), ft_b=(-1.8, 7.6),
    )
    j.update(kw)
    return j


def hanging(swing: float = 0.0, legs: float = 0.0) -> dict:
    """Both gloved hands on the cable above the head. swing: leg trail in px."""
    return base(
        sh_f=(2.2, -8.4), el_f=(3.0, -12.8), ha_f=(1.6, -17.0),
        sh_b=(-1.2, -8.4), el_b=(1.6, -12.6), ha_b=(0.4, -17.2),
        head=(-0.6, -12.2),
        kn_f=(1.4 + legs * 0.6, 4.2), ft_f=(1.0 + legs, 7.4),
        kn_b=(-1.2 + legs * 0.4, 4.4), ft_b=(-1.6 + legs * 0.8, 7.6),
    )


GRIP = (1.0, -17.3)   # local point between the two gloves
FEET = (0.0, 8.6)     # local point under the boots


def frames() -> list[tuple[str, Canvas, dict]]:
    out: list[tuple[str, Canvas, dict]] = []

    def stand(name, pose):
        out.append((name, draw(pose, at=(16, 31 - 8.6)), {"anchor": "feet", "feet": [16, 31]}))

    def hang(name, pose, deg):
        c = draw(pose, deg=deg, pivot=GRIP, at=(16, 3))
        out.append((name, c, {"anchor": "grip", "grip": [16, 3], "angle_deg": deg}))

    # idle (breathing: shoulders drop 1 px)
    stand("idle_0", base())
    stand("idle_1", base(sh_y=-8.6, head=(0.6, -12.2), sh_f=(2.0, -7.6), sh_b=(-2.0, -7.6)))
    # reach: front arm up and forward for the cable
    stand("reach_0", base(el_f=(4.0, -11.0), ha_f=(5.6, -14.0), el_b=(-2.8, -4.6)))
    stand("reach_1", base(el_f=(3.6, -12.6), ha_f=(4.6, -16.8), kn_f=(2.4, 4.0), ft_f=(2.2, 7.6)))
    # hang straight
    hang("hang_0", hanging(0.0), 0)
    hang("hang_1", hanging(0.6), 0)
    # swing angles (body offset from the grip toward +x for positive angles)
    for deg in (-36, -18, 0, 18, 36):
        hang(f"swing_{'m' if deg < 0 else 'p'}{abs(deg):02d}", hanging(legs=-deg / 18.0), deg)
    # release: hands open off the cable, arms still high and forward
    rel = base(sh_f=(1.8, -8.4), el_f=(3.0, -12.0), ha_f=(4.6, -15.2),
               sh_b=(-1.8, -8.4), el_b=(-0.4, -12.6), ha_b=(1.6, -16.0),
               kn_f=(3.0, 3.6), ft_f=(2.6, 7.0), kn_b=(0.4, 4.4), ft_b=(-1.0, 7.6))
    hang("release_0", rel, 18)
    hang("release_1", rel, 30)
    # tuck release: knees to chest, arms hugging; four rotations for the cosmetic flip
    tuck = base(sh_f=(1.8, -8.0), el_f=(4.2, -5.0), ha_f=(4.4, -2.6),
                sh_b=(-1.8, -8.0), el_b=(1.4, -5.2), ha_b=(3.6, -3.0),
                kn_f=(4.4, -2.2), ft_f=(1.8, 2.6), kn_b=(3.6, -1.4), ft_b=(1.0, 3.0))
    for i, deg in enumerate((0, 90, 180, 270)):
        c = draw(tuck, deg=deg, pivot=(0.4, -4.0), at=(16, 16))
        out.append((f"tuck_{i}", c, {"anchor": "centre", "centre": [16, 16], "angle_deg": deg}))
    # catch: front glove closes on the cable, back arm out, legs swinging through
    cat0 = base(sh_f=(1.8, -8.4), el_f=(1.6, -12.8), ha_f=(0.6, -17.0),
                sh_b=(-1.8, -8.4), el_b=(-4.0, -10.4), ha_b=(-6.0, -12.6), head=(0.6, -12.4),
                kn_f=(3.4, 3.6), ft_f=(4.0, 7.2), kn_b=(1.6, 4.4), ft_b=(1.4, 7.8))
    cat1 = hanging(legs=1.5)
    hang("catch_0", cat0, -10)
    hang("catch_1", cat1, -4)
    # fall: arms up, legs apart (no death pose; lanyard catches him)
    fall0 = base(el_f=(3.4, -12.0), ha_f=(4.4, -15.6), el_b=(-3.4, -12.0), ha_b=(-4.6, -15.4),
                 kn_f=(3.0, 4.0), ft_f=(3.6, 7.6), kn_b=(-2.6, 4.0), ft_b=(-3.4, 7.4))
    fall1 = base(el_f=(3.8, -11.0), ha_f=(5.4, -13.8), el_b=(-3.8, -11.2), ha_b=(-5.4, -14.0),
                 kn_f=(2.4, 4.2), ft_f=(2.6, 7.8), kn_b=(-2.0, 4.2), ft_b=(-2.6, 7.8))
    stand("fall_0", fall0)
    stand("fall_1", fall1)
    # lanyard reel: hanging from the back of the harness, hands on the lanyard above
    reel0 = base(el_f=(0.6, -11.8), ha_f=(-1.4, -15.4), el_b=(-2.2, -11.6), ha_b=(-3.0, -14.6),
                 kn_f=(2.2, 4.0), ft_f=(1.6, 7.6), kn_b=(-0.4, 4.4), ft_b=(-1.4, 7.8))
    reel1 = base(el_f=(0.2, -12.2), ha_f=(-1.6, -14.2), el_b=(-2.4, -12.0), ha_b=(-2.8, -16.0),
                 kn_f=(2.0, 4.2), ft_f=(1.2, 7.8), kn_b=(-0.2, 4.4), ft_b=(-1.2, 7.8))
    for i, p in enumerate((reel0, reel1)):
        lan = (-3.4, -0.4)
        c = draw(p, deg=-14, pivot=lan, at=(14, 12))
        out.append((f"reel_{i}", c, {"anchor": "lanyard", "lanyard": [14, 12], "angle_deg": -14}))
    return out


ANIMS = {
    "idle": {"frames": ["idle_0", "idle_1"], "fps": 2, "loop": True},
    "reach": {"frames": ["reach_0", "reach_1"], "fps": 12, "loop": False},
    "hang": {"frames": ["hang_0", "hang_1"], "fps": 3, "loop": True},
    "swing": {"frames": ["swing_m36", "swing_m18", "swing_p00", "swing_p18", "swing_p36"],
              "note": "pick by pendulum angle (nearest of -36/-18/0/18/36 deg); do not play as a loop"},
    "release": {"frames": ["release_0", "release_1"], "fps": 12, "loop": False},
    "tuck": {"frames": ["tuck_0", "tuck_1", "tuck_2", "tuck_3"], "fps": 16, "loop": False,
             "note": "cosmetic flip on a tuck release; play once (0.25 s) then hold release_1"},
    "catch": {"frames": ["catch_0", "catch_1"], "fps": 12, "loop": False},
    "fall": {"frames": ["fall_0", "fall_1"], "fps": 8, "loop": True},
    "reel": {"frames": ["reel_0", "reel_1"], "fps": 4, "loop": True},
}
