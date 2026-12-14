#!/usr/bin/env python3
"""Make the Assignment 9 NotebookLM pack's pictures, as Assignment 8's make_images.py does: each a
copy of a picture with a caption bar under it saying what it is (its kind), what it shows, and its
date and commit. The bar sits under the picture, not over it, so the picture isn't covered, and the
label goes wherever NotebookLM puts the image.

The pictures' sources are in images/raw/:
- 01-the-camper-sent.webp: the author's screenshot of a windowed debug run, 12 Dec 2026, at
  d8277e2, sent in chat;
- 02-the-raccoon-slips-away.png: the same run a few seconds later, from the author's Screenshots
  folder (Screenshot 2026-12-12 161742.png).
Each is cropped to the game's view: the window's title bar (the top 24 rows) and what's outside
the window's edges are cut off.

Run from the repo root with Pillow (Brutalist's venv has it):
    ../brutalist.art/.venv/Scripts/python.exe design/a9/notebooklm/make_images.py
"""
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

REPO = Path(__file__).resolve().parents[3]
OUT = Path(__file__).resolve().parent / "images"
RAW = OUT / "raw"
FONTS = REPO.parent / "brutalist.art" / "runtime" / "fonts" / "Inter" / "static"
WIDTH = 1280
MARGIN = 16

KINDS = {  # tag colour on the bar, as Assignment 8's
    "REAL GAME": "#3E7A4E",
}

# out name, source in raw/, crop box (left, top, right, bottom) or None, kind, what it shows, where it's from
PICTURES = [
    ("01-the-camper-sent.png", "01-the-camper-sent.webp", (1, 24, 1916, 1032), "REAL GAME",
     "F3 on: the camper in the red beanie, sent to a laugh's lead",
     "Screenshot by the author, 12 Dec 2026 (d8277e2): heat where he might be, blue where they can see."),
    ("02-the-raccoon-slips-away.png", "02-the-raccoon-slips-away.png", (0, 24, 1912, 1032), "REAL GAME",
     "Moments later: the camper looks about the lead; the raccoon slips away",
     "Screenshot by the author, 12 Dec 2026 (d8277e2): the chance has spread wherever nobody can see."),
]


def main() -> None:
    tag_font = ImageFont.truetype(str(FONTS / "Inter_28pt-Medium.ttf"), 26)
    what_font = ImageFont.truetype(str(FONTS / "Inter_28pt-Medium.ttf"), 26)
    from_font = ImageFont.truetype(str(FONTS / "Inter_28pt-Regular.ttf"), 21)
    for name, source, crop, kind, what, origin in PICTURES:
        im = Image.open(RAW / source).convert("RGB")
        if crop:
            im = im.crop(crop)
        im = im.resize((WIDTH, round(im.height * WIDTH / im.width)), Image.LANCZOS)
        bar = 96
        out = Image.new("RGB", (WIDTH, im.height + bar), "#1E2421")
        out.paste(im, (0, 0))
        d = ImageDraw.Draw(out)
        y = im.height + 14
        tw = d.textlength(kind, font=tag_font)
        # Each line must fit the bar: a caption cut off at the edge would say less than it should.
        what_right = MARGIN + tw + 36 + d.textlength(what, font=what_font)
        from_right = MARGIN + d.textlength(origin, font=from_font)
        if max(what_right, from_right) > WIDTH - MARGIN:
            raise SystemExit(f"{name}: a caption line is too long ({max(what_right, from_right):.0f} px "
                             f"of {WIDTH - MARGIN})")
        d.rounded_rectangle((MARGIN, y - 4, MARGIN + tw + 20, y + 32), radius=6, fill=KINDS[kind])
        d.text((MARGIN + 10, y), kind, font=tag_font, fill="white")
        d.text((MARGIN + tw + 36, y), what, font=what_font, fill="white")
        d.text((MARGIN, y + 44), origin, font=from_font, fill="#C9CFC9")
        out.save(OUT / name)
        print(name, out.size, f"widest line {max(what_right, from_right):.0f} px")


if __name__ == "__main__":
    main()
