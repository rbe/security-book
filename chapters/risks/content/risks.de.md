# Risiken einschätzen

**Lernziel:** Nach diesem Kapitel kannst du für dein Netz die fünf größten Risiken benennen, bewerten und nach Dringlichkeit ordnen.

**Voraussetzungen:** keine. Du brauchst nur etwas zu schreiben und etwa eine Stunde für die Übung.

## Warum eine Firewall allein nicht reicht {#why-a-firewall-alone-is-not-enough}

Ein Planungsbüro mit zwölf Beschäftigten kauft eine gute Firewall. Ein Dienstleister richtet sie ein, alle eingehenden Verbindungen sind gesperrt, der Prüfbericht ist grün. Vier Monate später sind alle Projektdateien verschlüsselt, und auf dem Bildschirm steht eine Lösegeldforderung.

Die Firewall hat dabei fehlerfrei gearbeitet. Eine Mitarbeiterin hatte einen Anhang geöffnet, der wie eine Rechnung aussah. Das Schadprogramm baute von innen eine Verbindung nach außen auf, und ausgehende Verbindungen waren erlaubt. Es fand das Netzlaufwerk, auf das alle zwölf Personen schreiben durften. Die Datensicherung lag auf demselben Laufwerk.

Das Büro ist erfunden und begleitet uns durch das ganze Buch. Der Ablauf ist dagegen alltäglich. An ihm lassen sich drei Dinge ablesen:

1. **Es gab nicht den einen Fehler.** Vier Umstände kamen zusammen: ein überzeugender Anhang, erlaubter Verkehr nach außen, zu weite Schreibrechte und eine schlecht platzierte Datensicherung. Jeder einzelne hätte den Schaden verhindern oder verkleinern können.
2. **Das gekaufte Produkt löste ein anderes Problem.** Die Firewall schützte vor Verbindungen von außen. Gefragt war Schutz vor einem Programm, das schon innen war.
3. **Niemand hat es bemerkt.** Zwischen dem Öffnen des Anhangs und der Verschlüsselung lagen mehrere Tage. In dieser Zeit hätte ein aufmerksamer Blick in die Protokolle genügt.

Sicherheit ist deshalb kein Zustand, den man einmal herstellt, und kein Gerät, das man kauft. Sie ist eine Tätigkeit, die sich wiederholt: Risiken einschätzen, Schutz einrichten, Angriffe bemerken, reagieren und daraus lernen. Diese Sicht prägt auch Bruce Schneiers Buch *Secrets and Lies*, das sich als Begleitlektüre zu diesem Kapitel eignet.

Dieses Kapitel liefert das Handwerkszeug für den ersten Schritt, das Einschätzen. Technik kommt darin kaum vor. Das ist Absicht: Wer nicht weiß, was er wovor schützen will, kann auch mit den besten Werkzeugen der folgenden Kapitel nur raten.

## Was geschützt werden soll: die Schutzziele {#what-to-protect-the-security-objectives}

„Unsere Daten sollen sicher sein“ klingt vernünftig, lässt sich aber nicht prüfen. Sicher wovor? Vor fremden Augen, vor Veränderung, vor Verlust? Die **Schutzziele** (security objectives) zerlegen den Wunsch in Eigenschaften, über die man reden kann.

| Schutzziel | Frage | Verletzung im Planungsbüro |
|---|---|---|
| **Vertraulichkeit** (confidentiality) | Wer darf es sehen? | Ein Mitbewerber liest die Kalkulation eines Angebots |
| **Integrität** (integrity) | Ist es unverändert und richtig? | In einer Rechnung steht plötzlich eine fremde Kontonummer |
| **Verfügbarkeit** (availability) | Ist es da, wenn man es braucht? | Die Projektdateien sind verschlüsselt, die Abgabe platzt |

Oft kommt ein viertes Ziel hinzu, die **Authentizität** (authenticity): Stammt etwas wirklich von dem, der als Absender dasteht? Eine E-Mail der Chefin mit der Bitte um eine eilige Überweisung ist ein Fall dafür.

### Die Ziele stehen in Konkurrenz

Alle drei Ziele gleichzeitig auf das Höchstmaß zu bringen, gelingt selten. Eine starke Verschlüsselung schützt die Vertraulichkeit, gefährdet aber die Verfügbarkeit: Geht der Schlüssel verloren, sind auch die eigenen Daten weg. Viele Kopien verbessern die Verfügbarkeit und schaden der Vertraulichkeit, weil jede Kopie gestohlen werden kann.

Deshalb lohnt es sich, für jeden wichtigen Bestand das führende Ziel zu bestimmen. Für unser Büro sieht das so aus:

| Bestand | Führendes Ziel | Begründung |
|---|---|---|
| Laufende Projektdateien | Verfügbarkeit | Ohne sie steht die Arbeit still, Fristen verfallen |
| Gehaltsdaten | Vertraulichkeit | Ein Ausfall von einem Tag stört kaum, eine Veröffentlichung lässt sich nicht zurücknehmen |
| Buchhaltung und Zahlungsdaten | Integrität | Eine unbemerkte Änderung lenkt Geld um |
| Öffentliche Website | Integrität | Die Inhalte sind ohnehin öffentlich, dürfen aber nicht verfälscht werden |

> **Merksatz:** Frage nicht „Ist das sicher?“, sondern „Welches Schutzziel ist hier verletzt, wenn etwas schiefgeht?“

### Schutzbedarf: Wie schlimm wäre es?

Die Schutzziele sagen, *was* verletzt werden kann. Der **Schutzbedarf** (protection requirement) sagt, *wie schlimm* das wäre. Du stufst ihn für jedes Ziel einzeln ein, und zwar nach dem Schaden und nicht nach der Wahrscheinlichkeit. Zwei Stufen genügen für den Anfang:

| Stufe | Schaden, wenn das Ziel verletzt wird | Beispiel im Planungsbüro |
|---|---|---|
| **normal** | begrenzt und überschaubar | Der Kalender fällt einen Tag aus |
| **hoch** | beträchtlich, womöglich existenzbedrohend | Gehaltsdaten werden öffentlich, alle Projektdateien sind verloren |

Denke beim Schaden nicht nur an Geld. Frage auch nach verletzten Gesetzen und Verträgen, nach Gefahren für Menschen, nach gestörter Arbeit und nach dem Ruf.

Ältere Unterlagen kennen eine dritte Stufe, *sehr hoch*. Der neue BSI-Standard 300-1 kommt mit *normal* und *hoch* aus. Feinere eigene Stufen sind erlaubt, wenn du sie diesen beiden zuordnest [1]. In Kapitel @university-network nutzen wir das für eine Hochschule.

Technik hat selbst keinen Schutzbedarf, sie *erbt* ihn. Drei Regeln helfen dabei:

- **Das Höchste zählt.** Liegen auf einem Server ein Speiseplan und die Gehaltsdaten, gilt für ihn der Schutzbedarf der Gehaltsdaten.
- **Vieles summiert sich.** Zwanzig Anwendungen mit normalem Schutzbedarf auf einem einzigen Server können zusammen einen hohen ergeben, weil sie alle zugleich ausfallen.
- **Verteilung entlastet.** Laufen zwei gleichwertige Server nebeneinander, ist der Ausfall eines einzelnen weniger schlimm. Das gilt nur für die Verfügbarkeit.

### Schutzklassen: Wie wird vernichtet?

Zum Schutz gehört das Ende: Was geschieht mit dem Ausdruck, der Festplatte, dem alten Telefon? Dafür gibt es die **Schutzklassen** (protection classes) der Norm DIN 66399, international ISO/IEC 21964. Sie teilen Daten danach ein, wie gründlich der Datenträger zerstört werden muss [2]:

| Schutzklasse | Für | Beispiele | Sicherheitsstufen |
|---|---|---|---|
| **1** | normalen Schutzbedarf, interne Daten | gewöhnlicher Schriftwechsel, Werbung | 1 bis 3 |
| **2** | hohen Schutzbedarf, vertrauliche Daten | Personalakten, Gehälter, Angebote, Steuerunterlagen | 3 bis 5 |
| **3** | sehr hohen Schutzbedarf, geheime Daten | Gesundheitsdaten von Patienten, geheime Forschung | 4 bis 7 |

Die **Sicherheitsstufe** (security level) beschreibt das Ergebnis: Je höher die Zahl, desto kleiner die Teilchen. Ein Buchstabe davor nennt das Material, zum Beispiel `P` für Papier, `H` für Festplatten mit Magnetscheiben und `E` für elektronische Speicher wie SSDs und USB-Sticks. Auf einem Aktenvernichter für Personalunterlagen sollte also mindestens `P-3` stehen, besser `P-4`. Bei personenbezogenen Daten beginnt die Auswahl nicht unter Stufe 3 [3].

Bei SSDs ist sicheres Überschreiben kaum nachweisbar, weil das Gerät selbst entscheidet, wohin es schreibt. Verschlüssele solche Laufwerke deshalb vom ersten Tag an. Beim Ausmustern genügt es dann im Wesentlichen, den Schlüssel zu vernichten.

### Drei Wörter, die leicht verrutschen

| Begriff | Antwortet auf | Mögliche Werte |
|---|---|---|
| **Schutzziel** | Was darf nicht passieren? | Vertraulichkeit, Integrität, Verfügbarkeit, Authentizität |
| **Schutzbedarf** | Wie schlimm wäre es? | normal, hoch |
| **Schutzklasse** | Wie gründlich muss der Datenträger vernichtet werden? | 1, 2, 3 |

Ein Beispiel in einem Satz: Bei den Gehaltsdaten ist das führende *Schutzziel* die Vertraulichkeit, ihr *Schutzbedarf* ist hoch, und der Ausdruck fällt in *Schutzklasse* 2.

Manche Organisationen nennen auch ihre internen Vertraulichkeitsstufen „Schutzklassen“. Frage nach, welche Bedeutung gemeint ist.

Alle drei Begriffe blicken bisher auf den Schaden für *das Büro*. Der Datenschutz stellt dieselbe Frage für die *Menschen*, deren Daten dort liegen, und kommt manchmal zu einem anderen Ergebnis. Darum geht es in Kapitel @data-protection.

## Bedrohung, Schwachstelle, Risiko {#threat-vulnerability-risk}

Diese drei Begriffe werden im Alltag oft gleichbedeutend benutzt. Wer sie trennt, findet schneller die richtige Maßnahme.

- Eine **Bedrohung** (threat) ist etwas, das Schaden anrichten könnte: ein Erpresser, ein Wasserrohrbruch, ein unachtsamer Klick. Bedrohungen bestehen unabhängig von dir. Du kannst sie meist nicht beseitigen.
- Eine **Schwachstelle** (vulnerability) ist eine Eigenschaft deines Systems, die einer Bedrohung den Weg öffnet: ein fehlendes Update, ein erratbares Passwort, ein Serverraum unter der Wasserleitung. Hier kannst du etwas ändern.
- Ein **Risiko** (risk) entsteht, wenn beides zusammentrifft und ein Schaden folgt. Man beschreibt es durch zwei Größen: Wie oft ist damit zu rechnen, und wie groß ist dann der Schaden?

Ein Vergleich aus dem Haus: Der Einbrecher ist die Bedrohung, das gekippte Fenster die Schwachstelle. Das Risiko hängt davon ab, wie oft in der Gegend eingebrochen wird und was in der Wohnung liegt. Ein gekipptes Fenster in einer leeren Garage ist eine Schwachstelle, aber kaum ein Risiko.

### Was das für die Praxis heißt

Ein Schwachstellenscanner, wie ihn Kapitel @vulnerabilities vorstellt, liefert schnell eine Liste mit 200 Funden. Diese Liste nennt Schwachstellen, keine Risiken. Eine als „kritisch“ bewertete Lücke in einem Drucker, der nur aus einem abgetrennten Netz erreichbar ist, kann warten. Eine „mittlere“ Lücke im öffentlich erreichbaren Mailserver vielleicht nicht. Die Übersetzung vom Fund zum Risiko nimmt dir kein Werkzeug ab, denn dafür muss man wissen, was das System für den Betrieb bedeutet.

Eine brauchbare Risikobeschreibung nennt immer alle Teile. Diese Satzform hilft:

> **[Bedrohung]** nutzt **[Schwachstelle]** und verursacht **[Schaden]** an **[Bestand]**.

Zum Vergleich:

- *Ungenau:* „Hacker“
- *Ungenau:* „Das WLAN ist unsicher“
- *Brauchbar:* „Ein Besucher nutzt das gemeinsame WLAN-Passwort, erreicht damit das Netzlaufwerk und kopiert Gehaltsdaten.“

Der dritte Satz enthält bereits drei Ansatzpunkte: ein eigenes Netz für Gäste, engere Zugriffsrechte und ein anderer Ablageort. Aus „Hacker“ folgt dagegen nichts.

## Wer greift an? {#who-attacks}

Schutz muss zum Angreifer passen. Ein Türschloss hält Gelegenheitsdiebe auf, aber keinen Schlüsseldienst. Für die Planung genügen fünf Gruppen:

| Gruppe | Ziel | Vorgehen | Bedeutung für kleine Netze |
|---|---|---|---|
| **Automatische Suche** | Jedes angreifbare System | Programme prüfen ständig das ganze Internet auf bekannte Lücken | Trifft jeden, ohne Ansehen der Person |
| **Organisierte Kriminalität** | Geld | Erpressung, Betrug, Verkauf von Zugängen | Die größte Gefahr für Unternehmen |
| **Innentäter** (insider threat) | Rache, Vorteil, oft schlicht Versehen | Nutzen vorhandene Rechte | Wird leicht übersehen, weil kein Einbruch nötig ist |
| **Neugierige** | Können zeigen, ausprobieren | Fertige Werkzeuge, wenig Ausdauer | An Hochschulen häufiger als im Büro |
| **Staatliche Stellen** | Wissen, Einfluss, Sabotage | Viel Zeit, Geld und eigene Lücken | Relevant vor allem für Forschung, Politik und Zulieferer |

### „Bei uns ist doch nichts zu holen“

Dieser Satz verwechselt zwei Arten von Angriffen. Beim gezielten Angriff wählt jemand dich aus. Beim ungezielten Angriff wählt ein Programm alle aus, die eine bestimmte Lücke haben, und fragt erst danach, was zu holen ist. Fast immer lässt sich etwas verwerten: Rechenleistung, ein Mailkonto mit gutem Ruf, der Zugang zu einem größeren Kunden oder die Bereitschaft, für die eigenen Daten zu zahlen.

Nach Angaben des Bundesamts für Sicherheit in der Informationstechnik (BSI) vom November 2026 betrafen rund 90 Prozent der angezeigten Erpressungsfälle des Jahres 2025 kleine und mittlere Unternehmen [4]. Diese Zahl sagt nichts darüber, wie wahrscheinlich ein Angriff auf ein einzelnes Unternehmen ist, denn die meisten Unternehmen sind klein. Sie widerlegt aber die Vorstellung, Größe sei eine Voraussetzung.

Auch das Tempo hat sich verändert. Das BSI zählte zuletzt 160 neue Schwachstellen pro Tag. Zwischen dem Bekanntwerden einer Lücke und ihrer Ausnutzung lagen im zweiten Quartal 2026 noch 8 Tage; im vorangegangenen Berichtszeitraum waren es 53 [5]. Wer Updates einmal im Quartal einspielt, ist damit regelmäßig zu spät.

### Versehen zählen mit

Nicht jede Bedrohung hat eine Absicht. Eine Festplatte fällt aus, jemand löscht den falschen Ordner, ein Bagger trifft die Leitung. Für die Verfügbarkeit ist es gleichgültig, ob ein Erpresser oder ein Defekt die Daten vernichtet hat. Eine gute Datensicherung hilft in beiden Fällen.

## Das Bedrohungsmodell: vier Fragen {#the-threat-model-four-questions}

Ein **Bedrohungsmodell** (threat model) ist eine geordnete Antwort auf die Frage, was schiefgehen kann. Das klingt nach einem dicken Dokument, passt für ein kleines Netz aber auf zwei Seiten. Vier Fragen führen hindurch.

**Frage 1: Was ist uns wichtig?**
Liste Bestände auf, nicht Geräte. „Der Server“ ist austauschbar, „die Projektdaten der letzten zehn Jahre“ sind es nicht. Vergiss Unscheinbares nicht: die Zugangsdaten zur Domainverwaltung, das Mailkonto, über das sich alle anderen Passwörter zurücksetzen lassen, die Konfiguration der Firewall.

**Frage 2: Wie kommt man heran?**
Zeichne das Netz grob auf, mit allen Wegen hinein: Internetanschluss, WLAN, Fernzugänge, Dienstleister mit Wartungszugang, Notebooks, die abends mit nach Hause gehen, USB-Sticks, die Eingangstür. Eine Skizze auf Papier genügt. Die Erfahrung zeigt, dass beim Zeichnen mindestens ein Zugang auftaucht, an den niemand mehr gedacht hat.

**Frage 3: Was kann auf diesen Wegen passieren?**
Gehe jeden Weg mit den Gruppen aus Abschnitt @who-attacks durch und formuliere Sätze nach dem Muster aus Abschnitt @threat-vulnerability-risk. Schreib erst alles auf und bewerte später. Wer beim Sammeln schon aussortiert, streicht gern das Unbequeme.

**Frage 4: Was tun wir dagegen, und woran merken wir, dass es wirkt?**
Die zweite Hälfte der Frage fehlt in vielen Konzepten. „Wir haben eine Datensicherung“ ist eine Behauptung. „Wir haben am 3. des Monats eine Projektdatei aus der Sicherung wiederhergestellt“ ist ein Nachweis.

### Grenzen ziehen

Ein Modell, das alles erfassen will, wird nie fertig. Halte deshalb fest, was du bewusst ausklammerst, zum Beispiel: „Angriffe durch Geheimdienste betrachten wir nicht.“ Diese Entscheidung kannst du später überprüfen.

## Risiken bewerten {#rating-risks}

Nach dem Sammeln stehen vielleicht zwanzig Sätze auf dem Papier. Alle gleichzeitig anzugehen, ist unmöglich. Du brauchst eine Reihenfolge.

Das BSI schlägt im Standard 200-3 vor, Häufigkeit und Schaden in je vier Stufen einzuteilen [6]. Stufen genügen, weil genaue Prozentwerte eine Sicherheit vortäuschen, die niemand hat.

**Wie oft ist damit zu rechnen?**

| Stufe | Bedeutung |
|---|---|
| selten | höchstens alle fünf Jahre |
| mittel | einmal in fünf Jahren bis einmal im Jahr |
| häufig | einmal im Jahr bis einmal im Monat |
| sehr häufig | mehrmals im Monat |

**Wie groß ist der Schaden?**

Die Schadensstufen heißen im Standard *vernachlässigbar*, *begrenzt*, *beträchtlich* und *existenzbedrohend*. Was das in Euro bedeutet, musst du selbst festlegen. Ein Tag Stillstand ist für ein Heimlabor belanglos, für ein Büro vor der Abgabe eine Katastrophe.

Eine einfache Rechnung hilft beim Einordnen. Fällt im Planungsbüro die gesamte IT für drei Tage aus, kostet allein die verlorene Arbeitszeit bei angenommenen 60 Euro pro Stunde:

> 12 Personen × 3 Tage × 8 Stunden × 60 Euro = 17.280 Euro

Vertragsstrafen, Wiederherstellung und verärgerte Kunden kommen hinzu.

**Beides zusammen ergibt die Risikomatrix:**

| Schaden ↓ / Häufigkeit → | selten | mittel | häufig | sehr häufig |
|---|---|---|---|---|
| **existenzbedrohend** | mittel | hoch | sehr hoch | sehr hoch |
| **beträchtlich** | mittel | mittel | hoch | sehr hoch |
| **begrenzt** | gering | gering | mittel | hoch |
| **vernachlässigbar** | gering | gering | gering | gering |

Die Einteilung ist eine Vereinbarung, kein Naturgesetz. Der Standard erlaubt ausdrücklich, sie anzupassen. Ändere sie aber *vor* der Bewertung und nicht danach, sonst rechnet man sich unbequeme Ergebnisse schön.

### Typische Fehler beim Bewerten

- **Das Spektakuläre überschätzen.** Über gezielte Spionage wird berichtet, über die defekte Festplatte nicht. Frage dich: Wie oft ist das uns oder Betrieben, die wir kennen, tatsächlich passiert?
- **Das Gewohnte unterschätzen.** „Das machen wir seit Jahren so“ beschreibt Glück ebenso gut wie Sicherheit.
- **Allein bewerten.** Die IT kennt die Schwachstellen, die Fachleute kennen den Schaden. Ein Gespräch von einer halben Stunde liefert bessere Werte als ein Tag allein am Schreibtisch.
- **Vorhandenen Schutz doppelt zählen.** Bewerte den heutigen Zustand mit den Maßnahmen, die heute laufen. Geplante zählen noch nicht.

## Vier Arten, mit einem Risiko umzugehen {#four-ways-to-treat-a-risk}

Für jedes Risiko gibt es vier Möglichkeiten. Die Reihenfolge entspricht der, in der man sie prüfen sollte.

1. **Vermeiden** (avoid). Die Ursache fällt weg. Das Büro sammelt keine Ausweiskopien von Bewerbern mehr, also können auch keine gestohlen werden. Diese Möglichkeit ist oft die billigste.
2. **Verringern** (mitigate). Eine Maßnahme senkt Häufigkeit oder Schaden. Darum geht es in den meisten Kapiteln dieses Buchs.
3. **Übertragen** (transfer). Jemand anderes trägt einen Teil, etwa eine Versicherung oder ein Dienstleister. Geld lässt sich so ersetzen, Vertrauen nicht. Auch die Verantwortung gegenüber Kunden bleibt in der Regel bei dir.
4. **Annehmen** (accept). Du kennst das Risiko und lebst damit, weil Abhilfe teurer wäre als der erwartete Schaden.

Was nach allen Maßnahmen übrig bleibt, heißt **Restrisiko** (residual risk). Es ist nie null. Der Unterschied zwischen Annehmen und Ignorieren besteht aus einem Zettel: Wer hat das Risiko wann und aus welchem Grund angenommen, und wann wird es erneut geprüft? In einem Unternehmen oder an einer Hochschule trifft diese Entscheidung die Leitung. Annehmen kann sie nur Risiken, die sie selbst trägt. Trifft der Schaden andere Menschen, etwa weil ihre Daten offenliegen, genügt kein Zettel. Dann muss das Büro den Schaden verringern oder das Vorhaben lassen. Die Regeln dafür stehen in Abschnitt @one-risk-analysis-two-questions.

> **Praxistipp:** Lass dir angenommene Risiken bestätigen, eine kurze E-Mail genügt. Das schützt dich im Ernstfall. Vor allem führt die Bitte um Bestätigung erstaunlich oft dazu, dass doch noch Geld für eine Maßnahme da ist.

## Gestaffelte Verteidigung {#defense-in-depth}

Jede einzelne Maßnahme versagt irgendwann. Software hat Fehler, Menschen werden müde, Konfigurationen veralten. **Gestaffelte Verteidigung** (defense in depth) rechnet damit und ordnet mehrere unabhängige Schichten hintereinander an.

Der Vorfall aus Abschnitt @why-a-firewall-alone-is-not-enough sieht mit Schichten anders aus:

| Schicht | Maßnahme | Wirkung im Beispiel | Kapitel |
|---|---|---|---|
| Mensch und Mail | Anhänge filtern, Rückfragen ausdrücklich erlauben | Der Anhang kommt vielleicht nicht an | @workplaces |
| Rechner | Updates, eingeschränkte Rechte | Das Programm startet nicht oder darf wenig | @workplaces |
| Netz | Ausgehenden Verkehr begrenzen, Zonen trennen | Die Verbindung nach außen scheitert | @planning-firewalls bis @running-pf |
| Daten | Schreibrechte nur, wo nötig | Ein Projekt ist betroffen, nicht alle | @workplaces |
| Beobachtung | Auffälligkeiten melden | Der Angriff fällt nach Stunden auf, nicht nach Tagen | @monitoring |
| Wiederherstellung | Getrennt gelagerte, geprüfte Sicherung | Aus der Katastrophe wird ein verlorener Tag | @office-backup, @emergency |

Entscheidend ist das Wort *unabhängig*. Zwei Schichten, die am selben Passwort hängen, sind in Wahrheit eine. Die Datensicherung auf demselben Netzlaufwerk war keine zweite Schicht, sondern eine zweite Kopie im selben brennenden Haus.

Mehr ist dabei nicht automatisch besser. Jede Schicht kostet Pflege und kann selbst Fehler enthalten. Drei Schichten, die jemand betreut, schützen besser als acht, die niemand versteht.

## Nutzen und Aufwand abwägen {#weighing-benefit-and-effort}

Sicherheit hat immer einen Preis: Geld, Zeit, Bequemlichkeit, manchmal auch Privatsphäre. Fast jede Maßnahme erhöht die Sicherheit. Frage deshalb, ob sie ihren Preis wert ist.

Prüfe eine geplante Maßnahme mit fünf Fragen:

1. Welches Risiko aus unserer Liste verringert sie?
2. Wie stark, und wovon hängt das ab?
3. Was kostet sie im ersten Jahr und in jedem weiteren?
4. Welche neuen Probleme schafft sie?
5. Wie werden die Menschen sie umgehen, wenn sie stört?

Ob die Menschen eine Maßnahme umgehen, entscheidet oft über Erfolg und Misserfolg. Ein Beispiel: Das Büro erwägt, alle Passwörter alle 30 Tage ändern zu lassen. Verringert werden soll das Risiko, dass ein gestohlenes Passwort lange nutzbar bleibt. In der Praxis hängen viele Menschen dann eine Zahl an, die sie monatlich hochzählen, oder sie kleben einen Zettel an den Bildschirm. Der Aufwand ist hoch, der Gewinn gering. Ein zweiter Faktor bei der Anmeldung stört seltener und hilft auch dann, wenn das Passwort bereits bekannt ist.

Eine Maßnahme, die im Alltag umgangen wird, ist schlechter als keine. Sie kostet Geld und erzeugt das Gefühl, das Problem sei gelöst.

## Der Kreislauf {#the-cycle}

Damit lassen sich die Teile zusammensetzen. Sicherheit läuft in vier Phasen ab, und die vierte führt zurück zur ersten.

![Kreislauf mit den vier Phasen Planen, Schützen, Erkennen und Reagieren](../images/cycle.de.svg)

*Abbildung: Sicherheit als Kreislauf. Jede Phase liefert der nächsten etwas: Prioritäten, Restrisiko, Alarm, Lehren.*

- **Planen** liefert *Prioritäten*. Ohne sie schützt man das, was gerade leicht zu schützen ist.
- **Schützen** hinterlässt ein *Restrisiko*. Weil es nie null ist, braucht es die nächste Phase.
- **Erkennen** liefert den *Alarm*. Ohne ihn erfährt man vom Angriff durch den Erpresser.
- **Reagieren** liefert *Lehren*. Ohne sie wiederholt sich der Vorfall.

Im Planungsbüro floss alles Geld in die zweite Phase. Die erste fehlte, deshalb schützte die Firewall am eigentlichen Risiko vorbei. Die dritte fehlte, deshalb blieb der Angriff tagelang unbemerkt.

So verteilen sich die Phasen auf dieses Buch:

| Phase | Kapitel |
|---|---|
| Planen | @risks bis @data-protection, @requirements und @planning-firewalls; für große Netze @university-network; Grundlagen dafür in @network-and-command-line und @common-attacks |
| Schützen | @cryptography, @wifi bis @office-cloud, @keys-and-certificates, @setting-up-pf bis @central-login und @untrusted-input |
| Erkennen | @traffic-analysis, @nmap, @monitoring, @vulnerabilities, @owasp und @simulating-attacks |
| Reagieren | @emergency und @responding |

### Wie oft dreht sich der Kreis?

Für ein kleines Netz genügt eine feste Durchsicht im Jahr. Dazu kommen drei Anlässe, die eine Runde außer der Reihe auslösen:

- Das Netz ändert sich wesentlich: neuer Standort, neuer Dienst, neuer Dienstleister.
- Etwas ist passiert, bei dir oder in einem vergleichbaren Betrieb.
- Eine neue Schwachstelle betrifft ein System, das aus dem Internet erreichbar ist.

Mehr Verfahren braucht ein kleines Büro nicht. Verlangt ein Auftraggeber eine anerkannte Methode oder wird ein Vorhaben größer, helfen Grundschutz++ vom BSI und die anderen Verfahren aus Kapitel @requirements.

## Übung: Deine Risikoliste

**Ziel:** eine Liste mit fünf bewerteten Risiken für dein eigenes Netz. In Kapitel @common-attacks ergänzt du sie, in Kapitel @planning-firewalls entstehen daraus Firewallregeln, und in Kapitel @emergency bekommt sie ihren festen Platz im Kalender. Hebe die Liste also auf, aber nicht offen zugänglich: Sie beschreibt deine schwächsten Stellen.

**Schritt 1: Bestände (10 Minuten).** Notiere fünf bis zehn Dinge, deren Verlust, Veröffentlichung oder Verfälschung weh täte. Schreib das führende Schutzziel dazu.

**Schritt 2: Wege (10 Minuten).** Skizziere dein Netz mit allen Zugängen. Denke an Geräte, die nur manchmal da sind.

**Schritt 3: Risiken (15 Minuten).** Formuliere mindestens zehn Sätze nach dem Muster aus Abschnitt @threat-vulnerability-risk. Mindestens einer soll ein Versehen beschreiben und mindestens einer einen Technikausfall.

**Schritt 4: Bewerten (15 Minuten).** Lege fest, was die vier Schadensstufen für dich bedeuten. Bestimme dann für jeden Satz Häufigkeit und Schaden und lies die Einstufung aus der Matrix ab. Gehe vom heutigen Zustand aus.

**Schritt 5: Auswählen (10 Minuten).** Übernimm die fünf höchsten Risiken in die Tabelle. Entscheide je Risiko, ob du es vermeidest, verringerst, überträgst oder annimmst, und notiere einen Nachweis.

Vorlage:

```text
| Nr. | Risiko | Häufigkeit | Schaden | Einstufung | Maßnahme | Nachweis | Prüfung am |
|-----|--------|------------|---------|--------|----------|----------|------------|
| 1   |        |            |         |        |          |          |            |
```

### Beispiellösung für das Planungsbüro

Die Einstufungen sind Annahmen für dieses Beispiel. Deine eigenen werden anders aussehen.

| Nr. | Risiko | Häufigkeit | Schaden | Einstufung | Umgang und Maßnahme | Nachweis |
|---|---|---|---|---|---|---|
| 1 | Erpresser verschlüsseln über einen Mailanhang das für alle beschreibbare Netzlaufwerk samt Datensicherung | mittel | existenzbedrohend | hoch | Verringern: Sicherung getrennt lagern, Schreibrechte aufteilen | Monatlich eine Datei zurückspielen |
| 2 | Betrüger geben sich per Mail als Chefin aus und veranlassen eine Überweisung, weil niemand nachfragt | häufig | beträchtlich | hoch | Verringern: Rückruf ab 1.000 Euro | Halbjährlich eine Probe |
| 3 | Ein Programm im Internet nutzt eine bekannte Lücke in der veralteten Website und verfälscht ihre Inhalte | häufig | begrenzt | mittel | Verringern: automatische Updates | Monatlich den Versionsstand prüfen |
| 4 | Die einzige Festplatte des Servers fällt aus und die Projektdaten eines Tages fehlen | mittel | beträchtlich | mittel | Verringern: gespiegelte Platten, tägliche Sicherung | Statusmeldung täglich per Mail |
| 5 | Ein Besucher erreicht über das gemeinsame WLAN das Netzlaufwerk und kopiert Gehaltsdaten | selten | beträchtlich | mittel | Verringern: eigenes Gastnetz | Portscan aus dem Gastnetz |

Keines der beiden höchsten Risiken lässt sich mit einer Firewall lösen, die nur eingehende Verbindungen sperrt. Und Risiko 2 braucht überhaupt keine Technik, sondern eine Absprache.

### So prüfst du deine Lösung

- Jeder Satz nennt Bedrohung, Schwachstelle, Schaden und Bestand.
- Jede Einstufung folgt der Matrix, die du vorher festgelegt hast.
- Jede Maßnahme hat einen Nachweis, den eine andere Person nachvollziehen kann.
- Eine Person, die dein Netz kennt, hat die Liste gelesen und mindestens einer Einstufung widersprochen oder alle bestätigt.

## Zusammenfassung

- Sicherheit ist ein Kreislauf aus Planen, Schützen, Erkennen und Reagieren.
- Schutzziele machen aus dem Wunsch nach Sicherheit eine prüfbare Aussage: Vertraulichkeit, Integrität, Verfügbarkeit und Authentizität.
- Der Schutzbedarf stuft den möglichen Schaden ein, die Schutzklasse bestimmt, wie Datenträger vernichtet werden.
- Bedrohungen kommen von außen oder innen, Schwachstellen gehören zum eigenen System. Erst zusammen mit einem Schaden wird daraus ein Risiko.
- Ungezielte Angriffe treffen jeden, der eine passende Lücke hat.
- Risiken kann man vermeiden, verringern, übertragen oder annehmen. Ignorieren gehört nicht dazu.
- Mehrere unabhängige Schichten fangen auf, dass jede einzelne einmal versagt.
- Eine Maßnahme ohne Nachweis ist eine Hoffnung.

### Kontrollfragen

1. Ein Server hat eine bekannte Lücke, ist aber ausgeschaltet und soll entsorgt werden. Liegt eine Schwachstelle vor? Ein Risiko? Was könnte beim Entsorgen eines werden?
2. Welches Schutzziel verletzt ein Angreifer, der eine Website mit Anfragen überlastet?
3. Warum ist eine Datensicherung auf einem ständig angeschlossenen Laufwerk keine unabhängige Schicht?
4. Auf einem Server liegen der Speiseplan und die Personalakten. Welchen Schutzbedarf hat er bei der Vertraulichkeit?
5. Ein Kollege schlägt vor, ein Risiko „erst einmal so zu lassen“. Was fehlt, damit daraus ein angenommenes Risiko wird?

<details>
<summary>Antworten</summary>

1. Die Schwachstelle besteht. Ein Risiko durch Angriffe über das Netz besteht nicht, solange der Server aus ist. Beim Entsorgen entsteht ein anderes Risiko: Jemand könnte Daten von der Festplatte lesen.
2. Die Verfügbarkeit.
3. Ein Schadprogramm, das den Rechner beherrscht, erreicht auch das angeschlossene Laufwerk. Beide Kopien gehen durch dasselbe Ereignis verloren.
4. Den der Personalakten, also hoch. Das Höchste zählt.
5. Eine Begründung, eine verantwortliche Person mit der Befugnis zu dieser Entscheidung und ein Termin für die nächste Prüfung.

</details>

### Neue Begriffe

Schutzziel, Vertraulichkeit, Integrität, Verfügbarkeit, Authentizität, Schutzbedarf, Schutzklasse, Sicherheitsstufe, Bedrohung, Schwachstelle, Risiko, Restrisiko, Bedrohungsmodell, Gestaffelte Verteidigung. Kurze Erklärungen stehen im Glossar (Kapitel @glossary).

### Ausblick

Du weißt jetzt, was du schützen willst und wovor. Bevor du dein Netz untersuchst, fehlen noch zwei Dinge: die Gewissheit, was du überhaupt testen darfst, und ein sicherer Umgang mit den Daten anderer Menschen. Das eine klärt Kapitel @permission, das andere Kapitel @data-protection. Danach beginnt die Technik.

## Quellen {-}

1. BSI-Standard 300-1: Methodik Grundschutz++, Version 1.0, 20. Oktober 2026, veröffentlicht am 26. Oktober 2026, <https://www.bsi.bund.de/dok/grundschutz-plus-plus>. Zu den Schutzbedarfskategorien siehe dort Abschnitt 2.6.
2. Deutsches Ärzteblatt: Datenträgervernichtung nach DIN 66399, <https://www.aerzteblatt.de/archiv/149244>
3. TU Braunschweig: Datenträgervernichtung nach DIN 66399, Dezember 2018, <https://www.tu-braunschweig.de/fileadmin/Redaktionsgruppen/Stabsstellen/Datenschutz/Infotexte_und_Rundschreiben/datentraegervernichtung_nach_din_66399_121218.pdf>
4. BSI-Lagebericht 2026, vorgestellt am 19. November 2026, Angabe zu Erpressungsfällen nach: MS Aktuell, <https://ms-aktuell.de/welt/bsi-lagebericht-cyberangriffe-20-11-2026/>
5. BSI-Pressemitteilung zum Lagebericht 2026, wiedergegeben bei Silicon Saxony, <https://silicon-saxony.de/bsi-bsi-jahreslagebericht-cybersicherheitslage-in-deutschland-ist-angespannt-bis-kritisch/>
6. BSI-Standard 200-3: Risikoanalyse auf der Basis von IT-Grundschutz, Version 1.0, Oktober 2017. Stufen nach den Tabellen 8 und 9, Matrix nach Abbildung 3 (S. 26 f.), <https://www.bsi.bund.de/SharedDocs/Downloads/DE/BSI/Grundschutz/BSI_Standards/standard_200_3.pdf?__blob=publicationFile>

Zum Weiterlesen: Bruce Schneier, *Secrets and Lies. Digital Security in a Networked World*, 15th Anniversary Edition, Wiley 2015.

<!-- translated from 58157ce7b15e462164e47376ab3355650d34bb90 -->
