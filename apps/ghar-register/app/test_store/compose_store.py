"""Frame the raw store captures for the Play listing (growth-publisher).

Input: build/store_raw/{hi,en}/*.png from test_store/store_screenshots_test.dart.
Output: ../store/screenshots/{hi,en}/NN-name.png, 1080 x 1920, 24-bit RGB.

The frame is a register page drawn with the asset-art generator's own helpers
and palette (art/tools/make_art.py: ruled lines, margin double rule, tick,
Devanagari/Latin text runs): the caption is written on the ruled page in ink
blue after a green tick, and the untouched app screen sits below it in a
rounded ink-blue frame. The feature graphic is asset-art's final
store/feature-graphic.png and is not redrawn here.

Run from apps/ghar-register/app:
    python3 test_store/compose_store.py
"""
import sys
from pathlib import Path

from PIL import Image, ImageDraw

APP = Path(__file__).resolve().parents[1]
ROOT = APP.parent  # apps/ghar-register
sys.path.insert(0, str(ROOT / 'art/tools'))
import make_art as A  # noqa: E402

RAW = APP / 'build/store_raw'
OUT = ROOT / 'store/screenshots'

# Two caption lines per shot (hi, en). Hindi needs the fluent review.
CAPTIONS = {
    '01-aaj': (
        ('रोज़ का दिन अपने आप भरा', 'बस बदलाव पर एक टैप'),
        ('Every usual day is filled in', 'One tap only when it changes'),
    ),
    '02-hisaab-check': (
        ('वेंडर का बिल मिलाएँ', 'फ़र्क़ और उसके दिन देखें'),
        ("Check the vendor's bill", 'See the difference and its days'),
    ),
    '03-hisaab-card': (
        ('हिसाब कार्ड शेयर करें', 'हिन्दी और अंग्रेज़ी में'),
        ('Share the Hisaab card', 'In Hindi and English'),
    ),
    '04-away': (
        ('बाहर जा रहे हैं?', 'सारे दिन एक बार में छुट्टी'),
        ('Going away?', 'Mark every day off at once'),
    ),
    '05-month': (
        ('पूरा महीना एक नज़र में', 'छुट्टी, नहीं आया, बदलाव'),
        ('The whole month at a glance', "Leave, didn't come, changes"),
    ),
    '06-vendors': (
        ('हर सेवा का अपना हिसाब', 'मात्रा, गिनती या हाज़िरी'),
        ('Each service, its own way', 'Quantity, count or presence'),
    ),
    '07-add-vendors': (
        ('दूध, अख़बार, बाई और 9 और', 'टैप करके जोड़ें'),
        ('Milk, paper, help and 9 more', 'Tap to add'),
    ),
}


def rounded(im: Image.Image, r: int) -> Image.Image:
    mask = Image.new('L', im.size, 0)
    ImageDraw.Draw(mask).rounded_rectangle([0, 0, im.size[0] - 1, im.size[1] - 1], r, fill=255)
    out = im.convert('RGBA')
    out.putalpha(mask)
    return out


def frame(lang: str, name: str) -> None:
    W, H = 1080, 1920
    img = Image.new('RGBA', (W, H), A.CREAM)
    d = ImageDraw.Draw(img)
    A.ruled(d, W, H, 60, 84, 96, 3)
    hi, en = CAPTIONS[name]
    line1, line2 = hi if lang == 'hi' else en
    A.tick(d, 130, 110, 54, 10)
    A.mtext(d, (204, 86), line1, 60, A.INK, bold=True)
    A.mtext(d, (204, 188), line2, 44, A.GREY)
    shot = Image.open(RAW / lang / f'{name}.png').convert('RGB')
    top, bottom = 320, H - 56
    h = bottom - top
    w = round(shot.size[0] * h / shot.size[1])
    shot = shot.resize((w, h), Image.LANCZOS)
    x = (W - w) // 2 + 30
    d.rounded_rectangle([x - 8, top - 8, x + w + 7, top + h + 7], 44, fill=A.INK)
    img.alpha_composite(rounded(shot, 38), (x, top))
    out = OUT / lang / f'{name}.png'
    out.parent.mkdir(parents=True, exist_ok=True)
    img.convert('RGB').save(out, optimize=True)
    print('wrote', out.relative_to(ROOT))


def main() -> None:
    if not RAW.is_dir():
        sys.exit('Run test_store/store_screenshots_test.dart first (see its header).')
    for lang in ('hi', 'en'):
        for name in CAPTIONS:
            frame(lang, name)


if __name__ == '__main__':
    main()
