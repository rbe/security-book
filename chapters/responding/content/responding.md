# Responding and Improving

**Learning goal:** After this chapter you can act in the right order during a security incident, and you have a yearly plan that brings together all the checks of a larger network.

**Prerequisites:** Chapters @emergency, @running-pf, @hardening-servers, @central-login and @monitoring. The emergency card, the reporting duties and the fallback operation from chapter @emergency apply here too. This chapter adds what the technicians do in a network with servers and zones.

> **Tested with:** The information about reporting duties applies to Germany, as of December 2026. It is not legal advice. The commands for pf were run on OpenBSD 8.0, including the ruleset for the emergency with measurements from all four zones, the snapshot with memory on Proxmox VE 9.3, both in virtual machines. The boxes with nftables ran on Debian 13 with nftables 1.1.3 between simulated networks.

## Friday, 16:40

The alarm from chapter @monitoring appears on Jonas's phone: *connection from the DMZ into the LAN blocked.* It is the twelfth attempt in five minutes. Jonas has not touched the web server today. Nobody else has either.

In the next few minutes, he will be tempted to do the wrong thing: switch the server off, quickly install all updates, delete a few suspicious files and hope that everything is fine on Monday. Each of these actions destroys evidence, and none of them answers the most important question: *Is the attacker somewhere else too?*

The card from chapter @emergency tells him whom to call. For a server on the internet, it is not enough. This chapter consists of decisions that you make on a quiet Tuesday.

## Event or incident?

Not every alarm is an emergency. A **security incident** exists when a security objective has been violated or very probably has been. Define levels, so that nobody has to think about it for long:

| Level | Example | Who decides | Time |
|---|---|---|---|
| **Minor** | An attempt at guessing on the VPN, blocked | Technicians alone | next working day |
| **Serious** | A server behaves strangely, an account was taken over | Technicians, management is informed | immediately |
| **Emergency** | Data is being encrypted, several systems are affected, data has leaked | Management | immediately, by every means |

> **Remember:** When in doubt, one level higher. A false alarm costs an evening, an overlooked incident perhaps the office.

A promise belongs to this, and it has to come from management: whoever reports something does not get into trouble, not even if they clicked on the wrong link themselves. Whoever fears punishment reports late.

**And sometimes it is not an attack at all.** On the evening of May 5, 2026, many websites and mailboxes under .de had suddenly disappeared, at least for some people. At the neighbor's, everything worked. It looked like an attack on half the country. DENIC, the registry for .de, had changed a key for the signatures of the .de zone, as planned. A programming error created a separate key for each of the security modules, and only about a third of the signatures could still be verified. Name servers that check DNSSEC did exactly what they are there for and delivered nothing anymore, not even for domains without DNSSEC. After about three hours, it was over. The error had never shown up in the test system, because there was only a single module there [3].

There are two lessons in this. During an outage, first ask whether others have the same problem, over a different way into the network, for example by phone. And a stopgap, such as switching off the check for .de, gets an expiry date before it is set up.

## The steps of incident response

![Five steps from detecting to evaluating, with the tasks of technicians and management](../images/steps.svg)

*Figure: Technicians and management work at the same time. Every step has a task on both sides.*

The steps are not strictly one after the other. While cleaning up, you often find another machine and begin again there. The American agency NIST too now describes the response to incidents as part of ongoing risk management and no longer as a one-time process [1].

### Step 1: Detect and confirm

Two things first, before any command:

1. **Begin a written record.** Paper, or a computer that is not affected. Time, observation, action, name. You will need it later for the report, the insurance and the evaluation.
2. **Change the channel.** If your own network is affected, the attacker may be reading along in email and chat. Use the phone.

Then you check whether the alarm is right. The note from section @from-the-alarm-to-the-human tells you how. Look on the collection point, not on the suspicious computer, because you can no longer trust what that one tells you.

### Step 2: Contain

**Containment** means: it does not get worse. Disconnect the computer from the network, but **do not switch it off**. In memory there are traces that disappear with the power: running programs, open connections, sometimes even keys.

On `fw` (OpenBSD) with the table from chapter @setting-up-pf, first block new connections. Then write down which ones are open right now:

```console {on="fw, OpenBSD 8.0, pf"}
# mkdir -p -m 700 /var/incident && cd /var/incident
# pfctl -t blocked -T show > blocked.txt
# pfctl -t blocked -T add 10.10.30.10
# pfctl -vss > states.txt
```

`states.txt` is evidence that exists only in this minute: whom the computer is talking to, for how long and how much. The next two lines erase it from the firewall, because they end the connections from this computer and to it:

```console {on="fw, OpenBSD 8.0, pf"}
# pfctl -k 10.10.30.10
# pfctl -k 0.0.0.0/0 -k 10.10.30.10
```

Without them, open connections keep running, as you know from chapter @setting-up-pf.

> **The same with nftables: containing.**
>
> ```console {on="Debian 13, nftables"}
> # mkdir -p -m 700 /var/incident && cd /var/incident
> # nft list ruleset > ruleset.txt
> # nft add element inet fw blocked { 10.10.30.10 }
> # nft insert rule inet fw forward ip daddr 10.10.30.10 drop
> # conntrack -L > states.txt
> # conntrack -D -s 10.10.30.10
> # conntrack -D -d 10.10.30.10
> ```
>
> `ruleset.txt` holds the list `blocked` too. The line with `insert` also blocks the way *to* this computer, which the list alone does not do. `conntrack -L` has to come before `-D`, because `-D` deletes what you want to keep.

Keep the limit of this measure in mind: the attacker still reaches other computers *in the same zone*, because this traffic does not pass `fw`. So with a virtual machine, you additionally disconnect the network card, and with a real computer you pull the cable.

Containment includes accounts too. Lock the affected account and end its running sessions. Change passwords from a clean computer.

| Situation | Containment |
|---|---|
| A server is behaving suspiciously | Disconnect from the network, leave switched on |
| An account was taken over | Lock it, end sessions, set up the second factor anew |
| Encryption is running right now | Immediately disconnect all reachable systems, the hard way too. Here speed counts more than traces |
| Extent unclear | Cut the connection to the internet and between the zones (section @a-ruleset-for-the-emergency), take the backup off the network |

The last row hurts. So settle *beforehand* with management who may order it, and that this person can be reached on a Friday evening or has a deputy.

### Step 3: Preserve evidence

**Evidence preservation** serves two purposes: you want to understand what happened, and a criminal complaint should not fail for lack of evidence. The rule is: volatile things first.

1. **Memory and running state.** With virtual machines, this is simple. A snapshot with memory captures everything. On the Proxmox server:

   ```console {on="Proxmox VE"}
   # qm snapshot 231 incident --vmstate 1
   ```

2. **The firewall's logs.** The open connections are already in `states.txt` from step 2. The log goes next to it:

   ```console {on="fw, OpenBSD 8.0, pf"}
   # cp /var/log/pflog* /var/incident/
   ```

3. **Disks.** A copy of the entire disk, before anybody cleans anything up.
4. **The collection point.** It deletes logs after 90 days. One command stops that (section [How long to keep it on the collection point](#how-long-to-keep-it-on-the-collection-point)):

   ```console {on="loghost, Debian 13"}
   # touch /etc/keep-logs
   ```

5. **Checksums** of everything, noted in the written record:

   ```console {on="admin, Debian 13"}
   $ sha256sum * > checksums.txt
   ```

After that, work only with copies.

In an emergency, get professionals for this step. Searching the running system without the necessary skill often does more damage than waiting.

### Step 4: Recover

You must be able to answer three questions *before* you let anything back onto the network:

- **How** did somebody get in? Otherwise they will be back on Monday.
- **Since when?** This determines which backup is still clean.
- **Where else?** Look for the same signs on all systems.

A system that has been taken over is **rebuilt, not cleaned**. You can never be sure that you have found everything. With the template and the scripts from chapter @hardening-servers, rebuilding is faster anyway. Only the data comes from the backup, not the programs.

A sensible order:

1. Firewall and management zone
2. Name resolution, time and central login
3. Backup and collection point for logs
4. The application without which the office cannot work
5. Everything else

If the attacker had an administrator account of the domain or was on the domain controller, all accounts are theirs, and new passwords alone do not change that. Then section [When the domain itself was taken over](#when-the-domain-itself-was-taken-over) comes before point 3.

All passwords and keys that were on affected systems count as known and are replaced. Monitor the restored systems especially closely for a few weeks.

### Step 5: Evaluate

The **lessons learned** meeting takes place within two weeks, while memories are fresh. Five questions are enough:

1. What happened, with times?
2. What worked well?
3. What cost time?
4. Which measure would have interrupted the way in?
5. What do we change, who does it, by when?

You are looking for causes, not for somebody to blame. "The employee clicked" is not a cause. "One click was enough to get at all project data" is one. The university from chapter @university-network even published its report. Everybody benefits from that, this book included.

## A ruleset for the emergency

If you do not know how far the attacker has got, you separate everything. You prepare the ruleset for this on a quiet day. It lets nothing through between the zones anymore. What remains is your access to the firewall and to the collection point, and the firewall's own logs:

```text {on="fw, OpenBSD 8.0, pf" file="/etc/pf.emergency"}
# /etc/pf.emergency on fw: nothing between the zones, only admin may reach loghost
lan     = "vio0"
logzone = "vio3"
admin   = "10.10.10.10"
loghost = "10.10.50.20"

set block-policy drop
set skip on lo

block log all
pass in  on $lan inet proto tcp from $admin to ($lan) port 22
pass in  on $lan inet proto tcp from $admin to $loghost port 22
pass out on $logzone inet proto tcp to $loghost port { 22 514 }
```

No rule in this file uses the table `<blocked>`, so its entries have no effect for now. pf keeps them in memory, but a restart empties the table. So first save the table and the open connections, then load:

```console {on="fw, OpenBSD 8.0, pf"}
# mkdir -p -m 700 /var/incident && cd /var/incident
# pfctl -t blocked -T show > blocked-all.txt
# pfctl -vss > states-all.txt
# pfctl -nf /etc/pf.emergency && pfctl -f /etc/pf.emergency
```

Loading it is not enough, because existing connections keep running. End them for the guest network and the DMZ, in both directions:

```console {on="fw, OpenBSD 8.0, pf"}
# pfctl -k 10.10.20.0/24
# pfctl -k 0.0.0.0/0 -k 10.10.20.0/24
# pfctl -k 10.10.30.0/24
# pfctl -k 0.0.0.0/0 -k 10.10.30.0/24
```

> **The same with nftables: the "emergency" ruleset.** It is a second file, for example `/etc/nftables.emergency`:
>
> ```text {on="Debian 13, nftables" file="/etc/nftables.emergency"}
> flush ruleset
> table inet fw {
>   chain input {
>     type filter hook input priority filter; policy drop;
>     iif "lo" accept
>     ip saddr 10.10.10.10 ip daddr 10.10.10.1 tcp dport 22 accept
>     ip saddr 10.10.50.20 ct state established accept
>   }
>   chain forward {
>     type filter hook forward priority filter; policy drop;
>     ip saddr 10.10.10.10 ip daddr 10.10.50.20 tcp dport 22 accept
>     ip saddr 10.10.50.20 ip daddr 10.10.10.10 tcp sport 22 ct state established accept
>   }
> }
> ```
>
> The usual line `ct state established,related accept` is missing here on purpose. Because of this, all other connections stop immediately, without any `conntrack -D`. So here too, save first and then load:
>
> ```console {on="Debian 13, nftables"}
> # nft list ruleset > /var/incident/ruleset-all.txt
> # conntrack -L > /var/incident/states-all.txt
> # nft -f /etc/nftables.emergency
> ```

Your own session from `admin` stays up. Write next to it what you lose by this: `web` no longer delivers anything to the collection point either. When you need the normal rules again, you load `/etc/pf.conf`, and the entries in `<blocked>` count again. If `fw` was restarted in between, you fill the table from the file with `pfctl -t blocked -T add -f /var/incident/blocked-all.txt`.

## Reporting when the BSI Act applies

Section @whom-you-call-and-what-you-report says whom every organization notifies: data protection authority, people affected, insurance, contract partners. For important and particularly important entities under the BSI Act, a second clock is added for significant incidents (Section 32 BSIG) [2]:

| Report to the BSI | Deadline from becoming aware |
|---|---|
| Early warning | 24 hours |
| Report with an initial assessment | 72 hours |
| Final report | at the latest one month after the report |

Who is covered and what is demanded beyond reporting is in section @nis-2-ten-points-and-a-signature. Settle this today and enter the result on the emergency card.

> **Outside Germany:** The three deadlines come from the EU's NIS 2 Directive, so they are similar in every EU country. The authority that receives the report is a different one in each country. Outside the EU, ask your national cybersecurity agency which reports are mandatory for your industry, and check your contracts and your insurance policy.

Both reports ask for things that only the technicians know: since when, which systems, which data, what was done. So keep the written record from step 1 in such a way that management can copy from it.

### What is added to the card

In a network with a firewall of its own, the card from section @the-emergency-card gets three more lines:

```text
   Server:           table <blocked> on fw + disconnect network card
   Zones:            load the "emergency" ruleset: ______________
   Collection point: do NOT switch off, stop the deletion
```

The ruleset for the middle line is in section @a-ruleset-for-the-emergency. How to stop the deletion is in [step 3](#step-3-preserve-evidence).

## The yearly plan

The calendar from section @the-office-calendar still applies. In a network with servers of its own, these dates are added:

| When | What | Chapter |
|---|---|---|
| **daily** | Report on the backup and the alarms, filtered advisories | @server-backup, @monitoring, @vulnerabilities |
| **monthly** | Restarts and updates for devices that do not update automatically | @vulnerabilities |
| | Are logs older than 90 days gone from the collection point? | @monitoring |
| | Remove old versions on the second copy | @server-backup |
| | Compare the members of the administrator groups with the list | @central-login |
| | Remove expired exceptions | @university-network |
| **quarterly** | Vulnerability scan | @vulnerabilities |
| | Inventory of keys and certificates: what expires soon? | @keys-and-certificates |
| | Trigger every alarm once on purpose, "backup failed" too | @monitoring |
| | Look at the header lines, limits and expired exceptions of the web proxy | @web-proxy |
| **every six months** | Move OpenBSD to the new version | @running-pf |
| | Check the rule matrix from all zones, switch off unused rules | @planning-firewalls, @running-pf |
| | Remove unused VPN keys | @vpn |
| | Try out the break-glass account | @central-login |
| | Repeat attack simulations that were passed | @simulating-attacks |
| | Restore an entire server, measure the time | @server-backup |
| **yearly** | Review impact assessments | @requirements |
| | Play through an incident at the table, load the "emergency" ruleset as a rehearsal | @responding |
| | Training for management, check the list of participation | @requirements, @office-email |
| | Restore several systems in the right order | @server-backup |
| | Read the plan for a domain that was taken over, and check that its backup is there | @central-login |
| | Which systems lose their support in the coming year? | @vulnerabilities |

## Exercise: The incident at the table

This exercise needs no computer, but two to five people, among them somebody from management. One person leads and reads aloud.

**Part A: Playing it through (60 minutes).** After each situation, the group answers three questions: What do we know? What do we do now? Who does it?

1. *Friday, 16:40.* The alarm from section @friday-1640.
2. *17:05.* On the collection point, you find the first sign on the web server: Tuesday, 3:12 a.m.
3. *17:30.* An account with administrator rights signed in to a second server on Wednesday night. The person was on vacation.
4. *18:10.* An email arrives: they have your project data and want money.
5. *18:30.* A journalist calls.
6. *Saturday, 9:00.* The backup from Monday is there, and so are those from Tuesday to Thursday.

**Part B: Noting gaps (15 minutes).** Write down where nobody was in charge or a phone number was missing.

**Part C: The "emergency" ruleset (45 minutes).** On `fw`, create the file from section @a-ruleset-for-the-emergency. From `admin` and from `guest`, open one connection each to `web` that stays open. Save the table and the open connections. Then load the ruleset with the lifeline from chapter @setting-up-pf. What do the two connections do? End the states and measure from all three zones. Are both connections in `states-all.txt`? At the end, load `/etc/pf.conf` and check the proof table.

**Part D: Yearly plan (20 minutes).** Transfer the table from section @the-yearly-plan to the calendar that already holds the dates from chapter @emergency. Cross out what does not fit, and give the reason.

<details>
<summary>Hints</summary>

- **Situation 1:** Begin a written record, confirm, disconnect the server and leave it switched on, inform management. Level "serious".
- **Situation 2:** The incident is at least three days old. Backups from Tuesday on are suspect. Stop the deletion of logs.
- **Situation 3:** Now it is an emergency. Lock the account, disconnect the second server, look for further logins by this account, take the backup off the network, call professionals and the ZAC, the cybercrime contact point of the police.
- **Situation 4:** Do not answer, do not pay, save the email. Personal data is presumably affected. The 72-hour deadline is running, on the weekend too.
- **Situation 5:** Only the designated person speaks. What is known, what is unknown, when there will be more.
- **Situation 6:** The backup from Monday is from before the first *known* sign. Check all the same whether there are earlier ones. Check later data item by item and add it. Install programs anew, do not restore them.
- **Part C:** After loading, both connections keep running unchanged, and only `pfctl -k` ends them. After that, two cells of your table stay open: SSH from `admin` to `fw` and to `loghost`. Another computer in the LAN gets no response anymore. In `states-all.txt`, each of the two connections appears twice, once for the zone it enters and once for the zone it leaves. If the file is empty, you saved after `pfctl -k`. If you have locked yourself out, `admin` has a different address than in the file.

There is no perfect solution. The exercise was good if Part B did not stay empty.

</details>

### How to check your solution

- The "emergency" ruleset separates all zones, and the administrator still gets onto `fw`.
- The connections that you ended are in a file.
- Every gap from Part B has a person in charge and a date.
- The yearly plan says when the ruleset will be loaded the next time.

## Summary

- You make the decisions for an emergency beforehand, including the ruleset for it.
- First begin a written record and change the channel, then act.
- Disconnect, do not switch off. Only while encryption is running does speed alone count.
- Save the list of open connections before you end them.
- Preserve volatile evidence first, then work only with copies.
- Rebuild instead of cleaning, and only once the way in is known.
- Whoever falls under the BSI Act has 24 hours for the early warning.
- A yearly plan with dates and names keeps everything alive that you have built in this book.

### Review questions

1. Why is it a mistake to switch off a suspicious server immediately? When is it right all the same?
2. Jonas blocks the web server with the table `<blocked>`. Which computers does the attacker still reach from there?
3. The first sign in the logs is from Tuesday. Why is the backup from Monday still not automatically clean?
4. You have set up the web server anew. Why do you still go onto the network only once the way in is known?
5. Why is the evidence from memory preserved before that on the disk?

<details>
<summary>Answers</summary>

1. The content of the memory is lost, and important evidence with it. It is right when data is being encrypted at that moment and the system cannot be disconnected fast enough.
2. All those in the same zone, because this traffic does not go through the firewall. That is why the network card is disconnected as well.
3. Tuesday is only the day on which something was *noticed* for the first time. The attacker may have been there before.
4. Otherwise the hole is there again on the new system, and the attacker already knows it. Setting it up anew only removes what they left behind.
5. Memory changes with every second and disappears with the power. The disk waits.

</details>

### New terms

security incident, containment, evidence preservation, lessons learned. Short explanations are in the glossary (chapter @glossary).

### What comes next

You are at the end of the road and at the same time back at the beginning: take the risk list from chapter @risks and assess it anew. Some rows have become smaller, perhaps a new one has been added. The glossary (chapter @glossary) accompanies you as a reference.

## Sources {-}

1. NIST SP 800-61 Revision 3: Incident Response Recommendations and Considerations for Cybersecurity Risk Management, April 2025, <https://csrc.nist.gov/pubs/sp/800/61/r3/final>
2. BSI-Gesetz, Section 32, reporting duties, <https://www.gesetze-im-internet.de/bsig_2025/__32.html> (in German)
3. DENIC: Final Report: DNS Outage of 5 May 2026, June 11, 2026, <https://blog.denic.de/en/final-report-dns-outage-of-5-may-2026/>
