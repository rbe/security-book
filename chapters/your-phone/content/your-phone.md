# Your Phone

**Learning goal:** After this chapter your phone tells a finder nothing, and you can make it ring, lock it and erase it from another device. You have tried out the ringing.

**Prerequisites:** Chapter @one-password. You need your phone, a second device with a browser, and one evening.

> **Tested with:** The advice comes from the Federal Office for Information Security (BSI), the German consumer advice centers (Verbraucherzentralen), Google and Apple, retrieved on December 24, 2026. The section on the ad filter follows the instructions of Google and DNS4EU of December 28, 2026, the one on the messenger those of WhatsApp, Signal and the consumer advice centers of December 31, 2026. For this chapter they were not tried on real phones. On Android, the menus have different names depending on the maker.

## Coach 7

Mira gets off the train in Kassel, the notebook under her arm, very pleased with herself. The train goes on. On the folding table in coach 7 lies her phone.

It is locked. It is talkative all the same. Every few minutes it lights up and shows what is coming in: "Helga: Did you get there all right?" "Dentist: Appointment on Thursday." "Your verification code is 493 021."

The code has just been requested by somebody who knows Mira's shop password. It is still one of the old ones. Mira does not know whether that person is on the train. At this moment she knows only one thing: Helga's number is in the phone, and nowhere else.

## What you really lose

The device costs a few hundred euros, and that is still the pleasant part. Your mailbox, the bank, the photos and the codes that prove who you are all depend on your phone. It is a bunch of keys, a wallet and a photo album in one, and on average it gets put down next to the bread box.

The good news: a current phone is better protected out of the box than most computers. Its storage is encrypted [1]. You only have to shut the door.

## The door: lock and preview

The **screen lock** is the most important setting on the whole device, because the encryption depends on it too. Five minutes in the settings are enough, under *Security*, *Lock screen* or *Face ID/Touch ID & Passcode*:

| Setting | Good is | Why |
|---|---|---|
| Code | at least six digits, no birthday, not `123456` | A swipe pattern leaves traces on the glass [1] |
| Finger or face | on | You type the code less often, and nobody watches you do it |
| Automatic lock | after 30 seconds to one minute | The finder is faster than five minutes |
| Notifications on the locked screen | only *that* something has come in, not *what* | Otherwise everybody can read your verification codes |
| PIN of the SIM card | on, and not `0000` | Otherwise somebody puts the card in another phone and receives your text messages |

The second-to-last row would have helped Mira. Search for *preview* or *notifications on the lock screen*. The screen then says "A new message", and only your face or your finger turns that into a text.

> **Remember:** Lock your phone, put it on the table and send yourself a message. Whatever you can read now, the finder can read too.

## Updates, and how old a phone may get

For updates, the same holds as in chapter @your-computer: automatic, and do not put off the restart for weeks. You find them under *Software update* or *System*.

Phones age faster than computers. For older Android devices, it was often over after two or three years. For models that have come onto the market since June 20, 2025, the EU requires at least five years of updates for the operating system [2].

Look up the date of your last *security update*. If it is more than half a year old and nothing new arrives, plan a replacement, and first of all stop using the old device for banking. If you buy a used one, ask about the end of the updates before you ask about the price.

## Apps: who may do what?

**Where from.** Install apps only from the store that is already on the phone. If a message asks you to install "this parcel app" through a link, it is no parcel app. And a bank adviser on the phone who recommends an app to "secure" your account is no bank adviser.

**How many.** Every app is a program with mistakes of its own. What you do not use, you delete. Mira still had the app of a music festival from 2022, and it always knew where Mira was.

**What they may do.** Every app asks for **permissions**. The question behind it is simple: does it need this for what it *does*?

| App | Would like | Answer |
|---|---|---|
| Navigation | Location | yes, but only "while using the app" |
| Flashlight | Contacts | no. And delete it, your phone has one built in |
| Messenger | Microphone and camera | yes, if you make calls with it |
| Messenger | all contacts | convenient, but then the provider also learns your friends' numbers |
| Game | Location, microphone | no |
| Any app | *Accessibility* | only if you really need it because of a disability. With it, an app can see everything and type for you |

A no is never final. If the app is missing something, it will tell you. Under *Privacy* or *Permissions* you can see who has each permission. Look in there twice a year, because after an update an app can ask for more than before [1].

## Your messenger hangs on your number

Most messengers know you by your phone number. Whoever wants to set up *your* messenger on *their* phone needs one thing for it: the six-digit code that arrives by text message at your number. So a friend writes: "I sent you a code by mistake, can you pass it on?" The friend has already lost their own account, and you are next. After that, somebody writes to all your contacts in your name and asks for money.

A second trick needs no code from a text message. You are supposed to vote for a girl in a dance contest, and for the vote to count, you scan a QR code or type in a number. In reality you are connecting a stranger's computer to your messenger. It reads along, and your phone goes on working as if nothing had happened [12].

Four settings help. In the messenger, they are mostly under *Account*, *Linked devices* and *Chats*:

| What | Why | Search for |
|---|---|---|
| A PIN of your own for the registration | Then the code from the text message is not enough to take over your number | *two-step verification*, in Signal *registration lock* [13][14] |
| Look at the linked devices | Sign out everything that you do not know [12] | *linked devices* |
| Encrypt the chat backup | Otherwise the chats may lie in the cloud with weaker protection than on the phone | *end-to-end encrypted backup* [15] |
| Hide the preview | You did that in section @the-door-lock-and-preview | *notifications* |

Write the PIN and the password of the backup on your piece of paper. Signal cannot tell you a forgotten PIN and may keep you out for up to seven days [14]. And the code from the text message goes to nobody, not even to your sister. She does not need it, whatever she writes.

**Has it already happened?** Install the messenger again, or sign in once more with your own number. You get a new code, and with it, the stranger is thrown out. If they have set a PIN that you do not know, WhatsApp makes you wait seven days [11]. Sign out all linked devices as well, and warn your contacts by another way.

## Ads that never arrive

Mira's weather app shows the weather, two video ads and a prize draw. For every video, the phone first has to ask: "Where on the internet do I find the advertising company?" Such questions are answered by a *name server*. It works like directory assistance: you say a name, and it tells you the address where you can find it. Normally your phone asks the name server of your mobile provider or your router. You may use a different one, and there are some that simply answer "never heard of them" when they are asked for companies that advertise and track. That is an **ad filter**. It works in all apps at once, and you do not have to install anything. An office can protect all its devices in this way. There it is called a DNS filter, and you find it in chapter @wifi.

**On an Android phone** from version 9 on, it works like this:

1. Search the settings for *Private DNS*.
2. Write down what is there now. Mostly it is *Automatic*. **That is your way back.**
3. Choose the option to enter a *provider hostname* and type `noads.joindns4.eu`.
4. Open a website that you know, and then the app with the most ads.

The name belongs to DNS4EU, a service from the Czech Republic that the EU helped to set up. It costs private users nothing, and you do not need an account [9]. Other providers work the same way. With each of them, keep in mind that the name server learns which addresses your phone calls up. Until now, your mobile provider learned that.

**An iPhone** does not have this field. The way there leads through a configuration file, a *profile*, and you should not get into the habit of installing profiles from the internet at all. Instead, take the content blocker *uBlock Origin Lite* for Safari from the App Store [10]. It helps in the browser, but not in the apps. There is more about it in chapter @what-others-know.

What the ad filter cannot do:

- If the ad comes from the same sender as the video, it stays. Otherwise the video would be gone too.
- Sometimes it blocks too much. If the banking app no longer loads, or the parcel service finds nothing, set the field back to *Automatic* for the moment.
- If the service cannot be reached, you have **no internet at all**, because your phone does not secretly switch to another one [8]. That happens in hotels. There too, *Automatic* helps.

> **Tip:** Do not set up the filter secretly on Aunt Helga's phone. When "the internet is broken" at her place on a Sunday, she has to know which field to change. Or she will call.

## Gone. Now what? {#gone-now-what}

Mira borrows a computer at the client's. The order matters, because to be locked from afar, the phone must still be online. If the SIM card is blocked first, perhaps nothing reaches the phone on the train anymore [1].

![Four steps one after the other: call, lock from afar, block the SIM card, accounts and police report](../images/phone-gone.svg)

*Figure: First the phone, then the SIM card. The other way around, the command to lock may no longer arrive.*

1. **Call.** Perhaps somebody nice will answer. Often it is the conductor.
2. **Locate and lock.** On any device, open `google.com/android/find` for Android or `icloud.com/find` for the iPhone. There you can make the phone ring, look for it on the map and *mark it as lost*. Then it is locked and shows a message with a number where you can be reached [3][4].
3. **Have the SIM card blocked,** by your provider or through the German card blocking hotline 116 116.
4. **Accounts and police report.** Change the password of your mailbox and sign out the lost device there. Tell the bank if you pay with the phone. If it was stolen, go to the police. They ask for the **IMEI**, the serial number of your phone [7].

If you are sure that it will not come back, you can *erase* it from afar. An Android phone cannot be located after that [3]. So locking comes before erasing.

> **Careful:** If the map shows your phone in a stranger's apartment, do not go there yourself. Give the location to the police.
>
> And if somebody writes to you shortly afterwards that your phone has been found and you only have to sign in through this link: that is the thief. They need your password to be able to sell the device.

### What you need beforehand

All of this works only if it was set up before the loss:

- Locating is turned on. On Android it is called *Find My Device* or *Find Hub*, on the iPhone *Find My*.
- You can get into your Google or Apple account **without your phone**. The password is on your piece of paper and not only in the manager on this phone (section @let-the-password-manager-remember), and there is a recovery code on the same paper. Otherwise the account sends the code to the very device that is lying in coach 7.
- The same paper has the IMEI on it (type `*#06#` like a phone number) and two numbers of people who will help you.

Newer Android devices also have a *theft protection* that locks the screen when somebody snatches the phone from your hand [5]. An iPhone has *Stolen Device Protection*. If your phone has it, turn it on.

> **Outside Germany:** 116 116 is a German service. Save the number of your mobile provider for blocking the SIM card. Locating, locking and the IMEI work the same everywhere.

## Moving to a new phone

The new box is here, and the old device is going to Lena. Keep to the order here too:

1. Transfer everything with the moving assistant that the new phone offers when you set it up.
2. **Check the codes.** On the new device, open the app for your second proofs, the banking app and the messenger. Some of them do not move on their own.
3. For one week, use only the new phone. Meanwhile, the old one lies in the drawer.
4. Sign the old one out of your account, set it back to its original state (**factory reset**), and take out the SIM card and the memory card.

With current phones, the reset is enough to delete your data. Make sure that you do not reset only the *settings*, which is often a separate menu item [6].

## Exercise: Where are you?

**Part A: The door (15 minutes).** Set the five points from the table on locking. Lock the phone, ask somebody to send you a message, and see what is on the screen.

**Part B: Clear out (20 minutes).** Delete three apps that you do not need. Open the list of permissions and see who gets your *location*. Take it away from at least one app. Then set the PIN for the registration in your messenger and look at the list of linked devices.

**Part C: The filter (10 minutes).** Find an app or a website with many ads and write down what you see. Turn on the ad filter or the content blocker and look again. Then turn everything back: the ads must return. After that, decide whether you want to keep it. With Android, do the test twice, once over Wi-Fi and once over the mobile network.

**Part D: The proof (15 minutes).** Set your phone to silent, put it in another room and sit down at the second device. Pretend that the phone is gone: *you may not use it to help you.* First write down how far you will get.

1. Open a private window and sign in to the service that finds your phone.
2. Make it ring.
3. Go and get it, and turn on airplane mode. Wi-Fi has to be off too. Make it ring once more. What happens now?
4. Turn airplane mode off again.

You do not try out *locking and erasing*. Just look at where the buttons are.

**Part E: The piece of paper (5 minutes).** Write the IMEI, the card blocking hotline 116 116, two important phone numbers and the PIN of your messenger on the paper with the recovery codes. Is the password of your Google or Apple account on it too?

<details>
<summary>Hints</summary>

**Part A:** If the text of the message is still there, the app may have a preview setting of its own.

**Part B:** If a linked device is called "Chrome" or "Windows" and you once used the messenger on your computer, it is probably yours. If you are not sure, sign it out. You can connect your own computer again in a minute.

**Part C:** The phone has already stored some ads. Close the app completely and open it again before you judge. If the filter works at home but not on the road, you have set it for the Wi-Fi and not for the phone.

**Part D, step 1** is the step where it fails most often. If the account wants you to confirm on the phone, choose *Try another way* and take a recovery code. If you do not know the password by heart, take the paper, not the manager. If you have no recovery code, stop and create some. You have just found the most important mistake, and you found it on the sofa. Afterwards, cross out the code that you used, because each one works only once.

**Part D, step 2:** It rings although it is set to *silent*. If it does not, locating is turned off, or the device is connected to another account.

**Part D, step 3** shows the limit: without a connection, the command does not arrive. Some phones can still be located through other people's devices nearby. Do not rely on it. That is why the lock and the encryption matter more than the map.

</details>

### How to check your solution

- The locked screen shows no text and no code.
- You have made your phone ring from another device without needing the phone for it.
- The IMEI, the card blocking hotline, two phone numbers and the password of your Google or Apple account are on paper.
- Your messenger has a PIN, and you know every device on its list.

## Summary

- A good code and a quick lock protect almost everything else as well.
- Codes and messages do not belong on the lock screen.
- Apps come from the built-in store and may do only what they need to.
- The messenger gets a PIN of its own. The code from the text message goes to nobody.
- An ad filter cleans up in all apps. The way back is called *Automatic*.
- After a loss: call, lock, and only then the SIM card.
- This works only if you can get into your account without the phone.

### Review questions

1. Why do you first have the phone locked and then the SIM card blocked?
2. A weather app wants your location all the time. What do you allow?
3. Your phone is encrypted but has no code. Does the encryption help?
4. You reset the old phone and then notice that the app with the sign-in codes was only on it. What saves you?

<details>
<summary>Answers</summary>

1. The command to lock needs a connection. Without a SIM card, a phone on the road is often offline.
2. The location while using the app, preferably only the approximate one. Or you type in your town once, and then it needs nothing at all.
3. No. Whoever can simply swipe the phone open gets to see everything decrypted.
4. The recovery codes on paper. The next time you move, the old device will lie in the drawer for a week.

</details>

### New terms

screen lock, permission, IMEI, factory reset, ad filter. Short explanations are in the glossary (chapter @glossary).

### What comes next

A conductor handed the phone in at Göttingen, and Mira picks it up in the evening. By now she knows Helga's number by heart. The next Monday she tells the story in the office kitchen, until somebody asks who owns the knitting pattern in the printer.

## Sources {-}

1. BSI: Schutz für Mobilgeräte (protecting mobile devices, in German), retrieved on December 24, 2026, <https://www.bsi.bund.de/DE/Themen/Verbraucherinnen-und-Verbraucher/Informationen-und-Empfehlungen/Cyber-Sicherheitsempfehlungen/Basisschutz-fuer-Computer-Mobilgeraete/Schutz-fuer-Mobilgeraete/schutz-fuer-mobilgeraete_node.html>
2. Verbraucherzentrale: Energielabel für Smartphones und Tablets (energy label, in German), as of July 16, 2026, <https://www.verbraucherzentrale.de/wissen/umwelt-haushalt/nachhaltigkeit/energielabel-fuer-smartphones-und-tablets-diese-infos-liefert-es-107923>
3. Google: Find, secure, or erase a lost Android device, retrieved on December 24, 2026, <https://support.google.com/accounts/answer/6160491?hl=en>
4. Apple: Use Lost Mode in Find Devices on iCloud.com, retrieved on December 24, 2026, <https://support.apple.com/guide/icloud/mmfc0f0165/icloud>
5. Google: Protect your personal data against theft, retrieved on December 24, 2026, <https://support.google.com/android/answer/15146908?hl=en>
6. BSI: Daten endgültig löschen (deleting data for good, in German), retrieved on December 24, 2026, <https://www.bsi.bund.de/DE/Themen/Verbraucherinnen-und-Verbraucher/Informationen-und-Empfehlungen/Cyber-Sicherheitsempfehlungen/Daten-sichern-verschluesseln-und-loeschen/Daten-endgueltig-loeschen/daten-endgueltig-loeschen_node.html>
7. Verbraucherzentrale: Handy verloren oder gestohlen, sperren lassen und Anzeige erstatten (phone lost or stolen, in German), as of April 3, 2025, <https://www.verbraucherzentrale.de/wissen/digitale-welt/mobilfunk-und-festnetz/handy-verloren-oder-gestohlen-sperren-lassen-anzeige-erstatten-13870>
8. Google: DNS over TLS support in Android P Developer Preview, April 13, 2018, <https://security.googleblog.com/2018/04/dns-over-tls-support-in-android-p.html>
9. DNS4EU: For Public, retrieved on December 28, 2026, <https://joindns4.eu/for-public>; DNS set up guidelines, <https://joindns4.eu/dns-guidelines>
10. uBlock Origin, unofficial guide to the extension, retrieved on December 28, 2026, <https://ublockorigin.com/>
11. WhatsApp: Gehacktes Konto wiederherstellen (recovering a hacked account, in German), retrieved on December 31, 2026, <https://faq.whatsapp.com/1131652977717250/?locale=de_DE>
12. Verbraucherzentrale: "Bitte stimme für die Tochter meiner Freundin ab", so kapern Kriminelle Ihr WhatsApp-Konto (how criminals take over a WhatsApp account, in German), as of September 23, 2026, <https://www.verbraucherzentrale.de/node/125890>
13. Verbraucherzentrale Niedersachsen: Ghost Pairing erkennen und stoppen (recognizing and stopping ghost pairing, in German), as of October 6, 2026, <https://www.verbraucherzentrale-niedersachsen.de/node/126255>
14. Signal: Signal PIN, retrieved on December 31, 2026, <https://support.signal.org/hc/en-us/articles/360007059792>
15. WhatsApp: Encrypting Your WhatsApp Chat Backup Just Got Easier, October 30, 2025, <https://blog.whatsapp.com/encrypting-your-whatsapp-chat-backup-just-got-easier?lang=en>
