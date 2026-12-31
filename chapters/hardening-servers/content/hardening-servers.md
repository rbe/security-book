# Hardening Servers

**Learning goal:** After this chapter you can harden a server with a checklist, measure the improvement, write a host firewall with nftables and build a share in which every group may change only its own project.

**Prerequisites:** Chapters @keys-and-certificates, @host-firewalls and @setting-up-pf. Chapter @workplaces deals with workplaces and phones, chapter @office-email with email.

> **Tested with:** The output of Lynis shown here comes from version 3.0.9 on an Ubuntu test machine. The share and the permissions from section @a-share-with-group-permissions were checked with Samba 4.22 on Debian 13. The timer from section @changing-with-a-way-back ran on Debian 13.

## The same password three times

In the case study from chapter @university-network, a small detail decided how large the damage became [1]. On three servers there was a local administrator account. It came from somebody who had left long ago, the password was weak and the same on all three. Whoever found it on the first one had the other two for free.

No firewall would have changed that. **Hardening** means taking everything away from a system that it does not need, and setting up the rest in such a way that a mistake has as few consequences as possible. This can be put into a list, and a list can be worked through, measured and repeated.

## Attack surface and least privilege

Two terms carry the whole chapter.

The **attack surface** is the sum of all places where somebody could start: open ports, installed programs, user accounts, files with permissions that are too wide. A program that is not installed has no vulnerability and needs no update.

![Before and after hardening: many ways in become few](../images/attack-surface.svg)

*Figure: The same system before and after hardening. No single step is large, but the sum is.*

**Least privilege** means that every person and every program gets exactly what the task requires. Then a break-in stays small. To get more, the attacker has to clear another hurdle, **privilege escalation**, and that costs time and leaves traces.

## The seven steps

The order is sorted by benefit. If you have to stop after step 3, you have still achieved a lot.

### Step 1: Keep it up to date

Most successful attacks on servers use known vulnerabilities for which a fix has long existed. According to the numbers from chapter @risks, often only days lie between a vulnerability becoming known and its use. That is why security updates have to run by themselves.

| System | Automatic security updates |
|---|---|
| Debian, Ubuntu | `apt install unattended-upgrades`, then `dpkg-reconfigure -plow unattended-upgrades` |
| Fedora, Red Hat | `dnf install dnf-automatic`, then switch on the timer that belongs to it |
| OpenBSD | have `cron` report with `syspatch`, install after a short look |
| Windows | Windows Update, centrally controlled in companies |
| macOS | Automatic updates, switch on "Install Security Responses" |

Two things regularly go wrong here. A new kernel takes effect only after a **restart**. On Debian, the file `/var/run/reboot-required` tells you that one is due. And nobody updates the programs for you that you did *not* install through the package manager. Keep a list of them, including containers.

### Step 2: Leave things out

You know the procedure from chapter @network-and-command-line: list listening services, ask five questions, switch off. Here, removing is added:

```console {on="Debian 13"}
# ss -tulpn
# systemctl list-unit-files --type=service --state=enabled
# apt purge PACKAGE
# apt autoremove --purge
```

### Step 3: Access

- **Personal accounts.** "admin" and "tech" say nothing in the log. Accounts of people who have left are locked, ideally on their last working day:

  ```console {on="Debian 13"}
  # usermod --lock --expiredate 1 NAME
  ```

  Think of the SSH keys as well. A locked password alone does not prevent a login with a key. That is why the expiry date is added here.
- **SSH only with a key,** as in chapter @keys-and-certificates.
- **No password twice.** Local administrator accounts need a random password of their own on every computer. In Windows networks, the free function LAPS does this (section @laps-no-administrator-password-twice), which the university from the case study also introduced afterwards. Otherwise, a password manager for the team helps.
- **A second factor** for everything that can be reached from the internet, and for all administrators. A security key resists phishing best (section @yubikey-keys-you-can-touch).

A separate file for the SSH settings is useful. On Debian, `sshd` reads everything from `/etc/ssh/sshd_config.d/`:

```text {on="Debian 13, SSH" file="/etc/ssh/sshd_config.d/10-hardening.conf"}
# /etc/ssh/sshd_config.d/10-hardening.conf
PermitRootLogin no
PasswordAuthentication no
KbdInteractiveAuthentication no
AllowGroups ssh-users
MaxAuthTries 3
X11Forwarding no
```

`AllowGroups` is the strongest entry here: whoever is not in the group does not get in, not even with a forgotten account. Add yourself *before* you activate the file:

```console {on="Debian 13"}
# groupadd ssh-users
# usermod -aG ssh-users jonas
# sshd -t && systemctl reload ssh
```

### Step 4: Permissions

Work as a normal user and get administrator rights only for single commands. On Linux and macOS you do that with `sudo`, on OpenBSD with `doas`. Both can limit rights narrowly. The rule for `doas` in `/etc/doas.conf` almost reads like pf [2]:

```text {on="OpenBSD 8.0" file="/etc/doas.conf"}
permit persist jonas as root
permit nopass backup-reader as root cmd /usr/local/bin/send-backup
```

With this, the user `backup-reader` may run exactly *one* command. Always edit the corresponding file for `sudo` with `visudo`. The program checks it before saving. Otherwise, a typing error there can take all administrator rights away from you.

After that, look for files that anybody may change:

```console {on="Debian 13"}
# find / -xdev -type f -perm -0002 2>/dev/null
```

Services do not need administrator rights either. On Linux, `systemd-analyze security` shows how tightly each service is fenced in and makes suggestions.

### Step 5: Host firewall

Block everything incoming, permit what is needed, as in chapter @host-firewalls. That catches what was overlooked in step 2. For servers, section @the-host-firewall-on-servers shows the more precise way.

### Step 6: Data on the disk

Laptops are stolen, hard disks replaced. Encrypt the whole disk: BitLocker on Windows, FileVault on macOS, LUKS on Linux, `softraid` on OpenBSD. Keep the recovery key *outside* the device and try it out once.

Encryption protects a device that is switched off. If it is running and somebody is signed in, the data lies open. So for a server that is never switched off, it is not enough: there, narrow permissions protect, and you encrypt especially sensitive files one by one, for example with GPG from chapter @cryptography. The table in section @what-you-have-to-deliver shows which encryption helps against whom.

### Step 7: Logging and time

Make sure that the clock is right (`timedatectl` on Linux, `ntpctl -s status` on OpenBSD) and that the logs *leave* the computer. Whoever takes over a server deletes the traces there first. Chapter @monitoring shows how this is done.

## Measuring with Lynis

How do you know that the effort has achieved something? **Lynis** checks a system for several hundred points and runs on Linux, macOS and OpenBSD [3]:

```console {on="Debian 13"}
# lynis audit system --quick
```

In the lab, Lynis comes with the template. Everywhere else, `apt install lynis` brings it.

At the end there is a summary. On a freshly installed test machine, it looked like this:

```text {on="Debian 13"}
  Warnings (3):
  Suggestions (54):
  Hardening index : 58 [###########         ]
  Tests performed : 245
```

Every suggestion has an identifier, such as `DEB-0280`. With `lynis show details DEB-0280` you learn more.

> **Beware of the number.** The index is not a school grade. Some suggestions do not fit your system, others bring many points and little protection. A server with an index of 85 and a forgotten administrator account is worse off than one with 65 and none. Use the number only to compare *the same* system at two points in time.

Go through the suggestions and decide on each one: do it, reject it with a reason, or later. You write the rejected ones into the file `/etc/lynis/custom.prf`, and they disappear from the report:

```text {on="Debian 13" file="/etc/lynis/custom.prf"}
skip-test=DEB-0280
```

You find more detailed requirements in the CIS Benchmarks (Center for Internet Security) for many systems [4] and in the modules of the BSI. They are extensive. Do not adopt them blindly, read them as a collection of ideas.

## What is special about each system

| System | Especially worthwhile |
|---|---|
| **OpenBSD** | Already set up sparingly. Install little in addition, look through `rcctl ls on` |
| **Linux** | *Leave* the existing protection systems (AppArmor, SELinux) switched on. They limit what a program may do, even if it runs as root. "Switch off SELinux" is the worst advice in many guides |
| **Windows** | Users without administrator rights, block macros from the internet, remove the outdated version 1 of file sharing (SMBv1, Server Message Block), antivirus with central reporting (section @windows-workplaces) |
| **macOS** | FileVault, automatic updates, sharing off, programs only from verified sources |
| **Network devices** | Change the default password, administration only from the management zone, note the end of vendor support |

The last point applies to everything: when you buy something, note *until when* there are updates. After that, a device is no longer a bargain but a case for a zone of its own, like the one for building services in section @the-zones-of-a-university, or for the recycling center.

## The host firewall on servers

For workplaces, `ufw`, the Windows firewall and the one from macOS from chapter @host-firewalls are enough. On a Linux server, you want finer control, and you want the rules in a file that can be kept and compared.

The packet filter in the Linux kernel is called **nftables**. On today's systems, the older command `iptables` usually works as a translator in front of it, and in the end `ufw` and `firewalld` operate the same filter too. Decide on **one** way for each computer. The task is the same for both: everything incoming is blocked, only SSH from the network `10.10.10.0/24` is permitted, and `ping` is answered.

### The way with zones: firewalld

Fedora and Red Hat rely on `firewalld`. It assigns network cards to zones:

```console {on="Fedora, Red Hat, firewalld"}
# firewall-cmd --permanent --new-zone=management
# firewall-cmd --permanent --zone=management --add-source=10.10.10.0/24
# firewall-cmd --permanent --zone=management --add-service=ssh
# firewall-cmd --permanent --zone=public --remove-service=ssh
# firewall-cmd --reload
# firewall-cmd --list-all-zones
```

Mind the `--permanent`. Without it, a change applies at once but is gone after a restart. With it, it applies only after `--reload`.

### The direct way: nft

Usually it pays to use nftables directly. The whole configuration is in one readable file, `/etc/nftables.conf`. The first chain is the important one:

```text {on="Debian 13, nftables" file="/etc/nftables.conf"}
#!/usr/sbin/nft -f
flush ruleset

table inet filter {
  chain input {
    type filter hook input priority 0; policy drop;
    ct state established,related accept
    iif "lo" accept
    ct state invalid drop
    ip protocol icmp accept
    meta l4proto ipv6-icmp accept
    ip saddr 10.10.10.0/24 tcp dport 22 accept
    limit rate 5/minute log prefix "blocked: "
  }
```

The server passes nothing on for others, so the second chain has no rule at all. What the server sends itself is permitted:

```text {on="Debian 13, nftables" file="/etc/nftables.conf"}
  chain forward {
    type filter hook forward priority 0; policy drop;
  }
  chain output {
    type filter hook output priority 0; policy accept;
  }
}
```

You know much of this from pf, just in a different notation:

- The *first* matching rule decides, not the last one as with pf.
- `policy drop` is the counterpart to `block all`. It applies when *no* rule has matched.
- You have to write `ct state established,related accept` yourself. nftables remembers connections, but does not let answers through on its own. If this line is missing, nothing works at all.
- `table inet` applies to IPv4 *and* IPv6. A `table ip` would be blind to IPv6.
- The last line of the chain `input` logs what was blocked, at most five times a minute.

Check, load, switch on permanently:

```console {on="Debian 13, nftables"}
# nft -c -f /etc/nftables.conf
# (sleep 120; nft flush ruleset) &
# nft -f /etc/nftables.conf
# systemctl enable nftables
```

Here, the lifeline empties the entire ruleset after two minutes. In the lab, that is fine. On a real server, you load the previous file instead. Cancel it with `kill %1` as soon as the new login works.

In our replica, this ruleset on `guest` gave exactly the planned result:

| From | Port 22 | Port 3000 |
|---|---|---|
| `admin` (10.10.10.10) | open | filtered |
| `web` (10.10.30.10) | filtered | filtered |

> **Containers can get around the host firewall.** Docker redirects packets for a published port before `ufw` checks them. The container can then be reached although `ufw` supposedly blocks it. The chain `forward` in the ruleset above stops it, as section @containers-and-the-host-firewall shows. Do not rely on `ufw status`, measure from the outside. Bind ports to a specific address, as in chapter @lab with `-p 10.10.30.10:3000:3000`.

### pf and nft side by side

| Task | OpenBSD (pf) | Linux (nft) |
|---|---|---|
| Show rules | `pfctl -sr` | `nft list ruleset` |
| Check a file | `pfctl -nf FILE` | `nft -c -f FILE` |
| Load | `pfctl -f FILE` | `nft -f FILE` |
| Show connections | `pfctl -ss` | `conntrack -L` |
| Read the log | `tcpdump -i pflog0` | `journalctl -k` |
| Save the rules | copy the file | copy the file |

## A share with group permissions

In section @shared-drives-one-project-not-all you decided who may write to which folder: groups instead of people, writing only in your own project, no more changes once it is finished. Here you put that into practice on a Linux server, line by line.

### Creating folders and groups

The example shows a Linux server with Samba, the program that shares files for Windows, macOS and Linux. Jonas works on the project North, Mira on the project South. In the lab, `samba` and `smbclient` come with the template. On any other Debian server, you install them first:

```console {on="Debian 13, Samba"}
# groupadd office
# groupadd p-north
# groupadd p-south
# usermod -aG office,p-north jonas
# useradd --create-home --shell /usr/sbin/nologin --groups office,p-south mira
# install -d -m 0750 -o root -g office /srv/projects
# install -d -m 2775 -o root -g p-north /srv/projects/north
# install -d -m 2775 -o root -g p-south /srv/projects/south
```

Mira may store files but not sign in on the server. `nologin` takes care of that. The number `2775` reads like this: owner and group may write, everybody else may only read. The `2` in front is called **setgid**. It makes sure that new files belong to the *project group* and not to the private group of the person who created them. Without it, colleagues could not edit them. A folder like "Personnel" gets `2770`. Then everybody else does not even see the content.

### The share

Replace the content of `/etc/samba/smb.conf`:

```text {on="Debian 13, Samba" file="/etc/samba/smb.conf"}
[global]
    server role = standalone server
    server min protocol = SMB3
    server smb encrypt = required
    disable netbios = yes
    smb ports = 445
    load printers = no

[projects]
    path = /srv/projects
    valid users = @office
    read only = no
    inherit permissions = yes
    map archive = no
```

`read only = no` looks dangerous, but here it is not. Samba only opens the door, the permissions in the file system still decide. The stricter of the two always wins [5]. Thanks to `inherit permissions`, new files take over the permissions of their folder. Older protocols, unencrypted connections and logins without a password are ruled out.

Samba keeps passwords of its own. After that, you check the file and restart the service:

```console {on="Debian 13, Samba"}
# smbpasswd -a jonas
# smbpasswd -a mira
# testparm -s
# systemctl enable smbd
# systemctl restart smbd
```

Port 445 belongs in the rule matrix, from the workplaces to the file server. From the guest network and from the internet it stays closed.

### The proof

The same check as at the workplace also works without a second computer, with `smbclient`. Sign in as Mira and try to overwrite, rename and delete. Beforehand, Jonas put `plan.txt` into his folder.

```console {on="Debian 13, Samba"}
$ smbclient //127.0.0.1/projects -U mira
smb: \> cd north
smb: \north\> get plan.txt
getting file \north\plan.txt of size 5 as plan.txt
smb: \north\> put plan.txt
NT_STATUS_ACCESS_DENIED opening remote file \north\plan.txt
smb: \north\> rename plan.txt plan.txt.locked
NT_STATUS_ACCESS_DENIED renaming files \north\plan.txt -> \north\plan.txt.locked
smb: \north\> del plan.txt
NT_STATUS_ACCESS_DENIED deleting remote file \north\plan.txt
```

Reading works, changing does not. If Mira had opened the attachment, the project South would be encrypted and the project North unharmed.

### Closing projects

This is how you take the write permissions for a finished project away from everybody:

```console {on="Debian 13"}
# chown -R root:p-north /srv/projects/north
# chmod -R g-w /srv/projects/north
```

Both lines are needed. With `chmod` alone, people could go on changing the files they created themselves, because those still belong to them.

None of this protects against the `root` of this server. Only a backup that not even `root` can get at helps against that. You build one in chapter @server-backup.

## Right once, then always the same

Hardening a server by hand is a good exercise. By the tenth one, differences creep in. So put the steps into a script or into a tool like **Ansible**. That has three advantages: all systems are the same, the changes are in version control, and after an incident you rebuild instead of repairing. The university in the case study names exactly this as one reason why some things were running again quickly.

The template from chapter @lab is a small beginning. If you harden the *template*, all future copies are hardened.

## Changing with a way back

A hardened server does not stay that way if everybody changes something in passing. For the firewall, there is a fixed procedure for this (chapter @running-pf). On all other servers, the same idea is enough, graded by size:

| Change | Who agrees? | Where first? | Way back |
|---|---|---|---|
| **Small:** a new account, a security update | nobody, it was permitted once in advance | directly | known and already used |
| **Normal:** new service, new major version, new permissions | a second person | on a copy | snapshot or old file, tried out |
| **Urgent:** a vulnerability is being exploited right now | whoever is on call | directly | as for "normal", the approval comes the next day |

A normal change has six steps:

1. **Why?** One sentence, plus the day and who will notice something.
2. **Try it on the copy.** In Proxmox, `qm clone` gives you one within minutes. Separate it from the real network, otherwise it sends out real emails. The BSI demands a separate environment of its own for tests [6]. Real customer data does not belong in it.
3. **Have it checked.** Almost every service can read its configuration without using it.
4. **Prepare the way back** before you start.
5. **Change it and prove it.** Does the new thing work, and does the old one still work?
6. **Write it down:** what, when, who, result. An entry in Git is enough.

| Service | Checks without changing |
|---|---|
| SSH | `sshd -t` |
| nginx | `nginx -t` |
| nftables | `nft -c -f /etc/nftables.conf` |
| Samba | `testparm -s` |
| sudo | `visudo -c` |
| systemd | `systemd-analyze verify /etc/systemd/system/NAME.service` |

Correct spelling does not mean yet that you can get in afterwards. So for changes to your own access, you set a timer that puts everything back unless you switch it off:

```console {on="Debian 13"}
# cp -p /etc/ssh/sshd_config /root/sshd_config.old
# systemd-run --on-active=10min --unit=way-back \
    sh -c 'cp -p /root/sshd_config.old /etc/ssh/sshd_config; systemctl restart ssh'
```

Now you change the file, check it with `sshd -t`, restart `ssh` and sign in in a *second* window. If that works, you switch off the timer:

```console {on="Debian 13"}
# systemctl stop way-back.timer
```

If it does not work, you wait ten minutes.

## Exercise: Before and after

**Part A: Measuring (20 minutes).** Run Lynis on the Debian template. Save the index and the suggestions to a file with a date. Also write down the number of listening services, of enabled services and of accounts that can sign in.

```console {on="Debian 13"}
# lynis audit system --quick --no-colors > lynis-before.txt
# ss -tuln | tail -n +2 | wc -l
# systemctl list-unit-files --type=service --state=enabled | grep -c enabled
# grep -vE '(nologin|false)$' /etc/passwd
```

**Part B: Hardening (60 minutes).** Work through steps 1 to 5. Take a snapshot beforehand.

**Part C: Measuring again (15 minutes).** Compare the numbers. For three suggestions from Lynis that you do *not* follow, write a reason in one sentence each.

**Part D: The shared drive (45 minutes).** Set up the share from section @a-share-with-group-permissions on `web`. So that it can be reached only on the machine itself, add the lines `interfaces = lo` and `bind interfaces only = yes` in the section `[global]`. Carry out the proof as Mira. Then close the project North and show that Jonas cannot change anything there anymore either. Switch Samba off again at the end.

**Part E: The host firewall (60 minutes).** Carry out the task from section @the-host-firewall-on-servers on `guest` with nftables. So that you see the effect of the host firewall, you have to open the way temporarily on `fw`: from LAN and DMZ to the guest network, port 22. Carry out the proofs from `admin` and from `web`. After that, put the line `tcp dport 22 drop` into the nft file, once before and once after the permission. Predict the result beforehand and compare it with the exercise @exercise-from-the-matrix-to-the-passed-test, Part D. Finally, add a column "within the zone" to your rule matrix from chapter @planning-firewalls. What do devices in the same zone really need from each other?

**Part F: The timer (20 minutes).** On `web`, set the way back from section @changing-with-a-way-back to two minutes and put the SSH service on port 2222 on purpose. Do *not* switch off the timer. Prove with `ss -tln` that port 22 comes back by itself.

<details>
<summary>Hints</summary>

**Part D:** `ss -tlnp` shows only `127.0.0.1:445` for `smbd`. If Jonas can still overwrite a file after closing, the `chown` is missing. If Mira is already refused when connecting, she is missing from the group `office` or has no Samba password yet. Cleaning up: `systemctl disable --now smbd`, then `rm -r /srv/projects` and `userdel -r mira`.

**Part E:** Do not forget to remove the temporary rule on `fw` and to check the proof table from chapter @setting-up-pf once more. If the block stands before the permission, SSH is blocked, because the first matching rule decides. After it, it has no effect on the administration. With pf it was exactly the other way around. For workplaces, what devices in the same zone need from each other is usually "nothing". For servers, it can be database connections or backups, and those are named ones between certain computers.

**Part F:** `sshd -t` reports no error, because port 2222 is a valid setting. All the same, you could no longer get in from `admin`, because the ruleset and the host firewall permit only port 22. A check of the spelling does not find mistakes like this.

</details>

### How to check your solution

- Before and after stand side by side in numbers.
- You can still sign in after hardening, an account outside the group `ssh-users` cannot.
- A restart changes nothing about the result.
- `admin` reaches port 22 on `guest`, `web` does not. After a restart too.
- In somebody else's project, Mira can read but not change, rename or delete anything.

## Summary

- Hardening means leaving out what is not needed and limiting what remains.
- Security updates run automatically, and the restart is part of it.
- Personal accounts, no password twice, lock the accounts of people who leave at once.
- Permissions only as far as the task reaches.
- On Linux servers, the host firewall is in one nftables file: `inet` for both IP versions, existing connections permitted explicitly. Docker gets around `ufw`, so you measure from the outside.
- On shared drives, only the project group writes, and in finished projects nobody does.
- Lynis shows changes, not absolute security.
- A change begins with the way back. For your own access, a timer secures it.

### Review questions

1. Why is a program that is not installed better than an updated one?
2. A colleague leaves. You lock the password with `passwd -l`. Is that enough?
3. Which is more dangerous: a server with a Lynis index of 60 or one that has never been measured?
4. Why does the nft file say `table inet` and not `table ip`?
5. `ufw status` shows port 3000 as blocked, nmap reports it as open. How can that be?
6. You close a project with `chmod -R g-w`. Why can Jonas still change his old files?

<details>
<summary>Answers</summary>

1. It cannot contain an unknown vulnerability, needs no maintenance and never appears in any report again.
2. No. With an SSH key, the colleague may still be able to sign in. You also need an expiry date for the account or have to remove the key, and you have to end running sessions and access to other services.
3. That cannot be said, because you know nothing about the second one. The value of measuring lies in the knowledge, not in the number.
4. So that the same rules apply to IPv6 too.
5. Probably a container publishes the port, and its rules take effect before those of `ufw`.
6. They still belong to him, and for the owner, the group does not matter. Only `chown` takes them away from him.

</details>

### New terms

hardening, attack surface, least privilege, privilege escalation, nftables, setgid. Short explanations are in the glossary (chapter @glossary).

### What comes next

You have protected what can be protected. What is left is called residual risk. When everything else fails, the backup decides whether the incident becomes an anecdote or the end. In the case study, it saved the university. Chapter @server-backup builds one that not even an administrator on the server can delete. Before that, we turn to the programs that have to run on the hardened server: chapter @confining-services puts a fence around every service and every container.

## Sources {-}

1. Berliner Hochschule für Technik: Post-Mortem-Bericht zum Akira-Cyberangriff, April 29, 2024, <https://bht-berlin.de/fileadmin/oe/hrz/akira-post-mortem.pdf> (post-mortem report on the Akira cyberattack, in German)
2. OpenBSD manual pages doas.conf(5) and syspatch(8), <https://man.openbsd.org>
3. Lynis, <https://cisofy.com/lynis/>
4. CIS Benchmarks, <https://www.cisecurity.org/cis-benchmarks>
5. Samba: manual page smb.conf(5), <https://www.samba.org/samba/docs/current/man-html/smb.conf.5.html>
6. BSI: IT-Grundschutz-Kompendium, Edition 2023, Bausteine OPS.1.1.3 Patch- und Änderungsmanagement and OPS.1.1.6 Software-Tests und -Freigaben, requirement A13, <https://www.bsi.bund.de/SharedDocs/Downloads/DE/BSI/Grundschutz/IT-GS-Kompendium/XML_Kompendium_2023.xml?__blob=publicationFile&v=4> (modules on patch and change management and on software tests and releases, in German)
