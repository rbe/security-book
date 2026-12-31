# Proves: the planned proof table against the finished rule set of chapter "setting-up-pf", and that
#   drop and return look to nmap as the chapter says.

start_lab
for name in admin guest web; do listen $name 22 3000; done
lab_rules | rules "the rule set of chapter setting-up-pf"
# admin also plays "another computer in the LAN", with a second address
on admin ip addr add 10.10.10.77/24 dev ens18
prove_table '| From | To | Port | Expected state |'

echo "--- Drop or return"
lab_rules | sed 's/block-policy drop/block-policy return/' | rules "the rule set with return"
prove guest web 10.10.30.10 22 closed
