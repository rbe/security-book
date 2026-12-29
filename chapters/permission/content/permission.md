# What You May Test

**Learning goal:** After this chapter you can say for every device in your network whether you may test it and who else has to agree, and you can get that consent in writing.

**Prerequisites:** Chapter @risks. You need only something to write with.

> **Tested with:** This chapter describes German law as of December 2026 and does not replace legal advice. No lawyer has reviewed it. Quotations from the law are our own translation, and only the German text counts. Austria and Switzerland have other rules.

## Well meant and still forbidden

The planning office from chapter @risks shares its internet connection with two other companies in the building. Jonas looks after the technology there on the side. He has read that you should test your own network regularly, downloads a testing program and, on Friday afternoon, starts it for the whole network of the building.

The program is thorough. At the tax adviser's on the second floor, it finds a storage device that still has the maker's default password. Jonas tries to sign in, sees folders with the names of clients, and gets a fright. On Monday he goes upstairs and warns the tax adviser. Instead of thanks he gets a letter from a lawyer. On top of that, nobody has been able to reach the printer on the first floor since the scan.

Jonas did not want to harm anybody. But he crossed three lines without noticing:

1. He tested **other people's systems**, not only his own.
2. He signed in to a **protected system** that was not meant for him.
3. He **accepted the risk of damage**, because he did not know how older devices react to a scan.

This chapter makes sure that this does not happen to you. It clears up what is allowed, who has to agree, and how you get that confirmed.

## The most important laws

You should know five sections of the German Criminal Code (Strafgesetzbuch, StGB). You do not have to know them by heart, but you should notice when you come close to them.

| Law | What it is about | Example |
|---|---|---|
| **Section 202a**, data espionage [1] | Getting access without authorization to specially protected data by overcoming the protection | Signing in with a guessed password |
| **Section 202b**, intercepting data [2] | Using technical means to tap other people's data from a transmission that is not public | Recording the neighbors' network traffic |
| **Section 202c**, preparation [3] | Making, obtaining or passing on passwords or programs for such offenses | Selling a list of stolen logins |
| **Section 303a**, altering data [4] | Deleting, suppressing, making unusable or changing other people's data | Overwriting entries in somebody else's database during a test |
| **Section 303b**, computer sabotage [5] | Seriously disrupting data processing that is essential for others | Bringing down somebody else's server with a load test |

Data espionage carries up to three years in prison, computer sabotage against a company or a public authority up to five. With altering data and computer sabotage, even the attempt is an offense.

### The word on which everything depends: "unauthorized"

The same action can be a crime or a service. Whoever tests passwords on behalf of the operator does not act without authorization. Whoever does it without being asked does.

> **Remember:** It is not the tool that decides, and not good will either, but permission.

### Are the tools themselves forbidden?

Section 202c is often called the "hacker paragraph" and has unsettled many people. In 2009 the Federal Constitutional Court dealt with it [6]. According to its decision, it is not enough that a program is *suitable* for attacks. It must have been developed or changed with the *intention* of committing such offenses, and this intention must have shown itself outwardly. So as a rule, programs that can serve both testing and attacking do not fall under the section. The tools in this book are among them.

The court also looked at the case of the tester who has been hired: whoever tests with the consent of those entitled to give it does not act without authorization.

Two things follow from this in practice. Get your tools from the official sources and not from dubious forums. And do not pass malware that you may one day examine on to people whose trustworthiness you cannot vouch for.

### Does it protect you that you only wanted to help?

So far, not reliably. Section 202a does not ask about the motive. In November 2024 the Federal Ministry of Justice presented a draft that was to exempt honest security research explicitly from punishment [7]. It never became law: on December 22, 2026, Section 202a contained no exception for security research [1]. In October 2026 the Gesellschaft für Informatik, the German society of computer scientists, called for a reform once more [8].

For you this means: do not count on somebody recognizing your good intentions. Get permission beforehand.

### And a simple port scan?

A port scan only asks which services on a computer answer. Taken by itself, it does not overcome any protection. Whether and when it has legal consequences all the same depends on the individual case, for example on whether something fails in the process. There are contracts as well: internet providers, hosting companies and universities often forbid scans in their terms of use. The nmap project, too, devotes a section of its own to the topic and warns against careless use [9].

This book keeps it simple: **scan only what belongs to you or what you have written permission for.** Then you do not have to think about borderline cases.

> **Outside Germany:** Most countries have a law of this kind, for example the Computer Fraud and Abuse Act in the United States or the Computer Misuse Act in the United Kingdom. The limits and the penalties differ, and so does the protection for honest researchers. The rule in bold above works everywhere, and so do the four questions in the next section.

## Who can give permission at all?

"The boss said it's fine" is a good start, but sometimes the boss is not the one who decides. For every system, ask who owns it, who runs it and whose data is on it. Those can be three different parties.

| Situation | Who has to agree? |
|---|---|
| Your own computer in your own network | You yourself |
| Wi-Fi in a shared apartment | Everybody whose devices are tested as well |
| Company network | The management, or the person it has put in charge |
| Rented server | You as the tenant **and** the provider, according to its terms |
| Service in the cloud | Mostly only by the rules of the provider, often with exceptions and bans |
| Institute at a university | The institute **and** the computing center, because the network is shared |
| A customer's system | The customer, and perhaps the customer's service providers |

At universities, people especially often misjudge who is in charge. A professor can allow a test of the computers in the lab. They do not decide about the network equipment in between, or about the computers of the institute next door. Besides, a German university network is connected to the national research network and is subject to its terms. The rules of use of its operator, the DFN association (Deutsches Forschungsnetz), explicitly count "unsecured experimenting in the network" as misuse, such as attempts to crack passwords, and also a massive load on the network without notice [10]. So announce a larger scan to the computing center beforehand.

### Four questions before every test

Answer these questions in order. A single "no" or "I don't know" means: do not start yet.

1. **Does it belong to me, or do I have permission in writing from the right party?**
2. **Is it settled which addresses and systems belong to it?** One wrong digit in an IP address hits somebody who has nothing to do with it.
3. **Do I know what can fail in the worst case, and can somebody be reached who will fix it?**
4. **Is it clear what happens to data that I see along the way?**

If Jonas had asked the first question, the story would have been over on Friday afternoon.

![Four questions one after the other: permission, scope, failure and data. Four times yes leads to the test, every no leads back to clearing things up](../images/four-questions.svg)

*Figure: A single no is enough, and the test waits.*

### What you can test right away

For your own devices, you mostly do not have to ask anybody. With these, it is decided where "your own" ends:

| Device | Your business alone? | Clear up first |
|---|---|---|
| Your own computer, your own phone | yes | nothing |
| The router that you bought for your home | yes | who is in an important call or working right now |
| The internet provider's router | not necessarily | whether the contract limits tests |
| Printer, TV, camera at home | yes, if they are yours | whether an outage would disturb anybody right now |
| Computer from work | no | an order from the management, even if you look after the IT |
| Devices of guests and roommates | no | the consent of the owners |

At the office, you need the order for the whole network only once, if it is written down properly. That is what the next section is for.

## The written permission

A **permission to test** does not have to be an elaborate contract. One page is enough if it covers the right points. It protects both sides: you know what you may do, and the client knows what they are getting into.

```text
Permission to test

Client:            [organization, name, position]
Carried out by:    [name, contact]

1. Scope
   To be tested:           [addresses, systems, applications]
   Explicitly excluded:    [addresses, systems, applications]

2. Period
   From [date, time] to [date, time]

3. Methods allowed
   [ ] Port scan and service detection
   [ ] Search for known vulnerabilities
   [ ] Attempts to sign in with these test accounts: [...]
   [ ] Exploiting vulnerabilities that are found, up to: [limit]
   Not allowed: overloading, changing or deleting data,
   deceiving employees, [...]

4. Emergency
   Contact person during the test: [name, phone]
   The test is stopped at once if: [condition]

5. Data
   Personal data that is seen is not copied.
   Results are stored encrypted until: [date]

6. Result
   Report to: [name] by: [date]

The client affirms that they are entitled to decide about the
systems named, or have obtained the consent of those entitled.

Place, date, signature of the client
Place, date, signature of the tester
```

Pay special attention to these points:

- **What is excluded.** The exclusions are just as important as the **scope**. Otherwise a system that nobody mentions becomes a matter of interpretation.
- **The condition for stopping.** "As soon as a service does not answer for more than one minute" can be checked. "In case of problems" cannot.
- **The assurance at the end.** It forces the client to think about whether they really are in charge.

You do not need the form for your own home network. For the first test in a company, in a club or at a university, you should fill it in, even if everybody knows each other. For larger jobs, it belongs in the hands of a lawyer.

### Hiring professionals: the IS penetration test

Sometimes you do not test yourself, but have somebody test for you. The Federal Office for Information Security (BSI), the German authority for IT security, has published a practical guide for this, the guide to the **IS penetration test** [11]. IS stands for information security. The guide is explicitly meant for clients too. These points from it help you when you buy one:

| Question | What the BSI recommends |
|---|---|
| How much do I tell the testers? | A lot. In a *white box* test, they know the structure and the configuration. Without this knowledge they overlook things more easily, and the risk of damage rises |
| What is in the contract? | Period, object of the test, depth, cost, result, your own duties, liability, confidentiality |
| Whom do I have to involve? | The security officer, operators such as the hosting company, and with personal data also data protection and, where there is one, the works council |
| What happens to the data? | Agree on a deletion deadline and on the proof of deletion beforehand |
| What do we do during the test? | A contact person can be reached. Nobody changes or services the systems being tested |
| What do I get? | A summary for the management and a technical part with findings, ratings and recommendations |
| How often? | Every two to three years, preferably with different testers |

A penetration test pays off only once the basics are in place. Otherwise you pay professionals to read out your missing updates to you. First work through chapters @nmap to @office-cloud, and if you run servers of your own, also those up to @vulnerabilities. The guide dates from 2016 and refers to older rating methods; for clients, that changes little about the procedure.

## Data you see along the way

Whoever records network traffic sees more than technology: who calls up which site and when, who talks to whom, sometimes the content too. In Germany, two sets of rules set limits here.

**The secrecy of telecommunications** is in Section 3 of a law with the unwieldy abbreviation TDDDG, the act on data protection in telecommunications and digital services [12]. It binds providers of telecommunications services. They may learn only as much about the content and the circumstances of communication as is needed to run and protect their technology. Even the fact that somebody communicated is protected. Whether an employer or a university also counts as a provider is a legal question that you should have cleared up beforehand.

**Data protection** applies as soon as data can be linked to a person. With IP addresses in a company network, that is mostly the case. You then need a purpose, a legal basis and a deadline for deletion. In companies and public authorities, the staff representatives often have a say as well. Chapter @data-protection shows how to work with this.

In practice, four habits help:

- Record only what you need to answer a particular question.
- Rather store header data than content.
- Delete the recording when the question has been answered.
- Write down when and why you recorded something.

If you only want to try something out, use invented people and test data. Real customer data has no place in an experiment, not even "just quickly for a test".

### If you find a gap by chance

Sooner or later you will notice something without any test: an open folder, an error message with somebody else's data. Then:

1. **Stop.** Do not click any further to see how bad it is.
2. **Take nothing with you.** Do not save any data that is not yours, not even as proof.
3. **Write down** what you saw and when, and how it came about.
4. **Report it,** to the operator. If they do not react, or if you are not sure how they will take it, turn to the BSI. It accepts vulnerabilities through an online form, anonymously if you wish, and passes them on to those responsible [13]. But without contact details it cannot ask you anything.

After step 1, Jonas would have been in the clear. It only became critical when he signed in.

> **Outside Germany:** Look for the "coordinated vulnerability disclosure" of the national authority in your country. In the EU, every member state has named one that accepts such reports. Many companies also name a contact in a file called `security.txt` on their website.

## Exercise: The checklist for your network

**Goal:** a list that says for every device whether you may test it, and a completed permission to test. You need both in chapter @nmap, before you search the network for the first time.

**Part A: What belongs to whom? (20 minutes).** Take the sketch of the ways in from the exercise in chapter @risks and enter every device in a table. "I don't know" is a valid entry and a task.

```text
| Device | Owned by | Run by | Whose data? | May I test it? | Still missing |
|--------|----------|--------|-------------|----------------|---------------|
|        |          |        |             |                |               |
```

**Part B: Permission (20 minutes).** Fill in the template from section @the-written-permission. If you look after an office or a club, take your real network and have it signed. Otherwise take an imaginary job: you are to test the web server of the planning office, which is with a hosting company. Who has to agree?

**Part C: Decide (10 minutes).** May you do this? Give reasons with the four questions from section @who-can-give-permission-at-all.

1. From your home network, you scan the router that your internet provider has given you.
2. Your sports club asks you in passing "to have a look whether the website is secure".
3. On the hotel Wi-Fi, you want to try out nmap, just for practice.
4. A fellow student gives you his password so that you can test his university account.

<details>
<summary>Hints</summary>

**Part A:** Three lines from the planning office:

| Device | Owned by | Run by | Whose data? | May I test it? | Still missing |
|---|---|---|---|---|---|
| Network drive | Office | Jonas | Customers, employees | yes, with an order | The boss's signature |
| Printer on the first floor | Leasing company | Leasing company | whoever prints there | not yet | A call to the leasing company |
| Router in the basement | Landlord | Landlord | all three companies in the building | no | All three companies and the landlord |

The third line would have saved Jonas's Friday.

**Part B:** The office as the client, and the hosting company according to its terms of use. If an agency looks after the website, it should know as well, so that it does not take the test for an attack.

**Part C:**

1. The device is in your network, but perhaps it belongs to the provider. A look at the contract settles it. You may test the other devices in your home network if they are yours or if the people you live with agree.
2. Not yet. The permission is only spoken, the scope is unclear, and nobody has asked the hosting company. It is also open whether the person who is asking can decide for the club.
3. No. Neither the network nor the devices in it belong to you. For practice, there is your own network.
4. No. The account is his, but the system belongs to the university. As a rule, universities forbid passing on passwords anyway.

</details>

### How to check your solution

- Give the list and the permission to somebody who was not there. Name three addresses: one from the scope, one that is excluded and one that is written nowhere. Each time, they must be able to tell you whether you may test it. The answer to the third is "no".
- In the column "Still missing", there is a name for every "no" and "not yet".
- The permission to test also says what is *not* tested and when the test is stopped.

## Summary

- The same action is a test with permission, and possibly a crime without it.
- Testing tools are not forbidden just because they can be misused.
- So far, good intentions do not reliably protect you from punishment.
- Only somebody who is entitled to decide about the system can give permission. That is not always the person who asks.
- A permission includes the scope, exclusions, the period and a condition for stopping.
- Whoever finds a gap by chance stops, takes nothing and reports it.

### Review questions

1. A testing program is also popular with criminals. Is it therefore an offense to own it?
2. The boss signs the permission for the whole office network. Why may Jonas still not test the leasing company's printer?
3. Why does a condition for stopping belong in the permission, although nobody wants to break anything?
4. You stumble upon an open folder with somebody else's invoices. Why do you not save any of them as proof?

<details>
<summary>Answers</summary>

1. No. According to the decision of the Federal Constitutional Court of 2009, it is not enough that the program is suitable. What matters is whether it was developed or changed with the intention of committing such offenses, and whether this intention showed itself outwardly.
2. It does not belong to the office, and the leasing company runs it. The boss can only allow what she is entitled to decide about.
3. Old devices can answer even harmless requests by failing. In the heat of the moment, nobody likes to judge their own test. A condition that was settled beforehand takes the decision off your hands.
4. You would have taken data that is not yours, and that can get you into trouble yourself. A note of what you saw, when and where is enough for the operator and the BSI.

</details>

### New terms

permission to test, scope, IS penetration test. Short explanations are in the glossary (chapter @glossary).

### What comes next

You now know which devices you may test. Before the technology begins, one more look is missing: at the people whose data runs through your network. Chapter @data-protection shows what data protection asks of you, and why it often wants the same as IT security, but not always.

## Sources {-}

The Federal Ministry of Justice offers an English translation of the Criminal Code at <https://www.gesetze-im-internet.de/englisch_stgb/>. It is not official and may be behind the German text.

1. § 202a StGB (in German), <https://www.gesetze-im-internet.de/stgb/__202a.html>
2. § 202b StGB (in German), <https://www.gesetze-im-internet.de/stgb/__202b.html>
3. § 202c StGB (in German), <https://www.gesetze-im-internet.de/stgb/__202c.html>
4. § 303a StGB (in German), <https://www.gesetze-im-internet.de/stgb/__303a.html>
5. § 303b StGB (in German), <https://www.gesetze-im-internet.de/stgb/__303b.html>
6. Federal Constitutional Court (Bundesverfassungsgericht), order of May 18, 2009, 2 BvR 2233/07 and others, press release no. 67/2009 (in German), <https://www.bundesverfassungsgericht.de/SharedDocs/Pressemitteilungen/DE/2009/bvg09-067.html>
7. Federal Ministry of Justice: Referentenentwurf zur Modernisierung des Computerstrafrechts (draft bill on computer crime, in German), November 2024, information paper at <https://www.bmjv.de>
8. Gesellschaft für Informatik: Policy Brief zur Reform des Computerstrafrechts (in German), October 14, 2026, <https://gi.de/meldung/policy-brief-reform-des-computerstrafrechts>
9. Nmap Network Scanning, section "Legal Issues", <https://nmap.org/book/legal-issues.html>
10. DFN association: Benutzungsordnung DFNInternet (rules of use, in German), section 3.1, <https://www.dfn.de/dienste/network-and-communication-services/dfninternet/benutzungsordnung-dfninternet>
11. BSI: Ein Praxis-Leitfaden für IS-Penetrationstests (guide to penetration tests, in German), version 1.2, November 2016, <https://www.bsi.bund.de/SharedDocs/Downloads/DE/BSI/Sicherheitsberatung/Pentest_Webcheck/Leitfaden_Penetrationstest.pdf>
12. § 3 TDDDG (in German), <https://www.gesetze-im-internet.de/ttdsg/__3.html>
13. BSI: Schwachstelle melden (reporting a vulnerability, in German), <https://www.bsi.bund.de/Schwachstellenmeldung>; the legal basis is § 5 BSIG (in German), <https://www.gesetze-im-internet.de/bsig_2025/__5.html>
