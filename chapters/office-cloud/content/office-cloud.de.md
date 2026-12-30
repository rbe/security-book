# Das Büro in der Cloud

**Lernziel:** Nach diesem Kapitel weißt du, welche Aufgaben dir ein Cloud-Anbieter abnimmt und welche nicht. Du kannst die Verwaltungskonten und Freigaben deines Büros ordnen, hast eine Kopie der Daten außerhalb des Dienstes und kennst die Fragen, die vor der Unterschrift gestellt werden.

**Voraussetzungen:** Kapitel @data-protection, @workplaces und @office-backup. Für die Übung genügt dein eigenes Konto bei einem Onlinedienst. Wer ein Büro bei Microsoft oder Google verwaltet, kann mehr davon machen.

> **Zum Stand:** Die Angaben stammen aus den Anleitungen von Microsoft und Google, abgerufen am 24. und 25. Dezember 2026. Beide Firmen benennen ihre Menüs gern um. Deshalb nennt das Kapitel die Einstellung und ihren Zweck, den Weg dorthin findest du über die Suche der Verwaltungsseite. An echten Büros wurde nichts davon ausprobiert, auch nicht das Sicherungsprogramm eines NAS für Cloud-Dienste, die Anmeldung mit einem Notfallkonto, der Wechsel eines Anbieters und der Umzug eines Postfachs. Fristen, Preise und Voreinstellungen sind Angaben der Hersteller. Prüfe sie für deinen Tarif, bevor du dich auf sie verlässt. Der Text zu Verträgen und Datenschutz ersetzt keine Rechtsberatung.

## Der Link vom vorletzten Jahr {#the-link-from-two-years-ago}

Das Planungsbüro hat Postfächer, Kalender und die Ordner für Bauherren inzwischen in Microsoft 365. Große Pläne liegen weiter auf dem Büroserver, alles Übrige „ist jetzt in der Cloud“, und damit ist das Thema für die meisten erledigt.

Am Mittwoch ruft ein Steinmetz an, höflich und etwas verlegen. Er habe vor zwei Jahren einen Link bekommen, um sich einen Grundriss anzusehen. Heute habe er ihn wieder angeklickt. Der Grundriss sei noch da. Die Angebote seiner drei Mitbewerber übrigens auch.

Mira hatte damals statt der Datei den Ordner geteilt, mit einem Link für alle, die ihn haben. In den Ordner kam seither jedes neue Angebot. Seit der Sache mit der Schultüte (Kapitel @what-others-know) sieht sie bei ihren Fotos nach, wer einen Link hat. An den Link im Büro hat sie dabei nicht gedacht, und gemeldet hat ihn auch kein Alarm. Es war ja nichts kaputt.

## Wer macht was? {#who-does-what}

Wer einen Dienst in der Cloud mietet, gibt Arbeit ab. Defekte Platten, Updates des Mailservers und der Strom im Rechenzentrum sind ab jetzt Sache des Anbieters. Er macht das mit mehr Leuten als Jonas, und nachts auch. Der Rest bleibt im Büro:

![Beim eigenen Server ist das Büro für alles zuständig, beim Cloud-Dienst für Einstellungen, Konten und Daten](../images/shared-duties.de.svg)

*Abbildung: Die unteren vier Schichten gibst du ab. Die oberen drei bleiben immer bei dir, bei jedem Anbieter und in jedem Tarif.*

Diese Aufteilung heißt **geteilte Verantwortung** (shared responsibility). Missverstanden wird sie vor allem ganz oben. Der Anbieter schützt sich davor, *seine* Technik zu verlieren. Löscht Mira einen Ordner, führt er das zuverlässig aus. Das BSI rät, die Daten zweimal zu sichern: einmal beim Anbieter und einmal beim Kunden [1].

Noch etwas ändert sich. Den Büroserver erreicht nur, wer im Büro sitzt oder über das VPN kommt. Die Anmeldeseite in der Cloud steht im Internet, für jeden, rund um die Uhr. Die Firewall des Büros hat dort nichts zu sagen. An ihrer Stelle steht die Anmeldung, und mit der fangen wir an.

Ein Wort brauchst du für die Anleitungen: Der abgeschlossene Bereich deines Büros beim Anbieter heißt **Mandant** (tenant). Er hat eigene Konten, eigene Einstellungen und mindestens ein Konto, das alles darf.

## Die Konten der Verwaltung {#the-administrator-accounts}

Wer dieses Konto hat, liest jedes Postfach, setzt jedes Passwort zurück und löscht am Ende den Mandanten. Bei Microsoft heißt die Rolle *Global Administrator*, bei Google *Super Admin*. In vielen Büros hängt sie an dem Konto, mit dem jemand auch seine Post liest, denn so ist sie bei der Einrichtung entstanden.

Das Planungsbüro braucht drei Arten von Konten:

| Konto | Wozu | Zweiter Faktor | Wo es benutzt wird |
|---|---|---|---|
| **Alltagskonto** | Post, Kalender, Dateien. Keine Verwaltungsrechte, auch bei Jonas nicht | wie bei allen | überall |
| **Verwaltungskonto** (administrator account), je eines für Jonas und die Chefin | Einstellungen ändern, Konten anlegen | Sicherheitsschlüssel, jeder hat einen eigenen und einen als Ersatz | in einem eigenen Browserprofil, danach abmelden |
| **Notfallkonto** (emergency access account) | nur wenn die Verwaltungskonten nicht mehr funktionieren | Sicherheitsschlüssel im Tresor | hoffentlich nie, außer zur Probe |

Beide Anbieter raten zur Trennung von Alltag und Verwaltung und zu möglichst wenigen Verwaltern [2] [3]. Einer allein ist trotzdem zu wenig: Liegt Jonas im Krankenhaus, muss die Chefin handeln können, und zwar mit *ihrem* Konto. Ein gemeinsames `admin` hinterlässt im Protokoll nur, dass jemand etwas getan hat. Bei Microsoft kostet das zusätzliche Verwaltungskonto keine Lizenz, solange es kein Postfach bekommt [2].

Das Notfallkonto ist für die Tage gedacht, an denen eine Einstellung alle aussperrt oder beide Telefone im selben See liegen. Microsoft empfiehlt gleich zwei davon, mit Adressen, die auf `onmicrosoft.com` enden [4]. Dann funktionieren sie auch, wenn mit der eigenen Domain etwas nicht stimmt. Die Schlüssel liegen an zwei Orten, und jede Anmeldung löst eine Nachricht an Jonas und die Chefin aus. Alle drei Monate meldet sich jemand damit an und prüft, ob es noch geht.

> **Vorsicht:** In älteren Anleitungen steht, das Notfallkonto solle *keinen* zweiten Faktor haben, damit es immer funktioniert. Das gilt nicht mehr. Microsoft verlangt ihn auf den Verwaltungsseiten von allen Konten, und ein Passwort allein wäre dort auch das schwächste Schloss am wichtigsten Raum [4].

Bei Google übernimmt ein zweiter Super Admin diese Aufgabe, dessen Ersatzcodes (backup codes) ausgedruckt im Tresor liegen. Hat jemand anderes aus dem Büro den zweiten Faktor verloren, kann ein Verwalter neue Codes ausstellen [3] [5].

## Die Anmeldung aller anderen {#the-login-of-everybody-else}

### Der zweite Faktor für jeden

Ein Büro mit zwölf Leuten braucht hier kein eigenes Regelwerk. Microsoft bietet mit den **Sicherheitsstandards** (security defaults) einen einzigen Schalter an, der in allen Tarifen enthalten ist [6]. Eingeschaltet bewirkt er:

- Alle müssen einen zweiten Faktor einrichten. Verwalter werden bei jeder Anmeldung danach gefragt, die anderen, wenn Microsoft es für nötig hält.
- Alte Anmeldeverfahren, die keinen zweiten Faktor kennen, sind gesperrt.
- Die Anmeldung mit einem Gerätecode ist gesperrt. Was das ist, steht gleich.

Bei Mandanten, die seit Oktober 2019 entstanden sind, war der Schalter von Anfang an eingeschaltet. Bei älteren nicht unbedingt. Und wer irgendwann eigene Regeln (Conditional Access) einrichten wollte, musste ihn dafür ausschalten. Sieh nach, ob die eigenen Regeln dann auch wirklich entstanden sind.

Bei Google heißt der zweite Faktor *2-Step Verification*. In der Verwaltung kannst du ihn erlauben oder vorschreiben. Gemeint ist: vorschreiben. Erlaubt heißt, dass ihn die drei benutzen, die ihn ohnehin benutzt hätten.

### Die App, die nur kurz etwas lesen möchte

„Diese App möchte: Ihre E-Mails lesen. Ihre Kontakte lesen. Zugriff behalten, auch wenn Sie nicht angemeldet sind.“ Darunter ein Knopf, und Mira drückt ihn, weil sie Termine mit einem Bauherrn abstimmen will.

Damit hat sie eine **App-Berechtigung** (app consent, technisch OAuth) erteilt. Die App bekommt einen eigenen Schlüssel zu ihrem Postfach. Sie braucht dafür weder Miras Passwort noch ihren zweiten Faktor, und eine Änderung des Passworts nimmt ihr den Schlüssel nicht zuverlässig weg. Bei einem Kalenderprogramm ist das gewollt. Angreifer bauen Apps mit freundlichem Namen und denselben Fragen.

Ob Mitarbeiter so etwas allein entscheiden, legst du fest. Laut Microsofts Anleitung dürfen das zunächst alle, solange die App nichts verlangt, was ein Verwalter erlauben muss [7]. Seit 2025 nimmt Microsoft davon immer mehr aus, aber nur bei Mandanten, die diese Einstellung dem Hersteller überlassen haben. Verlass dich nicht darauf, was gerade voreingestellt ist, und stell es selbst ein: Neue Apps genehmigt ein Verwalter. Das kostet Jonas im Jahr vielleicht zehn kurze Anfragen. Bei Google findest du dasselbe unter dem Zugriff von Drittanbieter-Apps [8]. Auch KI-Assistenten kommen auf diesem Weg: Sie bitten auf einmal um Postfach, Kalender und Dateien, und manche handeln auch selbst (Kapitel @ai-agents).

### Der Code, den jemand anderes bestellt hat

Fernseher und Konferenzgeräte haben keine Tastatur. Sie zeigen einen **Gerätecode** (device code), und man gibt ihn am Telefon auf einer Seite des Anbieters ein. Danach ist das Gerät angemeldet.

Betrüger drehen das um. Sie beginnen selbst eine Anmeldung und schicken *dir* den Code, verpackt als Einladung zur Besprechung oder als ablaufendes Passwort. Die Seite, auf der du ihn eingibst, ist die echte von Microsoft. Der zweite Faktor wird echt abgefragt. Angemeldet ist am Ende das Gerät des Betrügers. Microsoft zählte bei einem einzigen solchen Baukasten im Jahr 2026 über 12.000 betroffene Postfächer in mehr als 10.000 Organisationen [9].

Prüfen, ob die Adresse stimmt, hilft hier nicht, denn sie stimmt. Zwei Dinge helfen:

- **Einstellung:** Gerätecodes sperren. Die Sicherheitsstandards tun das, ausdrücklich zugesagt für Mandanten, die seit Juli 2026 entstanden sind [6]. Bei einem älteren probierst du es aus. Braucht ein Konferenzgerät sie wirklich, gilt die Ausnahme nur für dessen Konto.
- **Regel:** Einen Code gibst du nur ein, wenn das Gerät vor dir steht, das ihn anzeigt. Kommt er per Mail, Chat oder Telefon, ist er nicht für dich.

> **Merksatz:** Ein Code auf einem Gerät vor dir ist eine Anmeldung. Ein Code in einer Nachricht ist die Anmeldung von jemand anderem.

## Teilen, ohne es zu vergessen {#sharing-without-forgetting-it}

Teilen ist der Grund, warum das Büro überhaupt in der Cloud ist. Es abzuschalten hält ungefähr bis zum ersten Plan, der dann über Miras privates Konto verschickt wird. Besser ist, die gefährlichste Form einzuschränken und allen Freigaben ein Ende zu geben.

| Freigabe | Wer hineinkommt | Wofür |
|---|---|---|
| **Link für alle** (anyone with the link) | Jeder, der den Link hat, auch weitergeleitet, ohne Anmeldung | Was auch auf der Website stehen dürfte |
| **Bestimmte Personen** (specific people) | Nur die eingetragenen Adressen, sie weisen sich aus | Bauherren, Handwerker, Steuerbüro |
| **Gast** (guest account) im Mandanten | Eine fremde Person mit eigenem Eintrag im Büro | Ein Fachplaner, der ein Jahr lang mitarbeitet |
| **Alle im Büro** | Jedes eigene Konto | Vorlagen, Urlaubsplan. Nie Personalakten |

Im ganzen Haus stellst du ein, was höchstens möglich ist. In Microsoft 365 ist das Teilen nach außen zunächst eingeschaltet, und zwar in vier Stufen von „jeder mit dem Link“ bis „nur die eigene Organisation“. Ein einzelner Bereich darf strenger sein als die Vorgabe, lockerer nie [10]. Das Planungsbüro wählt:

1. Vorgeschlagen werden beim Teilen immer *bestimmte Personen*.
2. Links für alle laufen nach 30 Tagen ab und erlauben nur das Ansehen.
3. Für Personal und Buchhaltung ist das Teilen nach außen ganz abgeschaltet.
4. Der Zugang von Gästen endet, wenn ihn niemand verlängert.

Google rät kleinen Firmen etwas Ähnliches: Neue Dateien sind zunächst nur für die Person zugänglich, die sie anlegt, beim Teilen nach außen erscheint eine Warnung, und vom Kalender sehen Fremde höchstens „belegt“ [11].

Bleibt der Bestand. Was vor der neuen Einstellung geteilt wurde, solltest du dir ansehen, denn die Regel fragt nur beim nächsten Mal. Für einen Bereich in SharePoint und für jedes OneDrive gibt es einen Bericht über Freigaben als Tabelle [12]. In der Spalte *Link Type* suchst du nach `Anonymous`, in der Spalte *User or Group Type* nach `Guest`. Bei jeder Zeile gibt es nur zwei Fragen: Wozu? Bis wann? Wo niemand antwortet, wird geschlossen. Meldet sich danach jemand, war es wichtig, und die Freigabe bekommt ein Datum.

> **Praxistipp:** Teile die Datei. Wenn es ein Ordner sein muss, lege für jeden Empfänger einen eigenen an, und nenne ihn auch so: `Freigabe Steinmetz Kranz`. In einen Ordner mit diesem Namen legt niemand aus Versehen die Angebote der Mitbewerber.

## Wenn jemand geht {#when-somebody-leaves}

Paul hört Ende Januar auf. Sein Konto sofort zu löschen wäre gründlich und falsch. Mit dem Konto verschwindet nach einigen Wochen auch alles, was nur ihm gehörte. Die Reihenfolge:

1. **Vorher:** Paul legt seine Projektdateien in den gemeinsamen Bereich. Was dort liegt, gehört dem Büro und hängt an keinem einzelnen Konto.
2. **Am letzten Tag:** Anmeldung sperren und alle Sitzungen beenden. Das Konto bleibt bestehen.
3. **Am selben Tag:** Weiterleitungen, App-Berechtigungen und die Geräte mit zweitem Faktor durchsehen. Verwaltungsrechte entziehen. Eine automatische Antwort nennt die Nachfolge.
4. **In den Wochen danach:** Dateien an eine benannte Person übertragen. Das Postfach enthält womöglich auch Privates. Legt deshalb schriftlich fest, ob private Post dort erlaubt ist und wer das Postfach später öffnen darf, bevor der erste Fall eintritt.
5. **Zum Termin:** Konto löschen, und zwar erst, wenn die Kopie aus dem nächsten Abschnitt nachweislich alles enthält, was aufbewahrt werden muss.

Von da an läuft eine Uhr. Bei Microsoft bleibt das OneDrive eines gelöschten Kontos voreingestellt 30 Tage bestehen und wandert dann für 93 Tage in einen Papierkorb, den nur Verwalter sehen [13]. Bei Google lässt sich ein gelöschtes Konto 20 Tage lang wiederherstellen. Danach ist es fort [14].

## Der Papierkorb ist keine Sicherung {#the-recycle-bin-is-not-a-backup}

Gegen einen Klick zu viel sind Cloud-Dienste gut gerüstet. Es gibt Papierkörbe und ältere Fassungen jeder Datei, und meist holt Mira sich das Verlorene selbst zurück. Alle diese Netze haben aber ein Ablaufdatum:

| Was verloren ging | Microsoft 365 | Google Workspace |
|---|---|---|
| Datei gelöscht | 93 Tage in den Papierkörben zusammen. Danach kann Microsoft 14 Tage lang nur noch den *ganzen* Bereich zurückholen [15] | 30 Tage im Papierkorb, danach 25 Tage durch einen Verwalter [16] |
| Mail gelöscht | im Ordner „Gelöschte Elemente“, nach dem Leeren noch 14 Tage, einstellbar bis 30 [17] | 30 Tage im Papierkorb, danach 25 Tage durch einen Verwalter [16] |
| Viele Dateien verändert | OneDrive lässt sich auf einen Zeitpunkt der letzten 30 Tage zurücksetzen [18] | ältere Fassungen der einzelnen Datei |
| Konto gelöscht | siehe oben, 30 Tage und 93 Tage [13] | 20 Tage [14] |

Ein Ordner, der im März verschwindet und im November vermisst wird, steht in keiner Spalte mehr. Es geht auch schneller: Jemand mit Verwaltungsrechten leert die Papierkörbe, oder der Anbieter sperrt den ganzen Mandanten, weil eine Abbuchung platzte. Dann hilft auch die längste Frist nicht.

### Eine eigene Kopie

Es gibt drei Wege. Sie unterscheiden sich darin, wer die Kopie erreicht:

| Weg | Dafür | Dagegen |
|---|---|---|
| **Sicherungsdienst des Anbieters**, etwa Microsoft 365 Backup | Schnell eingerichtet, schnell beim Zurückholen, reicht auf Wunsch Jahre zurück. Kostet nach Menge, 0,15 US-Dollar je Gigabyte und Monat [19] | Liegt beim selben Anbieter, im selben Mandanten. Fällt der weg, fällt die Kopie mit weg |
| **Das NAS holt ab** | Liegt im Büro und auf der USB-Platte in einem anderen Haus. Bei Synology ist das Programm für Microsoft 365 ohne Lizenzkosten dabei und umfasst Postfächer, OneDrive, SharePoint und die dort liegenden Dateien aus Teams [20] | Das NAS bekommt weitreichende Rechte im Mandanten und muss entsprechend gut geschützt sein. Platz und Leitung müssen reichen |
| **Export von Hand** | Kostet nichts, hilft beim Umzug | Wird vergessen. Bei Google darf ihn nur ein Super Admin anstoßen, er dauert meist 72 Stunden, höchstens 14 Tage, und das Ergebnis verschwindet nach 60 Tagen [21] |

Das Planungsbüro hat das NAS schon, also nimmt es den zweiten Weg. Damit gilt für die Cloud dieselbe Kette wie für den Büroserver: Das NAS holt jede Nacht, die Platte wechselt jeden Freitag das Haus, und jemand liest die Meldung. Auch die 90 Tage Aufbewahrung gelten, sonst passt die Löschfrist nicht mehr (Abschnitt @what-you-have-to-deliver). Weiter zurück als der Papierkorb für Dateien reicht das NAS damit nicht. Sein Vorteil ist, dass es außerhalb des Mandanten steht. Was das Büro jahrelang braucht, etwa abgeschlossene Projekte, gehört in einen Ordner, in dem niemand mehr schreiben darf (Abschnitt @shared-drives-one-project-not-all).

> **Merksatz:** Ein Abgleich ist keine Sicherung. Der Ordner `OneDrive` auf Miras Rechner löscht gehorsam mit.

Dann kommt der Teil, auf den es ankommt. **Erwartung vorher aufschreiben, Probe, Gegenprobe:** Mira legt am Montag eine Testdatei und eine Testmail an. Am Dienstag löscht sie beide und leert auch den Papierkorb. Erwartet wird, dass beides in der Cloud nicht mehr zu finden ist. Das ist die Gegenprobe, ohne die ein Erfolg nichts beweist. Dann holt Jonas beides aus der Kopie zurück, und zwar an einen neuen Ort. Öffnen lassen muss es sich auch, und die Zeit wird notiert.

## Wenn ein Postfach übernommen wurde {#when-a-mailbox-has-been-taken-over}

Woran merkt man es? Selten an einer Warnung. Meist ruft ein Kunde an und fragt nach der neuen Bankverbindung. Weitere Zeichen: Mails sind verschwunden oder gelesen, im Ordner mit gesendeten Nachrichten liegt Unbekanntes, das Konto darf plötzlich nichts mehr versenden, oder es gibt eine Regel, die Antworten mit dem Wort „Rechnung“ in den Ordner für RSS-Feeds verschiebt. Den öffnet niemand, und das weiß auch der Einbrecher.

Das Passwort zu ändern genügt nicht. Wer drin ist, hat eine laufende Sitzung und hat sich meistens schon eine zweite Tür gebaut. Die Reihenfolge, wie Microsoft und Google sie beschreiben [22] [23]:

1. **Konto sperren.** Damit steht alles still, auch für Mira. Bei Google beendet das Sperren zugleich die Sitzungen und die Zugänge von Apps.
2. **Sitzungen beenden** und das Passwort ändern, an einem anderen, sauberen Rechner. Nach Microsofts Angaben kann ein bereits ausgestellter Zugang noch bis zu einer Stunde gelten [9]. Deshalb kommt das Sperren zuerst.
3. **Zweite Faktoren ansehen.** Steht dort ein Telefon, das Mira nicht kennt, kommt es weg.
4. **App-Berechtigungen ansehen** und Unbekanntes widerrufen.
5. **Weiterleitungen und Regeln ansehen**, auch die versteckten. Bei Microsoft zeigt sie nur die Verwaltung per PowerShell. Die Befehle stehen in der Anleitung [22].
6. **Verwaltungsrechte prüfen.** Hatte das Konto welche, geht es um den ganzen Mandanten: Gibt es neue Konten, neue Verwalter, neue Freigaben?
7. **Erst dann wieder öffnen.** Danach alle warnen, die in dieser Zeit Post von Mira bekommen haben, am besten per Telefon.

Bevor du aufräumst, mach Bildschirmfotos von Regeln, Weiterleitungen und der Liste der Anmeldungen. Du brauchst sie für die Frage, ob Daten abgeflossen sind, und davon hängt die Meldung an die Aufsicht ab. Die Fristen stehen in Kapitel @emergency.

Eine der Türen kannst du heute schon verschließen: das automatische Weiterleiten nach außen. Neue Mandanten bei Microsoft lassen es seit 2021 von selbst nicht mehr zu, bei älteren kann es noch offen sein [24]. Stell es ausdrücklich ab und lass Ausnahmen nur einzeln zu.

## Einkaufen und wieder ausziehen {#buying-in-and-moving-out-again}

Ein neuer Dienst ist in fünf Minuten gebucht. Diese Fragen brauchen eine Stunde, und nach der Unterschrift hört dir niemand mehr so aufmerksam zu:

| Frage | Eine gute Antwort | Vorsicht bei |
|---|---|---|
| Wem gehört der Vertrag? | dem Büro, mit einer Adresse, die mehrere lesen | dem privaten Konto von jemandem |
| Gibt es einen zweiten Faktor für alle? | ja, im gewählten Tarif, und er lässt sich vorschreiben | „im Enterprise-Paket“ |
| Wer arbeitet beim Anbieter mit unseren Daten? | Vertrag zur Auftragsverarbeitung mit Liste der Unterauftragnehmer | „Wir sind DSGVO-konform“ ohne Vertrag |
| Wo liegen die Daten? | ein benannter Ort | „in der Cloud“ |
| Wer hat das geprüft? | ein Bericht, den ihr lesen dürft, etwa nach C5 | ein Siegel als Bild |
| Wie bekommen wir alles heraus? | in einem üblichen Format, selbst auslösbar, schon ausprobiert | „auf Anfrage“ |
| Was passiert nach der Kündigung? | eine Frist zum Abholen, danach Löschung mit Bestätigung | keine Angabe |

> **Ihr verkauft auch online?** Drei Schritte halten den Schaden bei einem Einbruch klein: zum Bezahlen auf die Seite des Zahlungsdienstes weiterleiten, Gastbestellungen anbieten und Anschriften nach dem Versand löschen, während die Rechnung getrennt aufgehoben wird. Frage vor dem Kauf eines Shop-Programms, ob es das kann. Die Gründe stehen in Kapitel @online-shop.

**Beim Ausziehen** hilft seit dem 12. September 2025 ein Gesetz. Nach dem **Data Act** der EU muss der Vertrag mit einem Cloud-Anbieter den Wechsel regeln [25]: höchstens zwei Monate Kündigungsfrist, danach in der Regel höchstens 30 Tage für den Umzug und mindestens weitere 30 Tage, in denen du deine Daten noch abrufen kannst. Ab dem 12. Januar 2027 darf der Wechsel selbst nichts mehr kosten. Für einzelne Dienste gibt es Ausnahmen. Verlass dich also nicht auf das Gesetz allein und probiere den Export, solange du zufrieden bist.

**Beim Datenschutz** kommt die Frage nach den USA verlässlich. Zwei Punkte dazu, Stand Dezember 2026:

- Für zertifizierte Anbieter gibt es einen Beschluss der EU-Kommission, der die Übermittlung in die USA erlaubt. Das Gericht der Europäischen Union hat eine Klage dagegen im September 2025 abgewiesen [26]. Der Kläger hat Rechtsmittel eingelegt [27]. Zwei Vorgänger dieses Beschlusses hat der Gerichtshof in früheren Jahren gekippt. Im Juni 2026 hat außerdem der Oberste Gerichtshof der USA entschieden, dass der Präsident die Mitglieder der Aufsicht FTC entlassen darf, auf deren Unabhängigkeit sich der Beschluss stützt. Er gilt trotzdem weiter [30]. Schreib deshalb auf, was ihr tut, falls er kippt.
- Der Hessische Datenschutzbeauftragte kam im November 2025 zu dem Ergebnis, dass sich Microsoft 365 datenschutzgerecht betreiben lässt, *wenn* auch der Kunde seine Pflichten erfüllt [28]. Dazu gehören das Verzeichnis der Verarbeitungen, die Verträge und eingestellte Löschfristen. Andere Aufsichtsbehörden sind daran nicht gebunden.

Beides ersetzt keine Beratung. Es zeigt aber, wo die Arbeit liegt, wenn der Anbieter seine getan hat.

### „Gehört das jetzt uns oder denen?“

Das fragt die Chefin, als Jonas ihr sagt, dass die Server in Frankfurt stehen. Es ist die richtige Frage, denn der Standort allein beantwortet sie nicht. Nach dem **CLOUD Act** müssen Anbieter unter US-Recht Daten herausgeben, über die sie verfügen, egal in welchem Land die Festplatte steht [31]. Ein Gutachten für das Bundesinnenministerium kommt zu dem Schluss, dass das auch deutsche Töchter von US-Firmen treffen kann [32]. Es zählt also, wem der Anbieter gehört.

Ein Verzeichnis von Anbietern mit Sitz in Europa ist [European Alternatives](https://european-alternatives.eu). Es prüft die Herkunft, auch die der Mutterfirma. Die Sicherheit prüft es *nicht*, und „europäisch“ schließt dort die Schweiz, Norwegen und das Vereinigte Königreich ein. Ein Teil der Links ist bezahlte Werbung und so gekennzeichnet [33].

Herkunft und Sicherheit sind zwei Fragen, und wer nur eine stellt, verschlechtert sich leicht. Ein Büro, das einen Dienst mit zweitem Faktor gegen einen selbst betriebenen Server ohne Updates tauscht, hat Unabhängigkeit gewonnen und den Schutz verloren. Vor einem Wechsel beantwortest du deshalb fünf Fragen:

1. Was liegt dort, und welchen Schutzbedarf hat es (Kapitel @risks)?
2. Wem gehört der neue Anbieter, samt Mutterfirma, und bei wem mietet *er* seine Server?
3. Wer hat den Schlüssel? Hat ihn nur das Büro, kann der Anbieter wenig herausgeben und auch nicht helfen, wenn ihr ihn verliert.
4. Bietet er mindestens, was der alte hat: zweiter Faktor, Protokolle, Wiederherstellung, Vertrag?
5. Wie kommen die Daten wieder heraus, und in welchem Format?

Fang mit dem an, was sich leicht zurückdrehen lässt:

| Aufwand | Dienst | Hinweis |
|---|---|---|
| Minuten | Suchmaschine, Browser, Namensserver | nichts zu übertragen |
| ein Abend | Passwortmanager, Onlinespeicher | altes Konto erst löschen, wenn du beim neuen etwas zurückgeholt hast |
| Wochen | E-Mail | siehe nächster Abschnitt |
| ein Projekt | Bürosoftware, zentrale Anmeldung | Probe mit zwei Leuten, beide Systeme eine Zeit lang nebeneinander |

### Mit dem Postfach umziehen

Am Postfach hängen alle anderen Konten, denn dorthin gehen die Links zum Zurücksetzen (Kapitel @one-password). Ein Umzug braucht deshalb einen Plan und keinen Freitagnachmittag.

**Den Anbieter aussuchen.** Zu den sieben Fragen oben kommen bei E-Mail vier dazu:

- Nimmt er eure eigene Domain? Nicht jeder tut das.
- Erfüllt er die Anforderungen des BSI an den Transport? Der E-Mail-Checker aus Abschnitt @email-technology-and-one-rule-for-people zeigt es für die Domains bekannter Anbieter.
- Funktionieren eure Mailprogramme, oder nur seine eigene App? Dienste, die von Ende zu Ende verschlüsseln, verzichten oft auf das übliche Verfahren IMAP. Dann fallen auch gewohnte Werkzeuge für die Datensicherung weg.
- Wie lange bewahrt er auf? Geschäftsbriefe habt *ihr* aufzuheben, auch nach der Kündigung.

**Die Reihenfolge**, wenn das Büro eine eigene Domain hat:

1. Postfächer beim neuen Anbieter anlegen, mit zweitem Faktor. SPF und DKIM für ihn zusätzlich eintragen.
2. Alte Post hinüberkopieren und zählen: gleich viele Mails in drei Ordnern deiner Wahl?
3. Den Eintrag `MX` umstellen, an einem ruhigen Morgen. Eine Mail von außen und eine nach außen schicken und bei beiden nachsehen, welcher Server sie befördert hat.
4. Das alte Postfach einige Wochen täglich ansehen. Manche Absender merken sich den alten Weg eine Weile.
5. Den alten Anbieter aus SPF und DKIM streichen, Daten sichern, kündigen.

Wer bisher eine Adresse *beim Anbieter* benutzt, etwa `planning-office@gmx.de`, muss jedem Kunden Bescheid sagen. Behalte das alte Postfach dann mindestens ein Jahr und melde dich regelmäßig dort an. GMX und WEB.DE dürfen eine Adresse nach zwölf Monaten ohne Anmeldung an jemand anderen vergeben [34]. Der bekommt dann eure Rechnungen und die Links zum Zurücksetzen. Mit einer eigenen Domain passiert das nicht, solange ihr sie bezahlt.

### Den Prüfbericht lesen: BSI C5

Das Rechenzentrum eines Anbieters kannst du nicht selbst prüfen. Dafür gibt es den **C5** (Cloud Computing Compliance Criteria Catalogue) des BSI. Er legt Mindestanforderungen an Cloud-Dienste fest. Ein Wirtschaftsprüfer untersucht, ob der Anbieter sie erfüllt, und stellt ein *Testat* aus, kein Zertifikat. Zwei Arten solltest du unterscheiden [29]:

- **Typ 1:** Die Schutzmaßnahmen sind zu einem *Stichtag* angemessen geplant.
- **Typ 2:** Sie haben über einen *Zeitraum* nachweislich gewirkt. Das ist deutlich mehr wert.

Mit einem Logo auf der Website ist es nicht getan. Lass dir den Bericht geben und lies vier Stellen:

1. Gilt er für genau den Dienst und die Region, die du nutzt?
2. Ist es Typ 2, und welcher Zeitraum wurde geprüft?
3. Welche Abweichungen hat der Prüfer festgestellt?
4. Was muss *der Kunde* selbst tun? Der Bericht nennt das „korrespondierende Kontrollen der Cloud-Kunden“, auf Englisch *Complementary User Entity Controls* (CUEC).

Zum vierten Punkt führt der Katalog selbst bei ausgewählten Kriterien auf, was Kunden typischerweise beitragen müssen, betont aber, dass diese Liste nicht abschließend ist [29]. Maßgeblich ist der Bericht zu deinem Dienst.

Die aktuelle Fassung C5:2026 erschien im Frühjahr 2026. Bis Mitte 2027 wirst du noch Berichte nach C5:2020 sehen, denn verbindlich wird die neue Fassung erst für Stichtage und Prüfzeiträume, die ab dem 1. Juni 2027 liegen oder beginnen [29]. Wenn du statt fertiger Dienste eigene Server mietest, lies in Teil @part-3 Kapitel @rented-servers.

## Übung: Aufräumen am eigenen Konto

**Teil A: Wer darf mitlesen? (15 Minuten)** Nimm dein eigenes Konto bei Google, Microsoft, Apple oder einem anderen Anbieter. Schreib vorher auf, wie viele fremde Apps deiner Meinung nach darauf zugreifen dürfen und auf wie vielen Geräten du angemeldet bist. Öffne dann die Sicherheitsseite des Kontos und zähle nach. Entferne, was du nicht mehr benutzt.

**Teil B: Was ist geteilt? (20 Minuten)** Suche in deinem Onlinespeicher die Ansicht mit den geteilten Dateien. Wähle einen Link für alle und öffne ihn in einem privaten Browserfenster, in dem du nicht angemeldet bist. Beende die Freigabe und öffne ihn noch einmal in einem neuen privaten Fenster.

**Teil C: Zurückholen (15 Minuten, einen Tag später weiter)** Lege eine Testdatei an, lösche sie und leere den Papierkorb. Finde heraus, ob und wie du sie jetzt noch zurückbekommst.

**Teil D: Paul geht (20 Minuten, auf Papier)** Heute ist der 2. März. Jonas hat das Konto von Paul am 1. Februar gelöscht, statt es zu sperren. Heute fragt die Chefin nach einer Kalkulation, die nur in Pauls OneDrive lag. Wie steht es damit, und wie stünde es bei Google? Was, wenn sie erst im Juli fragt?

**Teil E: Wem gehört was? (20 Minuten)** Schreib alle Dienste auf, die dein Büro oder dein Haushalt benutzt. Trage zu jedem ein, wem der Anbieter gehört und wer den Schlüssel hat. Such dir dann den mit dem geringsten Aufwand aus und wechsle ihn. Schreib vorher auf, wie du zurückkommst.

**Teil F: Der eigene Mandant (45 Minuten, nur wenn du ihn verwaltest)** Beantworte schriftlich: Wer hat Verwaltungsrechte? Haben alle davon einen zweiten Faktor? Ist er für alle vorgeschrieben? Dürfen Mitarbeiter Apps selbst zulassen? Welche Freigaben für alle gibt es in einem Bereich deiner Wahl? Ändere heute noch nichts außer offensichtlich vergessenen Freigaben. Was du änderst, schreibst du vorher auf, mit dem alten Wert.

<details>
<summary>Lösungshinweise</summary>

**Teil A:** Die meisten unterschätzen beide Zahlen. Auffällig sind Apps, die Post oder alle Dateien lesen dürfen, obwohl sie nur ein Spiel oder ein Kalender sind. Ein Gerät, das du nicht zuordnen kannst, meldest du ab. Danach änderst du das Passwort und siehst bei den zweiten Faktoren nach.

**Teil B:** Beim ersten Mal erscheint die Datei ohne Anmeldung, beim zweiten Mal eine Fehlermeldung. Erst beide Ergebnisse zusammen zeigen, dass das Beenden gewirkt hat. War schon der erste Aufruf gesperrt, war es kein Link für alle.

**Teil C:** Bei einem privaten Konto ist nach dem Leeren oft Schluss, oder es hilft nur eine zeitlich begrenzte Wiederherstellung beim Anbieter. Hattest du die Datei auch auf einem abgeglichenen Rechner, ist sie dort ebenfalls verschwunden. Zurück kommt sie zuverlässig nur aus einer eigenen Kopie.

**Teil D:** Vom 1. Februar bis zum 2. März sind es 29 Tage. Mit der voreingestellten Frist von 30 Tagen besteht das OneDrive noch, und zwar bis morgen. Jonas holt die Dateien also sofort. Danach blieben noch 93 Tage im Papierkorb der Verwalter, also etwa bis Anfang Juni. Im Juli bliebe höchstens die Kopie auf dem NAS, und auch die hat alles, was am 1. Februar verschwand, nach ihren 90 Tagen Anfang Mai vergessen. Übrig bliebe also nichts, außer jemand hätte die Datei vorher in den gemeinsamen Bereich gelegt. Bei Google wäre schon am 2. März nichts mehr zu machen, denn die 20 Tage endeten am 21. Februar.

**Teil E:** Der Wechsel ist fertig, wenn drei Dinge stimmen: Beim neuen Dienst ist alles angekommen, ein Export von dort lässt sich öffnen, und die Anmeldung beim alten scheitert, weil das Konto gelöscht ist. Bei „Wem gehört er?“ hilft das Impressum weiter als die Startseite.

**Teil F:** Häufige Funde: ein Alltagskonto mit allen Rechten, ein Verwaltungskonto der Firma, die alles eingerichtet hat, und Freigaben für alle mit dem Namen „Test“. Den Dienstleister sperrst du nicht einfach aus. Frag erst, wofür er das Konto braucht, und gib ihm dann ein eigenes mit weniger Rechten.

</details>

### So prüfst du deine Lösung

- Ein Freigabelink öffnet sich im privaten Fenster vorher und nachher nicht mehr. Beides hast du gesehen.
- Du kannst sagen, wie viele Tage eine gelöschte Datei bei *deinem* Anbieter zu retten ist.
- Für das eigene Büro gibt es zwei Personen mit je einem Verwaltungskonto, und keines davon hat ein Postfach.
- Eine Datei und eine Mail kamen aus der eigenen Kopie zurück, nachdem sie in der Cloud nachweislich weg waren.

## Zusammenfassung

- Der Anbieter kümmert sich um Gebäude, Geräte und Programme. Einstellungen, Konten und Daten bleiben deine Aufgabe.
- Verwaltet wird mit eigenen Konten, von zwei Personen, mit Sicherheitsschlüssel. Ein Notfallkonto liegt im Tresor und wird alle drei Monate geprüft.
- Der zweite Faktor ist für alle vorgeschrieben. Neue Apps genehmigt ein Verwalter.
- Einen Gerätecode gibst du nur ein, wenn das Gerät vor dir steht.
- Geteilt wird mit bestimmten Personen und mit Enddatum. Einmal im Vierteljahr sieht jemand die Liste durch.
- Beim Ausscheiden wird das Konto erst gesperrt, dann geleert und zuletzt gelöscht.
- Papierkörbe haben ein Ablaufdatum. Eine eigene Kopie liegt außerhalb des Dienstes, und das Zurückholen ist geübt.
- Bei einem übernommenen Postfach zuerst sperren, dann Sitzungen, zweite Faktoren, Apps und Regeln prüfen.
- Der Standort des Rechenzentrums sagt nicht, wer über die Daten verfügt. Herkunft und Sicherheit eines Anbieters prüfst du getrennt.
- Vor der Unterschrift den Prüfbericht nach C5 lesen, vor allem den Teil, der aufzählt, was der Kunde selbst tun muss.

### Kontrollfragen

1. Der Anbieter wirbt mit drei Rechenzentren. Warum brauchst du trotzdem eine eigene Kopie?
2. Mira hat ihr Passwort nach einem Einbruch ins Postfach geändert. Nenne drei Wege, auf denen der Einbrecher noch drin sein kann.
3. Eine Mail lädt zur Besprechung ein und enthält einen Code, den du auf der echten Seite von Microsoft eingeben sollst. Was tust du?
4. Warum soll ein Link nach 30 Tagen ablaufen, wenn du dem Empfänger vertraust?
5. Jonas ist der einzige Verwalter und hat dafür einen sehr guten Sicherheitsschlüssel. Was fehlt?

<details>
<summary>Antworten</summary>

1. Die drei Rechenzentren schützen vor Ausfällen beim Anbieter. Löscht jemand bei euch einen Ordner, wird er in allen dreien gelöscht.
2. Zum Beispiel über eine noch laufende Sitzung, eine App-Berechtigung, ein selbst hinzugefügtes Gerät als zweiten Faktor oder eine Weiterleitung, die neue Post nach draußen schickt.
3. Nichts eingeben. Der Code gehört zu einer Anmeldung, die jemand anderes begonnen hat. Frag die einladende Person auf einem Weg, den du schon kennst, und gib Jonas Bescheid.
4. Der Link kann weitergeleitet werden, und das Postfach des Empfängers kann übernommen werden. Außerdem ändert sich der Inhalt des Ordners, und in zwei Jahren denkt niemand mehr daran.
5. Eine zweite Person mit eigenem Verwaltungskonto, ein Ersatzschlüssel und ein geprüftes Notfallkonto. Sonst ist das Büro an dem Tag ausgesperrt, an dem Jonas oder sein Schlüsselbund ausfällt.

</details>

### Neue Begriffe

Geteilte Verantwortung, Mandant, Verwaltungskonto, Notfallkonto, Sicherheitsstandards, App-Berechtigung, Gerätecode, Gastkonto, Data Act, C5, CLOUD Act. Kurze Erklärungen stehen im Glossar (Kapitel @glossary).

### Ausblick

Damit ist das Büro einmal durchgegangen, vom Router bis zum geteilten Ordner. Die Liste der Aufgaben ist jetzt ungefähr so lang wie die Woche von Jonas, und dafür hat er den Freitagnachmittag. Womit fängt man an? Kapitel @emergency sortiert das, und es hält auch den Zettel für den Tag bereit, an dem etwas passiert.

## Quellen {-}

1. BSI: Secure use of cloud services, Abschnitt 2.5 (englische Fassung von „Sichere Nutzung von Cloud-Diensten“), <https://www.bsi.bund.de/SharedDocs/Downloads/EN/BSI/CloudComputing/SecureUseOfCloudServices/SecureUseOfCloudServices.pdf?__blob=publicationFile&v=6>
2. Microsoft: Protect your administrator accounts, <https://learn.microsoft.com/en-us/microsoft-365/business-premium/m365bp-protect-admin-accounts>. Die Seite empfiehlt noch, Notfallkonten vom zweiten Faktor auszunehmen. Hier gilt die neuere Vorgabe aus Quelle 4
3. Google: Security best practices for administrator accounts, <https://knowledge.workspace.google.com/admin/users/security-best-practices-for-administrator-accounts>
4. Microsoft: Manage emergency access accounts in Microsoft Entra ID, <https://learn.microsoft.com/azure/active-directory/roles/security-emergency-access>
5. Google: Recover an account protected by 2-Step Verification, <https://knowledge.workspace.google.com/admin/security/recover-an-account-protected-by-2-step-verification>
6. Microsoft: Security defaults in Microsoft Entra ID, <https://learn.microsoft.com/entra/fundamentals/security-defaults>, zu den Tarifen: Best practices for securing Microsoft 365 for business, <https://learn.microsoft.com/en-us/microsoft-365/business-premium/secure-your-business-data>
7. Microsoft: Configure how users consent to applications, <https://learn.microsoft.com/en-gb/entra/identity/enterprise-apps/configure-user-consent>. Zu den Änderungen seit 2025: Tobias Asböck, Microsoft-managed default app consent policy, 13. Mai 2026, <https://blog.topedia.com/posts/microsoft-managed-default-app-consent-policy-will-block-8-additional-permissions>
8. Google: Control which apps access Google Workspace data, <https://knowledge.workspace.google.com/admin/apps/control-which-third-party-and-internal-apps-access-google-workspace-data>
9. Microsoft: Unmasking EvilTokens, Getting to the root of device code phishing, 22. September 2026, <https://microsoft.com/en-us/security/blog/2026/09/22/unmasking-eviltokens-getting-to-the-root-of-device-code-phishing>
10. Microsoft: Manage sharing settings for SharePoint and OneDrive, <https://learn.microsoft.com/en-us/sharepoint/turn-external-sharing-on-or-off>
11. Google: Security checklist for small businesses (1–100 users), <https://knowledge.workspace.google.com/admin/security/security-checklist-for-small-businesses-1-100-users>
12. Microsoft: Report on file and folder sharing in a SharePoint site, <https://learn.microsoft.com/en-us/sharepoint/sharing-reports>
13. Microsoft: OneDrive retention and deletion, <https://learn.microsoft.com/en-us/OneDrive/retention-and-deletion>
14. Google: Restore a recently deleted user, <https://knowledge.workspace.google.com/admin/users/restore-a-recently-deleted-user>
15. Microsoft: SharePoint data deletion, <https://learn.microsoft.com/en-us/sharepoint/sharepoint-data-deletion>
16. Google: Recover deleted files and folders for Drive users, <https://knowledge.workspace.google.com/admin/drive/recover-deleted-files-and-folders-for-drive-users>, und Restore a user’s permanently deleted email, <https://knowledge.workspace.google.com/admin/support/troubleshooting/restore-a-users-permanently-deleted-email>
17. Microsoft: Change how long permanently deleted items are kept, <https://learn.microsoft.com/en-us/exchange/recipients-in-exchange-online/manage-user-mailboxes/change-deleted-item-retention>
18. Microsoft: Restore your OneDrive, <https://support.microsoft.com/en-gb/onedrive/restore-your-onedrive>
19. Microsoft: Overview of Microsoft 365 Backup, <https://learn.microsoft.com/microsoft-365/backup/backup-overview>
20. Synology: Active Backup for Microsoft 365, <https://synology.com/en-au/dsm/feature/active_backup_office365>
21. Google: Export all your organization’s data, <https://knowledge.workspace.google.com/admin/migrate/export-all-your-organizations-data>
22. Microsoft: Responding to a compromised email account, <https://learn.microsoft.com/en-US/defender-office-365/responding-to-a-compromised-email-account>
23. Google: Identify and secure compromised accounts, <https://knowledge.workspace.google.com/admin/support/troubleshooting/identify-and-secure-compromised-accounts>
24. Microsoft: Control automatic external email forwarding, <https://learn.microsoft.com/en-us/defender-office-365/outbound-spam-policies-external-email-forwarding>
25. Verordnung (EU) 2023/2854 (Datenverordnung, Data Act), Artikel 25, 29 und 50, <https://eur-lex.europa.eu/eli/reg/2023/2854/oj/deu>
26. Gericht der Europäischen Union: Urteil vom 3. September 2025, Latombe/Kommission, T-553/23, <http://data.europa.eu/eli/C/2025/5446/oj>
27. Gerichtshof der Europäischen Union: Rechtsmittel vom 31. Oktober 2025, C-703/25 P, <http://data.europa.eu/eli/C/2025/6610/oj>. Ein Urteil war im Dezember 2026 nicht zu finden
28. Der Hessische Beauftragte für Datenschutz und Informationsfreiheit: Bericht zum Einsatz von Microsoft 365, 15. November 2025, <https://datenschutz.hessen.de/sites/datenschutz.hessen.de/files/2025-11/hbdi_bericht_m365_2025_11_15.pdf>
29. BSI: Cloud Computing Compliance Criteria Catalogue (C5:2026), deutsche Fassung, Version 1.1.1, Erstveröffentlichung am 7. April 2026, <https://www.bsi.bund.de/SharedDocs/Downloads/DE/BSI/CloudComputing/Anforderungskatalog/2026/C5_2026.pdf?__blob=publicationFile>
30. Skadden: Supreme Court Decision Raises New Questions for EU-US Data Transfers, Juli 2026, <https://www.skadden.com/insights/publications/2026/07/supreme-court-decision-raises-new-questions>
31. 18 U.S.C. § 2713, <https://www.law.cornell.edu/uscode/text/18/2713>
32. heise online: Bericht über ein Gutachten der Universität zu Köln für das Bundesinnenministerium zum Zugriff von US-Behörden auf europäische Cloud-Daten, <https://heise.de/-11111060>
33. European Alternatives: About, abgerufen am 28. Dezember 2026, <https://european-alternatives.eu/about>
34. Notebookcheck: Deine alte GMX-Adresse gehört nach einem Jahr jemand anderem, mit Verweis auf die AGB von GMX und WEB.DE, Ziffer 5.3, abgerufen am 28. Dezember 2026, <https://www.notebookcheck.com/Deine-alte-GMX-Adresse-gehoert-nach-einem-Jahr-jemand-anderem.1388858.0.html>

<!-- translated from c3f64ddeb3c9342d0b6ff9013b23adf686142bb2 -->
