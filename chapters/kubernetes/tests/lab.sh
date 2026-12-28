# Proves: the installation of K3s without internet, all files of the chapter, who reaches whom before
#   and after the rules, the levels of Pod Security, the roles of the exercise.
# Not covered: the service mesh with Istio, more than one computer, the commands on the Proxmox host.

start_debian
echo "--- Loading while there is internet, then installing without"
releases=$(commands 'V=https://github.com/k3s-io/k3s' | sed -n 's/^V=//p')
version=$(echo "$releases" | sed 's/.*v\([0-9.]*\)%.*/\1/')
for file in k3s k3s-airgap-images-amd64.tar.zst sha256sum-amd64.txt; do
    fetch "$releases/$file" "$CACHE/k3s-$version-$file"
    on server sh -c "mkdir -p k3s; cat > k3s/$file" < "$CACHE/k3s-$version-$file"
done
fetch https://get.k3s.io "$CACHE/k3s-$version-install.sh"
on server sh -c 'cat > k3s/install.sh' < "$CACHE/k3s-$version-install.sh"
root() { on server sh -c "cd k3s; export PATH=\$PATH:/usr/local/bin; $1"; }
has "the checksums are right" 'k3s: OK' root "$(commands 'V=https://github.com/k3s-io/k3s' | grep '^sha256sum')"
root "$(commands 'V=https://github.com/k3s-io/k3s' | sed '1,/^sha256sum/d')"
image docker.io/nginxinc/nginx-unprivileged:alpine
root "$(commands 'podman save -o' | sed 1d)" 2> /dev/null
number=0
for name in config dienste regeln mesh zuviel pdf-streng; do  # the YAML files in the order of the chapter
    number=$((number + 1))
    awk -v wanted=$number '/^```yaml/ { on = (++n == wanted); next } /^```/ { on = 0 } on' \
        "$BOOK/chapters/$LABEL/content/$LABEL.md" > $name.yaml
    put server /root/k3s/$name.yaml < $name.yaml
done
put server /etc/rancher/k3s/config.yaml < config.yaml
has "the installation script" 'systemd: ' root "$(commands 'INSTALL_K3S_SKIP_DOWNLOAD=true' | tail -1)"
root 'systemctl start --no-block k3s'
ready() { root 'kubectl get nodes 2>/dev/null | grep -qw Ready && kubectl -n kube-system get pods 2>/dev/null | grep -q "^coredns.*1/1 *Running"'; }
works "the node is ready and coredns is running" wait_for 900 ready
fails "the cluster reaches nothing outside" on server ping -c 1 -W 2 10.10.10.1

echo "--- Who reaches whom?"
root "$(commands 'kubectl apply -f dienste.yaml')" > /dev/null
running() { root 'kubectl -n dienste wait --for=condition=Ready pod --all --timeout=240s'; }
works "three pods are running" running
from() { root "kubectl -n dienste exec $1 -- curl -sS -m 5 -o /dev/null -w '%{http_code}\n' http://pdf" 2>&1; }
is "before: buchhaltung" 200 from buchhaltung
is "before: webshop" 200 from webshop
is "every pod has a token" "ca.crt namespace token" root \
    'kubectl -n dienste exec webshop -- ls /var/run/secrets/kubernetes.io/serviceaccount | xargs'
root 'kubectl apply -f regeln.yaml' > /dev/null
sleep 10
is "with the rules: buchhaltung" 200 from buchhaltung
has "with the rules: webshop" "$(block 'curl: (7) Failed to connect to pdf:80' | sed -n 's/^curl: (7) \(Failed to connect to pdf\).*/\1/p')" from webshop
root 'kubectl -n dienste delete networkpolicy buchhaltung-ruft-pdf' > /dev/null
sleep 10
has "without buchhaltung-ruft-pdf nobody" 'Failed to connect' from buchhaltung
root 'kubectl apply -f regeln.yaml' > /dev/null

echo "--- What may a pod do?"
root 'kubectl apply -f zuviel.yaml && kubectl wait --for=condition=Ready pod zuviel --timeout=240s' > /dev/null
has "zuviel sees the master key" 'k3s.yaml' root 'kubectl exec zuviel -- ls /host/etc/rancher/k3s'
root 'kubectl delete pod zuviel --now; kubectl label namespace dienste pod-security.kubernetes.io/enforce=restricted' > /dev/null 2>&1
root "$(commands 'pod-security.kubernetes.io/enforce=restricted' | tail -1)" > answer 2>&1
has "refused in dienste" 'Forbidden.*violates PodSecurity "restricted:latest"' cat answer
has "because of the folder" 'hostPath' cat answer
has "and because of the user" 'runAsUser=0' cat answer
root "$(commands 'kubectl -n dienste delete pod pdf')" > /dev/null
works "the strict PDF service starts" running
is "and answers" 200 from buchhaltung
has "no file can be created" 'Read-only file system' root 'kubectl -n dienste exec pdf -- touch /x'

echo "--- Who may operate the cluster?"
root "$(commands 'create serviceaccount jonas')" > /dev/null
is "the three questions" "$(block 'auth can-i get secrets' | grep -v '^#')" root "$(commands 'auth can-i get secrets'); true"
may() { root 'kubectl -n dienste auth can-i list secrets --as=system:serviceaccount:dienste:default; true'; }
is "the account default may not read secrets" no may
root "$(commands 'create clusterrolebinding bequem' | sed '$d')" > /dev/null
is "with cluster-admin it may" yes may
root "$(commands 'create clusterrolebinding bequem' | tail -1)" > /dev/null
is "afterwards no longer" no may
has "secrets are stored encrypted" 'Encryption Status: Enabled' root 'k3s secrets-encrypt status'
