# Rented Servers in the Cloud

Read Part A and step 3 of `../book.md` first.

- **Learning goal:** After this chapter you can order a server from a cloud provider in such a way
  that it is hardened at its very first start, coordinate the provider's firewall with your own,
  and protect the account on which everything depends.
- **Prerequisites:** Chapters @keys-and-certificates, @planning-firewalls and @hardening-servers.
  Chapter @office-cloud deals with ready-made cloud services such as mailboxes and file storage.
  The exercise runs in the lab, you do not need an account with a provider.

## Opening scene
A server for a 3D model is ordered in four minutes. The button for deleting it takes no longer,
and it hangs on the password set in a hurry.

## Outline and content
- Four minutes to a server
- What is different from your own rack?
  From the operating system upwards the reader is responsible alone.
- The account is the new server room
  Six measures for the account.
- In front of the server and on it: the firewalls
  What each one sees. Read the default. Private networks are often not filtered.
- Born hardened: cloud-init
  The complete user data file, in five pieces. SSH only from the office's fixed address (placeholder). The way out
  is closed except for updates (`root` and `_apt`), name resolution and time. No secrets in it. Check with
  `cloud-init schema`.
- The address that knows everything
  Metadata service, SSRF, IMDSv2, only `root` may ask. Containers are forwarded and need the rule a second time.
- What is often left open
  Object storage, databases, forgotten servers, DNS entries, snapshots.
- Exercise: A server that sets itself up

## Figures
- `provider-firewall.svg`: The internet comes through two firewalls, the second server in the
  private network only through one, and the account stands above everything Caption: "One firewall
  sees the traffic from outside, the other also that from the neighbor. The account can switch off
  both."

## Exercise
In the lab, without an account at a provider: `rental` (240) at `vmbr0` sets itself up with
cloud-init and the source NoCloud. A small web server plays the metadata service.

- Part A: The matrix (20 minutes)
- Part B: Ordering (30 minutes)
- Part C: Proving (20 minutes)
- Part D: The metadata service (20 minutes)
- Part E: Born again (15 minutes)

## Take care
Hetzner and AWS are examples from their documentation, no recommendation. Ready-made services
stay in chapter @office-cloud. The file in the exercise must equal the printed one.

## Tests
- `debian.sh`: cloud-init accepts the file for the first start and finds a mistyped name, the
  firewall in it loads, only port 22 is open and only for the office, the way out is closed except for
  updates, names and time, and neither other users nor containers reach the metadata service. Not
  covered: a real first start (cloud-init needs systemd for it), a cloud provider.

## New terms
cloud-init, metadata service.

## Sources
- Hetzner: Generating an API token, <https://docs.hetzner.com/cloud/api/getting-started/generating-api-token>
- Hetzner: Cloud Firewalls, FAQ, <https://docs.hetzner.com/cloud/firewalls/faq/>
- AWS: Create a security group for your VPC, <https://docs.aws.amazon.com/vpc/latest/userguide/creating-security-groups.html>
- cloud-init: Security Hardening, <https://docs.cloud-init.io/en/26.1/explanation/hardening.html>
- AWS: Defense in depth against open firewalls, reverse proxies, and SSRF vulnerabilities, <https://aws.amazon.com/blogs/security/defense-in-depth-open-firewalls-reverse-proxies-ssrf-vulnerabilities-ec2-instance-metadata-service/>
- AWS: Use the Instance Metadata Service to access instance metadata, <https://docs.aws.amazon.com/AWSEC2/latest/UserGuide/configuring-instance-metadata-service.html>
