# Understanding Common Attacks

**Learning goal:** After this chapter you can explain the most common attacks on people, accounts, networks and programs, name their signs, and find the measure that stops each of them.

**Prerequisites:** Chapters @risks, @network-and-command-line and @cryptography. Your own computer and your own router are enough for the exercise.

> **Tested with:** This chapter explains how attacks work so that you can recognize them and fend them off. It contains no instructions for carrying them out. The outputs in sections @attacks-on-the-path and @attacks-on-programs come from our own trials on Linux.

## Eleven boxes

A large customer sends the planning office a questionnaire. "Are you protected against the following attacks?" Below it are eleven words, from phishing and brute force to zero-day, each with one box for "yes" and one for "no".

Jonas ticks "yes" eleven times. After all, the office has a firewall. Over lunch, the boss asks what a buffer overflow is and what the firewall does about it. Jonas does not know. In the afternoon, he goes through the list again and writes one sentence for each word: what happens, and what stops it here? After an hour there are four ticks at "yes" and three at "no", and four boxes are empty, because the question cannot be answered that way.

This chapter is meant for that hour. It puts the most common attacks side by side and says the same about each of them: how it works, how you notice it, what protects you, and where in the book the defense is. You do not have to remember everything. Come back when you meet one of the words in a news item or a questionnaire.

## Five places where attacks begin

The many names can be sorted by a single question: *what is being outsmarted?*

![Five points of attack between a person and a server: person, account, path, program and availability, with the matching attacks below](../images/points-of-attack.svg)

*Figure: A person signs in, the data travels through the network, a program processes it. At every station, a different group of attacks begins.*

| Place | The attacker makes use of | Section |
|---|---|---|
| **Person** | trust, hurry, helpfulness | @attacks-on-people |
| **Account** | weak or reused passwords | @attacks-on-accounts |
| **Path** | the fact that in a network, anybody can pose as somebody else | @attacks-on-the-path |
| **Program** | mistakes in processing input | @attacks-on-programs |
| **Availability** | the fact that every line and every computer has limits | @attacks-on-availability |

A firewall works mainly on the path. It decides who may talk to whom at all. It lets an allowed connection through, even if a stolen password is being typed in at the other end.

### The same attacks in the OSI model

The technical attacks can also be sorted by the layers from section @how-computers-talk-to-each-other. That helps in choosing the defense, because a measure sees only its own layer and those below it.

| OSI layer | Attacks | What helps there |
|---|---|---|
| 7 to 5: **Application**, Presentation, Session | Injection, XSS, DNS spoofing, brute force, expensive requests | Updates, checked input, second factor, web proxy |
| 4: **Transport** | Half-open connections (SYN flood, a form of DoS) | Packet filter with connection limits |
| 3: **Network** | Forged sender addresses, a full line (DDoS) | Packet filter, provider |
| 2: **Data Link** | ARP spoofing, fake Wi-Fi | Separate networks on the same switch (VLAN, chapter @university-network), protective functions in the switch, signing in to the network (802.1X, in the same chapter) |
| 1: **Physical** | Pulled cable, jammed radio | Locked cabinet, second line |

It is not always clear where an attack belongs. A buffer overflow can be in any program that processes data from the network, including the part of the operating system that speaks TCP or Wi-Fi. And phishing is missing from the table because it hits the person. The model has no layer for people.

### Which place gives way most often?

That changes. In 2026, Verizon's annual report DBIR (Data Breach Investigations Report) for the first time named exploited vulnerabilities as the most frequent way in, with 31 percent of the breaches examined. In the years before, stolen credentials were in front [1, 3]. You cannot tell from such numbers what will hit *your* network. But they show that you cannot limit yourself to one of the five places.

## Attacks on people

Whoever gets a person to open the door does not need a tool. This kind of persuasion is called **social engineering**. It uses qualities that are welcome in everyday life: helpfulness, trust, respect for superiors [2].

### Phishing

In **phishing**, a message or website poses as somebody you trust in order to get at your credentials. The occasion is almost always urgent: the mailbox is full, the parcel is stuck, the account is about to be blocked.

![A phishing attack in four steps, from the message to the misuse of the account](../images/phishing.svg)

*Figure: The fake site passes the input on to the real one at once. The victim often really ends up in their mailbox and notices nothing.*

The channel changes, the trick stays the same:

| Name | Channel | Example |
|---|---|---|
| Phishing | Email to many | "Your mailbox is full" |
| Spear phishing | Email to one particular person | Mentions a real project, looked up on the website beforehand |
| Smishing | Text message or messenger | "Your parcel could not be delivered" |
| Vishing | Phone call | "This is IT, we just need your code for a moment" |
| Quishing | QR code on a letter, a notice or a parking meter | The code leads to a fake site, and the phone shows hardly any of the address |
| CEO fraud | Email or call in the name of the management | "Please transfer today, confidential" |

**How you notice it:** The address in the address bar is a different one. The password manager does not offer a password, because it compares the name of the site and is not impressed by logos. On the other side, sign-ins from unusual countries stand out.

**What protects you:** A security key or passkey signs only for the real website (section @yubikey-keys-you-can-touch). The password manager helps for the same reason. Against CEO fraud, the callback rule in section @email-technology-and-one-rule-for-people helps. That section also covers filters and forged senders.

### Malware and extortion

**Malware** is any program that works against the will of the owner. It gets in as an attachment, as a download, through a vulnerability or with a colleague's account. The most expensive kind is **ransomware**. It encrypts data and demands money for the key. In the DBIR 2026, it appeared in 48 percent of the breaches [3].

![Five steps of a ransomware attack: getting in, spreading, copying, deleting the backup, encrypting](../images/ransomware.svg)

*Figure: The encryption is the last step. Before it there are often days in which the attack can be noticed and stopped.*

Many groups copy the data before they encrypt it, and threaten to publish it as well. A backup then saves the business, but not the confidentiality.

A more recent trick is called **ClickFix**. A website claims that something is broken, or that you have to prove you are human. To do that, you are supposed to press a key combination and paste something. What you paste is a command that the site has put on your clipboard beforehand, and you start the malware yourself. Because a person enters the command, the attack slips past some automatic protection [4]. The rule against it is short: *no genuine website asks you to paste a command.*

**How you notice it:** The virus protection raises an alarm or is suddenly switched off. A computer talks to unknown destinations at night. Many files change within a short time.

**What protects you:** Users without administrator rights, narrow write permissions on the shared drive and blocked macros (chapter @workplaces), separate zones (chapter @planning-firewalls), and a backup that the attacker cannot delete (chapter @office-backup).

## Attacks on accounts

With a valid password, a break-in is an ordinary sign-in. Attackers get one in three ways without asking anybody.

![Three patterns side by side: many passwords for one account, one password for many accounts, stolen pairs on another website](../images/password-attacks.svg)

*Figure: The same sign-in page, three patterns. A lockout after ten failed attempts stops only the one on the left.*

- **Brute force** means what it says. A program tries passwords one after the other. Mostly it starts with lists of popular passwords, because going through all combinations takes longer.
- **Password spraying** turns that around: *one* common password, tried on *many* accounts. Each account sees only one failed attempt, and no lockout takes effect.
- **Credential stuffing** does not guess at all. It uses pairs of name and password that were stolen from *another* service, and tries them on yours [5]. It works exactly when somebody has used a password twice.

### At the door or at home

Whether trying out passwords works depends on *where* it happens. On a sign-in page, you set the pace. But if the attacker has stolen the database with the hashes (section @storing-passwords) or recorded a Wi-Fi sign-in with WPA2 (section @protecting-the-radio-link), they calculate on their own devices, and nobody slows them down. For a password of eight lower case letters and digits, there are 36⁸ possibilities, about 2.8 trillion:

| Where is it tried? | Assumed speed | Time for all possibilities |
|---|---|---|
| On the sign-in page, with a brake | 10 attempts per minute | about 540,000 years |
| Stolen hash, fast method | 10 billion per second | just under 5 minutes |
| Stolen hash, slow method | 1,000 per second | about 90 years |

With every additional character, it takes 36 times as long. That is why length beats special characters. The table holds only for random passwords: `summer26` is found by every program that starts with words and years.

**How you notice it:** With brute force, by many failed attempts on one account. With spraying, by single failed attempts on many accounts. With credential stuffing, you see many unknown user names and the occasional success among them.

**What protects you:** A second factor, against all three patterns at once. OWASP calls it by far the best defense [5]. A separate password for every service comes on top. SSH is best set up to accept no passwords at all (section @ssh-remote-access-with-a-key). You build the brake for too many connections in section @acting-tables-and-limits, and the alarm in chapter @monitoring.

## Attacks on the path

In the man-in-the-middle attack from section @tls-how-does-the-browser-know-who-it-is-talking-to, somebody sits between two sides and pretends to each of them to be the other. They can read along and change things.

![At the top the direct connection people imagine, at the bottom the detour through the attacker, with the result with and without a checked certificate](../images/mitm.svg)

*Figure: The attacker needs two things: a place in the middle and a victim who does not check the other side.*

Chapter @cryptography left open how the attacker *gets* into the middle. There are three common ways. All of them rest on computers believing a piece of information that they do not check.

### ARP spoofing: the wrong house number in your own network

Within a network, a computer needs a neighbor's hardware address to go with its IP address. So it calls out to everybody: "Who has 192.168.10.1?" The protocol for this is called **ARP** (Address Resolution Protocol). Whoever answers is believed, because ARP knows no signatures. In **ARP spoofing**, the attacker answers without being asked: "I am 192.168.10.1."

![On the left the correct assignment to the router, on the right the forged answer that directs the traffic to the attacker](../images/arp-spoofing.svg)

*Figure: A single wrong assignment is enough, and all traffic to the internet takes the detour.*

For this, the attacker has to be *in the same network* already, for example as a guest in the Wi-Fi or on a computer they have taken over. It does not work across a firewall, because ARP never leaves its own network.

**How you notice it:** The hardware address of the gateway changes although nobody has replaced a device. Or two IP addresses suddenly have the same one. You can look it up with one command, on Linux with this one, on Windows and macOS with `arp -a`:

```console {on="Debian 13"}
$ ip neigh show 192.168.10.1
192.168.10.1 dev ens18 lladdr 3c:37:12:5a:0e:91 REACHABLE
```

**What protects you:** Encryption that checks the other side makes the place in the middle worthless. Zones keep strangers out of the network of the workplaces (chapters @planning-firewalls and @wifi). Larger switches can discard false answers. The functions are called *DHCP snooping* and *dynamic ARP inspection* [6]. DHCP (Dynamic Host Configuration Protocol) hands out the addresses in many networks and tells every computer its gateway. These answers can be forged too.

### DNS spoofing: the wrong phone book

DNS translates names into addresses. In **DNS spoofing**, the computer gets a wrong translation and goes to the wrong address without suspecting anything. The address bar shows the *right* name all the while.

![Three places where the answer to a DNS question can be falsified: the setting in the router, the answer on its way, the entry at the registrar of the domain](../images/dns-spoofing.svg)

*Figure: The question is harmless, the answer can be falsified in three places.*

- **The setting has been changed.** Whoever gets into the router enters a DNS server of their own there. A password left as the factory set it is enough for that.
- **The answer is forged.** The name server accepts the first answer that fits its question. Forgers have to be faster and hit the ID number and the port, among other things. That is why name servers choose both at random [7].
- **The entry itself is wrong,** because somebody has taken over the account at the registrar of the domain. Then *everybody* gets the wrong information (section @accounts-outside-the-house).

**How you notice it:** By a certificate warning on a site that was fine yesterday. Two different name servers give different answers. That alone proves nothing yet, because large providers distribute their visitors on purpose.

**What protects you:** The certificate exposes the swindle, because in the first two cases the attacker normally cannot get one for the right name. In the third case they can: whoever controls the domain can have a valid one issued. A second factor for the domain account helps against that. **DNSSEC** (DNS Security Extensions) adds digital signatures to DNS, so that a name server that checks them recognizes a forgery on the way. Both sides have to have it set up. Section @email-technology-and-one-rule-for-people shows how you sign your domain, section @from-the-lab-to-the-real-line how your own name server checks.

### The fake access point

By radio it is easiest. The attacker sets up a Wi-Fi with a well-known name (evil twin), and devices often connect by themselves.

![Two Wi-Fi networks with the same name, the laptop chooses the attacker's stronger signal](../images/evil-twin.svg)

*Figure: A network name is not an ID card. The device sees the same name twice and takes the stronger signal.*

**How you notice it and what protects you** is in section @attacks-understand-notice-prevent. When you are out and about: in somebody else's Wi-Fi, HTTPS protects you if you take warnings seriously, or a VPN into the office does (section @into-the-office-from-outside).

> **Remember:** You cannot prevent somebody from sitting in the middle. You can make sure that it does them no good: encrypt *and* check the other side.

## Attacks on programs

A program expects a certain input and gets a different one. If it handles that wrongly, it does things that nobody intended. Buffer overflow and injection are varieties of this one mistake. Use after free and the race condition are about time: something was right a moment ago and no longer is.

### Buffer overflow

A program puts input into an area of memory with a fixed size, the buffer. In a **buffer overflow**, the input is longer than the space, and the program does not check that. The rest overwrites whatever is behind it in memory.

![Memory as a row of boxes: at the top the name fits, at the bottom it overflows and overwrites the guard value and the return address](../images/buffer-overflow.svg)

*Figure: Like a form with eight boxes, where somebody simply writes on into the next field. That field says where the program is to continue.*

Behind it is data with which the program controls itself, for example the address at which it will continue in a moment. Mostly it crashes when an overflow happens. An attacker chooses the input in such a way that it does *not* crash, but runs commands of their choice. They then work with the rights of the program. In this way, a vulnerability in a network service becomes a way in from outside, without any password at all.

This mainly affects programs in C and C++, where the program has to look after the limits itself. Here is the mistake in one line, with the correction below it:

```c {on="C"}
char name[8];

strcpy(name, input);                           /* wrong: copies without a limit */
snprintf(name, sizeof name, "%s", input);      /* right: stops in time */
```

Today's compilers put a random guard value (stack canary) behind the buffer and check it before the return. If it has changed, the program would rather stop than obey the attacker. A trial with the wrong code and a name that is too long ends like this:

```console {on="Debian 13, GCC"}
$ ./greeting Jonas
Hello Jonas
$ ./greeting Jonas-from-the-planning-office
*** stack smashing detected ***: terminated
```

The mistake is still there, but instead of a break-in there is only a crash. Languages such as Python, Java, Go and Rust normally check the limits by themselves. Even so, the problem has not disappeared: in the list of the 25 most dangerous weaknesses of 2025, writing outside the limits is in 5th place, and three kinds of buffer overflow follow in 11th, 14th and 16th place [8].

**How you notice it:** A service crashes repeatedly, or it starts a command line, which it never does otherwise. Security advisories say "buffer overflow", "out-of-bounds write" or "memory corruption".

**What protects you:** You do not repair the mistake yourself, the maker does. Your means are updates (chapter @vulnerabilities), few services that can be reached, and services without administrator rights (chapter @hardening-servers). The choice of system counts too: OpenBSD switches on guard values, random memory addresses (address space layout randomization, ASLR) and the separation of writable and executable memory (W^X, "write xor execute") from the start [9].

### Use after free

A program borrows a piece of memory, gives it back and later looks at the old address again. By then, something else may lie there. This mistake is called **use after free**. It works like a hotel key that nobody asked for at checkout: the room goes to the next guest, and the old key still opens it.

![Three states of one place in memory: the role guest moves in, the place is given back, the text of a stranger moves in, and the old address still leads there](../images/use-after-free.svg)

*Figure: The address stays the same, the guest changes. The program believes it is reading the role, and it reads what somebody else has put there.*

It becomes an attack when the attacker decides who moves in next. In this example, the program remembers the role of a user, and after signing out it stores a text from outside:

```c {on="C"}
char *role = malloc(16);
strcpy(role, "guest");
free(role);                          /* signed out, the memory is given back */

char *note = malloc(16);
strcpy(note, "admin");               /* a text that a stranger has typed in */

printf("role: %s\n", role);          /* wrong: the old address */
```

Built and started, it prints:

```console {on="Debian 13, GCC"}
$ ./role
role: admin
```

Nothing crashed, and no limit was crossed. That is why the guard value from the previous section notices nothing. For developers, there are testing tools that report such an access while the program runs. In languages that manage memory by themselves, such as Python, Java and Go, the mistake normally cannot happen. Rust refuses it when the program is built, except in parts marked as `unsafe`.

In the list just mentioned, use after free is in 7th place. If you count only the vulnerabilities on it that are known to be exploited, it is in 2nd place, ahead of writing outside the limits [12]. Browsers and kernels are affected often, because they are large, written in C and C++, and process foreign data all the time.

**How you notice it:** Hardly at all, sometimes by a crash. Advisories say "use after free" or, more generally, "memory corruption".

**What protects you:** The same as with the buffer overflow, the update first of all. Restart the program afterwards, because a browser that has been open for three weeks is still the old one. Programmers find both mistakes in small programs to try out, with the tools that notice them, in the chapter ["Memory: where the data lives"](https://github.com/rbe/software-development-book/blob/main/chapters/memory/content/memory.md) of *Art of Coding*, our book on software development.

### Input that turns into commands

Web applications put commands together from input. If the program does not separate the two cleanly, it reads the input as part of the command.

![On the left, input arrives at the database as a command, on the right, a comment arrives as program code in the browsers of other visitors](../images/injection.svg)

*Figure: The same mistake, two victims. On the left the operator's database obeys, on the right a visitor's browser.*

- In an *injection*, somebody enters a piece of a database command into a search field, mostly in SQL (Structured Query Language), the language of many databases, and the database runs it. That way, other people's data can be read or changed.
- In *cross-site scripting* (XSS), somebody leaves program code behind, for example in a comment. It runs in the browser of everybody who opens the page later, and acts there in their name.

Two relatives do not slip in a command, but a request. With *CSRF* (cross-site request forgery), another website makes use of the fact that you are signed in to an application at the moment. With *SSRF* (server-side request forgery), a server fetches an internal address for the attacker.

Injection and XSS lead the list just mentioned, XSS in 1st place and SQL injection in 2nd [8].

**How you notice it:** Error messages from the database appear on the website. The web server's log contains requests with quotation marks and command words.

**What protects you:** Passing commands and data separately, and making output harmless. Chapters @owasp and @untrusted-input show both with examples. If you only use finished applications, updates are your means.

### Faster than the check

A program checks something and then acts on the answer. In between, a moment passes. If somebody changes the situation in this moment, the check was right and the act is wrong. This is a **race condition**: the result depends on who is faster. The special case "checked, then changed, then used" is called TOCTOU (time of check to time of use).

![Two clicks on the same voucher: both ask before either of them has redeemed it, both get a yes, and the voucher is used twice](../images/race.svg)

*Figure: Every single step is correct. The mistake is in the gap between asking and redeeming.*

| Where | Checked | Done | What gets in between |
|---|---|---|---|
| Web shop (section @the-ten-risks) | Is the voucher unused? | Redeem it | a second click |
| Script (section @errors-that-simply-carry-on) | Is the name in `/tmp` free? | Write the file | somebody else's file with this name |
| Container (section @tightening-containers) | Is this the harmless file? | Mount it | a link to another file |

**How you notice it:** Something happened twice that may happen only once, and nobody can repeat it. In a test by one person, it almost never shows. Advisories say "race condition" or "TOCTOU".

**What protects you:** For finished programs, the update. For your own, checking and acting in one step that nobody can get into. Sections @the-ten-risks and @errors-that-simply-carry-on show one example each.

### Zero-day: the vulnerability without a fix

A **zero-day vulnerability** is exploited before there is a fix (patch). The maker had zero days. So the name describes a point in time. Any kind of mistake can be behind it, a buffer overflow too.

![Timeline: a vulnerability comes into being, is exploited, a fix appears, the fix is installed. Before the fix it is a zero-day, after it a homemade gap](../images/zero-day.svg)

*Figure: The maker decides how long the yellow part is, you decide how long the red one is.*

Zero-day sounds like the worst that can happen. In most networks, the red part is the larger problem. As soon as a fix appears, attackers can read up on what it repairs and search for everybody who has not installed it yet. Of the vulnerabilities known to be exploited, the organizations in the DBIR 2026 had completely fixed only 26 percent. The median time until the complete fix was 43 days [3].

**How you notice it:** Not by the vulnerability itself, because nobody knows it. What can stand out are the consequences: new processes, new accounts, unusual connections to the outside (chapter @monitoring).

**What protects you:** In the yellow part, everything that does not require knowing the vulnerability. A service that cannot be reached cannot be attacked. A web server in the DMZ that may not get into the LAN limits the damage (chapter @planning-firewalls). In the red part, the update plan from chapter @vulnerabilities helps.

### The detour through the supplier

Instead of attacking a hundred companies, it is enough to change the program that all hundred of them use. In an attack on the *supply chain*, the malicious code arrives with an update, a program component or through a service provider's remote access.

![A changed component reaches many customers through the maker and the normal update](../images/supply-chain.svg)

*Figure: The update is genuine, the sender is right, and so is the signature. What was changed is the program before that.*

A well-known case is `xz`, a small program for compressing data that is part of many Linux systems. In March 2024 it was noticed that malicious code was hidden in the project's packages from version 5.6.0 on [10]. It was discovered before it reached the stable release of Debian.

**How you notice it:** Mostly from the news or from the maker. That is why you have to know which programs run in your network.

**What protects you:** An inventory (chapter @nmap), few programs, only sources that you trust, and service providers (chapter @visitors-and-providers) who may get in only where they work. There is more about it in section @the-ten-risks.

## Attacks on availability

In a **denial of service** (DoS), nobody wants to get in. The attacker makes sure that nobody else gets in any more either. If the load comes from many computers at once, the attack is called **DDoS** (distributed denial of service). The computers mostly belong to people who suspect nothing: badly secured cameras, routers and PCs that somebody has taken over and linked together into a **botnet**.

![An attacker controls a botnet whose requests fill the line, so that the customer can no longer reach the server](../images/ddos.svg)

*Figure: The bottleneck is the line. What the firewall behind it discards has already used up the space.*

| What is overloaded? | How? | Who can help? |
|---|---|---|
| The line | Sheer amount of data | Only the provider *in front of* your line |
| Firewall or operating system | Very many half-open connections | You, with connection limits and current software |
| The application | Few but expensive requests, for example a search through everything | You, with a cache and limits per visitor |

One variety uses other people's servers as amplifiers (amplification attack). The attacker sends small requests with *your* sender address to open DNS servers, and their much larger answers hit you. That works with UDP, because it does not set up a connection first. So also make sure that your own name server answers only your own network and that your firewall lets no forged senders out (chapter @setting-up-pf). Then at least you are not part of the problem.

**How you notice it:** From outside, nothing can be reached, the line is full, and the server itself may be bored. Check the harmless reasons first: an excavator, a fault at the provider, a mention on television.

**What protects you:** Preparation. Ask your provider what they do in an attack and whom you can call at night. With an overloaded line, it does not work without them [11]. The website of a small office belongs with a hosting company that already has such filters. For an office without public services of its own, DDoS is a small risk.

## Attacks rarely come alone

The eleven words in the questionnaire sound like eleven separate dangers. In real incidents, one follows the other. The attack on the Berliner Hochschule für Technik, a university of applied sciences in Berlin, which chapter @university-network retells, began with a captured account. Then came default passwords, then the same password on three servers, and at the end there was the ransomware. No step was ingenious in itself.

For you, that has a good side. You do not have to stop every attack at the first place. A few measures work against many names on the list:

| Measure | Works against | Chapter |
|---|---|---|
| Second factor, best of all a security key | Phishing, brute force, spraying, credential stuffing | @cryptography, @office-cloud |
| Updates according to plan | Buffer overflow, use after free, injection and XSS in finished programs, almost everything after the day of the fix | @vulnerabilities |
| Encryption that checks the other side | Man-in-the-middle, ARP and DNS spoofing, fake Wi-Fi | @cryptography, @wifi |
| Zones and few open services | Spreading, zero-day, ARP spoofing by guests | @planning-firewalls to @running-pf, @university-network |
| Few rights | Malware, extortion, consequences of every vulnerability | @workplaces, @hardening-servers, @central-login |
| Separate backup | Extortion, defects and mishaps too | @office-backup, @server-backup |
| Callback rule | CEO fraud, false account numbers | @workplaces |
| Agreement with the provider | DDoS | @attacks-on-availability |

At the end of the afternoon, Jonas sends the questionnaire back. The empty boxes now hold a sentence, for zero-day for example: "We cannot prevent them. The web server is in a zone of its own and cannot reach the office network." The customer calls and asks whether they may use this wording themselves.

## Exercise: The list for your network

**Part A: Which attack is this? (20 minutes).** Assign an attack to each case, name the security objective from section @what-to-protect-the-security-objectives that is violated, and one measure that would have stopped the attack.

1. In one night, one sign-in fails on each of 180 accounts. On one account it succeeds.
2. In the hotel Wi-Fi, the browser warns about the mail provider's certificate. At home, this warning never appeared.
3. The web shop has been unreachable for an hour. The server has hardly anything to do.
4. A website asked a colleague to press the keys Windows and R "for verification" and paste something. Since then, the virus protection has been off.
5. Since yesterday, a service on the server has been crashing every few minutes. Two weeks ago, the maker published an update: "fixes out-of-bounds write".
6. Somebody is reading Mira's mail. Her password was long and random, but the same as in a forum that was hacked in the spring.
7. This morning, the maker of your browser published an update: "Use after free when displaying pages. We know that this is being exploited."

**Part B: Who is my gateway? (15 minutes).** You record the normal state by which you would recognize ARP spoofing. First find out the address of your router with question 2 from section @four-questions-four-systems. Write down which two values have to be equal. Then ask for the hardware address that your computer has remembered. Put the address in place of `ROUTER`:

| System | Command |
|---|---|
| Linux | `ping -c 1 ROUTER`, then `ip neigh show ROUTER` |
| Windows | `ping -n 1 ROUTER`, then `arp -a ROUTER` |
| macOS | `ping -c 1 ROUTER`, then `arp -n ROUTER` |

The right address is mostly on the router's label or in its web interface, often under *Network* or *Overview*. Keep both values, with the date.

**Part C: Used more than once? (20 minutes).** Take the five accounts that matter most to you, the mailbox first. Does each of them have its own password and a second factor? Many password managers report reused and leaked passwords by themselves. Change whatever stands out.

**Part D: Your list (45 minutes).** Fill in this table for your network. A measure counts only with evidence and a date:

```text
| Attack            | Where here? | What stops it?  | Evidence, date  | Signs     |
|-------------------|-------------|-----------------|-----------------|-----------|
| Phishing          |             |                 |                 |           |
| Extortion         |             |                 |                 |           |
| Password attacks  |             |                 |                 |           |
| Man-in-the-middle |             |                 |                 |           |
| Vulnerabilities   |             |                 |                 |           |
| Supply chain      |             |                 |                 |           |
| DDoS              |             |                 |                 |           |
```

Carry the empty fields over as risks into your list from chapter @risks.

<details>
<summary>Hints</summary>

**Part A:**

1. Password spraying. Confidentiality is violated as soon as the one sign-in succeeds. A second factor would have been enough.
2. Presumably somebody in the middle, for example a fake access point. Some hotels also intercept connections just for their own sign-in page. In both cases: stop, do not click it away. Confidentiality and integrity are threatened.
3. It could be a DDoS attack on the line. A fault at the provider looks exactly the same. Availability is violated. Only somebody in front of your line can stop it.
4. ClickFix. The virus protection being off suggests that malware is running, so all the security objectives are affected. The computer has to be taken off the network. The rule never to paste a command from a website would have stopped it, and an account without administrator rights limits the damage.
5. Possibly somebody is trying to exploit a memory error and has failed so far. With the update, it would no longer be an issue. It is *not* a zero-day, because the fix has been there for two weeks.
6. Credential stuffing. Length does not help if the password is stolen elsewhere. Confidentiality is violated. A separate password for every service or a second factor would have prevented it.
7. A memory error, and until this morning a zero-day. A prepared website is enough to run foreign commands with the rights of the browser, so all the security objectives are threatened. Before the update, only few rights would have limited the damage. Now the update stops it, but only after the browser has been restarted.

**Part B:** The remembered address has to be one of those that belong to the router. Many routers have several, one each for cable, Wi-Fi and the internet connection, and they often differ only in the last digit. If the value is completely different, check whether a second device is in between, for example a Wi-Fi repeater. Look at the label and not only in the web interface. If somebody really is in the middle, then over the network you may be asking exactly the one you distrust.

**Part D:** In the planning office, the field "Evidence, date" would stay empty in several lines. At this point in the book, that is to be expected. If a field contains only "firewall", check it with special care: which of the five places from figure @points-of-attack does it cover?

</details>

### How to check your solution

- In part A, you named the attack, the security objective and a measure for every case before you looked them up.
- The hardware address of your gateway is in your records with a date and matches the one of the device.
- Your five most important accounts have different passwords and a second factor, or the missing ones are on the list with a date.
- Every measure in part D has evidence. Everything else is a risk in your list.

## Summary

- Attacks begin in five places: person, account, path, program, availability.
- Phishing fails against a sign-in that checks the name of the website.
- A second factor helps against brute force, spraying and credential stuffing. A separate password for every service takes away the basis of the third.
- ARP spoofing, DNS spoofing and fake access points put somebody in the middle. Encryption that checks the other side makes that place worthless.
- Buffer overflow and injection have the same cause: input is not checked or not separated from the command.
- Use after free and race condition are mistakes in time. Every single step looks right, so nobody finds them by just trying things out.
- Zero-day describes a point in time. More often, the damage comes from the vulnerability that has had a fix for a long time.
- Against a full line, only somebody in front of it can help.

### Review questions

1. Why does a firewall that blocks incoming connections stop neither phishing nor ransomware?
2. An account is locked after five failed attempts. Against which of the three patterns from section @attacks-on-accounts does that not help, and why?
3. Can somebody on the internet carry out ARP spoofing in your LAN?
4. The address bar shows the right name, the certificate is valid. With which kind of DNS spoofing can the site be fake all the same?
5. Today, a maker publishes the fix for a zero-day vulnerability. Does that make things safer or more dangerous for you?
6. Your firewall discards all the packets of a DDoS attack. Why can your website still not be reached?

<details>
<summary>Answers</summary>

1. Both come over allowed paths: the email is supposed to come in, and the victim sets up the connection to the fake site themselves, from the inside.
2. Against password spraying, because each account sees only one failed attempt. Credential stuffing passes under it too, because it tries only one pair per account.
3. Not directly. ARP does not leave its own network. But if they have taken over a computer in the LAN, they can do it from there.
4. If somebody has taken over the account at the registrar of the domain. Then they can change the entry and have a valid certificate issued.
5. Both. With the update, you are protected. Without it, the danger grows, because now everybody can read up on what was fixed.
6. The packets have already filled the line before the firewall sees them. There is no room left for the customers' requests.

</details>

### New terms

social engineering, malware, ransomware, ClickFix, brute force, password spraying, credential stuffing, ARP, ARP spoofing, DNS spoofing, DNSSEC, buffer overflow, use after free, race condition, zero-day, denial of service, DDoS, botnet. Short explanations are in the glossary (chapter @glossary).

### What comes next

Several attacks in this chapter give themselves away in the network traffic: by a false answer, an unusual destination, a password in plaintext. Chapter @traffic-analysis, in part @part-3, shows how to record it. Before that, you need something else: an overview of what is in your network at all. Chapter @nmap gives you that.

## Sources {-}

1. Verizon: Vulnerability exploitation top breach entry point, 2026 industry-wide DBIR finds, <https://www.verizon.com/about/news/breach-industry-wide-dbir-finds>
2. BSI: Social Engineering (in German), retrieved on December 24, 2026, <https://www.bsi.bund.de/DE/Themen/Verbraucherinnen-und-Verbraucher/Cyber-Sicherheitslage/Methoden-der-Cyber-Kriminalitaet/Social-Engineering/social-engineering_node.html>
3. Figures from the Verizon DBIR 2026 on ransomware and updates according to: Help Net Security, May 20, 2026, <https://helpnetsecurity.com/2026/05/20/verizon-2026-dbir-findings>
4. Microsoft: Think before you Click(Fix), Analyzing the ClickFix social engineering technique, August 21, 2025, <https://www.microsoft.com/en-us/security/blog/2025/08/21/think-before-you-clickfix-analyzing-the-clickfix-social-engineering-technique/>
5. OWASP: Credential Stuffing Prevention Cheat Sheet, <https://cheatsheetseries.owasp.org/cheatsheets/Credential_Stuffing_Prevention_Cheat_Sheet.html>
6. MITRE ATT&CK: T1557.002 ARP Cache Poisoning, <https://attack.mitre.org/techniques/T1557/002>
7. IETF: RFC 5452, Measures for Making DNS More Resilient against Forged Answers, January 2009, <https://datatracker.ietf.org/doc/html/rfc5452>
8. MITRE: 2025 CWE Top 25 Most Dangerous Software Weaknesses, <https://cwe.mitre.org/top25/archive/2025/2025_top25_list.html>
9. OpenBSD: Innovations, <https://www.openbsd.org/innovations.html>
10. Debian Security Tracker: CVE-2024-3094, <https://security-tracker.debian.org/tracker/CVE-2024-3094>
11. Landesamt für Sicherheit in der Informationstechnik (Bavaria): Leitfaden zur Abwehr von Distributed Denial of Service (DDoS) - Angriffen (guide to fending off DDoS attacks, in German), version 1.0, August 18, 2023, <https://lsi.bayern.de/mam/aktuelles/ddos-prevention-leitfaden_v1_0.pdf>. The BSI has an overview in German at <https://www.bsi.bund.de/DE/Themen/Unternehmen-und-Organisationen/Informationen-und-Empfehlungen/Empfehlungen-nach-Gefaehrdungen/DDoS/ddos_node.html>
12. MITRE: 2025 CWE Top 10 KEV Weaknesses, <https://cwe.mitre.org/top25/archive/2025/2025_kev_list.html>

The speeds in the table in section @attacks-on-accounts are assumed, and the times are calculated from them. The examples in the exercise are made up.
