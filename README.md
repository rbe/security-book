# IT-Sicherheit für das eigene Netz

Ein deutschsprachiges Buch für Administratoren und technisch versierte Leser in Hochschulen, kleinen Firmen und Heimlaboren. Das Hauptbeispiel ist pf auf OpenBSD, dazu kommen Linux, Windows und macOS.

## Stand

- Alle 21 Kapitel sind geschrieben. Kapitel 19 behandelt Planung, Nachweis und Bericht, aber keine Anleitungen zum Eindringen. Seine Übung ist noch nicht im Labor durchgespielt.
- Mit `[PRÜFEN: ...]` markierte Stellen sind noch nicht bestätigt. `make offen` listet sie auf. Zurzeit gibt es keine.
- Die Beispiele für OpenBSD (pf, httpd, WireGuard, CARP und pfsync) liefen auf OpenBSD 8.0 in virtuellen Maschinen. Was dabei nicht geprüft wurde, steht jeweils unter „Zum Stand“ am Kapitelanfang.
- Proxmox VE 9.3 lief in einer virtuellen Maschine, nicht auf einem eigenen Server.
- Die Befehle für den YubiKey (Kapitel 5) sind mit den Handbüchern abgeglichen, aber nicht mit einem Gerät ausgeführt.
- Die Befehle für Windows (Kapitel 4, 13 und 16) liefen auf Windows 11 und Windows Server 2025, die für macOS auf macOS 26, jeweils auf Testmaschinen von GitHub.
- Die rechtlichen Abschnitte (Kapitel 2, 3 und 20) sind nicht juristisch geprüft.
- Vor jeder Veröffentlichung neu nachsehen: Reform von § 202a StGB (Kapitel 2) und drei Vorhaben in Kapitel 3: Digital Omnibus zur DSGVO, Omnibus IV (Verzeichnis der Verarbeitungstätigkeiten) und Streichung von § 38 BDSG. Keines war im Dezember 2026 in Kraft.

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
| `01-*.md` bis `21-*.md` | Kapitel, je mit Übung, Kontrollfragen und Quellen |
| `NN-*.svg` | Diagramme zum Kapitel NN |
| `00-buchplan.md` | Buchplan, wird nicht ins Buch übernommen |
| `prompts/` | Prompts und Anweisungen |
| `tools/` | Filter, Formatvorlagen und Generatoren |

Zwei Dateigruppen werden erzeugt und nicht von Hand geändert:

- Diagramme ab Kapitel 3: `tools/diagramme.py` ändern, dann `python3 tools/diagramme.py`
- `21-glossar.md`: `tools/glossar.txt` ändern, dann `python3 tools/glossar.py`. Das Skript prüft, ob die Begriffe zu den Kapiteln passen.
