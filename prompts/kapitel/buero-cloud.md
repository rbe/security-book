# Das Büro in der Cloud

Read Part A and step 3 of `../buch.md` first.

- **Learning goal:** Nach diesem Kapitel weißt du, welche Aufgaben dir ein Cloud-Anbieter
  abnimmt und welche nicht. Du kannst die Verwaltungskonten und Freigaben deines Büros ordnen,
  hast eine Kopie der Daten außerhalb des Dienstes und kennst die Fragen, die vor der
  Unterschrift gestellt werden.
- **Prerequisites:** Kapitel @datenschutz, @arbeitsplaetze und @sicherung-buero. Für die Übung
  genügt dein eigenes Konto bei einem Onlinedienst. Wer ein Büro bei Microsoft oder Google
  verwaltet, kann mehr davon machen.

## Opening scene
A stonemason calls: the link to a floor plan from two years ago still works, and it also shows
the bids of three competitors. Mira had shared the folder instead of the file. Nobody broke in,
and no alarm went off. Mira knows the lesson from chapter @andere-wissen, but only applied it to
her photos.

## Outline and content
- Der Link vom vorletzten Jahr
- Wer macht was?
  Shared responsibility: seven layers, the lower four go to the provider. The login page is on
  the internet; the login takes the place of the firewall. The word tenant.
- Die Konten der Verwaltung
  A table with three kinds of accounts: daily, administration (two people), emergency. Security
  keys for the last two. Older guides want the emergency account without a second factor; that
  is outdated. The sign-in is tried every three months. The same at Google.
- Die Anmeldung aller anderen
  - Der zweite Faktor für jeden
    Security defaults, one switch in all plans. Google: required, not only allowed.
  - Die App, die nur kurz etwas lesen möchte
    What an app permission is and why a new password does not end it. New apps are approved by
    an administrator.
  - Der Code, den jemand anderes bestellt hat
    Device codes, only from the defender's side. The page is real, so checking the address does
    not help. One setting and one rule.
- Teilen, ohne es zu vergessen
  Four kinds of sharing in a table, four settings for the office, then the old shares: report,
  two questions per line.
- Wenn jemand geht
  Five steps: lock first, delete last. The days until the data is gone.
- Der Papierkorb ist keine Sicherung
  A table with the periods at Microsoft and Google. Say what they do not cover: a loss noticed months
  later, a blocked tenant, an administrator who empties the bins.
  - Eine eigene Kopie
    Three ways compared: service of the provider, the NAS fetches, export by hand. Then
    expectation, test and counter-check with a file and a mail.
- Wenn ein Postfach übernommen wurde
  Signs, then the order of the steps: lock the account first. Screenshots before cleaning up.
  Automatic forwarding to the outside is switched off.
- Einkaufen und wieder ausziehen
  Seven questions with a good and a bad answer. Data Act for leaving. Data protection: transfer
  to the USA and the report from Hesse, with the state of the law on the day of writing.
  Box for offices that also sell online: three steps, reasons in chapter @online-shop.
  - „Gehört das jetzt uns oder denen?“
    The owner of a provider counts, and the place of the data centre does not settle it (CLOUD Act).
    European Alternatives as a directory of origin, no list of products. Origin and security are two
    questions. Five questions before a change, and a table by effort.
  - Mit dem Postfach umziehen
    Four more questions for a mail provider, five steps with an own domain, and why an address at a
    provider must be kept for a year.
  - Den Prüfbericht lesen: BSI C5
    Type 1 and 2, four places to read, duties of the customer.
- Übung: Aufräumen am eigenen Konto

## Figures
- `wer-macht-was.svg`: seven layers side by side, own server and cloud service, coloured by who
  looks after them. Caption: „Die unteren vier Schichten gibst du ab. Die oberen drei bleiben
  immer bei dir, bei jedem Anbieter und in jedem Tarif.“

## Exercise
With the reader's own account at any online service, without the lab. Part D on paper: work out
the periods. Part E lists the services with owner and key and changes the easiest one. Part F only for people who look after a tenant; it is reading, not changing.

- Teil A: Wer darf mitlesen? (15 Minuten)
- Teil B: Was ist geteilt? (20 Minuten)
- Teil C: Zurückholen (15 Minuten, einen Tag später weiter)
- Teil D: Paul geht (20 Minuten, auf Papier)
- Teil E: Wem gehört was? (20 Minuten)
- Teil F: Der eigene Mandant (45 Minuten, nur wenn du ihn verwaltest)

## Take care
- No change of provider and no move of a mailbox was tried. Say so in the box "Zum Stand".
- No tenant at Microsoft or Google was used. Everything comes from the documentation of the makers;
  say so in the box "Zum Stand".
- Name a setting and its purpose, not the path through the menu. The menus change too often.
- Check periods, prices and defaults again before publishing, and also the state of case C-703/25 P
  (transfer of data to the USA).
- Where Microsoft's own pages contradict each other (second factor for emergency accounts), follow the
  newer rule and say so.
- Building servers and networks at a cloud provider is not a topic of the book.
- No legal advice.

## New terms
Geteilte Verantwortung (shared responsibility), Mandant (tenant), Verwaltungskonto
(administrator account), Notfallkonto (emergency access account, break-glass account),
Sicherheitsstandards (security defaults), App-Berechtigung (app consent, OAuth), Gerätecode
(device code), Gastkonto (guest account), Data Act, C5 (Cloud Computing
Compliance Criteria Catalogue),
CLOUD Act (Clarifying Lawful Overseas Use of Data Act).

## Sources
- BSI: Secure use of cloud services, Abschnitt 2.5 (englische Fassung von „Sichere Nutzung von Cloud-Diensten“), <https://www.bsi.bund.de/SharedDocs/Downloads/EN/BSI/CloudComputing/SecureUseOfCloudServices/SecureUseOfCloudServices.pdf?__blob=publicationFile&v=6>
- Microsoft: Protect your administrator accounts, <https://learn.microsoft.com/en-us/microsoft-365/business-premium/m365bp-protect-admin-accounts>. Die Seite empfiehlt noch, Notfallkonten vom zweiten Faktor auszunehmen. Hier gilt die neuere Vorgabe aus Quelle 4
- Google: Security best practices for administrator accounts, <https://knowledge.workspace.google.com/admin/users/security-best-practices-for-administrator-accounts>
- Microsoft: Manage emergency access accounts in Microsoft Entra ID, <https://learn.microsoft.com/azure/active-directory/roles/security-emergency-access>
- Google: Recover an account protected by 2-Step Verification, <https://knowledge.workspace.google.com/admin/security/recover-an-account-protected-by-2-step-verification>
- Microsoft: Security defaults in Microsoft Entra ID, <https://learn.microsoft.com/entra/fundamentals/security-defaults>, zu den Tarifen: Best practices for securing Microsoft 365 for business, <https://learn.microsoft.com/en-us/microsoft-365/business-premium/secure-your-business-data>
- Microsoft: Configure how users consent to applications, <https://learn.microsoft.com/en-gb/entra/identity/enterprise-apps/configure-user-consent>. Zu den Änderungen seit 2025: Tobias Asböck, Microsoft-managed default app consent policy, 13. Mai 2026, <https://blog.topedia.com/posts/microsoft-managed-default-app-consent-policy-will-block-8-additional-permissions>
- Google: Control which apps access Google Workspace data, <https://knowledge.workspace.google.com/admin/apps/control-which-third-party-and-internal-apps-access-google-workspace-data>
- Microsoft: Unmasking EvilTokens, Getting to the root of device code phishing, 22. September 2026, <https://microsoft.com/en-us/security/blog/2026/09/22/unmasking-eviltokens-getting-to-the-root-of-device-code-phishing>
- Microsoft: Manage sharing settings for SharePoint and OneDrive, <https://learn.microsoft.com/en-us/sharepoint/turn-external-sharing-on-or-off>
- Google: Security checklist for small businesses (1–100 users), <https://knowledge.workspace.google.com/admin/security/security-checklist-for-small-businesses-1-100-users>
- Microsoft: Report on file and folder sharing in a SharePoint site, <https://learn.microsoft.com/en-us/sharepoint/sharing-reports>
- Microsoft: OneDrive retention and deletion, <https://learn.microsoft.com/en-us/OneDrive/retention-and-deletion>
- Google: Restore a recently deleted user, <https://knowledge.workspace.google.com/admin/users/restore-a-recently-deleted-user>
- Microsoft: SharePoint data deletion, <https://learn.microsoft.com/en-us/sharepoint/sharepoint-data-deletion>
- Google: Recover deleted files and folders for Drive users, <https://knowledge.workspace.google.com/admin/drive/recover-deleted-files-and-folders-for-drive-users>, und Restore a user’s permanently deleted email, <https://knowledge.workspace.google.com/admin/support/troubleshooting/restore-a-users-permanently-deleted-email>
- Microsoft: Change how long permanently deleted items are kept, <https://learn.microsoft.com/en-us/exchange/recipients-in-exchange-online/manage-user-mailboxes/change-deleted-item-retention>
- Microsoft: Restore your OneDrive, <https://support.microsoft.com/en-gb/onedrive/restore-your-onedrive>
- Microsoft: Overview of Microsoft 365 Backup, <https://learn.microsoft.com/microsoft-365/backup/backup-overview>
- Synology: Active Backup for Microsoft 365, <https://synology.com/en-au/dsm/feature/active_backup_office365>
- Google: Export all your organization’s data, <https://knowledge.workspace.google.com/admin/migrate/export-all-your-organizations-data>
- Microsoft: Responding to a compromised email account, <https://learn.microsoft.com/en-US/defender-office-365/responding-to-a-compromised-email-account>
- Google: Identify and secure compromised accounts, <https://knowledge.workspace.google.com/admin/support/troubleshooting/identify-and-secure-compromised-accounts>
- Microsoft: Control automatic external email forwarding, <https://learn.microsoft.com/en-us/defender-office-365/outbound-spam-policies-external-email-forwarding>
- Verordnung (EU) 2023/2854 (Datenverordnung, Data Act), Artikel 25, 29 und 50, <https://eur-lex.europa.eu/eli/reg/2023/2854/oj/deu>
- Gericht der Europäischen Union: Urteil vom 3. September 2025, Latombe/Kommission, T-553/23, <http://data.europa.eu/eli/C/2025/5446/oj>
- Gerichtshof der Europäischen Union: Rechtsmittel vom 31. Oktober 2025, C-703/25 P, <http://data.europa.eu/eli/C/2025/6610/oj>. Ein Urteil war im Dezember 2026 nicht zu finden
- Der Hessische Beauftragte für Datenschutz und Informationsfreiheit: Bericht zum Einsatz von Microsoft 365, 15. November 2025, <https://datenschutz.hessen.de/sites/datenschutz.hessen.de/files/2025-11/hbdi_bericht_m365_2025_11_15.pdf>
- BSI: Cloud Computing Compliance Criteria Catalogue (C5:2026), deutsche Fassung, Version 1.1.1, Erstveröffentlichung am 7. April 2026, <https://www.bsi.bund.de/SharedDocs/Downloads/DE/BSI/CloudComputing/Anforderungskatalog/2026/C5_2026.pdf?__blob=publicationFile>
- Skadden: Supreme Court Decision Raises New Questions for EU-US Data Transfers, Juli 2026, <https://www.skadden.com/insights/publications/2026/07/supreme-court-decision-raises-new-questions>
- 18 U.S.C. § 2713, <https://www.law.cornell.edu/uscode/text/18/2713>
- heise online: Bericht über ein Gutachten der Universität zu Köln für das Bundesinnenministerium zum Zugriff von US-Behörden auf europäische Cloud-Daten, <https://heise.de/-11111060>
- European Alternatives: About, abgerufen am 28. Dezember 2026, <https://european-alternatives.eu/about>
- Notebookcheck: Deine alte GMX-Adresse gehört nach einem Jahr jemand anderem, mit Verweis auf die AGB von GMX und WEB.DE, Ziffer 5.3, abgerufen am 28. Dezember 2026, <https://www.notebookcheck.com/Deine-alte-GMX-Adresse-gehoert-nach-einem-Jahr-jemand-anderem.1388858.0.html>
