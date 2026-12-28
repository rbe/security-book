# Proves: checksums, signatures with signify, a certificate as shown, GPG with two people and the
#   exercise with a changed bill.
# Not covered: the YubiKey, the certificate of a site on the internet, mail programs.

machine jonas vmbr1 192.168.10.20/24
echo 'Invoice: 100 Euro' | put jonas /root/invoice.txt
run() { on jonas sh -c "$1"; }

echo "--- Checksums"
block "echo 'Invoice: 100 Euro' | sha256sum" > sums
is "the two printed checksums" "$(grep -- ' -$' sums)" run "$(sed -n 's/^\$ //p' sums)"

echo "--- Signatures with signify"
signify() { commands "$1" | sed 's/^signify/signify-openbsd/'; }
run "$(signify 'signify -G -p' | sed 's/ -G / -G -n /; 3d')" > /dev/null
has "a good signature" 'Signature Verified' run "$(signify 'signify -G -p' | sed -n 3p)"
run 'cp invoice.txt real.txt; sed -i s/100/900/ invoice.txt'
has "a changed bill" 'signature verification failed' run "$(signify 'signify: signature verification failed')"
run 'mv real.txt invoice.txt'

echo "--- A certificate"
run 'openssl req -x509 -newkey ec -pkeyopt ec_paramgen_curve:P-256 -nodes -days 365 -subj /CN=nas.office.example \
    -addext "subjectAltName=DNS:nas.office.example,IP:192.168.10.11" -keyout nas.key -out nas.pem 2>/dev/null'
background jonas openssl s_server -accept 443 -key nas.key -cert nas.pem -www
wait_for 5 on jonas nc -z 127.0.0.1 443
run "$(commands 'openssl s_client -connect www.openbsd.org:443' | sed 's/connect www.openbsd.org/connect 127.0.0.1/; s/www.openbsd.org/nas.office.example/')" > certificate
has "owner and issuer are the same" '^issuer=CN ?= ?nas.office.example' cat certificate
has "the names" 'DNS:nas.office.example, IP Address:192.168.10.11' cat certificate

echo "--- GPG"
gpg_batch() { sed 's/gpg /gpg --batch --passphrase "" /'; }
run "$(commands 'mkdir -m 700 gpg-jonas gpg-anna' | gpg_batch)" > /dev/null 2>&1
has "a good signature from a key nobody confirmed" 'Good signature from "Jonas <jonas@office.example>" \[unknown\]' \
    run 'gpg --homedir gpg-anna --verify invoice.txt.asc invoice.txt'
has "with a warning" 'This key is not certified with a trusted signature' \
    run 'gpg --homedir gpg-anna --verify invoice.txt.asc invoice.txt'
print=$(run 'gpg --homedir gpg-jonas --list-keys --with-colons' | awk -F: '/^fpr/ { print $10; exit }')
run "gpg --homedir gpg-anna --batch --yes --quick-lsign-key $print" > /dev/null 2>&1
has "after comparing the fingerprint" 'Good signature from "Jonas <jonas@office.example>" \[full\]' \
    run 'gpg --homedir gpg-anna --verify invoice.txt.asc invoice.txt'
run 'sed s/100/900/ invoice.txt > forged.txt'
has "the changed bill" 'BAD signature' run 'gpg --homedir gpg-anna --verify invoice.txt.asc forged.txt'
run 'gpg --homedir gpg-anna --armor --export | gpg --homedir gpg-jonas --import' 2> /dev/null
run "$(commands 'gpg --armor --encrypt --sign' | sed -n 1p | sed 's/gpg /gpg --homedir gpg-jonas --yes --trust-model always /; s/invoice.txt$/-o secret.asc invoice.txt/')"
fails "the encrypted file hides the bill" on jonas grep -a Invoice secret.asc
has "anna can decrypt it" 'Invoice: 100 Euro' run 'gpg --homedir gpg-anna --decrypt secret.asc'
has "keys last two years when made as printed" 'expires: 20' \
    run "mkdir -m 700 new; $(commands 'gpg --list-keys' | gpg_batch | sed 's/gpg /gpg --homedir new /')"
