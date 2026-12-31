# Monitoring and Detecting

Read Part A and step 3 of `../book.md` first.

- **Learning goal:** After this chapter you can collect logs centrally and create an alarm rule
  that demonstrably triggers and stays quiet in everyday life.
- **Prerequisites:** Chapters @traffic-analysis, @nmap, @running-pf, @hardening-servers and
  @server-backup. The alarm about new administrators also needs chapter @central-login. Outside the lab, first settle the questions from section @data-you-see-along-the-way, because
  monitoring always affects people too.

## Opening scene
On the first day of the attack in chapter @university-network the antivirus raised an alarm on the screen
of the attacked computer. The attacker, working remotely, clicked it away. Six days
passed. Detection worked; the way to a person was missing.

## Outline and content
- The warning nobody saw
- What is worth recording
  - How long to keep it?
    90 days as orientation, with the BSI minimum standard and data protection.
    A box "Outside Germany", only in the English edition, says what holds elsewhere.
  - The time
- Where the logs are
  On four systems.
- Collecting centrally
  - A simple collection point in the lab
    `loghost` gets a zone of its own, because no rule may lead from the DMZ into the LAN: bridge, fourth
    card of `fw`, rules 9 (LAN and DMZ, no guests) and 14 in matrix and `pf.conf`, a proof in both directions.
    rsyslog on `loghost`. Directories on `loghost` are named by sender address, not by the host name in the
    message. One sentence on Windows, which needs a program that sends its events.
  - How long to keep it on the collection point
    A script in `cron.daily` deletes after 90 days, with a test on two files. `touch /etc/keep-logs` stops it
    during an incident; chapter @responding uses that.
- Detecting attacks in the network
  Suricata and Zeek.
  - Where to put the sensor?
  - A rule of your own
    For port scans. Suricata comes from the template; `web` is not created anew.
  - Triggering it
    Also a slow scan that stays unnoticed.
- False alarms and the normal state
  Missed attacks too; three questions for every alarm.
  - Six alarms to start with
- Decoys: an alarm without false alarms
  A name of an account that doesn't exist, in a file on the share, and one rule for it. Table of
  four decoys with their traps.
- The next step: a SIEM such as Wazuh
  What a SIEM is, and that it answers no question by itself. A help for the decision, no setup.
  Check the current version.
- From the alarm to the human
  A note that says what to do.
  - The whole way in one example
    One complete, tested path: pflog to syslog on `fw` (a `crontab` line with `-s`, which
    survives a restart), a rule in rsyslog on `loghost` that writes `alarm.log` and sends at
    most one mail in five minutes (`ommail` to a local OpenSMTPD). The rule believes only the address of `fw`.
  - Two more alarms: backup and administrators
    `backup: FAILED` from `vault`, as chapter @server-backup promises, and the two messages of the domain from
    chapter @central-login, read from the log of Samba with `imfile`.
  - The daily proof that the way still works
    A daily report that names silent hosts, missing backups, a disk that fills up and a stopped deletion, and
    proves that the mail path works.
- Exercise: An alarm that hits

## Figures
- `log-paths.svg`: The way from the event through log, collection point and rule to the human
  Caption: "Six links of a chain. If one is missing, the others are useless."
- `sensor-position.svg`: A sensor in front of and behind the firewall compared Caption: "In front
  of the firewall, the sensor sees everything and reports constantly. Behind it, it sees what got
  through."

## Exercise
Part C finds a threshold. Part E brings the alarm to a mailbox. Part F writes the note for
the alarm.

- Part A: Collecting (60 minutes)
- Part B: Detecting (45 minutes)
- Part C: Weighing up (30 minutes)
- Part D: Reporting the impossible (30 minutes)
- Part E: All the way to the human (45 minutes)
- Part F: The note (15 minutes)
- Part G: The decoy (20 minutes)

## Take care
pflog is not sent along by `syslogd`; say so and close the gap openly in section @from-the-alarm-to-the-human. Run the whole
path, restart the firewall and trigger the alarm again. A line in `/etc/rc.local` did not
survive the restart in the test. Chapter @simulating-attacks checks this path and uses a missing forwarding
as its example finding.
The rule set of `fw` stops a port scan from `admin` before Suricata sees it. For the attempt, load
one more rule from `admin` to `web` into memory only, and load the right file again afterwards.

## Tests
- `debian.sh`: a login with the name of the decoy leaves the line on web that the alarm rule on
  loghost finds. The alarms for a failed backup and for the administrators of the domain send a mail,
  the alarm of the firewall only believes `fw`. The daily report names what is missing, old logs are
  deleted, and both stop as printed. Not covered: a running domain, cron itself.
- `lab.sh`: the log zone with its rules, central collection, both rules for Suricata, the whole way
  of one alarm from a blocked packet to a mailbox. The log forwarding on fw is started by cron, as
  printed. Not covered: Wazuh, Zeek, a mail provider, the commands on the
  Proxmox host, a restart of fw.
- `windows.ps1`: a failed login appears under number 4625, a successful one under 4624. Not covered:
  everything else in the chapter, see lab.sh.
- `macos.sh`: a failed login appears in the unified log, only with --info and under "sshd-session".
  Not covered: everything else in the chapter, see lab.sh.

## New terms
logging, intrusion detection, intrusion prevention, SIEM, detection signature, baseline, false
positive, false negative, time synchronization.

## Sources
- BSI: Mindeststandard zur Protokollierung und Detektion von Cyberangriffen, version 2.1, November 11, 2024, requirement PD.2.1.04, <https://www.bsi.bund.de/SharedDocs/Downloads/DE/BSI/Mindeststandards/MST_BSI_PD_Version_2_1.pdf?__blob=publicationFile> (minimum standard for logging and detecting cyberattacks, in German)
- Wazuh: 5.0.0 Release notes, December 15, 2026, <https://documentation.wazuh.com/current/release-notes/release-5-0-0.html>
- OpenBSD manual page syslog.conf(5), <https://man.openbsd.org/syslog.conf.5>
- Suricata User Guide, <https://docs.suricata.io>
- Zeek Documentation, <https://docs.zeek.org>
- OpenBSD manual page crontab(5), <https://man.openbsd.org/crontab.5>
- rsyslog: ommail, Mail Output Module, <https://docs.rsyslog.com/doc/configuration/modules/ommail.html>
- Oneconsult: Deception-basierte Verteidigung mit Canarytokens, iX 2/2024, <https://www.oneconsult.com/wp-content/uploads/2024/02/Deception-basierte-Verteidigung-mit-Canarytokens_ix.2024.02.106_110.pdf> (defense by deception with canary tokens, in German)
