#!/usr/bin/env python3
"""Cut the static font files Host Folio bundles from the official Google Fonts variable sources.

Sources (SIL OFL 1.1, no Reserved Font Name, so static instances may keep their names):
  https://raw.githubusercontent.com/google/fonts/main/ofl/cormorantgaramond/CormorantGaramond%5Bwght%5D.ttf
  https://raw.githubusercontent.com/google/fonts/main/ofl/cormorantgaramond/CormorantGaramond-Italic%5Bwght%5D.ttf
  https://raw.githubusercontent.com/google/fonts/main/ofl/inter/Inter%5Bopsz,wght%5D.ttf
Download them to a directory OUTSIDE the repo, then:
  python3 apps/host-folio/art/tools/make_fonts.py <dir with CG.ttf CG-Italic.ttf Inter.ttf OFL-cormorant.txt OFL-inter.txt>
"""
import shutil
import sys
from pathlib import Path

from fontTools.ttLib import TTFont
from fontTools.varLib.instancer import instantiateVariableFont

OUT = Path(__file__).resolve().parents[1] / "assets" / "fonts"
JOBS = [
    ("CG.ttf", {"wght": 500}, "CormorantGaramond-Medium.ttf"),
    ("CG.ttf", {"wght": 600}, "CormorantGaramond-SemiBold.ttf"),
    ("CG-Italic.ttf", {"wght": 500}, "CormorantGaramond-MediumItalic.ttf"),
    ("Inter.ttf", {"wght": 400, "opsz": 14}, "Inter-Regular.ttf"),
    ("Inter.ttf", {"wght": 600, "opsz": 14}, "Inter-SemiBold.ttf"),
]


def main() -> None:
    src = Path(sys.argv[1])
    OUT.mkdir(parents=True, exist_ok=True)
    for name, loc, out in JOBS:
        f = instantiateVariableFont(TTFont(src / name), loc, updateFontNames=True)
        f.save(OUT / out)
    shutil.copy(src / "OFL-cormorant.txt", OUT / "OFL-CormorantGaramond.txt")
    shutil.copy(src / "OFL-inter.txt", OUT / "OFL-Inter.txt")


if __name__ == "__main__":
    main()
