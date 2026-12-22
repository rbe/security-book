# IT-Sicherheit für das eigene Netz

Ein deutschsprachiges Buch für Administratoren und technisch versierte Leser in Hochschulen, kleinen Firmen und Heimlaboren. Das Hauptbeispiel ist pf auf OpenBSD, dazu kommen Linux, Windows und macOS.

## Stand

- 19 von 20 Kapiteln sind geschrieben. **Kapitel 18 ist ein Platzhalter.**
- Mit `[PRÜFEN: ...]` markierte Stellen sind noch nicht bestätigt. `make offen` listet sie auf.
- Befehle für OpenBSD pf, Proxmox, WireGuard, Windows und macOS wurden noch nicht ausgeführt.
- Die rechtlichen Abschnitte (Kapitel 2 und 19) sind nicht juristisch geprüft.

## Bauen

Nötig sind `make`, `pandoc`, `rsvg-convert`, XeLaTeX (mit KOMA-Script) und die DejaVu-Schriften.

```console
$ make            # HTML, Word, LibreOffice und PDF nach build/
$ make pdf        # nur ein Format
$ make check      # Bilder prüfen
$ make offen      # offene Prüfstellen anzeigen
$ make help       # alle Ziele
```

`make release` bricht ab, solange noch Prüfstellen offen sind.

## Aufbau

| Pfad | Inhalt |
|---|---|
| `01-*.md` bis `20-*.md` | Kapitel, je mit Übung, Kontrollfragen und Quellen |
| `NN-*.svg` | Diagramme zum Kapitel NN |
| `00-buchplan.md` | Buchplan, wird nicht ins Buch übernommen |
| `prompts/` | Prompts und Anweisungen |
| `tools/` | Filter, Formatvorlagen und Generatoren |

Zwei Dateigruppen werden erzeugt und nicht von Hand geändert:

- Diagramme ab Kapitel 3: `tools/diagramme.py` ändern, dann `python3 tools/diagramme.py`
- `20-glossar.md`: `tools/glossar.txt` ändern, dann `python3 tools/glossar.py`. Das Skript prüft, ob die Begriffe zu den Kapiteln passen.
