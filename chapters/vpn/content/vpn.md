# Setting Up and Running a VPN

**Learning goal:** After this chapter you can set up remote access and a connection between sites, and limit the access inside the tunnel to what is needed.

**Prerequisites:** Chapters @keys-and-certificates, @traffic-analysis, @setting-up-pf and @running-pf.

> **Tested with:** The commands follow the manual pages for OpenBSD 8.0 [1, 2] and the FAQ on VPN [3]. The rules for the tunnel apply to pf on **OpenBSD**. The tunnel was built between OpenBSD 8.0 and a Linux client and checked with nmap. [Rule 19]{.plain} for names through the tunnel ran there too, with the settings for `unbound`. In the connection between two sites with WireGuard, a Linux machine played the branch. The example for `iked` was checked only for a valid configuration, not with a real partner. The maintenance zone ran on OpenBSD 8.0 between simulated networks in a single machine. The boxes with nftables ran on Debian 13 with nftables 1.1.3 between simulated networks. In place of the tunnel, there was an ordinary connection with the name `wg0`.

## The convenient remote access

This story takes place before chapter @planning-firewalls, when the service provider still looked after the firewall. During a snowstorm, everybody in the planning office suddenly has to work from home. The service provider helps over the phone: on the firewall, they open the port for the remote control of Windows (Remote Desktop, RDP) and forward it to three workplaces. Ten minutes, everything works, everybody is grateful.

The snow melts, the port forwarding stays. Now anybody on the internet can try passwords on these three computers, day and night. After a week, there are forty thousand failed attempts in the log. Luckily, Jonas has a look at some point.

A VPN would have been set up in the same time. It puts one single, well-tested door in front of all the others.

## What a VPN is and what it is not

A **VPN** (virtual private network) connects devices over a foreign network as if they hung on the same cable. The packets are encrypted and wrapped in other packets. This wrapped stretch is called a **tunnel**.

![Encrypted stretch between laptop and firewall, unencrypted in the internal network after that](../images/tunnel.svg)

*Figure: The tunnel protects the stretch between its two ends. Beyond it, the normal rules apply again.*

| A VPN protects against | A VPN does not protect against |
|---|---|
| Eavesdropping in the hotel Wi-Fi or at the provider | Malware on the laptop |
| Changes on the way | Mistakes in the internal network |
| Internal services that anybody can reach | Stolen devices and credentials |
| | Curiosity of the VPN operator itself |

The last row concerns commercial offers that advertise "anonymous surfing". They only move the trust from the internet provider to the VPN provider. In this chapter, you run both ends yourself.

The most dangerous sentence is: "Whoever is in the VPN is inside." A VPN answers the question of *who* is knocking. What this person may do then is still up to the firewall. The case study in chapter @university-network shows how expensive it gets to forget that.

### Two kinds

![Remote access for single devices and a site-to-site connection between two networks](../images/vpn-types.svg)

*Figure: With remote access, devices connect. With a site-to-site VPN, networks do.*

- **Remote access**: a single device on the road connects to the network.
- **Site-to-site VPN**: two routers connect two networks permanently. The computers behind them do not notice.

### Two technologies

| | **WireGuard** | **IPsec** with **IKEv2** |
|---|---|---|
| Structure | Very small, few settings | Extensive standard with many variants |
| Login | One key pair per device | Keys, certificates or user name |
| Clients | Linux, Windows, macOS, mobile devices through an app of its own | Built into many operating systems |
| Devices of other vendors | Increasingly | Almost all |
| On OpenBSD | `wg(4)`, part of the system | `iked(8)`, part of the system |
| Strength | Easy to understand and so hard to get wrong | Adapts to almost any partner |

IPsec stands for Internet Protocol Security, IKEv2 for Internet Key Exchange version 2. Through IKEv2, both sides identify themselves and negotiate the keys. After that, IPsec encrypts the packets.

Rule of thumb: WireGuard if you decide about both ends. IPsec if the other side brings a foreign device or a requirement of its own.

## WireGuard: the idea

WireGuard knows no user names and no dialing in. Every device has a key pair, as with SSH. Each side enters the public key of the other, and with it which addresses in the tunnel belong to this key.

This list is called **AllowedIPs**, on OpenBSD `wgaip`. It has two jobs:

- **When sending**, it is a signpost: packets to these addresses go to this key.
- **When receiving**, it is a check: from this key, only packets with these sender addresses are accepted.

If you enter exactly one address for a laptop on the firewall, it cannot pretend to be anybody else inside the tunnel. Your pf rules may then rely on the address.

WireGuard also answers only packets that were made with a known key. A scan gets no answer and cannot tell whether there is a VPN running or nothing at all.

## Setting up remote access

In the lab, `guest` plays the laptop in a foreign network. That fits well, because after chapter @setting-up-pf almost everything is blocked from the guest network. The tunnel gets a network of its own, `10.10.40.0/24`.

### Step 1: Extend the plan

As always, the matrix comes first. The zone *remote access* is new:

| from ↓ / to → | Firewall | LAN | Guest network | DMZ |
|---|---|---|---|---|
| **Guest network** | Ping (2), WireGuard, UDP 51820 (7) | – | not needed | Application (5) |
| **Remote access** | Ping (2), DNS (19) | – | – | SSH to `web` (8) |

### Step 2: Key and interface on `fw`

The private key is a random sequence of 32 bytes:

```console {on="fw, OpenBSD 8.0, WireGuard"}
# umask 077
# openssl rand -base64 32
```

Use it to create the file `/etc/hostname.wg0`:

```text {on="fw, OpenBSD 8.0, WireGuard" file="/etc/hostname.wg0"}
wgkey PRIVATE_KEY_FW
wgport 51820
inet 10.10.40.1 255.255.255.0
```

Switch on the interface and read off the public key:

```console {on="fw, OpenBSD 8.0, WireGuard"}
# chmod 640 /etc/hostname.wg0
# sh /etc/netstart wg0
# ifconfig wg0 | grep wgpubkey
```

### Step 3: Key and file on the laptop

On `guest`. The package `wireguard-tools` is already present from the template:

```console {on="guest, Debian 13, WireGuard"}
# umask 077
# wg genkey | tee /etc/wireguard/private | wg pubkey
```

The output is the *public* key. The private one stays in the file. Now create `/etc/wireguard/office.conf`:

```text {on="guest, Debian 13, WireGuard" file="/etc/wireguard/office.conf"}
[Interface]
PrivateKey = PRIVATE_KEY_LAPTOP
Address = 10.10.40.2/32

[Peer]
PublicKey = PUBLIC_KEY_FW
Endpoint = 10.10.20.1:51820
AllowedIPs = 10.10.40.1/32, 10.10.10.0/24, 10.10.30.0/24
PersistentKeepalive = 25
```

Here, `AllowedIPs` determines which destinations go through the tunnel. Everything else takes the ordinary way. `10.10.40.1` is `fw` itself at the inner end of the tunnel. Without this entry, neither ping nor names from the office would work. The LAN is in the list although it stays blocked. Only then does the third proof in step 6 really go through the tunnel. `PersistentKeepalive` sends a small packet every 25 seconds. That keeps the connection open when the laptop sits behind a router with address translation [4].

In the lab, `Endpoint` is an address. In a real office, it is better to write a name there, such as `vpn.office.example:51820`, because the public address of many lines changes. Section [Attaching OpenBSD to the line](#attaching-openbsd-to-the-line) in chapter @setting-up-pf shows how the name follows the address, what a second router in front of `fw` needs, and what to do if your line has no public IPv4 address. WireGuard looks the name up when the connection is switched on. If the tunnel stays silent after a change of address, switch it off and on again.

### Step 4: Introduce the laptop to `fw`

Add a line to `/etc/hostname.wg0` before `inet`:

```text {on="fw, OpenBSD 8.0, WireGuard"}
wgpeer PUBLIC_KEY_LAPTOP wgaip 10.10.40.2/32 wgdescr "jonas-laptop"
```

The description at the end helps you when you want to know in two years who this key belongs to. Reload the interface with `sh /etc/netstart wg0`.

### Step 5: Rules

In `/etc/pf.conf`, with the other rules:

```text {on="fw, OpenBSD 8.0, pf"}
remote = "10.10.40.0/24"

# --- Remote access ---
pass in on $guest inet proto udp to ($guest) port 51820    # (7)
pass in on wg0 inet proto tcp from $remote to $web port 22 # (8)
```

On a real firewall, rule 7 has the outer interface instead of `$guest`, that is, `egress`. Check it and load it with a lifeline, as in chapter @setting-up-pf.

> **The same with nftables: the tunnel.** WireGuard exists for both systems. On Linux, the configuration of `fw` is in `/etc/wireguard/wg0.conf`, structured like the one of the laptop. The rules:
>
> ```text {on="Debian 13, nftables"}
>     # input
>     # (7)
>     iifname $guest udp dport 51820 accept
> ```
>
> ```text {on="Debian 13, nftables"}
>     # forward
>     # (8)
>     iifname "wg0" ip saddr 10.10.40.0/24 ip daddr $web tcp dport 22 accept
> ```

Resist the temptation to write `set skip on wg0`. You find it in many guides. It exempts the tunnel from *all* rules and turns remote access into a master key.

### Step 6: Connect and prove

```console {on="guest, Debian 13, WireGuard"}
# wg-quick up office
# wg show
```

The line *latest handshake* shows whether both sides have recognized each other. If it is missing, almost always a key has been mixed up or port 51820 is blocked. Then carry out the proofs on `guest`:

| Attempt through the tunnel | Expected | Rule |
|---|---|---|
| `nmap -Pn -p 22 10.10.30.10` | open | 8 |
| `nmap -Pn -p 3000 10.10.30.10` | filtered | none |
| `nmap -Pn -p 22 10.10.10.10` | filtered | none |

The second attempt is worth a thought. From the guest network *without* a tunnel, port 3000 is open (rule 5), *with* a tunnel it is blocked. The sender address is now a different one, so a different row of the matrix applies.

Finally, capture what an eavesdropper in the guest network sees: `tcpdump -ni ens18` shows nothing but UDP packets to port 51820.

## Everything through the tunnel, or only what is needed?

With **split tunneling**, only the traffic to the office goes through the VPN, everything else goes straight to the internet. You get the opposite with `AllowedIPs = 0.0.0.0/0, ::/0`.

| | Split | Everything |
|---|---|---|
| Load on the office line | low | high |
| Protection in a foreign Wi-Fi | only for office services | for everything |
| Private use | does not run through the office | runs through the office, delicate for data protection |
| Monitoring | gaps | complete |

For a small office, the split version is usually appropriate. Do not forget IPv6: if you enter only `0.0.0.0/0`, IPv6 traffic still goes past the tunnel.

### Names through the tunnel

If the laptop goes on asking the name server of the hotel, that server learns all the internal names you look up, and cannot even resolve them. So `fw` answers. By default, its name server `unbound` listens only on the firewall itself (section @from-the-lab-to-the-real-line). In `/var/unbound/etc/unbound.conf`, in the section `server:`, you add the address in the tunnel, the network that may ask, and the first internal name:

```text {on="fw, OpenBSD 8.0, unbound"}
        interface: 10.10.40.1
        access-control: 10.10.40.0/24 allow
        local-data: "web.lab.example. IN A 10.10.30.10"
```

pf needs a rule at the tunnel:

```text {on="fw, OpenBSD 8.0, pf"}
pass in on wg0 inet proto { tcp udp } from 10.10.40.0/24 to 10.10.40.1 port 53 # (19)
```

Check the file, load the rules, and restart the service. A new `interface` takes effect only with a restart:

```console {on="fw, OpenBSD 8.0, unbound"}
# unbound-checkconf
# pfctl -f /etc/pf.conf
# rcctl enable unbound
# rcctl restart unbound
```

Then ask from the laptop, once through the tunnel and, as a counter-check, once at the outer address of `fw`:

```console {on="guest, Debian 13"}
$ dig +short @10.10.40.1 web.lab.example
10.10.30.10
$ dig +short +time=2 +tries=1 @10.10.20.1 web.lab.example
```

The second question gets no answer. If the first one works, `DNS = 10.10.40.1` in the section `[Interface]` makes the laptop ask there by itself. On Debian, `wg-quick` needs the package `openresolv` for this line. The lab machines do not have it, so there you ask with `dig`.

> **The same with nftables: names.** This line belongs in `input`:
>
> ```text {on="Debian 13, nftables"}
>     # (19)
>     iifname "wg0" ip saddr 10.10.40.0/24 ip daddr 10.10.40.1 meta l4proto { tcp, udp } th dport 53 accept
> ```

## The second factor

WireGuard recognizes a *device*, not a *person*. Whoever steals the laptop or the key file is in the VPN. **Multi-factor authentication** demands something else in addition, such as a code from the phone or a security key like the YubiKey (section @yubikey-keys-you-can-touch). WireGuard itself knows nothing of the kind. You have three options:

1. **Check behind it.** The tunnel leads only to services that demand a second factor themselves. For small networks, this is often the simplest solution.
2. **Check in between.** After connecting, the firewall at first permits only the login, for example with `authpf` from chapter @running-pf. Only then do further ways open.
3. **Check in front of it.** VPN solutions with a built-in login with a second factor, for example based on IPsec or TLS.

If more than a handful of people you know well depend on your VPN, the second factor is no longer an extra.

## Connecting sites

The office opens a branch with the network `10.30.10.0/24`. The link between the two firewalls gets a tunnel network of its own, `10.10.42.0/24`, with the office at `.1` and the branch at `.2`.

### With WireGuard

Both firewalls enter each other as `wgpeer`. In `wgaip` there is now not a single address, but the whole network of the other side together with its tunnel address. These lines go into `/etc/hostname.wg0`:

```text {on="fw, OpenBSD 8.0, WireGuard"}
inet alias 10.10.42.1 255.255.255.0
wgpeer PUBLIC_KEY_BRANCH wgendpoint 198.51.100.7 51820 wgaip 10.10.42.2/32 wgaip 10.30.10.0/24 wgdescr "branch"
!route add -inet 10.30.10.0/24 10.10.42.2
```

The last line adds the route when the interface is switched on. In the other direction, the same applies as a mirror image. If the branch has no fixed public address, leave out `wgendpoint` here. Then only the branch can start the connection, and it needs `wgpka 25` so that the connection stays open [2].

### With IPsec and iked

If the other side is a foreign device, there is often no way around IPsec. OpenBSD brings `iked` for it. The two sides exchange their public keys, and `iked` keeps them under `/etc/iked/pubkeys/`. The configuration in `/etc/iked.conf` is short:

```text {on="fw, OpenBSD 8.0, iked" file="/etc/iked.conf"}
ikev2 "branch" active esp \
        from 10.10.10.0/24 to 10.30.10.0/24 \
        peer 198.51.100.7 \
        srcid office.example.org
```

Check the file, start the service and look at the connection:

```console {on="fw, OpenBSD 8.0, iked"}
# iked -n
# rcctl enable iked
# rcctl start iked
# ipsecctl -sa
```

`iked -n` only checks the file. `ipsecctl -sa` shows whether the connection is up. If it does not come up, start the service in the foreground with `iked -dv` and read along. In pf, you need UDP 500 and 4500 on both sides, and the protocol ESP (Encapsulating Security Payload), which carries the encrypted packets. You filter the decrypted traffic at the interface `enc0`. This example connects the two networks directly and does not need `10.10.42.0/24`.

### How much trust?

Technically, the networks merge. Organizationally, you should go on treating them as separate zones. The branch gets a row of its own in the matrix, and rules on `wg0` that name `10.30.10.0/24` as the sender. Otherwise, somebody who breaks in there is in the main office at once as well. As long as there is no rule, `block log all` stops everything the branch begins.

## Operation

**One key per device,** never shared, with a description. Keep a list:

| Description | Person | Tunnel address | Issued | Last seen |
|---|---|---|---|---|
| jonas-laptop | Jonas | 10.10.40.2 | December 22, 2026 | today |

**Blocking lost devices.** This works at once and without disturbing the others:

```console {on="fw, OpenBSD 8.0, WireGuard"}
# ifconfig wg0 -wgpeer PUBLIC_KEY_LAPTOP
```

After that, also remove the line from `/etc/hostname.wg0`, otherwise the key is valid again after the next restart. Practice this procedure before you need it.

**Cleaning up.** Look at the last connections with `ifconfig wg0`. Whoever has not connected for half a year probably does not need the access.

**Logging.** Write rules 7 and 8 with `log`, so that you can say later who connected when. Store these logs outside the firewall.

**Closing the old door.** The most common mistake when setting up a VPN is to leave the port forwardings in place that it is meant to replace. Check from the outside with nmap.

### When the tunnel is up but pages hang

Small requests work, large files or some websites get stuck. Usually the packets no longer fit, because the wrapping needs space. The largest permitted packet size is called MTU (maximum transmission unit). A limit in pf helps. `max-mss` applies to the content of a TCP segment (maximum segment size):

```text {on="fw, OpenBSD 8.0, pf"}
match on wg0 scrub (max-mss 1360)
```

> **The same with nftables: hanging pages.** This line comes first in `forward`, even before `ct state`:
>
> ```text {on="Debian 13, nftables"}
>     oifname "wg0" tcp flags syn tcp option maxseg size set 1360
> ```

## An access that opens only on call

The company that looks after `web` needs access twice a year. The rest of the time, it should be closed. For this, it gets a **maintenance zone** of its own in the tunnel, `10.10.41.0/24`, and the rules for it are in an anchor that is empty in everyday life (section @tidying-anchors).

In `/etc/hostname.wg0`, a second address and the technician's key are added:

```text {on="fw, OpenBSD 8.0, WireGuard"}
inet alias 10.10.41.1 255.255.255.0
wgpeer PUBLIC_KEY_TECHNICIAN wgaip 10.10.41.2/32
```

In `/etc/pf.conf`, there is only the empty place after rule 8:

```text {on="fw, OpenBSD 8.0, pf"}
maintenance = "10.10.41.0/24"
anchor "maintenance" in on wg0 from $maintenance                         # (15)
```

The actual rule waits in `/etc/pf.maintenance`:

```text {on="fw, OpenBSD 8.0, pf" file="/etc/pf.maintenance"}
pass in log on wg0 inet proto tcp from 10.10.41.2 to 10.10.30.10 port 22
```

The technician calls, you call back and open for two hours. You plan the end right away, before you open:

```console {on="fw, OpenBSD 8.0, pf"}
# echo 'pfctl -a maintenance -F rules; pfctl -k 10.10.41.2' | at now + 2 hours
# pfctl -a maintenance -f /etc/pf.maintenance
```

If the technician finishes earlier, you close by hand:

```console {on="fw, OpenBSD 8.0, pf"}
# pfctl -a maintenance -F rules
# pfctl -k 10.10.41.2
```

> **The same with nftables: the maintenance door.** In `forward`, there is `iifname "wg0" ip saddr 10.10.41.0/24 jump maintenance`, and the chain `maintenance` is empty. Opening and closing:
>
> ```console {on="Debian 13, nftables"}
> # nft add rule inet fw maintenance ip saddr 10.10.41.2 ip daddr 10.10.30.10 tcp dport 22 accept
> # nft flush chain inet fw maintenance
> # conntrack -D -s 10.10.41.2
> ```

It is necessary to end the connection separately. In our test on OpenBSD 8.0, no *new* connection could be made after the first line, but the open session went on. Only `pfctl -k` ended it. `pfctl -a maintenance -sr` shows at any time whether the door is open. What the technician did *on* `web` is not in the log of pf. For that, you need a separate account for the technician there.

## Clients for Linux, Windows and macOS

On Linux, the file from step 3 with `wg-quick` is enough. For a permanent tunnel, there is `systemctl enable --now wg-quick@office`. For Windows, macOS, iOS and Android, the WireGuard project offers its own apps, which read the same file [5]. On the phone, it is even simpler: there you can scan the configuration as a QR code.

It is best to create the keys on the device itself and have only the *public* one sent to you. If you send out finished configuration files, the private key travels along, often through an unprotected mailbox.

## Exercise: The limited tunnel

**Part A: Building (60 minutes).** Set up remote access as described in section @setting-up-remote-access and carry out all three proofs.

**Part B: Capturing (15 minutes).** Open an SSH connection to `web` through the tunnel. At the same time, capture on `fw` at `vio1` and at `wg0`. Explain the difference.

**Part C: The real thing (15 minutes).** The laptop has been stolen. Stop the time until the access is provably blocked. How do you prove it? After that, reload the interface and check once more.

**Part D: On call (45 minutes).** `guest` plays the technician. Set up the maintenance zone, with a second key pair and the address `10.10.41.2`. Measure port 22 on `web` three times: before opening, after opening and after closing. While closing, keep a session open and watch it after each of the two lines.

**Part E: Thinking (10 minutes).** From the tunnel, the boss would like to have "simply everything, just like in the office". Write two sentences that explain to her why you open only certain services.

<details>
<summary>Hints</summary>

**Part B:** At `vio1` you see only encrypted UDP packets between `10.10.20.10` and `10.10.20.1`. At `wg0`, the actual SSH connection from `10.10.40.2` to `10.10.30.10` appears. The tunnel ends on the firewall, and that is why pf can filter there.

**Part C:** The proof is that the SSH connection through the tunnel can no longer be made, *and*, as a counter-check, that another registered device still works. If the access is back after reloading, you have forgotten the entry in the file.

**Part D:** Expected are filtered, open, filtered. The open session survives `-F rules` and ends with `-k`: it no longer responds. If port 22 is open even before you open it, the connection comes from `10.10.40.0/24` and matches rule 8. In that case, check the address in the tunnel.

**Part E:** For example: "Your laptop travels and can get lost or catch something. Whoever uses it then should reach only certain services and not our whole office."

</details>

### How to check your solution

- All three proofs are right, including the two blocked ones.
- There is no `skip on wg0` in `pf.conf`.
- Blocking a device takes less than five minutes and survives a restart.

## Summary

- A VPN protects a stretch of the way. What is permitted at its end is up to the firewall.
- Remote access connects devices, a site-to-site VPN connects networks.
- With WireGuard, one key pair per device is the whole login. AllowedIPs is a signpost and a check at the same time.
- The tunnel gets a row of its own in the rule matrix.
- A device is not a person: for more than a small group, a second factor is needed.
- Blocking a lost device must have been practiced.
- A service provider gets a zone of its own that opens only on call.

### Review questions

1. Somebody suggests putting remote access on port 443 instead of 51820, "so that nobody finds it". What do you think of that?
2. The tunnel is up, the handshake is fresh, but `web` cannot be reached. Where do you look first?
3. Why do you enter `/32` and not `/24` for a laptop on the firewall?
4. An employee sets up the same configuration file on a private computer. What is the problem?

<details>
<summary>Answers</summary>

1. As protection it does nothing, because WireGuard does not answer strangers anyway. But it can be practical if foreign networks block unusual ports.
2. In pflog. The tunnel works, so the cause is very probably a rule on `wg0` or `AllowedIPs` on the laptop.
3. So that the device can use only its own tunnel address and cannot pretend to be another one.
4. Two devices share one key. They get in each other's way, and a loss cannot be blocked for one of them alone. On top of that, a computer that nobody manages now has access.

</details>

### New terms

VPN, tunnel, WireGuard, IPsec, IKEv2, remote access, site-to-site VPN, split tunneling, multi-factor authentication, maintenance zone. Short explanations are in the glossary (chapter @glossary).

### What comes next

The way in from outside is secured. Chapter @university-network puts zones, pf, VPN, Wi-Fi and host firewalls together into one large whole, in a place that makes it easy for nobody: a university.

## Sources {-}

1. OpenBSD manual page wg(4), <https://man.openbsd.org/wg.4>
2. OpenBSD manual page ifconfig(8), section WireGuard, <https://man.openbsd.org/ifconfig.8>
3. OpenBSD FAQ, part 17: Virtual Private Networks, <https://www.openbsd.org/faq/faq17.html>
4. WireGuard: Quick Start, <https://www.wireguard.com/quickstart/>
5. WireGuard: Installation, <https://www.wireguard.com/install/>
