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
| 1 | DNSSEC | im Buch | `@pf-einrichten`, `@arbeitsplaetze` und `@reagieren` |
| 2 | Filter gegen Werbung und Tracking | im Buch | `@dein-telefon`, `@andere-wissen`, `@wlan` und `@pf-einrichten` |
| 3 | E-Mail: Anbieter und Transport | im Buch | `@andere-wissen`, `@buero-cloud` und `@arbeitsplaetze` |
| 4 | Alternativen aus der EU | im Buch | `@buero-cloud` und `@andere-wissen` |
| 5 | Web Application Firewall | im Buch | Kapitel `@webproxy` |
| 6 | Welcher Dienst darf welchen rufen? | im Buch | `@schluessel-und-zertifikate` und Kapitel `@kubernetes` |
| 7 | Der Webproxy als Türsteher | im Buch | Kapitel `@webproxy` |
| 8 | Zonen: Wer darf die Verbindung beginnen? | im Buch | `@firewalls-planen`, Verweise in `@ueberwachen` und `@hochschulnetz` |
| 9 | Physische Sicherheit | im Buch | Kapitel `@besuch-und-dienstleister`, dazu `@hochschulnetz` |
| 10 | Dienstleister und Fernwartung | im Buch | Kapitel `@besuch-und-dienstleister`, dazu `@vpn` |
| 11 | Container und Virtualisierung | im Buch | Kapitel `@dienste-einsperren` |
| 12 | [nftables neben pf](#12-nftables-neben-pf-jedes-beispiel-auch-für-linux) | ausgearbeitet | Teil III: `@pf-einrichten` und `@pf-betreiben` |
| 13 | Das System unter der Firewall | im Buch | Kapitel `@dienste-einsperren`, dazu `@pf-einrichten` |
| 14 | [Online verkaufen, ohne dass der Shop die Kunden kennt](#14-online-verkaufen-ohne-dass-der-shop-die-kunden-kennt) | ausgearbeitet | Teil III: neues Kapitel nach dem Webproxy (Nr. 5 und 7) |
| 15 | Fremde Eingaben: prüfen, umwandeln, bereinigen | im Buch | Teil III: Kapitel `@fremde-eingaben` |
| 16 | Netzzonen planen | im Buch | `@firewalls-planen` und `@wlan` |

Alle Themen kommen ins Buch, das ist seit dem 28. Dezember 2026 entschieden, auch die zehn aus dem Eingang. Ein neues Kapitel bekommt außerdem der Entwurf eines Onlineshops (Nr. 14). Alles andere kommt in vorhandene Kapitel. nftables (Nr. 12) steht dort als Kasten neben jedem Beispiel für pf.

**Reihenfolge:** 12, 14, zuletzt der Eingang.

## Eingang

Aus dem Vergleich mit den Katalogen des BSI vom 27. Dezember 2026. Die ersten fünf fehlen im Buch oder sind dort dünn:

- **Änderungen und Tests jenseits der Firewall.** Der Ablauf aus `@pf-betreiben` für alle Server: Testumgebung, Freigabe, Rückweg, Eintrag ins Protokoll. Platz: `@systeme-haerten`.
- **Menschen kommen, wechseln, gehen.** Eine Prüfliste für den ersten Tag, den Wechsel der Aufgabe und den letzten Tag. Das Ausscheiden steht verteilt in `@wlan`, `@arbeitsplaetze`, `@buero-cloud` und `@schluessel-und-zertifikate`, der Anfang fehlt. Platz: `@arbeitsplaetze`.
- **Switches und andere Netzgeräte.** Verwaltung, Updates, ungenutzte Anschlüsse, DHCP Snooping und Dynamic ARP Inspection, die in `@haeufige-angriffe` nur genannt werden. Platz: `@hochschulnetz`.
- **Arbeiten zu Hause und auf Reisen, fremde USB-Sticks.** Mithören, Mitlesen, Papier unterwegs, Grenzkontrollen, der gefundene Stick. Platz: `@arbeitsplaetze`.
- **Telefonieren über das Internet (VoIP).** Eigenes Netz für Telefone, Zugangsdaten der Anlage, teure Anrufe auf fremde Rechnung. Platz: `@wlan` oder `@hochschulnetz`.

Diese fünf wurden am 24. Dezember 2026 zuerst weggelassen. Seit dem 28. Dezember kommen auch sie ins Buch, jeweils kurz:

- **Sicher programmieren,** nur ein kurzes Kapitel für eigene Skripte: Geheimnisse, fremde Bausteine, Updates. Der Umgang mit fremden Eingaben steht schon in `@fremde-eingaben`.
- **Rollen und eine Leitlinie auf einer Seite:** Wer ist für Sicherheit zuständig, und was hat die Leitung beschlossen? Ohne Zertifizierung.
- **Gemietete Server in der Cloud:** Firewallregeln und Rechte beim Anbieter. `@buero-cloud` behandelt nur fertige Dienste.
- **Köder (honeypots):** ein Konto oder eine Adresse, die niemand benutzt. Jeder Zugriff ist ein Alarm.
- **Industrie- und Gebäudetechnik (OT),** eine Seite: warum sie anders ist und in eine eigene Zone gehört.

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
| **Enge Rechte je Dienst** (`@schluessel-und-zertifikate`), Obergrenzen, Protokoll | Massenabfragen fallen auf und werden gebremst | Grenzen müssen zum Geschäft passen |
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

Shop und Tresor stehen in getrennten Zonen. Fragt der Shop den Tresor, beginnt die schwächere Zone die Verbindung. Das ist der Fall 3 aus Abschnitt „Wer darf die Verbindung beginnen?“ (`@firewalls-planen`): eine Quelle, ein Ziel, ein Port, Alarm. Bestellungen lassen sich dagegen umdrehen: Der Shop legt sie ab, das System dahinter holt sie. Nur Fragen, auf die der Kunde wartet, brauchen den direkten Weg.

**Für einen kleinen Shop** lohnt der volle Aufbau selten, und fertige Shop-Programme speichern Kunden meist selbst. Drei Schritte bringen dort am meisten: zur Bezahlseite des Zahlungsdienstes weiterleiten, Gastbestellung anbieten, Anschriften nach dem Versand aus dem Shop löschen und die Rechnung getrennt aufheben.

### Platz im Buch

**Vorschlag:** neues Kapitel in Teil III nach `@fremde-eingaben`, nach dem Webproxy aus Nr. 5 und 7. Es ist ein Entwurfskapitel und setzt `@schluessel-und-zertifikate` und `@firewalls-planen` voraus. Die drei Schritte für kleine Shops passen zusätzlich als Kasten in `@buero-cloud`.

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
