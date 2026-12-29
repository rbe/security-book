# Zentrale Anmeldung und Administratorkonten

Read Part A and step 3 of `../book.md` first.

- **Learning goal:** Nach diesem Kapitel kannst du Konten an einer Stelle verwalten,
  Administratorkonten so aufteilen, dass ein übernommener Arbeitsplatz nicht das ganze Netz
  öffnet, und beides nachweisen.
- **Prerequisites:** Kapitel @lab, @cryptography, @hardening-servers und @server-backup.

## Opening scene
Day three of the case from chapter @university-network: from the memory of one server the attackers probably
took the credentials of a central administrator. Four days later 252 servers went down.

## Outline and content
- Ein Passwort im Arbeitsspeicher
- Was eine zentrale Anmeldung leistet
  A table of names: LDAP, Kerberos, Active Directory, domain controller, Samba, Entra ID. When a
  small office does not need its own.
- Drei Ebenen, drei Konten
  The tier model as five rules. Workplaces are repaired with a local account.
- Eine Domäne im Labor
  `web` stays outside, because it can be reached from other networks.
  - Der Domänencontroller
    Samba on `accounts`. It also downloads the packages for the members, which have no internet.
  - Passwortregeln
    Long, no expiry, a brake after ten attempts.
  - Konten und Gruppen
    Protected Users, with NTLM refused as the check.
- Rechner anschließen
  - Ein Konto nur für den Beitritt
    Never type the password of `Administrator` into a member.
  - Auf `office` und `admin`
    winbind.
  - Wer darf wohin?
    `require_membership_of`, and a table with every account on every machine.
- Die Hintertür: SSH-Schlüssel
  A disabled account still gets in with its key. `AllowGroups` and `AuthenticationMethods
  publickey,password` close the gap.
- Wenn die Anmeldung selbst ausfällt
  Emergency account, second controller, backup of the domain. The backup host and Proxmox do not
  join the domain.
  - Die zwei Meldungen, auf die es ankommt
    Use of `Administrator`, changes to Domain Admins.
- Dasselbe mit Windows, Entra und Proxmox
  Group policy with the five rights from Microsoft, Entra emergency accounts with a second
  factor, personal Proxmox accounts.
- LAPS: Kein Administratorpasswort zweimal
  The local accounts of tier 2 in a domain, in four steps, with a counter-check as Mira.
- Übung: Ein Konto, drei Rechner

## Figures
- `tiers.svg`: Jede Ebene hat ein eigenes Konto; Anmeldungen auf einer Ebene darunter sind
  gesperrt. Caption: „Ein Konto meldet sich nur auf seiner Ebene an. Der rote Weg wäre bequem,
  und vermutlich genau ihn nahm der Angriff aus Kapitel @university-network.“

## Exercise
The snapshots of `admin` and `office` are restored at the end, because later chapters do not use
the domain.

- Teil A: Einteilen (20 Minuten)
- Teil B: Die Domäne (90 Minuten)
- Teil C: Der Nachweis (30 Minuten)
- Teil D: Der letzte Arbeitstag (30 Minuten)
- Teil E: Der Ausfall (20 Minuten)
- Teil F: Alarm (15 Minuten)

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
  emergency account, the backup, both messages in the log. Not covered: Windows, LAPS, Entra ID,
  Proxmox VE, a restart, loginctl.

## New terms
LAPS (Local Administrator Password Solution), Verzeichnisdienst (directory service), Domäne
(domain), Domänencontroller (domain controller), Active Directory (Active Directory, AD),
Kerberos, Ebenenmodell (tier model).

## Sources
- Berliner Hochschule für Technik: Post-Mortem-Bericht zum Akira-Cyberangriff, 29. April 2024, <https://bht-berlin.de/fileadmin/oe/hrz/akira-post-mortem.pdf>
- Microsoft: Appendix F, Securing Domain Admins Groups in Active Directory, <https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/plan/security-best-practices/appendix-f--securing-domain-admins-groups-in-active-directory>
- Microsoft: Protected Users security group, <https://learn.microsoft.com/en-us/windows-server/security/credentials-protection-and-management/protected-users-security-group>
- Microsoft: Plan for mandatory Microsoft Entra multifactor authentication, <https://learn.microsoft.com/en-us/entra/identity/authentication/concept-mandatory-multifactor-authentication>
- Microsoft: What is Windows LAPS?, <https://learn.microsoft.com/en-us/windows-server/identity/laps/laps-overview>
- Microsoft: Get started with Windows LAPS and Windows Server Active Directory, <https://learn.microsoft.com/en-us/windows-server/identity/laps/laps-scenarios-windows-server-active-directory>
- Samba: Handbuchseiten samba-tool(8), pam_winbind.conf(5) und smb.conf(5), Version 4.22, <https://www.samba.org/samba/docs/current/man-html/>
