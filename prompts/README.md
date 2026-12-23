# Prompts

Mit diesen Prompts lässt sich das Buch neu erstellen. Dafür brauchst du nur den Ordner `nachbau/`. Die übrigen Dateien zeigen, wie das Buch wirklich entstanden ist.

## Das Buch nachbauen

Arbeite die Dateien in dieser Reihenfolge ab, am besten mit einem Modell, das Dateien schreiben und Befehle ausführen kann, etwa Claude Code. Der ganze Ordner `prompts/` muss dabei im Repository liegen, weil die Prompts aufeinander verweisen.

| Schritt | Datei | Ergebnis |
|---|---|---|
| 1 | [`nachbau/01-buchplan.md`](nachbau/01-buchplan.md) | `00-buchplan.md` mit 21 Kapiteln und allen Entscheidungen |
| 2 | [`nachbau/02-repository.md`](nachbau/02-repository.md) | Ordner, Makefile, Filter, Werkzeuge für Diagramme und Glossar |
| 3 | [`nachbau/03-kapitel.md`](nachbau/03-kapitel.md) mit je einer Datei aus [`nachbau/kapitel/`](nachbau/kapitel/) | Kapitel 1 bis 20 mit Diagrammen, eines nach dem anderen |
| 4 | [`nachbau/04-glossar.md`](nachbau/04-glossar.md) | Kapitel 21 |
| 5 | [`nachbau/05-pruefen.md`](nachbau/05-pruefen.md) | Geprüfte Befehle und Quellen, keine offenen Markierungen |
| 6 | [`nachbau/06-lektorat.md`](nachbau/06-lektorat.md) | Durchgelesenes Buch und eine Liste größerer Änderungen |
| 7 | `aenderungen/`, sobald vorhanden | Größere Änderungen nach dem Lektorat, je Änderung ein Prompt |

Ein Aufruf für Schritt 3 sieht so aus:

```text
Read prompts/nachbau/03-kapitel.md and prompts/nachbau/kapitel/08-firewalls-planen.md
and write chapter 8.
```

## Was du erwarten kannst

- **Dasselbe Buch, nicht derselbe Wortlaut.** Aufbau, Themen, Beispiele, Labor, Diagramme und Quellen sind festgelegt. Die Sätze schreibt das Modell jedes Mal neu.
- **Die Prompts beschreiben den Stand vom 23. Dezember 2026.** Versionen, Gesetze und Links ändern sich. Schritt 5 nennt, was zuerst nachzusehen ist.
- **Befehle sind erst nach Schritt 5 geprüft.** Dafür braucht es OpenBSD, Proxmox VE, Windows und macOS.
- **Kapitel 19 bleibt ohne Anleitungen zum Eindringen.** Ein Sicherheitsfilter hat solche Teile beim ersten Mal gestoppt. Der Prompt ist darauf eingestellt.
- **Der Nachbau ist nicht erprobt.** Die Prompts wurden mit dem fertigen Buch verglichen, aber das Buch wurde damit noch nicht neu erzeugt.

## Woher die Texte stammen

Jede Datei in `nachbau/` nennt ihre Herkunft in der ersten Zeile.

| Datei | Herkunft |
|---|---|
| [`anweisungen.md`](anweisungen.md) | Wortlaut der Eingaben in ihrer Reihenfolge, Zusammengefasstes ist gekennzeichnet |
| `buchplan-prompt-v1.md` bis `buchplan-prompt-v4.md` | Original. Aus Fassung 4 entstand der erste Buchplan |
| `nachbau/01-buchplan.md` | Neu: Fassung 4 mit allen späteren Entscheidungen |
| `nachbau/02-repository.md` | Rekonstruiert aus dem fertigen Repository |
| `nachbau/03-kapitel.md`, `nachbau/kapitel/` | Neu, aus den fertigen Kapiteln abgeleitet. Der Abschnitt „Subagents“ ist Original |
| `nachbau/kapitel/19-angriffe-simulieren.md` | Rekonstruiert, der ausführliche Auftrag ist nicht erhalten |
| `nachbau/04-glossar.md` | Neu |
| `nachbau/05-pruefen.md`, `nachbau/06-lektorat.md` | Rekonstruiert, die ausführlichen Aufträge sind nicht erhalten |

## Aktuell halten

Ändert sich das Buch, ändert sich im selben Pull Request auch der passende Prompt: die Datei des Kapitels, bei neuen Regeln `03-kapitel.md`. Neue Eingaben kommen im Wortlaut ans Ende von `anweisungen.md`. Größere Änderungen bekommen eine eigene Datei `aenderungen/NN-name.md`. Interne Kennungen, Links zu Sitzungen und E-Mail-Adressen gehören nicht hinein, denn das Repository ist öffentlich.
