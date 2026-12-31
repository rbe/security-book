# Central Login and Administrator Accounts

**Learning goal:** After this chapter you can manage accounts in one place, divide administrator accounts in such a way that a hijacked workplace does not open the whole network, and prove both.

**Prerequisites:** Chapters @lab, @cryptography, @hardening-servers and @server-backup.

> **Tested with:** The domain, the logins and all counter-checks ran in December 2026 with Samba 4.22 on Debian 13, with three computers in containers. The details about Windows and Microsoft Entra ID come from Microsoft's documentation and have not been tried out. The commands for Proxmox were run with version 9.3 in a container, the setup of the second factor in the web interface was not. Details about the commands of Samba are in the manual pages [7]. LAPS has not been tried out, not with the Samba domain either. The section about it follows Microsoft's documentation. The restore of the domain and the change of the `krbtgt` key ran with Samba only, with one domain controller.

## A password in memory

Remember the third day of the attack in chapter @university-network. The attackers had arrived on a server of the computing center, with a weak password for an old, local account. That was annoying, but it was *one* server. Then they read out its memory and presumably found the credentials of a central administrator there [1]. At some point, that administrator had once signed in to this server, probably to repair something.

Four days later, they shut down 252 servers and began to encrypt.

Wherever you sign in, you leave something behind: a ticket, a hash, sometimes the password itself. If the computer has been taken over, this belongs to the intruder. So the most powerful account of the network belongs only on computers that are as well protected as this account itself. That is what this chapter is about. Before that, you need a central login, because without one there is no such account.

## What a central login does

With three computers, you can do without it. Each has its own accounts, and when somebody leaves, you lock three times. With fifteen computers, you forget one. A **directory service** keeps all accounts and groups in one place. The computers ask there. This gives you:

- one password per person that meets the rules in one place,
- one switch that locks somebody out everywhere,
- rights through groups that mean the same on all computers,
- one place where all logins are recorded.

The price is in chapter @university-network, in the row with the protection requirement "very high": whoever controls the directory service controls everything.

You come across these names:

| Name | What it is |
|---|---|
| LDAP (Lightweight Directory Access Protocol) | Language in which you query a directory |
| **Kerberos** | Method for signing in. Once a day you get a ticket, and you show it to every service. Your password does not travel over the network |
| **Active Directory** (AD) | Microsoft's product: directory, Kerberos, DNS and policies for Windows computers. All the accounts and computers together are called a **domain** |
| **Domain controller** | The server on which this runs |
| Samba | Free software that can provide a domain controller, for Windows computers too |
| Microsoft Entra ID | Login service in the cloud, for example for Microsoft 365. It speaks different protocols and is not an Active Directory, but can be connected to one |

Do you need this? An office with five people who do everything in Microsoft 365 or at another provider anyway has its central login there. You run a domain controller of your own when there are many computers and servers of your own. The rules from the next section apply in both cases.

## Three tiers, three accounts

Divide all computers by what happens when somebody takes them over:

- **Tier 0**: Whoever has this has everything. The domain controller, the Proxmox host, the backup computer.
- **Tier 1**: Servers with data and applications.
- **Tier 2**: Workplaces. This is where attachments are opened.

![Every tier has an account of its own; logins on a tier below are blocked](../images/tiers.svg)

*Figure: An account signs in only on its own tier. The red way would be convenient, and it is presumably exactly the one that the attack from chapter @university-network took.*

This division is called a **tier model**. It consists of five rules:

1. **An ordinary account for everyday work,** for Jonas too. Email and browser never run with administrator rights.
2. **A second, personal account for administration,** recognizable by its name, here `jonas-adm`. It has no mailbox.
3. [**No account signs in on a lower tier.**]{#no-lower-tier} `jonas-adm` does not go to Mira's workplace, not even "just for a moment".
4. **The domain account `Administrator` stays in the envelope.** It is needed only to change the domain itself. Microsoft recommends the same: in everyday life, nobody belongs in the group *Domain Admins* [2].
5. **Everything from tier 1 up demands a second factor.**

And who repairs Mira's workplace? A *local* account of this computer, with a password that is valid only there (section @the-seven-steps, step 3). If the computer is taken over, only that one is lost.

> **Remember:** [Rule 3](#no-lower-tier) must not depend on good will. The computers have to refuse wrong logins, and you must have tried it out.

## A domain in the lab

Three computers are enough: `accounts` becomes the domain controller, `office` plays the workplace, `admin` plays a server. `web` stays outside. A computer that can be reached from foreign networks should have no connection to the most valuable server in the building.

Take snapshots of `admin` and `office` beforehand, because you return to them after the exercise. Set up `office` as described in section @building-the-lab if you have not done so yet.

### The domain controller

The new computer is made from the template and first hangs on `vmbr0` to download programs:

```console {on="Proxmox VE"}
# qm clone 900 215 --name accounts --full
# qm start 215
```

First download the packages that will be needed later on `admin` and `office`. Those two have no internet, but they come from the same template. After that comes Samba itself:

```console {on="accounts, Debian 13"}
accounts# apt update
accounts# install -d /var/tmp/member
accounts# apt install --download-only -o Dir::Cache::archives=/var/tmp/member \
    winbind libpam-winbind libnss-winbind krb5-user smbclient
accounts# apt install samba-ad-dc winbind krb5-user smbclient bind9-dnsutils
accounts# poweroff
```

If the installation asks for a default realm, leave the field empty. Then put `accounts` into the LAN with `qm set 215 --net0 virtio,bridge=vmbr10` and, as in section @building-the-lab, give it a name, SSH keys and the address `10.10.10.5`. In `/etc/hosts`, the name must point to this address and not to `127.0.1.1`:

```text {on="accounts, Debian 13"}
10.10.10.5  accounts.ad.lab.example  accounts
```

The domain is called `ad.lab.example`. In a real network, use a subdomain of a name that belongs to you. The password that the command asks for belongs to the account `Administrator`. Think up a long one and write it down on paper.

```console {on="accounts, Debian 13, Samba"}
accounts# systemctl disable --now smbd nmbd winbind
accounts# rm /etc/samba/smb.conf
accounts# samba-tool domain provision --realm=AD.LAB.EXAMPLE --domain=LAB \
    --server-role=dc --dns-backend=SAMBA_INTERNAL
accounts# cp /var/lib/samba/private/krb5.conf /etc/krb5.conf
accounts# systemctl unmask samba-ad-dc
accounts# systemctl enable --now samba-ad-dc
```

The domain controller is also the DNS server of the domain. Enter it in `/etc/resolv.conf` on all three computers and check whether it answers:

```console {on="accounts, Debian 13, Samba"}
accounts# cat /etc/resolv.conf
search ad.lab.example
nameserver 10.10.10.5
accounts# host -t SRV _ldap._tcp.ad.lab.example
_ldap._tcp.ad.lab.example has SRV record 0 100 389 accounts.ad.lab.example.
```

> **Tip:** Kerberos tolerates only a few minutes of difference between the clocks. If suddenly all logins fail at the same time, look at the time first.

### Password rules

The default comes from another age:

```console {on="accounts, Debian 13, Samba"}
accounts# samba-tool domain passwordsettings show
Password complexity: on
Minimum password length: 7
Maximum password age (days): 42
Account lockout threshold (attempts): 0
...
```

Seven characters are too few, and any number of guesses is too many. Changing it every 42 days leads to "Summer2026!" and after that to "Autumn2026!". Long passwords that are allowed to stay are better, together with a brake:

```console {on="accounts, Debian 13, Samba"}
accounts# samba-tool domain passwordsettings set --min-pwd-length=12 --max-pwd-age=0 \
    --complexity=off --account-lockout-threshold=10 --account-lockout-duration=15 \
    --reset-account-lockout-after=15
```

After ten failed attempts, the account is locked for fifteen minutes. Do not set the threshold to three, otherwise any joker with a list of names can lock out your whole staff.

### Accounts and groups

```console {on="accounts, Debian 13, Samba"}
accounts# samba-tool user create mira
accounts# samba-tool user create jonas-adm --description="Manages servers"
accounts# samba-tool group add office
accounts# samba-tool group add server-admins
accounts# samba-tool group addmembers office mira
accounts# samba-tool group addmembers server-admins jonas-adm
```

The administration account additionally goes into the group **Protected Users**. For its members, the domain controller no longer accepts the old method NTLM (NT LAN Manager), whose hashes can be used directly after a theft (pass the hash), and on Windows computers less of them stays behind in memory [3]:

```console {on="accounts, Debian 13, Samba"}
accounts# samba-tool group addmembers "Protected Users" jonas-adm
```

Accounts for services and computers do not belong in it. For members of *Domain Admins*, Microsoft warns against locking yourself out: try it with one before all the others follow.

The counter-check forces NTLM once and Kerberos once:

```console {on="accounts, Debian 13, Samba"}
accounts# smbclient //accounts.ad.lab.example/netlogon -U jonas-adm --use-kerberos=off -c ls
session setup failed: NT_STATUS_ACCOUNT_RESTRICTION
accounts# smbclient //accounts.ad.lab.example/netlogon -U jonas-adm --use-kerberos=required -c ls
  .                                   D        0  Thu Dec 24 09:12:07 2026
...
```

## Joining computers

### An account only for joining

A computer joins the domain with the password of an account that is entitled to do so. Most guides use `Administrator`. So you would type the most valuable password into every workplace, one after the other, and [rule 3](#no-lower-tier) would be broken on the very first day. Create an account instead that can do nothing except take in new computers:

```console {on="accounts, Debian 13, Samba"}
accounts# samba-tool user create joiner
accounts# wbinfo -n joiner
S-1-5-21-222636298-189783016-1751437086-1110 SID_USER (1)
accounts# samba-tool dsacl set \
    --objectdn="CN=Computers,DC=ad,DC=lab,DC=example" \
    --sddl="(OA;;CC;bf967a86-0de6-11d0-a285-00aa003049e2;;S-1-5-21-...-1110)"
```

The long number at the end is that of your account from the output before it. The other one stands for the object type "computer" and is the same everywhere. `CC` means: may create, nothing else.

### On `office` and `admin`

Copy the folder `/var/tmp/member` to both computers and install the packages from there:

```console {on="office, Debian 13, Samba"}
office# apt install /var/tmp/member/*.deb
```

Then come two files. In `/etc/krb5.conf`:

```text {on="office, Debian 13, Samba" file="/etc/krb5.conf"}
[libdefaults]
    default_realm = AD.LAB.EXAMPLE
    dns_lookup_kdc = true
```

And in `/etc/samba/smb.conf`:

```text {on="office, Debian 13, Samba" file="/etc/samba/smb.conf"}
[global]
    workgroup = LAB
    realm = AD.LAB.EXAMPLE
    security = ads
    idmap config * : backend = tdb
    idmap config * : range = 3000-7999
    idmap config LAB : backend = rid
    idmap config LAB : range = 10000-999999
    winbind use default domain = yes
    template shell = /bin/bash
    template homedir = /home/%U
```

The lines with `idmap` make sure that every account gets the same number on every computer. Now the joining:

```console {on="office, Debian 13, Samba"}
office# net ads join -U joiner
Using short domain name -- LAB
Joined 'OFFICE' to dns domain 'ad.lab.example'
office# systemctl enable winbind
office# systemctl restart winbind
office# pam-auth-update --enable winbind mkhomedir
```

In `/etc/nsswitch.conf`, add the word `winbind` at the end of the lines `passwd:` and `group:` if it is missing there. After that, the computer knows accounts that were never created on it:

```console {on="office, Debian 13, Samba"}
office# wbinfo -t
checking the trust secret for domain LAB via RPC calls succeeded
office# id mira
uid=11103(mira) gid=10513(domain users) groups=10513(domain users),11103(mira),11106(office)
```

When all computers have joined, lock the joining account until the next time with `samba-tool user disable joiner`.

### Who may go where?

Up to this point, *every* account of the domain may use *every* computer, `Administrator` included. The restriction is one line in `/etc/security/pam_winbind.conf`. On `office`:

```text {on="office, Debian 13, Samba" file="/etc/security/pam_winbind.conf"}
[global]
require_membership_of = LAB\office
```

On `admin` it says `LAB\server-admins`, and this group gets `sudo`:

```console {on="admin, Debian 13"}
admin# visudo -f /etc/sudoers.d/server-admins
admin# cat /etc/sudoers.d/server-admins
%server-admins ALL=(ALL:ALL) ALL
```

Now sign in with every account on every computer at the console and write the result into a table. This is what it must look like:

| Account | `office` | `admin` |
|---|---|---|
| `mira` | yes | no |
| `jonas-adm` | **no** | yes, with `sudo` |
| `Administrator` | **no** | **no** |

The two bottom rows are the tier model. Whoever takes over `office` now can search its memory for a long time.

## The back door: SSH keys

Mira's account is locked. But months ago, Mira put an SSH key on the computer:

```console {on="accounts/office, Debian 13"}
accounts# samba-tool user disable mira
$ ssh mira@10.10.10.30
mira@office:~$
```

The door is open. With a key, SSH checks the file `authorized_keys` and does not ask the domain controller for the password. In our test, the locked account was welcome all the same, and on `admin` Mira even got in without being in the right group. Both switches from the last section are attached to the password check, and that does not take place here.

Two settings close this. `AllowGroups` checks the group for every kind of login. And for domain accounts, SSH demands *both*, key and password. On `admin`, create a second file next to the one from section @the-seven-steps:

```text {on="admin, Debian 13" file="/etc/ssh/sshd_config.d/20-domain.conf"}
# /etc/ssh/sshd_config.d/20-domain.conf
AllowGroups server-admins
Match Group server-admins
    PasswordAuthentication yes
    AuthenticationMethods publickey,password
```

The group `ssh-users` for local accounts still applies, because `AllowGroups` from both files adds up. After `sshd -t && systemctl reload ssh`, the counter-check looks like this:

| Attempt | Result |
|---|---|
| `jonas-adm` with key and password | signed in |
| only with the key | refused |
| only with the password | refused |
| with both, account locked | refused |
| `mira` with a key | refused |

In passing, this gives you two factors: something Jonas has and something Jonas knows. If the key is on a YubiKey (section @the-yubikey-in-operation), it cannot even be copied.

> **Careful:** A lock takes effect on *new* logins. Whoever is already signed in stays signed in. End running sessions by hand with `loginctl terminate-user NAME`, and restart the computer if you suspect something.

## When the login itself fails

If the domain controller stands still, nobody gets in anywhere anymore, and neither do you. This is the second price of the central login.

**The break-glass account** is a local account on every server, independent of the domain. Its password is long, different for each computer, and is in the envelope. In our test, it signed in without delay while the domain controller was switched off, whereas `mira` was refused. Check it twice a year and whenever you have changed something about the login. Every use outside the check is an alarm.

**A second domain controller** helps against a hardware failure. It does not help against a break-in, because the two keep each other up to date all the time, including with whatever the intruder changes.

**The backup** helps against both. Samba writes the whole domain into one file:

```console {on="accounts, Debian 13, Samba"}
accounts# install -d -m 700 /srv/domain
accounts# samba-tool domain backup offline --targetdir=/srv/domain
...
Backup succeeded.
```

It contains the keys of all accounts. Treat it like the envelope: the backup computer from chapter @server-backup fetches it, nobody else has access. And the *backup computer* does not join the domain. Otherwise the same password opens the server and the copy that is meant to save you. The same applies to the Proxmox host.

### When the domain itself was taken over

Now the bad case: somebody had an account from *Domain Admins* or was on the domain controller. Then assume that they have copied the keys of *all* accounts. One of them is **krbtgt**. Nobody signs in with this account. The domain controller uses its key to sign every Kerberos ticket. Whoever has the key writes tickets for any name themselves, and a new password for Jonas or `Administrator` does not stop them. Reports call this a *golden ticket*.

There are two ways out:

| | New keys for `krbtgt` | Rebuilding the domain controller |
|---|---|---|
| Ends | all tickets, the forged ones too | the same, and everything that the intruder left on the computer |
| Leaves | programs, accounts and rights that they added and you do not find | nothing, if the backup is from before the break-in |
| Costs with 15 computers | a few minutes | one to two days |

**For an office with 15 computers, we recommend rebuilding.** Creating 15 accounts anew takes a morning. Searching a directory with thousands of entries for a changed right takes weeks, and you never know whether you have finished. New keys are the emergency brake until then. They are enough alone only if it is certain that nobody was on the domain controller and that nothing in the directory has changed.

**The emergency brake.** The command sets a random password, no matter what you would enter:

```console {on="accounts, Debian 13, Samba"}
accounts# samba-tool user setpassword krbtgt --random-password
accounts# samba-tool user show krbtgt --attributes=msDS-KeyVersionNumber
...
msDS-KeyVersionNumber: 2
```

Once is not enough, because the domain controller still accepts older keys for a while, so that nobody is thrown out in the middle of work. For Windows, Microsoft says: change it twice, at least ten hours apart, because that is how long a ticket is valid [8]. In our test, Samba keeps *two* older keys. A ticket from before still worked after the second change and was refused only after the third. So with Samba, change it three times. In quiet times, leave ten hours in between, then nobody notices. During an incident, do it at once, and everybody has to sign in again.

**Rebuilding,** in this order:

1. Disconnect the old domain controller from the network, but leave it switched on. It is evidence (chapter @responding).
2. Find a backup of the domain from *before* the first sign of the intruder. Look at the logs, not at your feeling. If there is none, set up an empty domain and create the accounts by hand from your list.
3. Set up a new computer from the template, `accounts2`, as in section @a-domain-in-the-lab up to the line that deletes `smb.conf`. It gets the old address. Then restore the backup:

   ```console {on="accounts2, Debian 13, Samba"}
   # samba-tool domain backup restore --backup-file=/root/samba-backup-DATE.tar.bz2 \
       --targetdir=/var/lib/samba-new --newservername=accounts2 --host-ip=10.10.10.5
   # cp /var/lib/samba-new/etc/smb.conf /etc/samba/smb.conf
   # cp /var/lib/samba-new/private/krb5.conf /etc/krb5.conf
   # systemctl unmask samba-ad-dc
   # systemctl enable --now samba-ad-dc
   ```

   The command removes the old domain controller from the directory and changes `krbtgt` twice. Change it a third time with the command from above.
4. Give **every** account a new password: first the administrators, then the accounts of services, then the people. Hand the passwords over in person. Compare all groups with your list on paper.
5. Delete the entries of the computers with `samba-tool computer delete NAME` and join each one again. Rebuild the computers on which the intruder was *before* that.
6. Make a new backup of the domain on the same day. Mark the old ones, so that nobody restores a taken-over state later.

The proof is an old ticket: before the first step, get one with `kinit mira`, and afterwards ask with it for access to a service that you have not used yet. The domain controller must refuse.

### The two messages that matter

In a small network, `Administrator` hardly ever signs in, and there are hardly ever new members of *Domain Admins*. So every message of this kind is a reason to pick up the phone. Switch on the recording in the section `[global]` of `smb.conf` on `accounts` and restart `samba-ad-dc`:

```text {on="accounts, Debian 13, Samba"}
    log level = 1 auth_audit:3 dsdb_group_audit:5
```

Then `/var/log/samba/log.samba` says, shortened:

```text {on="accounts, Debian 13, Samba"}
Auth: [Kerberos KDC,ENC-TS Pre-authentication] user [Administrator@AD.LAB.EXAMPLE]
  status [NT_STATUS_WRONG_PASSWORD] remote host [ipv4:10.10.10.5:54564]
Group Change [Added] at [Thu, 24 Dec 2026 09:21:35.735708 UTC] status [Success]
  Remote host [ipv4:10.10.10.10:37620] Group [CN=Domain Admins,...] User [CN=Mira,...]
```

Section [Two more alarms: backup and administrators](#two-more-alarms-backup-and-administrators) in chapter @monitoring shows how a line like this becomes a message on your phone.

> **Careful:** In our test, groups that `root` changes directly on the domain controller with `samba-tool` were *not* in this file. Whoever is `root` there can also work without leaving traces. So once a month, compare `samba-tool group listmembers "Domain Admins"` with your list on paper.

## The same with Windows, Entra and Proxmox

**Active Directory with Windows computers.** The rules are the same, the tools have different names. A Group Policy for all workplaces and servers forbids the group *Domain Admins* to sign in there. Microsoft names five rights that you set for this [2]: *Deny access to this computer from the network*, *Deny log on as a batch job*, *Deny log on as a service*, *Deny log on locally* and *Deny log on through Remote Desktop Services*. This policy must not take effect on the domain controllers themselves, otherwise you lock yourself out. LAPS takes care of the local administrator passwords (section @laps-no-administrator-password-twice).

**Microsoft Entra ID.** The details are in section @the-administrator-accounts. Here too, Jonas gets two accounts, and the role *Global Administrator* is with the second one. Keep a break-glass account ready that does not depend on a single phone. Such accounts must have a second factor too. Microsoft recommends a security key or a certificate for this [4]. Put the key into the safe, ideally two of them in two places.

**Proxmox.** Whoever manages the host can read every disk of every machine, including that of `accounts`. It belongs on tier 0. Do not work with `root@pam`, but with personal accounts in Proxmox's own user management:

```console {on="Proxmox VE"}
# pveum group add admins --comment "Server administration"
# pveum acl modify / --groups admins --roles Administrator
# pveum user add jonas@pve --groups admins
# pveum passwd jonas@pve
```

After that, Jonas sets up the second factor himself in the web interface, under *Datacenter, Permissions, Two Factor*. The password of `root` goes into the envelope.

## LAPS: no administrator password twice

For the workplaces on tier 2, there is no domain account with administrator rights, but a local one on each computer. Without a domain, the passwords are in the password manager (section @windows-workplaces). In a domain, **LAPS** (Local Administrator Password Solution) takes over. Every computer thinks up its password itself, stores it in the directory and changes it regularly. LAPS is part of all supported versions of Windows 11 and needs Active Directory or Entra ID as storage [5]. With Active Directory, there are four steps [6]:

```console {on="Windows Server 2025"}
PS> Update-LapsADSchema
PS> Set-LapsADComputerSelfPermission -Identity Workplaces
PS> Set-LapsADReadPasswordPermission -Identity Workplaces `
      -AllowedPrincipals 'OFFICE\Workplace-Admins'
```

The fourth is a Group Policy for the workplaces with the storage location *Active Directory*. After that, an authorized person reads the password with `Get-LapsADPassword -Identity PC7 -AsPlainText`. The counter-check follows here too: with Mira's account, the same command must not return a password. It is encrypted in the directory only if the domain runs at functional level 2016 or higher. Below that, only the read permissions protect it.

## Exercise: One account, three computers

**Part A: Dividing (20 minutes).** Write all computers of your real network into a list and give each one a tier. Next to it, note which accounts signed in there during the last month. On Linux, `last` shows it.

**Part B: The domain (90 minutes).** Build `accounts`, create the accounts and have `office` and `admin` join.

**Part C: The proof (30 minutes).** Fill in the table from section @joining-computers with your own results, before and after the entry `require_membership_of`.

**Part D: The last working day (30 minutes).** Put an SSH key for `mira` on `admin`. Lock the account and show that the key still opens the door. Close the gap with the settings from section @the-back-door-ssh-keys and show it once more.

**Part E: The failure (20 minutes).** Create a break-glass account on `admin`, switch off `accounts` and sign in with it.

**Part F: Alarm (15 minutes).** From `admin`, add `mira` to *Domain Admins* and take her out again. Find both lines in the log:

```console {on="admin, Debian 13, Samba"}
admin# samba-tool group addmembers "Domain Admins" mira \
    -H ldap://accounts.ad.lab.example -U Administrator
```

At the end, roll `admin` and `office` back to their snapshots and switch off `accounts`. The following chapters do not need the domain.

<details>
<summary>Hints</summary>

**Part A:** Almost always, your own administrator account is on several tiers. That is the most important finding.

**Part B:** If `net ads join` finds no domain controller, the computer is asking the wrong DNS server. Look in `/etc/resolv.conf`. If the joining reports `Insufficient access`, a computer account with this name already exists. Delete it on `accounts` with `samba-tool computer delete NAME`.

**Part C:** Before the entry, every account gets in everywhere. If nothing changes afterwards, you checked with a key instead of with the password.

**Part D:** Mira does not have a home directory on `admin` yet. Create it as `root` and give her `.ssh` and `authorized_keys` with the permissions 700 and 600. If `jonas-adm` is refused, its own key is probably missing from `authorized_keys`, because now both are needed. Always keep a second session open while you work on SSH. If SSH reports `Connection reset by peer`, you have got it wrong too often and have to wait for a moment (section @setting-up-the-backup).

**Part E:** The break-glass account must be in the group `ssh-users` if it is to sign in over SSH. At the console, it does not need that.

**Part F:** If no line appears, you ran the command on `accounts` without `-H ldap://...`. Then it changes the database directly, bypassing the recording.

</details>

### How to check your solution

- Every cell of the table has been tried out, including those with "no".
- `Administrator` gets into neither `office` nor `admin`.
- A locked account no longer gets into `admin`, not even with a key.
- With the domain controller switched off, you get in with the break-glass account.
- A change to *Domain Admins* is in the log, with time and origin.

## Summary

- A central login saves work and creates a target that opens everything.
- Wherever you sign in, something stays behind. Powerful accounts belong only on computers of their tier.
- Everyday work and administration have separate accounts. The domain account `Administrator` is in the envelope.
- The computers themselves refuse wrong logins.
- SSH keys get past the account lock as long as you do not demand the password as well.
- The backup computer and the Proxmox host do not depend on the domain.
- For a failure, there is a tested break-glass account.
- A domain that was taken over is rebuilt from a backup from before. Changing the key of `krbtgt` is the emergency brake.

### Review questions

1. The printer at Mira's workplace is on strike. Why does Jonas not sign in there with `jonas-adm`?
2. Why does a second domain controller not protect against ransomware?
3. You lock the account of a colleague who has left in the domain. What may still be open?
4. Why does the backup computer not belong in the domain?
5. Your threshold locks accounts after three failed attempts. What could an attacker do with that?
6. An intruder was on the domain controller. Jonas changes the passwords of all administrators the same evening. Why is that not enough?

<details>
<summary>Answers</summary>

1. His account opens all servers. If the workplace has already been taken over, it hands exactly this account to the intruder. For workplaces, there is a local account on each computer.
2. The two keep each other up to date. What is deleted or changed on one is shortly afterwards the same on the other.
3. SSH keys, running sessions, local accounts on single computers and access to services outside the building.
4. Otherwise, whoever takes over the domain would also get at the backup and could delete it.
5. With three wrong passwords for each name, they lock out the whole staff without ever knowing a password.
6. With the key of `krbtgt`, the intruder writes tickets themselves and needs no password. They may also have left programs, accounts and rights behind.

</details>

### New terms

directory service, domain, domain controller, Active Directory, Kerberos, krbtgt, tier model, LAPS. Short explanations are in the glossary (chapter @glossary).

### What comes next

The computers are hardened, the data backed up, the accounts divided. Each of these measures leaves messages, and so far nobody reads them. Chapter @monitoring brings them to a person, after minutes instead of after six days.

## Sources {-}

1. Berliner Hochschule für Technik: Post-Mortem-Bericht zum Akira-Cyberangriff, April 29, 2024, <https://bht-berlin.de/fileadmin/oe/hrz/akira-post-mortem.pdf> (post-mortem report on the Akira cyberattack, in German)
2. Microsoft: Appendix F, Securing Domain Admins Groups in Active Directory, <https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/plan/security-best-practices/appendix-f--securing-domain-admins-groups-in-active-directory>
3. Microsoft: Protected Users security group, <https://learn.microsoft.com/en-us/windows-server/security/credentials-protection-and-management/protected-users-security-group>
4. Microsoft: Plan for mandatory Microsoft Entra multifactor authentication, <https://learn.microsoft.com/en-us/entra/identity/authentication/concept-mandatory-multifactor-authentication>
5. Microsoft: What is Windows LAPS?, <https://learn.microsoft.com/en-us/windows-server/identity/laps/laps-overview>
6. Microsoft: Get started with Windows LAPS and Windows Server Active Directory, <https://learn.microsoft.com/en-us/windows-server/identity/laps/laps-scenarios-windows-server-active-directory>
7. Samba: manual pages samba-tool(8), pam_winbind.conf(5) and smb.conf(5), version 4.22, <https://www.samba.org/samba/docs/current/man-html/>
8. Microsoft: Active Directory Forest Recovery, Reset the krbtgt password, <https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/manage/forest-recovery-guide/ad-forest-recovery-reset-the-krbtgt-password>
