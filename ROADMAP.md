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
| 5 | [Web Application Firewall](#5-web-application-firewall) | ausgearbeitet | Teil III: neues Kapitel mit Nr. 7, sonst `@owasp` |
| 6 | [Welcher Dienst darf welchen rufen?](#6-welcher-dienst-darf-welchen-rufen) | ausgearbeitet | Teil III: `@schluessel-und-zertifikate`; Kubernetes offen |
| 7 | [Der Webproxy als Türsteher](#7-der-webproxy-als-türsteher) | ausgearbeitet | Teil III: neues Kapitel nach `@fremde-eingaben`, zusammen mit Nr. 5 |
| 8 | Zonen: Wer darf die Verbindung beginnen? | im Buch | `@firewalls-planen`, Verweise in `@ueberwachen` und `@hochschulnetz` |
| 9 | [Physische Sicherheit](#9-türen-schränke-besucher-physische-sicherheit) | ausgearbeitet | Teil II: neues Kapitel nach `@arbeitsplaetze` |
| 10 | [Dienstleister und Fernwartung](#10-dienstleister-und-fernwartung) | ausgearbeitet | Teil II: neues Kapitel; Teil III: `@vpn` |
| 11 | [Container und Virtualisierung](#11-container-und-virtualisierung-sicher-betreiben) | ausgearbeitet | Teil III: `@systeme-haerten` |
| 12 | [nftables neben pf](#12-nftables-neben-pf-jedes-beispiel-auch-für-linux) | ausgearbeitet | Teil III: `@pf-einrichten` und `@pf-betreiben` |
| 13 | [Das System unter der Firewall](#13-das-system-unter-der-firewall-was-openbsd-mitbringt-und-linux-dir-überlässt) | ausgearbeitet | Teil III: `@pf-einrichten` und `@systeme-haerten` |
| 14 | [Online verkaufen, ohne dass der Shop die Kunden kennt](#14-online-verkaufen-ohne-dass-der-shop-die-kunden-kennt) | ausgearbeitet | Teil III: neues Kapitel nach dem Webproxy (Nr. 5 und 7) |
| 15 | Fremde Eingaben: prüfen, umwandeln, bereinigen | im Buch | Teil III: Kapitel `@fremde-eingaben` |
| 16 | Netzzonen planen | im Buch | `@firewalls-planen` und `@wlan` |

Alle Themen kommen ins Buch, das ist seit dem 28. Dezember 2026 entschieden, auch die zehn aus dem Eingang. Neue Kapitel bekommen: Kubernetes mit einem kleinen Cluster im Labor (Nr. 6), Besucher und Dienstleister (Nr. 9 und 10), Dienste und Container einsperren (Nr. 11 und 13), der Webproxy (Nr. 5 und 7) und der Entwurf eines Onlineshops (Nr. 14). Alles andere kommt in vorhandene Kapitel. nftables (Nr. 12) steht dort als Kasten neben jedem Beispiel für pf. Der Webproxy prüft Uploads und den ausgehenden Verkehr des Büros, beides mit Übung.

**Reihenfolge:** 6, dann 9 und 10, 11 und 13, 5 und 7, 12, 14, zuletzt der Eingang.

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
- Ob mit „Inhalte prüfen“ auch der ausgehende Verkehr des Büros gemeint ist. Das wäre ein anderer Proxy (forward proxy), der TLS aufbrechen muss.

### Quellen

1. IETF: RFC 9700, Best Current Practice for OAuth 2.0 Security, Abschnitte 2.1, 2.4, 4.1.3 und 4.13, <https://rfc-editor.org/rfc/rfc9700.html>
2. nginx: Module ngx_http_limit_req_module, <https://nginx.org/r/limit_req>
3. OWASP: File Upload Cheat Sheet, <https://cheatsheetseries.owasp.org/cheatsheets/File_Upload_Cheat_Sheet.html>
4. OpenID Foundation: How OpenID Connect Works, <https://openid.net/foundation/how-connect-works/>
5. GitLab Advisory Database: CVE-2026-40575, <https://advisories.gitlab.com/golang/github.com/oauth2-proxy/oauth2-proxy/v7/CVE-2026-40575/>
6. nginx: Module ngx_http_oidc_module, <https://nginx.org/en/docs/http/ngx_http_oidc_module.html>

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
3. BSI: IT-Grundschutz-Kompendium, Edition 2023, Baustein OPS.1.2.5, <https://www.bsi.bund.de/SharedDocs/Downloads/DE/BSI/Grundschutz/IT-GS-Kompendium/XML_Kompendium_2023.xml?__blob=publicationFile&v=4>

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
2. BSI: IT-Grundschutz-Kompendium, Edition 2023, Bausteine SYS.1.5 und SYS.1.6, <https://www.bsi.bund.de/SharedDocs/Downloads/DE/BSI/Grundschutz/IT-GS-Kompendium/XML_Kompendium_2023.xml?__blob=publicationFile&v=4>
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

Shop und Tresor stehen in getrennten Zonen. Fragt der Shop den Tresor, beginnt die schwächere Zone die Verbindung. Das ist der Fall 3 aus Abschnitt „Wer darf die Verbindung beginnen?“ (`@firewalls-planen`): eine Quelle, ein Ziel, ein Port, Alarm. Bestellungen lassen sich dagegen umdrehen: Der Shop legt sie ab, das System dahinter holt sie. Nur Fragen, auf die der Kunde wartet, brauchen den direkten Weg.

**Für einen kleinen Shop** lohnt der volle Aufbau selten, und fertige Shop-Programme speichern Kunden meist selbst. Drei Schritte bringen dort am meisten: zur Bezahlseite des Zahlungsdienstes weiterleiten, Gastbestellung anbieten, Anschriften nach dem Versand aus dem Shop löschen und die Rechnung getrennt aufheben.

### Platz im Buch

**Vorschlag:** neues Kapitel in Teil III nach `@fremde-eingaben`, nach dem Webproxy aus Nr. 5 und 7. Es ist ein Entwurfskapitel und setzt Nr. 6 und Kapitel `@firewalls-planen` voraus. Die drei Schritte für kleine Shops passen zusätzlich als Kasten in `@buero-cloud`.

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
