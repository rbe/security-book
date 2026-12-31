# Proves: installing restic with Homebrew, and restic from the first copy to the way back. A folder
#   stands for the USB disk.
# Not covered: online storage.

works "installing" sh -c "HOMEBREW_NO_AUTO_UPDATE=1 $(table '| System | Installation |' | sed -n 's/^macOS with Homebrew|//p')"
export RESTIC_REPOSITORY=$PWD/disk/backup RESTIC_PASSWORD=test
mkdir -p disk projects/north
for number in 1 2 3 4 5; do echo "Plan $number" > projects/north/plan$number.txt; done
has "a new repository" 'created restic repository' restic init
has "the first copy" 'Files: +5 new' restic backup projects
echo new > projects/north/plan1.txt
rm projects/north/plan5.txt
has "the damage shows in the numbers" 'Files: +0 new, +1 changed, +3 unmodified' restic backup projects
snapshot() { restic snapshots --json | python3 -c "import json, sys; print(json.load(sys.stdin)[$1]['short_id'])"; }
good=$(snapshot 0)
has "restic diff" '^- .*/projects/north/plan5.txt' restic diff "$good" "$(snapshot 1)"
has "restic find" "snapshot $good" restic find plan5.txt
has "restic restore" 'Restored' restic restore "$good" --target restored
is "the file is back" "Plan 5" sh -c 'cat "$(find restored -name plan5.txt)"'
has "the check" 'no errors were found' restic check --read-data-subset=5%
works "removing old versions" sh -c "$(commands 'restic backup /srv' | grep '^restic forget')"
