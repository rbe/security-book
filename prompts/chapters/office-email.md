# Email in the Office

Read Part A and step 3 of `../book.md` first.

- **Learning goal:** After this chapter you can prepare your office for fraudulent emails: you
  know how your own name is protected against forged senders, you have a callback rule that is
  signed, and everybody knows what to do after a wrong click.
- **Prerequisites:** Chapters @common-attacks and @workplaces. For the exercise you need a
  computer with a command line and a domain that you may ask questions about, best of all your
  own.

## Opening scene
A mail from the structural engineer's genuine mailbox announces a new bank account. No attachment, no
link, nothing for a filter. Mira asks: "Did you call him?"

## Outline and content
- A new account number
  Three tricks (attachment, phishing, CEO fraud) and what helps against each.
- Making attachments harmless
  Attachment filters and macros. Office policies need the Enterprise editions of Microsoft
  365; Business editions use the rule in section @windows-workplaces.
- Checking the sender: SPF, DKIM and DMARC
  Example records, the way from `none` to `reject`, and what they do not prevent.
- The path of the mail
  Only one check (E-Mail-Checker of the BSI) and one question to the hosting company about DANE. The
  records, `dig` for DS and TLSA and the move of a signed domain are in section
  @certificates-in-the-name-system-dnssec-and-dane.
- The callback rule
  Signed, on half a page. Voices, faces and good German prove nothing any more.
- Practicing instead of lecturing
  A table: first day, every three months, twice a year, yearly for the management. Count
  reports, not clicks.
- When somebody has clicked after all

## Exercise
With the reader's own domain and office, without the lab.

- Part A: Your name (20 minutes)
- Part B: The path (10 minutes)
- Part C: The rule (30 minutes)
- Part D: The number (10 minutes)

## Take care
- The DNS records are examples and were not tried with a mail server. Say so.
- Do not repeat here what belongs to keys-and-certificates.

## New terms
CEO fraud, SPF, DKIM, DMARC.

## Sources
- Microsoft: Macros from the internet are blocked by default in Office, <https://learn.microsoft.com/en-us/microsoft-365-apps/security/internet-macros-blocked>
- BSI: Technical Guideline TR-03182, Email Authentication, version 1.0, January 24, 2024, sections 4.1.1 to 4.1.11, <https://www.bsi.bund.de/dok/TR-03182>
- IETF: RFC 9989, Domain-Based Message Authentication, Reporting, and Conformance (DMARC), May 2026, <https://datatracker.ietf.org/doc/rfc9989/>
- BSI: TR-03108 Secure Email Transport, version 2.0, June 1, 2023, sections 4.1.5 to 4.1.10, <https://www.bsi.bund.de/dok/TR-03108-en>
- BSI: E-Mail-Checker (in German), retrieved on December 28, 2026, <https://www.bsi.bund.de/DE/Themen/Verbraucherinnen-und-Verbraucher/Informationen-und-Empfehlungen/Onlinekommunikation/E-Mail-Sicherheit/E-Mail-Checker/E-Mail-Checker_node.html>
- Berlin police: Geschäftsführer-Schwindel (CEO fraud, in German), <https://www.berlin.de/polizei/aufgaben/praevention/betrug/artikel.693958.php>
- BSI: Deepfakes, Gefahren und Gegenmaßnahmen (dangers and countermeasures, in German), retrieved on December 24, 2026, <https://www.bsi.bund.de/DE/Themen/Unternehmen-und-Organisationen/Informationen-und-Empfehlungen/Kuenstliche-Intelligenz/Deepfakes/deepfakes.html>
