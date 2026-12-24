# Datenschutz und IT-Sicherheit

**Lernziel:** Nach diesem Kapitel kannst du für ein System in deinem Netz sagen, welche personenbezogenen Daten es verarbeitet, das Verzeichnis dafür ausfüllen und begründet entscheiden, ob eine Datenschutz-Folgenabschätzung nötig ist. Du kannst die Risiken eines Projekts für die Organisation und für die Menschen in einer gemeinsamen Analyse behandeln und mit dem Standard-Datenschutzmodell aus einem Ziel eine prüfbare Maßnahme machen.

**Voraussetzungen:** Kapitel @sicherheit-als-prozess und @recht-und-labor. Für die Übung brauchst du nur etwas zu schreiben.

> **Zum Stand:** Dieses Kapitel beschreibt die Rechtslage in Deutschland im Dezember 2026 aus Sicht der Technik. Die Aussagen wurden mit den Gesetzestexten und den Veröffentlichungen der Aufsichtsbehörden abgeglichen, aber von keiner Juristin und keinem Juristen geprüft. Das Kapitel ersetzt keine Rechtsberatung. In deiner Organisation ist die Datenschutzbeauftragte die richtige Ansprechpartnerin, sofern es eine gibt.

## Das Protokoll, das zu viel wusste

Nach dem Vorfall aus Kapitel @sicherheit-als-prozess will das Planungsbüro es besser machen. Jonas richtet eine zentrale Sammelstelle ein, die jeden Webzugriff aufzeichnet: Rechner, Uhrzeit, Adresse der Website. Aufgehoben wird alles, man weiß ja nie. Für die Sicherheit ist das ein Gewinn. Beim nächsten Schadprogramm ließe sich nachsehen, womit es gesprochen hat.

Ein halbes Jahr später steht der Büroleiter in der Tür. Zwei Leute haben gekündigt, und er möchte wissen, wer sonst noch auf Stellenbörsen unterwegs ist. „Das steht doch bei dir im Protokoll.“

Es steht dort. Außerdem steht dort, wer sich über eine Krankheit informiert hat, wer eine Schuldnerberatung sucht und wer bei der Gewerkschaft war. Jonas hat ein Werkzeug gegen Angreifer gebaut und dabei, ohne es zu merken, eine Überwachungsanlage für zwölf Menschen.

Drei Dinge sind schiefgegangen, und keines davon ist ein technischer Fehler:

1. **Der Zweck stand nirgends.** Deshalb konnte ihn jemand nachträglich erfinden.
2. **Es gab keine Löschfrist.** Sechs Monate alte Einträge nützen der Abwehr kaum noch, dem Ausforschen schon.
3. **Niemand wusste davon.** Die Beschäftigten hat keiner informiert.

Dieses Kapitel zeigt, wie Jonas dieselbe Sammelstelle so baut, dass sie Angreifer findet und die Menschen schützt.

## Zwei Blickwinkel auf dieselben Daten

IT-Sicherheit und Datenschutz werden oft in einem Atemzug genannt. Sie benutzen auch viele gleiche Maßnahmen: Verschlüsselung, Zugriffsrechte, Datensicherung. Sie stellen aber verschiedene Fragen.

![Links blickt die IT-Sicherheit auf den Schaden für die Organisation, rechts der Datenschutz auf den Schaden für die Menschen, in der Mitte liegen gemeinsame Maßnahmen](../images/zwei-blickwinkel.svg)

*Abbildung: Beide schützen dieselben Daten, aber nicht dieselben Interessen.*

| | IT-Sicherheit | Datenschutz |
|---|---|---|
| Wen schützt sie? | Die Organisation und ihre Werte | Die Menschen, deren Daten verarbeitet werden |
| Welche Daten? | Alle, auch Baupläne und Rezepte | Nur personenbezogene |
| Wer gilt als Gefahr? | Angreifer, Fehler, höhere Gewalt | Dieselben, dazu *die Organisation selbst* |
| Leitfrage | Was passiert uns, wenn das schiefgeht? | Was passiert *ihnen*, auch wenn alles wie geplant läuft? |

An Jonas' Fall siehst du, wie weit die beiden Leitfragen auseinanderliegen. Jonas' Sammelstelle war aus Sicht der IT-Sicherheit einwandfrei: verschlüsselt übertragen, gegen Änderungen geschützt, täglich gesichert. Das Problem war nicht, dass Fremde herankamen. Das Problem war der erlaubte Gebrauch.

> **Merksatz:** Datensicherheit fragt, ob nur Befugte an die Daten kommen. Datenschutz fragt, ob die Befugten sie überhaupt haben sollten.

### Sieben Ziele statt drei

Aus Kapitel @sicherheit-als-prozess kennst du Vertraulichkeit, Integrität und Verfügbarkeit. Der Datenschutz übernimmt sie und fügt vier hinzu. Das **Standard-Datenschutzmodell** (Standard Data Protection Model, SDM) der deutschen Aufsichtsbehörden nennt alle sieben **Gewährleistungsziele** (protection goals) [1]. Hier lernst du sie kennen, in Abschnitt @mit-dem-sdm-von-der-pflicht-zur-maßnahme arbeitest du damit:

| Gewährleistungsziel | Frage | Bei der Sammelstelle |
|---|---|---|
| **Vertraulichkeit** | Wer darf es sehen? | Nur zwei Personen haben Zugriff |
| **Integrität** | Ist es unverändert und richtig? | Einträge lassen sich nicht nachträglich ändern |
| **Verfügbarkeit** | Ist es da, wenn man es braucht? | Die Protokolle überstehen den Ausfall eines Servers |
| **Datenminimierung** (data minimisation) | Brauchen wir das alles? | Name der Website ja, vollständige Adresse nein |
| **Nichtverkettung** (unlinkability) | Bleiben Zwecke getrennt? | Kein Abgleich mit Arbeitszeiten oder Personalakten |
| **Transparenz** (transparency) | Können Betroffene und Prüfer verstehen, was geschieht? | Die Beschäftigten wissen, was aufgezeichnet wird |
| **Intervenierbarkeit** (intervenability) | Können Betroffene ihre Rechte durchsetzen? | Auskunft und Löschung sind technisch möglich |

### Wo sich beide in die Quere kommen

Meistens ziehen sie am selben Strang. An einigen Stellen musst du abwägen:

| Die IT-Sicherheit möchte | Der Datenschutz möchte | Ein tragfähiger Mittelweg |
|---|---|---|
| Protokolle lange aufheben | früh löschen | Feste Frist, bei einem Vorfall nur die betroffenen Teile gesondert sichern |
| Alles aufzeichnen | nur Nötiges | Erst die Frage festlegen, dann die Felder |
| Verschlüsselten Verkehr aufbrechen und prüfen | Inhalte nicht lesen | Auf Namen und Metadaten stützen, Ausnahmen für Banken und Gesundheit |
| Datensicherungen unveränderlich machen | auf Verlangen löschen | Sicherungen laufen nach fester Frist ab, beim Zurückspielen wird erneut gelöscht |

### Schutzbedarf aus zwei Richtungen

Auch der **Schutzbedarf** aus Abschnitt @was-geschützt-werden-soll-die-schutzziele kann verschieden ausfallen. Die Liste, wer in der Kantine vegetarisch isst, ist für das Büro belanglos: normal. Stehen darin aber auch Unverträglichkeiten oder religiöse Speisevorschriften, geht es um Gesundheit und Religion. Für die Betroffenen kann eine Veröffentlichung ernste Folgen haben.

Stufe deshalb zweimal ein, einmal für die Organisation und einmal für die Menschen. Für die Technik gilt am Ende der *höhere* Wert.

## Die Regeln: DSGVO, BDSG und Landesrecht

Datenschutz ist ein Grundrecht. Artikel 8 der EU-Grundrechtecharta schützt personenbezogene Daten ausdrücklich. In Deutschland leitete das Bundesverfassungsgericht 1983 im Volkszählungsurteil aus dem Grundgesetz das Recht auf **informationelle Selbstbestimmung** (informational self-determination) ab: Grundsätzlich entscheidet jeder selbst, wer seine Daten bekommt und wofür [14]. Daraus folgt die Grundregel, die alles Weitere erklärt: Personenbezogene Daten zu verarbeiten ist verboten, solange es keine Erlaubnis gibt.

Drei Ebenen füllen das aus:

| Regelwerk | Gilt für | Was steht darin? |
|---|---|---|
| **DSGVO** (Datenschutz-Grundverordnung, englisch General Data Protection Regulation, GDPR) | Alle Organisationen in der EU, unmittelbar | Grundsätze, Rechte der Betroffenen, Pflichten, Bußgelder |
| **BDSG** (Bundesdatenschutzgesetz, Federal Data Protection Act) | Bundesbehörden und private Stellen in Deutschland | Ergänzungen, wo die DSGVO Spielraum lässt: Beschäftigte, Datenschutzbeauftragte, Aufsicht |
| **Landesdatenschutzgesetze** | Behörden und Einrichtungen der Länder, darunter staatliche Hochschulen | Dasselbe für den öffentlichen Bereich des Landes |

Die DSGVO geht vor. Wo sie unmittelbar gilt, ist für das BDSG kein Platz [2]. Arbeitest du an einer staatlichen Hochschule, schlage im Datenschutzgesetz *deines Landes* nach und nicht im BDSG. Für Telekommunikation kommt das TDDDG hinzu, das du aus Abschnitt @daten-die-du-nebenbei-siehst kennst.

### Was sind personenbezogene Daten?

**Personenbezogene Daten** (personal data) sind alle Informationen, die sich auf eine bestimmte oder bestimmbare Person beziehen (Art. 4 DSGVO). *Bestimmbar* reicht weit. In deinem Netz gehören meistens dazu:

- Benutzernamen, E-Mail-Adressen, Anmeldezeiten
- IP- und Hardwareadressen, sobald sich ein Gerät einer Person zuordnen lässt
- Standorte aus dem WLAN: welches Telefon wann an welchem Zugangspunkt war
- Protokolle von Webproxy, VPN, DNS und Türschließanlage

### Pseudonym oder anonym?

Einen Namen durch eine Nummer zu ersetzen und die Zuordnung getrennt und geschützt aufzubewahren, heißt **Pseudonymisierung** (pseudonymisation). Das senkt das Risiko. Solange du die Liste hast, die Nummern und Namen verbindet, bleiben die Daten für dich aber personenbezogen. Gibst du sie *ohne* die Liste weiter, kommt es darauf an, ob der Empfänger die Personen mit vertretbaren Mitteln wiedererkennen kann. Kann er das nicht, sind sie für ihn nicht personenbezogen, für dich schon. So hat es der Europäische Gerichtshof 2025 entschieden [15].

Bei der **Anonymisierung** (anonymisation) kann niemand den Bezug mit vertretbarem Aufwand wiederherstellen. Dann gilt die DSGVO nicht mehr. Diese Schwelle liegt höher, als sie aussieht:

| Verfahren im Protokoll | Ergebnis |
|---|---|
| Benutzername durch eine Zufallsnummer ersetzt, Zuordnung im Tresor | pseudonym |
| IP-Adresse durch ihren Hashwert ersetzt | pseudonym. Es gibt nur gut vier Milliarden IPv4-Adressen, ein Rechner probiert alle durch |
| Name entfernt, aber Abteilung, Alter und Arbeitszeit belassen | oft noch bestimmbar. In einem Büro mit zwölf Leuten genügt das |
| Nur Summen: „412 gesperrte Zugriffe am Dienstag“ | anonym, solange die Gruppe groß genug ist |

### Besonders geschützt: Art. 9 und Art. 10

Zwei Arten von Daten sind so heikel, dass die gewöhnliche Erlaubnis nicht reicht.

**Besondere Kategorien personenbezogener Daten** (special categories of personal data) zählt Art. 9 DSGVO auf: rassische und ethnische Herkunft, politische Meinung, Religion und Weltanschauung, Gewerkschaft, Gesundheit, Sexualleben und sexuelle Orientierung, genetische Daten sowie biometrische Daten, mit denen man jemanden eindeutig erkennt. Sie zu verarbeiten ist verboten, außer eine der zehn Ausnahmen in Absatz 2 greift [16]. Drei davon triffst du am ehesten:

- Die Person hat *ausdrücklich* eingewilligt.
- Es ist nötig, um Rechte oder Pflichten aus dem Arbeits- oder Sozialrecht wahrzunehmen, und ein Gesetz oder Tarifvertrag lässt es zu. Beispiel: Krankmeldungen.
- Es geht um Behandlung oder Arbeitsmedizin durch Menschen mit Schweigepflicht.

Eine Ausnahme ersetzt die Rechtsgrundlage nach Art. 6 nicht. Du brauchst beides [17]. Und eine fehlt in der Liste: das berechtigte Interesse. Der übliche Grund für Sicherheitsprotokolle trägt hier also nicht.

Das betrifft auch Systeme, die niemand dafür gebaut hat. Es genügt, dass sich die Angabe durch Nachdenken erschließen lässt. Der Europäische Gerichtshof hat 2024 schon die Bestellung eines rezeptfreien, aber apothekenpflichtigen Medikaments als Gesundheitsdatum eingestuft [18]. Jonas' Protokoll mit den Adressen von Klinikseiten und Beratungsstellen lag gefährlich nah daran.

**Daten über Straftaten** regelt Art. 10. Angaben über Verurteilungen und Straftaten dürfen nur unter behördlicher Aufsicht verarbeitet werden oder wenn ein Gesetz es erlaubt und die Betroffenen schützt [16]. Ein berechtigtes Interesse allein reicht auch hier nicht. In der IT begegnet dir das an zwei Stellen: beim Führungszeugnis in der Bewerbungsmappe und bei der Akte zu einem Vorfall, in der ein Kollege als Verdächtiger steht. Ob schon der bloße Verdacht unter Art. 10 fällt, sagt der Wortlaut nicht. Behandle die Akte so, als täte er es. Einen guten Maßstab für Ermittlungen gegen Beschäftigte gibt § 26 Abs. 1 BDSG, auch wenn seine Anwendbarkeit umstritten ist (siehe unten): dokumentierte Anhaltspunkte und eine Abwägung [2].

Für deine Arbeit folgt daraus:

| Frage | Bei Daten nach Art. 9 und 10 |
|---|---|
| Schutzbedarf | Für die Betroffenen in der Regel hoch |
| Verzeichnis | Nach geltendem Recht immer nötig, unabhängig von der Größe (Art. 30 Abs. 5) |
| Folgenabschätzung | Bei *umfangreicher* Verarbeitung Pflicht, siehe Abschnitt @die-datenschutz-folgenabschätzung |
| Maßnahmen | Bei Art. 9 nennt § 22 Abs. 2 BDSG Beispiele: Zugriff beschränken, Eingaben und Änderungen nachvollziehen, pseudonymisieren, verschlüsseln, Beteiligte schulen, Wirksamkeit prüfen [2] |
| Beste Maßnahme | Gar nicht erst sammeln |

> **Praxistipp:** Suche nach Freitextfeldern. In „Bemerkung“ steht früher oder später „kommt wegen Chemo erst um zehn“. Ein Auswahlfeld mit „später da“ hätte genügt.

### Sieben Grundsätze, in Technik übersetzt

Art. 5 DSGVO nennt die Grundsätze. Für jeden gibt es etwas, das du einstellen oder aufschreiben kannst:

| Grundsatz | Was er für dein Netz heißt |
|---|---|
| Rechtmäßigkeit, Fairness, Transparenz | Rechtsgrundlage benennen, Betroffene vorher informieren |
| Zweckbindung (purpose limitation) | Den Zweck aufschreiben, *bevor* du sammelst. Zwecke, die damit nicht vereinbar sind, sind ausgeschlossen |
| Datenminimierung | Felder weglassen, die du für den Zweck nicht brauchst |
| Richtigkeit | Zeitabgleich, eindeutige Zuordnung von Geräten |
| Speicherbegrenzung (storage limitation) | Löschfrist, die ein Programm durchsetzt, nicht das Gedächtnis |
| Integrität und Vertraulichkeit | Alles aus den Kapiteln @kryptografie bis @schwachstellen |
| Rechenschaftspflicht (accountability) | Du musst *belegen* können, dass du dich daran hältst |

Der letzte Grundsatz macht den Nachweis zu deiner Aufgabe.

### Ohne Rechtsgrundlage geht nichts

Jede Verarbeitung braucht einen der Gründe aus Art. 6 DSGVO. Für Technik im Betrieb sind vier wichtig:

- **Vertrag:** Das Konto eines Mitarbeiters ist nötig, damit er arbeiten kann.
- **Rechtliche Pflicht:** Ein Gesetz verlangt die Aufbewahrung, zum Beispiel bei Rechnungen.
- **Berechtigtes Interesse:** Du wägst dein Interesse gegen das der Betroffenen ab und schreibst das Ergebnis auf. Netz- und Informationssicherheit nennt die DSGVO in Erwägungsgrund 49 ausdrücklich als solches Interesse, soweit die Verarbeitung dafür unbedingt notwendig und verhältnismäßig ist. Behörden können sich bei ihren Aufgaben nicht darauf berufen. Sie brauchen eine gesetzliche Aufgabe.
- **Einwilligung:** Sie muss freiwillig sein. Zwischen Arbeitgeber und Beschäftigten ist das selten der Fall, darum taugt sie hier meist nicht.

Für Beschäftigte gibt es im BDSG den § 26. Seit einem Urteil des Europäischen Gerichtshofs von 2023 zu einer fast gleichlautenden Vorschrift aus Hessen (C-34/21) ist zweifelhaft, ob sein erster Absatz noch anwendbar ist. Die hessische Aufsichtsbehörde rät, sich direkt auf die DSGVO zu stützen, für Maßnahmen der IT-Sicherheit etwa auf das berechtigte Interesse [3]. Ein Betriebsrat redet bei Technik, die Verhalten überwachen kann, außerdem mit.

### Was droht?

Für Verstöße gegen die Grundsätze sieht Art. 83 DSGVO Bußgelder bis zu 20 Millionen Euro oder 4 Prozent des weltweiten Jahresumsatzes vor, für Verstöße gegen Pflichten wie Verzeichnis, Sicherheit oder Folgenabschätzung bis zu 10 Millionen oder 2 Prozent. Es gilt jeweils der höhere Betrag. Kleine Büros trifft das in dieser Höhe nicht. Schadenersatz an Betroffene und der Verlust von Vertrauen kommen aber auch dort vor.

## Wer ist wofür zuständig?

| Rolle | Wer ist das? | Aufgabe |
|---|---|---|
| **Verantwortlicher** (controller) | Die Organisation, vertreten durch ihre Leitung | Entscheidet über Zweck und Mittel, haftet |
| **Auftragsverarbeiter** (processor) | Ein Dienstleister, der nach Weisung arbeitet: Hoster, Fernwartung, Cloud-Anbieter | Braucht einen Vertrag nach Art. 28 DSGVO |
| **Datenschutzbeauftragte** (data protection officer) | Eine interne oder externe Person mit Fachkunde | Berät und überwacht, entscheidet nicht |
| **Aufsichtsbehörde** (supervisory authority) | Meist die Datenschutzbeauftragte des Bundeslandes | Prüft, berät, verhängt Bußgelder |

Du als Administrator bist keine dieser vier. Du bist aber oft die einzige Person, die weiß, was ein System *tatsächlich* speichert. Ohne deine Auskunft kann niemand in dieser Tabelle seine Arbeit machen.

### Wann ist eine Datenschutzbeauftragte Pflicht?

Private Stellen in Deutschland müssen sie nach § 38 BDSG benennen, wenn in der Regel mindestens 20 Personen ständig mit der automatisierten Verarbeitung personenbezogener Daten beschäftigt sind [4]. Unabhängig von dieser Zahl ist sie Pflicht, sobald eine Verarbeitung eine Datenschutz-Folgenabschätzung braucht. Behörden und staatliche Hochschulen brauchen immer eine (Art. 37 DSGVO).

> **Zum Stand:** Die Bundesregierung will § 38 BDSG streichen. Das Kabinett hat den Gesetzentwurf am 9. Dezember 2026 beschlossen, der vorausgegangene Entwurf des Innenministeriums nannte den 1. Januar 2028 als Termin [5]. Der Bundestag hat noch nicht entschieden, die Pflicht besteht also weiter. Die Pflichten der DSGVO blieben auch danach bestehen, nur wäre in vielen kleinen Betrieben niemand mehr eigens dafür benannt.

### Die Datenschutzkonferenz (DSK)

Deutschland hat eine Aufsichtsbehörde des Bundes und mehrere der Länder. Damit sie dieselbe Vorschrift nicht verschieden auslegen, stimmen sie sich in der **Datenschutzkonferenz** (DSK, German Data Protection Conference) ab. Ihr gehören die Datenschutzbeauftragten des Bundes und der Länder an, dazu das Bayerische Landesamt für Datenschutzaufsicht [6].

Die DSK ist keine Behörde und erlässt keine Gesetze. Ihre Beschlüsse binden nur ihre Mitglieder. Praktisch wiegen sie trotzdem schwer: Wer sich danach richtet, weiß, wie die eigene Aufsicht den Fall voraussichtlich sieht. Diese Veröffentlichungen helfen dir bei der Arbeit:

| Veröffentlichung | Wozu sie dient |
|---|---|
| **Kurzpapiere** | Ein Thema auf wenigen Seiten, Nr. 5 zur Folgenabschätzung |
| **Orientierungshilfen** | Ausführliche Hinweise zu einem Einsatzgebiet |
| **Beschlüsse und Entschließungen** | Auslegung von Vorschriften, Stellungnahmen zur Politik |
| **Muss-Liste** | Verarbeitungen, die immer eine Folgenabschätzung brauchen |
| **Standard-Datenschutzmodell** | Methode, um aus Rechtssätzen technische Maßnahmen abzuleiten, siehe Abschnitt @mit-dem-sdm-von-der-pflicht-zur-maßnahme |

Du findest alles auf <https://www.datenschutzkonferenz-online.de>.

> **Verwechslungsgefahr:** Mit „DSK“ kürzen manche Organisationen auch ihr *Datenschutzkonzept* ab. Das ist ein internes Dokument, in dem Zwecke, Zuständigkeiten, Löschfristen und Maßnahmen gesammelt stehen. In diesem Buch meint DSK immer die Konferenz.

## Was du liefern musst

### Das Verzeichnis von Verarbeitungstätigkeiten

Art. 30 DSGVO verlangt eine Liste aller Verarbeitungen (records of processing activities). Für Organisationen unter 250 Beschäftigten gibt es zwar eine Ausnahme. Sie greift aber nicht, wenn die Verarbeitung mehr als gelegentlich stattfindet [7]. Protokolle, Konten und Gehälter laufen ständig, also braucht fast jeder ein Verzeichnis. Das ändert sich bald: Der Rat hat am 11. Dezember 2026 eine Verordnung beschlossen, nach der das Verzeichnis unter 1000 Beschäftigten meist entfällt [13]. Pflicht bleibt es dort nur für Verarbeitungen mit voraussichtlich hohem Risiko und für solche, die schon nach der DSGVO eine Datenschutzbeauftragte erfordern. Die Verordnung gilt ab dem zwanzigsten Tag nach ihrer Veröffentlichung im Amtsblatt der EU. Mitte Dezember 2026 stand diese noch aus. Sieh nach, bevor du dich auf die alte oder die neue Regel berufst. Nützlich bleibt die Liste auch ohne Pflicht: Ohne sie weißt du nicht, was du schützen, löschen oder beauskunften musst.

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

Vergleiche das mit Abschnitt @das-protokoll-das-zu-viel-wusste. Die Frage des Büroleiters hat jetzt eine kurze Antwort: Dafür sind die Daten nicht da, und so steht es im Verzeichnis, das er selbst unterschrieben hat.

### Technische und organisatorische Maßnahmen

Art. 32 DSGVO verlangt Sicherheit, die dem Risiko *für die Betroffenen* angemessen ist, und nennt als Beispiele Pseudonymisierung, Verschlüsselung, belastbare Systeme, schnelle Wiederherstellung und regelmäßiges Prüfen der Wirksamkeit [7]. Im Alltag heißen sie **TOM**, technische und organisatorische Maßnahmen (technical and organisational measures). Der Rest dieses Buchs liefert sie dir. Die Regelmatrix, der Nachweis der Rücksicherung und der vierteljährliche Scan gehören zu den Unterlagen darüber.

Wer mit Grundschutz++ arbeitet, findet dieselben Themen im Katalog wieder [19]:

| Maßnahme | Im Buch | Grundschutz++ |
|---|---|---|
| Rollen und Berechtigungen | unten, @anwendungen-und-daten-schützen, @angriffsfläche-und-minimale-rechte und @gemeinsame-laufwerke-ein-projekt-nicht-alle | BER.4 Berechtigungsmanagement |
| Verschlüsselte Übertragung | @tls-woher-weiß-der-browser-mit-wem-er-spricht, @ssh-fernzugang-mit-schlüssel und Kapitel @vpn | KONF.14.1, ASST.4.2 |
| Verschlüsselte Speicherung | @gpg-dateien-und-e-mails-schützen, @die-sieben-schritte und @die-sicherung-einrichten | KONF.3.2, KONF.11.8, NOT.4.8 |
| Pseudonymisieren, anonymisieren | @die-regeln-dsgvo-bdsg-und-landesrecht | ASST.3.7, ASST.3.8 |
| Löschen | unten und @was-geschützt-werden-soll-die-schutzziele | ASST.7 |
| Protokolle beschränken | @zwei-blickwinkel-auf-dieselben-daten und @was-sich-aufzuzeichnen-lohnt | DET.3.5 |

### Wer darf was? Das Berechtigungskonzept

Ein **Berechtigungskonzept** (authorization concept) beantwortet für jeden Datenbestand zwei Fragen: Welche Rolle braucht ihn, und genügt Lesen? Rechte bekommt die Rolle, nie die einzelne Person. Für die Personaldaten des Büros passt es auf eine halbe Seite:

| Rolle | Stammdaten | Gehalt | Krankmeldungen |
|---|---|---|---|
| Personalverwaltung | ändern | ändern | ändern |
| Buchhaltung | lesen | lesen | nur Zahl der Fehltage |
| Projektleitung | Name, Durchwahl | nein | nur „abwesend bis“ |
| Alle anderen | Name, Durchwahl | nein | nein |
| Administration | nur im Störungsfall, protokolliert | ebenso | ebenso |

Die Spalte zu den Krankmeldungen zeigt den Unterschied zur reinen IT-Sicherheit. Die Projektleitung ist vertrauenswürdig und angemeldet. Trotzdem geht sie nur an, *dass* jemand fehlt, und nicht, warum.

Drei Termine halten das Konzept am Leben: beim Eintritt eine Rolle vergeben, beim Wechsel die alte *entziehen*, einmal im Jahr die Liste mit den tatsächlichen Rechten vergleichen. Fällt der mittlere aus, darf der Auszubildende, der alle Abteilungen durchlaufen hat, am Ende mehr als die Chefin.

### Verschlüsseln: unterwegs und im Regal

„Die Daten sind verschlüsselt“ sagt wenig, solange niemand fragt, *wo* und *gegen wen*:

| Art | Schützt vor | Schützt nicht vor |
|---|---|---|
| **Transportverschlüsselung** (encryption in transit), etwa TLS | Mitlesen und Verändern auf dem Weg | allem, was am Anfang und am Ende geschieht |
| **Verschlüsselung ruhender Daten** (encryption at rest) auf dem ganzen Datenträger | Diebstahl und Verlust des ausgeschalteten Geräts, Resten auf alten Platten | Zugriffen auf das laufende System |
| Verschlüsselung einzelner Dateien oder Felder, Schlüssel getrennt | auch Administratoren und Anbietern, die den Schlüssel nicht haben | Menschen, die den Schlüssel haben dürfen |

Ein Server läuft das ganze Jahr. Verschlüsselte Platten helfen ihm deshalb gegen den Einbruch in den Serverraum, aber nicht gegen den Einbruch übers Netz. Bei Cloud-Diensten entscheidet, wer den Schlüssel hält. Liegt er beim Anbieter, kann der Anbieter lesen.

Keine der drei Zeilen hilft gegen die eigene Organisation, die ihre Daten für einen neuen Zweck benutzt. Die Frage des Büroleiters aus Abschnitt @das-protokoll-das-zu-viel-wusste hätte auch das beste Verfahren brav entschlüsselt.

Gute Verschlüsselung lohnt sich noch aus einem anderen Grund. Geht ein Notebook verloren und sind die Daten für den Finder unlesbar, müssen die Betroffenen in der Regel nicht benachrichtigt werden (Art. 34 Abs. 3 DSGVO) [16].

### Von Anfang an und ab Werk

Zwei verwandte Pflichten stehen in Art. 25. **Datenschutz durch Technikgestaltung** (data protection by design, oft auch privacy by design) heißt, die Grundsätze schon beim Entwurf einzubauen. Datenschutzfreundliche *Voreinstellungen* (privacy by default) heißen: Wer nichts anklickt, gibt nur die Daten her, die der Zweck erfordert. Das gilt für die Menge der Daten, den Umfang der Verarbeitung, die Speicherfrist und den Kreis derer, die sie sehen [16].

| Statt | besser |
|---|---|
| Geburtsdatum als Pflichtfeld | weglassen, oder nur „über 18: ja“ |
| Neue Freigabe für alle sichtbar | sichtbar nur für die Projektgruppe |
| Protokollstufe „alles“, Frist „unbegrenzt“ | nötige Felder, 90 Tage |
| Nutzungsstatistik an den Hersteller eingeschaltet | ausgeschaltet, bis jemand sie begründet |
| Kundendaten als Testdaten | erfundene Daten |

Führst du eine neue Software ein, stell also *vorher* die Frage, was sie von Haus aus aufzeichnet und nach außen schickt.

### Verträge mit Dienstleistern

Verarbeitet jemand Daten in deinem Auftrag, braucht ihr einen **Vertrag zur Auftragsverarbeitung** (AV-Vertrag, data processing agreement). Auch Fernwartung gehört dazu, wenn der Dienstleister dabei personenbezogene Daten sehen kann. Der Vertrag regelt unter anderem Weisungen, Vertraulichkeit, Unterauftragnehmer, Prüfrechte und das Löschen am Ende [7]. Bei Cloud-Diensten ergänzt ihn der C5-Bericht aus Kapitel @owasp. Er ersetzt ihn nicht.

### KI-Dienste im Büro

Eine Kollegin lässt sich von einem Chatdienst einen Brief an einen Bauherrn umformulieren. Dafür kopiert sie den ganzen Schriftwechsel hinein, mit Namen, Anschrift und der Zahlungsschwierigkeit vom Mai. Sie benutzt ihr privates Konto, denn ein dienstliches gibt es nicht. Datenschutzrechtlich hat das Büro soeben Kundendaten an einen Anbieter übermittelt, mit dem es keinen Vertrag hat.

Ein Verbot hilft wenig, solange der Dienst nützlich ist und auf jedem Telefon läuft. Die Datenschutzkonferenz beschreibt genau diese Lage: Ohne klare Regeln wird KI eigenmächtig und unkontrolliert benutzt [27]. Aus ihren Empfehlungen ergeben sich vier Entscheidungen:

| Frage | Empfehlung |
|---|---|
| Welcher Dienst? | Ein *geschlossenes* System: abgegrenzter Nutzerkreis, und die Eingaben dienen dem Anbieter nicht zum Training. Dazu ein AV-Vertrag wie bei jedem anderen Dienstleister |
| Mit welchem Konto? | Mit einem dienstlichen. Private Konten bleiben draußen |
| Wie eingestellt? | Training mit Eingaben aus, gespeicherter Verlauf aus, soweit niemand ihn braucht |
| Wer prüft das Ergebnis? | Ein Mensch, bevor es verwendet wird. Solche Systeme formulieren auch Falsches überzeugend |

Der verbreitete Trick, einfach die Namen zu löschen, genügt meist nicht. „Der Zahnarzt, der in Musterdorf neben der Kirche baut“ ist auch ohne Namen zu erkennen (Abschnitt @die-regeln-dsgvo-bdsg-und-landesrecht). Und nicht alles Schützenswerte sind Personendaten: Ein Angebot, ein Vertragsentwurf oder ein Passwort in einer Konfigurationsdatei gehören ebenso wenig in ein fremdes Eingabefeld.

Für das Büro passt die Regel auf eine halbe Seite:

```text
KI-Regel des Planungsbüros

Erlaubt:   Dienst X mit dem Bürokonto. Allgemeine Fragen, eigene Texte
           ohne Personen, veröffentlichte Unterlagen.
Nur nach   Kundendaten und Projektdaten, wenn die Leitung den
Freigabe:  Zweck eingetragen hat (Verzeichnis, Abschnitt @was-du-liefern-musst).
Verboten:  Private Konten für Büroarbeit. Personalakten,
           Gesundheitsdaten, Passwörter, Schlüssel.
Immer:     Ergebnis selbst prüfen. Wer es verschickt, steht dafür ein.
Fehler:    Etwas Falsches eingegeben? Sofort melden, kein Ärger.
```

Liest ein Assistent eure Postfächer oder Ordner mit, stellt sich noch eine technische Frage: Er sieht, was das Konto sieht, mit dem er läuft. Ein großzügiges Leserecht fiel bisher kaum auf, weil niemand alle Ordner durchsucht. Der Assistent tut es in Sekunden. Räum also zuerst die Rechte auf (Abschnitt @gemeinsame-laufwerke-ein-projekt-nicht-alle).

Setzt eine KI Menschen in eine Reihenfolge, etwa Bewerbungen, reicht diese halbe Seite nicht. Dann prüfst du die Folgenabschätzung aus Abschnitt @die-datenschutz-folgenabschätzung und Art. 22 DSGVO, der automatisierte Einzelentscheidungen begrenzt.

Auch die KI-Verordnung der EU betrifft kleine Betriebe. Wer KI-Systeme beruflich einsetzt, muss Maßnahmen ergreifen, die den Aufbau von KI-Kompetenz beim Personal unterstützen. Ein bestimmtes Niveau muss er seit der Änderung vom Juli 2026 für niemanden garantieren [28]. Eine Stunde mit echten Beispielen aus dem Büro und eine Teilnahmeliste sind ein guter Anfang.

### Das Löschkonzept

„Wir löschen, was wir nicht mehr brauchen“ ist ein Vorsatz. Ein **Löschkonzept** (deletion concept) nennt für jede Datenart eine Frist, ein Ereignis, mit dem sie beginnt, und einen Weg, wie gelöscht wird. Eine Anleitung dafür gibt die Norm DIN EN ISO/IEC 27555, die 2025 die bekannte DIN 66398 abgelöst hat [20].

Zwei Kräfte ziehen an der Frist. Der Datenschutz sagt: löschen, sobald der Zweck entfällt. Handels- und Steuerrecht sagen: aufheben, und zwar mindestens so lange [21]:

| Unterlagen | Frist | Grundlage |
|---|---|---|
| Bücher, Inventare, Jahresabschlüsse | 10 Jahre | § 257 HGB (Handelsgesetzbuch), § 147 AO (Abgabenordnung) |
| Buchungsbelege, zum Beispiel Rechnungen | 8 Jahre | dieselben |
| Handels- und Geschäftsbriefe, auch als E-Mail | 6 Jahre | dieselben |

Die Uhr startet jeweils am Ende des Kalenderjahres. Eine Rechnung vom 3. März 2026 darf also erst nach dem 31. Dezember 2034 weg. Im Steuerrecht kann es länger dauern, solange die Unterlagen für eine noch offene Steuerfestsetzung wichtig sind. Banken und Versicherungen haben eigene Fristen. § 257 HGB gilt nur für Kaufleute. Für Unterlagen, die für die Steuer wichtig sind, stehen dieselben Fristen in § 147 AO.

Die Aufbewahrungspflicht gilt nur für das genannte Dokument und nicht für alles, was daneben liegt. Mit der Rechnung musst du nicht das ganze Kundenkonto acht Jahre behalten. So sieht der Anfang für das Büro aus:

| Datenart | Beginn | Frist | Danach |
|---|---|---|---|
| Sicherheitsprotokolle | Eintrag | 90 Tage | löschen, automatisch |
| Unterlagen abgelehnter Bewerber | Zugang der Absage | 6 Monate | löschen |
| Kundenkonto | Ende des letzten Auftrags | 3 Jahre | löschen, Rechnungen bleiben |
| Rechnungen | Ende des Kalenderjahres | 8 Jahre | löschen, nach Rückfrage bei der Buchhaltung |
| Datensicherungen | Erstellung | 90 Tage | überschreiben |

Nur die Rechnungsfrist steht so im Gesetz. Die übrigen hat das Büro selbst gewählt und muss sie begründen. Bei den Bewerbungen geht das so: Wer sich diskriminiert fühlt, hat ab dem Zugang der Absage zwei Monate, um den Anspruch schriftlich geltend zu machen, und danach drei Monate für die Klage [22]. Ein Tarifvertrag kann die erste Frist ändern. Mit etwas Luft ergibt das sechs.

Was für den Alltag nicht mehr gebraucht wird, aber noch aufbewahrt werden muss, wird *gesperrt*: Es wandert in ein Archiv, das nur die Buchhaltung öffnen kann. Aus dem Kundensystem verschwindet es.

Statt zu löschen, darfst du auch anonymisieren, wenn es wirklich anonym ist. Aus drei Jahren Störungsmeldungen wird dann eine Statistik ohne Namen.

**Eine Frist im Dokument löscht nichts.** Richte die Löschung als Programm ein und prüfe sie wie jede andere Maßnahme: Suche einmal im Quartal nach dem ältesten Eintrag. Ist er älter als erlaubt, hast du einen Befund. Denke auch an die Kopien: Datensicherungen, Auszüge auf dem eigenen Rechner, Ausdrucke. Führe eine Liste der gelöschten Kennungen, damit eine Rücksicherung sie nicht wiederbelebt. Für ausgemusterte Datenträger helfen die Schutzklassen aus Abschnitt @was-geschützt-werden-soll-die-schutzziele.

### Rechte der Betroffenen

Menschen können verlangen, dass du etwas mit ihren Daten tust. Ob das gelingt, entscheidet sich in der Technik [16]:

| Recht | Was die Person verlangen kann | Was dein System können muss |
|---|---|---|
| **Auskunft** (Art. 15) | Eine Kopie ihrer Daten, dazu Zweck, Empfänger, Speicherdauer und Herkunft | Alle Systeme nach einer Person durchsuchen und das Ergebnis ausgeben, ohne die Rechte Dritter zu verletzen |
| **Berichtigung** (Art. 16) | Falsches korrigieren, Unvollständiges ergänzen | An *einer* Stelle ändern und die Änderung überall ankommen lassen |
| **Löschung** (Art. 17), „Recht auf Vergessenwerden“ | Löschen, etwa wenn der Zweck entfallen, die Einwilligung widerrufen oder die Verarbeitung unrechtmäßig ist | Einzelne Personen löschen, ohne die Datenbank zu beschädigen. Aufbewahrungspflichten erkennen und dann sperren |
| **Einschränkung** (Art. 18) | Daten behalten, aber nicht benutzen, solange zum Beispiel ihre Richtigkeit strittig ist | Ein Sperrkennzeichen, das alle Auswertungen beachten |
| **Datenübertragbarkeit** (Art. 20) | Die *selbst bereitgestellten* Daten in einem strukturierten, gängigen, maschinenlesbaren Format | Ausgabe als JSON, XML oder CSV. Ein PDF ist schwer weiterzuverarbeiten und taugt kaum |
| **Widerspruch** (Art. 21) | Verarbeitung auf Grundlage berechtigter Interessen oder öffentlicher Aufgaben beenden, mit Gründen aus der eigenen Lage. Bei Direktwerbung ohne Begründung | Eine Person vom Verfahren ausnehmen |

Kein Recht gilt grenzenlos. Eine Rechnung wird nicht gelöscht, solange das Steuerrecht sie verlangt (Art. 17 Abs. 3). Die Übertragbarkeit gibt es nur, wenn die Daten automatisiert und aufgrund einer Einwilligung oder eines Vertrags verarbeitet werden. Protokolle, die auf berechtigtem Interesse beruhen, gehören nicht dazu. Einem Widerspruch kann die Organisation zwingende Gründe entgegenhalten, außer bei Direktwerbung. Bei der Auskunft dürfen Daten außen vor bleiben, die nur noch in der Datensicherung liegen, wenn der Aufwand unverhältnismäßig wäre und die Sicherung technisch zu nichts anderem dient (§ 34 BDSG) [2]. Halte solche Ablehnungen mit Gründen fest. Die Person erfährt binnen eines Monats, warum du ablehnst und dass sie sich bei der Aufsichtsbehörde beschweren oder klagen kann (Art. 12 Abs. 4).

Ein fester Ablauf erspart Hektik:

1. **Eingang notieren.** Die Antwort muss unverzüglich hinaus, spätestens nach einem Monat. In schwierigen Fällen sind zwei weitere Monate möglich, wenn du das im ersten Monat mit Begründung mitteilst (Art. 12).
2. **Identität klären,** aber nur bei begründeten Zweifeln. Wer Auskünfte an jeden schickt, der danach fragt, hat eine Datenpanne mit Begleitschreiben.
3. **Suchen.** Die Liste der Systeme liefert das Verzeichnis.
4. **Prüfen,** ob Pflichten oder Rechte anderer entgegenstehen. Das entscheidet nicht die Administration.
5. **Ausführen und Empfänger informieren.** Wer die Daten von euch bekommen hat, muss von Berichtigung, Löschung und Einschränkung erfahren, außer das ist unmöglich oder unverhältnismäßig aufwendig (Art. 19).
6. **Nachweisen.** Festhalten, was wann geschah, ohne die gelöschten Daten dabei zu wiederholen.

Spiele das einmal mit deinem eigenen Namen durch. Am Tag der ersten echten Anfrage ist es dafür zu spät.

### Wenn etwas passiert

Eine Verletzung des Schutzes personenbezogener Daten ist binnen 72 Stunden zu melden, außer sie führt voraussichtlich nicht zu einem Risiko für die Betroffenen. Was dann zu tun ist, steht in Kapitel @reagieren.

## Die Datenschutz-Folgenabschätzung

Manche Vorhaben sind für die Betroffenen so riskant, dass vorher eine gründliche Prüfung nötig ist. Sie heißt **Datenschutz-Folgenabschätzung** (DSFA, data protection impact assessment, DPIA) und steht in Art. 35 DSGVO. Im Kern ist sie eine Risikoanalyse wie in Kapitel @sicherheit-als-prozess, nur mit umgekehrter Blickrichtung: Es geht um den Schaden für die *Menschen*.

### Brauche ich eine?

![Entscheidungsweg: Gesetzlicher Regelfall, Muss-Liste der DSK, zwei oder mehr Kriterien, sonst Begründung festhalten](../images/dsfa.svg)

*Abbildung: Die Vorprüfung heißt Schwellwertanalyse. Auch ein Nein wird aufgeschrieben.*

Die Vorprüfung, die **Schwellwertanalyse** (threshold analysis), hat drei Stufen.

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

Eine DSFA ist nicht für die Ablage. Ändert sich das System oder die Bedrohung, prüfst du sie erneut. Der Jahresplan aus Kapitel @reagieren ist ein guter Ort für den Termin.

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

## Eine Risikoanalyse, zwei Fragen

Das Planungsbüro will die Personalakten digitalisieren und bei einem Cloud-Anbieter ablegen. Es gibt zwei Besprechungen. In der einen füllt Jonas die Risikoliste aus Kapitel @sicherheit-als-prozess aus. In der anderen arbeitet die externe Datenschutzbeauftragte an der Folgenabschätzung. Beide Listen enthalten den Punkt „Verschlüsselung“, beide haben einen Termin und einen Zuständigen, und es sind nicht dieselben. Die Chefin fragt, ob sie das jetzt zweimal bezahlt.

Eine brauchbare Eselsbrücke lautet: Der Datenschutz fragt, *was wem passieren kann*, die IT-Sicherheit, *wie man es löst*. Beide treffen sich bei den Maßnahmen. Das erklärt, warum sich eine gemeinsame Analyse lohnt. Es ist aber zu einfach, um danach zu arbeiten:

- Auch die IT-Sicherheit fragt zuerst, was passieren kann. Sie meint nur jemand anderen: die Organisation.
- Auch der Datenschutz bringt eigene Lösungen mit. Weglassen, Trennen und Löschen stehen in keiner Firewall.
- Manche Risiken sieht nur eine Seite. Der erlaubte Gebrauch durch die eigene Organisation ist für die Beschäftigten ein Risiko und für die klassische IT-Sicherheit keines.

Das BSI unterscheidet deshalb in seinem früheren Baustein `CON.2 Datenschutz` vier Arten von Risiken [23]. Dieselben vier stehen im Standard-Datenschutzmodell [1]. In einfachen Worten:

| | Was ist das Problem? | Beispiel Personalakte |
|---|---|---|
| **A** | Das Vorhaben selbst greift zu tief ein | Jede Krankheit wird mit Diagnose erfasst |
| **B** | Die Schutzmaßnahmen des Datenschutzes fehlen oder wirken nicht | Niemand löscht nach dem Austritt |
| **C** | Die Maßnahmen der IT-Sicherheit fehlen oder wirken nicht | Das Notebook der Personalverwaltung ist unverschlüsselt |
| **D** | Die Sicherheitsmaßnahme verletzt selbst den Datenschutz | Ein Protokoll verrät, wer wann wessen Akte geöffnet hat, und jeder kann es lesen |

Nur bei C sind beide Fachgebiete von allein einer Meinung.

### So läuft die gemeinsame Analyse

![Ablauf der gemeinsamen Analyse: beschreiben, rechtliche Prüfung, Szenarien, zwei getrennte Bewertungen, eine Maßnahmenliste, zwei verschiedene Regeln für das Restrisiko](../images/gemeinsame-analyse.svg)

*Abbildung: Gemeinsam sind Beschreibung, Szenarien und Maßnahmen. Getrennt bleiben die Bewertung und die Entscheidung über den Rest.*

1. **Einmal beschreiben.** Netzplan, Datenarten, Beteiligte, Dienstleister. Der Eintrag im Verzeichnis und die Bestände aus Kapitel @sicherheit-als-prozess sind dieselbe Welt. Der BSI-Standard 300-1 nennt das Verzeichnis sogar als Quelle, um Geschäftsprozesse zu finden [19].
2. **Zuerst die Rechtsfrage.** Gibt es einen Zweck, eine Rechtsgrundlage und bei Art. 9 und 10 eine Ausnahme? Ein Nein ist kein Risiko, das man mit Technik verringert. Es stoppt das Vorhaben, bis es geändert ist.
3. **Szenarien gemeinsam sammeln.** Benutze die Satzform aus Abschnitt @bedrohung-schwachstelle-risiko und nimm den Fall hinzu, dass alles wie geplant läuft. Gehe dafür die sieben Gewährleistungsziele durch, nicht nur die ersten drei.
4. **Zweimal bewerten.** Jedes Szenario bekommt eine Einstufung für die Organisation und eine für die Menschen. Bilde keinen Mittelwert. „Hoch für die Beschäftigten, gering für uns“ ergibt nicht „mittel“, sondern hohen Handlungsbedarf.
5. **Eine Maßnahmenliste führen.** Jede Maßnahme steht einmal darin, mit allen Risiken, gegen die sie wirkt, einer zuständigen Person, einem Termin und einem Nachweis. Danach prüfen beide Seiten: Schafft sie ein neues Risiko?
6. **Nach zwei Regeln entscheiden.** Dazu gleich mehr.

### Das Beispiel: die digitale Personalakte

| Nr. | Was kann passieren? | Organisation | Menschen | Maßnahme |
|---|---|---|---|---|
| 1 | Ein Dieb nimmt das Notebook der Personalverwaltung mit und liest die Akten | mittel | hoch | M1 Datenträger verschlüsseln |
| 2 | Jemand liest die Übertragung zum Anbieter mit | mittel | hoch | M2 nur TLS 1.2 und 1.3 |
| 3 | Der Anbieter oder ein Einbrecher bei ihm liest die Akten | mittel | hoch | M3 Dateien vor dem Hochladen verschlüsseln, Schlüssel im Büro |
| 4 | Erpresser verschlüsseln die Ablage, Gehälter bleiben aus | hoch | mittel | M4 getrennte Datensicherung |
| 5 | Die Projektleitung sieht Krankmeldungen und verteilt danach die Aufgaben | gering | hoch | M5 Berechtigungskonzept |
| 6 | Akten bleiben zehn Jahre nach dem Austritt liegen | gering | mittel | M6 Löschkonzept |

Lies zuerst die Zeilen 1 bis 3. Hier führt der Wunsch, dass nichts abfließt, und der Wunsch, dass niemand mitliest, auf beiden Seiten zur Verschlüsselung. Es sind aber *drei* Maßnahmen gegen drei verschiedene Leser. Ein einziges Häkchen bei „Verschlüsselung“ verdeckt, welche davon fehlt.

Die Zeilen 5 und 6 hätte die IT-Sicherheit allein mit „gering“ abgehakt. Zeile 4 hätte der Datenschutz allein womöglich zu niedrig eingestuft.

Die Frage nach neuen Risiken fördert drei Nebenwirkungen zutage. M4 legt Kopien an, die M6 löschen will. Deshalb laufen die Sicherungen nach 90 Tagen ab, und gelöschte Akten werden nach einer Rücksicherung erneut gelöscht. M5 braucht ein Zugriffsprotokoll, und das ist wieder eine Verarbeitung personenbezogener Daten mit eigenem Zweck und eigener Frist. Und M3 schafft ein Risiko für die Verfügbarkeit: Ist der Schlüssel weg, sind es die Akten auch.

### Umsetzen oder annehmen?

In Abschnitt @vier-arten-mit-einem-risiko-umzugehen durfte die Leitung ein Restrisiko annehmen. Das gilt weiter, aber nur für ihre *eigenen* Risiken. Die Risiken der Beschäftigten trägt sie nicht selbst, also kann sie auch nicht einfach darauf verzichten, sie zu verringern.

| Was bleibt übrig? | Wer entscheidet, und wie? |
|---|---|
| Risiko für die Organisation | Die Leitung darf es annehmen: schriftlich, mit Grund und Termin für die nächste Prüfung |
| Nicht erfülltes MUSS in Grundschutz++ | Annehmen ist ausgeschlossen, sagt der Standard 300-1 [19] |
| Geringes oder mittleres Risiko für Menschen | Die Leitung begründet schriftlich, warum der Schutz angemessen ist, und fragt vorher die Datenschutzbeauftragte |
| Hohes Risiko für Menschen | Vorhaben ändern oder aufgeben. Will die Organisation daran festhalten, fragt sie vor dem Start die Aufsichtsbehörde (Art. 36 DSGVO) |
| Fehlende Rechtsgrundlage | Nichts zu entscheiden. Das ist ein Rechtsverstoß und kein Restrisiko |

Die Aufsichtsbehörde hat für ihre Antwort bis zu acht Wochen Zeit und kann um sechs verlängern [16]. Das gehört in den Projektplan.

Auch *übertragen* lässt sich das Risiko der Menschen nicht. Eine Versicherung ersetzt dem Büro einen Schaden. Der Kollegin, deren Diagnose im Netz steht, hilft sie nicht. Der bayerische Datenschutzbeauftragte lässt im Datenschutz deshalb nur zwei Wege gelten: verringern oder vermeiden [24]. Auch das Standard-Datenschutzmodell schließt das Übertragen aus. Annehmen darf die Leitung erst, was nach einem angemessenen Schutz noch übrig ist [1].

> **Merksatz:** Eigene Risiken kann die Organisation annehmen. Fremde muss sie vermeiden oder auf ein angemessenes Maß verringern.

### Gibt es Rahmenwerke dafür?

Ja, und fast alle bauen eine Brücke zwischen zwei Verfahren, statt sie zu verschmelzen:

| Rahmenwerk | Was es verbindet | Wofür es taugt |
|---|---|---|
| **Standard-Datenschutzmodell** mit IT-Grundschutz | Dieselben drei Schutzziele, vier weitere, dieselbe Art zu zerlegen und ein eigener Abschnitt zum Zusammenspiel [1]. Er meint den bisherigen IT-Grundschutz, Grundschutz++ kommt darin noch nicht vor. Der frühere Baustein `CON.2` baut die Brücke von der anderen Seite [23] | In Deutschland die erste Wahl, kostenlos |
| **Grundschutz++** | Nennt den Datenschutz als Schnittstelle, hat aber keinen eigenen Teil dafür. Das Risikoregister verlangt Vertraulichkeit, Integrität und Verfügbarkeit *mindestens*, du darfst also Ziele ergänzen [19] | Als Gerüst für Register, Zuständige und Freigaben |
| **NIST Privacy Framework 1.1** (Dezember 2026) mit dem Cybersecurity Framework 2.0 | Zeichnet beide Risiken als zwei Kreise, die sich überschneiden. Aufbau und Teile des Inhalts sind abgestimmt [25] | Am klarsten in der Idee. Es kennt die DSGVO nicht und lässt das Annehmen eher zu |
| **ISO/IEC 27701:2025** mit 27001 | Ein Managementsystem für Datenschutz, das zu dem für Informationssicherheit passt [26] | Für Firmen, die ein Zertifikat brauchen |
| **ISO/IEC 27557** und **29134** | 27557 ordnet Datenschutzrisiken in das Risikomanagement der Organisation ein, 29134 leitet durch eine Folgenabschätzung [26] | Zum Nachschlagen, kostenpflichtig |
| **LINDDUN** neben STRIDE | Zwei Fragelisten für Bedrohungen am selben Datenflussbild, LINDDUN für Datenschutz, STRIDE für Sicherheit. Beide Namen reihen die Anfangsbuchstaben der englischen Bedrohungsarten aneinander [29] | Für Teams, die selbst Software entwickeln |

Die Fachleute sind sich nicht einig, wie weit man zusammenlegen soll. In einem Vortrag von 2025 warnt Martin Rost von der Datenschutzaufsicht in Schleswig-Holstein davor, Datenschutz als eine Art IT-Grundschutz mit Zugabe zu behandeln. Er empfiehlt getrennte Verfahren mit klaren Schnittstellen und nennt die Stellen, an denen es klemmt: bei Datensicherung, Protokollierung und Verschlüsselung [30]. Der Weg in diesem Abschnitt folgt dem. Zusammengelegt werden Beschreibung, Szenarien und Maßnahmen, nicht das Urteil.

Für ein kleines Projekt genügt eine Tabelle mit den Spalten von oben. Benutze die sieben Ziele des Standard-Datenschutzmodells zum Fragen und das Risikoregister zum Nachhalten. Wie aus den Zielen Maßnahmen werden, zeigt der nächste Abschnitt. Das ist unser Vorschlag und keine zertifizierte Methode. Ist eine Folgenabschätzung Pflicht, muss die Tabelle zusätzlich alle vier Bestandteile aus Abschnitt @die-datenschutz-folgenabschätzung abdecken.

## Mit dem SDM von der Pflicht zur Maßnahme

In der Liste aus Abschnitt @eine-risikoanalyse-zwei-fragen steht „M5 Berechtigungskonzept“. Jonas legt in der Ablage zwei Gruppen an und will den Punkt abhaken. Dann findet er im Postfach der Personalverwaltung achtzig Krankmeldungen, im Speicher des Scanners noch einmal zwölf und im gemeinsamen Kalender den Eintrag „Reha“. Er hatte nur an die Ablage gedacht, nicht an den Weg dorthin.

Dagegen hilft Methode. Die sieben Gewährleistungsziele aus Abschnitt @zwei-blickwinkel-auf-dieselben-daten sind nur das Vokabular des Standard-Datenschutzmodells. Der größere Teil des Dokuments beschreibt, wie man damit arbeitet: von der Vorschrift über das Ziel bis zu einer Maßnahme, die sich nachmessen lässt. Das SDM erfindet dabei keine neuen Pflichten. Es ordnet die der DSGVO [1].

![Ablauf mit dem SDM: vorbereiten, zerlegen, Schutzbedarf bestimmen, Sollwerte festlegen, Maßnahmen wählen, umsetzen und messen. Abweichungen führen zurück zur Planung](../images/sdm-ablauf.svg)

*Abbildung: Rechts steht, was jeder Schritt für die gemeinsame Tabelle aus Abschnitt @eine-risikoanalyse-zwei-fragen liefert. Die sechs Schritte sind unsere Einteilung. Das SDM ordnet dieselben Arbeiten in den Kreislauf aus Planen, Umsetzen, Prüfen und Verbessern ein.*

### Schritt 1: Vorbereiten

Bevor das SDM beginnt, müssen drei Dinge klar sein: was tatsächlich geschieht, ob es erlaubt ist und welche weiteren rechtlichen Bedingungen gelten [1]. Das ist die Rechtsfrage aus Schritt 2 der gemeinsamen Analyse, und das SDM beantwortet sie *nicht*. Risiken vom Typ A, bei denen das Vorhaben selbst zu tief eingreift, gehören deshalb vor das SDM und nicht hinein.

Nützlich für die Technik ist ein kleiner Zusatz. Schreibe neben den Zweck auch, was *kein* Zweck ist. Das SDM nennt das Zweckabgrenzung:

- **Zweck:** das Arbeitsverhältnis führen, also Verträge, Gehalt, Urlaub und Fehlzeiten
- **Kein Zweck:** Projekte besetzen, Leistung vergleichen, Kündigungen vorbereiten

Aus der zweiten Zeile werden später gesperrte Schnittstellen.

### Schritt 2: Zerlegen

„Die Personalakte“ lässt sich nicht absichern, so wenig wie „das Netz“. Zerlege sie in Teilprozesse. Das SDM folgt den Daten von der Entstehung bis zum Löschen und unterscheidet vier Phasen, darin neun Gruppen von Vorgängen: Sammeln, Aufbereiten, Aufbewahren, Bearbeiten, Benutzen, Bereitstellen, Zusammenführen, Einschränken und Beseitigen.

Zu jedem Teilprozess gehören drei **Komponenten**: die *Daten*, die *Systeme und Dienste* und der *Prozess* selbst, also wer was in welcher Reihenfolge tut. Bei den Systemen lohnt es sich, zwei Ebenen zu trennen: das Programm, mit dem jemand arbeitet, und die Infrastruktur darunter.

| Phase | Prozess | Daten | Programm | Infrastruktur |
|---|---|---|---|---|
| Kollektion | Krankmeldung annehmen | Name, Zeitraum | E-Mail | Mailserver |
| Bereithaltung | Papier einscannen und ablegen | Verträge, Bescheinigungen | Ablage | *Speicher des Scanners*, Cloud, Datensicherung |
| Nutzung | Gehalt abrechnen, Vertretung planen | Gehalt, Fehltage | Lohnprogramm, *Kalender* | Notebook, Netz |
| Beseitigung | Nach Fristende löschen | alles ohne laufende Aufbewahrungspflicht | Ablage, *Postfach* | Cloud, Datensicherung |

Die kursiven Einträge fehlten in Abschnitt @eine-risikoanalyse-zwei-fragen. Gefunden hat sie niemand durch Nachdenken über Angreifer, sondern durch Verfolgen der Daten.

Achte außerdem auf Systeme, die *eigene* Daten erzeugen. Die Ablage protokolliert, wer wann welche Akte geöffnet hat. Das sind neue personenbezogene Daten, diesmal über die Personalverwaltung.

### Schritt 3: Schutzbedarf der Menschen bestimmen

Das SDM bewertet das Risiko so, wie es *ohne* Maßnahmen wäre. Daraus folgt der Schutzbedarf:

| Risiko für die Menschen | Schutzbedarf | In unserer Tabelle |
|---|---|---|
| keines oder gering | normal | gering |
| normal | normal | mittel |
| hoch | hoch | hoch |

Dabei gelten zwei Regeln. Erstens gilt die festgesetzte Stufe für *alle* Daten, Systeme und Prozesse der Verarbeitung. In Abschnitt @eine-risikoanalyse-zwei-fragen stehen mehrere Risiken für Menschen auf „hoch“, also hat auch der Scanner hohen Schutzbedarf. Zweitens senken Maßnahmen das Risiko und nicht den Schutzbedarf. Wer verschlüsselt, darf die Akte hinterher nicht zu „normal“ umetikettieren und die Verschlüsselung wieder einsparen.

An diese Stelle gehört auch die Schwellwertanalyse aus Abschnitt @die-datenschutz-folgenabschätzung. Im Beispiel treffen mit Gesundheitsdaten und abhängigen Beschäftigten bereits zwei der neun Kriterien zu. Eine Folgenabschätzung ist dann meist nötig, und die folgenden Schritte liefern ihren Inhalt.

Kommen IT-Sicherheit und Datenschutz zu verschiedenen Stufen, gilt entweder die höhere, oder ihr klärt den Grund genauer. Maßgeblich bleiben die Anforderungen des Datenschutzes, und die Entscheidung wird aufgeschrieben [1].

### Schritt 4: Aus Zielen Sollwerte machen

„Vertraulichkeit sicherstellen“ kann niemand prüfen. Das SDM verlangt deshalb zu jedem Ziel einen **Sollwert** (target value): eine Aussage über die Verarbeitung, die stimmt oder nicht stimmt. Später misst du den **Istwert** und vergleichst.

| Ziel | Sollwert für die Personalakte | So misst du den Istwert |
|---|---|---|
| Verfügbarkeit | Gehaltsdaten sind zwei Arbeitstage nach einem Ausfall wieder da | Rücksicherung üben, Zeit stoppen |
| Integrität | Jede Änderung am Gehalt trägt Person und Zeit | Testakte ändern, Eintrag suchen |
| Vertraulichkeit | Krankmeldungen öffnet nur die Personalverwaltung | Mit einem Konto der Projektleitung versuchen, *Gegenprobe* mit der Personalverwaltung |
| Nichtverkettung | Der Kalender kennt nur „abwesend bis“, die Projektplanung hat keinen Zugang zur Ablage | Kalender durchsehen, Schnittstellen auflisten |
| Transparenz | Alle Beschäftigten wissen, was in der Akte steht und wer sie liest | Eine Kollegin nach dem Merkblatt fragen |
| Intervenierbarkeit | Eine Auskunft ist binnen zwei Wochen vollständig | Anfrage für eine Testakte durchspielen |
| Datenminimierung | Kein Dokument liegt länger als 30 Tage über seiner Frist | Ältesten Eintrag suchen, auch im Postfach |

Die Zahlen hat das Büro gewählt. Das Gesetz setzt nur den Rahmen, bei der Auskunft zum Beispiel einen Monat.

Manche Ziele ziehen in verschiedene Richtungen. Das Änderungsprotokoll dient der Integrität und widerspricht der Datenminimierung. Nebeneinander in einer Tabelle fällt das vor dem Einbau auf und nicht danach.

### Schritt 5: Maßnahmen wählen, mit Bausteinen

Für jeden Sollwert suchst du nun Maßnahmen, und zwar getrennt für Daten, Systeme und Prozesse. Das Kapitel D1 des SDM listet zu jedem Ziel typische auf. Ausführlicher sind die **Bausteine**, zusammen der *Referenzmaßnahmen-Katalog* (catalogue of reference measures). Im Dezember 2026 gibt es neun [31]:

| Nr. | Baustein | Hilft bei |
|---|---|---|
| 11 | Aufbewahren | Daten über Jahre lesbar und unverändert halten |
| 41, 42 | Planen und Spezifizieren, Dokumentieren | Sollwerte festlegen und nachweisen |
| 43 | Protokollieren (neu gefasst im Juni 2026) | Istwerte gewinnen, ohne Beschäftigte zu überwachen |
| 50 | Trennen | Zwecke, Abteilungen und Kunden auseinanderhalten |
| 51 | Zugriffe regeln | Rollen im Betrieb auf Rechte im System abbilden |
| 60 | Löschen und Vernichten | Löschkonzept, Datensicherungen, Datenträger |
| 61, 62 | Berichtigen, Einschränken der Verarbeitung | Rechte der Betroffenen umsetzen |

Aus „M6 Löschkonzept“ werden mit Baustein 60 sechs Aufträge, die jemand erledigen und abhaken kann:

| Komponente | Maßnahme | Im Büro |
|---|---|---|
| Daten | M60.D01 | Krankmeldungen, Verträge und Lohnunterlagen getrennt ablegen, damit jede Art einzeln löschbar ist |
| Systeme | M60.S09 | Die Ablage löscht zeitgesteuert, das Postfach ebenso |
| Systeme | M60.S10 | Nach einer Rücksicherung wird erneut gelöscht, was schon gelöscht war |
| Systeme | M60.S06 | Das Löschprotokoll nennt Kennung und Datum, nicht den Inhalt |
| Prozesse | M60.P05 | Der Vertrag mit dem Cloud-Anbieter regelt das Löschen |
| Prozesse | M60.P14 | Eine Liste führt alle Orte mit Kopien: Postfach, Scanner, Cloud, Sicherung |

Die Bausteine sind kein Gesetz. Du darfst eine Maßnahme weglassen oder durch eine gleichwertige ersetzen. Wer das SDM anwendet, muss aber aufschreiben, wo und warum [1].

Bei *hohem* Schutzbedarf reicht die Grundausstattung nicht. Das SDM empfiehlt fünf Dinge:

1. alles umsetzen, was schon bei normalem Schutzbedarf fällig wäre
2. zusätzliche Maßnahmen aus dem Katalog nehmen
3. eigene Maßnahmen für den Einzelfall ergänzen, etwa eine Freigabe zu zweit
4. die Wirkung erhöhen, zum Beispiel das Protokoll auf einen getrennten Server schreiben, auf den die Administration der Ablage keinen Zugriff hat
5. die Maßnahmen selbst schützen: Auch das Protokoll braucht Zugriffsrechte, eine Frist und einen Test

Der fünfte Punkt ist Risikotyp D aus Abschnitt @eine-risikoanalyse-zwei-fragen als Arbeitsauftrag.

### Schritt 6: Umsetzen, messen, entscheiden

Nach der Umsetzung vergleichst du Soll und Ist. Angenommen, der Versuch mit dem Konto der Projektleitung zeigt: Die Ablage ist dicht, aber der Kalender verrät noch immer „Reha“. Dann trennt das SDM zwei Fragen:

- **Was weicht ab?** Der Kalender zeigt mehr als „abwesend bis“. Das stellst du fest, technisch und ohne Wertung.
- **Was bedeutet das?** Ob es ein Verstoß ist und wie schwer er wiegt, ist eine rechtliche Frage. Dabei berät die Datenschutzbeauftragte, und die Leitung entscheidet.

Die Entscheidung führt zu einer geänderten Maßnahme, und der Kreis beginnt von vorn. Lässt sich kein angemessenes Schutzniveau erreichen, darf die Verarbeitung nicht starten.

### Zurück in die gemeinsame Tabelle

Das SDM ist keine dritte Liste neben Risikoanalyse und Folgenabschätzung. Es füllt die Spalten, die in Abschnitt @eine-risikoanalyse-zwei-fragen schon da sind:

| Ergebnis aus dem SDM | Gehört in Abschnitt @eine-risikoanalyse-zwei-fragen zu |
|---|---|
| Teilprozesse und Komponenten | „Was kann passieren?“, eine Frage je Zeile der Zerlegung |
| Schutzbedarf | Spalte „Menschen“ |
| Bausteine | Spalte „Maßnahme“ |
| Soll- und Istwert | Nachweis |

Im Büro kommen so zwei Zeilen hinzu, und M5 und M6 werden genauer:

| Nr. | Was kann passieren? | Organisation | Menschen | Maßnahme | Nachweis |
|---|---|---|---|---|---|
| 7 | Krankmeldungen bleiben im Postfach und im Speicher des Scanners liegen | gering | hoch | M6, erweitert um beide Orte | Ältester Eintrag im Postfach, leerer Speicher am Scanner |
| 8 | Der Kalender verrät allen den Grund der Abwesenheit | gering | hoch | M5, erweitert um den Kalender | Stichprobe: nur „abwesend bis“ |

Die Spalte „Organisation“ füllt das SDM *nicht*. Es blickt nur auf die Betroffenen. Was ein Ausfall das Büro kostet, sagt dir weiterhin die Risikoanalyse aus Kapitel @sicherheit-als-prozess.

### Wie viel davon brauchst du?

Phasen oder Vorgänge, Ebenen und Ziele zusammen nennt das Dokument den **SDM-Würfel** (SDM cube). Mit neun Vorgängen, drei Ebenen und sieben Zielen hat er 189 Felder. Kein Büro mit zwölf Leuten füllt die aus, und das verlangt auch niemand. Bei geringem oder normalem Risiko können die vier Phasen genügen, und nicht jedes Feld braucht eine eigene Maßnahme [1].

Benutze den Würfel als Suchhilfe: vier Phasen mal sieben Ziele ergeben 28 Fragen, etwa „Wie gewährleisten wir *Vertraulichkeit* beim *Sammeln*?“. Bei hohem Risiko wie hier gehst du an den kritischen Stellen tiefer.

> **Merksatz:** Ein Gewährleistungsziel wird erst nützlich, wenn du es verfehlen kannst. Schreibe einen Sollwert, den ein Test widerlegen könnte.

## Übung: Dein erstes Verzeichnis

Wähle ein System aus deinem Netz, das Menschen beobachten *könnte*: den Webproxy, das VPN, den WLAN-Controller, die Türschließanlage oder eine Kamera. Hast du keines, nimm das Gast-WLAN des Planungsbüros. Es speichert je Gerät die Hardwareadresse, den Zugangspunkt und die Zeit, bisher ohne Frist.

**Schritt 1: Nachsehen (15 Minuten).** Finde heraus, was das System *wirklich* speichert. Verlass dich nicht auf das Handbuch, sieh dir einen Eintrag an. Bei fremden Systemen brauchst du dafür die Erlaubnis aus Kapitel @recht-und-labor.

**Schritt 2: Verzeichnis (20 Minuten).** Fülle die Tabelle aus Abschnitt @was-du-liefern-musst aus. Streiche danach jedes Datenfeld, für das du beim Zweck keinen Satz findest. Prüfe, ob sich aus den übrigen etwas nach Art. 9 ablesen lässt.

**Schritt 3: Schwellwertanalyse (15 Minuten).** Gehe die drei Stufen durch und schreibe das Ergebnis mit Begründung auf.

**Schritt 4: Zwei Einstufungen (10 Minuten).** Bestimme den Schutzbedarf der Daten einmal für die Organisation und einmal für die Betroffenen.

**Schritt 5: Gemeinsame Analyse (20 Minuten).** Schreibe drei Szenarien in eine Tabelle wie in Abschnitt @eine-risikoanalyse-zwei-fragen. Mindestens eines soll ohne Angreifer auskommen. Trage beide Einstufungen, eine Maßnahme und den Nachweis ein, und entscheide, was mit dem Rest geschieht.

**Schritt 6: Ein Sollwert (15 Minuten).** Nimm eine deiner Maßnahmen und arbeite sie wie in Abschnitt @mit-dem-sdm-von-der-pflicht-zur-maßnahme aus: ein Gewährleistungsziel, ein Sollwert, je ein Auftrag für Daten, Systeme und Prozesse, dazu der Test für den Istwert.

<details>
<summary>Musterlösung für das Gast-WLAN</summary>

**Verzeichnis (Auszug):** Zweck ist, Störungen zu beheben und Missbrauch aufzuklären. Nötig sind dafür Hardwareadresse, Zugangspunkt und Zeit für wenige Tage. Löschfrist: 7 Tage, automatisch. Eine Auswertung, welcher Gast wie oft und wie lange da war, gehört nicht zum Zweck.

**Schwellwertanalyse:** Ein gesetzlicher Regelfall liegt nicht vor, der Umfang ist klein. Nr. 12 der Muss-Liste erfasst das Verfolgen von Menschen über Funksignale. Das Büro tut das nicht, solange es die Daten nur zur Störungssuche nutzt und schnell löscht. Von den neun Kriterien trifft höchstens eines teilweise zu, die systematische Beobachtung. Ergebnis: keine DSFA, Begründung und Datum festgehalten. Ein Einkaufszentrum, das mit denselben Daten Laufwege auswertet, käme zum gegenteiligen Ergebnis. *Gleiche Technik, anderer Zweck.*

**Schutzbedarf:** Für das Büro normal. Für die Gäste ebenfalls normal, solange nur sieben Tage gespeichert werden. Bei einem Jahr ließe sich ablesen, wer wann mit wem im Haus war. Dann wäre er hoch.

**Gemeinsame Analyse:**

| Was kann passieren? | Organisation | Menschen | Maßnahme | Nachweis |
|---|---|---|---|---|
| Ein Gast nutzt den Anschluss für Betrug, und niemand kann es zuordnen | mittel | gering | Zugangspunkt und Zeit 7 Tage speichern | Testgerät im Protokoll gefunden |
| Jemand liest aus dem Protokoll ab, wer wann im Haus war | gering | mittel | Zugriff nur für zwei Personen, Löschung nach 7 Tagen | Ältester Eintrag ist höchstens 7 Tage alt |
| Ein anderer Gast greift ein Gerät im selben Netz an | gering | mittel | Geräte voneinander trennen (Kapitel @wlan) | Zwei Testgeräte erreichen sich nicht |

Die ersten beiden Zeilen widersprechen sich: Die eine will speichern, die andere löschen. Sieben Tage sind der Kompromiss. Die Restrisiken für die Gäste stuft das Büro als gering ein und hält den Grund fest.

**Ein Sollwert:** Ziel ist die Datenminimierung, der Sollwert „Kein Eintrag ist älter als sieben Tage“.

| Komponente | Auftrag |
|---|---|
| Daten | Jeder Eintrag trägt einen Zeitstempel, sonst ist sein Alter nicht feststellbar |
| Systeme | Der WLAN-Controller löscht täglich, die Sicherung enthält das Protokoll nicht |
| Prozesse | Jonas prüft einmal im Quartal. Wer das Protokoll für eine Störung herauskopiert, löscht die Kopie danach |

Istwert: den ältesten Eintrag im Controller suchen *und* in den Ordnern für Störungen. Dort liegen erfahrungsgemäß die Überraschungen.

</details>

### So prüfst du deine Lösung

- Eine andere Person versteht den Zweck, ohne nachzufragen.
- Zu jedem gespeicherten Feld gibt es einen Grund.
- Die Löschfrist setzt ein Programm durch, und du hast den ältesten Eintrag nachgesehen.
- Die Schwellwertanalyse nennt ein Ergebnis, eine Begründung und ein Datum.
- In der Spalte „Menschen“ steht der Schaden für Menschen und nicht der Imageschaden der Organisation.
- Dein Sollwert lässt sich widerlegen: Es gibt einen Test, der ihn als verfehlt erkennen würde.
- Kein Mittelwert: Beide Einstufungen stehen nebeneinander, und die Maßnahme richtet sich nach der höheren.

## Zusammenfassung

- IT-Sicherheit schützt die Organisation, Datenschutz schützt die Menschen hinter den Daten. Beide nutzen oft dieselben Maßnahmen.
- Auch ein perfekt gesichertes System kann den Datenschutz verletzen, wenn der Zweck fehlt oder überdehnt wird.
- Die DSGVO gilt unmittelbar. Das BDSG ergänzt sie für private Stellen und Bundesbehörden, Landesgesetze für Hochschulen und Behörden der Länder.
- Für besondere Kategorien (Art. 9) und Straftaten (Art. 10) reicht ein berechtigtes Interesse nicht. Auch Daten, aus denen man so etwas nur erschließt, können darunterfallen.
- Zweck, Umfang und Löschfrist werden festgelegt, bevor gesammelt wird. Das Löschkonzept beachtet auch die Aufbewahrungspflichten.
- Rechte der Betroffenen lassen sich nur erfüllen, wenn die Systeme nach Personen suchen, ändern, löschen und ausgeben können.
- Die DSK ist der Zusammenschluss der Aufsichtsbehörden. Ihre Papiere sind keine Gesetze, zeigen aber, wie die Aufsicht denkt.
- Eine DSFA ist eine Risikoanalyse aus Sicht der Betroffenen. Ob du sie brauchst, klärt die Schwellwertanalyse, und auch ein Nein wird begründet.
- In einem Projekt reichen eine Beschreibung, eine Szenarienliste und eine Maßnahmenliste. Bewertet wird zweimal, und hohe Risiken für andere Menschen kann die Leitung nicht einfach annehmen.
- Das SDM führt von der Vorschrift zur Maßnahme: vorbereiten, zerlegen, Schutzbedarf bestimmen, Sollwerte festlegen, Bausteine wählen, Soll und Ist vergleichen. Die Ergebnisse stehen in derselben Tabelle wie die der IT-Sicherheit.

### Kontrollfragen

1. Eine Kundendatenbank ist verschlüsselt, streng zugriffsgeschützt und gut gesichert. Kann sie trotzdem gegen den Datenschutz verstoßen?
2. Du ersetzt im Protokoll alle Benutzernamen durch Nummern und bewahrst die Zuordnung im Tresor auf. Gilt die DSGVO noch?
3. Ein Büro mit acht Leuten sagt: „Das Verzeichnis gilt erst ab 250 Beschäftigten.“ Stimmt das?
4. Ist ein Beschluss der DSK für dein Unternehmen verbindlich?
5. Warum genügt es bei einer DSFA nicht, das Risiko „Imageschaden“ zu bewerten?
6. Eine Kundin verlangt, alle ihre Daten zu löschen, auch die Rechnung von 2025. Was tust du?
7. Alle Datenträger im Büro sind verschlüsselt. Welche Risiken aus der Tabelle in Abschnitt @eine-risikoanalyse-zwei-fragen bleiben davon unberührt?
8. Für die Beschäftigten bleibt ein hohes Risiko. Die Chefin sagt: „Das nehme ich auf meine Kappe.“ Geht das?
9. Die Personalakten sind jetzt verschlüsselt. Sinkt damit ihr Schutzbedarf nach dem SDM auf „normal“?
10. Warum ist „Die Daten werden vertraulich behandelt“ kein Sollwert?

<details>
<summary>Antworten</summary>

1. Ja. Vielleicht fehlt die Rechtsgrundlage, es werden zu viele Daten gespeichert, oder es wird nie gelöscht. Sicherheit ist nur einer der Grundsätze.
2. Ja. Das ist Pseudonymisierung. Mit der Liste aus dem Tresor lässt sich der Bezug wiederherstellen.
3. Nach dem Recht vom Dezember 2026 nicht. Die Ausnahme greift nicht, wenn Daten mehr als gelegentlich verarbeitet werden. Schon Lohnabrechnung und Protokolle laufen ständig. Die bereits beschlossene Lockerung würde das Büro weitgehend befreien, sobald sie in Kraft ist.
4. Nein, er bindet nur die Mitglieder der DSK. Er zeigt aber, wie deine Aufsichtsbehörde den Fall voraussichtlich beurteilt.
5. Das ist ein Schaden für die Organisation. Die DSFA fragt nach den Folgen für die Betroffenen, zum Beispiel Nachteile im Beruf, finanzielle Verluste oder Bloßstellung.
6. Alles löschen, wofür kein Grund mehr besteht. Die Rechnung bleibt bis Ende 2033 gesperrt im Archiv, weil § 147 AO acht Jahre verlangt. Die Kundin bekommt binnen eines Monats eine Antwort, die das erklärt und auf ihr Beschwerderecht hinweist.
7. Alle bis auf das erste. Am deutlichsten sind die Zeilen 5 und 6: Die Projektleitung ist angemeldet und bekommt alles entschlüsselt, und zu lange gespeicherte Akten bleiben auch verschlüsselt zu lange gespeichert.
8. Nein. Es ist nicht ihr Risiko. Sie kann das Vorhaben ändern, es aufgeben oder vor dem Start die Aufsichtsbehörde fragen.
9. Nein. Die Verschlüsselung senkt das Risiko. Der Schutzbedarf ergibt sich aus dem Risiko *ohne* Maßnahmen und bleibt hoch.
10. Kein Test könnte ihn widerlegen. Prüfbar wäre: „Ein Konto der Projektleitung kann keine Krankmeldung öffnen.“

</details>

### Neue Begriffe

Datenschutz, Informationelle Selbstbestimmung, Personenbezogene Daten, Besondere Kategorien personenbezogener Daten, Pseudonymisierung, Anonymisierung, DSGVO, BDSG, Zweckbindung, Datenminimierung, Gewährleistungsziel, Standard-Datenschutzmodell, SDM-Würfel, Referenzmaßnahmen-Katalog, Sollwert, Verzeichnis von Verarbeitungstätigkeiten, TOM, Berechtigungskonzept, Transportverschlüsselung, Verschlüsselung ruhender Daten, Datenschutz durch Technikgestaltung, Löschkonzept, Auftragsverarbeitung, Datenschutzkonferenz, Datenschutz-Folgenabschätzung, Schwellwertanalyse. Kurze Erklärungen stehen im Glossar (Kapitel @glossar).

### Ausblick

Damit steht der Rahmen: Du kennst deine Risiken, deine Erlaubnis und die Rechte der Menschen in deinem Netz. Jetzt beginnt die Technik. Kapitel @netzwerk-und-kommandozeile erklärt, was du beim Aufbau des Labors schon benutzt hast: Adressen, Netze und Ports. Dort findest du auch heraus, welche Dienste auf deinem Rechner lauschen.

## Quellen {-}

1. Datenschutzkonferenz: Das Standard-Datenschutzmodell, Version 3.1a (Version 3.1 beschlossen am 14. Mai 2024), Abschnitte A1, C1, D1 bis D4, E1 und E6, <https://www.datenschutz-mv.de/static/DS/Dateien/Datenschutzmodell/SDM-Methode-V31a.pdf>. Quellenvermerk: Konferenz der unabhängigen Datenschutzaufsichtsbehörden des Bundes und der Länder (Datenschutzkonferenz), Datenlizenz Deutschland – Namensnennung – Version 2.0 (<https://www.govdata.de/dl-de/by-2-0>). Inhalte zusammengefasst und auf ein eigenes Beispiel übertragen.
2. Bundesdatenschutzgesetz, §§ 1, 22, 26 und 34, <https://www.gesetze-im-internet.de/bdsg_2018/>
3. Hessischer Beauftragter für Datenschutz: Handreichung zum Beschäftigtendatenschutz nach dem Urteil C-34/21, Mai 2023, <https://datenschutz.hessen.de/sites/datenschutz.hessen.de/files/2023-05/handreichung_beschaeftigtendatenschutz_eugh-urteil.pdf>
4. § 38 BDSG, <https://www.gesetze-im-internet.de/bdsg_2018/__38.html>
5. Asshoff Legal: Datenschutzbeauftragter abgeschafft? § 38 BDSG, Stand 8. Dezember 2026, <https://asshoff.legal/artikel/datenschutzbeauftragter-pflicht-abschaffung-38-bdsg-buerokratieabbau-2026.html>; Bundesregierung: Ergebnisse der Kabinettssitzung vom 9. Dezember 2026, <https://www.bundesregierung.de/breg-de/aktuelles/bundeskabinett-ergebnisse-2464072>
6. Datenschutzkonferenz: Geschäftsordnung, Stand Februar 2024, <https://www.datenschutzkonferenz-online.de/media/dsk/Geschaeftsordnung_DSK_Stand_Februar-2024.pdf>
7. DSGVO, Kapitel IV (Art. 25, 28, 30, 32, 33 und 36), amtlicher Text: <https://eur-lex.europa.eu/legal-content/DE/TXT/?uri=CELEX:32016R0679>
8. Art. 35 DSGVO, amtlicher Text wie Quelle 7
9. Datenschutzkonferenz: Liste von Verarbeitungsvorgängen nach Art. 35 Abs. 4 DS-GVO für den nichtöffentlichen Bereich, Version 1.1, 17. Oktober 2018, <https://datenschutz-hamburg.de/fileadmin/user_upload/HmbBfDI/Datenschutz/Informationen/DSFA_Muss-Liste_fuer_den_nicht-oeffentlicher_Bereich_-_Stand_17.10.2018.pdf>. Die neun Kriterien stammen aus dem dort genannten Arbeitspapier WP 248 rev. 01.
10. Europäische Kommission: Vorschlag COM(2025) 837, 19. November 2025, <https://eur-lex.europa.eu/legal-content/EN/TXT/HTML/?uri=CELEX:52025PC0837>
11. Rat der EU: Verhandlungsmandat, Dokument 14756/26, 22. Oktober 2026, <https://data.consilium.europa.eu/doc/document/ST-14756-2026-INIT/en/pdf>, und Pressemitteilung vom 21. Oktober 2026
12. Europäisches Parlament: Verfahren 2025/0360(COD), Stand 27. Oktober 2026, <https://oeil.europarl.europa.eu/oeil/en/procedure-file?reference=2025/0360(COD)>
13. Rat der EU: Verordnung „Omnibus IV“, PE-CONS 49/26, Verfahren 2025/0130(COD), <https://data.consilium.europa.eu/doc/document/PE-49-2026-INIT/en/pdf>; Tagesordnung der A-Punkte vom 11. Dezember 2026, Dokument 16927/26, <https://data.consilium.europa.eu/doc/document/ST-16927-2026-INIT/en/pdf>
14. Bundesbeauftragte für den Datenschutz und die Informationsfreiheit: Die Grundlagen des Datenschutzrechts, <https://www.bfdi.bund.de/DE/Buerger/Inhalte/Allgemein/Datenschutz/GrundlagenDatenschutzrecht.html>; Bundesverfassungsgericht, Urteil vom 15. Dezember 1983, 1 BvR 209/83 u. a., Leitsatz 1, <https://www.bundesverfassungsgericht.de/SharedDocs/Entscheidungen/DE/1983/12/rs19831215_1bvr020983.html>
15. Europäischer Gerichtshof, Urteil vom 4. September 2025, C-413/23 P, Rn. 76 bis 86, <https://eur-lex.europa.eu/legal-content/DE/TXT/?uri=CELEX:62023CJ0413>. Es erging zur Datenschutzverordnung für die Organe der EU (2018/1725), die denselben Begriff verwendet. Zu anonymen Daten: Erwägungsgrund 26 DSGVO
16. DSGVO, Art. 9, 10, 12, 15 bis 21, 25, 34 und 36, amtlicher Text wie Quelle 7
17. Datenschutzkonferenz: Kurzpapier Nr. 17, Besondere Kategorien personenbezogener Daten, Stand 27. März 2018, <https://www.datenschutzkonferenz-online.de/media/kp/dsk_kpnr_17.pdf>
18. Europäischer Gerichtshof, Urteil vom 4. Oktober 2024, C-21/23 (Lindenapotheke), Rn. 83 bis 90, <https://eur-lex.europa.eu/legal-content/DE/TXT/?uri=CELEX:62023CJ0021>
19. BSI-Standard 300-1: Methodik Grundschutz++, Version 1.0, 20. Oktober 2026, Abschnitt 4 und Anhang 3 (Kriterien 14, 15, 27 bis 30), <https://www.bsi.bund.de/dok/grundschutz-plus-plus>; Anwenderkatalog Grundschutz++, abgerufen am 23. Dezember 2026, darin zum Datenschutz als Schnittstelle GC.9.1, <https://github.com/BSI-Bund/Stand-der-Technik-Bibliothek>, Lizenz CC BY-SA 4.0
20. DIN EN ISO/IEC 27555:2025-09, Leitlinien zur Löschung personenbezogener Daten, Ersatz für DIN 66398:2016-05, <https://www.dinmedia.de/en/standard/din-en-iso-iec-27555/390032326>. Der Text der Norm lag nicht vor.
21. § 257 HGB, <https://www.gesetze-im-internet.de/hgb/__257.html>; § 147 AO, <https://www.gesetze-im-internet.de/ao_1977/__147.html>
22. § 15 Abs. 4 AGG, <https://www.gesetze-im-internet.de/agg/__15.html>; § 61b ArbGG, <https://www.gesetze-im-internet.de/arbgg/__61b.html>
23. BSI: IT-Grundschutz-Kompendium, Edition 2023, Baustein CON.2 Datenschutz, <https://www.bsi.bund.de/SharedDocs/Downloads/DE/BSI/Grundschutz/IT-GS-Kompendium_Einzel_PDFs_2023/03_CON_Konzepte_und_Vorgehensweisen/CON_2_Datenschutz_Edition_2023.pdf?__blob=publicationFile&v=3>
24. Bayerischer Landesbeauftragter für den Datenschutz: Risikoanalyse und Datenschutz-Folgenabschätzung, Version 1.0, 1. Mai 2022, Kapitel IV.5, <https://www.datenschutz-bayern.de/dsfa/OH_Risiko.pdf>. Zu Schäden und Risikostufen auch: Datenschutzkonferenz, Kurzpapier Nr. 18, 26. April 2018, <https://lfd.niedersachsen.de/download/130405>
25. NIST: Privacy Framework 1.1 (CSWP 40), 8. Dezember 2026, Abschnitt 1.2, <https://nvlpubs.nist.gov/nistpubs/CSWP/NIST.CSWP.40.pdf>
26. ISO/IEC 27701:2025, <https://www.iso.org/standard/27701>; ISO/IEC 27557:2022, <https://www.iso.org/standard/71675.html>; ISO/IEC 29134:2023, <https://www.iso.org/standard/86012.html>. Ausgewertet wurden nur die Beschreibungen der ISO, nicht die Normtexte.
27. Datenschutzkonferenz: Orientierungshilfe Künstliche Intelligenz und Datenschutz, Version 1.0, 6. Mai 2024, Abschnitte 1.7, 1.9, 2.2, 2.4, 2.5, 3.1 und 3.3, <https://www.datenschutz-bayern.de/dsbk-ent/DSK_OH_KI_und_Datenschutz.pdf>
28. Verordnung (EU) 2024/1689 (KI-Verordnung), Art. 4 in der Fassung der Verordnung (EU) 2026/1744 vom 8. Juli 2026, Art. 1 Nr. 5, <https://eur-lex.europa.eu/eli/reg/2026/1744/oj/deu>
29. MDN Web Docs: Threat modeling frameworks, <https://developer.mozilla.org/en-US/docs/Web/Security/Threat_modeling/Frameworks>
30. Martin Rost, Unabhängiges Landeszentrum für Datenschutz Schleswig-Holstein: Wie viel IT-Grundschutz steckt im SDM?, Vortrag vom 8. September 2025, <https://www.datenschutzzentrum.de/uploads/sommerakademie/2025/SAK2025_IB09_SDMITGS.pdf>
31. Datenschutzkonferenz: Bausteine zum Standard-Datenschutzmodell, abgerufen am 23. Dezember 2026, <https://www.datenschutz-mv.de/datenschutz/datenschutzmodell/>. Im Text verwendet: Baustein 60 „Löschen und Vernichten“, Version 1.0a vom 2. September 2020. Lizenz und Veränderungshinweis wie bei Quelle 1.
