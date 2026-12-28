# Requirements for Larger Projects

**Learning goal:** After this chapter you can give reasons why a requirement applies to a project, treat the risks for the organization and for people in one shared analysis, and turn a goal into a measure that can be tested.

**Prerequisites:** Chapters @risks and @data-protection. For Part B of the exercise you need a computer with `curl` and `jq`, for everything else only something to write with.

> **Tested with:** This chapter describes the legal situation in Germany as of December 2026 from the point of view of technology. The statements were compared with the legal texts and the publications of the BSI and the supervisory authorities, but no lawyer has reviewed them. The chapter does not replace legal advice. The commands for the catalog ran on December 25, 2026 with `jq` 1.7.

> **Outside Germany:** NIS-2 is an EU directive, so every member state has a law that corresponds to the German BSI Act, with its own authority and its own deadlines. The data protection impact assessment comes from the GDPR and is the same in the whole EU. Grundschutz++ and the Standard Data Protection Model are German methods. Nobody abroad will demand them, but both are free and well worked out. Where you would name them in a contract, others name ISO/IEC 27001 or the NIST Cybersecurity Framework. The shared analysis in this chapter works with any of them.

## The questionnaire with 64 rows

The planning office is to help plan a transformer station for the city utility, the largest job in years. Before the contract comes a spreadsheet with 64 rows, to be returned by Friday. Row 9: "Are you an important entity within the meaning of NIS-2?" Row 17: "By which method do you rate risks?" Row 31: "Is there an impact assessment for the processing of personnel data?" Behind every row there are two boxes and an empty column.

Jonas ticks "yes" wherever he has heard the word before. The boss is supposed to sign, and gets stuck at the empty column. Its heading is "Proof".

Behind the 64 rows there are only a few sets of rules. They overlap, use the same words and want different things. This chapter sorts them and shows how to serve them with *one* analysis instead of writing down the same thing four times.

## Which requirement applies to you?

| Requirement | Applies if | In view | In the end you have |
|---|---|---|---|
| **NIS-2**, put into German law by the BSI Act (BSIG) | Sector and size match | The business and everybody who depends on it | Measures with proof in ten areas |
| **Data protection impact assessment** under Art. 35 GDPR | A project is likely to bring a high risk for people | The people behind the data | A written check before the start |
| **Grundschutz++** of the BSI | A contract or a regulation demands it, otherwise voluntary | The organization | A cycle with requirements to tick off |
| **Standard Data Protection Model** of the supervisory authorities | Voluntary | The people behind the data | Goals that a test can confirm or refute |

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
| 7. Basic training and awareness | @email-technology-and-one-rule-for-people |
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
| Accounts and rights | BER.3 Zugangskonten, BER.4 Berechtigungsmanagement | @workplaces, @hardening-servers, @central-login |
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

**2. Is it on the mandatory list?** For private bodies, the DSK, the conference of the German supervisory authorities, has put together 17 kinds of processing [9]. Three of them can concern a network:

- **No. 8:** large-scale processing of data about the behavior of employees, if it can have consequences for them. As examples the list names the central recording of internet use and systems against data leaks that build profiles
- **No. 4:** large-scale processing of whereabouts
- **No. 12:** tracking people through the Wi-Fi or Bluetooth signals of their devices

For authorities and universities, the supervisory authorities of the German states keep lists of their own. In the other EU countries, the national authority publishes such a list.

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

Art. 35(7) prescribes four parts [8]. With what you already know, they are well within reach:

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

> **Tested with:** Under the name *Digital Omnibus*, the EU is negotiating changes to the GDPR. Among other things, the Commission wants to replace the national DPIA lists with a European one [10]. The Council has supported this in principle since October 21, 2026 [11]. In Parliament, there was only a draft report of the committees in October 2026 [12]. So the existing law applies.

## One risk analysis, two questions

The planning office wants to digitize the personnel files and store them with a cloud provider. There are two meetings. In one, Jonas fills in the risk list from chapter @risks. In the other, the external data protection officer works on the impact assessment. Both lists contain the item "encryption", both have a date and a person responsible, and they are not the same. The boss asks whether she is now paying for this twice.

A useful memory aid goes like this: data protection asks *what can happen to whom*, IT security asks *how to solve it*. The two meet at the measures. That explains why a shared analysis pays off. But it is too simple to work by:

- IT security also asks first what can happen. It just means somebody else: the organization.
- Data protection also brings solutions of its own. Leaving out, separating and deleting are not found in any firewall.
- Some risks are seen by only one side. The permitted use by your own organization is a risk for the employees and none for classic IT security.

This is why the BSI, in its earlier module `CON.2 Datenschutz`, distinguishes four kinds of risks [13]. The same four are in the Standard Data Protection Model [14]. In simple words:

| | What is the problem? | Example personnel file |
|---|---|---|
| **A** | The project itself goes too far | Every illness is recorded with its diagnosis |
| **B** | The measures of data protection are missing or do not work | Nobody deletes after somebody has left |
| **C** | The measures of IT security are missing or do not work | The laptop of the personnel department is not encrypted |
| **D** | The security measure itself violates data protection | A log gives away who opened whose file and when, and everybody can read it |

Only with C do both fields agree without being asked.

### How the shared analysis works

![Course of the shared analysis: describe, legal check, scenarios, two separate ratings, one list of measures, two different rules for the residual risk](../images/joint-analysis.svg)

*Figure: Description, scenarios and measures are shared. The rating and the decision about the rest stay separate.*

1. **Describe once.** Network plan, kinds of data, people involved, service providers. The entry in the records and the assets from chapter @risks are the same world. BSI Standard 300-1 even names the records as a source for finding business processes [4].
2. **The legal question first.** Is there a purpose, a legal basis and, with Art. 9 and 10, an exception? A no is not a risk that you reduce with technology. It stops the project until it has been changed.
3. **Collect scenarios together.** Use the sentence pattern from section @threat-vulnerability-risk and add the case that everything runs as planned. To do this, go through the seven protection goals and not only the first three.
4. **Rate twice.** Every scenario gets one rating for the organization and one for the people. Do not take an average. "High for the employees, low for us" does not give "medium", it gives an urgent need to act.
5. **Keep one list of measures.** Every measure is in it once, with all the risks it works against, a person responsible, a date and a proof. After that, both sides check: does it create a new risk?
6. **Decide by two rules.** More on this in a moment.

### The example: the digital personnel file

| No. | What can happen? | Organization | People | Measure |
|---|---|---|---|---|
| 1 | A thief takes the laptop of the personnel department and reads the files | medium | high | M1 encrypt the disk |
| 2 | Somebody reads along during the transfer to the provider | medium | high | M2 only TLS 1.2 and 1.3 |
| 3 | The provider, or an intruder there, reads the files | medium | high | M3 encrypt files before uploading, key in the office |
| 4 | Extortionists encrypt the storage, salaries are not paid | high | medium | M4 separate backup |
| 5 | Project management sees sick notes and hands out work accordingly | low | high | M5 authorization concept |
| 6 | Files are still there ten years after somebody has left | low | medium | M6 deletion concept |

First read rows 1 to 3. Here the wish that nothing flows out and the wish that nobody reads along lead to encryption on both sides. But these are *three* measures against three different readers. A single tick at "encryption" hides which of them is missing.

IT security alone would have ticked off rows 5 and 6 with "low". Data protection alone might have rated row 4 too low.

Asking about new risks brings three side effects to light. M4 creates copies that M6 wants to delete. So the backups expire after 90 days, and deleted files are deleted again after a restore. M5 needs an access log, and that is again a processing of personal data with a purpose and a deadline of its own. And M3 creates a risk for availability: if the key is gone, so are the files.

### Act or accept?

In section @four-ways-to-treat-a-risk, management was allowed to accept a residual risk. That still holds, but only for its *own* risks. Management does not carry the risks of the employees itself, so it cannot simply do without reducing them.

| What is left? | Who decides, and how? |
|---|---|
| Risk for the organization | Management may accept it: in writing, with a reason and a date for the next review |
| A MUSS in Grundschutz++ that is not fulfilled | Accepting is ruled out, says Standard 300-1 [4] |
| Low or medium risk for people | Management gives reasons in writing why the protection is adequate, and asks the data protection officer first |
| High risk for people | Change the project or give it up. If the organization wants to stick to it, it asks the supervisory authority before the start (Art. 36 GDPR) |
| Missing legal basis | Nothing to decide. This is a breach of the law and not a residual risk |

The supervisory authority has up to eight weeks for its answer and can extend this by six [15]. That belongs in the project plan.

Nor can the risk of the people be *transferred*. An insurance policy makes good the damage to the office. It does not help the colleague whose diagnosis is on the internet. This is why the Bavarian data protection commissioner accepts only two ways in data protection: reduce or avoid [16]. The Standard Data Protection Model rules out transferring as well. Management may accept only what is left after adequate protection [14].

> **Remember:** An organization can accept its own risks. Other people's risks it must avoid or reduce to an adequate level.

### Are there frameworks for this?

Yes, and almost all of them build a bridge between two procedures instead of melting them into one:

| Framework | What it connects | What it is good for |
|---|---|---|
| **Standard Data Protection Model** with IT-Grundschutz | The same three security objectives, four more, the same way of breaking things down and a section of its own on how they work together [14]. It means the previous IT-Grundschutz, Grundschutz++ is not in it yet. The earlier module `CON.2` builds the bridge from the other side [13] | The first choice in Germany, free of charge |
| **Grundschutz++** | Names data protection as an interface but has no part of its own for it. The risk register demands *at least* confidentiality, integrity and availability, so you may add goals [4, 5] | As a frame for the register, responsibilities and approvals |
| **NIST Privacy Framework 1.1** (December 2026) with the Cybersecurity Framework 2.0 | Draws both risks as two circles that overlap. The structure and parts of the content are coordinated [17] | The clearest in its idea. It does not know the GDPR and is more willing to let you accept risks |
| **ISO/IEC 27701:2025** with 27001 | A management system for data protection that fits the one for information security [18] | For companies that need a certificate |
| **ISO/IEC 27557** and **29134** | 27557 places data protection risks into the risk management of the organization, 29134 guides you through an impact assessment [18] | For looking things up, must be paid for |
| **LINDDUN** next to STRIDE | Two lists of questions about threats on the same data flow diagram, LINDDUN for data protection, STRIDE for security. Both names line up the first letters of the kinds of threats [19] | For teams that develop software themselves |

The experts do not agree on how far to merge. In a talk in 2025, Martin Rost of the data protection authority in Schleswig-Holstein warns against treating data protection as a kind of IT-Grundschutz with extras. He recommends separate procedures with clear interfaces and names the places where things get stuck: backup, logging and encryption [20]. The path in this section follows that. What is merged is the description, the scenarios and the measures, not the judgment.

For a small project, one table with the columns from above is enough. Use the seven goals of the Standard Data Protection Model for asking and the risk register for following up. The next section shows how the goals become measures. This is our suggestion and not a certified method. If an impact assessment is mandatory, the table must also cover all four parts from section @the-data-protection-impact-assessment.

## From duty to measure with the SDM

The list in section @one-risk-analysis-two-questions says "M5 authorization concept". Jonas sets up two groups in the storage and wants to tick off the item. Then he finds eighty sick notes in the mailbox of the personnel department, another twelve in the memory of the scanner and the entry "rehab" in the shared calendar. He had thought only of the storage, not of the way there.

Method helps against this. The seven protection goals from section @two-views-of-the-same-data are only the vocabulary of the Standard Data Protection Model. The larger part of the document describes how to work with it: from the rule to the goal and on to a measure that can be tested. In doing so, the SDM does not invent any new duties. It sorts those of the GDPR [14].

![Working with the SDM: prepare, break down, determine the protection requirement, set target values, choose measures, implement and measure. Deviations lead back to planning](../images/sdm-steps.svg)

*Figure: On the right is what each step contributes to the shared table from section @one-risk-analysis-two-questions. The six steps are our division. The SDM arranges the same work in the cycle of plan, do, check and act.*

### Step 1: Prepare

Before the SDM begins, three things must be clear: what actually happens, whether it is allowed, and which further legal conditions apply [14]. That is the legal question from step 2 of the shared analysis, and the SDM does *not* answer it. So risks of type A, where the project itself goes too far, belong before the SDM and not inside it.

A small addition is useful for the technical side. Next to the purpose, also write down what is *not* a purpose. The SDM calls this delimiting the purpose:

- **Purpose:** managing the employment, that is, contracts, salary, vacation and absences
- **Not a purpose:** staffing projects, comparing performance, preparing dismissals

The second line will later turn into blocked interfaces.

### Step 2: Break down

"The personnel file" cannot be secured, as little as "the network" can. Break it down into subprocesses. The SDM follows the data from its creation to its deletion and distinguishes four phases with nine groups of operations: collecting, preparing, storing, editing, using, providing, combining, restricting and removing.

Every subprocess has three **components**: the *data*, the *systems and services*, and the *process* itself, that is, who does what in which order. With the systems, it pays to separate two levels: the program somebody works with, and the infrastructure below it.

| Phase | Process | Data | Program | Infrastructure |
|---|---|---|---|---|
| Collection | Receiving a sick note | Name, period | Email | Mail server |
| Keeping ready | Scanning paper and filing it | Contracts, certificates | Storage | *Memory of the scanner*, cloud, backup |
| Use | Doing the payroll, planning who fills in | Salary, days absent | Payroll program, *calendar* | Laptop, network |
| Removal | Deleting after the deadline | everything without a current duty to keep it | Storage, *mailbox* | Cloud, backup |

The entries in italics were missing in section @one-risk-analysis-two-questions. Nobody found them by thinking about attackers. They turned up by following the data.

Also watch out for systems that create data *of their own*. The storage logs who opened which file and when. That is new personal data, this time about the personnel department.

### Step 3: Determine the protection requirement of the people

The SDM rates the risk as it would be *without* measures. The protection requirement follows from that:

| Risk for the people | Protection requirement | In our table |
|---|---|---|
| none or low | normal | low |
| normal | normal | medium |
| high | high | high |

Two rules apply here. First, the level that was set applies to *all* data, systems and processes of the processing. In section @one-risk-analysis-two-questions, several risks for people are rated "high", so the scanner has a high protection requirement too. Second, measures lower the risk and not the protection requirement. If you encrypt, you may not relabel the file "normal" afterwards and save yourself the encryption again.

The threshold analysis from section @the-data-protection-impact-assessment belongs here as well. In the example, health data and dependent employees already meet two of the nine criteria. An impact assessment is then usually necessary, and the following steps supply its content.

If IT security and data protection arrive at different levels, either the higher one applies, or you look into the reason more closely. The requirements of data protection remain decisive, and the decision is written down [14].

### Step 4: Turn goals into target values

Nobody can test "ensure confidentiality". So the SDM demands a **target value** (Sollwert) for every goal: a statement about the processing that is either true or not. Later you measure the **actual value** (Istwert) and compare.

| Goal | Target value for the personnel file | How you measure the actual value |
|---|---|---|
| Availability | Salary data is back two working days after an outage | Practice a restore, time it |
| Integrity | Every change of a salary carries person and time | Change a test file, look for the entry |
| Confidentiality | Only the personnel department opens sick notes | Try it with an account from project management, *counter-check* with the personnel department |
| Unlinkability | The calendar knows only "absent until", project planning has no access to the storage | Look through the calendar, list the interfaces |
| Transparency | All employees know what is in the file and who reads it | Ask a colleague about the information sheet |
| Intervenability | A request for access is answered completely within two weeks | Play through a request for a test file |
| Data minimization | No document lies around for more than 30 days beyond its deadline | Look for the oldest entry, in the mailbox too |

The office chose the numbers. The law sets only the limits, one month for a request for access, for example.

Some goals pull in different directions. The change log serves integrity and contradicts data minimization. Side by side in one table, this is noticed before it is built in and not after.

### Step 5: Choose measures, with modules

For every target value, you now look for measures, separately for data, systems and processes. Chapter D1 of the SDM lists typical ones for every goal. The **modules** (Bausteine) go into more detail. Together they are the *catalog of reference measures* (Referenzmaßnahmen-Katalog). In December 2026 there are nine [21]:

| No. | Module | Helps with |
|---|---|---|
| 11 | Retention | Keeping data readable and unchanged for years |
| 41, 42 | Planning and specifying, Documenting | Setting target values and proving them |
| 43 | Logging (new version of June 2026) | Getting actual values without watching the employees |
| 50 | Separating | Keeping purposes, departments and customers apart |
| 51 | Controlling access | Mapping roles in the business to rights in the system |
| 60 | Deleting and destroying | Deletion concept, backups, storage media |
| 61, 62 | Correcting, Restricting the processing | Putting the rights of the people concerned into practice |

With module 60, "M6 deletion concept" becomes six jobs that somebody can do and tick off:

| Component | Measure | In the office |
|---|---|---|
| Data | M60.D01 | File sick notes, contracts and payroll documents separately, so that each kind can be deleted on its own |
| Systems | M60.S09 | The storage deletes on a schedule, and so does the mailbox |
| Systems | M60.S10 | After a restore, what had already been deleted is deleted again |
| Systems | M60.S06 | The deletion log names identifier and date, not the content |
| Processes | M60.P05 | The contract with the cloud provider covers deletion |
| Processes | M60.P14 | A list keeps all places with copies: mailbox, scanner, cloud, backup |

The modules are not a law. You may leave out a measure or replace it with an equivalent one. But whoever uses the SDM must write down where and why [14].

With a *high* protection requirement, the basic equipment is not enough. The SDM recommends five things:

1. implement everything that would be due with a normal protection requirement
2. take additional measures from the catalog
3. add measures of your own for the individual case, such as an approval by two people
4. increase the effect, for example by writing the log to a separate server that the administrators of the storage cannot access
5. protect the measures themselves: the log needs access rights, a deadline and a test too

The fifth item is risk type D from section @one-risk-analysis-two-questions, turned into a job.

### Step 6: Implement, measure, decide

After the implementation, you compare target and actual value. Suppose the attempt with the account from project management shows: the storage is tight, but the calendar still gives away "rehab". Then the SDM separates two questions:

- **What deviates?** The calendar shows more than "absent until". You establish this technically and without judging.
- **What does it mean?** Whether it is a breach, and how serious it is, is a legal question. The data protection officer advises on it, and management decides.

The decision leads to a changed measure, and the circle starts again. If no adequate level of protection can be reached, the processing may not start.

### Back to the shared table

The SDM is not a third list next to risk analysis and impact assessment. It fills the columns that are already there in section @one-risk-analysis-two-questions:

| Result from the SDM | In section @one-risk-analysis-two-questions it belongs to |
|---|---|
| Subprocesses and components | "What can happen?", one question for each row of the breakdown |
| Protection requirement | Column "People" |
| Modules | Column "Measure" |
| Target and actual value | Proof |

In the office, this adds two rows, and M5 and M6 become more precise:

| No. | What can happen? | Organization | People | Measure | Proof |
|---|---|---|---|---|---|
| 7 | Sick notes stay in the mailbox and in the memory of the scanner | low | high | M6, extended to both places | Oldest entry in the mailbox, empty memory at the scanner |
| 8 | The calendar gives away the reason for the absence to everybody | low | high | M5, extended to the calendar | Spot check: only "absent until" |

The SDM does *not* fill the column "Organization". It looks only at the people concerned. What an outage costs the office you still learn from the risk analysis in chapter @risks.

### How much of this do you need?

The document calls phases or operations, levels and goals together the **SDM cube** (SDM-Würfel). With nine operations, three levels and seven goals, it has 189 cells. No office with twelve people fills them all in, and nobody demands it. With a low or normal risk, the four phases can be enough, and not every cell needs a measure of its own [14].

Use the cube as an aid for searching: four phases times seven goals give 28 questions, such as "How do we ensure *confidentiality* while *collecting*?". With a high risk, as here, you go deeper at the critical places.

> **Remember:** A protection goal becomes useful only when you can miss it. Write a target value that a test could refute.

## Exercise: Four requirements, one table

Take a project from your network that touches the data of people: a new cloud service, the web proxy, the VPN, a camera system. If you have none, take the guest Wi-Fi of the planning office from the exercise in chapter @data-protection. For each device, it stores the hardware address, the access point and the time for seven days.

**Part A: What applies to you? (15 minutes).** Check with Section 28 BSIG whether your organization is covered, or with the NIS-2 law of your country. Write down the result, the reason and the date. Also note who has to confirm the result.

**Part B: One topic from the catalog (20 minutes).** Get the group NOT.4 from the catalog of Grundschutz++. Choose five requirements and enter for your network: fulfilled, partly or open, and the proof. A "fulfilled" without proof counts as "open".

**Part C: Threshold analysis (15 minutes).** Go through the three stages for your project and write down the result with the reasons.

**Part D: Shared analysis (20 minutes).** Write three scenarios into a table like the one in section @one-risk-analysis-two-questions. At least one should do without an attacker. Enter both ratings, a measure and the proof, and decide what happens to the rest.

**Part E: A target value (15 minutes).** Take one of your measures and work it out as in section @from-duty-to-measure-with-the-sdm: one protection goal, one target value, one job each for data, systems and processes, and the test for the actual value.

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

**Part D:**

| What can happen? | Organization | People | Measure | Proof |
|---|---|---|---|---|
| A guest uses the connection for fraud, and nobody can trace it | medium | low | Store access point and time for 7 days | Test device found in the log |
| Somebody reads from the log who was in the building and when | low | medium | Access for only two people, deletion after 7 days | Oldest entry is at most 7 days old |
| Another guest attacks a device in the same network | low | medium | Separate the devices from each other (chapter @wifi) | Two test devices cannot reach each other |

The first two rows contradict each other: one wants to store, the other to delete. Seven days are the compromise. The office rates the residual risks for the guests as low and notes the reason.

**Part E:** The goal is data minimization, the target value "No entry is older than seven days".

| Component | Job |
|---|---|
| Data | Every entry carries a timestamp, otherwise its age cannot be determined |
| Systems | The Wi-Fi controller deletes daily, the backup does not contain the log |
| Processes | Jonas checks once a quarter. Whoever copies the log out to look into a fault deletes the copy afterwards |

Actual value: look for the oldest entry in the controller *and* in the folders for faults. Experience shows that this is where the surprises are.

</details>

### How to check your solution

- For every requirement there is a result with a reason and a date, even if it says "does not apply to us".
- No "fulfilled" without a proof that another person can follow.
- The column "People" holds the harm to people and not the damage to the image of the organization.
- No average: both ratings stand side by side, and the measure goes by the higher one.
- Your target value can be refuted: there is a test that would show it was missed.

## Summary

- NIS-2 and the impact assessment are duties if their conditions are met. Grundschutz++ and the Standard Data Protection Model are methods with which you fulfill them.
- If your organization is covered by NIS-2, ten areas of measures come with it, and management answers for them. Even those who are not covered get the questions from their customers.
- Grundschutz++ consists of a method and a catalog. As a checklist for a single topic, it is useful in a small network too.
- A DPIA is a risk analysis from the point of view of the people concerned. The threshold analysis settles whether you need one, and a no needs reasons as well.
- In one project, one description, one list of scenarios and one list of measures are enough. The rating is done twice, and management cannot simply accept high risks for other people.
- The SDM leads from the rule to the measure: prepare, break down, determine the protection requirement, set target values, choose modules, compare target and actual value. The results are in the same table as those of IT security.

### Review questions

1. An office with twelve people is not covered by NIS-2. Why does it get questions about it all the same?
2. In the catalog, a requirement says SOLLTE. May you leave it out?
3. Why is it not enough in a DPIA to rate the risk "damage to our image"?
4. All disks in the office are encrypted. Which risks from the table in section @one-risk-analysis-two-questions are not affected by this?
5. A high risk remains for the employees. The boss says: "I will take the blame for that." Is that possible?
6. The personnel files are now encrypted. Does this lower their protection requirement under the SDM to "normal"?
7. Why is "The data is treated confidentially" not a target value?

<details>
<summary>Answers</summary>

1. Whoever is covered must also watch over the security of their supply chain, and so asks their service providers.
2. Only with reasons. Whoever deviates permanently rates the risk and writes down why it is bearable. The requirements with KANN are voluntary, those with MUSS apply without exception.
3. That is damage to the organization. The DPIA asks about the consequences for the people concerned, such as disadvantages at work, financial losses or being exposed.
4. All except the first. Rows 5 and 6 show it most clearly: project management is signed in and gets everything decrypted, and files stored for too long are still stored for too long when they are encrypted.
5. No. It is not her risk. She can change the project, give it up, or ask the supervisory authority before the start.
6. No. The encryption lowers the risk. The protection requirement follows from the risk *without* measures and stays high.
7. No test could refute it. This could be tested: "An account from project management cannot open any sick note."

</details>

### New terms

NIS-2, Grundschutz++, IT-Grundschutz, data protection impact assessment, threshold analysis, SDM cube, catalog of reference measures, target value. Short explanations are in the glossary (chapter @glossary).

### What comes next

On Friday the questionnaire goes back, with eleven times "no" and a proof behind every "yes". The city utility calls and wants to know who filled it in, because nobody else sends proofs. Jonas now has a list with eleven gaps. For most of them he has to rebuild something, and for that he needs a place where nothing can break. Chapter @lab builds it.

## Sources {-}

1. BSI Act (BSIG), Section 28 (which entities are covered, in German), <https://www.gesetze-im-internet.de/bsig_2025/__28.html>
2. BSI Act (BSIG), Section 30 (risk management measures, in German), <https://www.gesetze-im-internet.de/bsig_2025/__30.html>
3. BSI Act (BSIG), Section 38 (duties of management, in German), <https://www.gesetze-im-internet.de/bsig_2025/__38.html>
4. BSI Standard 300-1: Methodik Grundschutz++, version 1.0, October 20, 2026, published on October 26, 2026 (in German), especially section 4 and annex 3 (criteria 14, 15, 27 to 30), <https://www.bsi.bund.de/dok/grundschutz-plus-plus>
5. BSI: Anwenderkatalog Grundschutz++ (user catalog, in German), as of December 18, 2026, Stand-der-Technik-Bibliothek, <https://github.com/BSI-Bund/Stand-der-Technik-Bibliothek>, license CC BY-SA 4.0. All numbers were counted from this file. On data protection as an interface, see GC.9.1. The English versions of single requirements in this chapter are our own translation.
6. HiSolutions: Grundschutz++ kompakt, Der Anwenderkatalog nach BSI-Standard 300-1 (the catalog in brief, in German), fall 2026, <https://www.hisolutions.com/fileadmin/PDF/Knowhow-to-go/Know-how2go__Grundschutz___Anwenderkatalog_nach_BSI-Standard_300-1_Benjamin-Neweling.pdf>
7. NIST: Cybersecurity Framework 2.0, Resource & Overview Guide (SP 1299), February 2024, <https://nvlpubs.nist.gov/nistpubs/SpecialPublications/NIST.SP.1299.pdf>
8. Art. 35 GDPR, official text: <https://eur-lex.europa.eu/legal-content/EN/TXT/?uri=CELEX:32016R0679>
9. Datenschutzkonferenz: Liste von Verarbeitungsvorgängen nach Art. 35 Abs. 4 DS-GVO für den nichtöffentlichen Bereich (list of processing that needs an impact assessment, in German), version 1.1, October 17, 2018, <https://datenschutz-hamburg.de/fileadmin/user_upload/HmbBfDI/Datenschutz/Informationen/DSFA_Muss-Liste_fuer_den_nicht-oeffentlicher_Bereich_-_Stand_17.10.2018.pdf>. The nine criteria come from the working paper WP 248 rev. 01 that is named there.
10. European Commission: Proposal COM(2025) 837, November 19, 2025, <https://eur-lex.europa.eu/legal-content/EN/TXT/HTML/?uri=CELEX:52025PC0837>
11. Council of the EU: negotiating mandate, document 14756/26, October 22, 2026, <https://data.consilium.europa.eu/doc/document/ST-14756-2026-INIT/en/pdf>, and press release of October 21, 2026
12. European Parliament: procedure 2025/0360(COD), as of October 27, 2026, <https://oeil.europarl.europa.eu/oeil/en/procedure-file?reference=2025/0360(COD)>
13. BSI: IT-Grundschutz-Kompendium, edition 2023, module CON.2 Datenschutz (data protection, in German), <https://www.bsi.bund.de/SharedDocs/Downloads/DE/BSI/Grundschutz/IT-GS-Kompendium_Einzel_PDFs_2023/03_CON_Konzepte_und_Vorgehensweisen/CON_2_Datenschutz_Edition_2023.pdf?__blob=publicationFile&v=3>
14. Datenschutzkonferenz: Das Standard-Datenschutzmodell (in German), version 3.1a (version 3.1 adopted on May 14, 2024), sections A1, C1, D1 to D4, E1 and E6, <https://www.datenschutz-mv.de/static/DS/Dateien/Datenschutzmodell/SDM-Methode-V31a.pdf>. Credit: Konferenz der unabhängigen Datenschutzaufsichtsbehörden des Bundes und der Länder (Datenschutzkonferenz), Datenlizenz Deutschland – Namensnennung – Version 2.0 (<https://www.govdata.de/dl-de/by-2-0>). Content summarized, translated and applied to an example of our own.
15. Art. 36 GDPR, official text as in source 8
16. Bayerischer Landesbeauftragter für den Datenschutz: Risikoanalyse und Datenschutz-Folgenabschätzung (risk analysis and impact assessment, in German), version 1.0, May 1, 2022, chapter IV.5, <https://www.datenschutz-bayern.de/dsfa/OH_Risiko.pdf>. On harm and risk levels also: Datenschutzkonferenz, Kurzpapier Nr. 18, April 26, 2018, <https://lfd.niedersachsen.de/download/130405>
17. NIST: Privacy Framework 1.1 (CSWP 40), December 8, 2026, section 1.2, <https://nvlpubs.nist.gov/nistpubs/CSWP/NIST.CSWP.40.pdf>
18. ISO/IEC 27701:2025, <https://www.iso.org/standard/27701>; ISO/IEC 27557:2022, <https://www.iso.org/standard/71675.html>; ISO/IEC 29134:2023, <https://www.iso.org/standard/86012.html>. Only the descriptions by ISO were evaluated, not the texts of the standards.
19. MDN Web Docs: Threat modeling frameworks, <https://developer.mozilla.org/en-US/docs/Web/Security/Threat_modeling/Frameworks>
20. Martin Rost, Unabhängiges Landeszentrum für Datenschutz Schleswig-Holstein: Wie viel IT-Grundschutz steckt im SDM? (how much IT-Grundschutz is in the SDM, in German), talk of September 8, 2025, <https://www.datenschutzzentrum.de/uploads/sommerakademie/2025/SAK2025_IB09_SDMITGS.pdf>
21. Datenschutzkonferenz: Bausteine zum Standard-Datenschutzmodell (modules, in German), retrieved on December 23, 2026, <https://www.datenschutz-mv.de/datenschutz/datenschutzmodell/>. Used in the text: module 60 "Löschen und Vernichten", version 1.0a of September 2, 2020. License and note on changes as in source 14.
