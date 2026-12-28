# Die Mail, die es eilig hat

**Lernziel:** Nach diesem Kapitel hast du eine Regel, mit der du falsche Nachrichten und Anrufe abwehrst, ohne sie erkennen zu müssen.

**Voraussetzungen:** Kapitel @one-password. Für die Übung brauchst du jemanden aus der Familie oder dem Freundeskreis, der gern Streiche spielt.

> **Zum Stand:** Maschen wechseln schnell. Die Beispiele sind erfunden, folgen aber den Beschreibungen von Bundesamt für Sicherheit in der Informationstechnik (BSI), Polizei und Verbraucherzentrale, abgerufen am 24. Dezember 2026.

## 1,99 Euro {#one-euro-ninety-nine}

Freitag, 16:20 Uhr. Mira steht an der Haltestelle, der Bus kommt in zwei Minuten, das Telefon brummt: „Ihr Paket liegt beim Zoll. Bitte begleichen Sie 1,99 Euro, sonst geht es heute zurück.“ Darunter ein Link.

Sie *wartet* auf ein Paket. 1,99 Euro sind nicht der Rede wert. Die Seite sieht aus wie immer, mit Logo und Sendungsnummer. Name, Anschrift, Kartennummer. Dann soll sie eine Freigabe in ihrer Bank-App bestätigen, und dort steht: 1.990,00 Euro.

Der Bus kommt. Mira steigt nicht ein. Sie drückt auf „Ablehnen“ und ruft bei ihrer Bank an.

Mira ist weder dumm noch ahnungslos. Sie hatte es eilig, sie hat etwas erwartet, und die Nachricht passte. Bei Millionen verschickter SMS passt sie immer irgendwo.

## Der Trick ist die Eile {#the-trick-is-the-hurry}

Nachrichten, die dich auf eine falsche Seite locken, um an Passwörter oder Geld zu kommen, heißen **Phishing**. Es klingt nach „Fishing“, und so geht es auch zu: Köder auswerfen, warten. Der Köder wechselt ständig, der Haken bleibt gleich. Du sollst handeln, bevor du nachdenkst.

| Weg | Köder | Woran gezogen wird |
|---|---|---|
| SMS | „Ihr Paket konnte nicht zugestellt werden“ | Erwartung, kleiner Betrag |
| E-Mail | „Ihr Konto wird in 24 Stunden gesperrt“ | Angst |
| Messenger | „Hallo Mama, mein Telefon ist kaputt, das ist meine neue Nummer“ | Fürsorge |
| QR-Code | Aufkleber auf dem Parkautomaten, Brief von der „Bank“ | Bequemlichkeit |
| Anruf | „Hier ist die Polizei, Ihr Sohn hatte einen Unfall“ | Panik |
| Anzeige | Die Winterjacke für ein Drittel des Preises, nur noch heute | Schnäppchen |

### Warum Hinsehen nicht reicht

Früher hieß es: Achte auf schlechtes Deutsch. Heute schreiben Betrüger mit künstlicher Intelligenz, und ihre Kommas sitzen besser als deine. Das Logo ist kopiert, der Absender gefälscht, und manchmal kennt die Nachricht deinen Namen, weil ihn ein Datenleck verraten hat.

Findest du einen Fehler, ist die Sache klar. Findest du keinen, weißt du *nichts*. Darum brauchst du etwas, das auch dann funktioniert, wenn die Fälschung vollkommen ist.

## Eine Regel statt zwanzig Merkmale {#one-rule-instead-of-twenty-signs}

> **Merksatz:** Antworte nicht auf dem Weg, den die Nachricht dir zeigt. Geh selbst hin.

Selbst hingehen heißt: Du legst die Nachricht weg und öffnest die App des Paketdienstes. Oder du tippst die Adresse deiner Bank ein, nimmst dein eigenes Lesezeichen oder rufst die Nummer an, die auf deiner Karte steht. Gibt es dort wirklich ein Problem, siehst du es auch dort.

![Oben führt der Link aus der Nachricht zur falschen Seite, unten der eigene Weg über App oder Lesezeichen zur echten Seite](../images/go-there-yourself.de.svg)

*Abbildung: Ob die Nachricht echt ist, musst du nicht herausfinden. Der untere Weg stimmt in beiden Fällen.*

War die Nachricht echt, hast du eine Minute verloren. War sie falsch, hast du gerade nichts verloren. Mira hätte in der App des Paketdienstes gesehen, dass ihr Paket in Kassel liegt und niemand Geld will.

### Wenn du doch auf den Link schaust

Manchmal willst du wissen, wohin ein Link führt. Am Rechner hältst du den Mauszeiger darüber, *ohne zu klicken*. Am Telefon drückst du oft lange darauf. Entscheidend ist das Stück vor dem ersten einzelnen Schrägstrich, und zwar sein *Ende*:

| Adresse | Gehört |
|---|---|
| `https://www.paketdienst.example/sendung` | `paketdienst.example` |
| `https://www.paketdienst.example.sendung-7.example/zoll` | `sendung-7.example` |
| `https://sendung-7.example/www.paketdienst.example` | `sendung-7.example` |

In den unteren beiden Zeilen steht der vertraute Name nur zur Dekoration dabei. Auf einem kleinen Bildschirm ist das leicht zu übersehen. Die Regel vom Selbsthingehen kommt ohne diesen Blick aus.

Der Passwortmanager vergleicht die Adresse ebenfalls und ermüdet dabei nie. Bietet er dir auf der Seite deiner Bank nichts an, bist du vielleicht nicht auf der Seite deiner Bank.

### Was du niemals tust

- **Einen Code oder ein Passwort weitergeben.** Keine Bank und keine Behörde fragt per Mail oder Telefon danach.
- **Etwas freigeben, ohne den Betrag zu lesen.** In der App deiner Bank steht, *was* du freigibst. Das hat Mira gerettet.
- **Einen Befehl einfügen, um „zu beweisen, dass du ein Mensch bist“.** Verlangt eine Website eine Tastenkombination und danach „Einfügen“, startest du damit ein fremdes Programm [10]. Schließe die Seite.

## Wenn das Telefon klingelt {#when-the-phone-rings}

Ein Anruf ist schlimmer als eine Mail, denn du kannst ihn nicht weglegen und später lesen. Deshalb rufen Betrüger wieder häufiger an [1].

**Der Schockanruf:** Eine weinende Stimme, dann ein „Polizist“. Dein Kind habe jemanden totgefahren, nur eine Kaution verhindere das Gefängnis. Die Stimme kann mit künstlicher Intelligenz nachgemacht sein. Als Vorlage dienen Aufnahmen, wie sie in vielen sozialen Netzen stehen, und das Ergebnis klingt laut BSI wie die echte Person [9].

**Die falsche Bank:** „Wir sehen gerade eine verdächtige Überweisung. Bestätigen Sie bitte in der App, dann stoppen wir sie.“ Die Freigabe *ist* die verdächtige Überweisung.

**Der falsche Techniker:** Dein Rechner sei verseucht, er helfe gern, du müsstest nur ein kleines Programm installieren. Damit sieht er deinen Bildschirm und steuert deine Maus. Microsoft ruft aber niemanden unaufgefordert an [2].

Auch hier gehst du selbst hin:

1. **Leg auf.** Du musst nicht höflich sein und nichts erklären.
2. **Benutze nicht die Rückruftaste.** Welche Nummer angezeigt wird, kann der Anrufer fälschen, auch die 110. Die echte Polizei ruft nie unter der 110 an [3].
3. **Wähle selbst.** Dein Kind unter der Nummer, die du kennst. Die Bank unter der Nummer auf der Karte.
4. **Gib niemandem Geld oder Schmuck,** der an der Haustür steht und von der Polizei geschickt wurde. Die Polizei verlangt so etwas nie [3].

Die Polizei empfiehlt außerdem ein **Codewort** in der Familie [4]. Es ist ein Wort, das nur ihr kennt und nach dem ihr fragt, wenn am Telefon jemand Geld braucht. „Wie heißt unser Hund?“ taugt wenig, wenn der Hund auf 300 Fotos im Netz steht.

## Wenn es ums Geld geht {#when-money-is-involved}

### Die neue Kontonummer

Der Dachdecker schickt seine Rechnung per Mail. Alles stimmt, nur bittet er freundlich um Überweisung auf ein neues Konto. Vielleicht hat er wirklich die Bank gewechselt. Vielleicht hat jemand sein Postfach übernommen, die echte Rechnung abgefangen und eine Zeile geändert.

Ruf ihn an, unter der Nummer vom *alten* Briefbogen, und lass dir die Kontonummer vorlesen. Das dauert zwei Minuten und lohnt sich ab dem ersten Betrag, der dir wehtäte.

Seit Oktober 2025 hilft auch die Bank. Sie vergleicht vor einer Überweisung den Namen, den du einträgst, mit dem Namen des Kontos [5]:

| Meldung | Was du tust |
|---|---|
| Name und Konto passen zusammen | Weiter, wenn du den Empfänger kennst |
| Passt fast | Den angezeigten Namen genau lesen. Oft ist es ein Tippfehler |
| Passt nicht, oder keine Prüfung möglich | Nicht überweisen. Erst anrufen |

Überweist du trotz einer Warnung, trägst du das Risiko selbst. Und ein passender Name sagt nur, *wem* das Konto gehört. Ob dieser Mensch ehrlich ist, weiß die Bank nicht. Bei einer Überweisung in Echtzeit ist das Geld außerdem sofort weg [5].

### Der Laden, den es nicht gibt

Betrug beim Einkaufen im Internet kommt nach der Umfrage von BSI und Polizei am häufigsten vor [6]. Der Shop ist hübsch, der Preis ein Traum, bezahlt wird im Voraus, und die Jacke kommt nie. Bevor du in einem unbekannten Laden bestellst, gib seine Adresse in den *Fakeshop-Finder* der Verbraucherzentrale ein. Er zeigt eine Ampel. Auch Grün ist keine Garantie [7]. Bezahle deshalb am liebsten auf Rechnung, dann hast du die Jacke, bevor der Laden dein Geld hat.

## Geklickt. Und nun? {#you-clicked-now-what}

Es passiert klugen Leuten, und zwar freitags um 16:20 Uhr. Schimpf später mit dir. Zuerst zählt Tempo:

| Was passiert ist | Was du jetzt tust |
|---|---|
| Link geöffnet, nichts eingegeben, nichts installiert | Seite schließen, nichts herunterladen oder erlauben |
| Passwort eingegeben | Selbst zur echten Seite gehen, Passwort ändern, alle anderen Geräte abmelden. Dasselbe überall, wo es noch gilt |
| Bankdaten eingegeben oder etwas freigegeben | **116 116** anrufen, den Sperr-Notruf, aus dem Ausland +49 116 116. Danach die Bank |
| Programm installiert oder jemanden auf den Rechner gelassen | Internet am Rechner trennen. Passwörter von einem *anderen* Gerät aus ändern. Den Rechner von jemandem prüfen lassen, der sich auskennt |

Diese Schritte empfehlen BSI, Polizei und Verbraucherzentrale [2][8]. Erstatte danach Anzeige, auch wenn der Schaden klein ist. Und erzähl davon. Wer sich schämt, warnt niemanden. Ausführlich steht die erste Stunde in Kapitel @it-happened.

> **Praxistipp:** Speichere die 116 116 jetzt im Telefon. In dem Moment, in dem du sie brauchst, willst du nicht erst danach suchen. Die ersten Treffer könnten vom selben Betrüger stammen.

## Übung: Der bestellte Streich

**Teil A: Fünf Nachrichten (10 Minuten).** Was tust du jeweils? Es geht nicht darum, ob die Nachricht echt ist. Schreib auf, wie du *selbst hingehst*.

1. Mail vom Streamingdienst: Die Zahlung sei fehlgeschlagen, bitte die Karte neu eingeben.
2. Messenger, unbekannte Nummer: „Hallo Papa, neues Telefon, kannst du heute eine Rechnung für mich bezahlen?“
3. Anruf der Bank, im Display steht die richtige Nummer.
4. SMS vom Zahnarzt: Erinnerung an den Termin morgen um 9 Uhr, kein Link.
5. Mail von deinem Sportverein: Der Beitrag gehe ab sofort auf ein neues Konto.

**Teil B: Vorbereiten (10 Minuten).** Speichere die 116 116 und die Nummer deiner Bank. Vereinbart in der Familie ein Codewort, mündlich und nicht im Gruppenchat.

**Teil C: Der Beweis (10 Minuten, verteilt über eine Woche).** Bitte jemanden, dir in den nächsten sieben Tagen eine eilige Nachricht zu schicken, die dich zu etwas drängt. Es darf nur erfunden sein und keinen echten Link enthalten. Macht vorher aus, dass es *eine* gibt, aber nicht wann und worüber. Schreib auf, was du tun willst, wenn sie kommt. Danach vergleichst du.

Dazu eine zweite Probe, sofort: Öffne über dein Lesezeichen die Anmeldeseite deines Postfachs. Dein Passwortmanager bietet das Passwort an. Öffne dann die Anmeldeseite eines Dienstes, bei dem du *kein* Konto hast. Dort muss er schweigen.

<details>
<summary>Lösungshinweise</summary>

**Teil A:**

1. App oder eigenes Lesezeichen öffnen und dort nach der Zahlung sehen.
2. Das Kind unter der *alten* Nummer anrufen. Meist geht es ran und wundert sich.
3. Auflegen, die Nummer von der Karte wählen. Die Anzeige beweist nichts.
4. Nichts. Niemand will etwas von dir. Kommt dir der Termin unbekannt vor, rufst du in der Praxis an.
5. Beim Kassenwart anrufen, den du kennst. Der Verein kann echt sein und sein Postfach trotzdem in fremder Hand.

**Teil C:** Vielleicht hast du geantwortet, bevor dir die Verabredung einfiel. Dann hat die Probe ihren Zweck erfüllt, denn du weißt jetzt, bei welchem Köder du zuckst. Hast du es sofort gemerkt, bitte beim nächsten Mal um etwas Gemeineres.

**Zweite Probe:** Bietet der Passwortmanager bei deinem *eigenen* Postfach nichts an, ist die Adresse vermutlich nicht gespeichert, oder er ist gerade gesperrt. Kläre das jetzt. Nur wenn er sich sonst zuverlässig meldet, bedeutet sein Schweigen etwas.

</details>

### So prüfst du deine Lösung

- Du kannst die Regel in einem Satz sagen.
- 116 116 und die Nummer deiner Bank stehen in deinen Kontakten.
- Mindestens ein anderer Mensch kennt euer Codewort.
- Du weißt, wie du auf die bestellte Nachricht reagiert hast, und hast es aufgeschrieben.

## Zusammenfassung

- Betrüger ziehen an Eile, Angst und Hilfsbereitschaft.
- Eine gute Fälschung erkennt niemand sicher. Geh deshalb selbst hin.
- Am Telefon: auflegen, bekannte Nummer wählen.
- Eine neue Kontonummer lässt du dir vorlesen, bevor du überweist.
- Nach einem Fehler zählt Tempo: 116 116, Passwort ändern, Anzeige.

### Kontrollfragen

1. Die Mail deiner Bank enthält keinen einzigen Fehler. Klickst du auf den Link?
2. Im Display steht 110. Wer ruft an?
3. Die Bank meldet, Name und Konto passten zusammen. Kannst du unbesorgt überweisen?
4. Du hast dein Passwort auf einer falschen Seite eingetippt, aber den Code vom Telefon nicht. Musst du etwas tun?

<details>
<summary>Antworten</summary>

1. Nein. Fehlerfrei beweist nichts. Du öffnest die Bank auf deinem eigenen Weg.
2. Nicht die Polizei. Die Nummer ist gefälscht, also legst du auf.
3. Nur wenn du den Empfänger kennst und ihm trauen kannst. Die Prüfung vergleicht einen Namen.
4. Ja, das Passwort ändern, und zwar sofort. Der zweite Nachweis hat gehalten, aber dein erster ist verbraucht.

</details>

### Neue Begriffe

Phishing, Schockanruf, Codewort, Sperr-Notruf. Kurze Erklärungen stehen im Glossar (Kapitel @glossary).

### Ausblick

Miras Bank hat die Karte gesperrt, eine neue kommt per Post. Das echte Paket ist auch da. Darin liegt ein neues Mikrofasertuch für das Notebook. Das zeigt gerade wieder das Fenster, das Mira seit März wegklickt.

Wie ein Büro dieselbe Regel für Überweisungen aufschreibt, steht in Abschnitt @email-technology-and-one-rule-for-people.

## Quellen {-}

1. BSI: Passwortdiebstahl durch Phishing, abgerufen am 24. Dezember 2026, <https://www.bsi.bund.de/DE/Themen/Verbraucherinnen-und-Verbraucher/Cyber-Sicherheitslage/Methoden-der-Cyber-Kriminalitaet/Spam-Phishing-Co/Passwortdiebstahl-durch-Phishing/passwortdiebstahl-durch-phishing_node.html>
2. Verbraucherzentrale: Warnung, Abzocke durch angeblichen Microsoft-Support, Stand 16. November 2026, <https://www.verbraucherzentrale.de/wissen/vertraege-reklamation/abzocke/warnung-abzocke-durch-angeblichen-microsoftsupport-24641>
3. Verbraucherzentrale: Vorsicht, falsche Polizisten am Telefon, Stand 13. März 2025, <https://www.verbraucherzentrale.de/wissen/digitale-welt/vorsicht-falsche-polizisten-am-telefon-12273>
4. Polizeiliche Kriminalprävention der Länder und des Bundes: Im Alltag sicher leben, <https://www.polizei-beratung.de/fileadmin/Medien/228-BR-Im-Alltag-sicher-leben.pdf>
5. Verbraucherzentrale: Banken gleichen Name und IBAN bei Überweisungen ab, Stand 1. September 2026, <https://www.verbraucherzentrale.de/wissen/geld-versicherungen/sparen-und-anlegen/neue-pflicht-banken-gleichen-name-und-iban-bei-ueberweisungen-ab-110143>
6. BSI und Polizeiliche Kriminalprävention der Länder und des Bundes: Befragung zur Cybersicherheit 2026, Kurzbericht, <https://www.bsi.bund.de/SharedDocs/Downloads/DE/BSI/Digitalbarometer/CyMon-ProPK-BSI_2026_Kurzbericht.pdf?__blob=publicationFile>
7. Verbraucherzentrale: Fakeshop-Finder, abgerufen am 24. Dezember 2026, <https://www.verbraucherzentrale.de/fakeshopfinder-71560>
8. BSI und Polizeiliche Kriminalprävention: Phishing, Checkliste für den Ernstfall, <https://www.bsi.bund.de/SharedDocs/Downloads/DE/BSI/Publikationen/Broschueren/Wegweiser_Checklisten_Flyer/Checkliste_BSI_ProPK_Phishing.pdf?__blob=publicationFile>
9. BSI: Deepfakes, Gefahren und Gegenmaßnahmen, abgerufen am 24. Dezember 2026, <https://www.bsi.bund.de/DE/Themen/Unternehmen-und-Organisationen/Informationen-und-Empfehlungen/Kuenstliche-Intelligenz/Deepfakes/deepfakes.html>
10. Microsoft: Think before you Click(Fix), Analyzing the ClickFix social engineering technique, 21. August 2025, <https://www.microsoft.com/en-us/security/blog/2025/08/21/think-before-you-clickfix-analyzing-the-clickfix-social-engineering-technique/>

Mira, ihr Paket und die Nachrichten in der Übung sind erfunden.

<!-- translated from 0f98c5fbcd1bbb1b0302fae7840022059e8cf524 -->
