# Glossary

**Learning goal:** After this chapter you can look up every technical term of the book and tell similar terms apart.

**Prerequisites:** none. You can turn to this chapter at any time.

Each entry names the term, a second name where there is one, the German term where it differs, and the chapter with the full explanation. You need the German term as soon as you talk to an authority, a lawyer or a colleague in Germany.

## Terms from A to Z

### 0–9

**3-2-1 rule** (3-2-1-Regel). Three copies on two kinds of storage, one of them in another place. *Chapter @office-backup*

### A

**access control** (Zugriffskontrolle). Check whether a signed-in person is allowed to do something. *Chapter @owasp*

**access point** (Zugangspunkt). Device that connects Wi-Fi clients to the wired network. *Chapter @wifi*

**Active Directory** (AD). Microsoft's directory service for Windows networks. *Chapter @central-login*

**ad filter** (Werbefilter). A name server that does not give out the addresses of advertising and tracking companies, so that apps and websites cannot load them. It is a DNS filter with a blocklist for ads. *Chapter @your-phone*

**administrator account** (Administratorkonto). An account that may install programs and change all settings of a computer. *Chapter @your-computer*

**advertising ID** (Werbe-ID). A number of a phone that lets advertising networks connect what somebody does in different apps. *Chapter @what-others-know*

**advisory** (Warnmeldung). Message about a vulnerability, the affected versions and the remedy. *Chapter @vulnerabilities*

**AI agent** (KI-Agent). Program that lets a language model choose the next step and carries it out. *Chapter @ai-agents*

**anchor** (Anker). Named part of a pf ruleset that can be loaded on its own. *Chapter @running-pf*

**anonymization** (Anonymisierung). Changing data until nobody can restore the link to a person with reasonable effort. *Chapter @data-protection*

**antispoofing**. Rules that discard packets with an impossible sender address. *Chapter @setting-up-pf*

**antivirus** (Virenschutz). A program that detects known malware and stops it. *Chapter @your-computer*

**app consent** (OAuth; App-Berechtigung). Permission for an outside program to access a mailbox or files without a password. It stays until somebody withdraws it. *Chapter @office-cloud*

**append-only** (Nur-Hinzufügen). An operating mode of a storage that accepts new data but refuses deleting and overwriting. *Chapter @server-backup*

**application-layer firewall** (Application-Layer-Firewall). Firewall that understands the content of an application and decides accordingly. *Chapter @planning-firewalls*

**ARP** (Address Resolution Protocol). Protocol with which a computer finds the hardware address for an IP address in its own network. *Chapter @common-attacks*

**ARP spoofing** (ARP cache poisoning; ARP-Spoofing). Forged ARP answers that lead the traffic in the same network through the attacker. *Chapter @common-attacks*

**asset inventory** (Bestandsverzeichnis). List of all devices and services with their purpose and the person responsible. *Chapter @nmap*

**ASVS** (Application Security Verification Standard). Verifiable security requirements by OWASP in three levels. *Chapter @owasp*

**asymmetric encryption** (Asymmetrische Verschlüsselung). Method with a public key and a private key. *Chapter @cryptography*

**attack simulation** (Angriffssimulation). Targeted imitation of a behavior set beforehand, to prove protection and detection. *Chapter @simulating-attacks*

**attack surface** (Angriffsfläche). All places where an attack could start. *Chapter @hardening-servers*

**authenticity** (Authentizität). A person, a device or a message really is what it claims to be. *Chapter @risks*

**authorization** (Autorisierung). Check of what somebody may do, after it is clear who they are. *Chapter @keys-and-certificates*

**authorization concept** (Berechtigungskonzept). Statement of which role may read or change which data. *Chapter @data-protection*

**availability** (Verfügbarkeit). Data and services can be used when they are needed. *Chapter @risks*

### B

**backport**. A fix that is carried over into an older version of a program. The version number stays almost the same. *Chapter @vulnerabilities*

**backup** (Datensicherung). A second version of data that survives the loss of the first. *Chapter @photos-gone*

**baseline** (Normalzustand). Observed usual behavior from which anything unusual stands out. *Chapter @monitoring*

**BDSG** (Federal Data Protection Act). The German Federal Data Protection Act. It supplements the GDPR for federal authorities and private bodies in Germany. *Chapter @data-protection*

**botnet** (Botnetz). Many devices that were taken over and that an attacker controls together. *Chapter @common-attacks*

**brute force**. Trying many passwords for one account or one stolen hash. *Chapter @common-attacks*

**buffer overflow** (Pufferüberlauf). An input is longer than the memory set aside for it and overwrites what lies behind. *Chapter @common-attacks*

**BYOD** (bring your own device). Staff also use their own device for work. *Chapter @workplaces*

### C

**C5** (Cloud Computing Compliance Criteria Catalogue). Criteria catalog of the BSI for cloud services. A type 2 report proves that the measures worked over a period. *Chapter @office-cloud*

**capability**. Single piece of the rights of `root` that a program can get or lose. *Chapter @confining-services*

**capture filter** (Mitschnittfilter). Determines before the recording which packets are recorded. The rest is lost. *Chapter @traffic-analysis*

**card blocking hotline** (Sperr-Notruf). The German phone number 116 116, where cards and online banking can be blocked. *Chapter @urgent-mail*

**CARP** (Common Address Redundancy Protocol). Lets several OpenBSD computers serve a common address, so that one of them may fail. *Chapter @running-pf*

**catalog of reference measures** (Referenzmaßnahmen-Katalog). Collection of the modules for the Standard Data Protection Model, for example on deleting, separating or logging. *Chapter @one-analysis*

**CEO fraud** (Chef-Betrug). Fraudsters pose as management or as a business partner and get somebody to make a payment. *Chapter @office-email*

**CERT** (Computer Emergency Response Team). Group of experts that warns about vulnerabilities and helps with incidents, in Germany for example CERT-Bund at the BSI. *Chapter @vulnerabilities*

**certificate** (Zertifikat). Signed statement that a public key belongs to a name. *Chapter @cryptography*

**certificate authority** (CA; Zertifizierungsstelle). Body that issues and signs certificates. *Chapter @cryptography*

**certificate revocation list** (CRL; Sperrliste). List of certificates that became invalid early, signed by the certificate authority. *Chapter @keys-and-certificates*

**chain** (Kette). List of rules in nftables that are checked one after the other. *Chapter @setting-up-pf*

**chain of trust** (Vertrauenskette). Series of signatures from the server certificate up to a root that is already trusted. *Chapter @cryptography*

**chargeback** (Rückbuchung). A procedure by which a bank takes back a card payment. *Chapter @it-happened*

**child account** (Kinderkonto). An account that belongs to a child and is tied to the account of a parent, who approves purchases and apps and sets limits. *Chapter @helping-others*

**ClickFix**. Trick in which a website gets you to paste and start a harmful command yourself. *Chapter @common-attacks*

**clickjacking**. A page embedded invisibly catches clicks that were meant for another button. *Chapter @untrusted-input*

**client certificate** (Client-Zertifikat). Certificate with which a device or a person identifies itself to a server. *Chapter @keys-and-certificates*

**CLOUD Act** (Clarifying Lawful Overseas Use of Data Act). US law under which providers must hand over data they control, even if it is stored in another country. *Chapter @office-cloud*

**cloud administrator account** (Verwaltungskonto). Separate account only for administration, apart from the everyday account of the same person. *Chapter @office-cloud*

**cloud storage** (Onlinespeicher). Storage space with a provider, reached over the internet. *Chapter @photos-gone*

**cloud-init**. A program that sets up a new server at its first start according to a text file supplied with it. *Chapter @rented-servers*

**cluster**. All computers that Kubernetes manages together. *Chapter @kubernetes*

**code word** (Codewort). An agreed word by which people who trust each other recognize one another on the phone. *Chapter @urgent-mail*

**command injection** (Befehlsinjektion). An input is executed on the server as part of a command on the command line. *Chapter @untrusted-input*

**confidentiality** (Vertraulichkeit). Only people who are allowed to can read the information. *Chapter @risks*

**confused deputy** (Verwirrter Stellvertreter). An authorized service carries out orders for somebody who is not authorized. *Chapter @keys-and-certificates*

**connection limit** (Verbindungsgrenze). Upper limit for simultaneous or new connections from one source. *Chapter @running-pf*

**container**. Isolated programs that share the kernel of their host. *Chapter @lab*

**containment** (Eindämmung). Measures that keep an incident from spreading. *Chapter @responding*

**content blocker** (Inhaltsblocker). A browser extension that does not even let ads and trackers load. *Chapter @what-others-know*

**Content Security Policy** (CSP). A website's instruction to the browser about which program code may run on its pages. *Chapter @untrusted-input*

**cookie**. A small piece of data that a website stores in the browser in order to recognize it. *Chapter @what-others-know*

**Core Rule Set** (CRS). Free ruleset by OWASP that supplies a web application firewall with the attack patterns. *Chapter @web-proxy*

**court payment order** (Mahnbescheid). A court's order to pay, issued without checking whether the claim is right. In Germany you have two weeks to object. *Chapter @it-happened*

**credential**. Secret that systemd puts into a folder of its own for a service at startup. Other users and services do not see it. *Chapter @own-scripts*

**credential stuffing**. Trying sign-in details that were stolen from another service. *Chapter @common-attacks*

**credit agency** (Auskunftei). A company that collects data on how people pay and passes it on to shops, banks and phone companies. The best known in Germany is SCHUFA. *Chapter @it-happened*

**cross-site scripting** (XSS; Cross-Site-Scripting). Injected program code runs in the browser of other visitors. *Chapter @owasp*

**CSRF** (cross-site request forgery, XSRF). Another website triggers a request in a signed-in user's browser that the user did not want. *Chapter @untrusted-input*

**CSRF token** (CSRF-Token). Random number in the application's own form by which it recognizes that the request comes from its page. *Chapter @untrusted-input*

**customer registry** (Kundenkartei). Here: the only system behind a shop that knows the person who belongs to an identifier. It answers questions and does not hand out whole records. *Chapter @online-shop*

**CVE** (Common Vulnerabilities and Exposures). Unique number for a known vulnerability. *Chapter @vulnerabilities*

**CVSS** (Common Vulnerability Scoring System). Score from 0 to 10 for the severity of a vulnerability, not for the risk. *Chapter @vulnerabilities*

### D

**DANE** (DNS-based Authentication of Named Entities). Entry in signed DNS that states which certificate a mail server must show. *Chapter @keys-and-certificates*

**Data Act**. EU regulation that, among other things, governs changing the cloud provider. *Chapter @office-cloud*

**data breach** (Datenleck). Data of a service that was stolen or published by mistake, often with mail addresses and passwords. *Chapter @one-password*

**data minimization** (Datenminimierung). Processing only as much data as the purpose requires. *Chapter @data-protection*

**data protection** (Datenschutz). Protecting people from the consequences that handling their data can have. *Chapter @data-protection*

**data protection by design** (privacy by design; Datenschutz durch Technikgestaltung). Duty under Art. 25 GDPR to build in the principles of data protection from the design on. Sparing default settings are part of it. *Chapter @data-protection*

**data protection impact assessment** (DPIA; Datenschutz-Folgenabschätzung). Risk analysis from the point of view of the people concerned, mandatory where the risk is likely to be high. DSFA in German. *Chapter @requirements*

**DDoS** (distributed denial of service). Overloading a service from many computers at once. *Chapter @common-attacks*

**deduplication** (Deduplizierung). Equal parts of several versions are stored only once. *Chapter @office-backup*

**default deny**. Basic rule: everything is forbidden that is not explicitly permitted. *Chapter @planning-firewalls*

**defense in depth** (Gestaffelte Verteidigung). Several independent layers of protection, so that the failure of a single one is not enough. *Chapter @risks*

**delegated administration** (Delegierte Regelpflege). Departments maintain rules of their own within limits set centrally. *Chapter @university-network*

**deletion concept** (Löschkonzept). States for each kind of data when which period begins and how the data is deleted afterwards. *Chapter @data-protection*

**denial of service** (DoS). Attack that makes a service unreachable by overload or by a crash. *Chapter @common-attacks*

**detection signature** (Signatur). Description of a known attack pattern. Not to be confused with the digital signature. *Chapter @monitoring*

**device code** (Gerätecode). Code for signing in a device without a keyboard. Fraudsters send codes of their own to get into other people's accounts. *Chapter @office-cloud*

**device encryption** (Geräteverschlüsselung). Makes the content of a device unreadable without a sign-in or a key, even if somebody removes the disk. *Chapter @your-computer*

**digital signature** (Digitale Signatur). Proof of the origin and integrity of data, made with a private key. *Chapter @cryptography*

**directory service** (Verzeichnisdienst). Keeps the accounts, groups and computers of a network in one place. *Chapter @central-login*

**display filter** (Anzeigefilter). Determines after the recording which packets are shown. Nothing is lost. *Chapter @traffic-analysis*

**DKIM** (DomainKeys Identified Mail). Digital signature of the sending domain in an email. *Chapter @office-email*

**DMARC** (Domain-based Message Authentication, Reporting and Conformance). DNS entry that tells recipients what to do with email that passes neither SPF nor DKIM. *Chapter @office-email*

**DMZ** (demilitarized zone). Separate zone for services that can be reached from outside. *Chapter @planning-firewalls*

**DNS** (Domain Name System). System that translates names into addresses. *Chapter @network-and-command-line*

**DNS filter** (DNS-Filter). Name server that gives no answer for addresses on a blocklist. *Chapter @wifi*

**DNS over TLS** (DoT). Encrypted questions to a name server. Nobody on the way can read or change them. *Chapter @wifi*

**DNS spoofing** (DNS-Spoofing). False answer to a DNS question that leads to a strange address. *Chapter @common-attacks*

**DNSSEC** (DNS Security Extensions). Extension of DNS with digital signatures, by which forged answers can be recognized. *Chapter @common-attacks*

**domain** (Domäne). All the accounts and computers that a directory service manages together. *Chapter @central-login*

**domain controller** (Domänencontroller). The server that runs the domain and checks logins. *Chapter @central-login*

**double NAT** (Doppeltes NAT). Two routers in a row that both rewrite addresses. A port from outside must be forwarded on both. *Chapter @setting-up-pf*

**DS record** (delegation signer; DS-Eintrag). Fingerprint of the key of a signed domain, kept at the level above it. *Chapter @keys-and-certificates*

**DSK** (German Data Protection Conference; Datenschutzkonferenz). Association of the German data protection authorities, federal and state. Its decisions bind only its members. *Chapter @data-protection*

**dynamic DNS** (DynDNS; Dynamisches DNS). Service that lets a name point to a connection whose address changes. *Chapter @setting-up-pf*

### E

**emergency access account** (break-glass account; Notfallkonto). Account for the case that the usual administrator accounts or the central sign-in fail. *Chapter @office-cloud*

**emergency card** (Notfallkarte). A sheet of paper with the first steps and phone numbers for an emergency. *Chapter @it-happened*

**encapsulation** (Kapselung). Each layer packs the data of the layer above into an envelope of its own. *Chapter @network-and-command-line*

**encryption at rest** (Verschlüsselung ruhender Daten). Protects stored data, for example on a stolen disk. A running system still hands it to people who are signed in. *Chapter @data-protection*

**encryption in transit** (Transportverschlüsselung). Protects data on the way between two computers, for example with TLS. At both ends it lies open. *Chapter @data-protection*

**EPSS** (Exploit Prediction Scoring System). Estimated probability that a vulnerability will be exploited in the next 30 days. *Chapter @vulnerabilities*

**errata**. Numbered fixes for a version of OpenBSD. *Chapter @vulnerabilities*

**EUVD** (European Vulnerability Database). European database for vulnerabilities, run by the agency ENISA. *Chapter @vulnerabilities*

**evidence preservation** (Beweissicherung). Capturing traces, volatile ones first, after that working only with copies. *Chapter @responding*

**evil twin** (Falscher Zugangspunkt). Strange Wi-Fi network that carries the name of a known one. Also called a fake access point. *Chapter @wifi*

**exfiltration** (Datenabfluss). Moving data out of the network without permission. *Chapter @simulating-attacks*

**exploit**. Program or input that actually takes advantage of a vulnerability. *Chapter @simulating-attacks*

### F

**factory reset** (Zurücksetzen). Returns a device to the state in which it was delivered, and erases the personal data. *Chapter @your-phone*

**fallback operation** (Notbetrieb). The most important work goes on with prepared means while the IT is down. *Chapter @emergency*

**false negative** (Übersehener Angriff). No alarm although an attack is taking place. *Chapter @monitoring*

**false positive** (Fehlalarm). An alarm although there is nothing. *Chapter @monitoring*

**FIDO2**. Open standard for signing in with key pairs. The signature is valid only for the real website and so resists phishing. *Chapter @cryptography*

**filtered port** (Gefilterter Port). Port that gives no usable answer, usually because of a firewall. *Chapter @nmap*

**fingerprint** (Fingerabdruck). Hash of a public key, with which people compare whether it is genuine. *Chapter @cryptography*

**firewall profile** (Profil). Set of rules that applies depending on the connected network, for example private or public. *Chapter @host-firewalls*

**forward proxy**. Computer through which workplaces go to the internet and which can check and block in the process. *Chapter @web-proxy*

### G

**gateway**. Computer or router that receives everything that is to leave its own network. *Chapter @network-and-command-line*

**GDPR** (General Data Protection Regulation; DSGVO). General Data Protection Regulation of the EU. It applies directly in all member states. *Chapter @data-protection*

**GPG** (GNU Privacy Guard). Free program for encrypting and signing files and email by the OpenPGP standard. *Chapter @cryptography*

**Group Policy** (Gruppenrichtlinie). Setting that a domain controller hands out to Windows computers. *Chapter @host-firewalls*

**Grundschutz++**. The BSI's method for information security (BSI Standard 300-1) with a machine-readable catalog of requirements. *Chapter @requirements*

**guest account** (Gastkonto). Entry for a person from outside in your own area at the cloud provider. *Chapter @office-cloud*

**guest network** (Gastnetz). A network of its own for visitors that leads only to the internet. *Chapter @pinboard*

### H

**hardening** (Härtung). Removing and restricting everything that a system does not need. *Chapter @hardening-servers*

**hash function** (Hashfunktion). Calculates from any data a short fingerprint that cannot be calculated back. *Chapter @cryptography*

**HMAC** (hash-based message authentication code). Check value that includes a secret key. Without the key, it can neither be computed nor compared by trying things out. *Chapter @online-shop*

**home network** (Heimnetz). The network for the devices of the people who live in a home. *Chapter @pinboard*

**hook** (Haken). Place on the path of a packet through the Linux kernel where nftables checks a chain. *Chapter @setting-up-pf*

**host discovery** (Hosterkennung). Finding out which addresses in a network answer. *Chapter @nmap*

**host-based firewall** (Host-Firewall). Firewall on the computer itself. It also protects within a zone. *Chapter @host-firewalls*

**HTTP Strict Transport Security** (HSTS). Instruction from a website that the browser may call it only over HTTPS for a certain time. *Chapter @web-proxy*

**HttpOnly**. Setting of a cookie that keeps program code on the page from reading it. *Chapter @untrusted-input*

**human in the loop** (Mensch in der Schleife). A person without whose yes a program does not carry out a step. *Chapter @ai-agents*

**hypervisor**. Software that runs virtual machines and separates them from each other. *Chapter @lab*

### I

**ICAP** (Internet Content Adaptation Protocol). Protocol by which a proxy hands content to a virus scanner. *Chapter @web-proxy*

**identity theft** (Identitätsdiebstahl). Somebody uses another person's data to pose as them, for example to order things. *Chapter @it-happened*

**IEEE 802.1X** (802.1X). Login to the network with a personal account or certificate instead of a shared password. *Chapter @university-network*

**IKEv2** (Internet Key Exchange version 2). Protocol with which IPsec partners identify themselves and agree on keys. *Chapter @vpn*

**IMEI** (International Mobile Equipment Identity). The unique serial number of a cell phone, important for the police report after a theft. *Chapter @your-phone*

**informational self-determination** (Informationelle Selbstbestimmung). The right to decide for yourself, in principle, who gets your data and for what. In Germany it is derived from the constitution. *Chapter @data-protection*

**injection**. An input is executed as part of a command instead of being treated as text. *Chapter @owasp*

**input validation** (Eingabeprüfung). Check on arrival whether an entry makes sense at all, for example only digits in an invoice number. *Chapter @untrusted-input*

**insecure design** (Unsicherer Entwurf). A mistake in the plan that clean programming cannot repair either. *Chapter @owasp*

**integrity** (Integrität). Data is complete and unchanged, or a change is noticed. *Chapter @risks*

**intrusion detection** (IDS; Angriffserkennung). Watches traffic or computers and reports what is unusual. *Chapter @monitoring*

**intrusion prevention** (IPS; Angriffsverhinderung). Sits in the way of the traffic and can interrupt it. *Chapter @monitoring*

**IP forwarding** (Paketweiterleitung). Setting that turns a computer into a router. *Chapter @setting-up-pf*

**IPsec** (Internet Protocol Security). Family of standards for encrypting and checking IP packets. *Chapter @vpn*

**IPv6** (Internet Protocol version 6). Successor of IPv4 with addresses that are 128 bits long. It needs firewall rules of its own. *Chapter @network-and-command-line*

**IS penetration test** (IS-Penetrationstest). Commissioned security test of IT systems by specialists, following the guide of the BSI. *Chapter @permission*

**IS web check** (IS-Webcheck). Security test of a web application over the internet according to the BSI's guide. *Chapter @owasp*

**isolated lab** (Isoliertes Labor). Test environment without a connection to the production network and the internet. *Chapter @lab*

**IT-Grundschutz**. The BSI's previous method, with a compendium and modules. Since October 2026 replaced step by step by Grundschutz++. *Chapter @requirements*

### J

**jump host** (Sprungrechner). The only, strictly secured way into the management zone. *Chapter @university-network*

### K

**Kerberos**. A login method with tickets that expire. The password does not travel over the network. *Chapter @central-login*

**KEV** (Known Exploited Vulnerabilities). Catalog of the American agency CISA with vulnerabilities that are known to be exploited. *Chapter @vulnerabilities*

**kill chain** (Angriffskette). Sequence of the steps of an attack. Each one is an opportunity to detect and interrupt it. *Chapter @simulating-attacks*

**krbtgt**. The account whose key signs all Kerberos tickets of a domain. Whoever has this key can write tickets for any name. *Chapter @central-login*

**Kubernetes**. Software that starts many containers on several computers, distributes them and keeps them running. *Chapter @kubernetes*

### L

**Landlock**. Protection in the Linux kernel with which a program restricts itself to certain files. *Chapter @confining-services*

**LAPS** (Local Administrator Password Solution). Gives every Windows computer an administrator password of its own that changes regularly. *Chapter @central-login*

**lateral movement** (Laterale Bewegung). An attacker works their way from one computer they took over to the next. *Chapter @host-firewalls*

**least privilege** (Minimale Rechte). Everybody gets only the rights that the task requires. *Chapter @hardening-servers*

**legacy contact** (Nachlasskontakt). A person you name at a provider who gets access to certain data of your account after your death. *Chapter @helping-others*

**lessons learned** (Nachbereitung). Evaluation of an incident with causes, tasks and dates. *Chapter @responding*

**listening service** (Lauschender Dienst). Program that waits for connections on a port. *Chapter @network-and-command-line*

**logging** (Protokollierung). Recording events on systems and in the network. *Chapter @monitoring*

**loopback**. Interface of a computer to itself, `127.0.0.1` and `::1`. *Chapter @network-and-command-line*

### M

**MAC address** (media access control address; MAC-Adresse). Hardware address of a network card. It is valid only within the same network. *Chapter @network-and-command-line*

**macro** (Makro). Name for a value in `pf.conf`, such as an interface or an address. *Chapter @setting-up-pf*

**mail forwarding** (Mail-Weiterleitung). A mailbox setting that sends every incoming mail on to another address as well. *Chapter @it-happened*

**maintenance zone** (Wartungszone). Separate part of the network from which a service provider reaches only certain systems, and only by arrangement. *Chapter @vpn*

**malware** (Schadsoftware). Program that works against the will of the owner. *Chapter @common-attacks*

**man-in-the-middle attack** (Man-in-the-Middle-Angriff). Somebody places themselves unnoticed between two sides and reads or changes their connection. *Chapter @cryptography*

**managed service provider** (MSP). Service provider that looks after the IT of its customers all the time and has access for this. *Chapter @visitors-and-providers*

**master password** (Masterpasswort). The one password that opens the password manager. *Chapter @one-password*

**metadata** (Metadaten). Details about a communication, such as who with whom, when and how much. Visible even with encryption. *Chapter @traffic-analysis*

**metadata service** (Metadatendienst). A service of the cloud provider at `169.254.169.254` that gives a server information about itself, sometimes access keys too. *Chapter @rented-servers*

**MITRE ATT&CK**. Freely accessible collection of observed attacker behavior, ordered by tactics and techniques. *Chapter @simulating-attacks*

**mobile device management** (MDM; Geräteverwaltung). Service with which a business sets rules on phones and computers and deletes work data remotely. *Chapter @workplaces*

**Model Context Protocol** (MCP). Standard by which AI assistants find tools of other programs and call them. *Chapter @ai-agents*

**MTA-STS** (Mail Transfer Agent Strict Transport Security). Rule on a website that lets mail to a domain be delivered only encrypted. *Chapter @keys-and-certificates*

**multi-factor authentication** (Mehr-Faktor-Authentisierung). Login with at least two different kinds of proof, such as knowledge and possession. *Chapter @vpn*

**mutual TLS** (mTLS; Gegenseitiges TLS). TLS connection in which both sides identify themselves with a certificate. *Chapter @keys-and-certificates*

### N

**NAS** (network attached storage). Storage device in the network that offers folders to several computers. *Chapter @office-backup*

**NAT** (network address translation). Rewriting of addresses at the border of a network. Not a substitute for firewall rules. *Chapter @planning-firewalls*

**network policy** (NetworkPolicy). Rule in Kubernetes on which pods may reach each other over the network. *Chapter @kubernetes*

**network segmentation** (Netzsegmentierung). Division of a network into zones, with controls between them. *Chapter @planning-firewalls*

**nftables**. Packet filter of the Linux kernel, controlled with `nft`. *Chapter @hardening-servers*

**NIS-2** (NIS 2 Directive). EU directive on the cybersecurity of important organizations. Germany puts it into practice in the BSI Act. *Chapter @requirements*

**Nmap Scripting Engine** (NSE). Extension of nmap with which scripts carry out further checks. *Chapter @nmap*

### O

**open redirect** (Offene Weiterleitung). A trusted address redirects to any target that somebody has written into the link. *Chapter @untrusted-input*

**OpenID Connect** (OIDC). Method by which a central login tells an application who somebody is. *Chapter @web-proxy*

**OpenPGP**. Open standard for encrypted and signed messages. The users themselves check that the keys are genuine. *Chapter @cryptography*

**origin** (Herkunft). Protocol, name and port of the page that a request comes from. The browser tells the server. *Chapter @untrusted-input*

**OS detection** (Betriebssystemerkennung). Estimating the operating system from peculiarities of its network answers. *Chapter @nmap*

**OSI model** (OSI-Modell). Division of the tasks in a network into seven layers, from Physical (1) to Application (7). *Chapter @network-and-command-line*

**output encoding** (Ausgabeumwandlung). Converts special characters so that the receiver reads them as text and not as a command. *Chapter @untrusted-input*

**OWASP** (Open Worldwide Application Security Project). Non-profit organization for the security of applications, known for the Top 10. *Chapter @owasp*

### P

**packet** (Paket). Small unit in which data travels through the network, made up of a header and content. *Chapter @traffic-analysis*

**packet capture** (Mitschnitt). Recording of network traffic for later analysis. *Chapter @traffic-analysis*

**packet filter** (Paketfilter). Firewall that decides by addresses, ports and protocols. *Chapter @planning-firewalls*

**passkey**. A key in the phone, in the computer or on a security key that replaces the password and works only on the real site. *Chapter @one-password*

**password guessing** (Passwortraten). Trying many passwords for one account or one password for many accounts. *Chapter @simulating-attacks*

**password manager** (Passwortmanager). A program that creates passwords, stores them encrypted and enters them on the right site. *Chapter @one-password*

**password spraying**. Trying one common password on many accounts, so that no lockout is triggered. *Chapter @common-attacks*

**patch management** (Updateplan). Fixed process with deadlines for installing fixes. *Chapter @vulnerabilities*

**path traversal** (Pfadausbruch). An input such as ../ leads out of the intended folder to other files. *Chapter @untrusted-input*

**PCI DSS** (Payment Card Industry Data Security Standard). The card companies' set of rules for everybody who deals with payment cards. How much of it applies depends on how the shop integrates payment. *Chapter @online-shop*

**PDU** (protocol data unit). Data unit of a layer: segment or datagram (4), packet (3), frame (2). *Chapter @network-and-command-line*

**penetration test** (Penetrationstest). Commissioned attempt to actually exploit vulnerabilities, to show how far an attacker would get. *Chapter @simulating-attacks*

**permission** (Berechtigung). What an app is allowed to use, such as the location, the camera or the contacts. *Chapter @your-phone*

**permission to test** (Testerlaubnis). Written consent of the person entitled to give it to a security test, with scope and period. *Chapter @permission*

**personal data** (Personenbezogene Daten). All information that relates to an identified or identifiable person. *Chapter @data-protection*

**pflog**. Interface and file in which pf records marked packets. *Chapter @running-pf*

**pfsync**. Keeps the state table the same between several pf firewalls. *Chapter @running-pf*

**phishing**. A message or website that poses as somebody familiar to get hold of login data or money. *Chapter @urgent-mail*

**physical access control** (Zutrittskontrolle). Controls who may enter a room or a building. *Chapter @visitors-and-providers*

**PKCE** (Proof Key for Code Exchange). Addition to OAuth: only whoever began a login can redeem its one-time code. *Chapter @web-proxy*

**pledge**. System call of OpenBSD with which a program promises what it will still do. *Chapter @confining-services*

**pod**. Smallest unit in Kubernetes: one or more containers with a common address. *Chapter @kubernetes*

**pod security standards**. Three levels that define what a pod may do on its node. *Chapter @kubernetes*

**port**. Number from 0 to 65535 that stands for a service on a computer. *Chapter @network-and-command-line*

**port forwarding** (Portweiterleitung). Passes connections to a port of the router or the firewall on to an internal computer. *Chapter @wifi*

**port scan** (Portscan). Systematically checking which ports of a computer are open. *Chapter @nmap*

**power of attorney** (Vollmacht). A signed paper that allows a person you trust to act for you. *Chapter @helping-others*

**private window** (Privates Fenster). A browser window that does not know your sign-ins and forgets everything when it is closed. It does not hide you from the website or the provider. *Chapter @nothing-to-steal*

**privilege escalation** (Rechteausweitung). Somebody gains more rights than they are entitled to. *Chapter @hardening-servers*

**processing on behalf of a controller** (Auftragsverarbeitung). A service provider processes data on instructions. This needs a contract under Art. 28 GDPR. *Chapter @data-protection*

**promiscuous mode**. Mode in which a network card also accepts packets that are not addressed to it. *Chapter @traffic-analysis*

**prompt injection**. Text that slips foreign instructions to an AI model, for example in an email that it is supposed to summarize. *Chapter @untrusted-input*

**protected management frames** (Geschützte Verwaltungsrahmen). Protection of the Wi-Fi control messages, for example against forged disconnections. *Chapter @wifi*

**protection class** (Schutzklasse). Classes 1 to 3 in DIN 66399: how thoroughly media with certain data must be destroyed. *Chapter @accounts-and-people*

**protection goal** (Gewährleistungsziel). One of the seven goals into which the Standard Data Protection Model translates the requirements of the GDPR. *Chapter @data-protection*

**protection requirement** (Schutzbedarf). Rating of how bad a violation of the security objectives would be. *Chapter @risks*

**protocol** (Protokoll). Agreement by which two computers exchange data. *Chapter @network-and-command-line*

**pseudonymization** (Pseudonymisierung). Replacing names with identifiers. With the key list, which is kept separately, the link to the person can be restored. *Chapter @data-protection*

**purpose limitation** (Zweckbindung). Data is used only for the purpose that was set before it was collected. *Chapter @data-protection*

### R

**race condition** (Wettlauf). The result depends on which of two things happens first, for example a change between checking and acting. *Chapter @common-attacks*

**RADIUS** (Remote Authentication Dial-In User Service). Protocol with which an access point or switch asks a central server whether a login is right. *Chapter @university-network*

**RAID** (redundant array of independent disks). Several disks joined together, one of which may fail. It does not replace a backup. *Chapter @office-backup*

**ransomware** (Erpressungssoftware). Malware that encrypts data and demands money for the key. *Chapter @common-attacks*

**rate limiting**. Limit on how many requests somebody may make in a period of time. *Chapter @web-proxy*

**records of processing activities** (Verzeichnis von Verarbeitungstätigkeiten). List of all processing of personal data with purpose, kinds of data, recipients and deletion periods. *Chapter @data-protection*

**recovery code** (Ersatzcode). A code on paper that works once and helps when the second proof is lost. *Chapter @one-password*

**recovery key** (Wiederherstellungsschlüssel). A long string of characters that opens an encrypted device when the sign-in no longer works. *Chapter @your-computer*

**remote access** (Fernzugang). VPN connection of a single device into the network. *Chapter @vpn*

**remote maintenance** (Fernwartung). Working on a device over the network instead of on site, often by an outside company. *Chapter @visitors-and-providers*

**residual risk** (Restrisiko). What is left after all measures and is carried knowingly. *Chapter @risks*

**restore** (Rücksicherung). Bringing data back from a backup. *Chapter @office-backup*

**reverse proxy** (Vorgeschalteter Webproxy). Accepts web requests and passes them on to internal applications. *Chapter @university-network*

**revocation certificate** (Widerrufszertifikat). Statement, prepared in advance, that declares an OpenPGP key invalid. *Chapter @cryptography*

**right of access** (Auskunft). The right to learn from a company which data it has stored about you. *Chapter @what-others-know*

**risk** (Risiko). Combination of how likely something is and how great the damage would be. *Chapter @risks*

**role-based access control** (RBAC; Rollenbasierte Zugriffskontrolle). Rights are attached to roles, and people or programs are given roles. *Chapter @kubernetes*

**rollback plan** (Rückfallplan). Prepared way back to the last state that worked. *Chapter @running-pf*

**route**. Entry that states by which way a destination network is reached. *Chapter @network-and-command-line*

**router**. A device that connects one network to another, at home the apartment to the internet. *Chapter @pinboard*

**RPO** (recovery point objective). How much work may be lost at most in an outage, measured as the time since the last backup. *Chapter @office-backup*

**RTO** (recovery time objective). How long restoring may take at most. *Chapter @office-backup*

**rule matrix** (Regelmatrix). Table that records for every zone what it may reach in every other one. *Chapter @planning-firewalls*

**ruleset** (Regelwerk). All the rules of a firewall together. *Chapter @setting-up-pf*

### S

**S/MIME**. Standard for signed and encrypted email with certificates from a certificate authority. *Chapter @cryptography*

**SAE** (Simultaneous Authentication of Equals). Sign-in method in WPA3 with which a recording does not allow offline guessing of the password. *Chapter @wifi*

**salt**. Random value that is added to a password before hashing, so that equal passwords give different hashes. *Chapter @cryptography*

**SameSite**. Setting of a cookie: does the browser send it along even if another website triggers the request? *Chapter @untrusted-input*

**sanitization** (Bereinigung). Removes everything from other people's HTML that can execute program code, and leaves harmless formatting in place. *Chapter @untrusted-input*

**SBOM** (software bill of materials). List of all the components of a piece of software. *Chapter @owasp*

**Science DMZ**. Separate area for very large research data with a few known partners. *Chapter @university-network*

**scope** (Testumfang). Statement of which systems and methods belong to a test and which do not. *Chapter @permission*

**screen lock** (Bildschirmsperre). Locks a device until a code, a finger or a face opens it. *Chapter @your-phone*

**SDM cube** (SDM-Würfel). Search aid of the Standard Data Protection Model with three sides: operations or phases, levels and protection goals. *Chapter @one-analysis*

**seccomp**. Filter in the Linux kernel that leaves a program only certain system calls. *Chapter @confining-services*

**security defaults** (Sicherheitsstandards). Switch in Microsoft 365 that requires a second factor from everybody and blocks old sign-in methods. *Chapter @office-cloud*

**security incident** (Sicherheitsvorfall). Event in which a security objective has been violated or very probably has been. *Chapter @responding*

**security key** (Sicherheitsschlüssel). Small device that keeps private keys and signs only after a touch or a PIN. *Chapter @cryptography*

**security level** (Sicherheitsstufe). Levels 1 to 7 in DIN 66399. The higher the level, the smaller the pieces of a destroyed medium must be. *Chapter @accounts-and-people*

**security misconfiguration** (Fehlkonfiguration). Insecure setup of a system that is usable in itself. *Chapter @owasp*

**security objective** (Schutzziel). Property that data or systems should have, above all confidentiality, integrity and availability. *Chapter @risks*

**service account** (Dienstkonto). Account with which a program identifies itself, not a person. *Chapter @kubernetes*

**service mesh**. Layer of proxies that encrypts and identifies connections between services and permits or refuses them. *Chapter @kubernetes*

**session** (Sitzung). The state "signed in" between browser and application, usually tied to a cookie. *Chapter @owasp*

**setgid**. Mark on a folder that makes new files take over its group. *Chapter @hardening-servers*

**shared responsibility** (Geteilte Verantwortung). The cloud provider takes care of buildings, devices and programs, the customer of settings, accounts and data. *Chapter @office-cloud*

**ShellCheck**. Program that reads shell scripts and reports typical mistakes without running them. *Chapter @own-scripts*

**shock call** (Schockanruf). A call with an invented emergency that pushes the person called into a quick payment. *Chapter @urgent-mail*

**SIEM** (Security Information and Event Management). Collects messages from many sources and links them in one place. *Chapter @monitoring*

**site-to-site VPN** (Standortkopplung). VPN connection between two networks. *Chapter @vpn*

**snapshot** (Sicherungspunkt). Frozen state of a virtual machine that you can go back to. It does not replace a backup. *Chapter @lab*

**SNI** (Server Name Indication). Name of the wanted website in the first TLS message. It can usually be read in plain text. *Chapter @cryptography*

**social engineering**. Deceiving people so that they give something away or do something. *Chapter @common-attacks*

**software supply chain** (Software-Lieferkette). All the components, tools and ways from others that an application is made of. *Chapter @owasp*

**special categories of personal data** (Besondere Kategorien personenbezogener Daten). Especially sensitive details under Art. 9 GDPR, for example on health, religion or trade union membership. Processing them is forbidden unless an exception applies. *Chapter @data-protection*

**SPF** (Sender Policy Framework). DNS entry that states which servers may send email for a domain. *Chapter @office-email*

**split tunneling** (Geteilter Tunnel). Only the traffic to your own network runs through the VPN, the rest goes directly. *Chapter @vpn*

**spoofing** (Adressfälschung). Sending packets with a false sender address. *Chapter @setting-up-pf*

**SSH key** (SSH-Schlüssel). Key pair for signing in over SSH instead of a password. *Chapter @keys-and-certificates*

**SSID** (service set identifier). Name under which a Wi-Fi network is visible. *Chapter @wifi*

**SSRF** (server-side request forgery). A server requests an address for an attacker who cannot reach it themselves. *Chapter @untrusted-input*

**Standard Data Protection Model** (SDM; Standard-Datenschutzmodell). Method of the German Data Protection Conference for deriving technical and organizational measures from legal rules. *Chapter @data-protection*

**state table** (Zustandstabelle). Register of the connections that pf has currently permitted. *Chapter @setting-up-pf*

**stateful inspection** (Zustandsverfolgung). The firewall remembers permitted connections and lets their answers through. *Chapter @planning-firewalls*

**stop criterion** (Abbruchkriterium). Event set beforehand at which a test ends immediately. *Chapter @simulating-attacks*

**symmetric encryption** (Symmetrische Verschlüsselung). Encrypting and decrypting with the same key. Fast, but the key must be handed over safely. *Chapter @cryptography*

**SYN scan** (SYN-Scan). Port scan that does not complete the TCP handshake. *Chapter @nmap*

**synchronization** (Abgleich). Keeps data the same on several devices. Deleting something therefore works everywhere. *Chapter @photos-gone*

**system call** (Systemaufruf). A program's request to the kernel to do something, for example to open a file. *Chapter @confining-services*

### T

**table** (Tabelle). List of addresses in pf that can be changed during operation. *Chapter @setting-up-pf*

**target value** (Sollwert). Defined property of a processing activity that a test can confirm or refute. Its counterpart is the measured value. *Chapter @one-analysis*

**TCP handshake** (TCP-Handshake). Three packets (SYN, SYN-ACK, ACK) with which a TCP connection begins. *Chapter @network-and-command-line*

**technical and organizational measures** (TOM). Technical and organizational measures that protect data in a way that fits the risk. *Chapter @data-protection*

**tenant** (Mandant). Closed area of one customer at a cloud provider, with its own accounts and settings. *Chapter @office-cloud*

**threat** (Bedrohung). Something that could do damage, such as a burglar, a fire or a mistake. *Chapter @risks*

**threat model** (Bedrohungsmodell). Ordered answer to the questions: what do we protect, from whom, and what can go wrong? *Chapter @risks*

**threshold analysis** (Schwellwertanalyse). Preliminary check of whether a data protection impact assessment is needed. *Chapter @requirements*

**tier model** (Ebenenmodell). Division of the computers by the damage they could cause. An account signs in only on its own tier. *Chapter @central-login*

**time synchronization** (Zeitabgleich). All systems get their time from the same source. *Chapter @monitoring*

**time-limited exception** (Ausnahme mit Ablaufdatum). Special rule that ends by itself unless there is a new reason for it. *Chapter @university-network*

**TLS** (Transport Layer Security). Protocol that encrypts connections and proves the identity of the server, for example with HTTPS. *Chapter @cryptography*

**TLS inspection**. Opening encrypted connections at a proxy in order to check the content. *Chapter @web-proxy*

**tool use** (Werkzeugaufruf). A language model names a function and its values, and the program around it calls the function. *Chapter @ai-agents*

**tunnel**. Wrapping packets in other packets for transport. *Chapter @vpn*

**two-factor authentication** (Zwei-Faktor-Anmeldung). Signing in with two different proofs, mostly a password and a phone. *Chapter @one-password*

### U

**UDP** (User Datagram Protocol). Transport protocol without a connection setup and without acknowledgment. *Chapter @network-and-command-line*

**unveil**. System call of OpenBSD with which a program names the paths it needs. *Chapter @confining-services*

**update**. A repair or improvement of a program by its maker. It often closes security gaps. *Chapter @your-computer*

**UPnP** (Universal Plug and Play). Method by which devices and programs set up a port forwarding in the router by themselves. *Chapter @wifi*

**UPS** (uninterruptible power supply; USV). A battery that keeps devices running for some minutes during a power cut. *Chapter @emergency*

**uRPF** (unicast reverse path forwarding). Check of whether the way back to the sender address leads through the same interface. *Chapter @setting-up-pf*

**use after free** (Zugriff nach Freigabe). A program uses memory that it has already given back. Something else may lie there by then. *Chapter @common-attacks*

### V

**version detection** (Versionserkennung). Finding out which program in which version stands behind an open port. *Chapter @nmap*

**virtual machine** (Virtuelle Maschine). A complete computer as software, with an operating system and a kernel of its own. *Chapter @lab*

**VLAN** (virtual LAN). Logically separate network on shared hardware. *Chapter @setting-up-pf*

**VPN** (virtual private network). Encrypted connection that links distant devices or networks over a foreign network. *Chapter @vpn*

**vulnerability** (Schwachstelle). A gap through which a threat can take effect. *Chapter @risks*

**vulnerability scan** (Schwachstellenscan). Automatic comparison of systems with known vulnerabilities. *Chapter @vulnerabilities*

### W

**web application firewall** (WAF). Filter in front of a web application that recognizes typical attack patterns. It does not repair mistakes in the application. *Chapter @owasp*

**Wi-Fi** (WLAN). A wireless network that connects devices without a cable. *Chapter @pinboard*

**WireGuard**. Lean VPN protocol with fixed, modern methods. *Chapter @vpn*

**work profile** (Arbeitsprofil). Separate area on a phone for the apps and data of work. *Chapter @workplaces*

**WPA2** (Wi-Fi Protected Access 2). Older standard for protecting Wi-Fi. Recorded sign-ins can be attacked offline. *Chapter @wifi*

**WPA3** (Wi-Fi Protected Access 3). Current standard for protecting Wi-Fi, with SAE and protected management frames. *Chapter @wifi*

### Y

**YubiKey**. Widely used security key from Yubico for FIDO2, certificates, OpenPGP and one-time codes. *Chapter @cryptography*

### Z

**zero trust**. Principle by which the place in the network creates no trust. Every access is checked. *Chapter @university-network*

**zero-day** (Zero-Day-Lücke). Vulnerability that is exploited before a fix exists. *Chapter @common-attacks*

**zone**. Part of a network whose systems need the same protection. *Chapter @planning-firewalls*

## Self-test: twenty pairs that are easy to confuse

Cover the answers and explain the difference for each pair in one or two sentences. Take the parts you have read. If you miss no more than one pair in six, you know your stuff.

**Part @part-1**

1. Synchronization and backup
2. Wi-Fi password and router password
3. Master password and passkey
4. Screen lock and device encryption

**Part @part-2**

5. Vulnerability and risk
6. Protection requirement and protection class
7. Integrity and authenticity
8. IT security and data protection
9. Encryption and hash function
10. Closed port and filtered port
11. RPO and RTO
12. Administrator account and emergency account

**Part @part-3**

13. Digital signature and detection signature
14. NAT and firewall rule
15. Network firewall and host firewall
16. Authentication and access control
17. Intrusion detection and intrusion prevention
18. False positive and false negative
19. CVE and CVSS
20. Vulnerability scan and penetration test

<details>
<summary>Answers</summary>

1. Synchronization keeps all devices the same, deletions included. A backup keeps the old state. (Chapter @photos-gone)
2. The Wi-Fi password lets a device into the network. The router password lets you change the settings, the Wi-Fi password among them. (Chapter @pinboard)
3. You remember the master password, and it opens the password manager. The passkey is a key inside the device and replaces the password of a single service. (Chapter @one-password)
4. The lock stops anyone who holds the device while it is switched on. The encryption still protects you when somebody takes out the disk. (Chapter @your-computer)
5. The vulnerability is the hole. The risk also counts how likely it is that somebody uses it, and what the damage would be. (Chapter @risks)
6. The protection requirement says how bad a violation would be. The protection class says how thoroughly the data carrier is destroyed. (Chapters @risks and @accounts-and-people)
7. Integrity: the message is unchanged. Authenticity: it really comes from the person it names. (Chapter @risks)
8. IT security protects the organization and all its data. Data protection protects the people the data is about, even from the organization itself. (Chapter @data-protection)
9. With the key, you can turn encrypted data back. A hash cannot be turned back at all. (Chapter @cryptography)
10. A closed port answers with a refusal, so the computer is there. A filtered port gives no usable answer. (Chapter @nmap)
11. RPO says how much work you may lose at most. RTO says how long the recovery may take at most. (Chapter @office-backup)
12. Somebody works with the administrator account regularly. The emergency account stays in the cupboard until the others no longer work. (Chapter @office-cloud)
13. The digital signature proves origin and integrity. The other one describes a known attack pattern. (Chapters @cryptography and @monitoring)
14. NAT rewrites addresses. The rule decides whether a connection is allowed. (Chapter @planning-firewalls)
15. The network firewall controls the traffic between zones, the host firewall also the traffic inside a zone. (Chapter @host-firewalls)
16. Authentication settles *who* somebody is. Access control settles *what* this person may do. (Chapter @owasp)
17. Detection watches and reports. Prevention stands in the way and can cut a connection, by mistake too. (Chapter @monitoring)
18. False positive: there is an alarm, but nothing is wrong. False negative: something is wrong, but there is no alarm. (Chapter @monitoring)
19. CVE is the name of a vulnerability, CVSS a rating of its severity. (Chapter @vulnerabilities)
20. The scan compares automatically with known holes. In a penetration test, people with a contract try to get as far as they can. (Chapters @vulnerabilities and @simulating-attacks)

</details>

### How to check your solution

- You explained every difference in your own words before you looked.
- For every pair you mixed up, you opened the chapter again.

## Where to go from here

Start small. A single measure that you carry out is worth more than a whole book that you read. If you do not know where to begin, restore one file from your backup today. After that, you know something important about your network that you had only hoped before.
