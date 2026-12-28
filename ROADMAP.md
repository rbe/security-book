# Roadmap: Ideen für das Buch

Hier sammeln sich Themen, die noch nicht im Buch stehen. Die Datei wird nicht ins Buch übernommen. Was beschlossen und geplant ist, steht im [Buchplan](prompts/buchplan.md).

## So funktioniert die Liste

- Eine neue Idee braucht nur eine Zeile unter [Eingang](#eingang).
- Wird sie ausgearbeitet, bekommt sie einen Abschnitt mit denselben Punkten wie die Themen unten: was das Buch schon sagt, Kern, Platz im Buch, Übung und Nachweis, Offen, Quellen. Weitere Überschriften stehen eine Ebene tiefer unter „Kern“.
- Kapitel stehen mit ihrem Namen da (`@wlan`), nicht mit einer Nummer.
- Preise, Anbieter und Menüs veralten. Jeder Abschnitt nennt deshalb das Datum, an dem nachgesehen wurde. Vor dem Schreiben eines Kapitels die Quellen neu öffnen.
- Ist eine Idee im Buch, ändert sich ihr Stand auf „im Buch“, und der Abschnitt entfällt. Der alte Text bleibt in der Git-Geschichte.

Stand: **Idee** (eine Zeile), **ausgearbeitet** (Fakten geprüft, Platz vorgeschlagen), **geplant** (steht im Buchplan), **im Buch**.

## Übersicht

| Nr. | Thema | Stand | Vorschlag für den Platz |
|---|---|---|---|
| 1 | DNSSEC | im Buch | `@pf-einrichten`, `@arbeitsplaetze` und `@reagieren` |
| 2 | Filter gegen Werbung und Tracking | im Buch | `@dein-telefon`, `@andere-wissen`, `@wlan` und `@pf-einrichten` |
| 3 | E-Mail: Anbieter und Transport | im Buch | `@andere-wissen`, `@buero-cloud` und `@arbeitsplaetze` |
| 4 | Alternativen aus der EU | im Buch | `@buero-cloud` und `@andere-wissen` |
| 5 | Web Application Firewall | im Buch | Kapitel `@webproxy` |
| 6 | Welcher Dienst darf welchen rufen? | im Buch | `@schluessel-und-zertifikate` und Kapitel `@kubernetes` |
| 7 | Der Webproxy als Türsteher | im Buch | Kapitel `@webproxy` |
| 8 | Zonen: Wer darf die Verbindung beginnen? | im Buch | `@firewalls-planen`, Verweise in `@ueberwachen` und `@hochschulnetz` |
| 9 | Physische Sicherheit | im Buch | Kapitel `@besuch-und-dienstleister`, dazu `@hochschulnetz` |
| 10 | Dienstleister und Fernwartung | im Buch | Kapitel `@besuch-und-dienstleister`, dazu `@vpn` |
| 11 | Container und Virtualisierung | im Buch | Kapitel `@dienste-einsperren` |
| 12 | nftables neben pf | im Buch | Kästen in `@pf-einrichten`, `@pf-betreiben`, `@vpn`, `@hochschulnetz` und `@reagieren` |
| 13 | Das System unter der Firewall | im Buch | Kapitel `@dienste-einsperren`, dazu `@pf-einrichten` |
| 14 | Online verkaufen, ohne dass der Shop die Kunden kennt | im Buch | Kapitel `@online-shop`, Kasten in `@buero-cloud` |
| 15 | Fremde Eingaben: prüfen, umwandeln, bereinigen | im Buch | Teil III: Kapitel `@fremde-eingaben` |
| 16 | Netzzonen planen | im Buch | `@firewalls-planen` und `@wlan` |

Alle Themen kommen ins Buch, das ist seit dem 28. Dezember 2026 entschieden, auch die zehn aus dem Eingang.

**Reihenfolge:** Es fehlt noch der Eingang.

## Eingang

Aus dem Vergleich mit den Katalogen des BSI vom 27. Dezember 2026. Die ersten fünf fehlen im Buch oder sind dort dünn:

- **Änderungen und Tests jenseits der Firewall.** Der Ablauf aus `@pf-betreiben` für alle Server: Testumgebung, Freigabe, Rückweg, Eintrag ins Protokoll. Platz: `@systeme-haerten`.
- **Menschen kommen, wechseln, gehen.** Eine Prüfliste für den ersten Tag, den Wechsel der Aufgabe und den letzten Tag. Das Ausscheiden steht verteilt in `@wlan`, `@arbeitsplaetze`, `@buero-cloud` und `@schluessel-und-zertifikate`, der Anfang fehlt. Platz: `@arbeitsplaetze`.
- **Switches und andere Netzgeräte.** Verwaltung, Updates, ungenutzte Anschlüsse, DHCP Snooping und Dynamic ARP Inspection, die in `@haeufige-angriffe` nur genannt werden. Platz: `@hochschulnetz`.
- **Arbeiten zu Hause und auf Reisen, fremde USB-Sticks.** Mithören, Mitlesen, Papier unterwegs, Grenzkontrollen, der gefundene Stick. Platz: `@arbeitsplaetze`.
- **Telefonieren über das Internet (VoIP).** Eigenes Netz für Telefone, Zugangsdaten der Anlage, teure Anrufe auf fremde Rechnung. Platz: `@wlan` oder `@hochschulnetz`.

Diese fünf wurden am 24. Dezember 2026 zuerst weggelassen. Seit dem 28. Dezember kommen auch sie ins Buch, jeweils kurz:

- **Sicher programmieren,** nur ein kurzes Kapitel für eigene Skripte: Geheimnisse, fremde Bausteine, Updates. Der Umgang mit fremden Eingaben steht schon in `@fremde-eingaben`.
- **Rollen und eine Leitlinie auf einer Seite:** Wer ist für Sicherheit zuständig, und was hat die Leitung beschlossen? Ohne Zertifizierung.
- **Gemietete Server in der Cloud:** Firewallregeln und Rechte beim Anbieter. `@buero-cloud` behandelt nur fertige Dienste.
- **Köder (honeypots):** ein Konto oder eine Adresse, die niemand benutzt. Jeder Zugriff ist ein Alarm.
- **Industrie- und Gebäudetechnik (OT),** eine Seite: warum sie anders ist und in eine eigene Zone gehört.
