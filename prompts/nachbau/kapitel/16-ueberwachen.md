> **Status:** drawn from the finished chapter on 2026-12-23. It was not used for the
> first edition.

# Chapter 16: Überwachen und erkennen

Use this together with `../03-kapitel.md`, which holds the goal, the house style, the
lab, the rules and the checks for every chapter.

- **File:** `chapters/16-ueberwachen/content/16-ueberwachen.md`
- **Learning goal (as printed):** Nach diesem Kapitel kannst du Protokolle zentral
  sammeln und eine Alarmregel anlegen, die nachweislich auslöst und im Alltag
  ruhig bleibt.
- **Prerequisites (as printed):** Kapitel 6, 7, 10 und 15. Kläre außerhalb des
  Labors vorab die Fragen aus Abschnitt 2.5, denn Überwachung betrifft immer
  auch Menschen.
- **Length in the first edition:** about 2,600 words

## Opening scene
On the first day of the attack in chapter 14 the antivirus raised an alarm on the screen
of the attacked computer. The attacker, working remotely, clicked it away. Six days
passed. Detection worked; the way to a person was missing.

## What the chapter must cover
- What is worth recording, how long (90 days as orientation, with the BSI minimum
  standard and data protection), and correct time.
- Where logs live on four systems; collecting them centrally with rsyslog on `wacht`,
  and the change in matrix and rules that this needs.
- Suricata and Zeek, where the sensor belongs, one own rule for port scans, triggering
  it, and a slow scan that stays unnoticed.
- False alarms, missed attacks and the baseline; three questions for every alarm; six
  alarms to begin with.
- Wazuh as the next step (check the current version).
- From the alarm to a person: a note that says what to do, and one complete, tested path:
  pflog to syslog on `fw` (a `crontab` line with `-s`, which survives a restart), a rule
  in rsyslog on `wacht` that writes `alarm.log` and sends at most one mail in five
  minutes (`ommail` to a local OpenSMTPD), and a daily report that names silent hosts and
  proves that the mail path works.
- Directories on `wacht` are named by sender address, not by the host name in the message.

## Outline
- 16.1 Die Warnung, die niemand sah
- 16.2 Was sich aufzuzeichnen lohnt
  - Wie lange aufheben?
  - Die Zeit
- 16.3 Wo die Protokolle liegen
- 16.4 Zentral sammeln
  - Eine einfache Sammelstelle im Labor
- 16.5 Angriffe im Netz erkennen
  - Wohin mit dem Sensor?
  - Eine eigene Regel
  - Auslösen
- 16.6 Fehlalarme und Normalzustand
  - Sechs Alarme für den Anfang
- 16.7 Rechner überwachen mit Wazuh
- 16.8 Vom Alarm zum Menschen
  - Der ganze Weg an einem Beispiel
  - Der tägliche Beweis, dass der Weg noch steht
- 16.9 Übung: Ein Alarm, der trifft
- 16.10 Zusammenfassung

## Figures
- `protokollwege.svg` (Abbildung 16.1): Der Weg vom Ereignis über Protokoll,
  Sammelstelle und Regel zum Menschen. Caption: „Sechs Glieder einer Kette.
  Fehlt eines, sind die übrigen umsonst.“
- `sensorplatz.svg` (Abbildung 16.2): Sensor vor und hinter der Firewall im
  Vergleich. Caption: „Vor der Firewall sieht der Sensor alles und meldet
  ständig. Dahinter sieht er, was durchkam.“

## Exercise
Collect, detect, find a threshold, report the impossible, bring the alarm to a mailbox,
write the note for the alarm.

Parts as printed: Teil A: Sammeln (60 Minuten); Teil B: Erkennen (45 Minuten); Teil C: Abwägen (30 Minuten); Teil D: Das Unmögliche melden (30 Minuten); Teil E: Bis zum Menschen (45 Minuten); Teil F: Der Zettel (15 Minuten).

## Take care
pflog is not sent along by `syslogd`; say so and close the gap openly in 16.8. Run the
whole path, restart the firewall and trigger the alarm again. A line in `/etc/rc.local`
did not survive the restart in the test. Chapter 19 checks this path and uses a missing
forwarding as its example finding.

## New terms
Protokollierung (logging), Angriffserkennung (intrusion detection, IDS),
Angriffsverhinderung (intrusion prevention, IPS), SIEM (Security Information and
Event Management), Signatur (detection signature), Normalzustand (baseline),
Fehlalarm (false positive), Übersehener Angriff (false negative), Zeitabgleich
(time synchronization).

## Sources of the first edition
Open each one again and check whether there is a newer version.

- BSI: Mindeststandard zur Protokollierung und Detektion von Cyberangriffen, Version 2.1, 11. November 2024, Anforderung PD.2.1.04, <https://www.bsi.bund.de/SharedDocs/Downloads/DE/BSI/Mindeststandards/MST_BSI_PD_Version_2_1.pdf?__blob=publicationFile>
- Wazuh: 5.0.0 Release notes, 15. Dezember 2026, <https://documentation.wazuh.com/current/release-notes/release-5-0-0.html>
- OpenBSD-Handbuchseite syslog.conf(5), <https://man.openbsd.org/syslog.conf.5>
- Suricata User Guide, <https://docs.suricata.io>
- Zeek Documentation, <https://docs.zeek.org>
- OpenBSD-Handbuchseite crontab(5), <https://man.openbsd.org/crontab.5>
- rsyslog: ommail, Mail Output Module, <https://docs.rsyslog.com/doc/configuration/modules/ommail.html>
