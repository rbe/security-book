"""Small helpers that draw the book's diagrams in one style. Used by chapters/*/scripts/diagrams.py."""
import sys
from xml.sax.saxutils import escape

COLORS = dict(blue=("#e0ecf8", "#1d4e89"), green=("#e3f1e5", "#2f6b3a"),
              yellow=("#fdf0d5", "#8a5a00"), red=("#f9e1de", "#9b2c1f"),
              gray=("#f1f5f9", "#64748b"), white=("#ffffff", "#1d4e89"))


class Drawing:
    def __init__(self, w, h, title, description):
        self.w, self.h, self.title, self.description, self.body = w, h, title, description, []

    def raw(self, svg):
        """Add SVG markup as it is."""
        self.body.append(svg)

    def box(self, x, y, w, h, lines, color="white", bold=1, size=15, dashed=False, top=False):
        """Box with text; the first `bold` lines are bold."""
        fill, stroke = COLORS[color]
        dash = ' stroke-dasharray="7 5"' if dashed else ""
        self.raw(f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="7" fill="{fill}" stroke="{stroke}" stroke-width="2"{dash}/>')
        lines = [lines] if isinstance(lines, str) else lines
        line_height = size + 6
        y0 = y + 26 if top else y + h / 2 - (len(lines) - 1) * line_height / 2 + size * 0.35
        for i, line in enumerate(lines):
            font_size = size + 1 if i < bold else size
            width = line.count("") * font_size * (0.56 if i < bold else 0.51)
            if width > w + 4:
                print(f"WARNING {self.title}: '{line}' {width:.0f} > {w}", file=sys.stderr)
            self.text(x + w / 2, y0 + i * line_height, line, font_size, bold=i < bold)

    def text(self, x, y, text, size=15, bold=False, anchor="middle", color="#0f172a", italic=False):
        style = (' font-weight="bold"' if bold else "") + (' font-style="italic"' if italic else "")
        self.raw(f'<text x="{x:g}" y="{y:g}" font-size="{size}" text-anchor="{anchor}" fill="{color}"{style}>{escape(text)}</text>')

    def line(self, *points, arrow=True, color="#334155", dashed=False, width=2.5, both=False):
        """Line through all points; `arrow` adds a head at the end, `both` one at the start too."""
        path = " ".join(f"{x:g},{y:g}" for x, y in points)
        marker = {"#334155": "p", "#9b2c1f": "r", "#2f6b3a": "g"}[color]
        ends = (f' marker-end="url(#{marker})"' if arrow else "") + (f' marker-start="url(#{marker})"' if both else "")
        dash = ' stroke-dasharray="8 6"' if dashed else ""
        self.raw(f'<polyline points="{path}" fill="none" stroke="{color}" stroke-width="{width}"{dash}{ends}/>')

    def cross(self, x, y, r=11):
        self.raw(f'<path d="M{x-r} {y-r} L{x+r} {y+r} M{x+r} {y-r} L{x-r} {y+r}" stroke="#9b2c1f" stroke-width="5" stroke-linecap="round"/>')

    def save(self, path):
        markers = "".join(f'<marker id="{i}" viewBox="0 0 10 10" refX="9" refY="5" markerWidth="7" markerHeight="7" orient="auto-start-reverse"><path d="M0 0 L10 5 L0 10 z" fill="{f}"/></marker>'
                          for i, f in (("p", "#334155"), ("r", "#9b2c1f"), ("g", "#2f6b3a")))
        with open(path, "w", encoding="utf-8") as fh:
            fh.write(f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {self.w} {self.h}" role="img" aria-labelledby="t d" font-family="Helvetica, Arial, sans-serif">\n'
                     f'<title id="t">{escape(self.title)}</title>\n<desc id="d">{escape(self.description)}</desc>\n<defs>{markers}</defs>\n'
                     f'<rect width="{self.w}" height="{self.h}" fill="#ffffff"/>\n' + "\n".join(self.body) + "\n</svg>\n")
