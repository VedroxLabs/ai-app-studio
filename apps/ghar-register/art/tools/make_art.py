#!/usr/bin/env python3
"""Ghar Register art generator. Original work, studio (asset-art), 2026-12-06.

Everything here is drawn by this script: SVG geometry written by hand in Python, rendered with
cairosvg + Pillow. Raster text (card mock, PDF page mock, feature graphic) uses the bundled
Noto Sans Devanagari (OFL) for Hindi and DejaVu Sans for Latin, shaped by Pillow + libraqm.

Outputs (paths relative to apps/ghar-register/):
  art/assets/icon/icon.svg, icon-foreground.svg, icon-background.svg
  art/android/app/src/main/res/mipmap-*/ic_launcher*.png + mipmap-anydpi-v26/ic_launcher.xml
  art/assets/glyphs/<preset>.svg and art/assets/glyphs/{,2.0x/,3.0x/}<preset>.png (alpha masks)
  art/design/hisaab-card.png, art/design/year-pdf-page.png (design references, not bundled)
  store/icon-512.png, store/feature-graphic.png

usage: python3 apps/ghar-register/art/tools/make_art.py
"""
from __future__ import annotations

import io
from pathlib import Path

import cairosvg
from PIL import Image, ImageDraw, ImageFont

APP = Path(__file__).resolve().parents[2]
ART = APP / "art"
STORE = APP / "store"

CREAM = "#FAF3E0"   # notebook cream: background
INK = "#1F3A93"     # ink blue: primary
TICK = "#2E8B57"    # tick green: accent (ticks, Settled, Paid stamp only)
RULE = "#C9CFE3"    # ruled line: ink blue at ~22 % on cream
MARGIN = "#8E9BC8"  # margin double rule: ink blue at ~50 % on cream
PAPER = "#FFFBEF"   # card page, a touch lighter than the screen ground
GREY = "#6B6F7B"    # secondary text on cream (5.0:1)

FONT_DIR = ART / "assets" / "fonts"
DEVA = str(FONT_DIR / "NotoSansDevanagari-Regular.ttf")
DEVA_B = str(FONT_DIR / "NotoSansDevanagari-Bold.ttf")
LAT = "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf"
LAT_B = "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf"

# ---------------------------------------------------------------- icon (108 x 108 dp canvas)
# Safe zone: circle r = 33 around (54, 54). All meaning sits inside x, y in 26..82.

BG_SVG = f"""<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 108 108" width="108" height="108">
  <rect width="108" height="108" fill="{CREAM}"/>
  <g stroke="{RULE}" stroke-width="1.6">
    {''.join(f'<line x1="0" y1="{y}" x2="108" y2="{y}"/>' for y in (18, 30, 42, 54, 66, 78, 90))}
  </g>
  <g stroke="{MARGIN}" stroke-width="1.3">
    <line x1="25" y1="0" x2="25" y2="108"/><line x1="28" y1="0" x2="28" y2="108"/>
  </g>
</svg>"""

# Milk can: straight body, sloped shoulder to a neck rim, domed lid with knob, bail handle over the lid.
CAN = (
    "M32 59 C32 54 35 51 40 48.5 L40 46 L50 46 L50 48.5 C55 51 58 54 58 59 "
    "L58 78.5 Q58 81.5 55 81.5 L35 81.5 Q32 81.5 32 78.5 Z"
)
FG_BODY = f"""
  <path d="M37 51 C37 25.5 53 25.5 53 51" fill="none" stroke="{INK}" stroke-width="2.6" stroke-linecap="round"/>
  <path d="{CAN}" fill="{INK}"/>
  <rect x="37.5" y="43.5" width="15" height="3.6" rx="1.4" fill="{INK}"/>
  <path d="M39.5 44 C39.5 39.2 50.5 39.2 50.5 44 Z" fill="{INK}"/>
  <rect x="43.4" y="36.6" width="3.2" height="3.4" rx="1.2" fill="{INK}"/>
  <rect x="32" y="65" width="26" height="3" fill="{CREAM}"/>
  <line x1="62.5" y1="31" x2="62.5" y2="81.5" stroke="{INK}" stroke-width="2"/>
  <g fill="none" stroke="{TICK}" stroke-width="4.4" stroke-linecap="round" stroke-linejoin="round">
    <path d="M66.5 49 L70.5 53 L78.5 44.5"/>
    <path d="M66.5 61 L70.5 65 L78.5 56.5"/>
    <path d="M66.5 73 L70.5 77 L78.5 68.5"/>
  </g>
  <line x1="66.5" y1="38.5" x2="78.5" y2="38.5" stroke="{INK}" stroke-width="2.6" stroke-linecap="round"/>
"""
FG_SVG = f"""<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 108 108" width="108" height="108">{FG_BODY}</svg>"""
ICON_SVG = BG_SVG.replace("</svg>", FG_BODY + "</svg>")

ADAPTIVE_XML = """<?xml version="1.0" encoding="utf-8"?>
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="@mipmap/ic_launcher_background"/>
    <foreground android:drawable="@mipmap/ic_launcher_foreground"/>
    <monochrome android:drawable="@mipmap/ic_launcher_foreground"/>
</adaptive-icon>
"""
DENSITIES = {"mdpi": 1, "hdpi": 1.5, "xhdpi": 2, "xxhdpi": 3, "xxxhdpi": 4}


def svg_png(svg: str, size: int) -> Image.Image:
    data = cairosvg.svg2png(bytestring=svg.encode(), output_width=size, output_height=size)
    return Image.open(io.BytesIO(data)).convert("RGBA")


def write(path: Path, data: str | bytes) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    if isinstance(data, str):
        path.write_text(data)
    else:
        path.write_bytes(data)


def icons() -> None:
    write(ART / "assets/icon/icon.svg", ICON_SVG)
    write(ART / "assets/icon/icon-foreground.svg", FG_SVG)
    write(ART / "assets/icon/icon-background.svg", BG_SVG)
    res = ART / "android/app/src/main/res"
    write(res / "mipmap-anydpi-v26/ic_launcher.xml", ADAPTIVE_XML)
    for name, k in DENSITIES.items():
        d = res / f"mipmap-{name}"
        d.mkdir(parents=True, exist_ok=True)
        s = int(108 * k)
        svg_png(FG_SVG, s).save(d / "ic_launcher_foreground.png")
        svg_png(BG_SVG, s).convert("RGB").save(d / "ic_launcher_background.png")
        # Legacy icon: centre 72 dp of the composite, scaled to 48 dp.
        full = svg_png(ICON_SVG, s * 4).convert("RGB")
        c = full.crop((18 * k * 4, 18 * k * 4, 90 * k * 4, 90 * k * 4))
        c.resize((int(48 * k), int(48 * k)), Image.LANCZOS).save(d / "ic_launcher.png")
    STORE.mkdir(parents=True, exist_ok=True)
    # Play asks for a 32-bit PNG with alpha.
    svg_png(ICON_SVG, 512).save(STORE / "icon-512.png")


# ---------------------------------------------------------------- preset glyphs (24 x 24, stroke 2)
G = 'fill="none" stroke="#000" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"'
GLYPHS = {
    # milk pouch with a snipped corner and a drop
    "doodh": f'<path {G} d="M7 4 L15 4 L18 7 L18 20 L6 20 L6 5 Z"/><path {G} d="M15 4 L15 7 L18 7"/>'
             f'<path {G} d="M12 11 C10.5 13 10 14 10 15 A2 2 0 0 0 14 15 C14 14 13.5 13 12 11 Z"/>',
    # folded newspaper
    "akhbaar": f'<path {G} d="M4 6 L17 6 L17 18 A2 2 0 0 1 15 20 L6 20 A2 2 0 0 1 4 18 Z"/>'
               f'<path {G} d="M17 10 L20 10 L20 18 A2 2 0 0 1 15 20"/>'
               f'<path {G} d="M7 9.5 L14 9.5 M7 13 L14 13 M7 16.5 L11 16.5"/>',
    # bucket with a wiping cloth (domestic help)
    "bai": f'<path {G} d="M5 9 L19 9 L17 20 L7 20 Z"/><path {G} d="M6 9 C6 3 18 3 18 9"/>'
           f'<path {G} d="M15 12 C16 13 15 14.5 16 16"/>',
    # cooking pot (handi) with lid and steam
    "khana": f'<path {G} d="M4 12 L20 12 C20 17 17 20 12 20 C7 20 4 17 4 12 Z"/>'
             f'<path {G} d="M6 12 C6 9.5 18 9.5 18 12 M12 9.5 L12 8.5"/>'
             f'<path {G} d="M9 6 C8.3 5 9.7 4 9 3 M15 6 C14.3 5 15.7 4 15 3"/>',
    # clothes iron
    "press": f'<path {G} d="M3 18 L21 18 L21 15 C21 11 18 9 13 9 L9 9"/><path {G} d="M9 9 L9 6 L17 6 L17 9.3"/>'
             f'<path {G} d="M11 13.5 L12.5 13.5 M15 13.5 L16.5 13.5"/>',
    # 20-litre water jar with a tap
    "paani": f'<path {G} d="M10 3 L14 3 M10.5 3 L10.5 5.5 C6.5 6.5 5.5 8.5 5.5 11 L5.5 18 A2 2 0 0 0 7.5 20 '
             f'L16.5 20 A2 2 0 0 0 18.5 18 L18.5 11 C18.5 8.5 17.5 6.5 13.5 5.5 L13.5 3"/>'
             f'<path {G} d="M5.5 12 L18.5 12 M5.5 16 L18.5 16"/>',
    # clay curd pot (matki)
    "dahi": f'<path {G} d="M8 5 L16 5 M9 5 L9 7 C5 8.5 4 11 4 13.5 C4 17.5 7.5 20 12 20 C16.5 20 20 17.5 20 13.5 '
            f'C20 11 19 8.5 15 7 L15 5"/><path {G} d="M5 12.5 C9 14 15 14 19 12.5"/>',
    # three-tier tiffin carrier
    "tiffin": f'<path {G} d="M6 8 L18 8 L18 20 L6 20 Z M6 12 L18 12 M6 16 L18 16"/>'
              f'<path {G} d="M8 8 L8 4 L16 4 L16 8 M10.5 4 L13.5 4"/>',
    # steering wheel
    "driver": f'<circle {G} cx="12" cy="12" r="8.5"/><circle {G} cx="12" cy="12" r="2"/>'
              f'<path {G} d="M3.8 10.5 L10 12 M14 12 L20.2 10.5 M12 14 L12 20.5"/>',
    # building gate (guard)
    "guard": f'<path {G} d="M3 20 L3 6 M21 20 L21 6 M2 6 L4 6 M20 6 L22 6"/>'
             f'<path {G} d="M3 9 L21 9 M3 20 L21 20 M7.5 9 L7.5 20 M12 9 L12 20 M16.5 9 L16.5 20"/>',
    # bin with lid
    "kachra": f'<path {G} d="M6 8 L18 8 L17 20 L7 20 Z M4 8 L20 8 M10 8 L10 5 L14 5 L14 8"/>'
              f'<path {G} d="M10 11.5 L10.5 17 M14 11.5 L13.5 17"/>',
    # other: rounded square with plus
    "other": f'<rect {G} x="4" y="4" width="16" height="16" rx="4"/><path {G} d="M12 8.5 L12 15.5 M8.5 12 L15.5 12"/>',
}


def glyphs() -> None:
    out = ART / "assets/glyphs"
    for name, body in GLYPHS.items():
        svg = f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" width="24" height="24">{body}</svg>'
        write(out / f"{name}.svg", svg)
        for sub, k in (("", 1), ("2.0x/", 2), ("3.0x/", 3)):
            p = out / f"{sub}{name}.png"
            p.parent.mkdir(parents=True, exist_ok=True)
            svg_png(svg, 48 * k).save(p)


# ---------------------------------------------------------------- raster helpers (Pillow + raqm)
def font(path: str, size: int) -> ImageFont.FreeTypeFont:
    return ImageFont.truetype(path, size, layout_engine=ImageFont.Layout.RAQM)


def is_deva(ch: str) -> bool:
    return "\u0900" <= ch <= "\u097F" or ch in "\u200c\u200d\u20b9"


def mtext(d: ImageDraw.ImageDraw, xy: tuple[float, float], text: str, size: int, fill: str,
          bold: bool = False, anchor: str = "la") -> None:
    """Draw text with Noto Sans Devanagari for Devanagari runs (and the rupee sign) and DejaVu Sans
    for everything else. Spaces stay with the current run. anchor: 'la' or 'ra' (top)."""
    fd, fl = font(DEVA_B if bold else DEVA, size), font(LAT_B if bold else LAT, size)
    runs: list[tuple[str, ImageFont.FreeTypeFont]] = []
    for ch in text:
        f = fd if is_deva(ch) else (runs[-1][1] if ch == " " and runs else fl)
        if runs and runs[-1][1] is f:
            runs[-1] = (runs[-1][0] + ch, f)
        else:
            runs.append((ch, f))
    total = sum(d.textlength(t, font=f) for t, f in runs)
    x, y = xy
    if anchor == "ra":
        x -= total
    base = y + fl.getmetrics()[0]
    for t, f in runs:
        d.text((x, base), t, font=f, fill=fill, anchor="ls")
        x += d.textlength(t, font=f)


def ruled(d: ImageDraw.ImageDraw, w: int, h: int, top: int, step: int, margin_x: int, lw: int) -> None:
    for y in range(top, h, step):
        d.line([(0, y), (w, y)], fill=RULE, width=lw)
    d.line([(margin_x, 0), (margin_x, h)], fill=MARGIN, width=lw)
    d.line([(margin_x + 3 * lw, 0), (margin_x + 3 * lw, h)], fill=MARGIN, width=lw)


def tick(d: ImageDraw.ImageDraw, x: float, y: float, s: float, w: int, col: str = TICK) -> None:
    d.line([(x, y + 0.5 * s), (x + 0.35 * s, y + 0.85 * s), (x + s, y)], fill=col, width=w, joint="curve")


def stamp(img: Image.Image, cx: int, cy: int, text: str, scale: float) -> None:
    """'Paid ✓' label: rounded rectangle, double border, rotated -8 deg. Not a seal: no circle, no emblem."""
    w, h = int(300 * scale), int(118 * scale)
    s = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    d = ImageDraw.Draw(s)
    lw = max(2, int(6 * scale))
    d.rounded_rectangle([lw, lw, w - lw, h - lw], radius=int(18 * scale), outline=TICK, width=lw)
    i = lw * 3
    d.rounded_rectangle([i, i, w - i, h - i], radius=int(12 * scale), outline=TICK, width=max(1, lw // 2))
    f = font(LAT_B, int(52 * scale))
    tw = d.textlength(text, font=f)
    d.text(((w - tw - 50 * scale) / 2, h / 2), text, font=f, fill=TICK, anchor="lm")
    tick(d, (w + tw - 50 * scale) / 2 + 10 * scale, h / 2 - 16 * scale, 36 * scale, lw)
    s = s.rotate(8, expand=True, resample=Image.BICUBIC)
    img.alpha_composite(s, (cx - s.width // 2, cy - s.height // 2))


# ---------------------------------------------------------------- Hisaab card (1080 x 1350, 4:5)
def hisaab_card() -> None:
    W, H = 1080, 1350
    img = Image.new("RGBA", (W, H), CREAM)
    d = ImageDraw.Draw(img)
    # page: ruled lines + margin double rule, then a folded dog-ear corner (register page, not a menu/story card)
    d.rectangle([40, 40, W - 40, H - 40], fill=PAPER)
    for y in range(190, H - 40, 64):
        d.line([(42, y), (W - 42, y)], fill=RULE, width=2)
    d.line([(134, 42), (134, H - 42)], fill=MARGIN, width=2)
    d.line([(140, 42), (140, H - 42)], fill=MARGIN, width=2)
    d.rectangle([40, 40, W - 40, H - 40], outline=INK, width=3)
    d.polygon([(W - 120, 38), (W - 38, 38), (W - 38, 120)], fill=CREAM)
    d.polygon([(W - 120, 40), (W - 120, 120), (W - 40, 120)], fill="#E9E1C8", outline=INK, width=3)
    x0 = 170
    mtext(d, (x0, 92), "दिसंबर 2026 · December 2026", 40, INK, bold=True)
    mtext(d, (x0, 156), "दूध · Doodh", 64, INK, bold=True)
    mtext(d, (x0, 246), "Sharma ghar  ·  1.5 L रोज़  ·  ₹ 64 / L", 32, GREY)
    # day grid: 7 columns, Monday first; Dec 2026 starts on a Tuesday
    gx, gy, cw, ch = x0, 330, 118, 104
    days = ["Mo", "Tu", "We", "Th", "Fr", "Sa", "Su"]
    for i, lab in enumerate(days):
        mtext(d, (gx + i * cw + 12, gy), lab, 26, GREY, bold=True)
    gy += 44
    marks = {5: "0", 12: "L", 13: "L", 20: "2", 27: "0"}
    for day in range(1, 32):
        pos = day  # Tuesday = column 1
        r, c = divmod(pos, 7)
        x, y = gx + c * cw, gy + r * ch
        d.rounded_rectangle([x, y, x + cw - 10, y + ch - 10], radius=10, outline=RULE, width=2)
        mtext(d, (x + 10, y + 6), str(day), 22, GREY)
        m = marks.get(day)
        if m is None:
            tick(d, x + 46, y + 44, 40, 6)
        elif m == "L":
            mtext(d, (x + 50, y + 34), "छु", 36, INK, bold=True)
        elif m == "0":
            mtext(d, (x + 52, y + 32), "—", 36, INK, bold=True)
        else:
            mtext(d, (x + 50, y + 32), m + " L", 32, INK, bold=True)
    ty = gy + 5 * ch + 34
    mtext(d, (x0, ty), "✓ 1.5 L  ·  2 L  ·  — नहीं आया  ·  छु छुट्टी", 28, GREY)
    rows = [("Register", "₹ 2,688"), ("Vendor asked", "₹ 2,688"), ("Difference", "₹ 0")]
    for i, (k, v) in enumerate(rows):
        y = ty + 80 + i * 64
        mtext(d, (x0, y), k, 36, INK)
        mtext(d, (W - 110, y), v, 36, INK, bold=True, anchor="ra")
    d.line([(x0, ty + 80 + 3 * 64 - 8), (W - 110, ty + 80 + 3 * 64 - 8)], fill=INK, width=3)
    d.line([(x0, ty + 80 + 3 * 64 - 1), (W - 110, ty + 80 + 3 * 64 - 1)], fill=INK, width=3)
    stamp(img, W - 300, ty + 296, "Paid", 0.9)
    mtext(d, (x0, H - 100), "Ghar Register", 26, GREY)
    img.convert("RGB").save(ART / "design/hisaab-card.png")


# ---------------------------------------------------------------- year PDF page (A4 at 150 dpi)
def year_pdf_page() -> None:
    W, H = 1240, 1754
    img = Image.new("RGBA", (W, H), "#FFFFFF")
    d = ImageDraw.Draw(img)
    ruled(d, W, H, 300, 96, 130, 2)
    x0 = 200
    mtext(d, (x0, 110), "2026 · दूध · Doodh", 56, INK, bold=True)
    mtext(d, (x0, 196), "Sharma ghar · year register", 30, GREY)
    cols = [("Month", x0), ("Usual", 520), ("Changed", 680), ("Register", 900), ("Settled", 1120)]
    for lab, x in cols:
        d.text((x, 252), lab, font=font(LAT_B, 26), fill=INK, anchor="la" if x == x0 else "ra")
    months = "Jan Feb Mar Apr May Jun Jul Aug Sep Oct Nov Dec".split()
    for i, m in enumerate(months):
        y = 300 + i * 96 + 30
        mtext(d, (x0, y), m, 32, INK)
        mtext(d, (520, y), str(28 + i % 3), 32, INK, anchor="ra")
        mtext(d, (680, y), str(i % 4), 32, INK, anchor="ra")
        mtext(d, (900, y), f"₹ {2600 + 37 * i:,}", 32, INK, anchor="ra")
        if i < 11:
            tick(d, 1070, y + 2, 40, 6)
    mtext(d, (x0, H - 120), "Ghar Register · page 1 of 3", 24, GREY)
    img.convert("RGB").save(ART / "design/year-pdf-page.png")


# ---------------------------------------------------------------- feature graphic (1024 x 500)
def feature_graphic() -> None:
    W, H = 1024, 500
    img = Image.new("RGBA", (W, H), CREAM)
    d = ImageDraw.Draw(img)
    ruled(d, W, H, 40, 60, 56, 3)
    # big milk can + tick column, drawn from the icon foreground (no icon tile, no rounded mask)
    fg = svg_png(FG_SVG, 760).crop((200, 190, 600, 600))
    img.alpha_composite(fg, (84, 46))
    # Text baselines sit on the ruled lines (y = 40 + 60 n), like writing in a register.
    def on_line(y: int, x: int, text: str, size: int, fill: str, bold: bool = False) -> None:
        lat = font(LAT_B if bold else LAT, size)
        mtext(d, (x, y - 5 - lat.getmetrics()[0]), text, size, fill, bold=bold)

    on_line(220, 520, "घर रजिस्टर", 88, INK, bold=True)
    on_line(280, 524, "Ghar Register", 50, INK, bold=True)
    on_line(340, 526, "दूध, अख़बार, बाई · रोज़ का हिसाब", 34, GREY)
    on_line(400, 526, "Bill check", 34, GREY)
    tick(d, 526 + d.textlength("Bill check", font=font(LAT, 34)) + 16, 364, 34, 6)
    img.convert("RGB").save(STORE / "feature-graphic.png")


if __name__ == "__main__":
    icons()
    glyphs()
    (ART / "design").mkdir(parents=True, exist_ok=True)
    hisaab_card()
    year_pdf_page()
    feature_graphic()
    print("done")
