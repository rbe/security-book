# Which Rules Apply

**Learning goal:** After this chapter you can give reasons why a requirement applies to your organization or a project, go through one topic in the catalog of Grundschutz++, and decide whether a project needs an impact assessment.

**Prerequisites:** Chapters @risks and @data-protection. For Part B of the exercise you need a computer with `curl` and `jq`, for everything else only something to write with.

> **Tested with:** This chapter describes the legal situation in Germany as of December 2026 from the point of view of technology. The statements were compared with the legal texts and the publications of the BSI and the supervisory authorities, but no lawyer has reviewed them. The chapter does not replace legal advice. The commands for the catalog ran on December 25, 2026 with `jq` 1.7.

> **Outside Germany:** NIS-2 is an EU directive, so every member state has a law that corresponds to the German BSI Act, with its own authority and its own deadlines. The data protection impact assessment comes from the GDPR and is the same in the whole EU. Grundschutz++ and the Standard Data Protection Model are German methods. Nobody abroad will demand them, but both are free and well worked out. Where you would name them in a contract, others name ISO/IEC 27001 or the NIST Cybersecurity Framework. The shared analysis in chapter @one-analysis works with any of them.

## The questionnaire with 64 rows

The planning office is to help plan a transformer station for the city utility, the largest job in years. Before the contract comes a spreadsheet with 64 rows, to be returned by Friday. Row 9: "Are you an important entity within the meaning of NIS-2?" Row 17: "By which method do you rate risks?" Row 31: "Is there an impact assessment for the processing of personnel data?" Behind every row there are two boxes and an empty column.

Jonas ticks "yes" wherever he has heard the word before. The boss is supposed to sign, and gets stuck at the empty column. Its heading is "Proof".

Behind the 64 rows there are only a few sets of rules. They overlap, use the same words and want different things. This chapter sorts them and settles which of them apply. Chapter @one-analysis then serves them with *one* analysis, so that you do not write down the same thing four times.

## Which requirement applies to you?

| Requirement | Applies if | In view | In the end you have |
|---|---|---|---|
| **NIS-2**, put into German law by the BSI Act (BSIG) | Sector and size match | The business and everybody who depends on it | Measures with proof in ten areas |
| **Data protection impact assessment** under Art. 35 GDPR | A project is likely to bring a high risk for people | The people behind the data | A written check before the start |
| **Grundschutz++** of the BSI | A contract or a regulation demands it, otherwise voluntary | The organization | A cycle with requirements to tick off |
| **Standard Data Protection Model** of the supervisory authorities (chapter @one-analysis) | Voluntary | The people behind the data | Goals that a test can confirm or refute |

The first two are duties. The other two are tools with which you fulfill duties. If somebody asks "Do you do NIS-2 or Grundschutz?", that is like asking whether you pay taxes or use a spreadsheet.

## NIS-2: ten points and a signature

The BSI Act puts the European directive **NIS-2** into German law. NIS-2 is the name you find in the offers that land in your mailbox.

**Does it cover you?** It is best to settle this today and not on the day of an incident. A rule of thumb from Section 28 BSIG: companies in the sectors named in the act are covered from 50 employees on, or from more than 10 million euros in both turnover and balance sheet total, and some kinds of services even below that [1]. Educational institutions do not count as research institutions within the meaning of the act (Section 2 BSIG). That does not automatically put a university out of reach: single activities can bring it under the act, and state law can contain reporting duties of its own. Have a lawyer settle this.

If you are covered, you must report significant incidents within 24 hours (section @reporting-when-the-bsi-act-applies). But that is only one part. Section 30 BSIG demands measures that are suitable, proportionate and effective, and that you document them [2]. The minimum list has ten points. You know most of them:

| Section 30(2) demands, shortened | In this book |
|---|---|
| 1. Risk analysis and security concept | @risks, @one-risk-analysis-two-questions |
| 2. Handling incidents | @emergency, @responding |
| 3. Keeping the business running, backup, recovery, crisis management | @office-backup, @server-backup, @working-while-the-it-is-down |
| 4. Security of the supply chain, that is, of your service providers | @visitors-and-providers, @what-you-have-to-deliver, @accounts-outside-the-house, @buying-in-and-moving-out-again |
| 5. Security in buying, developing and maintaining, handling vulnerabilities | @vulnerabilities, @owasp, @untrusted-input |
| 6. Checking whether the measures work | @nmap, @simulating-attacks, every counter-check |
| 7. Basic training and awareness | @practicing-instead-of-lecturing |
| 8. Cryptography | @cryptography, @keys-and-certificates |
| 9. Staff, access control, administration of the systems | @hardening-servers, @central-login |
| 10. Multi-factor sign-in, secured communication, also in an emergency | @yubikey-keys-you-can-touch, @office-cloud, @central-login, @the-steps-of-incident-response |

Management cannot pass this on to the technicians. Under Section 38 BSIG, management must implement and supervise the measures and take part in training regularly itself. If it culpably breaches this duty, it is liable to its own organization for the damage [3].

**And if you are not covered?** Then point 4 may still catch you. Larger customers must watch over their suppliers and send questionnaires. Answer honestly and with proof: the date of the last test restore convinces more than a cross at "yes". Even without a duty, the table is useful as a checklist for whether a whole topic is missing in your network.

## Grundschutz++: a cycle to look things up in

You do not have to invent the cycle from chapter @risks yourself. With **Grundschutz++** (roughly "baseline protection"), the BSI describes a method that is worked out in detail. Since October 2026, it has been replacing the previous **IT-Grundschutz** step by step. It has two parts:

- **The method** is in BSI Standard 300-1. It leads in five steps through collecting and planning, analyzing the requirements, implementing, monitoring and continuous improvement [4]. That is our cycle with a slightly finer division.
- **The user catalog** says what is to be done. In December 2026 it contains 1,014 requirements in 20 subject areas, the **practices** (Praktiken) [5]. It is maintained all the time, so the number changes.

Every requirement has a number and is built by the same pattern. The catalog exists only in German. An example:

> **BER.5.8** Berechtigung für Anwendungen von Externe Netzanschlüssen SOLLTE Phishing-resistente Mehr-Faktor-Authentisierung für alle Schnittstellen, auf die von Extern zugegriffen werden könnte, aktivieren. [5]

In English: for applications on external network connections, access management SHOULD activate phishing-resistant multi-factor authentication for all interfaces that could be accessed from outside. It is no prettier in German, but it can be read: `BER` is the practice *Berechtigung* (access rights). What matters is the word in capital letters:

| Word | Meaning | Number |
|---|---|---|
| **MUSS** (must) | to be fulfilled without exception | 150 |
| **SOLLTE** (should) | to be fulfilled; whoever deviates permanently rates the risk and gives reasons | 637 |
| **KANN** (can) | voluntary | 227 |

In addition, every requirement carries a *security level*: `normal-SdT` for the state of the art with a normal protection requirement (784 requirements) or `erhöht` (raised) for more (230). You know this rating from section @what-to-protect-the-security-objectives: with a high protection requirement, the method also demands a risk assessment of your own.

For an office with twelve people, the whole catalog is too much. As a checklist for a single topic, it is excellent. Read the chapter in this book first, and then go through the matching group, first MUSS, then SOLLTE:

| Topic | Groups in the catalog | Chapter |
|---|---|---|
| Rating the protection requirement | GC.7 Informationssicherheitseinstufung | @risks |
| Deleting and destroying | ASST.7 Löschen und Vernichten | @risks, @data-protection |
| Pseudonymizing, anonymizing | ASST.3.7, ASST.3.8 | @data-protection |
| Encrypted transmission | KONF.14.1, ASST.4.2 | @cryptography, @vpn |
| Encrypted storage | KONF.3.2, KONF.11.8, NOT.4.8 | @cryptography, @hardening-servers, @server-backup |
| Keys and certificates | BER.7 Schlüsselmanagement | @keys-and-certificates |
| Second factor | BER.5 Umgang mit Authentisierungsmitteln | @cryptography, @office-cloud, @central-login |
| Network planning and firewall | ARCH.2 Netzdesign, ARCH.5 Perimeterschutz | @planning-firewalls to @running-pf, @university-network |
| VPN | ARCH.6 Vertraulichkeit und Integrität im Weitverkehrsnetz | @vpn |
| Wi-Fi | ARCH.3 Wireless LAN | @wifi |
| Servers and workplaces | KONF.2 Konfiguration von Systemen, KONF.7 Schutz vor Schadcode | @workplaces, @host-firewalls, @hardening-servers |
| Accounts and rights | BER.3 Zugangskonten, BER.4 Berechtigungsmanagement | @workplaces, @accounts-and-people, @hardening-servers, @central-login |
| Backup | NOT.4 Datensicherung | @office-backup, @server-backup |
| Logs and detection | DET.3 Protokollierung, DET.6 Vorfallserkennung | @monitoring |
| Limiting logs | DET.3.5 | @data-protection, @monitoring |
| Vulnerabilities and updates | DET.5 Management von Schwachstellen, KONF.8 Sicherheitsupdates | @vulnerabilities |
| Applications | KONF.10 Konfiguration von Anwendungen, DEV Entwicklung | @owasp, @untrusted-input |
| Incidents | REA Sicherheitsvorfallsbehandlung | @emergency, @responding |

The form is new as well. The catalog is no longer a book but a file in the OSCAL format (Open Security Controls Assessment Language), which programs can read. With `jq` you pull out the list for one topic, here the backup (Datensicherung):

```console {on="Debian 13, jq"}
$ curl -o catalog.json 'https://raw.githubusercontent.com/BSI-Bund/Stand-der-Technik-Bibliothek/main/control_layer/Grundschutz%2B%2B/Grundschutz%2B%2B-resolved_catalog.json'
$ jq -r '.. | objects
    | select(any(.props[]?; .name=="label" and (.value | startswith("NOT.4."))))
    | (.props[] | select(.name=="label").value) + "  " + .title' catalog.json
NOT.4.1  Dokumentation der Quellen
NOT.4.2  Sicherung des Systems
NOT.4.3  Sicherung der Anwendung
...
```

The first three titles mean: documenting the sources, backing up the system, backing up the application. You get the wording of a single requirement like this:

```console {on="Debian 13, jq"}
$ jq -r '.. | objects
    | select(any(.props[]?; .name=="label" and .value=="NOT.4.6.1"))
    | .parts[0].prose' catalog.json
Notfallplanung SOLLTE die Datensicherung getrennt von den Originaldaten platzieren.
```

In English: emergency planning SHOULD place the backup separately from the original data. In some requirements there is a placeholder in curly braces in the middle of the sentence, for example for a period of time. You set this value yourself.

If you prefer to browse, use the viewer at <https://bsi-community.github.io/Stand-der-Technik-Viewer/>.

> **Tested with:** The old IT-Grundschutz with its compendium (edition 2023, 111 modules such as `NET.3.2 Firewall`) is no longer developed, but can still be certified until November 30, 2031. Applications under Grundschutz++ are to be possible from January 1, 2027, and the year 2027 counts as a phase for early adopters [6]. So far, there are aids for implementation for only some of the requirements. If you come across module numbers in contracts or tenders, the old version is meant. If you are starting fresh, begin with Grundschutz++.

### A look at America

Larger organizations often work with the Cybersecurity Framework of the American institute NIST (National Institute of Standards and Technology). Its version 2.0 knows six functions: Govern, Identify, Protect, Detect, Respond and Recover [7]. The idea is the same as in chapter @risks. Our Plan sums up the first two, our Respond the last two.

## The data protection impact assessment

Some projects are so risky for the people concerned that a thorough check is needed beforehand. It is called a **data protection impact assessment** (DPIA, in German Datenschutz-Folgenabschätzung, DSFA) and is in Art. 35 GDPR. At its core, it is a risk analysis like the one in chapter @risks, only looking the other way: it is about the harm to *people*.

### Do I need one?

![Decision path: standard case in the law, mandatory list of the DSK, two or more criteria, otherwise note the reasons](../images/dpia.svg)

*Figure: The preliminary check is called a threshold analysis. A no is written down as well.*

The preliminary check, the **threshold analysis** (Schwellwertanalyse), has three stages.

**1. Is it a standard case in the law?** Art. 35(3) GDPR names three [8]:

- a systematic, automated evaluation of people on which serious decisions depend
- the *large-scale* processing of especially sensitive data under Art. 9 or of details about criminal offenses
- the systematic, large-scale monitoring of publicly accessible areas

Details about criminal offenses have a rule of their own in Art. 10 GDPR. They may be processed only under the control of an authority, or where a law allows it and protects the people concerned [8]. In IT you meet them in the file on an incident in which a colleague is a suspect. Ask for advice before you start one.

**2. Is it on the mandatory list?** For private bodies, the DSK, the conference of the German supervisory authorities, has put together 17 kinds of processing [9]. Three of them can concern a network:

- **No. 8:** large-scale processing of data about the behavior of employees, if it can have consequences for them. As examples the list names the central recording of internet use and systems against data leaks that build profiles
- **No. 4:** large-scale processing of whereabouts
- **No. 12:** tracking people through the Wi-Fi or Bluetooth signals of their devices

The DSK is not an authority and makes no laws. Its resolutions bind its members, that is, the supervisory authorities, and a member that voted against one can declare that it does not follow it [10]. For you that means: the list tells you how your own authority will most likely see the case. For authorities and universities, the supervisory authorities of the German states keep lists of their own. In the other EU countries, the national authority publishes such a list.

**3. Do several criteria apply?** The European supervisory authorities name nine signs of a high risk. From two hits on, a DPIA is usually necessary, and sometimes one is enough [9]:

| No. | Criterion |
|---|---|
| 1 | People are evaluated or scored |
| 2 | Decisions are made automatically and have noticeable consequences |
| 3 | People are systematically observed |
| 4 | Confidential or highly personal data is involved |
| 5 | The scale is large |
| 6 | Sets of data are matched or combined |
| 7 | The people concerned are vulnerable, such as children, patients or employees |
| 8 | New technology is used |
| 9 | People are kept from exercising a right or using a service |

Employees count as vulnerable because they depend on their employer. So with technology that observes them, two criteria are quickly met.

If the result is no, note it with the reasons and the date. When in doubt, this half page is your proof.

### How does it work?

Art. 35(7) prescribes four parts [8]. With what you already know, they are well within reach. The DSK has a short paper on it, No. 5 (Kurzpapier, in German), and chapter @one-analysis shows the work step by step:

1. **Describe.** What is processed for what, with which systems, and where does the data flow? The entry in the records is the beginning, and a network plan helps.
2. **Check the necessity.** Would it also work with less data, for a shorter time or without any link to persons?
3. **Rate the risks for the people concerned.** Go through the seven protection goals and ask for each what can go wrong. Reckon with abuse from inside as well.
4. **Decide on measures.** After that, you rate the residual risk again.

The data protection officer is asked for advice, if there is one. Where it fits, you also get the view of the people concerned, for example through the works council. Responsibility stays with management.

If the risk stays *high* despite all measures, the organization must ask the supervisory authority *before* the start (Art. 36 GDPR). That is a warning sign. It is usually better to change the project.

A DPIA is not made for the filing cabinet. If the system or the threat changes, you check it again. The yearly plan from chapter @responding is a good place for the date.

### An excerpt as an example

For the collection point from chapter @data-protection, the way Jonas had built it *at first*:

| Protection goal | What can happen to people? | Risk | Measure | After that |
|---|---|---|---|---|
| Unlinkability | The employer analyzes who is applying elsewhere | high | Purpose set, queries only by two people together and for a reason, queries logged | medium |
| Data minimization | Web addresses give away illnesses or debts | high | Only the name of the other side, the categories health and banks left out | medium |
| Transparency | Employees know nothing of the recording | high | Information before the start, agreement with everybody | low |
| Confidentiality | An attacker captures the log | medium | Deadline of 90 days, encryption, zone of its own | low |

No entry in the second column is about the office. If nothing but "damage to our image" comes to your mind while filling it in, you have slipped into the wrong way of looking.

> **Tested with:** Under the name *Digital Omnibus*, the EU is negotiating changes to the GDPR. Among other things, the Commission wants to replace the national DPIA lists with a European one [11]. The Council has supported this in principle since October 21, 2026 [12]. In Parliament, there was only a draft report of the committees in October 2026 [13]. So the existing law applies.

## Exercise: Does it apply to you?

Take a project from your network that touches the data of people: a new cloud service, the web proxy, the VPN, a camera system. If you have none, take the guest Wi-Fi of the planning office from the exercise in chapter @data-protection. For each device, it stores the hardware address, the access point and the time for seven days.

**Part A: What applies to you? (15 minutes).** Check with Section 28 BSIG whether your organization is covered, or with the NIS-2 law of your country. Write down the result, the reason and the date. Also note who has to confirm the result.

**Part B: One topic from the catalog (20 minutes).** Get the group NOT.4 from the catalog of Grundschutz++. Choose five requirements and enter for your network: fulfilled, partly or open, and the proof. A "fulfilled" without proof counts as "open".

**Part C: Threshold analysis (15 minutes).** Go through the three stages for your project and write down the result with the reasons.

<details>
<summary>Sample solution for the planning office and its guest Wi-Fi</summary>

**Part A:** Twelve employees are far below 50, turnover is far below 10 million euros, and the office provides none of the services that are covered below that as well. Result: not covered. So row 9 of the questionnaire says "no", and that is not a bad answer. The boss confirms the result, when in doubt after a call to the lawyer.

**Part B:**

| Requirement | Status | Proof |
|---|---|---|
| NOT.4.1 Documenting the sources | fulfilled | List of the backed-up folders of December 4 |
| NOT.4.4 Automatic backup | fulfilled | Status message from last night |
| NOT.4.6.1 Separate storage | fulfilled | USB disk at the boss's home, swap list |
| NOT.4.14 Procedure for restoring | open | Jonas knows it by heart, and that is exactly the problem |
| NOT.4.15.1 Test of the restore | partly | Brought back one file on December 3, never yet a whole project |

This table can go along with the questionnaire. Two honest gaps with a date are more credible than 64 crosses at "yes".

**Part C:** There is no standard case in the law, the scale is small. No. 12 of the mandatory list covers tracking people through radio signals. The office does not do that as long as it uses the data only for finding faults and deletes it quickly. Of the nine criteria, at most one applies in part, systematic observation. Result: no DPIA, reasons and date noted.

</details>

### How to check your solution

- For every requirement there is a result with a reason and a date, even if it says "does not apply to us".
- No "fulfilled" without a proof that another person can follow.
- The threshold analysis has an answer for each of the three stages, and a no has a reason.

## Summary

- NIS-2 and the impact assessment are duties if their conditions are met. Grundschutz++ and the Standard Data Protection Model are methods with which you fulfill them.
- If your organization is covered by NIS-2, ten areas of measures come with it, and management answers for them. Even those who are not covered get the questions from their customers.
- Grundschutz++ consists of a method and a catalog. As a checklist for a single topic, it is useful in a small network too.
- A DPIA is a risk analysis from the point of view of the people concerned. The threshold analysis settles whether you need one, and a no needs reasons as well.
- If the risk for people stays high, you ask the supervisory authority before the start, or you change the project.

### Review questions

1. An office with twelve people is not covered by NIS-2. Why does it get questions about it all the same?
2. In the catalog, a requirement says SOLLTE. May you leave it out?
3. Your project is on none of the lists and in none of the standard cases. Are you done with the threshold analysis?
4. Why is it not enough in a DPIA to rate the risk "damage to our image"?
5. A customer asks: "Do you do NIS-2 or Grundschutz?" What is wrong with the question?

<details>
<summary>Answers</summary>

1. Whoever is covered must also watch over the security of their supply chain, and so asks their service providers.
2. Only with reasons. Whoever deviates permanently rates the risk and writes down why it is bearable. The requirements with KANN are voluntary, those with MUSS apply without exception.
3. No. The nine criteria are still missing. From two hits on, a DPIA is usually necessary. After that, you note the result with the reasons and the date.
4. That is damage to the organization. The DPIA asks about the consequences for the people concerned, such as disadvantages at work, financial losses or being exposed.
5. NIS-2 is a duty that applies or does not apply. Grundschutz++ is a method with which you can fulfill such a duty. One does not replace the other.

</details>

### New terms

NIS-2, Grundschutz++, IT-Grundschutz, data protection impact assessment, threshold analysis. Short explanations are in the glossary (chapter @glossary).

### What comes next

[Row 9]{.plain} of the questionnaire is answered. [Rows 17 and 31]{.plain} are still open: the method for rating risks, and the impact assessment for the personnel data. Both ask about the same files, and the office is about to do the work twice. Chapter @one-analysis puts it into one table.

## Sources {-}

1. BSI Act (BSIG), Section 28 (which entities are covered, in German), <https://www.gesetze-im-internet.de/bsig_2025/__28.html>
2. BSI Act (BSIG), Section 30 (risk management measures, in German), <https://www.gesetze-im-internet.de/bsig_2025/__30.html>
3. BSI Act (BSIG), Section 38 (duties of management, in German), <https://www.gesetze-im-internet.de/bsig_2025/__38.html>
4. BSI Standard 300-1: Methodik Grundschutz++, version 1.0, October 20, 2026, published on October 26, 2026 (in German), especially section 4 and annex 3 (criteria 14, 15, 27 to 30), <https://www.bsi.bund.de/dok/grundschutz-plus-plus>
5. BSI: Anwenderkatalog Grundschutz++ (user catalog, in German), as of December 18, 2026, Stand-der-Technik-Bibliothek, <https://github.com/BSI-Bund/Stand-der-Technik-Bibliothek>, license CC BY-SA 4.0. All numbers were counted from this file. On data protection as an interface, see GC.9.1. The English versions of single requirements in this chapter are our own translation.
6. HiSolutions: Grundschutz++ kompakt, Der Anwenderkatalog nach BSI-Standard 300-1 (the catalog in brief, in German), fall 2026, <https://www.hisolutions.com/fileadmin/PDF/Knowhow-to-go/Know-how2go__Grundschutz___Anwenderkatalog_nach_BSI-Standard_300-1_Benjamin-Neweling.pdf>
7. NIST: Cybersecurity Framework 2.0, Resource & Overview Guide (SP 1299), February 2024, <https://nvlpubs.nist.gov/nistpubs/SpecialPublications/NIST.SP.1299.pdf>
8. Art. 10, 35 and 36 GDPR, official text: <https://eur-lex.europa.eu/legal-content/EN/TXT/?uri=CELEX:32016R0679>
9. Datenschutzkonferenz: Liste von Verarbeitungsvorgängen nach Art. 35 Abs. 4 DS-GVO für den nichtöffentlichen Bereich (list of processing that needs an impact assessment, in German), version 1.1, October 17, 2018, <https://datenschutz-hamburg.de/fileadmin/user_upload/HmbBfDI/Datenschutz/Informationen/DSFA_Muss-Liste_fuer_den_nicht-oeffentlicher_Bereich_-_Stand_17.10.2018.pdf>. The nine criteria come from the working paper WP 248 rev. 01 that is named there.
10. Datenschutzkonferenz: Geschäftsordnung (rules of procedure, in German), as of February 2024, section A, <https://www.datenschutzkonferenz-online.de/media/dsk/Geschaeftsordnung_DSK_Stand_Februar-2024.pdf>
11. European Commission: Proposal COM(2025) 837, November 19, 2025, <https://eur-lex.europa.eu/legal-content/EN/TXT/HTML/?uri=CELEX:52025PC0837>
12. Council of the EU: negotiating mandate, document 14756/26, October 22, 2026, <https://data.consilium.europa.eu/doc/document/ST-14756-2026-INIT/en/pdf>, and press release of October 21, 2026
13. European Parliament: procedure 2025/0360(COD), as of October 27, 2026, <https://oeil.europarl.europa.eu/oeil/en/procedure-file?reference=2025/0360(COD)>
