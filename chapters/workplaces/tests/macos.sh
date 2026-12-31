# Proves: the five commands for the Mac, and taking the rights of an administrator away.
# Not covered: switching on FileVault, "fdesetup changerecovery", phones.

commands 'fdesetup status' > five
works "a second account" sudo sysadminctl -addUser mira -password "Probe-$(uuidgen)" -admin
has "fdesetup" 'FileVault is (On|Off)' sh -c "$(sed -n 1p five)"
has "mira is an administrator" 'yes mira is a member of admin' sh -c "$(sed -n 2p five)"
sudo $(grep -o 'dseditgroup -o edit -d mira -t user admin' "$(chapter)")
has "now no longer" "$(table '| Command | What is good |' | sed -n 's/^dseditgroup|//p')" sh -c "$(sed -n 2p five)"
has "the screen lock" 'screenLock' sh -c "$(sed -n 3p five) 2>&1"
has "the version" '^[0-9]+\.[0-9]+' sh -c "$(sed -n 5p five)"
has "updates" 'Automatic checking for updates is turned (on|off)' sh -c "$(sed -n 4p five)"
