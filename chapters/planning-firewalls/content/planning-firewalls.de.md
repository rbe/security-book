# Firewalls verstehen und planen

**Lernziel:** Nach diesem Kapitel kannst du ein Netz in Zonen aufteilen, dafür eine Regelmatrix erstellen und jede Regel begründen.

**Voraussetzungen:** Kapitel @risks, @network-and-command-line, @nmap und @traffic-analysis. Lege deine Risikoliste aus Kapitel @risks bereit. Einen Rechner brauchst du diesmal kaum.

> **Zum Stand:** Die Nachweistabelle wurde in einem Nachbau des Labornetzes mit gleichwertigen Filterregeln unter Linux geprüft. Die Seite über OT stützt sich auf die genannten Quellen und auf keinen eigenen Versuch.

## Hundertvierzig Regeln und keine Ahnung {#a-hundred-and-forty-rules-and-no-idea}

Als der Dienstleister des Planungsbüros in Rente geht, bekommt Jonas die Zugangsdaten der alten Firewall. Sie enthält 140 Regeln. Eine heißt „temp“, eine „test2“, eine „Hr. Krause Drucker NEU“. Herr Krause hat das Büro vor sechs Jahren verlassen. [Regel 87]{.plain} erlaubt alles von einer Adresse im Internet, die heute jemand anderem gehört.

Jonas traut sich nicht, etwas zu löschen, denn irgendetwas könnte davon abhängen. So bleibt alles, wie es ist, und morgen kommt [Regel 141]{.plain} dazu.

Die Firewall tut genau, was in den Regeln steht. Es fehlt der *Plan*, an dem man die Regeln messen könnte. Um diesen Plan geht es hier. Die Übersetzung in Befehle folgt in Kapitel @setting-up-pf.

## Was eine Firewall tut {#what-a-firewall-does}

Eine Firewall steht zwischen Netzen und entscheidet für jedes Paket: durchlassen oder nicht. Drei Techniken sind dafür üblich.

**Paketfilter** (packet filter). Er liest die äußeren Umschläge aus Kapitel @network-and-command-line: Von welcher Adresse, zu welcher Adresse, welches Protokoll, welcher Port? Er ist schnell und berechenbar. Den Inhalt kennt er nicht.

**Zustandsverfolgung** (stateful inspection). Der Paketfilter merkt sich, welche Verbindungen erlaubt aufgebaut wurden. Antworten auf eine erlaubte Anfrage dürfen ohne eigene Regel zurück. Alle heutigen Paketfilter arbeiten so, auch pf [2].

**Application-Layer-Firewall** (auch Layer-7-Firewall, siehe Abschnitt @how-computers-talk-to-each-other). Sie versteht einzelne Anwendungsprotokolle und kann entscheiden: Diese Webadresse ja, jene nein. Dafür muss sie den Inhalt sehen. Bei verschlüsseltem Verkehr geht das nur, wenn sie ihn unterwegs entschlüsselt, und das ist ein tiefer Eingriff mit eigenen Risiken.

![Zustandstabelle: Die Anfrage erzeugt einen Eintrag, die Antwort passt dazu, eine fremde Anfrage nicht](../images/state-table.de.svg)

*Abbildung: Nur die erste Anfrage braucht eine Regel. Die Antwort passt zum gemerkten Zustand.*

Aus der Zustandsverfolgung folgt eine wichtige Vereinfachung für die Planung: **Du planst nur, wer eine Verbindung *beginnen* darf.** Um Antworten kümmert sich die Firewall.

### Was eine Firewall nicht kann

Erinnere dich an den Vorfall aus Kapitel @risks. Die Firewall hatte alles richtig gemacht. Sie schützt grundsätzlich nicht vor:

- dem, was durch eine **erlaubte** Verbindung kommt, etwa einem Mailanhang,
- Verkehr, der gar nicht **durch sie hindurchgeht**, etwa zwischen zwei Rechnern im selben Netz,
- **gestohlenen Zugangsdaten**, denn eine Anmeldung mit richtigem Passwort sieht aus wie jede andere,
- Fehlern in der **Anwendung** hinter dem geöffneten Port.

Sie verkleinert die Angriffsfläche.

## Vier Grundsätze {#four-principles}

### Grundsatz 1: Verboten ist, was nicht erlaubt ist

Es gibt zwei Arten, Regeln zu schreiben. Man kann alles erlauben und Gefährliches sperren. Dann muss man alles Gefährliche kennen, heute und in Zukunft. Oder man sperrt alles und erlaubt das Nötige. Dieser zweite Weg heißt **Default Deny** und ist der einzig sinnvolle.

Er hat einen angenehmen Nebeneffekt: Vergisst du eine nötige Regel, beschwert sich jemand. Vergisst du beim anderen Weg eine Sperre, beschwert sich niemand. Du erfährst es erst nach dem Einbruch.

### Grundsatz 2: Trennen, was nicht zusammengehört

Eine **Zone** (zone) ist ein Netzbereich, dessen Geräte ähnlich vertrauenswürdig sind und ähnlich behandelt werden. Die Aufteilung eines Netzes in Zonen heißt **Netzsegmentierung** (network segmentation). Gelingt ein Einbruch, endet er im besten Fall an der Grenze der Zone.

Die bekannteste Zone ist die **DMZ** (demilitarized zone). Darin stehen Dienste, die von außen erreichbar sein müssen. Man geht davon aus, dass eines Tages einer davon übernommen wird. Deshalb darf die DMZ selbst fast nichts, vor allem keine Verbindungen ins interne Netz beginnen.

![Drei Zonen mit erlaubten und gesperrten Verbindungsrichtungen](../images/zones.de.svg)

*Abbildung: Pfeile zeigen, wer eine Verbindung beginnen darf. Von der DMZ geht kein Pfeil aus.*

### Grundsatz 3: Auch der Weg nach draußen ist ein Weg

Viele kleine Netze sperren alles von außen und erlauben alles von innen. Schadsoftware nutzt genau das: Sie baut die Verbindung von innen auf. Den ausgehenden Verkehr vollständig zu regeln, ist mühsam. Schon wenige Schritte helfen aber viel:

- Server dürfen nur zu den Zielen, die sie brauchen, etwa zu ihren Updatequellen.
- DNS-Anfragen gehen nur über den eigenen Namensserver.
- E-Mail verschickt nur der Mailserver, nicht jeder Arbeitsplatz.
- Drucker, Kameras und Steuerungen brauchen meist überhaupt kein Internet.

### Grundsatz 4: Jede Regel hat einen Grund und einen Namen

Eine Regel ohne Begründung kann niemand mehr löschen. Notiere zu jeder: *Wozu? Wer hat sie verlangt? Wer ist zuständig? Bis wann?* Befristete Regeln bekommen ein Ablaufdatum, keinen Namen mit „temp“.

## Welche Zonen braucht ein Büro? {#which-zones-does-an-office-need}

Eine Zone verhindert keinen Einbruch. Sie begrenzt, wie weit er kommt, und an ihrer Grenze sieht man ihn. Innerhalb einer Zone läuft der Verkehr an der Firewall vorbei. Es lohnt sich also, gut zu überlegen, wer mit wem in einem Netz sitzt.

### Sechs Fragen an jedes Gerät

| Frage | Trennen, wenn … | Beispiel im Büro |
|---|---|---|
| **Wer erreicht es?** | es aus dem Internet erreichbar ist | Webserver |
| **Wie schlimm wäre es?** | der Schutzbedarf deutlich höher ist als beim Rest | Personalakten |
| **Wer verwaltet es?** | jemand anderes darüber bestimmt | Telefone der Gäste, Anlage des Heizungsbauers |
| **Bekommt es Updates?** | nein, oder nicht mehr | Kamera, alter Messrechner |
| **Was öffnet es?** | es andere Systeme steuert | Proxmox, Switches, der Rechner des Administrators |
| **Was muss einen Einbruch überleben?** | man es danach braucht | Datensicherung, Protokolle |

Geräte mit denselben Antworten gehören zusammen. Bei verschiedenen Antworten prüfst du, ob sich eine Grenze lohnt. Die letzten beiden Fragen fehlen in vielen Plänen, weil diese Geräte unauffällig ihre Arbeit tun, bis jemand sie braucht.

### Acht Zonen für ein kleines Büro

Für das Planungsbüro ergeben sich daraus acht Zonen:

| Zone | Enthält | Wer hinein darf |
|---|---|---|
| **1 Administration** (management) | den Rechner, mit dem Jonas alles verwaltet | niemand |
| **2 Geräte** (devices) | Drucker, Kameras, Haustechnik | Arbeitsplätze zum Drucken |
| **3 Server** | Dateifreigabe, interne Dienste | Arbeitsplätze, Datensicherung |
| **4 Datensicherung** (backup) | den Rechner, der die Sicherungen holt | nur Administration |
| **5 DMZ** | Dienste, die von außen erreichbar sind | Internet, Arbeitsplätze, Gäste, Datensicherung |
| **6 Arbeitsplätze** (LAN) | verwaltete Rechner der Mitarbeiter | nur Administration |
| **7 Gäste** (guests) | Besuch, private Telefone | niemand |
| **8 Protokolle** (logs) | die Sammelstelle aus Kapitel @monitoring | alle außer den Gästen, nur zum Abliefern |

Die Administration erreicht außerdem jede Zone außer den Gästen. Sie heißt hier absichtlich nicht „Verwaltung“, weil man dabei an Personal und Buchhaltung denkt.

Lohnt sich das für zwölf Leute? Dafür haben wir ein erfundenes Büro mit 27 Geräten durchgerechnet: zwölf Arbeitsplätze, der Rechner des Administrators, Dateiserver, Datensicherung, Sammelstelle, zwei Drucker, drei Kameras, ein Webserver und fünf Geräte von Gästen. Gezählt sind die Geräte, die ein Angreifer von einem übernommenen aus erreicht, notfalls über mehrere Stationen:

| Aufteilung | von einer Kamera | vom Webserver | von einem Arbeitsplatz | Sicherung vom Arbeitsplatz erreichbar? |
|---|---|---|---|---|
| ein Netz für alles | 26 | 26 | 26 | ja |
| nur Gäste getrennt | 21 | 21 | 21 | ja |
| fünf Zonen: LAN, Server, DMZ, Gäste, Geräte | 8 | 3 | 21 | **ja** |
| sieben: dazu Administration und Datensicherung | 6 | 2 | 19 | **nein** |
| acht: dazu Protokolle | 5 | 1 | 19 | nein |

Das Gastnetz allein hilft gegen Gäste und gegen sonst nichts. Fünf Zonen halten die Kamera auf, aber den Arbeitsplatz nicht, und dort beginnt der Angriff mit dem Mailanhang. Beim Schritt auf sieben sinkt die Zahl der Geräte kaum, und trotzdem ändert sich das Wichtigste: Die Datensicherung überlebt. Die achte Zone schließt eine Brücke. Steht die Sammelstelle bei den Servern, führt der Weg der Protokolle von jeder Kamera bis zum Dateiserver.

Die Rechnung nimmt an, dass jeder erlaubte Weg zur Übernahme genügt. Das ist absichtlich zu streng. Sie vergleicht Pläne und sagt nichts über Wahrscheinlichkeiten.

**Du darfst mit weniger anfangen.** Eine sinnvolle Reihenfolge ist: erst Gäste, dann Geräte ohne Updates, dann Datensicherung und Administration, zuletzt Protokolle und die Trennung von Servern und Arbeitsplätzen. Schneide vor jedem Umzug eine Woche lang mit, wer mit dem Gerät spricht (Kapitel @traffic-analysis).

### Eine neunte Zone für Personal und Finanzen

Wer Gehälter, Personalakten und Zahlungen *im Haus* bearbeitet, beantwortet die zweite Frage dort anders als am übrigen Arbeitsplatz. Dafür lohnt eine eigene Zone. Hinein gehören die Rechner der beiden Bereiche und ihre Daten auf einem eigenen Server. Verbinden dürfen sich dorthin nur Administration und Datensicherung. Hinaus geht, was die Arbeit braucht: Bank, Finanzamt, Lohnabrechnung.

![Zwei Aufteilungen untereinander: acht Zonen mit Administration oben, Geräten, Servern, Datensicherung und DMZ in der Mitte, Arbeitsplätzen, Gästen und Protokollen unten, darunter dasselbe mit einer neunten Zone für Personal und Finanzen](../images/office-zones.de.svg)

*Abbildung: Acht Zonen für das kleine Büro, darunter die Variante mit Personal und Finanzen. Zur Datensicherung führt von den Arbeitsplätzen kein Weg.*

Was die neunte Zone nicht löst:

- **Die Administration** kommt weiter an alles heran. Dagegen hilft Verschlüsselung mit einem Schlüssel, den sie nicht hat, oder ein Protokoll, das jemand anderes prüft.
- **Die Datensicherung** enthält jetzt auch Gehälter. Dieser Teil braucht einen eigenen Schlüssel.
- **Bewerbungen und Rechnungen von Fremden** sind hier Alltag. Man öffnet sie außerhalb der Zone.
- **Gestohlene Passwörter** funktionieren von überall, wenn Lohn oder Bank in der Cloud liegen. Dafür gibt es den zweiten Faktor.

### Wann eine Zone mehr schadet als nützt

- Niemand pflegt ihre Regeln. Nach einem Jahr steht dort „alles erlaubt“.
- Zwischen ihr und der Nachbarzone ist ohnehin fast alles offen.
- Ein Gerät steht mit zwei Anschlüssen in beiden Zonen und überbrückt sie.
- Der Name beruhigt, aber keiner hat nachgemessen.

Dann helfen oft einfachere Mittel: die Firewall auf dem Gerät selbst (Kapitel @host-firewalls), Geräte im WLAN voneinander trennen (Kapitel @wifi) oder den Dienst abschalten.

Auch ein guter Zonenplan verführt zu Denkfehlern. Die australische Behörde ASD hat sie gesammelt [5], und diese drei begegnen einem im Büro:

1. **Der Plan ist nicht das Netz.** Die Leitung des Dienstleisters und das Testgerät unter dem Tisch stehen nicht darin.
2. **„Er ist im LAN, also darf er.“** Eine Zone ersetzt keine Anmeldung.
3. **Die Administration verbindet alles wieder,** was du getrennt hast. Ihr Rechner ist der gefährlichste im Haus: In unserer Rechnung erreicht er 21 der 26 anderen Geräte. Auf ihm wird nicht gesurft und keine Post gelesen.

**Und die Vorschriften?** Das Kompendium des BSI trennt Arbeitsplätze von Servern, Gäste und die Verwaltung der Netzgeräte und lässt in einem Segment nur Geräte mit ähnlichem Sicherheitsniveau zu. Bei gemischtem Schutzbedarf zählt der höchste [3]. Grundschutz++ nennt eigens Netze für die Administration, für Tests und für Drucker [4]. Für ein Büro genügen dabei virtuelle Netze auf gemeinsamen Switches (VLANs, Kapitel @university-network). Bei sehr hohem Schutzbedarf rät das BSI davon ab [3].

## Wer darf die Verbindung beginnen? {#who-may-start-the-connection}

Die Zonen stehen fest. Zwischen ihnen gilt eine Regel, aus der sich die meisten Felder der Matrix von selbst ergeben:

> **Merksatz:** Die vertrauenswürdigere Zone beginnt die Verbindung, die weniger vertrauenswürdige antwortet nur.

Wird ein Rechner in der schwächeren Zone übernommen, findet der Angreifer keinen Weg, den er selbst öffnen kann.

| Von | Nach | Darf beginnen? |
|---|---|---|
| Administration | Server, Geräte, DMZ | ja, zur Verwaltung |
| Arbeitsplätze | DMZ | ja, nur die nötigen Dienste |
| DMZ | Arbeitsplätze, Server, Administration | nein |
| Internet | DMZ | ja, nur veröffentlichte Dienste |
| Internet, Gäste | alles Interne | nein |

Für die DMZ schreibt das auch das BSI vor [3]. Für alle anderen Zonen ist es ein Entwurfsgrundsatz und keine Vorschrift.

**„Ja“ heißt nicht „alles“.** Wer sich auf einem übernommenen Server mit Passwort anmeldet, verrät es dort, und wer eine Datei abholt, holt vielleicht Schadcode. Die Richtung schützt das Netz. Die Konten schützt Kapitel @central-login.

### Wenn die schwächere Zone etwas braucht

Irgendwann muss der Webserver doch nach innen. Prüfe dann drei Auswege, in dieser Reihenfolge:

1. **Umdrehen.** Die sichere Seite holt ab. So arbeitet die Datensicherung in Kapitel @server-backup: `vault` holt die Daten, und `web` hat keinen Weg zu ihm.
2. **Dazwischenstellen.** Eine Vermittlung steht in einer eigenen Zone, und beide Seiten verbinden sich nur mit ihr. So arbeitet die Sammelstelle für Protokolle in Kapitel @monitoring. Umdrehen wäre hier schlechter: Was zwischen zwei Abholungen geschieht, könnte ein Einbrecher vorher löschen.
3. **Eng erlauben.** Eine Quelle, ein Ziel, ein Port, dazu Begründung, Ablaufdatum und ein Alarm. Beispiel: Eine Webanwendung braucht ihre Datenbank. Dann steht die Datenbank in einer eigenen Zone und nicht bei den Arbeitsplätzen.

### Mehr als eine DMZ

Stehen Webserver und Mailserver im selben Netz, erreicht der eine den anderen an der Firewall vorbei. Das BSI verlangt deshalb, eine DMZ weiter zu unterteilen, je nach Sicherheitsniveau der Systeme [3]. Als Faustregel: Dienste, die nichts miteinander zu tun haben, bekommen getrennte Zonen, sobald einer davon wichtigere Daten hat als der andere.

### Heizung, Aufzug, Maschine: OT

Manche Rechner bewegen etwas: die Steuerung der Heizung, die Schließanlage, die Fräse in der Modellwerkstatt, der Wechselrichter auf dem Dach. Der Sammelname ist **OT** (operational technology). Für sie gelten andere Gewohnheiten:

| | Büro-IT | OT |
|---|---|---|
| Schlimmster Fall | Daten weg oder bekannt | Kälte, Stillstand, verletzte Menschen |
| Lebensdauer | fünf Jahre | zwanzig Jahre |
| Updates | sofort, automatisch | selten, nur mit dem Hersteller, im Stillstand |
| Nebenbei scannen | üblich | kann eine alte Steuerung abstürzen lassen |
| Zugang von außen | über euer VPN | oft ein eigener Kasten des Herstellers |

Daraus folgt für die Planung:

1. **Eigene Zone,** und bei mehreren Anlagen eine je Anlage. Das BSI rät, dass jede auch dann weiterläuft, wenn die anderen ausfallen oder abgekoppelt sind [6].
2. **Nichts davon direkt am Internet.** Das BSI hat im Oktober 2026 Betreiber kleiner Anlagen ausdrücklich dazu aufgefordert, nachdem in Frankreich die Kühlung Hunderter Supermärkte manipuliert worden war [7]. Fernwartung läuft über einen der Wege aus Kapitel @visitors-and-providers.
3. **Ablesen heißt nicht steuern.** Braucht das Büro Messwerte, schickt die Anlage sie hinaus, oder ein einziger Rechner fragt sie ab.
4. **Der Betrieb mit der Hand** steht auf Papier und ist geübt: Wie stellt man die Heizung ohne Netz ein?

Fang mit einer Liste an. In den meisten Häusern weiß niemand vollständig, was da angeschlossen ist. Wer Strom, Wasser oder Produktion verantwortet, braucht mehr als diese Seite.

## Zwei verbreitete Irrtümer {#two-common-mistakes-about-firewalls}

**„Wir haben NAT, also sind wir geschützt.“** Bei der Adressübersetzung (network address translation), kurz **NAT**, treten alle internen Rechner nach außen unter einer gemeinsamen Adresse auf. Als Nebenwirkung kommen unaufgeforderte Verbindungen von außen meist nicht an, weil der Router nicht weiß, für wen sie bestimmt sind. Das ist aber eine Folge knapper Adressen und kein Schutzkonzept. Es regelt nicht, wer nach außen darf, es unterscheidet keine Zonen, und eine **Portweiterleitung** (port forwarding) durchbricht es gezielt. Bei IPv6 gibt es in der Regel kein NAT. Wer sich darauf verlassen hat, steht dort plötzlich offen da.

**„IPv6 benutzen wir nicht.“** Deine Geräte benutzen es wahrscheinlich doch, denn heutige Betriebssysteme schalten es von selbst ein. Plane IPv6 entweder richtig mit, also mit denselben Regeln wie für IPv4, oder sperre es ausdrücklich. Ignorieren ist die einzige falsche Antwort.

## Vom Bedarf zur Regelmatrix {#from-the-need-to-the-rule-matrix}

Jetzt wird geplant, und zwar in fünf Schritten.

### Schritt 1: Zonen festlegen

Der Weg dorthin hat sieben Stationen, und die meisten davon sind Papier:

1. **Liste.** Alle Geräte aus dem Bestandsverzeichnis (Kapitel @nmap), dazu Cloud-Dienste und Fernzugänge.
2. **Die sechs Fragen** je Gerät beantworten.
3. **Gruppen bilden** und benennen, nach der Aufgabe und nicht nach dem Stockwerk.
4. **Wege sammeln.** Zwei Gruppen, die ständig alles miteinander austauschen, sind vielleicht eine.
5. **Einbruch durchspielen.** Nimm je Gruppe ein Gerät als übernommen an und folge den Wegen, auch über mehrere Stationen.
6. **Teilen oder zusammenlegen,** bis kein einzelner Einbruch das Büro lahmlegt und jemand die Regeln noch pflegen kann.
7. **Festhalten:** je Zone Zweck, Zuständige und warum es sie gibt.

Unser Labor kommt mit drei Zonen aus: LAN, Gastnetz und DMZ. Das genügt, um alle Regeln zu üben, und `admin` steht der Einfachheit halber mit im LAN. Die vierte, für Protokolle, folgt in Kapitel @monitoring.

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

| Nr. | Regel | Wozu? | Zuständig | Risiko aus Kapitel @risks | Prüfung |
|---|---|---|---|---|---|
| 1 | LAN zur Firewall, TCP 22 | Verwaltung | Jonas | – | jährlich |
| 2 | Alle zur Firewall, Ping | Fehlersuche | Jonas | – | jährlich |
| 3 | LAN zu `web`, TCP 22 | Verwaltung | Jonas | – | jährlich |
| 4 | LAN zu `web`, TCP 3000 | Interne Nutzung | Jonas | – | jährlich |
| 5 | Gäste zu `web`, TCP 3000 | Kunden sehen Entwürfe | Chefin | Risiko 5 | halbjährlich |

Regel 5 verdient einen zweiten Blick. Wäre es besser, Gäste kämen gar nicht an die Anwendung? Die Matrix beantwortet das nicht. Sie sorgt aber dafür, dass jemand die Frage stellt und eine Zuständige sie entscheidet.

### Schritt 5: Nachweis planen

Jedes Feld der Matrix ist eine Behauptung, und du weißt schon, wie man sie prüft. Schreibe zu jedem Feld auf, was nmap melden *muss*, bevor die Firewall eingerichtet ist:

| Von | Nach | Port | Erwarteter Zustand |
|---|---|---|---|
| `admin` | `fw` `10.10.10.1` | 22 | open |
| `admin` | `web` | 22, 3000 | open |
| `admin` | `guest` | 22 | filtered |
| `guest` | `web` | 3000 | open |
| `guest` | `web` | 22 | filtered |
| `guest` | `admin` | 22 | filtered |
| `guest` | `fw` `10.10.20.1` | 22 | filtered |
| `web` | `admin` | 22 | filtered |
| `web` | `guest` | 22 | filtered |
| `web` | `fw` `10.10.30.1` | 22 | filtered |

Diese Tabelle ist der wertvollste Teil des Plans. Wer sie *vorher* schreibt, prüft später gegen die Absicht. Wer erst scannt und dann überlegt, findet zu jedem Ergebnis eine Erklärung.

## Verwerfen oder ablehnen? {#drop-or-reject}

Wird ein Paket gesperrt, gibt es zwei Möglichkeiten:

| | Verwerfen (drop) | Ablehnen (return) |
|---|---|---|
| Absender erfährt | nichts, wartet bis zum Zeitablauf (timeout) | sofort, dass es nicht geht |
| nmap meldet bei TCP | `filtered` | `closed` |
| Fehlersuche | mühsam, alles hängt | einfach |
| Nach außen | erschwert Scans, verlangsamt sie | gibt Auskunft |

Ein verbreiteter Kompromiss: nach außen verwerfen, nach innen ablehnen. Eigene Leute sollen schnell merken, dass etwas gesperrt ist, statt eine Minute auf eine Sanduhr zu schauen. Ein Sicherheitsgewinn ist das Verwerfen kaum, denn auch Schweigen verrät, dass dort etwas filtert.

Im Labor verwerfen wir. So unterscheidet sich „die Firewall sperrt“ in nmap eindeutig von „niemand lauscht“.

## Wohin mit der Firewall? {#where-to-put-the-firewall}

**Eine Firewall mit mehreren Anschlüssen** ist für kleine Netze der übliche Aufbau. Jede Zone hängt an einer eigenen Schnittstelle. So ist auch unser Labor gebaut. Vorteil: ein Regelwerk, ein Gerät. Nachteil: Fällt es aus, steht alles, und ein Fehler darin betrifft alle Zonen.

**Zwei Firewalls hintereinander** trennen Internet, DMZ und internes Netz. Ein Einbruch in die äußere öffnet nicht gleich das Innere. Das IT-Grundschutz-Kompendium des BSI geht noch weiter. Es sieht für den Internetanschluss einen Aufbau aus Paketfilter, Anwendungsprüfung und Paketfilter vor, kurz P-A-P. Das ist dort eine Standard-Anforderung und nicht erst für erhöhten Schutzbedarf gedacht [1]. Für ein Büro mit zwölf Personen ist der Aufwand trotzdem groß. Weichst du davon ab, halte die Gründe fest.

**Zwei gleiche Firewalls nebeneinander** erhöhen nicht die Sicherheit, aber die Verfügbarkeit. Fällt eine aus, übernimmt die andere. Mehr dazu in den Kapiteln @running-pf und @university-network.

## Der Plan auf einer Seite {#the-plan-on-one-page}

Ein vollständiger Firewallplan für ein kleines Netz enthält:

- eine **Zeichnung** mit Zonen, Adressen und Schnittstellen,
- die **Matrix** mit nummerierten Regeln,
- die **Begründungen** mit Zuständigen und Prüfdatum,
- die **Nachweistabelle** mit erwarteten Zuständen,
- einen Satz zu **IPv6**,
- wer Änderungen **verlangen**, wer sie **genehmigen** und wer sie **durchführen** darf, möglichst nicht immer dieselbe Person.

Bewahre den Plan zusammen mit den Regeln auf und ändere immer beides. Eine Änderung beginnt in der Matrix, nicht auf der Kommandozeile.

## Übung: Deine Regelmatrix {#exercise-your-rule-matrix}

**Teil A: Labor (20 Minuten).** Übernimm die Matrix aus Abschnitt @from-the-need-to-the-rule-matrix und ergänze eine Anforderung: Vom LAN aus soll `guest` per SSH verwaltet werden können. Passe Matrix, Begründung und Nachweistabelle an.

**Teil B: Dein Netz (60 Minuten).** Plane die Zonen für dein eigenes Netz, dein Büro oder das Planungsbüro. Verwende dein Bestandsverzeichnis aus Kapitel @nmap. Beginne mit den acht Zonen und streiche, was du nicht brauchst oder nicht pflegen kannst, jeweils mit einem Satz Begründung. Die Firewall bekommt eine eigene Spalte.

**Teil C: Einbruch auf Papier (20 Minuten).** Setze einen roten Punkt auf einen Arbeitsplatz und folge jedem erlaubten Weg. Wo liegt die Datensicherung? Markiere dann jeden Eintrag deiner Matrix, bei dem die schwächere Zone beginnt, und ordne ihm einen der drei Auswege zu.

**Teil D: Gegenprobe (15 Minuten).** Nimm die fünf Risiken aus Kapitel @risks. Welche verringert deine Matrix, welche nicht? Schreibe zu jedem nicht abgedeckten, wo die Lösung stattdessen liegt.

**Teil E: Anwalt des Teufels (10 Minuten).** Gib die Matrix jemandem, der sich mit deinem Netz auskennt, mit der Frage: „Du hast den Webserver übernommen. Wie kommst du weiter?“

<details>
<summary>Lösungshinweise</summary>

**Teil A:** Neu ist Regel 6, vom LAN zum Gastnetz, TCP 22. In der Nachweistabelle wird aus `filtered` bei `admin` nach `guest` ein `open`. Überlege, ob die Regel für das ganze Gastnetz oder nur für die eine Adresse gelten soll. Die engere Fassung ist die bessere.

**Teil C:** Erreicht der rote Punkt die Datensicherung, brauchst du für sie eine eigene Zone oder einen Rechner, der selbst holt. Einträge ohne Ausweg sind meist solche, die schon immer da waren. Frag, wer sie verlangt hat.

**Teil D:** Für das Planungsbüro gilt: Risiko 5 (Besucher erreicht das Netzlaufwerk) deckt die Matrix ab. Risiko 1 (Erpressung über einen Mailanhang) wird nur teilweise kleiner, nämlich durch begrenzten ausgehenden Verkehr und getrennte Zonen. Risiko 2 (falsche Chefin) bleibt völlig unberührt. Dafür brauchst du andere Maßnahmen.

**Teil E:** Gute Angriffswege, die in Matrizen oft fehlen: die Verwaltungsoberfläche der Firewall, das gemeinsame Netz für Datensicherungen, ein Drucker mit Zugang zu zwei Zonen, Zugangsdaten, die auf dem Webserver gespeichert sind.

</details>

### So prüfst du deine Lösung

- In der Matrix gibt es mehr Striche als Einträge.
- Kein Feld enthält „alles“.
- Von der DMZ und vom Gastnetz führt keine Regel ins LAN, und vom Arbeitsplatz keine zur Datensicherung.
- Jede Regel hat eine Nummer, einen Zweck und eine zuständige Person.
- Zu jedem Feld gibt es einen erwarteten nmap-Zustand.
- IPv6 kommt vor.

## Zusammenfassung

- Eine Firewall setzt einen Plan um. Ohne Plan sammelt sie nur Regeln.
- Dank Zustandsverfolgung planst du nur, wer Verbindungen beginnen darf.
- Alles ist verboten, was nicht ausdrücklich erlaubt ist.
- Zonen begrenzen den Schaden. Sechs Fragen entscheiden, was getrennt wird. Ein kleines Büro plant mit acht Zonen und darf mit weniger beginnen.
- Datensicherung, Administration und Protokolle bekommen eigene Zonen, weil man sie nach dem Einbruch braucht oder weil sie alles öffnen.
- Die vertrauenswürdigere Zone beginnt. Braucht die schwächere etwas: umdrehen, dazwischenstellen, eng erlauben.
- Auch ausgehender Verkehr gehört in den Plan.
- NAT ist kein Schutzkonzept, und IPv6 lässt sich nicht ignorieren.
- Die Nachweistabelle entsteht vor den Regeln.

### Kontrollfragen

1. Warum brauchst du keine Regel, die Antworten des Webservers an das Gastnetz erlaubt?
2. Ein Drucker steht im LAN. Was spricht für eine eigene Zone?
3. Ein Kollege bittet um eine Regel „für ein paar Tage“. Was trägst du ein?
4. nmap meldet einen Port als `closed`, obwohl die Firewall ihn sperren soll. Muss etwas falsch sein?
5. Eine Kamera soll ihre Aufnahmen auf dem Dateiserver ablegen. Welche Auswege prüfst du zuerst?

<details>
<summary>Antworten</summary>

1. Die Firewall merkt sich die erlaubte Verbindung. Pakete, die dazugehören, dürfen in beide Richtungen.
2. Drucker werden selten aktualisiert und müssen selbst fast keine Verbindungen beginnen. In einer eigenen Zone kann ein übernommener Drucker die Arbeitsplätze nicht erreichen.
3. Zweck, verlangende Person, Zuständige und ein konkretes Ablaufdatum, an dem die Regel ohne Nachfrage entfernt wird.
4. Nein. Lehnt die Firewall ab, statt zu verwerfen, sieht das für nmap genauso aus wie ein geschlossener Port. Mit `--reason` und einem Mitschnitt auf dem Ziel findest du heraus, wer geantwortet hat.
5. Umdrehen: Der Server holt die Aufnahmen bei der Kamera ab. Kann die Kamera nur schicken, bekommt sie eine Ablage in einer eigenen Zone, von der der Server holt.

</details>

### Neue Begriffe

Paketfilter, Zustandsverfolgung, Application-Layer-Firewall, Default Deny, Zone, DMZ, Netzsegmentierung, NAT, Regelmatrix. Kurze Erklärungen stehen im Glossar (Kapitel @glossary).

### Ausblick

Der Plan steht. In Kapitel @setting-up-pf wird aus der Matrix eine Datei mit etwa fünfzehn Zeilen, und aus der Nachweistabelle ein bestandener Test.

## Quellen {-}

1. BSI: IT-Grundschutz-Kompendium, Edition 2023, Bausteine NET.1.1 Netzarchitektur und -design (A4 Netztrennung in Zonen, A18 P-A-P-Struktur für die Internet-Anbindung) sowie NET.3.2 Firewall (A2 Festlegen der Firewall-Regeln, A16 Aufbau einer „P-A-P“-Struktur), <https://www.bsi.bund.de/SharedDocs/Downloads/DE/BSI/Grundschutz/IT-GS-Kompendium_Einzel_PDFs_2023/09_NET_Netze_und_Kommunikation/NET_1_1_Netzarchitektur_und_design_Edition_2023.pdf?__blob=publicationFile> und <https://www.bsi.bund.de/SharedDocs/Downloads/DE/BSI/Grundschutz/IT-GS-Kompendium_Einzel_PDFs_2023/09_NET_Netze_und_Kommunikation/NET_3_2_Firewall_Edition_2023.pdf?__blob=publicationFile>
2. OpenBSD PF User’s Guide, <https://www.openbsd.org/faq/pf/>
3. BSI: IT-Grundschutz-Kompendium, Edition 2023, Baustein NET.1.1, Anforderungen A5, A6, A10, A11, A21, A23 und A36, Fundstelle wie in Quelle 1
4. BSI: Grundschutz++, Katalog, Praktik ARCH.2 Netzdesign, <https://www.bsi.bund.de/dok/grundschutz-plus-plus>
5. ASD (Australian Signals Directorate): Network segmentation and segregation, Anti-patterns, <https://www.cyber.gov.au/business-government/protecting-devices-systems/hardening-systems-applications/network-hardening/network-segmentation-and-segregation-anti-patterns>
6. BSI: IT-Grundschutz-Kompendium, Edition 2023, Baustein IND.1 Prozessleit- und Automatisierungstechnik, Anforderungen A5 und A9, <https://www.bsi.bund.de/SharedDocs/Downloads/DE/BSI/Grundschutz/IT-GS-Kompendium/XML_Kompendium_2023.xml?__blob=publicationFile&v=4>
7. Solarserver: Vernetzte Steuerungssysteme, BSI fordert gesicherte Zugänge, 14. Oktober 2026, <https://www.solarserver.de/2026/10/14/vernetzte-steuerungssysteme-bsi-nennt-schutzmassnahmen/>

<!-- translated from 4d33de0e78e70318bcf93ee9523e040fdb8cc6ed -->
