# The Mail That Is in a Hurry

**Learning goal:** After this chapter you have one rule that fends off false messages and calls, without your having to recognize them.

**Prerequisites:** Chapter @one-password. For the exercise you need somebody among your family or friends who enjoys a prank.

> **Tested with:** Scams change quickly. The examples are invented, but they follow the descriptions of the Federal Office for Information Security (BSI), the German police and the consumer advice centers (Verbraucherzentralen), retrieved on December 24 and 31, 2026. No attachment with malware was opened for this chapter.

## 1.99 euros {#one-euro-ninety-nine}

Friday, 4:20 in the afternoon. Mira is at the bus stop, the bus comes in two minutes, and the phone buzzes: "Your package is being held by customs. Please pay 1.99 euros or it will be returned today." Below it, a link.

She *is* waiting for a package. 1.99 euros are not worth talking about. The site looks as it always does, with the logo and a tracking number. Name, address, card number. Then she is asked to approve something in her banking app, and there it says: 1,990.00 euros.

The bus comes. Mira does not get on. She presses "Decline" and calls her bank.

Mira is neither stupid nor clueless. She was in a hurry, she was expecting something, and the message fitted. When you send out millions of text messages, they always fit somewhere.

## The trick is the hurry

Messages that lure you to a false site to get at passwords or money are called **phishing**. It sounds like "fishing", and that is how it works: throw out the bait and wait. The bait keeps changing, the hook stays the same. You are supposed to act before you think.

| Way in | Bait | What it pulls at |
|---|---|---|
| Text message | "Your package could not be delivered" | Expectation, a small amount |
| Email | "Your account will be locked in 24 hours" | Fear |
| Attachment | "Enclosed is your invoice", "my application", "the scan" | Duty, curiosity |
| Messenger | "Hi Mom, my phone is broken, this is my new number" | Care |
| QR code | A sticker on the parking meter, a letter from "the bank" | Convenience |
| Call | "This is the police, your son has had an accident" | Panic |
| Ad | The winter jacket for a third of the price, today only | A bargain |

### Why looking closely is not enough

The advice used to be: watch out for bad grammar. Today fraudsters write with artificial intelligence, and their commas are better than yours. The logo is copied, the sender is forged, and sometimes the message knows your name, because a data breach has given it away.

If you find a mistake, the matter is clear. If you find none, you know *nothing*. So you need something that also works when the fake is perfect.

## One rule instead of twenty signs

> **Remember:** Do not answer by the way that the message shows you. Go there yourself.

Going there yourself means: you put the message aside and open the app of the parcel service. Or you type in the address of your bank, use your own bookmark, or call the number that is printed on your card. If there really is a problem, you will see it there too.

![At the top, the link in the message leads to the false site. At the bottom, your own way through the app or a bookmark leads to the real one](../images/go-there-yourself.svg)

*Figure: You do not have to find out whether the message is real. The lower way is right in both cases.*

If the message was real, you have lost a minute. If it was false, you have just lost nothing. In the app of the parcel service, Mira would have seen that her package is in Kassel and that nobody wants any money.

### If you do look at the link

Sometimes you want to know where a link leads. On a computer you hold the mouse pointer over it, *without clicking*. On a phone you can often press and hold it. What matters is the piece before the first single slash, and of that piece, the *end*:

| Address | Belongs to |
|---|---|
| `https://www.parcels.example/tracking` | `parcels.example` |
| `https://www.parcels.example.tracking-7.example/customs` | `tracking-7.example` |
| `https://tracking-7.example/www.parcels.example` | `tracking-7.example` |

In the lower two rows, the familiar name is only there for decoration. On a small screen that is easy to miss. The rule of going there yourself does not need this look at all.

The password manager compares the address too, and it never gets tired. If it offers you nothing on the site of your bank, perhaps you are not on the site of your bank.

### What you never do

- **Pass on a code or a password.** No bank and no authority asks for it by mail or phone.
- **Approve something without reading the amount.** The app of your bank says *what* you are approving. That is what saved Mira.
- **Paste a command to "prove that you are human".** If a website asks for a key combination and then for "Paste", you are starting somebody else's program [10]. Close the site.
- **Open an attachment that you did not expect.** Not even if you know the sender.

### The attachment

An invoice from a company where you bought nothing, an application although nobody is looking for staff, a "scan" from a device you do not have: the bait is in the attached file. Malware hides in Word and Excel files as well as in ZIP archives [11]. And the sender can be real. There is malware that reads other people's mailboxes and answers their old mails, with a file attached [12].

At two signs you stop at once:

- **A ZIP file, and its password is in the same mail.** Such a password protects nothing from strangers, because it travels with the file. But it keeps the virus scanner of the mail service from looking inside.
- **A document that wants you to click "Enable content"** so that you can read it. The click starts small programs in the document, called *macros*. An invoice needs none. The consumer advice centers advise turning macros off altogether [12].

The rule stays the same: go there yourself. Call the sender at a number you already have, and ask: "Did you send me a file?" With an invoice, sign in to the shop by your own way and look for it there.

## When the phone rings

A call is worse than a mail, because you cannot put it aside and read it later. That is why fraudsters have gone back to calling more often [1].

**The shock call:** a voice in tears, then a "police officer". Your child has killed somebody in a car accident, and only bail will keep them out of prison. The voice can be imitated with artificial intelligence. Recordings like those on many social networks serve as the model, and according to the BSI the result sounds like the real person [9].

**The false bank:** "We are seeing a suspicious transfer right now. Please confirm in the app, and we will stop it." The approval *is* the suspicious transfer.

**The false technician:** Your computer is infected, he is happy to help, you only have to install a small program. With it he sees your screen and moves your mouse. But Microsoft calls nobody without being asked [2].

Here too, you go there yourself:

1. **Hang up.** You do not have to be polite or explain anything.
2. **Do not use the call-back button.** The caller can forge the number that is displayed, even 110, the emergency number of the German police. The real police never call from 110 [3].
3. **Dial yourself.** Your child at the number you know. The bank at the number on the card.
4. **Give no money or jewelry to anybody** who stands at your door and was sent by the police. The police never ask for that [3].

The German police also recommend a **code word** in the family [4]. It is a word that only you know, and that you ask for when somebody on the phone needs money. "What is our dog called?" is not much good if the dog is in 300 photos on the net.

## When money is involved

### The new account number

The roofer sends the bill by mail. Everything is correct, except for a friendly request to transfer the money to a new account. Perhaps the roofer really has changed banks. Perhaps somebody has taken over the mailbox, intercepted the real bill and changed one line.

Call them, at the number from the *old* letterhead, and have them read the account number to you. That takes two minutes, and it is worth it from the first amount that would hurt you.

Since October 2025, the bank helps too. Throughout the euro area, it compares the name that you enter with the name of the account before a transfer [5]:

| Message | What you do |
|---|---|
| Name and account match | Go on, if you know the recipient |
| Almost a match | Read the displayed name carefully. Often it is a typing mistake |
| No match, or the check is not possible | Do not transfer. Call first |

If you transfer the money in spite of a warning, you bear the risk yourself. And a matching name tells you only *whose* account it is. Whether that person is honest, the bank does not know. With an instant transfer, the money is also gone at once [5].

### The shop that does not exist

According to the survey by the BSI and the police, fraud in online shopping is the most common kind [6]. The shop is pretty, the price is a dream, you pay in advance, and the jacket never comes. Before you order from a shop you do not know, enter its address in the *Fakeshop-Finder* of the German consumer advice centers. It shows a traffic light. Even green is no guarantee [7]. So it is best to pay by invoice, which many German shops offer. Then you have the jacket before the shop has your money.

## You clicked. Now what? {#you-clicked-now-what}

It happens to clever people, and it happens on Fridays at 4:20. Be angry with yourself later. First, speed counts:

| What happened | What you do now |
|---|---|
| Link opened, nothing entered, nothing installed | Close the site, download and allow nothing |
| Password entered | Go to the real site yourself, change the password, sign out all other devices. Do the same everywhere else that password still works |
| Bank details entered or something approved | Call **116 116**, the German card blocking hotline, from abroad +49 116 116. Then the bank |
| Attachment opened, nothing enabled | Close it, delete the mail, and let the antivirus check the computer |
| Attachment opened and "Enable content" clicked, or a file from a ZIP archive started | The same as in the next row |
| Program installed, or somebody let into the computer | Cut the computer off from the internet. Change passwords from *another* device. Have the computer checked by somebody who knows about it |

These steps are recommended by the BSI, the police and the consumer advice centers [2][8][13]. Afterwards, report it to the police, even if the damage is small. And talk about it. People who are ashamed warn nobody. The first hour is described in detail in chapter @it-happened.

> **Tip:** Save 116 116 in your phone now. At the moment when you need it, you do not want to search for it first. The first results could come from the same fraudster.

> **Outside Germany:** The number 116 116 reaches German banks only. Save the emergency number that is printed on the back of your card, or the one your bank names on its site. Then look up two more things: where your police take reports of online fraud, and whether a consumer organization in your country keeps a list of fake shops.

## Exercise: The prank you order

**Part A: Six messages (10 minutes).** What do you do in each case? The question is not whether the message is real. Write down how you *go there yourself*.

1. Mail from the streaming service: the payment has failed, please enter the card again.
2. Messenger, unknown number: "Hi Dad, new phone, can you pay a bill for me today?"
3. Call from the bank, with the correct number on the display.
4. Text message from the dentist: a reminder of the appointment tomorrow at 9, no link.
5. Mail from your sports club: from now on, the membership fee goes to a new account.
6. Mail from a friend, with an answer to your last mail above it: "Here is the scan." Attached is a ZIP file, and the password is in the mail.

**Part B: Get ready (10 minutes).** Save 116 116 and the number of your bank. Agree on a code word in the family, by word of mouth and not in the group chat.

**Part C: The proof (10 minutes, spread over a week).** Ask somebody to send you an urgent message within the next seven days that pushes you to do something. It must be invented, and it must not contain a real link. Agree beforehand that there will be *one*, but not when or about what. Write down what you will do when it comes. Compare afterwards.

And a second test, right now: use your bookmark to open the sign-in page of your mailbox. Your password manager offers the password. Then open the sign-in page of a service where you have *no* account. There it must stay silent.

<details>
<summary>Hints</summary>

**Part A:**

1. Open the app or your own bookmark and look for the payment there.
2. Call the child at the *old* number. Mostly they answer and wonder what is going on.
3. Hang up and dial the number on the card. The display proves nothing.
4. Nothing. Nobody wants anything from you. If you do not remember the appointment, call the practice.
5. Call the treasurer whom you know. The club can be real and its mailbox still be in somebody else's hands.
6. Call the friend. The old mail proves only that somebody has it, and that may be somebody who took over the friend's mailbox. The password in the mail is a reason to leave the file closed.

**Part C:** Perhaps you answered before you remembered what you had agreed. Then the test has done its job, because now you know which bait makes you twitch. If you noticed at once, ask for something meaner next time.

**Second test:** If the password manager offers nothing at your *own* mailbox, the address is probably not saved, or the manager is locked at the moment. Sort that out now. Its silence means something only if it speaks up reliably at other times.

</details>

### How to check your solution

- You can say the rule in one sentence.
- 116 116 and the number of your bank are in your contacts.
- At least one other person knows your code word.
- You know how you reacted to the message you ordered, and you have written it down.

## Summary

- Fraudsters pull at hurry, fear and helpfulness.
- Nobody can reliably recognize a good fake. So go there yourself.
- Leave an attachment that you did not expect closed until you have asked the sender by your own way.
- On the phone: hang up, dial a number you know.
- Have a new account number read to you before you transfer anything.
- After a mistake, speed counts: 116 116, change the password, tell the police.

### Review questions

1. The mail from your bank does not contain a single mistake. Do you click the link?
2. The display says 110. Who is calling?
3. The bank reports that name and account match. Can you transfer the money without worrying?
4. You typed your password on a false site, but not the code from the phone. Do you have to do anything?

<details>
<summary>Answers</summary>

1. No. Being free of mistakes proves nothing. You open the bank by your own way.
2. Not the police. The number is forged, so you hang up.
3. Only if you know the recipient and can trust them. The check compares a name.
4. Yes, change the password, and do it at once. The second proof has held, but your first one is used up.

</details>

### New terms

phishing, shock call, code word, card blocking hotline. Short explanations are in the glossary (chapter @glossary).

### What comes next

Mira's bank has blocked the card, and a new one is coming in the mail. The real package has arrived too: a set of dust cloths. On Saturday Mira tries them out in the hallway. There, next to the router, stands the drive with the photos of nine years. It makes a noise that she has not heard from it before.

How an office writes down the same rule for transfers is in section @the-callback-rule.

## Sources {-}

1. BSI: Passwortdiebstahl durch Phishing (password theft by phishing, in German), retrieved on December 24, 2026, <https://www.bsi.bund.de/DE/Themen/Verbraucherinnen-und-Verbraucher/Cyber-Sicherheitslage/Methoden-der-Cyber-Kriminalitaet/Spam-Phishing-Co/Passwortdiebstahl-durch-Phishing/passwortdiebstahl-durch-phishing_node.html>
2. Verbraucherzentrale: Warnung, Abzocke durch angeblichen Microsoft-Support (false Microsoft support, in German), as of November 16, 2026, <https://www.verbraucherzentrale.de/wissen/vertraege-reklamation/abzocke/warnung-abzocke-durch-angeblichen-microsoftsupport-24641>
3. Verbraucherzentrale: Vorsicht, falsche Polizisten am Telefon (false police officers on the phone, in German), as of March 13, 2025, <https://www.verbraucherzentrale.de/wissen/digitale-welt/vorsicht-falsche-polizisten-am-telefon-12273>
4. Crime prevention program of the German police: Im Alltag sicher leben (living safely every day, in German), <https://www.polizei-beratung.de/fileadmin/Medien/228-BR-Im-Alltag-sicher-leben.pdf>
5. Verbraucherzentrale: Banken gleichen Name und IBAN bei Überweisungen ab (banks compare name and account number, in German), as of September 1, 2026, <https://www.verbraucherzentrale.de/wissen/geld-versicherungen/sparen-und-anlegen/neue-pflicht-banken-gleichen-name-und-iban-bei-ueberweisungen-ab-110143>
6. BSI and the crime prevention program of the German police: Befragung zur Cybersicherheit 2026, Kurzbericht (survey on cybersecurity, in German), <https://www.bsi.bund.de/SharedDocs/Downloads/DE/BSI/Digitalbarometer/CyMon-ProPK-BSI_2026_Kurzbericht.pdf?__blob=publicationFile>
7. Verbraucherzentrale: Fakeshop-Finder (in German), retrieved on December 24, 2026, <https://www.verbraucherzentrale.de/fakeshopfinder-71560>
8. BSI and the crime prevention program of the German police: Phishing, Checkliste für den Ernstfall (emergency checklist, in German), <https://www.bsi.bund.de/SharedDocs/Downloads/DE/BSI/Publikationen/Broschueren/Wegweiser_Checklisten_Flyer/Checkliste_BSI_ProPK_Phishing.pdf?__blob=publicationFile>
9. BSI: Deepfakes, Gefahren und Gegenmaßnahmen (dangers and countermeasures, in German), retrieved on December 24, 2026, <https://www.bsi.bund.de/DE/Themen/Unternehmen-und-Organisationen/Informationen-und-Empfehlungen/Kuenstliche-Intelligenz/Deepfakes/deepfakes.html>
10. Microsoft: Think before you Click(Fix), Analyzing the ClickFix social engineering technique, August 21, 2025, <https://www.microsoft.com/en-us/security/blog/2025/08/21/think-before-you-clickfix-analyzing-the-clickfix-social-engineering-technique/>
11. BSI: How to Protect Yourself Against Spam, retrieved on December 31, 2026, <https://www.bsi.bund.de/dok/6596282>
12. Verbraucherzentrale: Emotet, Trojaner beantwortet empfangene E-Mails und klaut Anhänge (malware that answers mails and steals attachments, in German), as of September 19, 2023, <https://www.verbraucherzentrale.de/wissen/digitale-welt/apps-und-software/emotet-gefaehrlicher-trojaner-beantwortet-empfangene-emails-35502>
13. BSI and the crime prevention program of the German police: Infektion mit Schadprogrammen, Checkliste für den Ernstfall (malware infection, checklist, in German), <https://www.bsi.bund.de/SharedDocs/Downloads/DE/BSI/Publikationen/Broschueren/Wegweiser_Checklisten_Flyer/Checkliste_BSI_ProPK_Schadprogramme.pdf?__blob=publicationFile>

Mira, her package and the messages in the exercise are invented.
