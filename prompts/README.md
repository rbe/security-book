# Prompts

Mit diesen Prompts lässt sich das Buch neu erstellen. Hier liegt von jedem Prompt nur die aktuelle Fassung. Ältere stehen in der Git-Geschichte.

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
- **Nicht der Originalwortlaut.** Die Prompts sind aus dem fertigen Buch, seinen Entscheidungen und den früheren Fassungen abgeleitet. Mit genau diesen Texten ist das Buch nicht entstanden.

## Aktuell halten

Ändert sich das Buch, ändert sich im selben Pull Request auch der passende Prompt, sodass er das Ergebnis beschreibt: die Datei des Kapitels, bei Labor, Regelmatrix und festen Begriffen `03-kapitel.md`, bei Entscheidungen `01-buchplan.md`. Eigene Prompts für einzelne Änderungen und alte Fassungen kommen nicht dazu. Interne Kennungen, Links zu Sitzungen und E-Mail-Adressen gehören nicht hinein, denn das Repository ist öffentlich.
