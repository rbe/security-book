# Securing Large Networks: The Example of a University

**Learning goal:** After this chapter you can divide a network with many user groups, applications and kinds of data into zones, distribute the rules over several responsible people and prove the separation.

**Prerequisites:** Chapters @risks, @wifi, @host-firewalls and @planning-firewalls to @vpn.

> **Tested with:** The examples apply to pf on **OpenBSD** and follow the PF User’s Guide. The zone model, anchors, VLANs and the pair of firewalls were built and measured on OpenBSD 8.0 in virtual machines. The case study is based on the published report of the university concerned [1]. The boxes with nftables ran on Debian 13 with nftables 1.1.3 between simulated networks. The protective functions of the switches have not been tried out and follow the documentation from Cisco.

## Six days in February

On February 14, 2024, somebody signs in to the network of the Berliner Hochschule für Technik (BHT), a university of applied sciences in Berlin, with an ordinary student account. User name and password are right, the access runs through the university's VPN. But it is not a student. An extortion group has captured the credentials. The VPN does not ask for a second factor.

The university traced what happened next in a remarkably open report. Here it is in a much shortened form:

| Time | Event |
|---|---|
| Feb. 14, midday | The attackers look for shares in the network and try default passwords. Shortly afterwards, they are on a Windows server in a lab by remote control. |
| Feb. 14, afternoon | A second server in the same lab follows, then a computer in another lab. The antivirus program gives a warning, the attackers click it away. It reaches nobody. |
| Feb. 15 | With a second captured account, they test the access to files. The access rights hold. |
| Feb. 16 | On servers of the university's computing center, they find a local administrator account with a weak password. Three servers have the same one. From the memory of one of them, they presumably get the credentials of a central administrator. |
| Feb. 18 | Authorities give a warning, but a vague one. As a precaution, the computing center disconnects the backup from the network. |
| Feb. 20, morning | 252 virtual servers are shut down, the encryption begins. Now the alarms go off. About 45 minutes later, the computing center cuts the connection to the outside and stops the attack. |

Some things went well: the systems that could be reached from the internet were up to date, the backup was disconnected, restoring had been practiced. But the report also names what smoothed the way. Three points concern exactly this chapter:

- The **VPN** led into the internal network without a second factor.
- The **lab networks** were not sufficiently separated from each other and from the central servers.
- There were **old exceptions** in the firewall, some still from the time of the Covid pandemic, others made under pressure from teaching staff.

![Way of the attackers from the VPN through the labs to the servers, and the places where separation interrupts it](../images/attack-path.svg)

*Figure: The way of the attackers. At every marked place, a border would have interrupted it or made it visible.*

You find the same conditions almost everywhere where many people run technology that has grown over time with few staff. What is unusual is how openly the university reported on it afterwards.

## Why large networks are different

The planning office has twelve people and one boss who can decide. A university has ten thousand people and nobody like that.

| Property | Consequence for security |
|---|---|
| Thousands of accounts, a quarter of them new every year | Some account is *always* stolen. Count on it. |
| Private devices are in the majority | The state of the devices cannot be enforced |
| Institutes with technology and a will of their own | Rules need consent, not just technology |
| Research wants to work together openly | "Block everything" is not an answer |
| Measuring devices with a twenty-year-old operating system | Updates are impossible, separation is a must |
| Very different data | Exam results and the canteen menu do not need the same protection |
| Few staff | What does not happen automatically does not happen |

The same applies to hospitals, city administrations and larger companies.

A second question follows from the first row. In a small network you ask: *How do I prevent somebody from getting in?* In a large one you also ask: ***How far does somebody get who is already inside?***

## First the data, then the network

Do not start by drawing zones. Begin with the question from chapter @risks: what matters to us? There you divided the **protection requirement** into two levels. A large organization makes finer distinctions, so that not everything is "high" in the end. Three levels are enough. *Very high* is a subgroup of *high*, and that keeps the levels compatible with Grundschutz++:

| Level | Damage in case of loss or publication | Examples |
|---|---|---|
| normal | limited | Lecture slides, website, room plan |
| high | considerable | Exam results, personnel files, unpublished research |
| very high | threatens the existence or cannot be made good | Patient data in research, central login, backup |

The entries in the last row are often surprising. The *central login* contains hardly any content worth protecting, but it opens every other door. Management systems of the technology itself, that is, virtualization, backup and network management, always belong in the highest level. In the case of the BHT, the virtual servers were switched off through exactly this level.

After that, assign a protection requirement and a user group to every application:

| Application | Data | Protection requirement | Who uses it? | From where? |
|---|---|---|---|---|
| Learning platform | Courses, assignments | normal to high | Everybody | everywhere |
| Exam administration | Grades | high | Administration, teaching staff | administration network, VPN with a second factor |
| Personnel system | Personnel files | high | Personnel department | administration network only |
| Storage for measurements | Research data | depends on the project | Institute, partners | institute, selected partners |
| Virtualization | everything | very high | a few administrators | management zone only |

Filling in this table is tedious and takes conversations. You derive the zones and rules from it.

## The zones of a university

![Zones of a university network and the permitted ways between them](../images/campus-zones.svg)

*Figure: Zones of a university. No user network reaches databases or the management zone directly.*

| Zone | VLAN | Network | Contains |
|---|---|---|---|
| Administration | 110 | `10.20.110.0/24` | Computers of the examination office and the personnel department |
| Students | 120 | `10.20.120.0/24` | Computer rooms, eduroam for students |
| Physics lab | 130 | `10.20.130.0/24` | Measuring computers, outdated ones too |
| Computer science lab | 140 | `10.20.140.0/24` | Changing experimental setups |
| Servers | 150 | `10.20.150.0/24` | Web proxy and applications |
| Databases | 160 | `10.20.160.0/24` | Can be reached only from the applications |
| Building services | 170 | `10.20.170.0/24` | Cameras, doors, air conditioning |
| Guests | 180 | `10.20.180.0/24` | Visitors, eduroam users from elsewhere |
| Management | 190 | `10.20.190.0/24` | Virtualization, backup, switches, firewalls |
| Remote access for staff | 200 | `10.20.200.0/24` | VPN for teaching, research and administration |
| Remote access for students | 210 | `10.20.210.0/24` | VPN for students |

In reality, there are dozens of labs and larger networks. The pattern stays the same. The modules NET.1.1 (network architecture) and NET.3.2 (firewall) in the BSI's IT-Grundschutz Compendium collect requirements for it [2]. Three decisions carry the design:

**Every lab is a zone of its own.** Not "the labs". An infected measuring computer in physics must not reach computer science.

**Remote access is not a shortcut.** Whoever comes in over the VPN lands in a zone of its own with the rights of their *role*. That is why there are two zones for remote access, not one. The VPN reads from the central login which group the account belongs to, and then assigns an address from the matching network. If everybody were in the same network, the firewall could not tell a student account from that of a professor. From home, students reach exactly what they also reach from the computer room, and no lab computer.

**Management is an island.** Only a **jump host** leads into it: a single, strictly maintained computer where you sign in with a personal account and a second factor. From there, you go on. With SSH, this is not a detour for those who are entitled to it:

```console {on="Debian 13"}
$ ssh -J jump.university.example admin@10.20.190.20
```

### VLANs on OpenBSD

A **VLAN** (virtual LAN) is a separate network that shares a cable with others. Every packet carries the number of its VLAN. The standard IEEE 802.1Q defines this mark (tag). On the switch, a port for several VLANs is called a *trunk*, one for a single VLAN an *access port*. So one fast port is enough for the firewall and all zones. There is a file for each zone, here `/etc/hostname.vlan130`:

```text {on="fw, OpenBSD 8.0" file="/etc/hostname.vlan130"}
parent vio0 vnetid 130 description "Lab Physics"
inet 10.20.130.1 255.255.255.0
```

In the ruleset, `vlan130` is an interface like any other.

A VLAN separates only if the switches are set up correctly. Ports in offices and lecture halls belong firmly to *one* VLAN and must not accept numbers from connected devices. Unused ports are switched off or end up in the guest network.

## The rule set: limits from the center, decisions on site

Nobody can maintain a single ruleset for twenty institutes. Nobody can take responsibility for twenty independent rulesets. The solution is a division into two stages:

1. **On the way in, the central office decides** which zones may talk to each other at all.
2. **On the way out into its own network, the institute decides** who of them may actually reach which of its computers.

In this way, an institute can make the central frame narrower, but never wider.

![Main ruleset with central borders and one anchor per institute](../images/anchors.svg)

*Figure: Two stages. The anchors of the institutes cannot lift central borders.*

The technical means for this are anchors, which you know from chapter @running-pf [3]. **Delegated administration** means that every institute gets an anchor of its own and a file of its own. In the rules, computer science is called `informatics`. The main file begins with the names:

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

The next piece names groups of networks and sets the basic rule. Everything is blocked and logged:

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

Stage 1 contains the central borders:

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

In stage 2, the anchors of the institutes take over:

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

Students do not appear in rule 12, neither with `$students` nor with `$vpn_students`. For them, the labs are blocked, no matter what an institute writes into its file. In its own file, physics permits what it needs:

```text {on="fw, OpenBSD 8.0, pf" file="/etc/pf.institute.physics"}
# /etc/pf.institute.physics, in charge: Prof. Lind
instrument = "10.20.130.10"
pass out inet proto tcp from 10.20.140.0/24 to $instrument port 443   # (P1) evaluation, until 2027-03-31
```

Two details make the division safe:

- The block to the core has `quick` and stands *before* everything else. No anchor can overrule it.
- The anchors are read only for packets that go out *to the institute's own network* (`out on $physics`). Physics can write whatever it likes into its file, it only concerns traffic into its own lab.

Every anchor is checked and loaded on its own, without touching the others:

```console {on="fw, OpenBSD 8.0, pf"}
# pfctl -a institute/physics -nf /etc/pf.institute.physics
# pfctl -a institute/physics -f /etc/pf.institute.physics
```

> **The same with nftables: two stages.** Anchors become chains, and the block to the core stands *before* the jumps:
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
> The institute is responsible for `physics` and so can permit only traffic that goes into its own network. Its file begins with `flush chain inet fw physics`. Before loading, check that it names no other chain, because nftables would not prevent that. `pfctl -a` does so by itself.

The institute does not need direct access to the firewall for this. It is better if it hands in changes through version control. A second person reviews them, a script checks and loads them. That gives you approval, record and way back in one.

### The proof: how far does a stolen account get?

We rebuilt this model and scanned it from the students' network. First without rules, as in a flat network that has grown over time, then with zones:

| Destination | Flat network | With zones |
|---|---|---|
| Administration | SSH open | everything filtered |
| Physics lab | SSH open | everything filtered |
| Computer science lab | SSH open | everything filtered |
| Servers | SSH open | only 443 to the web proxy |
| Databases | SSH open | everything filtered |
| Management | SSH open | everything filtered |

Six reachable zones have become a single port. From the remote access of the students, the result is the same, even if an institute permits access from *all* networks in its anchor. With only one zone for all remote access, the measuring computer in physics would have been open in this case. We measured that too. The attack from section @six-days-in-february would not have become impossible in this way, but even at the first station it would have needed a *vulnerability in a web application* and not just a password.

## Wi-Fi with a personal login

A shared Wi-Fi password for ten thousand people is no password at all. In chapter @wifi, the solution was already in the right column of a table: one login per person.

The method is called **802.1X**, after the number of the IEEE standard. In the settings, it appears as *WPA2-Enterprise* or *WPA3-Enterprise*. Every person signs in with credentials of their own or with a certificate. The access point asks a central server, usually over the protocol **RADIUS** (Remote Authentication Dial-In User Service), whether the login is right. It can even put the device into different networks depending on the person. You may know this from universities as **eduroam**: with the credentials of your own institution, you get into the Wi-Fi of the participating universities all over the world.

The strongest login is the one with a client certificate, as you know it from section @client-certificates-the-visitor-shows-an-id-too. This method is called EAP-TLS (Extensible Authentication Protocol). Then there is no password anymore that a fake access point could collect. In return, every device needs a certificate of its own.

The same method also protects network sockets. Without a valid login, a device that somebody plugs in in the lecture hall ends up in the guest network.

### The sore point of 802.1X

With 802.1X, the *other side* identifies itself too, with a certificate as you know it from chapter @cryptography. If the device does not check this certificate, anybody can put up a Wi-Fi with the name "eduroam" and collect credentials. That is why universities urgently advise setting up eduroam with the setup program CAT and not by hand [4, 5]. The program enters which certificate is the right one.

### Rules for a guest Wi-Fi

An access point broadcasts several network names and gives the packets of every network a VLAN number. On the firewall, each of them becomes an interface, as shown in section @the-zones-of-a-university. In a smaller network with the number 20 for guests, `/etc/hostname.vlan20` looks like this:

```text {on="fw, OpenBSD 8.0" file="/etc/hostname.vlan20"}
parent vio1 vnetid 20
inet 10.10.20.1 255.255.255.0
```

In `pf.conf`, a few rules are enough for the guest network:

```text {on="fw, OpenBSD 8.0, pf"}
guest  = "vlan20"
table <internal> const { 10/8, 172.16/12, 192.168/16 }

pass in on $guest inet proto { tcp udp } to ($guest) port 53
pass in on $guest inet proto udp from any port 68 to any port 67
block in log quick on $guest inet from any to <internal>
pass in on $guest inet proto tcp to any port { 80 443 }
pass in on $guest inet proto udp to any port 443
```

Careful, there is a trap hidden here that you can recognize after chapter @setting-up-pf. The block with `quick` is meant to prevent guests from reaching internal addresses. But it also hits the firewall itself, because `10.10.20.1` is in the table `<internal>`. The DNS rule above it has no `quick`, so it is overruled. This is how it should read:

```text {on="fw, OpenBSD 8.0, pf"}
pass in quick on $guest inet proto { tcp udp } to ($guest) port 53
```

### OpenBSD as a client and access point

To connect an OpenBSD laptop to a Wi-Fi, a file like `/etc/hostname.iwx0` is enough:

```text {on="OpenBSD 8.0" file="/etc/hostname.iwx0"}
join "Office" wpakey "a-long-and-random-password"
join "eduroam-guest"
inet autoconf
```

If the driver supports protected management frames, OpenBSD 8.0 uses WPA2 and WPA3 by itself, otherwise only WPA2 [6].

With certain cards, OpenBSD can also put up a Wi-Fi itself. The FAQ says which drivers can do this [7]. They are few and rather old. Almost always, the other solution that the FAQ mentions is more practical: a firewall with ordinary network cards and a **separate access point** that only translates radio into cable. Address assignment, rules and logs stay on the firewall. When you buy one, look for WPA3, several networks with VLAN and, above all, how long the vendor promises updates.

## Protecting applications and data

### The web proxy as a reception desk

Instead of publishing every application separately, you put a **reverse proxy** in front of them. It accepts all requests and passes them on. There, you do in *one* place what would otherwise be needed twenty times: TLS and certificates, login with a second factor, logs, limits on requests. OpenBSD includes a suitable program with `relayd`. nginx, HAProxy and Caddy are common too. Chapter @web-proxy builds one with nginx, with all four tasks.

### Three layers

Web proxy, application and database stand in separate networks or at least protect themselves from each other with host firewalls. The database accepts only the connections of the application that it needs. Whoever takes over the web server is then still standing in front of a locked door. Rule 11 therefore runs from the weaker into the stronger zone. It is the third way out from section @who-may-start-the-connection, and that is why it is so narrow: one source, one destination, one port.

### Access by role instead of by location

"From the administration network" is a weak argument if a foreign laptop can be plugged in there as well. The basic idea of **zero trust** is: no trust follows from the place in the network [8]. Every access is checked on its own: who is it, with which device, to which application?

This is a direction, not a product you can buy. Begin with these steps:

1. A central login with a second factor in front of all important applications.
2. Network access by person: 802.1X in the wired and wireless network (section @wi-fi-with-a-personal-login), VPN groups by role.
3. Additional conditions for critical things: exam administration opens only on managed devices. The web proxy can check that with client certificates (section @client-certificates-the-visitor-shows-an-id-too). Section @which-service-may-call-which deals with the same question between programs.

This does not make zones superfluous. They catch what slips through the check.

### Where pf reaches its limits

pf decides by addresses, ports and connections. It does not recognize whether the learning platform or a file-sharing service is behind port 443, and it knows no user names, except with `authpf`. If you need that, you complement pf with the web proxy, with intrusion detection (chapter @monitoring) or with a product that recognizes applications. Keep in mind: such devices have to break open encrypted traffic, are a target themselves, and at a university they are a matter for data protection and the staff council, the elected representation of the employees.

## Research data: the special route

Astrophysics wants to fetch 40 terabytes from a telescope every night. Through a firewall that checks every packet, this is too slow. The usual reaction, an "allow everything" exception for this computer, is the worst one.

A structure with the name **Science DMZ** has proven itself. The American research network ESnet developed it [9]. The idea:

- The transfer computer stands *outside* the general firewall in a fast network of its own close to the internet connection.
- It does *only* this: transfer large data. No email, no browser, no user accounts for everybody.
- It is protected by simple filter lists in the router (access control list, ACL; only known partners, only certain ports), by hardening and by monitoring.
- From there, the data gets into the institute as from any foreign source, that is, through the firewall.

This too is a zone with rules of its own and belongs in the plan.

## Two firewalls

A firewall for ten thousand people must not fail, not even for updates. In chapter @running-pf you got to know CARP and pfsync. For every zone, there is a common address that serves as the gateway. For this, both devices need addresses of their own, for example `.2` and `.3`, and share `.1`. `/etc/hostname.carp130` on the first device:

```text {on="fw, OpenBSD 8.0" file="/etc/hostname.carp130"}
inet 10.20.130.1 255.255.255.0 10.20.130.255 vhid 130 carpdev vlan130 pass SECRET advskew 0
```

The second one has `advskew 100`. A cable of its own between the two transfers the states, `/etc/hostname.pfsync0`:

```text {on="fw, OpenBSD 8.0" file="/etc/hostname.pfsync0"}
syncdev vio3 up
```

The order matters. With `up syncdev vio3`, OpenBSD 8.0 reports "Device not configured", and pfsync stays off. `ifconfig pfsync0` shows whether it is running: it must say `UP` and `syncdev: vio3`.

For the pair, the ruleset from section @the-rule-set-limits-from-the-center-decisions-on-site needs two more lines, right after `antispoof`:

```text {on="fw, OpenBSD 8.0, pf"}
pass quick on vlan inet proto carp keep state (no-sync)
pass quick on vio3 inet proto pfsync keep state (no-sync)
```

Here, `vlan` stands for all VLAN interfaces together. Without the first line, the reserve does not hear the reports of the active firewall. Then *both* consider themselves in charge. The `quick` is necessary because the later block `block out log on $institutes` would otherwise also hit the CARP reports into the networks of the institutes. After loading, check with `ifconfig carp` that one device shows `MASTER` everywhere and the other `BACKUP` everywhere.

So that *all* zones switch together when a single interface fails, you set `net.inet.carp.preempt=1` on both. Otherwise one device may be in charge of one zone and the other device of another, and answers arrive at the wrong firewall.

The gain shows in everyday life: you install updates on the reserve first, switch over, check, and then update the other one. The rules must be the same on both. So distribute them from version control, never by hand.

## The hard part: people and exceptions

Technically, all this can be solved. It gets hard on Tuesday at 2 p.m., when a professor calls: "The project partner is coming tomorrow, and nothing works."

### Exceptions with an expiry date

There will always be exceptions. They get dangerous when they stay. A **time-limited exception** always has five details: purpose, person, source and destination, protective measure, end. Enter the end in the rule in such a way that a program can find it:

```text {on="fw, OpenBSD 8.0, pf"}
pass out inet proto tcp from 10.20.140.0/24 to $instrument port 443   # (P1) evaluation, until 2027-03-31
```

Every night, this small script reports what has expired:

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

You pass it the main file and the files of the institutes:

```console {on="fw, OpenBSD 8.0"}
# sh expired.sh /etc/pf.conf /etc/pf.institute.*
```

An extension is allowed, but it has to be requested. Even this small effort makes most exceptions disappear by themselves. It was exactly such leftovers that smoothed the way in section @six-days-in-february.

### Old devices

The measuring computer with the operating system from 2008 cannot be updated because the software of the microscope knows nothing else. Forbidding it does not help, it would go on running in secret. Lock it into a small zone of its own instead: it may do nothing of its own accord, only one single evaluation computer may access it, and files travel through an intermediate store with a virus check. Add an entry in the risk list with the name of the person who accepted the remaining risk.

### Rooms and wiring closets

A campus has dozens of technical rooms, and in each of them there is a switch that several zones depend on. Whoever stands in front of it gets around every rule on the firewall. So keep them as a list of their own: the room, what is in it, who has a key, who checked it last. Storage for cleaning supplies and a wiring closet do not go together. Outside companies are accompanied, or at least get an entry in the key book (chapter @visitors-and-providers).

### The switch keeps watch too

The firewall sees only what runs between the zones. Within a zone, there is only the **switch** between the devices. A managed switch can fend off attacks there that chapter @common-attacks only mentions:

| Function | Fends off | Pitfall |
|---|---|---|
| **Unused ports off,** or in an empty VLAN | the laptop at the socket in the corridor | somebody has to switch them on when needed |
| **Port security:** only a few hardware addresses per port | the secret second switch | docking stations and phones count too |
| **DHCP snooping:** only the port of the real server hands out addresses | the fake router that enters itself over DHCP | enter the port of the server as trusted first |
| **Dynamic ARP inspection:** compares ARP with the list from DHCP snooping | ARP spoofing | devices with a fixed address are missing from the list and are thrown out of the network [11] |

The last two belong together and are switched on in this order. Let the list grow for a few days first, and enter printers and servers with a fixed address by hand. Begin with *one* VLAN in which you sit yourself.

**The switch is a computer too.** It needs updates, a password of its own instead of the factory one, a date on which its support ends and a backup of its configuration. It is managed only from the management network and with SSH or HTTPS, never with Telnet. The requirements of the BSI also include switching off unused ports and separating the management [10].

The names differ from vendor to vendor. A cheap unmanaged switch can do none of this.

### Who decides?

| Task | Institute | Computing center | Management of the university |
|---|---|---|---|
| Report a need | responsible | advises | – |
| Rules in its own anchor | responsible | checks form and effect | – |
| Central borders | is heard | responsible | decides |
| Exception from central borders | requests | assesses | decides, takes the risk |
| Switching off in an emergency | is informed | acts at once | has permitted it in advance |

The last row must be settled *before* the emergency. At the BHT, about 45 minutes passed between the first alarm and cutting the line. Whoever has to find out only then whether they are allowed to do so takes longer.

## Introducing it without stopping the work

Nobody can divide a flat network into ten zones overnight. This way has proven itself:

1. **Observe.** Create the zones, but at first permit everything and record it: `pass in log on vlan130`. After four weeks, you know who really talks to whom.
2. **Permit what is needed.** Write the rules from the records and the conversations.
3. **Warn instead of blocking.** Put `pass in log` at the end for everything that has *no* rule *yet*. Every line in the log is now a case you overlooked.
4. **Block.** The last `pass` becomes `block`. Choose a Tuesday, not a Friday and not the exam period. Keep the way back ready.
5. **Next zone.**

Begin where the gain is largest and the resistance smallest. Usually that means: first the management zone, then remote access with a second factor, then the databases, then the labs, one after the other.

## Exercise: The stolen account

**Part A: Planning (60 minutes).** For a university, a hospital or your own organization, fill in the table from section @first-the-data-then-the-network with at least eight applications. Derive at most ten zones and a matrix from it.

**Part B: Building (3 hours).** On Proxmox, create a VLAN-aware bridge `vmbr40` without a network card, with the additional lines `bridge-vlan-aware yes` and `bridge-vids 2-4094`. Give `fw` a card on it. There it is called `vio3`, and you put this name after `parent` in the files `hostname.vlan…`. Copy your Debian template five times and put the copies into five zones with `tag=`: students, physics, computer science, servers, databases:

```console {on="Proxmox VE"}
# qm set 241 --net0 virtio,bridge=vmbr40,tag=120
```

Take over the ruleset from section @the-rule-set-limits-from-the-center-decisions-on-site, shortened to these zones.

**Part C: Attacking (45 minutes).** You are the stolen student account. Use nmap to find out what can be reached. Write down the shortest way to the database that you can imagine. How many obstacles are on it?

**Part D: The institute (30 minutes).** Try to give the students access from within the anchor of physics. Does it work? Why not?

**Part E: Failure (60 minutes, for advanced readers).** Copy `fw` and give both firewalls another card on a bridge of its own. It is called `vio4` and takes the place of `vio3` from section @two-firewalls in your files and rules for pfsync. Then set up CARP and pfsync and start a long file transfer from computer science to physics. Switch off the active firewall hard. What happens to the transfer?

<details>
<summary>Hints</summary>

**Part C:** There is no direct way. The shortest one leads over three obstacles: a vulnerability in the web application, then breaking out of the application onto the server, then the application's credentials for the database. Every station leaves traces. Chapter @owasp is about the first one, chapter @monitoring about the traces.

**Part D:** It does not work. Packets from the students to the labs are blocked on the way in at `vlan120`, because rule 12 does not name this network. The anchor of physics is never read for them.

**Part E:** The transfer stalls briefly (seven seconds in our test) and then goes on because the second firewall already knows the state table. If it breaks off, check pfsync first, and whether both devices have loaded the same ruleset.

</details>

### How to check your solution

- For every zone, it has been measured what can be reached from the students' network.
- No user network reaches databases or the management zone.
- An institute can change its area without affecting another one. This has been tested too.
- Every exception has a date, and the script finds it.

## Summary

- In large networks, some account is always stolen. Plan for how far it reaches.
- First sort data and applications by protection requirement, then draw zones.
- Every lab is a zone of its own, the management zone an island with a jump host.
- Limits are set centrally, decisions are made on site. Anchors enforce this technically.
- In the Wi-Fi, every person signs in with an account of their own, and their device checks the certificate of the other side.
- Applications stand behind a web proxy, databases behind the applications.
- Trust follows from person, device and purpose, not from the place in the network.
- Exceptions have an expiry date.
- The introduction goes step by step: observe, permit, warn, block.

### Review questions

1. Why is it not enough to put all labs into one common zone?
2. An institute wants to make its measuring computer reachable directly from the internet. What do you offer instead?
3. Why does the block to the core stand right at the top with `quick` and not at the bottom?
4. In the case from section @six-days-in-february, what would a second factor for the VPN have prevented, and what not?
5. When you connect to eduroam, an unknown certificate appears. What do you do?

<details>
<summary>Answers</summary>

1. Then an infected computer in one lab would at once be a neighbor of all the others. This is exactly how the attackers spread in the case study.
2. Depending on the need, access over the VPN with a second factor, publication through the web proxy or, for large amounts of data, a transfer computer in a Science DMZ.
3. With `quick`, the search ends there, and no later rule, not even an anchor, can lift it. At the bottom without `quick`, it would apply too, but an anchor with `quick` could get ahead of it.
4. The captured password alone would not have been enough. It would not have helped against a hijacked device or a vulnerability in the VPN itself. That is why the zones are needed as well.
5. Cancel and do not confirm. Repeat the setup with CAT and ask the computing center whether the certificate has been changed.

</details>

### New terms

VLAN, IEEE 802.1X, RADIUS, jump host, reverse proxy, Science DMZ, zero trust, time-limited exception, delegated administration. Short explanations are in the glossary (chapter @glossary).

### What comes next

The ways are limited. But in the case study, a weak password on three servers was enough in the end. Chapter @hardening-servers takes care of the computers themselves.

## Sources {-}

1. Berliner Hochschule für Technik: Post-Mortem-Bericht zum Akira-Cyberangriff, April 29, 2024, <https://bht-berlin.de/fileadmin/oe/hrz/akira-post-mortem.pdf> (post-mortem report on the Akira cyberattack, in German). The times in the report are in UTC.
2. BSI: IT-Grundschutz-Kompendium, Edition 2023, Bausteine NET.1.1 and NET.3.2, <https://www.bsi.bund.de> (modules on network architecture and firewalls, in German)
3. OpenBSD PF User’s Guide, sections "Anchors" and "Firewall Redundancy with CARP and pfsync", <https://www.openbsd.org/faq/pf/>
4. RWTH Aachen, IT Center: Warum das Zertifikat bei eduroam geprüft werden muss, <https://blog.rwth-aachen.de/itc/?p=16057> (why the certificate must be checked with eduroam, in German)
5. eduroam Configuration Assistant Tool, <https://cat.eduroam.org>
6. OpenBSD manual page ifconfig(8), <https://man.openbsd.org/ifconfig.8>
7. OpenBSD FAQ, part 6: Networking, <https://www.openbsd.org/faq/faq6.html>
8. NIST SP 800-207: Zero Trust Architecture, August 2020, <https://csrc.nist.gov/pubs/sp/800/207/final>
9. Dart et al.: The Science DMZ. A Network Design Pattern for Data-Intensive Science, <https://escholarship.org/uc/item/9h875207>
10. BSI: IT-Grundschutz-Kompendium, Edition 2023, Baustein NET.3.1 Router und Switches, requirements A1, A13 and A19, <https://www.bsi.bund.de/SharedDocs/Downloads/DE/BSI/Grundschutz/IT-GS-Kompendium/XML_Kompendium_2023.xml?__blob=publicationFile&v=4> (module on routers and switches, in German)
11. Cisco: Troubleshoot Dynamic ARP Inspection (DAI), <https://www.cisco.com/c/en/us/support/docs/switches/lan-switch-software/222274-troubleshoot-dynamic-arp-inspection-dai.html>
