# The Lab

**Learning goal:** After this chapter you own a sealed-off lab in which you may try out everything from this book, and you can prove that it does not reach your real network.

**Prerequisites:** Chapter @permission. You need a computer on which Proxmox VE is already running, and access to its command line. Chapter @network-and-command-line explains addresses, networks and ports.

> **Tested with:** The commands were run with Proxmox VE 9.3, OpenBSD 8.0 and Debian 13, but in virtual machines and not on a server of our own. The workplace with a browser was tried without Proxmox, with Debian 13, 2 GB of memory and the firewall from chapter @setting-up-pf in front of it. OpenBSD and Debian were installed next to Proxmox and then taken over, and the separation was measured with stand-in devices on the bridges. The package list of the template was installed in a Debian 13 container, not on Proxmox. How to operate the web interface was not checked.

## Just quickly over lunch

Jonas has read that the network drive in the office still offers an ancient protocol that is better switched off. At ten past twelve, everybody is at lunch. He switches it off, installs the overdue updates while he is there, and restarts the server since he is at it anyway.

At half past twelve, the scanner stops filing its documents. At one, the first colleagues come back and cannot find their projects. Jonas switches the old protocol on again. The scanner works, the projects are still gone. So was it the update? Or the restart? He has changed three things at once, and he has no way back. At four, he calls the service provider.

The idea was good, and he had permission too. Two things were missing: a place where a mistake disturbs nobody, and a button for "start over". In this chapter you build both.

## The lab plan

A lab of your own, separated from the rest of the network (**isolated lab**), also saves you the four questions from chapter @permission. The systems belong to you, nobody else uses them, and if something breaks, you reset it in a minute. For this to be true, the lab must meet two conditions: it must not be able to reach your real network, and it must be possible to reset it.

Our lab is a small copy of the planning office. It has three networks and four machines:

![Lab network with the firewall fw and three networks, separated from the production network](../images/lab-network.svg)

*Figure: The lab. There is no connection between the lab bridges and the production network.*

| Machine | System | Network | Address | Task |
|---|---|---|---|---|
| `fw` | OpenBSD 8.0 | all three | `.1` in each | Firewall, in use from chapter @setting-up-pf on |
| `admin` | Debian 13 | LAN (local area network), `10.10.10.0/24` | `10.10.10.10` | Your workplace with the tools |
| `guest` | Debian 13 | Guest network, `10.10.20.0/24` | `10.10.20.10` | Plays the visitor |
| `web` | Debian 13 with Podman | DMZ, `10.10.30.0/24` | `10.10.30.10` | Runs vulnerable practice applications |

The DMZ is a network of its own for services that are meant to be reachable from outside. Chapter @planning-firewalls explains why you separate it.

**What hardware you need:** For these four machines, about 8 GB of free memory and 80 GB of disk space are a useful guide. Later chapters add more. A retired office computer with 16 GB is enough if you switch off what you do not need at the moment. Section [All machines of the lab](#all-machines-of-the-lab) lists them all.

**What does not fit into the virtual lab:** macOS runs on a real Mac, and the Wi-Fi from chapter @wifi needs real radio hardware. You can add a Windows machine for chapter @host-firewalls, but it is not necessary.

### Virtual machine or container?

We use both, but for different tasks. The difference matters for security.

![Comparison: virtual machines each have a kernel of their own, containers share one](../images/vm-and-container.svg)

*Figure: A virtual machine brings its own kernel, containers share the kernel of their host.*

- A **virtual machine** behaves like a computer of its own with its own operating system kernel. A **hypervisor** assigns computing time and memory to it. If somebody breaks into the machine, they still have to get past the hypervisor to go any further.
- A **container** is a marked-off area inside a running system. It starts in seconds and needs little space. In return, all containers share the kernel of their host. A vulnerability in this kernel affects all of them.

Two rules for our lab follow from this:

1. **OpenBSD always runs as a virtual machine.** A Linux container cannot contain an OpenBSD kernel, and that kernel is exactly what pf is about.
2. **Vulnerable applications run as containers, but inside the machine `web`,** never directly on the Proxmox host. This way there is always a virtual machine between an application that is insecure on purpose and your server.

## Building the lab

You run all commands in steps 1 and 2 on the Proxmox host as `root`. Almost everything also works in the web interface. But the command line has an advantage: you can keep the commands and rebuild the lab at any time.

### Step 1: Three networks without an exit

Proxmox connects virtual machines through **bridges**. A bridge works like a network switch. During installation, Proxmox creates the bridge `vmbr0`, which is connected to your real network card. We add three bridges that are connected to *no* card. This missing connection is the border of our lab.

First back up the existing configuration:

```console {on="Proxmox VE"}
# cp /etc/network/interfaces /root/interfaces.before-lab
```

Then append these lines to `/etc/network/interfaces`. Do not change anything in the section for `vmbr0`, or you may lock yourself out.

```text {on="Proxmox VE"}
auto vmbr10
iface vmbr10 inet manual
        bridge-ports none
        bridge-stp off
        bridge-fd 0
        post-up sysctl -w net.ipv6.conf.vmbr10.disable_ipv6=1
# Lab: LAN
```

The other two networks differ only in their number:

```text {on="Proxmox VE"}
auto vmbr20
iface vmbr20 inet manual
        bridge-ports none
        bridge-stp off
        bridge-fd 0
        post-up sysctl -w net.ipv6.conf.vmbr20.disable_ipv6=1
# Lab: guest network

auto vmbr30
iface vmbr30 inet manual
        bridge-ports none
        bridge-stp off
        bridge-fd 0
        post-up sysctl -w net.ipv6.conf.vmbr30.disable_ipv6=1
# Lab: DMZ
```

Two details make the difference between "looks separate" and "is separate":

- `bridge-ports none` leaves the bridge without a network card.
- The line with `post-up` switches off IPv6 for the host on this bridge. Otherwise Linux assigns a local IPv6 address by itself, and through it the lab machines could reach the Proxmox host although no address is entered anywhere.

Apply the change and check the result:

```console {on="Proxmox VE"}
# ifreload -a
# ip -br addr show dev vmbr10
```

After the state of the bridge, the output must show **no** address. Repeat the second command for `vmbr20` and `vmbr30`.

### Step 2: The firewall with OpenBSD

Download the installation image and the checksums into the directory where Proxmox expects images, and check the file:

```console {on="Proxmox VE"}
# cd /var/lib/vz/template/iso
# wget https://cdn.openbsd.org/pub/OpenBSD/8.0/amd64/install80.iso
# wget https://cdn.openbsd.org/pub/OpenBSD/8.0/amd64/SHA256
# sha256sum -c --ignore-missing SHA256
install80.iso: OK
```

If it does not say `OK`, delete the file and download it again. The checksum detects transmission errors. It does not help against tampering on the server, because an attacker could replace both files. For this, OpenBSD has digital signatures, which are checked with the program `signify`. How that works is in chapter @cryptography, and in chapter @keys-and-certificates you catch up on this check.

Create the machine. The name of the storage, here `local-lvm`, may be different on your system.

```console {on="Proxmox VE"}
# qm create 201 --name fw --ostype other --memory 1024 --cores 1 \
    --scsihw virtio-scsi-pci --scsi0 local-lvm:32 \
    --ide2 local:iso/install80.iso,media=cdrom \
    --net0 virtio,bridge=vmbr10 \
    --net1 virtio,bridge=vmbr20 \
    --net2 virtio,bridge=vmbr30 \
    --boot 'order=scsi0;ide2'
# qm start 201
```

Do not make the disk smaller. OpenBSD divides it into many areas by itself, and with 16 GB the area `/usr` fills up during the installation. On storage of the type LVM-thin, the machine still takes up only the space it really writes to.

Open the console of the machine in the web interface and choose `I` for the installation. The installer asks questions and suggests sensible answers. You deviate from the suggestions only here:

| Question | Answer |
|---|---|
| Hostname | `fw` |
| Network card `vio0` | `10.10.10.1`, netmask `255.255.255.0` |
| Network card `vio1` | `10.10.20.1`, netmask `255.255.255.0` |
| Network card `vio2` | `10.10.30.1`, netmask `255.255.255.0` |
| IPv6 address, for each of the three cards | `none` instead of `autoconf` |
| Default route | `none` |
| Create a user | yes, a user of your own |
| Source of the files | `cd0` instead of `http`, the image contains everything you need |
| Continue without verification (`SHA256.sig` is missing) | `yes`, you checked the image yourself before |
| Time zone | `Europe/Berlin` or your own |

It does not matter that there is no internet connection. Restart after the installation and sign in. The addresses are in three small files. Have a look at them, because you will meet them again in chapter @setting-up-pf:

```console {on="fw, OpenBSD 8.0"}
# cat /etc/hostname.vio0
inet 10.10.10.1 0xffffff00
```

The installer writes the netmask in hexadecimal form. `0xffffff00` means the same as `255.255.255.0`, and both ways of writing are valid.

`fw` does not forward anything yet. That is the default of OpenBSD and exactly right for this chapter.

### Step 3: A template for the Debian machines

The three Debian machines hardly differ. So install a template and copy it. The template needs the internet for the installation, so it hangs on `vmbr0` for the time being. That is safe, because there is nothing vulnerable on it yet.

Download the image from the Debian website, check it as above and adapt the file name:

```console {on="Proxmox VE"}
# qm create 900 --name debian-template --ostype l26 --memory 2048 --cores 2 \
    --scsihw virtio-scsi-pci --scsi0 local-lvm:20 \
    --ide2 local:iso/debian-13-amd64-netinst.iso,media=cdrom \
    --net0 virtio,bridge=vmbr0 \
    --boot 'order=scsi0;ide2'
# qm start 900
```

During the installation, choose only "SSH server" and "standard system utilities", no graphical interface. After that, install the programs for the next chapters in the template:

```console {on="Debian 13"}
# apt update && apt full-upgrade
# apt install nmap ndiff tcpdump tshark podman curl netcat-openbsd openssl \
    gnupg signify-openbsd git wireguard-tools rsync rsyslog \
    sudo lynis nginx samba smbclient shellcheck conntrack \
    unattended-upgrades debsecan ipset suricata apache2-utils \
    restic jq bind9-dnsutils
# for s in nginx smbd nmbd winbind samba-ad-dc suricata exim4; do systemctl disable --now $s; done
```

These are more programs than you need in this chapter. Later, the lab machines have no internet, so everything that later chapters use on them goes into the template. Debian starts many services right after the installation. The last line switches them off until you need them: the web server, the file sharing of Samba, the intrusion detection Suricata and a mail program that comes along. If a service is not there at all, the message about it does no harm.

If your lab was built from a shorter list, compare your list with this one now and add what is missing before you copy the machines.

You answer the question whether normal users may also capture packets with "No".

Download two container images now, while the template has internet: the practice application OWASP Juice Shop, and the scanner ZAP for chapter @owasp. These commands run as a **normal user**, not as `root`:

```console {on="Debian 13, Podman"}
$ podman pull docker.io/bkimminich/juice-shop:v20.5.0
$ podman pull ghcr.io/zaproxy/zaproxy:stable
```

The version after the colon matters. Without it, you get a different application every few months, and the exercises no longer fit.

Podman can run containers without administrator rights. If somebody breaks out of the container, they then have only the rights of this user. Use this option whenever nothing speaks against it.

Last, fetch the code of this book. It is the only way by which files get into the lab:

```console {on="Debian 13"}
# git clone https://github.com/rbe/security-book-examples \
    /opt/security-book-examples
```

Every chapter has a folder there, with one folder per machine below it. `setting-up-pf/fw/etc/pf.conf`, for example, is the file `/etc/pf.conf` on `fw`. `fw` is not a copy of the template. You bring its files over from `admin` with `scp`. Everything that is not in the folder, you type.

Shut down the template and create three full copies that go straight into the lab:

```console {on="Proxmox VE"}
# qm shutdown 900
# qm clone 900 211 --name admin --full
# qm clone 900 221 --name guest  --full
# qm clone 900 231 --name web   --full
# qm set 211 --net0 virtio,bridge=vmbr10
# qm set 221 --net0 virtio,bridge=vmbr20
# qm set 231 --net0 virtio,bridge=vmbr30
```

### Step 4: Assigning addresses

Start the three machines and enter the fixed address in each of them. On `admin`, the section in `/etc/network/interfaces` looks like this:

```text {on="admin, Debian 13"}
auto ens18
iface ens18 inet static
        address 10.10.10.10/24
        gateway 10.10.10.1
```

If the network card has a different name on your system, `ip -br link` shows the right one. For `guest` you use `10.10.20.10/24` with the gateway `10.10.20.1`, that is, `fw` as the way into other networks, and for `web` `10.10.30.10/24` with `10.10.30.1`.

Copies have a catch: all three have the same name and the same SSH keys. An attacker with the key of one machine could pose as any of the others. Fix this on every copy, here with `admin` as an example:

```console {on="admin, Debian 13"}
# hostnamectl set-hostname admin
# rm /etc/ssh/ssh_host_*
# dpkg-reconfigure openssh-server
# reboot
```

Change the old name in `/etc/hosts` as well.

### Step 5: Starting the vulnerable application

Sign in to `web` as a normal user and start the container:

```console {on="web, Debian 13, Podman"}
$ podman run -d --name juice -p 10.10.30.10:3000:3000 docker.io/bkimminich/juice-shop:v20.5.0
$ podman ps
```

Check on the same machine whether the application answers:

```console {on="web, Debian 13"}
$ curl -sI http://10.10.30.10:3000 | head -1
HTTP/1.1 200 OK
```

After a restart of `web`, you start it again with `podman start juice`. That is all we do with it for now. In chapter @owasp it becomes the main character.

### Step 6: The way back

Before you try anything out, you take a **snapshot**. It records the state of a machine. To do this, shut down all four machines and run on the Proxmox host:

```console {on="Proxmox VE"}
# for vm in 201 211 221 231; do qm snapshot $vm clean --description "Clean state of the lab"; done
# qm listsnapshot 231
```

This is the way back:

```console {on="Proxmox VE"}
# qm rollback 231 clean
```

Everything that happened since the snapshot is gone after that. Two notes on this. Not every storage type of Proxmox supports snapshots. If the command reports an error, this is the likely reason. LVM-thin, ZFS, BTRFS and Ceph RBD are suitable. On directories, NFS and CIFS it works only if the disk of the machine is in the `qcow2` format. Ordinary LVM supports it only since Proxmox VE 9 and only with the setting for chained snapshots (volume chain) [1]. And a snapshot is **not a backup**. It is on the same disk and is lost with it.

### From chapter @central-login on: a workplace with a browser

So far, all machines have only a text console. For the exercises in chapters @monitoring, @owasp and @untrusted-input you need a browser *inside* the lab, because on purpose your own computer has no way in. In chapter @central-login, the same machine plays a workplace. Set up a fifth machine for this, `office` with the address `10.10.10.30` in the LAN. You can skip this step until you get there.

The copy stays on `vmbr0` at first because it has to download programs. Never start the practice application on it:

```console {on="Proxmox VE"}
# qm clone 900 212 --name office --full
# qm start 212
```

Sign in on the console and install a lean desktop with Firefox. It takes up about 1.6 GB:

```console {on="office, Debian 13"}
# apt update && apt install xfce4 lightdm firefox-esr
# poweroff
```

After that, the machine moves into the lab:

```console {on="Proxmox VE"}
# qm set 212 --net0 virtio,bridge=vmbr10
# qm start 212
```

You change the address, name and SSH keys as in step 4. Operate the machine through the console of the Proxmox web interface. A graphical sign-in appears there after the next start. When you open Firefox for the first time, it complains that it cannot reach its start page. That is how it should be: the lab has no internet.

From now on, include `212` in the loops for snapshots and for the check in section @proving-the-separation.

### All machines of the lab

You do not build these machines now. Every chapter says when its turn has come. The table is for planning the memory, and for finding out later which machine may be switched off:

| ID | Name | Bridge and address | Memory | Added by | Switch it off |
|---|---|---|---|---|---|
| 201 | `fw` | all lab bridges, `.1` | 1 GB | this chapter | never during an exercise |
| 211 | `admin` | `vmbr10`, `10.10.10.10` | 2 GB | this chapter | never during an exercise |
| 221 | `guest` | `vmbr20`, `10.10.20.10` | 2 GB | this chapter | when a chapter does not test from there |
| 231 | `web` | `vmbr30`, `10.10.30.10` | 2 GB | this chapter | never during an exercise |
| 212 | `office` | `vmbr10`, `10.10.10.30` | 2 GB | @central-login | when no browser is needed |
| 213 | `vault` | `vmbr10`, `10.10.10.40` | 2 GB | @server-backup | after the chapter, on again for @monitoring |
| 214 | `offsite` | `vmbr10`, `10.10.10.41` | 2 GB | @server-backup | after the chapter |
| 215 | `accounts` | `vmbr10`, `10.10.10.5` | 2 GB | @central-login | after the chapter, on again for the alarm in chapter @monitoring |
| 216 | `loghost` | `vmbr50`, `10.10.50.20` | 2 GB | @monitoring | when no logs are needed |
| 217 | `cluster` | `vmbr60`, `10.10.60.10` | 4 GB | @kubernetes | after the chapter |
| 232 | `proxy` | `vmbr30`, `10.10.30.20` | 4 GB | @web-proxy | after the chapter |
| 240 | `rental` | `vmbr0`, by DHCP | 2 GB | @rented-servers | delete it after the exercise |
| 241 to 245 | five zones of the university | `vmbr40`, `10.20.0.0/16` | 2 GB each | @university-network | after the chapter |
| your choice | a copy of `fw` | like `fw` | 1 GB | @university-network, Part E | after the exercise |
| your choice | Greenbone | first `vmbr0`, then the lab | 4 GB | @vulnerabilities, optional | after the chapter |

A copy has the 2 GB of the template unless a chapter changes it. All of them together would need 42 GB. You never need them together. The most that one chapter uses at the same time is about 13 GB: the four from this chapter with `loghost`, `office` and `vault`, or with `proxy` and `office`. For the university, switch off everything except `fw`, then 12 GB are enough. With 16 GB in the computer, that leaves a little for Proxmox itself. Every copy may grow to the 20 GB of its disk.

## Proving the separation

Chapter @risks said: a measure without proof is a hope. Now is the time to take that seriously. The claim is: "The lab does not reach my real network."

The command `ping` sends a request to a computer and waits for an answer. But a missing echo alone proves little. Maybe the network card is set up wrong, and `ping` would reach *nothing at all*. So every test that is supposed to fail needs a **counter-check** that must succeed.

Run these three tests on `admin`. Replace `192.168.1.1` with the address of your real router.

| No. | Command on `admin` | Expected | Meaning |
|---|---|---|---|
| 1 | `ping -c 3 10.10.10.1` | answer | Counter-check: the network card works |
| 2 | `ping -c 3 192.168.1.1` | no answer | The production network cannot be reached |
| 3 | `ping -c 3 10.10.20.10` | no answer | `fw` does not forward between the networks yet |

Repeat tests 1 and 2 on `guest` and `web`, each with its own gateway.

Also check the border from the other side. On the Proxmox host, no lab machine may be left on `vmbr0`:

```console {on="Proxmox VE"}
# for vm in 201 211 221 231; do qm config $vm | grep '^net'; done
```

Only `vmbr10`, `vmbr20` and `vmbr30` may appear in the output.

### If something is wrong

| What you see | Likely cause |
|---|---|
| Even test 1 fails | Wrong address, wrong card name or bridges mixed up |
| Test 2 succeeds | The machine still hangs on `vmbr0`. Shut it down at once and change the network |
| Test 3 succeeds | Forwarding is already switched on at `fw` |
| `ip` shows an address on `vmbr10` | The `post-up` line is missing or was not applied |

### Lab rules

The separation lasts only as long as you do not undo it yourself. These five rules apply to all lab exercises in this book:

1. No machine with a vulnerable application ever goes on `vmbr0`. If you need updates, reset it to "clean" and install the updates in the template.
2. No real data and no real passwords in the lab, not even "just for a quick test".
3. No shared folders and no shared clipboard between lab and workplace. Files come in only with the template, in `/opt/security-book-examples`.
4. A snapshot before every exercise. If something went wrong, or if you damaged something on purpose, you go back to it. What later chapters need, such as the ruleset from chapter @setting-up-pf, you keep and record with a new snapshot.
5. Attack exercises only against the addresses `10.10.10.0/24`, `10.10.20.0/24` and `10.10.30.0/24`. More lab areas are added later: `10.10.40.0/24` to `10.10.42.0/24` for the VPN (chapter @vpn), `10.10.50.0/24` for the logs (chapter @monitoring), `10.10.60.0/24` for the cluster (chapter @kubernetes) and `10.20.0.0/16` for the university network (chapter @university-network). Look at the address a second time before you press Enter.

## Exercise: Your lab

**Goal:** a lab that is proven to be separate, with a way back that you have tried.

**Part A: Building (about 2 to 3 hours).** Build the lab as in section @building-the-lab. Run the tests from section @proving-the-separation and record the command, what you expected and the result in a table. This table is your proof.

**Part B: The way back (10 minutes).** Delete something important on `web` on purpose, for example with `rm -r /etc/ssh`. Make sure first that you really are on `web`. Reset the machine to "clean" and check that everything is back. Once you have practiced this, you will experiment more boldly.

**Part C: Deciding (10 minutes).** Which of these ideas belong in the lab, and which do not?

1. You want to load the customer database of the office so that the exercise feels more real.
2. The vulnerable application on `web` is missing a package. You put the machine on `vmbr0` for five minutes.
3. You want to know whether an update disturbs the scanner in the office.

**Part D: The normal state (30 minutes).** Record what the lab looks like while nothing has happened yet. Later chapters compare with it.

1. On `web`, list all listening services with `ss -tulpn`. The container with Juice Shop must be running. How does it appear in the list?
2. Check with `nc -vz -w 3 10.10.30.10 22`, first from `web` itself and then from `admin`. Why does only one of them succeed? Think of the task of `fw` and of test 3.
3. On `admin`, use `ping -c 1 10.10.10.1` and `ip neigh show 10.10.10.1` to look up the remembered hardware address of `fw`. On the *console* of `fw`, compare it with the address that `ifconfig vio0` shows after `lladdr`.

Save all outputs with the date in the file name.

<details>
<summary>Hints</summary>

**Part C:**

1. No. Real data loses its protection in the lab: there are vulnerabilities there on purpose, and nobody has agreed to the new purpose. Invent customers, that is more fun anyway.
2. No. For these five minutes, an application that is vulnerable on purpose stands in your real network, and five minutes often turn into three weeks. Reset `web`, install the package in the template and clone again.
3. Partly. The lab shows whether the server starts after the update. You do not have the scanner there. For the rest, plan a quiet time, a way back and *one* change at a time.

**Part D:**

1. The container appears as an entry for `10.10.30.10:3000`. As the program you do not see "Juice Shop" but the helper program of Podman that passes the port on into the container. With containers, only `podman ps` tells you what is really behind it.
2. From `web` itself, the connection succeeds. From `admin`, it runs into the timeout, because `fw` does not forward packets between the networks yet. So the service is listening but cannot be reached from there.
3. Both values must be the same. If `ip neigh` shows nothing or `FAILED`, `fw` did not answer: is the machine running, and is `admin` on the right bridge? The console matters. If you sign in over the network, you may be asking the very one you distrust.

</details>

### How to check your solution

- Every test in the table has a counter-check.
- `qm config` shows `vmbr0` for no lab machine.
- The lists from Part D are saved with a date.
- The snapshot "clean" exists for all four machines, and you have used at least one of them successfully.

## Summary

- A lab needs a proven border and a way back.
- The border is made of bridges without a network card. No lab machine hangs on `vmbr0`.
- Virtual machines separate more strongly than containers. So vulnerable containers belong in a virtual machine of their own.
- Every test that is supposed to fail needs a counter-check that must succeed.
- Real data and real passwords stay outside.

### Review questions

1. Why is it not enough that `ping` gets no answer from the production network?
2. Why does the practice application not run directly on the Proxmox host, although that would be easier?
3. Why is a snapshot not a backup?
4. Do you need a permission to test for a port scan in the lab?

<details>
<summary>Answers</summary>

1. A network card that is set up wrong would not get an answer either. Only the counter-check shows that the machine can send and receive at all.
2. Containers share the kernel of their host. A breakout from the container would then directly hit the server with all the other machines.
3. It is on the same storage as the machine. If that fails, both are lost.
4. No, if the server belongs to you and the separation is proven. If it stands in a company or at a hosting provider, its owner has a say too.

</details>

### New terms

isolated lab, virtual machine, snapshot, hypervisor, container. Short explanations are in the glossary (chapter @glossary).

### What comes next

Your lab is up, and mistakes cost nothing there. `fw` does not forward anything yet and does not block anything yet. Before you work on that, you secure the way in: chapter @keys-and-certificates replaces the passwords for remote access with keys.

## Sources {-}

1. Proxmox VE Storage, table "Available storage types", <https://pve.proxmox.com/pve-docs/chapter-pvesm.html>

Technical basics: Proxmox VE Administration Guide, <https://pve.proxmox.com/pve-docs/>; OpenBSD FAQ, part 4 (installation) and part 6 (networking), <https://www.openbsd.org/faq/>; Podman documentation, <https://docs.podman.io>; OWASP Juice Shop, <https://hub.docker.com/r/bkimminich/juice-shop>.
