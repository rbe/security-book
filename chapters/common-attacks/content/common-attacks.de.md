# Häufige Angriffe verstehen

**Lernziel:** Nach diesem Kapitel kannst du die häufigsten Angriffe auf Menschen, Konten, Netze und Programme erklären, ihre Anzeichen nennen und zu jedem die Maßnahme finden, die ihn aufhält.

**Voraussetzungen:** Kapitel @risks, @network-and-command-line und @cryptography. Für die Übung genügen dein eigener Rechner und dein eigener Router.

> **Zum Stand:** Dieses Kapitel erklärt, wie Angriffe funktionieren, damit du sie erkennst und abwehrst. Anleitungen zum Durchführen enthält es nicht. Die Ausgaben in den Abschnitten @attacks-on-the-path und @attacks-on-programs stammen aus eigenen Versuchen unter Linux.

## Elf Kästchen {#eleven-boxes}

Ein großer Auftraggeber schickt dem Planungsbüro einen Fragebogen. „Sind Sie gegen folgende Angriffe geschützt?“ Darunter stehen elf Wörter, von Phishing über Brute Force bis Zero-Day, jedes mit einem Kästchen für „ja“ und einem für „nein“.

Jonas setzt elfmal „ja“. Das Büro hat schließlich eine Firewall. Beim Mittagessen fragt die Chefin, was ein Pufferüberlauf sei und was die Firewall dagegen tue. Jonas weiß es nicht. Am Nachmittag geht er die Liste noch einmal durch und schreibt zu jedem Wort einen Satz: Was geschieht dabei, und was hält es bei uns auf? Nach einer Stunde stehen vier Kreuze bei „ja“, drei bei „nein“, und vier Kästchen sind leer, weil die Frage so nicht zu beantworten ist.

Für diese Stunde ist das Kapitel gedacht. Es stellt die häufigsten Angriffe nebeneinander und sagt zu jedem dasselbe: wie er funktioniert, woran du ihn merkst, was schützt und wo im Buch die Abwehr steht. Du musst dir nicht alles merken. Komm zurück, wenn dir eines der Wörter in einer Meldung oder einem Fragebogen begegnet.

## Fünf Stellen, an denen Angriffe ansetzen {#five-places-where-attacks-begin}

Die vielen Namen lassen sich nach einer einzigen Frage ordnen: *Was wird überlistet?*

![Fünf Ansatzpunkte zwischen Mensch und Server: Mensch, Konto, Weg, Programm und Erreichbarkeit, darunter die passenden Angriffe](../images/points-of-attack.de.svg)

*Abbildung: Ein Mensch meldet sich an, die Daten reisen durchs Netz, ein Programm verarbeitet sie. An jeder Station setzt eine andere Gruppe von Angriffen an.*

| Stelle | Der Angreifer nutzt aus | Abschnitt |
|---|---|---|
| **Mensch** | Vertrauen, Eile, Hilfsbereitschaft | @attacks-on-people |
| **Konto** | schwache oder mehrfach verwendete Passwörter | @attacks-on-accounts |
| **Weg** | dass sich im Netz jeder als jemand anderes ausgeben kann | @attacks-on-the-path |
| **Programm** | Fehler beim Verarbeiten von Eingaben | @attacks-on-programs |
| **Erreichbarkeit** | dass jede Leitung und jeder Rechner Grenzen hat | @attacks-on-availability |

Eine Firewall arbeitet vor allem beim Weg. Sie entscheidet, wer überhaupt mit wem sprechen darf. Eine erlaubte Verbindung lässt sie durch, auch wenn am anderen Ende ein gestohlenes Passwort eingetippt wird.

### Dieselben Angriffe im OSI-Modell

Die technischen Angriffe lassen sich auch nach den Schichten aus Abschnitt @how-computers-talk-to-each-other ordnen. Das hilft bei der Auswahl der Abwehr, denn eine Maßnahme sieht nur ihre eigene Schicht und die darunter.

| OSI-Schicht | Angriffe | Was dort hilft |
|---|---|---|
| 7 bis 5: **Application**, Presentation, Session (Anwendung, Darstellung, Sitzung) | Injection, XSS, DNS-Spoofing, Brute Force, teure Anfragen | Updates, geprüfte Eingaben, zweiter Faktor, Webproxy |
| 4: **Transport** (Transport) | halb geöffnete Verbindungen (SYN flood, eine Form von DoS) | Paketfilter mit Verbindungsgrenzen |
| 3: **Network** (Vermittlung) | gefälschte Absenderadressen, volle Leitung (DDoS) | Paketfilter, Anbieter |
| 2: **Data Link** (Sicherung) | ARP-Spoofing, falsches WLAN | getrennte Netze am selben Switch (VLAN, Kapitel @university-network), Schutzfunktionen im Switch, Anmeldung am Netz (802.1X, ebenfalls dort) |
| 1: **Physical** (Bitübertragung) | gezogenes Kabel, gestörter Funk | verschlossener Schrank, zweite Leitung |

Eine Zuordnung ist nicht immer eindeutig. Ein Pufferüberlauf kann in jedem Programm stecken, das Daten aus dem Netz verarbeitet, auch in dem Teil des Betriebssystems, der TCP oder WLAN spricht. Und Phishing fehlt in der Tabelle, weil es den Menschen trifft. Für ihn hat das Modell keine Schicht.

### Welche Stelle gibt am häufigsten nach?

Welche Stelle am häufigsten nachgibt, ändert sich. Der Jahresbericht DBIR (Data Breach Investigations Report) von Verizon führte 2026 zum ersten Mal ausgenutzte Schwachstellen als häufigsten Einstieg, mit 31 Prozent der untersuchten Einbrüche. In den Jahren davor lagen gestohlene Zugangsdaten vorn [1, 3]. Aus solchen Zahlen kannst du nicht ablesen, was *dein* Netz trifft. Sie zeigen aber, dass du dich nicht auf eine der fünf Stellen beschränken kannst.

## Angriffe auf Menschen {#attacks-on-people}

Wer einen Menschen dazu bringt, die Tür zu öffnen, braucht kein Werkzeug. Dieses Überreden heißt **Social Engineering**. Es nutzt Eigenschaften, die im Alltag erwünscht sind: Hilfsbereitschaft, Vertrauen, Respekt vor Vorgesetzten [2].

### Phishing

Beim **Phishing** gibt sich eine Nachricht oder Website als vertraute Stelle aus, um an Zugangsdaten zu kommen. Der Anlass ist fast immer eilig: Das Postfach sei voll, das Paket hänge fest, das Konto werde gesperrt.

![Ablauf eines Phishing-Angriffs in vier Schritten von der Nachricht bis zum Missbrauch des Kontos](../images/phishing.de.svg)

*Abbildung: Die falsche Seite reicht die Eingaben sofort an die echte weiter. Das Opfer landet oft wirklich in seinem Postfach und bemerkt nichts.*

Der Kanal wechselt, die Masche bleibt:

| Name | Kanal | Beispiel |
|---|---|---|
| Phishing | E-Mail an viele | „Ihr Postfach ist voll“ |
| Spear-Phishing | E-Mail an eine bestimmte Person | Bezug auf ein echtes Projekt, vorher auf der Website nachgelesen |
| Smishing | SMS oder Messenger | „Ihr Paket konnte nicht zugestellt werden“ |
| Vishing | Anruf | „Hier ist die IT, wir brauchen kurz Ihren Code“ |
| Quishing | QR-Code auf Brief, Aushang oder Parkautomat | Der Code führt auf eine falsche Seite, und das Telefon zeigt kaum etwas von der Adresse |
| Chef-Betrug (CEO fraud) | E-Mail oder Anruf im Namen der Leitung | „Bitte heute noch überweisen, vertraulich“ |

**Woran du es merkst:** Die Adresse in der Adresszeile ist eine andere. Der Passwortmanager bietet kein Passwort an, weil er den Namen der Seite vergleicht und sich von Logos nicht beeindrucken lässt. Auf der Gegenseite fallen Anmeldungen aus ungewohnten Ländern auf.

**Was schützt:** Ein Sicherheitsschlüssel oder Passkey unterschreibt nur für die echte Website (Abschnitt @yubikey-keys-you-can-touch). Der Passwortmanager hilft aus demselben Grund. Gegen den Chef-Betrug hilft die Rückrufregel in Abschnitt @email-technology-and-one-rule-for-people, wo es auch um Filter und gefälschte Absender geht.

### Schadsoftware und Erpressung

**Schadsoftware** (malware) ist jedes Programm, das gegen den Willen des Besitzers arbeitet. Hinein kommt sie als Anhang, als Download, über eine Schwachstelle oder mit dem Konto eines Kollegen. Die teuerste Sorte ist **Erpressungssoftware** (ransomware). Sie verschlüsselt Daten und verlangt Geld für den Schlüssel. Im DBIR 2026 kam sie in 48 Prozent der Einbrüche vor [3].

![Fünf Schritte eines Erpressungsangriffs: Einstieg, Ausbreitung, Kopieren, Sicherung löschen, Verschlüsseln](../images/ransomware.de.svg)

*Abbildung: Die Verschlüsselung ist der letzte Schritt. Vorher liegen oft Tage, in denen sich der Angriff bemerken und stoppen lässt.*

Viele Gruppen kopieren die Daten, bevor sie verschlüsseln, und drohen zusätzlich mit der Veröffentlichung. Eine Datensicherung rettet dann den Betrieb, aber nicht die Vertraulichkeit.

Eine jüngere Masche heißt **ClickFix**. Eine Website behauptet, etwas sei defekt oder du müsstest beweisen, dass du ein Mensch bist. Dazu sollst du eine Tastenkombination drücken und etwas einfügen. Eingefügt wird ein Befehl, den die Seite vorher in die Zwischenablage gelegt hat, und du startest die Schadsoftware selbst. Weil ein Mensch den Befehl eingibt, rutscht der Angriff durch manchen automatischen Schutz [4]. Die Regel dagegen ist kurz: *Keine echte Website verlangt, dass du einen Befehl einfügst.*

**Woran du es merkst:** Der Virenschutz meldet sich oder ist plötzlich abgeschaltet. Ein Rechner spricht nachts mit unbekannten Zielen. Viele Dateien ändern sich in kurzer Zeit.

**Was schützt:** Benutzer ohne Administratorrechte, enge Schreibrechte auf dem gemeinsamen Laufwerk und gesperrte Makros (Kapitel @workplaces), getrennte Zonen (Kapitel @planning-firewalls) und eine Datensicherung, die der Angreifer nicht löschen kann (Kapitel @office-backup).

## Angriffe auf Konten {#attacks-on-accounts}

Mit einem gültigen Passwort ist ein Einbruch eine normale Anmeldung. Angreifer kommen auf drei Arten daran, ohne jemanden zu fragen.

![Drei Muster nebeneinander: viele Passwörter für ein Konto, ein Passwort für viele Konten, gestohlene Paare auf einer anderen Website](../images/password-attacks.de.svg)

*Abbildung: Dieselbe Anmeldeseite, drei Muster. Eine Sperre nach zehn Fehlversuchen stoppt nur das linke.*

- **Brute Force** heißt „rohe Gewalt“. Ein Programm probiert Passwörter der Reihe nach durch. Meist beginnt es mit Listen beliebter Passwörter, denn alle Kombinationen durchzugehen dauert länger.
- **Password Spraying** dreht das um: *ein* verbreitetes Passwort, probiert bei *vielen* Konten. Jedes Konto sieht nur einen Fehlversuch, und keine Sperre greift.
- **Credential Stuffing** rät gar nicht. Es benutzt Paare aus Name und Passwort, die bei einem *anderen* Dienst gestohlen wurden, und probiert sie bei dir [5]. Es gelingt genau dann, wenn jemand ein Passwort zweimal verwendet hat.

### Vor der Tür oder zu Hause

Ob Durchprobieren gelingt, hängt davon ab, *wo* es geschieht. An einer Anmeldeseite bestimmst du das Tempo. Hat der Angreifer dagegen die Datenbank mit den Hashes gestohlen (Abschnitt @storing-passwords) oder eine WLAN-Anmeldung mit WPA2 aufgezeichnet (Abschnitt @protecting-the-radio-link), rechnet er auf eigenen Geräten, und niemand bremst ihn. Bei einem Passwort aus acht Kleinbuchstaben und Ziffern gibt es 36⁸ Möglichkeiten, rund 2,8 Billionen:

| Wo wird probiert? | Angenommenes Tempo | Dauer für alle Möglichkeiten |
|---|---|---|
| An der Anmeldeseite, mit Bremse | 10 Versuche je Minute | rund 540.000 Jahre |
| Gestohlener Hash, schnelles Verfahren | 10 Milliarden je Sekunde | knapp 5 Minuten |
| Gestohlener Hash, langsames Verfahren | 1.000 je Sekunde | rund 90 Jahre |

Mit jedem weiteren Zeichen dauert es 36-mal so lange. Deshalb schlägt Länge die Sonderzeichen. Die Tabelle gilt nur für zufällige Passwörter: `sommer26` findet jedes Programm, das mit Wörtern und Jahreszahlen anfängt.

**Woran du es merkst:** an vielen Fehlversuchen bei einem Konto, beim Spraying an einzelnen Fehlversuchen bei vielen Konten. Beim Credential Stuffing siehst du viele unbekannte Benutzernamen und dazwischen vereinzelte Erfolge.

**Was schützt:** ein zweiter Faktor, gegen alle drei Muster zugleich. OWASP nennt ihn mit Abstand die beste Abwehr [5]. Dazu kommt ein eigenes Passwort je Dienst. SSH nimmt am besten gar keine Passwörter an (Abschnitt @ssh-remote-access-with-a-key). Die Bremse für zu viele Verbindungen baust du in Abschnitt @acting-tables-and-limits, den Alarm in Kapitel @monitoring.

## Angriffe auf den Weg {#attacks-on-the-path}

Beim Man-in-the-Middle-Angriff aus Abschnitt @tls-how-does-the-browser-know-who-it-is-talking-to sitzt jemand zwischen zwei Seiten und gibt sich jeder gegenüber als die andere aus. Er kann mitlesen und verändern.

![Oben die gedachte direkte Verbindung, unten der Umweg über den Angreifer, dazu das Ergebnis mit und ohne geprüftes Zertifikat](../images/mitm.de.svg)

*Abbildung: Der Angreifer braucht zwei Dinge: einen Platz in der Mitte und ein Opfer, das die Gegenseite nicht prüft.*

Offen blieb in Kapitel @cryptography, wie er in die Mitte *kommt*. Dafür gibt es drei verbreitete Wege. Alle beruhen darauf, dass Rechner einer Auskunft glauben, die sie nicht prüfen.

### ARP-Spoofing: die falsche Hausnummer im eigenen Netz

Innerhalb eines Netzes braucht ein Rechner zur IP-Adresse des Nachbarn dessen Hardwareadresse. Er ruft deshalb in die Runde: „Wer hat 192.168.10.1?“ Das zugehörige Protokoll heißt **ARP** (Address Resolution Protocol). Wer antwortet, dem wird geglaubt, denn ARP kennt keine Unterschrift. Beim **ARP-Spoofing** antwortet der Angreifer ungefragt: „Die 192.168.10.1 bin ich.“

![Links die richtige Zuordnung zur Firewall, rechts die gefälschte Antwort, die den Verkehr zum Angreifer lenkt](../images/arp-spoofing.de.svg)

*Abbildung: Eine einzige falsche Zuordnung genügt, und der gesamte Verkehr ins Internet nimmt den Umweg.*

Der Angreifer muss dafür schon *im selben Netz* sein, etwa als Gast im WLAN oder auf einem übernommenen Rechner. Über eine Firewall hinweg funktioniert es nicht, weil ARP das eigene Netz nie verlässt.

**Woran du es merkst:** Die Hardwareadresse des Gateways ändert sich, obwohl niemand ein Gerät getauscht hat. Oder zwei IP-Adressen haben plötzlich dieselbe. Nachsehen kannst du mit einem Befehl, auf Linux mit diesem, auf Windows und macOS mit `arp -a`:

```console {on="Debian 13"}
$ ip neigh show 192.168.10.1
192.168.10.1 dev ens18 lladdr 3c:37:12:5a:0e:91 REACHABLE
```

**Was schützt:** Verschlüsselung mit geprüfter Gegenseite macht den Platz in der Mitte wertlos. Zonen halten Fremde aus dem Netz der Arbeitsplätze heraus (Kapitel @planning-firewalls und @wifi). Größere Switches können falsche Antworten verwerfen. Die Funktionen heißen *DHCP Snooping* und *Dynamic ARP Inspection* [6]. DHCP (Dynamic Host Configuration Protocol) verteilt in vielen Netzen die Adressen und nennt jedem Rechner sein Gateway. Auch diese Antworten lassen sich fälschen.

### DNS-Spoofing: das falsche Telefonbuch

DNS übersetzt Namen in Adressen. Beim **DNS-Spoofing** bekommt der Rechner eine falsche Übersetzung und geht ahnungslos zur falschen Adresse. In der Adresszeile steht dabei der *richtige* Name.

![Drei Stellen, an denen die Antwort auf eine DNS-Frage verfälscht werden kann: Einstellung im Router, Antwort unterwegs, Eintrag beim Anbieter der Domain](../images/dns-spoofing.de.svg)

*Abbildung: Die Frage ist harmlos, die Antwort kann an drei Stellen verfälscht werden.*

- **Die Einstellung ist verändert.** Wer in den Router hineinkommt, trägt dort einen eigenen DNS-Server ein. Ein ab Werk gesetztes Passwort genügt dafür.
- **Die Antwort ist gefälscht.** Der Namensserver nimmt die erste Antwort an, die zu seiner Frage passt. Fälscher müssen schneller sein und unter anderem Kennnummer und Port treffen. Deshalb wählen Namensserver beides zufällig [7].
- **Der Eintrag selbst ist falsch,** weil jemand das Konto beim Verwalter der Domain übernommen hat. Dann bekommen *alle* die falsche Auskunft (Abschnitt @accounts-outside-the-house).

**Woran du es merkst:** an einer Zertifikatswarnung auf einer Seite, die gestern noch in Ordnung war. Zwei verschiedene Namensserver geben unterschiedliche Antworten. Das allein beweist noch nichts, denn große Anbieter verteilen ihre Besucher absichtlich.

**Was schützt:** Das Zertifikat deckt den Schwindel auf, denn für den richtigen Namen bekommt der Angreifer in den ersten beiden Fällen normalerweise keines. Im dritten Fall schon: Wer die Domain beherrscht, kann sich ein gültiges ausstellen lassen. Dagegen hilft ein zweiter Faktor für das Domainkonto. **DNSSEC** (DNS Security Extensions) ergänzt DNS um digitale Signaturen, sodass ein prüfender Namensserver die Fälschung unterwegs erkennt. Beide Seiten müssen es eingerichtet haben. Wie du deine Domain signierst, steht in Abschnitt @email-technology-and-one-rule-for-people, wie dein eigener Namensserver prüft, in Abschnitt @from-the-lab-to-the-real-line.

### Der falsche Zugangspunkt

Im Funk ist es am einfachsten. Der Angreifer spannt ein WLAN mit einem bekannten Namen auf (evil twin), und Geräte verbinden sich oft von selbst.

![Zwei WLANs mit demselben Namen, der Laptop wählt das stärkere Signal des Angreifers](../images/evil-twin.de.svg)

*Abbildung: Ein Netzname ist kein Ausweis. Das Gerät sieht zweimal denselben Namen und nimmt das stärkere Signal.*

**Woran du es merkst und was schützt,** steht in Abschnitt @attacks-understand-notice-prevent. Unterwegs gilt: In einem fremden WLAN schützt dich HTTPS, wenn du Warnungen ernst nimmst, oder ein VPN ins Büro (Abschnitt @into-the-office-from-outside).

> **Merksatz:** Du kannst nicht verhindern, dass jemand in der Mitte sitzt. Du kannst dafür sorgen, dass es ihm nichts nützt: verschlüsseln *und* die Gegenseite prüfen.

## Angriffe auf Programme {#attacks-on-programs}

Ein Programm erwartet eine bestimmte Eingabe und bekommt eine andere. Behandelt es sie falsch, tut es Dinge, die niemand vorgesehen hat. Pufferüberlauf und Injection sind Spielarten dieses einen Fehlers. Beim Zugriff nach Freigabe und beim Wettlauf geht es um die Zeit: Etwas stimmte eben noch und stimmt jetzt nicht mehr.

### Pufferüberlauf

Ein Programm legt Eingaben in einem Speicherbereich fester Größe ab, dem Puffer. Bei einem **Pufferüberlauf** (buffer overflow) ist die Eingabe länger als der Platz, und das Programm prüft das nicht. Der Rest überschreibt, was im Speicher dahinter liegt.

![Speicher als Reihe von Kästchen: oben passt der Name, unten läuft er über und überschreibt Schutzwert und Rücksprungadresse](../images/buffer-overflow.de.svg)

*Abbildung: Wie ein Formular mit acht Kästchen, bei dem jemand einfach auf dem Nachbarfeld weiterschreibt. Dort steht, wo das Programm weitermachen soll.*

Dahinter liegen Daten, mit denen das Programm sich selbst steuert, zum Beispiel die Adresse, an der es gleich weiterarbeitet. Meist stürzt es bei einem Überlauf ab. Ein Angreifer wählt die Eingabe so, dass es *nicht* abstürzt, sondern Befehle ausführt, die er bestimmt. Er arbeitet dann mit den Rechten des Programms. Aus einer Schwachstelle in einem Netzwerkdienst wird so ein Zugang von außen, ganz ohne Passwort.

Betroffen sind vor allem Programme in C und C++, wo sich das Programm selbst um die Grenzen kümmern muss. Hier ist der Fehler in einer Zeile, darunter die Korrektur:

```c {on="C"}
char name[8];

strcpy(name, input);                           /* wrong: copies without a limit */
snprintf(name, sizeof name, "%s", input);      /* right: stops in time */
```

Heutige Compiler legen einen zufälligen Schutzwert (stack canary) hinter den Puffer und prüfen ihn vor dem Rücksprung (return). Ist er verändert, beendet sich das Programm lieber, als dem Angreifer zu gehorchen. Ein Versuch mit dem falschen Code und einem zu langen Namen endet so:

```console {on="Debian 13, GCC"}
$ ./greeting Jonas
Hello Jonas
$ ./greeting Jonas-from-the-planning-office
*** stack smashing detected ***: terminated
```

Der Fehler ist damit noch da, aber statt eines Einbruchs gibt es nur einen Absturz. Sprachen wie Python, Java, Go und Rust prüfen die Grenzen im Normalfall von selbst. Verschwunden ist das Problem trotzdem nicht: In der Liste der 25 gefährlichsten Schwächen von 2025 steht das Schreiben außerhalb der Grenzen auf Platz 5, und drei Arten des Pufferüberlaufs folgen auf den Plätzen 11, 14 und 16 [8].

**Woran du es merkst:** Ein Dienst stürzt wiederholt ab oder startet eine Kommandozeile, was er sonst nie tut. In Warnmeldungen steht „buffer overflow“, „out-of-bounds write“ oder „memory corruption“.

**Was schützt:** Du reparierst den Fehler nicht selbst, das tut der Hersteller. Deine Mittel sind Updates (Kapitel @vulnerabilities), wenige erreichbare Dienste und Dienste ohne Administratorrechte (Kapitel @hardening-servers). Auch die Wahl des Systems zählt: OpenBSD schaltet Schutzwerte, zufällige Speicheradressen (address space layout randomization, ASLR) und die Trennung von beschreibbarem und ausführbarem Speicher (W^X, „write xor execute“) ab Werk ein [9].

### Zugriff nach Freigabe

Ein Programm leiht sich ein Stück Speicher, gibt es zurück und sieht später noch einmal unter der alten Adresse nach. Inzwischen kann dort etwas anderes liegen. Dieser Fehler heißt **Zugriff nach Freigabe** (use after free). Es ist wie mit einem Hotelschlüssel, den bei der Abreise niemand zurückverlangt hat: Das Zimmer bekommt der nächste Gast, und der alte Schlüssel passt noch.

![Drei Zustände derselben Stelle im Speicher: Die Rolle guest zieht ein, der Platz wird zurückgegeben, der Text eines Fremden zieht ein, und die alte Adresse führt noch immer dorthin](../images/use-after-free.de.svg)

*Abbildung: Die Adresse bleibt, der Gast wechselt. Das Programm meint die Rolle zu lesen und liest, was jemand anderes dort abgelegt hat.*

Zum Angriff wird das, wenn der Angreifer bestimmt, wer als Nächstes einzieht. In diesem Beispiel merkt sich das Programm die Rolle eines Benutzers. Nach dem Abmelden speichert es einen Text von außen:

```c {on="C"}
char *role = malloc(16);
strcpy(role, "guest");
free(role);                          /* signed out, the memory is given back */

char *note = malloc(16);
strcpy(note, "admin");               /* a text that a stranger has typed in */

printf("role: %s\n", role);          /* wrong: the old address */
```

Beim Start gibt das Programm aus:

```console {on="Debian 13, GCC"}
$ ./role
role: admin
```

Nichts ist abgestürzt, und keine Grenze wurde überschritten. Deshalb bemerkt der Schutzwert aus dem vorigen Abschnitt nichts davon. Für Entwickler gibt es Prüfwerkzeuge, die einen solchen Zugriff im laufenden Programm melden. In Sprachen, die den Speicher selbst verwalten, etwa Python, Java und Go, kann der Fehler im Normalfall nicht vorkommen. Rust lehnt ihn schon beim Übersetzen ab, außer in Teilen, die als `unsafe` markiert sind.

In der eben genannten Liste steht der Zugriff nach Freigabe auf Platz 7. Zählt man nur die Schwachstellen daraus, die nachweislich ausgenutzt werden, kommt er auf Platz 2, noch vor dem Schreiben außerhalb der Grenzen [12]. Oft trifft es Browser und Betriebssystemkerne, denn sie sind groß, in C und C++ geschrieben und verarbeiten ständig fremde Daten.

**Woran du es merkst:** Kaum, manchmal an einem Absturz. In Warnmeldungen steht „use after free“ oder allgemeiner „memory corruption“.

**Was schützt:** Dasselbe wie beim Pufferüberlauf, allem voran das Update. Starte das Programm danach neu, denn ein Browser, der seit drei Wochen offen ist, ist noch der alte. Wer programmiert, findet beide Fehler zum Ausprobieren, samt den Werkzeugen, die sie bemerken, im Kapitel ["Memory: where the data lives"](https://github.com/rbe/software-development-book/blob/main/chapters/memory/content/memory.md) in *Art of Coding*, unserem Buch über Softwareentwicklung (auf Englisch).

### Eingaben, die zu Befehlen werden

Webanwendungen setzen aus Eingaben Befehle zusammen. Trennt das Programm beides nicht sauber, liest es die Eingabe als Teil des Befehls.

![Links trifft eine Eingabe als Befehl auf die Datenbank, rechts trifft ein Kommentar als Programmcode auf die Browser anderer Besucher](../images/injection.de.svg)

*Abbildung: Derselbe Fehler, zwei Opfer. Links gehorcht die Datenbank des Betreibers, rechts der Browser eines Besuchers.*

- Bei der *Injection* gibt jemand in ein Suchfeld ein Stück Datenbankbefehl ein, meist in SQL (Structured Query Language), der Sprache vieler Datenbanken, und die Datenbank führt es aus. So lassen sich fremde Daten lesen oder ändern.
- Beim *Cross-Site-Scripting* (XSS) hinterlässt jemand Programmcode, etwa in einem Kommentar. Er läuft im Browser aller, die die Seite später öffnen, und handelt dort in ihrem Namen.

Zwei Verwandte schieben keinen Befehl unter, sondern eine Anfrage. Bei *CSRF* (cross-site request forgery) nutzt eine fremde Website aus, dass du in einer anderen Anwendung gerade angemeldet bist. Bei *SSRF* (server-side request forgery) ruft ein Server für den Angreifer eine interne Adresse ab.

Injection und XSS führen die eben genannte Liste an, XSS auf Platz 1 und SQL-Injection auf Platz 2 [8].

**Woran du es merkst:** Fehlermeldungen der Datenbank erscheinen auf der Website. Im Protokoll des Webservers stehen Anfragen mit Anführungszeichen und Befehlswörtern.

**Was schützt:** Befehl und Daten getrennt übergeben, Ausgaben entschärfen. Die Kapitel @owasp und @untrusted-input zeigen beides an Beispielen. Benutzt du nur fertige Anwendungen, sind Updates dein Mittel.

### Schneller als die Prüfung

Ein Programm prüft etwas und handelt dann nach der Antwort. Dazwischen vergeht ein Augenblick. Ändert jemand genau dann die Lage, war die Prüfung richtig, und die Handlung ist trotzdem falsch. Das ist ein **Wettlauf** (race condition): Das Ergebnis hängt davon ab, wer schneller ist. Der Sonderfall „geprüft, dann geändert, dann benutzt“ heißt TOCTOU (time of check to time of use).

![Zwei Klicks auf denselben Gutschein: Beide fragen, bevor einer ihn eingelöst hat, beide bekommen ein Ja, und der Gutschein gilt zweimal](../images/race.de.svg)

*Abbildung: Jeder einzelne Schritt ist richtig. Der Fehler steckt in der Lücke zwischen Fragen und Einlösen.*

| Wo | Geprüft | Getan | Was dazwischenkommt |
|---|---|---|---|
| Webshop (Abschnitt @the-ten-risks) | Ist der Gutschein unbenutzt? | einlösen | ein zweiter Klick |
| Skript (Abschnitt @errors-that-simply-carry-on) | Ist der Name in `/tmp` frei? | Datei schreiben | eine fremde Datei mit diesem Namen |
| Container (Abschnitt @tightening-containers) | Ist das die harmlose Datei? | einbinden | ein Verweis auf eine andere Datei |

**Woran du es merkst:** Etwas ist zweimal geschehen, das nur einmal geschehen darf, und niemand kann es wiederholen. Testet einer allein, zeigt es sich fast nie. In Warnmeldungen steht „race condition“ oder „TOCTOU“.

**Was schützt:** Bei fertigen Programmen das Update. Bei eigenen gehören Prüfen und Handeln in einen einzigen Schritt, in den niemand hineinkommt. Je ein Beispiel zeigen die Abschnitte @the-ten-risks und @errors-that-simply-carry-on.

### Zero-Day: die Lücke ohne Korrektur

Eine **Zero-Day-Lücke** (zero-day) wird ausgenutzt, bevor es eine Korrektur (patch) gibt. Der Hersteller hatte null Tage Zeit. Der Name beschreibt also einen Zeitpunkt. Dahinter kann jeder Fehler stecken, auch ein Pufferüberlauf.

![Zeitachse: Lücke entsteht, wird ausgenutzt, Korrektur erscheint, Korrektur wird eingespielt. Vor der Korrektur Zero-Day, danach hausgemachte Lücke](../images/zero-day.de.svg)

*Abbildung: Den gelben Abschnitt bestimmt der Hersteller, den roten du.*

Zero-Day klingt nach dem Schlimmsten, was passieren kann. In den meisten Netzen ist der rote Abschnitt das größere Problem. Sobald eine Korrektur erscheint, können Angreifer nachlesen, was sie behebt, und nach allen suchen, die sie noch nicht eingespielt haben. Von den nachweislich ausgenutzten Schwachstellen hatten die Organisationen im DBIR 2026 nur 26 Prozent vollständig behoben. Bis zur vollständigen Behebung vergingen im Median 43 Tage [3].

**Woran du es merkst:** an der Lücke selbst gar nicht, denn niemand kennt sie. Auffallen können die Folgen: neue Prozesse, neue Konten, ungewohnte Verbindungen nach außen (Kapitel @monitoring).

**Was schützt:** im gelben Abschnitt alles, was keine Kenntnis der Lücke voraussetzt. Ein Dienst, der nicht erreichbar ist, lässt sich nicht angreifen. Ein Webserver in der DMZ, der nicht ins LAN darf, begrenzt den Schaden (Kapitel @planning-firewalls). Im roten Abschnitt hilft der Updateplan aus Kapitel @vulnerabilities.

### Der Umweg über den Lieferanten

Statt hundert Firmen anzugreifen, genügt es, das Programm zu verändern, das alle hundert benutzen. Bei einem Angriff auf die *Lieferkette* (supply chain attack) kommt der Schadcode mit einem Update, einem Programmbaustein oder über den Fernzugang eines Dienstleisters.

![Ein veränderter Baustein gelangt über den Hersteller und das normale Update zu vielen Kunden](../images/supply-chain.de.svg)

*Abbildung: Das Update ist echt, der Absender stimmt, die Signatur auch. Verändert wurde das Programm davor.*

Ein bekannter Fall ist `xz`, ein kleines Programm zum Komprimieren, das in vielen Linux-Systemen steckt. Im März 2024 fiel auf, dass in den Paketen des Projekts ab Version 5.6.0 Schadcode versteckt war [10]. Entdeckt wurde er, bevor er die stabile Ausgabe von Debian erreichte.

**Woran du es merkst:** meist aus den Nachrichten oder vom Hersteller. Deshalb musst du wissen, welche Programme bei dir laufen.

**Was schützt:** ein Bestandsverzeichnis (Kapitel @nmap), wenige Programme, nur Quellen, denen du vertraust, und Dienstleister (Kapitel @visitors-and-providers), die nur dort hineindürfen, wo sie arbeiten. Mehr dazu steht in Abschnitt @the-ten-risks.

## Angriffe auf die Erreichbarkeit {#attacks-on-availability}

Bei einem **Denial of Service** (DoS, wörtlich „Dienstverweigerung“) will niemand hinein. Der Angreifer sorgt dafür, dass auch sonst keiner mehr hineinkommt. Kommt die Last von vielen Rechnern zugleich, heißt der Angriff **DDoS** (distributed denial of service). Die Rechner gehören meist ahnungslosen Leuten: schlecht gesicherte Kameras, Router und PCs, die jemand übernommen und zu einem **Botnetz** zusammengeschaltet hat.

![Ein Angreifer steuert ein Botnetz, dessen Anfragen die Leitung füllen, sodass die Kundin den Server nicht mehr erreicht](../images/ddos.de.svg)

*Abbildung: Der Engpass ist die Leitung. Was die Firewall dahinter verwirft, hat den Platz schon verbraucht.*

| Was wird überlastet? | Wie? | Wer kann helfen? |
|---|---|---|
| Die Leitung | schiere Menge an Daten | nur der Anbieter *vor* deiner Leitung |
| Firewall oder Betriebssystem | sehr viele halb geöffnete Verbindungen | du, mit Verbindungsgrenzen und aktueller Software |
| Die Anwendung | wenige, aber teure Anfragen, etwa eine Suche über alles | du, mit Zwischenspeicher und Grenzen je Besucher |

Eine Spielart nutzt fremde Server als Verstärker (amplification attack). Der Angreifer schickt kleine Anfragen mit *deiner* Absenderadresse an offene DNS-Server, und deren viel größere Antworten treffen dich. Das geht mit UDP, weil es keinen Verbindungsaufbau kennt. Sorge deshalb auch dafür, dass dein eigener Namensserver nur dem eigenen Netz antwortet und deine Firewall keine gefälschten Absender hinauslässt (Kapitel @setting-up-pf). Damit bist du wenigstens nicht Teil des Problems.

**Woran du es merkst:** Von außen ist nichts erreichbar, die Leitung ist voll, der Server selbst langweilt sich vielleicht. Prüfe zuerst die harmlosen Gründe: ein Bagger, ein Fehler beim Anbieter, eine Erwähnung im Fernsehen.

**Was schützt:** Vorbereitung. Frage deinen Anbieter, was er bei einem Angriff tut und wen du nachts anrufst. Bei einer überlasteten Leitung geht es ohne ihn nicht [11]. Die Website eines kleinen Büros gehört zu einem Hoster, der solche Filter schon hat. Für ein Büro ohne eigene öffentliche Dienste ist DDoS ein kleines Risiko.

## Angriffe kommen selten allein {#attacks-rarely-come-alone}

Die elf Wörter im Fragebogen klingen wie elf getrennte Gefahren. In echten Vorfällen folgt eine auf die andere. Der Angriff auf die Berliner Hochschule für Technik, den Kapitel @university-network nacherzählt, begann mit einem erbeuteten Konto. Dann kamen Standardpasswörter, dann dasselbe Passwort auf drei Servern, und am Ende stand die Erpressungssoftware. Kein Schritt war für sich genommen raffiniert.

Für dich hat das eine gute Seite. Du musst nicht jeden Angriff an der ersten Stelle stoppen. Wenige Maßnahmen wirken gegen viele Namen auf der Liste:

| Maßnahme | Wirkt gegen | Kapitel |
|---|---|---|
| Zweiter Faktor, am besten ein Sicherheitsschlüssel | Phishing, Brute Force, Spraying, Credential Stuffing | @cryptography, @office-cloud |
| Updates nach Plan | Pufferüberlauf, Zugriff nach Freigabe, Injection und XSS in fertigen Programmen, fast alles nach dem Tag der Korrektur | @vulnerabilities |
| Verschlüsselung mit geprüfter Gegenseite | Man-in-the-Middle, ARP- und DNS-Spoofing, falsches WLAN | @cryptography, @wifi |
| Zonen und wenige offene Dienste | Ausbreitung, Zero-Day, ARP-Spoofing durch Gäste | @planning-firewalls bis @running-pf, @university-network |
| Wenige Rechte | Schadsoftware, Erpressung, Folgen jeder Schwachstelle | @workplaces, @hardening-servers, @central-login |
| Getrennte Datensicherung | Erpressung, auch Defekte und Versehen | @office-backup, @server-backup |
| Rückrufregel | Chef-Betrug, falsche Kontonummern | @workplaces |
| Absprache mit dem Anbieter | DDoS | @attacks-on-availability |

Am Ende des Nachmittags schickt Jonas den Fragebogen zurück. In den leeren Kästchen steht jetzt ein Satz, bei Zero-Day zum Beispiel: „Verhindern können wir sie nicht. Der Webserver steht in einer eigenen Zone und erreicht das Büronetz nicht.“ Der Auftraggeber ruft an und fragt, ob er diese Formulierung übernehmen darf.

## Übung: Die Liste für dein Netz

**Teil A: Welcher Angriff ist das? (20 Minuten).** Ordne jedem Fall einen Angriff zu, nenne das verletzte Schutzziel aus Abschnitt @what-to-protect-the-security-objectives und eine Maßnahme, die ihn aufgehalten hätte.

1. In einer Nacht scheitert bei 180 Konten je eine Anmeldung. Bei einem gelingt sie.
2. Der Browser warnt im Hotel-WLAN vor dem Zertifikat des Mailanbieters. Zu Hause kam diese Warnung nie.
3. Der Webshop ist seit einer Stunde nicht erreichbar. Der Server hat kaum etwas zu tun.
4. Eine Kollegin sollte auf einer Website „zur Prüfung“ die Tasten Windows und R drücken und etwas einfügen. Seitdem ist der Virenschutz aus.
5. Ein Dienst auf dem Server stürzt seit gestern alle paar Minuten ab. Der Hersteller hat vor zwei Wochen ein Update veröffentlicht: „fixes out-of-bounds write“.
6. Jemand liest Miras Mails mit. Ihr Passwort war lang und zufällig, aber dasselbe wie in einem Forum, das im Frühjahr gehackt wurde.
7. Der Hersteller deines Browsers hat heute Morgen ein Update veröffentlicht: „Use after free beim Anzeigen von Seiten. Uns ist bekannt, dass die Lücke ausgenutzt wird.“

**Teil B: Wer ist mein Gateway? (15 Minuten).** Du hältst den Normalzustand fest, an dem du ARP-Spoofing erkennen würdest. Finde zuerst mit Frage 2 aus Abschnitt @four-questions-four-systems die Adresse deines Routers heraus. Schreibe auf, welche beiden Werte gleich sein müssen. Frage dann die Hardwareadresse ab, die sich dein Rechner gemerkt hat. Setze für `ROUTER` die Adresse ein:

| System | Befehl |
|---|---|
| Linux | `ping -c 1 ROUTER`, dann `ip neigh show ROUTER` |
| Windows | `ping -n 1 ROUTER`, dann `arp -a ROUTER` |
| macOS | `ping -c 1 ROUTER`, dann `arp -n ROUTER` |

Die richtige Adresse steht meist auf dem Aufkleber des Routers oder in seiner Weboberfläche, oft unter *Netzwerk* oder *Übersicht*. Hebe beide Werte mit Datum auf.

**Teil C: Mehrfach verwendet? (20 Minuten).** Nimm die fünf Konten, die dir am wichtigsten sind, das Postfach zuerst. Hat jedes ein eigenes Passwort und einen zweiten Faktor? Viele Passwortmanager melden mehrfach verwendete und bekannt gewordene Passwörter von selbst. Ändere, was auffällt.

**Teil D: Deine Liste (45 Minuten).** Fülle für dein Netz diese Tabelle aus. Eine Maßnahme zählt nur mit einem Nachweis und einem Datum:

```text
| Angriff           | Wo bei uns? | Was stoppt ihn? | Nachweis, Datum | Anzeichen |
|-------------------|-------------|-----------------|-----------------|-----------|
| Phishing          |             |                 |                 |           |
| Erpressung        |             |                 |                 |           |
| Passwortangriffe  |             |                 |                 |           |
| Man-in-the-Middle |             |                 |                 |           |
| Schwachstellen    |             |                 |                 |           |
| Lieferkette       |             |                 |                 |           |
| DDoS              |             |                 |                 |           |
```

Übertrage die leeren Felder als Risiken in deine Liste aus Kapitel @risks.

<details>
<summary>Lösungshinweise</summary>

**Teil A:**

1. Password Spraying. Verletzt ist die Vertraulichkeit, sobald die eine Anmeldung gelingt. Ein zweiter Faktor hätte genügt.
2. Vermutlich jemand in der Mitte, etwa ein falscher Zugangspunkt. Manche Hotels fangen Verbindungen auch nur für ihre Anmeldeseite ab. In beiden Fällen gilt: abbrechen, nicht wegklicken. Bedroht sind Vertraulichkeit und Integrität.
3. Denkbar ist ein DDoS-Angriff auf die Leitung. Ein Fehler beim Anbieter sieht genauso aus. Verletzt ist die Verfügbarkeit. Aufhalten kann es nur jemand vor deiner Leitung.
4. ClickFix. Der abgeschaltete Virenschutz spricht dafür, dass Schadsoftware läuft, also sind alle Schutzziele betroffen. Der Rechner gehört vom Netz. Aufgehalten hätte es die Regel, nie einen Befehl aus einer Website einzufügen, und den Schaden begrenzt ein Konto ohne Administratorrechte.
5. Möglicherweise versucht jemand, einen Speicherfehler auszunutzen, und scheitert bisher. Mit dem Update wäre es kein Thema mehr. Es ist *kein* Zero-Day, denn die Korrektur gibt es seit zwei Wochen.
6. Credential Stuffing. Länge hilft nicht, wenn das Passwort anderswo gestohlen wird. Verletzt ist die Vertraulichkeit. Ein eigenes Passwort je Dienst oder ein zweiter Faktor hätte es verhindert.
7. Ein Speicherfehler, und bis heute Morgen ein Zero-Day. Eine präparierte Website genügt, um fremde Befehle mit den Rechten des Browsers auszuführen. Bedroht sind also alle Schutzziele. Vor dem Update hätten nur wenige Rechte den Schaden begrenzt. Jetzt hält ihn das Update auf, aber erst, wenn der Browser neu gestartet ist.

**Teil B:** Die gemerkte Adresse muss eine derjenigen sein, die dem Router gehören. Viele Router haben mehrere, je eine für Kabel, WLAN und Internetanschluss, und sie unterscheiden sich oft nur in der letzten Stelle. Weicht der Wert ganz ab, sieh nach, ob ein zweites Gerät dazwischensteht, etwa ein Funkverstärker. Sieh auf dem Aufkleber nach und nicht nur in der Weboberfläche. Sitzt wirklich jemand in der Mitte, fragst du über das Netz womöglich genau den, dem du misstraust.

**Teil D:** Beim Planungsbüro bliebe das Feld „Nachweis, Datum“ in mehreren Zeilen leer. Das ist an dieser Stelle des Buchs der erwartete Zustand. Ein Feld, in dem nur „Firewall“ steht, prüfe besonders genau: Welche der fünf Stellen aus Abbildung @points-of-attack deckt sie ab?

</details>

### So prüfst du deine Lösung

- In Teil A hast du zu jedem Fall Angriff, Schutzziel und Maßnahme genannt, bevor du nachgesehen hast.
- Die Hardwareadresse deines Gateways steht mit Datum in deinen Unterlagen und stimmt mit der des Geräts überein.
- Deine fünf wichtigsten Konten haben verschiedene Passwörter und einen zweiten Faktor, oder die fehlenden stehen mit Termin auf der Liste.
- Jede Maßnahme in Teil D hat einen Nachweis. Alles andere ist ein Risiko in deiner Liste.

## Zusammenfassung

- Angriffe setzen an fünf Stellen an: Mensch, Konto, Weg, Programm, Erreichbarkeit.
- Phishing scheitert an einer Anmeldung, die den Namen der Website prüft.
- Gegen Brute Force, Spraying und Credential Stuffing hilft ein zweiter Faktor. Ein eigenes Passwort je Dienst nimmt dem dritten die Grundlage.
- ARP-Spoofing, DNS-Spoofing und falsche Zugangspunkte bringen jemanden in die Mitte. Verschlüsselung mit geprüfter Gegenseite macht diesen Platz wertlos.
- Pufferüberlauf und Injection haben dieselbe Ursache: Eine Eingabe wird nicht geprüft oder nicht vom Befehl getrennt.
- Zugriff nach Freigabe und Wettlauf sind Fehler in der Zeit. Jeder einzelne Schritt sieht richtig aus, deshalb findet sie niemand durch bloßes Ausprobieren.
- Zero-Day beschreibt einen Zeitpunkt. Häufiger schadet die Lücke, für die es längst eine Korrektur gibt.
- Gegen eine volle Leitung hilft nur, wer davor sitzt.

### Kontrollfragen

1. Warum hält eine Firewall, die eingehende Verbindungen sperrt, weder Phishing noch Erpressungssoftware auf?
2. Ein Konto wird nach fünf Fehlversuchen gesperrt. Gegen welches der drei Muster aus Abschnitt @attacks-on-accounts hilft das nicht, und warum?
3. Kann jemand aus dem Internet ARP-Spoofing in deinem LAN betreiben?
4. In der Adresszeile steht der richtige Name, das Zertifikat ist gültig. Bei welcher Art von DNS-Spoofing kann die Seite trotzdem falsch sein?
5. Ein Hersteller veröffentlicht heute die Korrektur für eine Zero-Day-Lücke. Wird es dadurch für dich sicherer oder gefährlicher?
6. Deine Firewall verwirft alle Pakete eines DDoS-Angriffs. Warum ist deine Website trotzdem nicht erreichbar?

<details>
<summary>Antworten</summary>

1. Beide kommen über erlaubte Wege: Die E-Mail soll hereinkommen, und die Verbindung zur falschen Seite baut das Opfer selbst von innen auf.
2. Gegen Password Spraying, denn jedes Konto sieht nur einen Fehlversuch. Auch Credential Stuffing läuft darunter hindurch, weil es je Konto nur ein Paar probiert.
3. Nicht direkt. ARP verlässt das eigene Netz nicht. Hat er aber einen Rechner im LAN übernommen, kann er es von dort aus tun.
4. Wenn jemand das Konto beim Verwalter der Domain übernommen hat. Dann kann er den Eintrag ändern und sich ein gültiges Zertifikat ausstellen lassen.
5. Beides. Mit dem Update bist du geschützt. Ohne das Update wächst die Gefahr, denn jetzt kann jeder nachlesen, was behoben wurde.
6. Die Pakete haben die Leitung schon gefüllt, bevor die Firewall sie sieht. Für die Anfragen der Kundschaft ist kein Platz mehr.

</details>

### Neue Begriffe

Social Engineering, Schadsoftware, Erpressungssoftware, ClickFix, Brute Force, Password Spraying, Credential Stuffing, ARP, ARP-Spoofing, DNS-Spoofing, DNSSEC, Pufferüberlauf, Zugriff nach Freigabe, Wettlauf, Zero-Day-Lücke, Denial of Service, DDoS, Botnetz. Kurze Erklärungen stehen im Glossar (Kapitel @glossary).

### Ausblick

Mehrere Angriffe dieses Kapitels verraten sich im Netzverkehr: an einer falschen Antwort, einem ungewohnten Ziel, einem Passwort im Klartext. Wie man ihn mitschneidet, zeigt in Teil @part-3 Kapitel @traffic-analysis. Vorher brauchst du etwas anderes: einen Überblick, was in deinem Netz überhaupt steht. Den verschafft dir Kapitel @nmap.

## Quellen {-}

1. Verizon: Vulnerability exploitation top breach entry point, 2026 industry-wide DBIR finds, <https://www.verizon.com/about/news/breach-industry-wide-dbir-finds>
2. BSI: Social Engineering, abgerufen am 24. Dezember 2026, <https://www.bsi.bund.de/DE/Themen/Verbraucherinnen-und-Verbraucher/Cyber-Sicherheitslage/Methoden-der-Cyber-Kriminalitaet/Social-Engineering/social-engineering_node.html>
3. Zahlen des Verizon DBIR 2026 zu Erpressungssoftware und Updates nach: Help Net Security, 20. Mai 2026, <https://helpnetsecurity.com/2026/05/20/verizon-2026-dbir-findings>
4. Microsoft: Think before you Click(Fix), Analyzing the ClickFix social engineering technique, 21. August 2025, <https://www.microsoft.com/en-us/security/blog/2025/08/21/think-before-you-clickfix-analyzing-the-clickfix-social-engineering-technique/>
5. OWASP: Credential Stuffing Prevention Cheat Sheet, <https://cheatsheetseries.owasp.org/cheatsheets/Credential_Stuffing_Prevention_Cheat_Sheet.html>
6. MITRE ATT&CK: T1557.002 ARP Cache Poisoning, <https://attack.mitre.org/techniques/T1557/002>
7. IETF: RFC 5452, Measures for Making DNS More Resilient against Forged Answers, Januar 2009, <https://datatracker.ietf.org/doc/html/rfc5452>
8. MITRE: 2025 CWE Top 25 Most Dangerous Software Weaknesses, <https://cwe.mitre.org/top25/archive/2025/2025_top25_list.html>
9. OpenBSD: Innovations, <https://www.openbsd.org/innovations.html>
10. Debian Security Tracker: CVE-2024-3094, <https://security-tracker.debian.org/tracker/CVE-2024-3094>
11. Landesamt für Sicherheit in der Informationstechnik (Bayern): Leitfaden zur Abwehr von Distributed Denial of Service (DDoS) - Angriffen, Version 1.0, 18. August 2023, <https://lsi.bayern.de/mam/aktuelles/ddos-prevention-leitfaden_v1_0.pdf>. Eine Übersicht des BSI steht unter <https://www.bsi.bund.de/DE/Themen/Unternehmen-und-Organisationen/Informationen-und-Empfehlungen/Empfehlungen-nach-Gefaehrdungen/DDoS/ddos_node.html>
12. MITRE: 2025 CWE Top 10 KEV Weaknesses, <https://cwe.mitre.org/top25/archive/2025/2025_kev_list.html>

Das Tempo in der Tabelle in Abschnitt @attacks-on-accounts ist angenommen, die Dauer daraus berechnet. Die Beispiele in der Übung sind erfunden.

<!-- translated from e1364238cacc20fe0127e3ff38676019f467ce3a -->
