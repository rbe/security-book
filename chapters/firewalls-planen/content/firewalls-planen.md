# Firewalls verstehen und planen

**Lernziel:** Nach diesem Kapitel kannst du für ein Netz mit drei Zonen eine Regelmatrix erstellen und jede Regel begründen.

**Voraussetzungen:** Kapitel @risiken, @netzwerk-und-kommandozeile, @nmap und @netzverkehr-analysieren. Lege deine Risikoliste aus Kapitel @risiken bereit. Einen Rechner brauchst du diesmal kaum.

> **Zum Stand:** Die Nachweistabelle wurde in einem Nachbau des Labornetzes mit gleichwertigen Filterregeln unter Linux geprüft.

## Hundertvierzig Regeln und keine Ahnung

Als der Dienstleister des Planungsbüros in Rente geht, bekommt Jonas die Zugangsdaten der alten Firewall. Sie enthält 140 Regeln. Eine heißt „temp“, eine „test2“, eine „Hr. Krause Drucker NEU“. Herr Krause hat das Büro vor sechs Jahren verlassen. Regel 87 erlaubt alles von einer Adresse im Internet, die heute jemand anderem gehört.

Jonas traut sich nicht, etwas zu löschen, denn irgendetwas könnte davon abhängen. So bleibt alles, wie es ist, und morgen kommt Regel 141 dazu.

Die Firewall tut genau, was in den Regeln steht. Es fehlt der *Plan*, an dem man die Regeln messen könnte. Um diesen Plan geht es hier. Die Übersetzung in Befehle folgt in Kapitel @pf-einrichten.

## Was eine Firewall tut

Eine Firewall steht zwischen Netzen und entscheidet für jedes Paket: durchlassen oder nicht. Drei Techniken sind dafür üblich.

**Paketfilter** (packet filter). Er liest die äußeren Umschläge aus Kapitel @netzwerk-und-kommandozeile: Von welcher Adresse, zu welcher Adresse, welches Protokoll, welcher Port? Er ist schnell und berechenbar. Den Inhalt kennt er nicht.

**Zustandsverfolgung** (stateful inspection). Der Paketfilter merkt sich, welche Verbindungen erlaubt aufgebaut wurden. Antworten auf eine erlaubte Anfrage dürfen ohne eigene Regel zurück. Alle heutigen Paketfilter arbeiten so, auch pf [2].

**Application-Layer-Firewall** (auch Layer-7-Firewall, siehe Abschnitt @wie-rechner-miteinander-sprechen). Sie versteht einzelne Anwendungsprotokolle und kann entscheiden: Diese Webadresse ja, jene nein. Dafür muss sie den Inhalt sehen. Bei verschlüsseltem Verkehr geht das nur, wenn sie ihn unterwegs entschlüsselt, und das ist ein tiefer Eingriff mit eigenen Risiken.

![Zustandstabelle: Die Anfrage erzeugt einen Eintrag, die Antwort passt dazu, eine fremde Anfrage nicht](../images/zustandstabelle.svg)

*Abbildung: Nur die erste Anfrage braucht eine Regel. Die Antwort passt zum gemerkten Zustand.*

Aus der Zustandsverfolgung folgt eine wichtige Vereinfachung für die Planung: **Du planst nur, wer eine Verbindung *beginnen* darf.** Um Antworten kümmert sich die Firewall.

### Was eine Firewall nicht kann

Erinnere dich an den Vorfall aus Kapitel @risiken. Die Firewall hatte alles richtig gemacht. Sie schützt grundsätzlich nicht vor:

- dem, was durch eine **erlaubte** Verbindung kommt, etwa einem Mailanhang,
- Verkehr, der gar nicht **durch sie hindurchgeht**, etwa zwischen zwei Rechnern im selben Netz,
- **gestohlenen Zugangsdaten**, denn eine Anmeldung mit richtigem Passwort sieht aus wie jede andere,
- Fehlern in der **Anwendung** hinter dem geöffneten Port.

Sie verkleinert die Angriffsfläche.

## Vier Grundsätze

### Grundsatz 1: Verboten ist, was nicht erlaubt ist

Es gibt zwei Arten, Regeln zu schreiben. Man kann alles erlauben und Gefährliches sperren. Dann muss man alles Gefährliche kennen, heute und in Zukunft. Oder man sperrt alles und erlaubt das Nötige. Dieser zweite Weg heißt **Default Deny** und ist der einzig sinnvolle.

Er hat einen angenehmen Nebeneffekt: Vergisst du eine nötige Regel, beschwert sich jemand. Vergisst du beim anderen Weg eine Sperre, beschwert sich niemand. Du erfährst es erst nach dem Einbruch.

### Grundsatz 2: Trennen, was nicht zusammengehört

Eine **Zone** (zone) ist ein Netzbereich, dessen Geräte ähnlich vertrauenswürdig sind und ähnlich behandelt werden. Die Aufteilung eines Netzes in Zonen heißt **Netzsegmentierung** (network segmentation). Gelingt ein Einbruch, endet er im besten Fall an der Grenze der Zone.

Die bekannteste Zone ist die **DMZ** (demilitarized zone). Darin stehen Dienste, die von außen erreichbar sein müssen. Man geht davon aus, dass eines Tages einer davon übernommen wird. Deshalb darf die DMZ selbst fast nichts, vor allem keine Verbindungen ins interne Netz beginnen.

![Drei Zonen mit erlaubten und gesperrten Verbindungsrichtungen](../images/zonen.svg)

*Abbildung: Pfeile zeigen, wer eine Verbindung beginnen darf. Von der DMZ geht kein Pfeil aus.*

### Grundsatz 3: Auch der Weg nach draußen ist ein Weg

Viele kleine Netze sperren alles von außen und erlauben alles von innen. Schadsoftware nutzt genau das: Sie baut die Verbindung von innen auf. Den ausgehenden Verkehr vollständig zu regeln, ist mühsam. Schon wenige Schritte helfen aber viel:

- Server dürfen nur zu den Zielen, die sie brauchen, etwa zu ihren Updatequellen.
- DNS-Anfragen gehen nur über den eigenen Namensserver.
- E-Mail verschickt nur der Mailserver, nicht jeder Arbeitsplatz.
- Drucker, Kameras und Steuerungen brauchen meist überhaupt kein Internet.

### Grundsatz 4: Jede Regel hat einen Grund und einen Namen

Eine Regel ohne Begründung kann niemand mehr löschen. Notiere zu jeder: *Wozu? Wer hat sie verlangt? Wer ist zuständig? Bis wann?* Befristete Regeln bekommen ein Ablaufdatum, keinen Namen mit „temp“.

## Zwei verbreitete Irrtümer

**„Wir haben NAT, also sind wir geschützt.“** Bei der Adressübersetzung (network address translation), kurz **NAT**, treten alle internen Rechner nach außen unter einer gemeinsamen Adresse auf. Als Nebenwirkung kommen unaufgeforderte Verbindungen von außen meist nicht an, weil der Router nicht weiß, für wen sie bestimmt sind. Das ist aber eine Folge knapper Adressen und kein Schutzkonzept. Es regelt nicht, wer nach außen darf, es unterscheidet keine Zonen, und eine **Portweiterleitung** (port forwarding) durchbricht es gezielt. Bei IPv6 gibt es in der Regel kein NAT. Wer sich darauf verlassen hat, steht dort plötzlich offen da.

**„IPv6 benutzen wir nicht.“** Deine Geräte benutzen es wahrscheinlich doch, denn heutige Betriebssysteme schalten es von selbst ein. Plane IPv6 entweder richtig mit, also mit denselben Regeln wie für IPv4, oder sperre es ausdrücklich. Ignorieren ist die einzige falsche Antwort.

## Vom Bedarf zur Regelmatrix

Jetzt wird geplant, und zwar in fünf Schritten.

### Schritt 1: Zonen festlegen

Ordne jedes Gerät aus deinem Bestandsverzeichnis genau einer Zone zu. Wichtig ist die Frage: *Was passiert, wenn dieses Gerät übernommen wird?* Geräte mit derselben Antwort gehören zusammen.

Für ein kleines Büro reichen oft fünf Zonen:

| Zone | Enthält | Vertrauen |
|---|---|---|
| LAN | Verwaltete Arbeitsplätze | hoch |
| Server | Dateifreigabe, interne Dienste | hoch, aber besonders schützenswert |
| DMZ | Von außen erreichbare Dienste | gering |
| Gäste | Besucher, private Telefone | keines |
| Geräte | Drucker, Kameras, Haustechnik | gering, da selten aktualisiert |

Mehr Zonen bedeuten mehr Schutz und mehr Arbeit. Beginne mit wenigen. Eine Zone zu teilen, ist später leichter, als acht halb gepflegte zusammenzuführen.

Vergiss die Firewall selbst nicht. Sie ist ebenfalls ein Ziel und bekommt eine eigene Spalte. Ihre Verwaltung darf nur aus einer Zone erreichbar sein.

### Schritt 2: Bedarf sammeln

Frage nach Tätigkeiten, nicht nach Ports. „Womit arbeitest du, und was müsste morgen früh gehen?“ bringt mehr als „Welche Ports brauchst du?“. Den Port findest du selbst heraus, notfalls mit einem Mitschnitt.

### Schritt 3: Matrix ausfüllen

In einer **Regelmatrix** (rule matrix) stehen die Zonen als Zeilen und als Spalten. Die Zeile beginnt die Verbindung, die Spalte ist das Ziel. In jedes Feld kommt, was erlaubt ist. Ein Strich heißt: nichts.

Für unser Labor ergibt sich:

| von ↓ / nach → | Firewall | LAN | Gastnetz | DMZ |
|---|---|---|---|---|
| **LAN** | SSH (1), Ping (2) | entfällt | – | SSH (3), Anwendung 3000 (4) |
| **Gastnetz** | Ping (2) | – | entfällt | Anwendung 3000 (5) |
| **DMZ** | Ping (2) | – | – | entfällt |

„Entfällt“ steht in der Diagonale, weil Verkehr innerhalb einer Zone gar nicht über die Firewall läuft. Diese Lücke schließen die Firewalls auf den Rechnern selbst, die du aus Kapitel @host-firewalls kennst.

Schau dir die vielen Striche an. In einer guten Matrix überwiegen sie. Ein Feld mit „alles“ ist ein Zeichen, dass Schritt 2 übersprungen wurde.

### Schritt 4: Jede Regel begründen

| Nr. | Regel | Wozu? | Zuständig | Risiko aus Kapitel @risiken | Prüfung |
|---|---|---|---|---|---|
| 1 | LAN zur Firewall, TCP 22 | Verwaltung | Jonas | – | jährlich |
| 2 | Alle zur Firewall, Ping | Fehlersuche | Jonas | – | jährlich |
| 3 | LAN zu `web`, TCP 22 | Verwaltung | Jonas | – | jährlich |
| 4 | LAN zu `web`, TCP 3000 | Interne Nutzung | Jonas | – | jährlich |
| 5 | Gäste zu `web`, TCP 3000 | Kunden sehen Entwürfe | Chefin | Nr. 5 | halbjährlich |

Regel 5 verdient einen zweiten Blick. Wäre es besser, Gäste kämen gar nicht an die Anwendung? Die Matrix beantwortet das nicht. Sie sorgt aber dafür, dass jemand die Frage stellt und eine Zuständige sie entscheidet.

### Schritt 5: Nachweis planen

Jedes Feld der Matrix ist eine Behauptung, und du weißt schon, wie man sie prüft. Schreibe zu jedem Feld auf, was nmap melden *muss*, bevor die Firewall eingerichtet ist:

| Von | Nach | Port | Erwarteter Zustand |
|---|---|---|---|
| `admin` | `fw` `10.10.10.1` | 22 | open |
| `admin` | `web` | 22, 3000 | open |
| `admin` | `gast` | 22 | filtered |
| `gast` | `web` | 3000 | open |
| `gast` | `web` | 22 | filtered |
| `gast` | `admin` | 22 | filtered |
| `gast` | `fw` `10.10.20.1` | 22 | filtered |
| `web` | `admin` | 22 | filtered |
| `web` | `gast` | 22 | filtered |
| `web` | `fw` `10.10.30.1` | 22 | filtered |

Diese Tabelle ist der wertvollste Teil des Plans. Wer sie *vorher* schreibt, prüft später gegen die Absicht. Wer erst scannt und dann überlegt, findet zu jedem Ergebnis eine Erklärung.

## Verwerfen oder ablehnen?

Wird ein Paket gesperrt, gibt es zwei Möglichkeiten:

| | Verwerfen (drop) | Ablehnen (return) |
|---|---|---|
| Absender erfährt | nichts, wartet bis zum Zeitablauf (timeout) | sofort, dass es nicht geht |
| nmap meldet bei TCP | `filtered` | `closed` |
| Fehlersuche | mühsam, alles hängt | einfach |
| Nach außen | erschwert Scans, verlangsamt sie | gibt Auskunft |

Ein verbreiteter Kompromiss: nach außen verwerfen, nach innen ablehnen. Eigene Leute sollen schnell merken, dass etwas gesperrt ist, statt eine Minute auf eine Sanduhr zu schauen. Ein Sicherheitsgewinn ist das Verwerfen kaum, denn auch Schweigen verrät, dass dort etwas filtert.

Im Labor verwerfen wir. So unterscheidet sich „die Firewall sperrt“ in nmap eindeutig von „niemand lauscht“.

## Wohin mit der Firewall?

**Eine Firewall mit mehreren Anschlüssen** ist für kleine Netze der übliche Aufbau. Jede Zone hängt an einer eigenen Schnittstelle. So ist auch unser Labor gebaut. Vorteil: ein Regelwerk, ein Gerät. Nachteil: Fällt es aus, steht alles, und ein Fehler darin betrifft alle Zonen.

**Zwei Firewalls hintereinander** trennen Internet, DMZ und internes Netz. Ein Einbruch in die äußere öffnet nicht gleich das Innere. Das IT-Grundschutz-Kompendium des BSI geht noch weiter. Es sieht für den Internetanschluss einen Aufbau aus Paketfilter, Anwendungsprüfung und Paketfilter vor, kurz P-A-P. Das ist dort eine Standard-Anforderung und nicht erst für erhöhten Schutzbedarf gedacht [1]. Für ein Büro mit zwölf Personen ist der Aufwand trotzdem groß. Weichst du davon ab, halte die Gründe fest.

**Zwei gleiche Firewalls nebeneinander** erhöhen nicht die Sicherheit, aber die Verfügbarkeit. Fällt eine aus, übernimmt die andere. Mehr dazu in den Kapiteln @pf-betreiben und @hochschulnetz.

## Der Plan auf einer Seite

Ein vollständiger Firewallplan für ein kleines Netz enthält:

- eine **Zeichnung** mit Zonen, Adressen und Schnittstellen,
- die **Matrix** mit nummerierten Regeln,
- die **Begründungen** mit Zuständigen und Prüfdatum,
- die **Nachweistabelle** mit erwarteten Zuständen,
- einen Satz zu **IPv6**,
- wer Änderungen **verlangen**, wer sie **genehmigen** und wer sie **durchführen** darf, möglichst nicht immer dieselbe Person.

Bewahre den Plan zusammen mit den Regeln auf und ändere immer beides. Eine Änderung beginnt in der Matrix, nicht auf der Kommandozeile.

## Übung: Deine Regelmatrix

**Teil A: Labor (20 Minuten).** Übernimm die Matrix aus Abschnitt @vom-bedarf-zur-regelmatrix und ergänze eine Anforderung: Vom LAN aus soll `gast` per SSH verwaltet werden können. Passe Matrix, Begründung und Nachweistabelle an.

**Teil B: Dein Netz (60 Minuten).** Plane die Zonen für dein eigenes Netz, dein Büro oder das Planungsbüro. Verwende dein Bestandsverzeichnis aus Kapitel @nmap. Höchstens fünf Zonen, die Firewall als eigene Spalte.

**Teil C: Gegenprobe (15 Minuten).** Nimm die fünf Risiken aus Kapitel @risiken. Welche verringert deine Matrix, welche nicht? Schreibe zu jedem nicht abgedeckten, wo die Lösung stattdessen liegt.

**Teil D: Anwalt des Teufels (10 Minuten).** Gib die Matrix jemandem, der sich mit deinem Netz auskennt, mit der Frage: „Du hast den Webserver übernommen. Wie kommst du weiter?“

<details>
<summary>Lösungshinweise</summary>

**Teil A:** Neu ist Regel 6, vom LAN zum Gastnetz, TCP 22. In der Nachweistabelle wird aus `filtered` bei `admin` nach `gast` ein `open`. Überlege, ob die Regel für das ganze Gastnetz oder nur für die eine Adresse gelten soll. Die engere Fassung ist die bessere.

**Teil C:** Für das Planungsbüro gilt: Risiko 5 (Besucher erreicht das Netzlaufwerk) deckt die Matrix ab. Risiko 1 (Erpressung über einen Mailanhang) wird nur teilweise kleiner, nämlich durch begrenzten ausgehenden Verkehr und getrennte Zonen. Risiko 2 (falsche Chefin) bleibt völlig unberührt. Dafür brauchst du andere Maßnahmen.

**Teil D:** Gute Angriffswege, die in Matrizen oft fehlen: die Verwaltungsoberfläche der Firewall, das gemeinsame Netz für Datensicherungen, ein Drucker mit Zugang zu zwei Zonen, Zugangsdaten, die auf dem Webserver gespeichert sind.

</details>

### So prüfst du deine Lösung

- In der Matrix gibt es mehr Striche als Einträge.
- Kein Feld enthält „alles“.
- Von der DMZ und vom Gastnetz führt keine Regel ins LAN.
- Jede Regel hat eine Nummer, einen Zweck und eine zuständige Person.
- Zu jedem Feld gibt es einen erwarteten nmap-Zustand.
- IPv6 kommt vor.

## Zusammenfassung

- Eine Firewall setzt einen Plan um. Ohne Plan sammelt sie nur Regeln.
- Dank Zustandsverfolgung planst du nur, wer Verbindungen beginnen darf.
- Alles ist verboten, was nicht ausdrücklich erlaubt ist.
- Zonen begrenzen den Schaden. Aus der DMZ führt kein Weg nach innen.
- Auch ausgehender Verkehr gehört in den Plan.
- NAT ist kein Schutzkonzept, und IPv6 lässt sich nicht ignorieren.
- Die Nachweistabelle entsteht vor den Regeln.

### Kontrollfragen

1. Warum brauchst du keine Regel, die Antworten des Webservers an das Gastnetz erlaubt?
2. Ein Drucker steht im LAN. Was spricht für eine eigene Zone?
3. Ein Kollege bittet um eine Regel „für ein paar Tage“. Was trägst du ein?
4. nmap meldet einen Port als `closed`, obwohl die Firewall ihn sperren soll. Muss etwas falsch sein?

<details>
<summary>Antworten</summary>

1. Die Firewall merkt sich die erlaubte Verbindung. Pakete, die dazugehören, dürfen in beide Richtungen.
2. Drucker werden selten aktualisiert und müssen selbst fast keine Verbindungen beginnen. In einer eigenen Zone kann ein übernommener Drucker die Arbeitsplätze nicht erreichen.
3. Zweck, verlangende Person, Zuständige und ein konkretes Ablaufdatum, an dem die Regel ohne Nachfrage entfernt wird.
4. Nein. Lehnt die Firewall ab, statt zu verwerfen, sieht das für nmap genauso aus wie ein geschlossener Port. Mit `--reason` und einem Mitschnitt auf dem Ziel findest du heraus, wer geantwortet hat.

</details>

### Neue Begriffe

Paketfilter, Zustandsverfolgung, Application-Layer-Firewall, Default Deny, Zone, DMZ, Netzsegmentierung, NAT, Regelmatrix. Kurze Erklärungen stehen im Glossar (Kapitel @glossar).

### Ausblick

Der Plan steht. In Kapitel @pf-einrichten wird aus der Matrix eine Datei mit etwa fünfzehn Zeilen, und aus der Nachweistabelle ein bestandener Test.

## Quellen {-}

1. BSI: IT-Grundschutz-Kompendium, Edition 2023, Bausteine NET.1.1 Netzarchitektur und -design (A4 Netztrennung in Zonen, A18 P-A-P-Struktur für die Internet-Anbindung) sowie NET.3.2 Firewall (A2 Festlegen der Firewall-Regeln, A16 Aufbau einer „P-A-P“-Struktur), <https://www.bsi.bund.de/SharedDocs/Downloads/DE/BSI/Grundschutz/IT-GS-Kompendium_Einzel_PDFs_2023/09_NET_Netze_und_Kommunikation/NET_1_1_Netzarchitektur_und_design_Edition_2023.pdf?__blob=publicationFile> und <https://www.bsi.bund.de/SharedDocs/Downloads/DE/BSI/Grundschutz/IT-GS-Kompendium_Einzel_PDFs_2023/09_NET_Netze_und_Kommunikation/NET_3_2_Firewall_Edition_2023.pdf?__blob=publicationFile>
2. OpenBSD PF User’s Guide, <https://www.openbsd.org/faq/pf/>
