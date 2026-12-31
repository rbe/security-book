# Wi-Fi and Router in the Office

**Learning goal:** After this chapter you can set up a Wi-Fi with a separate guest network, switch off obsolete methods, close the router to the outside, and prove both.

**Prerequisites:** Chapters @network-and-command-line and @nmap. You need a router or access point (AP) that you may manage **yourself**, a laptop with nmap, and a phone.

> **Tested with:** The recommendations follow the sources named, as of December 2026. The names in the menus differ from maker to maker. The setup, the measurement, also the one over IPv6, and the DNS filter were not tried out on a real router for this chapter. The advice on phone calls was not tried out on a real phone system either.

## A port forwarding for emergencies

You may know the note with the Wi-Fi password in the meeting room from chapter @pinboard. Since the guest network has been running, a different one hangs there. Jonas is pleased and just wants to update the router quickly. In its interface he notices a line that he does not know: *Port sharing "Emergency", port 22, to 192.168.10.10, active.*

He asks the former service provider, who remembers at once. Four years ago, in the night before a deadline, the server had hung, and this way he could help from home. "Worked like a charm." Since then, the office server's remote access has been on the internet, day and night, protected by a single password. In the server's log, Jonas finds several thousand sign-in attempts. From the past week alone.

A small office mostly has exactly one device where everything comes together. The router provides the radio network, which reaches as far as the parking lot, and it stands between the office and the rest of the world. That gives you three tasks: protect the radio, separate what comes *behind* it, and close the way in from outside.

## Protecting the radio link

### Which method?

| Method | Assessment |
|---|---|
| Open, without a password | Everybody can read along whatever is not encrypted in some other way |
| WEP (Wired Equivalent Privacy) | Broken for many years, treat it like an open network |
| WPA (Wi-Fi Protected Access) with TKIP | Obsolete, switch it off |
| **WPA2** with AES (CCMP) | Sufficient if the password is long |
| **WPA3** | Preferable where all devices can do it |

TKIP and CCMP are the names of the encryption methods in these standards. You meet the names in the settings of the access point.

The difference between WPA2 and WPA3 is mainly in how they deal with passwords. With WPA2, an attacker can record a single sign-in and then try as many passwords as they like at home, without you noticing anything. The only thing that helps is a password that cannot be guessed. The Federal Office for Information Security (BSI) recommends at least 20 characters [1].

WPA3 uses **SAE** (Simultaneous Authentication of Equals) instead. Every attempt has to be negotiated with the access point itself. Trying passwords in silence is no longer possible. Recorded traffic cannot be decrypted later either, even if the password becomes known at some point (forward secrecy).

Many devices offer a mix of WPA2 and WPA3 (transition mode). It is a reasonable step on the way, but for the network as a whole it offers only the protection of WPA2. So keep the long password.

### Protected management frames

Besides the data, Wi-Fi devices also exchange management messages, such as "I am signing you off". In the past, these messages were not secured, and anybody could forge them. **Protected management frames** (PMF) add a proof that they are genuine. With WPA3 they are mandatory, with WPA2 you can often switch them on. Do so, provided all devices can cope with it.

### What you should switch off

- **WPS** (Wi-Fi Protected Setup), signing in at the press of a button or with a PIN. The PIN in particular can be attacked.
- **Management over Wi-Fi,** where possible. Many routers can limit their interface to devices on the cable.
- **Remote access from the internet** to the router and access point [1].
- **Obsolete modes** that are there only for devices that nobody has any more.

### What does not help

- **Hiding the name of the network.** Your devices then keep calling for it wherever they go, and so give it away all the more.
- **MAC filters.** The hardware addresses of permitted devices can be read along and imitated.
- **Lower transmitting power** as protection. With a better antenna, the network can be received from farther away than you think.

## One password for all, or a login per person?

A shared password (pre-shared key, PSK) has a design flaw: you cannot take it away from anybody again. When a person leaves, it would have to be changed on all devices. That is why it never happens.

| | One password for all | One password per person or device | Sign-in with your own account (802.1X) |
|---|---|---|---|
| Setting it up | Minutes | An hour | Server, certificates, instructions for everybody |
| Blocking a single person | Not possible | At once | At once |
| Who was it? | Unknown | Can be traced | Can be traced |
| Suitable for | Households, guests | Small office | From about twenty people |

Not all access points offer the middle column. Look for it before you next buy one, because for a small office it is often the best compromise. The right-hand column is called *WPA2-Enterprise* or *WPA3-Enterprise* in the settings, the shared password is called *Personal*. Section @wi-fi-with-a-personal-login in part @part-3 shows how it works.

If you stay with the shared password, you need a fixed occasion for changing it: whenever somebody leaves who knew it. With twelve people and a list of the devices, that takes an afternoon. Without the list it takes two weeks, because the scanner in the basement only makes itself felt when somebody needs it.

## Attacks: understand, notice, prevent

There are three attacks you should know. This is about how you notice and prevent them. You will not find instructions for carrying them out in this book, and on other people's networks they would be a criminal offense.

### The fake access point

A **fake access point** (evil twin) transmits under the same name as your Wi-Fi. Devices connect to the stronger signal, and that can be the attacker's.

- **Notice:** The name of your network (**SSID**, service set identifier) shows up with a hardware address that does not belong to your access points. Better devices report that as a "rogue AP". Unexpected certificate warnings are a sign too.
- **Prevent:** WPA3 and HTTPS or a VPN throughout. If each person signs in with their own account, the device also has to check the certificate of the other side. Then the connection is of little use to the attacker.

### The forced sign-off

Forged sign-off messages (deauthentication) throw devices out of the Wi-Fi, either to disrupt it or to drive them to a fake access point.

- **Notice:** Many devices lose the connection at the same time and repeatedly. The access point's logs show a striking number of sign-offs.
- **Prevent:** Protected management frames.

### The guessed password

- **Notice:** Hardly possible, if with WPA2 it happens outside your network. Only the unknown device in the network gives it away.
- **Prevent:** A long, random password or WPA3. In addition, compare the network regularly with the inventory from chapter @nmap.

## Separating what comes behind it

An access point can broadcast several network names at the same time. What matters is that *behind* the access point they lead into separate networks, called zones.

![Two radio networks of one access point run separately through the firewall](../images/wifi-zones.svg)

*Figure: Two radio networks, one device, two zones. The separation is made where the two paths meet, and not in the radio.*

In a router with a guest function, the access point and the firewall are in the same box. You switch on the guest network, and the router blocks the way into the office network. That is enough for many offices, as long as you check it by measuring.

If the office has several access points, both networks have to get to the router over the same cable. That is what **VLANs** (virtual LANs) are for, separate networks on a shared cable that mark every packet with a number. The access point, the switch and the router have to know the same numbers. With devices from one maker, a shared interface often does that for you. If you need more than office, guests and devices, you have arrived at a firewall of your own, and so in part @part-3: chapter @planning-firewalls begins with the plan, and the rules for a guest network on an OpenBSD firewall are in section @wi-fi-with-a-personal-login.

### Separating guests from each other

Two devices in the same Wi-Fi talk to each other directly, without touching the firewall. For guests, you do not want that. Depending on the maker, the setting is called "client isolation", "AP isolation" or "devices may not communicate with each other". Switch it on for the guest network.

### Where do the television, the printer and the thermostat go?

Devices that rarely get updates belong in a network of their own. It may get out as far as necessary, but not to the workplaces. The other way round, the workplaces may get to the printer. The router lets answers to allowed connections back in by itself. If your router cannot do a third network, the printer stays in the office network, and everything else moves to the guest network.

> **Tip:** Which devices should be kept apart? Six questions help: Can it be reached from the internet? Would a break-in there be especially bad? Does somebody else manage it? Does it no longer get updates? Does it control other devices? Do you still need it *after* a break-in, like the network storage with the backup? One yes means: if possible, not where the workplaces are. Chapter @planning-firewalls turns this into a plan with eight zones.

### The phone is a computer too

Today, phone calls go over the internet (**VoIP**, voice over IP). The phone system is a program, often in the router, and whoever has its password makes calls at your expense. This is known as toll fraud: at night and on weekends, calls go to expensive numbers abroad, and the culprits get a share of the revenue. Germany's telecommunications regulator, the Bundesnetzagentur, advises the following [8]:

- **Block expensive destinations.** Whoever never makes calls overseas blocks foreign countries and premium-rate numbers in the router or phone system. The network operator blocks number ranges free of charge, in Germany for example (0)900.
- **Separate, long passwords** for the phone system, for every extension and for the voicemail.
- **Updates** for desk phones and the door intercom too.
- **Read the bill.** If you suspect something, dispute it with the provider at once and report it to the police.

Two points from this chapter come on top. The phone system cannot be reached from outside, not even for the phone in the home office, which comes in through the VPN. And desk phones belong in the network for devices, if your router has one.

> **Remember for emergencies:** If the internet goes down, the phone is gone too. That is why there is a cell phone number on the emergency card (section @the-emergency-card).

## The router: the door to the street

The Wi-Fi is one side of the router, the internet connection is the other. In its default setting, it lets nobody in from there who has not been called. Everything that stands open was opened by somebody. There are three kinds:

- **Remote access** to the router itself. The BSI advises switching it off [1].
- **Port forwarding,** in the menu sometimes called *port sharing*. The router passes requests at a port on to a device in the office. With this service, the device is then on the internet, with every flaw it has.
- **UPnP** (Universal Plug and Play). It allows a program or device to set up a forwarding *itself*, without anybody asking you. That is convenient for game consoles, and for malware too. In an office it should be switched off, in the menu often under *independent port sharing*.

With IPv6 there are such openings too. There, every device has an address of its own that is valid everywhere, and the router only decides whether it lets requests to it through.

Go through the list of port forwardings once a year and ask the questions from section @needed-or-not about each one. The most dangerous is one for the remote control of Windows (Remote Desktop, RDP, port 3389). In an analysis by Sophos from 2021, just under a third of the attacks examined began with it. Moving the service to a different port does not help [2].

### A name server that filters

Every device asks the router for addresses, and the router passes the questions on to a name server. You decide which one in the interface, mostly under *Internet* and *DNS server*. A name server that filters, a **DNS filter**, knows lists of addresses for malware, phishing and, if you like, advertising too, and refuses to give information about them. That way, one setting protects all devices, including the television, on which nothing can be installed.

Start in the guest network, if your router allows it a name server of its own. Otherwise choose a quiet week. Clear up four things beforehand:

- **May the office use it?** DNS4EU, a service supported by the EU, is free of charge only for private individuals, for example, and excludes organizations [5]. You need a paid service or a server of your own.
- **Who reads along?** The log shows which computer called up which site and when. It can be used to monitor employees. The purpose, a short deletion period and how people are informed should be written down beforehand, an outside service also needs a contract, and if you have a works council, you ask it before you switch the filter on (chapter @data-protection).
- **What happens if it fails?** Many routers can ask the questions in encrypted form, with **DNS over TLS** (DoT). As delivered, the FRITZ!Box falls back to unencrypted questions if no encrypted server answers, and you can stop it from doing so [6]. With the fallback, the office goes on working, but readable and possibly without the filter. Without it, the internet stands still when there is a fault.
- **Who unblocks something?** Sooner or later, a list blocks a site that you need. Then somebody has to be able to unblock it within five minutes.

The filter sees only names and no content. Devices with an encrypted name server of their own ask past it: browsers with DNS over HTTPS (DoH), phones with *Private DNS*, iPhones with iCloud Private Relay. Apple describes how a network can switch Private Relay off, and the phone then tells its owner [7]. In the guest network, you leave that alone.

**The proof:** From the service's list, choose a blocked address that is harmless. Many providers have a test page for this. Query it in the office network and, as a counter-check, over the cell phone network, each time together with an ordinary address:

```console {on="Linux, macOS"}
$ dig +short testpage.filter.example
$ dig +short www.example.org
```

Blocked means: no answer, or `0.0.0.0`. If the second line stays empty too, nothing is being filtered: the name server cannot be reached.

## Into the office from outside

Somebody still has to get at the projects from home. There are better ways for that than an open door:

| Way | What is visible on the internet | Assessment |
|---|---|---|
| Port forwarding to the computer or server | The service itself | No |
| Remote support program through a provider's server | Nothing on the router | Fine for help now and then, if somebody at the computer agrees. Permanent access only with a second factor |
| Files in a cloud service | The account at the provider | Possible, the account needs a second factor (chapter @office-cloud) |
| **VPN** in the router | Only the VPN service | For a small office mostly the best choice |

A **VPN** (virtual private network) builds an encrypted tunnel from the laptop to the router. The BSI too names a VPN as an example of a secure channel across other people's networks [3]. Many routers come with one, often based on WireGuard. Five things count when you set it up:

1. **One access per device,** with a name that you recognize. If the laptop is lost, you delete exactly that one.
2. **The setup file is the key.** The router shows it as a file or QR code. Whoever has it is in. Do not send it by email, and delete it after the setup.
3. **Whoever comes through the tunnel is in the middle of the office network.** Simple routers cannot limit the access to single devices. So only devices that the office looks after get in, and no private family computer.
4. **There is mostly no second factor.** WireGuard knows only the key. That makes a locked screen and an encrypted hard disk all the more important.
5. **After the setup, the old ways disappear,** that is, every port forwarding that the tunnel replaces.

Chapter @vpn shows how a VPN works inside and how you limit the access to single services.

### Looking at what is open from outside

The router's interface shows what has been set. Whether that is true, you can see only from the street. All you need is a laptop that is connected to the cell phone network through your phone:

1. Read the public IPv4 address in the router's interface.
2. Connect the laptop to your phone's hotspot. Switch off the Wi-Fi on the phone, otherwise you are measuring from inside again after all.
3. Check your own address: `nmap -Pn -F ADDRESS`.

What you expect is that all ports are `filtered`. Every open one belongs to a port forwarding that you can justify. You do not see your VPN this way: WireGuard uses UDP and does not answer strangers at all.

> **Careful:** Check beforehand that the address really is yours. With some connections (DS-Lite, common with German cable and fiber providers), your router has no public IPv4 address of its own, and devices in the office cannot be reached from outside over IPv4 at all [4]. If the router shows no address, or a different one from a website that tells you your address, this address belongs to the provider and may be shared by many. Then do not scan it. What matters then are the openings for IPv6.

**The branch for IPv6.** With DS-Lite, or whenever your devices have IPv6 addresses, you test one computer instead of the router:

1. Choose a device in the office network that offers a service, for example the office server or a printer. Find its global IPv6 address, in the router's device list or with question 1 from section @four-questions-four-systems. It begins with a 2 or a 3. Addresses with `fe80` or `fd` are valid only inside.
2. In the office network, check that the service answers there: `nmap -6 -Pn -p 22,80,443,445 ADDRESS`. At least one port must be `open`.
3. Connect the laptop to your phone's hotspot. First the counter-check whether the cell phone network can do IPv6 at all: `nc -6 -vz -w 3 www.debian.org 443`. If that fails, take a different cell phone network.
4. Repeat the scan that you made inside. Now all ports have to be `filtered`.

If a port is `open` from outside, the router lets IPv6 requests through to this device. Look for the opening in the router, in the menu often next to the port forwardings.

## Exercise: Putting the guest network and the router to the test

**Step 1: Taking stock (15 minutes).** For your router and every access point, write down: method, length of the password, WPS on or off, age of the firmware, who knows the password. Add remote access, UPnP and every single port forwarding.

**Step 2: Setting it up (45 minutes).** Set up a guest network with its own name and its own password. On an ordinary router, that is the guest function. Devices from your inventory that have no business in the office network move over.

**Step 3: Prediction.** Before the test, write down what should be reachable from the guest network.

**Step 4: Proof (30 minutes).** Connect a laptop to the guest network and check:

| No. | Attempt from the guest network | Expectation |
|---|---|---|
| 1 | Open a website | succeeds, counter-check |
| 2 | `nmap -Pn -p 22,80,443 GATEWAY` | no management interface open |
| 3 | `nmap -sn` on the internal network | no answer |
| 4 | `nmap -Pn -p 22,80,443,445 PRINTER_OR_SERVER` | everything filtered or closed |
| 5 | `ping` to a second device in the guest network | no answer |

**Step 5: From the street (20 minutes).** First delete every port forwarding that you cannot justify. Then measure through your phone's hotspot as described in section @into-the-office-from-outside, and only your own address. If your connection has no IPv4 address of its own (DS-Lite), or if your devices have IPv6 addresses, use the branch for IPv6 there and measure one computer. As a counter-check, test a website from there, for example with `nc -vz -w 3 www.openbsd.org 443`. If that succeeds, your measuring point works.

**Step 6: The filter (20 minutes, only if you may use one).** Set up the DNS filter for the guest network or for a single device. Check a blocked and an ordinary address, before and after. Practice unblocking too.

**Step 7: Tidying up.** Change the password of the internal Wi-Fi if more people know it than work there. Put the note with the *guest details* on the pinboard. That one may hang there.

<details>
<summary>Hints</summary>

**On 2:** With many simple routers, the management interface can be reached from the guest network too. Then only the device password protects it. Look for a setting against it, and if there is none, that is a reason for a different device.

**On 3 and 4:** Check the IPv6 addresses as well. Some routers separate guests only with IPv4.

**On 5:** Many devices never answer `ping` at all. First do the counter-check that the second device answers in the *internal* network.

**On step 5:** If you find an open port for which there is no port forwarding, look under UPnP. It often also says which device opened it. If port 443 or 8443 answers, it is mostly the interface of the router itself, that is, the remote access.

</details>

### How to check your solution

- All five attempts are recorded with a date, the counter-check too.
- The internal password is at least 20 characters long and does not hang anywhere.
- WPS, UPnP and the remote access to the router are off, and so are WPA and WEP.
- From the cell phone network, nothing answers: neither the router's IPv4 address, if it has one, nor the IPv6 address of a computer in the office.
- For every remaining port forwarding, there is a purpose and a name in the inventory.

## Summary

- Wi-Fi is a cable that reaches out onto the street.
- WPA3, or WPA2 with a long password, protected management frames on, WPS off.
- You cannot take a shared password away from anybody. Change it when somebody leaves, or give everybody their own.
- The real security comes about behind the radio: separate networks for the office, guests and devices.
- Guests should not reach each other either.
- On the router, only what somebody has opened stands open. Port forwardings need a reason and a name.
- A name server that filters protects all devices at once. Its log contains data about people, so clear that up beforehand.
- From outside, the way into the office leads through a tunnel, with one access per device.

### Review questions

1. Why does a long password help more with WPA2 than changing it often?
2. A café offers open Wi-Fi. Is it safer if the password is on the menu?
3. Your guest network is set up. Why is it not enough that a website loads through it?
4. A service provider has moved the remote control of a Windows computer to port 33890 instead of 3389, "so that nobody finds it". What do you answer?
5. A laptop with VPN access is stolen on the train. What do you do on the router, and what must have been right beforehand?

<details>
<summary>Answers</summary>

1. After the recording, the attack takes place without any further connection and can take months. What matters is that the password cannot be guessed, not how old it is.
2. With WPA2, hardly. Whoever knows the password and records how the connection is set up can decrypt other people's traffic. WPA3 prevents that. In any case, rely on HTTPS or your VPN.
3. That only shows that the way out works. Whether the ways in are blocked, you have to check separately.
4. A scan of all ports finds it, and `nmap -sV` recognizes what is behind it. The access belongs behind a VPN, and the port forwarding disappears.
5. Delete the access of exactly this device. Beforehand, it must have had an access of its own, and the hard disk must have been encrypted. Otherwise the key lies open on the disk until you have blocked it.

</details>

### New terms

access point, WPA2, WPA3, SAE, protected management frames, SSID, evil twin, port forwarding, UPnP, DNS filter, DNS over TLS. Short explanations are in the glossary (chapter @glossary).

### What comes next

So far, the protection was *between* the networks. Within the office network, everybody can still talk to everybody. Chapter @host-firewalls changes that, with a firewall on every single computer.

## Sources {-}

1. BSI: Wegweiser kompakt, 8 Tipps für ein sicheres Heimnetzwerk (8 tips for a secure home network, in German), September 18, 2023, <https://www.bsi.bund.de/SharedDocs/Downloads/DE/BSI/Publikationen/Broschueren/Wegweiser_Checklisten_Flyer/Wegweiser_kompakt_Router_einrichten.pdf?__blob=publicationFile>
2. Sophos: Hindsight #2, Block public-facing Remote Desktop Protocol (RDP), with figures from the Active Adversary Playbook 2021, <https://www.sophos.com/de-de/blog/hindsight-2-block-public-facing-remote-desktop-protocol-rdp>
3. BSI: Tipps für sicheres mobiles Arbeiten (tips for secure mobile work, in German), April 14, 2021, section 7, <https://www.allianz-fuer-cybersicherheit.de/SharedDocs/Downloads/DE/BSI/Cyber-Sicherheit/Themen/empfehlung_home_office.pdf?__blob=publicationFile&v=9>
4. FRITZ!: Was ist DS-Lite und wie funktioniert es? (what DS-Lite is and how it works, in German), knowledge base document 1611, <https://fritz.com/apps/knowledge-base/FRITZ-Box-7590/1611_Was-ist-DS-Lite-und-wie-funktioniert-es?market=de-de>
5. DNS4EU: For Public, retrieved on December 28, 2026, <https://joindns4.eu/for-public>
6. FRITZ!Box 6690 Cable, help: DNS Server, retrieved on December 28, 2026, <https://service.avm.de/help/en/FRITZ-Box-6690-Cable/019p2/hilfe_internet_dnsserver>
7. Apple: iCloud Private Relay Overview, December 2021, <https://www.apple.com/icloud/docs/iCloud_Private_Relay_Overview_Dec2021.pdf>
8. Bundesnetzagentur: Router-Hacking (in German), retrieved on December 28, 2026, <https://bundesnetzagentur.de/DE/Vportal/TK/Aerger/Faelle/RouterHacking/start.html>
