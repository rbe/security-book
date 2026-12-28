"""Small helpers that draw the book's diagrams in one style. Used by chapters/*/scripts/diagrams.py.

The scripts hold the English texts. With BOOK_LANG=de, every text is looked up in diagrams.de.txt beside
the script, one "English = German" per line, and the picture is saved as name.de.svg.
A chapter without an English text still has German texts in its script, and only name.de.svg."""
import os
import re
import sys
from pathlib import Path
from xml.sax.saxutils import escape

COLORS = dict(blue=("#e0ecf8", "#1d4e89"), green=("#e3f1e5", "#2f6b3a"),
              yellow=("#fdf0d5", "#8a5a00"), red=("#f9e1de", "#9b2c1f"),
              gray=("#f1f5f9", "#64748b"), white=("#ffffff", "#1d4e89"))
# Colors of lines and text; the ones in MARKERS (color: id of the arrowhead) also work for lines
INKS = dict(black="#0f172a", dark="#334155", red=COLORS["red"][1], green=COLORS["green"][1])
MARKERS = dict(dark="p", red="r", green="g")
# The chapters in reading order
ORDER = (Path(__file__).resolve().parents[1] / "chapters" / "order.txt").read_text(encoding="utf-8")
LABELS = [line for line in ORDER.splitlines() if line and line[0] != "#"]


GERMAN = os.environ.get("BOOK_LANG") == "de"
SCRIPT = Path(sys.argv[0]).resolve()
CHAPTER = SCRIPT.parents[1] if len(SCRIPT.parents) > 1 else SCRIPT.parent
HAS_ENGLISH = (CHAPTER / "content" / f"{CHAPTER.name}.md").exists()
HAS_GERMAN = (CHAPTER / "content" / f"{CHAPTER.name}.de.md").exists()
WORDS = SCRIPT.with_name("diagrams.de.txt")
WORDS = dict(line.split(" = ", 1) for line in WORDS.read_text(encoding="utf-8").splitlines() if " = " in line) if WORDS.exists() else {}
missing = []


def translate(text):
    """The text in the language of this run. Texts without letters stay as they are."""
    if not GERMAN or not HAS_ENGLISH or not re.search(r"[^\W\d_]", re.sub(r"@[\w-]+", "", text)):
        return text
    if text not in WORDS:
        missing.append(text)
    return WORDS.get(text, text)


def with_numbers(text):
    """Replace "@label" by the number of the chapter: its position in chapters/order.txt."""
    return re.sub(r"@([\w-]+)", lambda match: str(LABELS.index(match[1]) + 1), text)


class Drawing:
    def __init__(self, w, h, title, description):
        self.w, self.h, self.body = w, h, []
        self.title, self.description = translate(title), translate(description)

    def raw(self, svg):
        """Add SVG markup as it is."""
        self.body.append(svg)

    def box(self, x, y, w, h, lines, color="white", bold=1, size=15, dashed=False, rx=7):
        """Box with text; the first `bold` lines are bold."""
        lines = [translate(line) for line in ([lines] if isinstance(lines, str) else lines)]
        fill, stroke = COLORS[color]
        dash = ' stroke-dasharray="7 5"' if dashed else ""
        self.raw(f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="{rx}" fill="{fill}" stroke="{stroke}" stroke-width="2"{dash}/>')
        lines = [with_numbers(line) for line in lines]
        line_height = size + 6
        y0 = y + h / 2 - (len(lines) - 1) * line_height / 2 + size * 0.35
        for i, line in enumerate(lines):
            font_size = size + 1 if i < bold else size
            width = line.count("") * font_size * (0.56 if i < bold else 0.51)
            if width > w + 4:
                print(f"WARNING {self.title}: '{line}' {width:.0f} > {w}", file=sys.stderr)
            self._text(x + w / 2, y0 + i * line_height, line, font_size, bold=i < bold)

    def text(self, x, y, text, *style, **named):
        self._text(x, y, translate(text), *style, **named)

    def _text(self, x, y, text, size=15, bold=False, anchor="middle", color="black", italic=False):
        style = (' font-weight="bold"' if bold else "") + (' font-style="italic"' if italic else "")
        self.raw(f'<text x="{x:g}" y="{y:g}" font-size="{size}" text-anchor="{anchor}" fill="{INKS[color]}"{style}>{escape(with_numbers(text))}</text>')

    def line(self, *points, arrow=True, color="dark", dashed=False, width=2.5, both=False):
        """Line through all points; `arrow` adds a head at the end, `both` one at the start too."""
        path = " ".join(f"{x:g},{y:g}" for x, y in points)
        marker = MARKERS[color]
        ends = (f' marker-end="url(#{marker})"' if arrow else "") + (f' marker-start="url(#{marker})"' if both else "")
        dash = ' stroke-dasharray="8 6"' if dashed else ""
        self.raw(f'<polyline points="{path}" fill="none" stroke="{INKS[color]}" stroke-width="{width}"{dash}{ends}/>')

    def cross(self, x, y):
        r, color = 11, INKS["red"]
        self.raw(f'<path d="M{x-r} {y-r} L{x+r} {y+r} M{x+r} {y-r} L{x-r} {y+r}" stroke="{color}" stroke-width="5" stroke-linecap="round"/>')

    def save(self, name):
        """Write to the images folder of the chapter whose script is running. With CHECK=1, only
        report a file that differs. A picture is drawn only for the languages the chapter exists in."""
        if not (HAS_GERMAN if GERMAN else HAS_ENGLISH):
            return
        if GERMAN and missing:
            sys.exit(f"Missing in {CHAPTER.name}/scripts/diagrams.de.txt: " + "; ".join(missing))
        path = CHAPTER / "images" / (name.replace(".svg", ".de.svg") if GERMAN else name)
        markers = "".join(f'<marker id="{i}" viewBox="0 0 10 10" refX="9" refY="5" markerWidth="7" markerHeight="7" orient="auto-start-reverse"><path d="M0 0 L10 5 L0 10 z" fill="{INKS[color]}"/></marker>'
                          for color, i in MARKERS.items())
        svg = (f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {self.w} {self.h}" role="img" aria-labelledby="t d" font-family="Helvetica, Arial, sans-serif">\n'
               f'<title id="t">{escape(self.title)}</title>\n<desc id="d">{escape(self.description)}</desc>\n<defs>{markers}</defs>\n'
               f'<rect width="{self.w}" height="{self.h}" fill="#ffffff"/>\n' + "\n".join(self.body) + "\n</svg>\n")
        if not os.environ.get("CHECK"):
            path.write_text(svg, encoding="utf-8")
        elif not path.exists() or path.read_text(encoding="utf-8") != svg:
            sys.exit(f"Out of date, run make diagrams: {path}")
