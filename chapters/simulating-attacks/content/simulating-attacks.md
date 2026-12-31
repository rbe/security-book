# Simulating Attacks in the Lab

**Learning goal:** After this chapter you can plan a test, set its limits and prove whether protection and detection work.

**Prerequisites:** Chapters @lab, @nmap, @running-pf, @hardening-servers, @monitoring and @vulnerabilities. All checks take place in the lab from chapter @lab. For every other network, you first need the written permission from section @the-written-permission.

> **Tested with:** This chapter shows planning, proof and report. It deliberately contains no step-by-step instructions for breaking in: neither for automated password guessing nor for exploiting vulnerabilities. The checks in the exercise come from earlier chapters and were not run again for this chapter. The test report in section @the-test-report is an invented example.

## "Have we ever tried that?"

The planning office has a good year behind it. The firewall is in place, the logs come together on `loghost`, the alarms from chapter @monitoring are set up. Jonas presents the state of things to the boss. She listens and asks: "And if somebody comes in through the web server tomorrow, what happens then?"

"The firewall blocks the way into the LAN, and I get an alarm."

"Have we ever tried that?"

Jonas checked every measure on its own when he set it up. He does not know whether they work *together*. Perhaps the firewall blocks, but the alarm does not arrive. Perhaps it arrives, but with a colleague who has not been there since March.

An attack simulation answers such questions. Its result is not "We got in", but a list of claims marked *proven* or *refuted*.

## Three ways to test

In everyday life, the terms get mixed up. Keep them apart, because they answer different questions:

| Method | Question | Chapter |
|---|---|---|
| Vulnerability scan | Which known holes are presumably there? | @vulnerabilities |
| **Penetration test** | How far does a human get who tries to use these holes? | @the-written-permission |
| **Attack simulation** | Do we notice and stop a particular behavior that was set beforehand? | this one |

A penetration test often uses an **exploit**, that is, a program or an input that actually takes advantage of a vulnerability. This demands experience, because services can crash and data can be damaged in the process. In a real network, it belongs in the hands of professionals with a contract.

For the boss's question, you need no exploit. You only have to assume that somebody is already on the web server, and check what is possible from there. This assumption is called *assumed breach*. It saves the most dangerous part of the test and still delivers the most important answer, because at some point there will be a hole that nobody knows yet.

## The plan fits on one page

### Begin with a claim

"Let's test the firewall" has no end and no result. Instead, write a sentence that can be wrong:

> If `web` tries to open a connection to `admin`, it is blocked, and within five minutes Jonas knows about it.

The sentence contains everything you need: starting point, behavior, expected protection, expected detection and a deadline. Take the claims from the risk list (chapter @risks) and begin with the largest risk.

Developers do the same with their programs. The chapter ["Testing: tests that prove something"](https://github.com/rbe/software-development-book/blob/main/chapters/first-tests/content/first-tests.md) of *Art of Coding*, our book on software development, is about that.

### Scope and stop criteria

The scope of the test names addresses, period and methods, and also what is *not* part of it. In addition there are **stop criteria**: events at which the test ends immediately, without discussion. Good criteria can be recognized even by somebody who does not know the test:

- A system outside the scope appears in a capture or a log.
- A service does not respond for more than a minute.
- Real data becomes visible.
- There are signs of a *real* attack. Then chapter @responding applies.
- The contact person can no longer be reached.

### The template

```text
Test plan no. ___                        Date: __________

Claim:           [one sentence that can be wrong]
Risk:            [number from the risk list]
Starting point:  [machine, account]
Behavior:        [what exactly happens, how often, how long]
Scope:           [addresses]     Not included: [addresses]

Expected protection:   [which rule takes effect?]
Expected detection:    [which alarm, on which system, by when?]
Counter-check:         [what must still work?]

Stop if:         [criteria]
Way back:        [snapshot, command]
Carried out by:  [name]         Contact: [name, phone]
```

Fill in the expected results *before* the test. Afterwards, every result seems obvious.

### Announce it or not?

If the team knows, you test the technology. If it does not, you test the people too. Always begin with an announced test. A surprise test makes sense only if the technology has been proven to work and management has agreed. At least one person must always be in the know, so that the exercise does not turn into an expensive emergency. And after the test, it is about the process, not about who is to blame.

## MITRE ATT&CK as a map

Attackers rarely reach their goal in one step. The sequence is called a **kill chain**. For the defense, this is good news: it is enough to break *one* link in time, and every link is an opportunity to notice something.

A common language for this is provided by **MITRE ATT&CK**, a freely accessible collection of observed attacker behavior [1]. It distinguishes:

- **Tactics:** *why* does somebody do something? For example, to spread in the network.
- **Techniques:** *how* do they do it? Each one has a number, such as T1021 for the use of remote services.

For the techniques, ATT&CK also names countermeasures and advice on detection. For you, this is the more valuable part. Version 20.1 has applied since October 2026 [2] and lists 15 tactics for enterprise networks. Older descriptions name 14, and some names have changed too. So note in the report which version you use.

### The attack from chapter @university-network on the map

| Observation in the case study | Tactic | Technique |
|---|---|---|
| Login to the VPN with a captured account | Initial Access | T1078 Valid Accounts |
| Search for shared folders in the network | Discovery | T1135 Network Share Discovery |
| Trying out default passwords | Credential Access | T1110 Brute Force |
| Remote control of further computers | Lateral Movement | T1021 Remote Services |
| Encryption of the servers | Impact | T1486 Data Encrypted for Impact |

The assignment is ours, not from the university's report [3].

Do not mistake the map for a list of tasks. Nobody covers all the techniques, and "80 percent of ATT&CK" says nothing about whether the ones important *for you* are among them. Choose five that match your largest risks.

## Four scenarios from the defender's view

![Four attack steps, each with detection and defense below it and a reference to the chapter](../images/attack-chain.svg)

*Figure: Every step has a detection and a defense. An empty box is a gap.*

### Scenario 1: Somebody guesses passwords

**What it is about:** In **password guessing** (T1110), a program tries many passwords for one account. A quieter form tries *one* common password on many accounts, so that none is locked. Figure @password-attacks shows the patterns.

**How you notice:** by a cluster of failed attempts from one address, with the quiet form by failed attempts across many accounts. The most important alarm is the fourth one from the table in section @false-alarms-and-the-normal-state: a *successful* login after many failed attempts.

**What protects:** It is best if there is nothing to guess. With `PasswordAuthentication no` (chapters @keys-and-certificates and @hardening-servers), SSH accepts no passwords. Where they are necessary, a second factor helps, and so does the connection limit with `overload` (section @acting-tables-and-limits).

**What you should prove:** The server offers no login with a password. A single failed attempt appears on `loghost`. Where you publish a service with a connection limit, the table `<guessers>` fills after too many connections, and entries expire again. The lab has no such service, so this proof waits for a real line.

### Scenario 2: A known vulnerability is exploited

**What it is about:** A service that can be reached from outside has a published hole for which ready-made exploits exist (T1190).

**How you notice:** rarely by the exploit itself, more often by the consequences. A web service suddenly starts a command line, writes files to unusual places or opens connections to the outside. Suricata recognizes some known patterns, but only few in encrypted traffic.

**What protects:** Updates according to plan (chapter @vulnerabilities), few services and minimal rights (chapter @hardening-servers). In addition the zone the service is in, because it limits the damage.

**What you should prove:** Much can be shown even without an exploit. Does your scan find the outdated version? Does the service run without administrator rights? How many days were there between the last serious advisory and the update?

### Scenario 3: Movement between the zones

**What it is about:** From the first computer, the attacker looks for the next one (T1046, T1021). Without this lateral movement from chapter @host-firewalls, a break-in stays a small incident.

**How you notice:** by connections that cannot occur according to the rule matrix. This is the most rewarding alarm of all, because it is almost never wrong.

**What protects:** Zones with default deny (chapters @planning-firewalls and @setting-up-pf), host firewalls against neighbors in the same network (chapter @host-firewalls), a separate password for each computer (section @laps-no-administrator-password-twice).

**What you should prove:** every cell of the matrix that says "blocked". In chapter @university-network, this is how the view of the stolen account shrank from six open zones to one port. But that the firewall blocks is only half of the claim. The other half is: somebody learned of it.

### Scenario 4: Data leaves the network

**What it is about:** In **exfiltration**, somebody moves data out, often by permitted ways such as HTTPS or DNS (T1048). Extortion groups often do this *before* they encrypt.

**How you notice:** by amount, destination and time of day. A web server that sends more in one night than usually in a week stands out. For this you have to know the normal state (section @false-alarms-and-the-normal-state). Zeek's connection logs contain the bytes transferred for each connection.

**What protects:** Outgoing traffic is blocked for servers just like incoming traffic. Most of them need only name resolution, time, updates and the collection point. What is not stored cannot leak, which is another reason for retention periods (chapter @data-protection).

**What you should prove:** On its own, `web` reaches no destination outside the permitted list, and the attempt is in the pflog. The lab has no way out anyway. So check the *rule* and the log on `fw`, not only the missing response.

## Carrying out and evaluating

Every check runs the same way:

1. Create a **snapshot** (section @building-the-lab).
2. **Compare the clocks.** If they differ, nothing fits together later.
3. **Counter-check before:** What is allowed works.
4. **Trigger the behavior,** once, with the time noted.
5. **Read off the protection:** What does the sender report, what does the firewall?
6. **Read off the detection:** Is it on `loghost`? Did the alarm arrive, when and with whom?
7. **Counter-check after:** What is allowed still works.
8. **Clean up:** Empty tables, remove test accounts, roll back to the snapshot. Copy the logs beforehand, otherwise they disappear along with everything else.

### Four possible results

| | Detected | Not detected |
|---|---|---|
| **Stopped** | Goal reached | Dangerously comfortable: you do not learn that somebody is trying |
| **Not stopped** | You have time to act if the alarm is fast | Most urgent gap |

The cell at the top right is often overlooked, because the test looks "passed". Whoever fails at the firewall today will try another way tomorrow.

### When the alarm does not come

Walk along the chain from figure @log-paths from the event to the human, and look for the *first* missing link:

| Question | Common cause |
|---|---|
| Was it recorded? | The rule lacks the word `log` |
| Did it arrive on `loghost`? | Forwarding blocked or not started |
| Did the rule trigger? | Threshold too high, sensor in the wrong place |
| Did a message go out? | The rule only writes to a file |
| Did somebody read it? | Shared mailbox, vacation without a deputy |

Repair this one link and repeat the test. Never change two things at the same time, otherwise you do not know which one helped.

## The test report

A test without a report did not take place. The report has two readers: management wants to know whether something has to be done and what. The technicians want to be able to reproduce it. So write half a page of summary without technical terms, and then one entry for each claim:

```text
Finding 2: blocking works, the alarm does not come

Claim:        Connections from web to admin are blocked,
              and Jonas learns of it within five minutes.
Technique:    T1021 Remote Services (ATT&CK v20.1)
Carried out:  2027-01-12, 14:05 UTC, from web (10.10.30.10)
Result:       Protection proven. Detection refuted.
Evidence:     pflog on fw shows the block at 14:05.
              On loghost no entry until 14:30.
Cause:        The forwarding of the pflog (section @from-the-alarm-to-the-human)
              has been missing since fw was reinstalled in December.
Meaning:      A hijacked web server would go unnoticed.
Measure:      Set up the forwarding. Jonas, by 2027-01-19
Re-check:     open
```

This is what makes the report useful:

- **Separate observation and interpretation.** "No entry until 14:30" is observed. "A break-in would go unnoticed" is concluded.
- **Also report what worked,** and what you did *not* test. Otherwise somebody will mistake the gap in the report for security.
- **Protect the report.** It is a set of directions to your weak points. Encrypt it and limit the circle of recipients.

The finding is dealt with only when the re-check has been passed. Passed checks belong in the yearly plan from chapter @responding. Rules change, and what was proven in January can be wrong in June.

## Exercise: The boss's question

You prove or refute the claim from section @the-plan-fits-on-one-page. Everything runs in the lab, and you already know all the commands.

**Part A: Planning (30 minutes).** Fill in the template from section @the-plan-fits-on-one-page, with at least three stop criteria and a counter-check.

**Part B: Testing (45 minutes).** Create snapshots. On `fw`, watch the log with `tcpdump -n -e -ttt -i pflog0`. Then trigger *one* connection attempt on `web`, as in the solution to exercise @exercise-an-alarm-that-hits:

```console {on="web, Debian 13"}
$ date -u; nc -z -w 1 10.10.10.10 22; echo "Result: $?"
```

Write down: What does `web` report? What is in the pflog? What arrives on `loghost`, and when does a human learn of it?

**Part C: Finding gaps (30 minutes).** Draw figure @attack-chain for your own network. In every box, enter what you have, and the date of the last proof. Mark empty boxes and those without a date.

**Part D: Reporting (30 minutes).** For Part B, write a finding according to the template and a summary in five sentences. Give it to somebody without technical knowledge. Can this person say what has to be done next?

**Part E: Checking again (30 minutes).** Repair the first missing link and repeat Part B unchanged. If none is missing, restart `fw` and check whether the alarm still comes after that.

<details>
<summary>Hints</summary>

**Part A:** A useful counter-check is that `admin` still reaches Juice Shop on `web`. A criterion that is often forgotten: "An alarm arrives that does not match the test."

**Part B:** The result of `nc` is not 0. That alone does not yet prove that the *firewall* blocked it, because a service that is switched off does not give you a connection either. Only the line with `block` in the pflog is the proof. If it does not appear, check whether the blocking rule contains `log`.

If you have set up the way from section @from-the-alarm-to-the-human, a message is in the mailbox after a few seconds. If it does not come, walk along the chain from section @carrying-out-and-evaluating. Most often the forwarding is missing: the pflog is a file of its own in the format of `tcpdump`, and `syslogd` does not send it along. If you have *only* the Suricata rule from exercise @exercise-an-alarm-that-hits, Part D, the message is on `web` in `fast.log`, that is, on the computer that belongs to the attacker in the scenario.

**Part E:** Change only this one link. If the next one turns out to be missing after that, this is progress and a new entry in the report.

</details>

### How to check your solution

- The expected results were fixed before the test.
- For every statement in the report, there is a proof with a time.
- Protection and detection are assessed separately.
- Every finding has a measure, a name and a date.
- The lab machines are back at the snapshot, and the logs were saved beforehand.

## Summary

- An attack simulation checks claims, it does not collect trophies.
- Assume that somebody is already inside. This is safer than an exploit and answers the most important question.
- Scope, stop criteria and expected result are fixed before the test.
- ATT&CK is a map and a common language, not a list of tasks.
- Stopped, but not noticed, is a gap too.
- A finding is dealt with only when the re-check has been passed.

### Review questions

1. Why is "We test the firewall" not a good assignment for a test?
2. A connection attempt fails. Why is that not enough as proof for the firewall?
3. During the test, an alarm comes from a network that is not in the scope. What do you do?
4. A service provider reports: "We did not get in, everything is secure." What do you ask?

<details>
<summary>Answers</summary>

1. It contains nothing that could be wrong. Without a claim, there is no result and no end.
2. A service that is switched off, a wrong address or a network that is down prevents the connection too. Only the entry in the pflog together with a successful counter-check shows that the rule took effect.
3. Stop immediately and find out whether the test has left its limits or a real attack is under way. In the second case, go on with chapter @responding.
4. What was tested, what was not and for how long? And: Did *we* notice the attempts?

</details>

### New terms

penetration test, attack simulation, exploit, stop criterion, kill chain, MITRE ATT&CK, password guessing, exfiltration. Short explanations are in the glossary (chapter @glossary).

### What comes next

One day, the alarm is no longer an exercise. Chapter @responding shows what happens then and in which order.

## Sources {-}

1. MITRE ATT&CK, Enterprise Matrix, <https://attack.mitre.org/>
2. MITRE ATT&CK: Version History, <https://attack.mitre.org/resources/versions/>
3. On the case study: Berliner Hochschule für Technik, Post-Mortem-Bericht zum Akira-Cyberangriff, April 29, 2024, <https://bht-berlin.de/fileadmin/oe/hrz/akira-post-mortem.pdf> (post-mortem report on the Akira cyberattack, in German)

Further reading: BSI: Ein Praxis-Leitfaden für IS-Penetrationstests, version 1.2, November 2016, <https://www.bsi.bund.de/SharedDocs/Downloads/DE/BSI/Sicherheitsberatung/Pentest_Webcheck/Leitfaden_Penetrationstest.pdf> (a practical guide to IS penetration tests, in German).
