# Ein Shop, der seine Kunden nicht kennt

Read Part A and step 3 of `../buch.md` first.

- **Learning goal:** Nach diesem Kapitel kannst du einen Online-Shop so aufteilen, dass ein
  Einbruch in den Shop wenig verrät, für jede Datenart sagen, welches System sie kennt und wie
  lange, und an einem kleinen Modell prüfen, was ein übernommener Shop noch anrichten kann.
- **Prerequisites:** Kapitel @datenschutz, @schluessel-und-zertifikate, @firewalls-planen und
  @fremde-eingaben. Für die Übung brauchst du die Maschine `web` aus Kapitel @labor.

## Opening scene
The wine merchant next door has run a shop since 2013 and holds 11,000 birthdays "because of
the age limit". Jonas: „Dann brauchst du kein Datum. Du brauchst ein Ja.“ The wine shop is the
second example company and appears only here.

## Outline and content
- Elftausend Geburtstage
- Wer weiß was?
  Five systems. The column "does not know" matters most.
- Antworten statt Daten
  Named questions with a right each. No reason for a no. A new business wish is a new question.
- Eine Kennung für jeden Zweck
  Random ids. The trap: the hash of an email address, shown by guessing. Pseudonymous is not
  anonymous.
- Eine Bestellung, Schritt für Schritt
  The registry checks payment, price and single use itself.
- Im Netz
  Who starts the connection, sorted by urgency. One exception rule in pf and nftables.
- Das Modell
  `registry.py` from `scripts/` printed whole.
- Was auch das nicht löst
  A hijacked shop may still ask. The limit can be abused. The registry is the best target.
- Was das Recht vom Entwurf verlangt
  Guest orders, eight years for invoices, PCI DSS, possible changes of the GDPR.
- Und das Weinkontor?
  Three cheap steps for a small shop.
- Übung: Spiel den gestohlenen Shop

## Figures
- `wer-weiss-was.svg`: Fünf Systeme: Der Shop fragt nur die Kundenkartei. Sie prüft beim
  Zahlungsdienst und beliefert Versand und Buchhaltung. Caption: „Der Shop stellt Fragen und
  meldet Bestellungen. Namen bekommt er nie zu sehen.“

## Exercise
On `web`, with the two users `kartei` and `shop`. The reader plays the burglar who owns the
shop.

- Teil A: Entwerfen (30 Minuten)
- Teil B: Aufbauen (30 Minuten)
- Teil C: Verkaufen (20 Minuten)
- Teil D: Einbrechen (30 Minuten)
- Teil E: Vergessen (20 Minuten)
- Teil F: Eine neue Frage (freiwillig, 30 Minuten)

## Take care
Not legal advice. The printed program must equal `scripts/registry.py`. It is a model and must
be called one. No shop product is recommended.

## Tests
- `debian.sh`: every command of the exercise and the answers in its hints, the two limits, what
  stays after deleting a customer, the guessed address, the exception rule for nftables. Not
  covered: a browser, a real payment service, two machines in two zones, the rule for pf.

## New terms
Kundenkartei (customer registry), HMAC (hash-based message authentication code), PCI DSS
(Payment Card Industry Data Security Standard).

## Sources
- EuGH, Urteil vom 4. September 2025, C-413/23 P, Rn. 76 bis 86, <https://eur-lex.europa.eu/legal-content/DE/TXT/?uri=CELEX:62023CJ0413>. Es erging zur Verordnung 2018/1725 für die Organe der EU, die denselben Begriff verwendet
- DSGVO, Art. 4 Nr. 5, Art. 22, 25 und 32, <https://eur-lex.europa.eu/legal-content/DE/TXT/?uri=CELEX:32016R0679>
- OWASP: API Security Top 10 2023, <https://owasp.org/www-project-api-security/>
- Datenschutzkonferenz: Datenminimierung im Online-Handel, Beschluss vom 24. März 2022, <https://www.datenschutzkonferenz-online.de/media/dskb/20222604_beschluss_datenminimierung_onlinehandel.pdf>
- Europäischer Datenschutzausschuss: Recommendations 2/2025, <https://www.edpb.europa.eu/our-work-tools/documents/public-consultations/2025/recommendations-22025-legal-basis-requiring_en>; Mitteilung dazu, <https://www.edpb.europa.eu/news/edpb-gives-recommendations-to-make-online-shopping-more-respectful-of-users-privacy-discusses_en>
- § 147 AO, <https://www.gesetze-im-internet.de/ao_1977/__147.html>; § 14b UStG, <https://www.gesetze-im-internet.de/ustg_1980/__14b.html>
- PCI Security Standards Council: FAQ 1588, <https://www.pcisecuritystandards.org/faqs/1588/>
- Adyen: SAQ A eligibility, <https://docs.adyen.com/development-resources/pci-dss-compliance-guide/saq-a-eligibility>
- datenschutzticker.de: Digital Omnibus: EU-Rat legt Standpunkt zu Änderungen der DSGVO und ePrivacy-RL fest, November 2026, <https://www.datenschutzticker.de/2026/11/digital-omnibus-eu-rat-legt-standpunkt-zu-aenderungen-der-dsgvo-und-eprivacy-rl-fest/>
