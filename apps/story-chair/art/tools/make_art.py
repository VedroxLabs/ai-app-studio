#!/usr/bin/env python3
"""Roz Ek Sawal (slug story-chair; formerly Baithak Voice) art generator. Original work, studio (asset-art), 2026-12-06.

All geometry is written by hand in this file (SVG paths), rendered with cairosvg + Pillow.
Raster text uses the bundled Noto Sans and Noto Sans Devanagari (OFL), shaped by Pillow + libraqm.

Outputs (relative to apps/story-chair/):
  art/assets/icon/icon.svg, icon-foreground.svg, icon-background.svg
  art/android/app/src/main/res/mipmap-*/ic_launcher*.png + mipmap-anydpi-v26/ic_launcher.xml
  art/assets/glyphs/<name>.svg and {,2.0x/,3.0x/}<name>.png (alpha masks, shown WITH text labels)
  art/design/story-card.png, art/design/screenshot-direction.png (references, not bundled)
  store/icon-512.png, art/design/feature-graphic-draft.png (draft; shipped graphic comes from compose_store.py)

usage: python3 apps/story-chair/art/tools/make_art.py
"""
from __future__ import annotations

import io
from pathlib import Path

import cairosvg
from PIL import Image, ImageDraw, ImageFont

APP = Path(__file__).resolve().parents[2]
ART = APP / "art"
STORE = APP / "store"
FONTS = ART / "assets/fonts"

IVORY = "#FFF8EC"     # background
MAROON = "#6B1E2E"    # text / primary (10.75:1 on ivory)
MARIGOLD = "#F2A900"  # record button, chair, accent
MAROON_DEEP = "#4E1520"  # icon ground shade, chair shadow lines
SAND = "#EFE3CC"      # card inner panel / dividers
BROWN = "#5C4A3F"     # secondary text (7.94:1 on ivory, AAA)


def write(p: Path, data: str) -> None:
    p.parent.mkdir(parents=True, exist_ok=True)
    p.write_text(data)


def svg_png(svg: str, w: int, h: int | None = None) -> Image.Image:
    data = cairosvg.svg2png(bytestring=svg.encode(), output_width=w, output_height=h or w)
    return Image.open(io.BytesIO(data)).convert("RGBA")


# ---------------------------------------------------------------- icon (108 x 108 dp)
# Front view of a grown-up wingback armchair (button-tufted back, rolled arms, turned legs) in
# marigold on deep maroon, with three ivory voice arcs rising from the headrest. Safe circle r=33.
BG_SVG = f"""<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 108 108" width="108" height="108">
  <rect width="108" height="108" fill="{MAROON}"/>
  <circle cx="54" cy="60" r="30" fill="{MAROON_DEEP}" opacity="0.45"/>
</svg>"""


def chair(x: float, y: float, s: float, col: str, line: str) -> str:
    """Wingback armchair, front view, drawn in a 44 x 46 box at (x, y) scaled by s."""
    return f"""<g transform="translate({x} {y}) scale({s})">
    <path d="M9 4 Q22 -2 35 4 L36 20 L8 20 Z" fill="{col}"/>
    <path d="M3 12 Q2 7 8 7 L9 26 L3 26 Z M41 12 Q42 7 36 7 L35 26 L41 26 Z" fill="{col}"/>
    <path d="M0 22 Q0 17 5 17 Q10 17 10 22 L10 36 L0 36 Z M44 22 Q44 17 39 17 Q34 17 34 22 L34 36 L44 36 Z" fill="{col}"/>
    <rect x="9" y="26" width="26" height="10" rx="2.5" fill="{col}"/>
    <path d="M10 26.5 L34 26.5" stroke="{line}" stroke-width="1.4"/>
    <path d="M10 22 L10 36 M34 22 L34 36" stroke="{line}" stroke-width="1.2"/>
    <rect x="0" y="36" width="44" height="3" rx="1.2" fill="{col}"/>
    <path d="M4 39 L5 46 L7.5 46 L8 39 Z M36 39 L36.5 46 L39 46 L40 39 Z" fill="{col}"/>
    <g fill="{line}"><circle cx="16" cy="10" r="1.1"/><circle cx="22" cy="8.5" r="1.1"/><circle cx="28" cy="10" r="1.1"/>
      <circle cx="19" cy="15" r="1.1"/><circle cx="25" cy="15" r="1.1"/></g>
  </g>"""


# Voice rising from the chair: five rounded level bars (a spoken-voice meter), not a signal fan.
WAVES = f"""<g stroke="{IVORY}" stroke-width="4" stroke-linecap="round">
    <path d="M42 26 L42 30"/><path d="M48 18 L48 30"/><path d="M54 12 L54 30"/><path d="M60 19 L60 30"/><path d="M66 24 L66 30"/>
  </g>"""
FG_BODY = chair(32, 37, 1.0, MARIGOLD, MAROON) + WAVES
FG_SVG = f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 108 108" width="108" height="108">{FG_BODY}</svg>'
ICON_SVG = BG_SVG.replace("</svg>", FG_BODY + "</svg>")
ADAPTIVE_XML = """<?xml version="1.0" encoding="utf-8"?>
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="@mipmap/ic_launcher_background"/>
    <foreground android:drawable="@mipmap/ic_launcher_foreground"/>
    <monochrome android:drawable="@mipmap/ic_launcher_foreground"/>
</adaptive-icon>
"""


def icons() -> None:
    write(ART / "assets/icon/icon.svg", ICON_SVG)
    write(ART / "assets/icon/icon-foreground.svg", FG_SVG)
    write(ART / "assets/icon/icon-background.svg", BG_SVG)
    res = ART / "android/app/src/main/res"
    write(res / "mipmap-anydpi-v26/ic_launcher.xml", ADAPTIVE_XML)
    for name, k in {"mdpi": 1, "hdpi": 1.5, "xhdpi": 2, "xxhdpi": 3, "xxxhdpi": 4}.items():
        d = res / f"mipmap-{name}"
        d.mkdir(parents=True, exist_ok=True)
        s = int(108 * k)
        svg_png(FG_SVG, s).save(d / "ic_launcher_foreground.png")
        svg_png(BG_SVG, s).convert("RGB").save(d / "ic_launcher_background.png")
        full = svg_png(ICON_SVG, s * 4).convert("RGB")
        c = full.crop((18 * k * 4, 18 * k * 4, 90 * k * 4, 90 * k * 4))
        c.resize((int(48 * k), int(48 * k)), Image.LANCZOS).save(d / "ic_launcher.png")
    STORE.mkdir(parents=True, exist_ok=True)
    svg_png(ICON_SVG, 512).convert("RGB").save(STORE / "icon-512.png")


# ---------------------------------------------------------------- glyphs (24 units, bold 2.6 stroke)
G = 'fill="none" stroke="#000" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round"'
GLYPHS = {
    "speak": f'<rect x="9" y="2.5" width="6" height="11" rx="3" fill="#000"/><path {G} d="M5.5 11 A6.5 6.5 0 0 0 18.5 11 M12 17.5 L12 21.5 M8.5 21.5 L15.5 21.5"/>',
    "stop": '<rect x="5" y="5" width="14" height="14" rx="2.5" fill="#000"/>',
    "play": '<path d="M7 4.5 L19.5 12 L7 19.5 Z" fill="#000" stroke="#000" stroke-width="1.5" stroke-linejoin="round"/>',
    "send": f'<path {G} d="M3.5 11.5 L20.5 4 L14 20.5 L11 13.5 Z M11 13.5 L20.5 4"/>',
    "listen": f'<path d="M3.5 9 L7.5 9 L12.5 4.5 L12.5 19.5 L7.5 15 L3.5 15 Z" fill="#000"/><path {G} d="M16 9 Q18 12 16 15 M18.8 6.5 Q22.5 12 18.8 17.5"/>',
    "another": f'<path {G} d="M19.5 12 A7.5 7.5 0 1 1 16.5 6 M16.5 2.5 L16.5 6.5 L20.5 6.5"/>',
    "saved": f'<circle {G} cx="12" cy="12" r="9"/><path {G} d="M7.5 12.5 L10.5 15.5 L16.5 9"/>',
    "shelf": f'<path {G} d="M3 20 L21 20 M5 20 L5 6 L9 6 L9 20 M10.5 20 L10.5 9 L14.5 9 L14.5 20 M16 20 L18 7.5 L21.5 8.5 L19.5 20"/>',
}


def glyphs() -> None:
    out = ART / "assets/glyphs"
    for name, body in GLYPHS.items():
        svg = f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" width="24" height="24">{body}</svg>'
        write(out / f"{name}.svg", svg)
        for sub, k in (("", 1), ("2.0x/", 2), ("3.0x/", 3)):
            (out / sub).mkdir(parents=True, exist_ok=True)
            svg_png(svg, 48 * k).save(out / f"{sub}{name}.png")


# ---------------------------------------------------------------- raster text
def font(name: str, size: int) -> ImageFont.FreeTypeFont:
    return ImageFont.truetype(str(FONTS / name), size, layout_engine=ImageFont.Layout.RAQM)


def is_deva(ch: str) -> bool:
    return "ऀ" <= ch <= "ॿ" or ch in "‌‍"


def mtext(d: ImageDraw.ImageDraw, xy, text: str, size: int, fill: str, bold: bool = False, anchor: str = "la") -> float:
    fd = font("NotoSansDevanagari-Bold.ttf" if bold else "NotoSansDevanagari-Regular.ttf", size)
    fl = font("NotoSans-Bold.ttf" if bold else "NotoSans-Regular.ttf", size)
    runs: list[list] = []
    for ch in text:
        f = fd if is_deva(ch) else (runs[-1][1] if ch == " " and runs else fl)
        if runs and runs[-1][1] is f:
            runs[-1][0] += ch
        else:
            runs.append([ch, f])
    total = sum(d.textlength(t, font=f) for t, f in runs)
    x, y = xy
    if anchor == "ma":
        x -= total / 2
    base = y + fl.getmetrics()[0]
    for t, f in runs:
        d.text((x, base), t, font=f, fill=fill, anchor="ls")
        x += d.textlength(t, font=f)
    return total


def wrap(d, text: str, size: int, width: int, bold: bool) -> list[str]:
    lines, cur = [], ""
    for w in text.split():
        t = (cur + " " + w).strip()
        fl = font("NotoSans-Bold.ttf" if bold else "NotoSans-Regular.ttf", size)
        if d.textlength(t, font=fl) > width and cur:
            lines.append(cur)
            cur = w
        else:
            cur = t
    return lines + [cur]


# Fixed decorative voice-wave pattern (not a real recording): bar heights 0..1.
WAVE = [0.25, 0.4, 0.7, 0.5, 0.9, 0.6, 0.35, 0.8, 1.0, 0.55, 0.3, 0.65, 0.85, 0.45, 0.6, 0.95, 0.7, 0.4,
        0.5, 0.75, 0.35, 0.6, 0.9, 0.5, 0.3, 0.45, 0.7, 0.4, 0.25]


def wave_bars(d, x0: float, cy: float, w: float, h: float, col: str) -> None:
    step = w / len(WAVE)
    for i, v in enumerate(WAVE):
        bh = max(6, v * h)
        x = x0 + i * step
        d.rounded_rectangle([x, cy - bh / 2, x + step * 0.55, cy + bh / 2], radius=step * 0.27, fill=col)


# ---------------------------------------------------------------- story card (1080 x 1350)
def story_card() -> None:
    W, H = 1080, 1350
    img = Image.new("RGBA", (W, H), IVORY)
    d = ImageDraw.Draw(img)
    # maroon arch top (sitting-room doorway), unlike Ghar Register's ruled page and Host Folio's cards
    d.rectangle([0, 0, W, 300], fill=MAROON)
    d.pieslice([90, 120, W - 90, 640], 180, 360, fill=IVORY)
    d.rectangle([90, 380, W - 90, H - 150], fill=IVORY)
    chair_svg = f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 48 48" width="48" height="48">{chair(2, 1, 1.0, MARIGOLD, MAROON)}</svg>'
    img.alpha_composite(svg_png(chair_svg, 150), (W // 2 - 75, 205))
    d = ImageDraw.Draw(img)
    mtext(d, (W / 2, 390), "आज का सवाल  ·  Today's question", 34, BROWN, anchor="ma")
    q = "What did your street sound like on a festival morning when you were young?"
    y = 470
    for line in wrap(d, q, 62, W - 260, True):
        mtext(d, (W / 2, y), line, 62, MAROON, bold=True, anchor="ma")
        y += 86
    y += 30
    mtext(d, (W / 2, y), "त्योहार की सुबह आपकी गली कैसी सुनाई देती थी?", 44, MAROON, anchor="ma")
    wave_bars(d, 180, y + 190, W - 360, 120, MARIGOLD)
    d.rectangle([0, H - 150, W, H], fill=MAROON)
    mtext(d, (130, H - 110), "— Kamla  ·  6 Dec 2026", 40, IVORY, bold=True)
    mtext(d, (W - 130, H - 102), "", 30, IVORY)
    f = font("NotoSans-Regular.ttf", 30)
    d.text((W - 110, H - 75), "Roz Ek Sawal", font=f, fill=SAND, anchor="rm")
    (ART / "design").mkdir(parents=True, exist_ok=True)
    img.convert("RGB").save(ART / "design/story-card.png")


# ---------------------------------------------------------------- older adult storyteller (silhouette)
def storyteller_svg(col: str, chair_col: str, line: str) -> str:
    """Older woman seated in the wingback: grey-haired bun, spectacles, shawl, walking stick at the arm.
    Dignified silhouette, no facial features beyond spectacles; 120 x 140 box."""
    return f"""<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 120 140" width="120" height="140">
  {chair(5, 30, 2.4, chair_col, line)}
  <circle cx="60" cy="36" r="13" fill="{col}"/>
  <ellipse cx="60" cy="22.5" rx="7" ry="5" fill="#B9B3AA"/>
  <path d="M47 33 Q60 18 73 33 Q71 24 60 22 Q49 24 47 33 Z" fill="#B9B3AA"/>
  <g fill="none" stroke="{IVORY}" stroke-width="1.4"><circle cx="55" cy="37" r="3.4"/><circle cx="65" cy="37" r="3.4"/><path d="M58.4 37 L61.6 37"/></g>
  <path d="M38 64 Q40 50 60 50 Q80 50 82 64 L86 100 L34 100 Z" fill="{col}"/>
  <path d="M40 58 Q60 76 80 58 L84 72 Q60 90 36 72 Z" fill="{MARIGOLD}" opacity="0.0"/>
  <path d="M42 56 Q60 70 78 56 L80 62 Q60 80 40 62 Z" fill="{line}"/>
  <path d="M40 98 L80 98 L84 114 L36 114 Z" fill="{col}"/>
  <path d="M42 114 L46 130 L54 130 L54 114 Z M66 114 L66 130 L74 130 L78 114 Z" fill="{col}"/>
  <path d="M98 60 L100 132" stroke="{line}" stroke-width="3" stroke-linecap="round"/>
  <path d="M98 60 Q98 54 92 55" fill="none" stroke="{line}" stroke-width="3" stroke-linecap="round"/>
</svg>"""


def feature_graphic() -> None:
    W, H = 1024, 500
    img = Image.new("RGBA", (W, H), IVORY)
    d = ImageDraw.Draw(img)
    d.rectangle([0, 0, 440, H], fill=MAROON)
    d.ellipse([60, 120, 400, 560], fill=MAROON_DEEP)
    teller = svg_png(storyteller_svg("#3A2A24", MARIGOLD, MAROON), 300, 350)
    img.alpha_composite(teller, (70, 130))
    waves = f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="34 6 40 28" width="40" height="28">{WAVES}</svg>'
    img.alpha_composite(svg_png(waves, 160, 112), (140, 14))
    d = ImageDraw.Draw(img)
    mtext(d, (500, 92), "रोज़ एक सवाल", 84, MAROON, bold=True)
    mtext(d, (504, 222), "Roz Ek Sawal", 56, MAROON, bold=True)
    mtext(d, (506, 318), "हर दिन एक सवाल · अपनी आवाज़ में", 36, BROWN)
    mtext(d, (506, 372), "A question a day, in your own voice", 29, BROWN)
    wave_bars(d, 506, 450, 440, 50, MARIGOLD)
    # The shipped feature graphic is drawn by app/test_store/compose_store.py; this draft stays in art/design.
    img.convert("RGB").save(ART / "design/feature-graphic-draft.png")


def screenshot_direction() -> None:
    """Reference frame for screenshot captions: storyteller silhouette + caption band (not bundled)."""
    W, H = 1080, 1920
    img = Image.new("RGBA", (W, H), IVORY)
    d = ImageDraw.Draw(img)
    d.rectangle([0, 0, W, 420], fill=MAROON)
    mtext(d, (W / 2, 120), "Speak. Stop. Send.", 76, IVORY, bold=True, anchor="ma")
    mtext(d, (W / 2, 250), "बोलें · रोकें · भेजें", 60, IVORY, bold=True, anchor="ma")
    d.rounded_rectangle([120, 520, W - 120, 1800], radius=60, outline=MAROON, width=6)
    mtext(d, (W / 2, 1100), "[ app screenshot here ]", 40, BROWN, anchor="ma")
    t = svg_png(storyteller_svg("#3A2A24", MARIGOLD, MAROON), 260, 303)
    img.alpha_composite(t, (W - 330, 1600))
    img.convert("RGB").save(ART / "design/screenshot-direction.png")


if __name__ == "__main__":
    icons()
    glyphs()
    story_card()
    feature_graphic()
    screenshot_direction()
    print("done")
