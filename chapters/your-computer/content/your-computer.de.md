# Dein Rechner

**Lernziel:** Nach diesem Kapitel hält sich dein Rechner selbst aktuell, fremde Programme kommen nicht ohne dich hinein, und ein Dieb kann mit dem Gerät wenig anfangen. Das alles hast du nachgesehen.

**Voraussetzungen:** Kapitel @one-password, denn du brauchst deinen Passwortmanager. Dazu einen eigenen Rechner mit Windows oder macOS und einen Abend. Gehört das Gerät deiner Firma, lies nur mit. Dort entscheidet, wer es verwaltet.

> **Zum Stand:** Die Schritte folgen dem Bundesamt für Sicherheit in der Informationstechnik (BSI) sowie Microsoft und Apple, abgerufen am 24. Dezember 2026. Für dieses Kapitel wurden sie nicht an einem privaten Rechner durchgespielt. Die Menüs ändern sich mit jeder Version, deshalb stehen hier Suchwörter und keine langen Wege.

## Später erinnern {#remind-me-later}

Miras Notebook hat seit März einen Wunsch. Jeden Abend zeigt es ein Fenster: „Updates stehen bereit. Jetzt neu starten?“ Jeden Abend klickt Mira auf „Später erinnern“. Es ist ja gerade ein Film an.

Am Sonntag kommt Lena zu Besuch, Miras Nichte, vierzehn. Lena braucht für die Schule ein Programm, das Bilder freistellt, findet eines, das nichts kostet, und klickt dreimal auf „Weiter“. Danach hat der Browser eine neue Startseite, unten rechts blinkt Werbung für Nahrungsergänzung, und das Notebook lüftet wie ein Föhn.

„Hat es dich denn gar nichts gefragt?“, will Mira wissen.

„Doch“, sagt Lena. „Ob ich weiter will.“

## Warum Updates zuerst kommen {#why-updates-come-first}

Programme werden von Menschen geschrieben und haben Fehler. Manche davon sind Lücken, durch die ein Fremder hineinkommt. Findet der Hersteller so eine Lücke, liefert er eine Reparatur, das **Update**. Damit erfährt aber auch die Gegenseite, wo die Lücke ist. Kriminelle versuchen gleich in den ersten Tagen, sie bei allen auszunutzen, die noch nicht repariert haben [1]. „Später erinnern“ heißt also: Die Tür ist kaputt, der Schlosser steht davor, und der Einbrecher hat die Rechnung gelesen.

Stell deshalb alles so ein, dass es ohne dich läuft:

| Was | Wo du es findest | Gut ist |
|---|---|---|
| Windows | Einstellungen, *Windows Update* | „Sie sind auf dem neuesten Stand“, zuletzt geprüft heute oder gestern |
| macOS | Systemeinstellungen, *Softwareupdate* | Automatische Updates sind an |
| Browser | Im Menü unter *Hilfe* oder *Über* | Er prüft beim Öffnen selbst und will höchstens neu starten |
| Andere Programme | Im Programm unter *Einstellungen* oder *Hilfe* | Automatisch, oder du brauchst das Programm nicht mehr |

Den Neustart nimmt dir niemand ab. Schalte den Rechner abends richtig aus, statt nur den Deckel zuzuklappen, dann hat er Gelegenheit dazu.

Eine Ausnahme gibt es: Meldet dir eine *Website*, dein Rechner, dein Browser oder dein Videoplayer sei veraltet, schließ sie. Solche Fenster sind ein beliebter Köder [1]. Sieh in den Einstellungen nach. Das ist die Regel aus Kapitel @urgent-mail: selbst hingehen.

### Wenn es keine Updates mehr gibt

Irgendwann hört jeder Hersteller auf. Der Rechner läuft weiter, und genau das macht es tückisch: Man merkt nichts. Der bekannteste Fall ist **Windows 10**. Microsoft hat die normale Unterstützung im Oktober 2025 beendet. Privatleute können ihr Gerät für verlängerte Sicherheitsupdates (Extended Security Updates, ESU) anmelden und bekommen sie dann bis zum 12. Oktober 2027 [2]. Von allein geschieht das nicht.

| Dein Rechner | Was du tust |
|---|---|
| Windows 11 oder ein aktuelles macOS | Automatische Updates prüfen, fertig |
| Windows 10, und das Gerät kann Windows 11 | Umsteigen. Das kostet nichts, aber sichere vorher deine Daten (Kapitel @photos-gone) |
| Windows 10, und das Gerät ist zu alt dafür | In den Einstellungen unter *Windows Update* die verlängerten Updates einschalten und bis Herbst 2027 Ersatz planen |
| Noch älter, oder ein Mac ohne Updates | Nicht mehr fürs Internet benutzen |

Ein alter Rechner muss nicht auf den Müll. Mit Linux bekommen viele Geräte noch einmal ein paar Jahre Updates. Ein Repair-Café hilft beim Umstieg [3].

## Wer darf hier etwas einbauen? {#who-may-install-something-here}

Dass Lenas Programm sich so breitmachen konnte, lag an Miras Konto. Beim Einrichten hat der Rechner genau ein Konto angelegt, und das ist fast immer ein **Administratorkonto** (administrator account): Es darf alles. Läuft darin etwas Schädliches, darf es ebenfalls alles [4].

Stell dir ein Hotel vor. Mira läuft den ganzen Tag mit dem Generalschlüssel der Direktorin herum, auch zum Frühstück. Klüger ist es, den Generalschlüssel in den Safe zu legen und für den Alltag eine normale Zimmerkarte zu nehmen.

![Links das Alltagskonto für Mail, Browser und Dokumente, rechts das Administratorkonto für Programme und Einstellungen, dazwischen die Passwortabfrage](../images/two-accounts.de.svg)

*Abbildung: Ein Programm, das sich einbauen will, muss an der Passwortabfrage vorbei. Dort sitzt du.*

So teilst du die Schlüssel auf. Halte die Reihenfolge ein, sonst sperrst du dich aus:

1. Lege in den Einstellungen unter *Konten* oder *Benutzer* ein **neues** Konto an, zum Beispiel „Verwaltung“. Gib ihm ein eigenes Passwort aus dem Passwortmanager und mache es zum Administrator.
2. **Melde dich einmal mit dem neuen Konto an.** Klappt das?
3. Stelle von dort aus dein bisheriges Konto auf *Standardbenutzer* um (auf dem Mac: „Darf diesen Computer verwalten“ ausschalten).
4. Melde dich wieder wie gewohnt an. Deine Dateien und Programme sind unverändert da.

Von nun an fragt der Rechner nach dem Passwort von „Verwaltung“, wenn sich etwas einbauen will. Hast du gerade selbst etwas installiert, gibst du es ein. Kommt die Frage aus heiterem Himmel, brichst du ab.

> **Merksatz:** Fragt der Rechner nach dem großen Passwort, ohne dass du etwas vorhast, lautet die Antwort nein.

Für Lena legt Mira ein drittes Konto an, auch das ohne Verwaltungsrechte. Ein gemeinsames Konto für alle spart keine Zeit. Man räumt nur gemeinsam auf.

### Woher kommen gute Programme?

Aus dem eingebauten Laden deines Systems oder von der Seite des Herstellers, deren Adresse du selbst eintippst. Die ersten Treffer einer Suche sind oft Anzeigen, und Anzeigen kann jeder kaufen. Lenas Freistellprogramm kam von einer Seite mit dem Wort „gratis“ im Namen und vier grünen Knöpfen. Nur einer davon gehörte zum Programm.

## Virenschutz: Meist ist er schon da {#antivirus-usually-it-is-already-there}

Windows bringt einen **Virenschutz** (antivirus) mit, er heißt Defender. macOS prüft Programme ebenfalls von Haus aus. Das BSI schreibt, dass die eingebauten Mittel vielfach ausreichen [1]. Zwei Virenwächter nebeneinander behindern sich eher, als dass sie doppelt aufpassen.

Sieh nach, ob er arbeitet: unter Windows über die Suche nach *Windows-Sicherheit*. Dort sollten grüne Häkchen stehen. Hat jemand einmal ein anderes Schutzprogramm installiert, dessen Abo abgelaufen ist, deinstalliere es. Danach übernimmt der eingebaute Schutz wieder. Prüfe auch das.

Ein Virenschutz erkennt vor allem, was schon bekannt ist. Er ist der Rauchmelder und nicht die Feuerwehr. Und wenn eine *Website* laut piepst, dein Rechner habe 14 Viren und du müsstest sofort anrufen, dann hat dein Virenschutz damit nichts zu tun. Schließ den Browser. Geht das nicht, starte den Rechner neu.

## Wenn der Rechner verschwindet {#when-the-computer-disappears}

Das Passwort bei der Anmeldung hält Neugierige auf, aber keinen Dieb. Der baut die Festplatte aus, steckt sie an einen anderen Rechner und liest in Ruhe deine Steuererklärung. Dagegen hilft die **Geräteverschlüsselung** (device encryption): Was auf der Platte steht, ist ohne Schlüssel Buchstabensalat.

- **Windows:** Suche in den Einstellungen nach *Geräteverschlüsselung* oder *BitLocker*. Auf vielen Geräten schaltet sie sich ein, sobald du dich mit einem Microsoft-Konto anmeldest [5]. Bei manchen fehlt sie.
- **macOS:** Suche nach *FileVault* und schalte es ein.

Beide geben dir einen **Wiederherstellungsschlüssel** (recovery key), eine lange Folge von Zeichen. Der Rechner verlangt sie, wenn etwas Ungewöhnliches passiert ist, etwa nach einer Reparatur. Finde *jetzt* heraus, wo sie liegt, und schreibe sie auf Papier zu deinen Ersatzcodes. Ist der Schlüssel weg, sind die Daten weg. Der Hersteller kann dir dann nicht helfen.

> **Vorsicht:** Schalte die Verschlüsselung erst ein, wenn von allem Wichtigen eine zweite Kopie existiert. Wie das geht, steht in Kapitel @photos-gone. Bis dahin notierst du dir diesen Punkt.

Und stell ein, dass sich der Bildschirm nach fünf Minuten selbst sperrt. Verschlüsselt ist die Platte nämlich nur für den, der sich *nicht* angemeldet hat.

## Übung: Der Rechner sagt nein

**Teil A: Nachsehen (15 Minuten).** Fülle die mittlere Spalte aus, bevor du etwas änderst:

| Frage | Vorher | Nachher |
|---|---|---|
| Wann wurde zuletzt ein Update installiert? | | |
| Welches System läuft, und bekommt es noch Updates? | | |
| Ist mein Konto ein Administratorkonto? | | |
| Ist der Virenschutz an? | | |
| Ist die Platte verschlüsselt, und wo ist der Schlüssel? | | |

**Teil B: Ändern (45 Minuten).** Installiere alle Updates. Teile dann die Konten auf, in genau der Reihenfolge aus diesem Kapitel.

**Teil C: Der Beweis (10 Minuten).** Melde dich mit deinem Alltagskonto an. Schreib zuerst auf, was du erwartest:

1. Beginne, ein Programm von der Seite eines bekannten Herstellers zu installieren, das alle Benutzer bekommen sollen. Brich ab, sobald der Rechner nach dem Passwort des Verwaltungskontos fragt.
2. Öffne ein Dokument, eine Website und deine Mails.

**Teil D: Aufräumen (15 Minuten).** Geh die Liste der installierten Programme durch. Was du seit einem Jahr nicht gebraucht hast, fliegt raus. Kennst du einen Namen nicht, suche ihn erst im Netz, bevor du löschst.

<details>
<summary>Lösungshinweise</summary>

**Teil A:** Bei Mira stand in der mittleren Spalte: „März“, „Windows 11, ja“, „ja“, „an“, „keine Ahnung“. Das ist ein ganz gewöhnliches Ergebnis.

**Teil C, Schritt 1:** Kommt nur die Frage „Möchten Sie zulassen …?“ mit *Ja* und *Nein*, aber ohne Passwort, ist dein Konto noch Administrator. Kommt gar keine Frage, richtet sich das Programm vermutlich nur für dich ein. Manche Browser und Chatprogramme können das. Nimm ein anderes. Es zeigt auch die Grenze der Maßnahme: In deinem eigenen Konto kann ein Programm weiterhin Unfug treiben, nur nicht im ganzen Rechner.

**Teil C, Schritt 2** ist die Gegenprobe. Der Alltag soll funktionieren wie vorher. Tut er das nicht, schaltest du in einer Woche genervt alles zurück.

**Teil D:** Mira hat drei Programme zum Brennen von CDs gefunden. Das Notebook hat kein Laufwerk.

</details>

### So prüfst du deine Lösung

- Der Rechner meldet, dass er aktuell ist, und du hast dafür nichts mehr zu tun.
- Beim Installieren verlangt er im Alltagskonto ein Passwort, das nicht dein eigenes ist.
- Du weißt, ob die Platte verschlüsselt ist. Wenn ja, liegt der Wiederherstellungsschlüssel auf Papier. Wenn nein, steht es auf deiner Liste.

## Zusammenfassung

- Updates installieren sich selbst, der Neustart ist deine Aufgabe.
- Ein System ohne Updates gehört nicht mehr ins Internet. Windows 10 bekommt sie nur noch mit Anmeldung und nur bis Oktober 2027.
- Für den Alltag genügt ein Konto ohne Verwaltungsrechte.
- Der eingebaute Virenschutz reicht meist, wenn er eingeschaltet ist.
- Verschlüsselung schützt die Daten, wenn das Gerät verschwindet. Vorher kommt die zweite Kopie.

### Kontrollfragen

1. Ein Update kündigt „Sicherheitsverbesserungen“ an. Warum sollte es nicht bis zum Wochenende warten?
2. Du benutzt das Notebook allein. Wozu ein zweites Konto?
3. Eine Website meldet einen Virus und nennt eine Telefonnummer. Was tust du?
4. Dein Notebook wird gestohlen. Es war mit einem guten Passwort geschützt, aber nicht verschlüsselt. Was kann der Dieb?

<details>
<summary>Antworten</summary>

1. Mit dem Update ist auch die Lücke bekannt. In den ersten Tagen wird sie bei allen ausprobiert, die gewartet haben.
2. Damit ein Programm, das sich heimlich einbauen will, erst nach dem Passwort des Verwaltungskontos fragen muss. Mit der Zahl der Menschen vor dem Gerät hat das nichts zu tun.
3. Den Browser schließen und niemanden anrufen. Danach siehst du in den Einstellungen deines Virenschutzes nach.
4. Die Festplatte an einen anderen Rechner stecken und alles lesen. Das Passwort schützt nur die Anmeldung.

</details>

### Neue Begriffe

Update, Administratorkonto, Virenschutz, Geräteverschlüsselung, Wiederherstellungsschlüssel. Kurze Erklärungen stehen im Glossar (Kapitel @glossary).

### Ausblick

Das Notebook ist wieder leise. Lenas Bilder hat Mira inzwischen selbst freigestellt, mit einem Programm, das schon seit Jahren auf dem Rechner war. Am Montag fährt Mira mit dem Zug zu einem Kunden nach Kassel. Das Notebook kommt wohlbehalten wieder mit nach Hause.

Betreust du mehrere Windows-Rechner in einem Büro, findest du das Gleiche gründlicher in Abschnitt @windows-workplaces.

## Quellen {-}

1. BSI: Wichtige Softwareupdates, abgerufen am 24. Dezember 2026, <https://www.bsi.bund.de/DE/Themen/Verbraucherinnen-und-Verbraucher/Informationen-und-Empfehlungen/Cyber-Sicherheitsempfehlungen/Updates-Browser-Open-Source-Software/Wichtige-Softwareupdates/wichtige-softwareupdates_node.html>
2. Microsoft: Windows 10 Extended Security Updates, abgerufen am 24. Dezember 2026, <https://www.microsoft.com/en-ie/windows/extended-security-updates>
3. Verbraucherzentrale: Support für Windows 10 endet, Stand 15. Dezember 2025 (nennt noch Oktober 2026 als Ende der verlängerten Updates, Microsoft hat die Frist danach verschoben), <https://www.verbraucherzentrale.de/wissen/digitale-welt/apps-und-software/support-fuer-windows-10-endet-das-muessen-sie-wissen-105980>
4. BSI: Benutzerkonten, abgerufen am 24. Dezember 2026, <https://www.bsi.bund.de/DE/Themen/Verbraucherinnen-und-Verbraucher/Informationen-und-Empfehlungen/Cyber-Sicherheitsempfehlungen/Basisschutz-fuer-Computer-Mobilgeraete/Basisschutz-fuer-Computer/Benutzerkonten/benutzerkonten_node.html>
5. Microsoft: Device Encryption in Windows, <https://support.microsoft.com/help/4502379/windows-10-device-encryption>

Mira, Lena und das Freistellprogramm sind erfunden.

<!-- translated from 22dfc32fc418df5394440cb24354c3729810863c -->
