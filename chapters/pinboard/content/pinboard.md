# The Password on the Pinboard

**Learning goal:** After this chapter you can set up your Wi-Fi so that visitors reach the internet but not your devices. And you can prove it with two phones.

**Prerequisites:** none. You need a router that you are allowed to change, and a good hour. If you rent a room or share an apartment, talk to the others first.

> **Tested with:** The steps follow the advice of the Federal Office for Information Security (BSI) and the instructions for the FRITZ!Box, a router that is common in Germany, retrieved on December 24, 2026. For this chapter they were not tried on a real router. The menus of your device may have other names.

## The knitting pattern

On Monday morning there is a knitting pattern in the printer of the planning office. Cable stitch, size small, four pages. Mira asks around. Nobody knits.

Jonas, who looks after the technology on the side, finds out in the afternoon. In the meeting room, a piece of paper hangs on the pinboard: the name of the Wi-Fi and below it the password, the same one for six years. Clients have copied it, and so have the people who came to repair things. The former intern knows it, and at Christmas somebody gave it to the neighbor for a new tablet. On Sunday, the tablet was looking for a printer and found one.

Everybody laughs until Mira asks: "What else did it find?" In the same network are the computer of the accounting department and the drive with all the projects.

In the evening, Mira stands in her own kitchen in front of the refrigerator. There is a piece of paper there too.

## What such a password opens

The **router** is the box that connects your home to the internet. Mostly it stands in the hallway and blinks. It also creates the **Wi-Fi**, the wireless network in which your devices meet.

*Meet* is meant literally. Whoever has the password is standing in your hallway. For visitors who only want to look something up quickly, that is quite a lot of trust.

| With your Wi-Fi password, somebody can | This they still cannot do |
|---|---|
| go on the internet over your line | open your bank account |
| find the printer, the TV and the speakers, and often use them too | read your mail |
| get at shared photos and folders if they have no password of their own | use your locked phone |
| bring in an infected device without knowing it | |

The last row on the left does not even need bad intentions. Your sister is trustworthy. Her old notebook, which has had no update for three years, perhaps is not.

By the way, such a wireless network also goes through the wall. The neighbor does not even have to ring the bell.

**Try it:** Count the people you have given your password to in the last few years. Begin with everybody who came to repair something. Mira gets to eleven and then stops.

## Two passwords that people mix up

Two passwords belong to your router. Both are often on the same sticker on the back, and that does not make it any easier.

| | Wi-Fi password | Router password |
|---|---|---|
| What for? | Letting devices into the wireless network | Changing the settings of the router |
| Compare it to | The key to the front door | The key to the fuse box |
| Who needs it? | everybody who lives with you | you and one other person |

Use different passwords for the two. Otherwise everybody who may use the Wi-Fi can also change the locks.

### How to get to the settings

The sticker or the manual gives an address, often something like `192.168.178.1` or `fritz.box`. At home, type it into the browser, at the top in the address bar and not into a search. A page appears that asks for the router password. You are now *in* the router and not yet on the internet. As long as you save nothing, you can look around without any danger.

You set four things there. Search the menus for the words in the right-hand column:

| No. | What | Why | Search for |
|--|-------|-----------|------|
| 1 | **A router password of your own** | Some routers leave the factory with `admin` or `1234`. Everybody who looks for these passwords knows them [1] | password, administration |
| 2 | **Automatic updates** | A router has mistakes too, and nobody tells you when one is found | firmware, update, system |
| 3 | **Encryption WPA2 or WPA3** | Both protect the radio traffic against listeners. If your router can do neither, the BSI recommends a new one [2] | Wi-Fi, WLAN, security |
| 4 | **Turn off access from outside** if you do not use it | One door less to the street | remote access, port sharing |

**WPA2** and **WPA3** (Wi-Fi Protected Access) are the names of the methods. That is all you need to know about them here, just so that you recognize them. If you can choose both together, take that. Then older devices can still get in.

> **Tip:** Put the new router password into your password manager right away (chapter @one-password). Perhaps you will not need it again for two years, and then it will be on an evening when the internet is not working.

### And the Wi-Fi password itself?

Here, length counts. The BSI recommends at least 20 characters with no connection between them [1]. Many routers already come with one like that. Then it is good, as long as it has not been hanging on the refrigerator for six years.

A new password means that every device needs to be given it once, including the printer, the scale and the speaker in the bathroom. That is a nuisance, and so everybody puts it off. With the next section, you will have to do it only once more.

## A network of its own for visitors

Almost every newer router can create two Wi-Fi networks at the same time. One is your **home network**. The other is called the **guest network**, in the menu often *guest access*. It leads to the internet and nowhere else.

![From the home network, paths lead to your own devices and to the internet, from the guest network only to the internet](../images/two-networks.svg)

*Figure: One router, two networks. Visitors reach the internet, but not your printer.*

This is how you set it up [3]:

1. Open the settings of the router as in section @two-passwords-that-people-mix-up.
2. Under *Wi-Fi* or *WLAN*, look for *guest access* or *guest network* and turn it on.
3. Give it a name by which you recognize it, but which does not tell who lives here. "Guests of the Krause family, 2nd floor left" is friendly, but too much.
4. Set a long password of its own. It must not be the one of the home network.
5. Choose WPA2 or WPA3 here too. At home, you do not need a guest network *without* a password, often called a "hotspot".
6. If you find a setting like "Devices may communicate with each other", leave it off [4]. Your guests do not have to find each other in the printer.

### What belongs where?

| Device | Network | Reason |
|---|---|---|
| Your phones, computers, tablets | Home network | They should print and store photos |
| Printer, drive with photos | Home network | Only your devices may reach them |
| Visitors, babysitter, repair people | Guest network | They only want to go on the internet |
| Robot vacuum, sockets, doorbell | A network of their own or the guest network | They often get few updates and do not need your photos |
| TV | It depends | If it shows pictures from the drive, it has to be in the home network, otherwise not |

There is a catch with the smart devices. If you put them in the guest network, they are in there together with the visitors. So the BSI advises using a guest network with such devices *only* for them, and not passing on the password [5]. Some routers can create a third network for them. If yours cannot, decide what comes more often, visitors or vacuum cleaners. If you do not want to decide, at least turn on the automatic updates of the devices.

Try it with a single device first. Some household devices can be controlled only when your phone is in the same network.

## Sharing without a pinboard

Nobody likes dictating twenty random characters across the coffee table. There are easier ways:

- **QR code** (quick response code). Many routers and phones display one for the guest network. The visitor points the camera at it and is in.
- **From phone to phone.** Newer phones can pass a Wi-Fi network on to another one nearby, if both have the same operating system [3]. Make sure that you are in the *guest network* when you do it. Otherwise you are giving away the key to the front door again.
- **A piece of paper in the drawer** that you take out when somebody asks.

And the piece of paper on the wall? The BSI advises against displaying login data anywhere, even that for guests [3]. Jonas puts one up in the meeting room all the same, with the guest network, and where it cannot be seen from the window. Once a year he changes the password and the paper. It is a compromise, and he can afford it: whoever copies the password now gets the internet and nothing else.

> **Remember:** The password of the home network is for those who live with you. Everybody else gets the one of the guest network.

## In other people's networks

On the road, *you* are the guest: in a café, in a hotel, on a train. You do not know who runs the Wi-Fi and who else is in it. The name proves nothing either, because anybody can call their own network "Hotel Wi-Fi" [6].

Four habits are enough for everyday life:

1. **For the bank and for shopping, use the mobile network.** Turn off the Wi-Fi on your phone for a moment. The BSI advises that it is best not to do anything confidential over somebody else's Wi-Fi at all [1].
2. **Look for `https://` at the beginning of the address.** Then what you read and type on this site is encrypted.
3. **If the browser warns you about the site, stop.** Do not click the warning away, even if the train is about to go into a tunnel.
4. **Forget other people's networks again.** In the Wi-Fi settings this is called *Forget network* or *Forget this network*. Otherwise your phone will connect by itself the next time, even to a stranger's network that only has the same name.

## Exercise: The proof with two phones

You know that the guest network is turned on. You do not know yet whether it really separates anything. That is what you test now.

**Step 1: Set it up (30 minutes).** Set the four things from section @two-passwords-that-people-mix-up and set up the guest network from section @a-network-of-its-own-for-visitors.

**Step 2: Predict (2 minutes).** Put two phones side by side, yours in the home network and a second one in the guest network. On the second one, turn off mobile data and Bluetooth, or it will cheat: it would get past your Wi-Fi to the internet or to the speaker. Cover the two right-hand columns of the table and write down what you expect.

**Step 3: Test (10 minutes).**

| No. | Attempt | in the home network | in the guest network |
|--|------------|-----|-----|
| 1 | Open a website that you have not visited today | works | works |
| 2 | Print a photo: is your printer offered? | yes | no |
| 3 | Type the address of your router into the browser | sign-in page | preferably nothing |

If you have no printer on the Wi-Fi, use a speaker or a TV from your *home network* for attempt 2 and try to play something on it.

**Step 4: Tidy up (30 minutes, on a quiet evening).** Give the home network a new password if more people know it than live with you. First write down all the devices that will need it. Then take the piece of paper off the refrigerator.

<details>
<summary>Hints</summary>

**Attempt 1** is the counter-check. If the second phone did not reach the internet at all, attempt 2 would fail as well, and you would have proved nothing.

**Attempt 2:** If the phone in the *guest network* offers the printer, first check whether it really is in the guest network. Then check whether the printer itself is connected there by mistake. Some printers also create a small wireless network of their own, in the menu often called *Wi-Fi Direct*. Turn it off if you do not need it. If the phone in the *home network* does not offer the printer either, the printer is probably off or in another network.

**Attempt 3:** With some routers, the sign-in page also appears in the guest network. Look for a setting against it. If there is none, only the router password protects you there. Then it has to be especially good.

</details>

### How to check your solution

- The phone in the guest network reaches the internet but does not find your printer.
- You get into the settings with the new router password, and it is in the password manager.
- You can say who knows the password of the home network, and the list is short.

## Summary

- Whoever has your Wi-Fi password is standing in your hallway.
- The router password and the Wi-Fi password are two different keys.
- Long, WPA2 or WPA3, updates automatic.
- Visitors go into the guest network. The home network is for those who live with you.
- On the road: banking over the mobile network, take warnings seriously, forget other people's networks again.
- Two phones and a printer prove whether it is right.

### Review questions

1. Your aunt is visiting, and you trust her completely. Why does she get the password of the guest network all the same?
2. You change the password of the Wi-Fi. Can somebody who tries `admin` still change the settings of your router after that?
3. On the train, a Wi-Fi network has the same name as that of the railroad. Is it the railroad's?
4. The guest network is running, and a website loads over it. Does that prove that it separates?

<details>
<summary>Answers</summary>

1. You trust your aunt, but you do not know her phone. If there is something harmful on it, it stays separated from your devices in the guest network.
2. Yes, if the router password is still `admin` and they are in your Wi-Fi. You have changed only the key to the front door.
3. You do not know. Anybody can choose any name.
4. No. All it proves is that the way to the internet works. Only attempt 2 shows whether the way to your printer is blocked.

</details>

### New terms

router, Wi-Fi, home network, guest network. Short explanations are in the glossary (chapter @glossary).

### What comes next

Mira has thrown her piece of paper away. Meanwhile the family has sent more photos for the empty years, and there are over a thousand by now. Everybody wants to see them. So Mira sends a link around, because that is even quicker than dictating a password.

If you want to know how Jonas solves this in the office with many devices, read chapter @wifi later.

## Sources {-}

1. BSI: Sicherheitstipps für privates und öffentliches WLAN (private and public Wi-Fi, in German), retrieved on December 24, 2026, <https://www.bsi.bund.de/DE/Themen/Verbraucherinnen-und-Verbraucher/Informationen-und-Empfehlungen/Cyber-Sicherheitsempfehlungen/Router-WLAN-VPN/Sicherheitstipps-fuer-privates-und-oeffentliches-WLAN/sicherheitstipps-fuer-privates-und-oeffentliches-wlan_node.html>
2. BSI: Wegweiser kompakt, 8 Tipps für ein sicheres Heimnetzwerk (eight tips for a secure home network, in German), September 18, 2023, <https://www.bsi.bund.de/SharedDocs/Downloads/DE/BSI/Publikationen/Broschueren/Wegweiser_Checklisten_Flyer/Wegweiser_kompakt_Router_einrichten.pdf?__blob=publicationFile>
3. BSI: Schritt für Schritt zum Gäste-WLAN (guest Wi-Fi step by step, in German), retrieved on December 24, 2026, <https://www.bsi.bund.de/DE/Themen/Verbraucherinnen-und-Verbraucher/Informationen-und-Empfehlungen/Cyber-Sicherheitsempfehlungen/Router-WLAN-VPN/Schritt-fuer-Schritt-zum-Gaeste-WLAN/Schritt-fuer-Schritt-zum-Gaeste-WLAN_node.html>
4. FRITZ!: WLAN-Gastzugang in FRITZ!Box einrichten (setting up guest access, in German), knowledge base document 294, <https://fritz.com/apps/knowledge-base/FRITZ-Box-7590/294_WLAN-Gastzugang-in-FRITZ-Box-einrichten?market=de-de>
5. BSI: Smarthome, den Wohnraum sicher vernetzen (smart home, in German), retrieved on December 24, 2026, <https://www.bsi.bund.de/DE/Themen/Verbraucherinnen-und-Verbraucher/Informationen-und-Empfehlungen/Internet-der-Dinge-Smart-leben/Smart-Home/smart-home_node.html>
6. Verbraucherzentrale (German consumer advice center): Öffentliche WLAN-Netze sicher nutzen (using public Wi-Fi safely, in German), as of January 26, 2026, <https://www.verbraucherzentrale.de/wissen/digitale-welt/datenschutz/oeffentliche-wlannetze-sicher-nutzen-darauf-sollten-sie-achten-19264>
