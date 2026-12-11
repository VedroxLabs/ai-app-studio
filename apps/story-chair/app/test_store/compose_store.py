"""Frame the raw store captures and draw the feature graphic (growth-publisher).

Input: build/store_raw/{en,hi}/*.png from test_store/store_screenshots_test.dart.
Output (24-bit RGB PNG, no alpha):
  ../store/screenshots/{en,hi}/NN-name.png   1080 x 1920
  ../store/feature-graphic.png               1024 x 500

The caption band, palette, storyteller silhouette, voice-bar strip and text
renderer come from the asset-art generator (art/tools/make_art.py), as set out
in art/design/screenshot-direction.png and ASSETS.md. The screens themselves
are untouched app renders, scaled down inside a rounded maroon frame.

Feature graphic layout (new in the portfolio): ivory ground, a maroon arch
(a sitting-room doorway, as on the story card) in the centre with the older
storyteller seated in the marigold wingback under the voice bars; the Hindi
name and tagline to the left of the arch, the English name and tagline to the
right; a marigold voice-bar strip under both. Not a dark ground, not text left
with an icon right.

Run from apps/story-chair/app:
    python3 test_store/compose_store.py
"""
import sys
from pathlib import Path

from PIL import Image, ImageDraw

APP = Path(__file__).resolve().parents[1]
ROOT = APP.parent  # apps/story-chair
sys.path.insert(0, str(ROOT / 'art/tools'))
import make_art as A  # noqa: E402

RAW = APP / 'build/store_raw'
OUT = ROOT / 'store/screenshots'
INK = '#3A2A24'

# Caption per shot. Hindi needs the fluent review (see store/listing.md).
CAPTIONS = {
    '01-today': (
        'A question a day, in your own voice',
        'हर दिन एक सवाल, अपनी आवाज़ में',
    ),
    '02-recording': (
        'Tap Speak and tell it your way',
        '"बोलें" दबाएँ और अपने ढंग से बताएँ',
    ),
    '03-saved': (
        'Send it to the family group',
        'परिवार के ग्रुप में भेजें',
    ),
    '04-card': (
        'A picture card goes with each answer',
        'हर जवाब के साथ एक तस्वीर वाला कार्ड',
    ),
    '05-my-stories': (
        'Every answer stays on your phone',
        'हर जवाब आपके फ़ोन में ही रहता है',
    ),
    '06-mic-explain': (
        'The microphone works only while you record',
        'माइक्रोफ़ोन सिर्फ़ रिकॉर्डिंग के समय चलता है',
    ),
    '07-setup': (
        'A family member can set it up',
        'परिवार का कोई सदस्य इसे तैयार कर सकता है',
    ),
}


def storyteller(w: int) -> Image.Image:
    return A.svg_png(A.storyteller_svg(INK, A.MARIGOLD, A.MAROON), w, round(w * 140 / 120))


def rounded(im: Image.Image, r: int) -> Image.Image:
    mask = Image.new('L', im.size, 0)
    ImageDraw.Draw(mask).rounded_rectangle([0, 0, im.size[0] - 1, im.size[1] - 1], r, fill=255)
    out = im.convert('RGBA')
    out.putalpha(mask)
    return out


def caption_lines(d: ImageDraw.ImageDraw, text: str, size: int, width: int) -> list[str]:
    # make_art.wrap measures with the Latin face; Devanagari runs are a little
    # wider, so leave margin.
    return A.wrap(d, text, size, int(width * 0.9), True)


def frame(lang: str, name: str) -> None:
    W, H = 1080, 1920
    band = 400
    img = Image.new('RGBA', (W, H), A.IVORY)
    d = ImageDraw.Draw(img)
    d.rectangle([0, 0, W, band], fill=A.MAROON)
    en, hi = CAPTIONS[name]
    text = en if lang == 'en' else hi
    size = 64
    left, right = 250, W - 50
    lines = caption_lines(d, text, size, right - left)
    line_h = 96
    y = (band - line_h * len(lines)) / 2 - 10
    for line in lines:
        A.mtext(d, ((left + right) / 2, y), line, size, A.IVORY, bold=True, anchor='ma')
        y += line_h
    t = storyteller(190)
    img.alpha_composite(t, (40, band - t.size[1] + 8))

    shot = Image.open(RAW / lang / f'{name}.png').convert('RGB')
    top, bottom = band + 56, H - 64
    if shot.size == (1080, 1350):  # the picture card
        avail_w = W - 160
        h = round(shot.size[1] * avail_w / shot.size[0])
        shot = shot.resize((avail_w, h), Image.LANCZOS)
    else:
        h = bottom - top
        w = round(shot.size[0] * h / shot.size[1])
        shot = shot.resize((w, h), Image.LANCZOS)
    x = (W - shot.size[0]) // 2
    y = top + ((bottom - top) - shot.size[1]) // 2
    d = ImageDraw.Draw(img)
    d.rounded_rectangle([x - 8, y - 8, x + shot.size[0] + 7, y + shot.size[1] + 7], 44, fill=A.MAROON)
    img.alpha_composite(rounded(shot, 38), (x, y))
    out = OUT / lang / f'{name}.png'
    out.parent.mkdir(parents=True, exist_ok=True)
    img.convert('RGB').save(out, optimize=True)
    print('wrote', out.relative_to(ROOT))


def feature_graphic() -> None:
    W, H = 1024, 500
    img = Image.new('RGBA', (W, H), A.IVORY)
    d = ImageDraw.Draw(img)
    # Centre arch: the sitting-room doorway.
    aw = 300
    ax0, ax1 = (W - aw) // 2, (W + aw) // 2
    d.rectangle([ax0, 170, ax1, H], fill=A.MAROON)
    d.pieslice([ax0, 20, ax1, 320], 180, 360, fill=A.MAROON)
    t = storyteller(250)
    img.alpha_composite(t, ((W - t.size[0]) // 2, H - t.size[1] + 6))
    waves = (
        '<svg xmlns="http://www.w3.org/2000/svg" viewBox="34 6 40 28" width="40" height="28">'
        f'{A.WAVES}</svg>'
    )
    img.alpha_composite(A.svg_png(waves, 120, 84), ((W - 120) // 2, 70))
    d = ImageDraw.Draw(img)
    lc = ax0 / 2  # centre of the left zone
    rc = (ax1 + W) / 2
    # The app name: Hindi on the left, its Latin transliteration on the right.
    A.mtext(d, (lc, 70), 'रोज़ एक', 80, A.MAROON, bold=True, anchor='ma')
    A.mtext(d, (lc, 168), 'सवाल', 80, A.MAROON, bold=True, anchor='ma')
    A.mtext(d, (lc, 290), 'हर दिन एक सवाल,', 32, A.BROWN, anchor='ma')
    A.mtext(d, (lc, 338), 'अपनी आवाज़ में जवाब', 32, A.BROWN, anchor='ma')
    A.mtext(d, (rc, 78), 'Roz Ek', 68, A.MAROON, bold=True, anchor='ma')
    A.mtext(d, (rc, 172), 'Sawal', 68, A.MAROON, bold=True, anchor='ma')
    A.mtext(d, (rc, 292), 'One question a day,', 30, A.BROWN, anchor='ma')
    A.mtext(d, (rc, 338), 'in your own voice', 30, A.BROWN, anchor='ma')
    A.wave_bars(d, 40, 440, ax0 - 80, 46, A.MARIGOLD)
    A.wave_bars(d, ax1 + 40, 440, W - ax1 - 80, 46, A.MARIGOLD)
    out = ROOT / 'store/feature-graphic.png'
    img.convert('RGB').save(out, optimize=True)
    print('wrote', out.relative_to(ROOT))


def main() -> None:
    if not RAW.is_dir():
        sys.exit('Run test_store/store_screenshots_test.dart first (see its header).')
    for lang in ('en', 'hi'):
        for name in CAPTIONS:
            frame(lang, name)
    feature_graphic()


if __name__ == '__main__':
    main()
