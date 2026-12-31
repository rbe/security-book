# Rented Servers in the Cloud

**Learning goal:** After this chapter you can order a server from a cloud provider in such a way that it is hardened at its very first start, coordinate the provider's firewall with your own, and protect the account on which everything depends.

**Prerequisites:** Chapters @keys-and-certificates, @planning-firewalls and @hardening-servers. Chapter @office-cloud deals with ready-made cloud services such as mailboxes and file storage. The exercise runs in the lab, you do not need an account with a provider.

> **Tested with:** The startup file and the rule against the metadata service ran in December 2026 on Debian 13 with cloud-init 25.1.4, not in the lab on Proxmox and not at a provider. The test machine could not download any packages, `nftables` was already installed. The firewall in the file ran between simulated computers, with one of them as a container behind the server. The details about Hetzner and AWS come from their documentation. They are here as examples and are not a recommendation.

## Four minutes to a server

A client wants to turn the model of the new school in the browser by Friday. The office has no room for it, and nobody should be let into its own network. Jonas creates an account with a provider, chooses Debian, clicks "Create", and after four minutes has a server with a public address.

Then Jonas sees the second button. "Delete" takes no longer either, for the server together with its disk, and nobody needs a key to the server room. The password that Jonas chose in a hurry earlier is enough.

## What is different from your own rack?

With a ready-made service, the provider takes care of almost everything. With a rented server, it takes care of the building, power, hardware and the separation between customers. **From the operating system upward, you alone are responsible:** updates, accounts, services, logs, backup.

| In your own rack | At the provider |
|---|---|
| The server stands behind your firewall | From the first second, it has a public address |
| Whoever gets into the room gets at the disk | Whoever gets into the account gets at the disk |
| A new server is a purchase | A new server is a click, a forgotten one too |
| You see what is standing around | You see it on the invoice |

## The account is the new server room

Whoever has the account with the provider does not need to attack your server. A snapshot of the disk, mounted on a server of their own, shows everything. So protect it better than any single server:

1. **A second factor for everybody,** ideally a security key. Nobody uses the main account in everyday life (section @the-administrator-accounts).
2. **Separate projects.** Testing and production are in different projects or accounts. Then an experiment cannot delete production.
3. **Treat API tokens like keys.** Programs use them to control the provider without a second factor. Grant only read rights where reading is enough. Hetzner, for example, distinguishes "Read" and "Read & Write" [1]. Chapter @own-scripts says where they may be kept.
4. Switch on **deletion protection** where it exists.
5. **A backup outside the account.** Snapshots at the same provider disappear with the account. Chapter @server-backup fetches the data from outside.
6. **Cost alert.** An unusual invoice is often the first sign that somebody else is starting servers on your account.

## In front of the server and on it: the firewalls

The provider has a firewall *in front of* your server, and on the server your own is running. Use both:

![The internet comes through two firewalls, the second server in the private network only through one, and the account stands above everything](../images/provider-firewall.svg)

*Figure: One firewall sees the traffic from outside, the other also that from the neighbor. The account can switch off both.*

| | Firewall of the provider | Firewall on the server |
|---|---|---|
| Works when the server has been taken over | yes, the intruder cannot get at it | no, `root` switches it off |
| Works between your servers in the private network | depending on the provider **not** | yes |
| Knows users and programs | no | yes |
| Applies as soon as the server starts | yes, if you assign it *beforehand* | only once it is set up |

**Look up the default.** At Hetzner, as soon as a firewall is assigned, everything incoming is blocked and everything outgoing permitted if there is no rule. It does not filter traffic in the private network [2]. At AWS, a new *security group* also starts without an incoming rule and with outgoing traffic permitted [3]. In both cases, the way *out* stays open, which concerns principle 3 from chapter @planning-firewalls. Close it by hand except for updates, name resolution and time. The file in the next section does the same on the server, but a program that has become `root` there can open it again. The provider's firewall stays closed then.

For the matrix, the provider is a zone of its own with low trust. The rented server starts no connection into the office. It is managed over the VPN, or with SSH only from the fixed address of the office.

## Born hardened: cloud-init

Between the first start and your first move, the server stands on the network unprotected. **cloud-init** closes this gap: when you order, almost all providers give the server a text file, the *user data*, and the program works through it at the first start. Here is one in five pieces, which belong in the same file:

```yaml {on="cloud-init" file="user-data"}
#cloud-config
package_update: true
package_upgrade: true
packages: [nftables, unattended-upgrades]

manage_etc_hosts: true
ssh_pwauth: false
disable_root: true
users:
  - name: jonas
    shell: /bin/bash
    lock_passwd: true
    sudo: "ALL=(ALL) NOPASSWD:ALL"
    ssh_authorized_keys:
      - ssh-ed25519 AAAA…YOUR-KEY… jonas@admin
```

After the updates and the account, the file writes two others. The first one closes the login as `root` over SSH:

```yaml {on="cloud-init" file="user-data"}
write_files:
  - path: /etc/ssh/sshd_config.d/10-rental.conf
    content: |
      PermitRootLogin no
```

The second one is the host firewall. From outside, only ping gets in, and SSH from a single address. `203.0.113.5` is a placeholder for the fixed address of your office:

```yaml {on="cloud-init" file="user-data"}
  - path: /etc/nftables.conf
    permissions: "0755"
    content: |
      #!/usr/sbin/nft -f
      flush ruleset
      table inet host {
        chain input {
          type filter hook input priority filter; policy drop;
          iif "lo" accept
          ct state established,related accept
          icmp type echo-request accept
          icmpv6 type { echo-request, nd-neighbor-solicit, nd-neighbor-advert, nd-router-advert } accept
          ip saddr 203.0.113.5 tcp dport 22 accept
        }
```

The way out is closed too. The first rule concerns the metadata service, which the next section explains. After that come name resolution (53), addresses (67, 547) and time (123). Only `root` and `_apt`, the user that fetches packages, may open web addresses, because updates come from there:

```yaml {on="cloud-init" file="user-data"}
        chain output {
          type filter hook output priority filter; policy drop;
          ip daddr 169.254.169.254 tcp dport 80 meta skuid != 0 counter reject
          oif "lo" accept
          ct state established,related accept
          icmpv6 type { nd-neighbor-solicit, nd-neighbor-advert, nd-router-solicit } accept
          udp dport { 53, 67, 123, 547 } accept
          tcp dport 53 accept
          meta skuid { root, _apt } tcp dport { 80, 443 } accept
          counter reject
        }
```

Containers with a network of their own do not pass the chain `output`. Their packets are forwarded, so they need the rule for the metadata service a second time. The last section, `runcmd`, puts everything into effect:

```yaml {on="cloud-init" file="user-data"}
        chain forward {
          type filter hook forward priority filter; policy accept;
          ip daddr 169.254.169.254 tcp dport 80 counter reject
        }
      }
runcmd:
  - systemctl enable --now nftables
  - systemctl restart ssh
```

If your application needs another way out, for example to a mail server, add a line for exactly this port. Everything else that containers send out passes here, so for them only the provider's firewall closes the way out.

> **Careful:** If the address of your office changes, you are locked out. If you have no fixed address, put the address of your VPN server there. The way back leads through the console or the rescue system of the provider, or you order the server again.

In a minute, the file does what took an afternoon in chapter @hardening-servers: updates, an account of your own with a key, no login with a password or as `root`, a host firewall. Because it is text, it is kept in version control, and the second server becomes like the first. A damaged server is deleted and born again.

Here, Jonas may use `sudo` without a password, because the account has none. So the key is worth as much as `root`. Take one on a security key.

> **No secrets in this file.** The documentation of cloud-init warns against it: depending on the provider, others can read it too [4]. The server fetches a password or token only after the start, or you bring it over SSH.

Check the file before you use it:

```console {on="cloud-init"}
$ cloud-init schema --config-file user-data
Valid schema user-data
```

With a typing error, it says, for example, `ssh_pwauthh: Additional properties are not allowed`. Without this check, the server would start, skip the line and go on permitting passwords.

**The first call.** A new server has new host keys. cloud-init writes their fingerprints to the console, which you see in the browser at the provider. Compare them at the first login (section @ssh-remote-access-with-a-key).

## The address that knows everything

How does cloud-init know its file? It asks `http://169.254.169.254`. At this address, every server reaches the provider's **metadata service**. It says what the server is called and what was in the user data, and at large providers it also gives out an access key to the account, if the server was given one.

The service does not ask *which* program is asking. If your web application retrieves addresses that a stranger slips it (server-side request forgery, SSRF, more in chapter @untrusted-input), it fetches this key for the attacker. Three things help against that:

1. **Give the server no rights to the account,** or only the one it needs.
2. **Demand the new version.** At AWS, it is called IMDSv2. The server first has to fetch a session token with a `PUT` request, and the service refuses requests with the header `X-Forwarded-For` [5]. Most SSRF vulnerabilities cannot manage that. Check the setting, because according to the documentation both versions are permitted if nothing else is specified [6].
3. **Only `root` may ask.** The chains `output` and `forward` in the file above do that. A service that runs under a user of its own is refused, and so is every container, even one that is `root` inside. A service that runs directly on the server as `root` still gets an answer. That is one more reason not to have one.

## What is often left open

- **Storage for files** (object storage, "bucket"). One check mark makes the content readable for everybody. Check it from a foreign network without signing in.
- **Databases with a public address.** They belong in the private network, and even there they still need the host firewall.
- **The forgotten test server.** When you order a server, give each one a name, a responsible person and an end date as a label.
- **DNS entries without a server.** You cancel the server, `model.planning-office.example` goes on pointing to its address, and the next customer gets that address. Their page appears under your name. Delete the entry first and then the server.
- **Old snapshots.** They contain everything that was on the disk at the time.

**Personal data** on a rented server needs a data processing agreement. The questions about that and about moving are in section @buying-in-and-moving-out-again.

## Exercise: A server that sets itself up

In the lab, Proxmox plays the provider. The file is in a folder on the hard disk instead of in the metadata service. cloud-init calls this *NoCloud*.

**Part A: The matrix (20 minutes).** Enter the rented server for the school model in your matrix from chapter @planning-firewalls: who may reach it, where may it go? For every rule, write down which of the two firewalls puts it into effect.

**Part B: Ordering (30 minutes).** Create a machine `rental` with the number 240 from the template and leave it on `vmbr0`, because it needs the internet. Install cloud-init:

```console {on="Proxmox VE"}
# qm clone 900 240 --name rental --full
# qm start 240
```

The other commands run on the new machine:

```console {on="rental, Debian 13"}
rental# apt update && apt install cloud-init
rental# mkdir -p /var/lib/cloud/seed/nocloud
rental# printf 'instance-id: rental-1\nlocal-hostname: rental\n' \
    > /var/lib/cloud/seed/nocloud/meta-data
```

Save the file from section @born-hardened-cloud-init as `/var/lib/cloud/seed/nocloud/user-data`, with *your* public key, and with the address of your computer instead of `203.0.113.5`. Check it and restart:

```console {on="rental, Debian 13"}
rental# cloud-init schema --config-file /var/lib/cloud/seed/nocloud/user-data
rental# reboot
```

**Part C: Proving (20 minutes).** Wait at the console with `cloud-init status --wait` and compare the fingerprint at the first login. Prove from your computer: login as `jonas` with a key works, with a password and as `root` it does not, and nmap finds only port 22. From a second computer in your network, nmap finds nothing at all. Then prove the way out on `rental`: `curl -sI -m 5 http://deb.debian.org` as `jonas` must fail, and with `sudo` in front of it, it must succeed.

**Part D: The metadata service (20 minutes).** Play the service on the machine itself and ask it as `root` and as a normal user:

```console {on="rental, Debian 13"}
rental# ip address add 169.254.169.254/32 dev lo
rental# mkdir /tmp/meta && echo secret > /tmp/meta/user-data
rental# python3 -m http.server 80 --bind 169.254.169.254 --directory /tmp/meta &
rental# curl -s -m 3 http://169.254.169.254/user-data
rental# su nobody -s /bin/sh -c 'curl -s -m 3 http://169.254.169.254/user-data; echo $?'
```

**Part E: Born again (15 minutes).** Change a rule in the file, reset the machine with `cloud-init clean --reboot` and measure once more. Delete `rental` at the end.

<details>
<summary>Hints</summary>

**Part A:** The internet may reach it on port 443 and the office on port 22. It may itself reach only updates, name server and time. Both firewalls put the rules into effect. For the way out, the provider's counts more, because it is still standing after a break-in. It may not reach the office at all.

**Part C:** If `cloud-init status` reports the state `error`, the reason is in `/var/log/cloud-init.log` and the output of the commands in `/var/log/cloud-init-output.log`.

**Part D:** `root` reads `secret`. The user `nobody` gets nothing, and `curl` ends with error 7.

**Part E:** Otherwise, cloud-init works through the file only once per machine, which it recognizes by the `instance-id`. `clean` deletes this memory. At a real provider, the more honest way is to delete the server and order it again.

</details>

### How to check your solution

- After the restart, you have not set anything by hand on `rental`.
- The three login attempts end as predicted, and a second computer finds no open port.
- `jonas` gets no web page from the server, `root` does.
- For every rule, the matrix says which firewall puts it into effect.
- The metadata service answers only `root`.

## Summary

- With a rented server, everything from the operating system upward is yours, with all the duties.
- The account with the provider replaces the server room. A second factor, separate projects and a backup outside are a must.
- The provider's firewall holds even after a break-in, the one on the server separates within the private network.
- With cloud-init, the server is born hardened. Secrets do not belong in the file.
- The metadata service answers every program unless you forbid it.

### Review questions

1. The provider has a firewall. Why do you still need one on the server?
2. Why is a daily snapshot at the provider not enough as a backup?
3. You cancel a server. What do you delete first?
4. A web application retrieves addresses that visitors enter. Which address does an attacker try on a rented server?

<details>
<summary>Answers</summary>

1. Depending on the provider, the provider's firewall does not filter the private network, and it knows no users. Besides, the second one protects you if somebody makes a mistake with the first.
2. It is in the same account. Whoever takes that over or blocks it takes the server and the backup at the same time.
3. The DNS entry. Otherwise your name points to the address of the next customer.
4. `http://169.254.169.254`, the metadata service.

</details>

### New terms

cloud-init, metadata service. Short explanations are in the glossary (chapter @glossary).

### What comes next

One rented server is quickly ordered. With the tenth, somebody suggests a program that starts and distributes everything by itself. Chapter @kubernetes says when that pays off and what has to be set up before it is safe.

## Sources {-}

1. Hetzner: Generating an API token, <https://docs.hetzner.com/cloud/api/getting-started/generating-api-token>
2. Hetzner: Cloud Firewalls, FAQ, <https://docs.hetzner.com/cloud/firewalls/faq/>
3. AWS: Create a security group for your VPC, <https://docs.aws.amazon.com/vpc/latest/userguide/creating-security-groups.html>
4. cloud-init: Security Hardening, <https://docs.cloud-init.io/en/26.1/explanation/hardening.html>
5. AWS: Defense in depth against open firewalls, reverse proxies, and SSRF vulnerabilities, <https://aws.amazon.com/blogs/security/defense-in-depth-open-firewalls-reverse-proxies-ssrf-vulnerabilities-ec2-instance-metadata-service/>
6. AWS: Use the Instance Metadata Service to access instance metadata, <https://docs.aws.amazon.com/AWSEC2/latest/UserGuide/configuring-instance-metadata-service.html>
