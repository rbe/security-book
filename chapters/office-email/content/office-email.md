# Email in the Office

**Learning goal:** After this chapter you can prepare your office for fraudulent emails: you know how your own name is protected against forged senders, you have a callback rule that is signed, and everybody knows what to do after a wrong click.

**Prerequisites:** Chapters @common-attacks and @workplaces. For the exercise you need a computer with a command line and a domain that you may ask questions about, best of all your own.

> **Tested with:** The DNS records in section @checking-the-sender-spf-dkim-and-dmarc are examples and were not tried out with a mail server. The queries were not run against a real provider for this chapter. The settings for Office follow Microsoft's documentation, no real macro was tried.

## A new account number

Thursday, 11:40. The accounting desk gets a mail from the structural engineer with whom the office has worked for six years. His bank has changed, would they please use the new account for the open invoice, 18,400 euros. The signature is right, the invoice number too. "If possible today, we are closing our books."

There is no attachment and no link. The virus protection has nothing to say, and the filter lets the mail through, because it really comes from the engineer's mailbox. Somebody else has been sitting in there since Monday.

The transfer is already typed in when Mira, two desks away, asks: "Did you call him?"

No firewall stops such a mail, because email is *supposed* to come in. The incident in chapter @risks also began with a mail. You should tell three tricks apart:

| Trick | What the sender wants | What helps best |
|---|---|---|
| Infected attachment | To start a program on your computer | Filters, blocked macros, users without administrator rights |
| Phishing (section @attacks-on-people) | To get credentials on a fake site | Security key or passkey (section @yubikey-keys-you-can-touch), password manager |
| **CEO fraud** | A bank transfer or changed account details | A call back at a known number |

The last line is the most uncomfortable. Such a mail contains neither malware nor a link. There is nothing to filter, only a person who asks for something in a friendly and urgent way.

## Making attachments harmless

If a hosting company runs your mailbox, these are questions for them. If you run the mail server yourself, they are settings:

- **Reject dangerous kinds of files.** Almost nobody sends programs and scripts (`.exe`, `.js`, `.vbs`, `.lnk`), disk images (`.iso`) and Office files with macros (`.docm`, `.xlsm`) for a good reason. If there is one after all, you use another way, for example a file storage.
- **Hold encrypted archives.** The filter cannot look inside. That is exactly why they are popular. A person releases them after asking back.
- **Block macros from the internet.** Office on Windows does that by itself with files that Windows marks as coming "from the internet" [1]. With the Group Policy *Block macros from running in Office files from the Internet*, you turn that into a fixed requirement, otherwise somebody will undo the block with two clicks. Only the Enterprise editions of Microsoft 365 have to follow such policies. If you have a Business edition, use the rule from section @windows-workplaces. Do not rely on this alone: the mark is lost, for example, on disks that are not formatted with NTFS.

If something gets through all the same, two other things decide how large the damage is: few rights (chapter @workplaces) and an independent backup (chapter @office-backup).

## Checking the sender: SPF, DKIM and DMARC

A sender address in an email is as reliable as the sender on an envelope: anybody can write what they like. Three records in the DNS of your domain make forgeries recognizable. Each of them has a gap by itself, together they work:

| Method | What it says |
|---|---|
| **SPF** (Sender Policy Framework) | These servers may send mail for my domain |
| **DKIM** (DomainKeys Identified Mail) | This mail carries a digital signature of my domain and is unchanged |
| **DMARC** (Domain-based Message Authentication, Reporting and Conformance) | At least one of the two has to match the visible sender address. Otherwise do this, and send me reports |

For the planning office, the records look like this. Your hosting company gives you the values for SPF and DKIM:

```text {on="DNS"}
office.example.                     TXT "v=spf1 include:_spf.hoster.example -all"
s2026._domainkey.office.example.    TXT "v=DKIM1; k=rsa; p=MIIBIjANBgkq..."
_dmarc.office.example.              TXT "v=DMARC1; p=none; rua=mailto:dmarc@office.example"
```

The `p=` is the request to the recipients: `none` means only report, `quarantine` means put it in the spam folder, `reject` means refuse it. Begin with `none`. Read the reports for a few weeks. Mostly a sender turns up that everybody had forgotten, for example the program for invoices or the newsletter. Add it and then go by way of `quarantine` to `reject`. In its technical guideline, the Federal Office for Information Security (BSI) accepts only the two stricter levels and names `reject` as the goal [2].

Do not forget domains from which you send *no* mail. They can be misused as senders too. There you enter `v=spf1 -all`, `v=DMARC1; p=reject` with an address for reports, and an empty mail server (`MX 0 .`), which is also what the BSI demands [2].

Anybody can query what is recorded for a domain, and so can you for your business partners:

```console {on="Linux, macOS"}
$ dig +short TXT office.example
$ dig +short TXT _dmarc.office.example
```

On Windows, this command does it:

```console {on="Windows 11"}
PS> Resolve-DnsName -Type TXT _dmarc.office.example
```

DMARC was revised in May 2026 [3]. Older instructions recommend increasing the strictness step by step with `pct=`. That setting is out of date.

> **What this does not prevent.** The records protect *your* name. They do not help against a domain with a similar spelling, against a false display name in front of a strange address, or against a mail from a supplier's *genuine* mailbox that has been taken over. That is why you also need the callback rule further down.

## The path of the mail

SPF, DKIM and DMARC say *who* a mail comes from. Whether somebody reads along on the way is a different question. Mail servers encrypt between themselves if both offer it. But whoever sits in between can strike out the offer, and then the mail travels on in the open without anybody noticing.

Two methods close this gap: *DANE* and *MTA-STS*. Both announce that the mail server of a domain accepts mail only over an encrypted line. If your mail is with a hosting company, that is its job, not yours. The BSI demands DANE from mail providers in both directions and recommends MTA-STS [4]. Two things remain for you:

- **One check:** Enter your domain in the BSI's E-Mail-Checker, a website that tests mail providers from outside [5]. If it does not accept your domain, enter the domain of your provider.
- **One question to the hosting company:** "Does your mail server have DANE, and do you check it when *you* send?" A good provider answers with yes, twice.

> **What this does not prevent.** What is protected is the line. Both providers can still read along if they want to. Only end-to-end encryption helps against that (chapter @cryptography).

If you manage the domain yourself or run a mail server, section @certificates-in-the-name-system-dnssec-and-dane explains the records, how to query them, and why you must be careful before you move a signed domain to another company.

## The callback rule

This measure costs nothing, fits on half a page and needs only one signature:

```text
Callback rule of the planning office

Applies to: Bank transfers of 1,000 euros or more, every new or changed
            bank account, handing out passwords and personnel data.
Rule:       Before we do it, we call back. The number comes from
            our own address book, NEVER from the message itself.
Exceptions: None. Not even if it is urgent, secret or
            comes from the boss.
Promise:    Nobody gets into trouble for calling back.

Signature of the boss
```

The promise is the most important sentence. Fraudsters play on the fear of disturbing the boss. If the boss herself has signed that she *wants* to be disturbed, that lever is gone. The police also advise checking unusual payments by calling back [6]. Always make the call yourself. An incoming call proves nothing, because phone numbers can be forged, and so can voices.

What people used to learn as telltale signs no longer holds. Bad spelling and strange forms of address have been disappearing since fraudsters began to have their texts written by an AI. From recordings of a voice, a fake can be made that, according to the BSI, sounds like the real person to people and to automatic recognition, and faces in videos can be swapped too [7]. A boss with talks on the internet delivers the material free of charge. So do not teach anybody to *hear* fakes. The rule does not ask whether the call sounds genuine. It demands hanging up and dialing the known number, even after a video conference.

You practice the rule once every six months. Ask the boss to write a suitable mail, and see whether the phone rings. Announce *that* there are such tests, but not when. Evaluate whether the rule works, and not who was taken in. If there is a data protection officer or a works council, the elected body that represents the employees, talk to them beforehand.

## Practicing instead of lecturing

Once a year, everybody has to look at slides for an hour and sign. Afterwards the signature is there. For something to change in everyday work, training needs something to do:

| When | Who | What | How long |
|---|---|---|---|
| On the first working day | New people | *Set up* the password manager and second factor *together*, read the callback rule, save the emergency number in the phone | 45 minutes |
| Every three months | Everybody | A real case from the office or the news: How would we have noticed it? What would we have done? | 15 minutes in the team meeting |
| Every six months | Everybody who makes transfers | Test of the callback rule | On the side |
| Every year | Management | List of risks, an incident played through at the table (chapter @emergency) | Half a day |

Three sentences should stick in the end: *I call back. I report at once. I do not get into trouble for it.* Nobody remembers more anyway.

Keep a list with date, topic and names. Whoever is covered by the BSI Act (BSIG) needs it as evidence (section @nis-2-ten-points-and-a-signature). Measure success by the number of reports and not by how few people click in a test. If it rises after a training session, the training has worked.

## When somebody has clicked after all

It will happen. What matters is whether you find out after five minutes or after six days. Give everybody a phone number for this case, and say thank you for every call. After that: disconnect the computer from the network, but do *not* switch it off, change the password from a clean device, end the running sessions. Chapter @emergency tells you how it goes on.

## Exercise: Your own mail

**Part A: Your name (20 minutes).** Query SPF and DMARC for your domain and for two business partners, with the commands from section @checking-the-sender-spf-dkim-and-dmarc. Write down beforehand what you expect. As a counter-check, ask for the domain of a large mail provider, which certainly has records.

**Part B: The path (10 minutes).** Do the check from section @the-path-of-the-mail and send the question to your hosting company.

**Part C: The rule (30 minutes).** Write the callback rule for your office or club and have it signed. Then try it out: somebody who knows about it sends a suitable mail, and you watch whether the phone rings.

**Part D: The number (10 minutes).** Ask three people in your office or household which number they would call after a wrong click. If one of them has to look for it, it is not known yet.

<details>
<summary>Hints</summary>

**Part A:** If `dig` does not answer at all for `_dmarc`, there is no record, and anybody can misuse the name. If it says `p=none`, so far it is only being observed. That is a good start, but not protection yet. A `~all` in the SPF record rates other servers as suspicious, a `-all` as not permitted. If the counter-check brings no answer either, the problem is the query, and the silence says nothing about your domain.

**Part B:** An answer such as "we encrypt with TLS" does not answer the question. That only says that encryption is offered, not that anybody insists on it.

**Part C:** Look at the edge of the rule too: a transfer of 950 euros needs no call. Decide whether that is what you want.

</details>

### How to check your solution

- You know the DMARC level of your domain and what the next one would be.
- The question to the hosting company has been sent, and the date for the answer is in the calendar.
- The callback rule hangs, signed, where transfers are made, and one trial has been made.
- Three people named the number for a wrong click without looking.

## Summary

- Three tricks come by mail: infected attachments, phishing and CEO fraud. Technology stops part of the first two and hardly any of the third.
- SPF, DKIM and DMARC protect your own name. The way goes from `none` by way of `quarantine` to `reject`.
- The hosting company protects the path of the mail. You check it and ask one question.
- The callback rule protects the money. The number comes from your own address book, and there are no exceptions.
- Practice is short and frequent, with real cases. More reports are a good sign.

### Review questions

1. A supplier announces a new bank account by mail. The sender and DMARC are right. What do you do?
2. Your DMARC record says `p=none`. What does it protect?
3. You own a second domain from which you never send mail. Why does it need records all the same?
4. The boss's voice on the phone asks for an urgent transfer. Why does it not help to listen closely?
5. After a training session, the number of reported mails doubles. Is that bad news?

<details>
<summary>Answers</summary>

1. Call back, at the number from your own address book. DMARC only proves that the mail comes from the supplier's mailbox. It does not prove that the supplier is still the one sitting there.
2. Nothing yet. You get reports and see who sends in your name. Only `quarantine` and `reject` ask the recipients to do something.
3. Others can use it as a sender. `v=spf1 -all` and `p=reject` say that no mail from it is genuine.
4. A voice can be imitated so well that people and programs cannot tell the difference. Hang up and dial the known number.
5. No. The mails came before too, only nobody said anything.

</details>

### New terms

CEO fraud, SPF, DKIM, DMARC. Short explanations are in the glossary (chapter @glossary).

### What comes next

The engineer found out about the stranger in his mailbox from the call. His way back in was an old phone number that nobody had checked for years. How is that in your own office: who owns the accounts at other companies, and who takes them away from somebody who leaves? Chapter @accounts-and-people makes the list.

## Sources {-}

1. Microsoft: Macros from the internet are blocked by default in Office, <https://learn.microsoft.com/en-us/microsoft-365-apps/security/internet-macros-blocked>
2. BSI: Technical Guideline TR-03182, Email Authentication, version 1.0, January 24, 2024, sections 4.1.1 to 4.1.11, <https://www.bsi.bund.de/dok/TR-03182>
3. IETF: RFC 9989, Domain-Based Message Authentication, Reporting, and Conformance (DMARC), May 2026, <https://datatracker.ietf.org/doc/rfc9989/>
4. BSI: TR-03108 Secure Email Transport, version 2.0, June 1, 2023, sections 4.1.5 to 4.1.10, <https://www.bsi.bund.de/dok/TR-03108-en>
5. BSI: E-Mail-Checker (in German), retrieved on December 28, 2026, <https://www.bsi.bund.de/DE/Themen/Verbraucherinnen-und-Verbraucher/Informationen-und-Empfehlungen/Onlinekommunikation/E-Mail-Sicherheit/E-Mail-Checker/E-Mail-Checker_node.html>
6. Berlin police: Geschäftsführer-Schwindel (CEO fraud, in German), <https://www.berlin.de/polizei/aufgaben/praevention/betrug/artikel.693958.php>
7. BSI: Deepfakes, Gefahren und Gegenmaßnahmen (dangers and countermeasures, in German), retrieved on December 24, 2026, <https://www.bsi.bund.de/DE/Themen/Unternehmen-und-Organisationen/Informationen-und-Empfehlungen/Kuenstliche-Intelligenz/Deepfakes/deepfakes.html>

The scene and the people in it are invented.
