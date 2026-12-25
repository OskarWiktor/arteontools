"""Builds paper-sizes.apkg: python build.py (needs the "anki" package)."""

import html
import sys
import tempfile
from pathlib import Path

from anki.collection import Collection, DeckIdLimit, ExportAnkiPackageOptions
from anki.models import NotetypeDict

DECK = "Paper Sizes and Print Units"
MM_PER_INCH = 25.4

# ISO 216 (A and B), ISO 269 (C and DL), in millimetres.
ISO = {
    "A0": (841, 1189), "A1": (594, 841), "A2": (420, 594), "A3": (297, 420),
    "A4": (210, 297), "A5": (148, 210), "A6": (105, 148), "A7": (74, 105),
    "A8": (52, 74), "A9": (37, 52), "A10": (26, 37),
    "B0": (1000, 1414), "B1": (707, 1000), "B2": (500, 707), "B3": (353, 500),
    "B4": (250, 353), "B5": (176, 250), "B6": (125, 176), "B7": (88, 125),
    "B8": (62, 88), "B9": (44, 62), "B10": (31, 44),
    "C3": (324, 458), "C4": (229, 324), "C5": (162, 229), "C6": (114, 162),
    "C7": (81, 114), "DL": (110, 220),
}
# ANSI/ASME Y14.1 and the usual names in North America, in inches.
AMERICAN = {
    "Letter (ANSI A)": (8.5, 11), "Legal": (8.5, 14), "Tabloid (ANSI B)": (11, 17),
    "ANSI C": (17, 22), "ANSI D": (22, 34), "ANSI E": (34, 44),
    "ARCH A": (9, 12), "ARCH B": (12, 18), "ARCH C": (18, 24),
    "ARCH D": (24, 36), "ARCH E": (36, 48),
}
# JIS P 0138, in millimetres. The Japanese B series is larger than the ISO one.
JAPANESE = {"JIS B4": (257, 364), "JIS B5": (182, 257)}

FACTS = [
    ("What is the ratio of the sides of every A, B and C size?",
     "1 to √2, about 1:1.414. When you cut a sheet in half across its long side, both halves keep the same proportions.", "rules"),
    ("What is the area of an A0 sheet?", "1 square metre, apart from rounding to whole millimetres.", "rules"),
    ("How many A4 sheets fit on one A0 sheet?", "16. Each step down the series halves the sheet, and A4 is four steps below A0.", "rules"),
    ("How do you get the size of an A5 sheet from A4?", "Cut A4 in half across its long side.", "rules"),
    ("How much does one A4 sheet of 80 g/m² paper weigh?", "About 5 grams, because A4 is one sixteenth of a square metre.", "rules"),
    ("How do the B sizes relate to the A sizes?", "Each B size is the geometric mean of two neighbouring A sizes. B1 lies between A0 and A1.", "rules"),
    ("What is the C series for?", "Envelopes. Each C size is slightly larger than the A size with the same number.", "envelopes"),
    ("Which envelope takes an unfolded A4 sheet?", "C4 (229 × 324 mm).", "envelopes"),
    ("Which envelope takes an A4 sheet folded once?", "C5 (162 × 229 mm).", "envelopes"),
    ("Which envelope takes an A4 sheet folded twice, to A6?", "C6 (114 × 162 mm).", "envelopes"),
    ("Which envelope takes an A4 sheet folded into three equal parts?", "DL (110 × 220 mm).", "envelopes"),
    ("Which sheet is wider, A4 or US Letter?", "Letter, by about 6 mm. A4 is about 18 mm taller.", "american"),
    ("How many millimetres are in one inch?", "Exactly 25.4 mm.", "units"),
    ("How many points are in one inch in desktop publishing and CSS?", "72 points.", "units"),
    ("How many points are in one pica?", "12 points.", "units"),
    ("How many picas are in one inch?", "6 picas.", "units"),
    ("How many CSS pixels are in one CSS inch?", "96 pixels.", "units"),
    ("How many CSS pixels is 12 pt?", "16 px, because 1 pt is 96/72 px.", "units"),
    ("How many points is 1 CSS pixel?", "0.75 pt.", "units"),
    ("What does DPI mean on a printer?", "Dots per inch: how many dots of ink the printer can place along one inch.", "units"),
    ("What does PPI mean for an image?", "Pixels per inch: how many image pixels land on one inch of the print.", "units"),
    ("How do you calculate the pixels for a print?", "Pixels = millimetres ÷ 25.4 × PPI. In inches: pixels = inches × PPI.", "pixels"),
]


def pixels(mm: float, ppi: int) -> int:
    return round(mm / MM_PER_INCH * ppi)


for size in ("A3", "A4", "A5", "A6"):
    for ppi in (150, 300):
        w, h = (pixels(side, ppi) for side in ISO[size])
        FACTS.append((f"How many pixels does {size} need at {ppi} PPI?", f"{w} × {h} px", "pixels"))
FACTS.append(("How many pixels does US Letter need at 300 PPI?", "2550 × 3300 px", "pixels"))

STYLE = """
.card { font: 24px/1.45 system-ui, sans-serif; text-align: center; color: #1d1f27; background: #fff; padding: 16px; }
.nightMode.card { color: #f2f3f5; background: #202124; }
.hint { font-size: 16px; opacity: .75; }
.answer { font-size: 30px; font-weight: 600; }
svg { display: block; margin: 16px auto 0; }
"""


def number(value: float) -> str:
    return f"{value:.1f}".rstrip("0").rstrip(".") if value % 1 else str(int(value))


def drawing(w_mm: float, h_mm: float, name: str) -> str:
    """The sheet next to an outline of A4, in the same scale."""
    if name == "A4":
        return ""
    a4_w, a4_h = ISO["A4"]
    scale = 170 / max(h_mm, a4_h)
    w, h, aw, ah = (round(side * scale, 1) for side in (w_mm, h_mm, a4_w, a4_h))
    width = max(w, aw) + 4
    label = html.escape(f"{name} compared with A4")
    return (
        f'<svg width="{width}" height="174" viewBox="-2 -2 {width} 174" role="img" aria-label="{label}">'
        f'<rect y="{170 - h:.1f}" width="{w}" height="{h}" fill="#0b6b4f" fill-opacity=".35" stroke="#0b6b4f"/>'
        f'<rect y="{170 - ah:.1f}" width="{aw}" height="{ah}" fill="none" stroke="currentColor" stroke-dasharray="4 3"/></svg>'
        '<div class="hint">The dashed outline is A4.</div>'
    )


def notetype(col: Collection, name: str, fields: list[str], cards: list[tuple[str, str, str]]) -> NotetypeDict:
    model = col.models.new(name)
    for field in fields:
        col.models.add_field(model, col.models.new_field(field))
    for title, front, back in cards:
        template = col.models.new_template(title)
        template["qfmt"] = front
        template["afmt"] = "{{FrontSide}}<hr id=answer>" + back
        col.models.add_template(model, template)
    model["css"] = STYLE
    col.models.add_dict(model)
    return col.models.by_name(name)


def build(target: Path) -> int:
    with tempfile.TemporaryDirectory() as folder:
        col = Collection(str(Path(folder) / "deck.anki2"))
        deck_id = col.decks.id(DECK)
        size_type = notetype(
            col, "Paper size", ["Name", "Main", "Other", "Drawing"],
            [
                ("Name to size", "{{Name}}<div class=hint>What are its dimensions?</div>",
                 "<div class=answer>{{Main}}</div>{{Other}}{{Drawing}}"),
                ("Size to name", "{{Main}}<div class=hint>Which paper size is it?</div>",
                 "<div class=answer>{{Name}}</div>{{Other}}{{Drawing}}"),
            ],
        )
        fact_type = notetype(
            col, "Print fact", ["Question", "Answer"],
            [("Question", "{{Question}}", "{{Answer}}")],
        )

        def add(model: NotetypeDict, fields: list[str], tag: str) -> None:
            note = col.new_note(model)
            note.fields = fields
            note.tags = [f"paper::{tag}"]
            col.add_note(note, deck_id)

        order = ["A4", "A3", "A5", "A6", "A2", "A1", "A0"]
        names = order + [name for name in ISO if name not in order]
        for name in names[:7]:
            add_size(add, size_type, name, *ISO[name], "mm", "iso-a")
        for question, answer, tag in FACTS:
            add(fact_type, [html.escape(question), html.escape(answer)], tag)
        for name in names[7:]:
            series = {"A": "iso-a", "B": "iso-b"}.get(name[0], "envelopes")
            add_size(add, size_type, name, *ISO[name], "mm", series)
        for name, sides in AMERICAN.items():
            add_size(add, size_type, name, *sides, "in", "american")
        for name, sides in JAPANESE.items():
            add_size(add, size_type, name, *sides, "mm", "japanese")

        count = col.note_count()
        options = ExportAnkiPackageOptions(with_media=True, legacy=True)
        col.export_anki_package(
            out_path=str(target), options=options, limit=DeckIdLimit(deck_id)
        )
        col.close()
    return count


def add_size(add, model, name: str, width: float, height: float, unit: str, tag: str) -> None:
    if unit == "mm":
        main = f"{number(width)} × {number(height)} mm"
        other = f"{width / MM_PER_INCH:.2f} × {height / MM_PER_INCH:.2f} in"
        w_mm, h_mm = width, height
    else:
        main = f"{number(width)} × {number(height)} in"
        w_mm, h_mm = width * MM_PER_INCH, height * MM_PER_INCH
        other = f"{number(round(w_mm, 1))} × {number(round(h_mm, 1))} mm"
    add(model, [name, main, f"<div class=hint>{other}</div>", drawing(w_mm, h_mm, name)], tag)


if __name__ == "__main__":
    out = Path(sys.argv[1] if len(sys.argv) > 1 else "paper-sizes.apkg").resolve()
    print(f"{build(out)} notes in {out}")
