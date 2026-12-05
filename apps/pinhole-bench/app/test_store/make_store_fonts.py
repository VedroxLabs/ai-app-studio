"""Build screenshot-only Roboto copies that also carry the arrow glyph.

The Flutter SDK's Roboto has no U+2192 (→), and flutter-tester has no system
glyph fallback, so the store screenshots would show a box where a phone shows
an arrow (solargraphy card dates). This copies that glyph from the system
DejaVu Sans (same 2048 units per em) into Roboto copies under build/store_fonts/, which is
git-ignored. The fonts are used by test_store/ only and never ship in the APK.

Run from apps/pinhole-bench/app with any Python that has fontTools:
    python3 test_store/make_store_fonts.py
"""
import copy
import os
import sys

from fontTools.ttLib import TTFont

SDK = os.path.expanduser(
    os.environ.get('FLUTTER_ROOT', '/home/user/sdk/flutter')
) + '/bin/cache/artifacts/material_fonts'
DEJAVU = '/usr/share/fonts/truetype/dejavu'
OUT = 'build/store_fonts'
ARROWS = [0x2192]  # the only app glyph Roboto lacks (⅓ and ⁶ are in comments)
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
    order = dst.getGlyphOrder()
    for cp in ARROWS:
        name = src_cmap[cp]
        new = 'storearrow%04X' % cp
        glyph = copy.deepcopy(src['glyf'][name])
        if glyph.isComposite():
            sys.exit('composite glyph not supported: ' + name)
        dst['glyf'].glyphs[new] = glyph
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
