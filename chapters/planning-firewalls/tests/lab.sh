# Proves: the planned proof table against the finished rule set of chapter "setting-up-pf", and that
#   drop and return look to nmap as the chapter says.

start_lab
for name in admin guest web; do listen $name 22 3000; done
lab_rules | rules "the rule set of chapter setting-up-pf"
while IFS='|' read -r from to numbers state; do
    case $to in
        fw*) address=${to#fw } ;; admin) address=10.10.10.10 ;; guest) address=10.10.20.10 ;; web) address=10.10.30.10 ;;
    esac
    for number in ${numbers//,/ }; do prove "$from" "$to" "$address" "$number" "$state"; done
done < <(table '| Von | Nach | Port | Erwarteter Zustand |')

echo "--- Drop or return"
lab_rules | sed 's/block-policy drop/block-policy return/' | rules "the rule set with return"
prove guest web 10.10.30.10 22 closed
