# Datenschutz im Büro

**Lernziel:** Nach diesem Kapitel kannst du für ein System in deinem Netz sagen, welche personenbezogenen Daten es verarbeitet, das Verzeichnis dafür ausfüllen, eine Löschfrist festlegen und nachweisen, dass sie eingehalten wird. Du erkennst, wann ein Vorhaben eine gründlichere Prüfung braucht.

**Voraussetzungen:** Kapitel @risks und @permission. Für die Übung brauchst du nur etwas zu schreiben.

> **Zum Stand:** Dieses Kapitel beschreibt die Rechtslage in Deutschland im Dezember 2026 aus Sicht der Technik. Die Aussagen wurden mit den Gesetzestexten und den Veröffentlichungen der Aufsichtsbehörden abgeglichen, aber von keiner Juristin und keinem Juristen geprüft. Das Kapitel ersetzt keine Rechtsberatung. In deiner Organisation ist die Datenschutzbeauftragte die richtige Ansprechpartnerin, sofern es eine gibt.

## Das Protokoll, das zu viel wusste {#the-log-that-knew-too-much}

Nach dem Vorfall aus Kapitel @risks will das Planungsbüro es besser machen. Jonas richtet eine zentrale Sammelstelle ein, die jeden Webzugriff aufzeichnet: Rechner, Uhrzeit, Adresse der Website. Aufgehoben wird alles, man weiß ja nie. Für die Sicherheit ist das ein Gewinn. Beim nächsten Schadprogramm ließe sich nachsehen, womit es gesprochen hat.

Ein halbes Jahr später steht der Büroleiter in der Tür. Zwei Leute haben gekündigt, und er möchte wissen, wer sonst noch auf Stellenbörsen unterwegs ist. „Das steht doch bei dir im Protokoll.“

Es steht dort. Außerdem steht dort, wer sich über eine Krankheit informiert hat, wer eine Schuldnerberatung sucht und wer bei der Gewerkschaft war. Jonas hat ein Werkzeug gegen Angreifer gebaut und dabei, ohne es zu merken, eine Überwachungsanlage für zwölf Menschen.

Drei Dinge sind schiefgegangen, und keines davon ist ein technischer Fehler:

1. **Der Zweck stand nirgends.** Deshalb konnte ihn jemand nachträglich erfinden.
2. **Es gab keine Löschfrist.** Sechs Monate alte Einträge nützen der Abwehr kaum noch, dem Ausforschen schon.
3. **Niemand wusste davon.** Die Beschäftigten hat keiner informiert.

Dieses Kapitel zeigt, wie Jonas dieselbe Sammelstelle so baut, dass sie Angreifer findet und die Menschen schützt.

## Zwei Blickwinkel auf dieselben Daten {#two-views-of-the-same-data}

IT-Sicherheit und Datenschutz werden oft in einem Atemzug genannt. Sie benutzen auch viele gleiche Maßnahmen: Verschlüsselung, Zugriffsrechte, Datensicherung. Sie stellen aber verschiedene Fragen.

![Links blickt die IT-Sicherheit auf den Schaden für die Organisation, rechts der Datenschutz auf den Schaden für die Menschen, in der Mitte liegen gemeinsame Maßnahmen](../images/two-views.de.svg)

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

Aus Kapitel @risks kennst du Vertraulichkeit, Integrität und Verfügbarkeit. Der Datenschutz übernimmt sie und fügt vier hinzu. Das **Standard-Datenschutzmodell** (Standard Data Protection Model, SDM) der deutschen Aufsichtsbehörden nennt alle sieben **Gewährleistungsziele** (protection goals) [1]. Für den Alltag im Büro genügen sie als Fragenliste. Wie man für ein größeres Vorhaben damit arbeitet, zeigt Abschnitt @from-duty-to-measure-with-the-sdm:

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

Auch der **Schutzbedarf** aus Abschnitt @what-to-protect-the-security-objectives kann verschieden ausfallen. Die Liste, wer in der Kantine vegetarisch isst, ist für das Büro belanglos: normal. Stehen darin aber auch Unverträglichkeiten oder religiöse Speisevorschriften, geht es um Gesundheit und Religion. Für die Betroffenen kann eine Veröffentlichung ernste Folgen haben.

Stufe deshalb zweimal ein, einmal für die Organisation und einmal für die Menschen. Für die Technik gilt am Ende der *höhere* Wert.

## Die Regeln: DSGVO, BDSG und Landesrecht {#the-rules-gdpr-bdsg-and-state-law}

Datenschutz ist ein Grundrecht. Artikel 8 der EU-Grundrechtecharta schützt personenbezogene Daten ausdrücklich. In Deutschland leitete das Bundesverfassungsgericht 1983 im Volkszählungsurteil aus dem Grundgesetz das Recht auf **informationelle Selbstbestimmung** (informational self-determination) ab: Grundsätzlich entscheidet jeder selbst, wer seine Daten bekommt und wofür [2]. Daraus folgt die Grundregel, die alles Weitere erklärt: Personenbezogene Daten zu verarbeiten ist verboten, solange es keine Erlaubnis gibt.

Drei Ebenen füllen das aus:

| Regelwerk | Gilt für | Was steht darin? |
|---|---|---|
| **DSGVO** (Datenschutz-Grundverordnung, englisch General Data Protection Regulation, GDPR) | Alle Organisationen in der EU, unmittelbar | Grundsätze, Rechte der Betroffenen, Pflichten, Bußgelder |
| **BDSG** (Bundesdatenschutzgesetz, Federal Data Protection Act) | Bundesbehörden und private Stellen in Deutschland | Ergänzungen, wo die DSGVO Spielraum lässt: Beschäftigte, Datenschutzbeauftragte, Aufsicht |
| **Landesdatenschutzgesetze** | Behörden und Einrichtungen der Länder, darunter staatliche Hochschulen | Dasselbe für den öffentlichen Bereich des Landes |

Die DSGVO geht vor. Wo sie unmittelbar gilt, ist für das BDSG kein Platz [3]. Arbeitest du an einer staatlichen Hochschule, schlage im Datenschutzgesetz *deines Landes* nach und nicht im BDSG. Für Telekommunikation kommt das TDDDG hinzu, das du aus Abschnitt @data-you-see-along-the-way kennst.

### Was sind personenbezogene Daten?

**Personenbezogene Daten** (personal data) sind alle Informationen, die sich auf eine bestimmte oder bestimmbare Person beziehen (Art. 4 DSGVO). *Bestimmbar* reicht weit. In deinem Netz gehören meistens dazu:

- Benutzernamen, E-Mail-Adressen, Anmeldezeiten
- IP- und Hardwareadressen, sobald sich ein Gerät einer Person zuordnen lässt
- Standorte aus dem WLAN: welches Telefon wann an welchem Zugangspunkt war
- Protokolle von Webproxy, VPN, DNS und Türschließanlage

### Pseudonym oder anonym?

Einen Namen durch eine Nummer zu ersetzen und die Zuordnung getrennt und geschützt aufzubewahren, heißt **Pseudonymisierung** (pseudonymisation). Das senkt das Risiko. Solange du die Liste hast, die Nummern und Namen verbindet, bleiben die Daten für dich aber personenbezogen. Gibst du sie *ohne* die Liste weiter, kommt es darauf an, ob der Empfänger die Personen mit vertretbaren Mitteln wiedererkennen kann. Kann er das nicht, sind sie für ihn nicht personenbezogen, für dich schon. So hat es der Europäische Gerichtshof 2025 entschieden [4].

Bei der **Anonymisierung** (anonymisation) kann niemand den Bezug mit vertretbarem Aufwand wiederherstellen. Dann gilt die DSGVO nicht mehr. Diese Schwelle liegt höher, als sie aussieht:

| Verfahren im Protokoll | Ergebnis |
|---|---|
| Benutzername durch eine Zufallsnummer ersetzt, Zuordnung im Tresor | pseudonym |
| IP-Adresse durch ihren Hashwert ersetzt | pseudonym. Es gibt nur gut vier Milliarden IPv4-Adressen, ein Rechner probiert alle durch |
| Name entfernt, aber Abteilung, Alter und Arbeitszeit belassen | oft noch bestimmbar. In einem Büro mit zwölf Leuten genügt das |
| Nur Summen: „412 gesperrte Zugriffe am Dienstag“ | anonym, solange die Gruppe groß genug ist |

### Besonders geschützt: Art. 9 und Art. 10

Zwei Arten von Daten sind so heikel, dass die gewöhnliche Erlaubnis nicht reicht.

**Besondere Kategorien personenbezogener Daten** (special categories of personal data) zählt Art. 9 DSGVO auf: rassische und ethnische Herkunft, politische Meinung, Religion und Weltanschauung, Gewerkschaft, Gesundheit, Sexualleben und sexuelle Orientierung, genetische Daten sowie biometrische Daten, mit denen man jemanden eindeutig erkennt. Sie zu verarbeiten ist verboten, außer eine der zehn Ausnahmen in Absatz 2 greift [5]. Drei davon triffst du am ehesten:

- Die Person hat *ausdrücklich* eingewilligt.
- Es ist nötig, um Rechte oder Pflichten aus dem Arbeits- oder Sozialrecht wahrzunehmen, und ein Gesetz oder Tarifvertrag lässt es zu. Beispiel: Krankmeldungen.
- Es geht um Behandlung oder Arbeitsmedizin durch Menschen mit Schweigepflicht.

Eine Ausnahme ersetzt die Rechtsgrundlage nach Art. 6 nicht. Du brauchst beides [6]. Und eine fehlt in der Liste: das berechtigte Interesse. Der übliche Grund für Sicherheitsprotokolle trägt hier also nicht.

Das betrifft auch Systeme, die niemand dafür gebaut hat. Es genügt, dass sich die Angabe durch Nachdenken erschließen lässt. Der Europäische Gerichtshof hat 2024 schon die Bestellung eines rezeptfreien, aber apothekenpflichtigen Medikaments als Gesundheitsdatum eingestuft [7]. Jonas' Protokoll mit den Adressen von Klinikseiten und Beratungsstellen lag gefährlich nah daran.

**Daten über Straftaten** regelt Art. 10. Angaben über Verurteilungen und Straftaten dürfen nur unter behördlicher Aufsicht verarbeitet werden oder wenn ein Gesetz es erlaubt und die Betroffenen schützt [5]. Ein berechtigtes Interesse allein reicht auch hier nicht. In der IT begegnet dir das an zwei Stellen: beim Führungszeugnis in der Bewerbungsmappe und bei der Akte zu einem Vorfall, in der ein Kollege als Verdächtiger steht. Ob schon der bloße Verdacht unter Art. 10 fällt, sagt der Wortlaut nicht. Behandle die Akte so, als täte er es. Einen guten Maßstab für Ermittlungen gegen Beschäftigte gibt § 26 Abs. 1 BDSG, auch wenn seine Anwendbarkeit umstritten ist (siehe unten): dokumentierte Anhaltspunkte und eine Abwägung [3].

Für deine Arbeit folgt daraus:

| Frage | Bei Daten nach Art. 9 und 10 |
|---|---|
| Schutzbedarf | Für die Betroffenen in der Regel hoch |
| Verzeichnis | Nach geltendem Recht immer nötig, unabhängig von der Größe (Art. 30 Abs. 5) |
| Folgenabschätzung | Bei *umfangreicher* Verarbeitung Pflicht, siehe Abschnitt @the-data-protection-impact-assessment |
| Maßnahmen | Bei Art. 9 nennt § 22 Abs. 2 BDSG Beispiele: Zugriff beschränken, Eingaben und Änderungen nachvollziehen, pseudonymisieren, verschlüsseln, Beteiligte schulen, Wirksamkeit prüfen [3] |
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
| Integrität und Vertraulichkeit | Alles aus den Kapiteln @cryptography bis @office-cloud, für Server auch @planning-firewalls bis @vulnerabilities |
| Rechenschaftspflicht (accountability) | Du musst *belegen* können, dass du dich daran hältst |

Der letzte Grundsatz macht den Nachweis zu deiner Aufgabe.

### Ohne Rechtsgrundlage geht nichts

Jede Verarbeitung braucht einen der Gründe aus Art. 6 DSGVO. Für Technik im Betrieb sind vier wichtig:

- **Vertrag:** Das Konto eines Mitarbeiters ist nötig, damit er arbeiten kann.
- **Rechtliche Pflicht:** Ein Gesetz verlangt die Aufbewahrung, zum Beispiel bei Rechnungen.
- **Berechtigtes Interesse:** Du wägst dein Interesse gegen das der Betroffenen ab und schreibst das Ergebnis auf. Netz- und Informationssicherheit nennt die DSGVO in Erwägungsgrund 49 ausdrücklich als solches Interesse, soweit die Verarbeitung dafür unbedingt notwendig und verhältnismäßig ist. Behörden können sich bei ihren Aufgaben nicht darauf berufen. Sie brauchen eine gesetzliche Aufgabe.
- **Einwilligung:** Sie muss freiwillig sein. Zwischen Arbeitgeber und Beschäftigten ist das selten der Fall, darum taugt sie hier meist nicht.

Für Beschäftigte gibt es im BDSG den § 26. Seit einem Urteil des Europäischen Gerichtshofs von 2023 zu einer fast gleichlautenden Vorschrift aus Hessen (C-34/21) ist zweifelhaft, ob sein erster Absatz noch anwendbar ist. Die hessische Aufsichtsbehörde rät, sich direkt auf die DSGVO zu stützen, für Maßnahmen der IT-Sicherheit etwa auf das berechtigte Interesse [8]. Ein Betriebsrat redet bei Technik, die Verhalten überwachen kann, außerdem mit.

### Was droht?

Für Verstöße gegen die Grundsätze sieht Art. 83 DSGVO Bußgelder bis zu 20 Millionen Euro oder 4 Prozent des weltweiten Jahresumsatzes vor, für Verstöße gegen Pflichten wie Verzeichnis, Sicherheit oder Folgenabschätzung bis zu 10 Millionen oder 2 Prozent. Es gilt jeweils der höhere Betrag. Kleine Büros trifft das in dieser Höhe nicht. Schadenersatz an Betroffene und der Verlust von Vertrauen kommen aber auch dort vor.

## Wer ist wofür zuständig? {#who-is-responsible-for-what}

| Rolle | Wer ist das? | Aufgabe |
|---|---|---|
| **Verantwortlicher** (controller) | Die Organisation, vertreten durch ihre Leitung | Entscheidet über Zweck und Mittel, haftet |
| **Auftragsverarbeiter** (processor) | Ein Dienstleister, der nach Weisung arbeitet: Hoster, Fernwartung, Cloud-Anbieter | Braucht einen Vertrag nach Art. 28 DSGVO |
| **Datenschutzbeauftragte** (data protection officer) | Eine interne oder externe Person mit Fachkunde | Berät und überwacht, entscheidet nicht |
| **Aufsichtsbehörde** (supervisory authority) | Meist die Datenschutzbeauftragte des Bundeslandes | Prüft, berät, verhängt Bußgelder |

Du als Administrator bist keine dieser vier. Du bist aber oft die einzige Person, die weiß, was ein System *tatsächlich* speichert. Ohne deine Auskunft kann niemand in dieser Tabelle seine Arbeit machen.

### Wann ist eine Datenschutzbeauftragte Pflicht?

Private Stellen in Deutschland müssen sie nach § 38 BDSG benennen, wenn in der Regel mindestens 20 Personen ständig mit der automatisierten Verarbeitung personenbezogener Daten beschäftigt sind [9]. Unabhängig von dieser Zahl ist sie Pflicht, sobald eine Verarbeitung eine Datenschutz-Folgenabschätzung braucht, also die gründliche Vorprüfung aus Abschnitt @the-data-protection-impact-assessment. Behörden und staatliche Hochschulen brauchen immer eine (Art. 37 DSGVO).

> **Zum Stand:** Die Bundesregierung will § 38 BDSG streichen. Das Kabinett hat den Gesetzentwurf am 9. Dezember 2026 beschlossen, der vorausgegangene Entwurf des Innenministeriums nannte den 1. Januar 2028 als Termin [10]. Der Bundestag hat noch nicht entschieden, die Pflicht besteht also weiter. Die Pflichten der DSGVO blieben auch danach bestehen, nur wäre in vielen kleinen Betrieben niemand mehr eigens dafür benannt.

### Die Datenschutzkonferenz (DSK)

Deutschland hat eine Aufsichtsbehörde des Bundes und mehrere der Länder. Damit sie dieselbe Vorschrift nicht verschieden auslegen, stimmen sie sich in der **Datenschutzkonferenz** (DSK, German Data Protection Conference) ab. Ihr gehören die Datenschutzbeauftragten des Bundes und der Länder an, dazu das Bayerische Landesamt für Datenschutzaufsicht [11].

Die DSK ist keine Behörde und erlässt keine Gesetze. Ihre Beschlüsse binden nur ihre Mitglieder. Praktisch wiegen sie trotzdem schwer: Wer sich danach richtet, weiß, wie die eigene Aufsicht den Fall voraussichtlich sieht. Diese Veröffentlichungen helfen dir bei der Arbeit:

| Veröffentlichung | Wozu sie dient |
|---|---|
| **Kurzpapiere** | Ein Thema auf wenigen Seiten, Nr. 5 zur Folgenabschätzung |
| **Orientierungshilfen** | Ausführliche Hinweise zu einem Einsatzgebiet |
| **Beschlüsse und Entschließungen** | Auslegung von Vorschriften, Stellungnahmen zur Politik |
| **Muss-Liste** | Verarbeitungen, die immer eine Folgenabschätzung brauchen |
| **Standard-Datenschutzmodell** | Methode, um aus Rechtssätzen technische Maßnahmen abzuleiten, siehe Abschnitt @from-duty-to-measure-with-the-sdm |

Du findest alles auf <https://www.datenschutzkonferenz-online.de>.

> **Verwechslungsgefahr:** Mit „DSK“ kürzen manche Organisationen auch ihr *Datenschutzkonzept* ab. Das ist ein internes Dokument, in dem Zwecke, Zuständigkeiten, Löschfristen und Maßnahmen gesammelt stehen. In diesem Buch meint DSK immer die Konferenz.

## Was du liefern musst {#what-you-have-to-deliver}

### Das Verzeichnis von Verarbeitungstätigkeiten

Art. 30 DSGVO verlangt eine Liste aller Verarbeitungen (records of processing activities). Für Organisationen unter 250 Beschäftigten gibt es zwar eine Ausnahme. Sie greift aber nicht, wenn die Verarbeitung mehr als gelegentlich stattfindet [12]. Protokolle, Konten und Gehälter laufen ständig, also braucht fast jeder ein Verzeichnis. Das ändert sich bald: Der Rat hat am 11. Dezember 2026 eine Verordnung beschlossen, nach der das Verzeichnis unter 1000 Beschäftigten meist entfällt [13]. Pflicht bleibt es dort nur für Verarbeitungen mit voraussichtlich hohem Risiko und für solche, die schon nach der DSGVO eine Datenschutzbeauftragte erfordern. Die Verordnung gilt ab dem zwanzigsten Tag nach ihrer Veröffentlichung im Amtsblatt der EU. Mitte Dezember 2026 stand diese noch aus. Sieh nach, bevor du dich auf die alte oder die neue Regel berufst. Nützlich bleibt die Liste auch ohne Pflicht: Ohne sie weißt du nicht, was du schützen, löschen oder beauskunften musst.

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

Vergleiche das mit Abschnitt @the-log-that-knew-too-much. Die Frage des Büroleiters hat jetzt eine kurze Antwort: Dafür sind die Daten nicht da, und so steht es im Verzeichnis, das er selbst unterschrieben hat.

### Technische und organisatorische Maßnahmen

Art. 32 DSGVO verlangt Sicherheit, die dem Risiko *für die Betroffenen* angemessen ist, und nennt als Beispiele Pseudonymisierung, Verschlüsselung, belastbare Systeme, schnelle Wiederherstellung und regelmäßiges Prüfen der Wirksamkeit [12]. Im Alltag heißen sie **TOM**, technische und organisatorische Maßnahmen (technical and organisational measures). Der Rest dieses Buchs liefert sie dir. Die Regelmatrix, der Nachweis der Rücksicherung und der vierteljährliche Scan gehören zu den Unterlagen darüber.

Hier findest du die wichtigsten:

| Maßnahme | Im Buch |
|---|---|
| Rollen und Berechtigungen | unten, @protecting-applications-and-data, @attack-surface-and-least-privilege und @shared-drives-one-project-not-all |
| Verschlüsselte Übertragung | @tls-how-does-the-browser-know-who-it-is-talking-to, @ssh-remote-access-with-a-key und Kapitel @vpn |
| Verschlüsselte Speicherung | @gpg-protecting-files-and-email, @the-seven-steps und @setting-up-the-backup |
| Pseudonymisieren, anonymisieren | @the-rules-gdpr-bdsg-and-state-law |
| Löschen | unten und @what-to-protect-the-security-objectives |
| Protokolle beschränken | @two-views-of-the-same-data und @what-is-worth-recording |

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

Ein Server läuft das ganze Jahr. Verschlüsselte Platten helfen ihm deshalb gegen den Einbruch in den Serverraum, aber nicht gegen den Einbruch übers Netz. Bei Cloud-Diensten entscheidet, wer den Schlüssel hält. Liegt er beim Anbieter, kann der Anbieter lesen. Was ein Büro dort selbst einstellt, steht in Kapitel @office-cloud.

Keine der drei Zeilen hilft gegen die eigene Organisation, die ihre Daten für einen neuen Zweck benutzt. Die Frage des Büroleiters aus Abschnitt @the-log-that-knew-too-much hätte auch das beste Verfahren brav entschlüsselt.

Gute Verschlüsselung lohnt sich noch aus einem anderen Grund. Geht ein Notebook verloren und sind die Daten für den Finder unlesbar, müssen die Betroffenen in der Regel nicht benachrichtigt werden (Art. 34 Abs. 3 DSGVO) [5].

### Von Anfang an und ab Werk

Zwei verwandte Pflichten stehen in Art. 25. **Datenschutz durch Technikgestaltung** (data protection by design, oft auch privacy by design) heißt, die Grundsätze schon beim Entwurf einzubauen. Datenschutzfreundliche *Voreinstellungen* (privacy by default) heißen: Wer nichts anklickt, gibt nur die Daten her, die der Zweck erfordert. Das gilt für die Menge der Daten, den Umfang der Verarbeitung, die Speicherfrist und den Kreis derer, die sie sehen [5].

| Statt | besser |
|---|---|
| Geburtsdatum als Pflichtfeld | weglassen, oder nur „über 18: ja“ |
| Neue Freigabe für alle sichtbar | sichtbar nur für die Projektgruppe |
| Protokollstufe „alles“, Frist „unbegrenzt“ | nötige Felder, 90 Tage |
| Nutzungsstatistik an den Hersteller eingeschaltet | ausgeschaltet, bis jemand sie begründet |
| Kundendaten als Testdaten | erfundene Daten |

Führst du eine neue Software ein, stell also *vorher* die Frage, was sie von Haus aus aufzeichnet und nach außen schickt.

### Verträge mit Dienstleistern

Verarbeitet jemand Daten in deinem Auftrag, braucht ihr einen **Vertrag zur Auftragsverarbeitung** (AV-Vertrag, data processing agreement). Auch Fernwartung gehört dazu, wenn der Dienstleister dabei personenbezogene Daten sehen kann. Der Vertrag regelt unter anderem Weisungen, Vertraulichkeit, Unterauftragnehmer, Prüfrechte und das Löschen am Ende [12]. Was du einen Dienstleister sonst noch fragst und wie du ihn wieder verabschiedest, steht in Kapitel @visitors-and-providers. Bei Cloud-Diensten ergänzt ihn der Prüfbericht nach C5. Er ersetzt ihn nicht. Wie du ihn liest und was du vor dem Kauf noch fragst, auch zur Übermittlung in die USA, steht in Abschnitt @buying-in-and-moving-out-again.

### KI-Dienste im Büro

Eine Kollegin lässt sich von einem Chatdienst einen Brief an einen Bauherrn umformulieren. Dafür kopiert sie den ganzen Schriftwechsel hinein, mit Namen, Anschrift und der Zahlungsschwierigkeit vom Mai. Sie benutzt ihr privates Konto, denn ein dienstliches gibt es nicht. Datenschutzrechtlich hat das Büro soeben Kundendaten an einen Anbieter übermittelt, mit dem es keinen Vertrag hat.

Ein Verbot hilft wenig, solange der Dienst nützlich ist und auf jedem Telefon läuft. Die Datenschutzkonferenz beschreibt genau diese Lage: Ohne klare Regeln wird KI eigenmächtig und unkontrolliert benutzt [14]. Aus ihren Empfehlungen ergeben sich vier Entscheidungen:

| Frage | Empfehlung |
|---|---|
| Welcher Dienst? | Ein *geschlossenes* System: abgegrenzter Nutzerkreis, und die Eingaben dienen dem Anbieter nicht zum Training. Dazu ein AV-Vertrag wie bei jedem anderen Dienstleister |
| Mit welchem Konto? | Mit einem dienstlichen. Private Konten bleiben draußen |
| Wie eingestellt? | Training mit Eingaben aus, gespeicherter Verlauf aus, soweit niemand ihn braucht |
| Wer prüft das Ergebnis? | Ein Mensch, bevor es verwendet wird. Solche Systeme formulieren auch Falsches überzeugend |

Warum das so ist, erklärt das Kapitel ["How a language model works"](https://github.com/rbe/software-development-book/blob/main/chapters/understanding-ai/content/understanding-ai.md) in *Art of Coding*, unserem Buch über Softwareentwicklung (auf Englisch).

Der verbreitete Trick, einfach die Namen zu löschen, genügt meist nicht. „Der Zahnarzt, der in Musterdorf neben der Kirche baut“ ist auch ohne Namen zu erkennen (Abschnitt @the-rules-gdpr-bdsg-and-state-law). Und nicht alles Schützenswerte sind Personendaten: Ein Angebot, ein Vertragsentwurf oder ein Passwort in einer Konfigurationsdatei gehören ebenso wenig in ein fremdes Eingabefeld.

Für das Büro passt die Regel auf eine halbe Seite:

```text
KI-Regel des Planungsbüros

Erlaubt:   Dienst X mit dem Bürokonto. Allgemeine Fragen, eigene Texte
           ohne Personen, veröffentlichte Unterlagen.
Nur nach   Kundendaten und Projektdaten, wenn die Leitung den
Freigabe:  Zweck eingetragen hat (Verzeichnis, Abschnitt @what-you-have-to-deliver).
Verboten:  Private Konten für Büroarbeit. Personalakten,
           Gesundheitsdaten, Passwörter, Schlüssel.
Agenten:   Nur nach Freigabe, mit eigenem Konto.
Immer:     Ergebnis selbst prüfen. Wer es verschickt, steht dafür ein.
Fehler:    Etwas Falsches eingegeben? Sofort melden, kein Ärger.
```

Liest ein Assistent eure Postfächer oder Ordner mit, stellt sich noch eine technische Frage: Er sieht, was das Konto sieht, mit dem er läuft. Ein großzügiges Leserecht fiel bisher kaum auf, weil niemand alle Ordner durchsucht. Der Assistent tut es in Sekunden. Räum also zuerst die Rechte auf (Abschnitt @shared-drives-one-project-not-all). Kann er auch handeln, etwa Mails verschicken, ist er ein Agent, und um den geht es in Kapitel @ai-agents.

Setzt eine KI Menschen in eine Reihenfolge, etwa Bewerbungen, reicht diese halbe Seite nicht. Dann prüfst du die Folgenabschätzung aus Abschnitt @the-data-protection-impact-assessment und Art. 22 DSGVO, der automatisierte Einzelentscheidungen begrenzt.

Auch die KI-Verordnung der EU betrifft kleine Betriebe. Wer KI-Systeme beruflich einsetzt, muss Maßnahmen ergreifen, die den Aufbau von KI-Kompetenz beim Personal unterstützen. Ein bestimmtes Niveau muss er seit der Änderung vom Juli 2026 für niemanden garantieren [15]. Eine Stunde mit echten Beispielen aus dem Büro und eine Teilnahmeliste sind ein guter Anfang.

### Das Löschkonzept

„Wir löschen, was wir nicht mehr brauchen“ ist ein Vorsatz. Ein **Löschkonzept** (deletion concept) nennt für jede Datenart eine Frist, ein Ereignis, mit dem sie beginnt, und einen Weg, wie gelöscht wird. Eine Anleitung dafür gibt die Norm DIN EN ISO/IEC 27555, die 2025 die bekannte DIN 66398 abgelöst hat [16].

Zwei Kräfte ziehen an der Frist. Der Datenschutz sagt: löschen, sobald der Zweck entfällt. Handels- und Steuerrecht sagen: aufheben, und zwar mindestens so lange [17]:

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

Nur die Rechnungsfrist steht so im Gesetz. Die übrigen hat das Büro selbst gewählt und muss sie begründen. Bei den Bewerbungen geht das so: Wer sich diskriminiert fühlt, hat ab dem Zugang der Absage zwei Monate, um den Anspruch schriftlich geltend zu machen, und danach drei Monate für die Klage [18]. Ein Tarifvertrag kann die erste Frist ändern. Mit etwas Luft ergibt das sechs.

Was für den Alltag nicht mehr gebraucht wird, aber noch aufbewahrt werden muss, wird *gesperrt*: Es wandert in ein Archiv, das nur die Buchhaltung öffnen kann. Aus dem Kundensystem verschwindet es.

Statt zu löschen, darfst du auch anonymisieren, wenn es wirklich anonym ist. Aus drei Jahren Störungsmeldungen wird dann eine Statistik ohne Namen.

**Eine Frist im Dokument löscht nichts.** Richte die Löschung als Programm ein und prüfe sie wie jede andere Maßnahme: Suche einmal im Quartal nach dem ältesten Eintrag. Ist er älter als erlaubt, hast du einen Befund. Denke auch an die Kopien: Datensicherungen, Auszüge auf dem eigenen Rechner, Ausdrucke. Führe eine Liste der gelöschten Kennungen, damit eine Rücksicherung sie nicht wiederbelebt. Für ausgemusterte Datenträger helfen die Schutzklassen aus Abschnitt @what-to-protect-the-security-objectives.

### Rechte der Betroffenen

Menschen können verlangen, dass du etwas mit ihren Daten tust. Ob das gelingt, entscheidet sich in der Technik [5]:

| Recht | Was die Person verlangen kann | Was dein System können muss |
|---|---|---|
| **Auskunft** (Art. 15) | Eine Kopie ihrer Daten, dazu Zweck, Empfänger, Speicherdauer und Herkunft | Alle Systeme nach einer Person durchsuchen und das Ergebnis ausgeben, ohne die Rechte Dritter zu verletzen |
| **Berichtigung** (Art. 16) | Falsches korrigieren, Unvollständiges ergänzen | An *einer* Stelle ändern und die Änderung überall ankommen lassen |
| **Löschung** (Art. 17), „Recht auf Vergessenwerden“ | Löschen, etwa wenn der Zweck entfallen, die Einwilligung widerrufen oder die Verarbeitung unrechtmäßig ist | Einzelne Personen löschen, ohne die Datenbank zu beschädigen. Aufbewahrungspflichten erkennen und dann sperren |
| **Einschränkung** (Art. 18) | Daten behalten, aber nicht benutzen, solange zum Beispiel ihre Richtigkeit strittig ist | Ein Sperrkennzeichen, das alle Auswertungen beachten |
| **Datenübertragbarkeit** (Art. 20) | Die *selbst bereitgestellten* Daten in einem strukturierten, gängigen, maschinenlesbaren Format | Ausgabe als JSON, XML oder CSV. Ein PDF ist schwer weiterzuverarbeiten und taugt kaum |
| **Widerspruch** (Art. 21) | Verarbeitung auf Grundlage berechtigter Interessen oder öffentlicher Aufgaben beenden, mit Gründen aus der eigenen Lage. Bei Direktwerbung ohne Begründung | Eine Person vom Verfahren ausnehmen |

Kein Recht gilt grenzenlos. Eine Rechnung wird nicht gelöscht, solange das Steuerrecht sie verlangt (Art. 17 Abs. 3). Die Übertragbarkeit gibt es nur, wenn die Daten automatisiert und aufgrund einer Einwilligung oder eines Vertrags verarbeitet werden. Protokolle, die auf berechtigtem Interesse beruhen, gehören nicht dazu. Einem Widerspruch kann die Organisation zwingende Gründe entgegenhalten, außer bei Direktwerbung. Bei der Auskunft dürfen Daten außen vor bleiben, die nur noch in der Datensicherung liegen, wenn der Aufwand unverhältnismäßig wäre und die Sicherung technisch zu nichts anderem dient (§ 34 BDSG) [3]. Halte solche Ablehnungen mit Gründen fest. Die Person erfährt binnen eines Monats, warum du ablehnst und dass sie sich bei der Aufsichtsbehörde beschweren oder klagen kann (Art. 12 Abs. 4).

Ein fester Ablauf erspart Hektik:

1. **Eingang notieren.** Die Antwort muss unverzüglich hinaus, spätestens nach einem Monat. In schwierigen Fällen sind zwei weitere Monate möglich, wenn du das im ersten Monat mit Begründung mitteilst (Art. 12).
2. **Identität klären,** aber nur bei begründeten Zweifeln. Wer Auskünfte an jeden schickt, der danach fragt, hat eine Datenpanne mit Begleitschreiben.
3. **Suchen.** Die Liste der Systeme liefert das Verzeichnis.
4. **Prüfen,** ob Pflichten oder Rechte anderer entgegenstehen. Das entscheidet nicht die Administration.
5. **Ausführen und Empfänger informieren.** Wer die Daten von euch bekommen hat, muss von Berichtigung, Löschung und Einschränkung erfahren, außer das ist unmöglich oder unverhältnismäßig aufwendig (Art. 19).
6. **Nachweisen.** Festhalten, was wann geschah, ohne die gelöschten Daten dabei zu wiederholen.

Spiele das einmal mit deinem eigenen Namen durch. Am Tag der ersten echten Anfrage ist es dafür zu spät.

### Wenn etwas passiert

Eine Verletzung des Schutzes personenbezogener Daten ist binnen 72 Stunden zu melden, außer sie führt voraussichtlich nicht zu einem Risiko für die Betroffenen. Was dann zu tun ist, steht in Kapitel @emergency.

> **Zum Stand:** Die EU verhandelt unter dem Namen *Digital Omnibus* über Änderungen der DSGVO. Die Kommission will Pannen nur noch bei voraussichtlich hohem Risiko und binnen 96 statt 72 Stunden melden lassen [19]. Der Rat unterstützt das seit dem 21. Oktober 2026 im Grundsatz [20]. Im Parlament lag im Oktober 2026 erst ein Berichtsentwurf der Ausschüsse vor [21]. Es gilt also das bisherige Recht.

### Wann das nicht reicht

Verzeichnis, Rechte und Fristen genügen für den Alltag eines Büros. Manche Vorhaben greifen tiefer in das Leben anderer ein. Für sie verlangt Art. 35 DSGVO *vor* dem Start eine Datenschutz-Folgenabschätzung [12]. Halte an, wenn eines davon zutrifft:

- Die Technik beobachtet Menschen regelmäßig, zum Beispiel mit Kameras, Ortung oder der Aufzeichnung ihrer Internetnutzung.
- Gesundheitsdaten oder andere heikle Angaben nach Art. 9 werden in größerem Umfang verarbeitet.
- Ein Programm bewertet oder sortiert Menschen.
- Daten aus verschiedenen Quellen werden über dieselben Menschen zusammengeführt.

Diese vier Zeichen sind unsere Kurzfassung und entscheiden noch nichts. Sie sagen dir nur, wann du weiterlesen musst: Die vollständige Prüfung steht in Abschnitt @the-data-protection-impact-assessment. Trifft keines zu, schreib auch das auf, mit Grund und Datum.

## Übung: Dein erstes Verzeichnis

Wähle ein System aus deinem Netz, das Menschen beobachten *könnte*: den WLAN-Router, die Türschließanlage, eine Kamera, den Netzwerkspeicher oder das Kundenprogramm. Hast du keines, nimm das Gast-WLAN des Planungsbüros. Es speichert je Gerät die Hardwareadresse, den Zugangspunkt und die Zeit, bisher ohne Frist.

**Schritt 1: Nachsehen (15 Minuten).** Finde heraus, was das System *wirklich* speichert. Verlass dich nicht auf das Handbuch, sieh dir einen Eintrag an. Bei fremden Systemen brauchst du dafür die Erlaubnis aus Kapitel @permission.

**Schritt 2: Verzeichnis (20 Minuten).** Fülle die Tabelle aus Abschnitt @what-you-have-to-deliver aus. Streiche danach jedes Datenfeld, für das du beim Zweck keinen Satz findest. Prüfe, ob sich aus den übrigen etwas nach Art. 9 ablesen lässt.

**Schritt 3: Zwei Einstufungen (10 Minuten).** Bestimme den Schutzbedarf der Daten einmal für die Organisation und einmal für die Betroffenen.

**Schritt 4: Die Frist nachweisen (15 Minuten).** Lege eine Löschfrist fest und stelle sie ein. Schreibe auf, wie alt der älteste Eintrag danach höchstens sein darf. Suche ihn dann. Zur Gegenprobe suchst du einen Eintrag von heute: Findest du auch den nicht, hast du an der falschen Stelle gesucht, und der erste Test beweist nichts.

**Schritt 5: Reicht das? (10 Minuten).** Gehe die vier Zeichen am Ende von Abschnitt @what-you-have-to-deliver durch und schreibe das Ergebnis mit Grund und Datum auf.

<details>
<summary>Musterlösung für das Gast-WLAN</summary>

**Verzeichnis (Auszug):** Zweck ist, Störungen zu beheben und Missbrauch aufzuklären. Nötig sind dafür Hardwareadresse, Zugangspunkt und Zeit für wenige Tage. Löschfrist: 7 Tage, automatisch. Eine Auswertung, welcher Gast wie oft und wie lange da war, gehört nicht zum Zweck.

**Schutzbedarf:** Für das Büro normal. Für die Gäste ebenfalls normal, solange nur sieben Tage gespeichert werden. Bei einem Jahr ließe sich ablesen, wer wann mit wem im Haus war. Dann wäre er hoch.

**Frist:** Der älteste Eintrag darf höchstens sieben Tage alt sein. Im Gerät stimmt das am Tag nach der Umstellung. In einem Ordner für Störungen liegt aber noch eine Liste vom März, die Jonas damals herauskopiert hat. Sie wird gelöscht, und im Verzeichnis steht seitdem auch dieser Ordner.

**Reicht das?** Das Netz erfasst, welches Gerät wann wo war. Jonas könnte Gäste damit beobachten, tut es aber nicht: Er sieht nur bei einer Störung hinein, und nach sieben Tagen ist alles weg. Er schaut trotzdem in Abschnitt @the-data-protection-impact-assessment nach und hält fest: keine Folgenabschätzung, mit Grund und Datum. Ein Einkaufszentrum, das mit denselben Daten Laufwege auswertet, käme zum gegenteiligen Ergebnis. *Gleiche Technik, anderer Zweck.*

</details>

### So prüfst du deine Lösung

- Eine andere Person versteht den Zweck, ohne nachzufragen.
- Zu jedem gespeicherten Feld gibt es einen Grund.
- Die Löschfrist setzt ein Programm durch, und du hast den ältesten Eintrag nachgesehen. Den Eintrag von heute hast du gefunden.
- Du hast auch an Kopien gedacht: Ausdrucke, Mailanhänge, Ordner für Störungen.

## Zusammenfassung

- IT-Sicherheit schützt die Organisation, Datenschutz schützt die Menschen hinter den Daten. Beide nutzen oft dieselben Maßnahmen.
- Auch ein perfekt gesichertes System kann den Datenschutz verletzen, wenn der Zweck fehlt oder überdehnt wird.
- Die DSGVO gilt unmittelbar. Das BDSG ergänzt sie für private Stellen und Bundesbehörden, Landesgesetze für Hochschulen und Behörden der Länder.
- Für besondere Kategorien (Art. 9) und Straftaten (Art. 10) reicht ein berechtigtes Interesse nicht. Auch Daten, aus denen man so etwas nur erschließt, können darunterfallen.
- Zweck, Umfang und Löschfrist werden festgelegt, bevor gesammelt wird. Das Löschkonzept beachtet auch die Aufbewahrungspflichten.
- Rechte der Betroffenen lassen sich nur erfüllen, wenn die Systeme nach Personen suchen, ändern, löschen und ausgeben können.
- Die DSK ist der Zusammenschluss der Aufsichtsbehörden. Ihre Papiere sind keine Gesetze, zeigen aber, wie die Aufsicht denkt.
- Beobachtet, bewertet oder verknüpft ein Vorhaben Menschen, wird vor dem Start geprüft, ob eine Folgenabschätzung nötig ist.

### Kontrollfragen

1. Eine Kundendatenbank ist verschlüsselt, streng zugriffsgeschützt und gut gesichert. Kann sie trotzdem gegen den Datenschutz verstoßen?
2. Du ersetzt im Protokoll alle Benutzernamen durch Nummern und bewahrst die Zuordnung im Tresor auf. Gilt die DSGVO noch?
3. Ein Büro mit acht Leuten sagt: „Das Verzeichnis gilt erst ab 250 Beschäftigten.“ Stimmt das?
4. Ist ein Beschluss der DSK für dein Unternehmen verbindlich?
5. Eine Kundin verlangt, alle ihre Daten zu löschen, auch die Rechnung von 2025. Was tust du?
6. Die Löschfrist von 90 Tagen steht im Verzeichnis und ist im Gerät eingestellt. Was fehlt noch?

<details>
<summary>Antworten</summary>

1. Ja. Vielleicht fehlt die Rechtsgrundlage, es werden zu viele Daten gespeichert, oder es wird nie gelöscht. Sicherheit ist nur einer der Grundsätze.
2. Ja. Das ist Pseudonymisierung. Mit der Liste aus dem Tresor lässt sich der Bezug wiederherstellen.
3. Nach dem Recht vom Dezember 2026 nicht. Die Ausnahme greift nicht, wenn Daten mehr als gelegentlich verarbeitet werden. Schon Lohnabrechnung und Protokolle laufen ständig. Die bereits beschlossene Lockerung würde das Büro weitgehend befreien, sobald sie in Kraft ist.
4. Nein, er bindet nur die Mitglieder der DSK. Er zeigt aber, wie deine Aufsichtsbehörde den Fall voraussichtlich beurteilt.
5. Alles löschen, wofür kein Grund mehr besteht. Die Rechnung bleibt bis Ende 2033 gesperrt im Archiv, weil § 147 AO acht Jahre verlangt. Die Kundin bekommt binnen eines Monats eine Antwort, die das erklärt und auf ihr Beschwerderecht hinweist.
6. Der Nachweis. Suche den ältesten Eintrag, auch in Kopien und Sicherungen, und zur Gegenprobe einen von heute.

</details>

### Neue Begriffe

Datenschutz, Informationelle Selbstbestimmung, Personenbezogene Daten, Besondere Kategorien personenbezogener Daten, Pseudonymisierung, Anonymisierung, DSGVO, BDSG, Zweckbindung, Datenminimierung, Gewährleistungsziel, Standard-Datenschutzmodell, Verzeichnis von Verarbeitungstätigkeiten, TOM, Berechtigungskonzept, Transportverschlüsselung, Verschlüsselung ruhender Daten, Datenschutz durch Technikgestaltung, Löschkonzept, Auftragsverarbeitung, Datenschutzkonferenz. Kurze Erklärungen stehen im Glossar (Kapitel @glossary).

### Ausblick

Damit steht der Rahmen: Du kennst deine Risiken, deine Erlaubnis und die Rechte der Menschen in deinem Netz. Jetzt beginnt die Technik. Kapitel @network-and-command-line erklärt Adressen, Netze und Ports. Dort findest du auch heraus, welche Dienste auf deinem Rechner lauschen.

## Quellen {-}

1. Datenschutzkonferenz: Das Standard-Datenschutzmodell, Version 3.1a (Version 3.1 beschlossen am 14. Mai 2024), Abschnitt C1, <https://www.datenschutz-mv.de/static/DS/Dateien/Datenschutzmodell/SDM-Methode-V31a.pdf>. Quellenvermerk: Konferenz der unabhängigen Datenschutzaufsichtsbehörden des Bundes und der Länder (Datenschutzkonferenz), Datenlizenz Deutschland – Namensnennung – Version 2.0 (<https://www.govdata.de/dl-de/by-2-0>). Inhalte zusammengefasst und auf ein eigenes Beispiel übertragen.
2. Bundesbeauftragte für den Datenschutz und die Informationsfreiheit: Die Grundlagen des Datenschutzrechts, <https://www.bfdi.bund.de/DE/Buerger/Inhalte/Allgemein/Datenschutz/GrundlagenDatenschutzrecht.html>; Bundesverfassungsgericht, Urteil vom 15. Dezember 1983, 1 BvR 209/83 u. a., Leitsatz 1, <https://www.bundesverfassungsgericht.de/SharedDocs/Entscheidungen/DE/1983/12/rs19831215_1bvr020983.html>
3. Bundesdatenschutzgesetz, §§ 1, 22, 26 und 34, <https://www.gesetze-im-internet.de/bdsg_2018/>
4. Europäischer Gerichtshof, Urteil vom 4. September 2025, C-413/23 P, Rn. 76 bis 86, <https://eur-lex.europa.eu/legal-content/DE/TXT/?uri=CELEX:62023CJ0413>. Es erging zur Datenschutzverordnung für die Organe der EU (2018/1725), die denselben Begriff verwendet. Zu anonymen Daten: Erwägungsgrund 26 DSGVO
5. DSGVO, Art. 9, 10, 12, 15 bis 21, 25 und 34, amtlicher Text wie Quelle 12
6. Datenschutzkonferenz: Kurzpapier Nr. 17, Besondere Kategorien personenbezogener Daten, Stand 27. März 2018, <https://www.datenschutzkonferenz-online.de/media/kp/dsk_kpnr_17.pdf>
7. Europäischer Gerichtshof, Urteil vom 4. Oktober 2024, C-21/23 (Lindenapotheke), Rn. 83 bis 90, <https://eur-lex.europa.eu/legal-content/DE/TXT/?uri=CELEX:62023CJ0021>
8. Hessischer Beauftragter für Datenschutz: Handreichung zum Beschäftigtendatenschutz nach dem Urteil C-34/21, Mai 2023, <https://datenschutz.hessen.de/sites/datenschutz.hessen.de/files/2023-05/handreichung_beschaeftigtendatenschutz_eugh-urteil.pdf>
9. § 38 BDSG, <https://www.gesetze-im-internet.de/bdsg_2018/__38.html>
10. Asshoff Legal: Datenschutzbeauftragter abgeschafft? § 38 BDSG, Stand 8. Dezember 2026, <https://asshoff.legal/artikel/datenschutzbeauftragter-pflicht-abschaffung-38-bdsg-buerokratieabbau-2026.html>; Bundesregierung: Ergebnisse der Kabinettssitzung vom 9. Dezember 2026, <https://www.bundesregierung.de/breg-de/aktuelles/bundeskabinett-ergebnisse-2464072>
11. Datenschutzkonferenz: Geschäftsordnung, Stand Februar 2024, <https://www.datenschutzkonferenz-online.de/media/dsk/Geschaeftsordnung_DSK_Stand_Februar-2024.pdf>
12. DSGVO, Kapitel IV (Art. 25, 28, 30, 32, 33 und 35), amtlicher Text: <https://eur-lex.europa.eu/legal-content/DE/TXT/?uri=CELEX:32016R0679>
13. Rat der EU: Verordnung „Omnibus IV“, PE-CONS 49/26, Verfahren 2025/0130(COD), <https://data.consilium.europa.eu/doc/document/PE-49-2026-INIT/en/pdf>; Tagesordnung der A-Punkte vom 11. Dezember 2026, Dokument 16927/26, <https://data.consilium.europa.eu/doc/document/ST-16927-2026-INIT/en/pdf>
14. Datenschutzkonferenz: Orientierungshilfe Künstliche Intelligenz und Datenschutz, Version 1.0, 6. Mai 2024, Abschnitte 1.7, 1.9, 2.2, 2.4, 2.5, 3.1 und 3.3, <https://www.datenschutz-bayern.de/dsbk-ent/DSK_OH_KI_und_Datenschutz.pdf>
15. Verordnung (EU) 2024/1689 (KI-Verordnung), Art. 4 in der Fassung der Verordnung (EU) 2026/1744 vom 8. Juli 2026, Art. 1 Nr. 5, <https://eur-lex.europa.eu/eli/reg/2026/1744/oj/deu>
16. DIN EN ISO/IEC 27555:2025-09, Leitlinien zur Löschung personenbezogener Daten, Ersatz für DIN 66398:2016-05, <https://www.dinmedia.de/en/standard/din-en-iso-iec-27555/390032326>. Der Text der Norm lag nicht vor.
17. § 257 HGB, <https://www.gesetze-im-internet.de/hgb/__257.html>; § 147 AO, <https://www.gesetze-im-internet.de/ao_1977/__147.html>
18. § 15 Abs. 4 AGG, <https://www.gesetze-im-internet.de/agg/__15.html>; § 61b ArbGG, <https://www.gesetze-im-internet.de/arbgg/__61b.html>
19. Europäische Kommission: Vorschlag COM(2025) 837, 19. November 2025, <https://eur-lex.europa.eu/legal-content/EN/TXT/HTML/?uri=CELEX:52025PC0837>
20. Rat der EU: Verhandlungsmandat, Dokument 14756/26, 22. Oktober 2026, <https://data.consilium.europa.eu/doc/document/ST-14756-2026-INIT/en/pdf>, und Pressemitteilung vom 21. Oktober 2026
21. Europäisches Parlament: Verfahren 2025/0360(COD), Stand 27. Oktober 2026, <https://oeil.europarl.europa.eu/oeil/en/procedure-file?reference=2025/0360(COD)>

<!-- translated from 0c4f8f5ff33a1e836c2ac60ca3f7778be52edb35 -->
