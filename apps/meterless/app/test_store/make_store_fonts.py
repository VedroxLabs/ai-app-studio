"""Build screenshot-only Roboto copies that also carry the game's symbol glyphs.

The Flutter SDK's Roboto has no U+2153 (one third), U+2154 (two thirds),
U+2713 (check mark), U+2605 or U+2606 (stars). A phone shows them through the
system's fallback fonts, but flutter-tester has no glyph fallback, so the store
screenshots would show boxes on contact-sheet tags and star rows. This copies
those glyphs from the system DejaVu Sans (same 2048 units per em; composite
glyphs are flattened) into Roboto copies under build/store_fonts/, which is
git-ignored. The fonts are used by test_store/ only and never ship in the APK.

Run from apps/meterless/app with any Python that has fontTools:
    python3 test_store/make_store_fonts.py
"""
import os
import sys

from fontTools.pens.recordingPen import DecomposingRecordingPen
from fontTools.pens.ttGlyphPen import TTGlyphPen
from fontTools.ttLib import TTFont

SDK = os.path.expanduser(
    os.environ.get('FLUTTER_ROOT', '/home/user/sdk/flutter')
) + '/bin/cache/artifacts/material_fonts'
DEJAVU = '/usr/share/fonts/truetype/dejavu'
OUT = 'build/store_fonts'
GLYPHS = [0x2153, 0x2154, 0x2713, 0x2605, 0x2606]
PAIRS = {
    'Roboto-Regular.ttf': 'DejaVuSans.ttf',
    'Roboto-Light.ttf': 'DejaVuSans.ttf',
    'Roboto-Medium.ttf': 'DejaVuSans-Bold.ttf',
    'Roboto-Bold.ttf': 'DejaVuSans-Bold.ttf',
}


def merge(roboto_path, dejavu_path, out_path):
    dst = TTFont(roboto_path)
    src = TTFont(dejavu_path)
    if dst['head'].unitsPerEm != src['head'].unitsPerEm:
        sys.exit('units per em differ')
    src_cmap = src.getBestCmap()
    src_set = src.getGlyphSet()
    order = dst.getGlyphOrder()
    for cp in GLYPHS:
        name = src_cmap[cp]
        rec = DecomposingRecordingPen(src_set)
        src_set[name].draw(rec)
        pen = TTGlyphPen(None)
        rec.replay(pen)
        new = 'storeglyph%04X' % cp
        dst['glyf'].glyphs[new] = pen.glyph()
        order.append(new)
        dst['hmtx'].metrics[new] = src['hmtx'].metrics[name]
        for table in dst['cmap'].tables:
            if table.isUnicode():
                table.cmap[cp] = new
    dst.setGlyphOrder(order)
    dst['glyf'].glyphOrder = order
    dst['maxp'].numGlyphs = len(order)
    if 'post' in dst:
        dst['post'].formatType = 3.0  # drop glyph names; avoids name tables
    dst.save(out_path)


def main():
    os.makedirs(OUT, exist_ok=True)
    for roboto, dejavu in PAIRS.items():
        merge(f'{SDK}/{roboto}', f'{DEJAVU}/{dejavu}', f'{OUT}/{roboto}')
        print('wrote', f'{OUT}/{roboto}')


if __name__ == '__main__':
    main()
