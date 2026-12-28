# Prompts

Mit diesen Prompts lässt sich das Buch neu erstellen. Es gibt zwei Arten, dazu den Buchplan:

| Datei | Inhalt |
|---|---|
| [`buch.md`](buch.md) | Der Prompt für das ganze Buch: Teil A mit Entscheidungen, Regeln, Labor und festen Begriffen, danach die Schritte 1 bis 6 vom Buchplan bis zum Lektorat |
| [`kapitel/NAME.md`](kapitel/) | Je ein Prompt für jedes Kapitel außer dem Glossar: Lernziel, Gliederung mit Inhalt, Abbildungen, Übung, Begriffe und Quellen |
| [`buchplan.md`](buchplan.md) | Der Buchplan, das Ergebnis von Schritt 1. Beim Nachbauen schreibt Schritt 1 ihn neu |

Hier liegt von jedem Prompt nur die aktuelle Fassung. Ältere stehen in der Git-Geschichte.

## Das Buch nachbauen

Arbeite die sechs Schritte in `buch.md` der Reihe nach ab, am besten mit einem Modell, das Dateien schreiben und Befehle ausführen kann, etwa Claude Code. Der ganze Ordner `prompts/` muss dabei im Repository liegen. Zwei Aufrufe als Beispiel:

```text
Read Part A and step 1 of prompts/buch.md and do step 1.
```

```text
Read Part A and step 3 of prompts/buch.md, then prompts/kapitel/firewalls-planen.md,
and write chapter `firewalls-planen`.
```

## Was du erwarten kannst

- **Dasselbe Buch, nicht derselbe Wortlaut.** Aufbau, Themen, Beispiele, Labor, Diagramme und Quellen sind festgelegt. Die Sätze schreibt das Modell jedes Mal neu.
- **Die Prompts beschreiben den Stand vom Dezember 2026.** Versionen, Gesetze und Links ändern sich. Schritt 5 nennt, was zuerst nachzusehen ist.
- **Zum Prüfen der Befehle** braucht es OpenBSD, Proxmox VE, Windows und macOS. Was beim Schreiben nicht lief, prüft Schritt 5.
- **Kapitel `angriffe-simulieren` bleibt ohne Anleitungen zum Eindringen.** Ein Sicherheitsfilter hat solche Teile beim ersten Mal gestoppt. Der Prompt ist darauf eingestellt.
- **Der Nachbau ist nicht erprobt.** Die Prompts sind aus dem fertigen Buch, seinen Entscheidungen und früheren Fassungen abgeleitet und mit dem Buch verglichen. Das Buch wurde damit noch nicht neu erzeugt.

## Aktuell halten

Ändert sich das Buch, ändert sich im selben Pull Request auch der passende Prompt, sodass er das Ergebnis beschreibt: was ein Kapitel betrifft, in dessen Datei, alles andere in `buch.md`. Jede Angabe steht nur an einer Stelle. `make check` meldet, wenn Lernziel, Voraussetzungen, Gliederung, Quellen oder Tests in einer Kapiteldatei nicht mehr zum Kapitel passen. Eigene Prompts für einzelne Änderungen und alte Fassungen kommen nicht dazu. Interne Kennungen, Links zu Sitzungen und E-Mail-Adressen gehören nicht hinein, denn das Repository ist öffentlich.
