# Große Netze absichern am Beispiel einer Hochschule

**Lernziel:** Nach diesem Kapitel kannst du ein Netz mit vielen Nutzergruppen, Anwendungen und Datenarten in Zonen aufteilen, die Regeln auf mehrere Zuständige verteilen und die Trennung nachweisen.

**Voraussetzungen:** Kapitel @risks, @wifi, @host-firewalls und @planning-firewalls bis @vpn.

> **Zum Stand:** Die Beispiele gelten für pf auf **OpenBSD** und folgen dem PF User’s Guide. Zonenmodell, Anker, VLANs und das Firewall-Paar wurden auf OpenBSD 8.0 in virtuellen Maschinen aufgebaut und gemessen. Die Fallstudie stützt sich auf den veröffentlichten Bericht der betroffenen Hochschule [1]. Die Kästen mit nftables liefen auf Debian 13 mit nftables 1.1.3 zwischen nachgebildeten Netzen. Die Schutzfunktionen der Switches sind nicht ausprobiert und folgen der Dokumentation von Cisco.

## Sechs Tage im Februar {#six-days-in-february}

Am 14. Februar 2024 meldet sich im Netz der Berliner Hochschule für Technik (BHT) jemand mit einem gewöhnlichen Studierendenkonto an. Benutzername und Passwort stimmen, der Zugang läuft über das VPN der Hochschule. Es ist aber kein Student. Eine Erpressergruppe hat die Zugangsdaten erbeutet. Einen zweiten Faktor verlangt das VPN nicht.

Was dann geschieht, hat die Hochschule in einem bemerkenswert offenen Bericht nachgezeichnet. Hier ist er stark verkürzt:

| Zeitpunkt | Ereignis |
|---|---|
| 14.02., mittags | Die Angreifer suchen im Netz nach Freigaben und probieren Standardpasswörter. Kurz darauf sind sie per Fernsteuerung auf einem Windows-Server in einem Labor. |
| 14.02., nachmittags | Ein zweiter Server im selben Labor folgt, dann ein Rechner in einem anderen Labor. Der Virenschutz warnt, die Angreifer klicken die Warnung weg. Sie erreicht niemanden. |
| 15.02. | Mit einem zweiten erbeuteten Konto testen sie den Zugriff auf Dateien. Die Zugriffsrechte halten stand. |
| 16.02. | Auf Servern des Hochschulrechenzentrums finden sie ein lokales Administratorkonto mit schwachem Passwort. Drei Server haben dasselbe. Aus dem Arbeitsspeicher des einen gewinnen sie vermutlich die Daten eines zentralen Administrators. |
| 18.02. | Behörden warnen, aber unbestimmt. Das Rechenzentrum trennt vorsorglich die Datensicherung vom Netz. |
| 20.02., morgens | 252 virtuelle Server werden heruntergefahren, die Verschlüsselung beginnt. Jetzt schlagen die Alarme an. Rund 45 Minuten später trennt das Rechenzentrum die Verbindung nach außen und stoppt den Angriff. |

Manches lief gut: Die aus dem Internet erreichbaren Systeme waren aktuell, die Datensicherung war getrennt, die Wiederherstellung geübt. Der Bericht benennt aber auch, was den Weg geebnet hat. Drei Punkte betreffen genau dieses Kapitel:

- Das **VPN** führte ohne zweiten Faktor ins interne Netz.
- Die **Labornetze** waren nicht ausreichend voneinander und von den zentralen Servern getrennt.
- Es gab **alte Ausnahmen** in der Firewall, einige noch aus der Corona-Zeit, andere unter dem Druck von Lehrenden entstanden.

![Weg der Angreifer vom VPN über Labore zu den Servern und die Stellen, an denen Trennung ihn unterbricht](../images/attack-path.de.svg)

*Abbildung: Der Weg der Angreifer. An jeder markierten Stelle hätte eine Grenze ihn unterbrochen oder sichtbar gemacht.*

Dieselben Zustände findest du fast überall, wo viele Menschen mit wenig Personal gewachsene Technik betreiben. Ungewöhnlich ist, wie offen die Hochschule danach berichtet hat.

## Warum große Netze anders sind {#why-large-networks-are-different}

Das Planungsbüro hat zwölf Personen und eine Chefin, die entscheiden kann. Eine Hochschule hat zehntausend Personen und keine.

| Eigenschaft | Folge für die Sicherheit |
|---|---|
| Tausende Konten, jedes Jahr ein Viertel neu | Irgendein Konto ist *immer* gestohlen. Rechne damit. |
| Private Geräte in der Überzahl | Der Zustand der Geräte lässt sich nicht erzwingen |
| Institute mit eigener Technik und eigenem Willen | Regeln brauchen Zustimmung, nicht nur Technik |
| Forschung will offen zusammenarbeiten | „Alles sperren“ ist keine Antwort |
| Messgeräte mit zwanzig Jahre altem Betriebssystem | Updates sind unmöglich, Trennung ist Pflicht |
| Sehr verschiedene Daten | Prüfungsergebnisse und Speiseplan brauchen nicht denselben Schutz |
| Wenig Personal | Was nicht automatisch geht, geschieht nicht |

Dasselbe gilt für Kliniken, Stadtverwaltungen und größere Unternehmen.

Aus der ersten Zeile folgt eine zweite Frage. In einem kleinen Netz fragst du: *Wie verhindere ich, dass jemand hineinkommt?* In einem großen fragst du zusätzlich: ***Wie weit kommt jemand, der schon drin ist?***

## Erst die Daten, dann das Netz {#first-the-data-then-the-network}

Zeichne nicht als Erstes Zonen. Beginne mit der Frage aus Kapitel @risks: Was ist uns wichtig? Dort hast du den **Schutzbedarf** mit zwei Stufen eingeteilt. Eine große Organisation unterscheidet feiner, damit nicht am Ende alles „hoch“ ist. Drei Stufen genügen. *Sehr hoch* ist dabei eine eigene Untergruppe von *hoch*, so bleibt die Einteilung mit Grundschutz++ verträglich:

| Stufe | Schaden bei Verlust oder Veröffentlichung | Beispiele |
|---|---|---|
| normal | begrenzt | Vorlesungsfolien, Website, Raumplan |
| hoch | beträchtlich | Prüfungsleistungen, Personalakten, unveröffentlichte Forschung |
| sehr hoch | existenzbedrohend oder nicht wiedergutzumachen | Patientendaten der Forschung, zentrale Anmeldung, Datensicherung |

Überraschend sind oft die Einträge in der letzten Zeile. Die *zentrale Anmeldung* enthält kaum schützenswerte Inhalte, öffnet aber jede andere Tür. Verwaltungssysteme der Technik selbst, also Virtualisierung, Datensicherung und Netzverwaltung, gehören immer in die höchste Stufe. Im Fall der BHT wurden die virtuellen Server über genau diese Ebene abgeschaltet.

Ordne danach jede Anwendung einem Schutzbedarf und einer Nutzergruppe zu:

| Anwendung | Daten | Schutzbedarf | Wer benutzt sie? | Von wo? |
|---|---|---|---|---|
| Lernplattform | Kurse, Abgaben | normal bis hoch | Alle | überall |
| Prüfungsverwaltung | Noten | hoch | Verwaltung, Lehrende | Verwaltungsnetz, VPN mit zweitem Faktor |
| Personalsystem | Personalakten | hoch | Personalabteilung | nur Verwaltungsnetz |
| Messdatenspeicher | Forschungsdaten | je Projekt | Institut, Partner | Institut, ausgewählte Partner |
| Virtualisierung | alles | sehr hoch | wenige Administratoren | nur Verwaltungszone der Technik |

Diese Tabelle auszufüllen, ist mühsam und braucht Gespräche. Aus ihr leitest du Zonen und Regeln ab.

## Die Zonen {#the-zones-of-a-university}

![Zonen eines Hochschulnetzes und erlaubte Wege zwischen ihnen](../images/campus-zones.de.svg)

*Abbildung: Zonen einer Hochschule. Kein Nutzernetz erreicht Datenbanken oder die Verwaltung der Technik direkt.*

| Zone | VLAN | Netz | Enthält |
|---|---|---|---|
| Verwaltung | 110 | `10.20.110.0/24` | Rechner von Prüfungsamt und Personalabteilung |
| Studierende | 120 | `10.20.120.0/24` | Poolräume, eduroam für Studierende |
| Labor Physik | 130 | `10.20.130.0/24` | Messrechner, auch veraltete |
| Labor Informatik | 140 | `10.20.140.0/24` | Wechselnde Versuchsaufbauten |
| Server | 150 | `10.20.150.0/24` | Webproxy und Anwendungen |
| Datenbanken | 160 | `10.20.160.0/24` | Nur von den Anwendungen erreichbar |
| Haustechnik | 170 | `10.20.170.0/24` | Kameras, Türen, Klima |
| Gäste | 180 | `10.20.180.0/24` | Besucher, fremdes eduroam |
| Technikverwaltung | 190 | `10.20.190.0/24` | Virtualisierung, Sicherung, Switches, Firewalls |
| Fernzugang Beschäftigte | 200 | `10.20.200.0/24` | VPN für Lehrende, Forschende und Verwaltung |
| Fernzugang Studierende | 210 | `10.20.210.0/24` | VPN für Studierende |

In Wirklichkeit gibt es Dutzende Labore und größere Netze. Das Muster bleibt dasselbe. Anforderungen dazu sammeln die Bausteine NET.1.1 (Netzarchitektur) und NET.3.2 (Firewall) im IT-Grundschutz-Kompendium [2]. Drei Entscheidungen tragen den Entwurf:

**Jedes Labor ist eine eigene Zone.** Nicht „die Labore“. Ein befallener Messrechner in der Physik darf die Informatik nicht erreichen.

**Der Fernzugang ist keine Abkürzung.** Wer per VPN kommt, landet in einer eigenen Zone mit den Rechten seiner *Rolle*. Deshalb gibt es zwei Zonen für den Fernzugang, nicht eine. Das VPN liest aus der zentralen Anmeldung, zu welcher Gruppe das Konto gehört, und vergibt danach eine Adresse aus dem passenden Netz. Lägen alle im selben Netz, könnte die Firewall ein Studierendenkonto nicht von dem einer Professorin unterscheiden. Studierende erreichen von zu Hause genau das, was sie auch vom Poolraum aus erreichen, und keinen Laborrechner.

**Technikverwaltung ist eine Insel.** Hinein führt nur ein **Sprungrechner** (jump host): ein einzelner, streng gepflegter Rechner, an dem man sich mit persönlichem Konto und zweitem Faktor anmeldet. Von dort geht es weiter. Mit SSH ist das für die Berechtigten kein Umweg:

```console {on="Debian 13"}
$ ssh -J jump.university.example admin@10.20.190.20
```

### VLANs auf OpenBSD

Ein **VLAN** (virtual LAN) ist ein getrenntes Netz, das sich ein Kabel mit anderen teilt. Jedes Paket trägt die Nummer seines VLANs. Diese Markierung (tag) regelt der Standard IEEE 802.1Q. Ein Anschluss für mehrere VLANs heißt am Switch *Trunk*, einer für ein einzelnes *Access Port*. So genügt der Firewall ein schneller Anschluss für alle Zonen. Für jede gibt es eine Datei, hier `/etc/hostname.vlan130`:

```text {on="fw, OpenBSD 8.0" file="/etc/hostname.vlan130"}
parent vio0 vnetid 130 description "Lab Physics"
inet 10.20.130.1 255.255.255.0
```

Im Regelwerk ist `vlan130` eine Schnittstelle wie jede andere.

Ein VLAN trennt nur, wenn die Switches richtig eingestellt sind. Anschlüsse in Büros und Hörsälen gehören fest zu *einem* VLAN und dürfen keine Nummern von angeschlossenen Geräten annehmen. Unbenutzte Anschlüsse sind abgeschaltet oder landen im Gästenetz.

## Das Regelwerk: zentral begrenzen, vor Ort entscheiden {#the-rule-set-limits-from-the-center-decisions-on-site}

Ein einziges Regelwerk für zwanzig Institute kann niemand pflegen. Zwanzig unabhängige Regelwerke kann niemand verantworten. Die Lösung ist eine Aufteilung in zwei Stufen:

1. **Die zentrale Stelle entscheidet beim Eingang,** welche Zonen überhaupt miteinander sprechen dürfen.
2. **Das Institut entscheidet beim Ausgang zu seinem Netz,** wer davon tatsächlich zu welchem seiner Rechner darf.

Ein Institut kann damit den zentralen Rahmen enger machen, aber nie weiter.

![Hauptregelwerk mit zentralen Grenzen und je einem Anker pro Institut](../images/anchors.de.svg)

*Abbildung: Zwei Stufen. Die Anker der Institute können zentrale Grenzen nicht aufheben.*

Das technische Mittel dafür sind Anker, die du aus Kapitel @running-pf kennst [3]. **Delegierte Regelpflege** (delegated administration) heißt: Jedes Institut bekommt einen eigenen Anker und eine eigene Datei. Die Hauptdatei beginnt mit den Namen:

```text {on="fw, OpenBSD 8.0, pf"}
# --- Macros (excerpt) ---
administration = "vlan110"
students       = "vlan120"
physics        = "vlan130"
informatics    = "vlan140"
server         = "vlan150"
management     = "vlan190"
institutes     = "{ vlan130 vlan140 }"
vpn_staff      = "vlan200"
vpn_students   = "vlan210"
users          = "{ vlan110 vlan120 vlan130 vlan140 vlan200 vlan210 }"
proxy          = "10.20.150.10"
database       = "10.20.160.10"
```

Das nächste Stück benennt Gruppen von Netzen und setzt die Grundregel. Alles ist gesperrt und wird protokolliert:

```text {on="fw, OpenBSD 8.0, pf"}
table <core>    const { 10.20.110.0/24, 10.20.160.0/24, 10.20.170.0/24, 10.20.190.0/24 }
table <labs>  const { 10.20.130.0/24, 10.20.140.0/24 }
table <blocked> persist

set block-policy drop
set skip on lo
block log all
antispoof log quick for { vlan110 vlan120 vlan130 vlan140 vlan150 vlan160 vlan170 vlan180 vlan190 vlan200 vlan210 }
block in log quick from <blocked>
```

Stufe 1 enthält die zentralen Grenzen:

```text {on="fw, OpenBSD 8.0, pf"}
# --- Stage 1: central borders, on the way in ---
# No user network ever reaches the core
block in log quick on $users inet from any to <core>

# Applications are available only through the web proxy
pass in on $users inet proto tcp to $proxy port 443                  # (10)
pass in on $server inet proto tcp from $proxy to $database port 5432 # (11)

# Between labs and from the remote access of the staff: possible
# in principle, the target institute decides in stage 2
pass in on { $informatics $vpn_staff } inet proto tcp to <labs>      # (12)

# The management zone may administer
pass in on $management inet proto tcp to any port 22                 # (13)
```

In Stufe 2 übernehmen die Anker der Institute:

```text {on="fw, OpenBSD 8.0, pf"}
# --- Stage 2: on the way out ---
pass out inet
block out log on $institutes inet
pass out on $institutes inet proto tcp from $management:network to any port 22
anchor "institute/physics"    out on $physics
anchor "institute/informatics" out on $informatics
load anchor "institute/physics"    from "/etc/pf.institute.physics"
load anchor "institute/informatics" from "/etc/pf.institute.informatics"
```

Studierende tauchen in Regel 12 nicht auf, weder mit `$students` noch mit `$vpn_students`. Für sie sind die Labore gesperrt, egal was ein Institut in seine Datei schreibt. Die Physik erlaubt in ihrer eigenen Datei, was sie braucht:

```text {on="fw, OpenBSD 8.0, pf" file="/etc/pf.institute.physics"}
# /etc/pf.institute.physics, in charge: Prof. Lind
instrument = "10.20.130.10"
pass out inet proto tcp from 10.20.140.0/24 to $instrument port 443   # (P1) evaluation, until 2027-03-31
```

Zwei Einzelheiten machen die Aufteilung sicher:

- Die Sperre zum Kern steht mit `quick` *vor* allem anderen. Kein Anker kann sie überstimmen.
- Die Anker werden nur für Pakete gelesen, die *zum eigenen Netz* hinausgehen (`out on $physics`). Die Physik kann in ihrer Datei schreiben, was sie will, es betrifft nur Verkehr in ihr eigenes Labor.

Geprüft und geladen wird jeder Anker einzeln, ohne die übrigen zu berühren:

```console {on="fw, OpenBSD 8.0, pf"}
# pfctl -a institute/physics -nf /etc/pf.institute.physics
# pfctl -a institute/physics -f /etc/pf.institute.physics
```

> **Dasselbe mit nftables: zwei Stufen.** Aus Ankern werden Ketten, und die Sperre zum Kern steht *vor* den Sprüngen:
>
> ```text {on="Debian 13, nftables"}
>   chain forward {
>     type filter hook forward priority filter; policy drop;
>     ct state established,related accept
>     iifname $users ip daddr @core drop
>     iifname $users ip daddr $proxy tcp dport 443 accept
>     iifname { "vlan130", "vlan140", "vlan200" } ip daddr @labs jump labs_target
>     iifname "vlan190" tcp dport 22 accept
>   }
>   chain labs_target {
>     oifname "vlan130" jump physics
>     oifname "vlan140" jump informatics
>   }
>   chain physics { }
>   chain informatics { }
> ```
>
> Das Institut ist für `physics` zuständig und kann damit nur Verkehr erlauben, der in sein eigenes Netz geht. Seine Datei beginnt mit `flush chain inet fw physics`. Prüfe vor dem Laden, dass sie keine andere Kette nennt, denn nftables würde das nicht verhindern. `pfctl -a` kann das von sich aus.

Direkten Zugang zur Firewall braucht das Institut dafür nicht. Besser reicht es Änderungen über eine Versionsverwaltung ein. Eine zweite Person liest gegen, ein Skript prüft und lädt. So hast du Freigabe, Protokoll und Rückweg in einem.

### Der Nachweis: Wie weit kommt ein gestohlenes Konto?

Wir haben dieses Modell nachgebaut und aus dem Netz der Studierenden gescannt. Zuerst ohne Regeln, wie in einem gewachsenen, flachen Netz, dann mit Zonen:

| Ziel | Flaches Netz | Mit Zonen |
|---|---|---|
| Verwaltung | SSH offen | alles filtered |
| Labor Physik | SSH offen | alles filtered |
| Labor Informatik | SSH offen | alles filtered |
| Server | SSH offen | nur 443 zum Webproxy |
| Datenbanken | SSH offen | alles filtered |
| Technikverwaltung | SSH offen | alles filtered |

Aus sechs erreichbaren Zonen ist ein einziger Port geworden. Aus dem Fernzugang der Studierenden ist das Ergebnis dasselbe, auch wenn ein Institut in seinem Anker Zugriffe aus *allen* Netzen erlaubt. Mit nur einer Zone für den gesamten Fernzugang wäre der Messrechner der Physik in diesem Fall offen gewesen. Auch das haben wir gemessen. Der Angriff aus Abschnitt @six-days-in-february wäre damit nicht unmöglich, aber er hätte schon an der ersten Station eine *Schwachstelle in einer Webanwendung* gebraucht statt nur ein Passwort.

## WLAN mit eigener Anmeldung {#wi-fi-with-a-personal-login}

Ein gemeinsames WLAN-Passwort für zehntausend Personen ist keines. In Kapitel @wifi stand die Lösung schon in der rechten Spalte einer Tabelle: eine Anmeldung je Person.

Das Verfahren heißt **802.1X**, nach der Nummer des Standards von IEEE. In den Einstellungen steht dafür *WPA2-Enterprise* oder *WPA3-Enterprise*. Jede Person meldet sich mit eigenen Zugangsdaten oder einem Zertifikat an. Der Zugangspunkt fragt einen zentralen Server, meist über das Protokoll **RADIUS** (Remote Authentication Dial-In User Service), ob die Anmeldung stimmt, und kann das Gerät je nach Person sogar in verschiedene Netze stecken. An Hochschulen kennst du das vielleicht als **eduroam**: Mit den Zugangsdaten der eigenen Einrichtung kommt man weltweit in das WLAN der teilnehmenden Hochschulen.

Am stärksten ist die Anmeldung mit einem Client-Zertifikat, wie du es aus Abschnitt @client-certificates-the-visitor-shows-an-id-too kennst. Das Verfahren heißt EAP-TLS (Extensible Authentication Protocol). Es gibt dann kein Passwort mehr, das ein falscher Zugangspunkt einsammeln könnte. Dafür muss auf jedes Gerät ein eigenes Zertifikat.

Dasselbe Verfahren schützt auch Netzwerkdosen. Ohne gültige Anmeldung landet ein Gerät, das jemand im Hörsaal einsteckt, im Gästenetz.

### Der wunde Punkt von 802.1X

Bei 802.1X weist sich auch die *Gegenseite* aus, und zwar mit einem Zertifikat, wie du es aus Kapitel @cryptography kennst. Prüft das Gerät dieses Zertifikat nicht, kann jeder ein WLAN mit dem Namen „eduroam“ aufspannen und Zugangsdaten einsammeln. Deshalb raten Hochschulen dringend, eduroam mit dem Einrichtungsprogramm CAT einzurichten und nicht von Hand [4, 5]. Das Programm trägt ein, welches Zertifikat das richtige ist.

### Regeln für ein Gast-WLAN

Ein Zugangspunkt strahlt mehrere Netznamen aus und versieht die Pakete jedes Netzes mit einer VLAN-Nummer. Auf der Firewall entsteht daraus je eine Schnittstelle, wie in Abschnitt @the-zones-of-a-university gezeigt. In einem kleineren Netz mit der Nummer 20 für Gäste sieht `/etc/hostname.vlan20` so aus:

```text {on="fw, OpenBSD 8.0" file="/etc/hostname.vlan20"}
parent vio1 vnetid 20
inet 10.10.20.1 255.255.255.0
```

In `pf.conf` genügen für das Gastnetz wenige Regeln:

```text {on="fw, OpenBSD 8.0, pf"}
guest  = "vlan20"
table <internal> const { 10/8, 172.16/12, 192.168/16 }

pass in on $guest inet proto { tcp udp } to ($guest) port 53
pass in on $guest inet proto udp from any port 68 to any port 67
block in log quick on $guest inet from any to <internal>
pass in on $guest inet proto tcp to any port { 80 443 }
pass in on $guest inet proto udp to any port 443
```

Vorsicht, hier versteckt sich eine Falle, die du nach Kapitel @setting-up-pf erkennen kannst. Die Sperre mit `quick` soll verhindern, dass Gäste interne Adressen erreichen. Sie trifft aber auch die Firewall selbst, denn `10.10.20.1` liegt in der Tabelle `<internal>`. Die DNS-Regel darüber hat kein `quick`, wird also überstimmt. Richtig lautet sie:

```text {on="fw, OpenBSD 8.0, pf"}
pass in quick on $guest inet proto { tcp udp } to ($guest) port 53
```

### OpenBSD als Client und Zugangspunkt

Um ein OpenBSD-Notebook mit einem WLAN zu verbinden, genügt eine Datei wie `/etc/hostname.iwx0`:

```text {on="OpenBSD 8.0" file="/etc/hostname.iwx0"}
join "Office" wpakey "a-long-and-random-password"
join "eduroam-guest"
inet autoconf
```

Unterstützt der Treiber geschützte Verwaltungsrahmen, verwendet OpenBSD 8.0 von sich aus WPA2 und WPA3, sonst nur WPA2 [6].

OpenBSD kann auch mit bestimmten Karten selbst ein WLAN aufspannen. Welche Treiber das beherrschen, steht in der FAQ [7]. Es sind wenige und eher ältere. Praktischer ist fast immer die andere Lösung, die auch die FAQ nennt: eine Firewall mit gewöhnlichen Netzwerkkarten und ein **eigener Zugangspunkt**, der nur Funk in Kabel übersetzt. Adressvergabe, Regeln und Protokolle bleiben auf der Firewall. Achte beim Kauf auf WPA3, mehrere Netze mit VLAN und vor allem darauf, wie lange der Hersteller Updates zusagt.

## Anwendungen und Daten schützen {#protecting-applications-and-data}

### Der Webproxy als Empfang

Statt jede Anwendung einzeln zu veröffentlichen, steht davor ein **vorgeschalteter Webproxy** (reverse proxy). Er nimmt alle Anfragen an und reicht sie weiter. Dort erledigst du an *einer* Stelle, was sonst zwanzigmal nötig wäre: TLS und Zertifikate, Anmeldung mit zweitem Faktor, Protokolle, Begrenzung der Anfragen. OpenBSD bringt mit `relayd` ein passendes Programm mit, verbreitet sind auch nginx, HAProxy und Caddy. Kapitel @web-proxy baut einen mit nginx, mit allen vier Aufgaben.

### Drei Ebenen

Webproxy, Anwendung und Datenbank stehen in getrennten Netzen oder schützen sich wenigstens mit Host-Firewalls voreinander. Die Datenbank nimmt nur Verbindungen der Anwendung an, die sie braucht. Wer den Webserver übernimmt, steht dann immer noch vor einer verschlossenen Tür. Regel 11 läuft damit von der schwächeren in die stärkere Zone. Sie ist der dritte Ausweg aus Abschnitt @who-may-start-the-connection und deshalb so eng: eine Quelle, ein Ziel, ein Port.

### Zugriff nach Rolle statt nach Standort

„Aus dem Verwaltungsnetz“ ist ein schwaches Argument, wenn dort auch ein fremder Laptop stecken kann. Der Grundgedanke von **Zero Trust** lautet: Aus dem Ort im Netz folgt kein Vertrauen [8]. Jeder Zugriff wird für sich geprüft: Wer ist es, mit welchem Gerät, auf welche Anwendung?

Das ist eine Richtung, kein Produkt zum Kaufen. Fang mit diesen Schritten an:

1. Eine zentrale Anmeldung mit zweitem Faktor vor allen wichtigen Anwendungen.
2. Netzzugang nach Person: 802.1X im Kabel- und Funknetz (Abschnitt @wi-fi-with-a-personal-login), VPN-Gruppen nach Rolle.
3. Zusätzliche Bedingungen für Kritisches: Die Prüfungsverwaltung öffnet sich nur auf verwalteten Geräten. Prüfen kann der Webproxy das mit Client-Zertifikaten (Abschnitt @client-certificates-the-visitor-shows-an-id-too). Dieselbe Frage zwischen Programmen behandelt Abschnitt @which-service-may-call-which.

Zonen werden dadurch nicht überflüssig. Sie fangen auf, was bei der Prüfung durchrutscht.

### Wo pf an Grenzen stößt

pf entscheidet nach Adressen, Ports und Verbindungen. Es erkennt nicht, ob hinter Port 443 die Lernplattform oder eine Tauschbörse steckt, und kennt keine Benutzernamen, außer mit `authpf`. Brauchst du das, ergänzt du pf durch den Webproxy, durch Angriffserkennung (Kapitel @monitoring) oder durch ein Produkt mit Anwendungserkennung. Bedenke dabei: Solche Geräte müssen verschlüsselten Verkehr aufbrechen, sind selbst Angriffsziel und an einer Hochschule ein Thema für Datenschutz und Personalrat.

## Forschungsdaten: der Sonderweg {#research-data-the-special-route}

Die Astrophysik will jede Nacht 40 Terabyte von einem Teleskop holen. Durch eine Firewall, die jedes Paket prüft, geht das zu langsam. Die übliche Reaktion, eine Ausnahme „alles erlauben“ für diesen Rechner, ist die schlechteste.

Bewährt hat sich ein Aufbau mit dem Namen **Science DMZ**, den das amerikanische Forschungsnetz ESnet entwickelt hat [9]. Die Idee:

- Der Übertragungsrechner steht *außerhalb* der allgemeinen Firewall in einem eigenen, schnellen Netz nahe am Internetanschluss.
- Er tut *nur* das: große Daten übertragen. Keine E-Mail, kein Browser, keine Benutzerkonten für alle.
- Geschützt wird er durch einfache Filterlisten im Router (access control list, ACL; nur bekannte Partner, nur bestimmte Ports), durch Härtung und durch Überwachung.
- Ins Institut gelangen die Daten von dort wie aus jeder fremden Quelle, also durch die Firewall.

Auch das ist eine Zone mit eigenen Regeln und gehört in den Plan.

## Zwei Firewalls {#two-firewalls}

Eine Firewall für zehntausend Personen darf nicht ausfallen, auch nicht für Updates. In Kapitel @running-pf hast du CARP und pfsync kennengelernt. Für jede Zone gibt es eine gemeinsame Adresse, die als Gateway dient. Beide Geräte brauchen dafür eigene Adressen, zum Beispiel `.2` und `.3`, und teilen sich die `.1`. `/etc/hostname.carp130` auf dem ersten Gerät:

```text {on="fw, OpenBSD 8.0" file="/etc/hostname.carp130"}
inet 10.20.130.1 255.255.255.0 10.20.130.255 vhid 130 carpdev vlan130 pass SECRET advskew 0
```

Auf dem zweiten steht `advskew 100`. Ein eigenes Kabel zwischen beiden überträgt die Zustände, `/etc/hostname.pfsync0`:

```text {on="fw, OpenBSD 8.0" file="/etc/hostname.pfsync0"}
syncdev vio3 up
```

Die Reihenfolge zählt. Mit `up syncdev vio3` meldet OpenBSD 8.0 „Device not configured“, und pfsync bleibt aus. Ob es läuft, zeigt `ifconfig pfsync0`: Dort müssen `UP` und `syncdev: vio3` stehen.

Das Regelwerk aus Abschnitt @the-rule-set-limits-from-the-center-decisions-on-site braucht für das Paar zwei weitere Zeilen, direkt nach `antispoof`:

```text {on="fw, OpenBSD 8.0, pf"}
pass quick on vlan inet proto carp keep state (no-sync)
pass quick on vio3 inet proto pfsync keep state (no-sync)
```

`vlan` steht hier für alle VLAN-Schnittstellen zusammen. Ohne die erste Zeile hört die Reserve die Meldungen der aktiven Firewall nicht. Dann halten sich *beide* für zuständig. Das `quick` ist nötig, weil sonst die spätere Sperre `block out log on $institutes` auch die CARP-Meldungen in die Institutsnetze trifft. Prüfe nach dem Laden mit `ifconfig carp`, dass ein Gerät überall `MASTER` und das andere überall `BACKUP` zeigt.

Damit beim Ausfall einer einzelnen Schnittstelle *alle* Zonen gemeinsam wechseln, setzt man auf beiden `net.inet.carp.preempt=1`. Sonst kann ein Gerät für die eine und das andere für die andere Zone zuständig sein, und Antworten kommen an der falschen Firewall an.

Der Gewinn zeigt sich im Alltag: Updates spielst du erst auf der Reserve ein, schaltest um, prüfst und aktualisierst dann die andere. Regeln müssen auf beiden gleich sein. Verteile sie deshalb aus der Versionsverwaltung, nie von Hand.

## Der schwierige Teil: Menschen und Ausnahmen {#the-hard-part-people-and-exceptions}

Technisch ist das alles lösbar. Schwierig wird es am Dienstag um 14 Uhr, wenn eine Professorin anruft: „Morgen kommt der Projektpartner, und nichts geht.“

### Ausnahmen mit Ablaufdatum

Ausnahmen wird es immer geben. Gefährlich werden sie, wenn sie bleiben. Eine **Ausnahme mit Ablaufdatum** (time-limited exception) hat immer fünf Angaben: Zweck, Person, Quelle und Ziel, Schutzmaßnahme, Ende. Trage das Ende so in die Regel ein, dass ein Programm es findet:

```text {on="fw, OpenBSD 8.0, pf"}
pass out inet proto tcp from 10.20.140.0/24 to $instrument port 443   # (P1) evaluation, until 2027-03-31
```

Dieses kleine Skript meldet jede Nacht, was abgelaufen ist:

```sh {on="fw, OpenBSD 8.0" file="expired.sh"}
#!/bin/sh
# expired.sh: shows temporary rules whose date has passed
today=$(date +%Y-%m-%d)
for f in "$@"; do
    awk -v today="$today" -v file="$f" '
        match($0, /until [0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]/) {
            date = substr($0, RSTART + 6, 10)
            if (date < today)
                print file ":" FNR ": expired on " date ": " $0
        }' "$f"
done
```

Du übergibst ihm die Hauptdatei und die Dateien der Institute:

```console {on="fw, OpenBSD 8.0"}
# sh expired.sh /etc/pf.conf /etc/pf.institute.*
```

Eine Verlängerung ist erlaubt, muss aber beantragt werden. Schon dieser kleine Aufwand lässt die meisten Ausnahmen von selbst verschwinden. Genau solche Reste haben in Abschnitt @six-days-in-february den Weg geebnet.

### Alte Geräte

Der Messrechner mit dem Betriebssystem von 2008 lässt sich nicht aktualisieren, weil die Software des Mikroskops nichts anderes kennt. Verbieten hilft nicht, er würde heimlich weiterlaufen. Sperre ihn stattdessen in eine eigene kleine Zone: Er darf nichts von sich aus, auf ihn darf nur ein einziger Auswertungsrechner zugreifen, und Dateien wandern über eine Zwischenablage mit Virenprüfung. Dazu ein Eintrag in der Risikoliste mit dem Namen der Person, die das Restrisiko angenommen hat.

### Räume und Verteiler

Ein Campus hat Dutzende Technikräume, und in jedem steht ein Switch, an dem mehrere Zonen hängen. Wer davorsteht, umgeht jede Regel auf der Firewall. Führe sie deshalb als eigene Liste: Raum, was darin steht, wer einen Schlüssel hat, wer ihn zuletzt geprüft hat. Lagerraum für Putzmittel und Verteiler vertragen sich nicht. Fremdfirmen bekommen Begleitung oder wenigstens einen Eintrag im Schlüsselbuch (Kapitel @visitors-and-providers).

### Der Switch passt mit auf

Die Firewall sieht nur, was zwischen den Zonen läuft. Innerhalb einer Zone steht allein der **Switch** zwischen den Geräten. Ein verwaltbarer Switch kann dort Angriffe abwehren, die in Kapitel @common-attacks nur genannt sind:

| Funktion | Wehrt ab | Stolperstelle |
|---|---|---|
| **Unbenutzte Anschlüsse aus,** sonst in ein leeres VLAN | das Notebook an der Dose im Flur | jemand muss sie bei Bedarf einschalten |
| **Port Security:** nur wenige Hardwareadressen je Anschluss | den heimlichen zweiten Switch | Dockingstationen und Telefone zählen mit |
| **DHCP Snooping:** Adressen verteilt nur der Anschluss des echten Servers | den falschen Router, der sich per DHCP einträgt | erst den Anschluss des Servers als vertrauenswürdig eintragen |
| **Dynamic ARP Inspection:** vergleicht ARP mit der Liste aus DHCP Snooping | ARP-Spoofing | Geräte mit fester Adresse fehlen in der Liste und fliegen aus dem Netz [11] |

Die letzten beiden gehören zusammen und werden in dieser Reihenfolge eingeschaltet. Lass die Liste erst einige Tage wachsen und trage Drucker und Server mit fester Adresse von Hand ein. Beginne mit *einem* VLAN, in dem du selbst sitzt.

**Der Switch ist auch ein Rechner.** Er braucht Updates, ein eigenes Passwort statt des Werkspassworts, ein Ablaufdatum für den Support und eine Sicherung seiner Konfiguration. Verwaltet wird er nur aus dem Verwaltungsnetz und mit SSH oder HTTPS, nie mit Telnet. Unbenutzte Anschlüsse abzuschalten und die Verwaltung abzutrennen, steht auch in den Anforderungen des BSI [10].

Die Namen unterscheiden sich je nach Hersteller. Ein billiger Switch ohne Verwaltung kann nichts davon.

### Wer entscheidet?

| Aufgabe | Institut | Rechenzentrum | Leitung |
|---|---|---|---|
| Bedarf melden | verantwortlich | berät | – |
| Regeln im eigenen Anker | verantwortlich | prüft Form und Wirkung | – |
| Zentrale Grenzen | wird gehört | verantwortlich | beschließt |
| Ausnahme von zentralen Grenzen | beantragt | bewertet | entscheidet, übernimmt das Risiko |
| Abschalten im Notfall | wird informiert | handelt sofort | hat es vorab erlaubt |

Die letzte Zeile muss *vor* dem Notfall beschlossen sein. An der BHT vergingen zwischen dem ersten Alarm und dem Trennen der Leitung rund 45 Minuten. Wer dann erst klären muss, ob er das darf, braucht länger.

## Einführen, ohne den Betrieb zu stoppen {#introducing-it-without-stopping-the-work}

Niemand kann ein flaches Netz über Nacht in zehn Zonen teilen. Bewährt hat sich dieser Weg:

1. **Beobachten.** Lege die Zonen an, erlaube aber zunächst alles und zeichne auf: `pass in log on vlan130`. Nach vier Wochen weißt du, wer wirklich mit wem spricht.
2. **Das Nötige erlauben.** Schreibe aus den Aufzeichnungen und Gesprächen die Regeln.
3. **Warnen statt sperren.** Setze `pass in log` ans Ende für alles, was *noch keine* Regel hat. Jede Zeile im Protokoll ist jetzt ein Fall, den du übersehen hast.
4. **Sperren.** Aus dem letzten `pass` wird `block`. Wähle einen Dienstag, nicht den Freitag und nicht die Prüfungszeit. Halte den Rückweg bereit.
5. **Nächste Zone.**

Beginne dort, wo der Gewinn am größten und der Widerstand am kleinsten ist. Meist heißt das: zuerst die Technikverwaltung, dann der Fernzugang mit zweitem Faktor, dann die Datenbanken, dann die Labore, eines nach dem anderen.

## Übung: Der gestohlene Zugang

**Teil A: Planen (60 Minuten).** Fülle für eine Hochschule, eine Klinik oder deine eigene Organisation die Tabelle aus Abschnitt @first-the-data-then-the-network mit mindestens acht Anwendungen aus. Leite daraus höchstens zehn Zonen und eine Matrix ab.

**Teil B: Aufbauen (3 Stunden).** Lege auf Proxmox eine VLAN-fähige Brücke `vmbr40` ohne Netzwerkkarte an, mit den zusätzlichen Zeilen `bridge-vlan-aware yes` und `bridge-vids 2-4094`. Gib `fw` eine Karte daran. Sie heißt dort `vio3`, und diesen Namen setzt du in den Dateien `hostname.vlan…` hinter `parent` ein. Kopiere deine Debian-Vorlage fünfmal und hänge die Kopien mit `tag=` in fünf Zonen: Studierende, Physik, Informatik, Server, Datenbanken:

```console {on="Proxmox VE"}
# qm set 241 --net0 virtio,bridge=vmbr40,tag=120
```

Übernimm das Regelwerk aus Abschnitt @the-rule-set-limits-from-the-center-decisions-on-site, gekürzt auf diese Zonen.

**Teil C: Angreifen (45 Minuten).** Du bist das gestohlene Studierendenkonto. Finde mit nmap heraus, was erreichbar ist. Schreibe den kürzesten Weg zur Datenbank auf, den du dir vorstellen kannst. Wie viele Hindernisse liegen darauf?

**Teil D: Das Institut (30 Minuten).** Versuche, aus dem Anker der Physik heraus den Studierenden Zugang zu verschaffen. Gelingt es? Warum nicht?

**Teil E: Ausfall (60 Minuten, für Fortgeschrittene).** Kopiere `fw` und gib beiden Firewalls eine weitere Karte an einer eigenen Brücke. Sie heißt `vio4` und steht in deinen Dateien und Regeln für pfsync an der Stelle von `vio3` aus Abschnitt @two-firewalls. Dann richte CARP und pfsync ein und starte eine lange Dateiübertragung von der Informatik zur Physik. Schalte die aktive Firewall hart aus. Was passiert mit der Übertragung?

<details>
<summary>Lösungshinweise</summary>

**Teil C:** Direkt gibt es keinen Weg. Der kürzeste führt über drei Hindernisse: eine Schwachstelle in der Webanwendung, dann den Ausbruch aus der Anwendung auf den Server, dann die Zugangsdaten der Anwendung zur Datenbank. Jede Station hinterlässt Spuren. Um die erste geht es in Kapitel @owasp, um die Spuren in Kapitel @monitoring.

**Teil D:** Es gelingt nicht. Pakete der Studierenden an die Labore werden schon beim Eingang an `vlan120` gesperrt, denn Regel 12 nennt dieses Netz nicht. Der Anker der Physik wird für sie nie gelesen.

**Teil E:** Die Übertragung stockt kurz (in unserem Test sieben Sekunden) und läuft dann weiter, weil die zweite Firewall die Zustandstabelle schon kennt. Bricht sie ab, prüfe zuerst pfsync und ob beide Geräte dasselbe Regelwerk geladen haben.

</details>

### So prüfst du deine Lösung

- Für jede Zone ist gemessen, was aus dem Netz der Studierenden erreichbar ist.
- Kein Nutzernetz erreicht Datenbanken oder Technikverwaltung.
- Ein Institut kann seinen Bereich ändern, ohne einen anderen zu beeinflussen. Auch das ist getestet.
- Jede Ausnahme hat ein Datum, und das Skript findet sie.

## Zusammenfassung

- In großen Netzen ist immer irgendein Konto gestohlen. Plane danach, wie weit es reicht.
- Zuerst Daten und Anwendungen nach Schutzbedarf ordnen, dann Zonen ziehen.
- Jedes Labor ist eine eigene Zone, die Technikverwaltung eine Insel mit Sprungrechner.
- Zentral wird begrenzt, vor Ort entschieden. Anker setzen das technisch durch.
- Im WLAN meldet sich jede Person mit eigenem Konto an, und ihr Gerät prüft das Zertifikat der Gegenseite.
- Anwendungen stehen hinter einem Webproxy, Datenbanken hinter den Anwendungen.
- Vertrauen folgt aus Person, Gerät und Zweck, nicht aus dem Ort im Netz.
- Ausnahmen haben ein Ablaufdatum.
- Eingeführt wird schrittweise: beobachten, erlauben, warnen, sperren.

### Kontrollfragen

1. Warum reicht es nicht, alle Labore in eine gemeinsame Zone zu legen?
2. Ein Institut möchte seinen Messrechner direkt aus dem Internet erreichbar machen. Was bietest du stattdessen an?
3. Weshalb steht die Sperre zum Kern mit `quick` ganz oben und nicht unten?
4. Was hätte im Fall aus Abschnitt @six-days-in-february ein zweiter Faktor am VPN verhindert, was nicht?
5. Beim Verbinden mit eduroam erscheint ein unbekanntes Zertifikat. Was tust du?

<details>
<summary>Antworten</summary>

1. Dann wäre ein befallener Rechner in einem Labor sofort Nachbar aller anderen. Genau so breiteten sich die Angreifer in der Fallstudie aus.
2. Je nach Bedarf einen Zugang über das VPN mit zweitem Faktor, eine Veröffentlichung über den Webproxy oder, bei großen Datenmengen, einen Übertragungsrechner in einer Science DMZ.
3. Mit `quick` endet dort die Suche, und keine spätere Regel, auch kein Anker, kann sie aufheben. Unten ohne `quick` würde sie zwar auch gelten, könnte aber von einem Anker mit `quick` überholt werden.
4. Das erbeutete Passwort allein hätte nicht gereicht. Gegen ein übernommenes Gerät oder eine Schwachstelle im VPN selbst hätte er nicht geholfen. Deshalb braucht es zusätzlich die Zonen.
5. Abbrechen und nicht bestätigen. Die Einrichtung mit CAT wiederholen und beim Rechenzentrum nachfragen, ob das Zertifikat gewechselt wurde.

</details>

### Neue Begriffe

VLAN, 802.1X, RADIUS, Sprungrechner, Vorgeschalteter Webproxy, Science DMZ, Zero Trust, Ausnahme mit Ablaufdatum, Delegierte Regelpflege. Kurze Erklärungen stehen im Glossar (Kapitel @glossary).

### Ausblick

Die Wege sind begrenzt. In der Fallstudie genügte am Ende aber auch ein schwaches Passwort auf drei Servern. Kapitel @hardening-servers kümmert sich um die Rechner selbst.

## Quellen {-}

1. Berliner Hochschule für Technik: Post-Mortem-Bericht zum Akira-Cyberangriff, 29. April 2024, <https://bht-berlin.de/fileadmin/oe/hrz/akira-post-mortem.pdf>. Die Uhrzeiten im Bericht sind in UTC angegeben.
2. BSI: IT-Grundschutz-Kompendium, Edition 2023, Bausteine NET.1.1 und NET.3.2, <https://www.bsi.bund.de>
3. OpenBSD PF User’s Guide, Abschnitte „Anchors“ und „Firewall Redundancy with CARP and pfsync“, <https://www.openbsd.org/faq/pf/>
4. RWTH Aachen, IT Center: Warum das Zertifikat bei eduroam geprüft werden muss, <https://blog.rwth-aachen.de/itc/?p=16057>
5. eduroam Configuration Assistant Tool, <https://cat.eduroam.org>
6. OpenBSD-Handbuchseite ifconfig(8), <https://man.openbsd.org/ifconfig.8>
7. OpenBSD FAQ, Teil 6: Networking, <https://www.openbsd.org/faq/faq6.html>
8. NIST SP 800-207: Zero Trust Architecture, August 2020, <https://csrc.nist.gov/pubs/sp/800/207/final>
9. Dart u. a.: The Science DMZ. A Network Design Pattern for Data-Intensive Science, <https://escholarship.org/uc/item/9h875207>
10. BSI: IT-Grundschutz-Kompendium, Edition 2023, Baustein NET.3.1 Router und Switches, Anforderungen A1, A13 und A19, <https://www.bsi.bund.de/SharedDocs/Downloads/DE/BSI/Grundschutz/IT-GS-Kompendium/XML_Kompendium_2023.xml?__blob=publicationFile&v=4>
11. Cisco: Troubleshoot Dynamic ARP Inspection (DAI), <https://www.cisco.com/c/en/us/support/docs/switches/lan-switch-software/222274-troubleshoot-dynamic-arp-inspection-dai.html>

<!-- translated from a2ed2110eb6f073b5d01f4fb48bc9d27902add8a -->
