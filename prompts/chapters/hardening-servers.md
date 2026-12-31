# Hardening Servers

Read Part A and step 3 of `../book.md` first.

- **Learning goal:** After this chapter you can harden a server with a checklist, measure the
  improvement, write a host firewall with nftables and build a share in which every group may
  change only its own project.
- **Prerequisites:** Chapters @keys-and-certificates, @host-firewalls and @setting-up-pf. Chapter
  @workplaces deals with workplaces and phones, chapter @office-email with email.

## Opening scene
In the case from chapter @university-network, three servers had the same old local administrator account
with the same weak password. Whoever had it on the first had the other two for free.

## Outline and content
- The same password three times
- Attack surface and least privilege
- The seven steps
  - Step 1: Keep it up to date
    A table per system.
  - Step 2: Leave things out
  - Step 3: Access
  - Step 4: Permissions
    `doas`, `sudo`.
  - Step 5: Host firewall
  - Step 6: Data on the disk
    And why disk encryption does not protect a running server, with a pointer to the table in
    chapter @data-protection.
  - Step 7: Logging and time
- Measuring with Lynis
  Why the index is not a grade.
- What is special about each system
  What is worth it on each system. On Linux, AppArmor and SELinux stay switched on.
- The host firewall on servers
  nftables as the filter behind everything. SSH only from 10.10.10.0/24.
  - The way with zones: firewalld
  - The direct way: nft
    One complete file. The first matching rule wins. Docker gets past `ufw`; details in chapter @confining-services.
  - pf and nft side by side
    One table.
- A share with group permissions
  Carries out what section @shared-drives-one-project-not-all decided, on a Linux
  server.
  - Creating folders and groups
    Rights go to groups; one folder per project with setgid.
  - The share
    Samba (SMB3, encrypted).
  - The proof
    As a second user who can read but not overwrite, rename or delete, with `smbclient`.
  - Closing projects
    `chown` and `chmod` (both are needed). Root is not stopped by this; pointer to chapter
    @server-backup.
- Right once, then always the same
  Configuration as text, Ansible as an outlook.
- Changing with a way back
  Small, normal and urgent changes. Six steps. Commands that check without changing. A timer that
  restores the old file.
- Exercise: Before and after

## Figures
- `attack-surface.svg`: Before and after hardening: many ways in become few Caption: "The same
  system before and after hardening. No single step is large, but the sum is."

## Exercise
Part E uses nftables on `guest` and tests from two zones, predicts the rule order, and fills the
diagonal of the rule matrix.

- Part A: Measuring (20 minutes)
- Part B: Hardening (60 minutes)
- Part C: Measuring again (15 minutes)
- Part D: The shared drive (45 minutes)
- Part E: The host firewall (60 minutes)
- Part F: The timer (20 minutes)

## Take care
Say at the end of the chapter what was tested. In the first edition:

- Lynis: the output shown is from version 3.0.9 on an Ubuntu test machine.
- The share ran with Samba 4.22 on Debian 13.
- Workplaces and phones belong to chapter @workplaces, email to chapter @office-email, outside accounts to chapter @accounts-and-people.
- Samba comes with the template and is switched off there: the chapter switches it on and off again.

## Tests
- `debian.sh`: the SSH settings, locking an account, the nftables file and the order of its rules,
  the share with group rights and closing a project, the zones of firewalld. Not covered: Lynis
  scores (they differ with every machine), restarts, disk encryption. "admin" stands for the
  management network, "web" for every other one.

## New terms
hardening, attack surface, least privilege, privilege escalation, nftables, setgid.

## Sources
- Berliner Hochschule für Technik: Post-Mortem-Bericht zum Akira-Cyberangriff, April 29, 2024, <https://bht-berlin.de/fileadmin/oe/hrz/akira-post-mortem.pdf> (post-mortem report on the Akira cyberattack, in German)
- OpenBSD manual pages doas.conf(5) and syspatch(8), <https://man.openbsd.org>
- Lynis, <https://cisofy.com/lynis/>
- CIS Benchmarks, <https://www.cisecurity.org/cis-benchmarks>
- Samba: manual page smb.conf(5), <https://www.samba.org/samba/docs/current/man-html/smb.conf.5.html>
- BSI: IT-Grundschutz-Kompendium, Edition 2023, Bausteine OPS.1.1.3 Patch- und Änderungsmanagement and OPS.1.1.6 Software-Tests und -Freigaben, requirement A13, <https://www.bsi.bund.de/SharedDocs/Downloads/DE/BSI/Grundschutz/IT-GS-Kompendium/XML_Kompendium_2023.xml?__blob=publicationFile&v=4> (modules on patch and change management and on software tests and releases, in German)
