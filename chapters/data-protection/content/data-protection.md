# Data Protection in the Office

**Learning goal:** After this chapter you can say for a system in your network which personal data it processes, fill in the record for it, set a deletion deadline and prove that it is kept. You recognize when a project needs a more thorough check.

**Prerequisites:** Chapters @risks and @permission. For the exercise you need only something to write with.

> **Tested with:** This chapter describes the legal situation in Germany as of December 2026 from the point of view of technology. The statements were compared with the legal texts and the publications of the supervisory authorities, but no lawyer has reviewed them. The chapter does not replace legal advice. In your organization, the data protection officer is the right person to ask, if there is one.

> **Outside Germany:** The General Data Protection Regulation (GDPR) is law in the whole European Union, and also in Iceland, Liechtenstein and Norway. So most of this chapter holds there too. What the chapter calls the BDSG, state law, HGB or AO is German. For each of these, look up the national data protection act of your country and its retention periods for business records. If you work outside the EU but offer your services to people there, the GDPR applies to you as well (Art. 3).

## The log that knew too much

After the incident in chapter @risks, the planning office wants to do better. Jonas sets up a central collection point that records every web access: computer, time, address of the website. Everything is kept, because you never know. For security, that is a gain. With the next piece of malware, they could look up what it talked to.

Half a year later, the office manager is standing in the door. Two people have given notice, and he would like to know who else is looking at job sites. "It must be in your log."

It is there. Also in there is who read up on an illness, who is looking for debt counseling and who visited the site of the trade union. Jonas has built a tool against attackers and, without noticing, a surveillance system for twelve people.

Three things went wrong, and none of them is a technical mistake:

1. **The purpose was not written down anywhere.** So somebody could invent one afterwards.
2. **There was no deletion deadline.** Entries that are six months old are hardly of any use for defense, but they are for spying on people.
3. **Nobody knew about it.** No one had informed the employees.

This chapter shows how Jonas builds the same collection point in such a way that it finds attackers and protects people.

## Two views of the same data

IT security and data protection are often mentioned in the same breath. They also use many of the same measures: encryption, access rights, backups. But they ask different questions.

![On the left, IT security looks at the damage to the organization, on the right, data protection looks at the harm to people, and in the middle are the measures they share](../images/two-views.svg)

*Figure: Both protect the same data, but not the same interests.*

| | IT security | Data protection |
|---|---|---|
| Whom does it protect? | The organization and its assets | The people whose data is processed |
| Which data? | All of it, including building plans and recipes | Only personal data |
| Who counts as a danger? | Attackers, mistakes, acts of nature | The same, and also *the organization itself* |
| Guiding question | What happens to us if this goes wrong? | What happens to *them*, even if everything runs as planned? |

Jonas's case shows how far apart the two guiding questions are. From the point of view of IT security, his collection point was flawless: transmitted encrypted, protected against changes, backed up every day. The problem was not that strangers got at it. The problem was the use that was allowed.

> **Remember:** Data security asks whether only authorized people get at the data. Data protection asks whether the authorized people should have it at all.

### Seven goals instead of three

You know confidentiality, integrity and availability from chapter @risks. Data protection takes them over and adds four more. The **Standard Data Protection Model** (SDM, Standard-Datenschutzmodell) of the German supervisory authorities names all seven **protection goals** [1]. For everyday life in the office, they serve well as a list of questions. How to work with them in a larger project is shown in section @from-duty-to-measure-with-the-sdm:

| Protection goal | Question | For the collection point |
|---|---|---|
| **Confidentiality** | Who may see it? | Only two people have access |
| **Integrity** | Is it unchanged and correct? | Entries cannot be changed afterwards |
| **Availability** | Is it there when it is needed? | The logs survive the failure of a server |
| **Data minimization** | Do we need all of this? | Name of the website yes, complete address no |
| **Unlinkability** | Do purposes stay separate? | No matching with working hours or personnel files |
| **Transparency** | Can the people concerned and auditors understand what is going on? | The employees know what is recorded |
| **Intervenability** | Can the people concerned enforce their rights? | Access and erasure are technically possible |

### Where the two get in each other's way

Mostly they pull in the same direction. In some places you have to weigh them against each other:

| IT security would like to | Data protection would like to | A middle way that holds |
|---|---|---|
| keep logs for a long time | delete early | A fixed period. After an incident, save only the parts concerned separately |
| record everything | record only what is needed | First settle the question, then the fields |
| break open encrypted traffic and inspect it | not read any content | Rely on names and metadata, with exceptions for banks and health |
| make backups unchangeable | delete on request | Backups expire after a fixed period, and after a restore the deletion is repeated |

### The protection requirement from two directions

The **protection requirement** from section @what-to-protect-the-security-objectives can also turn out differently. The list of who eats vegetarian in the canteen does not matter to the office: normal. But if it also contains food intolerances or religious dietary rules, it is about health and religion. For the people concerned, publishing it can have serious consequences.

So rate twice, once for the organization and once for the people. In the end, the *higher* value holds for the technology.

## The rules: GDPR, BDSG and state law

Data protection is a fundamental right. Article 8 of the Charter of Fundamental Rights of the EU explicitly protects personal data. In Germany, the Federal Constitutional Court derived the right to **informational self-determination** from the constitution in 1983, in its ruling on the census: in principle, everybody decides for themselves who gets their data and what for [2]. From this follows the basic rule that explains everything else: processing personal data is forbidden as long as there is no permission for it.

Three levels fill this in:

| Set of rules | Applies to | What is in it? |
|---|---|---|
| **GDPR** (General Data Protection Regulation, in German DSGVO) | All organizations in the EU, directly | Principles, rights of the people concerned, duties, fines |
| **BDSG** (Bundesdatenschutzgesetz, the Federal Data Protection Act) | Federal authorities and private bodies in Germany | Additions where the GDPR leaves room: employees, data protection officers, supervision |
| **Data protection acts of the states** | Authorities and institutions of the German states, including state universities | The same for the public sector of the state |

The GDPR takes precedence. Where it applies directly, there is no room for the BDSG [3]. If you work at a state university, look in the data protection act *of your state* and not in the BDSG. For telecommunications, there is also the TDDDG, which you know from section @data-you-see-along-the-way.

### What is personal data?

**Personal data** is any information that relates to an identified or identifiable person (Art. 4 GDPR). *Identifiable* goes a long way. In your network, this mostly includes:

- User names, mail addresses, times of signing in
- IP and hardware addresses, as soon as a device can be linked to a person
- Locations from the Wi-Fi: which phone was at which access point, and when
- Logs of the web proxy, the VPN, DNS and the door locking system

### Pseudonymous or anonymous?

Replacing a name with a number, and keeping the link between them separately and protected, is called **pseudonymization**. That lowers the risk. But as long as you have the list that connects numbers and names, the data stays personal for you. If you pass it on *without* the list, it depends on whether the recipient can recognize the people with reasonable means. If they cannot, it is not personal data for them, but it still is for you. That is what the European Court of Justice decided in 2025 [4].

With **anonymization**, nobody can restore the link with reasonable effort. Then the GDPR no longer applies. This bar is higher than it looks:

| Method in the log | Result |
|---|---|
| User name replaced by a random number, the link kept in the safe | pseudonymous |
| IP address replaced by its hash | pseudonymous. There are only a good four billion IPv4 addresses, and a computer tries them all |
| Name removed, but department, age and working hours left in | often still identifiable. In an office with twelve people, that is enough |
| Only totals: "412 blocked requests on Tuesday" | anonymous, as long as the group is large enough |

### Specially protected: Art. 9 and Art. 10

Two kinds of data are so sensitive that the usual permission is not enough.

**Special categories of personal data** are listed in Art. 9 GDPR: racial and ethnic origin, political opinions, religion and philosophical beliefs, trade union membership, health, sex life and sexual orientation, genetic data, and biometric data that uniquely identifies somebody. Processing them is forbidden, unless one of the ten exceptions in paragraph 2 applies [5]. You are most likely to meet three of them:

- The person has given *explicit* consent.
- It is necessary to exercise rights or fulfill duties under employment or social law, and a law or a collective agreement allows it. Example: sick notes.
- It is about treatment or occupational medicine by people who are bound to secrecy.

An exception does not replace the legal basis under Art. 6. You need both [6]. And one is missing from the list: legitimate interest. So the usual reason for security logs does not hold here.

This also concerns systems that nobody built for the purpose. It is enough that the information can be worked out by thinking about it. In 2024, the European Court of Justice classified even the order of a medicine that needs no prescription but is sold only in pharmacies as health data [7]. Jonas's log with the addresses of hospital sites and counseling centers was dangerously close to that.

**Data about criminal offenses** is covered by Art. 10. Information about convictions and offenses may be processed only under the control of an official authority, or when a law allows it and protects the people concerned [5]. Here too, a legitimate interest alone is not enough. In IT you meet this in two places: with the criminal record certificate in an application, and with the file on an incident in which a colleague appears as a suspect. The wording does not say whether a mere suspicion already falls under Art. 10. Treat the file as if it did. Section 26(1) BDSG gives a good standard for investigations against employees, even though it is disputed whether it still applies (see below): documented indications and a weighing of interests [3].

For your work, this means:

| Question | For data under Art. 9 and 10 |
|---|---|
| Protection requirement | As a rule high for the people concerned |
| Record | Under current law always needed, regardless of size (Art. 30(5)) |
| Impact assessment | Mandatory for processing *on a large scale*, see section @the-data-protection-impact-assessment |
| Measures | For Art. 9, Section 22(2) BDSG names examples: restrict access, trace entries and changes, pseudonymize, encrypt, train those involved, check that it works [3] |
| Best measure | Do not collect it in the first place |

> **Tip:** Look for free text fields. Sooner or later, "Remarks" will say "comes in at ten because of chemo". A checkbox with "in later" would have been enough.

### Seven principles, translated into technology

Art. 5 GDPR names the principles. For each of them there is something that you can set or write down:

| Principle | What it means for your network |
|---|---|
| Lawfulness, fairness, transparency | Name the legal basis, inform the people concerned beforehand |
| Purpose limitation | Write down the purpose *before* you collect. Purposes that are not compatible with it are ruled out |
| Data minimization | Leave out fields that you do not need for the purpose |
| Accuracy | Synchronized clocks, clear assignment of devices |
| Storage limitation | A deletion deadline that is enforced by a program, not by memory |
| Integrity and confidentiality | Everything from chapters @cryptography to @office-cloud, and for servers also @planning-firewalls to @vulnerabilities |
| Accountability | You must be able to *show* that you keep to it |

The last principle makes the proof your job.

### Nothing works without a legal basis

Every processing needs one of the reasons in Art. 6 GDPR. For technology in a company, four matter:

- **Contract:** An employee's account is necessary so that they can work.
- **Legal obligation:** A law demands that something is kept, for example invoices.
- **Legitimate interest:** You weigh your interest against that of the people concerned and write down the result. In recital 49, the GDPR explicitly names network and information security as such an interest, as far as the processing is strictly necessary and proportionate for it. Public authorities cannot rely on it for their tasks. They need a task laid down in law.
- **Consent:** It must be given freely. Between employer and employees, that is rarely the case, so here it mostly does not work.

For employees, the BDSG has Section 26. Since a ruling of the European Court of Justice in 2023 on an almost identical provision from the state of Hesse (C-34/21), it is doubtful whether its first paragraph still applies. The supervisory authority of Hesse advises relying directly on the GDPR, and for measures of IT security on legitimate interest, for example [8]. Where there is a works council, it also has a say in technology that can monitor behavior.

### What are the penalties?

For violations of the principles, Art. 83 GDPR provides for fines of up to 20 million euros or 4 percent of worldwide annual turnover, and for violations of duties such as the record, security or the impact assessment, of up to 10 million or 2 percent. In each case the higher amount applies. Small offices are not hit by sums like these. But damages paid to the people concerned, and the loss of trust, happen there too.

## Who is responsible for what?

| Role | Who is it? | Task |
|---|---|---|
| **Controller** | The organization, represented by its management | Decides on purpose and means, is liable |
| **Processor** | A service provider that works on instructions: hosting company, remote maintenance, cloud provider | Needs a contract under Art. 28 GDPR |
| **Data protection officer** | An internal or external person with expert knowledge | Advises and monitors, does not decide |
| **Supervisory authority** | In Germany mostly the data protection commissioner of the state | Audits, advises, imposes fines |

As an administrator, you are none of these four. But often you are the only person who knows what a system *actually* stores. Without your information, nobody in this table can do their work.

### When is a data protection officer mandatory?

Under Section 38 BDSG, private bodies in Germany have to appoint one if, as a rule, at least 20 people are constantly occupied with the automated processing of personal data [9]. Regardless of this number, one is mandatory as soon as any processing needs a data protection impact assessment, the thorough check beforehand that is described in section @the-data-protection-impact-assessment. Public authorities and state universities always need one (Art. 37 GDPR).

> **Tested with:** The German government wants to delete Section 38 BDSG. The cabinet approved the bill on December 9, 2026, and the earlier draft of the Ministry of the Interior named January 1, 2028 as the date [10]. Parliament has not decided yet, so the duty remains. The duties of the GDPR would still hold afterwards, only in many small companies nobody would be appointed to look after them.

### The Data Protection Conference (DSK)

Germany has one supervisory authority at the federal level and several in the states. So that they do not interpret the same rule differently, they coordinate in the **DSK** (Datenschutzkonferenz, the German Data Protection Conference). Its members are the data protection commissioners of the federation and the states, and the Bavarian State Office for Data Protection Supervision [11].

The DSK is not an authority and does not make laws. Its resolutions bind only its members. In practice they carry a lot of weight all the same: whoever follows them knows how their own supervisory authority is likely to see the case. These publications, all in German, help you with your work:

| Publication | What it is good for |
|---|---|
| **Short papers** (Kurzpapiere) | One topic on a few pages, no. 5 on the impact assessment |
| **Guidance** (Orientierungshilfen) | Detailed advice on one field of use |
| **Resolutions** (Beschlüsse, Entschließungen) | Interpretation of rules, statements on politics |
| **List of mandatory cases** (Muss-Liste) | Processing that always needs an impact assessment |
| **Standard Data Protection Model** | A method for deriving technical measures from legal rules, see section @from-duty-to-measure-with-the-sdm |

You find everything at <https://www.datenschutzkonferenz-online.de>.

> **Easy to mix up:** In German, some organizations also use "DSK" as an abbreviation of their *data protection concept* (Datenschutzkonzept). That is an internal document that collects purposes, responsibilities, deletion deadlines and measures. In this book, DSK always means the conference.

## What you have to deliver

### The record of processing activities

Art. 30 GDPR demands a list of all processing, the **records of processing activities**. There is an exception for organizations with fewer than 250 employees. But it does not apply if the processing is more than occasional [12]. Logs, accounts and salaries run constantly, so almost everybody needs a record. That will change soon: on December 11, 2026, the Council adopted a regulation under which organizations with fewer than 1,000 employees mostly no longer need the record [13]. There, it stays mandatory only for processing that is likely to carry a high risk, and for processing that already requires a data protection officer under the GDPR. The regulation applies from the twentieth day after its publication in the Official Journal of the EU. In mid-December 2026, that was still to come. Check before you rely on the old rule or the new one. The list stays useful even without a duty: without it, you do not know what you have to protect, delete or give information about.

This is what Jonas's entry could look like after he has planned the collection point again:

| Item | Entry |
|---|---|
| Name | Central security logs |
| Controller | Planning office, represented by the management |
| Purpose | Detecting and investigating attacks and faults. No monitoring of performance or behavior |
| People concerned | Employees, guests on the Wi-Fi |
| Data | Time, IP address, device name, name of the other side, allowed or blocked. *Not:* complete web addresses, content |
| Legal basis | Art. 6(1)(f) GDPR, interests weighed on January 12 |
| Recipients | None. After an incident, experts who have been hired and authorities |
| Transfer to third countries | None |
| Deletion deadline | 90 days, automatic. After an incident, the excerpts concerned are kept separately until it is closed |
| Measures | Access for two people only, queries are logged, transmission is encrypted |

Compare this with section @the-log-that-knew-too-much. The office manager's question now has a short answer: the data is not there for that, and it says so in the record that he has signed himself.

### Technical and organizational measures

Art. 32 GDPR demands security that is appropriate to the risk *for the people concerned*. As examples it names pseudonymization, encryption, resilient systems, quick recovery and regular checks that the measures work [12]. In German offices they are called **TOM**, short for **technical and organizational measures**. The rest of this book gives them to you. The rule matrix, the proof of the restore and the quarterly scan belong to the documents about them.

Here you find the most important ones:

| Measure | In the book |
|---|---|
| Roles and permissions | below, @protecting-applications-and-data, @attack-surface-and-least-privilege and @shared-drives-one-project-not-all |
| Encrypted transmission | @tls-how-does-the-browser-know-who-it-is-talking-to, @ssh-remote-access-with-a-key and chapter @vpn |
| Encrypted storage | @gpg-protecting-files-and-email, @the-seven-steps and @setting-up-the-backup |
| Pseudonymize, anonymize | @the-rules-gdpr-bdsg-and-state-law |
| Delete | below and @what-to-protect-the-security-objectives |
| Limit logs | @two-views-of-the-same-data and @what-is-worth-recording |

### Who may do what? The authorization concept

An **authorization concept** answers two questions for every set of data: which role needs it, and is reading enough? Rights are given to the role, never to the individual person. For the personnel data of the office, it fits on half a page:

| Role | Master data | Salary | Sick notes |
|---|---|---|---|
| Human resources | change | change | change |
| Accounting | read | read | only the number of days absent |
| Project management | name, extension | no | only "absent until" |
| Everybody else | name, extension | no | no |
| Administration | only in case of a fault, logged | likewise | likewise |

The column on sick notes shows the difference from pure IT security. The project managers are trustworthy and signed in. All the same, it concerns them only *that* somebody is away, and not why.

Three dates keep the concept alive: give a role to somebody who joins, *take away* the old one from somebody who moves, and once a year compare the list with the actual rights. If the middle one is left out, the trainee who has passed through all departments may do more than the boss in the end.

### Encryption: on the road and on the shelf

"The data is encrypted" does not say much as long as nobody asks *where* and *against whom*:

| Kind | Protects against | Does not protect against |
|---|---|---|
| **Encryption in transit**, such as TLS | Reading and changing on the way | everything that happens at the beginning and at the end |
| **Encryption at rest** on the whole disk | Theft and loss of a device that is turned off, remains on old disks | Access to the running system |
| Encryption of single files or fields, key kept separately | also administrators and providers who do not have the key | people who are allowed to have the key |

A server runs all year round. So encrypted disks help it against a break-in to the server room, but not against a break-in over the network. With cloud services, it matters who holds the key. If the provider has it, the provider can read. What an office sets there itself is in chapter @office-cloud.

None of the three lines helps against your own organization using its data for a new purpose. Even the best method would have dutifully decrypted the answer to the office manager's question in section @the-log-that-knew-too-much.

Good encryption pays off for another reason too. If a notebook is lost and the data is unreadable for whoever finds it, as a rule the people concerned do not have to be notified (Art. 34(3) GDPR) [5].

### From the start and out of the box

Art. 25 contains two related duties. **Data protection by design** (also called **privacy by design**) means building in the principles while you are still designing. *Data protection by default* means: whoever clicks nothing gives away only the data that the purpose requires. That goes for the amount of data, the extent of the processing, the storage period and the circle of those who can see it [5].

| Instead of | Better |
|---|---|
| Date of birth as a required field | leave it out, or only "over 18: yes" |
| New share visible to everybody | visible only to the project group |
| Log level "everything", period "unlimited" | the fields you need, 90 days |
| Usage statistics to the maker turned on | turned off until somebody gives a reason for them |
| Customer data as test data | invented data |

So when you introduce new software, ask *beforehand* what it records out of the box and what it sends out.

### Contracts with service providers

If somebody processes data for you, you need a contract between you for this **processing on behalf of a controller**, a *data processing agreement*. In Germany it is called an AV contract (Auftragsverarbeitung). Remote maintenance is covered too if the service provider can see personal data in the process. Among other things, the contract deals with instructions, confidentiality, subcontractors, audit rights and deletion at the end [12]. What else to ask a service provider, and how to say goodbye to one, is in chapter @visitors-and-providers. With cloud services, the audit report under C5, the BSI's catalog for cloud services, supplements the contract. It does not replace it. How to read it, and what else to ask before you buy, also about transfers to the United States, is in section @buying-in-and-moving-out-again.

### AI services in the office

A colleague has a chat service reword a letter to a client who is building a house. To do that, she copies the whole correspondence into it, with the name, address and the payment difficulties in May. She uses her private account, because there is none for work. In terms of data protection, the office has just transferred customer data to a provider with whom it has no contract.

A ban does not help much as long as the service is useful and runs on every phone. The DSK describes exactly this situation: without clear rules, people use AI on their own initiative and without control [14]. Four decisions follow from its recommendations:

| Question | Recommendation |
|---|---|
| Which service? | A *closed* system: a limited circle of users, and the provider does not use what is entered for training. And a data processing agreement, as with any other service provider |
| With which account? | With one for work. Private accounts stay out |
| With which settings? | Training with what is entered off, stored history off as far as nobody needs it |
| Who checks the result? | A human being, before it is used. Such systems put false things convincingly too |

Why that is so is explained in the chapter ["How a language model works"](https://github.com/rbe/software-development-book/blob/main/chapters/understanding-ai/content/understanding-ai.md) of *Art of Coding*, our book on software development.

The popular trick of simply deleting the names is mostly not enough. "The dentist who is building next to the church in Musterdorf" can be recognized without a name (section @the-rules-gdpr-bdsg-and-state-law). And not everything worth protecting is personal data: an offer, a draft contract or a password in a configuration file belong just as little in somebody else's input field.

For the office, the rule fits on half a page:

```text
AI rule of the planning office

Allowed:   Service X with the office account. General questions, our own
           texts without people, published documents.
Only after Customer data and project data, once the management has entered
approval:  the purpose (record, section @what-you-have-to-deliver).
Forbidden: Private accounts for office work. Personnel files,
           health data, passwords, keys.
Agents:    Only after approval, with an account of their own.
Always:    Check the result yourself. Whoever sends it answers for it.
Mistakes:  Entered something wrong? Report it at once, no trouble.
```

If an assistant reads your mailboxes or folders, there is one more technical question: it sees what the account it runs under sees. Until now, a generous right to read hardly mattered, because nobody searches through all the folders. The assistant does it in seconds. So clean up the rights first (section @shared-drives-one-project-not-all). If it can also act, for example send mails, it is an agent, and chapter @ai-agents is about that.

If an AI ranks people, such as job applicants, this half page is not enough. Then you check the impact assessment in section @the-data-protection-impact-assessment, and Art. 22 GDPR, which limits automated decisions about individuals.

The AI Act of the EU also concerns small companies. Whoever uses AI systems professionally has to take measures that support building up AI literacy among the staff. Since the amendment of July 2026, they no longer have to guarantee a certain level for anybody [15]. An hour with real examples from the office and a list of participants are a good start.

### The deletion concept

"We delete what we no longer need" is a good intention. A **deletion concept** names a period for every kind of data, an event with which it begins, and a way in which the data is deleted. The standard DIN EN ISO/IEC 27555 gives guidance on this. In 2025 it replaced DIN 66398, which was well known in Germany [16].

Two forces pull at the period. Data protection says: delete as soon as the purpose is gone. German commercial and tax law say: keep it, for at least this long [17]:

| Documents | Period | Basis |
|---|---|---|
| Books, inventories, annual accounts | 10 years | Section 257 of the Commercial Code (Handelsgesetzbuch, HGB), Section 147 of the Fiscal Code (Abgabenordnung, AO) |
| Accounting vouchers, for example invoices | 8 years | the same |
| Commercial and business letters, also as mail | 6 years | the same |

In each case, the clock starts at the end of the calendar year. So an invoice of March 3, 2026 may go only after December 31, 2034. In tax law it can take longer, as long as the documents matter for a tax assessment that is still open. Banks and insurance companies have periods of their own. Section 257 HGB applies only to merchants. For documents that matter for taxes, the same periods are in Section 147 AO.

The duty to keep something applies only to the document named, and not to everything that lies beside it. You do not have to keep the whole customer account for eight years along with the invoice. This is what the beginning looks like for the office:

| Kind of data | Beginning | Period | After that |
|---|---|---|---|
| Security logs | Entry | 90 days | delete, automatically |
| Documents of rejected applicants | Rejection received | 6 months | delete |
| Customer account | End of the last job | 3 years | delete, invoices stay |
| Invoices | End of the calendar year | 8 years | delete, after asking accounting |
| Backups | Creation | 90 days | overwrite |

Only the period for the invoices is in the law like this. The office has chosen the others itself and has to give reasons for them. With the applications, it goes like this: whoever feels discriminated against has two months from receiving the rejection to make the claim in writing, and three months after that to sue [18]. A collective agreement can change the first period. With a little air, that makes six.

What is no longer needed from day to day but still has to be kept is *locked*: it moves to an archive that only accounting can open. It disappears from the customer system.

Instead of deleting, you may also anonymize, if it really is anonymous. Three years of fault reports then become a set of statistics without names.

**A deadline in a document deletes nothing.** Set the deletion up as a program and check it like any other measure: once a quarter, look for the oldest entry. If it is older than allowed, you have a finding. Also think of the copies: backups, excerpts on your own computer, printouts. Keep a list of the identifiers that were deleted, so that a restore does not bring them back to life. For disks that are taken out of service, the protection classes from section @what-to-protect-the-security-objectives help.

### Rights of the people concerned

People can demand that you do something with their data. Whether that works is decided in the technology [5]:

| Right | What the person can demand | What your system must be able to do |
|---|---|---|
| **Access** (Art. 15) | A copy of their data, with the purpose, recipients, storage period and origin | Search all systems for one person and output the result without violating the rights of others |
| **Rectification** (Art. 16) | Correct what is wrong, complete what is incomplete | Change it in *one* place and let the change arrive everywhere |
| **Erasure** (Art. 17), "right to be forgotten" | Delete, for example when the purpose is gone, consent has been withdrawn or the processing is unlawful | Delete single people without damaging the database. Recognize duties to keep data, and then lock it |
| **Restriction** (Art. 18) | Keep the data but do not use it, for example as long as its accuracy is disputed | A flag that all evaluations respect |
| **Data portability** (Art. 20) | The data that they *provided themselves*, in a structured, common, machine-readable format | Output as JSON, XML or CSV. A PDF is hard to process further and is hardly suitable |
| **Objection** (Art. 21) | End processing that is based on legitimate interests or public tasks, with reasons from their own situation. For direct marketing, without reasons | Exclude one person from a process |

No right is without limits. An invoice is not deleted as long as tax law demands it (Art. 17(3)). Portability exists only if the data is processed automatically and on the basis of consent or a contract. Logs that rest on legitimate interest are not covered. The organization can answer an objection with compelling reasons, except for direct marketing. In Germany, access may leave out data that exists only in a backup, if the effort would be disproportionate and the backup technically serves no other purpose (Section 34 BDSG) [3]. Record such refusals with your reasons. Within a month, the person learns why you refuse and that they can complain to the supervisory authority or go to court (Art. 12(4)).

A fixed procedure saves you from rushing:

1. **Note when it came in.** The answer must go out without delay, at the latest after one month. In difficult cases, two more months are possible if you say so, with reasons, in the first month (Art. 12).
2. **Clear up the identity,** but only if there are reasonable doubts. Whoever sends information to anybody who asks for it has a data breach with a cover letter.
3. **Search.** The record supplies the list of systems.
4. **Check** whether duties or the rights of others stand in the way. That is not decided by the administrators.
5. **Carry it out and inform recipients.** Whoever has received the data from you must learn about a rectification, erasure or restriction, unless that is impossible or takes disproportionate effort (Art. 19).
6. **Prove it.** Record what happened and when, without repeating the deleted data.

Play this through once with your own name. On the day of the first real request it is too late for that.

### When something happens

A personal data breach has to be reported within 72 hours, unless it is unlikely to result in a risk for the people concerned. What to do then is in chapter @emergency.

> **Tested with:** Under the name *Digital Omnibus*, the EU is negotiating changes to the GDPR. The Commission wants breaches to be reported only if they are likely to carry a high risk, and within 96 instead of 72 hours [19]. The Council has supported this in principle since October 21, 2026 [20]. In Parliament, there was only a draft report of the committees in October 2026 [21]. So the present law applies.

### When that is not enough

The record, the rights and the deadlines are enough for everyday life in an office. Some projects reach deeper into the lives of others. For these, Art. 35 GDPR demands a data protection impact assessment *before* they start [12]. Stop if one of these is true:

- The technology observes people regularly, for example with cameras, by locating them or by recording what they do on the internet.
- Health data or other sensitive information under Art. 9 is processed to a larger extent.
- A program rates or sorts people.
- Data from different sources is brought together about the same people.

These four signs are our own short version and do not decide anything yet. They only tell you when you have to read on: the complete check is in section @the-data-protection-impact-assessment. If none of them is true, write that down too, with the reason and the date.

## Exercise: Your first record

Choose a system from your network that *could* observe people: the Wi-Fi router, the door locking system, a camera, the network storage or the customer software. If you have none, take the guest Wi-Fi of the planning office. For every device, it stores the hardware address, the access point and the time, so far without a deadline.

**Step 1: Look (15 minutes).** Find out what the system *really* stores. Do not rely on the manual, look at an entry. For systems that are not yours, you need the permission from chapter @permission for this.

**Step 2: The record (20 minutes).** Fill in the table from section @what-you-have-to-deliver. Then cross out every data field for which you cannot find a sentence in the purpose. Check whether something under Art. 9 can be read from the others.

**Step 3: Two ratings (10 minutes).** Rate the protection requirement of the data once for the organization and once for the people concerned.

**Step 4: Prove the deadline (15 minutes).** Set a deletion deadline and configure it. Write down how old the oldest entry may be after that. Then look for it. As a counter-check, look for an entry from today: if you do not find that one either, you have looked in the wrong place, and the first test proves nothing.

**Step 5: Is that enough? (10 minutes).** Go through the four signs at the end of section @what-you-have-to-deliver and write down the result with the reason and the date.

<details>
<summary>Sample solution for the guest Wi-Fi</summary>

**Record (excerpt):** The purpose is to fix faults and to investigate misuse. For this, the hardware address, the access point and the time are needed for a few days. Deletion deadline: 7 days, automatic. An evaluation of which guest was there how often and for how long is not part of the purpose.

**Protection requirement:** Normal for the office. Also normal for the guests, as long as only seven days are stored. With a year, one could read off who was in the building with whom and when. Then it would be high.

**Deadline:** The oldest entry may be no more than seven days old. In the device, this is right on the day after the change. But in a folder for faults, there is still a list from March that Jonas once copied out. It is deleted, and since then the record includes this folder too.

**Is that enough?** The network records which device was where and when. Jonas could use it to observe guests, but he does not: he only looks into it when there is a fault, and after seven days everything is gone. He looks in section @the-data-protection-impact-assessment all the same and records: no impact assessment, with the reason and the date. A shopping mall that uses the same data to analyze how people move around would come to the opposite conclusion. *Same technology, different purpose.*

</details>

### How to check your solution

- Another person understands the purpose without having to ask.
- There is a reason for every field that is stored.
- A program enforces the deletion deadline, and you have looked at the oldest entry. You have found the entry from today.
- You have also thought of copies: printouts, mail attachments, folders for faults.

## Summary

- IT security protects the organization, data protection protects the people behind the data. Both often use the same measures.
- Even a perfectly secured system can violate data protection if the purpose is missing or stretched.
- The GDPR applies directly. In Germany, the BDSG supplements it for private bodies and federal authorities, and state laws do so for universities and state authorities.
- For special categories (Art. 9) and criminal offenses (Art. 10), a legitimate interest is not enough. Data from which such things can only be inferred can be covered too.
- Purpose, extent and deletion deadline are settled before anything is collected. The deletion concept also respects the duties to keep documents.
- The rights of the people concerned can be fulfilled only if the systems can search for, change, delete and output data by person.
- The DSK is the association of the German supervisory authorities. Its papers are not laws, but they show how the authorities think.
- If a project observes, rates or links people, you check before it starts whether an impact assessment is needed.

### Review questions

1. A customer database is encrypted, has strict access controls and good backups. Can it still violate data protection?
2. In the log, you replace all user names with numbers and keep the link between them in the safe. Does the GDPR still apply?
3. An office with eight people says: "The record is mandatory only from 250 employees." Is that right?
4. Is a resolution of the DSK binding for your company?
5. A customer demands that you delete all her data, including the invoice of 2025. What do you do?
6. The deletion deadline of 90 days is in the record and configured in the device. What is still missing?

<details>
<summary>Answers</summary>

1. Yes. Perhaps there is no legal basis, too much data is stored, or nothing is ever deleted. Security is only one of the principles.
2. Yes. That is pseudonymization. With the list from the safe, the link can be restored.
3. Under the law of December 2026, no. The exception does not apply if data is processed more than occasionally. Payroll and logs alone run constantly. The relaxation that has already been adopted would largely free the office once it is in force.
4. No, it binds only the members of the DSK. But it shows how your supervisory authority is likely to judge the case.
5. Delete everything for which there is no longer a reason. The invoice stays locked in the archive until the end of 2033, because Section 147 AO demands eight years. Within a month, the customer gets an answer that explains this and points out her right to complain.
6. The proof. Look for the oldest entry, also in copies and backups, and as a counter-check for one from today.

</details>

### New terms

data protection, informational self-determination, personal data, special categories of personal data, pseudonymization, anonymization, GDPR, BDSG, purpose limitation, data minimization, protection goal, Standard Data Protection Model, records of processing activities, technical and organizational measures, authorization concept, encryption in transit, encryption at rest, data protection by design, deletion concept, processing on behalf of a controller, DSK. Short explanations are in the glossary (chapter @glossary).

### What comes next

The framework is in place: you know your risks, your permission and the rights of the people in your network. Now the technology begins. Chapter @network-and-command-line explains addresses, networks and ports. There you will also find out which services are listening on your computer.

## Sources {-}

1. DSK: Das Standard-Datenschutzmodell (the Standard Data Protection Model, in German), version 3.1a (version 3.1 adopted on May 14, 2024), section C1, <https://www.datenschutz-mv.de/static/DS/Dateien/Datenschutzmodell/SDM-Methode-V31a.pdf>. Attribution as the license requires: Konferenz der unabhängigen Datenschutzaufsichtsbehörden des Bundes und der Länder (Datenschutzkonferenz), Datenlizenz Deutschland – Namensnennung – Version 2.0 (<https://www.govdata.de/dl-de/by-2-0>). Content summarized, translated and applied to an example of our own.
2. Federal Commissioner for Data Protection and Freedom of Information (BfDI): Die Grundlagen des Datenschutzrechts (foundations of data protection law, in German), <https://www.bfdi.bund.de/DE/Buerger/Inhalte/Allgemein/Datenschutz/GrundlagenDatenschutzrecht.html>; Federal Constitutional Court, judgment of December 15, 1983, 1 BvR 209/83 and others, headnote 1 (in German), <https://www.bundesverfassungsgericht.de/SharedDocs/Entscheidungen/DE/1983/12/rs19831215_1bvr020983.html>
3. Bundesdatenschutzgesetz (BDSG), §§ 1, 22, 26 and 34 (in German), <https://www.gesetze-im-internet.de/bdsg_2018/>. English translation, as of June 2021: <https://www.gesetze-im-internet.de/englisch_bdsg/>
4. European Court of Justice, judgment of September 4, 2025, C-413/23 P, paras. 76 to 86, <https://eur-lex.europa.eu/legal-content/EN/TXT/?uri=CELEX:62023CJ0413>. It concerned the data protection regulation for the institutions of the EU (2018/1725), which uses the same term. On anonymous data: recital 26 GDPR
5. GDPR, Art. 9, 10, 12, 15 to 21, 25 and 34, official text as in source 12
6. DSK: Kurzpapier Nr. 17, Besondere Kategorien personenbezogener Daten (short paper on special categories, in German), as of March 27, 2018, <https://www.datenschutzkonferenz-online.de/media/kp/dsk_kpnr_17.pdf>
7. European Court of Justice, judgment of October 4, 2024, C-21/23 (Lindenapotheke), paras. 83 to 90, <https://eur-lex.europa.eu/legal-content/EN/TXT/?uri=CELEX:62023CJ0021>
8. Data Protection Commissioner of Hesse: Handreichung zum Beschäftigtendatenschutz nach dem Urteil C-34/21 (employee data after the ruling, in German), May 2023, <https://datenschutz.hessen.de/sites/datenschutz.hessen.de/files/2023-05/handreichung_beschaeftigtendatenschutz_eugh-urteil.pdf>
9. § 38 BDSG (in German), <https://www.gesetze-im-internet.de/bdsg_2018/__38.html>
10. Asshoff Legal: Datenschutzbeauftragter abgeschafft? § 38 BDSG (in German), as of December 8, 2026, <https://asshoff.legal/artikel/datenschutzbeauftragter-pflicht-abschaffung-38-bdsg-buerokratieabbau-2026.html>; Federal Government: Ergebnisse der Kabinettssitzung vom 9. Dezember 2026 (results of the cabinet meeting, in German), <https://www.bundesregierung.de/breg-de/aktuelles/bundeskabinett-ergebnisse-2464072>
11. DSK: Geschäftsordnung (rules of procedure, in German), as of February 2024, <https://www.datenschutzkonferenz-online.de/media/dsk/Geschaeftsordnung_DSK_Stand_Februar-2024.pdf>
12. GDPR, Chapter IV (Art. 25, 28, 30, 32, 33 and 35), official text: <https://eur-lex.europa.eu/legal-content/EN/TXT/?uri=CELEX:32016R0679>
13. Council of the EU: regulation "Omnibus IV", PE-CONS 49/26, procedure 2025/0130(COD), <https://data.consilium.europa.eu/doc/document/PE-49-2026-INIT/en/pdf>; list of "A" items of December 11, 2026, document 16927/26, <https://data.consilium.europa.eu/doc/document/ST-16927-2026-INIT/en/pdf>
14. DSK: Orientierungshilfe Künstliche Intelligenz und Datenschutz (guidance on AI and data protection, in German), version 1.0, May 6, 2024, sections 1.7, 1.9, 2.2, 2.4, 2.5, 3.1 and 3.3, <https://www.datenschutz-bayern.de/dsbk-ent/DSK_OH_KI_und_Datenschutz.pdf>
15. Regulation (EU) 2024/1689 (AI Act), Art. 4 as amended by Regulation (EU) 2026/1744 of July 8, 2026, Art. 1 point 5, <https://eur-lex.europa.eu/eli/reg/2026/1744/oj/eng>
16. DIN EN ISO/IEC 27555:2025-09, guidelines on personally identifiable information deletion, replaces DIN 66398:2016-05, <https://www.dinmedia.de/en/standard/din-en-iso-iec-27555/390032326>. The text of the standard was not available to us.
17. § 257 HGB (in German), <https://www.gesetze-im-internet.de/hgb/__257.html>; § 147 AO (in German), <https://www.gesetze-im-internet.de/ao_1977/__147.html>
18. § 15 Abs. 4 AGG (equal treatment act, in German), <https://www.gesetze-im-internet.de/agg/__15.html>; § 61b ArbGG (labor courts act, in German), <https://www.gesetze-im-internet.de/arbgg/__61b.html>
19. European Commission: proposal COM(2025) 837, November 19, 2025, <https://eur-lex.europa.eu/legal-content/EN/TXT/HTML/?uri=CELEX:52025PC0837>
20. Council of the EU: negotiating mandate, document 14756/26, October 22, 2026, <https://data.consilium.europa.eu/doc/document/ST-14756-2026-INIT/en/pdf>, and press release of October 21, 2026
21. European Parliament: procedure 2025/0360(COD), as of October 27, 2026, <https://oeil.europarl.europa.eu/oeil/en/procedure-file?reference=2025/0360(COD)>
