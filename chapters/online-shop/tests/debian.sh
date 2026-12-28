# Proves: every command of the exercise and the answers in its hints, the two limits, what stays after
#   deleting a customer, the guessed address, the exception rule for nftables.
# Not covered: a browser, a real payment service, two machines in two zones, the rule for pf.

machine web vmbr30 10.10.30.10/24
typed() { block "$1" | sed -E 's/^([a-z]+)?[#$] //'; }  # these blocks have no output
as() { on web runuser -u "$1" -- sh -c "cd /home/$1 && $2"; }

echo "--- Part B: build"
on web sh -c "$(commands 'useradd -m -s /bin/bash registry' | grep -E '^(useradd|chmod)')"
block 'Customer registry: answers questions' | put web /home/registry/registry.py
on web chown registry /home/registry/registry.py
works "the printed program is the one in scripts/" on web cmp /home/registry/registry.py /book/chapters/online-shop/scripts/registry.py
{ echo 'exec 2>/dev/null; cd'; typed 'subj /CN=Shop-CA'; } | on web runuser -u registry -- bash
{ echo cd; commands 'registry.py add "Aunt Helga"' | grep -v '^python3 registry.py$'; } > add.sh
ids=$(on web runuser -u registry -- bash < add.sh)
helga=$(echo "$ids" | awk '/^shop/ { print $2; exit }') lena=$(echo "$ids" | awk '/^shop/ { id = $2 } END { print id }')
parcel=$(echo "$ids" | awk '/^shipping/ { print $2; exit }')
registry() { background web sh -c 'cd /home/registry && exec runuser -u registry -- python3 -u registry.py >> log 2>&1'; wait_for 10 on web nc -z 127.0.0.1 8445; }
registry
on web sh -c "$(commands 'install -o shop' | grep -E '^(cd|install)')"

echo "--- Part C: sell"
typed 'ask() {' | sed -n '/^ask()/,$p' > ask.sh
ask() { { echo cd; cat ask.sh; echo "$1"; } | on web runuser -u shop -- bash 2>&1; }
commands "IDENTIFIER-OF-LENA" | grep '^ask' | sed "s/IDENTIFIER-OF-LENA/$lena/; s/IDENTIFIER/$helga/" > sell.sh
is "seven answers as in the hints" "true false false true false false 403" \
    sh -c 'grep -oE "true|false|^403" | xargs' < <(ask "$(cat sell.sh)")
has "the refused question is in the log" 'DENIED shop label' on web cat /home/registry/log
question() { as registry "curl -s --cacert ca.pem --cert $1.pem --key $1.key -d '{\"id\":\"$3\"}' https://localhost:8445/$2"; }
is "shipping can't use the id of the shop" '{"to": null}' question shipping label "$helga"
is "shipping gets the address with its own id" '{"to": ["Aunt Helga", "Deichweg 3"]}' question shipping label "$parcel"
fails "no certificate, no answer" as registry "curl -s --cacert ca.pem -d '{}' https://localhost:8445/adult"

echo "--- Part D: break in"
has "the shop can't read the registry" 'Permission denied' as shop 'cat /home/registry/registry.db'
fails "no name in the files of the shop" as shop 'grep -r -e Helga -e Deichweg .'
restart() { on web pkill -f registry.py; sleep 1; registry; }
restart
commands 'probe-$i' > flood.sh
is "30 questions about different customers, then 429" "30 200 10 429" sh -c 'xargs' < <(ask "$(sed -n 1p flood.sh)")
restart
is "5 questions about the same customer, then 429" "5 200 3 429" \
    sh -c 'grep -E "^[0-9]+$" | uniq -c | xargs' < <(ask "$(sed -n 2p flood.sh | sed "s/IDENTIFIER/$helga/")")
has "too many questions raise an alarm" 'ALARM shop asks too often' on web cat /home/registry/log

echo "--- Part E: forget"
as registry "python3 registry.py forget $helga"
is "the name is gone from the file of the database" 0 as registry 'grep -a -c Helga registry.db'
has "the invoice stays" '^Aunt Helga,Deichweg 3,wine-0815,1290,' as registry 'cat invoices.csv'

echo "--- Part F: a new question"
as registry "$(printf 'python3 - <<"END"\n%s\nEND' "
s = open('registry.py').read()
s = s.replace('\"adult\", \"order\"}', '\"adult\", \"order\", \"known\"}').replace('\"label\": label}', '\"label\": label, \"known\": known}')
s = s.replace('QUESTIONS = {', '''$(block 'def known(nr, _)')

QUESTIONS = {''')
open('registry.py', 'w').write(s)")"
restart
is "a customer who never ordered isn't known" '{"ok": false}' question shop known "$lena"

echo "--- Text"
is "the hash gives the address away" "$(block 'stolen = hashlib' | tail -1)" bash -c "$(commands 'stolen = hashlib'; block 'stolen = hashlib' | sed '1d;$d')"
{ echo 'define dmz = "lo"; define web = 10.10.30.10; define registry = 10.10.70.10'
  echo 'table inet t { chain forward { type filter hook forward priority 0; policy drop;'
  block 'log prefix "registry: "'; printf '}\n}\n'; } | put web /tmp/rule.nft
works "nft accepts the exception" on web nft -c -f /tmp/rule.nft
