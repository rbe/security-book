## Selbsttest: Zwanzig Paare zum Verwechseln {#self-test-twenty-pairs-that-are-easy-to-confuse}

Decke die Antworten ab und erkläre zu jedem Paar in ein bis zwei Sätzen den Unterschied. Nimm die Teile, die du gelesen hast. Fehlt dir höchstens jedes sechste Paar, sitzt der Stoff.

**Teil @part-1**

1. Abgleich und Datensicherung
2. WLAN-Passwort und Router-Passwort
3. Masterpasswort und Passkey
4. Bildschirmsperre und Geräteverschlüsselung

**Teil @part-2**

5. Schwachstelle und Risiko
6. Schutzbedarf und Schutzklasse
7. Integrität und Authentizität
8. IT-Sicherheit und Datenschutz
9. Verschlüsselung und Hashfunktion
10. Geschlossener und gefilterter Port
11. RPO und RTO
12. Verwaltungskonto und Notfallkonto

**Teil @part-3**

13. Digitale Signatur und Signatur in der Angriffserkennung
14. NAT und Firewallregel
15. Netzfirewall und Host-Firewall
16. Anmeldung und Zugriffskontrolle
17. Angriffserkennung und Angriffsverhinderung
18. Fehlalarm und übersehener Angriff
19. CVE und CVSS
20. Schwachstellenscan und Penetrationstest

<details>
<summary>Antworten</summary>

1. Ein Abgleich hält alle Geräte gleich, auch beim Löschen. Eine Datensicherung bewahrt den alten Stand auf. (Kapitel @photos-gone)
2. Das WLAN-Passwort lässt ein Gerät ins Netz. Mit dem Router-Passwort ändert man die Einstellungen, auch das WLAN-Passwort. (Kapitel @pinboard)
3. Das Masterpasswort merkst du dir, es öffnet den Passwortmanager. Der Passkey ist ein Schlüssel im Gerät und ersetzt das Passwort bei einem einzelnen Dienst. (Kapitel @one-password)
4. Die Sperre hält auf, wer das eingeschaltete Gerät in der Hand hat. Die Verschlüsselung schützt auch dann, wenn jemand den Datenträger ausbaut. (Kapitel @your-computer)
5. Die Schwachstelle ist die Lücke. Das Risiko berücksichtigt zusätzlich, wie wahrscheinlich sie ausgenutzt wird und was der Schaden wäre. (Kapitel @risks)
6. Der Schutzbedarf stuft ein, wie schlimm eine Verletzung wäre. Die Schutzklasse legt fest, wie gründlich der Datenträger vernichtet wird. (Kapitel @risks)
7. Integrität: Die Nachricht ist unverändert. Authentizität: Sie stammt wirklich von der angegebenen Person. (Kapitel @risks)
8. IT-Sicherheit schützt die Organisation und alle ihre Daten. Datenschutz schützt die Menschen, auf die sich Daten beziehen, auch vor der Organisation selbst. (Kapitel @data-protection)
9. Verschlüsseltes lässt sich mit dem Schlüssel zurückverwandeln, ein Hash gar nicht. (Kapitel @cryptography)
10. Ein geschlossener Port antwortet mit einer Ablehnung, der Rechner ist also da. Bei einem gefilterten Port kommt keine verwertbare Antwort. (Kapitel @nmap)
11. RPO sagt, wie viel Arbeit höchstens verloren gehen darf. RTO sagt, wie lange die Wiederherstellung höchstens dauern darf. (Kapitel @office-backup)
12. Mit dem Verwaltungskonto arbeitet jemand regelmäßig. Das Notfallkonto liegt im Schrank, bis die anderen nicht mehr funktionieren. (Kapitel @office-cloud)
13. Die digitale Signatur beweist Herkunft und Unversehrtheit. Die andere beschreibt ein bekanntes Angriffsmuster. (Kapitel @cryptography und @monitoring)
14. NAT schreibt Adressen um. Ob eine Verbindung erlaubt ist, entscheidet die Regel. (Kapitel @planning-firewalls)
15. Die Netzfirewall kontrolliert den Verkehr zwischen Zonen, die Host-Firewall auch den innerhalb einer Zone. (Kapitel @host-firewalls)
16. Die Anmeldung klärt, *wer* jemand ist. Die Zugriffskontrolle klärt, *was* diese Person darf. (Kapitel @owasp)
17. Die Erkennung sieht zu und meldet. Die Verhinderung sitzt im Weg und kann unterbrechen, auch versehentlich. (Kapitel @monitoring)
18. Fehlalarm: Es wird gemeldet, obwohl nichts ist. Übersehen: Es ist etwas, aber nichts wird gemeldet. (Kapitel @monitoring)
19. CVE ist der Name einer Schwachstelle, CVSS eine Bewertung ihrer Schwere. (Kapitel @vulnerabilities)
20. Der Scan vergleicht automatisch mit bekannten Lücken. Beim Penetrationstest versuchen Menschen, mit Auftrag so weit wie möglich zu kommen. (Kapitel @vulnerabilities und @simulating-attacks)

</details>

### So prüfst du deine Lösung

- Du hast jeden Unterschied mit eigenen Worten erklärt, bevor du nachgesehen hast.
- Zu jedem verwechselten Paar hast du das genannte Kapitel noch einmal aufgeschlagen.

## Wie es weitergeht {#where-to-go-from-here}

Fang klein an. Eine einzige umgesetzte Maßnahme ist mehr wert als ein ganzes gelesenes Buch. Wenn du nicht weißt, womit: Spiele heute eine Datei aus deiner Datensicherung zurück. Danach weißt du etwas Wichtiges über dein Netz, das du vorher nur gehofft hast.
