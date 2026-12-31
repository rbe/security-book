# Kubernetes: Many Containers, One Cluster

Read Part A and step 3 of `../book.md` first.

- **Learning goal:** After this chapter you can decide whether you need Kubernetes, and in a small
  cluster you can define which service may call which, what a container may do and who operates
  the cluster.
- **Prerequisites:** Chapters @lab, @keys-and-certificates, @planning-firewalls and
  @hardening-servers. On the Proxmox host, you need another 4 GB of memory and 20 GB of space.

## Opening scene
The service provider runs the office website, the PDF service and the accounting program in one
cluster. From a shell in the container of the order form, one line reaches the PDF service.
Nobody made a mistake; nobody set anything.

## Outline and content
- A cluster for three programs
- What Kubernetes does
  Table of terms: cluster, node, pod, service, namespace, API server.
  - Do you need it?
    Not for three programs on one server. A minor version gets fixes for about 14 months.
- Four borders, and who draws them
  Network, identity, pod, API: means and factory state of each.
- A small cluster in the lab
  - Step 1: A network of its own
    VM `cluster` (217) alone on `vmbr60`, 10.10.60.10, without a way out. The gateway does not
    exist, but K3s needs a default route.
  - Step 2: Download while there is internet
    `ipset` first (K3s needs it for the rules), K3s with its image archive, one nginx image that plays all
    three services.
  - Step 3: Move and start
  - Step 4: Three services
    Print all of `services.yaml`, one object after the other: `pdf`, `accounting`, `webshop`.
- Who may reach whom?
  Measure, then print all of `rules.yaml`, one rule after the other: block all, allow DNS, allow the one way on both
  ends.
  - Accepted does not mean enforced
    It happened to us: without `ipset` K3s skipped the controller, accepted the rules and
    enforced nothing. Quote the log line, and say what to do when the reader sees it.
- Who is calling?
  Service mesh with Istio: `PeerAuthentication` STRICT and `AuthorizationPolicy`. Measured
  table with three callers. Who may create pods may also use another service account.
- What may a pod do?
  A valid pod that mounts the disk of the node. Pod Security Standards, the strict PDF service
  printed in two pieces: the pod, then its container.
- Who may operate the cluster?
  RBAC, `kubectl auth can-i`, the master key `k3s.yaml`, tokens in pods, Secrets are only
  Base64, ports 6443 and 10250.
  - What else belongs to it
    Images with a fixed version, three kinds of updates, logs sent out of the cluster, backup of the
    YAML files and of the data.
- Five questions for somebody else's cluster
  For readers whose provider runs the cluster.
- Exercise: From the open to the closed cluster

## Figures
- `four-borders.svg`: Four borders in a cluster: network, certificate, pod and API Caption: "Four
  borders in a cluster. Out of the box, none of them stands the way you need it."

## Exercise
In the lab, on a machine of its own. Every step is measured with a counter-check; at the end
the reader gives the default account too many rights and takes them away again.

- Part A: Building (60 minutes)
- Part B: Everybody talks to everybody (15 minutes)
- Part C: Rules (30 minutes)
- Part D: Confining (30 minutes)
- Part E: Rights (20 minutes)

## Take care
The examples ran with K3s 1.37.4 on one Debian 13 machine without internet, not on Proxmox, and
with Istio 1.32.2 in sidecar mode on Ubuntu 24.04. Say so. Extract the YAML from the chapter and run it again after every change. Show what a pod with
too many rights reaches only in the reader's own lab.

## Tests
- `lab.sh`: the installation of K3s without internet, all files of the chapter, who reaches whom
  before and after the rules, the levels of Pod Security, the roles of the exercise. Not covered:
  the service mesh with Istio, more than one computer, the commands on the Proxmox host.

## New terms
Kubernetes, cluster, pod, network policy, service mesh, service account, pod security standards,
role-based access control.

## Sources
- Kubernetes: Patch Releases, <https://kubernetes.io/releases/patch-releases/>
- K3s: Air-Gap Install, <https://docs.k3s.io/installation/airgap>, releases: <https://github.com/k3s-io/k3s/releases>
- Kubernetes: Network Policies, <https://kubernetes.io/docs/concepts/services-networking/network-policies/>
- Istio: Authorization Policy, <https://istio.io/latest/docs/reference/config/security/authorization-policy/>, and PeerAuthentication, <https://istio.io/docs/reference/config/security/peer_authentication>
- Istio: Ambient and Kubernetes NetworkPolicy, <https://istio.io/latest/docs/ambient/usage/networkpolicy/>
- Kubernetes: Pod Security Standards, <https://kubernetes.io/docs/concepts/security/pod-security-standards/>
