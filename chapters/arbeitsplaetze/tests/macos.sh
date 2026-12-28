# Proves: the four commands for the Mac, and taking the rights of an administrator away.
# Not covered: switching on FileVault, "fdesetup changerecovery", phones.

commands 'fdesetup status' > four
works "a second account" sudo sysadminctl -addUser mira -password "Probe-$(uuidgen)" -admin
has "fdesetup" 'FileVault is (On|Off)' sh -c "$(sed -n 1p four)"
has "mira is an administrator" 'yes mira is a member of admin' sh -c "$(sed -n 2p four)"
sudo $(grep -o 'dseditgroup -o edit -d mira -t user admin' "$BOOK/chapters/$LABEL/content/$LABEL.md")
has "now no longer" "$(table '| Befehl | Gut ist |' | sed -n 's/^dseditgroup|//p')" sh -c "$(sed -n 2p four)"
has "the screen lock" 'screenLock' sh -c "$(sed -n 3p four) 2>&1"
has "updates" 'Automatic checking for updates is turned (on|off)' sh -c "$(sed -n 4p four)"
