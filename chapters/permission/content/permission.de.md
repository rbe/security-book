# Was du testen darfst

**Lernziel:** Nach diesem Kapitel kannst du für jedes Gerät in deinem Netz sagen, ob du es prüfen darfst und wer sonst zustimmen muss, und du kannst dir diese Zustimmung schriftlich holen.

**Voraussetzungen:** Kapitel @risks. Du brauchst nur etwas zu schreiben.

> **Zum Stand:** Dieses Kapitel beschreibt das deutsche Recht im Dezember 2026 und ersetzt keine Rechtsberatung. Keine Juristin und kein Jurist hat es geprüft. In Österreich und der Schweiz gelten andere Vorschriften.

## Gut gemeint und trotzdem verboten {#well-meant-and-still-forbidden}

Das Planungsbüro aus Kapitel @risks teilt sich den Internetanschluss mit zwei anderen Firmen im Haus. Jonas betreut dort nebenbei die Technik. Er hat gelesen, dass man das eigene Netz regelmäßig prüfen soll, lädt ein Prüfprogramm herunter und startet es am Freitagnachmittag für das ganze Hausnetz.

Das Programm arbeitet gründlich. Es findet bei der Steuerkanzlei im zweiten Stock einen Speicher mit dem Standardpasswort des Herstellers. Jonas meldet sich probeweise an, sieht Ordner mit Mandantennamen und erschrickt. Am Montag geht er nach oben und warnt die Kanzlei. Statt Dank bekommt er Post von einem Anwalt. Außerdem ist der Drucker im Erdgeschoss seit dem Scan nicht mehr erreichbar.

Jonas wollte niemandem schaden. Er hat aber drei Grenzen überschritten, ohne sie zu bemerken:

1. Er hat **fremde Systeme** geprüft, nicht nur die eigenen.
2. Er hat sich an einem **gesicherten Zugang** angemeldet, der nicht für ihn bestimmt war.
3. Er hat **Schäden in Kauf genommen**, weil er nicht wusste, wie ältere Geräte auf einen Scan reagieren.

Dieses Kapitel sorgt dafür, dass dir das nicht passiert. Es klärt, was erlaubt ist, wer zustimmen muss und wie du dir das bestätigen lässt.

## Die wichtigsten Vorschriften {#the-most-important-laws}

Fünf Paragrafen des Strafgesetzbuchs solltest du kennen. Du musst sie nicht auswendig können, aber merken, wann du in ihre Nähe kommst.

| Vorschrift | Worum es geht | Beispiel |
|---|---|---|
| **§ 202a** Ausspähen von Daten [1] | Sich unbefugt Zugang zu besonders gesicherten Daten verschaffen und dabei die Sicherung überwinden | Anmelden mit einem erratenen Passwort |
| **§ 202b** Abfangen von Daten [2] | Fremde Daten mit technischen Mitteln aus einer nicht öffentlichen Übertragung abgreifen | Den Netzverkehr der Nachbarn mitschneiden |
| **§ 202c** Vorbereiten [3] | Passwörter oder Programme für solche Taten herstellen, beschaffen oder weitergeben | Eine Liste gestohlener Zugangsdaten verkaufen |
| **§ 303a** Datenveränderung [4] | Fremde Daten löschen, unterdrücken, unbrauchbar machen oder verändern | Bei einem Test Einträge in einer fremden Datenbank überschreiben |
| **§ 303b** Computersabotage [5] | Eine Datenverarbeitung, die für andere wesentlich ist, erheblich stören | Einen fremden Server durch einen Lasttest lahmlegen |

Für das Ausspähen drohen bis zu drei Jahre Freiheitsstrafe, für Computersabotage gegen ein Unternehmen oder eine Behörde bis zu fünf. Bei Datenveränderung und Computersabotage ist schon der Versuch strafbar.

### Das Wort, an dem alles hängt: „unbefugt“

Dieselbe Handlung kann Straftat oder Dienstleistung sein. Wer im Auftrag des Betreibers dessen Passwörter prüft, handelt nicht unbefugt. Wer es ohne Auftrag tut, schon.

> **Merksatz:** Nicht das Werkzeug entscheidet und nicht der gute Wille, sondern die Erlaubnis.

### Sind die Werkzeuge selbst verboten?

§ 202c wird oft „Hackerparagraf“ genannt und hat viele verunsichert. Das Bundesverfassungsgericht hat sich 2009 damit befasst [6]. Danach reicht es nicht, dass ein Programm für Angriffe *geeignet* ist. Es muss mit der *Absicht* entwickelt oder verändert worden sein, solche Taten zu begehen, und diese Absicht muss sich nach außen gezeigt haben. Programme, die sowohl der Prüfung als auch dem Angriff dienen können, fallen damit in der Regel nicht unter die Vorschrift. Dazu gehören die Werkzeuge in diesem Buch.

Das Gericht hat auch den Fall des beauftragten Prüfers betrachtet: Wer mit Einverständnis der Berechtigten testet, handelt nicht unbefugt.

Zwei Dinge folgen daraus für die Praxis. Besorge dir Werkzeuge aus den offiziellen Quellen und nicht aus zweifelhaften Foren. Und gib Schadsoftware, die du vielleicht einmal untersuchst, nicht an Personen weiter, für deren Vertrauenswürdigkeit du nicht einstehen kannst.

### Schützt es, wenn man nur helfen will?

Bisher nicht zuverlässig. § 202a fragt nicht nach dem Motiv. Das Bundesjustizministerium hat im November 2024 einen Entwurf vorgelegt, der redliche Sicherheitsforschung ausdrücklich straffrei stellen sollte [7]. Gesetz geworden ist er nicht: Am 22. Dezember 2026 enthielt § 202a keine Ausnahme für Sicherheitsforschung [1]. Im Oktober 2026 hat die Gesellschaft für Informatik erneut eine Reform gefordert [8].

Für dich heißt das: Verlass dich nicht darauf, dass deine gute Absicht schon erkannt wird. Hole die Erlaubnis vorher ein.

### Und ein einfacher Portscan?

Ein Portscan fragt nur, welche Dienste auf einem Rechner antworten. Er überwindet für sich genommen keine Zugangssicherung. Ob und wann er trotzdem rechtliche Folgen hat, hängt vom Einzelfall ab, etwa davon, ob dabei etwas ausfällt. Dazu kommen Verträge: Internetanbieter, Hoster und Hochschulen untersagen Scans oft in ihren Nutzungsbedingungen. Auch das nmap-Projekt widmet dem Thema einen eigenen Abschnitt und warnt vor sorglosem Einsatz [9].

Dieses Buch hält es einfach: **Gescannt wird nur, was dir gehört oder wofür du eine schriftliche Erlaubnis hast.** Damit musst du über Grenzfälle nicht nachdenken.

## Wer darf überhaupt erlauben? {#who-can-give-permission-at-all}

„Der Chef hat gesagt, das passt schon“ ist ein guter Anfang, aber manchmal hat der Chef gar nicht zu entscheiden. Frage bei jedem System, wem es gehört, wer es betreibt und wessen Daten darauf liegen. Das können drei verschiedene Stellen sein.

| Situation | Wer muss zustimmen? |
|---|---|
| Eigener Rechner im eigenen Netz | Du selbst |
| WLAN in der Wohngemeinschaft | Alle, deren Geräte mitgeprüft werden |
| Firmennetz | Geschäftsleitung oder die von ihr beauftragte Person |
| Gemieteter Server | Du als Mieter **und** der Anbieter nach seinen Bedingungen |
| Dienst in der Cloud | Meist nur nach den Regeln des Anbieters, oft mit Ausnahmen und Verboten |
| Institut an der Hochschule | Institut **und** Rechenzentrum, weil das Netz gemeinsam genutzt wird |
| System eines Kunden | Der Kunde, dazu eventuell dessen Dienstleister |

An Hochschulen wird die Zuständigkeit besonders häufig unterschätzt. Eine Professorin kann den Test ihrer Laborrechner erlauben. Über die Netzkomponenten dazwischen und über die Rechner des Nachbarinstituts entscheidet sie nicht. Das Hochschulnetz ist außerdem an das Wissenschaftsnetz angeschlossen und unterliegt dessen Bedingungen. Die Benutzungsordnung des DFN-Vereins (Deutsches Forschungsnetz) zählt „ungesichertes Experimentieren im Netz“ ausdrücklich zum Missbrauch, etwa Versuche zum Knacken von Passwörtern, ebenso eine nicht angekündigte massive Belastung des Netzes [10]. Einen größeren Scan meldest du deshalb vorher beim Rechenzentrum an.

### Vier Fragen vor jedem Test

Beantworte diese Fragen der Reihe nach. Ein einziges „Nein“ oder „Weiß ich nicht“ bedeutet: noch nicht anfangen.

1. **Gehört es mir, oder habe ich die Erlaubnis der richtigen Stelle schriftlich?**
2. **Steht fest, welche Adressen und Systeme dazugehören?** Eine falsche Ziffer in einer IP-Adresse trifft einen Unbeteiligten.
3. **Weiß ich, was schlimmstenfalls ausfallen kann, und ist jemand erreichbar, der es behebt?**
4. **Ist geklärt, was mit Daten geschieht, die ich dabei sehe?**

Hätte Jonas die erste Frage gestellt, wäre die Geschichte am Freitagnachmittag zu Ende gewesen.

![Vier Fragen nacheinander: Erlaubnis, Umfang, Ausfall und Daten. Viermal Ja führt zum Test, jedes Nein zurück zum Klären](../images/four-questions.de.svg)

*Abbildung: Ein einziges Nein genügt, und der Test wartet.*

### Was du sofort prüfen kannst

Für eigene Geräte brauchst du meistens niemanden zu fragen. Bei diesen entscheidet sich, wo „eigen“ aufhört:

| Gerät | Allein deine Sache? | Vorher klären |
|---|---|---|
| Dein eigener Rechner, dein eigenes Telefon | ja | nichts |
| Dein gekaufter Router zu Hause | ja | wer gerade ein wichtiges Gespräch führt oder arbeitet |
| Router des Internetanbieters | nicht unbedingt | ob der Vertrag Tests einschränkt |
| Drucker, Fernseher, Kamera zu Hause | ja, wenn sie dir gehören | ob ein Aussetzer gerade stört |
| Dienstlicher Rechner | nein | Auftrag der Leitung, auch wenn du die IT betreust |
| Geräte von Gästen und Mitbewohnern | nein | die Zustimmung der Besitzer |

Im Büro brauchst du den Auftrag für das ganze Netz nur einmal, wenn er richtig aufgeschrieben ist. Dafür ist der nächste Abschnitt da.

## Die schriftliche Erlaubnis {#the-written-permission}

Eine Testerlaubnis (permission to test) muss kein Vertragswerk sein. Eine Seite reicht, wenn sie die richtigen Punkte enthält. Sie schützt beide Seiten: Du weißt, was du darfst, und der Auftraggeber weiß, worauf er sich einlässt.

```text
Testerlaubnis

Auftraggeber:      [Organisation, Name, Funktion]
Durchführung:      [Name, Kontakt]

1. Umfang
   Geprüft werden:         [Adressen, Systeme, Anwendungen]
   Ausdrücklich nicht:     [Adressen, Systeme, Anwendungen]

2. Zeitraum
   Von [Datum, Uhrzeit] bis [Datum, Uhrzeit]

3. Erlaubte Methoden
   [ ] Portscan und Diensterkennung
   [ ] Suche nach bekannten Schwachstellen
   [ ] Anmeldeversuche mit folgenden Testkonten: [...]
   [ ] Ausnutzen gefundener Schwachstellen bis: [Grenze]
   Nicht erlaubt: Überlastung, Verändern oder Löschen von Daten,
   Täuschen von Beschäftigten, [...]

4. Notfall
   Ansprechperson während des Tests: [Name, Telefon]
   Der Test wird sofort beendet, wenn: [Bedingung]

5. Daten
   Gesehene personenbezogene Daten werden nicht kopiert.
   Ergebnisse werden verschlüsselt aufbewahrt bis: [Datum]

6. Ergebnis
   Bericht an: [Name] bis: [Datum]

Der Auftraggeber versichert, über die genannten Systeme verfügen
zu dürfen oder die Zustimmung der Berechtigten eingeholt zu haben.

Ort, Datum, Unterschrift Auftraggeber
Ort, Datum, Unterschrift Durchführung
```

Achte besonders auf diese Punkte:

- **Was nicht dazugehört.** Die Ausschlüsse sind genauso wichtig wie der Umfang (scope). Ein System, das niemand erwähnt, wird sonst zur Auslegungssache.
- **Die Abbruchbedingung.** „Sobald ein Dienst für mehr als eine Minute nicht antwortet“ ist prüfbar. „Bei Problemen“ ist es nicht.
- **Die Versicherung am Ende.** Sie zwingt den Auftraggeber zu überlegen, ob er wirklich zuständig ist.

Für das eigene Heimnetz brauchst du das Formular nicht. Für den ersten Test in einer Firma, in einem Verein oder an einer Hochschule solltest du es ausfüllen, auch wenn sich alle kennen. Für größere Aufträge gehört es in die Hände einer Juristin oder eines Juristen.

### Fachleute beauftragen: der IS-Penetrationstest

Manchmal prüfst du nicht selbst, sondern lässt prüfen. Das BSI hat dafür einen Praxis-Leitfaden für den **IS-Penetrationstest** (penetration test) veröffentlicht [11]. IS steht für Informationssicherheit. Er richtet sich ausdrücklich auch an Auftraggeber. Diese Punkte daraus helfen dir beim Einkauf:

| Frage | Empfehlung des BSI |
|---|---|
| Wie viel verrate ich den Prüfern? | Viel. Beim *Whitebox*-Test kennen sie Aufbau und Konfiguration. Ohne dieses Wissen übersehen sie leichter etwas, und das Risiko für Schäden steigt |
| Was steht im Vertrag? | Zeitraum, Prüfobjekt, Tiefe, Kosten, Ergebnis, eigene Pflichten, Haftung, Vertraulichkeit |
| Wen muss ich einbeziehen? | Sicherheitsbeauftragte, Betreiber wie den Hoster, bei personenbezogenen Daten den Datenschutz und gegebenenfalls den Betriebsrat |
| Was passiert mit den Daten? | Löschfrist und Nachweis der Löschung vorher festlegen |
| Was tun wir während des Tests? | Eine Ansprechperson ist erreichbar. Niemand ändert oder wartet die geprüften Systeme |
| Was bekomme ich? | Eine Zusammenfassung für die Leitung und einen technischen Teil mit Funden, Einstufung und Empfehlungen |
| Wie oft? | Alle zwei bis drei Jahre, möglichst mit wechselnden Prüfern |

Ein Penetrationstest lohnt sich erst, wenn die Grundlagen stehen. Sonst bezahlst du Fachleute dafür, dir fehlende Updates vorzulesen. Arbeite zuerst die Kapitel @nmap bis @office-cloud ab, mit eigenen Servern auch die bis @vulnerabilities. Der Leitfaden stammt von 2016 und verweist auf ältere Bewertungsverfahren; am Vorgehen für Auftraggeber ändert das wenig.

## Daten, die du nebenbei siehst {#data-you-see-along-the-way}

Wer Netzverkehr mitschneidet, sieht mehr als Technik: wer wann welche Seite aufruft, wer mit wem spricht, manchmal auch Inhalte. Zwei Regelwerke setzen hier Grenzen.

**Das Fernmeldegeheimnis** steht in § 3 des Gesetzes mit dem sperrigen Kürzel TDDDG (Telekommunikation-Digitale-Dienste-Datenschutz-Gesetz) [12]. Es verpflichtet Anbieter von Telekommunikationsdiensten. Sie dürfen sich vom Inhalt und von den Umständen der Kommunikation nur so viel Kenntnis verschaffen, wie für den Betrieb und den Schutz ihrer Technik nötig ist. Geschützt ist schon die Tatsache, dass jemand kommuniziert hat. Ob auch ein Arbeitgeber oder eine Hochschule als Anbieter gilt, ist eine Rechtsfrage, die du vorab klären lassen solltest.

**Der Datenschutz** gilt, sobald sich Daten einer Person zuordnen lassen. Bei IP-Adressen im Firmennetz ist das meist der Fall. Du brauchst dann einen Zweck, eine Rechtsgrundlage und eine Löschfrist. In Betrieben und Behörden redet häufig auch die Personalvertretung mit. Wie du damit arbeitest, zeigt Kapitel @data-protection.

Für die Praxis helfen vier Gewohnheiten:

- Schneide nur mit, was du zur Klärung einer bestimmten Frage brauchst.
- Speichere lieber Kopfdaten als Inhalte.
- Lösche den Mitschnitt, wenn die Frage geklärt ist.
- Schreibe auf, wann du warum mitgeschnitten hast.

Willst du etwas nur ausprobieren, nimm dafür erfundene Personen und Testdaten. Echte Kundendaten haben in einem Versuch nichts verloren, auch nicht „nur kurz zum Testen“.

### Wenn du zufällig eine Lücke findest

Früher oder später fällt dir auch ohne Test etwas auf: ein offener Ordner, eine Fehlermeldung mit fremden Daten. Dann gilt:

1. **Aufhören.** Klicke nicht weiter, um zu sehen, wie schlimm es ist.
2. **Nichts mitnehmen.** Speichere keine fremden Daten, auch nicht als Beweis.
3. **Notieren,** was du wann gesehen hast und wie es dazu kam.
4. **Melden,** und zwar an den Betreiber. Reagiert er nicht oder bist du unsicher, wie das aufgenommen wird, wende dich an das BSI. Es nimmt Schwachstellen über ein Online-Formular entgegen, auf Wunsch anonym, und gibt sie an die Verantwortlichen weiter [13]. Ohne Kontaktdaten kann es allerdings nicht nachfragen.

Jonas wäre nach Schritt 1 fein heraus gewesen. Kritisch wurde es erst mit der Anmeldung.

## Übung: Die Prüfliste für dein Netz

**Ziel:** eine Liste, die zu jedem Gerät sagt, ob du es prüfen darfst, und eine ausgefüllte Testerlaubnis. In Kapitel @nmap brauchst du beides, bevor du das Netz zum ersten Mal absuchst.

**Teil A: Wem gehört was? (20 Minuten).** Nimm die Skizze mit den Zugängen aus der Übung in Kapitel @risks und schreibe jedes Gerät in eine Tabelle. Ein „Weiß ich nicht“ ist ein gültiger Eintrag und eine Aufgabe.

```text
| Gerät | Gehört | Betreibt | Wessen Daten? | Darf ich prüfen? | Fehlt noch |
|-------|--------|----------|---------------|------------------|------------|
|       |        |          |               |                  |            |
```

**Teil B: Erlaubnis (20 Minuten).** Fülle die Vorlage aus Abschnitt @the-written-permission aus. Betreust du ein Büro oder einen Verein, nimm dein echtes Netz und lass sie unterschreiben. Sonst nimm einen gedachten Auftrag: Du sollst den Webserver des Planungsbüros prüfen, der bei einem Hoster steht. Wer muss alles zustimmen?

**Teil C: Entscheiden (10 Minuten).** Darfst du das? Begründe mit den vier Fragen aus Abschnitt @who-can-give-permission-at-all.

1. Du scannst den Router, den dein Internetanbieter dir gestellt hat, von deinem Heimnetz aus.
2. Dein Sportverein bittet dich mündlich, „mal zu schauen, ob die Website sicher ist“.
3. Im Hotel-WLAN willst du nmap ausprobieren, nur zum Üben.
4. Ein Kommilitone gibt dir sein Passwort, damit du sein Hochschulkonto testen kannst.

<details>
<summary>Lösungshinweise</summary>

**Teil A:** Drei Zeilen aus dem Planungsbüro:

| Gerät | Gehört | Betreibt | Wessen Daten? | Darf ich prüfen? | Fehlt noch |
|---|---|---|---|---|---|
| Netzlaufwerk | Büro | Jonas | Kunden, Beschäftigte | ja, mit Auftrag | Unterschrift der Chefin |
| Drucker im Erdgeschoss | Leasingfirma | Leasingfirma | wer dort druckt | noch nicht | Anruf bei der Leasingfirma |
| Router im Keller | Vermieter | Vermieter | alle drei Firmen im Haus | nein | alle drei Firmen und der Vermieter |

Die dritte Zeile hätte Jonas den Freitag gerettet.

**Teil B:** Das Büro als Auftraggeber und der Hoster nach seinen Nutzungsbedingungen. Wird die Website von einer Agentur gepflegt, sollte auch sie Bescheid wissen, damit sie den Test nicht für einen Angriff hält.

**Teil C:**

1. Das Gerät steht in deinem Netz, gehört aber vielleicht dem Anbieter. Ein Blick in den Vertrag klärt es. Die übrigen Geräte im Heimnetz darfst du prüfen, wenn sie dir gehören oder die Mitbewohner zustimmen.
2. Noch nicht. Die Erlaubnis ist mündlich, der Umfang unklar, und der Hoster wurde nicht gefragt. Außerdem ist offen, ob die bittende Person für den Verein entscheiden darf.
3. Nein. Weder das Netz noch die Geräte darin gehören dir. Zum Üben ist dein eigenes Netz da.
4. Nein. Das Konto gehört zwar ihm, das System aber der Hochschule. Die Weitergabe von Passwörtern untersagen Hochschulen in der Regel ohnehin.

</details>

### So prüfst du deine Lösung

- Gib die Liste und die Erlaubnis einer Person, die nicht dabei war. Nenne ihr drei Adressen: eine aus dem Umfang, eine ausgeschlossene und eine, die nirgends steht. Sie muss dir jedes Mal sagen können, ob du testen darfst. Die Antwort zur dritten lautet „nein“.
- In der Spalte „Fehlt noch“ steht bei jedem „nein“ und „noch nicht“ ein Name.
- In der Testerlaubnis steht auch, was *nicht* geprüft wird und wann der Test abgebrochen wird.

## Zusammenfassung

- Dieselbe Handlung ist mit Erlaubnis eine Prüfung und ohne Erlaubnis womöglich eine Straftat.
- Prüfwerkzeuge sind nicht deshalb verboten, weil man sie missbrauchen kann.
- Gute Absichten schützen bisher nicht zuverlässig vor Strafe.
- Erlauben kann nur, wer über das System verfügen darf. Das ist nicht immer die Person, die fragt.
- Zu einer Erlaubnis gehören Umfang, Ausschlüsse, Zeitraum und eine Abbruchbedingung.
- Wer zufällig eine Lücke findet, hört auf, nimmt nichts mit und meldet sie.

### Kontrollfragen

1. Ein Prüfprogramm ist auch bei Kriminellen beliebt. Ist sein Besitz deshalb strafbar?
2. Die Chefin unterschreibt die Erlaubnis für das ganze Büronetz. Warum darf Jonas den Drucker der Leasingfirma trotzdem noch nicht prüfen?
3. Warum gehört eine Abbruchbedingung in die Erlaubnis, obwohl niemand etwas kaputt machen will?
4. Du stolperst über einen offenen Ordner mit fremden Rechnungen. Warum speicherst du keine davon als Beweis?

<details>
<summary>Antworten</summary>

1. Nein. Nach der Entscheidung des Bundesverfassungsgerichts von 2009 reicht die Eignung nicht aus. Entscheidend ist, ob das Programm mit der Absicht entwickelt oder verändert wurde, solche Taten zu begehen, und ob sich diese Absicht nach außen gezeigt hat.
2. Er gehört nicht dem Büro und wird von der Leasingfirma betrieben. Die Chefin kann nur erlauben, worüber sie verfügen darf.
3. Alte Geräte können schon auf harmlose Anfragen mit einem Ausfall antworten. Im Eifer beurteilt niemand gern den eigenen Test. Eine Bedingung, die vorher feststeht, nimmt dir die Entscheidung ab.
4. Damit hättest du fremde Daten an dich genommen, und das kann dir selbst Ärger einbringen. Eine Notiz, was du wann und wo gesehen hast, genügt dem Betreiber und dem BSI.

</details>

### Neue Begriffe

Testerlaubnis, Testumfang, IS-Penetrationstest. Kurze Erklärungen stehen im Glossar (Kapitel @glossary).

### Ausblick

Du weißt jetzt, welche Geräte du prüfen darfst. Bevor die Technik beginnt, fehlt noch ein Blick auf die Menschen, deren Daten durch dein Netz laufen. Kapitel @data-protection zeigt, was der Datenschutz von dir verlangt und warum er oft dasselbe will wie die IT-Sicherheit, aber nicht immer.

## Quellen {-}

1. § 202a StGB, <https://www.gesetze-im-internet.de/stgb/__202a.html>
2. § 202b StGB, <https://www.gesetze-im-internet.de/stgb/__202b.html>
3. § 202c StGB, <https://www.gesetze-im-internet.de/stgb/__202c.html>
4. § 303a StGB, <https://www.gesetze-im-internet.de/stgb/__303a.html>
5. § 303b StGB, <https://www.gesetze-im-internet.de/stgb/__303b.html>
6. Bundesverfassungsgericht, Beschluss vom 18. Mai 2009, 2 BvR 2233/07 u. a., Pressemitteilung Nr. 67/2009, <https://www.bundesverfassungsgericht.de/SharedDocs/Pressemitteilungen/DE/2009/bvg09-067.html>
7. Bundesministerium der Justiz: Referentenentwurf zur Modernisierung des Computerstrafrechts, November 2024, Informationspapier auf <https://www.bmjv.de>
8. Gesellschaft für Informatik: Policy Brief zur Reform des Computerstrafrechts, 14. Oktober 2026, <https://gi.de/meldung/policy-brief-reform-des-computerstrafrechts>
9. Nmap Network Scanning, Abschnitt „Legal Issues“, <https://nmap.org/book/legal-issues.html>
10. DFN-Verein: Benutzungsordnung DFNInternet, Abschnitt 3.1, <https://www.dfn.de/dienste/network-and-communication-services/dfninternet/benutzungsordnung-dfninternet>
11. BSI: Ein Praxis-Leitfaden für IS-Penetrationstests, Version 1.2, November 2016, <https://www.bsi.bund.de/SharedDocs/Downloads/DE/BSI/Sicherheitsberatung/Pentest_Webcheck/Leitfaden_Penetrationstest.pdf>
12. § 3 TDDDG, <https://www.gesetze-im-internet.de/ttdsg/__3.html>
13. BSI: Schwachstelle melden, <https://www.bsi.bund.de/Schwachstellenmeldung>; Rechtsgrundlage ist § 5 BSIG, <https://www.gesetze-im-internet.de/bsig_2025/__5.html>

<!-- translated from 54c2109105c5adaf6fe1e55b710821606785072c -->
