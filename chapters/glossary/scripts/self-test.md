## Self-test: twenty pairs that are easy to confuse

Cover the answers and explain the difference for each pair in one or two sentences. Take the parts you have read. If you miss no more than one pair in six, you know your stuff.

**Part @part-1**

1. Synchronization and backup
2. Wi-Fi password and router password
3. Master password and passkey
4. Screen lock and device encryption

**Part @part-2**

5. Vulnerability and risk
6. Protection requirement and protection class
7. Integrity and authenticity
8. IT security and data protection
9. Encryption and hash function
10. Closed port and filtered port
11. RPO and RTO
12. Administrator account and emergency account

**Part @part-3**

13. Digital signature and detection signature
14. NAT and firewall rule
15. Network firewall and host firewall
16. Authentication and access control
17. Intrusion detection and intrusion prevention
18. False positive and false negative
19. CVE and CVSS
20. Vulnerability scan and penetration test

<details>
<summary>Answers</summary>

1. Synchronization keeps all devices the same, deletions included. A backup keeps the old state. (Chapter @photos-gone)
2. The Wi-Fi password lets a device into the network. The router password lets you change the settings, the Wi-Fi password among them. (Chapter @pinboard)
3. You remember the master password, and it opens the password manager. The passkey is a key inside the device and replaces the password of a single service. (Chapter @one-password)
4. The lock stops anyone who holds the device while it is switched on. The encryption still protects you when somebody takes out the disk. (Chapter @your-computer)
5. The vulnerability is the hole. The risk also counts how likely it is that somebody uses it, and what the damage would be. (Chapter @risks)
6. The protection requirement says how bad a violation would be. The protection class says how thoroughly the data carrier is destroyed. (Chapters @risks and @accounts-and-people)
7. Integrity: the message is unchanged. Authenticity: it really comes from the person it names. (Chapter @risks)
8. IT security protects the organization and all its data. Data protection protects the people the data is about, even from the organization itself. (Chapter @data-protection)
9. With the key, you can turn encrypted data back. A hash cannot be turned back at all. (Chapter @cryptography)
10. A closed port answers with a refusal, so the computer is there. A filtered port gives no usable answer. (Chapter @nmap)
11. RPO says how much work you may lose at most. RTO says how long the recovery may take at most. (Chapter @office-backup)
12. Somebody works with the administrator account regularly. The emergency account stays in the cupboard until the others no longer work. (Chapter @office-cloud)
13. The digital signature proves origin and integrity. The other one describes a known attack pattern. (Chapters @cryptography and @monitoring)
14. NAT rewrites addresses. The rule decides whether a connection is allowed. (Chapter @planning-firewalls)
15. The network firewall controls the traffic between zones, the host firewall also the traffic inside a zone. (Chapter @host-firewalls)
16. Authentication settles *who* somebody is. Access control settles *what* this person may do. (Chapter @owasp)
17. Detection watches and reports. Prevention stands in the way and can cut a connection, by mistake too. (Chapter @monitoring)
18. False positive: there is an alarm, but nothing is wrong. False negative: something is wrong, but there is no alarm. (Chapter @monitoring)
19. CVE is the name of a vulnerability, CVSS a rating of its severity. (Chapter @vulnerabilities)
20. The scan compares automatically with known holes. In a penetration test, people with a contract try to get as far as they can. (Chapters @vulnerabilities and @simulating-attacks)

</details>

### How to check your solution

- You explained every difference in your own words before you looked.
- For every pair you mixed up, you opened the chapter again.

## Where to go from here

Start small. A single measure that you carry out is worth more than a whole book that you read. If you do not know where to begin, restore one file from your backup today. After that, you know something important about your network that you had only hoped before.
