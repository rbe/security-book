# Where to Start?

**Learning goal:** After this chapter you know which five steps help an office network most that has grown over the years, you have proved for the first of them that it works, and you have a list for the weeks after that.

**Prerequisites:** none. If you have read part @part-1, you know the second factor and the callback already. For the exercise you need an office, a club or a household with data that matters, and one hour.

## Friday afternoon, one hour

A planning office in a German city, twelve people. Jonas draws buildings there, and because he once repaired the printer, he also looks after the IT. For that he has Friday afternoon, if no deadline gets in the way.

The network is as old as the office. Somebody bought the router, somebody else the server, and a company that no longer exists set up the backup. When Mira told them about the emergency card on her fridge (chapter @it-happened), the boss asked: "Do we actually have a card like that?" They do not.

Jonas has bought this book. It has a great many chapters, and he has one hour. He opens a sheet of paper and writes at the top: *What helps most if tomorrow is the day?*

The office is invented. It goes with you through the rest of the book, together with Jonas, Mira and the boss.

## A list by benefit per hour

Your network has been running for years, nobody planned it, and you are supposed to make it more secure on the side. Whoever works through all the chapters in order in this situation has reached the firewall rules by March and still has no backup. So this chapter comes first, and its list is sorted differently: by benefit per hour.

**Beforehand:** Get the assignment in writing, even in your own company. One sentence by mail is enough for the first week: "Jonas takes care of the security of our IT and may change settings and accounts for it." Whoever introduces a rule that bothers others needs somebody behind them. Later, the permission for tests (section @the-written-permission) and one signed page (section @one-page-for-the-boss-to-sign) take the place of this mail.

### The first week

| Day | What | Done when | Chapter |
|---|---|---|---|
| 1 | Bring back a file from the backup | the file can be opened, or you know that there is no backup | @office-backup |
| 2 | Separate a copy of the data from the network, on a USB disk if need be | the disk is in a cabinet in a different building | @office-backup |
| 3 | Second factor for mailboxes, the domain and all administrators | you can no longer sign in without it | @cryptography, @accounts-and-people, @office-cloud |
| 4 | Switch on automatic updates everywhere | the list of devices without automatic updates has been written | @your-computer, @workplaces |
| 5 | Have the callback rule signed, put up the emergency card | every number on the card has been called once | @office-email, @emergency |

Some words in the table are explained in the chapters beside them. For this week, half a sentence is enough:

- **Backup:** a copy of the data that survives when the original is gone. A file that comes back is the only proof that you have one.
- **Second factor:** something beside the password, such as a security key or a code on the phone. Chapter @one-password introduces it.
- **Domain:** the name of your office on the internet, behind the `@` of the mail address. Whoever has the account for it can redirect all your mail.
- **Administrator:** an account that may change everything on a device or in a service.
- **Callback rule:** before money goes to a new account, somebody calls back, at a number they already know.
- **Emergency card:** one page beside the network cabinet that says whom to call and which plug to pull.

There is no firewall rule in the table. After this week, the office survives a bad day, and that is worth more than any rule in the router.

### The first month

Now you find out what is there. A **port** is a numbered door through which a computer can be reached over the network. A **port forwarding** is a hole in the router that leads from the internet to such a door.

| Week | What | Done when | Chapter |
|---|---|---|---|
| 2 | Taking stock: all devices, all open ports, all accounts | there is a name for every line | @nmap, @accounts-and-people |
| 3 | Tidying up: accounts of people who have left, unknown port forwardings, administrator rights in everyday work | there is a reason for every exception that is left | @wifi, @workplaces, @accounts-and-people |
| 4 | Guests and devices without updates go into a network of their own | a test from the guest network no longer finds the office | @wifi |
| 5 | Write the list of risks and rate them with the management | three measures have been decided, with a date | @risks |

### The first three months

Now the larger things pay off, in this order: a NAS, a storage device in the network that fetches the data itself (chapter @office-backup), permissions on the shared drive (section @shared-drives-one-project-not-all), a copy of your own of the data in the cloud and shares in order (chapter @office-cloud), a separate area on the phones (section @phones-used-for-work), the firewall on every computer, which decides who may knock on its doors (chapter @host-firewalls). After that, the calendar from section @the-office-calendar begins.

If the office grows, if you get servers of your own or a customer demands evidence, part @part-3 goes on from there: with a firewall of your own and a network in several zones (chapter @planning-firewalls), and with alarms that reach a person (chapter @monitoring).

## So that nobody curses

- **One change at a time,** announced, with a way back. Never on a Friday.
- **First observe, then block.** Some settings can write down for two weeks what they *would* forbid, for example the rule for Office programs in section @windows-workplaces. That is how you find the accounting software that nobody mentioned. If a setting cannot do that, try it out on a single computer first.
- **What is done is what has been checked.** The third column in the tables is the actual list.
- **Write down what you are *not* doing,** and have the management approve it. A risk that is accepted on purpose is fine (section @four-ways-to-treat-a-risk). One that only you know about becomes yours when it matters.

## How to read on

After the first week, reading in order is fine again. The rest of part @part-2 has four steps:

1. **Understand** what you protect and what you may do. Three chapters come before any technology: chapters @risks, @permission and @data-protection. The law is that early because you may not even scan your own office without permission. All three need only something to write with. Then come the network, cryptography and the common attacks.
2. **See** what is in your network (chapter @nmap).
3. **Protect** it, from the router (chapter @wifi) to the cloud (chapter @office-cloud).
4. **Be ready** for the bad day (chapter @emergency). There you also find the calendar that keeps everything alive.

If a line in one of the tables above is burning, go straight to its chapter. Each one says at the beginning what you should know first.

## Exercise: One file, one copy

**Goal:** you know today whether there is a backup, and you have a sheet for the first week.

**Step 1: The expectation (5 minutes).** Choose a file that would really hurt to lose, and write down three things: where the copy of it should be, how old the copy may be at most, and how long it will take to get it back.

**Step 2: Get it back (30 minutes).** Bring the file back from the copy, into a new folder and not over the original. Open it. If somebody else knows how that works, let them show you, and write down each step.

**Step 3: Counter-check (5 minutes).** Create a new file, wait until the next backup should have run, and look for it in the copy tomorrow. If only the old file is there, the backup has stopped at some point, and nobody noticed.

**Step 4: The sheet (20 minutes).** Copy the table from section @a-list-by-benefit-per-hour, "The first week". Cross out what is already proved, not what somebody believes. Enter a date and a name for each line. If you have no backup at all, day 2 is today: copy the most important folder to a USB disk, unplug it, and take it to a different building.

<details>
<summary>Hints</summary>

**Step 1:** The most frequent answer to the first question is "the company has set that up". Then the next question is which company, and where the copy is.

**Step 2:** You have three possible results, and all three are useful. The file comes back: line 1 is done. It comes back too old: you know what the message "successful" is worth. There is no copy: you have found the most important task of the year in half an hour.

**Step 4:** The disk is a makeshift. It is not encrypted yet, so it belongs in a cabinet with a lock. Chapter @office-backup makes something better of it.

</details>

### How to check your solution

- The restored file opens, or it is written down that there is no backup.
- You have compared the time it took with your expectation.
- The file from step 3 is in the copy the next day.
- Every line of the sheet has a name, a date and something that can be checked.

## Summary

- In a network that has grown over the years, you begin with a restore, a copy that is off the network, a second factor and updates.
- The first week has no firewall rule. It makes sure that the office survives a bad day.
- What is done is what has been checked.
- One change at a time, announced and with a way back.
- A risk that is accepted belongs on paper, with the signature of the management.

### Review questions

1. Why is there not a single firewall rule in the first week?
2. The service provider says: "The backup runs every night." Why does Jonas ask for a file all the same?
3. Why does the second copy have to be off the network?
4. Jonas finds a program that nobody can explain. Why does he not delete it on Friday at 4 p.m.?

<details>
<summary>Answers</summary>

1. A rule may prevent an incident. A backup that has been tested and a second factor make sure that the office survives it, and they cost less time.
2. The message only says that a program ran. It may have copied an empty folder for months. A file that comes back proves the whole way.
3. Whatever is connected can be deleted or encrypted together with the original.
4. If something needs it, nobody will notice before Monday, and then Jonas has no time to look. First observe, then switch it off with a way back, on a day when somebody can complain.

</details>

### What comes next

Jonas brought a file back. It was from March. That settles what he does next Friday, and it raises a larger question: how do you decide what matters most, if not by the loudest complaint? Chapter @risks shows how to rate it, and it begins with an office that had bought a very good firewall.

## Sources {-}

This chapter puts the steps of the later chapters in an order. The sources are there. The order itself is our own judgment, not a rule from a standard.
