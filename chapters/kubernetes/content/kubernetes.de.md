# Kubernetes: viele Container, ein Cluster

**Lernziel:** Nach diesem Kapitel kannst du entscheiden, ob du Kubernetes brauchst, und in einem kleinen Cluster festlegen, welcher Dienst welchen rufen darf, was ein Container darf und wer den Cluster bedient.

**Voraussetzungen:** Kapitel @lab, @keys-and-certificates, @planning-firewalls und @hardening-servers. Du brauchst auf dem Proxmox-Host weitere 4 GB Arbeitsspeicher und 20 GB Platz.

> **Zum Stand:** Die Beispiele liefen im Dezember 2026 mit K3s 1.37.4 in einem Cluster aus einem einzigen Rechner. Das war eine virtuelle Testmaschine mit Debian 13 und nicht das Labor auf Proxmox. Auch die Installation ohne Internet lief dort. Das Beispiel mit Istio 1.32.2 lief in der Betriebsart mit einem Proxy je Pod, allerdings unter Ubuntu 24.04. Die neuere Betriebsart „Ambient“ ist nur nachgelesen.

## Ein Cluster für drei Programme {#a-cluster-for-three-programs}

Die neue Website des Planungsbüros kommt von einem Dienstleister, und sie läuft „in einem Kubernetes-Cluster, wie man das heute macht“. Im selben Cluster hat der Dienstleister gleich den Dienst untergebracht, der die Rechnungen als PDF erzeugt, und dazu das Programm der Buchhaltung.

Jonas fragt, was passiert, wenn jemand das Bestellformular der Website übernimmt. „Das ist ein eigener Container“, sagt der Dienstleister. Jonas lässt es sich zeigen. Der Dienstleister öffnet eine Shell im Container des Formulars, tippt eine Zeile, und auf dem Bildschirm steht die Antwort des PDF-Dienstes. Er tippt sie noch einmal. Es bleibt dabei.

Niemand hat etwas falsch eingestellt. Es hat nur niemand etwas eingestellt.

## Was Kubernetes tut {#what-kubernetes-does}

Ein paar Container startest du mit Podman von Hand. Bei fünfzig auf sechs Rechnern willst du nicht mehr selbst entscheiden, welcher wo läuft und wer ihn nachts neu startet. **Kubernetes** nimmt dir das ab. Du beschreibst in Dateien den gewünschten Zustand, und es sorgt dafür, dass er eintritt und bleibt.

| Begriff | Bedeutung |
|---|---|
| **Cluster** (cluster) | alle Rechner, die Kubernetes gemeinsam verwaltet |
| **Knoten** (node) | ein Rechner im Cluster |
| **Pod** (pod) | ein oder mehrere Container, die zusammen laufen und sich eine Adresse teilen |
| **Service** (service) | ein fester Name vor wechselnden Pods |
| **Namespace** (namespace) | eine Abteilung im Cluster, mit eigenen Namen, Rechten und Regeln |
| **API-Server** (API server) | die Zentrale. Jeder Befehl geht durch sie, auch deiner |

Mit den Namespaces für Netzwerke, die Linux-Kernel und Labor benutzen, hat der Namespace hier nur den Namen gemeinsam.

### Brauchst du das?

Für drei Programme auf einem Server nicht. Dort genügt Podman, und systemd startet die Container neu. Kubernetes lohnt sich, wenn viele Dienste auf mehreren Rechnern laufen, wenn sie oft geändert werden und wenn es Menschen gibt, die sich um den Cluster selbst kümmern. Eine Minor-Version bekommt etwa 14 Monate lang Korrekturen [1]. Einmal im Jahr musst du also umsteigen, und wer das vergisst, betreibt eine Zentrale mit bekannten Lücken.

Oft hast du die Wahl gar nicht, weil ein Dienstleister oder ein Produkt den Cluster mitbringt. Dann hilft dir dieses Kapitel, die richtigen Fragen zu stellen. Sie stehen am Ende in Abschnitt @five-questions-for-somebody-elses-cluster.

## Vier Grenzen, und wer sie zieht {#four-borders-and-who-draws-them}

![Vier Grenzen in einem Cluster: Netz, Zertifikat, Pod und API](../images/four-borders.de.svg)

*Abbildung: Vier Grenzen in einem Cluster. Ab Werk steht keine von ihnen so, wie du sie brauchst.*

| Frage | Mittel | Ab Werk |
|---|---|---|
| Wer darf wen über das Netz erreichen? | NetworkPolicy | jeder jeden |
| Wer ist der Anrufer wirklich? | Zertifikat je Dienst | wird nicht geprüft |
| Was darf ein Container auf dem Knoten? | Pod Security Standards | fast alles |
| Wer darf den Cluster bedienen? | Rollen (RBAC) | nur der Administrator. Gefährlich wird, was später dazukommt |

Der Rest des Kapitels geht diese vier Zeilen durch. Den Anfang macht ein Cluster, an dem du es ausprobieren kannst.

## Ein kleiner Cluster im Labor {#a-small-cluster-in-the-lab}

**K3s** ist ein vollständiges Kubernetes in einer einzigen Datei. Für das Labor genügt ein Rechner, der Zentrale und Knoten zugleich ist.

### Schritt 1: Ein Netz für sich allein

Auf dem Cluster laufen gleich absichtlich offene Dienste. Er bekommt deshalb eine eigene Brücke `vmbr60`, an der sonst nichts hängt, auch nicht `fw`. Lege sie auf dem Proxmox-Host mit denselben Zeilen an wie `vmbr30` in Abschnitt @building-the-lab. Erzeuge dann die Maschine aus der Vorlage. Sie bleibt zunächst an `vmbr0`, weil sie Programme laden muss:

```console {on="Proxmox VE"}
# ifreload -a
# qm clone 900 217 --name cluster --full
# qm set 217 --memory 4096
# qm start 217
```

### Schritt 2: Laden, solange es Internet gibt

Melde dich auf `cluster` als `root` an. Lade K3s, das Archiv mit seinen eigenen Containern und die Prüfsummen, und vergleiche sie. Aktuelle Versionen stehen auf der Seite mit den Veröffentlichungen von K3s [2]:

```console {on="cluster, Debian 13, K3s"}
# mkdir k3s && cd k3s
# V=https://github.com/k3s-io/k3s/releases/download/v1.37.4%2Bk3s1
# wget $V/k3s $V/k3s-airgap-images-amd64.tar.zst $V/sha256sum-amd64.txt
# sha256sum -c --ignore-missing sha256sum-amd64.txt
# install -m 0755 k3s /usr/local/bin/k3s
# mkdir -p /var/lib/rancher/k3s/agent/images
# cp k3s-airgap-images-amd64.tar.zst /var/lib/rancher/k3s/agent/images/
```

Für die Übung brauchst du ein einziges Abbild, einen nginx, der ohne Administratorrechte läuft. Er spielt alle drei Dienste:

```console {on="cluster, Debian 13, K3s"}
# podman pull docker.io/nginxinc/nginx-unprivileged:alpine
# podman save -o /var/lib/rancher/k3s/agent/images/web.tar \
    docker.io/nginxinc/nginx-unprivileged:alpine
```

Schreibe die Einstellungen nach `/etc/rancher/k3s/config.yaml`:

```yaml {on="cluster, Debian 13, K3s" file="/etc/rancher/k3s/config.yaml"}
write-kubeconfig-mode: "0600"
secrets-encryption: true
disable: [traefik, servicelb, metrics-server, local-storage]
```

Die erste Zeile hält den Generalschlüssel des Clusters geheim, die zweite verschlüsselt gespeicherte Passwörter. Beide erklärt Abschnitt @who-may-operate-the-cluster. Die dritte lässt weg, was die Übung nicht braucht.

Das Installationsskript richtet nur noch den Dienst ein. Lies es, bevor du es als `root` startest:

```console {on="cluster, Debian 13, K3s"}
# wget -O install.sh https://get.k3s.io
# less install.sh
# INSTALL_K3S_SKIP_DOWNLOAD=true INSTALL_K3S_SKIP_START=true sh install.sh
```

Lege jetzt auch die Dateien aus den nächsten Abschnitten an. Solange die Maschine an `vmbr0` hängt, kannst du sie bequem per SSH von deinem Rechner hinüberkopieren.

### Schritt 3: Umziehen und starten

Trage die feste Adresse `10.10.60.10/24` und das Gateway `10.10.60.1` ein, wie in Abschnitt @building-the-lab. Das Gateway gibt es nicht. K3s braucht trotzdem eine Standardroute, um seine eigene Adresse zu bestimmen [2]. Fahre die Maschine herunter und hänge sie um:

```console {on="Proxmox VE"}
# qm shutdown 217
# qm set 217 --net0 virtio,bridge=vmbr60
# qm start 217
```

Ab jetzt arbeitest du an der Konsole. Nach etwa einer Minute ist der Cluster da:

```console {on="cluster, Debian 13, K3s"}
# kubectl get nodes
# kubectl get pods -A
```

Der Knoten muss `Ready` zeigen und der Pod `coredns` den Zustand `Running`. Lege einen Sicherungspunkt an.

### Schritt 4: Drei Dienste

Die Datei `services.yaml` beschreibt den Namespace `services` mit drei Pods und dem Service `pdf`. Am Anfang stehen der Namespace und der erste Pod:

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

Die Zeile `---` trennt die Objekte. Der Service gibt dem Pod einen festen Namen im Cluster. Er findet ihn an seinem Label `app: pdf`:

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

Die Buchhaltung ist ein zweiter Pod mit demselben Image. Wir brauchen sie nur als Anrufer:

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

Der dritte Pod unterscheidet sich nur in Name und Label:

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

`webshop` ist das Bestellformular. Im Alltag schreibst du statt einzelner Pods meist ein Deployment, das sie bei Bedarf neu anlegt. Für die Sicherheit ändert das nichts.

```console {on="cluster, Debian 13, K3s"}
# kubectl apply -f services.yaml
# kubectl -n services get pods
```

## Wer darf wen erreichen? {#who-may-reach-whom}

Kubernetes verspricht, dass jeder Pod jeden anderen ohne Umweg erreicht. Das ist Absicht und macht den Betrieb einfach. Miss es:

```console {on="cluster, Debian 13, K3s"}
# kubectl -n services exec accounting -- curl -sS -m 5 -o /dev/null -w '%{http_code}\n' http://pdf
200
# kubectl -n services exec webshop -- curl -sS -m 5 -o /dev/null -w '%{http_code}\n' http://pdf
200
```

Eine **NetworkPolicy** ist die Firewallregel des Clusters. Sie nennt keine Adressen, denn die wechseln ständig, sondern die Schilder der Pods, ihre Labels. Die Denkweise kennst du aus Kapitel @planning-firewalls: erst alles sperren, dann einzeln erlauben. Die Datei `rules.yaml` beginnt mit der Regel, die alles sperrt:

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

`podSelector: {}` meint alle Pods im Namespace. `deny-all` erlaubt nichts und sperrt deshalb beide Richtungen, eingehend (Ingress) und ausgehend (Egress). Die nächste Regel erlaubt allen Pods wieder, nach Namen zu fragen:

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

Das Ziel ist der Namensdienst des Clusters im Namespace `kube-system`:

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

`resolve-names` brauchst du immer. Ohne sie findet kein Pod mehr einen Namen, und alles sieht kaputt aus. Jetzt der erlaubte Weg, zuerst beim Empfänger:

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

Und noch einmal beim Absender:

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

Drei Dinge gelten für alle:

- Mehrere Regeln addieren sich. Es gibt nur Erlaubnisse und keine Reihenfolge, anders als bei pf.
- Der erlaubte Weg steht zweimal da, einmal beim Empfänger und einmal beim Absender. Fehlt eine Hälfte, bleibt er zu.
- Der Port ist der des Containers (8080) und nicht der des Service (80).

Lade die Datei und gib dem Cluster ein paar Sekunden, bis er die Regeln umgesetzt hat:

```console {on="cluster, Debian 13, K3s"}
# kubectl apply -f rules.yaml
# kubectl -n services exec accounting -- curl -sS -m 5 -o /dev/null -w '%{http_code}\n' http://pdf
200
# kubectl -n services exec webshop -- curl -sS -m 5 http://pdf
curl: (7) Failed to connect to pdf:80 after 0 ms: Could not connect to server
```

### Angenommen heißt nicht durchgesetzt

Kubernetes speichert NetworkPolicies, aber es setzt sie nicht selbst durch. Das macht die Netzwerksoftware des Clusters. Kann sie es nicht, nimmt der Cluster die Regeln trotzdem ohne Fehlermeldung an, und **nichts passiert** [3].

Beim Schreiben dieses Kapitels ist uns genau das passiert. Beide Dienste bekamen weiter ihre 200, `kubectl get networkpolicy` zeigte alle vier Regeln. Auf der Testmaschine fehlte ein Hilfsprogramm, und der Grund stand nur als eine Zeile im Protokoll von K3s:

```text {on="cluster, Debian 13, K3s"}
level=warning msg="Skipping network policy controller start, ipset unavailable: ipset utility not found"
```

Glaube deshalb nur der Messung, mit Gegenprobe: `webshop` muss scheitern, und `accounting` muss gelingen.

Zwei weitere Grenzen: Die Regeln protokollieren nicht, was sie sperren [3]. Und sie gelten für Pods. Den Knoten selbst schützt weiterhin seine Host-Firewall (Kapitel @hardening-servers).

## Wer ist der Anrufer? {#who-is-calling}

Eine NetworkPolicy vertraut den Schildern. Ein Label ist aber nur Text. Ein Tippfehler oder ein falsch kopiertes `app: accounting` öffnet den Weg. Außerdem ist die Verbindung unverschlüsselt, und der PDF-Dienst erfährt nicht, wer anruft.

Besser wird es mit dem Verfahren aus Abschnitt @which-service-may-call-which: ein Zertifikat je Dienst und eine Liste, wer rufen darf. Bei dreißig Diensten stellt die niemand mehr von Hand aus. Ein **Service Mesh** (service mesh) übernimmt das. Es setzt jedem Pod einen kleinen Proxy vor, der die Zertifikate holt, laufend erneuert und beide Seiten prüft. Das Programm im Pod merkt davon nichts.

Jeder Dienst bekommt dafür ein eigenes **Dienstkonto** (service account), im Pod mit `serviceAccountName: accounting` eingetragen. Auf diesen Namen lautet das Zertifikat. Bei Istio, einem verbreiteten Mesh, sieht die Liste so aus [4]:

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

`STRICT` lehnt jede Verbindung ohne Zertifikat ab. Das zweite Objekt sagt, wer den PDF-Dienst rufen darf:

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

Gemessen mit denselben drei Diensten und einem vierten Pod außerhalb des Mesh:

| Anrufer | ohne die beiden Regeln | mit beiden |
|---|---|---|
| `accounting` | 200 | 200 |
| `webshop` | **200** | 403, `RBAC: access denied` |
| Pod ohne Mesh | **200** | Verbindung bricht ab |

Die mittlere Spalte ist die Falle: Das Mesh läuft, überall gibt es Zertifikate, und trotzdem darf jeder alles. Erst `STRICT` verlangt das Zertifikat, und erst die `AuthorizationPolicy` stellt die Frage, wer darf.

- Laufen mehrere Dienste unter demselben Dienstkonto, sind sie für das Mesh derselbe Anrufer. Ohne eigene Angabe benutzen alle Pods eines Namespace das Konto `default`.
- Wer im Namespace Pods anlegen darf, kann ihnen auch ein fremdes Dienstkonto geben. Gegen einen untreuen oder übernommenen Administrator hilft das Mesh also nicht. Trenne Dienste mit verschiedenen Betreuern in eigene Namespaces.
- Neuere Installationen kommen ohne Proxy je Pod aus (Ambient). Ihr Verkehr läuft über Port 15008. NetworkPolicies müssen diesen Port erlauben, sonst sperren sie das Mesh aus [5].
- Das Mesh ist selbst Software mit Lücken und Updates und hat Zugriff auf jede Verbindung.

Für drei Dienste ist ein Mesh zu viel. Dort genügt nginx mit der Liste aus Kapitel @keys-and-certificates.

## Was darf ein Pod? {#what-may-a-pod-do}

Ein Container teilt sich den Kernel mit seinem Knoten (Kapitel @lab). Wie dicht er ist, hängt davon ab, womit er gestartet wird. Die folgende Datei `too-much.yaml` ist gültig, und ein Cluster ohne weitere Regeln führt sie aus:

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

Der Pod bekommt die ganze Festplatte des Knotens als Ordner `/host` und läuft als `root`. Darin liegen die Passwortdatei des Knotens und die Zugangsdaten des Administrators. Wer im Cluster Pods anlegen darf, ist damit Administrator des Knotens und kurz darauf des ganzen Clusters. Eine Lücke ist dafür nicht nötig.

Die **Pod Security Standards** beschreiben drei Stufen [6]:

| Stufe | Bedeutung |
|---|---|
| `privileged` | keine Einschränkung |
| `baseline` | sperrt die bekannten Wege zum Administrator, etwa den Ordner des Knotens |
| `restricted` | verlangt zusätzlich, dass der Pod sich selbst einschränkt |

Eingeschaltet wird eine Stufe mit einem Label am Namespace:

```console {on="cluster, Debian 13, K3s"}
# kubectl label namespace services pod-security.kubernetes.io/enforce=restricted
# kubectl -n services apply -f too-much.yaml
Error from server (Forbidden): ... violates PodSecurity "restricted:latest": ...
```

Die Meldung zählt jeden Verstoß einzeln auf und liest sich wie eine Aufgabenliste. Pods, die schon laufen, bleiben stehen. Kubernetes warnt nur, und erst beim nächsten Start scheitern sie. Prüfe also vorher mit `warn` statt `enforce`, was betroffen wäre.

So sieht der PDF-Dienst aus, wenn er die strengste Stufe besteht. Die Datei heißt `pdf-strict.yaml`:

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

Diese Angaben gelten für den ganzen Pod. Die übrigen gehören zum Container:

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

Drei Angaben gehen über `restricted` hinaus. `readOnlyRootFilesystem` nimmt einem Eindringling den Platz, um etwas abzulegen. `limits` verhindert, dass ein Dienst alle anderen aushungert. `automountServiceAccountToken: false` hält die Zugangsdaten aus dem Pod, um die es im nächsten Abschnitt geht.

## Wer darf den Cluster bedienen? {#who-may-operate-the-cluster}

Jeder Befehl geht an den API-Server auf Port 6443. Er prüft, wer du bist, und dann über **Rollen** (role-based access control, RBAC), was du darfst. Eine Rolle zählt Erlaubnisse auf, eine Bindung gibt sie einem Menschen oder einem Dienstkonto:

```console {on="cluster, Debian 13, K3s"}
# kubectl -n services create serviceaccount jonas
# kubectl -n services create role reader --verb=get,list --resource=pods,pods/log
# kubectl -n services create rolebinding jonas-reads --role=reader --serviceaccount=services:jonas
```

Für einen Menschen nimmst du im Betrieb ein Konto aus der zentralen Anmeldung. Das Dienstkonto steht hier nur, weil das Labor keine hat. Ob die Rolle stimmt, fragst du den Cluster selbst:

```console {on="cluster, Debian 13, K3s"}
# kubectl -n services auth can-i list pods --as=system:serviceaccount:services:jonas
yes
# kubectl -n services auth can-i get secrets --as=system:serviceaccount:services:jonas
no
# kubectl -n kube-system auth can-i get pods --as=system:serviceaccount:services:jonas
no
```

Auf vier Dinge achtest du besonders:

- **Der Generalschlüssel.** `/etc/rancher/k3s/k3s.yaml` enthält die Zugangsdaten des Administrators. Wer die Datei liest, hat alles. Sie gehört nicht in ein Projektverzeichnis und nicht in eine E-Mail.
- **Pods haben auch Zugangsdaten.** Kubernetes legt jedem Pod einen Ausweis seines Dienstkontos in den Ordner `/var/run/secrets`. Ab Werk darf er fast nichts. Viele Anleitungen geben dem Konto `default` aber die Rolle `cluster-admin`, „damit es geht“. Danach ist jede Lücke in irgendeinem Programm eine Lücke im ganzen Cluster.
- **Ein Secret ist nur umgeschrieben.** Kubernetes speichert Passwörter als **Secret**. Was `kubectl get secret -o yaml` zeigt, ist Base64 und damit für jeden lesbar, der es abrufen darf. `secrets-encryption` schützt die Datenbank auf der Festplatte und ihre Sicherungen. Gegen jemanden mit der passenden Rolle hilft es nicht. Und wer in einem Namespace Pods anlegen darf, kann sich auch jedes Secret darin geben lassen.
- **Die Ports.** 6443 und 10250 auf dem Knoten gehören nur der Administration. In der Regelmatrix aus Kapitel @planning-firewalls ist der Cluster eine eigene Zone.

### Was sonst noch dazugehört

- **Abbilder.** Nimm sie aus bekannten Quellen und lege eine feste Version oder besser den Fingerabdruck fest (`image: ...@sha256:...`). Ein Schild wie `alpine` zeigt morgen auf etwas anderes. Mehr dazu steht in Kapitel @owasp unter A03.
- **Updates.** Es sind drei: Kubernetes, das Betriebssystem der Knoten und deine Abbilder. Letztere vergisst man, denn ein laufender Container sieht gesund aus.
- **Protokolle.** Schicke sie aus dem Cluster hinaus (Kapitel @monitoring). Mit dem Pod verschwinden sonst auch seine Meldungen.
- **Sicherung.** Hebe die YAML-Dateien in einer Versionsverwaltung auf, ohne Secrets. Damit baust du einen Cluster neu. Die Daten der Anwendungen brauchen eine eigene Sicherung (Kapitel @server-backup).

## Fünf Fragen an einen fremden Cluster {#five-questions-for-somebody-elses-cluster}

Betreibt ihn jemand für dich, stellst du diese Fragen und lässt dir die Antworten *zeigen*:

1. Erreicht das Programm, das aus dem Internet erreichbar ist, einen Dienst, den es nicht braucht? Bitte um die Messung mit Gegenprobe.
2. Welche Stufe der Pod Security Standards gilt in welchem Namespace?
3. Wer hat die Rolle `cluster-admin`? Das zeigt `kubectl get clusterrolebindings -o wide`.
4. Welche Version läuft, bis wann bekommt sie Updates, und wann war das letzte?
5. Teilst du den Cluster mit anderen Kunden? Ein Namespace trennt Kollegen voneinander, für Fremde ist er eine schwache Grenze.

## Übung: Vom offenen zum geschlossenen Cluster

**Ziel:** Nur die Buchhaltung erreicht den PDF-Dienst, kein Pod kommt an den Knoten, und du kannst beides beweisen.

**Teil A: Bauen (60 Minuten).** Baue den Cluster nach Abschnitt @a-small-cluster-in-the-lab. Prüfe zum Schluss, dass `cluster` nichts außerhalb erreicht: `ping -c 3 10.10.10.1` muss scheitern.

**Teil B: Alle reden mit allen (15 Minuten).** Starte die drei Dienste und miss von `accounting` und `webshop` aus. Notiere auch die Ausgabe von `kubectl -n services exec webshop -- ls /var/run/secrets/kubernetes.io/serviceaccount`. Was liegt da?

**Teil C: Regeln (30 Minuten).** Lade `rules.yaml` und wiederhole die Messung. Lösche dann nur die Regel `accounting-calls-pdf` mit `kubectl -n services delete networkpolicy accounting-calls-pdf`. Sage vorher voraus, was geschieht. Stelle sie wieder her.

**Teil D: Einsperren (30 Minuten).** Versuche `too-much.yaml` zuerst im Namespace `default` und sieh dir mit `kubectl exec too-much -- ls /host/etc/rancher/k3s` an, was dort liegt. Lösche den Pod. Schalte dann in `services` die Stufe `restricted` ein und versuche es dort noch einmal. Ersetze zum Schluss den PDF-Dienst durch die strenge Fassung:

```console {on="cluster, Debian 13, K3s"}
# kubectl -n services delete pod pdf
# kubectl apply -f pdf-strict.yaml
```

Wiederhole die Messung aus Teil C und versuche, mit `kubectl -n services exec pdf -- touch /x` eine Datei anzulegen.

**Teil E: Rechte (20 Minuten).** Lege `jonas` mit der Rolle `reader` an und stelle die drei Fragen aus Abschnitt @who-may-operate-the-cluster. Frage danach, was der Ausweis der Pods darf: `kubectl -n services auth can-i list secrets --as=system:serviceaccount:services:default`. Gib dem Konto wie in vielen Anleitungen die Rolle `cluster-admin` und frage noch einmal:

```console {on="cluster, Debian 13, K3s"}
# kubectl create clusterrolebinding convenient --clusterrole=cluster-admin \
    --serviceaccount=services:default
# kubectl delete clusterrolebinding convenient
```

Die zweite Zeile nimmt sie wieder weg. Fahre `cluster` danach herunter oder setze die Maschine zurück.

<details>
<summary>Lösungshinweise</summary>

**Teil B:** Beide bekommen 200. Im Ordner liegen `ca.crt`, `namespace` und `token`. Das Token ist der Ausweis des Dienstkontos `default`.

**Teil C:** Mit allen Regeln bekommt `accounting` 200, `webshop` keine Verbindung. Ohne `accounting-calls-pdf` scheitert auch die Buchhaltung: Der Empfänger würde sie annehmen, aber sie darf nicht mehr hinaus. Bekommt `webshop` trotz der Regeln eine Antwort, suche im Protokoll: `journalctl -u k3s | grep -i 'network policy'`.

**Teil D:** Im Ordner liegt `k3s.yaml`, der Generalschlüssel. In `services` lehnt der Cluster den Pod ab. Die Meldung nennt unter anderem `hostPath` und `runAsUser=0`. Der strenge PDF-Dienst antwortet weiter mit 200, und `touch` meldet `Read-only file system`.

**Teil E:** Vor der Bindung lautet die Antwort `no`, danach `yes`. Ab diesem Moment könnte ein Eindringling in `webshop` mit dem Token aus Teil B alle Passwörter im Cluster lesen, wenn das Netz ihn zum API-Server lässt.

</details>

### So prüfst du deine Lösung

- Die Messung vor und nach den Regeln steht mit Datum nebeneinander, jeweils mit Gegenprobe.
- `too-much` läuft in `services` nicht.
- Du kannst sagen, welche der vier Grenzen einen Pod mit falschem Label aufhält und welche nicht.
- `kubectl get clusterrolebinding convenient` meldet `NotFound`.

## Zusammenfassung

- Kubernetes lohnt sich bei vielen Diensten auf mehreren Rechnern und braucht jemanden, der es pflegt.
- Ab Werk erreicht jeder Pod jeden anderen. Beginne mit `deny-all` und erlaube einzeln.
- Eine NetworkPolicy kann angenommen und wirkungslos sein. Nur die Messung zählt.
- Labels sind Text. Mit Zertifikaten je Dienst und einer Liste erlaubter Namen weiß der Empfänger, wer anruft.
- Wer Pods ohne Einschränkung anlegen darf, ist Administrator des Knotens. Setze die Stufe `restricted`.
- Das Konto `default` bekommt keine Rechte, und `cluster-admin` hat eine kurze Liste von Namen.

### Kontrollfragen

1. Nach dem Laden von `deny-all` meldet jedes Programm, es finde keine Namen. Was fehlt?
2. Warum reicht es nicht, wenn `kubectl get networkpolicy` alle Regeln zeigt?
3. Eine Kollegin darf Pods anlegen, aber keine Secrets lesen. Warum ist diese Trennung löchrig?
4. In einem Cluster läuft ein Service Mesh. Der Betreiber sagt: „Alles ist verschlüsselt, also darf nur, wer soll.“ Was fragst du?

<details>
<summary>Antworten</summary>

1. Eine Erlaubnis für Port 53 zum Namensserver des Clusters, über UDP und TCP.
2. Der Cluster speichert Regeln auch dann, wenn seine Netzwerksoftware sie nicht durchsetzt.
3. Sie kann einen Pod anlegen, der das Secret einbindet, und es darin lesen.
4. Ob eine Liste festlegt, welcher Dienst welchen rufen darf, und ob Verbindungen ohne Zertifikat abgewiesen werden. Verschlüsselung allein beantwortet beides nicht.

</details>

### Neue Begriffe

Kubernetes, Cluster, Pod, NetworkPolicy, Service Mesh, Dienstkonto, Pod Security Standards, Rollenbasierte Zugriffskontrolle. Kurze Erklärungen stehen im Glossar (Kapitel @glossary).

### Ausblick

Ein Cluster startet abgestürzte Dienste von allein neu. Wer keine eigenen Rechner dafür hat, mietet welche. Worauf es dabei ankommt, zeigt Kapitel @rented-servers.

## Quellen {-}

1. Kubernetes: Patch Releases, <https://kubernetes.io/releases/patch-releases/>
2. K3s: Air-Gap Install, <https://docs.k3s.io/installation/airgap>, Veröffentlichungen: <https://github.com/k3s-io/k3s/releases>
3. Kubernetes: Network Policies, <https://kubernetes.io/docs/concepts/services-networking/network-policies/>
4. Istio: Authorization Policy, <https://istio.io/latest/docs/reference/config/security/authorization-policy/>, und PeerAuthentication, <https://istio.io/docs/reference/config/security/peer_authentication>
5. Istio: Ambient and Kubernetes NetworkPolicy, <https://istio.io/latest/docs/ambient/usage/networkpolicy/>
6. Kubernetes: Pod Security Standards, <https://kubernetes.io/docs/concepts/security/pod-security-standards/>

<!-- translated from 4cd9a7fec4fa76972ec4e59120d4087431fdd4ad -->
