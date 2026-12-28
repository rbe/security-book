# Gemietete Server in der Cloud

Read Part A and step 3 of `../buch.md` first.

- **Learning goal:** Nach diesem Kapitel kannst du einen Server bei einem Cloud-Anbieter so
  bestellen, dass er schon beim ersten Start gehärtet ist, die Firewall des Anbieters und die
  eigene aufeinander abstimmen und das Konto schützen, an dem alles hängt.
- **Prerequisites:** Kapitel @schluessel-und-zertifikate, @firewalls-planen, @systeme-haerten
  und @fremde-eingaben. Fertige Cloud-Dienste wie Postfächer und Dateiablage behandelt Kapitel
  @buero-cloud. Die Übung läuft im Labor, ein Konto bei einem Anbieter brauchst du nicht.

## Opening scene
A server for a 3D model is ordered in four minutes. The button for deleting it takes no longer,
and it hangs on the password set in a hurry.

## Outline and content
- Vier Minuten bis zum Server
- Was ist anders als im eigenen Schrank?
  From the operating system upwards the reader is responsible alone.
- Das Konto ist der neue Serverraum
  Six measures for the account.
- Vor dem Server und auf dem Server: die Firewalls
  What each one sees. Read the default. Private networks are often not filtered.
- Geboren gehärtet: cloud-init
  The user data file printed whole. No secrets in it. Check with `cloud-init schema`.
- Die Adresse, die alles weiß
  Metadata service, SSRF, IMDSv2, only `root` may ask.
- Was gern offen steht
  Object storage, databases, forgotten servers, DNS entries, snapshots.
- Übung: Ein Server, der sich selbst einrichtet

## Figures
- `firewall-des-anbieters.svg`: Das Internet kommt durch zwei Firewalls, der zweite Server im privaten
  Netz nur durch eine, und das Konto steht über allem. Caption: „Die eine Firewall sieht den
  Verkehr von außen, die andere auch den vom Nachbarn. Das Konto kann beide abschalten.“

## Exercise
In the lab, without an account at a provider: `miete` (240) at `vmbr0` sets itself up with
cloud-init and the source NoCloud. A small web server plays the metadata service.

- Teil A: Die Matrix (20 Minuten)
- Teil B: Bestellen (30 Minuten)
- Teil C: Nachweisen (20 Minuten)
- Teil D: Der Metadatendienst (20 Minuten)
- Teil E: Neu geboren (15 Minuten)

## Take care
Hetzner and AWS are examples from their documentation, no recommendation. Ready-made services
stay in chapter @buero-cloud. The file in the exercise must equal the printed one.

## Tests
- `debian.sh`: cloud-init accepts the file for the first start and finds a mistyped name, the
  firewall in it loads, only port 22 is open, and only root reaches the metadata service. Not
  covered: a real first start (cloud-init needs systemd for it), a cloud provider.

## New terms
cloud-init, Metadatendienst (metadata service).

## Sources
- Hetzner: Generating an API token, <https://docs.hetzner.com/cloud/api/getting-started/generating-api-token>
- Hetzner: Cloud Firewalls, FAQ, <https://docs.hetzner.com/cloud/firewalls/faq/>
- AWS: Create a security group for your VPC, <https://docs.aws.amazon.com/vpc/latest/userguide/creating-security-groups.html>
- cloud-init: Security Hardening, <https://docs.cloud-init.io/en/26.1/explanation/hardening.html>
- AWS: Defense in depth against open firewalls, reverse proxies, and SSRF vulnerabilities, <https://aws.amazon.com/blogs/security/defense-in-depth-open-firewalls-reverse-proxies-ssrf-vulnerabilities-ec2-instance-metadata-service/>
- AWS: Instance-Metadaten-Services für den Zugriff auf Instance-Metadaten verwenden, <https://docs.aws.amazon.com/de_de/AWSEC2/latest/UserGuide/configuring-instance-metadata-service.html>
