#!/usr/bin/env python3
"""Generates Boiler Shift's 30 shift rooms and the Overtime room.

Studio-authored content tool (game-builder, 2026-12-06). Not bundled.

    python3 tool/gen_rooms.py            # writes assets/levels/*.json

Deterministic: every room has a fixed seed, so the output only changes when
this file changes. Shift 1 is laid out by hand (spec "First 60 seconds");
the others are composed from the difficulty curve in spec.md and re-rolled
until they meet the room rules [C4]:

- 40 x 22 tiles, flat one-way catwalks only (no slope tile exists),
- >= 3 gauges, none within 1 tile of the vertical centre line,
- no top-centre goal, no four-tier symmetric floors,
- left-right mirror tile match < 60 %, any two rooms (mirror included) < 80 %.

The Dart content test (test/content/rooms_test.dart) re-checks every rule,
plus reachability of every valve from spawn with all jets off.

Tile chars: '.' air, '=' catwalk, 'T' catwalk with a ladder going down,
'H' ladder, '<' '>' conveyor belt (moving floor), 'v' drop-chute hatch,
'o' floor vent, 'B' boiler backdrop (decoration, not solid).
"""

from __future__ import annotations

import json
import random
from pathlib import Path

W, H = 40, 22
FLOOR = 21
OUT = Path(__file__).resolve().parent.parent / "assets" / "levels"

MIRROR_MAX = 0.60
PAIR_MAX = 0.80
STANDABLE = set("=T<>vo")
MIRROR_CHAR = {"<": ">", ">": "<"}


# ---------------------------------------------------------------- metrics
def cells(room: dict) -> set[tuple[int, int, str]]:
    out = set()
    for y, row in enumerate(room["tiles"]):
        for x, ch in enumerate(row):
            if ch != ".":
                out.add((x, y, ch))
    for g in room["gauges"]:
        for dx in (0, 1):
            for dy in (0, 1):
                out.add((g["x"] + dx, g["y"] + dy, "G"))
        out.add((g["valve"]["x"], g["valve"]["row"] - 1, "V"))
    return out


def mirrored(cs: set) -> set:
    return {(W - 1 - x, y, MIRROR_CHAR.get(c, c)) for (x, y, c) in cs}


def jaccard(a: set, b: set) -> float:
    return len(a & b) / max(1, len(a | b))


def mirror_score(room: dict) -> float:
    c = cells(room)
    return jaccard(c, mirrored(c))


def pair_score(a: dict, b: dict) -> float:
    ca, cb = cells(a), cells(b)
    return max(jaccard(ca, cb), jaccard(ca, mirrored(cb)))


# ---------------------------------------------------------------- helpers
def blank() -> list[list[str]]:
    g = [["."] * W for _ in range(H)]
    for x in range(W):
        g[FLOOR][x] = "="
    return g


def first_stand_below(g, x, row) -> int | None:
    for r in range(row + 1, H):
        if g[r][x] in STANDABLE:
            return r
    return None


def add_ladder(g, x, top) -> bool:
    bottom = first_stand_below(g, x, top)
    if bottom is None or bottom - top < 2:
        return False
    for r in range(top + 1, bottom):
        if g[r][x] != ".":
            return False
    g[top][x] = "T"
    for r in range(top + 1, bottom):
        g[r][x] = "H"
    return True


def segments(g, row):
    segs, x = [], 0
    while x < W:
        if g[row][x] in STANDABLE:
            s = x
            while x < W and g[row][x] in STANDABLE:
                x += 1
            segs.append((s, x - 1))
        else:
            x += 1
    return segs


def rows_with_catwalks(g):
    return [r for r in range(H) if any(c in STANDABLE for c in g[r])]


def off_axis(gx: int) -> bool:
    return gx <= 17 or gx >= 21


def to_strings(g):
    return ["".join(r) for r in g]


# ---------------------------------------------------------------- shift 1
def shift_one() -> dict:
    g = blank()
    for x in range(12, 31):
        g[16][x] = "="
    for x in range(26, 38):
        g[11][x] = "="
    g[16][29] = "o"
    assert add_ladder(g, 15, 16)
    assert add_ladder(g, 36, 11)
    for x, y in ((1, 17), (2, 17), (1, 18), (2, 18), (1, 19), (2, 19), (1, 20), (2, 20)):
        g[y][x] = "B"
    return {
        "id": 1,
        "kind": "shift",
        "seconds": 90,
        "spawn": {"x": 4, "row": FLOOR},
        "tiles": to_strings(g),
        "gauges": [
            {"x": 9, "y": 17, "valve": {"x": 9, "row": 21}, "start": 30, "rate": 1.0,
             "jet": {"dir": "right", "len": 5}},
            {"x": 24, "y": 12, "valve": {"x": 24, "row": 16}, "start": 15, "rate": 1.1,
             "jet": {"dir": "left", "len": 4}},
            {"x": 32, "y": 7, "valve": {"x": 33, "row": 11}, "start": 5, "rate": 1.3,
             "jet": {"dir": "left", "len": 4}},
        ],
        "vents": [
            {"x": 29, "row": 16, "dir": "up", "len": 3, "period": 3.0, "on": 1.6, "phase": 0.0},
        ],
        "soot": [],
        "fuses": [],
        "hints": [
            {"at": 0, "until": 10, "text": "Walk ▶ to the valve"},
            {"at": 10, "until": 20, "text": "Hold Crank to bleed it"},
            {"on": "bleed", "for": 3, "text": "Steam blocks the way for 2 s"},
            {"at": 20, "until": 40, "text": "▲ climb to gauge 2"},
            {"at": 40, "until": 60, "text": "Jump into the floor vent"},
        ],
    }


# ---------------------------------------------------------------- curve
def band(i: int) -> dict:
    """Difficulty curve from spec.md, one row per shift."""
    t = lambda a, b, lo, hi: a + (b - a) * (i - lo) / max(1, hi - lo)  # noqa: E731
    if i <= 3:
        return dict(gauges=3, seconds=90, rate=(0.8, 1.1), starts=(0, 30))
    if i <= 10:
        n = {4: 3, 5: 3, 6: 4, 7: 3, 8: 4, 9: 4, 10: 4}[i]
        return dict(gauges=n, seconds=int(round(t(100, 120, 4, 10) / 5) * 5),
                    rate=(0.9, 1.4), starts=(0, 35))
    if i <= 20:
        n = [4, 4, 5, 4, 5, 5, 6, 5, 6, 6][i - 11]
        return dict(gauges=n, seconds=int(round(t(120, 140, 11, 20) / 5) * 5),
                    rate=(1.1, 1.9), starts=(0, 40))
    n = [5, 5, 6, 5, 6, 6, 7, 6, 7, 7][i - 21]
    return dict(gauges=n, seconds=int(round(t(140, 150, 21, 30) / 5) * 5),
                rate=(1.0, 1.6), starts=(0, 40), fast=True)


def features(i: int, overtime: bool = False) -> dict:
    if overtime:
        i = 30
    return dict(
        vents=0 if i < 4 else (1 if i < 11 else 2),
        belts=0 if i < 6 else (1 if i < 21 else 2),
        hatches=0 if i < 8 else (1 if i < 21 else 2),
        soot=0 if i < 11 else (1 if i < 21 else 2),
        fuses=0 if i < 11 else (1 if i < 21 else 2),
        wallvents=0 if i < 11 else (1 if i < 21 else 2),
    )


# ---------------------------------------------------------------- composer
def compose(rng: random.Random, n_gauges: int, feats: dict) -> dict | None:
    g = blank()
    tiers = [FLOOR]
    r = FLOOR
    n_tiers = rng.choice([3, 3, 4]) if n_gauges <= 5 else 4
    for _ in range(n_tiers - 1):
        r -= rng.choice([4, 5, 5, 5])
        if r < 5:
            break
        tiers.append(r)
    upper = tiers[1:]
    # Segments: 1-3 per tier, uneven lengths, never the same layout twice.
    for row in upper:
        n_seg = rng.choice([1, 2, 2, 3])
        x = rng.randint(1, 8)
        for _ in range(n_seg):
            length = rng.randint(5, 16)
            if x + length > W - 1:
                length = W - 1 - x
            if length < 4:
                break
            for xx in range(x, x + length):
                g[row][xx] = "="
            x += length + rng.randint(3, 9)
            if x > W - 5:
                break
    # Short ledges between tiers for jump chains.
    for _ in range(rng.randint(1, 3)):
        row = rng.choice(upper) + rng.choice([2, -2])
        if row <= 4 or row >= FLOOR - 1 or any(row == t or abs(row - t) == 1 for t in tiers):
            continue
        x = rng.randint(1, W - 6)
        ln = rng.randint(3, 5)
        if all(g[row][xx] == "." for xx in range(x - 1, x + ln + 1)):
            for xx in range(x, x + ln):
                g[row][xx] = "="
    # Every segment gets a ladder down (bottom-up so ladders land on catwalks).
    for row in sorted(rows_with_catwalks(g), reverse=True):
        if row == FLOOR:
            continue
        for (a, b) in segments(g, row):
            cols = list(range(a, b + 1))
            rng.shuffle(cols)
            ok = False
            for x in cols:
                if add_ladder(g, x, row):
                    ok = True
                    break
            if not ok:
                return None
    rows = rows_with_catwalks(g)
    # Four-tier symmetric floors are banned outright.
    wide = [rr for rr in rows if sum(c in STANDABLE for c in g[rr]) >= 0.7 * W]
    if len(rows) == 4 and len(wide) == 4:
        return None

    # Gauges: valve on a plain catwalk tile, gauge 2x2 above it, off-axis.
    spots = []
    for row in rows:
        for x in range(1, W - 1):
            if g[row][x] != "=" or g[row - 1][x] != ".":
                continue
            for gx in (x - 1, x):
                gy = row - 4
                if gy < 2 or not off_axis(gx) or gx < 0 or gx + 1 >= W:
                    continue
                if gy < 6 and 13 <= gx <= 25:
                    continue  # no top-centre goal
                if all(g[gy + dy][gx + dx] == "." for dx in (0, 1) for dy in (0, 1, 2)):
                    spots.append((x, row, gx, gy))
    rng.shuffle(spots)
    gauges = []
    for (x, row, gx, gy) in spots:
        if any(abs(gx - o["x"]) < 5 and abs(gy - o["y"]) < 3 for o in gauges):
            continue
        if any(abs(x - o["valve"]["x"]) < 4 and row == o["valve"]["row"] for o in gauges):
            continue
        a, b = next(s for s in segments(g, row) if s[0] <= x <= s[1])
        left, right = x - a, b - x
        dir_ = "left" if left > right else "right"
        room_len = max(left, right)
        if room_len < 2:
            continue
        gauges.append({"x": gx, "y": gy, "valve": {"x": x, "row": row},
                       "jet": {"dir": dir_, "len": min(room_len, rng.randint(3, 7))}})
        if len(gauges) == n_gauges:
            break
    if len(gauges) < n_gauges:
        return None
    # Make sure the gauges use at least 2 different tiers.
    if len({o["valve"]["row"] for o in gauges}) < 2:
        return None

    reserved = {(o["valve"]["x"], o["valve"]["row"]) for o in gauges}

    def plain(x, row):
        return g[row][x] == "=" and (x, row) not in reserved and g[row - 1][x] == "."

    def clear_of_valves(x, row, reach):
        # Keep vents and fuse boxes out of every valve's crank stance.
        return all(o["valve"]["row"] != row or abs(x - o["valve"]["x"]) > reach for o in gauges)

    vents = []
    # Floor vents (upward, periodic): below a catwalk 4-5 rows up -> steam hop.
    cand = []
    for row in rows:
        for x in range(2, W - 2):
            if not plain(x, row) or not clear_of_valves(x, row, 2):
                continue
            up = [rr for rr in range(row - 5, row - 3) if rr > 2 and any(
                g[rr][xx] in STANDABLE for xx in range(x - 2, x + 3))]
            clear = all(g[rr][x] == "." for rr in range(row - 3, row))
            if up and clear:
                cand.append((x, row))
    rng.shuffle(cand)
    for (x, row) in cand[: feats["vents"]]:
        g[row][x] = "o"
        reserved.add((x, row))
        vents.append({"x": x, "row": row, "dir": "up", "len": 3,
                      "period": rng.choice([3.0, 3.5, 4.0]), "on": 1.5,
                      "phase": round(rng.random() * 2, 2)})
    # Wall vents (horizontal, periodic) at a segment end, firing along it.
    for _ in range(feats["wallvents"]):
        for _try in range(30):
            row = rng.choice(rows)
            segs = [s for s in segments(g, row) if s[1] - s[0] >= 7]
            if not segs:
                continue
            a, b = rng.choice(segs)
            if rng.random() < 0.5:
                x, d = a, "right"
            else:
                x, d = b, "left"
            if not plain(x, row) or not clear_of_valves(x, row, 2):
                continue
            reserved.add((x, row))
            vents.append({"x": x, "row": row, "dir": d, "len": rng.randint(3, 5),
                          "period": rng.choice([4.0, 5.0]), "on": 1.5,
                          "phase": round(rng.random() * 3, 2)})
            break
    # Belts: a run of plain tiles becomes moving floor.
    for _ in range(feats["belts"]):
        for _try in range(30):
            row = rng.choice(rows)
            a, b = rng.choice(segments(g, row))
            ln = rng.randint(4, 7)
            if b - a + 1 < ln + 2:
                continue
            x0 = rng.randint(a + 1, b - ln)
            if all(plain(x, row) for x in range(x0, x0 + ln)):
                ch = rng.choice("<>")
                for x in range(x0, x0 + ln):
                    g[row][x] = ch
                    reserved.add((x, row))
                break
    # Drop-chute hatches in upper catwalks.
    for _ in range(feats["hatches"]):
        for _try in range(40):
            row = rng.choice([rr for rr in rows if rr != FLOOR])
            a, b = rng.choice(segments(g, row))
            x = rng.randint(a, b)
            if plain(x, row) and first_stand_below(g, x, row) is not None and all(
                    g[rr][x] == "." for rr in range(row + 1, first_stand_below(g, x, row))):
                g[row][x] = "v"
                reserved.add((x, row))
                break
    soot = []
    for _ in range(feats["soot"]):
        for _try in range(30):
            row = rng.choice(rows)
            segs = [s for s in segments(g, row) if s[1] - s[0] >= 8]
            if not segs:
                continue
            a, b = rng.choice(segs)
            lane = row - 2
            if any(s["row"] == lane for s in soot):
                continue
            soot.append({"row": lane, "x0": a, "x1": b - 1,
                         "speed": rng.choice([14, 18, 22, 26]),
                         "phase": round(rng.random(), 2)})
            break
    fuses = []
    for _ in range(feats["fuses"]):
        for _try in range(30):
            row = rng.choice(rows)
            x = rng.randint(2, W - 3)
            if g[row][x] in STANDABLE and g[row - 2][x] == "." and clear_of_valves(x, row, 3) and all(
                    abs(x - o["x"]) > 2 for o in fuses) and not any(
                    o["x"] <= x <= o["x"] + 1 and o["y"] <= row - 2 <= o["y"] + 1 for o in gauges):
                fuses.append({"x": x, "row": row, "period": rng.choice([4.0, 4.5, 5.0]),
                              "phase": round(rng.random() * 3, 2)})
                break
    # Boiler backdrop blocks (decoration) in empty corners, asymmetric.
    for _ in range(rng.randint(1, 3)):
        bx, by = rng.randint(1, W - 5), rng.randint(3, FLOOR - 4)
        bw, bh = rng.randint(2, 4), rng.randint(2, 3)
        box = [(bx + dx, by + dy) for dx in range(bw) for dy in range(bh)]
        if all(g[y][x] == "." and g[y + 1][x] in ".=" for x, y in box) and not any(
                o["x"] - 1 <= x <= o["x"] + 2 and o["y"] - 1 <= y <= o["y"] + 2
                for x, y in box for o in gauges):
            for x, y in box:
                g[y][x] = "B"
    # Every requested mechanic must be in the room.
    flat = "".join("".join(r) for r in g)
    if feats["belts"] and not ("<" in flat or ">" in flat):
        return None
    if flat.count("v") < feats["hatches"]:
        return None
    if len(vents) < feats["vents"] + feats["wallvents"]:
        return None
    if len(soot) < feats["soot"] or len(fuses) < feats["fuses"]:
        return None
    # Spawn: plain floor tile far from the first gauge.
    floor_spots = [x for x in range(2, W - 2) if plain(x, FLOOR)]
    spawn = rng.choice(floor_spots[:6] + floor_spots[-6:])
    return {"tiles": to_strings(g), "gauges": gauges, "vents": vents, "soot": soot,
            "fuses": fuses, "spawn": {"x": spawn, "row": FLOOR}}


def assign_rates(rng, room, b, overtime=False):
    lo, hi = b["rate"]
    for o in room["gauges"]:
        o["rate"] = round(rng.uniform(lo, hi), 2)
        o["start"] = rng.randrange(b["starts"][0], b["starts"][1] + 1, 5)
    if b.get("fast"):
        # Two fast gauges far apart (spec, shifts 21-30).
        gs = room["gauges"]
        best, pair = -1, (0, 1)
        for i in range(len(gs)):
            for j in range(i + 1, len(gs)):
                d = abs(gs[i]["x"] - gs[j]["x"]) + abs(gs[i]["y"] - gs[j]["y"])
                if d > best:
                    best, pair = d, (i, j)
        for k in pair:
            gs[k]["rate"] = round(rng.uniform(2.2, 2.5), 2)
            gs[k]["start"] = 0
    # Gauges in order for the jets: keep the key order stable in JSON.
    room["gauges"] = [
        {"x": o["x"], "y": o["y"], "valve": o["valve"], "start": o["start"],
         "rate": o["rate"], "jet": o["jet"]} for o in room["gauges"]]


EARLY_HINTS = {
    2: [{"at": 0, "until": 8, "text": "Watch the needles. Bleed the highest first"},
        {"at": 8, "until": 16, "text": "Walk off a ledge to get down fast"}],
    3: [{"at": 0, "until": 8, "text": "Plan a route before you run"},
        {"at": 8, "until": 16, "text": "Jets hurt only when you touch them"}],
    4: [{"at": 0, "until": 8, "text": "Jump into a floor vent for a steam hop"}],
    6: [{"at": 0, "until": 8, "text": "Belts carry you along"}],
    8: [{"at": 0, "until": 8, "text": "▼ on a hatch drops you through"}],
    11: [{"at": 0, "until": 8, "text": "Soot drifts on fixed lanes. Fuse boxes glow before they spark"}],
}


def build_all() -> list[dict]:
    rooms = [shift_one()]
    for i in range(2, 31):
        b = band(i)
        seed = 9000 + i * 37
        while True:
            rng = random.Random(seed)
            room = compose(rng, b["gauges"], features(i))
            seed += 1
            if room is None:
                continue
            room = {"id": i, "kind": "shift", "seconds": b["seconds"], **room}
            assign_rates(rng, room, b)
            room["hints"] = EARLY_HINTS.get(i, [])
            if mirror_score(room) >= MIRROR_MAX - 0.15:
                continue
            if any(pair_score(room, o) >= PAIR_MAX - 0.2 for o in rooms):
                continue
            break
        clear_soot_starts(room)
        clear_vent_starts(room)
        rooms.append(_ordered(room))
    # Overtime: 7 gauges (3 live at the start, one more every 30 s).
    seed = 77001
    while True:
        rng = random.Random(seed)
        seed += 1
        room = compose(rng, 7, features(30, overtime=True))
        if room is None:
            continue
        room = {"id": 0, "kind": "overtime", "seconds": 0, **room}
        assign_rates(rng, room, dict(rate=(1.1, 1.7), starts=(0, 30)))
        room["hints"] = [{"at": 0, "until": 6, "text": "A new gauge joins every 30 s"}]
        if mirror_score(room) >= MIRROR_MAX - 0.15:
            continue
        if any(pair_score(room, o) >= PAIR_MAX - 0.2 for o in rooms):
            continue
        break
    clear_soot_starts(room)
    clear_vent_starts(room)
    rooms.append(_ordered(room))
    return rooms


def clear_soot_starts(room: dict) -> None:
    """No soot cloud starts within reach of a valve on its catwalk (fair start:
    every valve can be cranked at t = 0). Deterministic, uses no randomness."""
    for s in room["soot"]:
        valves = [o["valve"]["x"] * 8 + 4 for o in room["gauges"]
                  if o["valve"]["row"] - 3 <= s["row"] <= o["valve"]["row"] - 1]
        if not valves:
            continue
        x0, x1 = s["x0"] * 8, s["x1"] * 8

        def gap(ph: float) -> float:
            c = x0 + (x1 - x0) * ph + 8
            return min(abs(c - v) for v in valves)

        if gap(s["phase"]) >= 28:
            continue
        options = [round(i / 20, 2) for i in range(21)]
        good = [ph for ph in options if gap(ph) >= 28]
        if good:
            s["phase"] = min(good, key=lambda ph: abs(ph - s["phase"]))
        else:
            s["phase"] = max(options, key=gap)


def clear_vent_starts(room: dict) -> None:
    """A wall vent whose jet crosses a valve stance starts in its off phase
    (fair start: every valve can be cranked at t = 0). Deterministic."""
    for v in room["vents"]:
        if v["dir"] == "up":
            continue
        span = range(v["x"] + 1, v["x"] + 1 + v["len"]) if v["dir"] == "right" \
            else range(v["x"] - v["len"], v["x"])
        if any(o["valve"]["row"] == v["row"] and any(abs(c - o["valve"]["x"]) <= 1 for c in span)
               for o in room["gauges"]):
            v["phase"] = round(v["on"] + 0.5, 2)


def _ordered(room: dict) -> dict:
    keys = ["id", "kind", "seconds", "spawn", "tiles", "gauges", "vents", "soot",
            "fuses", "hints"]
    return {k: room[k] for k in keys}


def dump(room: dict) -> str:
    # One tile row per line so diffs stay readable.
    lines = ["{"]
    items = list(room.items())
    for n, (k, v) in enumerate(items):
        comma = "," if n < len(items) - 1 else ""
        if k == "tiles":
            rows = ",\n".join('    ' + json.dumps(r) for r in v)
            lines.append(f'  "tiles": [\n{rows}\n  ]{comma}')
        elif isinstance(v, list) and v:
            rows = ",\n".join('    ' + json.dumps(x, ensure_ascii=False) for x in v)
            lines.append(f'  {json.dumps(k)}: [\n{rows}\n  ]{comma}')
        else:
            lines.append(f'  {json.dumps(k)}: {json.dumps(v, ensure_ascii=False)}{comma}')
    lines.append("}")
    return "\n".join(lines) + "\n"


def main() -> None:
    rooms = build_all()
    OUT.mkdir(parents=True, exist_ok=True)
    worst_m = max(mirror_score(r) for r in rooms)
    worst_p = max(pair_score(a, b) for i, a in enumerate(rooms) for b in rooms[i + 1:])
    for room in rooms:
        name = "overtime.json" if room["kind"] == "overtime" else f"shift_{room['id']:02d}.json"
        (OUT / name).write_text(dump(room), encoding="utf-8")
    print(f"{len(rooms)} rooms; worst mirror {worst_m:.3f}, worst pair {worst_p:.3f}")


if __name__ == "__main__":
    main()
