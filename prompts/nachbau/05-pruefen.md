> **Status:** reconstructed on 2026-12-23 from the results. The request is quoted in
> `../anweisungen.md` (no. 15 to 17); the wording of the longer brief was not kept.

## Goal
Every command, number and legal statement in the book is checked against the original
source or by running it, and the text says openly what was not checked.

## Situation
The chapters are written. Places that nobody could check carry a mark
`[PRÜFEN: ...]`; `make open-marks` lists them. The first edition had 33.

## Task
1. List all marks and group them by what they need: a source on the web, OpenBSD,
   Proxmox, Windows, macOS, special hardware, or a person.
2. Resolve them one by one: check, correct the text where it is wrong, then remove
   the mark.
3. Run the examples of the firewall chapters, not only the marked ones, because the
   rule set carries the rest of the book.
4. Ask me about every mark that you cannot resolve, once and all together, with a
   recommendation for each.

## Material
Where the first edition was tested:

| What | How |
|---|---|
| pf, httpd, WireGuard, anchors, VLANs, CARP and pfsync | OpenBSD 8.0 in virtual machines, scanned with nmap from every zone |
| The lab commands with `qm` | Proxmox VE 9.3 inside a virtual machine |
| Windows commands | Windows 11 (25H2) and Windows Server 2025 on GitHub's test machines |
| macOS commands | macOS 26 on GitHub's test machines |
| Injection example, Suricata rule, captures | run on Linux in a copy of the lab network |

Faults this found, as examples of what to expect: an order of options in
`hostname.pfsync0` that OpenBSD refuses, missing pass rules for CARP and pfsync, a disk
that was too small for the OpenBSD installer, a macOS option that silently does nothing
unless the program is in the list.

My answers in the first edition:
- YubiKey: I have none. The text says that the commands were checked only against the
  manuals.
- Data protection chapter: the text says openly that no lawyer reviewed it.
- Windows and macOS: a temporary GitHub workflow is allowed. Remove it afterwards.

Not run in the first edition, and named in the text: `authpf`, `syspatch` and
`sysupgrade`, an IPsec connection with a real partner, a second WireGuard site, NAT on
a real internet line, the Proxmox web interface.

Look at these again before every new edition, because they were moving in December
2026: the reform of § 202a StGB, § 38 BDSG, the EU Digital Omnibus, Omnibus IV,
the versions of OpenBSD, Proxmox VE, Wazuh and ATT&CK, and BSI C5.

## Done when
1. `make open-marks` finds nothing, or only marks that I decided to keep.
2. For every removed mark you can name the source or the command output.
3. The boxes "Zum Stand" say what ran on which version and what did not.
4. The state in `README.md` matches.
5. `make release` builds all four formats.

## Rules
- Remove a mark only after you read the original source or ran the example. An article
  about the source is not enough, because it is often older than the source.
- If a test fails, correct the text, then repeat the whole test.
- Test only in the lab or on machines provided for tests.
- Keep keys, addresses of real systems and test workflows out of the repository.

## Questions and uncertainty
Say "not checked" where that is the truth. A guess that looks like a result is the
worst outcome of this task.

## Report
A table: mark, chapter, how checked, result, text changed or not. Then what stays open
and what it needs.
