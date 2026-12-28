# Das Passwort an der Pinnwand

**Lernziel:** Nach diesem Kapitel kannst du dein WLAN so einrichten, dass Besuch ins Internet kommt, aber nicht an deine Geräte. Und du kannst es mit zwei Telefonen beweisen.

**Voraussetzungen:** keine. Du brauchst einen Router, an dem du etwas ändern darfst, und gut eine Stunde. Wohnst du zur Miete bei jemandem oder in einer WG, sprich vorher mit den anderen.

> **Zum Stand:** Die Schritte folgen den Empfehlungen des Bundesamts für Sicherheit in der Informationstechnik (BSI) und einer Anleitung für die FRITZ!Box, abgerufen am 24. Dezember 2026. An einem echten Router wurden sie für dieses Kapitel nicht ausprobiert. Bei deinem Gerät können die Menüs anders heißen.

## Die Strickanleitung {#the-knitting-pattern}

Am Montagmorgen liegt im Drucker des Planungsbüros eine Strickanleitung. Zopfmuster, Größe 38, vier Seiten. Mira fragt herum. Niemand strickt.

Jonas, der sich nebenbei um die Technik kümmert, findet es am Nachmittag heraus. Im Besprechungsraum hängt ein Zettel an der Pinnwand: der Name des WLANs, darunter das Passwort, dasselbe seit sechs Jahren. Kunden haben es abgeschrieben, Handwerker auch, der frühere Praktikant kennt es, und zu Weihnachten hat es jemand dem Nachbarn für sein neues Tablet gegeben. Das Tablet suchte am Sonntag einen Drucker und fand einen.

Alle lachen, bis Mira fragt: „Was hat es denn noch gefunden?“ Im selben Netz stehen der Rechner der Buchhaltung und das Laufwerk mit allen Projekten.

Abends steht Mira in ihrer eigenen Küche vor dem Kühlschrank. Dort hängt auch ein Zettel.

## Was so ein Passwort öffnet {#what-such-a-password-opens}

Der **Router** (router) ist der Kasten, der deine Wohnung mit dem Internet verbindet. Meist steht er im Flur und blinkt. Er spannt auch das **WLAN** (Wi-Fi) auf, das Funknetz, in dem sich deine Geräte treffen.

*Treffen* ist wörtlich gemeint. Wer das Passwort hat, steht in deinem Flur. Für den Besuch, der nur schnell etwas nachsehen will, ist das ein ziemlich großer Vertrauensbeweis.

| Mit deinem WLAN-Passwort kann jemand | Das kann er damit noch nicht |
|---|---|
| über deinen Anschluss ins Internet gehen | dein Bankkonto öffnen |
| Drucker, Fernseher und Lautsprecher finden und oft auch benutzen | deine Mails lesen |
| auf freigegebene Fotos und Ordner zugreifen, wenn sie kein eigenes Passwort haben | dein gesperrtes Telefon bedienen |
| ein verseuchtes Gerät mitbringen, ohne es zu wissen | |

Die letzte Zeile links braucht nicht einmal böse Absicht. Deine Schwester ist vertrauenswürdig. Ihr altes Notebook, das seit drei Jahren kein Update bekommen hat, ist es vielleicht nicht.

Durch die Wand geht so ein Funknetz übrigens auch. Der Nachbar muss nicht einmal klingeln.

**Probier es aus:** Zähle, wem du dein Passwort in den letzten Jahren gegeben hast. Fang bei den Handwerkern an. Mira kommt auf elf und hört dann auf.

## Zwei Passwörter, die ständig verwechselt werden {#two-passwords-that-people-mix-up}

Zu deinem Router gehören zwei Passwörter. Beide stehen oft auf demselben Aufkleber auf der Rückseite, und das macht es nicht leichter.

| | WLAN-Passwort | Router-Passwort |
|---|---|---|
| Wofür? | Geräte ins Funknetz lassen | Die Einstellungen des Routers ändern |
| Vergleich | Haustürschlüssel | Schlüssel zum Sicherungskasten |
| Wer braucht es? | alle, die bei dir wohnen | du und eine zweite Person |

Nimm für beide verschiedene Passwörter. Sonst kann jeder, der ins WLAN darf, dort auch die Schlösser austauschen.

### So kommst du an die Einstellungen

Auf dem Aufkleber oder im Handbuch steht eine Adresse, oft etwas wie `192.168.178.1` oder `fritz.box`. Tippe sie zu Hause in den Browser, und zwar oben in die Adresszeile und nicht in eine Suche. Es erscheint eine Seite, die nach dem Router-Passwort fragt. Du bist jetzt *im* Router und noch nicht im Internet. Solange du nichts speicherst, kannst du dich gefahrlos umsehen.

Vier Dinge stellst du dort ein. Suche in den Menüs nach den Wörtern in der rechten Spalte:

| Nr. | Was | Warum | Suche nach |
|--|-------|-----------|------|
| 1 | **Eigenes Router-Passwort** | Manche Router kommen mit `admin` oder `1234` aus der Fabrik. Diese Passwörter kennt jeder, der sie sucht [1] | Kennwort, Gerätepasswort |
| 2 | **Automatische Updates** | Auch ein Router hat Fehler, und niemand sagt dir Bescheid, wenn einer gefunden wird | Firmware, Update, System |
| 3 | **Verschlüsselung WPA2 oder WPA3** | Beide schützen den Funk vor Mithörern. Kann dein Router keines von beiden, empfiehlt das BSI einen neuen [2] | WLAN, Sicherheit |
| 4 | **Zugriff von außen abschalten,** wenn du ihn nicht benutzt | Eine Tür weniger zur Straße | Fernzugriff, Freigaben |

**WPA2** und **WPA3** (Wi-Fi Protected Access) sind die Namen der Verfahren. Mehr musst du darüber hier nicht wissen, nur wiedererkennen. Steht beides gemeinsam zur Auswahl, nimm das. Dann kommen auch ältere Geräte noch hinein.

> **Praxistipp:** Schreib das neue Router-Passwort sofort in deinen Passwortmanager (Kapitel @one-password). Du brauchst es vielleicht erst in zwei Jahren wieder, und dann an einem Abend, an dem das Internet nicht geht.

### Und das WLAN-Passwort selbst?

Hier zählt die Länge. Das BSI empfiehlt mindestens 20 Zeichen ohne Zusammenhang [1]. Viele Router bringen schon ab Werk so eines mit. Dann ist es gut, solange es nicht seit sechs Jahren am Kühlschrank hängt.

Ein neues Passwort heißt: Jedes Gerät muss es einmal neu bekommen, auch der Drucker, die Waage und der Lautsprecher im Bad. Das ist lästig, und deshalb schieben es alle auf. Mit dem nächsten Abschnitt musst du es nur noch ein einziges Mal tun.

## Ein eigenes Netz für den Besuch {#a-network-of-its-own-for-visitors}

Fast jeder neuere Router kann zwei WLANs gleichzeitig aufspannen. Das eine ist dein **Heimnetz** (home network). Das andere heißt **Gastnetz** (guest network), im Menü oft *Gastzugang*. Es führt ins Internet und sonst nirgendwohin.

![Aus dem Heimnetz führen Wege zu den eigenen Geräten und ins Internet, aus dem Gastnetz nur ins Internet](../images/two-networks.de.svg)

*Abbildung: Ein Router, zwei Netze. Der Besuch kommt ins Internet, aber nicht zu deinem Drucker.*

So richtest du es ein [3]:

1. Öffne die Einstellungen des Routers wie in Abschnitt @two-passwords-that-people-mix-up.
2. Suche unter *WLAN* nach *Gastzugang* oder *Gastnetz* und schalte ihn ein.
3. Gib ihm einen Namen, an dem du ihn erkennst, der aber nicht verrät, wer hier wohnt. „Gast bei Familie Krause, 2. Stock links“ ist freundlich, aber zu viel.
4. Vergib ein eigenes langes Passwort. Es darf nicht das vom Heimnetz sein.
5. Wähle auch hier WPA2 oder WPA3. Ein Gastnetz *ohne* Passwort, oft „Hotspot“ genannt, brauchst du zu Hause nicht.
6. Findest du eine Einstellung wie „Geräte dürfen untereinander kommunizieren“, lass sie ausgeschaltet [4]. Deine Gäste müssen einander nicht im Drucker finden.

### Wer gehört wohin?

| Gerät | Netz | Grund |
|---|---|---|
| Deine Telefone, Rechner, Tablets | Heimnetz | Sie sollen drucken und Fotos ablegen |
| Drucker, Laufwerk mit Fotos | Heimnetz | Nur deine Geräte dürfen heran |
| Besuch, Babysitter, Handwerker | Gastnetz | Sie wollen nur ins Internet |
| Saugroboter, Steckdosen, Türklingel | eigenes Netz oder Gastnetz | Bekommen oft wenige Updates und brauchen deine Fotos nicht |
| Fernseher | kommt darauf an | Zeigt er Bilder vom Laufwerk, muss er ins Heimnetz, sonst nicht |

Bei den smarten Geräten gibt es einen Haken. Steckst du sie ins Gastnetz, sind sie dort mit dem Besuch zusammen. Das BSI rät deshalb, ein Gastnetz mit solchen Geräten *nur* für sie zu benutzen und das Passwort nicht weiterzugeben [5]. Manche Router können für sie ein drittes Netz aufspannen. Geht das bei dir nicht, entscheide, was öfter kommt: Besuch oder Staubsauger. Wer sich nicht entscheiden mag, schaltet bei den Geräten wenigstens die automatischen Updates ein.

Probier es zuerst mit einem einzigen Gerät. Manche Haushaltsgeräte lassen sich nur bedienen, wenn dein Telefon im selben Netz ist.

## Weitergeben ohne Pinnwand {#sharing-without-a-pinboard}

Zwanzig zufällige Zeichen diktiert niemand gern über den Kaffeetisch. Es geht einfacher:

- **QR-Code** (quick response code). Viele Router und Telefone zeigen einen für das Gastnetz an. Der Besuch hält die Kamera darauf und ist drin.
- **Von Telefon zu Telefon.** Neuere Telefone können ein WLAN an ein anderes in der Nähe weitergeben, wenn beide dasselbe Betriebssystem haben [3]. Achte darauf, dass du dabei gerade im *Gastnetz* bist. Sonst verschenkst du wieder den Haustürschlüssel.
- **Ein Zettel in der Schublade,** den du hervorholst, wenn jemand fragt.

Und der Zettel an der Wand? Das BSI rät davon ab, Zugangsdaten irgendwo auszuhängen, auch die für Gäste [3]. Jonas hängt im Besprechungsraum trotzdem einen auf, mit dem Gastnetz und vom Fenster aus nicht zu sehen. Einmal im Jahr wechselt er das Passwort und den Zettel. Das ist ein Kompromiss, und er kann ihn sich leisten: Wer das Passwort jetzt abschreibt, bekommt Internet und sonst nichts.

> **Merksatz:** Das Passwort vom Heimnetz bekommt, wer bei dir wohnt. Alle anderen bekommen das vom Gastnetz.

## Im Netz der anderen {#in-other-peoples-networks}

Unterwegs bist *du* der Gast: im Café, im Hotel, im Zug. Du weißt nicht, wer das WLAN betreibt und wer noch darin sitzt. Auch der Name beweist nichts, denn jeder kann sein eigenes Netz „Hotel-WLAN“ nennen [6].

Vier Gewohnheiten genügen für den Alltag:

1. **Für Bank und Einkauf nimm das Mobilfunknetz.** Schalte dafür das WLAN am Telefon kurz aus. Das BSI rät, vertrauliche Dinge über ein fremdes WLAN am besten gar nicht zu erledigen [1].
2. **Achte auf `https://` am Anfang der Adresse.** Dann ist verschlüsselt, was du auf dieser Seite liest und eintippst.
3. **Warnt der Browser vor der Seite, brich ab.** Klick die Warnung nicht weg, auch wenn der Zug gleich in den Tunnel fährt.
4. **Vergiss fremde Netze wieder.** In den WLAN-Einstellungen heißt das *Netz vergessen* oder *Netzwerk ignorieren*. Sonst verbindet sich dein Telefon beim nächsten Mal von selbst, auch mit einem fremden Netz, das nur genauso heißt.

## Übung: Der Beweis mit zwei Telefonen

Dass das Gastnetz eingeschaltet ist, weißt du. Ob es wirklich trennt, weißt du noch nicht. Das prüfst du jetzt.

**Schritt 1: Einrichten (30 Minuten).** Stelle die vier Dinge aus Abschnitt @two-passwords-that-people-mix-up ein und richte das Gastnetz aus Abschnitt @a-network-of-its-own-for-visitors ein.

**Schritt 2: Vorhersagen (2 Minuten).** Lege zwei Telefone nebeneinander, deines im Heimnetz und ein zweites im Gastnetz. Schalte am zweiten den Mobilfunk und Bluetooth aus, sonst mogelt es: Es käme an deinem WLAN vorbei ins Internet oder zum Lautsprecher. Decke in der Tabelle die beiden rechten Spalten ab und schreib auf, was du erwartest.

**Schritt 3: Prüfen (10 Minuten).**

| Nr. | Versuch | im Heimnetz | im Gastnetz |
|--|------------|-----|-----|
| 1 | Eine Website öffnen, die du heute noch nicht besucht hast | geht | geht |
| 2 | Ein Foto drucken: Wird dein Drucker angeboten? | ja | nein |
| 3 | Die Adresse deines Routers in den Browser tippen | Anmeldeseite | am besten nichts |

Hast du keinen Drucker im WLAN, nimm für Versuch 2 einen Lautsprecher oder Fernseher aus deinem *Heimnetz* und versuche, darauf etwas abzuspielen.

**Schritt 4: Aufräumen (30 Minuten, an einem ruhigen Abend).** Gib dem Heimnetz ein neues Passwort, wenn es mehr Leute kennen, als bei dir wohnen. Schreib vorher alle Geräte auf, die es neu brauchen. Nimm dann den Zettel vom Kühlschrank.

<details>
<summary>Lösungshinweise</summary>

**Versuch 1** ist die Gegenprobe. Käme das zweite Telefon gar nicht ins Internet, würde Versuch 2 auch scheitern, und du hättest nichts bewiesen.

**Versuch 2:** Bietet das Telefon im *Gastnetz* den Drucker an, sieh zuerst nach, ob es wirklich im Gastnetz ist. Prüfe dann, ob der Drucker selbst aus Versehen dort angemeldet ist. Manche Drucker spannen außerdem ein eigenes kleines Funknetz auf, im Menü oft *Wi-Fi Direct*. Schalte es ab, wenn du es nicht brauchst. Bietet auch das Telefon im *Heimnetz* ihn nicht an, ist der Drucker vermutlich aus oder in einem anderen Netz.

**Versuch 3:** Bei manchen Routern erscheint die Anmeldeseite auch im Gastnetz. Suche nach einer Einstellung dagegen. Gibt es keine, schützt dich dort allein das Router-Passwort. Dann muss es besonders gut sein.

</details>

### So prüfst du deine Lösung

- Das Telefon im Gastnetz kommt ins Internet, findet aber deinen Drucker nicht.
- Du kommst mit dem neuen Router-Passwort in die Einstellungen, und es steht im Passwortmanager.
- Du kannst sagen, wer das Passwort für das Heimnetz kennt, und die Liste ist kurz.

## Zusammenfassung

- Wer dein WLAN-Passwort hat, steht in deinem Flur.
- Router-Passwort und WLAN-Passwort sind zwei verschiedene Schlüssel.
- Lang, WPA2 oder WPA3, Updates automatisch.
- Besuch kommt ins Gastnetz. Das Heimnetz ist für die, die bei dir wohnen.
- Unterwegs gilt: Bank über Mobilfunk, Warnungen ernst nehmen, fremde Netze wieder vergessen.
- Zwei Telefone und ein Drucker beweisen, ob es stimmt.

### Kontrollfragen

1. Deine Tante ist zu Besuch, und du vertraust ihr völlig. Warum bekommt sie trotzdem das Passwort vom Gastnetz?
2. Du änderst das Passwort fürs WLAN. Kann jemand, der `admin` ausprobiert, danach noch die Einstellungen deines Routers ändern?
3. Im Zug heißt ein WLAN genauso wie das der Bahn. Ist es das der Bahn?
4. Das Gastnetz läuft, und eine Website lädt darüber. Ist damit bewiesen, dass es trennt?

<details>
<summary>Antworten</summary>

1. Du vertraust der Tante, kennst aber ihr Telefon nicht. Ist darauf etwas Schädliches, bleibt es im Gastnetz von deinen Geräten getrennt.
2. Ja, wenn das Router-Passwort noch `admin` lautet und er in deinem WLAN ist. Du hast nur den Haustürschlüssel gewechselt.
3. Das weißt du nicht. Den Namen kann jeder frei wählen.
4. Nein. Bewiesen ist nur, dass der Weg ins Internet geht. Ob der Weg zu deinem Drucker gesperrt ist, zeigt erst Versuch 2.

</details>

### Neue Begriffe

Router, WLAN, Heimnetz, Gastnetz. Kurze Erklärungen stehen im Glossar (Kapitel @glossary).

### Ausblick

Mira hat ihren Zettel weggeworfen. Auf dem Laufwerk im Flur liegen jetzt die Fotos aus neun Jahren, gut geschützt vor dem Tablet des Nachbarn. Dann fällt ihr ein, dass es davon genau eine Kopie gibt. Mehr dazu in Kapitel @photos-gone.

Willst du wissen, wie Jonas das im Büro mit vielen Geräten löst, lies später Kapitel @wifi.

## Quellen {-}

1. BSI: Sicherheitstipps für privates und öffentliches WLAN, abgerufen am 24. Dezember 2026, <https://www.bsi.bund.de/DE/Themen/Verbraucherinnen-und-Verbraucher/Informationen-und-Empfehlungen/Cyber-Sicherheitsempfehlungen/Router-WLAN-VPN/Sicherheitstipps-fuer-privates-und-oeffentliches-WLAN/sicherheitstipps-fuer-privates-und-oeffentliches-wlan_node.html>
2. BSI: Wegweiser kompakt, 8 Tipps für ein sicheres Heimnetzwerk, 18. September 2023, <https://www.bsi.bund.de/SharedDocs/Downloads/DE/BSI/Publikationen/Broschueren/Wegweiser_Checklisten_Flyer/Wegweiser_kompakt_Router_einrichten.pdf?__blob=publicationFile>
3. BSI: Schritt für Schritt zum Gäste-WLAN, abgerufen am 24. Dezember 2026, <https://www.bsi.bund.de/DE/Themen/Verbraucherinnen-und-Verbraucher/Informationen-und-Empfehlungen/Cyber-Sicherheitsempfehlungen/Router-WLAN-VPN/Schritt-fuer-Schritt-zum-Gaeste-WLAN/Schritt-fuer-Schritt-zum-Gaeste-WLAN_node.html>
4. FRITZ!: WLAN-Gastzugang in FRITZ!Box einrichten, Wissensdokument 294, <https://fritz.com/apps/knowledge-base/FRITZ-Box-7590/294_WLAN-Gastzugang-in-FRITZ-Box-einrichten?market=de-de>
5. BSI: Smarthome, den Wohnraum sicher vernetzen, abgerufen am 24. Dezember 2026, <https://www.bsi.bund.de/DE/Themen/Verbraucherinnen-und-Verbraucher/Informationen-und-Empfehlungen/Internet-der-Dinge-Smart-leben/Smart-Home/smart-home_node.html>
6. Verbraucherzentrale: Öffentliche WLAN-Netze sicher nutzen, Stand 26. Januar 2026, <https://www.verbraucherzentrale.de/wissen/digitale-welt/datenschutz/oeffentliche-wlannetze-sicher-nutzen-darauf-sollten-sie-achten-19264>

<!-- translated from 14066b24790f6562f1fe558900d7169fa031ad3a -->
