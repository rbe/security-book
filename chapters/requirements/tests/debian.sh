# Proves: the two queries of the BSI catalogue Grundschutz++ with jq. If the first check fails, the BSI
#   has moved or changed the catalogue: look at the chapter again.

url=$(commands 'curl -o katalog.json' | sed -n "s/^curl.*'\(.*\)'/\1/p")
fetch "$url" "$CACHE/katalog-$(date +%Y-%m).json"
cp "$CACHE/katalog-$(date +%Y-%m).json" katalog.json
works "the catalogue is valid JSON" jq -e . katalog.json
block 'curl -o katalog.json' > printed
query() { awk '/^\$ jq/ { sub(/^\$ /, ""); on = 1 } on { print } /katalog.json$/ && on { exit }' "$1" > query.sh; sh query.sh; }
query printed > list
is "the first titles are the printed ones" "$(grep '^NOT' printed)" head -3 list
block 'NOT.4.6.1' > printed2
is "the text of one requirement" "$(tail -1 printed2)" query printed2
