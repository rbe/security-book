# Confining Services and Containers

**Learning goal:** After this chapter you can confine a service and a container so tightly that an intruder can do little in them, and check whether both still work afterwards and from where they can be reached.

**Prerequisites:** Chapters @lab, @setting-up-pf and @hardening-servers.

> **Tested with:** All examples for Linux ran in December 2026 on Debian 13 with systemd 257, Podman 5.4.2 and Docker 26.1.5, but in a test machine and not in the lab on Proxmox. The list of processes comes from OpenBSD 8.0. That Podman renews images by itself, and the firewall of Proxmox, are only taken from the documentation. The runs used the image of Juice Shop that was current then, not the pinned version.

## The hour before the update

At nine o'clock, there is a vulnerability in nginx in the news. By ten, Jonas has installed the update. The boss is satisfied, Mira keeps asking: "And if somebody was in there at half past nine? What could they have done?"

Jonas does not know. So he tries it out. On the web server, he opens a shell with the user that nginx works as, and looks around. He can read the names of all accounts. He gets into two home directories because everybody can read them. He puts a program into `/tmp` and starts it. He opens a connection to the database and one to an arbitrary computer on the internet.

The web server needs none of this. Nobody has forbidden it.

## What a hijacked service can still do

Chapter @hardening-servers takes everything away from a system that it does not need. Here we deal with what remains: programs that have to run and be reachable from the network. At some point, one of them will have a vulnerability. Then what counts is what it may do.

![A service with four fences: files, network, privileges and kernel](../images/four-fences.svg)

*Figure: Four fences around a service. Whoever takes over the service stands in the same cage.*

| Fence | Question | A web server as an example |
|---|---|---|
| **Files** | What may it read, what may it change? | read pages, write only logs |
| **Network** | Who may it talk to? | answer on ports 80 and 443 |
| **Privileges** | Which special privileges (capabilities) does it have? | open a port below 1024 |
| **Kernel** | Which system calls may it use? | none for loading kernel modules |

A **capability** is a piece of the power of `root`. Linux has split it into about forty parts, so that a service gets only what it needs. A **system call** is a program's request to the kernel to do something, for example to open a file.

## Programs that confine themselves

On OpenBSD, the developers build the cage into the program. There are two system calls for this:

- With **pledge**, a program promises what it will still do from now on, for example only read and calculate. If it breaks the promise, the kernel ends it. The promise cannot be taken back [1].
- With **unveil**, it names the paths it needs. After that, the rest of the file system no longer exists for this program [2].

You do not have to set anything for this. You can look at it on `fw`:

```console {on="fw, OpenBSD 8.0"}
# ps -ax -o stat,command
```

In the first column, `p` stands for pledge and `U` for unveil. On our freshly installed machine, 26 processes had a `p`. Among those without a `p` were `init` and the `sshd` that waits for new connections. For every login, it has to start a process with new privileges, and so it cannot easily commit itself.

On Linux there are similar means. But often nobody takes care of them if you do not:

| OpenBSD | Linux | Who takes care of it? |
|---|---|---|
| `pledge` | **seccomp**: the kernel permits only certain system calls | the program, otherwise you with `SystemCallFilter=` |
| `unveil` | **Landlock**, since Linux 5.13 [3] | the program, otherwise you with `ProtectSystem=` and `ProtectHome=` |
| separated privileges in services | a user of its own, few capabilities | you, for each service |
| no counterpart | AppArmor or SELinux: rules for each program from outside | the distribution, as far as there are profiles |
| `syspatch` | automatic updates | you switch them on and check whether they run |

The difference lies in the knowledge. The developer knows what the program needs and delivers the cage with every update. You build it from the outside, try it out and maintain it yourself.

## Putting a fence around a Linux service

Start with the services that can be reached from the network. Before that, you should have done what brings more and makes less work: remove packages you do not need, install security updates automatically and set a date for restarts, leave AppArmor or SELinux switched on. `apt-config dump APT::Periodic::Unattended-Upgrade` tells you whether Debian updates itself. If there is no line or a `0`, it does not.

### The fence

On Debian, systemd starts the services and can confine each of them in the process. You write the fence into a file of its own next to the one from the package, and so it survives updates. For nginx, it is called `/etc/systemd/system/nginx.service.d/fence.conf`:

```text {on="web, Debian 13, nginx" file="/etc/systemd/system/nginx.service.d/fence.conf"}
[Service]
NoNewPrivileges=yes
ProtectSystem=strict
ReadWritePaths=/run /var/log/nginx /var/lib/nginx
ProtectHome=yes
PrivateTmp=yes
PrivateDevices=yes
ProtectKernelTunables=yes
ProtectKernelModules=yes
ProtectControlGroups=yes
CapabilityBoundingSet=CAP_NET_BIND_SERVICE CAP_SETUID CAP_SETGID CAP_DAC_OVERRIDE
RestrictAddressFamilies=AF_INET AF_INET6 AF_UNIX
MemoryDenyWriteExecute=yes
SystemCallArchitectures=native
SystemCallFilter=@system-service
```

| Line | Effect [4] |
|---|---|
| `ProtectSystem=strict` | The whole file system is write-protected for the service |
| `ReadWritePaths=` | the exceptions to this |
| `ProtectHome=`, `PrivateTmp=` | Home directories are empty, `/tmp` belongs to it alone |
| `NoNewPrivileges=` | No program that it starts gets more privileges than it has itself |
| `CapabilityBoundingSet=` | There are no more special privileges for it than these, not even as `root` |
| `RestrictAddressFamilies=` | Only IPv4, IPv6 and connections within the computer |
| `SystemCallFilter=` | Only the system calls that an ordinary service needs |

Read it in, restart, use it:

```console {on="web, Debian 13, nginx"}
# systemctl daemon-reload
# systemctl restart nginx
$ curl -s -o /dev/null -w '%{http_code}\n' http://127.0.0.1/
```

### Too tight, and what then

Our first attempt looked different. `CapabilityBoundingSet=` was empty, as many guides suggest. nginx did not start anymore:

```text {on="web, Debian 13, nginx"}
open() "/var/log/nginx/error.log" failed (13: Permission denied)
```

nginx starts as `root` and then switches to the user `www-data`. But without capabilities, not even `root` may open files that belong to others, and the log belongs to `www-data`. The four privileges in the file above are what nginx really needs at startup.

These messages are a good signpost. You find them with `journalctl -u nginx`:

| Message | What is missing |
|---|---|
| `(13: Permission denied)` | a capability or a file permission |
| `(30: Read-only file system)` | a path in `ReadWritePaths=` |
| `(97: Address family not supported by protocol)` | an entry in `RestrictAddressFamilies=` |

Only ever take back *one* line, and with a `#` write a line on why. If you delete the whole file at the first error, you have no fence again.

### What the score says

```console {on="web, Debian 13, nginx"}
$ systemd-analyze security nginx
```

Before, we got 9.6 with the word `UNSAFE`, afterwards 3.8 with `OK`. Smaller is better. The program only counts which switches are set. Whether the service still runs and whether the fence holds, you have to try out yourself. You do that in the exercise.

Nor does a fence replace a network rule. Who the web server may talk to in your own network is still decided by `fw`.

> **Alpine Linux** does not use systemd. There, OpenRC starts the services. It can set users and capabilities, but according to its manual it knows no filter for system calls and no write-protected file system [5].

## Tightening containers

A container already is a cage, just with the door wide open. All containers share the kernel of the host, and by default the user inside is usually `root`. How to build an image yourself is described in the chapter ["Containers: it runs the same everywhere"](https://github.com/rbe/software-development-book/blob/main/chapters/containers/content/containers.md) of *Art of Coding*, our book on software development. Here it is about running it, and a few switches change a lot. This is what we measured with Podman and the small image `alpine:3.23`:

| In the container | Default | Tightened |
|---|---|---|
| User | `root` (0) | 1000 |
| Create a file in `/bin` | works | `Read-only file system` |
| Change the owner of a file | works | `Operation not permitted` |
| Capabilities | eleven | none |
| Write to `/tmp` | works | works |

Tightened means:

```console {on="web, Debian 13, Podman"}
$ podman run --rm --read-only --tmpfs /tmp --cap-drop=all \
    --security-opt no-new-privileges --user 1000:1000 \
    --memory 128m --pids-limit 50 docker.io/library/alpine:3.23 id -u
```

Not every application can take this. The Juice Shop from chapter @lab ran with `--cap-drop=all` and `no-new-privileges` without a murmur. With `--read-only`, it quit after a few seconds because it writes its log next to the program. In that case, you take back this one switch and note the reason. `--privileged` is not a solution for such cases. It removes the protection almost completely.

### Without administrator rights

The most important switch is not in the command at all: *who* enters it. If you start Podman as Jonas, the process on the host belongs to Jonas as well, even if it thinks it is `root` in the container. If you start it as `root`, it is `root` outside too. If somebody breaks out, that makes all the difference. That is why the lab starts its containers as a normal user.

In November 2025, this mattered. `runc`, which starts the containers for Docker, for most Kubernetes clusters and on some systems for Podman, had two race conditions (section @attacks-on-programs): whoever could influence the start of a container swapped a file for a link at the right moment and got out to the host (`CVE-2025-31133` and `CVE-2025-52565`). According to the maintainers, it helps against both if `root` in the container is a different user on the host [10]. With Podman as Jonas, that is always so.

### Six rules for operation

1. **Known source, fixed version.** An image comes from a source you know and has a version number instead of `latest`. The BSI's IT-Grundschutz demands this too (SYS.1.6.A6) [6].
2. **Plan updates.** An image does not update itself. You fetch it again and restart the container. This belongs in the plan from chapter @vulnerabilities. Podman does the work for you with `AutoUpdate=registry`, if you trust the publisher [7].
3. **No passwords in the image** (SYS.1.6.A8) [6]. `podman secret create db file` stores one, `--secret db` hands it into the container as `/run/secrets/db`.
4. **Mount only the folders that are needed,** read-only if possible (`:ro`). Never the folder in which the host has its configuration, and never the socket of Docker. Whoever operates it is `root` on the host.
5. **Set limits** for memory and processes. A container that runs wild should not take the others down with it.
6. **Bind ports to an address,** as in chapter @lab with `-p 10.10.30.10:3000:3000`. Without an address, the port listens on all of them.

### As a service, with all switches in one file

Nobody types a long command line the same way twice. Podman can start a container as a systemd service. The file `~/.config/containers/systemd/juice.container` records everything:

```text {on="web, Debian 13, Podman" file="~/.config/containers/systemd/juice.container"}
[Unit]
Description=Juice Shop

[Container]
Image=docker.io/bkimminich/juice-shop:v20.5.0
PublishPort=10.10.30.10:3000:3000
DropCapability=all
NoNewPrivileges=true
PidsLimit=100
PodmanArgs=--memory=512m
# ReadOnly=true is missing: the application writes logs next to the program.
```

These are the same switches as on the command line. The rest of the file is for systemd: restart after a crash, and start with the user's other services:

```text {on="web, Debian 13, Podman" file="~/.config/containers/systemd/juice.container"}
[Service]
Restart=on-failure

[Install]
WantedBy=default.target
```

Then load the file and start the service:

```console {on="web, Debian 13, Podman"}
$ systemctl --user daemon-reload
$ systemctl --user start juice
# loginctl enable-linger jonas
```

You enter the last line as `root`. Without it, systemd ends Jonas's services as soon as Jonas signs out. With it, the container also starts after a restart of the computer.

## Containers and the host firewall

One warning from chapter @hardening-servers was that containers can get around the host firewall. When does that happen? We published a web server in a container three times and each time requested the page from another computer. The port was not permitted in either of the two firewalls.

| Started with | without firewall | `ufw` on | ruleset from chapter @hardening-servers |
|---|---|---|---|
| Docker | reachable | **reachable** | blocked |
| Podman as `root` | reachable | blocked | blocked |
| Podman as Jonas | reachable | blocked | blocked |

![The way of a packet to the container: past ufw, but through the chain forward](../images/path-to-the-container.svg)

*Figure: Docker redirects the packet before `ufw` applies its rules for incoming connections. A chain `forward` of your own with `policy drop` stops it all the same.*

With Docker, a published port is a redirection. The packet no longer goes *to* the host, it goes *through* it, and the permissions of `ufw` apply only to the first case. Docker says so itself in its documentation [8]. The ruleset from chapter @hardening-servers has a chain `forward` of its own that discards everything. In nftables, that is final, even if Docker permits the packet in its own table.

The opposite mistake follows from this: with this ruleset, the container that you *want* to publish is closed as well. You have to permit it at the place its traffic runs through.

| Started with | Chain | Port in the rule |
|---|---|---|
| Podman as a normal user | `input` | the published one, here 3000 |
| Podman as `root`, Docker | `forward` | the one *in* the container, because the redirection has already happened |

In `forward`, you again need the line `ct state established,related accept` for this, otherwise the answers get stuck.

> **Careful:** `flush ruleset` at the beginning of the file empties *all* tables, including those of Podman and Docker. After that, in our test, the container of Podman as `root` could no longer be reached, although no rule blocked it. `podman network reload --all` creates its rules again, Docker you restart. This does not affect containers without administrator rights.

By the way, `nmap` would have deceived you here. The port was still shown as `open`, because Podman keeps it occupied on the host. All the same, no answer came. So check both, the port and the service behind it.

## The host below it all

Whoever takes over the Proxmox host has every machine on it, including the firewall and the vault. That is why chapter @central-login assigned it to tier 0. For operation, this means:

- **Administration only from the management zone** (SYS.1.5.A5) [6]. For Proxmox, that is port 8006 and SSH.
- **No applications on the host.** No "little container on the side" either.
- **No machine with cards in two zones,** except the firewall. Any other one is a bridge past it (SYS.1.5.A4) [6].
- **Zones with very different protection requirements on one host** are a decision (SYS.1.5.A15) [6]. Separate them onto two devices, or write down why not and who wants it that way.

Proxmox comes with a firewall of its own. It is off after the installation. If you switch it on in `/etc/pve/firewall/cluster.fw`, it blocks connections from outside, but still lets the *whole* network in which the host stands reach the administration [9]. In an office with a separate management zone, that fits. If the host hangs among all the workplaces, it helps little. Further permitted computers go into the group `management`:

```text {on="Proxmox VE, firewall" file="/etc/pve/firewall/cluster.fw"}
[OPTIONS]
enable: 1

[IPSET management]
192.168.1.20 # computer of Jonas
```

Before you switch it on, keep an SSH connection to the host open, Proxmox recommends this too [9]. Otherwise the scene from chapter @setting-up-pf repeats itself, only with all machines at once.

## Exercise: Confining a web server and a container

Everything happens on `web`. Take a snapshot of the machine beforehand.

**Part A: What OpenBSD already does (10 minutes).** Have the processes shown on `fw`. How many have a `p`, how many a `U`? Look for two without a `p` and consider why.

**Part B: Fencing in nginx (45 minutes).** Start nginx with `systemctl start nginx` and note the score from `systemd-analyze security nginx`. Create `fence.conf`, restart and check the page. Then the counter-check. This command starts a shell behind two lines of the same fence:

```console {on="web, Debian 13"}
# systemd-run --quiet --pipe --wait -p ProtectSystem=strict \
    -p ReadWritePaths=/var/log/nginx \
    sh -c 'touch /etc/probe; touch /var/log/nginx/probe && echo works'
```

After that, go too far on purpose: remove `AF_INET` and `AF_INET6`, restart and find the fault only with `journalctl`. Undo the change.

**Part C: Tightening the Juice Shop (45 minutes).** Stop the container `juice` and start the application as a service with the file `juice.container`. Measure with nmap and with `curl` from `admin`. Then try `ReadOnly=true`. How do you recognize what goes wrong?

**Part D: The wrong port (20 minutes).** Start a second container without an address, that is, with `PublishPort=3001:3000`. Predict what `ss -tlnp` shows on `web` and what nmap shows from `guest` before you measure. Then clean up: end the services, stop nginx with `systemctl stop nginx`, `podman start juice`.

<details>
<summary>Hints</summary>

**Part A:** The numbers depend on which services are running. `init`, for example, which starts all the others, works without a `p`, and so does the waiting `sshd`.

**Part B:** Inside the fence, the first command ends with `Read-only file system`, the second reports `works`. Without the two address families, the log says `socket() 0.0.0.0:80 failed (97: Address family not supported by protocol)`.

**Part C:** With `ReadOnly=true`, nobody answers, and the service starts again and again. `journalctl --user -u juice` names the log file that it could not create.

**Part D:** `ss` shows no single address for port 3001, the port listens on all of them. From `guest`, it is `filtered` all the same, because `fw` lets only 3000 through. On a computer without `fw` in front of it, it would be open.

</details>

### How to check your solution

| Check | Expected |
|---|---|
| nginx in the fence, request the page | 200 |
| Score before and after | drops clearly |
| write to `/etc` behind the fence | `Read-only file system` |
| Juice Shop as a service, from `admin` | 200 |
| `podman inspect systemd-juice --format '{{.EffectiveCaps}}'` | `[]` |

## Summary

- For every service on the network, ask what somebody inside it could still do: files, network, privileges, kernel.
- On OpenBSD, many programs confine themselves with `pledge` and `unveil`. On Linux, you set the switches from the outside.
- A fence is too tight until it fits. Take back single lines and note the reason.
- Containers run without administrator rights, without capabilities, with a fixed version and with a port bound to one address.
- Docker publishes ports past `ufw`. A chain `forward` of your own with `policy drop` stops them.
- The host can be reached only from the management zone and runs nothing itself.

### Review questions

1. After being fenced in, a service no longer starts and reports `(30: Read-only file system)`. What do you do?
2. `systemd-analyze security` gives a 2.1. Does that make the service secure?
3. In the container, `id` reports the user `root`. What does it depend on how bad that is?
4. `ufw status` does not show port 8080 as permitted. From the outside, it is open all the same. What is probably running on the server?
5. After you load new nftables rules, a container no longer answers, but nmap shows the port as `open`. What can be the cause?

<details>
<summary>Answers</summary>

1. Enter the path from the message in `ReadWritePaths=`, if the service is right to write there.
2. That does not tell you. The number counts the switches that are set. Only the counter-check shows whether the fence fits the service.
3. On who started the container. With a normal user, the process on the host is that user's process, with `root` it is `root` there too. The capabilities come on top of that.
4. Docker with a published port.
5. `flush ruleset` has also deleted Podman's redirection. Podman still keeps the port occupied on the host.

</details>

### New terms

pledge, unveil, seccomp, Landlock, capability, system call. Short explanations are in the glossary (chapter @glossary).

### What comes next

You now have ready-made services and containers under control. The most dangerous lines on a server are often the ones written in-house, and chapter @own-scripts is about those. Later on, chapter @kubernetes shows the same switches under different names, for many containers on several computers, and chapter @ai-agents puts the same fence around AI agents.

## Sources {-}

1. OpenBSD manual page pledge(2), <https://man.openbsd.org/pledge.2>
2. OpenBSD manual page unveil(2), <https://man.openbsd.org/unveil.2>
3. Linux kernel: Landlock, <https://docs.kernel.org/userspace-api/landlock.html>
4. Debian manual page systemd.exec(5), <https://manpages.debian.org/trixie/systemd/systemd.exec.5.en.html>
5. OpenRC: supervise-daemon(8), <https://manpages.debian.org/trixie/openrc/supervise-daemon.8.en.html>
6. BSI: IT-Grundschutz-Kompendium, Edition 2023, Bausteine SYS.1.5 and SYS.1.6, <https://www.bsi.bund.de/SharedDocs/Downloads/DE/BSI/Grundschutz/IT-GS-Kompendium/XML_Kompendium_2023.xml?__blob=publicationFile&v=4> (modules on virtualization and containers, in German)
7. Podman: podman-container.unit(5), <https://docs.podman.io/en/latest/markdown/podman-container.unit.5.html>
8. Docker: Packet filtering and firewalls, <https://docs.docker.com/engine/network/packet-filtering-firewalls/>
9. Proxmox VE: pve-firewall(8), <https://pve.proxmox.com/pve-docs/pve-firewall.8.html>
10. runc: container breakout vulnerabilities, oss-security, November 5, 2025, <https://www.openwall.com/lists/oss-security/2025/11/05/3>
