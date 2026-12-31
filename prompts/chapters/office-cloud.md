# The Office in the Cloud

Read Part A and step 3 of `../book.md` first.

- **Learning goal:** After this chapter you know which tasks a cloud provider takes off your hands
  and which it does not. You can put your office's administrator accounts and shares in order,
  have a copy of the data outside the service, and know the questions that are asked before
  signing.
- **Prerequisites:** Chapters @data-protection, @accounts-and-people and @office-backup. Your own
  account with an online service is enough for the exercise. Whoever manages an office with
  Microsoft or Google can do more of it.

## Opening scene
A stonemason calls: the link to a floor plan from two years ago still works, and it also shows
the bids of three competitors. Mira had shared the folder instead of the file. Nobody broke in,
and no alarm went off. Mira knows the lesson from chapter @what-others-know, but only applied it to
her photos.

## Outline and content
- The link from two years ago
- Who does what?
  Shared responsibility: seven layers, the lower four go to the provider. The login page is on
  the internet; the login takes the place of the firewall. The word tenant.
- The administrator accounts
  A table with three kinds of accounts: daily, administration (two people), emergency. Security
  keys for the last two. Older guides want the emergency account without a second factor; that
  is outdated. The sign-in is tried every three months. The same at Google.
- The login of everybody else
  - The second factor for everybody
    Security defaults, one switch in all plans. Google: required, not only allowed.
  - The app that just wants to read something
    What an app permission is and why a new password does not end it. New apps are approved by
    an administrator.
  - The code that somebody else ordered
    Device codes, only from the defender's side. The page is real, so checking the address does
    not help. One setting and one rule.
- Sharing without forgetting it
  Four kinds of sharing in a table, four settings for the office, then the old shares: report,
  two questions per line.
- When somebody leaves
  Only what is special in the cloud: block, keep, delete, and the days until account, mailbox and files are
  gone. The list for the last day is in section @the-last-day-one-list.
- The recycle bin is not a backup
  A table with the periods at Microsoft and Google. Say what they do not cover: a loss noticed months
  later, a blocked tenant, an administrator who empties the bins.
  - A copy of your own
    Three ways compared: service of the provider, the NAS fetches, export by hand. The periods of
    chapter @office-backup. It is no archive. Then
    expectation, test and counter-check with a file and a mail.
- When a mailbox has been taken over
  Signs, then the order of the steps: lock the account first. Screenshots before cleaning up.
  Automatic forwarding to the outside is switched off.
- Buying in, and moving out again
  Seven questions with a good and a bad answer. Data Act for leaving. Data protection: transfer
  to the USA and the report from Hesse, with the state of the law on the day of writing.
  Box for offices that also sell online: three steps, reasons in chapter @online-shop.
  A box "Outside Germany", only in the English edition, says what holds outside the EU.
  - "Does this belong to us now, or to them?"
    The owner of a provider counts, and the place of the data centre does not settle it (CLOUD Act).
    European Alternatives as a directory of origin, no list of products. Origin and security are two
    questions. Five questions before a change, and a table by effort.
  - Moving the mailbox
    Four more questions for a mail provider, five steps with an own domain, and why an address at a
    provider must be kept for a year.
  - Reading the audit report: BSI C5
    Type 1 and 2, four places to read, duties of the customer.
- Exercise: Tidying up your own account

## Figures
- `shared-duties.svg`: With a server of its own, the office is responsible for everything, with a
  cloud service for settings, accounts and data Caption: "You hand over the lower four layers. The
  upper three always stay with you, with every provider and in every plan."

## Exercise
With the reader's own account at any online service, without the lab. Part D on paper: work out
the periods. Part E lists the services with owner and key and changes the easiest one. Part F only for people who look after a tenant; it is reading, not changing.

- Part A: Who may read along? (15 minutes)
- Part B: What is shared? (20 minutes)
- Part C: Getting it back (15 minutes, to be continued a day later)
- Part D: Paul leaves (20 minutes, on paper)
- Part E: Who owns what? (20 minutes)
- Part F: Your own tenant (45 minutes, only if you manage it)

## Take care
- No change of provider and no move of a mailbox was tried. Say so in the box "Tested with".
- No tenant at Microsoft or Google was used. Everything comes from the documentation of the makers;
  say so in the box "Tested with".
- Name a setting and its purpose, not the path through the menu. The menus change too often.
- Check periods, prices and defaults again before publishing, and also the state of case C-703/25 P
  (transfer of data to the USA).
- Where Microsoft's own pages contradict each other (second factor for emergency accounts), follow the
  newer rule and say so.
- Servers rented at a cloud provider belong to chapter @rented-servers.
- No legal advice.

## New terms
shared responsibility, tenant, cloud administrator account, emergency access account, security
defaults, app consent, device code, guest account, Data Act, C5, CLOUD Act.

## Sources
- BSI: Secure use of cloud services, section 2.5, <https://www.bsi.bund.de/SharedDocs/Downloads/EN/BSI/CloudComputing/SecureUseOfCloudServices/SecureUseOfCloudServices.pdf?__blob=publicationFile&v=6>
- Microsoft: Protect your administrator accounts, <https://learn.microsoft.com/en-us/microsoft-365/business-premium/m365bp-protect-admin-accounts>. The page still recommends exempting emergency accounts from the second factor. The newer requirement from source 4 applies here
- Google: Security best practices for administrator accounts, <https://knowledge.workspace.google.com/admin/users/security-best-practices-for-administrator-accounts>
- Microsoft: Manage emergency access accounts in Microsoft Entra ID, <https://learn.microsoft.com/azure/active-directory/roles/security-emergency-access>
- Google: Recover an account protected by 2-Step Verification, <https://knowledge.workspace.google.com/admin/security/recover-an-account-protected-by-2-step-verification>
- Microsoft: Security defaults in Microsoft Entra ID, <https://learn.microsoft.com/entra/fundamentals/security-defaults>, on the plans: Best practices for securing Microsoft 365 for business, <https://learn.microsoft.com/en-us/microsoft-365/business-premium/secure-your-business-data>
- Microsoft: Configure how users consent to applications, <https://learn.microsoft.com/en-gb/entra/identity/enterprise-apps/configure-user-consent>. On the changes since 2025: Tobias Asböck, Microsoft-managed default app consent policy, May 13, 2026, <https://blog.topedia.com/posts/microsoft-managed-default-app-consent-policy-will-block-8-additional-permissions>
- Google: Control which apps access Google Workspace data, <https://knowledge.workspace.google.com/admin/apps/control-which-third-party-and-internal-apps-access-google-workspace-data>
- Microsoft: Unmasking EvilTokens, Getting to the root of device code phishing, September 22, 2026, <https://microsoft.com/en-us/security/blog/2026/09/22/unmasking-eviltokens-getting-to-the-root-of-device-code-phishing>
- Microsoft: Manage sharing settings for SharePoint and OneDrive, <https://learn.microsoft.com/en-us/sharepoint/turn-external-sharing-on-or-off>
- Google: Security checklist for small businesses (1–100 users), <https://knowledge.workspace.google.com/admin/security/security-checklist-for-small-businesses-1-100-users>
- Microsoft: Report on file and folder sharing in a SharePoint site, <https://learn.microsoft.com/en-us/sharepoint/sharing-reports>
- Microsoft: Delete or restore user mailboxes in Exchange Online, <https://learn.microsoft.com/en-us/exchange/recipients-in-exchange-online/delete-or-restore-mailboxes>
- Google: Restore a recently deleted user, <https://knowledge.workspace.google.com/admin/users/restore-a-recently-deleted-user>
- Microsoft: OneDrive retention and deletion, <https://learn.microsoft.com/en-us/OneDrive/retention-and-deletion>
- Microsoft: SharePoint data deletion, <https://learn.microsoft.com/en-us/sharepoint/sharepoint-data-deletion>
- Google: Recover deleted files and folders for Drive users, <https://knowledge.workspace.google.com/admin/drive/recover-deleted-files-and-folders-for-drive-users>, and Restore a user’s permanently deleted email, <https://knowledge.workspace.google.com/admin/support/troubleshooting/restore-a-users-permanently-deleted-email>
- Microsoft: Change how long permanently deleted items are kept, <https://learn.microsoft.com/en-us/exchange/recipients-in-exchange-online/manage-user-mailboxes/change-deleted-item-retention>
- Microsoft: Restore your OneDrive, <https://support.microsoft.com/en-gb/onedrive/restore-your-onedrive>
- Microsoft: Overview of Microsoft 365 Backup, <https://learn.microsoft.com/microsoft-365/backup/backup-overview>
- Synology: Active Backup for Microsoft 365, <https://synology.com/en-au/dsm/feature/active_backup_office365>
- Google: Export all your organization’s data, <https://knowledge.workspace.google.com/admin/migrate/export-all-your-organizations-data>
- Microsoft: Responding to a compromised email account, <https://learn.microsoft.com/en-US/defender-office-365/responding-to-a-compromised-email-account>
- Google: Identify and secure compromised accounts, <https://knowledge.workspace.google.com/admin/support/troubleshooting/identify-and-secure-compromised-accounts>
- Microsoft: Control automatic external email forwarding, <https://learn.microsoft.com/en-us/defender-office-365/outbound-spam-policies-external-email-forwarding>
- Regulation (EU) 2023/2854 (Data Act), Articles 25, 29 and 50, <https://eur-lex.europa.eu/eli/reg/2023/2854/oj/eng>
- General Court of the European Union: judgment of September 3, 2025, Latombe v Commission, T-553/23, <http://data.europa.eu/eli/C/2025/5446/oj>
- Court of Justice of the European Union: appeal brought on October 31, 2025, C-703/25 P, <http://data.europa.eu/eli/C/2025/6610/oj>. No judgment was to be found in December 2026
- Skadden: Supreme Court Decision Raises New Questions for EU-US Data Transfers, July 2026, <https://www.skadden.com/insights/publications/2026/07/supreme-court-decision-raises-new-questions>
- Data protection commissioner of Hesse (HBDI): Bericht zum Einsatz von Microsoft 365 (report on the use of Microsoft 365, in German), November 15, 2025, <https://datenschutz.hessen.de/sites/datenschutz.hessen.de/files/2025-11/hbdi_bericht_m365_2025_11_15.pdf>
- 18 U.S.C. § 2713, <https://www.law.cornell.edu/uscode/text/18/2713>
- heise online: report on an expert opinion by the University of Cologne for the interior ministry about access by US authorities to European cloud data, in German, <https://heise.de/-11111060>
- European Alternatives: About, retrieved on December 28, 2026, <https://european-alternatives.eu/about>
- Notebookcheck: Deine alte GMX-Adresse gehört nach einem Jahr jemand anderem (after a year, your old GMX address belongs to somebody else, in German), referring to the terms of GMX and WEB.DE, no. 5.3, retrieved on December 28, 2026, <https://www.notebookcheck.com/Deine-alte-GMX-Adresse-gehoert-nach-einem-Jahr-jemand-anderem.1388858.0.html>
- BSI: Cloud Computing Compliance Criteria Catalogue (C5:2026), German edition, version 1.1.1, first published on April 7, 2026, <https://www.bsi.bund.de/SharedDocs/Downloads/DE/BSI/CloudComputing/Anforderungskatalog/2026/C5_2026.pdf?__blob=publicationFile>
