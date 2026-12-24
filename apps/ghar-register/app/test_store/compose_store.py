"""Frame the raw store captures for the Play listing (growth-publisher).

Input: build/store_raw/{hi,en}/{phone,tablet-7,tablet-10}/*.png from
test_store/store_screenshots_test.dart, and the Roboto copies in
build/store_fonts/ (make_store_fonts.py) for Latin captions.
Output: ../store/screenshots/{hi,en}/{phone,tablet-7,tablet-10}/NN-name.png,
9:16, 24-bit RGB. Captions stay inside the top 20 % of the image (Play rule)
and shrink to fit the width.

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
FONTS = APP / 'build/store_fonts'
A.LAT = str(FONTS / 'Roboto-Regular.ttf')
A.LAT_B = str(FONTS / 'Roboto-Bold.ttf')

# Output scale of the 1080 x 1920 layout per device type.
SCALE = {'phone': 1, 'tablet-7': 1, 'tablet-10': 1.5}
# Tablets get the screens that use the width; Play asks for at least four.
TABLET_SHOTS = {
    '01-hisaab-check', '02-away', '03-aaj', '04-hisaab-card', '05-month',
}

# Two caption lines per shot (hi, en). Hindi needs the fluent review.
CAPTIONS = {
    '01-hisaab-check': (
        ('वेंडर का बिल मिलाएँ', 'फ़र्क़ और उसके दिन देखें'),
        ("Check the vendor's bill", 'See the difference and its days'),
    ),
    '02-away': (
        ('बाहर जा रहे हैं?', 'सारे दिन एक बार में छुट्टी'),
        ('Going away?', 'Mark every day off at once'),
    ),
    '03-aaj': (
        ('रोज़ का दिन अपने आप भरा', 'बस बदलाव पर एक टैप'),
        ('Every usual day is filled in', 'One tap only when it changes'),
    ),
    '04-hisaab-card': (
        ('हिसाब कार्ड शेयर करें', 'हिन्दी और अंग्रेज़ी में'),
        ('Share the Hisaab card', 'In Hindi and English'),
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
        ('दूध, अख़बार, बाई + 9 सेवाएँ', 'टैप करके जोड़ें'),
        ('Milk, paper, help and 9 more', 'Tap to add'),
    ),
}


def rounded(im: Image.Image, r: int) -> Image.Image:
    mask = Image.new('L', im.size, 0)
    ImageDraw.Draw(mask).rounded_rectangle([0, 0, im.size[0] - 1, im.size[1] - 1], r, fill=255)
    out = im.convert('RGBA')
    out.putalpha(mask)
    return out


def fit(d: ImageDraw.ImageDraw, text: str, size: int, width: int, bold: bool) -> int:
    """Largest size up to [size] at which [text] fits [width]."""
    while size > 20:
        fd = A.font(A.DEVA_B if bold else A.DEVA, size)
        fl = A.font(A.LAT_B if bold else A.LAT, size)
        if sum(d.textlength(c, font=fd if A.is_deva(c) else fl) for c in text) <= width:
            break
        size -= 1
    return size


def frame(lang: str, device: str, name: str) -> None:
    k = SCALE[device]

    def s(v: float) -> int:
        return round(v * k)

    W, H = s(1080), s(1920)
    img = Image.new('RGBA', (W, H), A.CREAM)
    d = ImageDraw.Draw(img)
    A.ruled(d, W, H, s(60), s(84), s(56), s(3))
    hi, en = CAPTIONS[name]
    line1, line2 = hi if lang == 'hi' else en
    room = W - s(180) - s(40)
    size1 = fit(d, line1, s(72), room, True)
    size2 = fit(d, line2, s(50), room, False)
    # Baselines sit just above the ruled lines at y = 144 and 228.
    A.tick(d, s(92), s(80), s(60), s(11))
    A.mtext(d, (s(180), s(138) - A.font(A.LAT_B, size1).getmetrics()[0]), line1, size1, A.INK, bold=True)
    A.mtext(d, (s(180), s(221) - A.font(A.LAT, size2).getmetrics()[0]), line2, size2, A.GREY)
    shot = Image.open(RAW / lang / device / f'{name}.png').convert('RGB')
    top, bottom, max_w = s(280), H - s(40), s(940)
    h = bottom - top
    w = round(shot.size[0] * h / shot.size[1])
    if w > max_w:
        w, h = max_w, round(shot.size[1] * max_w / shot.size[0])
        top += (bottom - top - h) // 2
    shot = shot.resize((w, h), Image.LANCZOS)
    x = (W - w) // 2 + s(30)
    b = s(8)
    d.rounded_rectangle([x - b, top - b, x + w + b - 1, top + h + b - 1], s(44), fill=A.INK)
    img.alpha_composite(rounded(shot, s(38)), (x, top))
    out = OUT / lang / device / f'{name}.png'
    out.parent.mkdir(parents=True, exist_ok=True)
    img.convert('RGB').save(out, optimize=True)
    print('wrote', out.relative_to(ROOT))


def main() -> None:
    if not RAW.is_dir():
        sys.exit('Run test_store/store_screenshots_test.dart first (see its header).')
    for lang in ('hi', 'en'):
        for device in SCALE:
            for name in CAPTIONS:
                if device == 'phone' or name in TABLET_SHOTS:
                    frame(lang, device, name)


if __name__ == '__main__':
    main()
