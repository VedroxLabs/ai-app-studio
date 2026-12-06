#!/usr/bin/env python3
"""Writes assets/levels/scenes.json and assets/levels/rolls.json.

Run from apps/meterless/app:  python3 tool/gen_content.py
The difficulty table is spec.md "Games only > Difficulty curve". Frames are
not stored: lib/game/engine/generator.dart builds them from each roll's seed
and rejects any frame whose target the roll's camera and dial step cannot set.
"""
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent

# (id, name, light, surface, direction, ev100)
SCENES = []
for light, lname, ev in (("clear", "Clear sun", 15), ("hazy", "Hazy sun", 14)):
    for d, dname in (("front", "front light"), ("side", "side light"), ("back", "back light")):
        for s, sname in (("street", "street"), ("grass", "park")):
            SCENES.append((f"{light}-{d}-{s}", f"{lname}, {dname}, {sname}", light, s, d, ev))
for d, dname in (("front", "front light"), ("side", "side light"), ("back", "back light")):
    SCENES.append((f"snow-{d}", f"Snow in sun, {dname}", "clear", "snow", d, 16))
for d, dname in (("front", "front light"), ("side", "side light")):
    SCENES.append((f"sand-{d}", f"Sand in sun, {dname}", "clear", "sand", d, 16))
SCENES += [
    ("bright-overcast-street", "Bright overcast, street", "brightOvercast", "street", "flat", 13),
    ("bright-overcast-grass", "Bright overcast, park", "brightOvercast", "grass", "flat", 13),
    ("heavy-overcast-street", "Heavy overcast, street", "heavyOvercast", "street", "flat", 12),
    ("heavy-overcast-grass", "Heavy overcast, park", "heavyOvercast", "grass", "flat", 12),
    ("open-shade-street", "Open shade, street", "openShade", "street", "flat", 12),
    ("golden-hour", "Golden hour, street", "goldenHour", "street", "flat", 12),
    ("dusk", "Dusk, street", "dusk", "streetNight", "flat", 9),
    ("lit-window", "Room by a lit window", "litWindow", "none", "flat", 7),
    ("night-street", "Night street", "nightStreet", "streetNight", "flat", 6),
]
assert len(SCENES) == 26

ids = [s[0] for s in SCENES]
R1 = ["clear-front-street", "clear-front-grass"]
R2 = R1 + ["hazy-front-street", "hazy-front-grass", "bright-overcast-street", "bright-overcast-grass"]
R6 = R2 + [i for i in ids if i.startswith(("clear-side", "clear-back", "hazy-side", "hazy-back"))] + [
    "heavy-overcast-street", "heavy-overcast-grass", "open-shade-street"]
R16 = R6 + [i for i in ids if i.startswith(("snow-", "sand-"))] + ["golden-hour"]
R36 = R16 + ["dusk", "lit-window", "night-street"]
assert sorted(R36) == sorted(ids)

# Chapter titles follow the bands they hold: R1-10 first light and hard
# light; R11-20 side/back light into slide; R21-30 thin margins, then the
# odd cameras (R26); R31-40 cameras, then dusk and fast film (R36);
# R41-50 night and the mixed full rolls (R46).
CHAPTERS = {1: "First light", 2: "Hard light", 3: "Thin margins",
            4: "Odd cameras, low light", 5: "Night and full rolls"}
TITLES = [
    "Test strip", "Soft haze", "Grey sky", "Street corner", "Park bench",
    "Turn to the side", "Into the sun", "In the shade", "Lead skies", "Monochrome",
    "Long shadows", "Grey on grey", "Contrast", "Silver day", "Mixed light",
    "Slide day", "White ground", "Beach light", "Gold hour", "Third stops",
    "Narrow road", "Sand and sky", "Last sun", "Fine margins", "Chapter close",
    "The box", "Folding bellows", "Wide open", "Quiet thirds", "Fixed speed",
    "Top speed", "Bright glass", "Box in the park", "Folder and slide", "Glass and shade",
    "Fast film", "Window seat", "Blue hour", "Lamp light", "Street at dusk",
    "Box after dark", "Night grain", "Glass at night", "Late roll", "Long night",
    "Full roll", "Box roll", "Folder roll", "Glass roll", "Final roll",
]
assert len(TITLES) == 50

NOTES = {1: "latitude", 2: "hazy", 3: "overcast", 5: "equivalent", 6: "side-light",
         7: "back-light", 8: "open-shade", 10: "bw-latitude", 12: "film-speed",
         16: "slide", 17: "snow-sand", 19: "golden-hour", 20: "third-stops",
         26: "cameras", 28: "reading-light", 36: "fast-film", 37: "lit-window",
         38: "dusk", 39: "night-street"}

CAMS_26 = {26: "box", 27: "folder", 28: "glass", 29: "field", 30: "box", 31: "folder",
           32: "glass", 33: "box", 34: "folder", 35: "glass", 39: "folder", 41: "box",
           43: "glass", 46: "field", 47: "box", 48: "folder", 49: "glass", 50: "field"}
FILMS_LATE = {26: "cn400", 27: "slide100", 28: "slide100", 29: "bw400", 30: "bw400",
              31: "cn400", 32: "slide100", 33: "cn400", 34: "slide100", 35: "cn400",
              37: "cn400", 39: "bw400", 41: "bw400", 43: "cn400", 45: "slide100",
              46: "slide100", 47: "bw400", 48: "fastbw1600", 49: "cn400", 50: "slide100"}


def roll(n):
    if n == 1:
        frames, pool, film = 4, R1, "cn400"
    elif n <= 5:
        frames, pool, film = 8, R2, "cn400"
    elif n <= 15:
        frames, pool = 12, R6
        film = "bw400" if n >= 10 and n % 2 == 0 else "cn400"
    elif n <= 25:
        frames, pool = 12, R16
        film = "slide100" if n % 2 == 0 else ("cn400" if n % 4 == 1 else "bw400")
    elif n <= 35:
        frames, pool, film = 12, R16, FILMS_LATE[n]
    elif n <= 45:
        frames, pool = 24, R36
        film = "fastbw1600" if n % 2 == 0 else FILMS_LATE.get(n, "cn400")
    else:
        frames, pool, film = 36, R36, FILMS_LATE[n]
    r = {
        "id": n,
        "chapter": (n - 1) // 10 + 1,
        "title": TITLES[n - 1],
        "frames": frames,
        "film": film,
        "camera": CAMS_26.get(n, "field"),
        "step": 3 if n <= 15 else 1,
        "hidden": n >= 26,
        "pool": pool,
        "seed": 20261205 + n * 7919,
    }
    if n == 1:
        r["first"] = "clear-front-street"
        r["coach"] = "Bright sun. Fast film. Try f/16 at 1/500."
    if n in NOTES:
        r["note"] = NOTES[n]
    return r


levels = ROOT / "assets" / "levels"
levels.mkdir(parents=True, exist_ok=True)
(levels / "scenes.json").write_text(json.dumps({"version": 1, "scenes": [
    {"id": i, "name": nm, "light": l, "surface": s, "direction": d, "ev100": ev}
    for i, nm, l, s, d, ev in SCENES]}, indent=1, ensure_ascii=False) + "\n")
(levels / "rolls.json").write_text(json.dumps({
    "version": 1,
    "chapters": [{"id": k, "title": v} for k, v in CHAPTERS.items()],
    "rolls": [roll(n) for n in range(1, 51)],
}, indent=1, ensure_ascii=False) + "\n")
print("frames:", sum(roll(n)["frames"] for n in range(1, 51)))
