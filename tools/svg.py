"""Kleine Hilfen zum Zeichnen der Buchdiagramme im einheitlichen Stil."""
import sys
from xml.sax.saxutils import escape

C = dict(blau=("#e0ecf8", "#1d4e89"), gruen=("#e3f1e5", "#2f6b3a"),
         gelb=("#fdf0d5", "#8a5a00"), rot=("#f9e1de", "#9b2c1f"),
         grau=("#f1f5f9", "#64748b"), weiss=("#ffffff", "#1d4e89"))


class Bild:
    def __init__(self, w, h, titel, beschreibung):
        self.w, self.h, self.t, self.d, self.b = w, h, titel, beschreibung, []

    def box(self, x, y, w, h, zeilen, farbe="weiss", fett=1, gr=15, gestrichelt=False, oben=False):
        """Kasten mit Text; die ersten `fett` Zeilen sind fett."""
        f, s = C[farbe]
        d = ' stroke-dasharray="7 5"' if gestrichelt else ""
        self.b.append(f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="7" fill="{f}" stroke="{s}" stroke-width="2"{d}/>')
        zeilen = [zeilen] if isinstance(zeilen, str) else zeilen
        lh = gr + 6
        y0 = y + 26 if oben else y + h / 2 - (len(zeilen) - 1) * lh / 2 + gr * 0.35
        for i, z in enumerate(zeilen):
            fs = gr + 1 if i < fett else gr
            b = z.count("") * fs * (0.56 if i < fett else 0.51)
            if b > w + 4:
                print(f"WARNUNG {self.t}: '{z}' {b:.0f} > {w}", file=sys.stderr)
            self.text(x + w / 2, y0 + i * lh, z, fs, fett=i < fett)

    def text(self, x, y, t, gr=15, fett=False, anker="middle", farbe="#0f172a", kursiv=False):
        a = (' font-weight="bold"' if fett else "") + (' font-style="italic"' if kursiv else "")
        self.b.append(f'<text x="{x:g}" y="{y:g}" font-size="{gr}" text-anchor="{anker}" fill="{farbe}"{a}>{escape(t)}</text>')

    def linie(self, *p, pfeil=True, farbe="#334155", gestrichelt=False, breite=2.5, beide=False):
        pts = " ".join(f"{x:g},{y:g}" for x, y in p)
        m = {"#334155": "p", "#9b2c1f": "r", "#2f6b3a": "g"}[farbe]
        e = (f' marker-end="url(#{m})"' if pfeil else "") + (f' marker-start="url(#{m})"' if beide else "")
        d = ' stroke-dasharray="8 6"' if gestrichelt else ""
        self.b.append(f'<polyline points="{pts}" fill="none" stroke="{farbe}" stroke-width="{breite}"{d}{e}/>')

    def kreuz(self, x, y, r=11):
        self.b.append(f'<path d="M{x-r} {y-r} L{x+r} {y+r} M{x+r} {y-r} L{x-r} {y+r}" stroke="#9b2c1f" stroke-width="5" stroke-linecap="round"/>')

    def speichern(self, datei):
        mk = "".join(f'<marker id="{i}" viewBox="0 0 10 10" refX="9" refY="5" markerWidth="7" markerHeight="7" orient="auto-start-reverse"><path d="M0 0 L10 5 L0 10 z" fill="{f}"/></marker>'
                     for i, f in (("p", "#334155"), ("r", "#9b2c1f"), ("g", "#2f6b3a")))
        with open(datei, "w", encoding="utf-8") as fh:
            fh.write(f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {self.w} {self.h}" role="img" aria-labelledby="t d" font-family="Helvetica, Arial, sans-serif">\n'
                     f'<title id="t">{escape(self.t)}</title>\n<desc id="d">{escape(self.d)}</desc>\n<defs>{mk}</defs>\n'
                     f'<rect width="{self.w}" height="{self.h}" fill="#ffffff"/>\n' + "\n".join(self.b) + "\n</svg>\n")
