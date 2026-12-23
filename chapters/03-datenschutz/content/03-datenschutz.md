# Kapitel 3: Datenschutz und IT-Sicherheit

**Lernziel:** Nach diesem Kapitel kannst du für ein System in deinem Netz sagen, welche personenbezogenen Daten es verarbeitet, das Verzeichnis dafür ausfüllen und begründet entscheiden, ob eine Datenschutz-Folgenabschätzung nötig ist.

**Voraussetzungen:** Kapitel 1 und 2. Für die Übung brauchst du nur etwas zu schreiben.

> **Zum Stand:** Dieses Kapitel beschreibt die Rechtslage in Deutschland im Dezember 2026 aus Sicht der Technik. Die Aussagen wurden mit den Gesetzestexten und den Veröffentlichungen der Aufsichtsbehörden abgeglichen, aber von keiner Juristin und keinem Juristen geprüft. Das Kapitel ersetzt keine Rechtsberatung. In deiner Organisation ist die Datenschutzbeauftragte die richtige Ansprechpartnerin, sofern es eine gibt.

## 3.1 Das Protokoll, das zu viel wusste

Nach dem Vorfall aus Kapitel 1 will das Planungsbüro es besser machen. Jonas richtet eine zentrale Sammelstelle ein, die jeden Webzugriff aufzeichnet: Rechner, Uhrzeit, Adresse der Website. Aufgehoben wird alles, man weiß ja nie. Für die Sicherheit ist das ein Gewinn. Beim nächsten Schadprogramm ließe sich nachsehen, womit es gesprochen hat.

Ein halbes Jahr später steht der Büroleiter in der Tür. Zwei Leute haben gekündigt, und er möchte wissen, wer sonst noch auf Stellenbörsen unterwegs ist. „Das steht doch bei dir im Protokoll.“

Es steht dort. Außerdem steht dort, wer sich über eine Krankheit informiert hat, wer eine Schuldnerberatung sucht und wer bei der Gewerkschaft war. Jonas hat ein Werkzeug gegen Angreifer gebaut und dabei, ohne es zu merken, eine Überwachungsanlage für zwölf Menschen.

Drei Dinge sind schiefgegangen, und keines davon ist ein technischer Fehler:

1. **Der Zweck stand nirgends.** Deshalb konnte ihn jemand nachträglich erfinden.
2. **Es gab keine Löschfrist.** Sechs Monate alte Einträge nützen der Abwehr kaum noch, dem Ausforschen schon.
3. **Niemand wusste davon.** Die Beschäftigten hat keiner informiert.

Dieses Kapitel zeigt, wie Jonas dieselbe Sammelstelle so baut, dass sie Angreifer findet und die Menschen schützt.

## 3.2 Zwei Blickwinkel auf dieselben Daten

IT-Sicherheit und Datenschutz werden oft in einem Atemzug genannt. Sie benutzen auch viele gleiche Maßnahmen: Verschlüsselung, Zugriffsrechte, Datensicherung. Sie stellen aber verschiedene Fragen.

![Links blickt die IT-Sicherheit auf den Schaden für die Organisation, rechts der Datenschutz auf den Schaden für die Menschen, in der Mitte liegen gemeinsame Maßnahmen](../images/zwei-blickwinkel.svg)

*Abbildung 3.1: Beide schützen dieselben Daten, aber nicht dieselben Interessen.*

| | IT-Sicherheit | Datenschutz |
|---|---|---|
| Wen schützt sie? | Die Organisation und ihre Werte | Die Menschen, deren Daten verarbeitet werden |
| Welche Daten? | Alle, auch Baupläne und Rezepte | Nur personenbezogene |
| Wer gilt als Gefahr? | Angreifer, Fehler, höhere Gewalt | Dieselben, dazu *die Organisation selbst* |
| Leitfrage | Was passiert uns, wenn das schiefgeht? | Was passiert *ihnen*, auch wenn alles wie geplant läuft? |

Die letzte Zeile ist die wichtigste. Jonas' Sammelstelle war aus Sicht der IT-Sicherheit einwandfrei: verschlüsselt übertragen, gegen Änderungen geschützt, täglich gesichert. Das Problem war nicht, dass Fremde herankamen. Das Problem war der erlaubte Gebrauch.

> **Merksatz:** Datensicherheit fragt, ob nur Befugte an die Daten kommen. Datenschutz fragt, ob die Befugten sie überhaupt haben sollten.

### Sieben Ziele statt drei

Aus Kapitel 1 kennst du Vertraulichkeit, Integrität und Verfügbarkeit. Der Datenschutz übernimmt sie und fügt vier hinzu. Das **Standard-Datenschutzmodell** (SDM) der deutschen Aufsichtsbehörden nennt alle sieben **Gewährleistungsziele** [1]:

| Gewährleistungsziel | Frage | Bei der Sammelstelle |
|---|---|---|
| **Vertraulichkeit** | Wer darf es sehen? | Nur zwei Personen haben Zugriff |
| **Integrität** | Ist es unverändert und richtig? | Einträge lassen sich nicht nachträglich ändern |
| **Verfügbarkeit** | Ist es da, wenn man es braucht? | Die Protokolle überstehen den Ausfall eines Servers |
| **Datenminimierung** | Brauchen wir das alles? | Name der Website ja, vollständige Adresse nein |
| **Nichtverkettung** | Bleiben Zwecke getrennt? | Kein Abgleich mit Arbeitszeiten oder Personalakten |
| **Transparenz** | Können Betroffene und Prüfer verstehen, was geschieht? | Die Beschäftigten wissen, was aufgezeichnet wird |
| **Intervenierbarkeit** | Können Betroffene ihre Rechte durchsetzen? | Auskunft und Löschung sind technisch möglich |

### Wo sich beide in die Quere kommen

Meistens ziehen sie am selben Strang. An einigen Stellen musst du abwägen:

| Die IT-Sicherheit möchte | Der Datenschutz möchte | Ein tragfähiger Mittelweg |
|---|---|---|
| Protokolle lange aufheben | früh löschen | Feste Frist, bei einem Vorfall nur die betroffenen Teile gesondert sichern |
| Alles aufzeichnen | nur Nötiges | Erst die Frage festlegen, dann die Felder |
| Verschlüsselten Verkehr aufbrechen und prüfen | Inhalte nicht lesen | Auf Namen und Metadaten stützen, Ausnahmen für Banken und Gesundheit |
| Datensicherungen unveränderlich machen | auf Verlangen löschen | Sicherungen laufen nach fester Frist ab, beim Zurückspielen wird erneut gelöscht |

### Schutzbedarf aus zwei Richtungen

Auch der **Schutzbedarf** aus Abschnitt 1.2 kann verschieden ausfallen. Die Liste, wer in der Kantine vegetarisch isst, ist für das Büro belanglos: normal. Stehen darin aber auch Unverträglichkeiten oder religiöse Speisevorschriften, geht es um Gesundheit und Religion. Für die Betroffenen kann eine Veröffentlichung ernste Folgen haben.

Stufe deshalb zweimal ein, einmal für die Organisation und einmal für die Menschen. Für die Technik gilt am Ende der *höhere* Wert.

## 3.3 Die Regeln: DSGVO, BDSG und Landesrecht

Drei Ebenen greifen ineinander:

| Regelwerk | Gilt für | Was steht darin? |
|---|---|---|
| **DSGVO** (Datenschutz-Grundverordnung) | Alle Organisationen in der EU, unmittelbar | Grundsätze, Rechte der Betroffenen, Pflichten, Bußgelder |
| **BDSG** (Bundesdatenschutzgesetz) | Bundesbehörden und private Stellen in Deutschland | Ergänzungen, wo die DSGVO Spielraum lässt: Beschäftigte, Datenschutzbeauftragte, Aufsicht |
| **Landesdatenschutzgesetze** | Behörden und Einrichtungen der Länder, darunter staatliche Hochschulen | Dasselbe für den öffentlichen Bereich des Landes |

Die DSGVO geht vor. Wo sie unmittelbar gilt, ist für das BDSG kein Platz [2]. Arbeitest du an einer staatlichen Hochschule, schlage im Datenschutzgesetz *deines Landes* nach und nicht im BDSG. Für Telekommunikation kommt das TDDDG hinzu, das du aus Abschnitt 2.5 kennst.

### Was sind personenbezogene Daten?

**Personenbezogene Daten** (personal data) sind alle Informationen, die sich auf eine bestimmte oder bestimmbare Person beziehen (Art. 4 DSGVO). *Bestimmbar* reicht weit. In deinem Netz gehören meistens dazu:

- Benutzernamen, E-Mail-Adressen, Anmeldezeiten
- IP- und Hardwareadressen, sobald sich ein Gerät einer Person zuordnen lässt
- Standorte aus dem WLAN: welches Telefon wann an welchem Zugangspunkt war
- Protokolle von Webproxy, VPN, DNS und Türschließanlage

Einen Namen durch eine Nummer zu ersetzen, heißt **Pseudonymisierung**. Das senkt das Risiko. Solange irgendwo eine Liste liegt, die Nummern und Namen verbindet, bleiben die Daten aber personenbezogen. Erst wenn niemand den Bezug mehr herstellen kann, sind sie *anonym*, und die DSGVO gilt nicht mehr.

Manche Angaben sind besonders heikel: Gesundheit, Religion, politische Meinung, Gewerkschaft, Sexualleben, Herkunft, biometrische und genetische Daten. Sie zu verarbeiten ist grundsätzlich verboten und nur in aufgezählten Ausnahmen erlaubt (Art. 9 DSGVO). Jonas' Protokoll enthielt solche Hinweise, ohne dass er danach gesucht hätte.

### Sieben Grundsätze, in Technik übersetzt

Art. 5 DSGVO nennt die Grundsätze. Für jeden gibt es etwas, das du einstellen oder aufschreiben kannst:

| Grundsatz | Was er für dein Netz heißt |
|---|---|
| Rechtmäßigkeit, Fairness, Transparenz | Rechtsgrundlage benennen, Betroffene vorher informieren |
| Zweckbindung | Den Zweck aufschreiben, *bevor* du sammelst. Andere Zwecke sind damit in der Regel ausgeschlossen |
| Datenminimierung | Felder weglassen, die du für den Zweck nicht brauchst |
| Richtigkeit | Zeitabgleich, eindeutige Zuordnung von Geräten |
| Speicherbegrenzung | Löschfrist, die ein Programm durchsetzt, nicht das Gedächtnis |
| Integrität und Vertraulichkeit | Alles aus den Kapiteln 5 bis 17 |
| Rechenschaftspflicht | Du musst *belegen* können, dass du dich daran hältst |

Der letzte Grundsatz macht den Nachweis zu deiner Aufgabe. Er entspricht dem Satz aus Kapitel 1: Eine Maßnahme ohne Nachweis ist eine Hoffnung.

### Ohne Rechtsgrundlage geht nichts

Jede Verarbeitung braucht einen der Gründe aus Art. 6 DSGVO. Für Technik im Betrieb sind vier wichtig:

- **Vertrag:** Das Konto eines Mitarbeiters ist nötig, damit er arbeiten kann.
- **Rechtliche Pflicht:** Ein Gesetz verlangt die Aufbewahrung, zum Beispiel bei Rechnungen.
- **Berechtigtes Interesse:** Du wägst dein Interesse gegen das der Betroffenen ab und schreibst das Ergebnis auf. Netz- und Informationssicherheit nennt die DSGVO in Erwägungsgrund 49 ausdrücklich als solches Interesse. Behörden können sich bei ihren Aufgaben nicht darauf berufen. Sie brauchen eine gesetzliche Aufgabe.
- **Einwilligung:** Sie muss freiwillig sein. Zwischen Arbeitgeber und Beschäftigten ist das selten der Fall, darum taugt sie hier meist nicht.

Für Beschäftigte gibt es im BDSG den § 26. Seit einem Urteil des Europäischen Gerichtshofs von 2023 zu einer fast gleichlautenden Vorschrift aus Hessen (C-34/21) ist zweifelhaft, ob sein erster Absatz noch anwendbar ist. Die hessische Aufsichtsbehörde rät, sich direkt auf die DSGVO zu stützen, für Maßnahmen der IT-Sicherheit etwa auf das berechtigte Interesse [3]. Ein Betriebsrat redet bei Technik, die Verhalten überwachen kann, außerdem mit.

### Was droht?

Für Verstöße gegen die Grundsätze sieht Art. 83 DSGVO Bußgelder bis zu 20 Millionen Euro oder 4 Prozent des weltweiten Jahresumsatzes vor, für Verstöße gegen Pflichten wie Verzeichnis, Sicherheit oder Folgenabschätzung bis zu 10 Millionen oder 2 Prozent. Es gilt jeweils der höhere Betrag. Kleine Büros trifft das in dieser Höhe nicht. Schadenersatz an Betroffene und der Verlust von Vertrauen kommen aber auch dort vor.

## 3.4 Wer ist wofür zuständig?

| Rolle | Wer ist das? | Aufgabe |
|---|---|---|
| **Verantwortlicher** | Die Organisation, vertreten durch ihre Leitung | Entscheidet über Zweck und Mittel, haftet |
| **Auftragsverarbeiter** | Ein Dienstleister, der nach Weisung arbeitet: Hoster, Fernwartung, Cloud-Anbieter | Braucht einen Vertrag nach Art. 28 DSGVO |
| **Datenschutzbeauftragte** | Eine interne oder externe Person mit Fachkunde | Berät und überwacht, entscheidet nicht |
| **Aufsichtsbehörde** | Meist die Datenschutzbeauftragte des Bundeslandes | Prüft, berät, verhängt Bußgelder |

Du als Administrator bist keine dieser vier. Du bist aber oft die einzige Person, die weiß, was ein System *tatsächlich* speichert. Ohne deine Auskunft kann niemand in dieser Tabelle seine Arbeit machen.

### Wann ist eine Datenschutzbeauftragte Pflicht?

Private Stellen in Deutschland müssen sie nach § 38 BDSG benennen, wenn in der Regel mindestens 20 Personen ständig mit der automatisierten Verarbeitung personenbezogener Daten beschäftigt sind [4]. Unabhängig von dieser Zahl ist sie Pflicht, sobald eine Verarbeitung eine Datenschutz-Folgenabschätzung braucht. Behörden und staatliche Hochschulen brauchen immer eine (Art. 37 DSGVO).

> **Zum Stand:** Die Bundesregierung will § 38 BDSG streichen. Das Kabinett hat den Gesetzentwurf am 9. Dezember 2026 beschlossen, der vorausgegangene Entwurf des Innenministeriums nannte den 1. Januar 2028 als Termin [5]. Der Bundestag hat noch nicht entschieden, die Pflicht besteht also weiter. Die Pflichten der DSGVO blieben auch danach bestehen, nur wäre in vielen kleinen Betrieben niemand mehr eigens dafür benannt.

### Die Datenschutzkonferenz (DSK)

Deutschland hat eine Aufsichtsbehörde des Bundes und mehrere der Länder. Damit sie dieselbe Vorschrift nicht verschieden auslegen, stimmen sie sich in der **Datenschutzkonferenz** (DSK) ab. Ihr gehören die Datenschutzbeauftragten des Bundes und der Länder an, dazu das Bayerische Landesamt für Datenschutzaufsicht [6].

Die DSK ist keine Behörde und erlässt keine Gesetze. Ihre Beschlüsse binden nur ihre Mitglieder. Praktisch wiegen sie trotzdem schwer: Wer sich danach richtet, weiß, wie die eigene Aufsicht den Fall voraussichtlich sieht. Diese Veröffentlichungen helfen dir bei der Arbeit:

| Veröffentlichung | Wozu sie dient |
|---|---|
| **Kurzpapiere** | Ein Thema auf wenigen Seiten, Nr. 5 zur Folgenabschätzung |
| **Orientierungshilfen** | Ausführliche Hinweise zu einem Einsatzgebiet |
| **Beschlüsse und Entschließungen** | Auslegung von Vorschriften, Stellungnahmen zur Politik |
| **Muss-Liste** | Verarbeitungen, die immer eine Folgenabschätzung brauchen |
| **Standard-Datenschutzmodell** | Methode, um aus Rechtssätzen technische Maßnahmen abzuleiten |

Du findest alles auf <https://www.datenschutzkonferenz-online.de>.

> **Verwechslungsgefahr:** Mit „DSK“ kürzen manche Organisationen auch ihr *Datenschutzkonzept* ab. Das ist ein internes Dokument, in dem Zwecke, Zuständigkeiten, Löschfristen und Maßnahmen gesammelt stehen. In diesem Buch meint DSK immer die Konferenz.

## 3.5 Was du liefern musst

### Das Verzeichnis von Verarbeitungstätigkeiten

Art. 30 DSGVO verlangt eine Liste aller Verarbeitungen. Für Organisationen unter 250 Beschäftigten gibt es zwar eine Ausnahme. Sie greift aber nicht, wenn die Verarbeitung mehr als gelegentlich stattfindet [7]. Protokolle, Konten und Gehälter laufen ständig, also braucht fast jeder ein Verzeichnis. Das ändert sich bald: Der Rat hat am 11. Dezember 2026 eine Verordnung beschlossen, nach der das Verzeichnis unter 1000 Beschäftigten meist entfällt [13]. Pflicht bleibt es dort nur für Verarbeitungen mit voraussichtlich hohem Risiko und für solche, die schon nach der DSGVO eine Datenschutzbeauftragte erfordern. Die Verordnung gilt ab dem zwanzigsten Tag nach ihrer Veröffentlichung im Amtsblatt der EU. Mitte Dezember 2026 stand diese noch aus. Sieh nach, bevor du dich auf die alte oder die neue Regel berufst. Nützlich bleibt die Liste auch ohne Pflicht: Ohne sie weißt du nicht, was du schützen, löschen oder beauskunften musst.

So könnte Jonas' Eintrag aussehen, nachdem er die Sammelstelle neu geplant hat:

| Angabe | Eintrag |
|---|---|
| Bezeichnung | Zentrale Sicherheitsprotokolle |
| Verantwortlich | Planungsbüro, vertreten durch die Geschäftsführung |
| Zweck | Angriffe und Störungen erkennen und aufklären. Keine Leistungs- oder Verhaltenskontrolle |
| Betroffene | Beschäftigte, Gäste im WLAN |
| Daten | Zeit, IP-Adresse, Gerätename, Name der Gegenstelle, erlaubt oder gesperrt. *Nicht:* vollständige Webadressen, Inhalte |
| Rechtsgrundlage | Art. 6 Abs. 1 Buchst. f DSGVO, Abwägung vom 12. Januar |
| Empfänger | Keine. Bei einem Vorfall beauftragte Fachleute und Behörden |
| Übermittlung in Drittländer | Keine |
| Löschfrist | 90 Tage, automatisch. Bei einem Vorfall werden betroffene Auszüge bis zum Abschluss gesondert gesichert |
| Maßnahmen | Zugriff nur für zwei Personen, Abfragen werden protokolliert, Übertragung verschlüsselt |

Vergleiche das mit Abschnitt 3.1. Die Frage des Büroleiters hat jetzt eine kurze Antwort: Dafür sind die Daten nicht da, und so steht es im Verzeichnis, das er selbst unterschrieben hat.

### Technische und organisatorische Maßnahmen

Art. 32 DSGVO verlangt Sicherheit, die dem Risiko *für die Betroffenen* angemessen ist, und nennt als Beispiele Pseudonymisierung, Verschlüsselung, belastbare Systeme, schnelle Wiederherstellung und regelmäßiges Prüfen der Wirksamkeit [7]. Im Alltag heißen sie **TOM**. Der Rest dieses Buchs liefert sie dir. Die Regelmatrix, der Nachweis der Rücksicherung und der vierteljährliche Scan gehören genau in diesen Ordner.

Zwei verwandte Pflichten stehen in Art. 25: Datenschutz schon beim *Entwurf* mitdenken und die *Voreinstellung* sparsam wählen. Wer eine neue Software einführt, stellt deshalb vorher die Frage, was sie von Haus aus alles aufzeichnet und nach außen schickt.

### Verträge mit Dienstleistern

Verarbeitet jemand Daten in deinem Auftrag, braucht ihr einen **Vertrag zur Auftragsverarbeitung** (AV-Vertrag). Auch Fernwartung gehört dazu, wenn der Dienstleister dabei personenbezogene Daten sehen kann. Der Vertrag regelt unter anderem Weisungen, Vertraulichkeit, Unterauftragnehmer, Prüfrechte und das Löschen am Ende [7]. Bei Cloud-Diensten ergänzt ihn der C5-Bericht aus Kapitel 18. Er ersetzt ihn nicht.

### Löschen, das wirklich stattfindet

Eine Frist im Dokument löscht nichts. Richte die Löschung als Programm ein und prüfe sie wie jede andere Maßnahme: Suche einmal im Quartal nach dem ältesten Eintrag. Ist er älter als erlaubt, hast du einen Befund.

Denke auch an die Kopien: Datensicherungen, Auszüge auf dem eigenen Rechner, Ausdrucke. Für ausgemusterte Datenträger helfen die Schutzklassen aus Abschnitt 1.2.

### Rechte der Betroffenen

Menschen dürfen fragen, was über sie gespeichert ist, dürfen Fehler berichtigen und unter Bedingungen löschen lassen. Die Antwort muss in der Regel innerhalb eines Monats kommen (Art. 12 DSGVO). Kläre vorher, wie du in deinen Systemen nach einer Person suchst. Am Tag der Anfrage ist es dafür zu spät.

### Wenn etwas passiert

Eine Verletzung des Schutzes personenbezogener Daten ist binnen 72 Stunden zu melden, außer sie führt voraussichtlich nicht zu einem Risiko für die Betroffenen. Was dann zu tun ist, steht in Kapitel 20.

## 3.6 Die Datenschutz-Folgenabschätzung

Manche Vorhaben sind für die Betroffenen so riskant, dass vorher eine gründliche Prüfung nötig ist. Sie heißt **Datenschutz-Folgenabschätzung** (DSFA, data protection impact assessment) und steht in Art. 35 DSGVO. Im Kern ist sie eine Risikoanalyse wie in Kapitel 1, nur mit umgekehrter Blickrichtung: Es geht um den Schaden für die *Menschen*.

### Brauche ich eine?

![Entscheidungsweg: Gesetzlicher Regelfall, Muss-Liste der DSK, zwei oder mehr Kriterien, sonst Begründung festhalten](../images/dsfa.svg)

*Abbildung 3.2: Die Vorprüfung heißt Schwellwertanalyse. Auch ein Nein wird aufgeschrieben.*

Die Vorprüfung, die **Schwellwertanalyse**, hat drei Stufen.

**1. Ist es ein gesetzlicher Regelfall?** Art. 35 Abs. 3 DSGVO nennt drei [8]:

- eine systematische, automatisierte Bewertung von Menschen, von der ernste Entscheidungen abhängen
- die *umfangreiche* Verarbeitung besonders heikler Daten nach Art. 9 oder von Angaben zu Straftaten
- die systematische, umfangreiche Überwachung öffentlich zugänglicher Bereiche

**2. Steht es auf der Muss-Liste?** Die DSK hat für private Stellen 17 Verarbeitungen zusammengestellt [9]. Drei davon können ein Netz betreffen:

- **Nr. 8:** umfangreiche Verarbeitung von Daten über das Verhalten von Beschäftigten, wenn daraus Folgen für sie entstehen können. Als Beispiele nennt die Liste die zentrale Aufzeichnung der Internetnutzung und Systeme gegen Datenabfluss, die Profile bilden
- **Nr. 4:** umfangreiche Verarbeitung von Aufenthaltsorten
- **Nr. 12:** Menschen über WLAN- oder Bluetooth-Signale ihrer Geräte verfolgen

Für Behörden und Hochschulen führen die Aufsichtsbehörden der Länder eigene Listen.

**3. Treffen mehrere Kriterien zu?** Die europäischen Aufsichtsbehörden nennen neun Anzeichen für ein hohes Risiko. Ab zwei Treffern ist eine DSFA meist nötig, manchmal genügt einer [9]:

| Nr. | Kriterium |
|---|---|
| 1 | Menschen werden bewertet oder eingestuft |
| 2 | Entscheidungen fallen automatisch und haben spürbare Folgen |
| 3 | Menschen werden systematisch beobachtet |
| 4 | Es geht um vertrauliche oder höchst persönliche Daten |
| 5 | Der Umfang ist groß |
| 6 | Datenbestände werden abgeglichen oder zusammengeführt |
| 7 | Betroffene sind schutzbedürftig, etwa Kinder, Patienten oder Beschäftigte |
| 8 | Neue Technik wird eingesetzt |
| 9 | Betroffene werden an der Ausübung eines Rechts oder der Nutzung eines Dienstes gehindert |

Beschäftigte gelten als schutzbedürftig, weil sie von ihrem Arbeitgeber abhängen. Bei Technik, die sie beobachtet, sind deshalb schnell zwei Kriterien erfüllt.

Lautet das Ergebnis Nein, halte es mit Begründung und Datum fest. Diese halbe Seite ist im Zweifel dein Nachweis.

### Wie läuft sie ab?

Art. 35 Abs. 7 schreibt vier Bestandteile vor [8]. Mit dem, was du schon kannst, sind sie gut zu schaffen:

1. **Beschreiben.** Was wird wofür verarbeitet, mit welchen Systemen, wohin fließen die Daten? Der Eintrag im Verzeichnis ist der Anfang, ein Netzplan hilft.
2. **Notwendigkeit prüfen.** Geht es auch mit weniger Daten, kürzer oder ganz ohne Personenbezug?
3. **Risiken für die Betroffenen bewerten.** Gehe die sieben Gewährleistungsziele durch und frage bei jedem, was schiefgehen kann. Rechne auch mit Missbrauch von innen.
4. **Maßnahmen festlegen.** Danach bewertest du das Restrisiko neu.

Die Datenschutzbeauftragte wird dabei um Rat gefragt, sofern es eine gibt. Wo es passt, holst du auch die Sicht der Betroffenen ein, zum Beispiel über den Betriebsrat. Verantwortlich bleibt die Leitung.

Bleibt das Risiko trotz aller Maßnahmen *hoch*, muss die Organisation *vor* dem Start die Aufsichtsbehörde fragen (Art. 36 DSGVO). Das ist ein Warnsignal. Meist ist es besser, das Vorhaben zu ändern.

Eine DSFA ist nicht für die Ablage. Ändert sich das System oder die Bedrohung, prüfst du sie erneut. Der Jahresplan aus Kapitel 20 ist ein guter Ort für den Termin.

### Ein Ausschnitt als Beispiel

Für die Sammelstelle, so wie Jonas sie *zuerst* gebaut hatte:

| Gewährleistungsziel | Was kann den Menschen passieren? | Risiko | Maßnahme | Danach |
|---|---|---|---|---|
| Nichtverkettung | Der Arbeitgeber wertet aus, wer sich wegbewirbt | hoch | Zweck festgelegt, Abfrage nur zu zweit und mit Anlass, Abfragen protokolliert | mittel |
| Datenminimierung | Webadressen verraten Krankheiten oder Schulden | hoch | Nur Name der Gegenstelle, Kategorien Gesundheit und Banken ausgenommen | mittel |
| Transparenz | Beschäftigte wissen nichts von der Aufzeichnung | hoch | Information vor dem Start, Vereinbarung mit allen | gering |
| Vertraulichkeit | Ein Angreifer erbeutet das Protokoll | mittel | 90 Tage Frist, Verschlüsselung, eigene Zone | gering |

Kein Eintrag in der zweiten Spalte handelt vom Büro. Fällt dir beim Ausfüllen nur „Imageschaden“ ein, bist du in die falsche Blickrichtung gerutscht.

> **Zum Stand:** Die EU verhandelt unter dem Namen *Digital Omnibus* über Änderungen der DSGVO. Die Kommission will Pannen nur noch bei voraussichtlich hohem Risiko und binnen 96 statt 72 Stunden melden lassen und die nationalen DSFA-Listen durch eine europäische ersetzen [10]. Der Rat unterstützt das seit dem 21. Oktober 2026 im Grundsatz [11]. Im Parlament lag im Oktober 2026 erst ein Berichtsentwurf der Ausschüsse vor [12]. Es gilt also das bisherige Recht.

## 3.7 Übung: Dein erstes Verzeichnis

Wähle ein System aus deinem Netz, das Menschen beobachten *könnte*: den Webproxy, das VPN, den WLAN-Controller, die Türschließanlage oder eine Kamera. Hast du keines, nimm das Gast-WLAN des Planungsbüros. Es speichert je Gerät die Hardwareadresse, den Zugangspunkt und die Zeit, bisher ohne Frist.

**Schritt 1: Nachsehen (15 Minuten).** Finde heraus, was das System *wirklich* speichert. Verlass dich nicht auf das Handbuch, sieh dir einen Eintrag an. Bei fremden Systemen brauchst du dafür die Erlaubnis aus Kapitel 2.

**Schritt 2: Verzeichnis (20 Minuten).** Fülle die Tabelle aus Abschnitt 3.5 aus. Streiche danach jedes Datenfeld, für das du beim Zweck keinen Satz findest.

**Schritt 3: Schwellwertanalyse (15 Minuten).** Gehe die drei Stufen durch und schreibe das Ergebnis mit Begründung auf.

**Schritt 4: Zwei Einstufungen (10 Minuten).** Bestimme den Schutzbedarf der Daten einmal für die Organisation und einmal für die Betroffenen.

<details>
<summary>Musterlösung für das Gast-WLAN</summary>

**Verzeichnis (Auszug):** Zweck ist, Störungen zu beheben und Missbrauch aufzuklären. Nötig sind dafür Hardwareadresse, Zugangspunkt und Zeit für wenige Tage. Löschfrist: 7 Tage, automatisch. Eine Auswertung, welcher Gast wie oft und wie lange da war, gehört nicht zum Zweck.

**Schwellwertanalyse:** Ein gesetzlicher Regelfall liegt nicht vor, der Umfang ist klein. Nr. 12 der Muss-Liste erfasst das Verfolgen von Menschen über Funksignale. Das Büro tut das nicht, solange es die Daten nur zur Störungssuche nutzt und schnell löscht. Von den neun Kriterien trifft höchstens eines teilweise zu, die systematische Beobachtung. Ergebnis: keine DSFA, Begründung und Datum festgehalten. Ein Einkaufszentrum, das mit denselben Daten Laufwege auswertet, käme zum gegenteiligen Ergebnis. *Gleiche Technik, anderer Zweck.*

**Schutzbedarf:** Für das Büro normal. Für die Gäste ebenfalls normal, solange nur sieben Tage gespeichert werden. Bei einem Jahr ließe sich ablesen, wer wann mit wem im Haus war. Dann wäre er hoch.

</details>

### So prüfst du deine Lösung

- Eine andere Person versteht den Zweck, ohne nachzufragen.
- Zu jedem gespeicherten Feld gibt es einen Grund.
- Die Löschfrist setzt ein Programm durch, und du hast den ältesten Eintrag nachgesehen.
- Die Schwellwertanalyse nennt ein Ergebnis, eine Begründung und ein Datum.
- Deine Risiken beschreiben den Schaden für Menschen, nicht für die Organisation.

## 3.8 Zusammenfassung

- IT-Sicherheit schützt die Organisation, Datenschutz schützt die Menschen hinter den Daten. Beide nutzen oft dieselben Maßnahmen.
- Auch ein perfekt gesichertes System kann den Datenschutz verletzen, wenn der Zweck fehlt oder überdehnt wird.
- Die DSGVO gilt unmittelbar. Das BDSG ergänzt sie für private Stellen und Bundesbehörden, Landesgesetze für Hochschulen und Behörden der Länder.
- Zweck, Umfang und Löschfrist werden festgelegt, bevor gesammelt wird.
- Die DSK ist der Zusammenschluss der Aufsichtsbehörden. Ihre Papiere sind keine Gesetze, zeigen aber, wie die Aufsicht denkt.
- Eine DSFA ist eine Risikoanalyse aus Sicht der Betroffenen. Ob du sie brauchst, klärt die Schwellwertanalyse, und auch ein Nein wird begründet.

### Kontrollfragen

1. Eine Kundendatenbank ist verschlüsselt, streng zugriffsgeschützt und gut gesichert. Kann sie trotzdem gegen den Datenschutz verstoßen?
2. Du ersetzt im Protokoll alle Benutzernamen durch Nummern und bewahrst die Zuordnung im Tresor auf. Gilt die DSGVO noch?
3. Ein Büro mit acht Leuten sagt: „Das Verzeichnis gilt erst ab 250 Beschäftigten.“ Stimmt das?
4. Ist ein Beschluss der DSK für dein Unternehmen verbindlich?
5. Warum genügt es bei einer DSFA nicht, das Risiko „Imageschaden“ zu bewerten?

<details>
<summary>Antworten</summary>

1. Ja. Vielleicht fehlt die Rechtsgrundlage, es werden zu viele Daten gespeichert, oder es wird nie gelöscht. Sicherheit ist nur einer der Grundsätze.
2. Ja. Das ist Pseudonymisierung. Mit der Liste aus dem Tresor lässt sich der Bezug wiederherstellen.
3. Nach dem Recht vom Dezember 2026 nicht. Die Ausnahme greift nicht, wenn Daten mehr als gelegentlich verarbeitet werden. Schon Lohnabrechnung und Protokolle laufen ständig. Die bereits beschlossene Lockerung würde das Büro weitgehend befreien, sobald sie in Kraft ist.
4. Nein, er bindet nur die Mitglieder der DSK. Er zeigt aber, wie deine Aufsichtsbehörde den Fall voraussichtlich beurteilt.
5. Das ist ein Schaden für die Organisation. Die DSFA fragt nach den Folgen für die Betroffenen, zum Beispiel Nachteile im Beruf, finanzielle Verluste oder Bloßstellung.

</details>

### Neue Begriffe

Datenschutz, Personenbezogene Daten, Pseudonymisierung, DSGVO, BDSG, Zweckbindung, Datenminimierung, Gewährleistungsziel, Standard-Datenschutzmodell, Verzeichnis von Verarbeitungstätigkeiten, TOM, Auftragsverarbeitung, Datenschutzkonferenz, Datenschutz-Folgenabschätzung, Schwellwertanalyse. Kurze Erklärungen stehen im Glossar (Kapitel 21).

### Ausblick

Damit steht der Rahmen: Du kennst deine Risiken, deine Erlaubnis und die Rechte der Menschen in deinem Netz. Jetzt beginnt die Technik. Kapitel 4 erklärt, was du beim Aufbau des Labors schon benutzt hast: Adressen, Netze und Ports. Dort findest du auch heraus, welche Dienste auf deinem Rechner lauschen.

## Quellen

1. Datenschutzkonferenz: Das Standard-Datenschutzmodell, Version 3.1a (Version 3.1 beschlossen am 14. Mai 2024), Abschnitt C1, <https://www.datenschutz-mv.de/static/DS/Dateien/Datenschutzmodell/SDM-Methode-V31a.pdf>
2. Bundesdatenschutzgesetz, §§ 1 und 26, <https://www.gesetze-im-internet.de/bdsg_2018/>
3. Hessischer Beauftragter für Datenschutz: Handreichung zum Beschäftigtendatenschutz nach dem Urteil C-34/21, Mai 2023, <https://datenschutz.hessen.de/sites/datenschutz.hessen.de/files/2023-05/handreichung_beschaeftigtendatenschutz_eugh-urteil.pdf>
4. § 38 BDSG, <https://www.gesetze-im-internet.de/bdsg_2018/__38.html>
5. Asshoff Legal: Datenschutzbeauftragter abgeschafft? § 38 BDSG, Stand 8. Dezember 2026, <https://asshoff.legal/artikel/datenschutzbeauftragter-pflicht-abschaffung-38-bdsg-buerokratieabbau-2026.html>; Bundesregierung: Ergebnisse der Kabinettssitzung vom 9. Dezember 2026, <https://www.bundesregierung.de/breg-de/aktuelles/bundeskabinett-ergebnisse-2464072>
6. Datenschutzkonferenz: Geschäftsordnung, Stand Februar 2024, <https://www.datenschutzkonferenz-online.de/media/dsk/Geschaeftsordnung_DSK_Stand_Februar-2024.pdf>
7. DSGVO, Kapitel IV (Art. 25, 28, 30, 32, 33 und 36), <https://www.buzer.de/gesetz/14095/b43733.htm>
8. Art. 35 DSGVO, <https://lxgesetze.de/dsgvo/35>
9. Datenschutzkonferenz: Liste von Verarbeitungsvorgängen nach Art. 35 Abs. 4 DS-GVO für den nichtöffentlichen Bereich, Version 1.1, 17. Oktober 2018, <https://datenschutz-hamburg.de/fileadmin/user_upload/HmbBfDI/Datenschutz/Informationen/DSFA_Muss-Liste_fuer_den_nicht-oeffentlicher_Bereich_-_Stand_17.10.2018.pdf>. Die neun Kriterien stammen aus dem dort genannten Arbeitspapier WP 248 rev. 01.
10. Europäische Kommission: Vorschlag COM(2025) 837, 19. November 2025, <https://eur-lex.europa.eu/legal-content/EN/TXT/HTML/?uri=CELEX:52025PC0837>
11. Rat der EU: Verhandlungsmandat, Dokument 14756/26, 22. Oktober 2026, <https://data.consilium.europa.eu/doc/document/ST-14756-2026-INIT/en/pdf>, und Pressemitteilung vom 21. Oktober 2026
12. Europäisches Parlament: Verfahren 2025/0360(COD), Stand 27. Oktober 2026, <https://oeil.europarl.europa.eu/oeil/en/procedure-file?reference=2025/0360(COD)>
13. Rat der EU: Verordnung „Omnibus IV“, PE-CONS 49/26, Verfahren 2025/0130(COD), <https://data.consilium.europa.eu/doc/document/PE-49-2026-INIT/en/pdf>; Tagesordnung der A-Punkte vom 11. Dezember 2026, Dokument 16927/26, <https://data.consilium.europa.eu/doc/document/ST-16927-2026-INIT/en/pdf>
