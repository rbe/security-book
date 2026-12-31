# One Analysis for the Organization and for People

**Learning goal:** After this chapter you can treat the risks for the organization and for people in one shared analysis, and turn a goal into a measure that can be tested.

**Prerequisites:** Chapters @risks, @data-protection and @requirements. You need only something to write with.

> **Tested with:** The text follows the publications of the supervisory authorities and the BSI as of December 2026, compared with the originals. No lawyer has reviewed it, and it does not replace legal advice. The shared analysis is our own suggestion and not a certified method. There is no command in this chapter, so nothing ran on a computer.

> **Outside Germany:** The Standard Data Protection Model and Grundschutz++ are German methods. The way of working in this chapter does not depend on them: two ratings, one list of measures, and a target value that a test can refute. The duty to ask the supervisory authority comes from the GDPR and is the same in the whole EU.

## One risk analysis, two questions

The planning office wants to digitize the personnel files and store them with a cloud provider. There are two meetings. In one, Jonas fills in the risk list from chapter @risks. In the other, the external data protection officer works on the impact assessment. Both lists contain the item "encryption", both have a date and a person responsible, and they are not the same. The boss asks whether she is now paying for this twice.

A useful memory aid goes like this: data protection asks *what can happen to whom*, IT security asks *how to solve it*. The two meet at the measures. That explains why a shared analysis pays off. But it is too simple to work by:

- IT security also asks first what can happen. It just means somebody else: the organization.
- Data protection also brings solutions of its own. Leaving out, separating and deleting are not found in any firewall.
- Some risks are seen by only one side. The permitted use by your own organization is a risk for the employees and none for classic IT security.

This is why the BSI, in its earlier module `CON.2 Datenschutz`, distinguishes four kinds of risks [1]. The same four are in the Standard Data Protection Model [2]. In simple words:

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

1. **Describe once.** Network plan, kinds of data, people involved, service providers. The entry in the records and the assets from chapter @risks are the same world. BSI Standard 300-1 even names the records as a source for finding business processes [3].
2. [**The legal question first.**]{#the-legal-question-first} Is there a purpose, a legal basis and, with Art. 9 and 10 (health and other sensitive data, criminal offenses), an exception? A no is not a risk that you reduce with technology. It stops the project until it has been changed.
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

Asking about new risks brings three side effects to light. M4 creates copies that M6 wants to delete. So the backups expire after a year at the latest, and deleted files are deleted again after a restore. M5 needs an access log, and that is again a processing of personal data with a purpose and a deadline of its own. And M3 creates a risk for availability: if the key is gone, so are the files.

### Act or accept?

In section @four-ways-to-treat-a-risk, management was allowed to accept a residual risk. That still holds, but only for its *own* risks. Management does not carry the risks of the employees itself, so it cannot simply do without reducing them.

| What is left? | Who decides, and how? |
|---|---|
| Risk for the organization | Management may accept it: in writing, with a reason and a date for the next review |
| A MUSS in Grundschutz++ that is not fulfilled | Accepting is ruled out, says Standard 300-1 [3] |
| Low or medium risk for people | Management gives reasons in writing why the protection is adequate, and asks the data protection officer first |
| High risk for people | Change the project or give it up. If the organization wants to stick to it, it asks the supervisory authority before the start (Art. 36 GDPR) |
| Missing legal basis | Nothing to decide. This is a breach of the law and not a residual risk |

The supervisory authority has up to eight weeks for its answer and can extend this by six [4]. That belongs in the project plan.

Nor can the risk of the people be *transferred*. An insurance policy makes good the damage to the office. It does not help the colleague whose diagnosis is on the internet. This is why the Bavarian data protection commissioner accepts only two ways in data protection: reduce or avoid [5]. The Standard Data Protection Model rules out transferring as well. Management may accept only what is left after adequate protection [2].

> **Remember:** An organization can accept its own risks. Other people's risks it must avoid or reduce to an adequate level.

### Are there frameworks for this?

Yes, and they build a bridge between two procedures instead of melting them into one. This book uses two of them:

| Framework | What it connects | What it is good for |
|---|---|---|
| **Standard Data Protection Model** with IT-Grundschutz | The same three security objectives, four more, the same way of breaking things down and a section of its own on how they work together [2]. It means the previous IT-Grundschutz, Grundschutz++ is not in it yet. The earlier module `CON.2` builds the bridge from the other side [1] | The first choice in Germany, free of charge |
| **Grundschutz++** | Names data protection as an interface but has no part of its own for it. The risk register demands *at least* confidentiality, integrity and availability, so you may add goals [3, 6] | As a frame for the register, responsibilities and approvals |

Other bridges are listed as further reading at the end of the chapter.

The experts do not agree on how far to merge. In a talk in 2025, Martin Rost of the data protection authority in Schleswig-Holstein warns against treating data protection as a kind of IT-Grundschutz with extras. He recommends separate procedures with clear interfaces and names the places where things get stuck: backup, logging and encryption [7]. The path in this section follows that. What is merged is the description, the scenarios and the measures, not the judgment.

For a small project, one table with the columns from above is enough. Use the seven goals of the Standard Data Protection Model for asking and the risk register for following up. Section @from-duty-to-measure-with-the-sdm shows how the goals become measures. This is our suggestion and not a certified method. If an impact assessment is mandatory, the table must also cover all four parts from section @the-data-protection-impact-assessment.

## From duty to measure with the SDM

The list in section @one-risk-analysis-two-questions says "M5 authorization concept". Jonas sets up two groups in the storage and wants to tick off the item. Then he finds eighty sick notes in the mailbox of the personnel department, another twelve in the memory of the scanner and the entry "rehab" in the shared calendar. He had thought only of the storage, not of the way there.

Method helps against this. The seven protection goals from section @two-views-of-the-same-data are only the vocabulary of the Standard Data Protection Model. The larger part of the document describes how to work with it: from the rule to the goal and on to a measure that can be tested. In doing so, the SDM does not invent any new duties. It sorts those of the GDPR [2].

![Working with the SDM: prepare, break down, determine the protection requirement, set target values, choose measures, implement and measure. Deviations lead back to planning](../images/sdm-steps.svg)

*Figure: On the right is what each step contributes to the shared table from section @one-risk-analysis-two-questions. The six steps are our division. The SDM arranges the same work in the cycle of plan, do, check and act.*

### Step 1: Prepare

Before the SDM begins, three things must be clear: what actually happens, whether it is allowed, and which further legal conditions apply [2]. That is the legal question from [step 2 of the shared analysis](#the-legal-question-first), and the SDM does *not* answer it. So risks of type A, where the project itself goes too far, belong before the SDM and not inside it.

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

If IT security and data protection arrive at different levels, either the higher one applies, or you look into the reason more closely. The requirements of data protection remain decisive, and the decision is written down [2].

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

For every target value, you now look for measures, separately for data, systems and processes. Chapter D1 of the SDM lists typical ones for every goal. The **modules** (Bausteine) go into more detail. Together they are the *catalog of reference measures* (Referenzmaßnahmen-Katalog). In December 2026 there are nine [8]:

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

The modules are not a law. You may leave out a measure or replace it with an equivalent one. But whoever uses the SDM must write down where and why [2].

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

The document calls phases or operations, levels and goals together the **SDM cube** (SDM-Würfel). With nine operations, three levels and seven goals, it has 189 cells. No office with twelve people fills them all in, and nobody demands it. With a low or normal risk, the four phases can be enough, and not every cell needs a measure of its own [2].

Use the cube as an aid for searching: four phases times seven goals give 28 questions, such as "How do we ensure *confidentiality* while *collecting*?". With a high risk, as here, you go deeper at the critical places.

> **Remember:** A protection goal becomes useful only when you can miss it. Write a target value that a test could refute.

## Exercise: One table for your project

Take the project from the exercise in chapter @requirements, or the guest Wi-Fi of the planning office again. For each device, it stores the hardware address, the access point and the time for seven days.

**Part A: Shared analysis (20 minutes).** Write three scenarios into a table like the one in section @one-risk-analysis-two-questions. At least one should do without an attacker. Enter both ratings, a measure and the proof, and decide what happens to the rest.

**Part B: A target value (15 minutes).** Take one of your measures and work it out as in section @from-duty-to-measure-with-the-sdm: one protection goal, one target value, one job each for data, systems and processes, and the test for the actual value.

<details>
<summary>Sample solution for the planning office and its guest Wi-Fi</summary>

**Part A:**

| What can happen? | Organization | People | Measure | Proof |
|---|---|---|---|---|
| A guest uses the connection for fraud, and nobody can trace it | medium | low | Store access point and time for 7 days | Test device found in the log |
| Somebody reads from the log who was in the building and when | low | medium | Access for only two people, deletion after 7 days | Oldest entry is at most 7 days old |
| Another guest attacks a device in the same network | low | medium | Separate the devices from each other (chapter @wifi) | Two test devices cannot reach each other |

The first two rows contradict each other: one wants to store, the other to delete. Seven days are the compromise. The office rates the residual risks for the guests as low and notes the reason.

**Part B:** The goal is data minimization, the target value "No entry is older than seven days".

| Component | Job |
|---|---|
| Data | Every entry carries a timestamp, otherwise its age cannot be determined |
| Systems | The Wi-Fi controller deletes daily, the backup does not contain the log |
| Processes | Jonas checks once a quarter. Whoever copies the log out to look into a fault deletes the copy afterwards |

Actual value: look for the oldest entry in the controller *and* in the folders for faults. Experience shows that this is where the surprises are.

</details>

### How to check your solution

- The column "People" holds the harm to people and not the damage to the image of the organization.
- No average: both ratings stand side by side, and the measure goes by the higher one.
- Every measure is in the table once, with a proof.
- Your target value can be refuted: there is a test that would show it was missed.

## Summary

- In one project, one description, one list of scenarios and one list of measures are enough. The rating is done twice.
- Management can accept risks for the organization. High risks for other people it must reduce or avoid, or ask the supervisory authority before the start.
- A security measure can create a new risk, for the people or for the organization. Ask about it for every measure.
- The Standard Data Protection Model leads from the rule to the measure: prepare, break down, determine the protection requirement, set target values, choose modules, compare target and actual value.
- Its results are in the same table as those of IT security.

### Review questions

1. All disks in the office are encrypted. Which risks from the table in section @one-risk-analysis-two-questions are not affected by this?
2. A scenario is rated "low" for the organization and "high" for the employees. Why do you not write "medium"?
3. A high risk remains for the employees. The boss says: "I will take the blame for that." Is that possible?
4. The personnel files are now encrypted. Does this lower their protection requirement under the SDM to "normal"?
5. Why is "The data is treated confidentially" not a target value?

<details>
<summary>Answers</summary>

1. All except the first. Rows 5 and 6 show it most clearly: project management is signed in and gets everything decrypted, and files stored for too long are still stored for too long when they are encrypted.
2. The average hides that somebody is in serious danger. The two ratings are about different people, and the measure goes by the higher one.
3. No. It is not her risk. She can change the project, give it up, or ask the supervisory authority before the start.
4. No. The encryption lowers the risk. The protection requirement follows from the risk *without* measures and stays high.
5. No test could refute it. This could be tested: "An account from project management cannot open any sick note."

</details>

### New terms

SDM cube, catalog of reference measures, target value. Short explanations are in the glossary (chapter @glossary).

### What comes next

On Friday the questionnaire goes back, with eleven times "no" and a proof behind every "yes". The city utility calls and wants to know who filled it in, because nobody else sends proofs. Jonas now has a list with eleven gaps. For most of them he has to rebuild something, and for that he needs a place where nothing can break. Chapter @lab builds it.

## Sources {-}

1. BSI: IT-Grundschutz-Kompendium, edition 2023, module CON.2 Datenschutz (data protection, in German), <https://www.bsi.bund.de/SharedDocs/Downloads/DE/BSI/Grundschutz/IT-GS-Kompendium_Einzel_PDFs_2023/03_CON_Konzepte_und_Vorgehensweisen/CON_2_Datenschutz_Edition_2023.pdf?__blob=publicationFile&v=3>
2. Datenschutzkonferenz: Das Standard-Datenschutzmodell (in German), version 3.1a (version 3.1 adopted on May 14, 2024), sections A1, C1, D1 to D4, E1 and E6, <https://www.datenschutz-mv.de/static/DS/Dateien/Datenschutzmodell/SDM-Methode-V31a.pdf>. Credit: Konferenz der unabhängigen Datenschutzaufsichtsbehörden des Bundes und der Länder (Datenschutzkonferenz), Datenlizenz Deutschland – Namensnennung – Version 2.0 (<https://www.govdata.de/dl-de/by-2-0>). Content summarized, translated and applied to an example of our own.
3. BSI Standard 300-1: Methodik Grundschutz++, version 1.0, October 20, 2026, published on October 26, 2026 (in German), especially section 4 and annex 3 (criteria 14, 15, 27 to 30), <https://www.bsi.bund.de/dok/grundschutz-plus-plus>
4. Art. 36 GDPR, official text: <https://eur-lex.europa.eu/legal-content/EN/TXT/?uri=CELEX:32016R0679>
5. Bayerischer Landesbeauftragter für den Datenschutz: Risikoanalyse und Datenschutz-Folgenabschätzung (risk analysis and impact assessment, in German), version 1.0, May 1, 2022, chapter IV.5, <https://www.datenschutz-bayern.de/dsfa/OH_Risiko.pdf>. On harm and risk levels also: Datenschutzkonferenz, Kurzpapier Nr. 18, April 26, 2018, <https://lfd.niedersachsen.de/download/130405>
6. BSI: Anwenderkatalog Grundschutz++ (user catalog, in German), as of December 18, 2026, Stand-der-Technik-Bibliothek, <https://github.com/BSI-Bund/Stand-der-Technik-Bibliothek>, license CC BY-SA 4.0. On data protection as an interface, see GC.9.1.
7. Martin Rost, Unabhängiges Landeszentrum für Datenschutz Schleswig-Holstein: Wie viel IT-Grundschutz steckt im SDM? (how much IT-Grundschutz is in the SDM, in German), talk of September 8, 2025, <https://www.datenschutzzentrum.de/uploads/sommerakademie/2025/SAK2025_IB09_SDMITGS.pdf>
8. Datenschutzkonferenz: Bausteine zum Standard-Datenschutzmodell (modules, in German), retrieved on December 23, 2026, <https://www.datenschutz-mv.de/datenschutz/datenschutzmodell/>. Used in the text: module 60 "Löschen und Vernichten", version 1.0a of September 2, 2020. License and note on changes as in source 2.

Further reading: NIST: Privacy Framework 1.1, December 8, 2026, <https://nvlpubs.nist.gov/nistpubs/CSWP/NIST.CSWP.40.pdf>, which draws data protection and security as two circles that overlap. ISO/IEC 27701:2025, <https://www.iso.org/standard/27701>, a management system for data protection that fits ISO/IEC 27001 and must be paid for. LINDDUN next to STRIDE, two lists of questions for teams that develop software, described in MDN Web Docs: Threat modeling frameworks, <https://developer.mozilla.org/en-US/docs/Web/Security/Threat_modeling/Frameworks>.
