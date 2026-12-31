# Monitoring and Detecting

**Learning goal:** After this chapter you can collect logs centrally and create an alarm rule that demonstrably triggers and stays quiet in everyday life.

**Prerequisites:** Chapters @traffic-analysis, @nmap, @running-pf, @hardening-servers and @server-backup. The alarm about new administrators also needs chapter @central-login. Outside the lab, first settle the questions from section @data-you-see-along-the-way, because monitoring always affects people too.

> **Tested with:** The experiments with Suricata were carried out in a replica of the lab network with the versions 7.0.3 and 7.0.10. The alarm path from section @from-the-alarm-to-the-human was tried out with OpenBSD 8.0 and Debian 13 in virtual machines, including a restart of the firewall. The log zone from section @collecting-centrally was added after that. Rules, proof and alarm path ran once more with it, the firewall on OpenBSD 8.0, the other computers as network namespaces on Debian 13. The commands on the Proxmox host have not been run. The decoy, the alarms for the backup and the administrator groups, the daily report and the deletion after 90 days ran on Debian 13 between simulated computers. The lines from Samba came from the example in chapter @central-login, not from a running domain in the same test. Wazuh and the way of Windows events to the collection point have not been tried out.

## The warning nobody saw

On the first day of the attack in chapter @university-network, the antivirus on a lab computer raised an alarm. The message appeared on the screen of *this* computer. In front of it, from far away, sat the attacker. They clicked it away. Six days passed before the computing center noticed anything.

The detection had worked. What was missing was the way from the message to a human who can do something. Monitoring is about this way:

> Something happens. It is recorded. The recording gets to a safe place. Somebody or something recognizes what is unusual. A human learns of it. This human knows what to do.

![The way from the event through log, collection point and rule to the human](../images/log-paths.svg)

*Figure: Six links of a chain. If one is missing, the others are useless.*

## What is worth recording

**Logging** costs storage, time and trust. Do not begin with the question "What can we record?", but with your risk list from chapter @risks: *How would I notice that risk 1 is happening right now?*

| Source | Record | Reveals |
|---|---|---|
| Logins (SSH, VPN, central login) | Successes **and** failures | Guessing, unusual times and places |
| Firewall | What was blocked between internal zones | Somebody is looking for ways |
| Antivirus | Every message | The case above |
| Administrative actions | New accounts, changed rights, stopped services | An attacker is settling in |
| DNS queries | Summarized | Connections to foreign control servers (command and control, C2) |
| Backup | Success, errors, *absence* | The last layer is crumbling |

Almost everybody records the failures. Do not forget the successes: what is interesting is not the thousand wrong passwords, but the one right password after them.

### How long to keep it?

Attackers often stay unnoticed for weeks. If you keep only seven days, you can no longer find the beginning. Data protection pulls in the other direction. About 90 days is a common frame. The BSI's minimum standard for the federal administration names this number too, but only as an example: every organization has to derive its period from the laws and contracts that apply to it, and delete after that [1]. Do the same. Put purpose, duration and access rights in writing *before* you collect. You find a template for this in chapter @data-protection. Chapter @requirements settles whether you need a data protection impact assessment.

> **Outside Germany:** The minimum standard binds only the German federal administration. The rule behind it, to collect for a written purpose and to delete after a fixed period, comes from the GDPR and applies in the whole EU. Elsewhere, look for the data protection and labor laws that apply to you. In many countries, employees must know that their logins are recorded.

### The time

Without **time synchronization**, events from several computers cannot be put together into one story. All systems get their time from the same source, and logs best carry universal time, UTC (Coordinated Universal Time). The report from the case study shows how it is done.

## Where the logs are

| System | Place | Read with |
|---|---|---|
| OpenBSD | `/var/log/authlog`, `daemon`, `messages`, plus `pflog` | `tail -f`, `grep`, `tcpdump` |
| Linux with systemd | Journal | `journalctl` |
| Windows | Event Viewer | `Get-WinEvent` |
| macOS | Unified log | `log show`, Console |

Some useful queries:

```console {on="Debian 13, OpenBSD 8.0"}
# journalctl -u ssh --since "1 hour ago"
# journalctl -p err -b
# grep 'Failed password' /var/log/authlog
```

On Windows, you ask for the number of an event:

```console {on="Windows 11"}
PS> Get-WinEvent -FilterHashtable @{LogName='Security'; Id=4625; StartTime=(Get-Date).AddHours(-1)}
```

The number 4625 stands for a failed login, 4624 for a successful one. On macOS, you query the unified log:

```console {on="macOS 26"}
$ log show --last 1h --info --predicate 'process == "sshd-session"'
```

You recognize failed logins by `Invalid user` and `authentication error`. Without `--info`, some of the messages are missing. Older guides give `sshd` as the name of the process. On macOS 26 this is misleading, because there `sshd-session` handles the login.

## Collecting centrally

In an emergency, logs on the computer they are about belong to the attacker. In the case study, the records of the VPN were encrypted along with everything else. So send them continuously to a **collection point** (log server) that

- is in a zone of its own, from which no connection leads out,
- accepts logs, but cannot be managed from the senders,
- has credentials of its own that are valid nowhere else.

### A simple collection point in the lab

A new machine `loghost` is enough. It has no business in the LAN: `web` is in the DMZ, and according to chapter @planning-firewalls no rule leads from there into the LAN. If `loghost` were there, it would be the bridge to the workplaces for an attacker on `web`. So it gets a fourth network all to itself, the **log zone** `10.10.50.0/24`. Your own computers may deliver something there, the guests may not. Nobody may go out. This is the second way out from section @who-may-start-the-connection: a go-between for a weak and a strong zone.

**The network.** On the Proxmox host, create the bridge `vmbr50`, with the same lines as for `vmbr30` in section @building-the-lab. After that, `fw` gets a fourth card:

```console {on="Proxmox VE"}
# ifreload -a
# qm shutdown 201
# qm set 201 --net3 virtio,bridge=vmbr50
# qm start 201
```

On `fw`, the new card is called `vio3`. If the card from the exercise in chapter @university-network is still there, take the next free number after `--net` on the host, and on `fw` the name that `ifconfig vio` newly shows.

```console {on="fw, OpenBSD 8.0"}
# echo 'inet 10.10.50.1 255.255.255.0' > /etc/hostname.vio3
# sh /etc/netstart vio3
```

**The machine.** Create `loghost` from the template and install `opensmtpd` *while it is still connected to `vmbr0`*. You need this mail program in section @from-the-alarm-to-the-human. Then it moves with `qm set 216 --net0 virtio,bridge=vmbr50`, if you gave it the number 216. It gets the address `10.10.50.20/24` with the gateway `10.10.50.1`.

**The rules.** Begin in the matrix. Two entries are added:

| No. | From | To | Allowed | What for? |
|---|---|---|---|---|
| 9 | LAN, DMZ | `loghost` | TCP 514 | Delivering logs |
| 14 | `admin` | `loghost` | SSH | Administration |

The devices of guests are none of your business, and whoever may write to `loghost` can also fill its disk. The row for the log zone holds only dashes, apart from the ping from rule 2. In `/etc/pf.conf`, you add two names, include `$logzone` in the line with `antispoof` and insert the two rules before `pass out inet`:

```text {on="fw, OpenBSD 8.0, pf"}
logzone = "vio3"
loghost = "10.10.50.20"

antispoof log quick for { $lan $guest $dmz $logzone }

# --- To the log zone ---
pass in on { $lan $dmz } inet proto tcp to $loghost port 514        # (9)
pass in on $lan inet proto tcp from $admin to $loghost port 22      # (14)
```

Load the ruleset with the lifeline from section @from-the-matrix-to-the-rule-set, as always.

**Receiving.** `rsyslog` has been installed in the template since chapter @lab, so it is on the other Debian machines too. On `loghost`, create the file `/etc/rsyslog.d/10-receive.conf`:

```text {on="loghost, Debian 13, rsyslog" file="/etc/rsyslog.d/10-receive.conf"}
module(load="imtcp")
input(type="imtcp" port="514")
template(name="per_host" type="string" string="/var/log/remote/%FROMHOST-IP%/%$YEAR%-%$MONTH%-%$DAY%.log")
if ($fromhost-ip != "127.0.0.1") then {
    action(type="omfile" dynaFile="per_host")
    stop
}
```

Every sender gets a directory of its own, named after its address. It is better not to use the computer name from the message. The sender can choose it freely, and by default OpenBSD does not even send it.

On the senders:

| System | Setting |
|---|---|
| Debian, `/etc/rsyslog.d/90-forward.conf` | `*.* @@10.10.50.20:514` |
| OpenBSD, `/etc/syslog.conf` | `*.*` and, separated by a tab, `@tcp://10.10.50.20:514` |

For `rsyslog`, two at signs mean TCP, one means UDP. On OpenBSD, `rcctl restart syslogd` applies the change [3]. Windows does not speak syslog: there, an additional program has to read the Event Viewer and send the events on, for example the agent from section @the-next-step-a-siem-such-as-wazuh.

**The proof.** Rule 9 is the first one that allows something *out of* the DMZ. So check both directions:

| From | To | Port | Expected state |
|---|---|---|---|
| `web` | `loghost` | 514 | open |
| `web` | `loghost` | 22 | filtered |
| `guest` | `loghost` | 22, 514 | filtered |
| `admin` | `loghost` | 22, 514 | open |
| `loghost` | `admin`, `web`, `guest` | 22 | filtered |
| `loghost` | `fw` `10.10.50.1` | 22 | filtered |

The two rows that begin with `loghost` are the reason for all the effort: whoever takes over `loghost` gets no further from there.

In the lab, this runs unencrypted. In a real network you use TLS, on OpenBSD with `@tls://`.

> **Check for absence.** A computer that suddenly falls silent is more suspicious than one that reports a lot. This line on `loghost` lists directories in which nothing has arrived yet today:
>
> ```console {on="loghost, Debian 13"}
> # find /var/log/remote -mindepth 1 -maxdepth 1 -type d ! -newermt "$(date +%F)"
> ```

### How long to keep it on the collection point

You have set a period in writing, for example 90 days. Nothing happens by itself after that: `rsyslog` writes a new file every day and never deletes one. On `loghost`, this file goes to `/etc/cron.daily/delete-logs` and is made executable with `chmod 755`:

```sh {on="loghost, Debian 13" file="/etc/cron.daily/delete-logs"}
#!/bin/sh
# Deletes logs older than 90 days. "touch /etc/keep-logs" stops it during an incident
[ -e /etc/keep-logs ] && exit 0
find /var/log/remote -type f -mtime +90 -delete
# alarm.log is one long file: keep the lines of the last 90 days
oldest=$(date -d '90 days ago' +%F)
alarms=$(awk -v oldest="$oldest" '$0 >= oldest' /var/log/alarm.log) || exit
echo "$alarms" > /var/log/alarm.log
```

The second half concerns the file `alarm.log`, which you create in the sections below.

Test it with a file that is old enough, and with the counter-check, a file from yesterday that has to stay:

```console {on="loghost, Debian 13"}
# touch -d '92 days ago' /var/log/remote/10.10.30.10/old.log
# touch -d yesterday /var/log/remote/10.10.30.10/new.log
# /etc/cron.daily/delete-logs
# ls /var/log/remote/10.10.30.10/
```

During an incident, the old days are the most valuable ones, because they show when it began. `touch /etc/keep-logs` stops the deletion. Write down who did this and when, and delete the file when the case is closed. The daily report from section [The daily proof that the way still works](#the-daily-proof-that-the-way-still-works) reminds you of it.

## Detecting attacks in the network

**Intrusion detection** (IDS) watches the traffic and reports what is unusual. **Intrusion prevention** (IPS) sits *in* the way and can interrupt it. Always begin with detection. Then a wrong rule only produces an unnecessary message and not an outage.

Two programs complement each other:

- **Suricata** compares traffic with **detection signatures**, that is, descriptions of known patterns. It says: "This looks like attack X." [4]
- **Zeek** does not judge, but writes down *what* happened: every connection, every DNS query, every certificate. Afterwards it answers the question: "Who did this computer talk to last week?" [5]

### Where to put the sensor?

![A sensor in front of and behind the firewall compared](../images/sensor-position.svg)

*Figure: In front of the firewall, the sensor sees everything and reports constantly. Behind it, it sees what got through.*

In front of the firewall you see every attempt from the internet. That is impressive and useless, because you cannot conclude anything from it. The best first place is on the border *between* the internal zones. There, quiet is normal and every message means something.

In real networks, the sensor gets a copy of the traffic from a mirror port of the switch. In the lab, we keep it simple and let Suricata run on `web`, where it sees this machine's own traffic.

### A rule of your own

`suricata` is in the template and therefore on `web` too, switched off until you need it. If `suricata -V` finds nothing, your lab is older than the list in section @building-the-lab. Then download the package on a fresh clone on `vmbr0`, as chapter @central-login does for its members, and copy it to `web`. Now write `/etc/suricata/rules/lab.rules`:

```text {on="web, Debian 13, Suricata" file="/etc/suricata/rules/lab.rules"}
alert tcp any any -> 10.10.30.0/24 any (msg:"LAB port scan suspected"; flags:S,12; threshold: type both, track by_src, count 20, seconds 10; classtype:attempted-recon; sid:1000001; rev:1;)
alert tcp any any -> 10.10.30.0/24 22 (msg:"LAB many SSH connections"; flags:S,12; threshold: type both, track by_src, count 5, seconds 60; classtype:attempted-admin; sid:1000002; rev:1;)
```

In words: report when a source sends at least 20 connection requests into the DMZ within 10 seconds, but at most once per period. Rules of your own get numbers from 1000000 up, so that they do not overlap with the ones supplied.

Check and start:

```console {on="web, Debian 13, Suricata"}
# suricata -T -c /etc/suricata/suricata.yaml -S /etc/suricata/rules/lab.rules
# suricata -c /etc/suricata/suricata.yaml -S /etc/suricata/rules/lab.rules -i ens18
```

### Triggering it

The ruleset on `fw` lets only the ports 22 and 3000 through from `admin` to `web`. It stops a port scan before Suricata sees it, and the traces are in the pflog. So for this experiment, you temporarily allow everything from `admin` to `web`. The additional rule is only in memory and not in the file:

```console {on="fw, OpenBSD 8.0, pf"}
fw# (cat /etc/pf.conf; echo 'pass in on vio0 inet from 10.10.10.10 to 10.10.30.10') | pfctl -f -
```

From `admin`, scan with `nmap -F 10.10.30.10`. In `/var/log/suricata/fast.log` this appears:

```text {on="web, Debian 13, Suricata"}
12/22/2026-15:25:03.356368  [**] [1:1000001:1] LAB port scan suspected [**] [Classification: Attempted Information Leak] [Priority: 2] {TCP} 10.10.10.10:64978 -> 10.10.30.10:113
```

One line for a hundred requests, exactly as intended. And now the same scan, but slowly, with one request per second:

```console {on="admin, Debian 13"}
# nmap -sS -p 1-30 --max-rate 1 10.10.30.10
```

In our experiment, the log stayed **empty**. The scan found out the same things, only unnoticed. Afterwards, load the proper ruleset on `fw` again with `pfctl -f /etc/pf.conf`.

This is not a mistake in the rule, but a limit of every threshold. If you lower it to five requests in ten minutes, you catch the slow scan, but also every browser. You cannot remove this limit, only choose it deliberately. And you can put a second rule next to it that looks at things differently: in the DMZ, a *workplace* never has any business at port 113, not even once a week. Such rules about the impossible need no threshold.

## False alarms and the normal state

Every detection makes two kinds of mistakes:

| | Attack | No attack |
|---|---|---|
| **Alarm** | correctly detected | **false alarm** (false positive) |
| **No alarm** | **missed attack** (false negative) | all is well |

Less of the one almost always means more of the other. It is tempting to report everything when in doubt. Do the math: fifty messages a day, one of them real per month. After two weeks, nobody reads them anymore. Then you do not have sensitive monitoring, but none at all.

The way out is called the normal state, or **baseline**. Watch for two to four weeks what is usual. When do people sign in? Which servers talk to each other? How many failed attempts are there on a Monday morning? Then raise an alarm on the deviation.

Every rule that a human gets to see must pass three questions:

1. **What should I do when it triggers?** If there is no answer, it belongs in the log and not in the notification.
2. **How often does it trigger wrongly?** Nobody can stand more than once or twice a week.
3. **When did it last trigger rightly, in a test if need be?** A rule that has never triggered may be broken.

### Six alarms to start with

| Alarm | Why it is rarely wrong |
|---|---|
| Message from the antivirus on a server | Nobody browses the web there |
| Connection attempt from the DMZ into the LAN | Impossible according to the matrix |
| New administrator account | Happens perhaps twice a year |
| Successful login after many failed attempts | The two together are unusual |
| Logs from a computer stop arriving | Silence is not normal |
| Backup failed or did not happen | Affects the last layer |

Any one of them could have woken somebody in the case study before the sixth day.

## Decoys: an alarm without false alarms

Rules about the impossible are the best ones. With a **decoy** (honeypot, for single pieces of data honeytoken) you create the impossible yourself: something that nobody needs and that is found only by somebody snooping around. Every touch is an alarm.

The smallest decoy is a name. Put a file `old-access.txt` into the office's shared folder:

```text
Archive server web, user svc-archive, password Summer-Archive-2019
```

The account `svc-archive` does not exist anywhere. Whoever uses it has read the file and wanted to get in. On `loghost`, a second rule is added in `/etc/rsyslog.d/05-alarm.conf`, with the same action `ommail` as in section @from-the-alarm-to-the-human:

```text {on="loghost, Debian 13, rsyslog"}
if ($msg contains "svc-archive") then {
    action(type="omfile" file="/var/log/alarm.log")
}
```

An attempt with `ssh svc-archive@10.10.30.10` leaves a line on `web` that is passed on immediately:

```text {on="web, Debian 13"}
sshd-session[2044]: Invalid user svc-archive from 10.10.10.30 port 35266
```

So you know two things: somebody is reading files that are none of their business, and from which address.

| Decoy | Raises an alarm when | Watch out for |
|---|---|---|
| Name of an account that does not exist | somebody signs in with it | The name must show up in every login that you collect |
| Unused address in the LAN | somebody searches the network | Antivirus and inventory search too, exempt them |
| File that calls an address when opened | somebody opens it, outside the building too | Many programs ask first, then it stays silent |
| A whole fake server | somebody attacks it | It is one more real server that has to be maintained and confined |

Begin with the first and leave out the last. A decoy replaces nothing: whoever does not find it triggers nothing [8]. Let a second person in on the secret, so that nobody kindly tidies the file away or creates the account. Real passwords never belong in it, and no similar ones either.

## The next step: a SIEM such as Wazuh

This section helps you decide and is no guide to setting it up. With a few dozen computers, searching through text files becomes tedious. A **SIEM** (Security Information and Event Management) collects messages from many sources, links them and shows them in one place. **Wazuh** is a widely used free system of this kind. An agent runs on the monitored computers, and in the middle are the server, the storage and the user interface. Among other things, the agent detects changed system files, unusual logins and known vulnerabilities.

Before you start:

- **Plan for space.** Even for a small lab, the central parts need a machine of their own with at least 4, better 8 GB of memory.
- **Mind the version.** Wazuh 5.0 was released on December 15, 2026 and changed the structure fundamentally [2]. Many guides still describe version 4. Stick to the official documentation of *your* version, and give a new major version a few months before you use it in production.
- **A SIEM does not replace any questions.** It delivers hundreds of messages from the first day. Begin with the six alarms from above and mute the rest until you understand it.

For a network the size of the planning office, the simple collection point from section @collecting-centrally and a daily email are often enough.

## From the alarm to the human

The best rules are useless without the last two links of the chain.

- **Who gets it?** A named person with a deputy, not a shared mailbox.
- **By which way?** Urgent things to the phone, everything else in a daily report.
- **Does the way still work when the network is down?** An alarm by email through the attacked mail server does not arrive.
- **What does the person do?** Every alarm comes with a note of three lines: What does this mean? How do I check it? What do I do if it is true?

Such a note for the second alarm:

```text
Alarm:  connection from the DMZ into the LAN blocked
Means:  A server in the DMZ is trying what it must never do.
Check:  pflog: which source, which destination, since when?
        Did somebody work on the server today?
Act:    No planned reason? Put the server into the table <blocked>,
        end its states, do NOT switch it off. Go on with chapter @responding.
```

### The whole way in one example

So far, two links are missing for this alarm. The pflog is only on `fw`, because `syslogd` does not send it by itself. And `loghost` collects, but tells nobody. You now add both.

**1. Forwarding the pflog.** `tcpdump` reads along, and `logger` turns every line into an ordinary message. On `fw`, enter one line as `root` with `crontab -e`:

```text {on="fw, OpenBSD 8.0, pf"}
* * * * * -s /usr/sbin/tcpdump -n -e -l -i pflog0 2>/dev/null | /usr/bin/logger -t pf -p local0.info
```

The command runs permanently. `cron` still tries to start it every minute, and `-s` prevents it from running a second time [6]. This way, the forwarding comes back by itself after a restart or a crash. In our test, a start line in `/etc/rc.local` did *not* survive the restart, and nobody would have noticed.

**2. The rule and the message.** On `loghost`, you create `/etc/rsyslog.d/05-alarm.conf`. The number 05 makes sure that the file is read before `10-receive.conf`, because there processing ends with `stop`:

```text {on="loghost, Debian 13, rsyslog" file="/etc/rsyslog.d/05-alarm.conf"}
module(load="ommail")
template(name="subject" type="string" string="ALARM: DMZ wants into the LAN")

if ($fromhost-ip == "10.10.50.1" and $programname == "pf"
    and $msg contains "block in on vio2" and $msg contains " > 10.10.10.") then {
    action(type="omfile" file="/var/log/alarm.log")
    action(type="ommail" server="127.0.0.1" port="25"
           mailfrom="loghost@localhost" mailto="jonas@localhost"
           subject.template="subject"
           action.execOnlyOnceEveryInterval="300")
}
```

The condition begins with the sender. Every computer that may deliver logs can also write `pf` into a message, and only `fw` is to be believed here. The last line limits the messages to one in five minutes [7]. A scan with a thousand attempts should wake you once, not a thousand times. Every single one is in `alarm.log` all the same.

**3. Triggering it.** Check the file with `rsyslogd -N1`, restart with `systemctl restart rsyslog` and play the intruder on `web`:

```console {on="web, Debian 13"}
$ nc -z -w 1 10.10.10.10 22
```

A few seconds later, a message is in the mailbox on `loghost`:

```console {on="loghost, Debian 13"}
# cat /home/jonas/Maildir/new/*
...
Subject: ALARM: DMZ wants into the LAN
...
2026-12-27T14:24:04+00:00 10.10.50.1 pf: 14:24:03.822235 rule 0/(match) block in
on vio2: 10.10.30.10.52566 > 10.10.10.10.22: S 3309840430:3309840430(0) win 64240 ...
```

**4. To the phone.** In the lab, the way ends in this mailbox. In a real network, `loghost` passes the message on to an email account. Take a provider that does not depend on your own network, and let your phone notify you about this account with a sound. In `/etc/smtpd.conf`, you replace the line `action "relay" relay`:

```text {on="loghost, Debian 13, OpenSMTPD"}
table access file:/etc/smtpd-access
action "relay" relay host smtp+tls://office@mail.provider.example:587 auth <access>
```

`/etc/smtpd-access` holds one line with `office`, a space and the credentials in the form `account:password`. Only `root` and the group `opensmtpd` may read it. In the alarm rule, you enter the real addresses for `mailfrom` and `mailto`. The log zone then does need a way out after all: a rule on `fw` that allows `loghost` exactly two things, TCP 587 to the provider's mail server and name resolution. We checked this change only for valid syntax, not with a provider.

### Two more alarms: backup and administrators

**Backup failed.** `vault` from chapter @server-backup writes `backup: FAILED` to its own log. So it gets the file `90-forward.conf` too. In `05-alarm.conf` on `loghost`, you add below the first rule:

```text {on="loghost, Debian 13, rsyslog" file="/etc/rsyslog.d/05-alarm.conf"}
template(name="backup" type="string" string="ALARM: backup failed")
if ($fromhost-ip == "10.10.10.40" and $programname == "backup"
    and $msg contains "FAILED") then {
    action(type="omfile" file="/var/log/alarm.log")
    action(type="ommail" server="127.0.0.1" port="25"
           mailfrom="loghost@localhost" mailto="jonas@localhost"
           subject.template="backup")
}
```

Trigger it on `vault` with `pull-backup nohost`. A backup that did not even start writes no `FAILED`. The daily report in the next section notices that one.

**A new administrator.** If you run the domain from chapter @central-login, its two messages are in a file, `/var/log/samba/log.samba`. `rsyslog` reads such a file with the module `imfile`. On `accounts`, create `/etc/rsyslog.d/80-samba.conf`, next to the forwarding:

```text {on="accounts, Debian 13, rsyslog" file="/etc/rsyslog.d/80-samba.conf"}
module(load="imfile")
input(type="imfile" File="/var/log/samba/log.samba" Tag="samba:"
      Facility="local1" Severity="notice")
```

The rule on `loghost` reports both: every use of the account in the envelope, and every change of the group that may do everything:

```text {on="loghost, Debian 13, rsyslog" file="/etc/rsyslog.d/05-alarm.conf"}
template(name="admins" type="string" string="ALARM: domain administrators")
if ($fromhost-ip == "10.10.10.5" and $programname == "samba"
    and (($msg contains "Group Change" and $msg contains "CN=Domain Admins")
      or ($msg contains "Auth: " and $msg contains "Administrator"))) then {
    action(type="omfile" file="/var/log/alarm.log")
    action(type="ommail" server="127.0.0.1" port="25"
           mailfrom="loghost@localhost" mailto="jonas@localhost"
           subject.template="admins" action.execOnlyOnceEveryInterval="300")
}
```

Trigger it with a wrong password for `Administrator` from `admin`, and with part F of the exercise in chapter @central-login.

### The daily proof that the way still works

A broken alarm path looks exactly like a quiet day. So let `loghost` write every morning, even if nothing happened. This file is at `/etc/cron.daily/report` and is executable. The first piece collects what is missing:

```sh {on="loghost, Debian 13" file="/etc/cron.daily/report"}
#!/bin/sh
# Daily report by mail: proves that the mail path works and names what is missing
silent=$(for dir in /var/log/remote/*/; do
    [ -n "$(find "$dir" -type f -mmin -1440)" ] || basename "$dir"
done)
alarms=$(grep -c "^$(date -d yesterday +%F)" /var/log/alarm.log 2>/dev/null)
tonight=/var/log/remote/10.10.10.40/$(date +%F).log
missing=$(for job in "web" "copy to offsite"; do
    grep -q "backup: OK $job" "$tonight" 2>/dev/null || echo "$job,"
done)
```

`job` lists the backups that you expect every night. Whoever adds a server to the backup adds it here too. The second piece looks at the disk and sends the report:

```sh {on="loghost, Debian 13" file="/etc/cron.daily/report"}
used=$(df --output=pcent /var/log | tail -1 | tr -d ' %')
[ "$used" -lt 80 ] || full="  <-- ALMOST FULL"
[ ! -e /etc/keep-logs ] || kept="Deletion of old logs is STOPPED since $(date -r /etc/keep-logs +%F)"
/usr/sbin/sendmail jonas <<END
Subject: Daily report from $(hostname)

Alarms yesterday: ${alarms:-0}
Hosts silent for 24 hours: ${silent:-none}
Backups missing tonight: ${missing:-none}
Disk: $used percent used$full
$kept
END
```

When the disk is full, `rsyslog` writes nothing anymore, and nobody notices, because no message says so. An attacker can bring this about on purpose, with a flood of messages. That is why the disk is in the report every day and not only when it is too late.

This also takes care of the fifth alarm from section @false-alarms-and-the-normal-state: the report names computers that have been silent for a day. And it takes care of the second half of the sixth, the backup that did not happen. If the report *itself* does not arrive, that is an alarm too. Note down the time at which you expect it.

## Exercise: An alarm that hits

**Part A: Collecting (60 minutes).** Set up `loghost` in the log zone and let `fw`, `web` and `vault` log to it. Add to the matrix and the rules. Proof: a failed SSH login on `web` appears on `loghost`, and the table from section @collecting-centrally matches your measurements. Set up the deletion after 90 days and test it with the two files.

**Part B: Detecting (45 minutes).** Implement the rule for port scans and trigger it. Then find out by experiment at which speed a scan stays undetected.

**Part C: Weighing up (30 minutes).** Create everyday traffic: open Juice Shop in the browser on `office` (setup in section @building-the-lab), click through ten pages, copy files over SSH. Lower the threshold until the first false alarm comes. Decide on a value and justify it in two sentences.

**Part D: Reporting the impossible (30 minutes).** Write a rule without a threshold that reacts only to something that must never happen according to your matrix. Trigger it.

**Part E: All the way to the human (45 minutes).** Set up the way from section @from-the-alarm-to-the-human and trigger the alarm. Then break *one* link of your choice, for example with `systemctl stop rsyslog`, and let somebody else find out which one is missing. Add the alarm for the backup and the daily report. What does the report say if `vault` was switched off at night?

**Part F: The note (15 minutes).** For your best alarm, write the note from section @from-the-alarm-to-the-human. Give it to somebody who was not there. Does this person understand what to do?

**Part G: The decoy (20 minutes).** Lay out the name from section @decoys-an-alarm-without-false-alarms, add the rule and sign in from `office` with `ssh svc-archive@10.10.30.10`. How long does it take until the line is in `alarm.log`? After that, do not search through anything for a week, and then look whether the decoy has been left alone.

<details>
<summary>Hints</summary>

**Part B:** With the threshold "20 in 10 seconds", all scans with fewer than two requests per second stay undetected.

**Part D:** An example for `web` that reports every outgoing connection attempt into the LAN:

```text {on="web, Debian 13, Suricata"}
alert tcp 10.10.30.10 any -> 10.10.10.0/24 any (msg:"LAB DMZ wants into the LAN"; flags:S,12; classtype:policy-violation; sid:1000003; rev:1;)
```

You can trigger it on `web` with `nc -z -w 1 10.10.10.10 22`. The firewall blocks the attempt, and Suricata reports it all the same, because it runs on the sender. On a computer that has been taken over, the attacker could switch it off. The pflog on `fw` delivers the same alarm independently of that, if you forward it as in section @from-the-alarm-to-the-human.

**Part E:** Start at the front: Is the block in the pflog? Is the `tcpdump` of the forwarding running on `fw`? Is the line on `loghost` under `/var/log/remote/10.10.50.1`? Is it in `alarm.log`? Only then do you look at the mail program with `journalctl -u opensmtpd`. If only the second message does not arrive, nothing is broken: within five minutes, none comes on purpose. If `vault` was off, no `FAILED` arrives, because nobody was there to write it. The report says `Backups missing tonight: web, copy to offsite,`.

**Part G:** It takes seconds. If nothing arrives, first check on `web` whether the line with `Invalid user` is in the log, and then the way as in Part E. If the decoy raises an alarm without you, that is an incident until the opposite is certain.

</details>

### How to check your solution

- The messages from three computers are on `loghost` and carry the same time.
- For every rule, there is a test that triggers it, with a date.
- A week of everyday operation produces at most two false alarms.
- The alarm from Part E is in a mailbox, and it still works after a restart of `fw`.
- A log file from 92 days ago is deleted, one from yesterday is not, and with `/etc/keep-logs` both stay.
- For every alarm there is a note and a person in charge.

## Summary

- Monitoring is a chain from the event to the human who acts.
- Record what makes your risks visible, and settle purpose and duration beforehand.
- Logs leave the computer immediately, and the collection point is in a zone of its own.
- The collection point deletes after the period that you have promised, and stops doing so during an incident.
- Suricata reports patterns, Zeek writes down what happened.
- Every threshold lets slow attacks through. Rules about the impossible need no threshold.
- Too many alarms are as good as none.
- Missing messages are a message too. A daily report proves that the way to the human still works, and names silent computers, missing backups and a full disk.
- A decoy is a name or a file that nobody needs. Every touch is an alarm.

### Review questions

1. Why is it not enough to monitor failed logins?
2. Your rule has not triggered for a year. Is that good?
3. Why must the collection point not use the same credentials as the monitored servers?
4. A vendor promises "zero false alarms". Which question do you ask them?

<details>
<summary>Answers</summary>

1. A break-in that worked is a *successful* login. With stolen credentials, there may not be a single failed attempt.
2. You know that only once you have triggered it on purpose. Perhaps it is broken, perhaps the traffic does not pass the sensor at all.
3. Otherwise, whoever has taken over a server would also get onto the collection point and could delete the traces there.
4. "And how many attacks do you miss in return?"

</details>

### New terms

logging, intrusion detection, intrusion prevention, SIEM, detection signature, baseline, false positive, false negative, time synchronization. Short explanations are in the glossary (chapter @glossary).

### What comes next

You now notice when something happens. It is better still to close the hole beforehand. Chapter @vulnerabilities shows how to find the advisories that concern you in the daily flood.

## Sources {-}

1. BSI: Mindeststandard zur Protokollierung und Detektion von Cyberangriffen, version 2.1, November 11, 2024, requirement PD.2.1.04, <https://www.bsi.bund.de/SharedDocs/Downloads/DE/BSI/Mindeststandards/MST_BSI_PD_Version_2_1.pdf?__blob=publicationFile> (minimum standard for logging and detecting cyberattacks, in German)
2. Wazuh: 5.0.0 Release notes, December 15, 2026, <https://documentation.wazuh.com/current/release-notes/release-5-0-0.html>
3. OpenBSD manual page syslog.conf(5), <https://man.openbsd.org/syslog.conf.5>
4. Suricata User Guide, <https://docs.suricata.io>
5. Zeek Documentation, <https://docs.zeek.org>
6. OpenBSD manual page crontab(5), <https://man.openbsd.org/crontab.5>
7. rsyslog: ommail, Mail Output Module, <https://docs.rsyslog.com/doc/configuration/modules/ommail.html>
8. Oneconsult: Deception-basierte Verteidigung mit Canarytokens, iX 2/2024, <https://www.oneconsult.com/wp-content/uploads/2024/02/Deception-basierte-Verteidigung-mit-Canarytokens_ix.2024.02.106_110.pdf> (defense by deception with canary tokens, in German)
