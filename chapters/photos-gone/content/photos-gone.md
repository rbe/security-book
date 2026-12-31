# The Day the Photos Are Gone

**Learning goal:** After this chapter there are three copies in two places of everything that you cannot replace. And you have really brought one file back.

**Prerequisites:** Your list from chapter @nothing-to-steal. You need an external hard disk that is at least as large as your data, and two hours, most of which you will spend waiting.

> **Tested with:** The advice comes from the Federal Office for Information Security (BSI). How the photo services behave is described by Apple and Google. All of it was retrieved on December 24, 2026. The backup programs were not tried for this chapter.

## Click. Click. Click. {#click-click-click}

On Saturday, the drive in the hallway sounds different. It clicks. Mira listens to it for a while, the way you listen to a dripping tap. On Sunday it no longer clicks, and it no longer does anything else either.

Nine years were on it: Lena on her first day of school with the big paper cone of sweets that German children get, the vacation with the broken tent, the last pictures of Grandpa. Mira had given her mailbox a new password and a second proof, and she had not paid any customs. No stranger got at these photos.

On the phone, a data recovery company names a price of more than a thousand euros and promises nothing. Then Mira remembers the digital picture frame that Aunt Helga got for Christmas last year. There are 214 photos on it. It is the only backup that the family has, and it stands between two china dogs.

## One copy is no copy

Hard disks break, and the only question is when. So hoping for a *good* device does not help. You need a **backup**: a second version that survives the accident of the first. What kinds of accident these can be is best seen side by side:

| What happens | Copy on the same computer | Disk that is always plugged in | Photos in the cloud | Disk in the drawer | Disk at Helga's |
|---|---|---|---|---|---|
| The computer breaks | gone | there | there | there | there |
| You delete by mistake | perhaps there | perhaps there | there for 30 days | there | there |
| A blackmailer encrypts everything | gone | gone | perhaps gone | there | there |
| Burglary, fire, water damage | gone | gone | there | gone | there |
| The cloud account is locked | there | there | gone | there | there |

No column is good everywhere. Together they cover everything. That is why there has long been a rule of thumb: **three copies, on two different devices, one of them away from home.**

![The original on the phone or computer, one copy on a hard disk in the drawer and one copy away from home](../images/three-copies.svg)

*Figure: Three copies in two places. The hard disk is plugged into the computer only while it is working.*

### The cloud synchronizes

"But my photos are in the cloud." That is good, because the cloud does not burn down with your home. But the photo services of Apple and Google are above all a **synchronization**. They make sure that everything is *the same* everywhere. If you delete a photo on the phone, it also disappears from the cloud and from the tablet. With both services it stays in a trash folder for another 30 days, and after that it is gone [1][2].

Compare it to a mirror. It always shows how things are today. A backup is a photo of the mirror: it also shows what was there yesterday.

> **Careful:** Before you tidy up, check where else a picture is stored. "I am only deleting it on the phone to make room" is the classic beginning of this chapter.

So the cloud may be one of your three copies. It should not be the only one, if only because you can also be locked out of an account [3].

## What needs a backup?

Less than you think. You can install Windows and your programs again at any time. Take your list from chapter @nothing-to-steal and see where the things with a cross at "cannot be replaced" *really* are:

| What | Is often here | Easy to miss |
|---|---|---|
| Photos | Phone, cloud, old memory cards | Pictures that arrived only in the messenger |
| Documents | Computer, folder "Downloads" | Scanned certificates, taxes |
| Passwords | Password manager | The master password is only on paper |
| Contacts and calendar | Phone | Often not in the account at all, but only on the device |
| Messages | Messenger | The backup has to be turned on in the app first |

## How to set it up

The built-in programs are enough. On the computer, search for these words:

- **Windows:** *File History*. It backs up to a connected disk. The app *Windows Backup*, on the other hand, puts its copies in the cloud. You can also copy by hand.
- **macOS:** *Time Machine*. Connect the disk and choose it as the destination.
- **Phone:** Under *Backup* in the settings, data goes to the cloud of the maker. You can also copy photos to the computer with a cable. From there they go to the disk with everything else.

Then comes the most important part, and it costs nothing: **unplug the disk** and put it away. A hard disk that is always connected to the computer is encrypted along with it in a blackmail attack, and fried along with it by lightning.

### The copy away from home

There are two ways to do this. Take the one that you will keep up.

**The second hard disk.** It lives at Helga's, or in your drawer at the office if that is allowed. At every visit, you swap it for the fresh one. Because it leaves your home, it needs a password. When you set them up, most backup programs offer to *encrypt* the backup. Write the password in the password manager *and* on your piece of paper. After a fire, the password manager may be the first thing that you can no longer open.

**Cloud storage.** It runs by itself, and that is its greatest advantage. Make sure that it keeps older versions, and protect the account with a second proof. How to judge whom you trust with your pictures is in chapter @what-others-know. For letters from the doctor and taxes, the disk at Helga's is the calmer choice.

### How often?

Ask yourself how much you want to lose. One day? Then it has to run by itself. One month? Then a fixed date is enough. Mira takes the first Sunday of the month, because that is when the plants get their fertilizer anyway.

> **Remember:** A backup that you *have to* think of will be forgotten. Give it a date, or let it run by itself.

## Get it back before it matters

Almost everybody who is left without data in an emergency had "a backup somewhere". Then it turns out that it has not run for a year, that it leaves out the photo folder, or that it asks for a password that nobody knows anymore.

The BSI, too, advises checking now and then whether a backup contains all the data and can be read [4]. There is only one way to do that: you bring something back. Once a year you do it thoroughly and open the backup on *another* computer, because in an emergency, yours may be the one that is broken.

## Getting rid of old devices

Over time, two phones, a notebook and the disk that clicked collect in the drawer. Your data is still on them, even if *you* can no longer get at it.

Throwing files in the trash is not enough. Even if you empty it, mostly only the entry in the table of contents is crossed out, and the pages stay in the book [5].

| Device | How to make it empty |
|---|---|
| Current phone, tablet | In the settings, set it back to the state in which you bought it, and take out the cards. The right order is in chapter @your-phone |
| Computer that still runs | Reset it, and choose *Clean the drive* or *Erase All Content* when you do. If it was encrypted, that is even safer |
| External disk, USB stick | Overwrite it completely with an erasing program |
| Broken hard disk | Destroy it: put on safety glasses and bend the platters, or drill through them several times. With SSDs, the memory chips themselves must be broken. *Not* in the microwave, the BSI explicitly warns against that [5] |

After that, everything goes to the recycling center or back to a shop. None of it may go in the household trash. And before you erase anything: is the data on the backup, and can it be *read*?

## Exercise: Lost once, found once

**Part A: Back up (30 minutes of work, then waiting).** Do *not* use an original for this test. Make a copy of a picture in the photo folder and call it `test.jpg`. Then back up the three most important things on your list to the external hard disk. Write down how many files the photo folder has.

**Part B: The accident (5 minutes).** When the backup is finished, unplug the disk. Delete `test.jpg` and empty the trash.

**Part C: The proof (20 minutes).** Write down what you expect. Then:

1. Search for `test.jpg` on the computer.
2. Connect the disk and bring the picture back. Can you open it?
3. Open any three other photos in the backup: an old one, a new one and one from the phone.
4. Compare the number of files with your note.
5. Unplug the disk.

**Part D: Away from home (10 minutes).** Decide between the hard disk and cloud storage. Put the next date in the calendar, with a time.

<details>
<summary>Hints</summary>

**Part C, step 1** should find *nothing*. If the picture does turn up, it is still in a trash folder or in the cloud. Then, when you brought it back, you might not have tested the backup at all.

**Part C, step 2:** If `test.jpg` is missing from the backup, it was in a folder that is not backed up. That is just what you wanted to know. Add the folder and start again with part A.

**Part C, step 3:** If the picture from the phone is missing, it is probably only on the device and in the cloud. Copy the photos to the computer once before you back up.

**Part C, step 4:** Small differences occur, because some programs also count hidden files. If a quarter is missing, something is wrong.

</details>

### How to check your solution

- You have taken a deleted picture out of the backup and looked at it.
- The hard disk is in the drawer and not plugged into the computer.
- You can say where the third copy is and when it was last renewed.

## Summary

- Every hard disk breaks one day.
- Three copies, two devices, one away from home.
- The photo cloud deletes along with you.
- A backup disk works for a short time and then lies in the drawer.
- Only bringing something back shows whether it was a backup.
- Old devices are erased or destroyed before they leave the house.

### Review questions

1. Your photos are on the phone, on the tablet and in the cloud, all synchronized. Are these three copies?
2. Why should the hard disk not stay plugged into the computer?
3. Every month the backup reports "Completed successfully". What do you still not know?
4. You are selling your notebook, and you have moved all files to the trash and emptied it. Is that enough?

<details>
<summary>Answers</summary>

1. Against a broken phone yes, against deleting no. If a picture disappears in one place, it disappears everywhere, and after 30 days from the trash too.
2. Because then the same things happen to it as to the computer: ransomware, lightning, thieves.
3. Whether the right things are in it, and whether you can get them back. Only a test shows that.
4. No. The files can often be recovered. Reset the notebook and have the drive cleaned when you do.

</details>

### New terms

backup, synchronization, cloud storage. Short explanations are in the glossary (chapter @glossary).

### What comes next

Mira has copied 214 photos from the picture frame and asked the family for more. By now there are over a thousand. The picture with the paper cone was among them, in Lena's old phone. For Christmas, Helga is getting a hard disk. It is going to stand behind the china dogs.

Mira's notebook has done the copying, and it has been slow about it. It has also been showing a window since March that Mira keeps clicking away. On Sunday, Lena is coming, and she needs a computer for school.

If you have to protect the data of a whole office, even from somebody who is already in the network, read chapter @office-backup later.

## Sources {-}

1. Apple: Share photos and videos and keep them up to date with iCloud, retrieved on December 24, 2026, <https://support.apple.com/en-gb/guide/icloud/mm8b32f3ae27/icloud>
2. Google Photos Help: Delete photos and videos, <https://support.google.com/photos/answer/6128858?hl=en&co=GENIE.Platform%3DAndroid>, and Restore recently deleted photos and videos, <https://support.google.com/photos/answer/9343482?hl=en>, retrieved on December 24, 2026
3. BSI: Schritt für Schritt zur Datensicherung (backup step by step, in German), retrieved on December 24, 2026, <https://www.bsi.bund.de/DE/Themen/Verbraucherinnen-und-Verbraucher/Informationen-und-Empfehlungen/Cyber-Sicherheitsempfehlungen/Daten-sichern-verschluesseln-und-loeschen/Datensicherung-und-Datenverlust/Datensicherung-wie-geht-das/Datensicherung-Schritt-fuer-Schritt/datensicherung-schritt-fuer-schritt_node.html>
4. BSI: Back-up, doppelt gesichert hält besser (better to back up twice, in German), retrieved on December 24, 2026, <https://www.bsi.bund.de/DE/Themen/Verbraucherinnen-und-Verbraucher/Informationen-und-Empfehlungen/Cyber-Sicherheitsempfehlungen/Daten-sichern-verschluesseln-und-loeschen/Datensicherung-und-Datenverlust/Back-up-Doppelt-gesichert-haelt-besser/back-up-doppelt-gesichert-haelt-besser_node.html>
5. BSI: Daten endgültig löschen (deleting data for good, in German), retrieved on December 24, 2026, <https://www.bsi.bund.de/DE/Themen/Verbraucherinnen-und-Verbraucher/Informationen-und-Empfehlungen/Cyber-Sicherheitsempfehlungen/Daten-sichern-verschluesseln-und-loeschen/Daten-endgueltig-loeschen/daten-endgueltig-loeschen_node.html>
