# Roadmap: Ideen für das Buch

Hier sammeln sich Themen, die noch nicht im Buch stehen. Die Datei wird nicht ins Buch übernommen. Was beschlossen und geplant ist, steht im [Buchplan](00-buchplan.md).

## So funktioniert die Liste

- Eine neue Idee braucht nur eine Zeile unter [Eingang](#eingang).
- Wird sie ausgearbeitet, bekommt sie einen Abschnitt mit denselben Punkten wie die vier unten: was das Buch schon sagt, Kern, Platz im Buch, Übung und Nachweis, Offen, Quellen.
- Kapitel stehen mit ihrem Namen da (`@wlan`), nicht mit einer Nummer.
- Preise, Anbieter und Menüs veralten. Jeder Abschnitt nennt deshalb das Datum, an dem nachgesehen wurde. Vor dem Schreiben eines Kapitels die Quellen neu öffnen.
- Ist eine Idee im Buch, ändert sich ihr Stand auf „im Buch“, und der Abschnitt entfällt. Der alte Text bleibt in der Git-Geschichte.

Stand: **Idee** (eine Zeile), **ausgearbeitet** (Fakten geprüft, Platz vorgeschlagen), **geplant** (steht im Buchplan), **im Buch**.

## Übersicht

| Nr. | Thema | Stand | Vorschlag für den Platz |
|---|---|---|---|
| 1 | [DNSSEC](#1-dnssec-antworten-mit-unterschrift) | ausgearbeitet | Teil III: `@pf-einrichten` und der Abschnitt über E-Mail aus `@systeme-haerten` |
| 2 | [Filter gegen Werbung und Tracking](#2-filter-gegen-werbung-und-tracking) | ausgearbeitet | Teil I: `@dein-telefon` und `@andere-wissen`; Teil II: `@wlan`; Teil III: `@pf-einrichten` |
| 3 | [E-Mail: Anbieter und Transport](#3-e-mail-anbieter-und-transport) | ausgearbeitet | Teil I: `@andere-wissen`; Teil II: geplantes Kapitel zum Büro in der Cloud; Teil III: Abschnitt über E-Mail |
| 4 | [Alternativen aus der EU](#4-alternativen-aus-der-eu) | ausgearbeitet | Teil II: geplantes Kapitel zum Büro in der Cloud; Teil I: `@andere-wissen` |

Die Plätze sind Vorschläge und noch nicht entschieden. `@systeme-haerten` wird gerade aufgeteilt. Gemeint ist immer das Kapitel, in dem der Abschnitt „E-Mail: Technik und eine Regel für Menschen“ danach steht.

**Reihenfolge, falls alle vier ins Buch kommen:** zuerst 1, weil 2 und 3 darauf aufbauen. Dann 3 und 4 zusammen mit dem Kapitel zum Büro in der Cloud, denn dort wählt das Büro ohnehin seine Anbieter. 2 geht jederzeit.

## Eingang

*(leer)*

---

## 1. DNSSEC: Antworten mit Unterschrift

*Nachgesehen am 25. Dezember 2026.*

**Was das Buch schon sagt.** `@haeufige-angriffe` erklärt DNSSEC in zwei Sätzen: Signaturen im DNS, und beide Seiten müssen es eingerichtet haben. In `@pf-einrichten` läuft `unbound` als Namensserver, aber DNSSEC kommt dort nicht vor. Es fehlt, wie man prüft, ob der eigene Namensserver Signaturen prüft, und wie man die eigene Domain signiert.

### Kern

DNSSEC (DNS Security Extensions) hat zwei Seiten, die unabhängig voneinander arbeiten:

| Seite | Wer | Was zu tun ist |
|---|---|---|
| **Signieren** (signing) | Inhaber der Domain, meist über den Hoster | Zone signieren, Fingerabdruck des Schlüssels als DS-Eintrag (delegation signer) bei der Vergabestelle hinterlegen |
| **Prüfen** (validation) | Namensserver, den die Geräte fragen | Signaturen von der Wurzel (root) bis zur Domain nachrechnen, bei einem Fehler nichts ausliefern |

Was DNSSEC **nicht** leistet, gehört gleich daneben:

- Es verschlüsselt nichts. Wer mitliest, sieht weiterhin jede Frage. Dagegen helfen DNS over TLS (DoT) und DNS over HTTPS (DoH), die wiederum nur die Leitung schützen und nicht die Echtheit des Eintrags.
- Es sagt nichts darüber, ob eine Seite harmlos ist. Auch eine Phishing-Domain lässt sich signieren.
- Prüft nur der Namensserver des Anbieters, muss das Gerät ihm und dem Weg dorthin glauben.

**Verbreitung.** Von 8,2 Millionen gemessenen .de-Domains hatten im Oktober 2026 rund 3,6 Prozent einen DS-Eintrag [1]. Das ist die Zählung eines Einzelnen und sagt nicht, ob die Signaturen gültig sind. DENIC selbst nennt in den geöffneten Berichten keine Zahl. Weltweit prüfen nach Messungen von APNIC rund 40 Prozent der Nutzer [2].

**Die Geschichte dazu: der 5. Mai 2026.** DENIC wechselte planmäßig einen Schlüssel der Zone .de. Durch einen Programmfehler entstand für jedes der drei Sicherheitsmodule ein eigenes Schlüsselpaar, veröffentlicht wurde aber nur eines davon. Nur etwa ein Drittel der Signaturen passte [3]. Prüfende Namensserver taten, was sie sollen, und lieferten nichts aus. Das traf auch Domains **ohne** DNSSEC, weil die Nachweise der Zone .de selbst nicht mehr stimmten. Wer nicht prüfte, merkte nichts. Der Fehler dauerte etwa drei Stunden. Cloudflare schaltete die Prüfung für .de zeitweise ab [4]. Das Testsystem hatte nur ein Sicherheitsmodul, deshalb war der Fehler vorher nie aufgefallen [3].

Daraus lassen sich drei Dinge zeigen: DNSSEC kann selbst zum Ausfall führen, ein Test muss dem Betrieb ähneln, und eine Ausnahme von der Prüfung (negative trust anchor) braucht ein Ablaufdatum.

**Der Wurzelschlüssel** wurde am 11. Oktober 2026 gewechselt, ohne größeren Ausfall [2]. Ein eigener Namensserver muss den neuen Schlüssel kennen. `unbound` lernt ihn mit `auto-trust-anchor-file` selbst, wenn es regelmäßig läuft. Eine Laborvorlage, die ein Jahr ausgeschaltet war, ist der Fall, den man ausprobieren sollte.

### Platz im Buch

- **`@pf-einrichten`**, bei „Adressen vergeben und Namen auflösen“: prüfen, ob `unbound` prüft. In der eingesehenen `unbound.conf` von OpenBSD ist `auto-trust-anchor-file` bereits aktiv [5].
- **Abschnitt über E-Mail** (heute `@systeme-haerten`): die eigene Domain signieren, als Voraussetzung für DANE (siehe Nr. 3).
- **`@haeufige-angriffe`**: nur ein Verweis nach vorn. Die kurze Erklärung dort genügt.
- **`@reagieren`**: der 5. Mai als Beispiel für eine Störung, die nach Angriff aussieht und keiner ist.

### Übung und Nachweis

| Prüfung | Erwartet |
|---|---|
| `dig fail01.dnssec.works` | `SERVFAIL`, denn die Signatur ist absichtlich falsch [6] |
| `dig +ad dnssec.works` | `NOERROR` mit dem Kennzeichen `ad` (authentic data) [6] |
| Gegenprobe: die erste Frage mit `+cd` (checking disabled) | eine Adresse. Der Server ist also erreichbar, nur die Prüfung schlägt an |

Das Labor hat keinen Weg ins Internet. Dort braucht es eine eigene kleine Zone. Das geht: Mit BIND 9.18 als Server und `unbound` 1.19 als prüfendem Namensserver wurde eine nachträglich veränderte Adresse mit `SERVFAIL` abgewiesen, während der direkte Weg die falsche Adresse lieferte (ausprobiert am 25. Dezember 2026 auf Ubuntu 24.04).

### Offen

- Alle Befehle auf OpenBSD 8.0 ausführen und die `unbound.conf` dieser Version nachsehen. Eingesehen wurde nur eine Kopie ohne sichere Versionsangabe.
- Die drei Abfragen gegen `dnssec.works` sind nicht gelaufen. `+cd` ist eine eigene Ergänzung.
- Wie verhält sich ein Router wie die FRITZ!Box? Der Hersteller beschreibt für FRITZ!OS 7.56/57 einen Fehler, bei dem DNSSEC im Heimnetz nicht funktionierte [7]. Der Stand heute ist nicht geprüft.

### Quellen

1. Christopher Helm: DNSSEC bei .de-Domains, 1. November 2026, <https://christopher-helm.com/dnssec-de-domains/>
2. APNIC: Rolling the root key: What happened?, 21. Oktober 2026, <https://blog.apnic.net/2026/10/21/rolling-the-root-key-what-happened/>
3. DENIC: Final Report: DNS Outage of 5 May 2026, 11. Juni 2026, <https://blog.denic.de/en/final-report-dns-outage-of-5-may-2026/>
4. Cloudflare: When DNSSEC goes wrong, <https://blog.cloudflare.com/de-tld-outage-dnssec/>
5. OpenBSD: `etc/unbound.conf`, Kopie des Quelltexts, <https://grok.dragonflybsd.org/xref/openbsd/etc/unbound.conf?a=true>
6. Pi-hole: unbound, Abschnitt zum Testen, <https://docs.pi-hole.net/guides/dns/unbound/>
7. FRITZ!: Local DNSSEC cannot be used via the FRITZ!Box, <https://en.fritz.com/service/knowledge-base/dok/FRITZ-Box-6890-LTE/3757_Local-DNSSEC-cannot-be-used-via-the-FRITZ-Box>

---

## 2. Filter gegen Werbung und Tracking

*Nachgesehen am 25. Dezember 2026.*

**Was das Buch schon sagt.** `@andere-wissen` behandelt Cookies und Werbe-ID. `@pf-einrichten` lenkt alle DNS-Fragen über den eigenen Server und warnt, dass Browser ihn mit DoH umgehen. Filter gegen Tracking kommen nicht vor.

### Kern: Fünf Schilde, die leicht verwechselt werden

| Schild | Wo es ansetzt | Sieht | Stärke | Grenze |
|---|---|---|---|---|
| **DNS-Filter** (AdGuard DNS, NextDNS, DNS4EU, AdGuard Home, Pi-hole) | beantwortet die Frage nach dem Namen einer Tracking-Firma mit „gibt es nicht“ oder `0.0.0.0` | nur Namen, keine Inhalte | wirkt in allen Apps, auch am Fernseher | kommt Werbung vom selben Namen wie der Inhalt, bleibt sie |
| **Filter im Browser** (uBlock Origin) | entfernt Anfragen und Elemente einer Seite | die ganze Seite | am genauesten | wirkt nur in diesem Browser |
| **Filternder Proxy** (AdGuard-App mit HTTPS-Filterung) | bricht die Verschlüsselung auf dem eigenen Gerät auf und verändert den Inhalt | alles, auch Passwörter | filtert, was DNS nicht trennen kann | eigenes Stammzertifikat, siehe unten |
| **Schutz im Betriebssystem** | entzieht Apps die Werbe-ID | nichts | ein Schalter, keine fremde Firma | hindert Apps nicht am Senden |
| **Versteckte Adresse** (VPN, iCloud Privat-Relay) | verbirgt die IP-Adresse vor der Website | je nach Dienst | hilft gegen Wiedererkennen an der Adresse | filtert von sich aus keine Tracker |

Der DNS-Filter ist **kein Proxy**: Er sitzt nicht in der Verbindung, er gibt nur eine andere Auskunft. Deshalb kann er auch nichts Verschlüsseltes lesen. Der Proxy kann mehr und braucht dafür mehr Vertrauen: Er installiert ein eigenes Stammzertifikat, und der Browser sieht dessen Zertifikat statt des echten. Banken nimmt AdGuard ab Werk aus. Ab Android 7 vertrauen Apps einem solchen Zertifikat nur, wenn ihr Entwickler es erlaubt [1]. **Empfehlung für das Buch:** den DNS-Filter und den Browser-Filter als Anleitung, den Proxy nur erklären. `@kryptografie` lehrt, wie man ein Zertifikat beurteilt. Mit dem Proxy sieht der Leser dort immer nur das von AdGuard.

**Was der DNS-Filter übersieht:**

- Apps und Browser mit eigenem DoH-Server fragen an ihm vorbei.
- **CNAME-Tarnung** (CNAME cloaking): Die Tracking-Firma versteckt sich hinter einem Namen der besuchten Website. 2020 nutzten das rund 10 Prozent der 10.000 meistbesuchten Websites. uBlock Origin löst solche Ketten in Firefox auf, in Chrome fehlt dafür die Schnittstelle [2]. Ein DNS-Filter muss dafür die ganze Kette prüfen, nicht nur den gefragten Namen.
- Zu strenge Listen sperren auch Gewolltes. Eine Anleitung braucht den Weg, einen Namen wieder freizugeben.

### DNS-Filter und DNSSEC vertragen sich nur in einer Richtung

Eine geänderte Antwort ist aus Sicht von DNSSEC eine Fälschung. Es kommt darauf an, **wer** prüft:

- **Erst prüfen, dann filtern:** Der filternde Namensserver prüft die Signaturen selbst und sperrt danach. Das funktioniert.
- **Dahinter noch einmal prüfen:** Ein zweiter Namensserver oder ein prüfendes Gerät dahinter verwirft die gesperrte Antwort, wenn die Domain signiert ist.

Ausprobiert am 25. Dezember 2026 mit einer signierten Testzone und zwei `unbound` hintereinander, der erste filtert:

| Name | Antwort des Filters | Antwort des prüfenden Servers dahinter |
|---|---|---|
| nicht gesperrt | `NOERROR`, `ad` | `NOERROR`, `ad` |
| gesperrt | `NXDOMAIN` | `SERVFAIL`, Hinweis „RRSIGs Missing“ |

Gesperrt bleibt der Name so oder so, aber die Fehlermeldung führt in die Irre, und ein Gerät mit zweitem Namensserver fragt womöglich dort weiter. Der Gründer von NextDNS rät deshalb, die Prüfung auf der eigenen Seite abzuschalten, weil NextDNS schon prüft (Stand 2021) [3]. Damit vertraut man dem Dienst zweimal: beim Prüfen und beim Filtern. Für ehrliche Filter gibt es Fehlercodes: 15 *Blocked*, 16 *Censored*, 17 *Filtered* [4].

Bei AdGuard Home ist Vorsicht nötig: Die Einstellung `enable_dnssec` setzt laut Handbuch nur das Kennzeichen, mit dem der Server Signaturen anfordert [5]. Dass AdGuard Home selbst prüft, steht dort nicht. Ein prüfender Namensserver wie `unbound` gehört dann dahinter, also zwischen Filter und Internet.

### Dienste im Vergleich

| Dienst | Sitz | Filtert Werbung und Tracking | Kosten | Was protokolliert wird |
|---|---|---|---|---|
| **DNS4EU** (Whalebone) | Brünn, Tschechien | ja, in der Variante `noads` | frei, nur für Privatleute | IP-Adresse wird vor dem Protokollieren anonymisiert [6] |
| **dnsforge** | Deutschland | ja | frei | nicht geprüft [7] |
| **AdGuard DNS** | Limassol, Zypern | ja | öffentliche Server frei, eigenes Profil kostet | öffentlich: Statistik und die Namen der letzten 24 Stunden ohne Bezug zum Nutzer; eigenes Profil: Verlauf, abschaltbar; Server in Frankfurt [8] |
| **NextDNS** | NextDNS Inc.; Land steht nicht in der Datenschutzerklärung | ja, einzeln einstellbar | 300.000 Fragen im Monat frei, danach **ohne Filter**; sonst 1,99 US-Dollar im Monat | nur was der Nutzer einschaltet; Ort und Dauer wählbar [9][10] |
| **Quad9** | Zürich, Schweiz | **nein**, nur Schadsoftware und Phishing | frei | nicht geprüft [11] |
| **AdGuard Home, Pi-hole** | im eigenen Netz | ja | frei, braucht ein Gerät im Dauerbetrieb | alles, aber bei dir |

Mullvad hat seinen öffentlichen DNS-Dienst mit Werbefilter zum 2. November 2026 eingestellt und verweist auf Quad9 [12]. Viele ältere Anleitungen nennen ihn noch, und wer der Empfehlung folgt, hat danach keinen Werbefilter mehr.

DNS4EU schließt Organisationen vom freien Dienst aus und nennt als Grund die Begrenzung der Anfragen [6]. Für das Büro bleiben ein bezahlter Dienst oder ein eigener Server.

### Auf dem Telefon

| | Android | iPhone |
|---|---|---|
| **DNS-Filter für alle Netze** | ab Android 9 eingebaut: *Privates DNS*, dort den **Namen** des Dienstes eintragen, etwa `noads.joindns4.eu` | kein Feld dafür; nötig ist ein Profil oder eine App. Ein von Hand installiertes Profil gilt auch im Mobilfunk [13] |
| **Wenn der Dienst ausfällt** | kein Internet, denn Android weicht nicht aus [14] | je nach Profil |
| **Filter im Browser** | Firefox mit uBlock Origin | Safari mit uBlock Origin Lite, seit August 2025 [15] |
| **Werbe-ID** | löschen (steht in `@andere-wissen`) | Tracking verbieten (steht in `@andere-wissen`) |
| **IP-Adresse verbergen** | VPN | VPN oder iCloud Privat-Relay (kostenpflichtig, gilt für Safari und unverschlüsselte Verbindungen aus Apps) [16] |

- Das DNS-Feld in den WLAN-Einstellungen des iPhones gilt nur für dieses WLAN, unterwegs also nicht.
- Ein DNS-Profil und Privat-Relay arbeiten zusammen: Safari fragt dann den Server aus dem Profil [16].
- Für Teil I passt nur das eingebaute *Private DNS* und die Browser-Erweiterung. Jeder Schritt braucht den Rückweg: Feld wieder auf *Automatisch*. In fremden Netzen, etwa im Hotel, kann der Filterdienst gesperrt sein, und dann steht jemand ohne Internet da.

### Im Büro

- Das Protokoll eines DNS-Filters zeigt, welcher Rechner wann welche Seite aufgerufen hat. Das sind personenbezogene Daten, und Beschäftigte lassen sich damit überwachen. Vor dem Einschalten gehört die Frage nach `@datenschutz`: Zweck, kurze Löschfrist, Information, und falls vorhanden der Betriebsrat.
- Ein fremder Filterdienst ist wahrscheinlich ein Auftragsverarbeiter. Dann braucht es einen Vertrag.
- Ein Netz kann Privat-Relay abschalten, indem sein Namensserver `mask.icloud.com` und `mask-h2.icloud.com` verneint [16]. Das iPhone meldet es dem Nutzer.

### Platz im Buch

- **`@dein-telefon`**, neuer Abschnitt nach „Apps: Wer darf was?“: Mira stellt *Privates DNS* ein, und die Wetter-App hat plötzlich leere Rechtecke.
- **`@andere-wissen`**, bei „Was nebenbei entsteht“: der Filter im Browser.
- **`@wlan`**: Namensserver mit Filter im Router. Die FRITZ!Box kann DoT, weicht ab Werk aber auf unverschlüsselte Fragen aus, wenn der Dienst ausfällt [17]. Das Gastnetz kommt zuerst dran.
- **`@pf-einrichten`**: Sperrliste in `unbound`, dazu die Regel, dass Port 53 nur zur Firewall offen ist. Port 853 (DoT) ist durch die Regeln dort schon gesperrt, DoH über Port 443 nicht. Ein Telefon mit *Privatem DNS* hat in diesem Netz also kein Internet.

### Übung und Nachweis

1. Eine Domain aus der Sperrliste und eine harmlose aufrufen. Erwartet: die erste scheitert, die zweite geht.
2. Dasselbe im Mobilfunk. Damit zeigt sich, ob der Schutz am Telefon hängt oder am Router.
3. Gegenprobe: Filter ausschalten, die erste Domain muss jetzt gehen.
4. In Teil III: `dig` gegen den Filter und gegen einen prüfenden Server dahinter, wie in der Tabelle oben.

### Offen

- Kein Dienst und kein Telefon wurde ausprobiert. Menünamen auf aktuellen Geräten nachsehen, dazu das Verhalten von *Privatem DNS* an der Anmeldeseite eines Hotels.
- Preise des eigenen AdGuard-DNS-Profils, Protokolle von dnsforge und Quad9.
- Ob AdGuard Home und Pi-hole CNAME-Ketten prüfen, in deren Handbüchern nachsehen.
- Entscheidung: Nennt Teil I einen bestimmten Dienst? **Vorschlag:** ja, DNS4EU als Beispiel, weil es in der EU sitzt, nichts kostet und kein Konto braucht.

### Quellen

1. AdGuard: Was ist HTTPS-Filterung?, <https://adguard.com/kb/de/general/https-filtering/what-is-https-filtering/>
2. Dimova u. a.: The CNAME of the Game, PoPETs 2021, <https://petsymposium.org/popets/2021/popets-2021-0053.pdf>
3. NextDNS-Forum: DNSSEC and blocked domains, 2021, <https://help.nextdns.io/t/q6hznag/dnssec-and-blocked-domains>
4. IETF: RFC 8914, Extended DNS Errors, <https://rfc-editor.org/rfc/rfc8914.html>
5. AdGuard Home: Configuration, <https://adguard-dns.io/kb/da/adguard-home/configuration/>
6. DNS4EU: For Public, <https://joindns4.eu/for-public>
7. European Alternatives: Öffentliche DNS-Resolver, <https://european-alternatives.eu/de/kategorie/oeffentlicher-dns-resolver>
8. AdGuard DNS: Privacy Policy, <https://adguard-dns.io/privacy.html>
9. NextDNS: Privacy, <https://nextdns.io/privacy>
10. NextDNS: Pricing, <https://nextdns.io/pricing>
11. Quad9: FAQ, <https://quad9.net/faq/>
12. Mullvad: Shutting down our public encrypted DNS servers, 3. September 2026, <https://mullvad.net/en/blog/2026/9/3/shutting-down-our-public-encrypted-dns-servers-and-sponsoring-quad9-instead>
13. Apple: DNSSettings, <https://developer.apple.com/documentation/devicemanagement/dnssettings.md>
14. Google: DNS over TLS support in Android P, 2018, <https://security.googleblog.com/2018/04/dns-over-tls-support-in-android-p.html>
15. gHacks: uBlock Origin vs AdGuard, <https://www.ghacks.net/ublock-origin-vs-adguard/>
16. Apple: iCloud Private Relay Overview, Dezember 2021, <https://www.apple.com/icloud/docs/iCloud_Private_Relay_Overview_Dec2021.pdf>
17. FRITZ!Box 6690 Cable, Hilfe: DNS-Server, <https://service.avm.de/help/en/FRITZ-Box-6690-Cable/019p2/hilfe_internet_dnsserver>

---

## 3. E-Mail: Anbieter und Transport

*Nachgesehen am 25. Dezember 2026.*

**Was das Buch schon sagt.** `@eilige-mail` behandelt Phishing, `@systeme-haerten` SPF, DKIM und DMARC, `@kryptografie` OpenPGP und S/MIME. Es fehlt, wie man einen Anbieter auswählt, wie Mails zwischen den Anbietern geschützt sind (DANE, MTA-STS) und was „verschlüsselt“ bei einem Postfach heißt.

### Kern: Drei Stellen, an denen „verschlüsselt“ etwas anderes bedeutet

| Stelle | Schützt vor | Schützt nicht vor |
|---|---|---|
| **Transport** (TLS, abgesichert mit DANE oder MTA-STS) | Mitlesen auf der Leitung | dem Anbieter auf beiden Seiten |
| **Postfach** (Verschlüsselung beim Anbieter, Eingangsverschlüsselung) | Diebstahl der gespeicherten Mails | der Kopie, die bei der Gegenseite liegt |
| **Ende zu Ende** (OpenPGP, S/MIME, innerhalb von Tuta oder Proton) | beiden Anbietern | Empfänger, Uhrzeit und meist Betreff bleiben sichtbar |

**DANE und MTA-STS.** Server verschlüsseln untereinander ohne weitere Absprache nur, wenn beide es anbieten. Ein Angreifer dazwischen kann das Angebot unterdrücken. Zwei Verfahren machen TLS verbindlich:

- **DANE** legt den Fingerabdruck des Zertifikats ins DNS und braucht deshalb DNSSEC. Die Richtlinie BSI TR-03108, Version 2.0, verlangt DANE in beide Richtungen, dazu Berichte über Fehler (TLSRPT) [1].
- **MTA-STS** legt die Regel auf eine Website und kommt ohne DNSSEC aus. In derselben Richtlinie ist es nur empfohlen, weil es die Gegenseite nicht verlässlicher erkennt [1].

### Anbieter im Vergleich

Das BSI prüft Anbieter nach sieben Kriterien (SPF, DKIM, DMARC, DNSSEC, DANE, TLS 1.2, TLS 1.3). Stand der Ergebnisse ist der 18. Juni 2026 [2]:

| Anbieter | Sitz | BSI | Preis im Monat | Eigene Domain | Besonderheit |
|---|---|---|---|---|---|
| **Posteo** | Deutschland | 7/7, nach TR-03108 zertifiziert | 1 € | **nein** | Anmeldung ohne persönliche Daten, Postfach und Eingang verschlüsselbar [3][4] |
| **mailbox** (früher mailbox.org) | Deutschland | 7/7, IT-Sicherheitskennzeichen | 1 €, 3 € oder 9 € bei Jahreszahlung | ab 3 € | PGP im Browser, Kalender und Speicher [5] |
| **Tuta** | Deutschland | 7/7 | frei, 3 € oder 8 € bei Jahreszahlung | ab 3 € | verschlüsselt auch den Betreff; **kein IMAP**, nur eigene Apps [6][7] |
| **mail.de** | Deutschland | 7/7, IT-Sicherheitskennzeichen | nicht geprüft | nicht geprüft | |
| **Proton Mail** | Schweiz | 7/7 | nicht geprüft | nicht geprüft | Schweiz ist nicht EU |
| **GMX** | Deutschland | 7/7 | nicht geprüft | nicht geprüft | lässt laut BSI noch TLS unter 1.2 zu, Tuta ebenfalls |
| *Outlook.com* | *USA* | *6/7, ohne DANE* | | | |
| *Gmail* | *USA* | *5/7, ohne DNSSEC und DANE* | | | |

Die Tabelle misst nur Transport und Absenderschutz. Sie sagt nichts darüber, ob ein Anbieter mitliest, wovon er lebt und wie gut er Konten schützt. Genau dort sieht das BSI Lücken: Es verlangt von Webmail-Diensten sicherere Anmeldung, bessere Wiederherstellung und verständliche Verschlüsselung [8].

**Für wen was** (Vorschlag, keine Bewertung aus einem Test):

- **Privat, ohne eigene Domain:** Posteo oder mailbox. Beide funktionieren mit jedem Mailprogramm.
- **Büro mit eigener Domain:** mailbox kommt infrage, Posteo scheidet aus. Der Vertrag zur Auftragsverarbeitung und die Aufbewahrung von Geschäftsbriefen kommen als Kriterien dazu.
- **Wenn beide Seiten denselben Dienst benutzen, Tuta oder Proton:** Ende-zu-Ende-Verschlüsselung ohne eigene Schlüsselverwaltung. An alle anderen geht eine gewöhnliche Mail oder eine mit vereinbartem Passwort. Der Preis bei Tuta: Das gewohnte Mailprogramm fällt weg, und eine Sicherung mit üblichen Werkzeugen auch.

**Der Umzug** ist die eigentliche Hürde. An der Mailadresse hängen alle anderen Konten, denn dorthin gehen die Links zum Zurücksetzen (`@ein-passwort`). Reihenfolge: neues Postfach mit zweitem Faktor, Weiterleitung einrichten, die wichtigsten Konten umstellen, das alte Postfach mindestens ein Jahr behalten. Manche Anbieter vergeben eine frei gewordene Adresse neu. Eine eigene Domain macht den nächsten Umzug leicht, ist aber selbst ein Konto, das man nicht verlieren darf.

### Platz im Buch

- **`@andere-wissen`**: Die vier Fragen aus „Wem gibst du deine Fotos?“ passen fast wörtlich auf das Postfach. Dazu der E-Mail-Checker des BSI.
- **Geplantes Kapitel zum Büro in der Cloud** (Teil II): Anbieterwahl mit eigener Domain, Umzug.
- **Abschnitt über E-Mail** (Teil III): DNSSEC, DANE, MTA-STS und TLSRPT nach SPF, DKIM und DMARC.
- **`@kryptografie`**: Verweis auf Eingangsverschlüsselung als Einsatz für den eigenen OpenPGP-Schlüssel.

### Übung und Nachweis

- **Teil I:** Den eigenen Anbieter im E-Mail-Checker des BSI nachschlagen und die vier Fragen beantworten. Erwartung vorher aufschreiben.
- **Teil III:** `dig +short MX` für die eigene Domain, dann `dig +short TLSA _25._tcp.` mit dem Namen des Mailservers. Kommt nichts zurück, gibt es kein DANE. Gegenprobe mit einem Anbieter, der beim BSI 7/7 hat.

### Offen

- Kein Postfach wurde eröffnet, kein Umzug ausprobiert, und die `dig`-Befehle sind nicht gelaufen.
- Zweiter Faktor je Anbieter: bei Posteo und mailbox mit Einmalcodes vorhanden, Passkeys nicht geprüft.
- Die Aussage über neu vergebene Adressen und die Frist von einem Jahr je Anbieter belegen.
- Der letzte frei auffindbare Vergleich der Stiftung Warentest stammt von 2016 und taugt nicht mehr als Beleg.

### Quellen

1. BSI: TR-03108 Secure Email Transport, Version 2.0, 1. Juni 2023, Abschnitte 4.1.5 bis 4.1.10, <https://www.bsi.bund.de/dok/TR-03108-en>
2. BSI: E-Mail-Checker, Einzelergebnisse mit Stand 18. Juni 2026, <https://www.bsi.bund.de/DE/Themen/Verbraucherinnen-und-Verbraucher/Informationen-und-Empfehlungen/Onlinekommunikation/E-Mail-Sicherheit/E-Mail-Checker/E-Mail-Checker_node.html>
3. Posteo: Startseite, <https://posteo.de>
4. European Alternatives: Posteo (dort: keine eigene Domain), <https://european-alternatives.eu/de/produkt/posteo>
5. mailbox: Prices, <https://mailbox.org/en/prices/>
6. Tuta: Preise, <https://tuta.com/de/pricing>
7. Tuta: Tuta vs. StartMail (Preise, IMAP), <https://tuta.com/de/blog/tuta-vs-startmail>
8. BSI: Whitepaper des Digitalen Verbraucherschutzes #4, Webmail-Dienste, 24. November 2025, <https://www.bsi.bund.de/SharedDocs/Downloads/DE/BSI/Publikationen/DVS-Berichte/whitepaper-EMail-Sicherheit.html>. Gelesen wurden die Übersichtsseite und ein Bericht darüber, nicht das PDF: <https://borncity.com/blog/?p=318583>

---

## 4. Alternativen aus der EU

*Nachgesehen am 25. Dezember 2026. Keine Rechtsberatung.*

**Was das Buch schon sagt.** `@andere-wissen` fragt bei Speicherdiensten: „Wo sitzt er?“ `@datenschutz` behandelt Auftragsverarbeiter und Verträge. Es fehlt, warum der Sitz des Anbieters zählt und nicht nur der Standort der Server, und wie man planvoll umzieht.

### Kern

**Der Katalog.** [European Alternatives](https://european-alternatives.eu) führt 71 Kategorien, von E-Mail (19 Einträge) über Passwortmanager (9) und öffentliche DNS-Server (11) bis zu Bürosoftware (4) [1]. Betreiber ist Constantin Graf in Wien. Aufgenommen wird, wer samt Mutterfirma in der EU, im EWR, in der EFTA, in einem Land mit vertieftem Freihandelsabkommen (DCFTA) oder im Vereinigten Königreich sitzt. Wer Hosting anbietet, darf nicht bloß einen Anbieter von außerhalb weiterverkaufen. Software zum Selbstbetreiben ist von den Regeln ausgenommen [2].

Drei Dinge muss man beim Lesen wissen:

- „European“ heißt nicht EU. Schweiz, Norwegen und das Vereinigte Königreich sind dabei.
- Der Katalog prüft Herkunft, nicht Sicherheit. Ein Eintrag ist keine Empfehlung.
- Er lebt von Sponsoren und gekennzeichneten Werbelinks. Proton ist Sponsor und steht zugleich in mehreren Kategorien [2].

**Warum der Sitz zählt.**

- Der **CLOUD Act** verpflichtet Anbieter unter US-Recht, Daten herauszugeben, über die sie verfügen, auch wenn sie außerhalb der USA liegen [3]. Ein Rechenzentrum in Frankfurt ändert daran nichts, solange die Firma darüber verfügt.
- Personenbezogene Daten dürfen zurzeit an US-Firmen gehen, die nach dem **EU-US Data Privacy Framework** zertifiziert sind. Diese Grundlage wackelt: Der Supreme Court entschied am 29. Juni 2026 (*Trump v. Slaughter*), dass der Präsident die Mitglieder der Aufsicht FTC entlassen darf. Der Beschluss der EU gilt weiter [4]. Das Rechtsmittel im Fall Latombe (C-703/25 P) war Ende November 2026 beim EuGH noch offen [5].
- **Der Umzug wird billiger.** Ab dem 12. Januar 2027 dürfen Cloud-Anbieter kein Entgelt mehr für den Wechsel verlangen (Art. 29 Data Act) [6].

**Was der Sitz nicht löst.** Ein Anbieter in der EU kann schlecht gesichert sein, pleitegehen oder verkauft werden. Behörden in der EU dürfen ebenfalls Auskunft verlangen. Und wer umzieht, macht Fehler: Ein Büro, das einen Dienst mit zweitem Faktor gegen einen selbst betriebenen Server ohne Updates tauscht, hat verloren. Sicherheit und Unabhängigkeit sind zwei Fragen, die getrennt beantwortet werden.

**Fünf Fragen vor dem Wechsel**

1. Was liegt dort, und welchen Schutzbedarf hat es (`@risiken`)?
2. Wem gehört der Anbieter, samt Mutterfirma, und bei wem mietet er seine Server?
3. Wer hat den Schlüssel?
4. Hat er mindestens das, was der alte bietet: zweiter Faktor, Protokolle, Wiederherstellung, Vertrag?
5. Wie kommen die Daten wieder heraus, und in welchem Format?

**Womit anfangen.** Nach Aufwand sortiert, als Vorschlag:

| Aufwand | Dienst | Hinweis |
|---|---|---|
| Minuten | DNS-Server, Suchmaschine, Browser | nichts zu übertragen, jederzeit zurück |
| ein Abend | Passwortmanager, Onlinespeicher | Export prüfen, altes Konto erst nach erfolgreichem Zurückholen löschen; Speicher mit Ende-zu-Ende-Verschlüsselung laut Katalog zum Beispiel Filen, Proton Drive und Tresorit [7] |
| Wochen | E-Mail | siehe Nr. 3 |
| ein Projekt | Bürosoftware, zentrale Anmeldung, Server in der Cloud | Pilot mit zwei Leuten, beide Systeme eine Zeit lang nebeneinander |

### Platz im Buch

- **Geplantes Kapitel zum Büro in der Cloud** (Teil II): Die fünf Fragen und die Tabelle passen zur Entscheidung, die das Kapitel ohnehin verlangt. Die Chefin fragt: „Gehört das jetzt uns oder denen?“
- **`@andere-wissen`** (Teil I): ein Absatz mit dem Katalog, zu Frage 3 der vier Fragen.
- **`@datenschutz`** oder **`@vorgaben`**: Übermittlung in Drittländer und der Stand des Data Privacy Framework. Das Thema fehlt bisher.
- Keine Liste von Produkten im Buch. Sie wäre beim Druck veraltet. Der Katalog und die Fragen bleiben brauchbar.

### Übung und Nachweis

Liste aller Dienste des Büros anlegen, Mutterfirma und Schlüsselfrage eintragen. Dann einen Dienst mit geringem Aufwand wechseln. Nachweis: Die Daten sind beim neuen Dienst vollständig, ein Export daraus lässt sich öffnen, und das alte Konto ist gelöscht. Gegenprobe: Die Anmeldung beim alten Dienst scheitert.

### Offen

- Juristisch prüfen lassen, vor allem die Sätze zum CLOUD Act und zum Data Privacy Framework. Der Stand kann sich schnell ändern.
- Reichweite des CLOUD Act bei europäischen Töchtern von US-Firmen an der Quelle belegen.
- Kein Wechsel wurde ausprobiert.

### Quellen

1. European Alternatives: Kategorien, <https://european-alternatives.eu/categories>
2. European Alternatives: About, <https://european-alternatives.eu/about>
3. 18 U.S.C. § 2713, <https://www.law.cornell.edu/uscode/text/18/2713>
4. EFDPO: Does the U.S. Supreme Court's Decision Change the Rules?, 7. August 2026, <https://www.efdpo.eu/news/does-the-u-s-supreme-courts-decision-change-the-rules-for-transferring-personal-data-to-the-united-states/>
5. digital-souveraen.com: EU-US Data Privacy Framework, Stand 27. November 2026 (nennt das Register des EuGH), <https://www.digital-souveraen.com/blog/data-privacy-framework>
6. Verordnung (EU) 2023/2854 (Data Act), Art. 29, <https://dejure.org/gesetze/Datenverordnung/29.html>
7. European Alternatives: File hosting, <https://european-alternatives.eu/category/file-hosting-services>
