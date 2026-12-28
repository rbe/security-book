# Assessing Risks

**Learning goal:** After this chapter you can name the five greatest risks to your network, rate them, and put them in order of urgency.

**Prerequisites:** none. You need only something to write with, and about an hour for the exercise.

## Why a firewall alone is not enough

A planning office with twelve staff buys a good firewall. A service provider sets it up, all incoming connections are blocked, and the test report is green. Four months later all project files are encrypted, and a ransom note is on the screen.

The firewall worked without a fault. An employee had opened an attachment that looked like an invoice. The malware made a connection from the inside to the outside, and outgoing connections were allowed. It found the network drive that all twelve people could write to. The backup was on the same drive.

The office is invented, and it will stay with us through the whole book. What happened there is ordinary. Three things can be learned from it:

1. **There was no single mistake.** Four circumstances came together: a convincing attachment, outgoing traffic that was allowed, a drive with too many writers, and a backup in the wrong place. Fixing any one of them would have prevented the damage or made it smaller.
2. **The product they bought solved another problem.** The firewall protected against connections from outside. What the office needed was protection against a program that was already inside.
3. **Nobody noticed.** Several days passed between opening the attachment and the encryption. During that time, one attentive look at the logs would have been enough.

So security is no state that you reach once, and no device that you buy. It is work that repeats: assess risks, set up protection, notice attacks, respond, and learn from it. Bruce Schneier's book *Secrets and Lies* takes the same view and goes well with this chapter.

This chapter gives you the tools for the first step, the assessment. It has almost no technology in it, and that is on purpose. If you do not know what you want to protect, and from what, the best tools of the following chapters will only help you guess.

> **Outside Germany:** The laws, authorities and standards in this book are those of Germany and the European Union. The most important name is the BSI, the German Federal Office for Information Security. Many countries have an office like it: CISA in the United States, the NCSC in the United Kingdom, ANSSI in France. Look up yours now. You will need its situation report, its warnings and its emergency contact.

## What to protect: the security objectives

"Our data should be safe" sounds reasonable, but nobody can check it. Safe from what? From other people's eyes, from changes, from loss? The **security objectives** split the wish into properties that you can talk about.

| Security objective | Question | Violation in the planning office |
|---|---|---|
| **Confidentiality** | Who may see it? | A competitor reads the calculation of an offer |
| **Integrity** | Is it unchanged and correct? | An invoice suddenly shows somebody else's account number |
| **Availability** | Is it there when you need it? | The project files are encrypted, the deadline is missed |

A fourth objective is often added, **authenticity**: does something really come from the person named as the sender? An email from the boss that asks for an urgent bank transfer is a case for it.

### The objectives compete

You can rarely bring all three objectives to the maximum at once. Strong encryption protects confidentiality but puts availability in danger: if the key is lost, your own data is gone too. Many copies improve availability and harm confidentiality, because every copy can be stolen.

So for everything important that you own, decide which objective leads. For our office it looks like this:

| Asset | Leading objective | Reason |
|---|---|---|
| Current project files | Availability | Without them work stops and deadlines pass |
| Salary data | Confidentiality | A day without it hardly matters, a publication cannot be taken back |
| Accounting and payment data | Integrity | A change that nobody notices sends money elsewhere |
| Public website | Integrity | The content is public anyway, but nobody may falsify it |

> **Remember:** Do not ask "Is this safe?" Ask "Which security objective is violated here if something goes wrong?"

### Protection requirement: how bad would it be?

The security objectives say *what* can be violated. The **protection requirement** (in German *Schutzbedarf*, a term you will meet in every document of the BSI) says *how bad* that would be. You rate it for each objective separately, by the damage and not by the likelihood. Two levels are enough to start with:

| Level | Damage if the objective is violated | Example in the planning office |
|---|---|---|
| **normal** | limited and manageable | The calendar is down for a day |
| **high** | considerable, perhaps a threat to the existence of the office | Salary data becomes public, all project files are lost |

Damage is more than money. Think too of broken laws and contracts, danger to people, interrupted work, and your reputation.

Older documents have a third level, *very high*. The new BSI Standard 300-1 needs only *normal* and *high*. You may use finer levels of your own if you assign them to these two [1]. Chapter @university-network does that for a university.

Technology has no protection requirement of its own, it *inherits* one. Three rules help:

- **The highest counts.** If the lunch menu and the salary data are on one server, the server has the protection requirement of the salary data.
- **Many small things add up.** Twenty applications with a normal protection requirement on a single server can add up to a high one, because they all fail at the same time.
- **Spreading helps.** If two equal servers run side by side, the failure of one is less bad. That holds only for availability.

### Protection classes: how is it destroyed?

Protection includes the end: what happens to the printout, the hard disk, the old phone? The standard DIN 66399, internationally ISO/IEC 21964, has **protection classes** for that. They sort data by how thoroughly the medium must be destroyed [2]:

| Protection class | For | Examples | Security levels |
|---|---|---|---|
| **1** | normal protection requirement, internal data | ordinary letters, advertising | 1 to 3 |
| **2** | high protection requirement, confidential data | personnel files, salaries, offers, tax documents | 3 to 5 |
| **3** | very high protection requirement, secret data | health data of patients, secret research | 4 to 7 |

The **security level** describes the result: the higher the number, the smaller the pieces. A letter in front of it names the material, for example `P` for paper, `H` for hard disks with magnetic platters, and `E` for electronic storage such as SSDs and USB sticks. A shredder for personnel files should therefore say at least `P-3`, better `P-4`. For personal data, the choice does not start below level 3 [3].

It is hard to prove that an SSD has been overwritten, because the device itself decides where it writes. So encrypt such drives from the first day. When you retire them, it is then mostly enough to destroy the key.

### Three terms that are easy to mix up

| Term | Answers | Possible values |
|---|---|---|
| **Security objective** | What must not happen? | confidentiality, integrity, availability, authenticity |
| **Protection requirement** | How bad would it be? | normal, high |
| **Protection class** | How thoroughly must the medium be destroyed? | 1, 2, 3 |

One example with all three: for the salary data, the leading *security objective* is confidentiality, its *protection requirement* is high, and the printout falls into *protection class* 2.

Some organizations also call their internal levels of confidentiality "protection classes". Ask which meaning they have in mind.

So far, all three terms look at the damage to *the office*. Data protection asks the same question for the *people* whose data is stored there, and sometimes gets another answer. That is the topic of chapter @data-protection.

## Threat, vulnerability, risk

In everyday language these three words often mean the same. If you keep them apart, you find the right measure faster.

- A **threat** is something that could do damage: a blackmailer, a burst water pipe, a careless click. Threats exist without you. Mostly you cannot remove them.
- A **vulnerability** is a property of your system that opens the way for a threat: a missing update, a password that can be guessed, a server room below the water pipe. Here you can change something.
- A **risk** exists when both meet and damage follows. Two values describe it: how often must you expect it, and how great is the damage then?

Compare it with a home. The burglar is the threat, the window left open is the vulnerability. The risk depends on how often there are break-ins in the area and on what is in the apartment. An open window in an empty garage is a vulnerability, but hardly a risk.

### What this means in practice

A vulnerability scanner like the one in chapter @vulnerabilities quickly gives you a list of 200 findings. This list names vulnerabilities, not risks. A gap rated "critical" in a printer that can be reached only from a separate network can wait. A "medium" one in the mail server that faces the internet perhaps cannot. No tool translates findings into risks for you, because for that you must know what the system means to the business.

A useful description of a risk always names all the parts. This sentence helps:

> **[Threat]** uses **[vulnerability]** and causes **[damage]** to **[asset]**.

Compare:

- *Vague:* "Hackers"
- *Vague:* "The Wi-Fi is not secure"
- *Useful:* "A visitor uses the shared Wi-Fi password, reaches the network drive with it, and copies salary data."

The third sentence already holds three places where you can start: a separate network for guests, tighter access rights, and another place for the file. Nothing follows from "hackers".

## Who attacks?

Protection must fit the attacker. A door lock stops a casual thief, but not a locksmith. For planning, five groups are enough:

| Group | Goal | How they work | What it means for small networks |
|---|---|---|---|
| **Automatic search** | Any system that can be attacked | Programs check the whole internet for known gaps, all the time | Hits everybody, whoever they are |
| **Organized crime** | Money | Blackmail, fraud, selling access | The greatest danger for companies |
| **Insiders** | Revenge, advantage, often plain mistakes | Use the rights they have | Easily missed, because no break-in is needed |
| **The curious** | Showing skill, trying things out | Finished tools, little patience | More common at universities than in an office |
| **States** | Knowledge, influence, sabotage | Much time, money and gaps of their own | Matters mostly for research, politics and suppliers |

### "There is nothing to steal here"

This sentence mixes up two kinds of attack. In a targeted attack, somebody chooses you. In an untargeted attack, a program chooses everybody who has a certain gap, and only then asks what there is to take. Almost always something can be used: computing power, a mail account with a good reputation, the way to a larger customer, or your willingness to pay for your own data.

According to the BSI in November 2026, about 90 percent of the blackmail cases reported in Germany in 2025 hit small and medium-sized companies [4]. This number does not say how likely an attack on a single company is, because most companies are small. But it does refute the idea that you have to be big to be hit.

The speed has changed too. The BSI recently counted 160 new vulnerabilities a day. In the second quarter of 2026, 8 days passed between the moment a gap became known and its first use in attacks. In the reporting period before, it was 53 [5]. If you install updates once a quarter, you are regularly too late.

### Mistakes count too

Not every threat has an intention. A hard disk fails, somebody deletes the wrong folder, an excavator hits the cable. For availability it makes no difference whether a blackmailer or a defect destroyed the data. A good backup helps in both cases.

## The threat model: four questions

A **threat model** is an ordered answer to the question of what can go wrong. It sounds like a thick document, but for a small network it fits on two pages. Four questions lead you through it.

**Question 1: What matters to us?**
List assets, not devices. "The server" can be replaced, "the project data of the last ten years" cannot. Do not forget the things that look small: the login for managing your domain, the mail account through which all other passwords can be reset, the configuration of the firewall.

**Question 2: How can somebody get to it?**
Draw the network roughly, with all ways in: internet connection, Wi-Fi, remote access, service providers with maintenance access, laptops that go home in the evening, USB sticks, the front door. A sketch on paper is enough. While drawing, you will probably find at least one way in that everybody had forgotten.

**Question 3: What can happen on these ways?**
Go through each way with the groups from section @who-attacks, and write sentences with the pattern from section @threat-vulnerability-risk. Write everything down first and rate it later. If you already sort while you collect, you tend to drop what is uncomfortable.

**Question 4: What do we do about it, and how do we notice that it works?**
Many plans leave out the second half of this question. "We have a backup" is a claim. "On the 3rd of the month we restored a project file from the backup" is a proof.

### Drawing borders

A model that tries to cover everything is never finished. So write down what you leave out on purpose, for example: "We do not consider attacks by intelligence services." You can check this decision again later.

## Rating risks

After collecting, there may be twenty sentences on the paper. You cannot work on all of them at once. You need an order.

In its Standard 200-3, the BSI proposes four levels each for frequency and damage [6]. Levels are enough, because exact percentages pretend to a certainty that nobody has.

**How often must you expect it?**

| Level | Meaning |
|---|---|
| rare | at most every five years |
| medium | once in five years to once a year |
| frequent | once a year to once a month |
| very frequent | several times a month |

**How great is the damage?**

The standard calls the levels of damage *negligible*, *limited*, *considerable* and *threatening the existence*. What that means in euros is for you to decide. A day of standstill does not matter to a home lab. For an office just before a deadline it is a disaster.

A simple calculation helps you sort. If the whole IT of the planning office is down for three days, the lost working time alone costs this much, assuming 60 euros an hour:

> 12 people × 3 days × 8 hours × 60 euros = 17,280 euros

Contract penalties, the restore and angry customers come on top.

**Both together give the risk matrix:**

| Damage ↓ / Frequency → | rare | medium | frequent | very frequent |
|---|---|---|---|---|
| **threatening the existence** | medium | high | very high | very high |
| **considerable** | medium | medium | high | very high |
| **limited** | low | low | medium | high |
| **negligible** | low | low | low | low |

This matrix is an agreement, no law of nature. The standard explicitly allows you to adapt it. But change it *before* you rate and not afterwards, or you will calculate until the unpleasant results look nice.

### Common mistakes when rating

- **Overrating the spectacular.** Targeted espionage is in the news, the broken hard disk is not. Ask yourself: how often has this really happened to us, or to businesses we know?
- **Underrating the familiar.** "We have done it this way for years" describes luck just as well as security.
- **Rating alone.** IT knows the vulnerabilities, the specialists know the damage. Half an hour of talking gives you better values than a day alone at your desk.
- **Counting protection twice.** Rate today's state with the measures that work today. Planned ones do not count yet.

## Four ways to treat a risk

There are four options for each risk. Check them in this order:

1. **Avoid.** The cause goes away. The office no longer collects copies of the identity cards of applicants, so nobody can steal them. This option is often the cheapest.
2. **Mitigate.** A measure lowers frequency or damage. Most chapters of this book are about that.
3. **Transfer.** Somebody else carries a part of it, for example an insurance company or a service provider. Money can be replaced that way, trust cannot. The responsibility toward your customers usually stays with you too.
4. **Accept.** You know the risk and live with it, because a remedy would cost more than the damage you expect.

What is left after all measures is called the **residual risk**. It is never zero. The difference between accepting and ignoring is a piece of paper: who accepted the risk, when and why, and when will it be checked again? In a company or at a university, management makes this decision. It can accept only risks that it carries itself. If the damage hits other people, for example because their data lies open, a piece of paper is not enough. Then the office must reduce the damage or drop the project. The rules for this are in section @one-risk-analysis-two-questions.

> **Tip:** Have accepted risks confirmed. A short email is enough. It protects you when something happens. More often than you would expect, the request for confirmation also makes money appear for a measure after all.

## Defense in depth

Every single measure fails at some point. Software has bugs, people get tired, configurations grow old. **Defense in depth** expects that and puts several independent layers one behind the other.

With layers, the incident from section @why-a-firewall-alone-is-not-enough looks different:

| Layer | Measure | Effect in the example | Chapter |
|---|---|---|---|
| People and mail | Filter attachments, explicitly allow people to ask | Perhaps the attachment never arrives | @workplaces |
| Computer | Updates, restricted rights | The program does not start, or may do little | @workplaces |
| Network | Limit outgoing traffic, separate zones | The connection to the outside fails | @planning-firewalls to @running-pf |
| Data | Write access only where needed | One project is hit, not all of them | @workplaces |
| Monitoring | Report what looks odd | The attack is noticed after hours, not after days | @monitoring |
| Recovery | A tested backup, stored separately | The disaster becomes one lost day | @office-backup, @emergency |

The word that matters is *independent*. Two layers that hang on the same password are really one. The backup on the same network drive was no second layer. It was a second copy in the same burning house.

More layers are not automatically better. Each one costs care and can contain mistakes of its own. Three layers that somebody looks after protect you better than eight that nobody understands.

## Weighing benefit and effort

Security always has a price: money, time, convenience, sometimes privacy. Almost every measure makes you safer. So ask whether it is worth its price.

Check a planned measure with five questions:

1. Which risk from our list does it reduce?
2. By how much, and what does that depend on?
3. What does it cost in the first year, and in every year after that?
4. Which new problems does it create?
5. How will people get around it when it is in their way?

The last question often decides between success and failure. An example: the office thinks about having all passwords changed every 30 days. This is meant to reduce the risk that a stolen password can be used for a long time. In practice, many people then add a number that they count up every month, or they stick a note on the screen. The effort is high, the benefit low. A second factor at login gets in the way less often, and it helps even when the password is already known.

A measure that people get around every day is worse than none. It costs money and creates the feeling that the problem is solved.

## The cycle

Now the parts can be put together. Security runs in four phases, and the fourth leads back to the first.

![Cycle with the four phases Plan, Protect, Detect and Respond](../images/cycle.svg)

*Figure: Security as a cycle. Each phase hands something to the next: priorities, residual risk, alarm, lessons.*

- **Plan** gives you *priorities*. Without them you protect whatever is easy to protect.
- **Protect** leaves a *residual risk*. Because it is never zero, you need the next phase.
- **Detect** gives the *alarm*. Without it, you learn about the attack from the blackmailer.
- **Respond** gives you *lessons*. Without them, the incident happens again.

In the planning office, all the money went into the second phase. The first was missing, so the firewall protected against something other than the real risk. The third was missing, so the attack went unnoticed for days.

This is how the phases are spread over the book:

| Phase | Chapter |
|---|---|
| Plan | @risks to @data-protection, @requirements and @planning-firewalls; for large networks @university-network; the basics for it in @network-and-command-line and @common-attacks |
| Protect | @cryptography, @wifi to @office-cloud, @keys-and-certificates, @setting-up-pf to @central-login and @untrusted-input |
| Detect | @traffic-analysis, @nmap, @monitoring, @vulnerabilities, @owasp and @simulating-attacks |
| Respond | @emergency and @responding |

### How often does the wheel turn?

For a small network, one fixed review a year is enough. Three events call for an extra round:

- The network changes in an important way: a new site, a new service, a new service provider.
- Something has happened, to you or to a similar business.
- A new vulnerability affects a system that can be reached from the internet.

A small office needs no more procedure than that. If a client asks for a recognized method, or a project grows, use Grundschutz++, the method of the BSI, or one of the others from chapter @requirements.

## Exercise: Your risk list

**Goal:** a list of five rated risks for your own network. In chapter @common-attacks you add to it, in chapter @planning-firewalls it turns into firewall rules, and in chapter @emergency it gets its fixed place in the calendar. So keep the list, but do not leave it lying around: it describes your weakest points.

**Step 1: Assets (10 minutes).** Write down five to ten things that would hurt if they were lost, published or falsified. Add the leading security objective to each.

**Step 2: Ways in (10 minutes).** Sketch your network with every way in. Think of devices that are there only sometimes.

**Step 3: Risks (15 minutes).** Write at least ten sentences with the pattern from section @threat-vulnerability-risk. At least one should describe a mistake, and at least one a technical failure.

**Step 4: Rate (15 minutes).** Decide what the four levels of damage mean for you. Then choose frequency and damage for each sentence, and read the rating from the matrix. Start from today's state.

**Step 5: Choose (10 minutes).** Copy the five highest risks into the table. Decide for each risk whether you avoid, mitigate, transfer or accept it, and write down a proof.

Template:

```text
| No. | Risk | Frequency | Damage | Rating | Measure | Proof | Check on |
|-----|------|-----------|--------|--------|---------|-------|----------|
| 1   |      |           |        |        |         |       |          |
```

### Sample solution for the planning office

The ratings are assumptions for this example. Yours will look different.

| No. | Risk | Frequency | Damage | Rating | Treatment and measure | Proof |
|---|---|---|---|---|---|---|
| 1 | Blackmailers use a mail attachment to encrypt the network drive that everybody can write to, backup included | medium | threatening the existence | high | Mitigate: store the backup separately, split the write access | Restore one file every month |
| 2 | Fraudsters pose as the boss by mail and get somebody to transfer money, because nobody asks back | frequent | considerable | high | Mitigate: call back from 1,000 euros | A trial every half year |
| 3 | A program on the internet uses a known gap in the outdated website and falsifies its content | frequent | limited | medium | Mitigate: automatic updates | Check the version every month |
| 4 | The only hard disk of the server fails, and the project data of one day is missing | medium | considerable | medium | Mitigate: mirrored disks, daily backup | Status message by mail every day |
| 5 | A visitor reaches the network drive through the shared Wi-Fi and copies salary data | rare | considerable | medium | Mitigate: a separate guest network | Port scan from the guest network |

A firewall that blocks only incoming connections solves neither of the two highest risks. And risk 2 needs no technology at all, only an agreement.

### How to check your solution

- Every sentence names threat, vulnerability, damage and asset.
- Every rating follows the matrix that you fixed beforehand.
- Every measure has a proof that another person can follow.
- Somebody who knows your network has read the list, and has disagreed with at least one rating or confirmed them all.

## Summary

- Security is a cycle of planning, protecting, detecting and responding.
- Security objectives turn the wish for security into something you can check: confidentiality, integrity, availability and authenticity.
- The protection requirement rates the possible damage, the protection class decides how media are destroyed.
- Threats come from outside or inside, vulnerabilities belong to your own system. Only together with damage do they become a risk.
- Untargeted attacks hit everybody who has a matching gap.
- You can avoid, mitigate, transfer or accept risks. Ignoring them is not on the list.
- Several independent layers make up for the fact that each one fails at some point.
- A measure without a proof is a hope.

### Review questions

1. A server has a known gap, but it is switched off and about to be thrown away. Is there a vulnerability? A risk? What could become one when you throw it away?
2. Which security objective does an attacker violate who floods a website with requests?
3. Why is a backup on a drive that is always connected no independent layer?
4. The lunch menu and the personnel files are on one server. What protection requirement does it have for confidentiality?
5. A colleague suggests to "leave a risk as it is for now". What is missing to make it an accepted risk?

<details>
<summary>Answers</summary>

1. The vulnerability exists. There is no risk from attacks over the network as long as the server is off. Throwing it away creates another risk: somebody could read data from the hard disk.
2. Availability.
3. Malware that controls the computer also reaches the connected drive. One event destroys both copies.
4. That of the personnel files, so high. The highest counts.
5. A reason, a responsible person who may make this decision, and a date for the next check.

</details>

### New terms

security objective, confidentiality, integrity, availability, authenticity, protection requirement, protection class, security level, threat, vulnerability, risk, residual risk, threat model, defense in depth. Short explanations are in the glossary (chapter @glossary).

### What comes next

You now know what you want to protect, and from what. Before you examine your network, two things are missing: you must know what you may test at all, and how to handle other people's data safely. Chapter @permission settles the first, chapter @data-protection the second. After that, the technology begins.

## Sources {-}

1. BSI Standard 300-1: Methodik Grundschutz++, version 1.0, October 20, 2026, published on October 26, 2026 (in German), <https://www.bsi.bund.de/dok/grundschutz-plus-plus>. The levels of the protection requirement are in section 2.6.
2. Deutsches Ärzteblatt: Datenträgervernichtung nach DIN 66399 (destroying media, in German), <https://www.aerzteblatt.de/archiv/149244>
3. TU Braunschweig: Datenträgervernichtung nach DIN 66399, December 2018 (in German), <https://www.tu-braunschweig.de/fileadmin/Redaktionsgruppen/Stabsstellen/Datenschutz/Infotexte_und_Rundschreiben/datentraegervernichtung_nach_din_66399_121218.pdf>
4. BSI situation report 2026 (Lagebericht), presented on November 19, 2026, statement on blackmail cases quoted from MS Aktuell (in German), <https://ms-aktuell.de/welt/bsi-lagebericht-cyberangriffe-20-11-2026/>
5. BSI press release on the situation report 2026, quoted by Silicon Saxony (in German), <https://silicon-saxony.de/bsi-bsi-jahreslagebericht-cybersicherheitslage-in-deutschland-ist-angespannt-bis-kritisch/>
6. BSI Standard 200-3: Risikoanalyse auf der Basis von IT-Grundschutz, version 1.0, October 2017 (in German). Levels from tables 8 and 9, matrix from figure 3 (p. 26 f.), <https://www.bsi.bund.de/SharedDocs/Downloads/DE/BSI/Grundschutz/BSI_Standards/standard_200_3.pdf?__blob=publicationFile>

Further reading: Bruce Schneier, *Secrets and Lies. Digital Security in a Networked World*, 15th Anniversary Edition, Wiley 2015.
