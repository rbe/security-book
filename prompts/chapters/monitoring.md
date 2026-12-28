# Überwachen und erkennen

Read Part A and step 3 of `../book.md` first.

- **Learning goal:** Nach diesem Kapitel kannst du Protokolle zentral sammeln und eine
  Alarmregel anlegen, die nachweislich auslöst und im Alltag ruhig bleibt.
- **Prerequisites:** Kapitel @traffic-analysis, @nmap, @running-pf und @hardening-servers. Kläre außerhalb des Labors vorab die Fragen
  aus Abschnitt @data-you-see-along-the-way, denn Überwachung betrifft immer auch Menschen.

## Opening scene
On the first day of the attack in chapter @university-network the antivirus raised an alarm on the screen
of the attacked computer. The attacker, working remotely, clicked it away. Six days
passed. Detection worked; the way to a person was missing.

## Outline and content
- Die Warnung, die niemand sah
- Was sich aufzuzeichnen lohnt
  - Wie lange aufheben?
    90 days as orientation, with the BSI minimum standard and data protection.
  - Die Zeit
- Wo die Protokolle liegen
  On four systems.
- Zentral sammeln
  - Eine einfache Sammelstelle im Labor
    `loghost` gets a zone of its own, because no rule may lead from the DMZ into the LAN: bridge, fourth
    card of `fw`, rules 9 and 14 in matrix and `pf.conf`, a proof in both directions. rsyslog on `loghost`. Directories on
    `loghost` are named by sender address, not by the host name in the message.
- Angriffe im Netz erkennen
  Suricata and Zeek.
  - Wohin mit dem Sensor?
  - Eine eigene Regel
    For port scans.
  - Auslösen
    Also a slow scan that stays unnoticed.
- Fehlalarme und Normalzustand
  Missed attacks too; three questions for every alarm.
  - Sechs Alarme für den Anfang
- Köder: ein Alarm ohne Fehlalarme
  A name of an account that doesn't exist, in a file on the share, and one rule for it. Table of
  four decoys with their traps.
- Rechner überwachen mit Wazuh
  As the next step. Check the current version.
- Vom Alarm zum Menschen
  A note that says what to do.
  - Der ganze Weg an einem Beispiel
    One complete, tested path: pflog to syslog on `fw` (a `crontab` line with `-s`, which
    survives a restart), a rule in rsyslog on `loghost` that writes `alarm.log` and sends at
    most one mail in five minutes (`ommail` to a local OpenSMTPD).
  - Der tägliche Beweis, dass der Weg noch steht
    A daily report that names silent hosts and proves that the mail path works.
- Übung: Ein Alarm, der trifft

## Figures
- `log-paths.svg`: Der Weg vom Ereignis über Protokoll,
  Sammelstelle und Regel zum Menschen. Caption: „Sechs Glieder einer Kette.
  Fehlt eines, sind die übrigen umsonst.“
- `sensor-position.svg`: Sensor vor und hinter der Firewall im
  Vergleich. Caption: „Vor der Firewall sieht der Sensor alles und meldet
  ständig. Dahinter sieht er, was durchkam.“

## Exercise
Part C finds a threshold. Part E brings the alarm to a mailbox. Part F writes the note for
the alarm.

- Teil A: Sammeln (60 Minuten)
- Teil B: Erkennen (45 Minuten)
- Teil C: Abwägen (30 Minuten)
- Teil D: Das Unmögliche melden (30 Minuten)
- Teil E: Bis zum Menschen (45 Minuten)
- Teil F: Der Zettel (15 Minuten)
- Teil G: Der Köder (20 Minuten)

## Take care
pflog is not sent along by `syslogd`; say so and close the gap openly in section @from-the-alarm-to-the-human. Run the whole
path, restart the firewall and trigger the alarm again. A line in `/etc/rc.local` did not
survive the restart in the test. Chapter @simulating-attacks checks this path and uses a missing forwarding
as its example finding.
The rule set of `fw` stops a port scan from `admin` before Suricata sees it. For the attempt, load
one more rule from `admin` to `web` into memory only, and load the right file again afterwards.

## Tests
- `debian.sh`: a login with the name of the decoy leaves the line on web that the alarm rule on
  loghost finds. Not covered: the mail (lab.sh sends one for another alarm).
- `lab.sh`: the log zone with its rules, central collection, both rules for Suricata, the whole way
  of one alarm from a blocked packet to a mailbox, the daily report. The log forwarding on fw is
  started by cron, as printed. Not covered: Wazuh, Zeek, a mail provider, the commands on the
  Proxmox host, a restart of fw.
- `windows.ps1`: a failed login appears under number 4625, a successful one under 4624. Not covered:
  everything else in the chapter, see lab.sh.
- `macos.sh`: a failed login appears in the unified log, only with --info and under "sshd-session".
  Not covered: everything else in the chapter, see lab.sh.

## New terms
Protokollierung (logging), Angriffserkennung (intrusion detection, IDS),
Angriffsverhinderung (intrusion prevention, IPS), SIEM (Security Information and Event
Management), Signatur (detection signature), Normalzustand (baseline), Fehlalarm (false
positive), Übersehener Angriff (false negative), Zeitabgleich (time synchronization).

## Sources
- BSI: Mindeststandard zur Protokollierung und Detektion von Cyberangriffen, Version 2.1, 11. November 2024, Anforderung PD.2.1.04, <https://www.bsi.bund.de/SharedDocs/Downloads/DE/BSI/Mindeststandards/MST_BSI_PD_Version_2_1.pdf?__blob=publicationFile>
- Wazuh: 5.0.0 Release notes, 15. Dezember 2026, <https://documentation.wazuh.com/current/release-notes/release-5-0-0.html>
- OpenBSD-Handbuchseite syslog.conf(5), <https://man.openbsd.org/syslog.conf.5>
- Suricata User Guide, <https://docs.suricata.io>
- Zeek Documentation, <https://docs.zeek.org>
- OpenBSD-Handbuchseite crontab(5), <https://man.openbsd.org/crontab.5>
- rsyslog: ommail, Mail Output Module, <https://docs.rsyslog.com/doc/configuration/modules/ommail.html>
- Oneconsult: Deception-basierte Verteidigung mit Canarytokens, iX 2/2024, <https://www.oneconsult.com/wp-content/uploads/2024/02/Deception-basierte-Verteidigung-mit-Canarytokens_ix.2024.02.106_110.pdf>
