# Running pf

**Learning goal:** After this chapter you can change rules during operation, find faults with the help of the logs and restore the previous state.

**Prerequisites:** Chapters @traffic-analysis, @nmap and @setting-up-pf. The ruleset from chapter @setting-up-pf is running on `fw`.

> **Tested with:** Commands and syntax follow the PF User’s Guide and the manual pages for OpenBSD 8.0. All examples apply to pf on **OpenBSD**. The log, tables, connection limit, fault finding and the pair of firewalls were run through on OpenBSD 8.0 in virtual machines, `authpf` and the system upgrade were not. The connection limit ran on OpenBSD at the SSH port of the firewall, and with nftables as it stands here, on a published service. The boxes with nftables ran on Debian 13 with nftables 1.1.3 between simulated networks. `keepalived` and `conntrackd` have not been tried out.

## "Nothing has worked since yesterday"

Friday, 4 p.m. The colleague with the site plans can no longer reach the map service. "Since yesterday," she says. Yesterday, Jonas changed a rule. Or was that the day before? And what exactly was there before?

Setting up a firewall takes a day. Running it takes ten years. During this time it is decided whether the ruleset stays a plan or decays into the 140 rules from chapter @planning-firewalls. For this you need three skills: seeing what happens, making changes that others can follow, and getting back quickly.

## Seeing: the log of pf

Rules with the word `log` keep a record. In our ruleset, that is mainly `block log all`. pf sends a copy of the headers to the interface `pflog0`. The service `pflogd` writes it to `/var/log/pflog` [1, 2].

The file cannot be read as text. You use a tool for it that you already know:

```console {on="fw, OpenBSD 8.0, pf"}
# tcpdump -n -e -ttt -i pflog0
# tcpdump -n -e -ttt -r /var/log/pflog
```

The first command shows live what is happening right now, the second reads the stored file. A line looks roughly like this:

```text {on="fw, OpenBSD 8.0, pf"}
Dec 22 15:06:20.891268 rule 0/(match) block in on vio1: 10.10.20.10.42392 > 10.10.10.10.22: S ...
```

| Part | Meaning |
|---|---|
| `rule 0/(match)` | Rule number 0 decided |
| `block in on vio1` | Blocked, on the way in, at the interface to the guest network |
| `10.10.20.10.42392 > 10.10.10.10.22` | `guest` wanted to reach `admin`, port 22 |

`pfctl -vvsr` tells you which rule has the number 0. The number behind the `@` is the one. It applies only to the ruleset that is loaded at the moment, and it shifts when you insert lines.

### Filtering the log

A few special filters are added to those from chapter @traffic-analysis:

```console {on="fw, OpenBSD 8.0, pf"}
# tcpdump -n -e -ttt -i pflog0 action block and on vio1
# tcpdump -n -e -ttt -r /var/log/pflog host 10.10.20.10 and port 22
```

> **The same with nftables: the log.** The lines with `log prefix` end up in the log of the kernel:
>
> ```console {on="Debian 13, nftables"}
> # journalctl -k -f -g 'blocked: '
> # journalctl -k --since today -g 'SRC=10.10.20.10.*DPT=22 '
> ```
>
> On Alpine, the same is in `/var/log/messages`. There is no rule number. If you want to know which rule blocks, give it a text of its own after `prefix`. And `limit rate 5/minute` also means: out of a hundred blocked packets you see only a few. Take it out while you are looking for a fault.

### What should be recorded?

Too little does not help, and neither does too much. A usable start:

| Traffic | Record it? | Why? |
|---|---|---|
| Blocked between internal zones | yes | Rare and almost always significant |
| Blocked from the internet | with care | Constant noise, fills the disk |
| Permitted administrative access (SSH) | yes | Who was on the firewall, and when? |
| Permitted everyday traffic | no | A large amount, delicate for data protection |

You filter out expected noise with a rule of its own without `log`, for example the constant broadcasts of Windows computers. With rules that create a state, only the first packet is recorded. That is enough: you see every connection once.

The log contains addresses and therefore personal data. Limit access to it and decide how long you keep it. OpenBSD rotates the file regularly with `newsyslog`, and the number of versions kept is in `/etc/newsyslog.conf`.

## Seeing: states and counters

| Question | Command |
|---|---|
| Who is talking to whom right now? | `pfctl -ss` |
| Does `guest` have open connections? | `pfctl -ss`, filtered with `grep 10.10.20.10` |
| Which rules are used? | `pfctl -vsr` |
| How full is the state table? | `pfctl -si` |
| An overview like the one from `top`? | `systat states` |

If you want to take all connections away from a computer at once, for example because it behaves suspiciously, you need two steps in this order:

```console {on="fw, OpenBSD 8.0, pf"}
# pfctl -t blocked -T add 10.10.20.10
# pfctl -k 10.10.20.10
```

The first one prevents new connections, the second one ends existing ones that start from this address. You end connections *to* it with `pfctl -k 0.0.0.0/0 -k 10.10.20.10`.

> **The same with nftables: states and counters.**
>
> | Question | Command |
> |---|---|
> | Who is talking to whom right now? | `conntrack -L` |
> | Only `guest`? | `conntrack -L -s 10.10.20.10` |
> | Which rules are used? | `nft list ruleset`, but only for rules with the word `counter` before `accept` |
> | How full is the table? | `conntrack -C` |
>
> ```console {on="Debian 13, nftables"}
> # nft add element inet fw blocked { 10.10.20.10 }
> # conntrack -D -s 10.10.20.10
> # conntrack -D -d 10.10.20.10
> ```
>
> On Debian, `conntrack` is a package of its own. In the lab, it comes with the template.

## Acting: tables and limits

### Blocking addresses without reloading

The table `<blocked>` from chapter @setting-up-pf is your quick switch:

```console {on="fw, OpenBSD 8.0, pf"}
# pfctl -t blocked -T add 203.0.113.7
# pfctl -t blocked -T show
# pfctl -t blocked -T delete 203.0.113.7
```

Entries like these disappear at a restart. What is to stay belongs in a file, which you name with `file` when you create the table.

> **The same with nftables: blocking addresses.**
>
> ```console {on="Debian 13, nftables"}
> # nft add element inet fw blocked { 203.0.113.7 }
> # nft list set inet fw blocked
> # nft delete element inet fw blocked { 203.0.113.7 }
> ```
>
> With `flush ruleset` at the beginning of the file, the list is empty after every load. In our test, a blocked address was free again afterwards. What is to stay, you write into the file with `elements = { ... }`.

### Blocking excessive connections automatically

Suppose customers of the office deliver large plans over SFTP, the file transfer of SSH. The service runs on `web` in the DMZ on port 2222, with accounts that can do nothing else, and it is published to the internet. Somebody who connects to it a hundred times a minute has not mistyped a password. pf can count new connections per sender and put those who overdo it into a table. This technique is called a **connection limit**:

```text {on="fw, OpenBSD 8.0, pf"}
table <guessers> persist
block in log quick from <guessers>

pass in log on egress inet proto tcp to (egress) port 2222 rdr-to $web \
    keep state (max-src-conn 10, max-src-conn-rate 5/60, \
                overload <guessers> flush global)
```

In words: at most 10 connections per sender at the same time, at most 5 new ones in 60 seconds. Whoever tries more ends up in the table, and `flush global` ends all of their connections.

Port 22 of the firewall itself does not get a rule like this. It stays closed towards the internet, with or without a limit. You reach it from `admin` (rule 1), and from outside only through the VPN (chapter @vpn).

Let entries expire again, because addresses change owners. This line in the `crontab` of `root` removes, every hour, everything that has not attracted attention for more than a day:

```text {on="fw, OpenBSD 8.0, pf"}
0 * * * * /sbin/pfctl -t guessers -T expire 86400
```

> **The same with nftables: connection limit.**
>
> ```text {on="Debian 13, nftables"}
>   set attempts { type ipv4_addr; flags dynamic; timeout 1m; }
>   set guessers { type ipv4_addr; flags dynamic,timeout; timeout 1d; }
> ```
>
> ```text {on="Debian 13, nftables"}
>     # arrival
>     ip saddr @guessers drop
> ```
>
> ```text {on="Debian 13, nftables"}
>     # forward, before the line with "ct status dnat accept"
>     ip daddr $web tcp dport 2222 ct state new \
>         add @attempts { ip saddr limit rate over 5/minute } \
>         add @guessers { ip saddr } drop
> ```
>
> Publishing the port itself is done as in section @from-the-lab-to-the-real-line. The sixth attempt within a minute blocks the address. `timeout 1d` makes it expire by itself after a day, so no entry in the `crontab` is needed. Because the block is in `arrival`, it also hits open connections.

> **Careful:** The rule counts connections, not failed attempts. A whole office can sit behind one address, and a backup program also opens many connections quickly. Start with generous values, watch, and then tighten them. And keep in mind: the best protection against password guessing is not to accept any passwords (chapter @keys-and-certificates).

## Tidying: anchors

An **anchor** is a ruleset within the ruleset. At its place, pf reads a collection of rules of its own, which is maintained separately [1]:

```text {on="fw, OpenBSD 8.0, pf"}
anchor "guestnet" on $guest
load anchor "guestnet" from "/etc/pf.guestnet"
```

Anchors help you in several ways:

- **Changing parts separately.** The content can be reloaded alone without touching the rest:

  ```console {on="fw, OpenBSD 8.0, pf"}
  # pfctl -a guestnet -nf /etc/pf.guestnet
  # pfctl -a guestnet -f /etc/pf.guestnet
  # pfctl -a guestnet -sr
  ```

- **Temporary rules.** For an event, you load rules into an anchor and empty it afterwards with `pfctl -a event -Fr`.
- **Responsibilities.** Different people maintain different anchors. This becomes important in chapter @university-network.

Macros from the main file do not apply in an anchor with a file of its own, you have to define them there again. "The last matching rule decides" also applies in anchors. So a later rule in the main ruleset can overrule the anchor if there is no `quick` there.

> **The same with nftables: chains of your own instead of anchors.** A chain without a hook runs only if another one calls it:
>
> ```text {on="Debian 13, nftables"}
>   chain guestnet { }
> ```
>
> ```text {on="Debian 13, nftables"}
>     # forward
>     iifname $guest jump guestnet
> ```
>
> You load the content alone, from a file of its own:
>
> ```text {on="Debian 13, nftables" file="/etc/nftables.guestnet"}
> flush chain inet fw guestnet
> add rule inet fw guestnet ip daddr 10.10.30.10 tcp dport 443 accept
> ```
>
> First check it, then load it:
>
> ```console {on="Debian 13, nftables"}
> # nft -c -f /etc/nftables.guestnet && nft -f /etc/nftables.guestnet
> ```
>
> An `accept` in this chain is final, no later line in `forward` can overrule it. So what must never be permitted has to stand *before* the `jump`. We have not found a direct counterpart to `authpf`.

### authpf: rules for people who have signed in

Sometimes it is not an address but a *person* that should be allowed something. `authpf` is a special login shell for SSH. As long as the session is open, it loads additional rules for the address of this person into the anchor `authpf/*`. When the session ends, the rules and the connections disappear. In this way you can, for example, let in a service technician for two hours without having to clean up afterwards.

## Changing without fear

### The procedure

Every change goes the same way, even the small one on Friday afternoon:

1. **Note the reason.** Who wants what, what for, until when?
2. **Change the plan.** Matrix and proof table first.
3. **Change the file** and check it with `pfctl -nf`.
4. **Load with a lifeline** from section @from-the-matrix-to-the-rule-set.
5. **Prove it.** The new thing works, *and* what was blocked before still is.
6. **Record it.** What was changed, when and by whom?

Do not shorten step 5. If you check only whether the wanted thing works now, you miss what you opened *in addition*.

### Keeping old versions

OpenBSD helps you out of the box. Files listed in `/etc/changelist` are compared every day. If something changes, `root` gets the differences by email, and the previous version is under `/var/backups` [2].

To go back more than one step, you need version control. With `git`, one directory is enough for a start:

```console {on="fw, OpenBSD 8.0"}
# pkg_add git
# mkdir -m 700 /root/firewall && cd /root/firewall && git init
# cp /etc/pf.conf . && git add pf.conf && git commit -m "State after chapter @setting-up-pf"
```

In the lab, `fw` has no internet, so `pkg_add` fails there. In that case, keep the directory on `admin`, where `git` is already present from the template. Put the file on `fw` where your account can read it, here `jonas`:

```console {on="fw, OpenBSD 8.0"}
# install -o jonas -m 600 /etc/pf.conf /home/jonas/
```

On `admin`, you then fetch it:

```console {on="admin, Debian 13"}
$ scp jonas@10.10.10.1:pf.conf .
```

From now on, you copy the file after every successful change and write a line about *why*. `git log -p` then answers the question "What has changed since Wednesday?"

Include the other files that belong to the firewall as well: `/etc/sysctl.conf`, `/etc/hostname.*`, `/etc/dhcpd.conf` and the plan. And keep a copy outside the firewall.

### The rollback plan

A **rollback plan** answers three questions *before* the change: How do I notice that it has gone wrong? By when do I decide that? Which command takes me back? For pf, the command is:

```console {on="fw, OpenBSD 8.0, pf"}
# pfctl -f /etc/pf.conf.good
```

> **The same with nftables: back.** `nft -f /etc/nftables.good`. nftables loads a file completely or not at all: if there is a mistake in line 40, the old ruleset still applies.

### Cleaning up is part of it

Set yourself an appointment twice a year:

- Which rules have never matched since the last load, according to `pfctl -vsr`?
- Which time limit has expired?
- Which responsible people no longer exist?
- Is the proof table still right? Run through it completely once.

The counters start from the beginning at every load. Note down where they stand before you change something. And do not delete an unused rule at once. Switch it off with a `#` and the date. If nobody complains for four weeks, it goes.

## Finding faults with a system

Back to the colleague with the site plans. Instead of guessing, you walk along the way of the packet:

![Decision tree for finding faults in pf](../images/finding-faults.svg)

*Figure: From the complaint to the cause with four questions at most.*

1. **Have it described exactly.** Which computer, which destination, what time? "Does not work" is not a description.
2. **Does the packet arrive at the firewall?** Capture at the incoming interface while the fault is being triggered.
3. **Does pf block it?** Watch `pflog0` at the same time. If a line appears there, it names the guilty rule.
4. **Does it go out again?** Capture at the outgoing interface.
5. **Does an answer come?** If the packet goes out but nothing comes back, the cause is behind the firewall: at the destination or on its way back.

If the log shows nothing although something is being blocked, the rule that decides is missing its `log`. That is why we put it right at the basic rule.

## When the firewall fails

A single firewall is also a single point on which everything depends. OpenBSD can join two devices into a pair.

![Two firewalls share an address, pfsync transfers the states](../images/carp.svg)

*Figure: Both firewalls share one address. If the active one fails, the other takes over.*

- **CARP** (Common Address Redundancy Protocol) gives both a common address. The active one reports regularly. If the report does not come, the other one takes over. For the other computers, nothing changes.
- **pfsync** transfers the state table all the time. This way, existing connections survive the switch.

This example shows a part of the setup for the common address `10.10.10.1`:

```console {on="fw, OpenBSD 8.0"}
# ifconfig carp0 create
# ifconfig carp0 vhid 1 pass SECRET carpdev vio0 advskew 0 10.10.10.1 netmask 255.255.255.0
```

On the second device, you use the same command with `advskew 100`. The higher value makes it the reserve. The firewall rules must permit both protocols:

```text {on="fw, OpenBSD 8.0, pf"}
pass on $lan inet proto carp
pass on $sync proto pfsync
```

On this, note the PF User’s Guide: rules refer to the *real* interface (`vio0`), not to `carp0`. And pfsync is not protected by itself: connect the two devices over a cable of their own for it, or secure the link with IPsec.

> **The same with nftables: two firewalls.** On Linux, two devices share an address with `keepalived` (the VRRP protocol), and `conntrackd` transfers the states. Both are separate programs with their own configuration. We have not tried them out. Whoever needs a pair and has the choice gets there faster with CARP and pfsync.

For a small office, a pair is often too much. A second, prepared machine in the cupboard and a current copy of the configuration bring you back in half an hour. What matters is that you have practiced this half hour once. In chapter @university-network you build the pair in the lab.

## Looking after the firewall itself

The firewall, too, is a computer with software.

- **Updates:** `syspatch` installs fixes for the running version, `sysupgrade` moves on to the next one. A new OpenBSD appears about every six months, and only the two newest versions get fixes. So make the change a fixed part of your plan.
- **Additional programs** are kept up to date with `pkg_add -u`. The less is installed, the less there is to look after.
- **Access** only from the management zone, only with a key, only with personal accounts.
- **Time** through `ntpd`. Without the right time, logs are hardly worth anything.
- **No other tasks.** A firewall that serves files on the side is not a good firewall.

## pf is not always the same pf

You will find pf examples on the web that do not work on your system. The reason is a common origin followed by separate development:

| | OpenBSD | FreeBSD, the basis of OPNsense | macOS |
|---|---|---|---|
| State | Original, developed continuously | Older offshoot with extensions of its own | Old offshoot |
| Address translation | `match out ... nat-to` | traditionally `nat on ... -> ...`, since FreeBSD 15.0 also `nat-to` | `nat on ... -> ...` |
| Redirection | `pass in ... rdr-to` | traditionally `rdr on ... -> ...`, since FreeBSD 15.0 also `rdr-to` | `rdr on ... -> ...` |
| Operation | Text file | Text file, with OPNsense a web interface | Text file, together with system rules |

So FreeBSD is moving closer again. The old notation still applies there [3]. All the same, do not rely on a ruleset running unchanged on both systems.

With **OPNsense**, something important is added: rules from the web interface have `quick` by default. So there, the *first* matching rule wins. If you have read this book and sit in front of OPNsense for the first time, write this in large letters on your screen. Everything else, zones, matrix, proof, stays the same.

### pf on macOS

Besides the application firewall from chapter @host-firewalls, macOS also contains pf, but in an old version changed by Apple. Apple explicitly says that pf is not an interface for developers [4], and the system itself creates rules there, for example for Internet Sharing.

On single computers, you can use it to express what the application firewall cannot: SSH only from `10.10.10.0/24`. Write the rules into a file of **your own** and do not change `/etc/pf.conf`:

```text {on="macOS 26, pf"}
block in all
pass in proto tcp from 10.10.10.0/24 to any port 22 flags S/SA keep state
pass in inet proto icmp all icmp-type echoreq keep state
pass out all keep state
```

On macOS 26, `pfctl -nf` accepts this file. It was not loaded and measured there.

If you manage several Macs, mobile device management (MDM) and the application firewall are the better choice. Reports about pf misbehaving after system updates [5] speak against building on it permanently.

## Exercise: Three mistakes

An intern has "improved" the ruleset. Since then, complaints have been piling up. Load this version on `fw` with a lifeline. The addresses belong to the lab. Both pieces are one file:

```text {on="fw, OpenBSD 8.0, pf" file="/etc/pf.conf.three-mistakes"}
lan   = "vio0"
guest = "vio1"
dmz   = "vio2"
web   = "10.10.30.10"
admin = "10.10.10.10"

table <blocked> persist { 10.10.20.0/24 }

set block-policy drop
set skip on lo
```

The rules come after these settings:

```text {on="fw, OpenBSD 8.0, pf" file="/etc/pf.conf.three-mistakes"}
block log all
antispoof log quick for { $lan $guest $dmz }
block in log quick from <blocked>

pass in on $lan inet proto tcp from $admin to ($lan) port 22
pass in inet proto icmp to self icmp-type echoreq
pass in on $guest inet proto tcp from $guest:network to $web port 3000
pass in on $lan inet proto tcp from $admin to $web port 22
pass in on $lan inet proto tcp from $lan:network to $web port 3000
block in on $lan proto tcp to port 3000
pass out inet proto tcp from any to any port 22
```

There are three complaints:

1. "As a guest, I cannot reach the application."
2. "From `admin`, I cannot reach the application either, but SSH to `web` works."
3. "Since the intern fixed complaints 1 and 2, the application still does not work."

**Task (60 minutes):** Find the causes *with the help of pflog and captures*, not just by reading the file. For each one, write down: observation, guilty rule, correction, proof. After that, work through the complete proof table.

<details>
<summary>Hints</summary>

**Mistake 1:** The whole guest network is in the table `<blocked>`. pflog shows blocks at `vio1` with the number of the `quick` rule. There is no existing state that would let the packets through, because no connection is ever made. Correction: remove the entry in the file *and*, with `pfctl -t blocked -T delete 10.10.20.0/24`, from memory. Reloading alone is not enough, because a table with `persist` keeps its entries.

**Mistake 2:** The line `block in on $lan proto tcp to port 3000` stands after the permission and is therefore the last matching rule. pflog shows *nothing*, because this line is missing the `log`. That is exactly the clue: in the capture, the packet arrives at `vio0`, does not leave at `vio2`, and the log says nothing. `pfctl -vsr` gives the rule away by its rising counter. Correction: delete the line.

**Mistake 3:** `pass out` permits only port 22 now. Packets to port 3000 may come in, but may not go out at `vio2`. pflog shows `block out on vio2`. The word `out` is the decisive clue. Correction: `pass out inet`.

Mistake 3 was there from the start, but the others covered it up. That is typical: measure again after every correction instead of assuming that there was only one cause.

</details>

### How to check your solution

- For every mistake, there is a line from a log or a capture as evidence.
- The complete proof table is right again, including the blocked cells.
- The corrected version is in version control with a reason.

## Summary

- `block log all` makes blocks visible, `tcpdump` on `pflog0` shows them live with the rule number.
- Record what is rare and significant.
- Tables change the behavior at once, without a new ruleset.
- Connection limits slow down guessing. Entries should expire again.
- Anchors divide a ruleset into parts that are maintained separately.
- Every change has a reason, a plan, a check, a lifeline and a proof.
- To find a fault, you follow the packet: in, log, out, answer.
- A failure needs practice too.
- pf on FreeBSD and macOS differs from OpenBSD, and OPNsense works with `quick`.

### Review questions

1. You block a computer through the table, but its download goes on. What is missing?
2. In the capture, a packet arrives at `vio0` and does not leave at `vio2`, and pflog is empty. Name two possible causes.
3. Why is `max-src-conn-rate 5/60` unsuitable for a web server?
4. According to its counter, a rule has never matched. May you delete it at once?
5. You carry your ruleset over into the web interface of OPNsense, in the same order. What goes wrong?

<details>
<summary>Answers</summary>

1. Ending the existing states with `pfctl -k`.
2. A `block` rule without `log`, or forwarding is switched off. A missing route is possible too.
3. A browser often opens several connections for a single page. Normal visitors would be blocked at once.
4. No. The counter starts again at every load, and some rules are needed only once a year, for example for the annual accounts. Switch it off, note the date, wait.
5. There, the first matching rule wins. If the general block stands right at the top, as with OpenBSD, everything is blocked.

</details>

### New terms

anchor, pflog, connection limit, rollback plan, CARP, pfsync. Short explanations are in the glossary (chapter @glossary).

### What comes next

The firewall is up: you can survey, plan, protect and run a network. In chapter @vpn you open it again in a controlled way, for people who work on the road.

## Sources {-}

1. OpenBSD PF User’s Guide, <https://www.openbsd.org/faq/pf/>, sections "Logging", "Anchors", "Tables", "authpf" and "Firewall Redundancy with CARP and pfsync"
2. OpenBSD manual pages pfctl(8), pflogd(8), changelist(5), <https://man.openbsd.org>
3. FreeBSD 15.0 Release Notes, <https://www.freebsd.org/releases/15.0R/relnotes/>
4. Apple: TN3165, Packet Filter is not API, <https://developer.apple.com/documentation/technotes/tn3165-packet-filter-is-not-api>
5. Apple Developer Forums: PF rules issue on macOS 15, <https://developer.apple.com/forums/thread/776914>

Further reading: Peter N. M. Hansteen, *The Book of PF*, 4th edition, No Starch Press 2026.
