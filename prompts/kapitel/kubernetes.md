# Kubernetes: viele Container, ein Cluster

Read Part A and step 3 of `../buch.md` first.

- **Learning goal:** Nach diesem Kapitel kannst du entscheiden, ob du Kubernetes brauchst, und
  in einem kleinen Cluster festlegen, welcher Dienst welchen rufen darf, was ein Container darf
  und wer den Cluster bedient.
- **Prerequisites:** Kapitel @labor, @schluessel-und-zertifikate, @firewalls-planen und
  @systeme-haerten. Du brauchst auf dem Proxmox-Host weitere 4 GB Arbeitsspeicher und 20 GB
  Platz.

## Opening scene
The service provider runs the office website, the PDF service and the accounting program in one
cluster. From a shell in the container of the order form, one line reaches the PDF service.
Nobody made a mistake; nobody set anything.

## Outline and content
- Ein Cluster für drei Programme
- Was Kubernetes tut
  Table of terms: cluster, node, pod, service, namespace, API server.
  - Brauchst du das?
    Not for three programs on one server. A minor version gets fixes for about 14 months.
- Vier Grenzen, und wer sie zieht
  Network, identity, pod, API: means and factory state of each.
- Ein kleiner Cluster im Labor
  - Schritt 1: Ein Netz für sich allein
    VM `cluster` (217) alone on `vmbr60`, 10.10.60.10, without a way out. The gateway does not
    exist, but K3s needs a default route.
  - Schritt 2: Laden, solange es Internet gibt
    K3s with its image archive, one nginx image that plays all three services.
  - Schritt 3: Umziehen und starten
  - Schritt 4: Drei Dienste
    Print `dienste.yaml` in full: `pdf`, `buchhaltung`, `webshop`.
- Wer darf wen erreichen?
  Measure, then print `regeln.yaml` in full: block all, allow DNS, allow the one way on both
  ends.
  - Angenommen heißt nicht durchgesetzt
    It happened to us: without `ipset` K3s skipped the controller, accepted the rules and
    enforced nothing. Quote the log line.
- Wer ist der Anrufer?
  Service mesh with Istio: `PeerAuthentication` STRICT and `AuthorizationPolicy`. Measured
  table with three callers. Who may create pods may also use another service account.
- Was darf ein Pod?
  A valid pod that mounts the disk of the node. Pod Security Standards, the strict PDF service
  printed in full.
- Wer darf den Cluster bedienen?
  RBAC, `kubectl auth can-i`, the master key `k3s.yaml`, tokens in pods, Secrets are only
  Base64, ports 6443 and 10250.
  - Was sonst noch dazugehört
- Fünf Fragen an einen fremden Cluster
  For readers whose provider runs the cluster.
- Übung: Vom offenen zum geschlossenen Cluster

## Figures
- `vier-grenzen.svg`: Vier Grenzen in einem Cluster: Netz, Zertifikat, Pod und API. Caption:
  „Vier Grenzen in einem Cluster. Ab Werk steht keine von ihnen so, wie du sie brauchst.“

## Exercise
In the lab, on a machine of its own. Every step is measured with a counter-check; at the end
the reader gives the default account too many rights and takes them away again.

- Teil A: Bauen (60 Minuten)
- Teil B: Alle reden mit allen (15 Minuten)
- Teil C: Regeln (30 Minuten)
- Teil D: Einsperren (30 Minuten)
- Teil E: Rechte (20 Minuten)

## Take care
The examples ran with K3s 1.37.4 on one Ubuntu machine, with Istio 1.32.2 in sidecar mode. The
installation without internet follows the K3s manual and was not played through on Proxmox. Say
so. Extract the YAML from the chapter and run it again after every change. Show what a pod with
too many rights reaches only in the reader's own lab.

## Tests
- `lab.sh`: the installation of K3s without internet, all files of the chapter, who reaches whom
  before and after the rules, the levels of Pod Security, the roles of the exercise. Not covered:
  the service mesh with Istio, more than one computer, the commands on the Proxmox host.

## New terms
Kubernetes, Cluster (cluster), Pod (pod), NetworkPolicy (network policy), Service Mesh (service
mesh), Dienstkonto (service account), Pod Security Standards (pod security standards),
Rollenbasierte Zugriffskontrolle (role-based access control, RBAC).

## Sources
- Kubernetes: Patch Releases, <https://kubernetes.io/releases/patch-releases/>
- K3s: Air-Gap Install, <https://docs.k3s.io/installation/airgap>, Veröffentlichungen: <https://github.com/k3s-io/k3s/releases>
- Kubernetes: Network Policies, <https://kubernetes.io/docs/concepts/services-networking/network-policies/>
- Istio: Authorization Policy, <https://istio.io/latest/docs/reference/config/security/authorization-policy/>, und PeerAuthentication, <https://istio.io/docs/reference/config/security/peer_authentication>
- Istio: Ambient and Kubernetes NetworkPolicy, <https://istio.io/latest/docs/ambient/usage/networkpolicy/>
- Kubernetes: Pod Security Standards, <https://kubernetes.io/docs/concepts/security/pod-security-standards/>
