# Proves: checksums, signatures with signify, a certificate as shown, GPG with two people and the
#   exercise with a changed bill.
# Not covered: the YubiKey, the certificate of a site on the internet, mail programs.

machine jonas vmbr1 192.168.10.20/24
echo 'Rechnung: 100 Euro' | put jonas /root/rechnung.txt
run() { on jonas sh -c "$1"; }

echo "--- Checksums"
block "echo 'Rechnung: 100 Euro' | sha256sum" > sums
is "the two printed checksums" "$(grep -- ' -$' sums)" run "$(sed -n 's/^\$ //p' sums)"

echo "--- Signatures with signify"
signify() { commands "$1" | sed 's/^signify/signify-openbsd/'; }
run "$(signify 'signify -G -p' | sed 's/ -G / -G -n /; 3d')" > /dev/null
has "a good signature" 'Signature Verified' run "$(signify 'signify -G -p' | sed -n 3p)"
run 'cp rechnung.txt echt.txt; sed -i s/100/900/ rechnung.txt'
has "a changed bill" 'signature verification failed' run "$(signify 'signify: signature verification failed')"
run 'mv echt.txt rechnung.txt'

echo "--- A certificate"
run 'openssl req -x509 -newkey ec -pkeyopt ec_paramgen_curve:P-256 -nodes -days 365 -subj /CN=nas.buero.example \
    -addext "subjectAltName=DNS:nas.buero.example,IP:192.168.10.11" -keyout nas.key -out nas.pem 2>/dev/null'
background jonas openssl s_server -accept 443 -key nas.key -cert nas.pem -www
wait_for 5 on jonas nc -z 127.0.0.1 443
run "$(commands 'openssl s_client -connect www.openbsd.org:443' | sed 's/connect www.openbsd.org/connect 127.0.0.1/; s/www.openbsd.org/nas.buero.example/')" > certificate
has "owner and issuer are the same" '^issuer=CN ?= ?nas.buero.example' cat certificate
has "the names" 'DNS:nas.buero.example, IP Address:192.168.10.11' cat certificate

echo "--- GPG"
gpg_batch() { sed 's/gpg /gpg --batch --passphrase "" /'; }
run "$(commands 'mkdir -m 700 gpg-jonas gpg-anna' | gpg_batch)" > /dev/null 2>&1
has "a good signature from a key nobody confirmed" 'Good signature from "Jonas <jonas@buero.example>" \[unknown\]' \
    run 'gpg --homedir gpg-anna --verify rechnung.txt.asc rechnung.txt'
has "with a warning" 'This key is not certified with a trusted signature' \
    run 'gpg --homedir gpg-anna --verify rechnung.txt.asc rechnung.txt'
print=$(run 'gpg --homedir gpg-jonas --list-keys --with-colons' | awk -F: '/^fpr/ { print $10; exit }')
run "gpg --homedir gpg-anna --batch --yes --quick-lsign-key $print" > /dev/null 2>&1
has "after comparing the fingerprint" 'Good signature from "Jonas <jonas@buero.example>" \[full\]' \
    run 'gpg --homedir gpg-anna --verify rechnung.txt.asc rechnung.txt'
run 'sed s/100/900/ rechnung.txt > gefaelscht.txt'
has "the changed bill" 'BAD signature' run 'gpg --homedir gpg-anna --verify rechnung.txt.asc gefaelscht.txt'
run 'gpg --homedir gpg-anna --armor --export | gpg --homedir gpg-jonas --import' 2> /dev/null
run "$(commands 'gpg --armor --encrypt --sign' | sed -n 1p | sed 's/gpg /gpg --homedir gpg-jonas --yes --trust-model always /; s/rechnung.txt$/-o geheim.asc rechnung.txt/')"
fails "the encrypted file hides the bill" on jonas grep -a Rechnung geheim.asc
has "anna can decrypt it" 'Rechnung: 100 Euro' run 'gpg --homedir gpg-anna --decrypt geheim.asc'
has "keys last two years when made as printed" 'expires: 20' \
    run "mkdir -m 700 neu; $(commands 'gpg --list-keys' | gpg_batch | sed 's/gpg /gpg --homedir neu /')"
