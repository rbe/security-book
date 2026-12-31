# Setting Up pf on OpenBSD

**Learning goal:** After this chapter you can turn a rule matrix into a `pf.conf`, check it and load it without locking yourself out.

**Prerequisites:** Chapters @lab, @nmap and @planning-firewalls. You need the rule matrix and the proof table from section @from-the-need-to-the-rule-matrix.

> **Tested with:** Syntax and commands follow the PF User’s Guide and the manual pages for OpenBSD 8.0 [1, 2, 3]. All examples in this chapter apply to pf on **OpenBSD**. FreeBSD and macOS use an older version that differs, see section @pf-is-not-always-the-same-pf. The ruleset from section @from-the-matrix-to-the-rule-set and the proof table were run through on OpenBSD 8.0 in virtual machines. The same goes for the IPv6 rules in section @from-the-lab-to-the-real-line. The rules for the way into the internet (20 to 27) ran on OpenBSD 8.0 between simulated networks in a single machine, with one computer as the internet. `ntpd` and `cron` were not part of that. The validation and the blocklist in `unbound` ran on OpenBSD 8.0 with a signed practice zone of our own, and the message in the log comes from there. `dnssec.works` and the forwarding to a filtering provider were not queried. Of the other examples there, only the syntax was checked, not the operation on an internet line. The guest rules (28 to 31) ran with `dhcpd` and `unbound` in the same setup, without a real access point. For the section on attaching OpenBSD to the line, OpenBSD accepted the file for PPPoE, but there was no provider at the other end. The boxes with nftables ran on Debian 13 with nftables 1.1.3 between simulated networks. The ruleset of the matrix was also loaded with the tools of Alpine 3.24 (nftables 1.1.6) and gave the same proof table. We did not start a whole Alpine system.

## Five seconds of silence

Jonas is sitting at home and changes a rule on the firewall in the office over SSH. He loads the file. The cursor stops moving. No error, no message, nothing. The new file is missing the line that permits remote access. The drive to the office takes forty minutes.

This happens to almost everybody once. After that, people develop habits that prevent it. In this chapter you get them right away, *before* you write the first rule.

## Why OpenBSD

Firewalls exist for Linux too, and many offices have a ready-made device. For the machine between all networks, several things speak for OpenBSD:

- **Everything from one source.** Kernel and base system belong together and are updated together [5]. pf is a part of it, and so is the SSH service. A Linux distribution puts the same together from many projects.
- **Reviewed code.** Since 1996, developers have been reading the source code file by file and looking for simple bugs, because some of them turn into a vulnerability later [6].
- **Secure by default.** Services that you do not need are off [6]. Many programs restrict themselves, as chapter @confining-services shows.

There are limits too. Packages that you install later are not checked as thoroughly [7]. And the support period is short: a release appears about every six months, and only the two newest ones get fixes [7]. So you must move on after a year at the latest, otherwise the advantage is gone. Put the date in your calendar right away.

## How pf thinks

**pf** stands for *packet filter* and has been a fixed part of OpenBSD for many years. It is controlled by a single text file, `/etc/pf.conf`, and a single command, `pfctl`. pf is switched on after the installation.

### Reading a rule

pf rules almost read like English sentences:

```text {on="fw, OpenBSD 8.0, pf"}
pass in on vio0 inet proto tcp from 10.10.10.10 to 10.10.30.10 port 22
```

| Part | Meaning |
|---|---|
| `pass` | Let through, the opposite is `block` |
| `in` | Packets that *arrive* at the firewall, the opposite is `out` |
| `on vio0` | At this interface |
| `inet` | Only IPv4, for IPv6 it is `inet6` |
| `proto tcp` | Only TCP |
| `from ... to ...` | Sender and destination |
| `port 22` | Destination port |

Almost every part may be missing. Then the rule applies to everything: `block all` blocks every packet in every direction at every interface.

### The last matching rule wins

This is where pf differs from most other firewalls, and this is where most mistakes are made. pf goes through the rules from top to bottom and remembers the last one that matched. *That one* decides in the end. If none matches, the packet is let through.

```text {on="fw, OpenBSD 8.0, pf"}
block all
pass in on vio0 proto tcp to port 22
```

An SSH packet matches both lines. The second one is further down, so the packet is let through. If you turn the order around, everything is blocked. As a rule of thumb, you write **from the general to the specific**: first block everything, then permit exceptions.

The word `quick` ends this search. If a rule with `quick` matches, it applies at once, and the rest is not read anymore:

```text {on="fw, OpenBSD 8.0, pf"}
block in quick from <blocked>
```

![A packet passes through the rules, once without and once with quick](../images/rule-evaluation.svg)

*Figure: Without `quick`, the last matching rule decides, with `quick` the first.*

Use `quick` sparingly and only for rules that should apply in any case, such as blocklists. A **ruleset** in which both kinds are freely mixed is not understood by anybody after half a year.

### States come for free

Every `pass` rule automatically remembers the connection it permitted. Packets that belong to it are let through without the rules being read again. So you need no rule for answers.

This has a consequence that surprises many people: **if you load stricter rules, existing connections go on.** The new rule takes effect only on new connections. That is why your SSH session may still work although you have just locked yourself out. Always test with a *new* connection.

### A packet comes by twice

If `admin` wants to get to `web`, the packet goes *in* at `vio0` and *out* again at `vio2`. pf checks it both times. You can filter at both places, but a clear division of labor is easier to follow: **the decision is made on the way in.** What may come in may also go out. One general rule `pass out` is enough for that.

### And on Linux?

All examples in this part also exist for **nftables**, the packet filter of Linux. They are in boxes with the heading "The same with nftables". If you run only OpenBSD, skip them. Chapter @hardening-servers later uses nftables for single servers.

nftables sorts rules into **chains**. Every chain hangs on a **hook**, a place on the path of the packet:

| Hook | Which packets come by? |
|---|---|
| `prerouting` | all that arrive |
| `input` | those addressed to the firewall itself |
| `forward` | those that want to go through it into another network |
| `postrouting` | all that go out |

You should know four differences from pf before you carry anything over:

- **The first matching rule decides,** there is no `quick`. Whoever carries rules over one to one turns their meaning around.
- **Answers need a line of their own,** `ct state established,related accept`.
- **`accept` applies only to its own chain.** A second chain on the same hook may still discard the packet. `drop` is final at once [8].
- **Reloading empties everything,** including blocklists that you filled by hand.

One thing is the same: here too, existing connections go on after stricter rules.

As a Linux for a firewall, **Alpine** fits best next to OpenBSD: small, with few services. You know **Debian** from the lab. It has the longer support period and can be fenced in more tightly with systemd (chapter @confining-services). The ruleset is the same on both:

| | Alpine | Debian |
|---|---|---|
| Install | `apk add nftables` | `apt install nftables` |
| File | `/etc/nftables.nft` | `/etc/nftables.conf` |
| Load at startup | `rc-update add nftables boot` [9] | `systemctl enable nftables` |

## Building blocks for readable rules

**Macros** give things a name. If an address appears in ten places and changes, you change it once:

```text {on="fw, OpenBSD 8.0, pf"}
lan = "vio0"
web = "10.10.30.10"
```

You use them with a dollar sign: `on $lan`.

**Lists** combine several values in curly braces. Internally, pf turns them into several rules:

```text {on="fw, OpenBSD 8.0, pf"}
pass in on $lan inet proto tcp to $web port { 22 3000 }
```

Do not put negated values such as `!10.10.10.5` into lists. Because they become single rules, the negation usually cancels itself out. That is what tables are for.

**Tables** contain many addresses and can be changed during operation without reloading the rules:

```text {on="fw, OpenBSD 8.0, pf"}
table <blocked> persist file "/etc/pf.blocked"
```

`persist` keeps the table even if no rule uses it at the moment. With `const` it cannot be changed. In tables, addresses may be negated, and there the most precise entry applies.

**Short forms for addresses** save typing and mistakes:

| Notation | Meaning |
|---|---|
| `$lan:network` | The network that hangs on this interface |
| `($lan)` | The current address of the interface, even if it changes |
| `self` | All addresses of the firewall |
| `egress` | The interfaces with the default route, that is, the way into the internet |

> **The same with nftables: building blocks.**
>
> | pf | nftables |
> |---|---|
> | `lan = "vio0"` | `define lan = "ens18"` |
> | `$lan` | `$lan` |
> | List `{ 22 3000 }` | `{ 22, 3000 }`, with a comma. It stays *one* rule, and negating with `!=` is allowed |
> | `table <blocked> persist` | `set blocked { type ipv4_addr; }`, inside the table |
> | `from <blocked>` | `ip saddr @blocked` |
> | `$lan:network` | no counterpart, you write out the network |
>
> The word *table* means something else: in nftables, a table is a container for chains. What pf calls a table is a **set** here.

## From the matrix to the rule set

Now we translate the matrix from chapter @planning-firewalls. Sign in to `fw` and become `root`.

### Step 1: Switch on forwarding permanently

**IP forwarding** turns the computer into a router. In chapter @traffic-analysis you switched it by hand. Now it is to survive a restart:

```console {on="fw, OpenBSD 8.0"}
# echo 'net.inet.ip.forwarding=1' >> /etc/sysctl.conf
# sysctl net.inet.ip.forwarding=1
```

### Step 2: Keep the old file

```console {on="fw, OpenBSD 8.0"}
# cp -p /etc/pf.conf /etc/pf.conf.good
```

This copy is your way back. It always contains the last ruleset that you *know* works.

### Step 3: Write the ruleset

Replace the content of `/etc/pf.conf` with the following three pieces. The first one contains names, tables and options:

```text {on="fw, OpenBSD 8.0, pf" file="/etc/pf.conf"}
# /etc/pf.conf on fw
# Plan: rule matrix from chapter @planning-firewalls, numbers in brackets

# --- Macros ---
lan   = "vio0"
guest = "vio1"
dmz   = "vio2"
web   = "10.10.30.10"
admin = "10.10.10.10"

# --- Tables ---
table <blocked> persist

# --- Options ---
set block-policy drop
set skip on lo
```

**`set skip on lo`** exempts the loopback interface. There the firewall talks only to itself. Next come the basic rule, the two blocks and the ways to the firewall itself:

```text {on="fw, OpenBSD 8.0, pf" file="/etc/pf.conf"}
# --- Basic rule: block and log everything ---
block log all

# --- Forged senders and blocklist ---
antispoof log quick for { $lan $guest $dmz }
block in log quick from <blocked>

# --- To the firewall ---
pass in on $lan inet proto tcp from $admin to ($lan) port 22              # (1)
pass in inet proto icmp to self icmp-type echoreq                         # (2)
```

- **`block log all`** is default deny. The `log` records what was blocked. You work with that in chapter @running-pf.
- **`antispoof`** blocks packets with a forged sender. **Spoofing** is, for example, when a packet with a LAN address arrives at the interface to the guest network. This packet cannot be genuine.

Last come the ways between the networks:

```text {on="fw, OpenBSD 8.0, pf" file="/etc/pf.conf"}
# --- LAN to DMZ ---
pass in on $lan inet proto tcp from $admin to $web port 22                # (3)
pass in on $lan inet proto tcp from $lan:network to $web port 3000        # (4)

# --- Guest network to DMZ ---
pass in on $guest inet proto tcp from $guest:network to $web port 3000    # (5)

# --- What was let in may go out ---
pass out inet
```

Seventeen lines without the comments, and each of them can be traced back to the plan. Three more explanations:

- **`$admin`** in rules 1 and 3 is one computer. `$lan:network` in rule 4 is the whole LAN. Only the computer for managing gets to SSH.
- **IPv6** is blocked completely because all `pass` rules contain `inet`. This is the explicit decision from the plan.
- **`pass out inet`** also permits all outgoing connections of the firewall itself. In the lab, that is fine. In a real network, you should limit this as well.

> **The same with nftables: the whole ruleset.** The file begins with the names and the table:
>
> ```text {on="Debian 13, nftables" file="/etc/nftables.conf"}
> #!/usr/sbin/nft -f
> flush ruleset
>
> define lan   = "ens18"
> define guest = "ens19"
> define dmz   = "ens20"
> define web   = 10.10.30.10
> define admin = 10.10.10.10
>
> table inet fw {
>   set blocked { type ipv4_addr; flags interval; }
> ```
>
> The brace of the table stays open until the end of the file. The first chain looks at everything that arrives:
>
> ```text {on="Debian 13, nftables" file="/etc/nftables.conf"}
>   # --- Forged senders and blocklist ---
>   chain arrival {
>     type filter hook prerouting priority raw; policy accept;
>     iif "lo" accept
>     fib saddr . iif oif missing drop
>     ip saddr @blocked drop
>   }
> ```
>
> `fib saddr . iif oif missing` is the counterpart to `antispoof`: if the way back to the sender does not lead through the same interface, the packet is forged. The second chain is for traffic *to* the firewall:
>
> ```text {on="Debian 13, nftables" file="/etc/nftables.conf"}
>   # --- To the firewall ---
>   chain input {
>     type filter hook input priority filter; policy drop;
>     ct state established,related accept
>     iif "lo" accept
> # (1)
>     iifname $lan ip saddr $admin ip daddr 10.10.10.1 tcp dport 22 accept
> # (2)
>     icmp type echo-request accept
>     limit rate 5/minute log prefix "blocked: "
>   }
> ```
>
> The third one is for traffic *through* it:
>
> ```text {on="Debian 13, nftables" file="/etc/nftables.conf"}
>   # --- Between the networks ---
>   chain forward {
>     type filter hook forward priority filter; policy drop;
>     ct state established,related accept
> # (3)
>     iifname $lan  ip saddr $admin ip daddr $web tcp dport 22 accept
> # (4)
>     iifname $lan  ip saddr 10.10.10.0/24 ip daddr $web tcp dport 3000 accept
> # (5)
>     iifname $guest ip saddr 10.10.20.0/24 ip daddr $web tcp dport 3000 accept
>     limit rate 5/minute log prefix "blocked: "
>   }
> }
> ```
>
> pf has *one* list for everything. Here, traffic *to* the firewall and traffic *through* it are two chains, and a packet passes only one of the two. You switch on forwarding with `net.ipv4.ip_forward=1` in `/etc/sysctl.d/fw.conf`.

Compare rule 1 with this more convenient version:

```text {on="fw, OpenBSD 8.0, pf"}
pass in proto tcp to port 22
```

It also makes SSH possible, but from every network, to every destination, over IPv4 and IPv6. The less a rule says, the more it permits.

### Step 4: Check without loading

```console {on="fw, OpenBSD 8.0, pf"}
# pfctl -nf /etc/pf.conf
```

No output means: the file is *written* without errors. Whether it *does* the right thing, `pfctl` does not know. With `-v`, the command also shows what pf made of macros and lists:

```console {on="fw, OpenBSD 8.0, pf"}
# pfctl -vnf /etc/pf.conf
```

### Step 5: Load with a lifeline

```console {on="fw, OpenBSD 8.0, pf"}
# (sleep 120; pfctl -f /etc/pf.conf.good) &
# pfctl -f /etc/pf.conf
```

The first line waits two minutes and then loads the old ruleset back. If you have locked yourself out, you only have to wait. Now open a **second** window and sign in again. If that works, cancel the lifeline:

```console {on="fw, OpenBSD 8.0, pf"}
# kill %1
```

Only when the proofs from section @the-proof are right as well does the new file become the good one:

```console {on="fw, OpenBSD 8.0, pf"}
# cp -p /etc/pf.conf /etc/pf.conf.good
```

At a restart, OpenBSD loads `/etc/pf.conf` by itself.

> **The same with nftables: check and load.**
>
> ```console {on="Debian 13, nftables"}
> # nft -c -f /etc/nftables.conf
> # cp -p /etc/nftables.conf /etc/nftables.good
> # (sleep 120; nft -f /etc/nftables.good) &
> # nft -f /etc/nftables.conf
> ```
>
> Copy the working state *before* you change the file. The lifeline `nft flush ruleset`, which chapter @hardening-servers shows for single servers, is wrong here: on a firewall it opens all ways between the networks.

### Step 6: See what applies

| Command | Shows |
|---|---|
| `pfctl -sr` | The loaded rules |
| `pfctl -vsr` | The same with counters of how often each rule matched |
| `pfctl -ss` | The **state table**, that is, existing connections |
| `pfctl -si` | General numbers and whether pf is switched on |
| `pfctl -t blocked -T show` | The content of a table |

The counters are more useful than they look. A rule whose counter is at zero after three months is probably not needed by anybody.

## The proof

Get out the proof table from chapter @planning-firewalls and work through it. From `admin`:

```console {on="admin, Debian 13, nmap"}
# nmap -n -Pn -sS --reason -p 22,3000 10.10.30.10
# nmap -n -Pn -sS --reason -p 22 10.10.10.1
# nmap -n -Pn -sS --reason -p 22 10.10.20.10
```

From `guest` and `web` accordingly. This is what the complete result looks like:

| From | To | 22 | 3000 | Does it match the plan? |
|---|---|---|---|---|
| `admin` | `fw` | open | filtered | yes, rule 1 |
| `admin` | `guest` | filtered | filtered | yes |
| `admin` | `web` | open | open | yes, rules 3 and 4 |
| `guest` | `fw` | filtered | filtered | yes |
| `guest` | `admin` | filtered | filtered | yes |
| `guest` | `web` | filtered | open | yes, rule 5 |
| `web` | `fw` | filtered | filtered | yes |
| `web` | `admin` | filtered | filtered | yes |
| `web` | `guest` | filtered | filtered | yes |

The plan has two rows more, for another computer in the LAN. You do not need a new machine for them. `admin` plays it, with a second address:

```console {on="admin, Debian 13, nmap"}
# ip addr add 10.10.10.77/24 dev ens18
# nmap -n -Pn -sS -S 10.10.10.77 -e ens18 -p 22,3000 10.10.30.10
# nmap -n -Pn -sS -S 10.10.10.77 -e ens18 -p 22 10.10.10.1
# ip addr del 10.10.10.77/24 dev ens18
```

`-S` sets the sender address. Port 22 is `filtered` both times, port 3000 on `web` is open. So rules 1 and 3 depend on the address of `admin`. An address can be taken over by another computer in the same network. That is why a real office puts the management zone into a network of its own, and why SSH still asks for a key.

For comparison: in chapter @traffic-analysis, SSH was still open from every network on every machine, including the firewall. You now have this difference in writing.

Do not forget the counter-check. If it said `filtered` everywhere, you might simply have forgotten the forwarding. The open cells prove that the way works in principle.

We also checked the ruleset for nftables like this, on Debian 13 between four simulated networks. Cell by cell, it gave the same table.

## From the lab to the real line

The lab lacks the internet. A router for a small office also needs a connection to the line, address translation, maybe a port forwarding, and two services. The excerpts for pf are based on the example in the PF User’s Guide.

![Router with an internet connection, LAN and DMZ, and the services dhcpd and unbound](../images/router.svg)

*Figure: OpenBSD as a router for a small office.*

### Attaching OpenBSD to the line

`fw` needs one more network card for the outside, here `vio3`. What it is connected to makes the difference:

| | Behind the provider's router | At a modem |
|---|---|---|
| In front of `fw` | the box of the provider, as before | only a modem |
| Outer address of `fw` | private, from the box | the public one |
| Addresses are translated | twice, by `fw` and by the box (**double NAT**) | once |
| A port from outside | must be forwarded twice | must be forwarded once |
| Fits if | the telephones hang on the box, or you want to start today | you have the access data of the provider and nothing else needs the box |

**Behind the router.** One line in `/etc/hostname.vio3` is enough. `fw` then gets its address and the way out by DHCP [10]:

```text {on="fw, OpenBSD 8.0" file="/etc/hostname.vio3"}
inet autoconf
```

In the box, you do three things: always give `fw` the same address, forward only the ports you need to it, for the VPN from chapter @vpn that is UDP 51820, and switch off the Wi-Fi of the box. Whoever is in that Wi-Fi stands in front of your firewall.

**At a modem.** German DSL lines, and some fiber lines, sign in with PPPoE (Point-to-Point Protocol over Ethernet). The card itself gets only the line `up` in `/etc/hostname.vio3`. The access data go into a second file [11]:

```text {on="fw, OpenBSD 8.0" file="/etc/hostname.pppoe0"}
inet 0.0.0.0 255.255.255.255 NONE \
        pppoedev vio3 authproto pap \
        authname 'NAME_FROM_PROVIDER' authkey 'PASSWORD_FROM_PROVIDER' up
dest 0.0.0.1
!/sbin/route add default -ifp pppoe0 0.0.0.1
```

The zeros are placeholders, the provider fills them in. The file holds a password, so `chmod 640`. There must be no `/etc/mygate`, because it would set a second way out. If the provider asks for a VLAN number on the line, a VLAN interface comes in between (section [Rules for a guest Wi-Fi](#rules-for-a-guest-wi-fi)), and `pppoedev` names that one.

PPPoE takes 8 bytes of every packet. If some pages hang after that, limit the packet size:

```text {on="fw, OpenBSD 8.0, pf"}
match on pppoe0 scrub (max-mss 1440)
```

In both cases, `egress` now stands for the interface with the way out, and the rules below apply unchanged.

**The address changes.** Many lines get a new public address from time to time. The rules follow if the interface stands in parentheses. A laptop on the road needs a name: with a service for **dynamic DNS**, the box or a small program on `fw` reports every new address, and the name points to it. Many hosting companies offer this for your own domain. This name goes into the settings of the VPN as `Endpoint`.

**No public address at all.** Compare the outer address of the box with the one that a website shows you for your line. If they differ, the provider shares one address among many customers (DS-Lite, section @into-the-office-from-outside). Then no port forwarding helps. Ask the provider for a public IPv4 address, or let the VPN run over IPv6.

### Translating addresses

```text {on="fw, OpenBSD 8.0, pf"}
match out on egress inet from !(egress:network) to any nat-to (egress:0)
```

`match` lets nothing through and blocks nothing. It *notes* something for packets that a `pass` rule permits later, here the translation. The parentheses around `egress:0` make sure that pf itself notices when the provider assigns a new address.

### Publishing a service

```text {on="fw, OpenBSD 8.0, pf"}
pass in on egress inet proto tcp to (egress) port { 80 443 } rdr-to $web
```

Requests to your own public address are passed on to `web`. Be aware of what you are doing: from now on, the whole internet can talk to this program. That is why it stands in the DMZ.

A typical confusion: from your *own* network, the public address does not work. The rule applies only at the outer interface, and internal packets never come by there. The simplest solution is an internal DNS entry that points directly to the address in the DMZ.

> **The same with nftables: translating and publishing.** Two chains go into the same table, and one line into `forward` before the one with `limit`:
>
> ```text {on="Debian 13, nftables"}
>   chain outgoing {
>     type nat hook postrouting priority srcnat; policy accept;
>     oifname $outside masquerade
>   }
>   chain incoming {
>     type nat hook prerouting priority dstnat; policy accept;
>     iifname $outside tcp dport { 80, 443 } dnat ip to $web
>   }
> ```
>
> ```text {on="Debian 13, nftables"}
>     iifname $outside ct status dnat accept
> ```
>
> `$outside` is the interface to the internet. `masquerade` takes its current address. Translating does not mean permitting: without the line in `forward`, the redirected packet is discarded.

### Blocking impossible addresses

Private addresses have no business on the internet. If they come from outside, they are forged or misconfigured:

```text {on="fw, OpenBSD 8.0, pf"}
table <private> const { 10/8, 172.16/12, 192.168/16, 127/8, 169.254/16 }
block in quick on egress from <private>
block return out quick on egress to <private>
```

Careful: if your firewall sits behind another router, such as the box of the internet provider, its outer address is private itself. Then you have to adapt the table.

`block in quick from urpf-failed` offers a more general check. pf looks in the routing table to see whether a packet *should* be able to arrive at this interface at all. The method is called **uRPF** (unicast reverse path forwarding) and requires that the way there and the way back are the same.

> **The same with nftables: impossible addresses.**
>
> ```text {on="Debian 13, nftables"}
>   set private {
>     type ipv4_addr; flags interval;
>     elements = { 10.0.0.0/8, 172.16.0.0/12, 192.168.0.0/16, 127.0.0.0/8, 169.254.0.0/16 }
>   }
> ```
>
> In `arrival`, `iifname $outside ip saddr @private drop` is then enough. The line with `fib` from the ruleset above already checks what `urpf-failed` checks.

### Assigning addresses and resolving names

Both services belong to OpenBSD. `dhcpd` hands out addresses, `unbound` answers DNS requests:

```console {on="fw, OpenBSD 8.0"}
# rcctl enable dhcpd unbound
# rcctl set dhcpd flags vio0
```

An entry in `/etc/dhcpd.conf`:

```text {on="fw, OpenBSD 8.0" file="/etc/dhcpd.conf"}
subnet 10.10.10.0 netmask 255.255.255.0 {
        option routers 10.10.10.1;
        option domain-name-servers 10.10.10.1;
        range 10.10.10.100 10.10.10.200;
}
```

By default, `unbound` listens only on the firewall itself and turns everybody else away. So in `/var/unbound/etc/unbound.conf`, in the section `server:`, you add the address in the LAN and the network that may ask:

```text {on="fw, OpenBSD 8.0, unbound"}
        interface: 10.10.10.1
        access-control: 10.10.10.0/24 allow
```

So that DNS runs only through your own server (principle 3 from chapter @planning-firewalls), you permit port 53 from the LAN only to the firewall and not into the internet.

### The name server validates and filters

**Validating.** A forged DNS answer sends the browser to the wrong server before TLS can notice anything. DNSSEC attaches a signature to every answer (section @certificates-in-the-name-system-dnssec-and-dane). Somebody has to check it, and on OpenBSD `unbound` does that by default. The line with `auto-trust-anchor-file` is responsible for it. Leave it in when you change the file. For the proof, the practice domain `dnssec.works` contains a name with a signature that is broken on purpose:

| Command on `fw` | Expected | Meaning |
|---|---|---|
| `dig @127.0.0.1 dnssec.works` | `NOERROR`, and `flags` contains `ad` | Signature checked and valid |
| `dig @127.0.0.1 fail01.dnssec.works` | `SERVFAIL` | Signature wrong, no answer |
| `dig @127.0.0.1 fail01.dnssec.works +cd` | `NOERROR` with an address | Counter-check without validation |

The third row is part of it: `unbound` also reports `SERVFAIL` if the line is disturbed. It writes the reason for a refusal to `/var/log/daemon`:

```console {on="fw, OpenBSD 8.0, unbound"}
# grep 'validation failure' /var/log/daemon
Dec 28 14:19:54 fw unbound: [20228:0] info: validation failure <broken.lab.example. A IN>: signature crypto failed from 10.0.2.2
```

A message like this is rarely an attack and usually a mistake of the operator. In May 2026, the whole ending `.de` was disturbed in this way (chapter @responding). In that case, do not switch off the validation for everything. With `domain-insecure: "name.example"` you exempt a single domain, with a date and a reminder in the calendar.

**Filtering.** The same server can declare names of advertising networks and known scam sites unknown:

```text {on="fw, OpenBSD 8.0, unbound"}
        local-zone: "ads.example." always_nxdomain
```

This also applies to everything below the name. After every change, check the file before you reload:

```console {on="fw, OpenBSD 8.0, unbound"}
# unbound-checkconf
# rcctl reload unbound
```

For single names, that is enough. A list with tens of thousands of entries has to be fetched regularly, put into the right format and checked for wrong hits. It is then simpler to ask a provider that already filters, as in chapter @wifi. Enter it in `unbound` as a `forward-zone`, preferably with encryption over port 853. There is a pattern for this, commented out, in the file that comes with it [4].

> **Careful:** Filtering and validation can get in each other's way. If the *provider* blocks a name whose domain is signed, its invented answer does not match the signature, and your `unbound` reports `SERVFAIL` instead of "does not exist". The name stays blocked, only the error message is misleading. If you filter with `local-zone` yourself, this does not happen.

**Who gets past it.** With the rules in the next section, port 853 is closed. A phone in which a provider is firmly entered under "Private DNS" then has no internet at all in this network. That is better than having it silently bypass your filter, but somebody has to know it. DoH runs over port 443 like any website and gets through.

### The way from the office into the internet

In the lab, the LAN has no destination outside. In the office, there is almost always a line at this place that lets everything out. The attachment from chapter @risks took this way too. Principle 3 from chapter @planning-firewalls demands more, and it takes surprisingly few rules:

```text {on="fw, OpenBSD 8.0, pf"}
mail = "198.51.100.1"        # mail server of your provider
table <internal> const { 10/8, 172.16/12, 192.168/16 }

# --- LAN to the internet ---
pass in on $lan inet proto { tcp udp } from $lan:network to ($lan) port 53       # (21)
pass in on $lan inet proto udp from $lan:network to ($lan) port 123              # (22)
pass in on $lan inet proto tcp from $lan:network to ! <internal> port { 80 443 } # (23)
pass in on $lan inet proto udp from $lan:network to ! <internal> port 443        # (24)
pass in on $lan inet proto tcp from $lan:network to $mail port { 465 993 }       # (25)
```

The firewall itself supplies names and the time (21, 22). For the time, `ntpd` needs a line `listen on 10.10.10.1` in `/etc/ntpd.conf`. The web is open (23, 24), mail goes only to your own provider (25). The exclamation mark means "everything except". Without `! <internal>` you would, in passing, have opened the guest network and every web service in the DMZ to the LAN, because they too are "anywhere, port 80".

Everything else falls to `block log all`. That catches the printer that calls its manufacturer, and the malware that sends out advertising on port 25.

**And if something breaks?** It will. Somewhere there is a time tracking program that needs port 8443. Find it *before* you block. For this, put a line in front of the others for two weeks:

```text {on="fw, OpenBSD 8.0, pf"}
pass in log on $lan inet from $lan:network to ! <internal>                     # (20)
```

It permits everything and logs it. Because the last matching rule wins in pf, it takes effect only where none of the rules 21 to 25 matches. So the log contains exactly what you would block later:

```console {on="fw, OpenBSD 8.0, pf"}
# tcpdump -n -e -ttt -r /var/log/pflog
Dec 24 09:35:12.609919 rule 10/(match) pass in on vio0: 10.10.10.10.40076 > 198.51.100.1.25: S ...
Dec 24 09:35:12.844835 rule 10/(match) pass in on vio0: 10.10.10.10.16483 > 198.51.100.1.8443: S ...
```

For every line there are three possible answers: a new rule with exactly this destination, a program that nobody needs anymore, or a computer you should have a look at. After that, you delete line 20, enter the other numbers in the matrix and check:

| From | To | Port | Expected |
|---|---|---|---|
| `admin` | a server on the internet | 443 | open |
| `admin` | the provider's mail server | 993 | open |
| `admin` | the same mail server | 25 | filtered |
| `admin` | a foreign DNS server | 53 | filtered |
| `admin` | `web` | 80 | filtered |

Connections that already existed during loading go on. In our test, one on port 8443 stayed open although the rule for it was gone. End them with `pfctl -F states` when nobody is transferring a large file.

> **The same with nftables: the way out.** These lines belong in `forward`, the two for names and time in `input`:
>
> ```text {on="Debian 13, nftables"}
>     # input
>     # (21)
>     iifname $lan ip daddr 10.10.10.1 meta l4proto { tcp, udp } th dport 53 accept
>     # (22)
>     iifname $lan ip daddr 10.10.10.1 udp dport 123 accept
> ```
>
> ```text {on="Debian 13, nftables"}
>     # forward
> # (23)
>     iifname $lan oifname $outside tcp dport { 80, 443 } accept
> # (24)
>     iifname $lan oifname $outside udp dport 443 accept
> # (25)
>     iifname $lan oifname $outside ip daddr 198.51.100.1 tcp dport { 465, 993 } accept
> # (20)
>     iifname $lan oifname $outside log prefix "outgoing: " accept
> ```
>
> With nftables, rule 20 is at the *end*, because the first match decides. After the two weeks, you delete it. `conntrack -F` ends old connections.

**Servers get even less.** `web` needs names and its updates, nothing else. Whoever breaks in there can then neither download tools nor deliver data:

```text {on="fw, OpenBSD 8.0, pf"}
table <updates> persist

pass in on $dmz inet proto { tcp udp } from $web to ($dmz) port 53             # (26)
pass in on $dmz inet proto tcp from $web to <updates> port { 80 443 }          # (27)
```

You fill the table after loading, and `cron` repeats it every hour because addresses change:

```console {on="fw, OpenBSD 8.0, pf"}
# pfctl -t updates -T replace deb.debian.org security.debian.org
```

pf stores addresses, not names. `pfctl` asks for the name once and writes down the answer. Large update servers stand behind many addresses and answer with different ones every few minutes. So one day `apt update` on `web` hangs at "Connecting", although nobody changed a rule. Then compare the table with the answer that `web` gets:

```console {on="fw/web"}
fw# pfctl -t updates -T show
web$ dig +short deb.debian.org
```

If an address from the second list is missing in the first, this is the cause. Run the line with `-T replace` again. If it happens often, let `cron` collect the addresses of a day: every ten minutes first `-T expire 86400`, then `-T add` with the same names. A web proxy that knows names instead of addresses solves it for good (chapter @web-proxy).

> **Careful:** Port 443 stays open, and that is where modern malware likes to hide best. Browsers can also resolve names encrypted over port 443 (DNS over HTTPS, DoH) and so bypass your DNS server. These rules make things harder for an attacker and make them more visible. They will not stop everybody.

### Rules for a guest Wi-Fi

A guest network usually shares its cable with the office network. This is done with a **VLAN** (virtual LAN): a separate network in which every packet carries a number. The access point broadcasts several network names and gives the packets of each one a different number. On the firewall, every number becomes an interface of its own.

For guests with the number 20 on the card `vio1`, `/etc/hostname.vio1` keeps only the line `up`. The address moves to `/etc/hostname.vlan20`:

```text {on="fw, OpenBSD 8.0" file="/etc/hostname.vlan20"}
parent vio1 vnetid 20
inet 10.10.20.1 255.255.255.0
```

In `pf.conf`, the macro becomes `guest = "vlan20"`, and guests get names, an address and the web, nothing else. The table `<internal>` is the one from the way out of the office:

```text {on="fw, OpenBSD 8.0, pf"}
pass in quick on $guest inet proto { tcp udp } from $guest:network to ($guest) port 53 # (28)
pass in quick on $guest inet proto udp from any port 68 to any port 67                 # (29)
block in log quick on $guest inet from any to <internal>
pass in on $guest inet proto tcp from $guest:network to any port { 80 443 }            # (30)
pass in on $guest inet proto udp from $guest:network to any port 443                   # (31)
```

The two `quick` at the top are easy to forget. The block below them is meant for the office networks. But it also hits the firewall itself, because `10.10.20.1` is in the table `<internal>` too. If rule 28 has no `quick`, guests have a connection and no names, and every page hangs.

Rule 5 has no `quick` either. With these lines, guests no longer reach `web`. If they should, write `quick` there and put the rule above the block.

`dhcpd` and `unbound` have to know about the new network: a `subnet` of its own, `rcctl set dhcpd flags vio0 vlan20`, a second `interface` and a second `access-control`. `dhcpd` takes the requests directly from the card, before pf sees them [12]. In our test it handed out addresses without rule 29 too, and nothing of it was in the log. The rule is there for programs that receive requests in the ordinary way, and so that the ruleset names everything guests may do.

> **The same with nftables: guests.**
>
> ```text {on="Debian 13, nftables"}
>     # input
>     # (28)
>     iifname $guest ip daddr 10.10.20.1 meta l4proto { tcp, udp } th dport 53 accept
>     # (29)
>     iifname $guest udp sport 68 udp dport 67 accept
> ```
>
> ```text {on="Debian 13, nftables"}
>     # forward
> # (30)
>     iifname $guest oifname $outside tcp dport { 80, 443 } accept
> # (31)
>     iifname $guest oifname $outside udp dport 443 accept
> ```
>
> The trap with `quick` does not exist here. Traffic to the firewall and through it are two chains.

**The access point.** OpenBSD can broadcast a Wi-Fi itself, but only with a few, rather old cards [13]. A separate access point that only translates radio into cable is more practical. Addresses, rules and logs stay on the firewall. When you buy one, look for WPA3, several networks with VLAN and, above all, how long the vendor promises updates.

### What is different with IPv6

If you want to use IPv6, you must not block ICMP across the board. Computers there find each other with the help of certain ICMPv6 messages. Without them, nothing works at all. The filter rules themselves are the same as for IPv4, only with `inet6`. Usually nothing is translated, every device has a public address of its own, and `block all` matters all the more.

For the lab, you add these lines to the ruleset from section @from-the-matrix-to-the-rule-set. Here the networks are called `fd10:10:10::/64` (LAN), `fd10:10:20::/64` (guests) and `fd10:10:30::/64` (web server):

```text {on="fw, OpenBSD 8.0, pf"}
web6 = "fd10:10:30::10"
admin6 = "fd10:10:10::10"

# Find neighbors: nothing works without this line
pass inet6 proto icmp6 icmp6-type { neighbrsol neighbradv }
pass in inet6 proto icmp6 to self icmp6-type echoreq

pass in on $lan  inet6 proto tcp from $admin6 to ($lan) port 22               # (1)
pass in on $lan  inet6 proto tcp from $admin6 to $web6 port 22                # (3)
pass in on $lan  inet6 proto tcp from $lan:network to $web6 port 3000         # (4)
pass in on $guest inet6 proto tcp from $guest:network to $web6 port 3000      # (5)
pass out inet6
```

You switch on forwarding separately for IPv6: `sysctl net.inet6.ip6.forwarding=1`, permanently in `/etc/sysctl.conf`. After that, you go through the proof table once more with `nmap -6`. The example assumes fixed addresses. If the computers are to form their addresses themselves, you also need router advertisements, see rad(8).

> **The same with nftables: IPv6.** The table is called `inet` and already applies to both versions. These lines are needed, the first one in `arrival` *before* `fib`:
>
> ```text {on="Debian 13, nftables"}
>     # arrival
>     icmpv6 type { nd-neighbor-solicit, nd-neighbor-advert } accept
> ```
>
> ```text {on="Debian 13, nftables"}
>     # input
>     icmpv6 type { nd-neighbor-solicit, nd-neighbor-advert, echo-request } accept
>     # (1)
>     iifname $lan ip6 saddr fd10:10:10::10 ip6 daddr fd10:10:10::1 tcp dport 22 accept
> ```
>
> ```text {on="Debian 13, nftables"}
>     # forward
>     iifname $lan  ip6 saddr fd10:10:10::10 ip6 daddr fd10:10:30::10 tcp dport 22 accept
>     iifname $lan  ip6 saddr fd10:10:10::/64 ip6 daddr fd10:10:30::10 tcp dport 3000 accept
>     iifname $guest ip6 saddr fd10:10:20::/64 ip6 daddr fd10:10:30::10 tcp dport 3000 accept
> ```
>
> Forwarding is switched on with `net.ipv6.conf.all.forwarding=1`.

## Common mistakes

| What you see | Cause | Remedy |
|---|---|---|
| A rule has no effect | A later rule matches as well and overrules it | Check the order, look at `pfctl -vsr` |
| Blocked, but the connection goes on | The state still exists | Test with a new connection or end it with `pfctl -k ADDRESS` |
| Nothing works between the networks | Forwarding switched off | `sysctl net.inet.ip.forwarding` |
| In works, out does not | `pass out` is missing | Add the rule |
| `syntax error` in line 12 | Typing error, often in the line before | `pfctl -nf`, comment out lines |
| After the restart, the old ruleset applies | Loaded from a different file | Always change `/etc/pf.conf` |
| The blocked computer gets through all the same | It uses IPv6 | Check `inet` and `inet6` |

## Exercise: From the matrix to the passed test

**Part A: Putting it into practice (45 minutes).** Take snapshots. Carry out the six steps from section @from-the-matrix-to-the-rule-set and then work through the proof table.

**Part B: Extending (20 minutes).** Put the additional requirement from exercise @exercise-your-rule-matrix, Part A, into practice: SSH from `admin` to `guest`. Keep to the order: matrix, proof table, rule, loading with a lifeline, test.

**Part C: Practicing a lockout (15 minutes).** Remove rule 1 on purpose and load with a lifeline. Watch: does your open session still work? Does a new sign-in succeed? What happens after two minutes?

**Part D: Order (15 minutes).** Put `block in on $guest from $guest:network` at the very end of the file. Predict in writing *beforehand* what will change. Then check with nmap. Repeat this with the line in second place, once without and once with `quick`.

**Part E: The same matrix with Linux (60 minutes, optional).** Shut down `fw` and build a machine `fw2` from the template, with three cards on `vmbr10`, `vmbr20` and `vmbr30` and with the same addresses. Load the ruleset from the box and work through the proof table once more. Then delete the line with `ct state` in `forward`. What still works? Put it back in and also load a second table with an empty chain on the hook `forward` and `policy drop`. Find the fault only with `nft list ruleset`.

<details>
<summary>Hints</summary>

**Part B:**

```text {on="fw, OpenBSD 8.0, pf"}
pass in on $lan inet proto tcp from $admin to 10.10.20.10 port 22        # (6)
```

**Part C:** The existing session goes on because its state is still in the table. The new sign-in hangs. After two minutes, the lifeline loads the old ruleset, and the sign-in succeeds again. Without this precaution, you would have been locked out as soon as you closed the window.

**Part D:** At the end of the file, the line blocks the guest network completely, because it is now the last matching rule. In second place without `quick` it has no effect: later `pass` rules overrule it. With `quick` in second place it blocks everything again, because nothing is read after it.

**Part E:** The proof table is the same. Without `ct state` the first packet arrives, but the answer does not come back, so every connection hangs. The second table blocks everything the first one permits: a packet must get past *every* chain of the same hook. The other way around, a second table with `accept` could not open anything.

</details>

### How to check your solution

- Every `pass` rule carries the number from the matrix.
- All cells of the proof table are right, the open ones too.
- After a restart of `fw`, the ruleset still applies, and forwarding is active.
- For each of the three versions in Part D, you can explain which rule decided.

## Summary

- pf is controlled through `/etc/pf.conf` and `pfctl`.
- The last matching rule decides, `quick` is an exception to this.
- Write from the general to the specific: `block all`, then exceptions.
- States are created by themselves. Existing connections survive a new ruleset.
- Decide on the way in and permit the way out in general.
- Check with `pfctl -nf`, load with a lifeline, test with a new connection.
- The proof against the plan is part of the setup.

### Review questions

1. A file contains only `pass in on vio0`. What happens to a packet at `vio1`?
2. You take away a computer's permission, reload, and it goes on working undisturbed. Why?
3. Why is `pfctl -nf` without an error message no proof yet?
4. Why does rule 5 say `from $guest:network` although `on $guest` is already there?

<details>
<summary>Answers</summary>

1. It is let through. No rule matches, and then the built-in default "permit" applies in pf. That is why every ruleset begins with `block all`.
2. Its connection has a state from the time before. The entry stays until the connection ends or you delete it.
3. The command checks only the spelling. Whether the rules correspond to your intention is shown only by the comparison with the proof table.
4. The part limits the rule to senders that belong in this network. Packets with a foreign sender address do not match. Together with `antispoof`, this is secured twice.

</details>

### New terms

ruleset, macro, table, state table, antispoofing, spoofing, uRPF, IP forwarding, chain, hook, double NAT, dynamic DNS, VLAN. Short explanations are in the glossary (chapter @glossary).

### What comes next

The ruleset is running. Now everyday life begins: change requests, faults, curious visitors. Chapter @running-pf shows how you watch and maintain pf in operation.

## Sources {-}

1. OpenBSD PF User’s Guide, <https://www.openbsd.org/faq/pf/>, especially "Packet Filtering", "Tables", "Network Address Translation", "Traffic Redirection" and "Building a Router"
2. OpenBSD manual page pf.conf(5), <https://man.openbsd.org/pf.conf.5>
3. OpenBSD manual page pfctl(8), <https://man.openbsd.org/pfctl.8>
4. OpenBSD manual page unbound.conf(5), <https://man.openbsd.org/unbound.conf.5>
5. OpenBSD FAQ: Introduction, <https://www.openbsd.org/faq/faq1.html>
6. OpenBSD: Security, <https://www.openbsd.org/security.html>
7. OpenBSD FAQ: System Management, <https://www.openbsd.org/faq/faq10.html>, and Package Management, <https://www.openbsd.org/faq/faq15.html>
8. nftables: documentation of the statements, section "Verdict statement", <https://git.netfilter.org/nftables/tree/doc/statements.txt>
9. Alpine Linux: Nftables, <https://wiki.alpinelinux.org/wiki/Nftables>
10. OpenBSD manual page hostname.if(5), <https://man.openbsd.org/hostname.if.5>
11. OpenBSD manual page pppoe(4), <https://man.openbsd.org/pppoe.4>
12. OpenBSD manual page dhcpd(8), description of the option `-u`, <https://man.openbsd.org/dhcpd.8>
13. OpenBSD FAQ, part 6: Networking, <https://www.openbsd.org/faq/faq6.html>

Further reading: Peter N. M. Hansteen, *The Book of PF*, 4th edition, No Starch Press 2026.
