# Kubernetes: Many Containers, One Cluster

**Learning goal:** After this chapter you can decide whether you need Kubernetes, and in a small cluster you can define which service may call which, what a container may do and who operates the cluster.

**Prerequisites:** Chapters @lab, @keys-and-certificates, @planning-firewalls and @hardening-servers. On the Proxmox host, you need another 4 GB of memory and 20 GB of space.

> **Tested with:** The examples ran in December 2026 with K3s 1.37.4 in a cluster made of a single computer. That was a virtual test machine with Debian 13 and not the lab on Proxmox. The installation without internet ran there too. The example with Istio 1.32.2 ran in the mode with one proxy per pod, but on Ubuntu 24.04. The newer mode "ambient" is only taken from the documentation.

## A cluster for three programs

The new website of the planning office comes from a service provider, and it runs "in a Kubernetes cluster, the way it is done today". In the same cluster, the service provider has also put the service that creates the invoices as PDF files, and the accounting program too.

Jonas asks what happens if somebody takes over the order form of the website. "That is a separate container," says the service provider. Jonas asks to be shown. The service provider opens a shell in the container of the form, types one line, and the answer of the PDF service appears on the screen. They type it again. It stays that way.

Nobody has set anything up wrongly. It is just that nobody has set anything up.

## What Kubernetes does

You start a few containers by hand with Podman. With fifty on six computers, you no longer want to decide yourself which one runs where and who restarts it at night. **Kubernetes** takes this off your hands. In files, you describe the state you want, and it makes sure that this state comes about and stays.

| Term | Meaning |
|---|---|
| **Cluster** | all computers that Kubernetes manages together |
| **Node** | a computer in the cluster |
| **Pod** | one or more containers that run together and share an address |
| **Service** | a fixed name in front of changing pods |
| **Namespace** | a department in the cluster, with its own names, rights and rules |
| **API server** | the control center. Every command goes through it, yours too |

The namespace here has only the name in common with the network namespaces that the Linux kernel and the lab use.

### Do you need it?

For three programs on one server, no. There, Podman is enough, and systemd restarts the containers. Kubernetes pays off when many services run on several computers, when they are changed often, and when there are people who look after the cluster itself. A minor version gets fixes for about 14 months [1]. So you have to move on once a year, and whoever forgets that runs a control center with known vulnerabilities.

Often you do not have the choice at all, because a service provider or a product brings the cluster along. Then this chapter helps you to ask the right questions. They are at the end, in section @five-questions-for-somebody-elses-cluster.

## Four borders, and who draws them

![Four borders in a cluster: network, certificate, pod and API](../images/four-borders.svg)

*Figure: Four borders in a cluster. Out of the box, none of them stands the way you need it.*

| Question | Means | Out of the box |
|---|---|---|
| Who may reach whom over the network? | NetworkPolicy | everybody can reach everybody |
| Who is the caller really? | One certificate per service | is not checked |
| What may a container do on the node? | Pod Security Standards | almost everything |
| Who may operate the cluster? | Roles (RBAC) | only the administrator. What gets added later is what becomes dangerous |

The rest of the chapter goes through these four rows. It starts with a cluster on which you can try it out.

## A small cluster in the lab

**K3s** is a complete Kubernetes in a single file. For the lab, one computer is enough. It is control center and node at the same time.

### Step 1: A network of its own

Soon, services that are open on purpose will be running on the cluster. So it gets a bridge `vmbr60` of its own that nothing else hangs on, not even `fw`. Create it on the Proxmox host with the same lines as `vmbr30` in section @building-the-lab. Then create the machine from the template. At first it stays on `vmbr0`, because it has to download programs:

```console {on="Proxmox VE"}
# ifreload -a
# qm clone 900 217 --name cluster --full
# qm set 217 --memory 4096
# qm start 217
```

### Step 2: Download while there is internet

Sign in to `cluster` as `root`. First install `ipset`. K3s enforces its network rules with this program, and it says almost nothing if it is missing (section @who-may-reach-whom). The template already has it, then `apt` changes nothing:

```console {on="cluster, Debian 13"}
# apt update && apt install ipset
```

Now download K3s, the archive with its own containers and the checksums, and compare them. The current versions are on the page with the releases of K3s [2]:

```console {on="cluster, Debian 13, K3s"}
# mkdir k3s && cd k3s
# V=https://github.com/k3s-io/k3s/releases/download/v1.37.4%2Bk3s1
# wget $V/k3s $V/k3s-airgap-images-amd64.tar.zst $V/sha256sum-amd64.txt
# sha256sum -c --ignore-missing sha256sum-amd64.txt
# install -m 0755 k3s /usr/local/bin/k3s
# mkdir -p /var/lib/rancher/k3s/agent/images
# cp k3s-airgap-images-amd64.tar.zst /var/lib/rancher/k3s/agent/images/
```

For the exercise, you need one single image, an nginx that runs without administrator rights. It plays all three services:

```console {on="cluster, Debian 13, K3s"}
# podman pull docker.io/nginxinc/nginx-unprivileged:alpine
# podman save -o /var/lib/rancher/k3s/agent/images/web.tar \
    docker.io/nginxinc/nginx-unprivileged:alpine
```

Write the settings to `/etc/rancher/k3s/config.yaml`:

```yaml {on="cluster, Debian 13, K3s" file="/etc/rancher/k3s/config.yaml"}
write-kubeconfig-mode: "0600"
secrets-encryption: true
disable: [traefik, servicelb, metrics-server, local-storage]
```

The first line keeps the master key of the cluster secret, the second one encrypts stored passwords. Section @who-may-operate-the-cluster explains both. The third one leaves out what the exercise does not need.

The installation script now only sets up the service. Read it before you start it as `root`:

```console {on="cluster, Debian 13, K3s"}
# wget -O install.sh https://get.k3s.io
# less install.sh
# INSTALL_K3S_SKIP_DOWNLOAD=true INSTALL_K3S_SKIP_START=true sh install.sh
```

Create the files from the next sections now as well. As long as the machine hangs on `vmbr0`, you can conveniently copy them over from your computer by SSH.

### Step 3: Move and start

Enter the fixed address `10.10.60.10/24` and the gateway `10.10.60.1`, as in section @building-the-lab. The gateway does not exist. All the same, K3s needs a default route to determine its own address [2]. Shut down the machine and move it to the other bridge:

```console {on="Proxmox VE"}
# qm shutdown 217
# qm set 217 --net0 virtio,bridge=vmbr60
# qm start 217
```

From now on, you work at the console. After about a minute, the cluster is there:

```console {on="cluster, Debian 13, K3s"}
# kubectl get nodes
# kubectl get pods -A
```

The node must show `Ready` and the pod `coredns` the state `Running`. Take a snapshot.

### Step 4: Three services

The file `services.yaml` describes the namespace `services` with three pods and the service `pdf`. It begins with the namespace and the first pod:

```yaml {on="cluster, Debian 13, K3s" file="services.yaml"}
apiVersion: v1
kind: Namespace
metadata:
  name: services
---
apiVersion: v1
kind: Pod
metadata:
  name: pdf
  namespace: services
  labels: {app: pdf}
spec:
  containers:
  - name: web
    image: docker.io/nginxinc/nginx-unprivileged:alpine
```

The line `---` separates the objects. The service gives the pod a fixed name in the cluster. It finds the pod by its label `app: pdf`:

```yaml {on="cluster, Debian 13, K3s" file="services.yaml"}
---
apiVersion: v1
kind: Service
metadata:
  name: pdf
  namespace: services
spec:
  selector: {app: pdf}
  ports:
  - {port: 80, targetPort: 8080}
```

Accounting is a second pod with the same image. We need it only as a caller:

```yaml {on="cluster, Debian 13, K3s" file="services.yaml"}
---
apiVersion: v1
kind: Pod
metadata:
  name: accounting
  namespace: services
  labels: {app: accounting}
spec:
  containers:
  - name: web
    image: docker.io/nginxinc/nginx-unprivileged:alpine
```

The third pod differs only in its name and its label:

```yaml {on="cluster, Debian 13, K3s" file="services.yaml"}
---
apiVersion: v1
kind: Pod
metadata:
  name: webshop
  namespace: services
  labels: {app: webshop}
spec:
  containers:
  - name: web
    image: docker.io/nginxinc/nginx-unprivileged:alpine
```

`webshop` is the order form. In everyday life, you usually write a Deployment instead of single pods, which creates them again when needed. For security, this changes nothing.

```console {on="cluster, Debian 13, K3s"}
# kubectl apply -f services.yaml
# kubectl -n services get pods
```

## Who may reach whom?

Kubernetes promises that every pod reaches every other one directly. That is intended and makes operation simple. Measure it:

```console {on="cluster, Debian 13, K3s"}
# kubectl -n services exec accounting -- curl -sS -m 5 -o /dev/null -w '%{http_code}\n' http://pdf
200
# kubectl -n services exec webshop -- curl -sS -m 5 -o /dev/null -w '%{http_code}\n' http://pdf
200
```

A **NetworkPolicy** is the firewall rule of the cluster. It names no addresses, because they change all the time, but the tags of the pods, their labels. You know the way of thinking from chapter @planning-firewalls: first block everything, then permit things one by one. The file `rules.yaml` begins with the rule that blocks everything:

```yaml {on="cluster, Debian 13, K3s" file="rules.yaml"}
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: deny-all
  namespace: services
spec:
  podSelector: {}
  policyTypes: [Ingress, Egress]
```

`podSelector: {}` means all pods in the namespace. `deny-all` permits nothing and therefore blocks both directions, incoming (Ingress) and outgoing (Egress). The next rule permits asking for names again, for all pods:

```yaml {on="cluster, Debian 13, K3s" file="rules.yaml"}
---
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: resolve-names
  namespace: services
spec:
  podSelector: {}
  policyTypes: [Egress]
```

The destination is the name service of the cluster, in the namespace `kube-system`:

```yaml {on="cluster, Debian 13, K3s" file="rules.yaml"}
  egress:
  - to:
    - namespaceSelector:
        matchLabels: {kubernetes.io/metadata.name: kube-system}
      podSelector:
        matchLabels: {k8s-app: kube-dns}
    ports:
    - {protocol: UDP, port: 53}
    - {protocol: TCP, port: 53}
```

You always need `resolve-names`. Without it, no pod finds a name anymore, and everything looks broken. Now the permitted way, first at the receiver:

```yaml {on="cluster, Debian 13, K3s" file="rules.yaml"}
---
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: pdf-accepts-accounting
  namespace: services
spec:
  podSelector:
    matchLabels: {app: pdf}
  policyTypes: [Ingress]
  ingress:
  - from:
    - podSelector:
        matchLabels: {app: accounting}
    ports:
    - {protocol: TCP, port: 8080}
```

And once more at the sender:

```yaml {on="cluster, Debian 13, K3s" file="rules.yaml"}
---
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: accounting-calls-pdf
  namespace: services
spec:
  podSelector:
    matchLabels: {app: accounting}
  policyTypes: [Egress]
  egress:
  - to:
    - podSelector:
        matchLabels: {app: pdf}
    ports:
    - {protocol: TCP, port: 8080}
```

Three things apply to all of them:

- Several rules add up. There are only permissions and no order, unlike with pf.
- The permitted way is written down twice, once for the receiver and once for the sender. If one half is missing, it stays closed.
- The port is that of the container (8080) and not that of the service (80).

Load the file and give the cluster a few seconds to put the rules into effect:

```console {on="cluster, Debian 13, K3s"}
# kubectl apply -f rules.yaml
# kubectl -n services exec accounting -- curl -sS -m 5 -o /dev/null -w '%{http_code}\n' http://pdf
200
# kubectl -n services exec webshop -- curl -sS -m 5 http://pdf
curl: (7) Failed to connect to pdf:80 after 0 ms: Could not connect to server
```

### Accepted does not mean enforced

Kubernetes stores NetworkPolicies, but it does not enforce them itself. The network software of the cluster does that. If it cannot, the cluster accepts the rules all the same without an error message, and **nothing happens** [3].

This is exactly what happened to us while writing this chapter. Both services went on getting their 200, `kubectl get networkpolicy` showed all four rules. A helper program was missing on the test machine, and the reason was just one line in the log of K3s:

```text {on="cluster, Debian 13, K3s"}
level=warning msg="Skipping network policy controller start, ipset unavailable: ipset utility not found"
```

If `webshop` still gets its 200 after the rules, look for this line and test whether the program is there:

```console {on="cluster, Debian 13, K3s"}
# journalctl -u k3s | grep -i ipset
# ipset --version
```

If it is missing, shut the machine down, put it back on `vmbr0`, install `ipset`, move it to `vmbr60` again and start it. The rules are still stored, and K3s enforces them after the start. But believe only the measurement, with a counter-check: `webshop` must fail, and `accounting` must succeed.

Two more limits: the rules do not log what they block [3]. And they apply to pods. The node itself is still protected by its host firewall (chapter @hardening-servers).

## Who is calling?

A NetworkPolicy trusts the labels. But a label is only text. A typing error or a wrongly copied `app: accounting` opens the way. Besides, the connection is not encrypted, and the PDF service does not learn who is calling.

It gets better with the method from section @which-service-may-call-which: one certificate per service and a list of who may call. With thirty services, nobody issues those by hand anymore. A **service mesh** takes over. It puts a small proxy in front of every pod, which fetches the certificates, renews them all the time and checks both sides. The program in the pod does not notice.

For this, every service gets a **service account** of its own, entered in the pod with `serviceAccountName: accounting`. The certificate is issued to this name. With Istio, a widespread mesh, the list looks like this [4]:

```yaml {on="Kubernetes, Istio" file="mesh.yaml"}
apiVersion: security.istio.io/v1
kind: PeerAuthentication
metadata:
  name: only-with-certificate
  namespace: mesh
spec:
  mtls:
    mode: STRICT
```

`STRICT` refuses every connection without a certificate. The second object says who may call the PDF service:

```yaml {on="Kubernetes, Istio" file="mesh.yaml"}
---
apiVersion: security.istio.io/v1
kind: AuthorizationPolicy
metadata:
  name: pdf-only-accounting
  namespace: mesh
spec:
  selector:
    matchLabels:
      app: pdf
  action: ALLOW
  rules:
  - from:
    - source:
        principals: ["cluster.local/ns/mesh/sa/accounting"]
```

Measured with the same three services and a fourth pod outside the mesh:

| Caller | without the two rules | with both |
|---|---|---|
| `accounting` | 200 | 200 |
| `webshop` | **200** | 403, `RBAC: access denied` |
| Pod without mesh | **200** | connection breaks off |

The middle column is the trap: the mesh is running, there are certificates everywhere, and still everybody may do everything. Only `STRICT` demands the certificate, and only the `AuthorizationPolicy` asks the question of who may.

- If several services run under the same service account, they are the same caller for the mesh. If nothing is specified, all pods of a namespace use the account `default`.
- Whoever may create pods in the namespace can also give them somebody else's service account. So the mesh does not help against a disloyal or hijacked administrator. Separate services that different people look after into namespaces of their own.
- Newer installations manage without a proxy per pod (ambient). Their traffic runs over port 15008. NetworkPolicies must permit this port, otherwise they lock out the mesh [5].
- The mesh itself is software with vulnerabilities and updates, and it has access to every connection.

For three services, a mesh is too much. There, nginx with the list from chapter @keys-and-certificates is enough.

## What may a pod do?

A container shares the kernel with its node (chapter @lab). How tight it is depends on what it is started with. The following file `too-much.yaml` is valid, and a cluster without further rules runs it:

```yaml {on="cluster, Debian 13, K3s" file="too-much.yaml"}
apiVersion: v1
kind: Pod
metadata:
  name: too-much
spec:
  containers:
  - name: web
    image: docker.io/nginxinc/nginx-unprivileged:alpine
    securityContext: {runAsUser: 0}
    volumeMounts:
    - {name: host, mountPath: /host}
  volumes:
  - name: host
    hostPath: {path: /}
```

The pod gets the whole hard disk of the node as the folder `/host` and runs as `root`. In it are the password file of the node and the credentials of the administrator. So whoever may create pods in the cluster is administrator of the node, and shortly afterwards of the whole cluster. No vulnerability is needed for that.

The **Pod Security Standards** describe three levels [6]:

| Level | Meaning |
|---|---|
| `privileged` | no restriction |
| `baseline` | blocks the known ways to becoming administrator, such as the folder of the node |
| `restricted` | additionally demands that the pod restricts itself |

You switch on a level with a label on the namespace:

```console {on="cluster, Debian 13, K3s"}
# kubectl label namespace services pod-security.kubernetes.io/enforce=restricted
# kubectl -n services apply -f too-much.yaml
Error from server (Forbidden): ... violates PodSecurity "restricted:latest": ...
```

The message lists every violation one by one and reads like a to-do list. Pods that are already running stay. Kubernetes only gives a warning, and they fail only at the next start. So check with `warn` instead of `enforce` beforehand what would be affected.

This is what the PDF service looks like when it passes the strictest level. The file is called `pdf-strict.yaml`:

```yaml {on="cluster, Debian 13, K3s" file="pdf-strict.yaml"}
apiVersion: v1
kind: Pod
metadata:
  name: pdf
  namespace: services
  labels: {app: pdf}
spec:
  automountServiceAccountToken: false
  securityContext:
    runAsNonRoot: true
    seccompProfile: {type: RuntimeDefault}
```

These settings apply to the whole pod. The others belong to the container:

```yaml {on="cluster, Debian 13, K3s" file="pdf-strict.yaml"}
  containers:
  - name: web
    image: docker.io/nginxinc/nginx-unprivileged:alpine
    securityContext:
      allowPrivilegeEscalation: false
      readOnlyRootFilesystem: true
      capabilities: {drop: [ALL]}
    resources:
      limits: {memory: 128Mi, cpu: 500m}
    volumeMounts:
    - {name: tmp, mountPath: /tmp}
  volumes:
  - name: tmp
    emptyDir: {}
```

Three entries go beyond `restricted`. `readOnlyRootFilesystem` takes away the space where an intruder could put something. `limits` prevents one service from starving all the others. `automountServiceAccountToken: false` keeps the credentials out of the pod that the next section is about.

## Who may operate the cluster?

Every command goes to the API server on port 6443. It checks who you are, and then, through **roles** (role-based access control, RBAC), what you may do. A role lists permissions, a binding gives them to a person or a service account:

```console {on="cluster, Debian 13, K3s"}
# kubectl -n services create serviceaccount jonas
# kubectl -n services create role reader --verb=get,list --resource=pods,pods/log
# kubectl -n services create rolebinding jonas-reads --role=reader --serviceaccount=services:jonas
```

For a person, you use an account from the central login in real operation. The service account is here only because the lab has no central login. You ask the cluster itself whether the role is right:

```console {on="cluster, Debian 13, K3s"}
# kubectl -n services auth can-i list pods --as=system:serviceaccount:services:jonas
yes
# kubectl -n services auth can-i get secrets --as=system:serviceaccount:services:jonas
no
# kubectl -n kube-system auth can-i get pods --as=system:serviceaccount:services:jonas
no
```

You pay special attention to four things:

- **The master key.** `/etc/rancher/k3s/k3s.yaml` contains the credentials of the administrator. Whoever reads the file has everything. It does not belong in a project directory or in an email.
- **Pods have credentials too.** Kubernetes puts an identity token of its service account into the folder `/var/run/secrets` of every pod. Out of the box, it may do almost nothing. But many guides give the account `default` the role `cluster-admin`, "so that it works". After that, every vulnerability in any program is a vulnerability in the whole cluster.
- **A Secret is only rewritten.** Kubernetes stores passwords as a **Secret**. What `kubectl get secret -o yaml` shows is Base64 and so can be read by everybody who may retrieve it. `secrets-encryption` protects the database on the hard disk and its backups. It does not help against somebody with the right role. And whoever may create pods in a namespace can also have every Secret in it handed to them.
- **The ports.** 6443 and 10250 on the node belong only to the administration. In the rule matrix from chapter @planning-firewalls, the cluster is a zone of its own.

### What else belongs to it

- **Images.** Take them from known sources and set a fixed version or, better, the fingerprint (`image: ...@sha256:...`). A tag like `alpine` points to something else tomorrow. There is more about this in chapter @owasp under A03.
- **Updates.** There are three kinds: Kubernetes, the operating system of the nodes and your images. The last ones are easily forgotten, because a running container looks healthy.
- **Logs.** Send them out of the cluster (chapter @monitoring). Otherwise a pod's messages disappear together with it.
- **Backup.** Keep the YAML files in version control, without Secrets. With them, you rebuild a cluster. The data of the applications needs a backup of its own (chapter @server-backup).

## Five questions for somebody else's cluster

If somebody runs it for you, you ask these questions and have the answers *shown* to you:

1. Does the program that can be reached from the internet reach a service that it does not need? Ask for the measurement with a counter-check.
2. Which level of the Pod Security Standards applies in which namespace?
3. Who has the role `cluster-admin`? `kubectl get clusterrolebindings -o wide` shows it.
4. Which version is running, until when does it get updates, and when was the last one?
5. Do you share the cluster with other customers? A namespace separates colleagues from each other, for strangers it is a weak border.

## Exercise: From the open to the closed cluster

**Goal:** Only accounting reaches the PDF service, no pod gets at the node, and you can prove both.

**Part A: Building (60 minutes).** Build the cluster as described in section @a-small-cluster-in-the-lab. Finally, check that `cluster` reaches nothing outside: `ping -c 3 10.10.10.1` must fail.

**Part B: Everybody talks to everybody (15 minutes).** Start the three services and measure from `accounting` and `webshop`. Also note the output of `kubectl -n services exec webshop -- ls /var/run/secrets/kubernetes.io/serviceaccount`. What is there?

**Part C: Rules (30 minutes).** Load `rules.yaml` and repeat the measurement. Then delete only the rule `accounting-calls-pdf` with `kubectl -n services delete networkpolicy accounting-calls-pdf`. Predict beforehand what will happen. Restore it.

**Part D: Confining (30 minutes).** First try `too-much.yaml` in the namespace `default` and use `kubectl exec too-much -- ls /host/etc/rancher/k3s` to see what is there. Delete the pod. Then switch on the level `restricted` in `services` and try it there once more. Finally, replace the PDF service with the strict version:

```console {on="cluster, Debian 13, K3s"}
# kubectl -n services delete pod pdf
# kubectl apply -f pdf-strict.yaml
```

Repeat the measurement from Part C and try to create a file with `kubectl -n services exec pdf -- touch /x`.

**Part E: Rights (20 minutes).** Create `jonas` with the role `reader` and ask the three questions from section @who-may-operate-the-cluster. After that, ask what the identity token of the pods may do: `kubectl -n services auth can-i list secrets --as=system:serviceaccount:services:default`. As in many guides, give the account the role `cluster-admin` and ask once more:

```console {on="cluster, Debian 13, K3s"}
# kubectl create clusterrolebinding convenient --clusterrole=cluster-admin \
    --serviceaccount=services:default
# kubectl delete clusterrolebinding convenient
```

The second line takes it away again. After that, shut down `cluster` or roll the machine back.

<details>
<summary>Hints</summary>

**Part B:** Both get 200. In the folder are `ca.crt`, `namespace` and `token`. The token is the identity token of the service account `default`.

**Part C:** With all rules, `accounting` gets 200, `webshop` no connection. Without `accounting-calls-pdf`, accounting fails too: the receiver would accept it, but it may no longer go out. If `webshop` gets an answer in spite of the rules, look in the log: `journalctl -u k3s | grep -i 'network policy'`.

**Part D:** `k3s.yaml`, the master key, is in the folder. In `services`, the cluster refuses the pod. Among other things, the message names `hostPath` and `runAsUser=0`. The strict PDF service still answers with 200, and `touch` reports `Read-only file system`.

**Part E:** Before the binding, the answer is `no`, afterwards `yes`. From this moment on, an intruder in `webshop` could read all passwords in the cluster with the token from Part B, if the network lets them reach the API server.

</details>

### How to check your solution

- The measurements before and after the rules stand side by side with a date, each with a counter-check.
- `too-much` does not run in `services`.
- You can say which of the four borders stops a pod with a wrong label and which do not.
- `kubectl get clusterrolebinding convenient` reports `NotFound`.

## Summary

- Kubernetes pays off with many services on several computers and needs somebody to maintain it.
- Out of the box, every pod reaches every other one. Begin with `deny-all` and permit things one by one.
- A NetworkPolicy can be accepted and have no effect. Only the measurement counts.
- Labels are text. With certificates per service and a list of permitted names, the receiver knows who is calling.
- Whoever may create pods without restriction is administrator of the node. Set the level `restricted`.
- The account `default` gets no rights, and `cluster-admin` has a short list of names.

### Review questions

1. After loading `deny-all`, every program reports that it cannot find any names. What is missing?
2. Why is it not enough that `kubectl get networkpolicy` shows all rules?
3. A colleague may create pods but not read Secrets. Why is this separation full of holes?
4. A service mesh is running in a cluster. The operator says: "Everything is encrypted, so only those who should have access do." What do you ask?

<details>
<summary>Answers</summary>

1. A permission for port 53 to the name server of the cluster, over UDP and TCP.
2. The cluster stores rules even if its network software does not enforce them.
3. The colleague can create a pod that mounts the Secret, and read it there.
4. Whether a list defines which service may call which, and whether connections without a certificate are refused. Encryption alone answers neither.

</details>

### New terms

Kubernetes, cluster, pod, network policy, service mesh, service account, pod security standards, role-based access control. Short explanations are in the glossary (chapter @glossary).

### What comes next

The four borders surround a service. Whether the service itself hands a stranger the wrong invoice, none of them can see. Chapter @owasp looks inside the application.

## Sources {-}

1. Kubernetes: Patch Releases, <https://kubernetes.io/releases/patch-releases/>
2. K3s: Air-Gap Install, <https://docs.k3s.io/installation/airgap>, releases: <https://github.com/k3s-io/k3s/releases>
3. Kubernetes: Network Policies, <https://kubernetes.io/docs/concepts/services-networking/network-policies/>
4. Istio: Authorization Policy, <https://istio.io/latest/docs/reference/config/security/authorization-policy/>, and PeerAuthentication, <https://istio.io/docs/reference/config/security/peer_authentication>
5. Istio: Ambient and Kubernetes NetworkPolicy, <https://istio.io/latest/docs/ambient/usage/networkpolicy/>
6. Kubernetes: Pod Security Standards, <https://kubernetes.io/docs/concepts/security/pod-security-standards/>
