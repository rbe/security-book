# A Shop That Does Not Know Its Customers

Read Part A and step 3 of `../book.md` first.

- **Learning goal:** After this chapter you can divide an online shop in such a way that a
  break-in at the shop reveals little. You can say for every kind of data which system knows it
  and for how long, and use a small model to check what a hijacked shop can still do.
- **Prerequisites:** Chapters @data-protection, @keys-and-certificates, @planning-firewalls and
  @untrusted-input. For the exercise you need the machine `web` from chapter @lab.

## Opening scene
The wine merchant next door has run a shop since 2013 and holds 11,000 birthdays "because of
the age limit". Jonas: "Then you do not need a date. You need a yes." The wine shop is the
second example company and appears only here.

## Outline and content
- Eleven thousand birthdays
- Who knows what?
  Five systems. The column "does not know" matters most.
- Answers instead of data
  Named questions with a right each. No reason for a no. A new business wish is a new question.
- An identifier for every purpose
  Random ids. The trap: the hash of an email address, shown by guessing. Pseudonymous is not
  anonymous.
- One order, step by step
  The registry checks payment, price and single use itself.
- In the network
  Who starts the connection, sorted by urgency. One exception rule in pf and nftables.
- The model
  All of `registry.py` from `scripts/`, in ten pieces. Between them, the four places that matter:
  the rights, `secure_delete`, `find` and `too_many`.
- What even this does not solve
  A hijacked shop may still ask. The limit can be abused. The registry is the best target.
- What the law demands of the design
  Guest orders, eight years for invoices, PCI DSS, possible changes of the GDPR.
  A box "Outside Germany", only in the English edition, says which of these rules hold elsewhere.
- And the wine shop?
  Three cheap steps for a small shop.
- Exercise: Play the stolen shop

## Figures
- `knowledge.svg`: Five systems: the shop asks only the customer registry. The registry checks
  with the payment service and supplies shipping and accounting Caption: "The shop asks questions
  and reports orders. It never gets to see names."

## Exercise
On `web`, with the two users `registry` and `shop`. The reader plays the burglar who owns the
shop.

- Part A: Designing (30 minutes)
- Part B: Building (30 minutes)
- Part C: Selling (20 minutes)
- Part D: Breaking in (30 minutes)
- Part E: Forgetting (20 minutes)
- Part F: A new question (optional, 30 minutes)

## Take care
Not legal advice. The printed program must equal `scripts/registry.py`. It is a model and must
be called one. No shop product is recommended.
One link to the chapter `architecture` of *Art of Coding*, at answers instead of data (rules in `../book.md`).

## Tests
- `debian.sh`: every command of the exercise and the answers in its hints, the two limits, what
  stays after deleting a customer, the guessed address, the exception rule for nftables. Not
  covered: a browser, a real payment service, two machines in two zones, the rule for pf.

## New terms
customer registry, HMAC, PCI DSS.

## Sources
- Court of Justice of the EU, judgment of September 4, 2025, C-413/23 P, paragraphs 76 to 86, <https://eur-lex.europa.eu/legal-content/EN/TXT/?uri=CELEX:62023CJ0413>. It was given on Regulation 2018/1725 for the institutions of the EU, which uses the same definition
- GDPR, Art. 4(5), Art. 22, 25 and 32, <https://eur-lex.europa.eu/legal-content/EN/TXT/?uri=CELEX:32016R0679>
- OWASP: API Security Top 10 2023, <https://owasp.org/www-project-api-security/>
- Datenschutzkonferenz: Datenminimierung im Online-Handel, resolution of March 24, 2022, <https://www.datenschutzkonferenz-online.de/media/dskb/20222604_beschluss_datenminimierung_onlinehandel.pdf> (data minimization in online retail, in German)
- European Data Protection Board: Recommendations 2/2025, <https://www.edpb.europa.eu/our-work-tools/documents/public-consultations/2025/recommendations-22025-legal-basis-requiring_en>; announcement, <https://www.edpb.europa.eu/news/edpb-gives-recommendations-to-make-online-shopping-more-respectful-of-users-privacy-discusses_en>
- Section 147 AO, <https://www.gesetze-im-internet.de/ao_1977/__147.html>; Section 14b UStG, <https://www.gesetze-im-internet.de/ustg_1980/__14b.html> (tax laws, in German)
- PCI Security Standards Council: FAQ 1588, <https://www.pcisecuritystandards.org/faqs/1588/>
- Adyen: SAQ A eligibility, <https://docs.adyen.com/development-resources/pci-dss-compliance-guide/saq-a-eligibility>
- datenschutzticker.de: Digital Omnibus: EU-Rat legt Standpunkt zu Änderungen der DSGVO und ePrivacy-RL fest, November 2026, <https://www.datenschutzticker.de/2026/11/digital-omnibus-eu-rat-legt-standpunkt-zu-aenderungen-der-dsgvo-und-eprivacy-rl-fest/> (the EU Council's position on changes to the GDPR and the ePrivacy Directive, in German)
