"""Build screenshot-only Noto Sans copies that also carry the two symbol glyphs.

The bundled Noto Sans has no U+25CF (black circle, the "Recording" banner) or
U+2713 (check mark, "Saved"). A phone draws them from the system fallback
fonts, but flutter-tester has no glyph fallback, so the store screenshots would
show boxes. This copies those two glyphs from the system DejaVu Sans (scaled
from 2048 to 1000 units per em; composite glyphs are flattened) into Noto Sans
copies under build/store_fonts/, which is git-ignored. The fonts are used by
test_store/ only and never ship in the APK (assets/fonts is unchanged).

Run from apps/story-chair/app with any Python that has fontTools:
    python3 test_store/make_store_fonts.py
"""
import os
import sys

from fontTools.pens.recordingPen import DecomposingRecordingPen
from fontTools.pens.transformPen import TransformPen
from fontTools.pens.ttGlyphPen import TTGlyphPen
from fontTools.ttLib import TTFont

DEJAVU = '/usr/share/fonts/truetype/dejavu'
OUT = 'build/store_fonts'
GLYPHS = [0x25CF, 0x2713]
PAIRS = {
    'NotoSans-Regular.ttf': 'DejaVuSans.ttf',
    'NotoSans-Bold.ttf': 'DejaVuSans-Bold.ttf',
}


def merge(noto_path, dejavu_path, out_path):
    dst = TTFont(noto_path)
    src = TTFont(dejavu_path)
    k = dst['head'].unitsPerEm / src['head'].unitsPerEm
    src_cmap = src.getBestCmap()
    src_set = src.getGlyphSet()
    order = dst.getGlyphOrder()
    for cp in GLYPHS:
        name = src_cmap[cp]
        rec = DecomposingRecordingPen(src_set)
        src_set[name].draw(rec)
        pen = TTGlyphPen(None)
        rec.replay(TransformPen(pen, (k, 0, 0, k, 0, 0)))
        new = 'storeglyph%04X' % cp
        dst['glyf'].glyphs[new] = pen.glyph()
        order.append(new)
        adv, lsb = src['hmtx'].metrics[name]
        dst['hmtx'].metrics[new] = (round(adv * k), round(lsb * k))
        for table in dst['cmap'].tables:
            if table.isUnicode():
                table.cmap[cp] = new
    dst.setGlyphOrder(order)
    dst['glyf'].glyphOrder = order
    dst['maxp'].numGlyphs = len(order)
    if 'post' in dst:
        dst['post'].formatType = 3.0  # drop glyph names
    for tag in ('hdmx', 'LTSH', 'VDMX'):  # per-glyph hinting tables
        if tag in dst:
            del dst[tag]
    dst.save(out_path)


def main():
    if not os.path.isdir('assets/fonts'):
        sys.exit('Run from apps/story-chair/app.')
    os.makedirs(OUT, exist_ok=True)
    for noto, dejavu in PAIRS.items():
        merge(f'assets/fonts/{noto}', f'{DEJAVU}/{dejavu}', f'{OUT}/{noto}')
        print('wrote', f'{OUT}/{noto}')


if __name__ == '__main__':
    main()
