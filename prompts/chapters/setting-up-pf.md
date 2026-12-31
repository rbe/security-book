# Setting Up pf on OpenBSD

Read Part A and step 3 of `../book.md` first.

- **Learning goal:** After this chapter you can turn a rule matrix into a `pf.conf`, check it and
  load it without locking yourself out.
- **Prerequisites:** Chapters @lab, @nmap and @planning-firewalls. You need the rule matrix and
  the proof table from section @from-the-need-to-the-rule-matrix.

## Opening scene
Jonas changes a rule at home over SSH and the cursor stops. The new file lacks the line
that allows remote access, and the office is forty minutes away.

## Outline and content
- Five seconds of silence
- Why OpenBSD
  One whole, read code, secure by default. Two limits: packages, and six-month releases of which
  only the two newest are maintained.
- How pf thinks
  - Reading a rule
  - The last matching rule wins
    And `quick`.
  - States come for free
  - A packet comes by twice
    A forwarded packet passes twice.
  - And on Linux?
    Chains and hooks, four differences to pf, Alpine and Debian side by side. After this, a box
    "The same with nftables" follows each pf example.
- Building blocks for readable rules
  Macros, lists and tables.
- From the matrix to the rule set
  - Step 1: Switch on forwarding permanently
  - Step 2: Keep the old file
    As `pf.conf.good`.
  - Step 3: Write the ruleset
    Print the whole file in three pieces: names and options, basic rule and firewall, ways between the networks.
  - Step 4: Check without loading
    `pfctl -nf`.
  - Step 5: Load with a lifeline
    The 120-second lifeline.
  - Step 6: See what applies
- The proof
  From every zone, table row by table row. `admin` plays another computer in the LAN with `nmap -S`.
- From the lab to the real line
  - Attaching OpenBSD to the line
    Behind the provider's router (double NAT, forward UDP 51820, its Wi-Fi off) or at a modem with PPPoE. A changing
    address and a name for the VPN. No public address (DS-Lite).
  - Translating addresses
    `nat-to`.
  - Publishing a service
    `rdr-to`.
  - Blocking impossible addresses
    Also uRPF.
  - Assigning addresses and resolving names
    `dhcpd` and `unbound`. `unbound` listens only on the firewall itself until `interface` and
    `access-control` are set.
  - The name server validates and filters
    `unbound` on OpenBSD validates DNSSEC as delivered. Proof with a good name, a broken one and
    the broken one with `+cd`. `domain-insecure` for one domain. Blocking with `local-zone ...
    always_nxdomain`; a filtering provider as `forward-zone` can lead to `SERVFAIL`. Port 853 is
    closed, DoH on 443 gets through.
  - The way from the office into the internet
    Rules 21 to 25 for DNS, time, web and mail, with `! <internal>`. For two weeks rule 20
    allows and logs the rest; it stands first, so it only matches what no other rule covers.
    Then a proof table, and `pfctl -F states`, because connections that exist when the rules
    are loaded go on. Servers reach only DNS and their update sources (rules 26 and 27),
    through the table `<updates>` that `cron` refills every hour. Say that port 443 stays open.
    A table filled by name can get old: symptom (`apt` hangs) and check (table against `dig`).
  - Rules for a guest Wi-Fi
    VLAN and rules 28 to 31, with the trap of `quick`: the block of internal addresses hits the firewall too.
    `dhcpd` takes the requests before pf sees them: without rule 29 addresses are handed out too and
    nothing is in the log (measured). Say what the rule is there for. A separate access point.
  - What is different with IPv6
    With the rules.
- Common mistakes
  One table.
- Exercise: From the matrix to the passed test

## Figures
- `rule-evaluation.svg`: A packet passes through the rules, once without and once with quick
  Caption: "Without `quick`, the last matching rule decides, with `quick` the first."
- `router.svg`: Router with an internet connection, LAN and DMZ, and the services dhcpd and
  unbound Caption: "OpenBSD as a router for a small office."

## Exercise
Part A implements the rule set and proves it. Part B adds rule 6. Part D predicts the effect
of rule order.

- Part A: Putting it into practice (45 minutes)
- Part B: Extending (20 minutes)
- Part C: Practicing a lockout (15 minutes)
- Part D: Order (15 minutes)
- Part E: The same matrix with Linux (60 minutes, optional)

## Take care
The boxes with nftables carry the same rule numbers as pf. The rule set must give the same proof table
as pf, on Debian and with the tools of Alpine. Rule 20 stands last in nftables, first in pf.

Run the rule set on the current OpenBSD release and test it from every zone. Mark what was
only checked for syntax: in the first edition NAT and the other examples for a real internet
line in section @from-the-lab-to-the-real-line, except the IPv6 rules and rules 20 to 27. Those rules ran between simulated
networks inside one machine; `ntpd` and `cron` were not part of that test. Validation and blocking in `unbound` ran on OpenBSD
8.0 with an own signed zone.

## Tests
- `debian.sh`: the boxes for nftables with fw as a Debian machine: every field of the proof
  table, false senders, the lifeline, translation and publishing, the way out with the proof
  table, guests, IPv6. Not covered: Alpine, rule 20 over two weeks, a real internet line. IPv6 is only
  checked where the kernel of the container has it, otherwise it is listed as skipped.
- `lab.sh`: the rule set and every field of the proof table, the lifeline, parts B to D of the
  exercise, the rules for the way into the internet, the guest network with its trap, dhcpd behind closed
  rules, the file for PPPoE is accepted, IPv6, validation and blocking in unbound. Not covered: a real internet line, a PPPoE partner, an
  address by DHCP for fw itself, dynamic DNS, ntpd, cron, dnssec.works, a filtering DNS provider, an access point.

## New terms
ruleset, macro, table, state table, antispoofing, spoofing, uRPF, IP forwarding, chain, hook, double
NAT, dynamic DNS, VLAN.

## Sources
- OpenBSD PF User’s Guide, <https://www.openbsd.org/faq/pf/>, especially "Packet Filtering", "Tables", "Network Address Translation", "Traffic Redirection" and "Building a Router"
- OpenBSD manual page pf.conf(5), <https://man.openbsd.org/pf.conf.5>
- OpenBSD manual page pfctl(8), <https://man.openbsd.org/pfctl.8>
- OpenBSD manual page unbound.conf(5), <https://man.openbsd.org/unbound.conf.5>
- OpenBSD FAQ: Introduction, <https://www.openbsd.org/faq/faq1.html>
- OpenBSD: Security, <https://www.openbsd.org/security.html>
- OpenBSD FAQ: System Management, <https://www.openbsd.org/faq/faq10.html>, and Package Management, <https://www.openbsd.org/faq/faq15.html>
- nftables: documentation of the statements, section "Verdict statement", <https://git.netfilter.org/nftables/tree/doc/statements.txt>
- Alpine Linux: Nftables, <https://wiki.alpinelinux.org/wiki/Nftables>
- OpenBSD manual page hostname.if(5), <https://man.openbsd.org/hostname.if.5>
- OpenBSD manual page pppoe(4), <https://man.openbsd.org/pppoe.4>
- OpenBSD manual page dhcpd(8), description of the option `-u`, <https://man.openbsd.org/dhcpd.8>
- OpenBSD FAQ, part 6: Networking, <https://www.openbsd.org/faq/faq6.html>

Further reading: Peter N. M. Hansteen, *The Book of PF*, 4th edition, No Starch Press 2026.
