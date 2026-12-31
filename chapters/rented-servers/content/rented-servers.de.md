# Gemietete Server in der Cloud

**Lernziel:** Nach diesem Kapitel kannst du einen Server bei einem Cloud-Anbieter so bestellen, dass er schon beim ersten Start gehärtet ist, die Firewall des Anbieters und die eigene aufeinander abstimmen und das Konto schützen, an dem alles hängt.

**Voraussetzungen:** Kapitel @keys-and-certificates, @planning-firewalls und @hardening-servers. Fertige Cloud-Dienste wie Postfächer und Dateiablage behandelt Kapitel @office-cloud. Die Übung läuft im Labor, ein Konto bei einem Anbieter brauchst du nicht.

> **Zum Stand:** Die Startdatei und die Regel gegen den Metadatendienst liefen im Dezember 2026 auf Debian 13 mit cloud-init 25.1.4, nicht im Labor auf Proxmox und nicht bei einem Anbieter. Die Testmaschine konnte dabei keine Pakete nachladen, `nftables` war schon installiert. Die Angaben zu Hetzner und AWS stammen aus deren Dokumentation. Sie stehen hier als Beispiele und sind keine Empfehlung.

## Vier Minuten bis zum Server {#four-minutes-to-a-server}

Ein Bauherr will das Modell der neuen Schule bis Freitag im Browser drehen. Das Büro hat keinen Platz dafür, und ins eigene Netz soll niemand. Jonas legt ein Konto bei einem Anbieter an, wählt Debian, klickt auf „Erstellen“ und hat nach vier Minuten einen Server mit öffentlicher Adresse.

Dann sieht Jonas den zweiten Knopf. „Löschen“ dauert auch nicht länger, für den Server samt Datenträger, und ohne dass jemand einen Schlüssel für den Serverraum braucht. Es genügt das Passwort, das Jonas vorhin in Eile vergeben hat.

## Was ist anders als im eigenen Schrank? {#what-is-different-from-your-own-rack}

Beim fertigen Dienst übernimmt der Anbieter fast alles. Beim gemieteten Server übernimmt er Gebäude, Strom, Hardware und die Trennung zwischen den Kunden. **Ab dem Betriebssystem bist du allein zuständig:** Updates, Konten, Dienste, Protokolle, Sicherung.

| Im eigenen Schrank | Beim Anbieter |
|---|---|
| Der Server steht hinter deiner Firewall | Er hat ab der ersten Sekunde eine öffentliche Adresse |
| An den Datenträger kommt, wer in den Raum kommt | An den Datenträger kommt, wer ins Konto kommt |
| Ein neuer Server ist eine Anschaffung | Ein neuer Server ist ein Klick, auch ein vergessener |
| Du siehst, was herumsteht | Du siehst es auf der Rechnung |

## Das Konto ist der neue Serverraum {#the-account-is-the-new-server-room}

Wer das Konto beim Anbieter hat, braucht deinen Server nicht anzugreifen. Ein Schnappschuss des Datenträgers, an einem eigenen Server eingehängt, zeigt alles. Schütze es deshalb stärker als jeden einzelnen Server:

1. **Zweiter Faktor für alle,** am besten ein Sicherheitsschlüssel. Das Hauptkonto benutzt niemand im Alltag (Abschnitt @the-administrator-accounts).
2. **Getrennte Projekte.** Test und Betrieb liegen in verschiedenen Projekten oder Konten. Ein Versuch kann dann den Betrieb nicht löschen.
3. **Zugriffszeichen (API tokens) wie Schlüssel behandeln.** Programme steuern den Anbieter damit ohne zweiten Faktor. Vergib nur Leserechte, wo Lesen genügt. Hetzner zum Beispiel unterscheidet „Read“ und „Read & Write“ [1]. Wo sie liegen dürfen, steht in Kapitel @own-scripts.
4. **Löschschutz** einschalten, wo es ihn gibt.
5. **Eine Sicherung außerhalb des Kontos.** Schnappschüsse beim selben Anbieter verschwinden mit dem Konto. Kapitel @server-backup holt die Daten von außen ab.
6. **Kostenalarm.** Eine ungewohnte Rechnung ist oft das erste Zeichen, dass jemand anderes auf deinem Konto Server startet.

## Vor dem Server und auf dem Server: die Firewalls {#in-front-of-the-server-and-on-it-the-firewalls}

Der Anbieter hat eine Firewall *vor* deinem Server, und auf dem Server läuft deine eigene. Benutze beide:

![Das Internet kommt durch zwei Firewalls, der zweite Server im privaten Netz nur durch eine, und das Konto steht über allem](../images/provider-firewall.de.svg)

*Abbildung: Die eine Firewall sieht den Verkehr von außen, die andere auch den vom Nachbarn. Das Konto kann beide abschalten.*

| | Firewall des Anbieters | Firewall auf dem Server |
|---|---|---|
| Wirkt, wenn der Server übernommen ist | ja, der Einbrecher kommt nicht an sie heran | nein, `root` schaltet sie ab |
| Wirkt zwischen deinen Servern im privaten Netz | je nach Anbieter **nicht** | ja |
| Kennt Benutzer und Programme | nein | ja |
| Gilt, sobald der Server startet | ja, wenn du sie *vorher* zuordnest | erst, wenn sie eingerichtet ist |

**Lies die Voreinstellung nach.** Bei Hetzner ist ohne Regel alles Eingehende gesperrt und alles Ausgehende erlaubt, sobald eine Firewall zugeordnet ist. Verkehr im privaten Netz filtert sie nicht [2]. Bei AWS beginnt eine neue *Security Group* ebenfalls ohne eingehende Regel und mit erlaubtem Ausgang [3]. In beiden Fällen bleibt der Weg *hinaus* offen, also Grundsatz 3 aus Kapitel @planning-firewalls. Schließe ihn von Hand bis auf Updates, Namensauflösung und Zeit.

Für die Matrix ist der Anbieter eine eigene Zone mit niedrigem Vertrauen. Der gemietete Server beginnt keine Verbindung ins Büro. Verwaltet wird er über das VPN oder mit SSH nur von der festen Adresse des Büros.

## Geboren gehärtet: cloud-init {#born-hardened-cloud-init}

Zwischen dem ersten Start und deinem ersten Handgriff steht der Server ungeschützt im Netz. Die Lücke schließt **cloud-init**: Fast alle Anbieter geben dem Server beim Bestellen eine Textdatei mit, die *user data*, und das Programm arbeitet sie beim ersten Start ab. Hier ist eine in vier Stücken, die in dieselbe Datei gehören:

```yaml {on="cloud-init" file="user-data"}
#cloud-config
package_update: true
package_upgrade: true
packages: [nftables, unattended-upgrades]

manage_etc_hosts: true
ssh_pwauth: false
disable_root: true
users:
  - name: jonas
    shell: /bin/bash
    lock_passwd: true
    sudo: "ALL=(ALL) NOPASSWD:ALL"
    ssh_authorized_keys:
      - ssh-ed25519 AAAA…YOUR-KEY… jonas@admin
```

Nach den Updates und dem Konto schreibt die Datei zwei andere. Die erste sperrt die Anmeldung als `root` über SSH:

```yaml {on="cloud-init" file="user-data"}
write_files:
  - path: /etc/ssh/sshd_config.d/10-rental.conf
    content: |
      PermitRootLogin no
```

Die zweite ist die Host-Firewall. Von außen kommen nur SSH und Ping herein:

```yaml {on="cloud-init" file="user-data"}
  - path: /etc/nftables.conf
    permissions: "0755"
    content: |
      #!/usr/sbin/nft -f
      flush ruleset
      table inet host {
        chain input {
          type filter hook input priority filter; policy drop;
          iif "lo" accept
          ct state established,related accept
          icmp type echo-request accept
          icmpv6 type { echo-request, nd-neighbor-solicit, nd-neighbor-advert, nd-router-advert } accept
          tcp dport 22 accept
        }
```

Nach außen ist nur die Adresse des Metadatendienstes gesperrt, außer für `root`. Der letzte Abschnitt, `runcmd`, setzt alles in Kraft:

```yaml {on="cloud-init" file="user-data"}
        chain output {
          type filter hook output priority filter; policy accept;
          ip daddr 169.254.169.254 meta skuid != 0 counter reject
        }
      }
runcmd:
  - systemctl enable --now nftables
  - systemctl restart ssh
```

Die Datei leistet in einer Minute, was in Kapitel @hardening-servers einen Nachmittag dauerte: Updates, ein eigenes Konto mit Schlüssel, keine Anmeldung mit Passwort oder als `root`, eine Host-Firewall. Weil sie Text ist, liegt sie in der Versionsverwaltung, und der zweite Server wird wie der erste. Ein beschädigter Server wird gelöscht und neu geboren.

Jonas darf hier `sudo` ohne Passwort benutzen, denn ein Passwort hat das Konto nicht. Der Schlüssel ist damit so viel wert wie `root`. Nimm einen auf einem Sicherheitsschlüssel.

> **Keine Geheimnisse in diese Datei.** Die Dokumentation von cloud-init warnt davor: Je nach Anbieter können auch andere sie lesen [4]. Ein Passwort oder Token holt sich der Server erst nach dem Start, oder du bringst es über SSH.

Prüfe die Datei, bevor du sie benutzt:

```console {on="cloud-init"}
$ cloud-init schema --config-file user-data
Valid schema user-data
```

Bei einem Tippfehler steht dort zum Beispiel `ssh_pwauthh: Additional properties are not allowed`. Ohne diese Prüfung liefe der Server los, überginge die Zeile und ließe Passwörter weiter zu.

**Der erste Anruf.** Ein neuer Server hat neue Host-Schlüssel. cloud-init schreibt ihre Fingerabdrücke auf die Konsole, die du im Browser beim Anbieter siehst. Vergleiche sie bei der ersten Anmeldung (Abschnitt @ssh-remote-access-with-a-key).

## Die Adresse, die alles weiß {#the-address-that-knows-everything}

Woher kennt cloud-init seine Datei? Es fragt `http://169.254.169.254`. Unter dieser Adresse erreicht jeder Server den **Metadatendienst** (metadata service) des Anbieters. Dort steht, wie er heißt, was in den user data stand und bei großen Anbietern auch ein Zugangsschlüssel zum Konto, falls der Server einen bekommen hat.

Der Dienst fragt nicht, *welches* Programm fragt. Ruft deine Webanwendung Adressen ab, die ein Fremder ihr unterschiebt (server-side request forgery, SSRF, mehr in Kapitel @untrusted-input), holt sie dem Angreifer diesen Schlüssel ab. Dagegen helfen drei Dinge:

1. **Dem Server keine Rechte am Konto geben,** oder nur die eine, die er braucht.
2. **Die neue Fassung verlangen.** Bei AWS heißt sie IMDSv2. Der Server muss erst mit einer `PUT`-Anfrage ein Sitzungszeichen holen, und Anfragen mit der Kopfzeile `X-Forwarded-For` lehnt sie ab [5]. Die meisten SSRF-Lücken schaffen das nicht. Prüfe die Einstellung, denn ohne weitere Vorgabe sind laut Dokumentation beide Fassungen erlaubt [6].
3. **Nur `root` darf fragen.** Das leistet die Kette `output` in der Datei oben. Dienste laufen unter einem eigenen Benutzer und bekommen eine Absage.

## Was gern offen steht {#what-is-often-left-open}

- **Speicher für Dateien** (object storage, „Bucket“). Ein Häkchen macht den Inhalt für alle lesbar. Prüfe ihn von einem fremden Netz ohne Anmeldung.
- **Datenbanken mit öffentlicher Adresse.** Sie gehören ins private Netz, und dort braucht es trotzdem die Host-Firewall.
- **Der vergessene Testserver.** Gib jedem Server bei der Bestellung einen Namen, eine zuständige Person und ein Enddatum als Etikett mit.
- **DNS-Einträge ohne Server.** Du kündigst den Server, `model.planning-office.example` zeigt weiter auf seine Adresse, und die bekommt der nächste Kunde. Dessen Seite erscheint unter deinem Namen. Lösche zuerst den Eintrag und dann den Server.
- **Alte Schnappschüsse.** Sie enthalten alles, was damals auf dem Datenträger lag.

**Personenbezogene Daten** auf einem gemieteten Server brauchen einen Vertrag zur Auftragsverarbeitung. Die Fragen dazu und zum Umzug stehen in Abschnitt @buying-in-and-moving-out-again.

## Übung: Ein Server, der sich selbst einrichtet

Im Labor spielt Proxmox den Anbieter. Die Datei liegt statt im Metadatendienst in einem Ordner auf der Festplatte. Das nennt cloud-init *NoCloud*.

**Teil A: Die Matrix (20 Minuten).** Trage den gemieteten Server für das Schulmodell in deine Matrix aus Kapitel @planning-firewalls ein: Wer darf zu ihm, wohin darf er? Schreibe zu jeder Regel, welche der beiden Firewalls sie umsetzt.

**Teil B: Bestellen (30 Minuten).** Erzeuge aus der Vorlage eine Maschine `rental` mit der Nummer 240 und lass sie an `vmbr0`, denn sie braucht das Internet. Installiere cloud-init:

```console {on="Proxmox VE"}
# qm clone 900 240 --name rental --full
# qm start 240
```

Die übrigen Befehle laufen auf der neuen Maschine:

```console {on="rental, Debian 13"}
rental# apt update && apt install cloud-init
rental# mkdir -p /var/lib/cloud/seed/nocloud
rental# printf 'instance-id: rental-1\nlocal-hostname: rental\n' \
    > /var/lib/cloud/seed/nocloud/meta-data
```

Speichere die Datei aus Abschnitt @born-hardened-cloud-init mit *deinem* öffentlichen Schlüssel als `/var/lib/cloud/seed/nocloud/user-data`. Prüfe sie und starte neu:

```console {on="rental, Debian 13"}
rental# cloud-init schema --config-file /var/lib/cloud/seed/nocloud/user-data
rental# reboot
```

**Teil C: Nachweisen (20 Minuten).** Warte an der Konsole mit `cloud-init status --wait` und vergleiche bei der ersten Anmeldung den Fingerabdruck. Weise von deinem Rechner aus nach: Anmeldung als `jonas` mit Schlüssel gelingt, mit Passwort und als `root` nicht, und nmap findet nur Port 22.

**Teil D: Der Metadatendienst (20 Minuten).** Spiele den Dienst auf der Maschine selbst und frage ihn als `root` und als normaler Benutzer:

```console {on="rental, Debian 13"}
rental# ip address add 169.254.169.254/32 dev lo
rental# mkdir /tmp/meta && echo secret > /tmp/meta/user-data
rental# python3 -m http.server 80 --bind 169.254.169.254 --directory /tmp/meta &
rental# curl -s -m 3 http://169.254.169.254/user-data
rental# su nobody -s /bin/sh -c 'curl -s -m 3 http://169.254.169.254/user-data; echo $?'
```

**Teil E: Neu geboren (15 Minuten).** Ändere in der Datei eine Regel, setze die Maschine mit `cloud-init clean --reboot` zurück und miss noch einmal. Lösche `rental` am Ende.

<details>
<summary>Lösungshinweise</summary>

**Teil A:** Zu ihm darf das Internet auf Port 443 und das Büro auf Port 22. Er selbst darf nur zu Updates, Namensserver und Zeit. Den Eingang setzen beide Firewalls um, den Ausgang mindestens die des Anbieters, denn die bleibt nach einem Einbruch stehen. Ins Büro darf er gar nicht.

**Teil C:** Meldet `cloud-init status` den Zustand `error`, steht der Grund in `/var/log/cloud-init.log` und die Ausgabe der Befehle in `/var/log/cloud-init-output.log`.

**Teil D:** `root` liest `secret`. Der Benutzer `nobody` bekommt nichts, und `curl` endet mit dem Fehler 7.

**Teil E:** cloud-init arbeitet die Datei sonst nur einmal je Maschine ab, erkennbar an der `instance-id`. `clean` löscht dieses Gedächtnis. Beim echten Anbieter ist der ehrlichere Weg, den Server zu löschen und neu zu bestellen.

</details>

### So prüfst du deine Lösung

- Du hast auf `rental` nach dem Neustart nichts mehr von Hand eingestellt.
- Die drei Anmeldeversuche enden wie vorhergesagt.
- Zu jeder Regel steht in der Matrix, welche Firewall sie umsetzt.
- Der Metadatendienst antwortet nur `root`.

## Zusammenfassung

- Beim gemieteten Server gehört dir alles ab dem Betriebssystem, mit allen Pflichten.
- Das Konto beim Anbieter ersetzt den Serverraum. Zweiter Faktor, getrennte Projekte und eine Sicherung außerhalb sind Pflicht.
- Die Firewall des Anbieters hält auch nach einem Einbruch, die auf dem Server trennt im privaten Netz.
- Mit cloud-init kommt der Server gehärtet zur Welt. Geheimnisse gehören nicht in die Datei.
- Der Metadatendienst antwortet jedem Programm, wenn du es nicht verbietest.

### Kontrollfragen

1. Der Anbieter hat eine Firewall. Warum brauchst du trotzdem eine auf dem Server?
2. Warum genügt ein täglicher Schnappschuss beim Anbieter nicht als Sicherung?
3. Du kündigst einen Server. Was löschst du zuerst?
4. Eine Webanwendung ruft Adressen auf, die Besucher eingeben. Welche Adresse probiert ein Angreifer auf einem gemieteten Server?

<details>
<summary>Antworten</summary>

1. Die des Anbieters filtert je nach Anbieter das private Netz nicht und kennt keine Benutzer. Außerdem schützt die zweite, wenn bei der ersten jemand einen Fehler macht.
2. Er liegt im selben Konto. Wer es übernimmt oder sperrt, nimmt Server und Sicherung zugleich.
3. Den DNS-Eintrag. Sonst zeigt dein Name auf die Adresse des nächsten Kunden.
4. `http://169.254.169.254`, den Metadatendienst.

</details>

### Neue Begriffe

cloud-init, Metadatendienst. Kurze Erklärungen stehen im Glossar (Kapitel @glossary).

### Ausblick

Ob im eigenen Schrank oder gemietet: Ein Klick, ein Defekt oder ein Erpresser kann jeden Server löschen. Was dann noch da ist, entscheidet Kapitel @server-backup.

## Quellen {-}

1. Hetzner: Generating an API token, <https://docs.hetzner.com/cloud/api/getting-started/generating-api-token>
2. Hetzner: Cloud Firewalls, FAQ, <https://docs.hetzner.com/cloud/firewalls/faq/>
3. AWS: Create a security group for your VPC, <https://docs.aws.amazon.com/vpc/latest/userguide/creating-security-groups.html>
4. cloud-init: Security Hardening, <https://docs.cloud-init.io/en/26.1/explanation/hardening.html>
5. AWS: Defense in depth against open firewalls, reverse proxies, and SSRF vulnerabilities, <https://aws.amazon.com/blogs/security/defense-in-depth-open-firewalls-reverse-proxies-ssrf-vulnerabilities-ec2-instance-metadata-service/>
6. AWS: Instance-Metadaten-Services für den Zugriff auf Instance-Metadaten verwenden, <https://docs.aws.amazon.com/de_de/AWSEC2/latest/UserGuide/configuring-instance-metadata-service.html>

<!-- translated from a7b0b9006ae89837e0100f9f2ec9e27d583e2f34 -->
