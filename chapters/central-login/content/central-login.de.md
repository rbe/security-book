# Zentrale Anmeldung und Administratorkonten

**Lernziel:** Nach diesem Kapitel kannst du Konten an einer Stelle verwalten, Administratorkonten so aufteilen, dass ein übernommener Arbeitsplatz nicht das ganze Netz öffnet, und beides nachweisen.

**Voraussetzungen:** Kapitel @lab, @cryptography, @hardening-servers und @server-backup.

> **Zum Stand:** Die Domäne, die Anmeldungen und alle Gegenproben liefen im Dezember 2026 mit Samba 4.22 auf Debian 13, mit drei Rechnern in Containern. Die Angaben zu Windows und zu Microsoft Entra ID stammen aus der Dokumentation von Microsoft und wurden nicht ausprobiert. Die Befehle für Proxmox wurden mit Version 9.3 in einem Container ausgeführt, die Einrichtung des zweiten Faktors in der Weboberfläche nicht. Einzelheiten zu den Befehlen von Samba stehen in den Handbuchseiten [7]. LAPS wurde nicht ausprobiert, auch nicht mit der Samba-Domäne. Der Abschnitt dazu folgt der Dokumentation von Microsoft.

## Ein Passwort im Arbeitsspeicher {#a-password-in-memory}

Erinnere dich an den dritten Tag des Angriffs in Kapitel @university-network. Die Angreifer waren auf einem Server des Rechenzentrums angekommen, mit einem schwachen Passwort für ein altes, lokales Konto. Das war ärgerlich, aber es war *ein* Server. Dann lasen sie seinen Arbeitsspeicher aus und fanden dort vermutlich die Zugangsdaten eines zentralen Administrators [1]. Der hatte sich irgendwann einmal auf diesem Server angemeldet, wahrscheinlich, um etwas zu reparieren.

Vier Tage später fuhren sie 252 Server herunter und begannen zu verschlüsseln.

Wo immer du dich anmeldest, lässt du etwas zurück: ein Ticket, einen Hash, manchmal das Passwort selbst. Ist der Rechner übernommen, gehört das dem Einbrecher. Das mächtigste Konto des Netzes gehört deshalb nur auf Rechner, die so gut geschützt sind wie dieses Konto selbst. Darum geht es in diesem Kapitel. Vorher brauchst du eine zentrale Anmeldung, denn ohne sie gibt es kein solches Konto.

## Was eine zentrale Anmeldung leistet {#what-a-central-login-does}

Mit drei Rechnern kommst du ohne sie aus. Jeder hat seine eigenen Konten, und wenn jemand geht, sperrst du dreimal. Mit fünfzehn Rechnern vergisst du einen. Ein **Verzeichnisdienst** (directory service) führt alle Konten und Gruppen an einer Stelle. Die Rechner fragen dort nach. Das bringt dir:

- ein Passwort je Mensch, das an einer Stelle den Regeln entspricht,
- ein Schalter, der jemanden überall aussperrt,
- Rechte über Gruppen, die auf allen Rechnern dasselbe bedeuten,
- eine Stelle, an der alle Anmeldungen aufgezeichnet werden.

Der Preis steht in Kapitel @university-network in der Zeile mit dem Schutzbedarf „sehr hoch“: Wer den Verzeichnisdienst beherrscht, beherrscht alles.

Diese Namen begegnen dir dabei:

| Name | Was es ist |
|---|---|
| LDAP (Lightweight Directory Access Protocol) | Sprache, in der man ein Verzeichnis befragt |
| **Kerberos** | Verfahren zur Anmeldung. Du bekommst einmal am Tag ein Ticket und zeigst es bei jedem Dienst vor. Dein Passwort geht dabei nicht über das Netz |
| **Active Directory** (AD) | Das Produkt von Microsoft: Verzeichnis, Kerberos, DNS und Richtlinien für Windows-Rechner. Die Gesamtheit aus Konten und Rechnern heißt **Domäne** (domain) |
| **Domänencontroller** (domain controller) | Der Server, auf dem das läuft |
| Samba | Freie Software, die einen Domänencontroller stellen kann, auch für Windows-Rechner |
| Microsoft Entra ID | Anmeldedienst in der Cloud, etwa für Microsoft 365. Er spricht andere Protokolle und ist kein Active Directory, lässt sich aber mit einem verbinden |

Brauchst du das? Ein Büro mit fünf Leuten, die ohnehin alles in Microsoft 365 oder bei einem anderen Anbieter erledigen, hat seine zentrale Anmeldung dort. Einen eigenen Domänencontroller betreibst du, wenn es viele Rechner und eigene Server gibt. Die Regeln aus dem nächsten Abschnitt gelten in beiden Fällen.

## Drei Ebenen, drei Konten {#three-tiers-three-accounts}

Teile alle Rechner danach ein, was geschieht, wenn jemand sie übernimmt:

- **Ebene 0** (tier 0): Wer das hat, hat alles. Der Domänencontroller, der Proxmox-Host, der Sicherungsrechner.
- **Ebene 1** (tier 1): Server mit Daten und Anwendungen.
- **Ebene 2** (tier 2): Arbeitsplätze. Hier werden Anhänge geöffnet.

![Jede Ebene hat ein eigenes Konto; Anmeldungen auf einer Ebene darunter sind gesperrt](../images/tiers.de.svg)

*Abbildung: Ein Konto meldet sich nur auf seiner Ebene an. Der rote Weg wäre bequem, und vermutlich genau ihn nahm der Angriff aus Kapitel @university-network.*

Diese Aufteilung heißt **Ebenenmodell** (tier model). Sie besteht aus fünf Regeln:

1. **Für die tägliche Arbeit ein gewöhnliches Konto,** auch für Jonas. Post und Browser laufen nie mit Administratorrechten.
2. **Für die Verwaltung ein zweites, persönliches Konto,** erkennbar am Namen, hier `jonas-adm`. Es hat kein Postfach.
3. [**Kein Konto meldet sich auf einer niedrigeren Ebene an.**]{#no-lower-tier} `jonas-adm` geht nicht an Miras Arbeitsplatz, auch nicht „nur kurz“.
4. **Das Domänenkonto `Administrator` bleibt im Umschlag.** Es wird nur gebraucht, um die Domäne selbst zu ändern. Microsoft empfiehlt dasselbe: In die Gruppe *Domain Admins* gehört im Alltag niemand [2].
5. **Alles ab Ebene 1 verlangt einen zweiten Faktor.**

Und wer repariert den Arbeitsplatz von Mira? Ein *lokales* Konto dieses Rechners, mit einem Passwort, das nur dort gilt (Abschnitt @the-seven-steps, Schritt 3). Wird der Rechner übernommen, ist damit nur er verloren.

> **Merksatz:** [Regel 3](#no-lower-tier) darf nicht vom guten Willen abhängen. Die Rechner müssen falsche Anmeldungen ablehnen, und du musst es ausprobiert haben.

## Eine Domäne im Labor {#a-domain-in-the-lab}

Drei Rechner genügen: `accounts` wird Domänencontroller, `office` spielt den Arbeitsplatz, `admin` spielt einen Server. `web` bleibt draußen. Ein Rechner, der aus fremden Netzen erreichbar ist, soll keine Verbindung zum wertvollsten Server im Haus haben.

Lege vorher Sicherungspunkte von `admin` und `office` an, denn nach der Übung kehrst du dorthin zurück. `office` richtest du nach Abschnitt @building-the-lab ein, falls es noch nicht geschehen ist.

### Der Domänencontroller

Der neue Rechner entsteht aus der Vorlage und hängt zuerst an `vmbr0`, um Programme zu laden:

```console {on="Proxmox VE"}
# qm clone 900 215 --name accounts --full
# qm start 215
```

Lade zuerst die Pakete, die später auf `admin` und `office` gebraucht werden. Die beiden haben kein Internet, stammen aber aus derselben Vorlage. Danach kommt Samba selbst:

```console {on="accounts, Debian 13"}
accounts# apt update
accounts# install -d /var/tmp/member
accounts# apt install --download-only -o Dir::Cache::archives=/var/tmp/member \
    winbind libpam-winbind libnss-winbind krb5-user smbclient
accounts# apt install samba-ad-dc winbind krb5-user smbclient bind9-dnsutils
accounts# poweroff
```

Fragt die Installation nach einem Standard-Realm, lass das Feld leer. Hänge `accounts` dann mit `qm set 215 --net0 virtio,bridge=vmbr10` ins LAN und gib ihm wie in Abschnitt @building-the-lab Name, SSH-Schlüssel und die Adresse `10.10.10.5`. In `/etc/hosts` muss der Name auf diese Adresse zeigen und nicht auf `127.0.1.1`:

```text {on="accounts, Debian 13"}
10.10.10.5  accounts.ad.lab.example  accounts
```

Die Domäne heißt `ad.lab.example`. Nimm im echten Netz einen Unterbereich eines Namens, der dir gehört. Das Passwort, das der Befehl verlangt, gehört dem Konto `Administrator`. Denk dir ein langes aus und schreibe es auf Papier.

```console {on="accounts, Debian 13, Samba"}
accounts# systemctl disable --now smbd nmbd winbind
accounts# rm /etc/samba/smb.conf
accounts# samba-tool domain provision --realm=AD.LAB.EXAMPLE --domain=LAB \
    --server-role=dc --dns-backend=SAMBA_INTERNAL
accounts# cp /var/lib/samba/private/krb5.conf /etc/krb5.conf
accounts# systemctl unmask samba-ad-dc
accounts# systemctl enable --now samba-ad-dc
```

Der Domänencontroller ist auch der DNS-Server der Domäne. Trage ihn auf allen drei Rechnern in `/etc/resolv.conf` ein und prüfe, ob er antwortet:

```console {on="accounts, Debian 13, Samba"}
accounts# cat /etc/resolv.conf
search ad.lab.example
nameserver 10.10.10.5
accounts# host -t SRV _ldap._tcp.ad.lab.example
_ldap._tcp.ad.lab.example has SRV record 0 100 389 accounts.ad.lab.example.
```

> **Praxistipp:** Kerberos verträgt nur wenige Minuten Unterschied zwischen den Uhren. Scheitern plötzlich alle Anmeldungen zugleich, sieh zuerst nach der Uhrzeit.

### Passwortregeln

Die Voreinstellung stammt aus einer anderen Zeit:

```console {on="accounts, Debian 13, Samba"}
accounts# samba-tool domain passwordsettings show
Password complexity: on
Minimum password length: 7
Maximum password age (days): 42
Account lockout threshold (attempts): 0
...
```

Sieben Zeichen sind zu wenig, und beliebig viele Rateversuche sind zu viele. Der Wechsel alle 42 Tage führt zu „Sommer2026!“ und danach zu „Herbst2026!“. Besser sind lange Passwörter, die bleiben dürfen, und eine Bremse:

```console {on="accounts, Debian 13, Samba"}
accounts# samba-tool domain passwordsettings set --min-pwd-length=12 --max-pwd-age=0 \
    --complexity=off --account-lockout-threshold=10 --account-lockout-duration=15 \
    --reset-account-lockout-after=15
```

Nach zehn Fehlversuchen ist das Konto fünfzehn Minuten gesperrt. Stelle die Schwelle nicht auf drei, sonst sperrt dir jeder Spaßvogel mit einer Namensliste die Belegschaft aus.

### Konten und Gruppen

```console {on="accounts, Debian 13, Samba"}
accounts# samba-tool user create mira
accounts# samba-tool user create jonas-adm --description="Manages servers"
accounts# samba-tool group add office
accounts# samba-tool group add server-admins
accounts# samba-tool group addmembers office mira
accounts# samba-tool group addmembers server-admins jonas-adm
```

Das Verwaltungskonto kommt zusätzlich in die Gruppe **Protected Users**. Der Domänencontroller nimmt von ihren Mitgliedern das alte Verfahren NTLM (NT LAN Manager) nicht mehr an, dessen Hashes sich nach einem Diebstahl direkt weiterbenutzen lassen (pass the hash), und auf Windows-Rechnern bleibt weniger von ihnen im Speicher zurück [3]:

```console {on="accounts, Debian 13, Samba"}
accounts# samba-tool group addmembers "Protected Users" jonas-adm
```

Konten für Dienste und Rechner gehören dort nicht hinein. Bei Mitgliedern von *Domain Admins* warnt Microsoft davor, sich auszusperren: Probiere es mit einem aus, bevor alle folgen.

Die Gegenprobe erzwingt einmal NTLM und einmal Kerberos:

```console {on="accounts, Debian 13, Samba"}
accounts# smbclient //accounts.ad.lab.example/netlogon -U jonas-adm --use-kerberos=off -c ls
session setup failed: NT_STATUS_ACCOUNT_RESTRICTION
accounts# smbclient //accounts.ad.lab.example/netlogon -U jonas-adm --use-kerberos=required -c ls
  .                                   D        0  Thu Dec 24 09:12:07 2026
...
```

## Rechner anschließen {#joining-computers}

### Ein Konto nur für den Beitritt

Ein Rechner tritt der Domäne mit dem Passwort eines Kontos bei, das dazu berechtigt ist. Die meisten Anleitungen nehmen `Administrator`. Du würdest also das wertvollste Passwort der Reihe nach in jeden Arbeitsplatz tippen, und [Regel 3](#no-lower-tier) wäre schon am ersten Tag gebrochen. Lege lieber ein Konto an, das nichts kann, außer neue Rechner aufzunehmen:

```console {on="accounts, Debian 13, Samba"}
accounts# samba-tool user create joiner
accounts# wbinfo -n joiner
S-1-5-21-222636298-189783016-1751437086-1110 SID_USER (1)
accounts# samba-tool dsacl set \
    --objectdn="CN=Computers,DC=ad,DC=lab,DC=example" \
    --sddl="(OA;;CC;bf967a86-0de6-11d0-a285-00aa003049e2;;S-1-5-21-...-1110)"
```

Die lange Nummer am Ende ist die deines Kontos aus der Ausgabe davor. Die andere bezeichnet die Objektart „Computer“ und ist überall gleich. `CC` heißt: darf anlegen, sonst nichts.

### Auf `office` und `admin`

Kopiere den Ordner `/var/tmp/member` auf beide Rechner und installiere die Pakete von dort:

```console {on="office, Debian 13, Samba"}
office# apt install /var/tmp/member/*.deb
```

Dann kommen zwei Dateien. In `/etc/krb5.conf`:

```text {on="office, Debian 13, Samba" file="/etc/krb5.conf"}
[libdefaults]
    default_realm = AD.LAB.EXAMPLE
    dns_lookup_kdc = true
```

Und in `/etc/samba/smb.conf`:

```text {on="office, Debian 13, Samba" file="/etc/samba/smb.conf"}
[global]
    workgroup = LAB
    realm = AD.LAB.EXAMPLE
    security = ads
    idmap config * : backend = tdb
    idmap config * : range = 3000-7999
    idmap config LAB : backend = rid
    idmap config LAB : range = 10000-999999
    winbind use default domain = yes
    template shell = /bin/bash
    template homedir = /home/%U
```

Die Zeilen mit `idmap` sorgen dafür, dass jedes Konto auf jedem Rechner dieselbe Nummer bekommt. Jetzt der Beitritt:

```console {on="office, Debian 13, Samba"}
office# net ads join -U joiner
Using short domain name -- LAB
Joined 'OFFICE' to dns domain 'ad.lab.example'
office# systemctl restart winbind
office# pam-auth-update --enable winbind mkhomedir
```

Ergänze in `/etc/nsswitch.conf` am Ende der Zeilen `passwd:` und `group:` das Wort `winbind`, falls es dort fehlt. Danach kennt der Rechner Konten, die auf ihm nie angelegt wurden:

```console {on="office, Debian 13, Samba"}
office# wbinfo -t
checking the trust secret for domain LAB via RPC calls succeeded
office# id mira
uid=11103(mira) gid=10513(domain users) groups=10513(domain users),11103(mira),11106(office)
```

Sind alle Rechner beigetreten, sperre das Beitrittskonto bis zum nächsten Mal mit `samba-tool user disable joiner`.

### Wer darf wohin?

Bis hierher darf *jedes* Konto der Domäne auf *jeden* Rechner, auch `Administrator`. Die Einschränkung ist eine Zeile in `/etc/security/pam_winbind.conf`. Auf `office`:

```text {on="office, Debian 13, Samba" file="/etc/security/pam_winbind.conf"}
[global]
require_membership_of = LAB\office
```

Auf `admin` steht dort `LAB\server-admins`, und diese Gruppe bekommt `sudo`:

```console {on="admin, Debian 13"}
admin# visudo -f /etc/sudoers.d/server-admins
admin# cat /etc/sudoers.d/server-admins
%server-admins ALL=(ALL:ALL) ALL
```

Melde dich nun mit jedem Konto an jedem Rechner an der Konsole an und schreibe das Ergebnis in eine Tabelle. So muss sie aussehen:

| Konto | `office` | `admin` |
|---|---|---|
| `mira` | ja | nein |
| `jonas-adm` | **nein** | ja, mit `sudo` |
| `Administrator` | **nein** | **nein** |

Die beiden unteren Zeilen sind das Ebenenmodell. Wer jetzt `office` übernimmt, kann lange im Speicher suchen.

## Die Hintertür: SSH-Schlüssel {#the-back-door-ssh-keys}

Das Konto von Mira wird gesperrt. Mira hat aber vor Monaten einen SSH-Schlüssel auf dem Rechner hinterlegt:

```console {on="accounts/office, Debian 13"}
accounts# samba-tool user disable mira
$ ssh mira@10.10.10.30
mira@office:~$
```

Die Tür steht offen. Beim Schlüssel prüft SSH die Datei `authorized_keys` und fragt den Domänencontroller nicht nach dem Passwort. In unserem Test war das gesperrte Konto trotzdem willkommen, und auf `admin` kam Mira sogar hinein, ohne in der richtigen Gruppe zu sein. Beide Schalter aus dem letzten Abschnitt sitzen an der Passwortprüfung, und die findet hier nicht statt.

Zwei Einstellungen schließen das. `AllowGroups` prüft die Gruppe bei jeder Art der Anmeldung. Und für Domänenkonten verlangt SSH *beides*, Schlüssel und Passwort. Lege auf `admin` neben der Datei aus Abschnitt @the-seven-steps eine zweite an:

```text {on="admin, Debian 13" file="/etc/ssh/sshd_config.d/20-domain.conf"}
# /etc/ssh/sshd_config.d/20-domain.conf
AllowGroups server-admins
Match Group server-admins
    PasswordAuthentication yes
    AuthenticationMethods publickey,password
```

Die Gruppe `ssh-users` für lokale Konten gilt weiter, denn `AllowGroups` aus beiden Dateien zählt zusammen. Nach `sshd -t && systemctl reload ssh` sieht die Gegenprobe so aus:

| Versuch | Ergebnis |
|---|---|
| `jonas-adm` mit Schlüssel und Passwort | angemeldet |
| nur mit Schlüssel | abgelehnt |
| nur mit Passwort | abgelehnt |
| mit beidem, Konto gesperrt | abgelehnt |
| `mira` mit Schlüssel | abgelehnt |

Nebenbei hast du damit zwei Faktoren: etwas, das Jonas besitzt, und etwas, das Jonas weiß. Liegt der Schlüssel auf einem YubiKey (Abschnitt @the-yubikey-in-operation), lässt er sich nicht einmal kopieren.

> **Vorsicht:** Eine Sperre wirkt auf *neue* Anmeldungen. Wer schon eingeloggt ist, bleibt es. Beende laufende Sitzungen von Hand, mit `loginctl terminate-user NAME`, und starte bei einem Verdacht den Rechner neu.

## Wenn die Anmeldung selbst ausfällt {#when-the-login-itself-fails}

Steht der Domänencontroller still, kommt niemand mehr irgendwo hinein, auch du nicht. Das ist der zweite Preis der zentralen Anmeldung.

**Das Notfallkonto** (break-glass account) ist ein lokales Konto auf jedem Server, unabhängig von der Domäne. Sein Passwort ist lang, je Rechner verschieden und liegt im Umschlag. Im Test meldete es sich bei abgeschaltetem Domänencontroller ohne Verzögerung an, während `mira` abgelehnt wurde. Prüfe es zweimal im Jahr und immer dann, wenn du an der Anmeldung etwas geändert hast. Jede Benutzung außerhalb der Prüfung ist ein Alarm.

**Ein zweiter Domänencontroller** hilft gegen den Ausfall der Hardware. Gegen einen Einbruch hilft er nicht, denn beide gleichen sich laufend ab, auch mit dem, was der Einbrecher ändert.

**Die Sicherung** hilft gegen beides. Samba schreibt die ganze Domäne in eine Datei:

```console {on="accounts, Debian 13, Samba"}
accounts# install -d -m 700 /srv/domain
accounts# samba-tool domain backup offline --targetdir=/srv/domain
...
Backup succeeded.
```

Darin stecken die Schlüssel aller Konten. Behandle sie wie den Umschlag: Der Sicherungsrechner aus Kapitel @server-backup holt sie ab, sonst hat niemand Zugriff. Und *er* tritt der Domäne nicht bei. Sonst öffnet dasselbe Passwort den Server und die Kopie, die dich retten soll. Dasselbe gilt für den Proxmox-Host.

### Die zwei Meldungen, auf die es ankommt

In einem kleinen Netz melden sich `Administrator` und neue Mitglieder von *Domain Admins* fast nie. Deshalb ist jede solche Meldung ein Grund, zum Telefon zu greifen. Schalte die Aufzeichnung im Abschnitt `[global]` der `smb.conf` auf `accounts` ein und starte `samba-ad-dc` neu:

```text {on="accounts, Debian 13, Samba"}
    log level = 1 auth_audit:3 dsdb_group_audit:5
```

In `/var/log/samba/log.samba` steht dann, gekürzt:

```text {on="accounts, Debian 13, Samba"}
Auth: [Kerberos KDC,ENC-TS Pre-authentication] user [Administrator@AD.LAB.EXAMPLE]
  status [NT_STATUS_WRONG_PASSWORD] remote host [ipv4:10.10.10.5:54564]
Group Change [Added] at [Thu, 24 Dec 2026 09:21:35.735708 UTC] status [Success]
  Remote host [ipv4:10.10.10.10:37620] Group [CN=Domain Admins,...] User [CN=Mira,...]
```

Wie aus so einer Zeile eine Nachricht auf deinem Telefon wird, zeigt Kapitel @monitoring.

> **Vorsicht:** Gruppen, die `root` direkt auf dem Domänencontroller mit `samba-tool` ändert, standen im Test *nicht* in dieser Datei. Wer dort `root` ist, kann auch ohne Spuren arbeiten. Vergleiche deshalb einmal im Monat `samba-tool group listmembers "Domain Admins"` mit deiner Liste auf Papier.

## Dasselbe mit Windows, Entra und Proxmox {#the-same-with-windows-entra-and-proxmox}

**Active Directory mit Windows-Rechnern.** Die Regeln sind dieselben, die Werkzeuge heißen anders. Eine Gruppenrichtlinie (Group Policy) für alle Arbeitsplätze und Server verbietet der Gruppe *Domain Admins* dort die Anmeldung. Microsoft nennt fünf Rechte, die du dafür setzt [2]: *Deny access to this computer from the network*, *Deny log on as a batch job*, *Deny log on as a service*, *Deny log on locally* und *Deny log on through Remote Desktop Services*. Auf die Domänencontroller selbst darf diese Richtlinie nicht wirken, sonst sperrst du dich aus. Um die lokalen Administratorpasswörter kümmert sich LAPS (Abschnitt @laps-no-administrator-password-twice).

**Microsoft Entra ID.** Ausführlich steht das in Abschnitt @the-administrator-accounts. Auch hier bekommt Jonas zwei Konten, und die Rolle *Global Administrator* liegt beim zweiten. Halte ein Notfallkonto bereit, das nicht an einem einzelnen Telefon hängt. Auch solche Konten müssen einen zweiten Faktor haben. Microsoft empfiehlt dafür einen Sicherheitsschlüssel oder ein Zertifikat [4]. Lege den Schlüssel in den Tresor, am besten zwei Stück an zwei Orten.

**Proxmox.** Wer den Host verwaltet, kann jede Platte jeder Maschine lesen, auch die von `accounts`. Er gehört auf Ebene 0. Arbeite nicht mit `root@pam`, sondern mit persönlichen Konten in der eigenen Benutzerverwaltung von Proxmox:

```console {on="Proxmox VE"}
# pveum group add admins --comment "Server administration"
# pveum acl modify / --groups admins --roles Administrator
# pveum user add jonas@pve --groups admins
# pveum passwd jonas@pve
```

Den zweiten Faktor richtet Jonas danach selbst in der Weboberfläche ein, unter *Datacenter, Permissions, Two Factor*. Das Passwort von `root` kommt in den Umschlag.

## LAPS: Kein Administratorpasswort zweimal {#laps-no-administrator-password-twice}

Für die Arbeitsplätze auf Ebene 2 gibt es kein Domänenkonto mit Administratorrechten, sondern ein lokales je Rechner. Ohne Domäne stehen die Passwörter im Passwortmanager (Abschnitt @windows-workplaces). In einer Domäne übernimmt das **LAPS** (Local Administrator Password Solution). Jeder Rechner denkt sich sein Passwort selbst aus, hinterlegt es im Verzeichnis und wechselt es regelmäßig. LAPS steckt in allen gepflegten Fassungen von Windows 11 und braucht Active Directory oder Entra ID als Ablage [5]. Mit Active Directory sind es vier Schritte [6]:

```console {on="Windows Server 2025"}
PS> Update-LapsADSchema
PS> Set-LapsADComputerSelfPermission -Identity Workplaces
PS> Set-LapsADReadPasswordPermission -Identity Workplaces `
      -AllowedPrincipals 'OFFICE\Workplace-Admins'
```

Der vierte ist eine Gruppenrichtlinie für die Arbeitsplätze mit dem Ablageort *Active Directory*. Danach liest ein Berechtigter das Passwort mit `Get-LapsADPassword -Identity PC7 -AsPlainText`. Auch hier folgt die Gegenprobe: Mit Miras Konto darf derselbe Befehl kein Passwort liefern. Verschlüsselt liegt es im Verzeichnis erst, wenn die Domäne auf der Funktionsebene 2016 oder höher läuft. Darunter schützen es nur die Leserechte.

## Übung: Ein Konto, drei Rechner

**Teil A: Einteilen (20 Minuten).** Schreibe alle Rechner deines echten Netzes in eine Liste und gib jedem eine Ebene. Notiere daneben, welche Konten sich dort im letzten Monat angemeldet haben. Auf Linux zeigt es `last`.

**Teil B: Die Domäne (90 Minuten).** Baue `accounts` auf, lege die Konten an und lass `office` und `admin` beitreten.

**Teil C: Der Nachweis (30 Minuten).** Fülle die Tabelle aus Abschnitt @joining-computers mit deinen eigenen Ergebnissen, vor und nach dem Eintrag `require_membership_of`.

**Teil D: Der letzte Arbeitstag (30 Minuten).** Hinterlege für `mira` einen SSH-Schlüssel auf `admin`. Sperre das Konto und zeige, dass der Schlüssel noch öffnet. Schließe die Lücke mit den Einstellungen aus Abschnitt @the-back-door-ssh-keys und zeige es noch einmal.

**Teil E: Der Ausfall (20 Minuten).** Lege auf `admin` ein Notfallkonto an, schalte `accounts` aus und melde dich damit an.

**Teil F: Alarm (15 Minuten).** Nimm `mira` von `admin` aus in *Domain Admins* auf und wieder heraus. Finde beide Zeilen im Protokoll:

```console {on="admin, Debian 13, Samba"}
admin# samba-tool group addmembers "Domain Admins" mira \
    -H ldap://accounts.ad.lab.example -U Administrator
```

Setze `admin` und `office` am Ende auf ihre Sicherungspunkte zurück und schalte `accounts` aus. Die folgenden Kapitel brauchen die Domäne nicht.

<details>
<summary>Lösungshinweise</summary>

**Teil A:** Fast immer steht dein eigenes Administratorkonto auf mehreren Ebenen. Das ist der wichtigste Fund.

**Teil B:** Findet `net ads join` keinen Domänencontroller, fragt der Rechner den falschen DNS-Server. Sieh in `/etc/resolv.conf` nach. Meldet der Beitritt `Insufficient access`, gibt es ein Rechnerkonto dieses Namens schon. Lösche es auf `accounts` mit `samba-tool computer delete NAME`.

**Teil C:** Vor dem Eintrag kommt jedes Konto überall hinein. Ändert sich danach nichts, hast du mit einem Schlüssel statt mit dem Passwort geprüft.

**Teil D:** Mira hat auf `admin` noch kein Heimatverzeichnis. Lege es als `root` an und gib ihr `.ssh` und `authorized_keys` mit den Rechten 700 und 600. Bekommt `jonas-adm` eine Absage, fehlt vermutlich der eigene Schlüssel in `authorized_keys`, denn jetzt sind beide nötig. Halte immer eine zweite Sitzung offen, während du an SSH arbeitest. Meldet SSH `Connection reset by peer`, hast du dich zu oft vertan und musst kurz warten (Abschnitt @setting-up-the-backup).

**Teil E:** Das Notfallkonto muss in die Gruppe `ssh-users`, wenn es sich über SSH anmelden soll. An der Konsole braucht es das nicht.

**Teil F:** Erscheint keine Zeile, hast du den Befehl auf `accounts` ohne `-H ldap://...` ausgeführt. Dann ändert er die Datenbank an der Aufzeichnung vorbei.

</details>

### So prüfst du deine Lösung

- Jede Zelle der Tabelle ist ausprobiert, auch die mit „nein“.
- `Administrator` kommt weder auf `office` noch auf `admin`.
- Ein gesperrtes Konto kommt auch mit Schlüssel nicht mehr auf `admin`.
- Bei ausgeschaltetem Domänencontroller kommst du mit dem Notfallkonto hinein.
- Eine Änderung an *Domain Admins* steht im Protokoll, mit Uhrzeit und Herkunft.

## Zusammenfassung

- Eine zentrale Anmeldung spart Arbeit und schafft ein Ziel, das alles öffnet.
- Wo du dich anmeldest, bleibt etwas zurück. Mächtige Konten gehören nur auf Rechner ihrer Ebene.
- Tägliche Arbeit und Verwaltung haben getrennte Konten. Das Domänenkonto `Administrator` liegt im Umschlag.
- Die Rechner lehnen falsche Anmeldungen selbst ab.
- SSH-Schlüssel laufen an der Kontosperre vorbei, solange du nicht zusätzlich das Passwort verlangst.
- Sicherungsrechner und Proxmox-Host hängen nicht an der Domäne.
- Für den Ausfall gibt es ein geprüftes Notfallkonto.

### Kontrollfragen

1. Der Drucker an Miras Arbeitsplatz streikt. Warum meldet sich Jonas dort nicht mit `jonas-adm` an?
2. Warum schützt ein zweiter Domänencontroller nicht vor Erpressungssoftware?
3. Du sperrst das Konto eines ausgeschiedenen Kollegen in der Domäne. Was bleibt womöglich offen?
4. Weshalb gehört der Sicherungsrechner nicht in die Domäne?
5. Deine Schwelle sperrt Konten nach drei Fehlversuchen. Was könnte ein Angreifer daraus machen?

<details>
<summary>Antworten</summary>

1. Sein Konto öffnet alle Server. Ist der Arbeitsplatz bereits übernommen, liefert er dem Einbrecher genau dieses Konto. Für Arbeitsplätze gibt es ein lokales Konto je Rechner.
2. Beide gleichen sich ab. Was auf dem einen gelöscht oder geändert wird, ist es kurz darauf auch auf dem anderen.
3. SSH-Schlüssel, laufende Sitzungen, lokale Konten auf einzelnen Rechnern und Zugänge bei Diensten außerhalb des Hauses.
4. Wer die Domäne übernimmt, käme sonst auch an die Sicherung und könnte sie löschen.
5. Er sperrt mit drei falschen Passwörtern je Name die ganze Belegschaft aus, ohne je ein Passwort zu kennen.

</details>

### Neue Begriffe

Verzeichnisdienst, Domäne, Domänencontroller, Active Directory, Kerberos, Ebenenmodell, LAPS. Kurze Erklärungen stehen im Glossar (Kapitel @glossary).

### Ausblick

Die Rechner sind gehärtet, die Daten gesichert, die Konten aufgeteilt. Jede dieser Maßnahmen hinterlässt Meldungen, und bisher liest sie niemand. Kapitel @monitoring bringt sie zu einem Menschen, und zwar nach Minuten statt nach sechs Tagen.

## Quellen {-}

1. Berliner Hochschule für Technik: Post-Mortem-Bericht zum Akira-Cyberangriff, 29. April 2024, <https://bht-berlin.de/fileadmin/oe/hrz/akira-post-mortem.pdf>
2. Microsoft: Appendix F, Securing Domain Admins Groups in Active Directory, <https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/plan/security-best-practices/appendix-f--securing-domain-admins-groups-in-active-directory>
3. Microsoft: Protected Users security group, <https://learn.microsoft.com/en-us/windows-server/security/credentials-protection-and-management/protected-users-security-group>
4. Microsoft: Plan for mandatory Microsoft Entra multifactor authentication, <https://learn.microsoft.com/en-us/entra/identity/authentication/concept-mandatory-multifactor-authentication>
5. Microsoft: What is Windows LAPS?, <https://learn.microsoft.com/en-us/windows-server/identity/laps/laps-overview>
6. Microsoft: Get started with Windows LAPS and Windows Server Active Directory, <https://learn.microsoft.com/en-us/windows-server/identity/laps/laps-scenarios-windows-server-active-directory>
7. Samba: Handbuchseiten samba-tool(8), pam_winbind.conf(5) und smb.conf(5), Version 4.22, <https://www.samba.org/samba/docs/current/man-html/>

<!-- translated from 2c0a09617202bc5b95c23818a616c317820ddfac -->
