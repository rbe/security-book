# Setting Up and Running a VPN

Read Part A and step 3 of `../book.md` first.

- **Learning goal:** After this chapter you can set up remote access and a connection between
  sites, and limit the access inside the tunnel to what is needed.
- **Prerequisites:** Chapters @keys-and-certificates, @traffic-analysis, @setting-up-pf and
  @running-pf.

## Opening scene
In a snowstorm everybody must work from home. The service provider forwards remote
desktop to three computers. The story plays before chapter @planning-firewalls.

## Outline and content
- The convenient remote access
- What a VPN is and what it is not
  - Two kinds
    Remote access against site-to-site.
  - Two technologies
    WireGuard against IPsec.
- WireGuard: the idea
- Setting up remote access
  The laptop is on the guest network.
  - Step 1: Extend the plan
    Rules 7 and 8.
  - Step 2: Key and interface on `fw`
    `wg0`.
  - Step 3: Key and file on the laptop
    `AllowedIPs` contains the LAN although it stays blocked, so that the third proof really
    goes through the tunnel.
  - Step 4: Introduce the laptop to `fw`
  - Step 5: Rules
    `AllowedIPs` names the networks that exist, not 10.10.0.0/16.
  - Step 6: Connect and prove
    Three proofs.
  - Names through the tunnel
    unbound listens on 10.10.40.1, `access-control`, `local-data`, rule 19 on `wg0`, proof with `dig`.
- Everything through the tunnel, or only what is needed?
- The second factor
- Connecting sites
  Branch LAN 10.30.10.0/24, tunnel 10.10.42.0/24. 10.20.0.0/16 is the university.
  - With WireGuard
  - With IPsec and iked
  - How much trust?
    How much trust a branch gets.
- Operation
  One key per device, lost devices, clearing up.
  - When the tunnel is up but pages hang
    MTU.
- An access that opens only on call
  Maintenance zone 10.10.41.0/24 (rule 15) and an anchor that is empty until the technician
  calls. The end is planned first with `at`. `pfctl -F rules` alone leaves the open session
  alive, `pfctl -k` ends it.
- Clients for Linux, Windows and macOS
- Exercise: The limited tunnel

## Figures
- `tunnel.svg`: Encrypted stretch between laptop and firewall, unencrypted in the internal network
  after that Caption: "The tunnel protects the stretch between its two ends. Beyond it, the normal
  rules apply again."
- `vpn-types.svg`: Remote access for single devices and a site-to-site connection between two
  networks Caption: "With remote access, devices connect. With a site-to-site VPN, networks do."

## Exercise
Part B captures the traffic inside and outside the tunnel. Part C locks out a stolen laptop
against the clock. Part D opens and closes the maintenance access, with a session left open. Part E explains the
limits of the tunnel to the boss.

- Part A: Building (60 minutes)
- Part B: Capturing (15 minutes)
- Part C: The real thing (15 minutes)
- Part D: On call (45 minutes)
- Part E: Thinking (10 minutes)

## Take care
Boxes with nftables for the tunnel rules, the segment size and the maintenance door.

Remote access is tested in the lab. For the branch, a Linux machine plays the other side of the WireGuard tunnel.
The example for `iked` has no real partner. The "Tested with" box says which of this ran.

## Tests
- `debian.sh`: the boxes for nftables: rules 7, 8 and 19, the line against hanging pages, opening and
  closing the maintenance door while someone is connected. Not covered: WireGuard itself
  under Linux: a cable with the name wg0 stands for the tunnel.
- `lab.sh`: remote access with WireGuard and its three proofs, what an eavesdropper sees, the stolen
  laptop, names through the tunnel, the maintenance zone with an open session, the MTU rule, a
  tunnel to a branch played by Linux, a valid file for iked. Not covered: IPsec with a real partner,
  clients on Windows, macOS and phones, a changing public address.

## New terms
VPN, tunnel, WireGuard, IPsec, IKEv2, remote access, site-to-site VPN, split tunneling,
multi-factor authentication, maintenance zone.

## Sources
- OpenBSD manual page wg(4), <https://man.openbsd.org/wg.4>
- OpenBSD manual page ifconfig(8), section WireGuard, <https://man.openbsd.org/ifconfig.8>
- OpenBSD FAQ, part 17: Virtual Private Networks, <https://www.openbsd.org/faq/faq17.html>
- WireGuard: Quick Start, <https://www.wireguard.com/quickstart/>
- WireGuard: Installation, <https://www.wireguard.com/install/>
