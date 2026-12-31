# Central Login and Administrator Accounts

Read Part A and step 3 of `../book.md` first.

- **Learning goal:** After this chapter you can manage accounts in one place, divide administrator
  accounts in such a way that a hijacked workplace does not open the whole network, and prove
  both.
- **Prerequisites:** Chapters @lab, @cryptography, @hardening-servers and @server-backup.

## Opening scene
Day three of the case from chapter @university-network: from the memory of one server the attackers probably
took the credentials of a central administrator. Four days later 252 servers went down.

## Outline and content
- A password in memory
- What a central login does
  A table of names: LDAP, Kerberos, Active Directory, domain controller, Samba, Entra ID. When a
  small office does not need its own.
- Three tiers, three accounts
  The tier model as five rules. Workplaces are repaired with a local account.
- A domain in the lab
  `web` stays outside, because it can be reached from other networks.
  - The domain controller
    Samba on `accounts`. It also downloads the packages for the members, which have no internet.
  - Password rules
    Long, no expiry, a brake after ten attempts.
  - Accounts and groups
    Protected Users, with NTLM refused as the check.
- Joining computers
  - An account only for joining
    Never type the password of `Administrator` into a member.
  - On `office` and `admin`
    winbind.
  - Who may go where?
    `require_membership_of`, and a table with every account on every machine.
- The back door: SSH keys
  A disabled account still gets in with its key. `AllowGroups` and `AuthenticationMethods
  publickey,password` close the gap.
- When the login itself fails
  Emergency account, second controller, backup of the domain. The backup host and Proxmox do not
  join the domain.
  - When the domain itself was taken over
    The key of `krbtgt`: Microsoft's rule (twice, ten hours apart) and what Samba does in the test (it keeps
    two older keys, so three times). For 15 computers the book recommends rebuilding from a backup from
    before the break-in, in six steps, with an old ticket as the proof. Chapter @responding points here.
  - The two messages that matter
    Use of `Administrator`, changes to Domain Admins.
- The same with Windows, Entra and Proxmox
  Group policy with the five rights from Microsoft, Entra emergency accounts with a second
  factor, personal Proxmox accounts.
- LAPS: no administrator password twice
  The local accounts of tier 2 in a domain, in four steps, with a counter-check as Mira.
- Exercise: One account, three computers

## Figures
- `tiers.svg`: Every tier has an account of its own; logins on a tier below are blocked Caption:
  "An account signs in only on its own tier. The red way would be convenient, and it is presumably
  exactly the one that the attack from chapter @university-network took."

## Exercise
The snapshots of `admin` and `office` are restored at the end, because later chapters do not use
the domain.

- Part A: Dividing (20 minutes)
- Part B: The domain (90 minutes)
- Part C: The proof (30 minutes)
- Part D: The last working day (30 minutes)
- Part E: The failure (20 minutes)
- Part F: Alarm (15 minutes)

## Take care
- Try every cell of the login table, also the refused ones, with password and with key.
- By default Samba lets only administrators join machines. The right for `joiner` is set
  with `samba-tool dsacl`.
- Changes that root makes directly on the controller do not reach the audit log. Changes
  through LDAP do.
- Explain credential theft only as far as the defense needs it, without tools or steps.
- The first edition ran the domain, the logins and all counter-checks with Samba 4.22 on Debian
  13, three machines in containers. Windows, LAPS and Entra come from Microsoft's documentation; say
  that they were not tried.

## Tests
- `debian.sh`: the domain with Samba, password rules, Protected Users, joining with an account that
  can do nothing else, who may log in where, the back door with SSH keys and how it is closed, the
  emergency account, the backup, both messages in the log, an old ticket after each change of the
  `krbtgt` key, the restore on a new domain controller and joining again. Not covered: Windows, LAPS, Entra ID,
  Proxmox VE, a restart, loginctl.

## New terms
directory service, domain, domain controller, Active Directory, Kerberos, krbtgt, tier model, LAPS.

## Sources
- Berliner Hochschule für Technik: Post-Mortem-Bericht zum Akira-Cyberangriff, April 29, 2024, <https://bht-berlin.de/fileadmin/oe/hrz/akira-post-mortem.pdf> (post-mortem report on the Akira cyberattack, in German)
- Microsoft: Appendix F, Securing Domain Admins Groups in Active Directory, <https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/plan/security-best-practices/appendix-f--securing-domain-admins-groups-in-active-directory>
- Microsoft: Protected Users security group, <https://learn.microsoft.com/en-us/windows-server/security/credentials-protection-and-management/protected-users-security-group>
- Microsoft: Plan for mandatory Microsoft Entra multifactor authentication, <https://learn.microsoft.com/en-us/entra/identity/authentication/concept-mandatory-multifactor-authentication>
- Microsoft: What is Windows LAPS?, <https://learn.microsoft.com/en-us/windows-server/identity/laps/laps-overview>
- Microsoft: Get started with Windows LAPS and Windows Server Active Directory, <https://learn.microsoft.com/en-us/windows-server/identity/laps/laps-scenarios-windows-server-active-directory>
- Microsoft: Active Directory Forest Recovery, Reset the krbtgt password, <https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/manage/forest-recovery-guide/ad-forest-recovery-reset-the-krbtgt-password>
- Samba: manual pages samba-tool(8), pam_winbind.conf(5) and smb.conf(5), version 4.22, <https://www.samba.org/samba/docs/current/man-html/>
