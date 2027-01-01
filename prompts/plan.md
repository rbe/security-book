# Book plan: IT Security in Germany

State: December 31, 2026. Systems: OpenBSD 8.0 (main example), Linux, Windows, macOS. Lab: Proxmox VE and Podman. `[CHECK]` means: syntax, version, license or law has not been checked against a source.

The way through the book: first understand, then see, then protect, then monitor, test and respond.

Chapters and sections stand here without numbers. `@wifi` means the chapter in `chapters/wifi/`. The German title is in brackets. The sections of every chapter are in the [table of contents](../CONTENTS.md), the order and the parts in `chapters/order.txt`.

## 1. Chapter plan

**Part I: Safe in Everyday Life.** For everybody who uses a computer, a phone and Wi-Fi.

### There Is Nothing to Steal Here (Bei mir ist doch nichts zu holen)
- File: chapters/nothing-to-steal/content/nothing-to-steal.md
- Learning goal: The reader knows what there is to steal and can say what to protect first.
- Contents: Attacks that do not pick their victims, figures from the survey by BSI and police, what can be turned into money, the mailbox as a master key, losses without a thief, three questions for sorting, private window
- Prerequisites: none
- Exercise: Write a list of your own and check with "Forgot password" on a harmless account that the way leads through the mailbox
- Figures: master-key.svg shows which accounts depend on the mailbox, because nobody notices that in daily life
- Pages: 6

### One Password for Everything (Ein Passwort für alles)
- File: chapters/one-password/content/one-password.md
- Learning goal: The reader has secured the most important account with a password of its own and a second proof, and has tested it.
- Contents: Data breach, password manager and master password, passwords that must not live only in the manager, second proof, recovery codes, passkeys, order of the accounts
- Prerequisites: chapter @nothing-to-steal
- Exercise: Change the mailbox and check in a private window that the old password and a missing code are refused
- Figures: one-key.svg compares the same password everywhere with separate passwords
- Pages: 8

### The Mail That Is in a Hurry (Die Mail, die es eilig hat)
- File: chapters/urgent-mail/content/urgent-mail.md
- Learning goal: The reader has a rule that stops false messages and calls without having to recognize them.
- Contents: Hurry as a trick, going there yourself, reading addresses, unexpected attachments, shock call and fake bank, changed account number, verification of payee, fake shops, first steps after a click, card blocking hotline
- Prerequisites: chapter @one-password
- Exercise: Judge six messages, agree on a code word, and have somebody send you an urgent message
- Figures: go-there-yourself.svg shows the sender's way and your own, because the rule follows from it
- Pages: 8

### The Day the Photos Are Gone (Der Tag, an dem die Fotos weg sind)
- File: chapters/photos-gone/content/photos-gone.md
- Learning goal: The reader has three copies in two places of everything that cannot be replaced, and has restored a file.
- Contents: Accidents and places for copies, synchronization is not a backup, what needs a backup, disk and copy outside the house, getting it back, wiping old devices
- Prerequisites: chapter @nothing-to-steal
- Exercise: Back up a sample file, delete it and get it back
- Figures: three-copies.svg shows where the three copies are
- Pages: 8

### Your Computer (Dein Rechner)
- File: chapters/your-computer/content/your-computer.md
- Learning goal: The reader has a computer that keeps itself up to date, allows installations only with a password, and gives nothing away when it is stolen.
- Contents: Updates, end of support (Windows 10), daily account and administrator account, sources for programs, built-in antivirus, device encryption and recovery key
- Prerequisites: chapters @one-password, @photos-gone
- Exercise: Split the accounts and check that an installation in the daily account asks for the administrator password
- Figures: two-accounts.svg shows where the password question sits between daily work and administration
- Pages: 8

### Your Phone (Dein Telefon)
- File: chapters/your-phone/content/your-phone.md
- Learning goal: The reader has a phone that tells a finder nothing, and can make it ring and lock it from a distance.
- Contents: Screen lock and preview, SIM PIN, updates, apps and permissions, protecting the messenger account, ad filter through the name server, order of steps after a loss, moving to a new phone
- Prerequisites: chapter @one-password
- Exercise: Make the phone ring from another device without using the phone itself
- Figures: phone-gone.svg shows the order of the steps, because a blocked SIM card can stop the lock command
- Pages: 8

### The Password on the Pinboard (Das Passwort an der Pinnwand)
- File: chapters/pinboard/content/pinboard.md
- Learning goal: The reader can set up Wi-Fi so that visitors reach the internet but not the reader's devices, and can prove it.
- Contents: Router password and Wi-Fi password, four settings on the router, guest network, smart devices, passing on the password, other people's networks on the road
- Prerequisites: none
- Exercise: Set up a guest network and prove the separation with two phones
- Figures: two-networks.svg shows which ways out of the home network and the guest network are open
- Pages: 8

### What Others Know About You (Was andere über dich wissen)
- File: chapters/what-others-know/content/what-others-know.md
- Learning goal: The reader knows who can see shared pictures, has ended a share and proved it, and has asked a company for access to the data it holds.
- Contents: Three sources, sharing by link or with people, pictures of others and of children, cookies and advertising ID, content blocker in the browser, AI chats, choosing a cloud provider and a mailbox, access, correction, deletion and objection
- Prerequisites: chapter @one-password
- Exercise: Share a photo by link and check in a private window that the link stops working after the share has ended
- Figures: three-sources.svg shows where the picture of a person comes from, because each source needs another answer
- Pages: 8

### Helping Helga, and a Phone for Lena (Hilfe für Helga und ein Telefon für Lena)
- File: chapters/helping-others/content/helping-others.md
- Learning goal: The reader can help somebody with their devices without taking them over, has proved that this person manages alone and turns strangers away, and knows what to agree on when a child gets a phone.
- Contents: Setting things up together, who holds the paper with the passwords, helping from afar without teaching anybody to accept remote control from callers, accounts after hospital or death, power of attorney, legacy functions of the makers, child account, rules for children and adults
- Prerequisites: chapters @one-password, @urgent-mail, @your-phone
- Exercise: One evening for two: sign in with only the paper, a call that must be refused, and one that must work
- Figures: who-calls-whom.svg shows that access depends on who made the call, because a voice proves nothing
- Pages: 11

### Now It Has Happened (Jetzt ist es passiert)
- File: chapters/it-happened/content/it-happened.md
- Learning goal: The reader knows what to do in the first hour and has an emergency card that others can use too.
- Contents: Order of the first hour, getting money back for each way of paying, account taken over, identity theft and the months after it (debt collection, court payment order, credit agencies), infected device, blackmail, reporting to the police, false helpers, emergency card for the home
- Prerequisites: none
- Exercise: A drill with a second person, once without and once with the card
- Figures: first-hour.svg shows the order of the steps, because fright makes people hurry
- Pages: 8

**Part II: The Small Office.** For people who look after a small office on the side. Risks, law and data protection come first, then technology.

### Where to Start? (Wo anfangen?)
- File: chapters/first-week/content/first-week.md
- Learning goal: The reader knows the five steps that help an office network most that has grown for years, has proved the first of them, and has a list for the weeks after that.
- Contents: First week, first month, first three months by benefit per hour, each with "done when" and the chapter; the terms in half a sentence; how to change things without stopping the work; how to read on, law first
- Prerequisites: none
- Exercise: Bring back one file from the backup, look for a new one on the next day as the counter-check, fill in the sheet for the first week
- Figures: none, because the tables are the list
- Pages: 6

### Assessing Risks (Risiken einschätzen)
- File: chapters/risks/content/risks.md
- Learning goal: The reader can name the five greatest risks to a network, rate them and put them in order of urgency.
- Contents: Security objectives, protection requirement with two levels, threat, vulnerability, risk, types of attackers, threat model, four ways to treat a risk, defense in depth, weighing benefit and effort
- Prerequisites: none
- Exercise: Write a risk list for your own network with likelihood, damage and measure
- Figures: cycle.svg shows plan, protect, detect and respond as a circle, because in text the repetition easily looks like a single run
- Pages: 13

### What You May Test (Was du testen darfst)
- File: chapters/permission/content/permission.md
- Learning goal: The reader can say for every device in the network whether it may be tested and who has to agree, and gets the permission in writing.
- Contents: Sections 202a, 202b, 202c, 303a and 303b of the German Criminal Code (StGB), who is responsible, four questions before every test, what you may test at once, written permission and its minimum content, ordering an IS penetration test, university networks and provider rules, data you see along the way, holes found by chance
- Prerequisites: chapter @risks
- Exercise: Fill in the checklist for your own network and the permission to test. Somebody who was not involved can tell from it for three addresses whether testing is allowed
- Figures: four-questions.svg shows that a single No stops the test
- Pages: 10

### Data Protection in the Office (Datenschutz im Büro)
- File: chapters/data-protection/content/data-protection.md
- Learning goal: The reader can fill in the record of processing for a system, inform the people concerned, set a deletion period and prove that it is kept, and notices when a project needs a closer look.
- Contents: Difference between IT security and data protection, seven protection goals, GDPR, BDSG and state law, roles, pseudonymization and anonymization, special categories (Article 9), pending changes in one box, record of processing, information sheet for employees and guests (Article 13), works council, technical and organizational measures with authorization concept, encryption and defaults, processing on behalf, deletion concept with retention periods, backup and archive, rights of the data subjects, data breaches, AI services in the office, signs that an impact assessment is needed
- Prerequisites: chapters @risks, @permission
- Exercise: Write the record, the information sheet and the deletion period for a system of your own, look for the oldest entry and, as a counter-check, for one from today
- Figures: two-views.svg shows what both fields have in common and what not
- Pages: 20

### Network and Command Line (Netzwerk und Kommandozeile)
- File: chapters/network-and-command-line/content/network-and-command-line.md
- Learning goal: The reader can show addresses, routes, open ports and their processes on each of the four systems.
- Contents: Model with four layers and OSI model with seven, TCP, UDP, ports, IPv4 and IPv6, routes, DNS; shell and PowerShell; commands compared: `ip`, `ss` (Linux), `Get-NetTCPConnection` (Windows), `ifconfig`, `lsof` (macOS), `ifconfig`, `netstat`, `fstat` (OpenBSD); checking a port from outside with `nc` and `Test-NetConnection`; address plan of the office network 192.168.10.0/24, which part II uses
- Prerequisites: chapter @permission; a computer of your own and a phone
- Exercise: List all listening services of your own computer, open a port yourself and visit it from the phone, then rate each service as needed or not
- Figures: layers.svg assigns protocols and tools to the layers; osi-model.svg puts the seven OSI layers with their data units beside the four; tcp-handshake.svg shows how a connection starts, because later chapters build on it
- Pages: 20

### Understanding and Using Cryptography (Kryptografie verstehen und anwenden)
- File: chapters/cryptography/content/cryptography.md
- Learning goal: The reader can check a TLS certificate and a checksum, sign a file, and say what encryption does not help against.
- Contents: Symmetric and asymmetric methods, hash, signature, certificate and chain of trust, TLS, GPG, why a YubiKey protects more than a file, FIDO2, storing passwords, quantum computers, limits of cryptography; where the building blocks return in the book
- Prerequisites: chapter @network-and-command-line
- Exercise: Check a download, compare two certificates, sign with two GPG directories and detect a forgery, protect an account with a method that phishing cannot reach
- Figures: chain-of-trust.svg shows the way from the server certificate to the root; tls-steps.svg shows from when on data is encrypted; fido2.svg shows why a FIDO2 signature cannot be passed on
- Pages: 13

### Understanding Common Attacks (Häufige Angriffe verstehen)
- File: chapters/common-attacks/content/common-attacks.md
- Learning goal: The reader can explain the most common attacks on people, accounts, networks and programs, name their signs and find the right measure.
- Contents: Five points of attack, assigned to the OSI layers; phishing and its variants, malware, ransomware, ClickFix; brute force, password spraying, credential stuffing, the stolen session; man in the middle through ARP spoofing, DNS spoofing and evil twins; buffer overflow, use after free and race condition in one paragraph each; injection and XSS, zero-day, supply chain; DoS and DDoS; for each attack its course, signs, protection and the chapter with the defense, without instructions for carrying it out
- Prerequisites: chapters @risks, @network-and-command-line, @cryptography
- Exercise: Assign seven cases to an attack, write down the hardware address of your own router as the normal state, fill in a list of attacks for your own network with proofs
- Figures: points-of-attack.svg assigns the attacks to the five points; one figure each shows the course of phishing, ransomware, password-attacks, mitm, arp-spoofing, dns-spoofing, evil-twin, injection, zero-day, supply-chain and ddos, because paths and sequences are hard to follow as text
- Pages: 22

### What Is in My Network? Taking Stock with nmap (Was ist in meinem Netz? Bestandsaufnahme mit nmap)
- File: chapters/nmap/content/nmap.md
- Learning goal: The reader can write an inventory of a network and interpret every port state.
- Contents: Host discovery (`-sn`, `-Pn`), kinds of scan (`-sS`, `-sT`, `-sU`), choice of ports (`-p`), versions (`-sV`), operating system (`-O`), Nmap Scripting Engine (`-sC`, `--script`), reasons (`--reason`), output (`-oA`); IPv6 with `-6` and addresses from the neighbor table; inventory with version and end of support; states open, closed, filtered; comparing two scans with `ndiff`
- Prerequisites: chapters @permission, @network-and-command-line
- Exercise: Scan your own network, name every device, find services nobody needs, and compare the measurement with a later one
- Figures: port-states.svg puts question and answer side by side for each state, because only the answer tells the states apart
- Pages: 22

### Wi-Fi and Router in the Office (WLAN und Router im Büro)
- File: chapters/wifi/content/wifi.md
- Learning goal: The reader can set up Wi-Fi and router of an office, separate the guest network, and prove what cannot be reached from there and from the street.
- Contents: WPA2, WPA3 with SAE, protected management frames, one password for all or a login per person; evil twin and forced disconnection, each with detection and defense; guest network of the router; remote administration, port forwarding, UPnP and IPv6; name server with a filter; phone calls over the internet; six questions for further zones; access from the road through the router's VPN; measuring from outside, over IPv4 and IPv6
- Prerequisites: chapters @network-and-command-line, @common-attacks, @nmap
- Exercise: Check guest network and router of your own network and measure with nmap from the guest network and through the phone
- Figures: wifi-zones.svg shows the way of two radio networks through the router, because the separation happens behind the radio link
- Pages: 10

### The Firewall on Every Computer (Die Firewall auf jedem Rechner)
- File: chapters/host-firewalls/content/host-firewalls.md
- Learning goal: The reader can block incoming traffic and add an exception on every system from the command line.
- Contents: Linux with `ufw`; Windows with `New-NetFirewallRule` and `netsh advfirewall`, and sharing and remote control between workplaces only from the computer that looks after them; macOS with `socketfilterfw`; the same task on all three; table of comparison
- Prerequisites: chapters @network-and-command-line, @nmap
- Exercise: Check the firewall of your own computer, test a port you opened from a second device with and without an exception
- Figures: network-and-host.svg shows which attacks the network firewall does not see, for example between two computers in the same LAN
- Pages: 7

### Workplaces, Phones and Shared Drives (Arbeitsplätze, Telefone und gemeinsame Laufwerke)
- File: chapters/workplaces/content/workplaces.md
- Learning goal: The reader can check and secure the computers and phones of a small office, notices systems without updates, and divides up write permissions on shared drives.
- Contents: Windows (rights, screen lock, antivirus, Office, BitLocker, updates, end of support with update, replace or isolate), Macs; company phone and private phone with a work profile, rule for phones; rights on shared drives
- Prerequisites: chapters @cryptography, @common-attacks, @host-firewalls
- Exercise: Measure a computer before and after, open an encrypted stick with the recovery key, try write access, compare the phones with the list of the provider
- Figures: none, because tables show the tour better
- Pages: 13

### Email in the Office (E-Mail im Büro)
- File: chapters/office-email/content/office-email.md
- Learning goal: The reader can prepare an office for fraudulent email: the own name is protected, a callback rule is signed, and everybody knows what to do after a wrong click.
- Contents: Attachments and macros; SPF, DKIM and DMARC; one check and one question to the hoster about the path of the mail; callback rule; short drills; after a wrong click
- Prerequisites: chapters @common-attacks, @workplaces
- Exercise: Query SPF and DMARC, ask the hoster, have the callback rule signed and try it, ask three people for the number
- Figures: none, because the records and the rule are text
- Pages: 7

### Accounts and People (Konten und Menschen)
- File: chapters/accounts-and-people/content/accounts-and-people.md
- Learning goal: The reader knows who owns the accounts outside the house and how to get back into them, has one list for the last day of a colleague and has tried it, and knows how a device leaves the office without its data.
- Contents: Accounts at domain and mail providers; joining, moving, leaving; the one list for the last day; archive for business mail and finished projects; protection classes of DIN 66399, old computers and phones, the leased copier, proof of destruction; at home, on the road, USB sticks from others
- Prerequisites: chapters @data-protection, @workplaces, @office-email
- Exercise: Fill in the table of accounts and try the way back, go through the list for one person, block a test account and prove it, decide about old devices
- Figures: none, because lists are used on paper
- Pages: 10

### Visitors, Keys and Service Providers (Besuch, Schlüssel und Dienstleister)
- File: chapters/visitors-and-providers/content/visitors-and-providers.md
- Learning goal: The reader knows who can get at the devices of the office, can choose a service provider, let them in, supervise them and say goodbye, and picks the right way of remote maintenance.
- Contents: Visitors, keys, network cabinet, fire and water, cameras; Kaseya as an example; ten questions before the contract, list for the last day; four ways of remote maintenance
- Prerequisites: chapters @data-protection, @wifi, @accounts-and-people
- Exercise: A stranger's tour, measuring free network sockets, counting keys, comparing service providers with real accounts
- Figures: five-sections.svg shows the cooperation as a sequence, because the end is usually forgotten
- Pages: 11

### Backup in the Small Office (Datensicherung im kleinen Büro)
- File: chapters/office-backup/content/office-backup.md
- Learning goal: The reader has three copies of the office data, one of them in another building, and has restored something from them.
- Contents: 3-2-1-0, RPO and RTO, RAID is not a backup, the NAS fetches through a read-only share, two USB disks with `restic`, 90 days and one version per month for a year, backup and archive, the way for an office whose NAS is the file server, cloud storage, restore, a report every night
- Prerequisites: chapters @network-and-command-line, @workplaces
- Exercise: Back up a folder on your own computer, damage it, find the last good state and prove it with checksums
- Figures: three-places.svg shows who fetches where and which disk goes where
- Pages: 14

### The Office in the Cloud (Das Büro in der Cloud)
- File: chapters/office-cloud/content/office-cloud.md
- Learning goal: The reader knows what the cloud provider takes care of and what not, puts administrator accounts and shares in order, and has a copy of the data outside the service.
- Contents: Shared responsibility; daily, administrator and emergency account; security defaults, app consent, device codes; shares with an end date; leaving staff; periods of the recycle bins, a copy of your own; mailbox taken over; questions before buying, audit report by C5, Data Act, transfer to the USA, who owns a provider, moving a mailbox
- Prerequisites: chapters @data-protection, @accounts-and-people, @office-backup
- Exercise: Check accesses and shares on your own account, calculate periods for a case, look through a tenant
- Figures: shared-duties.svg shows seven layers and who takes care of them
- Pages: 14

### What to Do in an Emergency (Was tun im Notfall?)
- File: chapters/emergency/content/emergency.md
- Learning goal: The reader knows what to do in the first quarter of an hour and whom to tell, and has an emergency card, a plan for working without IT, and a calendar.
- Contents: A policy with roles on one page; the first quarter of an hour in an emergency; duties to report, police, ransom, what to say; emergency card; fallback operation, UPS; calendar with all checks of part II
- Prerequisites: chapters @risks, @data-protection, @workplaces, @office-backup
- Exercise: Play an incident at the table, fill in the emergency card, plan a day without the server
- Figures: none, because card and tables are printed
- Pages: 10

**Part III: Networks and Servers.** For administrators and technically skilled people. Requirements and the lab come first.

### Which Rules Apply (Welche Vorgaben gelten)
- File: chapters/requirements/content/requirements.md
- Learning goal: The reader can justify which requirements apply to an organization or a project, use one topic of the Grundschutz++ catalog, and decide whether an impact assessment is needed.
- Contents: Four requirements compared, NIS-2 (Sections 28, 30 and 38 of the BSI Act), Grundschutz++ with method and catalog, NIST Cybersecurity Framework, data protection impact assessment with threshold analysis, Art. 10 GDPR and the lists of the DSK
- Prerequisites: chapters @risks, @data-protection
- Exercise: For one project, write down whether it is affected, five requirements from the catalog, and the threshold analysis
- Figures: dpia.svg leads through the threshold analysis
- Pages: 12

### One Analysis for the Organization and for People (Eine Analyse für Organisation und Menschen)
- File: chapters/one-analysis/content/one-analysis.md
- Learning goal: The reader can analyze risks for the organization and for people together, and derive measures that can be checked.
- Contents: Joint risk analysis with two ratings and one list of measures, what management may accept and what not, the Standard Data Protection Model in six steps with the digital personnel file as the example, target values and modules
- Prerequisites: chapters @risks, @data-protection, @requirements
- Exercise: For the same project, a joint analysis with three scenarios and one target value with its test
- Figures: joint-analysis.svg shows what happens together and what stays separate; sdm-steps.svg shows the six steps with the SDM
- Pages: 12

### The Lab (Das Labor)
- File: chapters/lab/content/lab.md
- Learning goal: The reader has a sealed-off lab and can prove that it does not reach the real network.
- Contents: Virtual machines on Proxmox VE 9.3 (OpenBSD, Debian), separate networks and snapshots; containers with Podman in a Linux machine of their own, because containers share the kernel of their host and separate less than virtual machines; one template with all tools and images and a clone of the examples; a table of all machines; rules for the lab
- Prerequisites: chapters @permission, @network-and-command-line
- Exercise: Build the lab with three networks, prove with `ping` that the production network cannot be reached, destroy a machine and reset it; write down the normal state
- Figures: lab-network.svg shows machines, networks and the border to the production network, because all later exercises refer to it; vm-and-container.svg compares the separation of both techniques
- Pages: 12

### Keys and Certificates in Operation (Schlüssel und Zertifikate im Betrieb)
- File: chapters/keys-and-certificates/content/keys-and-certificates.md
- Learning goal: The reader can switch SSH access to keys without getting locked out, run a certificate authority for client certificates, and name owner and expiry of every key.
- Contents: Checking the download of OpenBSD with `signify`; SSH with keys, host keys; certificates for your own services and their renewal; DNSSEC, DANE and MTA-STS, what the office does and what the mail provider; client certificates with your own certificate authority and revocation list; which service may call which, with a list of allowed names; YubiKey for SSH and GPG; register of keys and certificates
- Prerequisites: chapters @cryptography, @lab
- Exercise: Switch SSH in the lab to keys, make and check a certificate, try a login with a real and a forged client certificate, enter everything in a register
- Figures: client-certificate.svg shows how both sides identify themselves
- Pages: 11

### Analyzing Network Traffic (Netzverkehr analysieren)
- File: chapters/traffic-analysis/content/traffic-analysis.md
- Learning goal: The reader can capture a connection and explain why it works or fails.
- Contents: `tcpdump`, Wireshark, `tshark`, capture filters and display filters, DNS, TCP and TLS in the capture, the same page over HTTP and HTTPS, sparing use of personal data; traces of a scan
- Prerequisites: chapters @permission, @network-and-command-line, @cryptography, @lab, @keys-and-certificates, @nmap
- Exercise: Capture one HTTP and one HTTPS request in the lab and compare what can be read; watch a scan from both sides
- Figures: measuring-points.svg shows which traffic can be seen at which point of the network, because a wrong measuring point is the most common mistake in thinking
- Pages: 16

### Understanding and Planning Firewalls (Firewalls verstehen und planen)
- File: chapters/planning-firewalls/content/planning-firewalls.md
- Learning goal: The reader can assign devices to zones by their risk, write a rule matrix for a network with three zones, and justify every rule.
- Contents: Packet filter, stateful inspection, application-layer firewall, default deny, zones and DMZ, six questions for each device, eight zones for a small office and a ninth for staff and finance, who may start the connection, more than one DMZ, industrial and building technology (OT), incoming and outgoing traffic, NAT is not a protection concept, IPv6, rule matrix, documentation
- Prerequisites: chapters @risks, @network-and-command-line, @nmap, @traffic-analysis
- Exercise: Write the rule matrix for LAN, guest network and DMZ, and enter the expected nmap state in every cell
- Figures: office-zones.svg compares eight and nine zones; zones.svg shows zones and allowed directions, because the matrix does not show the paths; state-table.svg shows why answers need no rule of their own
- Pages: 18

### Setting Up pf on OpenBSD (pf auf OpenBSD einrichten)
- File: chapters/setting-up-pf/content/setting-up-pf.md
- Learning goal: The reader can turn a rule matrix into a `pf.conf` without getting locked out.
- Contents: Structure of `pf.conf`, macros, lists, tables; the last matching rule wins, the exception `quick`; `block all`; implicit state; NAT and forwarding; `antispoof`, `urpf-failed`; router with `net.inet.ip.forwarding=1`, `dhcpd` and `unbound`; attaching OpenBSD to a German line (behind the router, PPPoE, changing address, DS-Lite); checking DNSSEC and blocking names with `unbound`; the way from the office into the internet; guest Wi-Fi with a VLAN; IPv6; checking with `pfctl -nf`, loading with `pfctl -f`, showing with `pfctl -sr`; the same rules in nftables
- Prerequisites: chapters @lab, @nmap, @planning-firewalls
- Exercise: Turn the matrix of chapter @planning-firewalls into a rule set and test it with nmap from every zone against the expected states
- Figures: rule-evaluation.svg leads a packet through the rule set, with and without `quick`; router.svg shows interfaces, networks and services of the router
- Pages: 26

### Running pf (pf betreiben)
- File: chapters/running-pf/content/running-pf.md
- Learning goal: The reader can change rules in operation, find faults and bring back the old state.
- Contents: Logging with `log`, `pflog0` and `/var/log/pflog`; states and counters (`pfctl -ss`, `-si`); anchors; tables at run time; connection limits with `max-src-conn-rate` and `overload`; `authpf`; version control, rollback plan, regular review of the rules; overview of failover with CARP and pfsync; updates of the firewall itself; differences between pf on OpenBSD, FreeBSD (the base of OPNsense) and macOS
- Prerequisites: chapters @traffic-analysis, @nmap, @setting-up-pf
- Exercise: Find three prepared faults in the rule set with the help of pflog, repair them and check with nmap
- Figures: finding-faults.svg leads as a decision tree from the symptom to the cause; carp.svg shows the takeover when a firewall fails
- Pages: 24

### Setting Up and Running a VPN (VPN einrichten und betreiben)
- File: chapters/vpn/content/vpn.md
- Learning goal: The reader can set up remote access and a link between two sites, and limit access in the tunnel to what is needed.
- Contents: What a VPN protects and what not; WireGuard on OpenBSD with `wg(4)` and `ifconfig` (`wgkey`, `wgpeer`, `wgendpoint`, `wgaip`); IPsec with IKEv2 and `iked`; pf rules for the tunnel; maintenance zone for service providers with an anchor on call; managing keys, blocking lost devices; second factor for remote access; split tunnel; names through the tunnel with `unbound`; the branch 10.30.10.0/24 over the link 10.10.42.0/24; WireGuard clients for Linux, Windows and macOS
- Prerequisites: chapters @keys-and-certificates, @traffic-analysis, @setting-up-pf, @running-pf
- Exercise: Connect a laptop to the lab through WireGuard, allow only SSH to one machine, and prove with nmap through the tunnel that everything else is blocked
- Figures: tunnel.svg shows on which stretch data is encrypted and where the protection ends; vpn-types.svg compares remote access with a link between sites
- Pages: 22

### Securing Large Networks: The Example of a University (Große Netze absichern am Beispiel einer Hochschule)
- File: chapters/university-network/content/university-network.md
- Learning goal: The reader can divide a network with many user groups, applications and kinds of data into zones, share the rules among several people in charge, and prove the separation.
- Contents: What is different: thousands of users, private devices, independent institutes, open research, old lab systems; case study: the attack on the Berliner Hochschule für Technik in 2024, from the stolen student account through VPN and labs to the central servers; protection requirement of data and applications, and the zones that follow from it; VLANs with tag, trunk and access port, one pf anchor per institute, tables per user group, CARP and pfsync for two firewalls; publishing applications through a reverse proxy, separate database zone, administration only through a jump host; access by role: VPN groups with a second factor, 802.1X, the idea of zero trust; Wi-Fi with a personal login: 802.1X, RADIUS, eduroam; Science DMZ for large amounts of data; technical rooms; switches with port security, DHCP snooping and Dynamic ARP Inspection; operation: exceptions with an expiry date, responsibilities, introduction in steps (log first, then block), limits of pf
- Prerequisites: chapters @risks, @planning-firewalls, @setting-up-pf, @running-pf, @vpn, @wifi, @host-firewalls
- Exercise: Build five zones and two institute anchors in the lab, assume a stolen student account and prove with nmap what can be reached from there; then switch off one firewall and check whether connections survive
- Figures: campus-zones.svg shows zones and allowed ways, because as text they can no longer be taken in; anchors.svg shows who looks after which part of the rule set; attack-path.svg shows the way of the case study and the points where a separation cuts it
- Pages: 34

### Hardening Servers (Server härten)
- File: chapters/hardening-servers/content/hardening-servers.md
- Learning goal: The reader can harden a server by a checklist and measure the improvement.
- Contents: Attack surface, updates, least privilege, `doas` and `sudo`, multi-factor authentication, SSH configuration, check with Lynis, host firewall on servers with `nft` and `firewall-cmd`, share with group permissions (Samba), what is special about each system, configuration as text, changes with a way back
- Prerequisites: chapters @host-firewalls, @workplaces, @keys-and-certificates, @setting-up-pf
- Exercise: Run Lynis before and after hardening and justify the differences; allow only SSH from the LAN on `guest` with nftables and measure from two zones
- Figures: attack-surface.svg compares a system before and after, because the effect of many small steps cannot be seen otherwise
- Pages: 12

### Confining Services and Containers (Dienste und Container einsperren)
- File: chapters/confining-services/content/confining-services.md
- Learning goal: The reader can confine a service and a container so that an intruder inside can do little, and can check whether both still work and from where they can be reached.
- Contents: Four fences around a service; pledge and unveil; switches of systemd on nginx; Podman made tight, without administrator rights because of race conditions in runc, six rules, a container as a service; Docker, Podman and the host firewall; the Proxmox host
- Prerequisites: chapters @lab, @setting-up-pf, @hardening-servers
- Exercise: Put a fence around nginx and go too far on purpose, tighten Juice Shop, publish a port without an address
- Figures: four-fences.svg shows where a fence takes hold; path-to-the-container.svg shows why ufw does not see the container
- Pages: 13

### Scripts of Your Own That Give Nothing Away (Eigene Skripte, die nichts verraten)
- File: chapters/own-scripts/content/own-scripts.md
- Learning goal: The reader can run scripts of their own that give no secrets away and stand behind a fence.
- Contents: Places for secrets; stopping at errors; race conditions with `mktemp` and `flock`; code from others and from AI, checksums; script, service and timer
- Prerequisites: chapters @lab, @hardening-servers, @confining-services
- Exercise: Read the inherited script, write it anew, break it, eavesdrop on it
- Figures: path-of-the-secret.svg shows where a secret becomes visible on its way
- Pages: 8

### Backups That Nobody Can Delete (Datensicherung, die niemand löschen kann)
- File: chapters/server-backup/content/server-backup.md
- Learning goal: The reader can build a backup that an intruder on the server cannot delete, and can prove the restore.
- Contents: Fetch instead of deliver, account with a single read-only command (`rrsync`), versions with `restic`, second copy with `rest-server` (append only), restoring a whole server, databases, whole machines with `vzdump`
- Prerequisites: chapters @lab, @office-backup, @keys-and-certificates, @setting-up-pf, @hardening-servers
- Exercise: Build the backup between `web`, `vault` and `offsite`, destroy data, restore it, and try in vain to delete the second copy
- Figures: backup-path.svg shows who logs in where and which ways do not exist
- Pages: 13

### Central Login and Administrator Accounts (Zentrale Anmeldung und Administratorkonten)
- File: chapters/central-login/content/central-login.md
- Learning goal: The reader can manage accounts centrally and split administrator accounts so that a hijacked workplace does not open the whole network.
- Contents: Directory service, LDAP, Kerberos, Active Directory, Entra ID; tier model; domain with Samba, joining with an account of its own, login by group; SSH keys as a gap; emergency account, backup of the domain, alarms; a domain that was taken over: rebuild it or change the krbtgt key; Proxmox with personal accounts; LAPS
- Prerequisites: chapters @lab, @cryptography, @hardening-servers, @server-backup
- Exercise: Build a domain with two computers, prove that wrong logins are refused, block an account effectively in spite of its SSH key, survive the outage
- Figures: tiers.svg shows which account may log in on which tier
- Pages: 13

### Monitoring and Detecting (Überwachen und erkennen)
- File: chapters/monitoring/content/monitoring.md
- Learning goal: The reader can collect logs centrally and write an alarm rule that demonstrably fires.
- Contents: What is worth logging, `syslogd`, event viewer, unified log of macOS; detecting attacks in the network (Suricata, Zeek) and on hosts (Wazuh, SIEM); decoys; normal state, false alarms, the way from the alarm to a person, alarms for a failed backup and new administrators, daily report; time synchronization, retention and automatic deletion on the collection point
- Prerequisites: chapters @traffic-analysis, @nmap, @running-pf, @hardening-servers, @server-backup, @central-login
- Exercise: Set up a rule for port scans, trigger it with nmap, and adjust the threshold until daily traffic causes no more alarms
- Figures: log-paths.svg shows the way from the device to the alarm; sensor-position.svg compares sensors in front of and behind the firewall
- Pages: 24

### Vulnerabilities and Advisories (Schwachstellen und Warnmeldungen)
- File: chapters/vulnerabilities/content/vulnerabilities.md
- Learning goal: The reader can read an advisory and give reasons for acting now, later or not at all.
- Contents: CVE, CVSS and its limits, exploited vulnerabilities (KEV, EPSS), what the words in an advisory mean (buffer overflow, use after free, race condition), OpenBSD errata, warnings of the BSI, vendor notes, sources of news, databases of vulnerabilities and incidents, vulnerability scan with Greenbone, false alarms, update plan
- Prerequisites: chapters @risks, @common-attacks, @nmap, @hardening-servers
- Exercise: Scan a lab machine, confirm or refute three findings by hand and order them by risk
- Figures: decision.svg leads from the advisory to the measure, because several conditions work together; buffer-overflow.svg, use-after-free.svg and race.svg show what happens in memory and in time, because words alone do not
- Pages: 16

### Rented Servers in the Cloud (Gemietete Server in der Cloud)
- File: chapters/rented-servers/content/rented-servers.md
- Learning goal: The reader can order a rented server already hardened and protect the account behind it.
- Contents: Who is responsible; account; firewall of the provider and your own, incoming and outgoing; cloud-init; metadata service, also closed for containers; what is left open
- Prerequisites: chapters @office-cloud, @keys-and-certificates, @planning-firewalls, @hardening-servers
- Exercise: A machine sets itself up with cloud-init; block the metadata service
- Figures: provider-firewall.svg shows both firewalls on the way to the server
- Pages: 8

### Kubernetes: Many Containers, One Cluster (Kubernetes: viele Container, ein Cluster)
- File: chapters/kubernetes/content/kubernetes.md
- Learning goal: The reader can decide whether Kubernetes is needed, and can define in a small cluster which service may call which, what a container may do, and who operates the cluster.
- Contents: Terms, effort and benefit; K3s on one computer without internet; NetworkPolicy and how it silently does nothing; service mesh with certificates; Pod Security Standards; roles, service accounts, secrets; images, updates, logs and backup; five questions for a provider
- Prerequisites: chapters @lab, @keys-and-certificates, @planning-firewalls, @hardening-servers
- Exercise: Measure an open cluster, load rules, have a pod with too many rights refused, query rights
- Figures: four-borders.svg shows where network, certificate, pod level and roles take hold, because they are easily confused
- Pages: 16

### Web Applications and OWASP (Webanwendungen und OWASP)
- File: chapters/owasp/content/owasp.md
- Learning goal: The reader can assign a web application to the ten OWASP risks and name a countermeasure for each.
- Contents: What OWASP is; all ten categories of the Top 10:2025 (A01 Broken Access Control, A02 Security Misconfiguration, A03 Software Supply Chain Failures, A04 Cryptographic Failures, A05 Injection, A06 Insecure Design, A07 Authentication Failures, A08 Software or Data Integrity Failures, A09 Security Logging and Alerting Failures, A10 Mishandling of Exceptional Conditions); prevention with the Cheat Sheets; testing with the Web Security Testing Guide 4.2; requirements from ASVS 5.0.0; ZAP; two clicks at the same time; questions to a vendor, IS web check
- Prerequisites: chapters @lab, @cryptography, @traffic-analysis, @monitoring
- Exercise: Test the deliberately vulnerable application OWASP Juice Shop with ZAP as a Podman container in the lab, assign two findings to a category and look for their traces in the log; let two clicks meet on one voucher
- Figures: request-path.svg shows a web request from the browser to the database and where each of the ten risks arises
- Pages: 25

### Untrusted Input and Cookies (Fremde Eingaben und Cookies)
- File: chapters/untrusted-input/content/untrusted-input.md
- Learning goal: The reader can say for every input where it could become a command and which protection belongs there, and can check the cookies of an application.
- Contents: Written for administrators. Validate, encode, sanitize; all attacks at a glance, traces in the log, what can be done without the source code; for every receiver what happens, the trace and the question to the vendor: SQL and NoSQL, command line, templates, XML and stored objects, logs, mails, LDAP, spreadsheets and AI models (prompt injection); cookies and sessions with safe settings; XSS and content security policy; CSRF, clickjacking, open redirect; SSRF, path traversal, uploaded files
- Prerequisites: chapters @lab, @owasp
- Exercise: Secure an unprotected test page in the lab one protection at a time and predict every effect, then look at the cookies of Juice Shop
- Figures: receivers.svg assigns attack and protection to every receiver; csrf.svg shows why the cookie alone proves nothing; ssrf.svg shows the two barriers one behind the other
- Pages: 19

### The Assistant That Acts by Itself (Der Assistent, der selbst handelt)
- File: chapters/ai-agents/content/ai-agents.md
- Learning goal: The reader can decide what an AI agent may do, and can prove that a planted order gets it nowhere.
- Contents: From chat to agent; private data, foreign text and a way out; limits instead of requests; confirmation and log; the assistant in the office; the coding agent and MCP servers
- Prerequisites: chapters @lab, @confining-services, @own-scripts, @untrusted-input
- Exercise: An obedient agent sends a secret; take away a tool, ask a person, put up a fence
- Figures: agent-loop.svg shows where the limits belong; three-properties.svg shows what must not come together
- Pages: 11

### The Web Proxy as a Doorkeeper (Der Webproxy als Türsteher)
- File: chapters/web-proxy/content/web-proxy.md
- Learning goal: The reader can put a web proxy in front of a web application that cannot be changed, so that it limits requests, asks for a login first and checks attack patterns and files, and can decide whether the office should open its outgoing traffic.
- Contents: Two conditions for a doorkeeper; nginx with limits and its own header lines; what the proxy adds to the answers (HSTS, `nosniff`, `frame-ancestors`, Content Security Policy as a report, flags for the cookie); OpenID Connect with OAuth2 Proxy and Dex; Coraza with CRS in four steps; uploads with ClamAV; opening TLS with Squid, benefit, damage and rules
- Prerequisites: chapters @lab, @keys-and-certificates, @confining-services, @owasp, @untrusted-input; 4 GB of memory
- Exercise: Put Juice Shop behind the proxy, close the way around it, forge a header line, false alarm and exception, check files, open outgoing TLS and leave out the bank
- Figures: stations.svg shows the order and the blocked way around; opening-tls.svg shows where the text lies open, because that is the price
- Pages: 22

### A Shop That Does Not Know Its Customers (Ein Shop, der seine Kunden nicht kennt)
- File: chapters/online-shop/content/online-shop.md
- Learning goal: The reader can divide an online shop so that a break-in at the shop reveals little.
- Contents: Who knows what; answers instead of data; an identifier for every purpose; course of an order; network; model of the customer registry; limits; guest orders, retention, PCI DSS; three steps for small shops
- Prerequisites: chapters @data-protection, @lab, @keys-and-certificates, @planning-firewalls, @untrusted-input
- Exercise: Build the model, take over the shop, delete customers
- Figures: knowledge.svg shows which part knows what about a customer
- Pages: 12

### Simulating Attacks in the Lab (Angriffe im Labor simulieren)
- File: chapters/simulating-attacks/content/simulating-attacks.md
- Learning goal: The reader can plan a test, set its limits and give evidence whether protection and detection work.
- Contents: Written without instructions for breaking in. Penetration test and attack simulation, test plan, scope and stop criteria, MITRE ATT&CK as a map; four scenarios with detection, defense and proof: password guessing, known vulnerability, movement between zones, data exfiltration; test report
- Prerequisites: chapters @lab, @nmap, @running-pf, @hardening-servers, @monitoring, @vulnerabilities
- Exercise: Check whether an attempt to connect from the DMZ to the LAN is blocked and reported, repair the first missing link and check again
- Figures: attack-chain.svg assigns detection and defense to every step of an attack, because gaps stand out at once
- Pages: 24

### Responding and Improving (Reagieren und verbessern)
- File: chapters/responding/content/responding.md
- Learning goal: The reader can act in the right order after an incident and has a yearly plan.
- Contents: Event or incident, with the outage of .de in May 2026; recognize the incident, save the traces, contain it, preserve evidence, recover, evaluate; emergency rule set in a section of its own; reporting under the BSI Act; recurring checks for servers and firewall
- Prerequisites: chapters @emergency, @running-pf, @hardening-servers, @central-login, @monitoring
- Exercise: Play an incident at the table; write an emergency rule set and load it in the lab
- Figures: steps.svg shows steps and responsibilities side by side, because both are needed at once in an emergency
- Pages: 8

### Glossary (Glossar)
- File: chapters/glossary/content/glossary.md
- Learning goal: The reader can explain every term in one sentence and find its place in the book.
- Contents: All terms of the book with their German names, explanation and chapter
- Prerequisites: none
- Exercise: Self-test with twenty pairs of terms that are easy to confuse, ordered by part, for example vulnerability and risk
- Figures: none, because a list of terms gets no clearer with one
- Pages: 16

**Estimated total: 750 pages**, for information only.

## 2. Coverage of the required items

| Required item | Chapter |
|---|---|
| Important terms explained in the text | @risks, @network-and-command-line, @cryptography, @planning-firewalls (basics), otherwise at first use |
| Glossary | @glossary |
| Basic knowledge for everyday life | @nothing-to-steal, @one-password, @urgent-mail, @photos-gone, @your-computer, @your-phone, @pinboard, @what-others-know, @helping-others, @it-happened |
| Common attacks | @common-attacks; defense in the chapters named there |
| Race conditions, use after free | @common-attacks, @owasp, @own-scripts, @vulnerabilities, @confining-services |
| AI services and AI agents | @what-others-know, @data-protection, @office-cloud, @own-scripts, @untrusted-input, @ai-agents |
| A lab cut off from the real network | @lab |
| Tools: analysis | @traffic-analysis, @nmap, @vulnerabilities |
| Tools: monitoring | @running-pf, @monitoring |
| Tools: attack simulation | @owasp |
| nmap | @nmap; used in @planning-firewalls to @university-network and in @monitoring |
| Checking a firewall from outside | @setting-up-pf, @running-pf, @host-firewalls, @university-network |
| OWASP | @owasp |
| Untrusted input, injection, XSS, CSRF, SSRF, cookies | @untrusted-input, overview in @owasp and @common-attacks |
| Security objectives, protection requirement, protection classes | @risks, @accounts-and-people (protection classes), @university-network |
| Grundschutz++, NIS-2 | @requirements |
| Data protection: GDPR, BDSG, DSK, impact assessment | @what-others-know (your own rights), @data-protection, @requirements (impact assessment), @one-analysis (joint analysis, Standard Data Protection Model); duties to report in @emergency and @responding |
| TLS client certificates, GPG, YubiKey | @cryptography, @keys-and-certificates |
| Firewall: concepts and planning | @planning-firewalls, @university-network |
| Firewall: setup | @setting-up-pf, @university-network |
| Firewall: operation | @running-pf, @university-network |
| Firewall: command line | @setting-up-pf, @running-pf, @university-network (OpenBSD), @host-firewalls (Linux, Windows, macOS), @hardening-servers (servers) |
| Backup | @photos-gone (at home), @office-backup and @office-cloud (office), @server-backup (servers) |
| Workplaces, phones, email | @workplaces, @office-email |
| Systems without updates | @workplaces |
| Archive, disposal of devices | @accounts-and-people, @data-protection (periods) |
| Cloud services | @photos-gone (at home), @office-cloud (office, audit reports) |
| Where to start, policy and roles, emergency, fallback operation | @it-happened (at home), @first-week and @emergency (office), @responding (servers) |
| Central login | @central-login |
| Network zones, who may start a connection, OT | @planning-firewalls, @wifi, @monitoring, @university-network |
| The same rules with nftables | @setting-up-pf, @running-pf, @vpn, @university-network, @online-shop, @responding; @hardening-servers (servers) |
| DNSSEC, filters against ads and tracking | @your-phone, @what-others-know, @wifi, @keys-and-certificates, @setting-up-pf |
| Email transport, choosing and changing the provider | @what-others-know, @office-email, @keys-and-certificates, @office-cloud |
| Alternatives from the EU | @what-others-know, @office-cloud |
| People who join, move and leave; at home and on the road | @accounts-and-people, @office-cloud |
| Visitors, keys, rooms | @visitors-and-providers, @university-network |
| Service providers and remote maintenance | @visitors-and-providers, @vpn |
| Phone calls over the internet | @wifi |
| Switches and other network devices | @university-network |
| Hardening servers, changes with a way back | @hardening-servers |
| Confining services and containers | @confining-services |
| Kubernetes | @kubernetes |
| Which service may call which | @keys-and-certificates, @kubernetes |
| Scripts without secrets, code from others | @own-scripts |
| Rented servers | @rented-servers |
| Web proxy: limits, login, web application firewall, scanned files, outgoing traffic | @web-proxy |
| An online shop that knows little about its customers | @online-shop, short version in @office-cloud |
| Decoys | @monitoring |
| Penetration test and attack simulation | @simulating-attacks, ordering one in @permission |
| VPN | @vpn, @university-network |
| Wi-Fi | @pinboard (at home), @wifi, @setting-up-pf (guests), @university-network |
| Complex networks (university) | @university-network |
| Command line for Linux, Windows, macOS | @network-and-command-line, @host-firewalls, @workplaces, @hardening-servers |
| SVG diagrams | @nothing-to-steal to @responding |

## 3. Decisions

Decided by Ralf:

1. **Length:** no page limit. Chapters @risks to @running-pf came first, because they alone already make a usable book.
2. **Advisories (CVE, OpenBSD errata, BSI):** a chapter of their own, @vulnerabilities.
3. **pf on macOS:** only in comparison, `socketfilterfw` comes first.
4. **Lab platform:** Proxmox VE for virtual machines, Podman for containers.
5. **Limits of the topic:** chapter @responding, VPN and Wi-Fi belong to the book. Mobile devices are in @your-phone and @workplaces, the cloud is in @office-cloud. Servers at a cloud provider are in @rented-servers.
6. **Order:** first risks, law and data protection, then technology. That holds for each part: part II starts with one chapter on the order of the work, @first-week, and then @risks to @data-protection, part III with @requirements, @one-analysis and @lab.
7. **Large networks:** a chapter of their own, @university-network, instead of a longer chapter @host-firewalls.
8. **Address:** "you", in German "du".
9. **Grundschutz:** Grundschutz++ is the main version, the old Kompendium is only put into context.
10. **Data protection:** a chapter of its own, @data-protection, before technology; the impact assessment in chapter @requirements, the Standard Data Protection Model in chapter @one-analysis.
11. **Three parts:** beginners, small office, administration. Only part III needs the lab. The examples in part II play in the office network 192.168.10.0/24.
12. **Two editions:** English is the main language, German follows (decision 42). Commands, files and machine names are the same in both.
13. **Germany and the EU:** the English edition keeps BSI, GDPR, BDSG and German criminal law, and explains them in English. A short box says what readers in other countries should look up at home.
14. **Attacks:** explained as far as the defense needs it, without instructions for breaking in.
15. **nftables:** a box beside each pf example, for Debian and Alpine. pf stays the main text. Alpine is the Linux counterpart to OpenBSD, and Debian is shown too. Chapter @confining-services explains how OpenBSD is developed and confined, and how to do the same yourself on Linux.
16. **Zones:** eight zones for a small office, a ninth for staff and finance. Fewer are fine to begin with.
17. **Kubernetes:** a chapter of its own, with a small cluster in the lab.
18. **Art of Coding:** the other book is linked for depth, with one or two links per chapter. Everything needed is explained here.
19. **Docs and prompts follow every change (29 December 2026):** after a new idea or a change, README, contents, plan and prompts are updated in the same pull request. `CLAUDE.md` lists the files.
20. **The look of both books (29 December 2026):** tables have full borders, and the marks beside code are colored labels, as in *Art of Coding*. The marks name machine, operating system and framework, as Ralf asked on 28 December 2026.
21. **Every reference is a link (30 December 2026):** chapters, sections, figures, parts, steps, rules, sources and glossary terms can be clicked in all formats, in both books. The build makes the links and stops at a reference that leads nowhere.
22. **Both books follow the same rules (31 December 2026):** what is decided for one book about how it is written holds for the other one too. The decisions for *Art of Coding* are in section 3 of [its plan](https://github.com/rbe/software-development-book/blob/main/prompts/plan.md). Where the two differ, the difference is put to Ralf.
23. **Title (29 December 2026):** "IT Security in Germany".
24. **Model chapter (28 December 2026):** @risks, with the marks and table borders Ralf asked for, is the model for the others.
25. **Code in a repository of its own (28 December 2026):** all code of the book is in [security-book-examples](https://github.com/rbe/security-book-examples). It is generated from the chapters with `make export`, which also removes what is no longer in the book, and changes arrive there as pull requests. [The README](../README.md#change-a-chapter-or-a-program) describes the whole way from a changed chapter to both merged pull requests, under the same six headings as the one of *Art of Coding* (1 January 2027). Both books use the same Make targets, and the name and help line of a target say clearly what it does (1 January 2027): `make code` generates the programs, `make export` brings the repository up to date. Nothing has to be deleted by hand.
26. **Tests in the repository (28 December 2026):** every chapter whose setup can be tested has its scripts in its folder.
27. **Prompts (23 December 2026):** the book can be made again with the prompts in this repository. Only the latest version of each is kept.
28. **Build (23 December 2026):** all tools run in a Podman container on the latest LTS release of Linux, without snapshots.
29. **English names of technical terms (24 December 2026):** texts and figures show them, because readers know the OSI layers, for example, by these names.
30. **Common attacks (24 December 2026):** a chapter of their own, @common-attacks, with text and a diagram for each.
31. **One risk analysis (23 December 2026):** data protection and IT security look at the same data with different questions and share one list of measures, in chapter @one-analysis. The work with the Standard Data Protection Model is shown there step by step.
32. **Online shop (28 December 2026):** a design chapter of its own in part III, with a second example company.
33. **Web proxy (28 December 2026):** it scans uploads and the outgoing traffic of the staff, with an exercise and the data protection side.
34. **What was not checked is said openly (22 December 2026):** no lawyer reviewed the legal parts, and the YubiKey commands were only compared with the manuals.
35. **Nothing is marked as skippable (31 December 2026):** every topic counts, as in *Art of Coding*. This replaces the notes "You can skip this on a first reading" of 23 December 2026. The section on using a YubiKey in @keys-and-certificates says that it needs a device.
36. **Glossary of a part (24 December 2026):** the PDF of a single part ends with an unnumbered glossary of its own terms.
37. **Publication (22 December 2026):** private use first, maybe published later. All repositories of both books are public since 1 January 2027, so their links lead somewhere for every reader.

38. **Long files in pieces (31 December 2026):** a program or a configuration is shown in pieces of about 15 lines, each with an explanation, as in *Art of Coding*. Blocks of a different kind have text between them.
39. **File name in the mark (31 December 2026):** the mark beside a block that belongs to a file shows its name.
40. **License of the code (31 December 2026):** `security-book-examples` has the MIT license, like the examples of *Art of Coding*.
41. **English first, then the translation (31 December 2026):** the book is updated regularly. Every change is made in the English edition first, and the German one is updated from it afterwards.
42. **English only for now (31 December 2026):** the German edition is paused. [The German edition](../README.md#the-german-edition) in the README is the one place that says why, where the old texts are and how it starts again.
43. **Review of 31 December 2026:** all points of the review are carried out: corrections, a complete path through the lab, new topics, a new order of the chapters. On the same day, Ralf also had all points of a second review carried out, the one of the tests and tools: shared helpers for the tests, checks of the lab and the topics in `make check`, and an export that removes old files.

Chosen while writing. The book follows them, and Ralf can still change them:

44. **English name first in German** only for the seven OSI layers and the ten OWASP categories. Everywhere else, the German term leads.
45. **Links between parts:** in the PDF of a single part, a link to another part opens the chapter on GitHub.
46. **Link of the file name:** the name in the mark leads to the file in `security-book-examples`.
47. **Retention in the office:** the backup keeps every version for 90 days and one per month for a year. An archive is separate from it and holds what the law wants for longer. Servers and security logs stay at 90 days.
48. **Split chapters:** @first-week, @office-email, @accounts-and-people, @one-analysis and @helping-others came out of the review of 31 December 2026. DNSSEC and DANE for mail are in @keys-and-certificates, memory errors in @vulnerabilities, VLANs and guest rules for an office in @setting-up-pf.
49. **Addresses:** the link to the branch office has a network of its own, 10.10.42.0/24, and the branch is 10.30.10.0/24, outside the network of the university.
50. **Files for the lab:** they come into the template with a clone of `security-book-examples`, never through a shared folder or the clipboard.

Open:

- **License of the text:** neither book has one.

## 4. Tools

All versions are checked while the chapter is written.

| Tool | Group | Purpose | Systems | License | Chapter |
|---|---|---|---|---|---|
| K3s, kubectl | Lab | Kubernetes in one program | Linux | Apache 2.0 | @kubernetes |
| Istio | Lab | Service mesh: certificates between services | Kubernetes | Apache 2.0 | @kubernetes |
| cloud-init | Lab | Set up a new server from one file | Linux | Apache 2.0 or GPLv3 | @rented-servers |
| nmap | Analysis | Find hosts, ports, services | Linux, Windows, macOS, OpenBSD | NPSL | @nmap |
| tcpdump | Analysis | Capture on the command line | Linux, macOS, OpenBSD | BSD | @traffic-analysis |
| Wireshark, tshark | Analysis | Evaluate captures | Linux, Windows, macOS | GPL | @traffic-analysis |
| Lynis | Analysis | Check system hardening | Linux, macOS, OpenBSD [CHECK] | GPL | @hardening-servers |
| Greenbone Community Edition | Analysis | Look for vulnerabilities | Linux [CHECK] | [CHECK] | @vulnerabilities |
| OpenSSL | Analysis | Check certificates and TLS, your own certificate authority | all four; on OpenBSD LibreSSL [CHECK] | [CHECK] | @cryptography, @keys-and-certificates |
| ndiff | Analysis | Compare two scans | as nmap | as nmap | @nmap |
| dig | Analysis | Query DNS: SPF, DMARC, DS, TLSA | Linux, macOS, OpenBSD | MPL 2.0 (BIND) | @office-email, @keys-and-certificates, @setting-up-pf |
| debsecan | Analysis | List known vulnerabilities of installed packages | Debian | GPL | @vulnerabilities |
| jq | Analysis | Query the catalog of Grundschutz++ | Linux, Windows, macOS, OpenBSD | MIT | @requirements |
| ShellCheck | Analysis | Find mistakes in shell scripts | Linux, Windows, macOS, OpenBSD | GPLv3 | @own-scripts |
| signify | Cryptography | Check signed downloads | OpenBSD; Linux as a package | ISC | @cryptography, @keys-and-certificates |
| OpenSSH | Cryptography | Remote access with keys | all four | BSD | @keys-and-certificates, @hardening-servers |
| acme-client | Cryptography | Get and renew certificates | OpenBSD | ISC | @keys-and-certificates |
| GnuPG (gpg) | Cryptography | Encrypt and sign files and mails | Linux, Windows (Gpg4win), macOS, OpenBSD | GPL | @cryptography |
| ykman | Cryptography | Set up a YubiKey | [CHECK] | [CHECK] | @keys-and-certificates |
| restic, rest-server | Backup | Encrypted versions, a second copy that can only be added to | Linux, Windows, macOS, OpenBSD; here Debian | BSD | @office-backup, @server-backup |
| rsync, rrsync | Backup | Fetch files with an account that can only read | Linux | GPLv3 | @server-backup |
| vzdump | Backup | Back up whole virtual machines | Proxmox VE | Part of Proxmox VE | @server-backup |
| LAPS | Login | A different administrator password on every computer | Windows | Part of Windows | @central-login |
| Samba | Login | Domain controller, shares | Linux | GPL | @hardening-servers, @central-login |
| pflog, pflogd | Monitoring | Record the decisions of pf | OpenBSD | [CHECK] | @running-pf |
| syslogd | Monitoring | Collect logs | OpenBSD; Linux with variants [CHECK] | [CHECK] | @monitoring |
| rsyslog | Monitoring | Collect logs in one place | Linux | GPLv3, LGPLv3 and Apache 2.0 | @monitoring |
| OpenSMTPD | Monitoring | Deliver the mail with the alarm | OpenBSD, Linux | ISC | @monitoring |
| Suricata | Monitoring | Detect attacks in network traffic | [CHECK] | [CHECK] | @monitoring |
| Zeek | Monitoring | Log network traffic as events | [CHECK] | BSD | @monitoring |
| Wazuh | Monitoring | Monitor hosts, evaluate alarms | Agents: Linux, Windows, macOS [CHECK] | GPLv2 [CHECK] | @monitoring |
| ZAP | Attack simulation | Test web applications | Linux, Windows, macOS [CHECK] | Apache 2.0 [CHECK] | @owasp |
| OWASP Juice Shop | Attack simulation | Vulnerable practice application | [CHECK] | [CHECK] | @owasp |
| pf, pfctl | Firewall | Packet filter, main example | OpenBSD; differently on FreeBSD, macOS | [CHECK] | @setting-up-pf, @running-pf |
| unbound | DNS | Name server that validates DNSSEC and blocks names | OpenBSD | BSD | @setting-up-pf |
| nginx | Web | Web server and web proxy | Linux | BSD | @keys-and-certificates, @confining-services, @web-proxy |
| OAuth2 Proxy, Dex | Web | Login in front of an application | Linux | MIT, Apache 2.0 | @web-proxy |
| Coraza with CRS | Web | Web application firewall | Linux | Apache 2.0 | @web-proxy |
| ClamAV | Web | Scan files for malware | Linux | GPLv2 | @web-proxy |
| Squid | Web | Proxy for outgoing traffic | Linux | GPL | @web-proxy |
| systemd-analyze | Confinement | Show which limits a service has | Linux | Part of systemd | @confining-services |
| pledge, unveil | Confinement | Programs that confine themselves | OpenBSD | Part of OpenBSD | @confining-services |
| ufw | Firewall | Control the packet filter | Linux | [CHECK] | @host-firewalls |
| nft, firewall-cmd | Firewall | Control the packet filter | Linux | [CHECK] | @hardening-servers |
| New-NetFirewallRule, netsh advfirewall | Firewall | Control the Windows firewall | Windows | Part of Windows | @host-firewalls |
| socketfilterfw | Firewall | Control the Application Firewall | macOS | Part of macOS | @host-firewalls |
| wg, ifconfig | VPN | WireGuard tunnel | OpenBSD; clients for Linux, Windows, macOS [CHECK] | [CHECK] | @vpn |
| iked, ikectl | VPN | IPsec with IKEv2 | OpenBSD | [CHECK] | @vpn |
| Proxmox VE | Lab | Virtual machines and lab networks | a server of your own (x86-64; Arm only on selected server hardware) | [CHECK] | @lab |
| Podman | Lab | Vulnerable practice applications as containers | Linux | [CHECK] | @lab, @owasp |
