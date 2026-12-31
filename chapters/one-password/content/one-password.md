# One Password for Everything

**Learning goal:** After this chapter your most important account has a password of its own and a second proof. And you have tested that the old password is no longer enough.

**Prerequisites:** Chapter @nothing-to-steal and your list. You need your phone, a computer or a tablet, and an hour in which nobody wants anything from you.

> **Tested with:** The advice comes from the Federal Office for Information Security (BSI) and the German consumer advice centers (Verbraucherzentralen), retrieved on December 24, 2026. What opens a built-in manager is described by Google and Apple, retrieved on December 31, 2026. The exercise was not tried with the accounts of particular providers. The menus have slightly different names everywhere.

## The tulip bulbs

Seven years ago, Mira ordered tulip bulbs from a small garden shop on the internet. For that she needed an account, and for the account a password. She took the one she always took: `Tulip2019!`, with a capital letter, digits and a special character. The site showed a green bar and was happy.

The tulips have long since faded. In the fall, thieves broke into the garden shop, and the list of mail addresses and passwords made its way through the net. On Tuesday evening, Mira gets an order confirmation from a completely different shop: three robot vacuums, to be delivered to a parcel locker in a town where she has never been.

Nobody broke into the big shop. Somebody simply signed in there, with Mira's address and with `Tulip2019!`.

## Why one good password is not enough

![At the top, the password stolen from the garden shop also opens the big shop and the mailbox. At the bottom, each account has its own, and only the garden shop is affected](../images/one-key.svg)

*Figure: At the top the same password works everywhere, at the bottom each account has its own. The thieves steal the same amount in both cases.*

This had nothing to do with the strength of Mira's password. If she had taken thirty random characters, and the same ones everywhere, it would have ended the same way. A password is only as safe as it is at the sloppiest service that knows it.

Such a theft is called a **data breach**. Afterwards, programs try the stolen pairs of address and password at all the big services. That takes minutes.

Small changes hardly help either. A program quickly guesses `Tulip2020!` or `Tulip2019!amazon`, because others have had the same idea before you. The BSI explicitly advises against taking a simple password and only adding digits or an exclamation mark at the end [1].

So what remains is a different password for every account, and no two of them alike. With thirty accounts, nobody can remember that. You do not have to.

> **Remember:** A password of its own for every account matters more than one clever password for all of them.

## Let the password manager remember

A **password manager** is a program that keeps your passwords in encrypted form. It makes up new ones, fills them in on the right site, and does not forget them. You remember only one more password, the one that opens it: the **master password**.

"All my eggs in one basket?" asks Mira. She has a point. Whoever gets the basket has everything. The BSI names this drawback openly, and still concludes that a password manager is usually worth it [2]. The basket stands in a safe. Until now, the eggs were lying around in the street, and they all had the same color.

### Which one?

| | Built into the phone or browser | Separate program |
|---|---|---|
| Advantage | already there, nothing to install | runs on devices from different makers, can do more |
| Drawback | according to the BSI, malware on the computer gets at passwords in the browser fairly easily [2] | you have to choose it and set it up, and some cost money |
| What opens it | mostly the password of your Google or Apple account and the code of your device | a master password of its own |
| Right for you if | you would otherwise use *none at all* | your phone and your computer come from different makers |

Both are much better than one password for everything. Take the one that you will set up today. You can switch later.

### The one password that you remember

The master password has to be long. In return, it may consist of ordinary words, as long as they have nothing to do with each other: five or six of them, together at least 25 characters [1]. Something like `Curtain-Moose-Monday-Soup-Crane`. This one is printed in a book, and so it is used up.

Let chance choose, because on your own you will only think of things that are close to you. Open a book at five random places and take the first noun each time. Do not take a line from a song. The programs know songs too.

Write the master password on paper and put it where you keep your passport. That is allowed. A piece of paper in a drawer is safe from the whole internet, and if you forget the password, in the worst case all the others are lost with it.

### What must not live only in the manager

Mira takes the manager that is built into her phone. It never asks her for a master password. It opens with her Google account and the code of the phone, and she is pleased that there is one thing less to remember. Then she thinks of the lake from chapter @nothing-to-steal. The new phone will ask for the password of the Google account. Where is it? In the manager. And the manager? Behind the Google account.

With a built-in manager, the password of the Google or Apple account *is* the master password. If you forget it, the saved passwords can be out of reach, and depending on the settings even the maker cannot open them [6]. So whatever leads *into* the manager must not lie only *in* the manager:

| What | Why |
|---|---|
| The master password of a separate manager | it opens everything |
| The password of the Google or Apple account, if the manager belongs to it | the same, only under another name |
| The password of your mailbox, if it is a Gmail or iCloud mailbox | it is the *same* password as that of the account |
| The code of the phone or computer | a new device may ask for the code of the old one before it hands over the passwords [7] |

Do not let the manager make up random characters for these. Take words, as above, because one day you will have to type them on a strange keyboard. Write them on the same piece of paper. You may save them in the manager *as well*, for everyday life.

> **Tip:** If the password manager offers *no* password on a site where you do have an account, stop. It compares the address exactly and is not taken in by a nice logo. Perhaps you are on a fake site. That is what chapter @urgent-mail is about.

## Two proofs instead of one

At an ATM you need the card *and* the PIN. One of them alone is of no use to a thief. For accounts on the internet, the same thing is called **two-factor authentication** (2FA): something you know, plus something you have. Mostly that is your phone.

Mira's evening would have gone differently. After the password, the shop would have asked for a code from her phone, and that was lying next to her on the sofa.

| Second proof | How it works | Rating |
|---|---|---|
| Code by text message | The service sends you a message | Much better than nothing |
| Code from an app | An app on the phone shows a new number every 30 seconds | Better, and it works without a signal |
| Confirming in an app | The phone asks: "Is this you?" | Good, as long as you only confirm what you have just started yourself |
| Passkey or security key | The device proves who it is, see below | Best, because there is nothing to type |

The BSI advises turning on the second proof wherever it exists. Many services offer it but leave it off, and do not tell you [3]. Look in the settings for *security*, *sign-in* or *two-step verification*.

> **Careful:** A code belongs on the site that *you* opened. If somebody asks for it on the phone, it is a fraudster, even one who claims to be from your bank.

### And if the phone is gone?

Then *you* are locked out. That is the most common reason why people do not want the second proof, and five minutes of work take care of it. When you turn it on, many services offer you **recovery codes**. Print them and put them with the master password. If that is not possible, set up a second way in, such as another device or a second phone number.

## Passkeys: signing in without a password

More and more services ask: "Would you like to create a **passkey**?" You may say yes. The BSI sees it as a gain in both security and comfort [4].

A passkey replaces the password with a key that lies in your phone or computer. To sign in, you unlock the device as always, with a finger, your face or a PIN. Your fingerprint stays in the device.

You cannot think up anything weak, and the service holds nothing that a thief could try elsewhere. Besides, the key fits only the real site. A fake one gets nothing, even if you fall for it.

A passkey is tied to your devices. So think beforehand about what happens when you lose your phone. Usually the maker synchronizes the passkeys between your devices, and then everything is back on the new phone. That makes the account it uses for this all the more important. It belongs at the very top of your list.

## Which account first?

Take your list from chapter @nothing-to-steal. Do not do all thirty in one evening, but go like this:

| When | Which one | Why |
|---|---|---|
| Today | Your mailbox | It opens almost all the others |
| This week | The account of your phone (with Apple, Google or the maker) | It holds backups, photos and often the passkeys |
| This week | Bank and payment services | Money |
| Soon | Shops with a stored card, social networks, messengers | Money and your good name |
| Along the way | All the others | Whenever you next sign in there |

The last line takes the terror out of it. You do not have to work through anything. After half a year, the accounts that you really use have been changed.

### Do I have to change passwords regularly?

A long password that you use nowhere else may stay as long as nothing has happened. Change it when a service reports a theft, or when you have typed it on a fake site.

You can look up whether your address is part of a known data breach, for example at the Hasso Plattner Institute in Potsdam, at `ilc.hpi.de`. You enter only your mail address, and the result comes by mail. If nothing is found, that is good news but no proof, because none of these collections is complete [5]. Do not type your *password* on such sites.

> **Outside Germany:** The service in Potsdam works with any mail address and also has an English page. Many other countries have an authority or a consumer organization with advice like that of the BSI. Look for the words "account security" and the name of your country.

## Exercise: The first account

You move your mailbox to the new way, and then you test whether it has helped.

**Part A: Set it up (30 minutes).**

1. Look in the settings of your mailbox for the phone number and the second mail address that are stored there for emergencies. Are they still correct?
2. Set up the password manager. Make up a password from words and write it on paper *before* you use it. With a separate manager, it becomes the master password. With a built-in one, it becomes the new password of the Google or Apple account.
3. Is your mailbox part of this account, as with Gmail or iCloud? Then you have just changed its password, and it is on paper. If not, change the password of the mailbox now. Let the manager make up a new one and save it.
4. Turn on the second proof for the mailbox, and for the account of a built-in manager too. Print the recovery codes.
5. Compare the paper with the table in section @let-the-password-manager-remember. Is everything on it that opens your manager?

**Stay signed in on this device** until part B has worked. If something goes wrong, you can still get to the settings.

**Part B: Test it (10 minutes).** Open a private window in the browser. There the service does not know you, and you stand before it like a stranger. Cover the right-hand column and first write down what you expect:

| No. | Attempt | Result |
|---|---|---|
| 1 | Sign in with the *old* password | refused |
| 2 | Sign in with the new password, without the second proof | The service asks for the code and does not let you in |
| 3 | Sign in with the new password and the code | You see your mail |

**Part C: Tidy up (10 minutes).** Look in the settings for the list of devices that are signed in. Sign out everything that you do not know or no longer have.

<details>
<summary>Hints</summary>

**Part A:** Are you not sure which account your built-in manager belongs to? Open its settings, the mail address of the account is shown there. If the paper gets lost while you are still signed in, nothing has happened yet: choose new words and write them down again.

**Part B, attempt 1:** If the old password still works, you probably did not save the change. Or you changed the password of a *different* account with the same provider.

**Part B, attempt 2:** If you get in without a code, the second proof is not active, or the window was not a private one after all. Close all private windows and try again. Some services ask only when a sign-in looks unusual to them. In that case, test it from a device that you have never used there.

**Part B, attempt 3** is the counter-check. Without it you would know only that *nobody* gets in anymore, and that would be too much of a good thing.

**Part C:** Mira's mailbox still knew the phone before her last one. She sold it two years ago.

If a mail program fetches your mail and now reports an error, it knows only the old password. Enter the new one. Some providers want a separate *app password* for this, which you create in the settings.

</details>

### How to check your solution

- The old password no longer opens your mailbox.
- The new one does not open it either, as long as the code is missing.
- You can find the master password, or the password of the account that your manager belongs to, and the recovery codes on paper without turning on a device.

## Summary

- Every account gets a password of its own. The password manager remembers it.
- The master password consists of several unrelated words and lies on paper next to your passport.
- A built-in manager opens with your Google or Apple account. Then its password takes the place of the master password and belongs on paper too.
- The second proof also stops somebody who already has your password.
- You may accept a passkey when a service offers you one.
- The mailbox comes first, then the phone account, then the money.

### Review questions

1. Why would a longer password not have helped Mira?
2. At three in the morning your phone asks: "Is this you? Confirm sign-in?" What do you do?
3. A friend has written his master password on a piece of paper. Is that careless?
4. You have turned on two-factor authentication and are still signed in, in the same window. Does that prove that it works?

<details>
<summary>Answers</summary>

1. Because she used the same one at two services. It was stolen from the garden shop and tried at the big shop.
2. Refuse, then change the password. Somebody already knows it, and only the second proof is holding them back.
3. No, if the paper lies at home like other important documents. It has no business on the screen or in the wallet.
4. No. Only a new sign-in shows that, in a private window or on another device.

</details>

### New terms

data breach, password manager, master password, two-factor authentication, recovery code, passkey. Short explanations are in the glossary (chapter @glossary).

### What comes next

The robot vacuums could be canceled. On Friday there is another message all the same, about a package. This time Mira really is waiting for one.

Why such a key does not fit a fake site is explained later, in section @yubikey-keys-you-can-touch.

## Sources {-}

1. BSI: Sichere Passwörter erstellen (creating strong passwords, in German), retrieved on December 24, 2026, <https://www.bsi.bund.de/DE/Themen/Verbraucherinnen-und-Verbraucher/Informationen-und-Empfehlungen/Cyber-Sicherheitsempfehlungen/Accountschutz/Sichere-Passwoerter-erstellen/sichere-passwoerter-erstellen_node.html>
2. BSI: Passwörter verwalten mit dem Passwort-Manager (password managers, in German), retrieved on December 24, 2026, <https://www.bsi.bund.de/DE/Themen/Verbraucherinnen-und-Verbraucher/Informationen-und-Empfehlungen/Cyber-Sicherheitsempfehlungen/Accountschutz/Sichere-Passwoerter-erstellen/Passwort-Manager/passwort-manager_node.html>
3. BSI: Zwei-Faktor-Authentisierung (two-factor authentication, in German), retrieved on December 24, 2026, <https://www.bsi.bund.de/DE/Themen/Verbraucherinnen-und-Verbraucher/Informationen-und-Empfehlungen/Cyber-Sicherheitsempfehlungen/Accountschutz/Zwei-Faktor-Authentisierung/zwei-faktor-authentisierung_node.html>
4. BSI: Passkeys, anmelden ohne Passwort (passkeys, in German), retrieved on December 24, 2026, <https://www.bsi.bund.de/DE/Themen/Verbraucherinnen-und-Verbraucher/Informationen-und-Empfehlungen/Cyber-Sicherheitsempfehlungen/Accountschutz/Passkeys/passkeys-anmelden-ohne-passwort_node.html>
5. Verbraucherzentrale NRW: So finden Sie heraus, ob Ihre Login-Daten gestohlen wurden (finding out whether your login data was stolen, in German), as of August 6, 2026, <https://www.verbraucherzentrale.nrw/node/92617>
6. Google: Get started with on-device encryption, retrieved on December 31, 2026, <https://support.google.com/accounts/answer/11350823>
7. Apple: Use the Passwords app to create, manage, and share passwords and passkeys across Apple devices, retrieved on December 31, 2026, <https://support.apple.com/en-gb/120758>

Mira, the garden shop and the robot vacuums are invented.
