# Analyzing Network Traffic

**Learning goal:** After this chapter you can capture a connection, explain why it succeeds or fails, and recognize a port scan in the capture.

**Prerequisites:** Chapters @permission, @nmap, @lab and @keys-and-certificates. You work only in the lab. Outside it, the rules from section @data-you-see-along-the-way apply.

> **Tested with:** The captures in this chapter come from a replica of the lab network with Debian 13, where Linux machines stand for all computers, `fw` too. Technical extras such as the options of TCP are left out. The three cases, the comparison of HTTP and HTTPS and the scan were repeated with OpenBSD 8.0 as `fw` and showed the same. The windows of Wireshark were not tried out.

## Three opinions and one capture

Since Monday, the project software in the planning office no longer loads. The vendor says it is the firewall. The service provider for the firewall says it is the server. Jonas suspects the cable. Two days go by like this.

On Wednesday, Jonas captures for ten seconds what the workplace computer sends. He sees: the computer asks for a connection, and the server refuses at once. So the packet arrives, which rules out the cable and the firewall. On the server, nobody is waiting at the right port anymore. An update had switched off the service. Five minutes later, everything is running again.

A **packet capture** ends discussions because it shows what really travels over the line. In this chapter you learn to make one and to read it. In chapter @running-pf you use it to look for errors in firewall rules, in chapter @monitoring for traces of attacks.

## Where to measure

Before the first command, there is something to think about: *at which place* does the traffic I want to see pass by at all? A wrong measuring point is the most frequent reason for wrong conclusions.

![Three measuring points in the lab network and what is visible at each of them](../images/measuring-points.svg)

*Figure: The same connection attempt, three measuring points. Only the comparison shows where a packet gets lost.*

In a modern network, a switch sends every packet only to the port it is meant for. So on your computer you see your own traffic and calls to everybody (broadcast), but not the conversations of the neighbors. **Promiscuous mode** does not change this either. In this mode, the network card accepts everything that arrives at it, even if it is addressed to others. But it cannot accept what the switch does not deliver. The only one who gets other people's traffic is somebody who redirects it to themselves, as with ARP spoofing (section @attacks-on-the-path).

| Measuring point | You see | Well suited for |
|---|---|---|
| On the client | What it sends and what reaches it | "Does an answer come back?" |
| On the firewall, per interface | All traffic between the networks | "Does it arrive, does it leave again?" |
| On the server | What really reaches it | "Is it the network or the service?" |
| At a mirror port of the switch (also called SPAN) | A copy of the traffic of other ports | Permanent monitoring, chapter @monitoring |

The diagnosis comes from the comparison. If the request leaves the client and appears on the inner side of the firewall, but not on the outer side, the firewall has discarded it.

> **Careful:** Chapter @permission also belongs to the question of where you *may* measure. The traffic of everybody passes by on a firewall. Limit the capture to the addresses and ports it is about.

## tcpdump: capturing on the command line

`tcpdump` exists on Linux, macOS and OpenBSD. It needs administrator rights. The basic form:

```console {on="Debian 13"}
# tcpdump -ni ens18 'tcp port 80'
```

- `-i ens18` chooses the interface. On `fw` they are called `vio0`, `vio1` and `vio2`.
- `-n` keeps `tcpdump` from translating addresses into names. Without this option, the measuring itself creates DNS traffic.
- The expression in quotation marks is the **capture filter**.

You stop it with Ctrl+C.

### Filters you need all the time

| Filter | Meaning |
|---|---|
| `host 10.10.30.10` | Everything from and to this address |
| `src host 10.10.20.10` | Only from this address |
| `net 10.10.20.0/24` | Everything from and to this network |
| `tcp port 443` | TCP at this port |
| `udp port 53` | DNS requests |
| `icmp` | `ping`, among other things |
| `not port 22` | Everything except SSH |

You can combine them with `and`, `or` and `not`. You need the last filter if you yourself are on the measuring computer through SSH. Otherwise you record your own display, which creates new packets, which are displayed again.

### Useful options

| Option | Effect |
|---|---|
| `-c 20` | Stop after 20 packets |
| `-w file.pcap` | Write to a file instead of displaying |
| `-r file.pcap` | Read from a file |
| `-s 96` | Keep only the first 96 bytes of each packet, that is, almost only headers |
| `-A` | Show the content as text |
| `-e` | Show the hardware addresses too |

The option `-s` is data protection in practice: for finding most faults, the headers are enough.

## Reading three connections

For anything to flow between the lab networks at all, `fw` must forward packets. Switch this on temporarily for this chapter. On `fw` as `root`:

```console {on="fw, OpenBSD 8.0"}
# sysctl net.inet.ip.forwarding=1
net.inet.ip.forwarding: 0 -> 1
```

After a restart, the setting is gone again. The traffic is not controlled yet, that follows in chapter @setting-up-pf.

`web` needs a web server that you can listen to. nginx is in the template, only switched off. Give it a small page and start it:

```console {on="web, Debian 13, nginx"}
# echo '<h1>Secret project list</h1>' > /var/www/html/projects.html
# systemctl start nginx
```

You need two windows: one on `web` for the capture, one on `admin` for the attempt. In the first one runs `tcpdump -ni ens18 'host 10.10.10.10 and not port 22'`.

### Case 1: The connection succeeds

```console {on="admin, Debian 13"}
$ curl -s http://10.10.30.10/projects.html
```

This is what the whole request looks like (shortened):

```text {on="web, Debian 13"}
12:31:02.101426 IP 10.10.10.10.45292 > 10.10.30.10.80: Flags [S], seq 2064008250, win 64240, length 0
12:31:02.101432 IP 10.10.30.10.80 > 10.10.10.10.45292: Flags [S.], seq 2070270317, ack 2064008251, length 0
12:31:02.101440 IP 10.10.10.10.45292 > 10.10.30.10.80: Flags [.], ack 1, length 0
12:31:02.101474 IP 10.10.10.10.45292 > 10.10.30.10.80: Flags [P.], seq 1:89, ack 1, length 88: HTTP: GET ...
12:31:02.101476 IP 10.10.30.10.80 > 10.10.10.10.45292: Flags [.], ack 89, length 0
12:31:02.103423 IP 10.10.30.10.80 > 10.10.10.10.45292: Flags [P.], seq 1:259, ack 89, length 258: HTTP: ...
...
12:31:02.103547 IP 10.10.10.10.45292 > 10.10.30.10.80: Flags [F.], seq 89, ack 259, length 0
12:31:02.103578 IP 10.10.30.10.80 > 10.10.10.10.45292: Flags [F.], seq 259, ack 90, length 0
```

Every line names the time, the sender with port, the recipient with port and then the **flags**. The letters in them tell the story:

| Sign | Name | Meaning |
|---|---|---|
| `S` | SYN | I would like a connection |
| `.` | ACK | I confirm |
| `P` | PSH | Here comes data |
| `F` | FIN | I am finished |
| `R` | RST | Abort or refusal |

The first three lines are the TCP handshake from chapter @network-and-command-line: `[S]`, `[S.]`, `[.]`. Line four carries the request with 88 bytes, line six the answer. At the end, both sides say goodbye.

The port `45292` on the side of the client is chosen at random and different for every connection. So it is of no use for rules and filters. Go by the port of the server.

### Case 2: The service is missing

```console {on="admin, Debian 13"}
$ curl http://10.10.30.10:8080/
```

The capture on `web` shows two packets:

```text {on="web, Debian 13"}
15:03:23.070440 IP 10.10.10.10.54210 > 10.10.30.10.8080: Flags [S], seq 1628658832, length 0
15:03:23.070504 IP 10.10.30.10.8080 > 10.10.10.10.54210: Flags [R.], seq 0, ack 1628658833, length 0
```

One question, one refusal, after less than one ten-thousandth of a second. This is the case from section @three-opinions-and-one-capture. The computer is alive, the service is not.

### Case 3: Somebody discards the packet

A firewall that silently drops packets creates this pattern. There is none in the lab yet, but `fw` does the same when it does not forward. Switch forwarding off for a moment with `sysctl net.inet.ip.forwarding=0`, and let `guest` ask for the page with `curl -m 5 http://10.10.30.10/projects.html`. This time, the capture runs on `guest` itself:

```text {on="guest, Debian 13"}
12:31:08.123968 IP 10.10.20.10.43334 > 10.10.30.10.80: Flags [S], seq 1764836592, length 0
12:31:09.143305 IP 10.10.20.10.43334 > 10.10.30.10.80: Flags [S], seq 1764836592, length 0
12:31:10.167311 IP 10.10.20.10.43334 > 10.10.30.10.80: Flags [S], seq 1764836592, length 0
```

Three times the same question, about one second apart, no answer. You recognize that it is the same question by the same number after `seq`. Either somebody discards the request, or the *answer* does not find its way back. A second capture on the server shows which of the two it is. If the request arrives there, look for the fault on the way back. Here, nothing arrives on `web`. Afterwards, switch forwarding on again.

### Memory aid

| You see | Likely cause | Next step |
|---|---|---|
| Only `[S]`, several times | Firewall or missing route | Measure at the next station |
| `[S]`, then `[R.]` | No service at the port | `ss -tulpn` on the server |
| Handshake, then silence | The service hangs, or large packets get lost | Look at the log of the service |
| Handshake, data, then `[R]` | One side aborts | Check which side sends the `R` |
| Nothing at all | Wrong interface, wrong filter, or nothing is being sent | Leave out the filter, counter-check with `ping` |

An empty capture is no proof that there is no traffic. Do the counter-check: send something that you *would have to* see.

## What an eavesdropper sees

Now you can see for yourself what chapter @cryptography was talking about. Capture the request for the project list once more on `web`, this time including its content:

```console {on="web, Debian 13"}
# tcpdump -A -ni ens18 'tcp port 80'
```

In the output, request and answer are there for anybody to read:

```text {on="web, Debian 13"}
GET /projects.html HTTP/1.1
Host: 10.10.30.10
...
<h1>Secret project list</h1>
```

For the comparison, the same page has to come over HTTPS. You need the certificate `certificate.pem` and its key from Part B of the exercise in chapter @keys-and-certificates. If you have rolled `web` back since then, create them again. Start the test server from a folder of its own, because with `-WWW` it hands out every file in its folder, and the key must not be one of them:

```console {on="web, Debian 13, OpenSSL"}
$ mkdir page && cp /var/www/html/projects.html page && cd page
$ openssl s_server -accept 8443 -key ../key.pem -cert ../certificate.pem -WWW
```

`admin` has to know the name and trust the certificate. So fetch the certificate, enter the name, and then ask for the page:

```console {on="admin, Debian 13"}
$ scp 10.10.30.10:certificate.pem .
# echo '10.10.30.10 web.lab.example' >> /etc/hosts
$ curl --cacert certificate.pem https://web.lab.example:8443/projects.html
```

Repeat the last line while `tcpdump -ni ens18 -w tls.pcap 'tcp port 8443'` runs on `web`. In the capture there are only unreadable characters. A search for the word "Secret" finds nothing. You are still not entirely invisible. The program `tshark` takes the capture apart (shortened):

```console {on="web, Debian 13"}
$ tshark -r tls.pcap -Y tls
    4   0.001660  10.10.10.10 → 10.10.30.10  TLSv1.2 1641 Client Hello (SNI=web.lab.example)
    6   0.002442  10.10.30.10 → 10.10.10.10  TLSv1.3 1957 Server Hello, Change Cipher Spec, Application Data, ...
    9   0.003139  10.10.10.10 → 10.10.30.10  TLSv1.3 185 Application Data
   10   0.003175  10.10.30.10 → 10.10.10.10  TLSv1.3 321 Application Data
```

Line 4 names the website in plain text after `SNI` (section @tls-how-does-the-browser-know-who-it-is-talking-to). The size and the time of the packets stay visible as well.

| | HTTP | HTTPS |
|---|---|---|
| Addresses involved and time | visible | visible |
| Name of the website | visible | usually visible |
| Exact page, forms, passwords | visible | hidden |
| Amount of data | visible | roughly visible |

These details *about* a connection are called **metadata**. For data protection they are sensitive, for defense they are valuable: monitoring tools recognize a lot from them alone, without knowing the content.

## Wireshark: the same data, better sorted

With longer captures, you lose track in the text output. **Wireshark** shows the same data in a graphical interface and runs on Linux, Windows and macOS. This division of labor has proven itself:

1. Record on the server or the firewall with `tcpdump -w`.
2. Copy the file to your own computer, for example with `scp`.
3. Evaluate it there in Wireshark and delete it afterwards.

This way the server needs no graphical interface. That is also safer: Wireshark takes hundreds of protocols apart, and in so much program code, bugs keep being found. So open captures from other people with an up-to-date version and never as an administrator.

In the lab, step 2 does not work, and that is intended: no way leads from the lab to your own computer. There you evaluate the captures with `tshark` on `admin`. If you want to see Wireshark in the lab, install it on `office` (section @building-the-lab) while that machine still hangs on `vmbr0`.

### Two kinds of filters

Almost everybody stumbles here once. The **capture filter** decides *before* the recording what is stored. The **display filter** hides *after* the recording what does not interest you right now. Each has its own way of writing [1, 2]:

| Purpose | Capture filter (`tcpdump`) | Display filter (Wireshark, `tshark -Y`) |
|---|---|---|
| One computer | `host 10.10.30.10` | `ip.addr == 10.10.30.10` |
| One TCP port | `tcp port 443` | `tcp.port == 443` |
| Only connection requests | `tcp[tcpflags] == tcp-syn` | `tcp.flags.syn == 1 && tcp.flags.ack == 0` |
| Refused connections | `tcp[tcpflags] & tcp-rst != 0` | `tcp.flags.reset == 1` |
| Repeated packets | not possible | `tcp.analysis.retransmission` |
| DNS | `port 53` | `dns` |

No display filter brings back what the capture filter left out. When in doubt, record a little more and hide it afterwards, as far as the amount of data and data protection allow.

### Three functions to begin with

- **Following a conversation:** right-click a packet, then "Follow" and "TCP Stream". You see the whole conversation in one piece.
- **Endpoints and conversations:** in the "Statistics" menu, "Endpoints" and "Conversations" show who spoke with whom and how much. This is the fastest way to find something conspicuous in a large capture.
- **Expert information:** in the "Analyze" menu, Wireshark collects what seems odd to the program itself.

## Narrowing down a fault step by step

The single parts turn into a procedure:

1. **Write down the claim.** "`admin` cannot reach the application on `web` at port 3000."
2. **Measure the client.** Does an `[S]` leave the computer? If not, it is the name, the route or the program.
3. **Look at the answer.** `[R.]` means check the service. Silence means keep measuring.
4. **Measure the firewall,** first at the interface to the client, then at the one to the server.
5. **Measure the server.** Does the request arrive? Does it answer? Where to?
6. **Change and repeat,** always only one thing at a time.

At every step, note the time, the place and the result. For this, the clocks of the computers involved must agree, otherwise the capture of one does not match the log of the other.

## What a scan looks like from the other side

In chapter @nmap you did the scanning. Now you change roles. Switch on forwarding on `fw`, and on `web` capture only the incoming connection requests:

```console {on="web, Debian 13"}
# tcpdump -ni ens18 'tcp[tcpflags] & (tcp-syn|tcp-ack) == tcp-syn'
```

Then scan from `admin` with `nmap -F 10.10.30.10`. On `web` this appears:

```text {on="web, Debian 13"}
15:06:25.596167 IP 10.10.10.10.40896 > 10.10.30.10.554: Flags [S], win 1024, length 0
15:06:25.596180 IP 10.10.10.10.40896 > 10.10.30.10.445: Flags [S], win 1024, length 0
15:06:25.596182 IP 10.10.10.10.40896 > 10.10.30.10.110: Flags [S], win 1024, length 0
15:06:25.596184 IP 10.10.10.10.40896 > 10.10.30.10.53: Flags [S], win 1024, length 0
```

In our replica with nmap 7.94, about 100 requests arrived like this within fractions of a second. Three signs give away the scan:

1. **One source, many ports, very short time.** No person and no ordinary program behaves like that.
2. **Always the same source port,** here `40896`. Normal connections use a new one every time.
3. **An unusual window size.** `win 1024` is typical of the SYN scan of nmap, normal connections usually begin with much larger values.

Sign 1 is the most reliable, because the others are easy to change. But it has a weakness: whoever scans slowly, say one port per minute, is not noticed by it. In chapter @monitoring you build an alarm rule from it and make this trade-off yourself.

And what do you do about scans from the internet? Little, because they are part of the background noise. Make sure that they find nothing, and put your energy into what is really open.

## Exercise: The comparison

**Part A: Plain text and encrypted (30 minutes).** From `admin`, fetch Juice Shop over HTTP at port 3000 and the page from section @what-an-eavesdropper-sees over HTTPS at port 8443. The test server must be running for that. Capture both into separate files:

```console {on="web, Debian 13"}
# tcpdump -ni ens18 -w http.pcap 'host 10.10.30.10 and tcp port 3000'
# tcpdump -ni ens18 -w https.pcap 'host 10.10.30.10 and tcp port 8443'
```

Answer for each file: which addresses speak with each other? Which page was fetched? Which software does the server name? For which of the three questions does the encryption make the difference?

**Part B: Three patterns (20 minutes).** Create the three cases from section @reading-three-connections and save one capture for each. For case 3, you switch off forwarding on `fw` again:

```console {on="fw, OpenBSD 8.0"}
# sysctl net.inet.ip.forwarding=0
```

**Part C: The right measuring point (20 minutes).** Measure the third case at the same time on `admin`, on `fw` at `vio0` and at `vio2`. At which places does the packet turn up? What follows from that?

**Part D: Surveying the lab (30 minutes).** Switch forwarding on `fw` on again. From `admin`, draw up an asset inventory of all three lab networks, as you did with your own network in chapter @nmap. Compare the result for `web` with the list from chapter @lab that you made *on* the machine with `ss`.

**Part E: Both sides of a scan (20 minutes).** On `web`, run the capture from section @what-a-scan-looks-like-from-the-other-side while you scan from `admin`. Use the filter `host 10.10.10.10` for this, so that you see the answers as well. Mark one request to an open port and one to a closed port, and the answers to them. Repeat the scan with `-sT`. What is different now?

<details>
<summary>Hints</summary>

**Part A:** You see the addresses in both cases. The page and the software are readable only in the HTTP capture. In the HTTPS capture, `tshark -r https.pcap -Y tls.handshake.extensions_server_name` finds the name at most, and even that only if you called up the page by its name and not by the IP address.

**Part C:** The packet appears on `admin` and on `fw` at `vio0`, but not at `vio2`. It arrived at the firewall and stayed there. That clears the client, the cable and the server.

**Part D:** You can expect six addresses: `fw` three times (`.1` in each), and `admin`, `guest` and `web`. If `nmap -sn` reports *every* address in the guest network and in the DMZ as present, `fw` answered: the ruleset that OpenBSD ships with rejects packets that do not fit on behalf of the target, and nmap takes the refusal for a sign of life. With `nmap -sn -PE` it asks only by ping, and the list is right. SSH is open on all Debian machines, and port 3000 as well on `web`. SSH is also open on `fw`, and from *every* network, including the guest network. This is a finding that you fix in chapter @setting-up-pf. Services on `web` that listen only on `127.0.0.1` are shown by `ss` but not by nmap.

**Part E:** With the SYN scan, the `[S.]` from `web` is followed by an `[R]` from `admin`, and the connection is aborted. With `-sT` the handshake is completed, and only then is it closed. Also, the source ports now change.

</details>

### How to check your solution

- For every case there is a file in which the flags show the pattern.
- You can explain why two measuring points would not have been enough in Part C.
- For one open and one closed port, you can show the request and the answer of a scan in the capture.
- On `web`, nginx is switched off again with `systemctl stop nginx`, and the test server has ended.
- The captures are deleted after the exercise. In the lab that would not be necessary, but it is a good habit.

## Summary

- First think about where the traffic passes by, then measure.
- `tcpdump` records, Wireshark and `tshark` evaluate.
- The flags tell what happened: `[S]`, `[S.]`, `[.]` means succeeded, `[S]`, `[R.]` means refused, repeated `[S]` means no answer.
- An empty capture proves nothing without a counter-check.
- HTTPS hides content, but not who speaks with whom.
- A scan leaves clear traces: one source, many ports, short time.
- Record as little as possible and delete it once the matter is settled.

### Review questions

1. Why do you not see the traffic between two colleagues on your computer, although everybody is on the same switch?
2. You filter with `tcp port 80` and see nothing. Name three possible reasons.
3. Why is the name of the website in the capture although it was fetched over HTTPS?
4. The `[S]` arrives at the server, and the server answers with `[S.]`. The client repeats its `[S]` all the same. Where do you look?

<details>
<summary>Answers</summary>

1. The switch passes packets on only to the port of the recipient.
2. The wrong interface, the service uses a different port, the page is loaded over HTTPS, or nothing at all is being sent right now.
3. The client names it before the encryption begins, so that the server can choose the matching certificate.
4. On the way back from the server to the client: the route of the server, a firewall in this direction, or a second router that gets the answer.

</details>

### New terms

packet, packet capture, capture filter, display filter, promiscuous mode, metadata. Short explanations are in the glossary (chapter @glossary).

### What comes next

You can now measure what can be reached in a network and what really travels over it. In chapter @planning-firewalls you define what *should* be reachable. The difference between the two is the work of a firewall.

## Sources {-}

1. tcpdump: manual and filter language, <https://www.tcpdump.org/manpages/>
2. Wireshark User’s Guide, <https://www.wireshark.org/docs/wsug_html_chunked/>
