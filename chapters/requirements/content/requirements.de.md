# Vorgaben für größere Vorhaben

**Lernziel:** Nach diesem Kapitel kannst du begründen, welche Vorgaben für ein Vorhaben gelten, die Risiken für die Organisation und für die Menschen in einer gemeinsamen Analyse behandeln und aus einem Ziel eine Maßnahme machen, die sich prüfen lässt.

**Voraussetzungen:** Kapitel @risks und @data-protection. Für Teil B der Übung brauchst du einen Rechner mit `curl` und `jq`, für alles andere nur etwas zu schreiben.

> **Zum Stand:** Dieses Kapitel beschreibt die Rechtslage in Deutschland im Dezember 2026 aus Sicht der Technik. Die Aussagen wurden mit den Gesetzestexten und den Veröffentlichungen von BSI und Aufsichtsbehörden abgeglichen, aber von keiner Juristin und keinem Juristen geprüft. Das Kapitel ersetzt keine Rechtsberatung. Die Befehle für den Katalog liefen am 25. Dezember 2026 mit `jq` 1.7.

## Der Fragebogen mit 64 Zeilen {#the-questionnaire-with-64-rows}

Das Planungsbüro soll für die Stadtwerke ein Umspannwerk mitplanen, der größte Auftrag seit Jahren. Vor dem Vertrag kommt eine Tabelle mit 64 Zeilen, Rückgabe bis Freitag. Zeile 9: „Sind Sie eine wichtige Einrichtung im Sinne von NIS-2?“ Zeile 17: „Nach welcher Methode bewerten Sie Risiken?“ Zeile 31: „Liegt für die Verarbeitung von Personaldaten eine Folgenabschätzung vor?“ Hinter jeder Zeile stehen zwei Kästchen und eine leere Spalte.

Jonas kreuzt „ja“ an, wo er das Wort schon einmal gehört hat. Die Chefin soll unterschreiben und bleibt an der leeren Spalte hängen. Darüber steht „Nachweis“.

Hinter den 64 Zeilen stecken nur wenige Regelwerke. Sie überschneiden sich, benutzen dieselben Wörter und wollen Verschiedenes. Dieses Kapitel sortiert sie und zeigt, wie du sie mit *einer* Analyse bedienst, statt viermal dasselbe aufzuschreiben.

## Welche Vorgabe gilt für dich? {#which-requirement-applies-to-you}

| Vorgabe | Gilt, wenn | Im Blick | Am Ende hast du |
|---|---|---|---|
| **NIS-2**, umgesetzt im BSI-Gesetz | Branche und Größe passen | Der Betrieb und alle, die von ihm abhängen | Belegte Maßnahmen in zehn Bereichen |
| **Datenschutz-Folgenabschätzung** nach Art. 35 DSGVO | Ein Vorhaben bringt für Menschen voraussichtlich ein hohes Risiko | Die Menschen hinter den Daten | Eine schriftliche Prüfung vor dem Start |
| **Grundschutz++** des BSI | Ein Vertrag oder eine Vorschrift es verlangt, sonst freiwillig | Die Organisation | Einen Kreislauf mit Anforderungen zum Abhaken |
| **Standard-Datenschutzmodell** der Aufsichtsbehörden | Freiwillig | Die Menschen hinter den Daten | Ziele, die ein Test bestätigen oder widerlegen kann |

Die ersten beiden sind Pflichten. Die anderen beiden sind Werkzeuge, mit denen du Pflichten erfüllst. Fragt jemand „Machen Sie NIS-2 oder Grundschutz?“, ist das wie die Frage, ob du Steuern zahlst oder eine Tabellenkalkulation benutzt.

## NIS-2: zehn Punkte und eine Unterschrift {#nis-2-ten-points-and-a-signature}

Das BSI-Gesetz setzt die europäische Richtlinie **NIS-2** um. Unter diesem Namen steht sie in den Angeboten, die du bekommst.

**Fällst du darunter?** Kläre das am besten heute und nicht am Tag eines Vorfalls. Als Faustregel nach § 28 BSIG: Erfasst sind Unternehmen aus den im Gesetz genannten Branchen ab 50 Beschäftigten oder ab mehr als 10 Millionen Euro Umsatz und Bilanzsumme, einzelne Arten von Diensten auch darunter [1]. Bildungseinrichtungen gelten im Sinne des Gesetzes nicht als Forschungseinrichtungen (§ 2 BSIG). Eine Hochschule ist damit nicht automatisch außen vor: Sie kann mit einzelnen Tätigkeiten unter das Gesetz fallen, und das Landesrecht kann eigene Meldepflichten enthalten. Lass das juristisch klären.

Wer erfasst ist, muss erhebliche Vorfälle binnen 24 Stunden melden (Abschnitt @reporting-when-the-bsi-act-applies). Das ist aber nur ein Teil. § 30 BSIG verlangt Maßnahmen, die geeignet, verhältnismäßig und wirksam sind, und dass du sie dokumentierst [2]. Die Mindestliste hat zehn Punkte. Das meiste davon kennst du:

| § 30 Abs. 2 verlangt, gekürzt | In diesem Buch |
|---|---|
| 1. Risikoanalyse und Sicherheitskonzept | @risks, @one-risk-analysis-two-questions |
| 2. Bewältigung von Vorfällen | @emergency, @responding |
| 3. Aufrechterhaltung des Betriebs, Sicherung, Wiederherstellung, Krisenmanagement | @office-backup, @server-backup, @working-while-the-it-is-down |
| 4. Sicherheit der Lieferkette, also deiner Dienstleister | @visitors-and-providers, @what-you-have-to-deliver, @accounts-outside-the-house, @buying-in-and-moving-out-again |
| 5. Sicherheit bei Kauf, Entwicklung und Wartung, Umgang mit Schwachstellen | @vulnerabilities, @owasp, @untrusted-input |
| 6. Prüfen, ob die Maßnahmen wirken | @nmap, @simulating-attacks, jede Gegenprobe |
| 7. Grundlegende Schulungen und Sensibilisierung | @email-technology-and-one-rule-for-people |
| 8. Kryptografie | @cryptography, @keys-and-certificates |
| 9. Personal, Zugriffskontrolle, Verwaltung der Systeme | @hardening-servers, @central-login |
| 10. Mehrfaktor-Anmeldung, gesicherte Kommunikation, auch im Notfall | @yubikey-keys-you-can-touch, @office-cloud, @central-login, @the-steps-of-incident-response |

Die Leitung kann das nicht an die Technik abgeben. Nach § 38 BSIG muss die Geschäftsleitung die Maßnahmen umsetzen und überwachen und selbst regelmäßig an Schulungen teilnehmen. Verletzt sie das schuldhaft, haftet sie ihrer Einrichtung für den Schaden [3].

**Und wenn du nicht darunterfällst?** Dann trifft es dich womöglich über Punkt 4. Größere Auftraggeber müssen auf ihre Lieferanten achten und schicken Fragebögen. Antworte ehrlich und mit Nachweisen: Das Datum der letzten Rücksicherung überzeugt mehr als ein Kreuz bei „ja“. Die Tabelle taugt auch ohne Pflicht als Prüfliste, ob in deinem Netz ein ganzes Thema fehlt.

## Grundschutz++: ein Kreislauf zum Nachschlagen {#grundschutz-a-cycle-to-look-things-up-in}

Du musst den Kreislauf aus Kapitel @risks nicht selbst erfinden. Das BSI beschreibt mit dem **Grundschutz++** eine ausgearbeitete Methode dafür. Er löst seit Oktober 2026 schrittweise den bisherigen **IT-Grundschutz** ab und besteht aus zwei Teilen:

- **Die Methode** steht im BSI-Standard 300-1. Sie führt in fünf Schritten durch Erhebung und Planung, Anforderungsanalyse, Realisierung, Überwachung und kontinuierliche Verbesserung [4]. Das ist unser Kreislauf mit etwas feinerer Einteilung.
- **Der Anwenderkatalog** sagt, was zu tun ist. Im Dezember 2026 enthält er 1.014 Anforderungen in 20 Themengebieten, den **Praktiken** [5]. Er wird laufend gepflegt, die Zahl ändert sich also.

Jede Anforderung hat eine Nummer und ist nach demselben Muster gebaut. Ein Beispiel:

> **BER.5.8** Berechtigung für Anwendungen von Externe Netzanschlüssen SOLLTE Phishing-resistente Mehr-Faktor-Authentisierung für alle Schnittstellen, auf die von Extern zugegriffen werden könnte, aktivieren. [5]

Schön klingt das nicht, aber es lässt sich lesen: `BER` ist die Praktik *Berechtigung*. Auf das großgeschriebene Wort kommt es an:

| Wort | Bedeutung | Anzahl |
|---|---|---|
| **MUSS** | ohne Ausnahme zu erfüllen | 150 |
| **SOLLTE** | zu erfüllen; wer dauerhaft abweicht, bewertet und begründet das Risiko | 637 |
| **KANN** | freiwillig | 227 |

Dazu trägt jede Anforderung ein *Sicherheitsniveau*: `normal-SdT` für den Stand der Technik bei normalem Schutzbedarf (784 Anforderungen) oder `erhöht` für mehr (230). Die Einstufung kennst du aus Abschnitt @what-to-protect-the-security-objectives: Bei hohem Schutzbedarf verlangt die Methode zusätzlich eine eigene Risikobetrachtung.

Für ein Büro mit zwölf Leuten ist der ganze Katalog zu viel. Als Prüfliste für ein einzelnes Thema ist er ausgezeichnet. Lies zuerst das Kapitel in diesem Buch und gehe danach die passende Gruppe durch, erst MUSS, dann SOLLTE:

| Thema | Gruppen im Katalog | Kapitel |
|---|---|---|
| Schutzbedarf einstufen | GC.7 Informationssicherheitseinstufung | @risks |
| Löschen und vernichten | ASST.7 Löschen und Vernichten | @risks, @data-protection |
| Pseudonymisieren, anonymisieren | ASST.3.7, ASST.3.8 | @data-protection |
| Verschlüsselt übertragen | KONF.14.1, ASST.4.2 | @cryptography, @vpn |
| Verschlüsselt speichern | KONF.3.2, KONF.11.8, NOT.4.8 | @cryptography, @hardening-servers, @server-backup |
| Schlüssel und Zertifikate | BER.7 Schlüsselmanagement | @keys-and-certificates |
| Zweiter Faktor | BER.5 Umgang mit Authentisierungsmitteln | @cryptography, @office-cloud, @central-login |
| Netzplanung und Firewall | ARCH.2 Netzdesign, ARCH.5 Perimeterschutz | @planning-firewalls bis @running-pf, @university-network |
| VPN | ARCH.6 Vertraulichkeit und Integrität im Weitverkehrsnetz | @vpn |
| WLAN | ARCH.3 Wireless LAN | @wifi |
| Server und Arbeitsplätze | KONF.2 Konfiguration von Systemen, KONF.7 Schutz vor Schadcode | @workplaces, @host-firewalls, @hardening-servers |
| Konten und Rechte | BER.3 Zugangskonten, BER.4 Berechtigungsmanagement | @workplaces, @hardening-servers, @central-login |
| Datensicherung | NOT.4 Datensicherung | @office-backup, @server-backup |
| Protokolle und Erkennung | DET.3 Protokollierung, DET.6 Vorfallserkennung | @monitoring |
| Protokolle beschränken | DET.3.5 | @data-protection, @monitoring |
| Schwachstellen und Updates | DET.5 Management von Schwachstellen, KONF.8 Sicherheitsupdates | @vulnerabilities |
| Anwendungen | KONF.10 Konfiguration von Anwendungen, DEV Entwicklung | @owasp, @untrusted-input |
| Vorfälle | REA Sicherheitsvorfallsbehandlung | @emergency, @responding |

Neu ist auch die Form. Der Katalog ist kein Buch mehr, sondern eine Datei im Format OSCAL (Open Security Controls Assessment Language), die Programme lesen können. Mit `jq` ziehst du dir die Liste für ein Thema heraus, hier die Datensicherung:

```console {on="Debian 13, jq"}
$ curl -o catalog.json 'https://raw.githubusercontent.com/BSI-Bund/Stand-der-Technik-Bibliothek/main/control_layer/Grundschutz%2B%2B/Grundschutz%2B%2B-resolved_catalog.json'
$ jq -r '.. | objects
    | select(any(.props[]?; .name=="label" and (.value | startswith("NOT.4."))))
    | (.props[] | select(.name=="label").value) + "  " + .title' catalog.json
NOT.4.1  Dokumentation der Quellen
NOT.4.2  Sicherung des Systems
NOT.4.3  Sicherung der Anwendung
...
```

Den Wortlaut einer einzelnen Anforderung bekommst du so:

```console {on="Debian 13, jq"}
$ jq -r '.. | objects
    | select(any(.props[]?; .name=="label" and .value=="NOT.4.6.1"))
    | .parts[0].prose' catalog.json
Notfallplanung SOLLTE die Datensicherung getrennt von den Originaldaten platzieren.
```

Bei manchen Anforderungen steht mitten im Satz eine Einfügemarke in geschweiften Klammern, etwa für einen Zeitraum. Diesen Wert legst du selbst fest.

Wer lieber blättert, benutzt den Viewer unter <https://bsi-community.github.io/Stand-der-Technik-Viewer/>.

> **Zum Stand:** Der alte IT-Grundschutz mit seinem Kompendium (Edition 2023, 111 Bausteine wie `NET.3.2 Firewall`) wird nicht mehr fortgeschrieben, bleibt aber bis zum 30. November 2031 zertifizierbar. Anträge nach Grundschutz++ sollen ab dem 1. Januar 2027 möglich sein, das Jahr 2027 gilt als Phase für frühe Umsteiger [6]. Hilfen zur Umsetzung liegen erst für einen Teil der Anforderungen vor. Triffst du in Verträgen oder Ausschreibungen auf Bausteinnummern, ist die alte Fassung gemeint. Wer neu anfängt, beginnt mit Grundschutz++.

### Der Blick nach Amerika

Größere Organisationen arbeiten häufig mit dem Cybersecurity Framework des amerikanischen Instituts NIST (National Institute of Standards and Technology). Dessen Version 2.0 kennt sechs Funktionen: Steuern (Govern), Identifizieren (Identify), Schützen (Protect), Erkennen (Detect), Reagieren (Respond) und Wiederherstellen (Recover) [7]. Der Gedanke ist derselbe wie in Kapitel @risks. Unser Planen fasst die ersten beiden zusammen, unser Reagieren die letzten beiden.

## Die Datenschutz-Folgenabschätzung {#the-data-protection-impact-assessment}

Manche Vorhaben sind für die Betroffenen so riskant, dass vorher eine gründliche Prüfung nötig ist. Sie heißt **Datenschutz-Folgenabschätzung** (DSFA, data protection impact assessment, DPIA) und steht in Art. 35 DSGVO. Im Kern ist sie eine Risikoanalyse wie in Kapitel @risks, nur mit umgekehrter Blickrichtung: Es geht um den Schaden für die *Menschen*.

### Brauche ich eine?

![Entscheidungsweg: Gesetzlicher Regelfall, Muss-Liste der DSK, zwei oder mehr Kriterien, sonst Begründung festhalten](../images/dpia.de.svg)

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

Eine DSFA ist nicht für die Ablage. Ändert sich das System oder die Bedrohung, prüfst du sie erneut. Der Jahresplan aus Kapitel @responding ist ein guter Ort für den Termin.

### Ein Ausschnitt als Beispiel

Für die Sammelstelle aus Kapitel @data-protection, so wie Jonas sie *zuerst* gebaut hatte:

| Gewährleistungsziel | Was kann den Menschen passieren? | Risiko | Maßnahme | Danach |
|---|---|---|---|---|
| Nichtverkettung | Der Arbeitgeber wertet aus, wer sich wegbewirbt | hoch | Zweck festgelegt, Abfrage nur zu zweit und mit Anlass, Abfragen protokolliert | mittel |
| Datenminimierung | Webadressen verraten Krankheiten oder Schulden | hoch | Nur Name der Gegenstelle, Kategorien Gesundheit und Banken ausgenommen | mittel |
| Transparenz | Beschäftigte wissen nichts von der Aufzeichnung | hoch | Information vor dem Start, Vereinbarung mit allen | gering |
| Vertraulichkeit | Ein Angreifer erbeutet das Protokoll | mittel | 90 Tage Frist, Verschlüsselung, eigene Zone | gering |

Kein Eintrag in der zweiten Spalte handelt vom Büro. Fällt dir beim Ausfüllen nur „Imageschaden“ ein, bist du in die falsche Blickrichtung gerutscht.

> **Zum Stand:** Die EU verhandelt unter dem Namen *Digital Omnibus* über Änderungen der DSGVO. Die Kommission will unter anderem die nationalen DSFA-Listen durch eine europäische ersetzen [10]. Der Rat unterstützt das seit dem 21. Oktober 2026 im Grundsatz [11]. Im Parlament lag im Oktober 2026 erst ein Berichtsentwurf der Ausschüsse vor [12]. Es gilt also das bisherige Recht.

## Eine Risikoanalyse, zwei Fragen {#one-risk-analysis-two-questions}

Das Planungsbüro will die Personalakten digitalisieren und bei einem Cloud-Anbieter ablegen. Es gibt zwei Besprechungen. In der einen füllt Jonas die Risikoliste aus Kapitel @risks aus. In der anderen arbeitet die externe Datenschutzbeauftragte an der Folgenabschätzung. Beide Listen enthalten den Punkt „Verschlüsselung“, beide haben einen Termin und einen Zuständigen, und es sind nicht dieselben. Die Chefin fragt, ob sie das jetzt zweimal bezahlt.

Eine brauchbare Eselsbrücke lautet: Der Datenschutz fragt, *was wem passieren kann*, die IT-Sicherheit, *wie man es löst*. Beide treffen sich bei den Maßnahmen. Das erklärt, warum sich eine gemeinsame Analyse lohnt. Es ist aber zu einfach, um danach zu arbeiten:

- Auch die IT-Sicherheit fragt zuerst, was passieren kann. Sie meint nur jemand anderen: die Organisation.
- Auch der Datenschutz bringt eigene Lösungen mit. Weglassen, Trennen und Löschen stehen in keiner Firewall.
- Manche Risiken sieht nur eine Seite. Der erlaubte Gebrauch durch die eigene Organisation ist für die Beschäftigten ein Risiko und für die klassische IT-Sicherheit keines.

Das BSI unterscheidet deshalb in seinem früheren Baustein `CON.2 Datenschutz` vier Arten von Risiken [13]. Dieselben vier stehen im Standard-Datenschutzmodell [14]. In einfachen Worten:

| | Was ist das Problem? | Beispiel Personalakte |
|---|---|---|
| **A** | Das Vorhaben selbst greift zu tief ein | Jede Krankheit wird mit Diagnose erfasst |
| **B** | Die Schutzmaßnahmen des Datenschutzes fehlen oder wirken nicht | Niemand löscht nach dem Austritt |
| **C** | Die Maßnahmen der IT-Sicherheit fehlen oder wirken nicht | Das Notebook der Personalverwaltung ist unverschlüsselt |
| **D** | Die Sicherheitsmaßnahme verletzt selbst den Datenschutz | Ein Protokoll verrät, wer wann wessen Akte geöffnet hat, und jeder kann es lesen |

Nur bei C sind beide Fachgebiete von allein einer Meinung.

### So läuft die gemeinsame Analyse

![Ablauf der gemeinsamen Analyse: beschreiben, rechtliche Prüfung, Szenarien, zwei getrennte Bewertungen, eine Maßnahmenliste, zwei verschiedene Regeln für das Restrisiko](../images/joint-analysis.de.svg)

*Abbildung: Gemeinsam sind Beschreibung, Szenarien und Maßnahmen. Getrennt bleiben die Bewertung und die Entscheidung über den Rest.*

1. **Einmal beschreiben.** Netzplan, Datenarten, Beteiligte, Dienstleister. Der Eintrag im Verzeichnis und die Bestände aus Kapitel @risks sind dieselbe Welt. Der BSI-Standard 300-1 nennt das Verzeichnis sogar als Quelle, um Geschäftsprozesse zu finden [4].
2. **Zuerst die Rechtsfrage.** Gibt es einen Zweck, eine Rechtsgrundlage und bei Art. 9 und 10 eine Ausnahme? Ein Nein ist kein Risiko, das man mit Technik verringert. Es stoppt das Vorhaben, bis es geändert ist.
3. **Szenarien gemeinsam sammeln.** Benutze die Satzform aus Abschnitt @threat-vulnerability-risk und nimm den Fall hinzu, dass alles wie geplant läuft. Gehe dafür die sieben Gewährleistungsziele durch, nicht nur die ersten drei.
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

In Abschnitt @four-ways-to-treat-a-risk durfte die Leitung ein Restrisiko annehmen. Das gilt weiter, aber nur für ihre *eigenen* Risiken. Die Risiken der Beschäftigten trägt sie nicht selbst, also kann sie auch nicht einfach darauf verzichten, sie zu verringern.

| Was bleibt übrig? | Wer entscheidet, und wie? |
|---|---|
| Risiko für die Organisation | Die Leitung darf es annehmen: schriftlich, mit Grund und Termin für die nächste Prüfung |
| Nicht erfülltes MUSS in Grundschutz++ | Annehmen ist ausgeschlossen, sagt der Standard 300-1 [4] |
| Geringes oder mittleres Risiko für Menschen | Die Leitung begründet schriftlich, warum der Schutz angemessen ist, und fragt vorher die Datenschutzbeauftragte |
| Hohes Risiko für Menschen | Vorhaben ändern oder aufgeben. Will die Organisation daran festhalten, fragt sie vor dem Start die Aufsichtsbehörde (Art. 36 DSGVO) |
| Fehlende Rechtsgrundlage | Nichts zu entscheiden. Das ist ein Rechtsverstoß und kein Restrisiko |

Die Aufsichtsbehörde hat für ihre Antwort bis zu acht Wochen Zeit und kann um sechs verlängern [15]. Das gehört in den Projektplan.

Auch *übertragen* lässt sich das Risiko der Menschen nicht. Eine Versicherung ersetzt dem Büro einen Schaden. Der Kollegin, deren Diagnose im Netz steht, hilft sie nicht. Der bayerische Datenschutzbeauftragte lässt im Datenschutz deshalb nur zwei Wege gelten: verringern oder vermeiden [16]. Auch das Standard-Datenschutzmodell schließt das Übertragen aus. Annehmen darf die Leitung erst, was nach einem angemessenen Schutz noch übrig ist [14].

> **Merksatz:** Eigene Risiken kann die Organisation annehmen. Fremde muss sie vermeiden oder auf ein angemessenes Maß verringern.

### Gibt es Rahmenwerke dafür?

Ja, und fast alle bauen eine Brücke zwischen zwei Verfahren, statt sie zu verschmelzen:

| Rahmenwerk | Was es verbindet | Wofür es taugt |
|---|---|---|
| **Standard-Datenschutzmodell** mit IT-Grundschutz | Dieselben drei Schutzziele, vier weitere, dieselbe Art zu zerlegen und ein eigener Abschnitt zum Zusammenspiel [14]. Er meint den bisherigen IT-Grundschutz, Grundschutz++ kommt darin noch nicht vor. Der frühere Baustein `CON.2` baut die Brücke von der anderen Seite [13] | In Deutschland die erste Wahl, kostenlos |
| **Grundschutz++** | Nennt den Datenschutz als Schnittstelle, hat aber keinen eigenen Teil dafür. Das Risikoregister verlangt Vertraulichkeit, Integrität und Verfügbarkeit *mindestens*, du darfst also Ziele ergänzen [4, 5] | Als Gerüst für Register, Zuständige und Freigaben |
| **NIST Privacy Framework 1.1** (Dezember 2026) mit dem Cybersecurity Framework 2.0 | Zeichnet beide Risiken als zwei Kreise, die sich überschneiden. Aufbau und Teile des Inhalts sind abgestimmt [17] | Am klarsten in der Idee. Es kennt die DSGVO nicht und lässt das Annehmen eher zu |
| **ISO/IEC 27701:2025** mit 27001 | Ein Managementsystem für Datenschutz, das zu dem für Informationssicherheit passt [18] | Für Firmen, die ein Zertifikat brauchen |
| **ISO/IEC 27557** und **29134** | 27557 ordnet Datenschutzrisiken in das Risikomanagement der Organisation ein, 29134 leitet durch eine Folgenabschätzung [18] | Zum Nachschlagen, kostenpflichtig |
| **LINDDUN** neben STRIDE | Zwei Fragelisten für Bedrohungen am selben Datenflussbild, LINDDUN für Datenschutz, STRIDE für Sicherheit. Beide Namen reihen die Anfangsbuchstaben der englischen Bedrohungsarten aneinander [19] | Für Teams, die selbst Software entwickeln |

Die Fachleute sind sich nicht einig, wie weit man zusammenlegen soll. In einem Vortrag von 2025 warnt Martin Rost von der Datenschutzaufsicht in Schleswig-Holstein davor, Datenschutz als eine Art IT-Grundschutz mit Zugabe zu behandeln. Er empfiehlt getrennte Verfahren mit klaren Schnittstellen und nennt die Stellen, an denen es klemmt: bei Datensicherung, Protokollierung und Verschlüsselung [20]. Der Weg in diesem Abschnitt folgt dem. Zusammengelegt werden Beschreibung, Szenarien und Maßnahmen, nicht das Urteil.

Für ein kleines Projekt genügt eine Tabelle mit den Spalten von oben. Benutze die sieben Ziele des Standard-Datenschutzmodells zum Fragen und das Risikoregister zum Nachhalten. Wie aus den Zielen Maßnahmen werden, zeigt der nächste Abschnitt. Das ist unser Vorschlag und keine zertifizierte Methode. Ist eine Folgenabschätzung Pflicht, muss die Tabelle zusätzlich alle vier Bestandteile aus Abschnitt @the-data-protection-impact-assessment abdecken.

## Mit dem SDM von der Pflicht zur Maßnahme {#from-duty-to-measure-with-the-sdm}

In der Liste aus Abschnitt @one-risk-analysis-two-questions steht „M5 Berechtigungskonzept“. Jonas legt in der Ablage zwei Gruppen an und will den Punkt abhaken. Dann findet er im Postfach der Personalverwaltung achtzig Krankmeldungen, im Speicher des Scanners noch einmal zwölf und im gemeinsamen Kalender den Eintrag „Reha“. Er hatte nur an die Ablage gedacht, nicht an den Weg dorthin.

Dagegen hilft Methode. Die sieben Gewährleistungsziele aus Abschnitt @two-views-of-the-same-data sind nur das Vokabular des Standard-Datenschutzmodells. Der größere Teil des Dokuments beschreibt, wie man damit arbeitet: von der Vorschrift über das Ziel bis zu einer Maßnahme, die sich nachmessen lässt. Das SDM erfindet dabei keine neuen Pflichten. Es ordnet die der DSGVO [14].

![Ablauf mit dem SDM: vorbereiten, zerlegen, Schutzbedarf bestimmen, Sollwerte festlegen, Maßnahmen wählen, umsetzen und messen. Abweichungen führen zurück zur Planung](../images/sdm-steps.de.svg)

*Abbildung: Rechts steht, was jeder Schritt für die gemeinsame Tabelle aus Abschnitt @one-risk-analysis-two-questions liefert. Die sechs Schritte sind unsere Einteilung. Das SDM ordnet dieselben Arbeiten in den Kreislauf aus Planen, Umsetzen, Prüfen und Verbessern ein.*

### Schritt 1: Vorbereiten

Bevor das SDM beginnt, müssen drei Dinge klar sein: was tatsächlich geschieht, ob es erlaubt ist und welche weiteren rechtlichen Bedingungen gelten [14]. Das ist die Rechtsfrage aus Schritt 2 der gemeinsamen Analyse, und das SDM beantwortet sie *nicht*. Risiken vom Typ A, bei denen das Vorhaben selbst zu tief eingreift, gehören deshalb vor das SDM und nicht hinein.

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

Die kursiven Einträge fehlten in Abschnitt @one-risk-analysis-two-questions. Gefunden hat sie niemand durch Nachdenken über Angreifer, sondern durch Verfolgen der Daten.

Achte außerdem auf Systeme, die *eigene* Daten erzeugen. Die Ablage protokolliert, wer wann welche Akte geöffnet hat. Das sind neue personenbezogene Daten, diesmal über die Personalverwaltung.

### Schritt 3: Schutzbedarf der Menschen bestimmen

Das SDM bewertet das Risiko so, wie es *ohne* Maßnahmen wäre. Daraus folgt der Schutzbedarf:

| Risiko für die Menschen | Schutzbedarf | In unserer Tabelle |
|---|---|---|
| keines oder gering | normal | gering |
| normal | normal | mittel |
| hoch | hoch | hoch |

Dabei gelten zwei Regeln. Erstens gilt die festgesetzte Stufe für *alle* Daten, Systeme und Prozesse der Verarbeitung. In Abschnitt @one-risk-analysis-two-questions stehen mehrere Risiken für Menschen auf „hoch“, also hat auch der Scanner hohen Schutzbedarf. Zweitens senken Maßnahmen das Risiko und nicht den Schutzbedarf. Wer verschlüsselt, darf die Akte hinterher nicht zu „normal“ umetikettieren und die Verschlüsselung wieder einsparen.

An diese Stelle gehört auch die Schwellwertanalyse aus Abschnitt @the-data-protection-impact-assessment. Im Beispiel treffen mit Gesundheitsdaten und abhängigen Beschäftigten bereits zwei der neun Kriterien zu. Eine Folgenabschätzung ist dann meist nötig, und die folgenden Schritte liefern ihren Inhalt.

Kommen IT-Sicherheit und Datenschutz zu verschiedenen Stufen, gilt entweder die höhere, oder ihr klärt den Grund genauer. Maßgeblich bleiben die Anforderungen des Datenschutzes, und die Entscheidung wird aufgeschrieben [14].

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

Für jeden Sollwert suchst du nun Maßnahmen, und zwar getrennt für Daten, Systeme und Prozesse. Das Kapitel D1 des SDM listet zu jedem Ziel typische auf. Ausführlicher sind die **Bausteine**, zusammen der *Referenzmaßnahmen-Katalog* (catalogue of reference measures). Im Dezember 2026 gibt es neun [21]:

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

Die Bausteine sind kein Gesetz. Du darfst eine Maßnahme weglassen oder durch eine gleichwertige ersetzen. Wer das SDM anwendet, muss aber aufschreiben, wo und warum [14].

Bei *hohem* Schutzbedarf reicht die Grundausstattung nicht. Das SDM empfiehlt fünf Dinge:

1. alles umsetzen, was schon bei normalem Schutzbedarf fällig wäre
2. zusätzliche Maßnahmen aus dem Katalog nehmen
3. eigene Maßnahmen für den Einzelfall ergänzen, etwa eine Freigabe zu zweit
4. die Wirkung erhöhen, zum Beispiel das Protokoll auf einen getrennten Server schreiben, auf den die Administration der Ablage keinen Zugriff hat
5. die Maßnahmen selbst schützen: Auch das Protokoll braucht Zugriffsrechte, eine Frist und einen Test

Der fünfte Punkt ist Risikotyp D aus Abschnitt @one-risk-analysis-two-questions als Arbeitsauftrag.

### Schritt 6: Umsetzen, messen, entscheiden

Nach der Umsetzung vergleichst du Soll und Ist. Angenommen, der Versuch mit dem Konto der Projektleitung zeigt: Die Ablage ist dicht, aber der Kalender verrät noch immer „Reha“. Dann trennt das SDM zwei Fragen:

- **Was weicht ab?** Der Kalender zeigt mehr als „abwesend bis“. Das stellst du fest, technisch und ohne Wertung.
- **Was bedeutet das?** Ob es ein Verstoß ist und wie schwer er wiegt, ist eine rechtliche Frage. Dabei berät die Datenschutzbeauftragte, und die Leitung entscheidet.

Die Entscheidung führt zu einer geänderten Maßnahme, und der Kreis beginnt von vorn. Lässt sich kein angemessenes Schutzniveau erreichen, darf die Verarbeitung nicht starten.

### Zurück in die gemeinsame Tabelle

Das SDM ist keine dritte Liste neben Risikoanalyse und Folgenabschätzung. Es füllt die Spalten, die in Abschnitt @one-risk-analysis-two-questions schon da sind:

| Ergebnis aus dem SDM | Gehört in Abschnitt @one-risk-analysis-two-questions zu |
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

Die Spalte „Organisation“ füllt das SDM *nicht*. Es blickt nur auf die Betroffenen. Was ein Ausfall das Büro kostet, sagt dir weiterhin die Risikoanalyse aus Kapitel @risks.

### Wie viel davon brauchst du?

Phasen oder Vorgänge, Ebenen und Ziele zusammen nennt das Dokument den **SDM-Würfel** (SDM cube). Mit neun Vorgängen, drei Ebenen und sieben Zielen hat er 189 Felder. Kein Büro mit zwölf Leuten füllt die aus, und das verlangt auch niemand. Bei geringem oder normalem Risiko können die vier Phasen genügen, und nicht jedes Feld braucht eine eigene Maßnahme [14].

Benutze den Würfel als Suchhilfe: vier Phasen mal sieben Ziele ergeben 28 Fragen, etwa „Wie gewährleisten wir *Vertraulichkeit* beim *Sammeln*?“. Bei hohem Risiko wie hier gehst du an den kritischen Stellen tiefer.

> **Merksatz:** Ein Gewährleistungsziel wird erst nützlich, wenn du es verfehlen kannst. Schreibe einen Sollwert, den ein Test widerlegen könnte.

## Übung: Vier Vorgaben, eine Tabelle

Nimm ein Vorhaben aus deinem Netz, das Daten von Menschen berührt: einen neuen Cloud-Dienst, den Webproxy, das VPN, ein Kamerasystem. Hast du keines, nimm das Gast-WLAN des Planungsbüros aus der Übung in Kapitel @data-protection. Es speichert je Gerät die Hardwareadresse, den Zugangspunkt und die Zeit für sieben Tage.

**Teil A: Was trifft dich? (15 Minuten).** Prüfe mit § 28 BSIG, ob deine Organisation erfasst ist. Schreibe Ergebnis, Grund und Datum auf. Notiere auch, wer das Ergebnis bestätigen muss.

**Teil B: Ein Thema aus dem Katalog (20 Minuten).** Hole dir die Gruppe NOT.4 aus dem Katalog von Grundschutz++. Wähle fünf Anforderungen und trage für dein Netz ein: erfüllt, teilweise oder offen, dazu den Nachweis. Ein „erfüllt“ ohne Nachweis zählt als „offen“.

**Teil C: Schwellwertanalyse (15 Minuten).** Gehe für dein Vorhaben die drei Stufen durch und schreibe das Ergebnis mit Begründung auf.

**Teil D: Gemeinsame Analyse (20 Minuten).** Schreibe drei Szenarien in eine Tabelle wie in Abschnitt @one-risk-analysis-two-questions. Mindestens eines soll ohne Angreifer auskommen. Trage beide Einstufungen, eine Maßnahme und den Nachweis ein, und entscheide, was mit dem Rest geschieht.

**Teil E: Ein Sollwert (15 Minuten).** Nimm eine deiner Maßnahmen und arbeite sie wie in Abschnitt @from-duty-to-measure-with-the-sdm aus: ein Gewährleistungsziel, ein Sollwert, je ein Auftrag für Daten, Systeme und Prozesse, dazu der Test für den Istwert.

<details>
<summary>Musterlösung für das Planungsbüro und sein Gast-WLAN</summary>

**Teil A:** Zwölf Beschäftigte liegen weit unter 50, der Umsatz weit unter 10 Millionen Euro, und das Büro erbringt keinen der Dienste, die auch darunter erfasst sind. Ergebnis: nicht erfasst. In Zeile 9 des Fragebogens steht also „nein“, und das ist keine schlechte Antwort. Das Ergebnis bestätigt die Chefin, im Zweifel nach einem Anruf bei der Rechtsberatung.

**Teil B:**

| Anforderung | Stand | Nachweis |
|---|---|---|
| NOT.4.1 Dokumentation der Quellen | erfüllt | Liste der gesicherten Ordner vom 4. Dezember |
| NOT.4.4 Automatische Datensicherung | erfüllt | Statusmeldung von heute Nacht |
| NOT.4.6.1 Getrennte Aufbewahrung | erfüllt | USB-Platte bei der Chefin zu Hause, Wechselliste |
| NOT.4.14 Vorgehen zur Wiederherstellung | offen | Jonas weiß es auswendig, und genau das ist das Problem |
| NOT.4.15.1 Test der Wiederherstellung | teilweise | Eine Datei am 3. Dezember zurückgeholt, noch nie ein ganzes Projekt |

Diese Tabelle kann mit in den Fragebogen. Zwei ehrliche Lücken mit Termin wirken glaubwürdiger als 64 Kreuze bei „ja“.

**Teil C:** Ein gesetzlicher Regelfall liegt nicht vor, der Umfang ist klein. Nr. 12 der Muss-Liste erfasst das Verfolgen von Menschen über Funksignale. Das Büro tut das nicht, solange es die Daten nur zur Störungssuche nutzt und schnell löscht. Von den neun Kriterien trifft höchstens eines teilweise zu, die systematische Beobachtung. Ergebnis: keine DSFA, Begründung und Datum festgehalten.

**Teil D:**

| Was kann passieren? | Organisation | Menschen | Maßnahme | Nachweis |
|---|---|---|---|---|
| Ein Gast nutzt den Anschluss für Betrug, und niemand kann es zuordnen | mittel | gering | Zugangspunkt und Zeit 7 Tage speichern | Testgerät im Protokoll gefunden |
| Jemand liest aus dem Protokoll ab, wer wann im Haus war | gering | mittel | Zugriff nur für zwei Personen, Löschung nach 7 Tagen | Ältester Eintrag ist höchstens 7 Tage alt |
| Ein anderer Gast greift ein Gerät im selben Netz an | gering | mittel | Geräte voneinander trennen (Kapitel @wifi) | Zwei Testgeräte erreichen sich nicht |

Die ersten beiden Zeilen widersprechen sich: Die eine will speichern, die andere löschen. Sieben Tage sind der Kompromiss. Die Restrisiken für die Gäste stuft das Büro als gering ein und hält den Grund fest.

**Teil E:** Ziel ist die Datenminimierung, der Sollwert „Kein Eintrag ist älter als sieben Tage“.

| Komponente | Auftrag |
|---|---|
| Daten | Jeder Eintrag trägt einen Zeitstempel, sonst ist sein Alter nicht feststellbar |
| Systeme | Der WLAN-Controller löscht täglich, die Sicherung enthält das Protokoll nicht |
| Prozesse | Jonas prüft einmal im Quartal. Wer das Protokoll für eine Störung herauskopiert, löscht die Kopie danach |

Istwert: den ältesten Eintrag im Controller suchen *und* in den Ordnern für Störungen. Dort liegen erfahrungsgemäß die Überraschungen.

</details>

### So prüfst du deine Lösung

- Zu jeder Vorgabe steht ein Ergebnis mit Grund und Datum, auch wenn es „trifft uns nicht“ lautet.
- Kein „erfüllt“ ohne Nachweis, den eine andere Person nachvollziehen kann.
- In der Spalte „Menschen“ steht der Schaden für Menschen und nicht der Imageschaden der Organisation.
- Kein Mittelwert: Beide Einstufungen stehen nebeneinander, und die Maßnahme richtet sich nach der höheren.
- Dein Sollwert lässt sich widerlegen: Es gibt einen Test, der ihn als verfehlt erkennen würde.

## Zusammenfassung

- NIS-2 und Folgenabschätzung sind Pflichten, wenn ihre Bedingungen erfüllt sind. Grundschutz++ und Standard-Datenschutzmodell sind Methoden, mit denen du sie erfüllst.
- Fällt deine Organisation unter NIS-2, gehören zehn Bereiche von Maßnahmen dazu, und die Leitung steht dafür ein. Auch wer nicht darunterfällt, bekommt die Fragen von seinen Auftraggebern.
- Grundschutz++ besteht aus einer Methode und einem Katalog. Als Prüfliste für ein einzelnes Thema taugt er auch im kleinen Netz.
- Eine DSFA ist eine Risikoanalyse aus Sicht der Betroffenen. Ob du sie brauchst, klärt die Schwellwertanalyse, und auch ein Nein wird begründet.
- In einem Projekt reichen eine Beschreibung, eine Szenarienliste und eine Maßnahmenliste. Bewertet wird zweimal, und hohe Risiken für andere Menschen kann die Leitung nicht einfach annehmen.
- Das SDM führt von der Vorschrift zur Maßnahme: vorbereiten, zerlegen, Schutzbedarf bestimmen, Sollwerte festlegen, Bausteine wählen, Soll und Ist vergleichen. Die Ergebnisse stehen in derselben Tabelle wie die der IT-Sicherheit.

### Kontrollfragen

1. Ein Büro mit zwölf Leuten fällt nicht unter NIS-2. Warum bekommt es trotzdem Fragen dazu?
2. Im Katalog steht bei einer Anforderung SOLLTE. Darfst du sie weglassen?
3. Warum genügt es bei einer DSFA nicht, das Risiko „Imageschaden“ zu bewerten?
4. Alle Datenträger im Büro sind verschlüsselt. Welche Risiken aus der Tabelle in Abschnitt @one-risk-analysis-two-questions bleiben davon unberührt?
5. Für die Beschäftigten bleibt ein hohes Risiko. Die Chefin sagt: „Das nehme ich auf meine Kappe.“ Geht das?
6. Die Personalakten sind jetzt verschlüsselt. Sinkt damit ihr Schutzbedarf nach dem SDM auf „normal“?
7. Warum ist „Die Daten werden vertraulich behandelt“ kein Sollwert?

<details>
<summary>Antworten</summary>

1. Wer darunterfällt, muss auch auf die Sicherheit seiner Lieferkette achten und fragt deshalb bei seinen Dienstleistern nach.
2. Nur mit Begründung. Wer dauerhaft abweicht, bewertet das Risiko und schreibt auf, warum es tragbar ist. Freiwillig sind die Anforderungen mit KANN, ausnahmslos gelten die mit MUSS.
3. Das ist ein Schaden für die Organisation. Die DSFA fragt nach den Folgen für die Betroffenen, zum Beispiel Nachteile im Beruf, finanzielle Verluste oder Bloßstellung.
4. Alle bis auf das erste. Am deutlichsten sind die Zeilen 5 und 6: Die Projektleitung ist angemeldet und bekommt alles entschlüsselt, und zu lange gespeicherte Akten bleiben auch verschlüsselt zu lange gespeichert.
5. Nein. Es ist nicht ihr Risiko. Sie kann das Vorhaben ändern, es aufgeben oder vor dem Start die Aufsichtsbehörde fragen.
6. Nein. Die Verschlüsselung senkt das Risiko. Der Schutzbedarf ergibt sich aus dem Risiko *ohne* Maßnahmen und bleibt hoch.
7. Kein Test könnte ihn widerlegen. Prüfbar wäre: „Ein Konto der Projektleitung kann keine Krankmeldung öffnen.“

</details>

### Neue Begriffe

NIS-2, Grundschutz++, IT-Grundschutz, Datenschutz-Folgenabschätzung, Schwellwertanalyse, SDM-Würfel, Referenzmaßnahmen-Katalog, Sollwert. Kurze Erklärungen stehen im Glossar (Kapitel @glossary).

### Ausblick

Am Freitag geht der Fragebogen zurück, mit elf Mal „nein“ und einem Nachweis hinter jedem „ja“. Die Stadtwerke rufen an und wollen wissen, wer das ausgefüllt hat, denn sonst schickt niemand Nachweise. Jonas hat jetzt eine Liste mit elf Lücken. Für die meisten muss er etwas umbauen, und dafür braucht er einen Ort, an dem nichts kaputtgehen kann. Kapitel @lab baut ihn.

## Quellen {-}

1. BSI-Gesetz, § 28 Besonders wichtige Einrichtungen und wichtige Einrichtungen, <https://www.gesetze-im-internet.de/bsig_2025/__28.html>
2. BSI-Gesetz, § 30 Risikomanagementmaßnahmen, <https://www.gesetze-im-internet.de/bsig_2025/__30.html>
3. BSI-Gesetz, § 38 Pflichten der Geschäftsleitung, <https://www.gesetze-im-internet.de/bsig_2025/__38.html>
4. BSI-Standard 300-1: Methodik Grundschutz++, Version 1.0, 20. Oktober 2026, veröffentlicht am 26. Oktober 2026, besonders Abschnitt 4 und Anhang 3 (Kriterien 14, 15, 27 bis 30), <https://www.bsi.bund.de/dok/grundschutz-plus-plus>
5. BSI: Anwenderkatalog Grundschutz++, Stand 18. Dezember 2026, Stand-der-Technik-Bibliothek, <https://github.com/BSI-Bund/Stand-der-Technik-Bibliothek>, Lizenz CC BY-SA 4.0. Alle Zahlen sind aus dieser Datei ausgezählt. Zum Datenschutz als Schnittstelle siehe GC.9.1.
6. HiSolutions: Grundschutz++ kompakt, Der Anwenderkatalog nach BSI-Standard 300-1, Herbst 2026, <https://www.hisolutions.com/fileadmin/PDF/Knowhow-to-go/Know-how2go__Grundschutz___Anwenderkatalog_nach_BSI-Standard_300-1_Benjamin-Neweling.pdf>
7. NIST: Cybersecurity Framework 2.0, Resource & Overview Guide (SP 1299), Februar 2024, <https://nvlpubs.nist.gov/nistpubs/SpecialPublications/NIST.SP.1299.pdf>
8. Art. 35 DSGVO, amtlicher Text: <https://eur-lex.europa.eu/legal-content/DE/TXT/?uri=CELEX:32016R0679>
9. Datenschutzkonferenz: Liste von Verarbeitungsvorgängen nach Art. 35 Abs. 4 DS-GVO für den nichtöffentlichen Bereich, Version 1.1, 17. Oktober 2018, <https://datenschutz-hamburg.de/fileadmin/user_upload/HmbBfDI/Datenschutz/Informationen/DSFA_Muss-Liste_fuer_den_nicht-oeffentlicher_Bereich_-_Stand_17.10.2018.pdf>. Die neun Kriterien stammen aus dem dort genannten Arbeitspapier WP 248 rev. 01.
10. Europäische Kommission: Vorschlag COM(2025) 837, 19. November 2025, <https://eur-lex.europa.eu/legal-content/EN/TXT/HTML/?uri=CELEX:52025PC0837>
11. Rat der EU: Verhandlungsmandat, Dokument 14756/26, 22. Oktober 2026, <https://data.consilium.europa.eu/doc/document/ST-14756-2026-INIT/en/pdf>, und Pressemitteilung vom 21. Oktober 2026
12. Europäisches Parlament: Verfahren 2025/0360(COD), Stand 27. Oktober 2026, <https://oeil.europarl.europa.eu/oeil/en/procedure-file?reference=2025/0360(COD)>
13. BSI: IT-Grundschutz-Kompendium, Edition 2023, Baustein CON.2 Datenschutz, <https://www.bsi.bund.de/SharedDocs/Downloads/DE/BSI/Grundschutz/IT-GS-Kompendium_Einzel_PDFs_2023/03_CON_Konzepte_und_Vorgehensweisen/CON_2_Datenschutz_Edition_2023.pdf?__blob=publicationFile&v=3>
14. Datenschutzkonferenz: Das Standard-Datenschutzmodell, Version 3.1a (Version 3.1 beschlossen am 14. Mai 2024), Abschnitte A1, C1, D1 bis D4, E1 und E6, <https://www.datenschutz-mv.de/static/DS/Dateien/Datenschutzmodell/SDM-Methode-V31a.pdf>. Quellenvermerk: Konferenz der unabhängigen Datenschutzaufsichtsbehörden des Bundes und der Länder (Datenschutzkonferenz), Datenlizenz Deutschland – Namensnennung – Version 2.0 (<https://www.govdata.de/dl-de/by-2-0>). Inhalte zusammengefasst und auf ein eigenes Beispiel übertragen.
15. Art. 36 DSGVO, amtlicher Text wie Quelle 8
16. Bayerischer Landesbeauftragter für den Datenschutz: Risikoanalyse und Datenschutz-Folgenabschätzung, Version 1.0, 1. Mai 2022, Kapitel IV.5, <https://www.datenschutz-bayern.de/dsfa/OH_Risiko.pdf>. Zu Schäden und Risikostufen auch: Datenschutzkonferenz, Kurzpapier Nr. 18, 26. April 2018, <https://lfd.niedersachsen.de/download/130405>
17. NIST: Privacy Framework 1.1 (CSWP 40), 8. Dezember 2026, Abschnitt 1.2, <https://nvlpubs.nist.gov/nistpubs/CSWP/NIST.CSWP.40.pdf>
18. ISO/IEC 27701:2025, <https://www.iso.org/standard/27701>; ISO/IEC 27557:2022, <https://www.iso.org/standard/71675.html>; ISO/IEC 29134:2023, <https://www.iso.org/standard/86012.html>. Ausgewertet wurden nur die Beschreibungen der ISO, nicht die Normtexte.
19. MDN Web Docs: Threat modeling frameworks, <https://developer.mozilla.org/en-US/docs/Web/Security/Threat_modeling/Frameworks>
20. Martin Rost, Unabhängiges Landeszentrum für Datenschutz Schleswig-Holstein: Wie viel IT-Grundschutz steckt im SDM?, Vortrag vom 8. September 2025, <https://www.datenschutzzentrum.de/uploads/sommerakademie/2025/SAK2025_IB09_SDMITGS.pdf>
21. Datenschutzkonferenz: Bausteine zum Standard-Datenschutzmodell, abgerufen am 23. Dezember 2026, <https://www.datenschutz-mv.de/datenschutz/datenschutzmodell/>. Im Text verwendet: Baustein 60 „Löschen und Vernichten“, Version 1.0a vom 2. September 2020. Lizenz und Veränderungshinweis wie bei Quelle 14.

<!-- translated from f6e3abd7cfb89a46e9fd464afa7df9530adfcae1 -->
