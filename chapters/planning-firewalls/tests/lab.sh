# Proves: the planned proof table against the finished rule set of chapter "setting-up-pf", and that
#   drop and return look to nmap as the chapter says.

start_lab
for name in admin guest web; do listen $name 22 3000; done
lab_rules | rules "the rule set of chapter setting-up-pf"
# admin also plays "another computer in the LAN", with a second address
on admin ip addr add 10.10.10.77/24 dev ens18
as_other() { on admin nmap -n -Pn -sS -S 10.10.10.77 -e ens18 -oG - -p "$2" "$1" | grep -o "$2/[a-z]*" | tr / ' '; }
while IFS='|' read -r from targets numbers state; do
    while read -r to; do
        case $to in
            fw*) address=${to#fw } ;; admin) address=10.10.10.10 ;; guest) address=10.10.20.10 ;; web) address=10.10.30.10 ;;
        esac
        for number in ${numbers//,/ }; do
            case $from in
                another*) is "$from to $to, port $number: $state" "$number $state" as_other "$address" "$number" ;;
                *) prove "$from" "$to" "$address" "$number" "$state" ;;
            esac
        done
    done <<< "${targets//, /$'\n'}"
done < <(table '| From | To | Port | Expected state |')

echo "--- Drop or return"
lab_rules | sed 's/block-policy drop/block-policy return/' | rules "the rule set with return"
prove guest web 10.10.30.10 22 closed
