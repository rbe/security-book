# Proves: the commands of the Application Firewall, and that blocking a program that is not in the
#   list has no effect and reports no error.
# Not covered: the effect, measured from a second computer.

FW=$(commands 'setglobalstate on' | sed -n 's/^FW=//p')
sudo sh -c "$(commands 'setglobalstate on')" > output
has "it is on" 'Firewall is enabled' sudo "$FW" --getglobalstate
has "stealth mode" 'on|enabled' sudo "$FW" --getstealthmode
works "the list of programs" sudo "$FW" --listapps
program=/usr/bin/nc
sudo "$FW" --remove $program > /dev/null
works "blocking an unknown program reports no error" sudo "$FW" --blockapp $program
fails "but it is not in the list" sh -c "sudo '$FW' --listapps | grep -q $program"
sudo "$FW" --add $program > /dev/null
sudo "$FW" --blockapp $program > /dev/null
has "after --add it is" "$program" sudo "$FW" --listapps
sudo "$FW" --remove $program > /dev/null
fails "there is no switch for the log" sh -c "sudo '$FW' -h | grep -qi logging"
