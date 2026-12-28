# Roadmap: Ideen für das Buch

Hier sammeln sich Themen, die noch nicht im Buch stehen. Die Datei wird nicht ins Buch übernommen. Was beschlossen und geplant ist, steht im [Buchplan](prompts/buchplan.md).

## So funktioniert die Liste

- Eine neue Idee braucht nur eine Zeile unter [Eingang](#eingang).
- Wird sie ausgearbeitet, bekommt sie einen Abschnitt mit denselben Punkten wie die Themen unten: was das Buch schon sagt, Kern, Platz im Buch, Übung und Nachweis, Offen, Quellen. Weitere Überschriften stehen eine Ebene tiefer unter „Kern“.
- Kapitel stehen mit ihrem Namen da (`@wlan`), nicht mit einer Nummer.
- Preise, Anbieter und Menüs veralten. Jeder Abschnitt nennt deshalb das Datum, an dem nachgesehen wurde. Vor dem Schreiben eines Kapitels die Quellen neu öffnen.
- Ist eine Idee im Buch, ändert sich ihr Stand auf „im Buch“, und der Abschnitt entfällt. Der alte Text bleibt in der Git-Geschichte.

Stand: **Idee** (eine Zeile), **ausgearbeitet** (Fakten geprüft, Platz vorgeschlagen), **geplant** (steht im Buchplan), **im Buch**.

## Übersicht

| Nr. | Thema | Stand | Vorschlag für den Platz |
|---|---|---|---|
| 1 | [DNSSEC](#1-dnssec-antworten-mit-unterschrift) | ausgearbeitet | Teil III: `@pf-einrichten`; Teil II: Abschnitt über E-Mail in `@arbeitsplaetze` |
| 2 | [Filter gegen Werbung und Tracking](#2-filter-gegen-werbung-und-tracking) | ausgearbeitet | Teil I: `@dein-telefon` und `@andere-wissen`; Teil II: `@wlan`; Teil III: `@pf-einrichten` |
| 3 | [E-Mail: Anbieter und Transport](#3-e-mail-anbieter-und-transport) | ausgearbeitet | Teil I: `@andere-wissen`; Teil II: `@buero-cloud` und Abschnitt über E-Mail in `@arbeitsplaetze` |
| 4 | [Alternativen aus der EU](#4-alternativen-aus-der-eu) | ausgearbeitet | Teil II: `@buero-cloud`; Teil I: `@andere-wissen` |
| 5 | [Web Application Firewall](#5-web-application-firewall) | ausgearbeitet | Teil III: neues Kapitel mit Nr. 7, sonst `@owasp` |
| 6 | [Welcher Dienst darf welchen rufen?](#6-welcher-dienst-darf-welchen-rufen) | ausgearbeitet | Teil III: `@schluessel-und-zertifikate`; Kubernetes offen |
| 7 | [Der Webproxy als Türsteher](#7-der-webproxy-als-türsteher) | ausgearbeitet | Teil III: neues Kapitel nach `@fremde-eingaben`, zusammen mit Nr. 5 |
| 8 | [Zonen: Wer darf die Verbindung beginnen?](#8-zonen-wer-darf-die-verbindung-beginnen) | ausgearbeitet | Teil III: `@firewalls-planen` und `@ueberwachen` |
| 9 | [Physische Sicherheit](#9-türen-schränke-besucher-physische-sicherheit) | ausgearbeitet | Teil II: neues Kapitel nach `@arbeitsplaetze` |
| 10 | [Dienstleister und Fernwartung](#10-dienstleister-und-fernwartung) | ausgearbeitet | Teil II: neues Kapitel; Teil III: `@vpn` |
| 11 | [Container und Virtualisierung](#11-container-und-virtualisierung-sicher-betreiben) | ausgearbeitet | Teil III: `@systeme-haerten` |
| 12 | [nftables neben pf](#12-nftables-neben-pf-jedes-beispiel-auch-für-linux) | ausgearbeitet | Teil III: `@pf-einrichten` und `@pf-betreiben` |
| 13 | [Das System unter der Firewall](#13-das-system-unter-der-firewall-was-openbsd-mitbringt-und-linux-dir-überlässt) | ausgearbeitet | Teil III: `@pf-einrichten` und `@systeme-haerten` |
| 14 | [Online verkaufen, ohne dass der Shop die Kunden kennt](#14-online-verkaufen-ohne-dass-der-shop-die-kunden-kennt) | ausgearbeitet | Teil III: neues Kapitel nach dem Webproxy (Nr. 5 und 7) |
| 15 | Fremde Eingaben: prüfen, umwandeln, bereinigen | im Buch | Teil III: Kapitel `@fremde-eingaben` |
| 16 | [Netzzonen planen](#16-netzzonen-planen-was-trennen-und-warum) | ausgearbeitet | Teil III: `@firewalls-planen`, direkt vor Nr. 8; Teil II: `@wlan` |

Die Plätze sind Vorschläge und noch nicht entschieden. Der Abschnitt über E-Mail heißt „E-Mail: Technik und eine Regel für Menschen“.

**Reihenfolge, falls alles ins Buch kommt:** zuerst 1, weil 2 und 3 darauf aufbauen. Dann 3 und 4 zusammen in `@buero-cloud`, denn dort geht es ohnehin um die Wahl des Anbieters. 5 und 7 gehören zusammen. 2 und 6 gehen jederzeit. 16 und 8 gehören zusammen, 16 zuerst: Erst stehen die Zonen fest, dann die Richtung. Danach 9, 10 und 11. 12 und 13 gehören zusammen: erst 13, weil es erklärt, was Alpine und Debian in 12 fehlt. 14 kommt nach 6, 7 und 8, denn es baut auf ihnen auf.

## Eingang

Aus dem Vergleich mit den Katalogen des BSI vom 27. Dezember 2026. Die ersten fünf fehlen im Buch oder sind dort dünn:

- **Änderungen und Tests jenseits der Firewall.** Der Ablauf aus `@pf-betreiben` für alle Server: Testumgebung, Freigabe, Rückweg, Eintrag ins Protokoll. Platz: `@systeme-haerten`.
- **Menschen kommen, wechseln, gehen.** Eine Prüfliste für den ersten Tag, den Wechsel der Aufgabe und den letzten Tag. Das Ausscheiden steht verteilt in `@wlan`, `@arbeitsplaetze`, `@buero-cloud` und `@schluessel-und-zertifikate`, der Anfang fehlt. Platz: `@arbeitsplaetze`.
- **Switches und andere Netzgeräte.** Verwaltung, Updates, ungenutzte Anschlüsse, DHCP Snooping und Dynamic ARP Inspection, die in `@haeufige-angriffe` nur genannt werden. Platz: `@hochschulnetz`.
- **Arbeiten zu Hause und auf Reisen, fremde USB-Sticks.** Mithören, Mitlesen, Papier unterwegs, Grenzkontrollen, der gefundene Stick. Platz: `@arbeitsplaetze`.
- **Telefonieren über das Internet (VoIP).** Eigenes Netz für Telefone, Zugangsdaten der Anlage, teure Anrufe auf fremde Rechnung. Platz: `@wlan` oder `@hochschulnetz`.

Diese fünf wurden am 24. Dezember 2026 bewusst weggelassen. Als Nachschlagewerk könnte das Buch einen kleinen Teil davon brauchen. **Noch nicht entschieden:**

- **Sicher programmieren,** nur ein kurzes Kapitel für eigene Skripte: Geheimnisse, fremde Bausteine, Updates. Der Umgang mit fremden Eingaben steht schon in `@fremde-eingaben`.
- **Rollen und eine Leitlinie auf einer Seite:** Wer ist für Sicherheit zuständig, und was hat die Leitung beschlossen? Ohne Zertifizierung.
- **Gemietete Server in der Cloud:** Firewallregeln und Rechte beim Anbieter. `@buero-cloud` behandelt nur fertige Dienste.
- **Köder (honeypots):** ein Konto oder eine Adresse, die niemand benutzt. Jeder Zugriff ist ein Alarm.
- **Industrie- und Gebäudetechnik (OT),** eine Seite: warum sie anders ist und in eine eigene Zone gehört.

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
- **Abschnitt über E-Mail** (`@arbeitsplaetze`): die eigene Domain signieren, als Voraussetzung für DANE (siehe Nr. 3).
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

### Kern

#### Fünf Schilde, die leicht verwechselt werden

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

#### DNS-Filter und DNSSEC vertragen sich nur in einer Richtung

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

#### Dienste im Vergleich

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

#### Auf dem Telefon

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

#### Im Büro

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

**Was das Buch schon sagt.** `@eilige-mail` behandelt Phishing, `@arbeitsplaetze` SPF, DKIM und DMARC, `@kryptografie` OpenPGP und S/MIME. Es fehlt, wie man einen Anbieter auswählt, wie Mails zwischen den Anbietern geschützt sind (DANE, MTA-STS) und was „verschlüsselt“ bei einem Postfach heißt.

### Kern

#### Drei Stellen, an denen „verschlüsselt“ etwas anderes bedeutet

| Stelle | Schützt vor | Schützt nicht vor |
|---|---|---|
| **Transport** (TLS, abgesichert mit DANE oder MTA-STS) | Mitlesen auf der Leitung | dem Anbieter auf beiden Seiten |
| **Postfach** (Verschlüsselung beim Anbieter, Eingangsverschlüsselung) | Diebstahl der gespeicherten Mails | der Kopie, die bei der Gegenseite liegt |
| **Ende zu Ende** (OpenPGP, S/MIME, innerhalb von Tuta oder Proton) | beiden Anbietern | Empfänger, Uhrzeit und meist Betreff bleiben sichtbar |

**DANE und MTA-STS.** Server verschlüsseln untereinander ohne weitere Absprache nur, wenn beide es anbieten. Ein Angreifer dazwischen kann das Angebot unterdrücken. Zwei Verfahren machen TLS verbindlich:

- **DANE** legt den Fingerabdruck des Zertifikats ins DNS und braucht deshalb DNSSEC. Die Richtlinie BSI TR-03108, Version 2.0, verlangt DANE in beide Richtungen, dazu Berichte über Fehler (TLSRPT) [1].
- **MTA-STS** legt die Regel auf eine Website und kommt ohne DNSSEC aus. In derselben Richtlinie ist es nur empfohlen, weil es die Gegenseite nicht verlässlicher erkennt [1].

#### Anbieter im Vergleich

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
- **`@buero-cloud`** (Teil II): Anbieterwahl mit eigener Domain, Umzug.
- **Abschnitt über E-Mail** (Teil II, `@arbeitsplaetze`): DNSSEC, DANE, MTA-STS und TLSRPT nach SPF, DKIM und DMARC.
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

- **`@buero-cloud`** (Teil II): Die fünf Fragen und die Tabelle passen zur Entscheidung, die das Kapitel vor der Unterschrift verlangt. Die Chefin fragt: „Gehört das jetzt uns oder denen?“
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

---

## 5. Web Application Firewall

*Nachgesehen am 26. Dezember 2026.*

**Was das Buch schon sagt.** `@owasp` nennt die Web Application Firewall (WAF) in drei Sätzen: Sie erkennt typische Angriffsmuster, ist ein Sicherheitsnetz und keine Reparatur, und die fremde Rechnung hätte sie nicht bemerkt. `@hochschulnetz` erklärt den vorgeschalteten Webproxy, auf dem sie meist sitzt. Es fehlt, wie man eine WAF einführt, ohne die eigene Anwendung zu sperren, und wie man prüft, was sie kann.

### Kern

Eine Netzfirewall wie pf entscheidet nach Adresse und Port. Port 443 ist offen, also ist ihre Arbeit dort getan. Die WAF liest die Webanfrage selbst. Dafür muss TLS vor ihr oder in ihr enden, und sie sieht dann alles, auch Passwörter.

| Baustein | Aufgabe | Beispiele |
|---|---|---|
| **Maschine** (engine) | zerlegt die Anfrage und wendet Regeln an | ModSecurity, Coraza |
| **Regelwerk** (rule set) | beschreibt die Angriffsmuster | OWASP CRS |
| **Fertiger Dienst** | beides beim Anbieter, der dafür den Verkehr entschlüsselt | Cloudflare, AWS, Azure |

**Stand der freien Werkzeuge.** Das CRS-Projekt empfiehlt für neue Installationen mit CRS 4 die Maschine Coraza. ModSecurity 2 mit Apache gilt als am besten erprobt, ModSecurity 3 wird mit nginx unterstützt [1]. Vom Regelwerk gibt es mit 4.25 eine Fassung mit langer Pflege bis zum dritten Quartal 2027 [2]. Die Regeln brauchen Updates wie jedes Programm: Am 22. Dezember 2026 schlossen 4.32.0 und 4.25.3 Lücken, durch die Angriffe an den Regeln vorbeikamen [3].

**Was sie kann und was nicht.** Ausprobiert am 26. Dezember 2026 mit Apache, ModSecurity 2 und dem älteren CRS 3.3.5 aus Ubuntu 24.04:

| Anfrage | Antwort |
|---|---|
| `nr=1041`, die eigene Rechnung | 200 |
| `nr=1040`, eine fremde Rechnung | **200** |
| SQL-Injection in `nr` | 403 |
| Skript in einem Suchfeld | 403 |
| dieselbe SQL-Injection im Beobachtungsmodus (`DetectionOnly`) | 200, steht aber im Protokoll |

Die zweite Zeile ist die Szene aus `@owasp`. Die Zahl ist gültig, nur die Person ist die falsche, und das weiß die WAF nicht.

**Umgehen lässt sie sich auch.** Forscher fanden 1.207 Wege an fünf verbreiteten WAFs vorbei, darunter ModSecurity, Cloudflare und AWS. Der Grund: WAF und Anwendung lesen dieselbe Anfrage verschieden [4]. Steht die Anwendung außerdem direkt im Netz, geht der Angreifer einfach an der WAF vorbei. Sie darf Verbindungen nur vom Proxy annehmen.

**Einführen in vier Schritten**

1. Beobachten: nur protokollieren, einige Wochen lang.
2. Fehlalarme (false positives) durchsehen. Ausnahmen so eng wie möglich fassen: eine Regel, ein Feld, eine Adresse.
3. Sperren einschalten, zuerst mit der niedrigsten Strenge (paranoia level 1).
4. Die strengeren Stufen nur, wenn jemand Zeit für die Fehlalarme hat.

**Wann sie sich lohnt** (Vorschlag): für eine Anwendung, die man nicht selbst ändern kann, und als Überbrückung, bis ein Update da ist (virtual patching). Ohne jemanden, der das Protokoll liest, bringt sie wenig. Die Daten darin können personenbezogen sein (`@datenschutz`).

**Kubernetes.** Der verbreitete Baustein ingress-nginx wird seit März 2026 nicht mehr gepflegt, auch nicht bei Sicherheitslücken [5]. Anleitungen, die eine WAF darauf aufsetzen, sind damit überholt.

### Platz im Buch

- **`@owasp`**, Ausbau von „Schutz davor: der Webproxy“: die Tabelle oben und die vier Schritte. Kommt das Kapitel aus Nr. 7, dann dort.
- **`@ueberwachen`**: Meldungen der WAF als weitere Quelle für das zentrale Protokoll.
- **`@schwachstellen`**: Überbrückung bis zum Update, mit Ablaufdatum.

### Übung und Nachweis

Coraza oder ModSecurity vor den Juice Shop auf `web` setzen. Erwartung vorher aufschreiben:

1. Beobachtungsmodus: Der Angriff geht durch und steht im Protokoll.
2. Sperren: derselbe Angriff ergibt 403.
3. Gegenprobe: Der Juice Shop lässt sich normal bedienen.
4. Eine fremde Zahl einsetzen, wie in der Übung von `@owasp`. Erwartet: Die WAF schweigt.
5. Port 3000 am Proxy vorbei ansprechen. Erwartet: `filtered`.

### Offen

- Mit einem aktuellen CRS 4 und Coraza wiederholen. Ausprobiert wurde nur die alte Fassung 3.3.5 vor einer leeren Seite.
- Welche Maschine das Buch zeigt. **Vorschlag:** Coraza mit Caddy im Container, weil das CRS-Projekt dafür ein Image anbietet und Podman im Labor schon da ist.
- Punkt 5 verlangt eine Änderung an der Regelmatrix, weil Port 3000 dort für LAN und Gäste offen ist.

### Quellen

1. OWASP CRS: Migrating CRS 3 to 4, Part 7: Engines, 11. Mai 2026, <https://coreruleset.org/20260511/migrating-crs-3-to-4-part-7-engines/>
2. OWASP CRS: Announcing CRS v4.25 LTS, 21. März 2026, <https://coreruleset.org/20260321/announcing-crs-v4-25-lts/>
3. Linux Compatible: OWASP CRS 4.32.0 and 4.25.3, <https://www.linuxcompatible.org/story/owasp-crs-4320-and-4253-ship-sameday-fixes-for-wafbypass-redos-bugs/>. Vor dem Schreiben die Meldung des Projekts selbst nachlesen.
4. WAFFLED: Exploiting Parsing Discrepancies to Bypass Web Application Firewalls, 2025, gelesen wurde die Zusammenfassung, <https://arxiv.org/abs/2503.10846v1>
5. CNCF: Navigating the ingress-nginx retirement, 9. Juli 2026, <https://cncf.io/blog/2026/07/09/navigating-the-ingress-nginx-retirement>

---

## 6. Welcher Dienst darf welchen rufen?

*Nachgesehen am 26. Dezember 2026.*

**Was das Buch schon sagt.** `@schluessel-und-zertifikate` baut eine eigene Zertifizierungsstelle, stellt Jonas ein Client-Zertifikat aus und verlangt es in nginx und `httpd`. Verbindungen zwischen Servern kommen dort nur als Stichwort vor. `@hochschulnetz` verlangt, dass die Datenbank nur Verbindungen der Anwendung annimmt, und erklärt den Grundgedanken von Zero Trust. Es fehlt der Schritt vom **Ausweisen** zum **Dürfen**: Ein gültiges Zertifikat sagt, wer anruft. Ob er diesen Dienst benutzen darf, ist eine zweite Frage. Kubernetes kommt im Buch bisher nicht vor.

### Kern

**Das Beispiel.** Ein interner Dienst erzeugt PDF-Dateien. Die Buchhaltung braucht ihn für Rechnungen. Der Webshop steht im selben Netz und soll ihn nicht erreichen. Wird der Webshop übernommen, könnte ein Angreifer sonst Rechnungen im Namen der Firma erzeugen oder den Dienst dazu bringen, interne Adressen abzurufen (server-side request forgery, SSRF).

| Schutz | Entscheidet nach | Lücke |
|---|---|---|
| Netz: pf, Host-Firewall, NetworkPolicy | Adresse und Port | Wer an der erlaubten Adresse sitzt, darf alles. Laufen zwei Dienste auf einem Host, haben sie dieselbe Adresse |
| gemeinsames Passwort oder API-Schlüssel | Kenntnis des Geheimnisses | wandert in Konfigurationen und Protokolle, und niemand weiß, wer es alles hat |
| Client-Zertifikat, nur geprüft | „von unserer Zertifizierungsstelle“ | **jeder** eigene Dienst kommt hinein, auch der Webshop |
| Client-Zertifikat **und** Liste erlaubter Namen | Name im Zertifikat | Betrieb: ausstellen, erneuern, sperren |

Die dritte Zeile ist der Fehler, um den es geht. Ausprobiert am 26. Dezember 2026 mit nginx 1.24 und einer kleinen eigenen Zertifizierungsstelle:

| Anrufer | nur `ssl_verify_client on` | dazu Liste erlaubter Namen |
|---|---|---|
| ohne Zertifikat | 400 | 400 |
| Webshop, gültiges Zertifikat | **200** | 403 |
| Buchhaltung, gültiges Zertifikat | 200 | 200 |

Die Liste besteht aus wenigen Zeilen:

```text
map $ssl_client_s_dn $darf {
    default            0;
    "CN=buchhaltung"   1;
}
# im server-Block, nach ssl_client_certificate und ssl_verify_client on:
if ($darf = 0) { return 403; }
```

**Was auch das nicht löst:**

- Wer die *Buchhaltung* übernimmt, hat deren Schlüssel und darf alles, was sie darf. Der PDF-Dienst muss also trotzdem prüfen, welche Vorlagen und Adressen er annimmt.
- Leitet die Buchhaltung Wünsche des Webshops weiter, kommt der Webshop über den Umweg doch hinein (confused deputy).
- Das Zertifikat nennt den Dienst, nicht den Menschen dahinter.
- Endet TLS auf einem Proxy, gilt die Warnung aus `@schluessel-und-zertifikate`: Den Namen in der Kopfzeile darf nur der Proxy setzen.

**Öffentliche Zertifikate taugen dafür nicht mehr.** Let's Encrypt stellt seit dem 8. Juli 2026 keine Zertifikate mehr aus, mit denen sich ein Client ausweisen kann. Der Anlass sind Vorgaben von Google Chrome, und als Ersatz nennt Let's Encrypt eine eigene Zertifizierungsstelle [1]. Das bestätigt den Rat aus `@schluessel-und-zertifikate`.

#### In Kubernetes

Ohne weitere Regeln darf dort jeder Pod jeden anderen erreichen [2]. Zwei Ebenen ergänzen sich:

1. **NetworkPolicy** erlaubt Verbindungen zwischen Pods nach Label und Port. Sie wirkt nur, wenn das Netz-Plugin sie durchsetzt. Sonst nimmt der Cluster die Regel an, und **nichts passiert**. TLS und ein Protokoll der abgewiesenen Verbindungen gehören nicht dazu [2].
2. **Service Mesh**, zum Beispiel Istio. Es gibt jedem Dienst ein Zertifikat auf den Namen seines ServiceAccounts und erneuert es selbst. Eine `AuthorizationPolicy` legt fest, wer rufen darf [3]:

```yaml
apiVersion: security.istio.io/v1
kind: AuthorizationPolicy
metadata:
  name: pdf-nur-buchhaltung
  namespace: dienste
spec:
  selector:
    matchLabels:
      app: pdf
  action: ALLOW
  rules:
  - from:
    - source:
        principals: ["cluster.local/ns/dienste/sa/buchhaltung"]
```

Drei Fallen stehen in der Anleitung von Istio [3][4]:

- Ohne eine solche Regel ist alles erlaubt.
- Die Voreinstellung `PERMISSIVE` nimmt auch unverschlüsselte Verbindungen an. Erst `STRICT` verlangt das Zertifikat.
- Steht im Ambient-Modus ein weiterer Proxy (waypoint) im Weg, sieht das Ziel dessen Namen und nicht den des Anrufers. Die Regel gehört dann an den Waypoint.

Laufen mehrere Dienste unter demselben ServiceAccount, sind sie für das Mesh derselbe Anrufer. Jeder Dienst braucht einen eigenen.

**Wann welcher Aufwand** (Vorschlag): Bei zwei oder drei Diensten genügen Firewall und nginx mit Liste. Ein Service Mesh lohnt sich erst, wenn ohnehin ein Cluster mit vielen Diensten läuft und jemand ihn betreut.

### Platz im Buch

- **`@schluessel-und-zertifikate`**, neuer Abschnitt nach „Client-Zertifikate“: die Tabelle mit den drei Anrufern und die Liste. Das passt ohne neue Voraussetzungen.
- **`@hochschulnetz`**, bei „Drei Ebenen“ und „Zugriff nach Rolle statt nach Standort“: ein Verweis darauf.
- **`@owasp`**: Verweis bei der Zugriffskontrolle. Es ist dieselbe Frage („Darf der das?“), nur zwischen Programmen.
- **Kubernetes** hat noch keinen Platz. Es bräuchte ein eigenes Kapitel in Teil III mit einem kleinen Cluster im Labor.

### Übung und Nachweis

Auf `web` einen Dienst mit Zertifikatspflicht einrichten und Zertifikate für `buchhaltung` und `webshop` ausstellen. Erwartet sind die sechs Ergebnisse der Tabelle oben. Danach das Zertifikat der Buchhaltung sperren: Jetzt scheitert auch sie. Gegenprobe: Ein neues Zertifikat auf denselben Namen kommt wieder hinein.

### Offen

- **Entscheidung für Ralf:** Soll Kubernetes ins Buch? **Vorschlag:** zuerst nur den Teil ohne Cluster schreiben. Er ist für jeden Leser von Teil III brauchbar, und das Labor kann ihn schon.
- Die Beispiele für Kubernetes sind nicht ausgeführt, nur mit der Anleitung abgeglichen.
- Dieselbe Prüfung mit `httpd` oder `relayd` auf OpenBSD: Können sie nach dem Namen im Zertifikat entscheiden? Nicht nachgesehen.
- Erneuerung ohne Handarbeit außerhalb von Kubernetes, etwa mit einer kleinen Zertifizierungsstelle, die ACME spricht.

### Quellen

1. Let's Encrypt: Ending TLS Client Authentication Certificate Support in 2026, 14. Mai 2025, später ergänzt, <https://letsencrypt.org/2025/05/14/ending-tls-client-authentication.html>
2. Kubernetes: Network Policies (Fassung 1.33), <https://v1-33.docs.kubernetes.io/docs/concepts/services-networking/networkpolicies/>
3. Istio: Use Layer 4 security policy, <https://istio.io/latest/docs/ambient/usage/l4-policy/>
4. Istio: PeerAuthentication, <https://istio.io/docs/reference/config/security/peer_authentication>

---

## 7. Der Webproxy als Türsteher

*Nachgesehen am 26. Dezember 2026.*

**Was das Buch schon sagt.** `@hochschulnetz` stellt den vorgeschalteten Webproxy (reverse proxy) als Empfang vor und zählt auf, was dort an einer Stelle erledigt wird: TLS, Anmeldung mit zweitem Faktor, Protokolle, Begrenzung der Anfragen. `@owasp` verweist darauf. Gezeigt wird nichts davon. OAuth kommt nur in `@buero-cloud` vor, als Berechtigung für eine App, OpenID Connect gar nicht. Inhalte prüfen fehlt ganz.

Dieser Abschnitt behandelt Begrenzen, Inhalte prüfen und Anmelden. Angriffsmuster erkennen steht in Nr. 5, Programme gegenüber Programmen in Nr. 6.

### Kern

Alles läuft an einer Stelle zusammen. Deshalb gelten zwei Bedingungen für jede der drei Aufgaben:

1. **Kein Weg am Proxy vorbei.** Die Anwendung nimmt nur Verbindungen vom Proxy an.
2. **Kopfzeilen (headers) von außen sind Behauptungen.** Der Proxy muss alle überschreiben oder entfernen, denen die Anwendung glaubt. Das verlangt auch RFC 9700 [1].

Welcher Proxy: `@hochschulnetz` nennt `relayd`, nginx, HAProxy und Caddy. Die Beispiele hier laufen mit nginx, weil es im Buch schon vorkommt.

#### Anfragen begrenzen (rate limiting)

Bremst Brute Force, übereifrige Suchmaschinen und Skripte, die eine Rechnungsnummer nach der anderen ausprobieren. Gegen einen großen DDoS-Angriff hilft es nicht, denn dann ist schon die Leitung voll.

Zu entscheiden ist, **wonach gezählt wird**. Ausprobiert am 26. Dezember 2026 mit nginx 1.24, erlaubt ist eine Anfrage je Sekunde mit einem Vorrat (burst) von fünf, gestellt werden 20 auf einmal:

| Gezählt nach | Durchgelassen | Abgewiesen |
|---|---|---|
| Adresse der Verbindung | 6 | 14 |
| `X-Forwarded-For`, vom Angreifer jedes Mal neu erfunden | **20** | 0 |

- Steht noch ein Proxy davor, sehen alle Anfragen aus, als kämen sie von ihm. Dann braucht es die Kopfzeile doch, aber nur von diesem einen Absender.
- Hinter der Adresse eines Büros oder Mobilfunknetzes sitzen viele Menschen. Für die Anmeldeseite zählt man besser zusätzlich je Konto, und das kann meist nur die Anwendung.
- nginx antwortet von sich aus mit 503, also „Server überlastet“. Mit `limit_req_status 429` steht dort die richtige Auskunft, „zu viele Anfragen“.
- Zuerst messen: `limit_req_dry_run on` zählt mit, ohne abzuweisen [2].

#### Inhalte prüfen (content scanning)

Gemeint ist hier vor allem, was Fremde **hochladen**: Bewerbungen, Belege, Baupläne. Der Proxy oder die Anwendung reicht die Datei an einen Virenscanner weiter, oft über das Protokoll ICAP (Internet Content Adaptation Protocol). Freie Bausteine sind ClamAV und c-icap.

Ein Scanner findet Bekanntes. Ausprobiert am 26. Dezember 2026 mit ClamAV 1.5.5 und einer harmlosen Testdatei mit eigener Signatur:

| Datei | Ergebnis |
|---|---|
| Testdatei | gefunden |
| Testdatei im ZIP | gefunden |
| Testdatei im ZIP mit Passwort | **OK** |
| Testdatei am Ende von 110 MB Nullen | **OK** |

„OK“ heißt also auch „konnte nicht hineinsehen“. Mit `--alert-encrypted=yes` und `--alert-exceeds-max=yes` meldet ClamAV beide Fälle. Ob das Büro solche Dateien dann ablehnt, ist eine Entscheidung und gehört aufgeschrieben.

Mehr als der Scanner bringen die Regeln von OWASP für das Hochladen: nur nötige Dateiarten erlauben, den Inhalt statt der Endung prüfen, neue Namen vergeben, außerhalb des Webverzeichnisses ablegen, die Größe begrenzen, auch die entpackte [3].

Zwei Warnungen: Der Scanner öffnet fremde Dateien und ist selbst ein Ziel, deshalb gehört er in einen eigenen Container ohne Weg ins Internet. Und wer Dateien zu einem Prüfdienst im Netz hochlädt, gibt sie weiter (`@datenschutz`).

#### Anmelden mit OAuth und OpenID Connect

Die beiden Namen werden oft vermischt:

| | OAuth 2.0 | OpenID Connect (OIDC) |
|---|---|---|
| Frage | Was darf diese App in meinem Namen? | Wer ist das? |
| Ergebnis | Zugriffsschlüssel (access token) | dazu ein Ausweis (ID token) mit Kennung, Zeit und Art der Anmeldung [4] |
| Beispiel | Kalender-App liest Miras Termine | Mira meldet sich mit dem Bürokonto an der Zeiterfassung an |

OIDC baut auf OAuth auf. Für „Anmeldung davorsetzen“ braucht es OIDC. Der Ablauf: Der Proxy schickt den Browser zur zentralen Anmeldung (identity provider), dort prüfen Passwort und zweiter Faktor, und der Browser kommt mit einem Einmalcode zurück, den der Proxy gegen den Ausweis eintauscht. Die Anwendung sieht das Passwort nie.

**Gewinn:** ein zweiter Faktor auch für alte Anwendungen, die keinen können, und ein Schalter, der jemanden überall aussperrt. **Preis:** Fällt die zentrale Anmeldung aus, kommt niemand mehr hinein (`@zentrale-anmeldung` hat dazu einen Abschnitt).

Der Fehler, der alles zunichtemacht: Der Proxy meldet der Anwendung den Namen in einer Kopfzeile. Ausprobiert mit nginx. Mira ist angemeldet und schickt selbst die Zeile `X-User: chefin` mit:

| Aufbau | Die Anwendung hält Mira für |
|---|---|
| Proxy prüft die Anmeldung, setzt die Kopfzeile aber nicht selbst | **die Chefin** |
| Proxy überschreibt die Kopfzeile | Mira |
| am Proxy vorbei, ganz ohne Anmeldung | **die Chefin** |

Dass das keine Theorie ist, zeigte OAuth2 Proxy im Jahr 2026: Es glaubte in bestimmten Einstellungen einer Kopfzeile des Besuchers und ließ ihn ohne Anmeldung durch (CVE-2026-40575, Schweregrad 9,1, behoben in 7.15.2) [5].

**Werkzeuge.** Das OIDC-Modul von nginx gehört zur kostenpflichtigen Ausgabe [6]. Mit der freien nimmt man `auth_request` und ein Hilfsprogramm wie OAuth2 Proxy. Wer die zentrale Anmeldung selbst betreibt, braucht dafür noch einen Dienst wie Keycloak. Wer Microsoft 365 benutzt, hat mit Entra ID schon einen.

**Worauf beim Einrichten zu achten ist** (RFC 9700 [1]): Rücksprungadressen genau vergleichen statt mit Platzhaltern. Das Verfahren mit Einmalcode und PKCE (Proof Key for Code Exchange) benutzen. Das alte Verfahren, bei dem die App Passwörter selbst entgegennimmt, ist verboten.

**Was es nicht löst.** Der Proxy weiß, *wer* da ist. Ob diese Person Rechnung 1040 sehen darf, muss weiterhin die Anwendung prüfen.

### Platz im Buch

Der Stoff ist zu groß für den Absatz in `@hochschulnetz`. **Vorschlag:** ein eigenes Kapitel „Der Webproxy“ in Teil III nach `@fremde-eingaben`, das Nr. 5 mit aufnimmt: aufbauen, Weg daran vorbei schließen, begrenzen, Inhalte prüfen, Anmeldung davorsetzen, WAF. Nr. 6 bleibt bei `@schluessel-und-zertifikate`. `@hochschulnetz`, `@owasp` und `@zentrale-anmeldung` verweisen dann darauf.

### Übung und Nachweis

Vor den Juice Shop auf `web` kommt nginx mit OAuth2 Proxy und Keycloak in Containern:

1. 20 Anfragen auf einmal. Erwartet: ein Teil 429. Gegenprobe: normales Blättern geht.
2. Dasselbe mit erfundenem `X-Forwarded-For`. Erwartet: kein Unterschied.
3. Testdatei hochladen, offen und im ZIP mit Passwort. Erwartung vorher festlegen.
4. Ohne Anmeldung aufrufen. Erwartet: Umleitung zur Anmeldung.
5. Angemeldet eine falsche Kopfzeile mitschicken. Erwartet: der eigene Name.
6. Port 3000 am Proxy vorbei. Erwartet: `filtered`.

### Offen

- OAuth2 Proxy, Keycloak und c-icap sind nicht ausprobiert. Die Anmeldung im Versuch war nachgestellt, nur das Verhalten der Kopfzeilen ist echt.
- Was `relayd` auf OpenBSD davon kann, vor allem Begrenzen und Anmelden, ist nicht nachgesehen.
- Zu OAuth2 Proxy gibt es 2026 weitere Meldungen. Vor dem Schreiben den aktuellen Stand holen.
- Ob mit „Inhalte prüfen“ auch der ausgehende Verkehr des Büros gemeint ist. Das wäre ein anderer Proxy (forward proxy), der TLS aufbrechen muss, siehe Nr. 2.

### Quellen

1. IETF: RFC 9700, Best Current Practice for OAuth 2.0 Security, Abschnitte 2.1, 2.4, 4.1.3 und 4.13, <https://rfc-editor.org/rfc/rfc9700.html>
2. nginx: Module ngx_http_limit_req_module, <https://nginx.org/r/limit_req>
3. OWASP: File Upload Cheat Sheet, <https://cheatsheetseries.owasp.org/cheatsheets/File_Upload_Cheat_Sheet.html>
4. OpenID Foundation: How OpenID Connect Works, <https://openid.net/foundation/how-connect-works/>
5. GitLab Advisory Database: CVE-2026-40575, <https://advisories.gitlab.com/golang/github.com/oauth2-proxy/oauth2-proxy/v7/CVE-2026-40575/>
6. nginx: Module ngx_http_oidc_module, <https://nginx.org/en/docs/http/ngx_http_oidc_module.html>

---

## 8. Zonen: Wer darf die Verbindung beginnen?

*Nachgesehen am 27. Dezember 2026.*

**Was das Buch schon sagt.** `@firewalls-planen` erklärt Zonen und DMZ, plant nur, wer eine Verbindung *beginnen* darf, und verbietet der DMZ jede Verbindung ins interne Netz. `@hochschulnetz` zeigt elf Zonen mit Sprungrechner und eigener Zone für Datenbanken. Es fehlen die allgemeine Regel dahinter, der Umgang mit Ausnahmen und mehr als eine DMZ. Zwei Firewalls hintereinander haben einen Absatz, aber keine Regeln.

**Ein Beispiel steht schon im Buch.** In `@ueberwachen` hat die Sammelstelle `wacht` eine eigene Zone. Alle dürfen dort Protokolle abliefern, und von dort beginnt keine Verbindung. Das ist der zweite Ausweg unten, im Labor gebaut. Die Regel dahinter spricht das Buch noch nicht aus.

### Kern

**Die Regel:** Die vertrauenswürdigere Zone beginnt die Verbindung, die weniger vertrauenswürdige antwortet nur. Wird ein Rechner in der schwächeren Zone übernommen, hat der Angreifer keinen Weg, den er selbst öffnen kann.

| Von | Nach | Darf beginnen? |
|---|---|---|
| Technikverwaltung | Server, DMZ | ja, nur zur Verwaltung |
| LAN | DMZ | ja, nur die nötigen Dienste |
| DMZ | LAN, Technikverwaltung | nein |
| Internet | DMZ | ja, nur veröffentlichte Dienste |
| Internet, Gäste | LAN | nein |

**„Ja“ heißt nicht „alles“.** Auch in der erlaubten Richtung gilt Default Deny. Wer sich auf einem übernommenen Server mit Passwort anmeldet, verrät es dort, und wer eine Datei abholt, holt vielleicht Schadcode. Die Richtung schützt das Netz, das Ebenenmodell aus `@zentrale-anmeldung` schützt die Konten.

**Wenn die schwächere Zone etwas braucht,** in dieser Reihenfolge prüfen:

1. **Umdrehen.** Die sichere Seite holt ab. So arbeitet schon die Sicherung in `@datensicherung`: `tresor` holt, `web` hat keinen Weg zurück.
2. **Dazwischenstellen.** Eine Vermittlung steht in einer eigenen Zone, und beide Seiten verbinden sich nur mit ihr. Beispiel: eine Sammelstelle für Protokolle.
3. **Eng erlauben.** Eine Quelle, ein Ziel, ein Port, dazu Begründung, Ablaufdatum und Alarm. Beispiel: Die Webanwendung braucht ihre Datenbank. Dann steht die Datenbank in einer eigenen Zone und nicht im LAN, wie in `@hochschulnetz`.

**Für die Protokolle** gibt es beide ersten Wege. `systemd-journal-remote` kann Einträge mit `--url` selbst abholen, auf der Gegenseite läuft dafür `systemd-journal-gatewayd` [1]. Der Preis: Was zwischen zwei Abholungen geschieht, kann ein Angreifer vorher löschen. Deshalb ist für Protokolle eine eigene Zone meist besser. Die Absender schicken sofort, und von der Sammelstelle führt kein Weg weiter.

**Mehr als eine DMZ.** Stehen Webserver und Mailserver im selben Netz, erreicht der eine den anderen an der Firewall vorbei. Das BSI verlangt, eine DMZ je nach Sicherheitsniveau der Systeme weiter zu unterteilen (NET.1.1.A10). Systeme in der externen DMZ dürfen nicht auf das interne Netz zugreifen (NET.1.1.A11) [2]. Als allgemeine Regel für *alle* Zonen steht die Richtung in den gelesenen Anforderungen nicht. Das Buch sollte sie als Entwurfsgrundsatz vorstellen und nicht als Vorschrift.

### Platz im Buch

- **`@firewalls-planen`**, neuer Abschnitt nach den vier Grundsätzen: die Regel, die drei Auswege, mehrere DMZ.
- **`@ueberwachen`**: Verweis auf die Regel, sobald sie in `@firewalls-planen` steht.
- **`@hochschulnetz`**: Verweis bei Regel 11, dem Weg vom Webproxy zur Datenbank.

### Übung und Nachweis

Der Nachweis für die Protokollzone steht in `@ueberwachen`. Für `@firewalls-planen` bleibt eine Aufgabe auf Papier: in der eigenen Matrix jeden Eintrag markieren, der von unten nach oben führt, und einen der drei Auswege zuordnen.

### Offen

- Das Abholen mit `systemd-journal-remote` ist nur in der Handbuchseite nachgelesen.
- Ob das Buch zwei Firewalls hintereinander als Regelwerk zeigt.

### Quellen

1. Debian: systemd-journal-remote(8), <https://manpages.debian.org/trixie/systemd-journal-remote/systemd-journal-remote.socket.8.en.html>
2. BSI: IT-Grundschutz-Kompendium, Edition 2023, Baustein NET.1.1, <https://www.bsi.bund.de/SharedDocs/Downloads/DE/BSI/Grundschutz/IT-GS-Kompendium/XML_Kompendium_2023.xml?__blob=publicationFile&v=4>

---

## 9. Türen, Schränke, Besucher: physische Sicherheit

*Nachgesehen am 27. Dezember 2026.*

**Was das Buch schon sagt.** Wenig. `@risiken` erwähnt den Serverraum unter der Wasserleitung und die Eingangstür, `@haeufige-angriffe` den verschlossenen Schrank, `@notfall` behandelt den Stromausfall mit einer USV. Datenträger verschlüsseln und vernichten ist abgedeckt. Wer an die Geräte herankommt und was Feuer und Wasser anrichten, steht nirgends.

### Kern

Im Katalog von Grundschutz++ gehören 75 der 1.014 Anforderungen zum Gebäudemanagement [1]. Für ein Büro mit zwölf Leuten bleiben fünf Fragen:

| Frage | Einfache Maßnahme | Anforderung [1] |
|---|---|---|
| Wer kommt herein? | Besuch wird empfangen, begleitet und verabschiedet | GEB.3.2, GEB.3.3.3, SENS.8.7 |
| Wer hat einen Schlüssel? | Liste mit Ausgabe und Rückgabe, einmal im Jahr zählen | GEB.7.1, GEB.7.3 |
| Wer kommt an Server, Switch und Router? | abschließbarer Raum oder Schrank, der kein Abstellraum ist | GEB.6.2, GEB.6.3, GEB.9.7 |
| Was liegt offen herum? | Bildschirm sperren, Papier und Datenträger wegschließen | SENS.8.1, SENS.8.2, GEB.8.1 |
| Was tun Feuer, Wasser und Hitze? | Rauchmelder, kein Server unter Leitungen, Temperatur messen | GEB.10.1.2, GEB.10.2.5, GEB.10.3 |

**Was ein Fremder in fünf Minuten kann:** ein Gerät an eine freie Netzwerkdose stecken, einen Router auf Werkseinstellungen zurücksetzen, eine Sicherungsplatte mitnehmen. Gegen das Erste hilft Technik, die das Buch schon hat: ungenutzte Dosen abschalten oder ins Gästenetz legen, 802.1X (beides `@hochschulnetz`). Gegen das Zweite hilft nur der Schrank, gegen das Dritte zusätzlich Verschlüsselung.

**Oft vergessen**

- Der Reinigungsdienst hat den Generalschlüssel und ist allein im Haus.
- Der Drucker steht im Flur, und die Personalakte liegt darin.
- Vom Gehweg aus lässt sich der Bildschirm lesen (GEB.2.3 verlangt Hör- und Sehschutz).
- Fluchtwege und Brandschutz gehen vor. Eine Tür, die Einbrecher aufhält, darf niemanden einsperren.

**Kameras** sind kein harmloser Zusatz. Sie zeichnen Menschen auf, und das ist ein Fall für `@datenschutz`.

### Platz im Buch

**Vorschlag:** ein kurzes Kapitel in Teil II nach `@arbeitsplaetze`, erzählt als Rundgang mit Schlüsselbund. Größere Vorhaben bekommen in `@hochschulnetz` einen Absatz zu Technikräumen und Verteilern. In den Kalender von `@notfall` kommen „Schlüssel zählen“ und „Rauchmelder prüfen“.

### Übung und Nachweis

1. Rundgang als Fremder, mit Erlaubnis der Leitung: Wie weit kommst du, ohne dass dich jemand anspricht? Vorher aufschreiben, was du erwartest.
2. Jede freie Netzwerkdose ausprobieren. Erwartet: keine Adresse oder das Gästenetz.
3. Schlüssel zählen und mit der Liste vergleichen.
4. Nach Feierabend: Welche Bildschirme sind offen, was liegt im Drucker?

### Offen

- Brandschutz, Fluchtwege und Arbeitsstätten haben eigene Vorschriften. Sie sind nicht nachgesehen.
- Regeln für Kameras am Arbeitsplatz und an der Tür (DSGVO, Betriebsrat) sind nicht nachgesehen.
- Einbruchhemmende Türen, Tresore und Alarmanlagen: Das Buch kann Fragen für das Angebot liefern, aber keine Klassen empfehlen, solange die Normen nicht vorliegen.

### Quellen

1. BSI: Grundschutz++, Anwenderkatalog, Stand 18. Dezember 2026, <https://github.com/BSI-Bund/Stand-der-Technik-Bibliothek>

---

## 10. Dienstleister und Fernwartung

*Nachgesehen am 27. Dezember 2026.*

**Was das Buch schon sagt.** `@datenschutz` erklärt den Vertrag zur Auftragsverarbeitung, `@buero-cloud` die Fragen beim Einkaufen und Ausziehen, `@arbeitsplaetze` die Liste der Konten außer Haus. `@haeufige-angriffe` beschreibt den Umweg über den Lieferanten. `@wlan` hat eine Tabellenzeile zu Fernwartungsprogrammen, `@pf-betreiben` lässt mit `authpf` einen Techniker auf Zeit zu. `@vorgaben` sagt zur Lieferkette in NIS-2 selbst: „nur teilweise“. Es fehlt der Dienstleister als Ganzes: aussuchen, hereinlassen, beaufsichtigen, verabschieden.

### Kern

**Warum das wichtig ist.** Am 2. Juli 2021 nutzten Angreifer eine Lücke in Kaseya VSA, einem Programm, mit dem IT-Dienstleister die Rechner ihrer Kunden verwalten. Die Schadsoftware kam über genau das Werkzeug, dem die Rechner vertrauten. Sophos zählte damals über 70 betroffene Dienstleister und dahinter mehr als 350 Unternehmen [1].

| Abschnitt | Was zu klären ist |
|---|---|
| **Aussuchen** | Was darf er sehen, was verwalten? Wer arbeitet für ihn (Unterauftrag)? |
| **Vereinbaren** | Vorfälle unverzüglich melden, Meldeweg, Lücken beheben, Recht auf Prüfung, Daten zurückgeben und löschen [2] |
| **Hereinlassen** | eigenes Konto je Person, zweiter Faktor, nur die nötigen Systeme |
| **Beaufsichtigen** | jemand sieht zu, der Zugriff wird aufgezeichnet, einmal im Jahr wird die Liste geprüft |
| **Verabschieden** | Zugänge am letzten Tag sperren, Unterlagen und Passwörter übergeben |

Grundschutz++ verlangt für den letzten Punkt, die Berechtigungen bei Vertragsende unverzüglich zu deaktivieren (DLS.4.1.2) [2]. Die Geschichte vom vergessenen SSH-Schlüssel in `@schluessel-und-zertifikate` handelt davon.

**Fernwartung: vier Wege**

| Weg | Bewertung |
|---|---|
| Programm mit Zustimmung am Bildschirm | gut für einzelne Hilfe, danach beenden |
| Programm mit dauerhaftem Zugang | ein zweiter Eingang am eigenen VPN vorbei; nur mit zweitem Faktor und nur, wo es nötig ist |
| VPN in eine eigene Zone, von dort nur zu benannten Systemen | gut für regelmäßige Wartung |
| freigegebener Port im Router | nein (`@wlan`) |

Das BSI beschreibt dieselbe Richtung: Zugänge auf das Nötige beschränken und nach dem Zugriff trennen (OPS.1.2.5.A3), Mehr-Faktor-Anmeldung (A17), bei Externen zusehen und aufzeichnen (A19) [3].

**Ein Zugang, der nur auf Zuruf offen ist,** passt zum Buch: Die Zone „Wartung“ hat Regeln in einem Anker, der im Normalfall leer ist. Jonas lädt ihn, wenn der Techniker anruft, und leert ihn danach. Laufende Verbindungen muss er eigens beenden, denn pf lässt sie sonst weiterlaufen.

**Der Haken:** Ruft jemand an und sagt, er sei der Dienstleister, gilt die Rückrufregel aus `@arbeitsplaetze`.

### Platz im Buch

- **Teil II, `@arbeitsplaetze`** oder ein eigenes kurzes Kapitel: die fünf Abschnitte als Tabelle, dazu eine Vorlage mit zehn Fragen. **Vorschlag:** ein eigenes Kapitel, weil `@arbeitsplaetze` schon eines der längsten ist.
- **`@vpn`**: die Zone „Wartung“ mit Anker und Ablaufdatum.
- **`@vorgaben`**: In der Tabelle zu § 30 BSIG wird aus „nur teilweise“ ein Verweis.

### Übung und Nachweis

1. Alle Dienstleister auflisten, die ein Konto, einen Schlüssel oder ein Fernwartungsprogramm haben. Mit den Konten auf Server, Router und Cloud vergleichen. Erwartung: Mindestens einer steht nur auf einer Seite.
2. Im Labor den Anker laden: `gast` spielt den Techniker und erreicht nur `web` auf Port 22.
3. Anker leeren und Verbindungen beenden. Erwartet: Die offene Sitzung stirbt, eine neue kommt nicht zustande.

### Offen

- Der Anker für die Wartung ist nicht ausprobiert.
- Wer als Dienstleister selbst unter NIS-2 fällt und was er seinen Kunden dann schuldet, ist nicht nachgesehen.
- Aufzeichnen einer Sitzung betrifft auch den Datenschutz. Wie lange aufheben?
- Zu Kaseya gibt es spätere und höhere Zahlen. Vor dem Schreiben den Abschlussbericht suchen.

### Quellen

1. Sophos: Kaseya VSA Supply-Chain Ransomware Attack, Juli 2021, <https://www.sophos.com/de-de/blog/kaseya-vsa-supply-chain-ransomware-attack>
2. BSI: Grundschutz++, Anwenderkatalog, Stand 18. Dezember 2026, Gruppen BES.5 und DLS, <https://github.com/BSI-Bund/Stand-der-Technik-Bibliothek>
3. BSI: IT-Grundschutz-Kompendium, Edition 2023, Baustein OPS.1.2.5, Datei wie in Nr. 8

---

## 11. Container und Virtualisierung sicher betreiben

*Nachgesehen am 27. Dezember 2026.*

**Was das Buch schon sagt.** `@labor` vergleicht virtuelle Maschine und Container, rät zu Containern ohne Administratorrechte und stellt die verwundbare Anwendung in eine eigene Maschine. `@zentrale-anmeldung` ordnet den Proxmox-Host der Ebene 0 zu und legt persönliche Konten an, `@datensicherung` sichert ganze Maschinen. `@owasp` nennt Images als Teil der Lieferkette. Es fehlt der Betrieb: Woher kommen Images, wer aktualisiert sie, was darf ein Container, und von wo ist der Host erreichbar?

### Kern

**Was ein paar Schalter ändern.** Ausprobiert am 27. Dezember 2026 mit Docker 29.10 und Alpine 3.25. Podman kennt dieselben Schalter [1]:

| Im Container | Voreinstellung | Eingeschränkt |
|---|---|---|
| Benutzer | root (0) | 1000 |
| Programme verändern | geht | „Read-only file system“ |
| Besitzer einer Datei ändern | geht | „Operation not permitted“ |
| Sonderrechte (capabilities) | eine Auswahl | keine |
| nach `/tmp` schreiben | geht | geht |

Eingeschränkt heißt:

```console
$ podman run --read-only --tmpfs /tmp --cap-drop=all \
    --security-opt no-new-privileges --user 1000:1000 \
    --memory 128m --pids-limit 50 IMAGE
```

Nicht jede Anwendung startet so. Dann nimmt man einzelne Schalter zurück und schreibt auf, welche. `--privileged` hebt den Schutz fast ganz auf und ist keine Lösung.

**Sechs Regeln für Container**

1. Images nur aus bekannter Quelle und mit fester Version (SYS.1.6.A6) [2].
2. Ein Image bekommt keine Updates von selbst. Neu holen und neu starten gehört in den Updateplan aus `@schwachstellen`. Podman kann das mit `AutoUpdate=registry` übernehmen [3].
3. Keine Passwörter ins Image (SYS.1.6.A8). Podman reicht sie mit `--secret` hinein.
4. Nur die Verzeichnisse einbinden, die gebraucht werden, wenn möglich nur lesend.
5. Grenzen für Speicher und Prozesse, damit ein Container nicht alle anderen mitreißt.
6. Ports an eine bestimmte Adresse binden. Ohne Adresse lauscht der Port auf allen [1].

**Eine Falle bei der Host-Firewall.** Veröffentlicht Docker einen Port, wird der Verkehr umgeleitet, bevor ufw ihn sieht. Die Sperre in ufw wirkt dann nicht [4]. Der Nachweis von außen mit nmap findet das, der Blick in die Regeln nicht.

**Der Host.** Wer ihn übernimmt, hat alle Maschinen.

- Die Verwaltung (bei Proxmox Port 8006 und SSH) ist nur aus der Technikverwaltung erreichbar (SYS.1.5.A5) [2].
- Die eingebaute Firewall von Proxmox ist nach der Installation aus. Vor dem Einschalten eine SSH-Verbindung offen halten und die eigenen Adressen in die Gruppe `management` eintragen, sonst droht die Aussperrung aus der Geschichte in `@pf-einrichten` [5].
- Der Host selbst betreibt keine Anwendungen.
- Eine Maschine mit Karten in zwei Zonen ist eine Brücke an der Firewall vorbei (SYS.1.5.A4) [2].
- Zonen mit sehr verschiedenem Schutzbedarf auf demselben Host: eine Entscheidung, die aufgeschrieben gehört (SYS.1.5.A15) [2].

### Platz im Buch

**`@systeme-haerten`**, zwei neue Abschnitte nach „Die Host-Firewall auf Servern“. Wird das Kapitel zu lang, ein eigenes danach. `@labor` bleibt, wie es ist, und verweist darauf. Kubernetes gehört zu Nr. 6.

### Übung und Nachweis

1. Die Tabelle oben auf `web` mit Podman nachmessen.
2. Den Juice Shop so eng wie möglich starten. Welche Schalter verträgt er?
3. Einen Port einmal ohne und einmal mit Adresse veröffentlichen und beide von `admin` und `gast` aus messen.
4. Port 8006 aus LAN, Gastnetz und DMZ prüfen. Erwartet: überall `filtered`.

### Offen

- Alles mit Podman auf Debian 13 wiederholen, auch ohne Administratorrechte. Ob Podman die Host-Firewall ebenso umgeht wie Docker, ist nicht geprüft.
- Die Firewall von Proxmox ist nur nachgelesen.
- Das Labor hat keinen Zugang zum Internet. Ein Image neu zu holen, geht dort nur über die Vorlage.

### Quellen

1. Debian: podman-run(1), <https://manpages.debian.org/trixie/podman/podman-run.1.en.html>
2. BSI: IT-Grundschutz-Kompendium, Edition 2023, Bausteine SYS.1.5 und SYS.1.6, Datei wie in Nr. 8
3. Podman: podman-container.unit(5), <https://docs.podman.io/en/latest/markdown/podman-container.unit.5.html>
4. Docker: Packet filtering and firewalls, <https://docs.docker.com/engine/network/packet-filtering-firewalls/>
5. Proxmox VE: pve-firewall(8), <https://pve.proxmox.com/pve-docs/pve-firewall.8.html>
---

## 12. nftables neben pf: jedes Beispiel auch für Linux

*Nachgesehen am 27. Dezember 2026.*

**Was das Buch schon sagt.** `@systeme-haerten` zeigt nftables auf einem einzelnen Server, mit einer Tabelle „pf und nft nebeneinander“. `@host-firewalls` behandelt `ufw` und `firewalld`. Die Firewall *zwischen* den Netzen gibt es nur mit pf. Es fehlen Weiterleitung, Adressübersetzung, veröffentlichte Dienste, Sperrlisten und der Betrieb mit nftables.

### Kern

**Welche Beispiele ein Gegenstück brauchen**

| Beispiel mit pf | Kapitel | Gegenstück unter Linux |
|---|---|---|
| Regelwerk aus der Matrix | `@pf-einrichten` | Ketten `input` und `forward` mit `policy drop` |
| Makros, Tabellen | `@pf-einrichten` | `define`, `set` |
| `antispoof`, `urpf-failed` | `@pf-einrichten` | `fib saddr . iif oif missing drop` |
| `nat-to`, `rdr-to` | `@pf-einrichten` | `masquerade` oder `snat`, `dnat` |
| Regeln für IPv6 | `@pf-einrichten` | `table inet` für beide, ICMPv6 eigens erlauben |
| Protokoll über `pflog0` | `@pf-betreiben` | `log prefix`, gelesen mit `journalctl -k` |
| Zustände ansehen und beenden | `@pf-betreiben`, `@reagieren` | `conntrack -L`, `conntrack -D` |
| zu viele Verbindungen sperren | `@pf-betreiben` | `limit rate over` und ein `set` mit Ablaufzeit |
| Anker | `@pf-betreiben`, `@hochschulnetz` | eigene Ketten, `include` |
| `authpf` | `@pf-betreiben` | kein direktes Gegenstück gefunden |
| zwei Firewalls mit CARP und `pfsync` | `@pf-betreiben` | `keepalived` und `conntrackd` |
| `max-mss` im Tunnel | `@vpn` | `tcp option maxseg size set rt mtu` |
| Regelwerk „Notfall“ | `@reagieren` | zweite Datei, danach `conntrack -D` |

**Die Matrix aus `@firewalls-planen`, übersetzt:**

```text
flush ruleset
define lan  = "vio0"
define gast = "vio1"
define web  = 10.10.30.10

table inet fw {
  chain eingang_pruefen {
    type filter hook prerouting priority raw; policy accept;
    iif "lo" accept
    fib saddr . iif oif missing drop
  }
  chain input {
    type filter hook input priority filter; policy drop;
    ct state established,related accept
    iif "lo" accept
    iifname $lan ip saddr 10.10.10.0/24 ip daddr 10.10.10.1 tcp dport 22 accept
    icmp type echo-request accept
    limit rate 5/minute log prefix "gesperrt: "
  }
  chain forward {
    type filter hook forward priority filter; policy drop;
    ct state established,related accept
    iifname $lan ip saddr 10.10.10.0/24 ip daddr $web tcp dport { 22, 3000 } accept
    iifname $gast ip saddr 10.10.20.0/24 ip daddr $web tcp dport 3000 accept
    limit rate 5/minute log prefix "gesperrt: "
  }
}
```

Ausprobiert am 27. Dezember 2026 mit nftables 1.0.9 in vier Netzwerk-Namensräumen auf einem Rechner. Ohne Regeln war alles offen, danach kam die erwartete Nachweistabelle heraus:

| Von | Firewall 22 / 3000 | `admin` 22 / 3000 | `gast` 22 / 3000 | `web` 22 / 3000 |
|---|---|---|---|---|
| `admin` | open / filtered | – | filtered / filtered | open / open |
| `gast` | filtered / filtered | filtered / filtered | – | filtered / open |
| `web` | filtered / filtered | filtered / filtered | filtered / filtered | – |

**Worin sich beide unterscheiden**

1. **Reihenfolge.** Bei pf gewinnt die letzte passende Regel, außer bei `quick`. Bei nftables entscheidet die erste. Wer Regeln eins zu eins überträgt, dreht ihre Bedeutung um.
2. **`accept` gilt nur für die eigene Kette.** Eine spätere Kette am selben Haken (hook) darf das Paket noch verwerfen. `drop` gilt sofort und endgültig [1]. Im Versuch sperrte eine zweite Tabelle mit `policy drop` die erlaubte Verbindung, und eine zweite Tabelle mit `accept` öffnete nichts. Das ist wichtig, wenn Docker oder `firewalld` eigene Tabellen anlegen.
3. **Antworten.** pf merkt sich erlaubte Verbindungen und lässt Antworten durch. Bei nftables steht dafür eine Zeile mit `ct state` in jeder Kette.
4. **An die Firewall oder durch sie hindurch.** pf sieht ein weitergeleitetes Paket zweimal, einmal herein und einmal hinaus. nftables trennt nach Ziel: `input` für die Firewall selbst, `forward` für alles dazwischen.
5. **Neu laden beendet nichts.** Eine offene Verbindung lief im Versuch nach strengeren Regeln weiter, neue wurden gesperrt. Beendet werden alte Verbindungen eigens, wie bei pf.
6. **`flush ruleset` leert auch die Sperrliste.** Eine von Hand gesperrte Adresse war nach dem Neuladen wieder frei. Sperrlisten gehören in eine Datei, die mitgeladen wird.
7. **Die Rettungsleine aus `@systeme-haerten` passt hier nicht.** `nft flush ruleset` öffnet auf einer Firewall alle Wege zwischen den Netzen. Zurück geht es nur mit der vorigen Datei.

**Welches Linux?** Entschieden von Ralf am 27. Dezember 2026: Alpine Linux ist das Gegenstück zu OpenBSD, und Debian wird ebenfalls gezeigt. Ein Linux, das OpenBSD ganz entspricht, gibt es nicht (Nr. 13).

| | Alpine Linux | Debian (stable) |
|---|---|---|
| Nähe zu OpenBSD | klein, wenige Teile, Programme mit Speicherschutz übersetzt [2] | größer, dafür schon im Labor |
| Updates | rund zwei Jahre je Ausgabe, 3.25 bis 1. November 2028 [3] | Debian 13 bis 9. August 2028, danach LTS bis 30. Juni 2030 [4] |
| Pakete | `nftables` in `main`; `keepalived` in `community`, nur bis zur nächsten Ausgabe versorgt [3, 5] | `nftables`, `keepalived` und `conntrackd` alle in `main` |
| Betrieb aus dem Arbeitsspeicher | eingebaut (diskless) [2] | nur mit eigener Arbeit |
| Dienste einzäunen | OpenRC, wenige Schalter | systemd, viele Schalter |

**Umsetzung:** Die Beispiele laufen auf Alpine, weil es OpenBSD im Aufbau am nächsten kommt. Das Regelwerk ist auf Debian dasselbe. Wo sich etwas unterscheidet, stehen beide nebeneinander: Installation, Ort der Datei, Start des Dienstes, Updates. Für Debian sprechen die längere Versorgung, die Schalter von systemd aus Nr. 13 und dass das Labor es schon benutzt.

### Platz im Buch

**Vorschlag:** pf bleibt der Hauptweg. In `@pf-einrichten` und `@pf-betreiben` steht nach jedem Beispiel ein Kasten „Dasselbe mit nftables“. Den Einstieg in Ketten und Haken bekommt ein kurzer Abschnitt nach „Wie pf denkt“. `@vpn`, `@hochschulnetz` und `@reagieren` bekommen nur die Regeln, die sich unterscheiden. Die Alternative ist ein eigenes Kapitel nach `@pf-betreiben`. Es stört den Lesefluss weniger, reißt Beispiel und Gegenstück aber auseinander.

### Übung und Nachweis

1. Eine zweite Firewall `fw2` mit Alpine anlegen und `fw` ausschalten. Dieselbe Nachweistabelle muss herauskommen. Danach dasselbe Regelwerk auf Debian laden und noch einmal messen.
2. Die Zeile mit `ct state` in `forward` löschen. Was geht noch, und warum?
3. Eine zweite Tabelle mit `policy drop` laden und den Fehler nur mit `nft list ruleset` finden.

### Offen

- Kasten neben jedem Beispiel oder eigenes Kapitel.
- Der Versuch lief auf Ubuntu 24.04 und weder auf Alpine noch auf Debian. Regeln für NAT, `maxseg` und die automatische Sperre sind nur auf Schreibfehler geprüft (`nft -c`). IPv6, `keepalived` und `conntrackd` sind nicht ausprobiert.
- Ob `@glossar` und die Figuren in `@pf-einrichten` eine zweite Fassung brauchen.

### Quellen

1. nftables: Dokumentation der Anweisungen, Abschnitt „Verdict statement“, <https://git.netfilter.org/nftables/tree/doc/statements.txt>, gelesen in der Kopie bei CentOS
2. Alpine Linux: Overview, <https://wiki.alpinelinux.org/wiki/Alpine_Linux:Overview>
3. Alpine Linux: Releases, <https://alpinelinux.org/releases/>
4. Debian 13, <https://www.debian.org/releases/trixie/>
5. Alpine-Pakete: nftables, <https://pkgs.alpinelinux.org/package/v3.24/main/armv7/nftables>, und keepalived, <https://pkgs.alpinelinux.org/package/v3.24/community/x86_64/keepalived>

---

## 13. Das System unter der Firewall: was OpenBSD mitbringt und Linux dir überlässt

*Nachgesehen am 27. Dezember 2026.*

**Was das Buch schon sagt.** `@pf-einrichten` benutzt OpenBSD, begründet die Wahl aber nicht. `@systeme-haerten` nennt es „schon sparsam eingerichtet“, erwähnt AppArmor und SELinux in einer Zeile und `systemd-analyze security` in einem Satz. `pledge` und `unveil` kommen nicht vor.

### Kern

**Wie OpenBSD entsteht**

- **Ein Ganzes.** Kernel und Grundsystem (base system) gehören zusammen und werden gemeinsam aktuell gehalten [1]. pf ist ein Teil davon, ebenso OpenSSH [2]. Eine Linux-Distribution setzt Kernel, Bibliotheken und Programme aus vielen Projekten zusammen.
- **Ständige Durchsicht.** Seit 1996 liest eine Gruppe von meist sechs bis zwölf Leuten den Code Datei für Datei. Sie sucht einfache Fehler, denn aus manchem wird später eine Lücke [3].
- **Sicher ab Werk (secure by default).** Nicht benötigte Dienste sind aus [3].
- **Schutz ohne Schalter.** Speicher ist entweder beschreibbar oder ausführbar (W^X), Adressen sind zufällig verteilt, und Dienste laufen in getrennten Teilen mit wenig Rechten [2].
- **Kurze Versorgung.** Etwa alle sechs Monate erscheint eine Ausgabe [1], und nur die zwei neuesten bekommen Korrekturen [4]. Wer nicht aktualisiert, verliert den Vorteil.

**Zwei Grenzen gehören dazu.** Nachinstallierte Pakete durchlaufen diese gründliche Prüfung nicht [5]. Und eine Durchsicht findet nicht jeden Fehler.

**Programme, die sich selbst einsperren.** Mit `pledge` verspricht ein Programm, was es noch tun wird, etwa nur lesen und rechnen. Bricht es das Versprechen, beendet der Kernel es. Zurücknehmen lässt sich das Versprechen nicht [6]. Mit `unveil` nennt es die Pfade, die es braucht, und der Rest des Dateisystems ist für das Programm nicht mehr da [7]. Übernimmt ein Angreifer das Programm, steckt er im selben Käfig.

Das gilt für viele Programme des Grundsystems, aber nicht für alle. Bei der Einführung in OpenBSD 5.9 waren es 453 von 707 [8]. Auf dem Rechner eines Entwicklers liefen 2023 86 Prozent der Prozesse mit `pledge` und 39 Prozent mit `unveil` [9].

**Was du unter Linux selbst tust**

| OpenBSD | Linux | Wer kümmert sich? |
|---|---|---|
| `pledge` | seccomp: Der Kernel lässt nur bestimmte Systemaufrufe zu | das Programm oder du, über `SystemCallFilter=` in systemd |
| `unveil` | Landlock, seit Linux 5.13 [10] | das Programm; von außen `ProtectSystem=`, `ProtectHome=` |
| getrennte Rechte in Diensten | eigener Benutzer je Dienst, `CapabilityBoundingSet=`, `NoNewPrivileges=` [11] | du, je Dienst |
| – | AppArmor oder SELinux: Regeln je Programm von außen | die Distribution, soweit es Profile gibt |
| Dienste ab Werk aus | wenige Pakete, `ss -tulpn` durchsehen | du |
| `syspatch` | automatische Updates | du schaltest sie ein und prüfst sie |

**So geht es, in dieser Reihenfolge**

1. **Weniger installieren.** Was fehlt, braucht keinen Käfig.
2. **Sicherheitsupdates automatisch,** mit einem festen Termin für den Neustart, denn einen neuen Kernel gibt es erst danach.
3. **AppArmor oder SELinux eingeschaltet lassen.** Bei Debian ist AppArmor seit Version 10 ab Werk an [12].
4. **Dienste einzäunen,** zuerst die, die aus dem Netz erreichbar sind:

   ```text
   # /etc/systemd/system/DIENST.service.d/zaun.conf
   [Service]
   NoNewPrivileges=yes
   ProtectSystem=strict
   ProtectHome=yes
   PrivateTmp=yes
   PrivateDevices=yes
   ProtectKernelTunables=yes
   ProtectKernelModules=yes
   ProtectControlGroups=yes
   CapabilityBoundingSet=
   RestrictAddressFamilies=AF_INET AF_INET6 AF_UNIX
   MemoryDenyWriteExecute=yes
   SystemCallArchitectures=native
   SystemCallFilter=@system-service
   ```

   Danach den Dienst neu starten und benutzen. Was er schreiben muss, gibt `ReadWritePaths=` frei. Was er zu Recht braucht, nimmt man einzeln zurück und schreibt auf, warum.
5. **Kernel-Einstellungen mit `sysctl`,** sparsam und jede begründet. Lange Listen aus dem Netz schalten gern etwas ab, das eine Firewall braucht, zum Beispiel die Weiterleitung.
6. **Nachmessen** mit `systemd-analyze security` und mit nmap von außen.

**Ausprobiert** am 27. Dezember 2026:

- `systemd-analyze security --offline=true` (systemd 255) gab einem Dienst, der nur einen eigenen Benutzer hatte, 9.0 „UNSAFE“, mit den Zeilen oben 3.0 „OK“. Die Zahl zählt Schalter. Ob der Dienst noch läuft oder sicher ist, sagt sie nicht.
- Ein kleines Programm sperrte sich mit seccomp den Aufruf `socket` und rief ihn dann auf. Der Kernel beendete es mit „Bad system call“, ähnlich wie bei `pledge`.
- Dasselbe Programm erlaubte sich mit Landlock nur `/usr/share`. `/etc/passwd` meldete danach „Permission denied“, `/usr/share` ging noch auf.

**Der Unterschied bleibt.** Bei OpenBSD baut der Entwickler den Käfig, der das Programm kennt, und er kommt mit jedem Update mit. Unter Linux baust du ihn oft von außen, rätst, was das Programm braucht, und pflegst ihn selbst. Weggelassen wird er meist dort, wo etwas nicht auf Anhieb lief.

**Was das für Nr. 12 heißt.** Das Buch zeigt beide Wege. Die Schalter aus Schritt 4 gehören zu systemd, also zu Debian. Alpine startet Dienste mit OpenRC. Dessen `supervise-daemon` kann Benutzer, Capabilities, `no-new-privs` und `chroot` setzen, kennt laut Handbuch aber keinen Filter für Systemaufrufe und kein schreibgeschütztes Dateisystem [13]. AppArmor muss man dort selbst installieren und beim Start des Kernels einschalten [14]. Alpine ist von sich aus kleiner, Debian lässt sich mit weniger eigener Arbeit einzäunen. Auf einer Firewall mit nur SSH und nftables wiegt das wenig, auf einem Server mit vielen Diensten mehr.

### Platz im Buch

- **`@pf-einrichten`**, kurzer Abschnitt vor „Wie pf denkt“: warum OpenBSD, wie es entsteht, die zwei Grenzen.
- **`@systeme-haerten`**, neuer Abschnitt nach „Besonderheiten der Systeme“: `pledge` und `unveil`, die Tabelle, die sechs Schritte. Nr. 11 will in dasselbe Kapitel. Kommen beide, wird ein eigenes Kapitel über das Einzäunen von Diensten und Containern sinnvoll.
- **`@glossar`**: pledge, unveil, seccomp, Landlock.

### Übung und Nachweis

1. Auf `fw` mit `ps -ax -o stat,command` nachsehen, welche Prozesse mit `pledge` (`p`) und `unveil` (`U`) laufen.
2. Auf `web` einen Dienst vor und nach dem Einzäunen mit `systemd-analyze security` messen.
3. Gegenprobe: Der Dienst arbeitet noch, kann aber nicht mehr nach `/etc` schreiben.
4. Zu weit gehen: `AF_INET` streichen, den Fehler mit `journalctl -u DIENST` finden und zurücknehmen.

### Offen

- Kein echter Dienst wurde mit den Zeilen aus Schritt 4 betrieben. Auf Debian 13 und auf OpenBSD ist nichts davon ausgeführt.
- Ob Debian 13 automatische Updates schon bei der Installation einschaltet, ist nicht geprüft.
- AppArmor-Profile selbst zu schreiben, wäre ein eigenes Thema. **Vorschlag:** weglassen und nur vorhandene Profile benutzen.

### Quellen

1. OpenBSD FAQ: Introduction, <https://www.openbsd.org/faq/faq1.html>
2. OpenBSD: Innovations, <https://www.openbsd.org/innovations.html>
3. OpenBSD: Security, <https://www.openbsd.org/security.html>
4. OpenBSD FAQ: System Management, <https://www.openbsd.org/faq/faq10.html>
5. OpenBSD FAQ: Package Management, <https://www.openbsd.org/faq/faq15.html>
6. OpenBSD: pledge(2), <https://man.openbsd.org/pledge.2>
7. OpenBSD: unveil(2), <https://man.openbsd.org/unveil.2>
8. OpenBSD 5.9, <https://www.openbsd.org/59.html>
9. Alexander Bluhm: Vortrag auf der EuroBSDCon 2023, <https://www.openbsd.org/papers/eurobsdcon2023-bluhm-mitigations.pdf>
10. Linux-Kernel: Landlock, <https://docs.kernel.org/userspace-api/landlock.html>
11. Debian: systemd.exec(5), <https://manpages.debian.org/trixie/systemd/systemd.exec.5.en.html>
12. Debian 10: Release Notes, Abschnitt 2.2.2, <https://www.debian.org/releases/buster/amd64/release-notes>
13. OpenRC: supervise-daemon(8), <https://manpages.debian.org/trixie/openrc/supervise-daemon.8.en.html>
14. Alpine Linux: AppArmor, <https://wiki.alpinelinux.org/wiki/AppArmor>
---

## 14. Online verkaufen, ohne dass der Shop die Kunden kennt

*Nachgesehen am 27. Dezember 2026.*

**Was das Buch schon sagt.** `@datenschutz` erklärt Zweckbindung, Datenminimierung, Pseudonymisierung und Aufbewahrungsfristen, allerdings am Beispiel eines Planungsbüros. `@owasp` greift einen Webshop an, `@nichts-zu-holen` betrachtet das Kundenkonto aus Sicht der Kunden. Es fehlt der Entwurf: Wie baut man einen Shop, bei dem ein Einbruch wenig verrät und das Geschäft trotzdem läuft?

### Kern

**Die Ausgangsidee von Ralf.** Der Shop stellt nur abstrakte Fragen wie „Darf ich an diesen Kunden verkaufen?“ und gibt Aufträge wie „Verkaufe diesen Artikel“. Namen, Anschriften und Geld kennt nur ein System dahinter. Beide benutzen verschiedene Kennungen für denselben Kunden.

Das trägt. Es verbindet drei bekannte Grundsätze: Daten trennen, Antworten statt Daten geben, für jeden Zweck eine eigene Kennung. Wer die Datenbank des Shops stiehlt, findet Kennungen, Artikel und Beträge.

**Wer weiß was?**

| System | Kennt | Kennt nicht |
|---|---|---|
| Shop | eigene Kennung, Artikel, Preis, Stand der Bestellung | Name, Anschrift, Geburtsdatum, Karte |
| Kundendienst (Tresor) | Name, Anschrift, Geburtsdatum, Zuordnung der Kennungen | Kartennummer, angesehene Artikel |
| Zahlungsdienst | Karte, Betrag, Zahlungsnummer | Inhalt des Warenkorbs |
| Versand | Anschrift und Paketnummer, nur bis zur Zustellung | Geburtsdatum, Zahlung |
| Buchhaltung | Rechnung mit Name und Anschrift | Passwort, Karte |

**Weitere Bausteine**

| Baustein | Was er bringt | Was er kostet |
|---|---|---|
| **Bezahlseite des Zahlungsdienstes.** Der Shop bekommt nur ein Ersatzzeichen (token) | Kartennummern berühren den Shop nie | Abhängigkeit vom Anbieter |
| **Eigene Kennung je System** | zwei gestohlene Datenbanken lassen sich nicht über die Kennung verbinden | jemand muss übersetzen |
| **Antworten statt Daten:** „ab 18: ja“ statt Geburtsdatum | der Shop braucht den Wert nicht | jede neue Frage muss entworfen werden |
| **Eigener Anmeldedienst** (OpenID Connect, Nr. 7) | der Shop sieht keine Passwörter | fällt er aus, kommt niemand ins Konto |
| **Felder verschlüsseln,** Schlüssel außerhalb der Datenbank | eine gestohlene Sicherung nützt wenig | Suchen und Sortieren wird schwer |
| **Enge Rechte je Dienst** (Nr. 6), Obergrenzen, Protokoll | Massenabfragen fallen auf und werden gebremst | Grenzen müssen zum Geschäft passen |
| **Gastbestellung und Löschfristen** | was nicht da ist, kann niemand stehlen | weniger Daten für Werbung |

**Wie es beweglich bleibt.** Das Geschäft braucht selten Daten und meistens Antworten. Eine neue Frage („Hat der Kunde schon einmal bestellt?“) ist eine neue, benannte Schnittstelle mit eigenem Recht. Eine Abfrage „gib mir den ganzen Kunden“ gibt es nicht. Auswertungen laufen mit einer eigenen Kennung und ohne Namen. Der Kundendienst am Telefon öffnet einen einzelnen Kunden, mit Grund und Protokoll.

**Eine Bestellung, Schritt für Schritt**

1. Der Kunde meldet sich beim Anmeldedienst an oder bestellt als Gast. Der Shop bekommt eine Kennung.
2. Der Shop fragt: „Darf 7f3a… Wein kaufen?“ Antwort: ja oder nein, ohne Grund.
3. Die Anschrift gibt der Kunde auf einer Seite des Kundendienstes ein, bezahlt wird beim Zahlungsdienst.
4. Der Shop meldet Kennung, Artikel und Zahlungsnummer. Der Kundendienst prüft die Zahlung **selbst** beim Zahlungsdienst und glaubt nicht dem Shop.
5. Versand und Buchhaltung bekommen ihren Teil vom Kundendienst und nie vom Shop.

**Ausprobiert** am 27. Dezember 2026 mit einem kleinen Modell in Python und SQLite, drei erfundene Kunden:

- In der Datenbankdatei des Shops stand kein Name, keine Mailadresse und keine Anschrift.
- Shop und Versand hatten für dieselben Kunden keine gemeinsame Kennung.
- Eine Falle: Nimmt man als Kennung den Hashwert der Mailadresse, war die Adresse nach 15 Versuchen erraten. Kennungen müssen zufällig sein oder mit einem geheimen Schlüssel berechnet werden, der nicht im Shop liegt.
- Eine Obergrenze je Kunde wies von 20 Fragen zu *einem* Kunden 16 ab. Je eine Frage zu *allen* Kunden ging durch. Es braucht also auch eine Grenze über alle Kunden zusammen.

#### Was auch das nicht löst

- **Der übernommene Shop sieht zu.** Fremder Code auf der Seite kann mitlesen, was Kunden dort eintippen, oder sie auf eine falsche Bezahlseite schicken. Deshalb kommen Anschrift und Karte auf eigene Seiten unter eigener Adresse.
- **Der Shop darf fragen.** Wer ihn übernimmt, stellt dieselben Fragen und löst Bestellungen aus. OWASP führt beides als eigene Risiken: fehlende Prüfung, wem ein Datensatz gehört (API1), und ungebremster Zugriff auf Geschäftsabläufe (API6) [1].
- **Der Tresor wird zum lohnendsten Ziel** und zum Punkt, an dem alles hängt. Er braucht die meiste Pflege, eine Sicherung und einen Plan für den Ausfall.
- **Kennungen sind keine Anonymität.** Solange das Unternehmen die Zuordnung hat, bleiben die Daten im Shop für das Unternehmen personenbezogen. So entschied es der EuGH 2025 [2]. Auskunft, Löschung und die Meldung von Pannen gelten auch für den Shop. Die DSGVO nennt Pseudonymisierung als Schutzmaßnahme (Art. 25 und 32) und nicht als Ausweg [3].
- **Ein automatisches Nein** kann unter Art. 22 DSGVO fallen, wenn es den Kunden erheblich beeinträchtigt [3]. Beispiel: eine Bonitätsprüfung ohne Menschen. Dann braucht es einen Weg, eine Person zu erreichen.

#### Vorschriften, die den Entwurf bestimmen

- **Karten.** Auch mit fremder Bezahlseite bleiben Pflichten nach PCI DSS, dem Regelwerk der Kartenfirmen. Ist das Bezahlformular eingebettet (iframe), muss der Händler zusätzlich bestätigen, dass seine Seite nicht für Angriffe über Skripte anfällig ist. Leitet er zum Zahlungsdienst weiter, entfällt diese Bestätigung [4]. Für den Fragebogen SAQ A sind außerdem regelmäßige Schwachstellenscans vorgesehen [5]. Was genau einzureichen ist, sagt die Bank oder der Zahlungsdienst. **Weiterleiten ist für kleine Shops der einfachere Weg.**
- **Gastbestellung.** Die deutschen Datenschutzbehörden verlangen sie grundsätzlich, auch neben einem Kundenkonto. Zahlungsmittel zu speichern, braucht eine Einwilligung [6]. Der Europäische Datenschutzausschuss hatte Empfehlungen dazu bis Februar 2026 zur Anhörung gestellt [7].
- **Aufbewahren gegen Löschen.** Rechnungen bleiben acht Jahre, gerechnet ab Ende des Kalenderjahres [8]. Das gilt für die Rechnung in der Buchhaltung und nicht für das Kundenkonto. Die Trennung hilft hier: Der Tresor löscht den Kunden, die Buchhaltung behält die gesperrte Rechnung, und dem Shop bleibt eine Kennung ohne Gegenstück.

#### Im Netz

Shop und Tresor stehen in getrennten Zonen. Fragt der Shop den Tresor, beginnt die schwächere Zone die Verbindung. Das ist der Fall 3 aus Nr. 8: eine Quelle, ein Ziel, ein Port, Alarm. Bestellungen lassen sich dagegen umdrehen: Der Shop legt sie ab, das System dahinter holt sie. Nur Fragen, auf die der Kunde wartet, brauchen den direkten Weg.

**Für einen kleinen Shop** lohnt der volle Aufbau selten, und fertige Shop-Programme speichern Kunden meist selbst. Drei Schritte bringen dort am meisten: zur Bezahlseite des Zahlungsdienstes weiterleiten, Gastbestellung anbieten, Anschriften nach dem Versand aus dem Shop löschen und die Rechnung getrennt aufheben.

### Platz im Buch

**Vorschlag:** neues Kapitel in Teil III nach `@fremde-eingaben`, nach dem Webproxy aus Nr. 5 und 7. Es ist ein Entwurfskapitel und setzt Nr. 6 und Nr. 8 voraus. Die drei Schritte für kleine Shops passen zusätzlich als Kasten in `@buero-cloud`.

### Übung und Nachweis

1. Für einen erfundenen Shop die Tabelle „Wer weiß was?“ ausfüllen. In jeder Zeile einen Eintrag streichen.
2. Das kleine Modell auf `web` und einer zweiten Maschine laufen lassen. Die Datenbank des Shops kopieren und nach Namen durchsuchen. Erwartet: nichts.
3. Als übernommener Shop alle Kennungen abfragen. Ab welcher Anfrage bremst der Tresor, und wer bekommt den Alarm?
4. Einen Kunden löschen. Was bleibt wo übrig, und warum darf es bleiben?

### Offen

- Kapitel oder nur ein Abschnitt? Ein Shop kommt im Büro des Buches bisher nicht vor. Es bräuchte ein zweites Beispiel.
- Das Modell ist ein Skript ohne Netz, Zertifikate und echten Zahlungsdienst. Kein Shop-Programm wurde ausprobiert, und wie leicht sich Anschriften dort löschen lassen, ist nicht geprüft.
- Kein Anwalt hat die rechtlichen Teile gelesen. Nicht behandelt: Pflichtangaben im Shop, Widerruf, Marktplätze, Kauf auf Rechnung und Altersprüfung.
- Der Digital Omnibus der EU könnte die DSGVO ändern (siehe `@datenschutz`). Vor dem Schreiben neu nachsehen, ebenso den Stand von [7].

### Quellen

1. OWASP: API Security Top 10 2023, <https://owasp.org/www-project-api-security/>
2. EuGH, Urteil vom 4. September 2025, C-413/23 P, Rn. 76 bis 86, <https://eur-lex.europa.eu/legal-content/DE/TXT/?uri=CELEX:62023CJ0413>. Es erging zur Verordnung 2018/1725 für die Organe der EU, die denselben Begriff verwendet
3. DSGVO, Art. 4 Nr. 5, Art. 22, 25 und 32, <https://eur-lex.europa.eu/legal-content/DE/TXT/?uri=CELEX:32016R0679>
4. PCI Security Standards Council: FAQ 1588, <https://www.pcisecuritystandards.org/faqs/1588/>
5. Adyen: SAQ A eligibility, <https://docs.adyen.com/development-resources/pci-dss-compliance-guide/saq-a-eligibility>
6. Datenschutzkonferenz: Datenminimierung im Online-Handel, Beschluss vom 24. März 2022, <https://www.datenschutzkonferenz-online.de/media/dskb/20222604_beschluss_datenminimierung_onlinehandel.pdf>
7. Europäischer Datenschutzausschuss: Recommendations 2/2025, <https://www.edpb.europa.eu/our-work-tools/documents/public-consultations/2025/recommendations-22025-legal-basis-requiring_en>
8. § 147 AO, <https://www.gesetze-im-internet.de/ao_1977/__147.html>; § 14b UStG, <https://www.gesetze-im-internet.de/ustg_1980/__14b.html>
---

## 16. Netzzonen planen: was trennen, und warum?

*Nachgesehen am 27. Dezember 2026.*

**Was das Buch schon sagt.** `@firewalls-planen` fragt „Was passiert, wenn dieses Gerät übernommen wird?“, schlägt fünf Zonen für ein kleines Büro vor und rät, mit wenigen zu beginnen. `@hochschulnetz` ordnet zuerst Daten und Anwendungen nach Schutzbedarf und leitet daraus elf Zonen ab. `@wlan` trennt Gäste und Geräte ohne Updates. Es fehlt der Weg dazwischen: Nach welchen Merkmalen trennt man, in welcher Reihenfolge, und wann lohnt eine weitere Zone nicht mehr?

**Eigenes Thema oder Teil von Nr. 8?** Eigenes. Hier geht es darum, *welche* Zonen es gibt. Nr. 8 sagt danach, wer zwischen ihnen eine Verbindung beginnen darf. Im Buch stehen beide nacheinander.

### Kern

**Wozu überhaupt trennen?** Eine Zone verhindert den Einbruch nicht. Sie begrenzt, wie weit er kommt, und an der Grenze sieht man ihn. Im selben Netz geht der Verkehr an der Firewall vorbei.

**Sechs Fragen an jedes Gerät**

| Frage | Trennen, wenn … | Beispiel im Büro |
|---|---|---|
| **Wer erreicht es?** | es aus dem Internet erreichbar ist | Webserver in die DMZ |
| **Wie schlimm wäre es?** | der Schutzbedarf deutlich höher ist als beim Rest | Personalakten |
| **Wer verwaltet es?** | jemand anderes darüber bestimmt | Geräte der Gäste, Anlage des Heizungsbauers |
| **Bekommt es Updates?** | nein, oder nicht mehr | Kamera, alter Messrechner |
| **Was öffnet es?** | es andere Systeme steuert | Proxmox, Switches, zentrale Anmeldung |
| **Was muss einen Einbruch überleben?** | man es danach braucht | Datensicherung, Protokolle |

Gleiche Antworten: eine Zone. Verschiedene Antworten: prüfen, ob eine Grenze lohnt. Die letzten beiden Fragen werden am häufigsten vergessen und bringen am meisten.

**Was das BSI verlangt.** Das Kompendium nennt als Mindestmaß internes Netz, DMZ und Außenanbindung (NET.1.1.A4). Arbeitsplätze und Server gehören in verschiedene Segmente, Gäste in ein eigenes (A5). In einem Segment stehen nur Geräte mit ähnlichem Sicherheitsniveau (A6). Verwaltung soll getrennt sein (A21), und unterschiedlicher Schutzbedarf auch. Geht das nicht, zählt der höchste im Segment (A23) [1]. Grundschutz++ nennt dazu eigens Management-Netz (ARCH.2.2.7), Testumgebung (ARCH.2.2.8) und Drucker (ARCH.2.2.10). Die Trennung bis auf das einzelne Gerät (Mikrosegmentierung, ARCH.2.3) steht dort nur für erhöhten Schutz [2].

**Der Weg in sieben Schritten**

1. **Liste.** Alle Geräte aus dem Bestandsverzeichnis (`@nmap`), dazu Cloud-Dienste und Fernzugänge.
2. **Sechs Fragen** je Gerät beantworten.
3. **Gruppen bilden** und benennen, nach der Aufgabe und nicht nach dem Stockwerk.
4. **Wege sammeln.** Wer muss mit wem reden? Zwei Gruppen, die ständig alles miteinander austauschen, sind vielleicht eine.
5. **Einbruch durchspielen.** Je Gruppe ein Gerät als übernommen annehmen und den Wegen folgen, auch über mehrere Stationen.
6. **Teilen oder zusammenlegen,** bis kein einzelner Einbruch das Büro lahmlegt und jemand die Regeln noch pflegen kann.
7. **Festhalten:** je Zone Zweck, Zuständige, was hineindarf und warum es sie gibt. Danach Matrix und Nachweis wie in `@firewalls-planen`.

**Durchgerechnet** am 28. Dezember 2026 mit einem kleinen Skript für ein erfundenes Büro mit 27 Geräten: zwölf Arbeitsplätze, ein Rechner für die Administration, Dateiserver, Datensicherung, Sammelstelle für Protokolle, zwei Drucker, drei Kameras, Webserver, fünf Geräte von Gästen. Alle außer den Gästen liefern Protokolle ab, und die Administration erreicht auch die Arbeitsplätze. Gezählt sind die Geräte, die von einem übernommenen aus erreichbar sind, notfalls über mehrere Stationen:

| Aufteilung | Felder der Matrix | von einer Kamera | vom Webserver | von einem Arbeitsplatz | Sicherung vom Arbeitsplatz erreichbar? |
|---|---|---|---|---|---|
| ein Netz für alles | 0 | 26 | 26 | 26 | ja |
| nur Gäste getrennt | 2 | 21 | 21 | 21 | ja |
| fünf Zonen wie in `@firewalls-planen` | 20 | 8 | 3 | 21 | **ja** |
| sieben: dazu Administration und Datensicherung | 42 | 6 | 2 | 19 | **nein** |
| **acht: dazu Protokolle** | 56 | 5 | 1 | 19 | nein |
| neun: dazu Drucker und Kameras getrennt | 72 | 3 | 1 | 16 | nein |

- Das Gastnetz allein hilft gegen Gäste und gegen sonst nichts.
- Fünf Zonen halten den Arbeitsplatz nicht auf, und dort beginnt der Angriff mit dem Mailanhang. Der Rechner für die Administration steht im selben Netz, und die Sicherung steht bei den Servern.
- Zwei weitere Zonen nehmen dem Angreifer die Datensicherung. Die Zahl der Geräte sinkt kaum, der Schaden sehr.
- Die achte Zone schließt eine Brücke. Steht die Sammelstelle bei den Servern, führt der Weg der Protokolle vom Webserver und von den Kameras bis zum Dateiserver. In der eigenen Zone endet er dort, denn von ihr beginnt keine Verbindung.
- Drucker und Kameras zu trennen, bringt wenig und kostet 16 weitere Felder. **Hier würde das Büro aufhören,** solange niemand Personal und Finanzen im Haus bearbeitet.
- Der Rechner der Administration bleibt der gefährlichste: Von ihm aus sind in acht Zonen 21 der 26 anderen Geräte erreichbar, alle außer denen der Gäste.

Die Rechnung nimmt an, dass jeder erlaubte Weg zur Übernahme genügt. Das ist absichtlich zu streng. Sie zeigt Unterschiede zwischen Plänen und keine Wahrscheinlichkeiten.

**Die Variante mit Personal und Finanzen.** Wer Gehälter, Personalakten und Zahlungen im Haus bearbeitet, bekommt bei Frage 2 eine andere Antwort als am übrigen Arbeitsplatz. Dafür lohnt eine neunte Zone, eine andere als die in der letzten Zeile der Tabelle:

- **Hinein** gehören die Rechner von Personal und Finanzen und ihre Daten auf einem eigenen Server, mindestens auf einer eigenen virtuellen Maschine.
- **Hinein verbinden** dürfen sich nur Administration und Datensicherung. Protokolle liefert die Zone selbst ab. Arbeitsplätze, Gäste, Geräte und DMZ dürfen es nicht.
- **Hinaus** geht nur, was die Arbeit braucht: Bank, Finanzamt, Lohnabrechnung. Gedruckt wird auf einem eigenen Drucker in der Zone.

Der Gewinn liegt vor allem im Schutz vor den Nachbarn. Durchgerechnet am 28. Dezember 2026 mit demselben Modell, ergänzt um einen Server für die Gehälter (28 Geräte, zwei der zwölf Arbeitsplätze gehören zu Personal und Finanzen):

| Aufteilung | Felder der Matrix | von einem gewöhnlichen Arbeitsplatz | Gehälter von dort erreichbar? |
|---|---|---|---|
| acht Zonen | 56 | 20 | **ja** |
| neun: dazu Personal und Finanzen | 72 | 17 | **nein** |

Was die Zone nicht löst:

- **Die Administration** kommt weiter an alles heran. Dagegen hilft Verschlüsselung mit einem Schlüssel, den sie nicht hat, oder wenigstens ein Protokoll, das jemand anderes prüft. Ihr Rechner muss mindestens so gut geschützt sein wie diese Zone.
- **Die Datensicherung** enthält jetzt auch Gehälter. Dieser Teil braucht einen eigenen Schlüssel und eigene Rechte für die Wiederherstellung.
- **Gemeinsame Dienste** wie Dateiserver, Drucker oder zentrale Anmeldung können zur Brücke werden. Wer die zentrale Anmeldung übernimmt, meldet sich in der Zone einfach an.
- **Anhänge von Fremden** sind hier Alltag: Bewerbungen und Rechnungen. Man öffnet sie außerhalb der Zone oder in einer abgeschotteten Ansicht.
- **Gestohlene Passwörter** funktionieren von überall, wenn Lohn oder Bank in der Cloud liegen. Dafür braucht es den zweiten Faktor.
- **Personal gegen Finanzen** ist eine Frage der Zugriffsrechte. Zwei Zonen lohnen erst bei verschiedenen Leuten und Systemen.

Ein sehr kleines Büro beginnt mit einem eigenen Rechner und einer verschlüsselten Ablage.

**Wann eine Zone mehr schadet als nützt**

- Niemand pflegt ihre Regeln. Nach einem Jahr steht dort „alles erlaubt“.
- Zwischen ihr und der Nachbarzone ist ohnehin fast alles offen.
- Ein Gerät steht mit zwei Anschlüssen in beiden Zonen und überbrückt sie.
- Der Name der Zone beruhigt, aber keiner hat nachgemessen.

Dann helfen oft einfachere Mittel: die Firewall auf dem Gerät selbst (`@host-firewalls`), Geräte im WLAN voneinander trennen (`@wlan`) oder den Dienst abschalten.

**Vier Denkfehler,** angelehnt an die Liste der australischen Behörde ASD [3]:

1. Der Plan ist nicht das Netz. Die Leitung des Dienstleisters und das Testgerät stehen nicht darin.
2. „Er ist im LAN, also darf er“ ist kein Grund. Die Zone ersetzt keine Anmeldung.
3. Die gemeinsame Administration verbindet alles, was man getrennt hat. Sie ist selbst eine Zone, und zwar die wichtigste.
4. Ein erlaubter Weg ist kein sicherer Weg. Er ist der Teil, den man überwachen muss.

**VLAN oder eigenes Kabel?** Für ein Büro genügen VLANs, wenn die Switches richtig eingestellt sind (`@hochschulnetz`). Bei sehr hohem Schutzbedarf rät das BSI davon ab (NET.1.1.A36) [1]. Auch ein Proxmox-Host, auf dem alle Zonen liegen, ist eine gemeinsame Stelle, siehe Nr. 11.

**Einführen, ohne den Betrieb zu stoppen.** Mit der Zone beginnen, die am meisten bringt und am wenigsten stört: Gäste, dann Geräte ohne Updates, dann Datensicherung und Administration, zuletzt Server und Arbeitsplätze. Vor jedem Umzug mitschneiden, wer mit dem Gerät spricht. ASD nennt alte und aus dem Internet erreichbare Systeme als frühe Kandidaten [4].

**Ein Beispiel aus dem Buch:** `wacht` in `@ueberwachen`. Frage 6 trifft zu, denn Protokolle braucht man nach dem Einbruch. Deshalb hat die Sammelstelle eine eigene Zone, obwohl dort nur ein Rechner steht.

### Platz im Buch

- **`@firewalls-planen`**, Ausbau von „Schritt 1: Zonen festlegen“: die sechs Fragen, das Durchspielen, die Tabelle. Danach folgt Nr. 8. Wird das Kapitel zu lang, werden beide zusammen ein eigenes Kapitel davor.
- **Acht Zonen statt fünf.** Entschieden von Ralf am 28. Dezember 2026: Das Buch empfiehlt dem kleinen Büro acht Zonen, nämlich Administration, Geräte, Server, Datensicherung, DMZ, Arbeitsplätze, Gäste und Protokolle. Die Tabelle bekommt drei Zeilen dazu, Administration, Datensicherung und Protokolle, mit dem Hinweis, dass man mit weniger anfangen darf. Die Administration darf die Arbeitsplätze erreichen.
- **Eine neunte Zone** für Büros, die Personal und Finanzen im Haus bearbeiten. Ein Bild vergleicht beide Aufteilungen; der Entwurf ist gezeichnet. Die Zone der IT heißt „Administration“, weil man bei „Verwaltung“ an Personal und Finanzen denkt.
- **`@wlan`** (Teil II): ein Kasten mit den sechs Fragen in Kurzform für Büros, deren Router nur ein Gastnetz kann.
- **`@hochschulnetz`**: nur ein Verweis.

### Übung und Nachweis

1. Die sechs Fragen für zehn eigene Geräte beantworten und Gruppen bilden.
2. Einbruch durchspielen: Papier, ein roter Punkt auf einem Arbeitsplatz, dann jedem erlaubten Weg folgen. Wo liegt die Datensicherung?
3. Eine Zone streichen und eine hinzufügen. Was ändert sich am Ergebnis, was am Aufwand?
4. Im Labor nachmessen: von `gast` und `web` aus mit nmap alle Netze prüfen und mit dem Plan vergleichen.

### Offen

- Die Rechnung ist ein Modell. Die Zahlen gelten für dieses erfundene Büro und diese Wege.
- Das Labor hat bisher eine Zone für Protokolle, aber keine für Administration oder Datensicherung. Ob es sie bekommt, hängt an `@labor` und `@datensicherung`.
- Trennung ohne Zonen, bei der jeder Zugriff einzeln geprüft wird (Zero Trust), bleibt bei `@hochschulnetz` und Nr. 6.
- Netze für Maschinen und Anlagen (OT) haben mit IEC 62443 eine eigene Norm für Zonen. Sie ist nicht frei zugänglich und wurde nicht gelesen.


### Quellen

1. BSI: IT-Grundschutz-Kompendium, Edition 2023, Baustein NET.1.1, Datei wie in Nr. 8
2. BSI: Grundschutz++, Katalog, Praktik ARCH.2 Netzdesign, <https://www.bsi.bund.de/dok/grundschutz-plus-plus>
3. ASD: Network segmentation and segregation, Anti-patterns, <https://www.cyber.gov.au/business-government/protecting-devices-systems/hardening-systems-applications/network-hardening/network-segmentation-and-segregation-anti-patterns>
4. ASD: Network segmentation and segregation, Overview, 17. September 2026, <https://www.cyber.gov.au/business-government/protecting-devices-systems/hardening-systems-applications/network-hardening/network-segmentation-and-segregation-overview>
