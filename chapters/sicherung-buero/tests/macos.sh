# Proves: installing restic with Homebrew, and restic from the first copy to the way back. A folder
#   stands for the USB disk.
# Not covered: online storage.

works "installing" sh -c "HOMEBREW_NO_AUTO_UPDATE=1 $(table '| System | Installieren |' | sed -n 's/^macOS mit Homebrew|//p')"
export RESTIC_REPOSITORY=$PWD/platte/sicherung RESTIC_PASSWORD=test
mkdir -p platte projekte/nord
for number in 1 2 3 4 5; do echo "Plan $number" > projekte/nord/plan$number.txt; done
has "a new repository" 'created restic repository' restic init
has "the first copy" 'Files: +5 new' restic backup projekte
echo neu > projekte/nord/plan1.txt
rm projekte/nord/plan5.txt
has "the damage shows in the numbers" 'Files: +0 new, +1 changed, +3 unmodified' restic backup projekte
snapshot() { restic snapshots --json | python3 -c "import json, sys; print(json.load(sys.stdin)[$1]['short_id'])"; }
good=$(snapshot 0)
has "restic diff" '^- .*/projekte/nord/plan5.txt' restic diff "$good" "$(snapshot 1)"
has "restic find" "snapshot $good" restic find plan5.txt
has "restic restore" 'Restored' restic restore "$good" --target zurueck
is "the file is back" "Plan 5" sh -c 'cat "$(find zurueck -name plan5.txt)"'
has "the check" 'no errors were found' restic check --read-data-subset=5%
works "removing old versions" restic forget --keep-within 90d --prune
