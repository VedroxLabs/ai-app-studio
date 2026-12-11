"""Build screenshot-only Roboto copies that also carry two symbol glyphs.

Ghar Register uses the system Roboto for Latin text. The Flutter SDK's Roboto
has no U+2713 (check mark: "Paid ✓", "Bill check ✓") or U+2192 (arrow). A phone
draws them from the system fallback fonts, but flutter-tester has no glyph
fallback, so the store screenshots would show boxes. This copies those glyphs
from the system DejaVu Sans (same 2048 units per em; composite glyphs are
flattened) into Roboto copies under build/store_fonts/, which is git-ignored.
The fonts are used by test_store/ only and never ship in the APK.

It also writes Noto Sans Devanagari copies with Roboto's Latin glyphs merged
in (Roboto scaled to 1000 units per em; Devanagari glyphs win on shared code
points). The Hisaab card paints text with only `fontFamilyFallback:
[NotoSansDevanagari]` and no family, so on a phone its Latin letters come from
the system fallback font; flutter-tester has none and would draw boxes.
(Adapted from apps/meterless/app/test_store/make_store_fonts.py.)

Run from apps/ghar-register/app with any Python that has fontTools:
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
GLYPHS = [0x2713, 0x2192]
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


def merge_devanagari(weight):
    import tempfile
    from fontTools.merge import Merger
    from fontTools.ttLib.scaleUpem import scale_upem
    latin = TTFont(f'{OUT}/Roboto-{weight}.ttf')
    scale_upem(latin, 1000)
    for tag in ('GPOS', 'GSUB', 'GDEF', 'kern', 'hdmx', 'LTSH', 'VDMX', 'DSIG'):
        if tag in latin:
            del latin[tag]
    with tempfile.TemporaryDirectory() as tmp:
        path = f'{tmp}/latin.ttf'
        latin.save(path)
        merged = Merger().merge(
            [f'assets/fonts/NotoSansDevanagari-{weight}.ttf', path])
    out = f'{OUT}/NotoSansDevanagari-{weight}.ttf'
    merged.save(out)
    print('wrote', out)


def main():
    os.makedirs(OUT, exist_ok=True)
    for roboto, dejavu in PAIRS.items():
        merge(f'{SDK}/{roboto}', f'{DEJAVU}/{dejavu}', f'{OUT}/{roboto}')
        print('wrote', f'{OUT}/{roboto}')
    for weight in ('Regular', 'Bold'):
        merge_devanagari(weight)


if __name__ == '__main__':
    main()
