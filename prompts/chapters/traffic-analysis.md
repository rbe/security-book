# Analyzing Network Traffic

Read Part A and step 3 of `../book.md` first.

- **Learning goal:** After this chapter you can capture a connection, explain why it succeeds or
  fails, and recognize a port scan in the capture.
- **Prerequisites:** Chapters @permission, @nmap, @lab and @keys-and-certificates. You work only
  in the lab. Outside it, the rules from section @data-you-see-along-the-way apply.

## Opening scene
The project software has not loaded since Monday. The vendor blames the firewall, the
service provider the server, Jonas the cable. Ten seconds of capture settle it: the
server refuses at once, so an update had switched the service off.

## Outline and content
- Three opinions and one capture
- Where to measure
  A table and a figure of the measuring points; why the wrong point is the most common error in
  thinking.
- tcpdump: capturing on the command line
  The first call.
  - Filters you need all the time
  - Useful options
- Reading three connections
  The three side by side. nginx on `web`, from the template, serves one small page at port 80.
  - Case 1: The connection succeeds
  - Case 2: The service is missing
    Reset.
  - Case 3: Somebody discards the packet
    Silence: forwarding on `fw` switched off. The capture runs on `guest`, because nothing arrives on `web`.
  - Memory aid
- What an eavesdropper sees
  HTTP against HTTPS, with the same page. Say what has to be set up: the certificate from chapter
  @keys-and-certificates, the test server, the name in `/etc/hosts` and the certificate on `admin`.
- Wireshark: the same data, better sorted
  No way leads from the lab to your own computer, so in the lab `tshark` evaluates.
  - Two kinds of filters
    Capture filters against display filters.
  - Three functions to begin with
- Narrowing down a fault step by step
- What a scan looks like from the other side
  In a capture on `web`: one source, many ports, short time.
- Exercise: The comparison

## Figures
- `measuring-points.svg`: Three measuring points in the lab network and what is visible at each of
  them Caption: "The same connection attempt, three measuring points. Only the comparison shows
  where a packet gets lost."

## Exercise
Part B produces the three cases. Part C measures one of them at three points at once. Part E
watches a scan from both sides.

- Part A: Plain text and encrypted (30 minutes)
- Part B: Three patterns (20 minutes)
- Part C: The right measuring point (20 minutes)
- Part D: Surveying the lab (30 minutes)
- Part E: Both sides of a scan (20 minutes)

## Take care
Switch forwarding on `fw` on for this chapter and say how to switch it off again.
The rule set that OpenBSD ships answers for every address behind it, so `nmap -sn` reports all of
them. The hint for part D names the way out, `nmap -sn -PE`.

## Tests
- `lab.sh`: the three cases as they look in a capture, where the packet stops, what an eavesdropper
  sees with and without TLS, the inventory of the lab before there are rules, a scan seen from web.
  Not covered: Wireshark with its windows.

## New terms
packet, packet capture, capture filter, display filter, promiscuous mode, metadata.

## Sources
- tcpdump: manual and filter language, <https://www.tcpdump.org/manpages/>
- Wireshark User’s Guide, <https://www.wireshark.org/docs/wsug_html_chunked/>
