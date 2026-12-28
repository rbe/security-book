# Proves: the output for the neighbour table and for the program with the too small buffer, and that
#   the corrected line does not fail.
# Not covered: everything else. The chapter explains attacks, this test does not carry any out.

machine jonas vmbr1 192.168.10.20/24
machine router vmbr1 192.168.10.1/24
on router ip link set ens18 address 3c:37:12:5a:0e:91
on jonas ping -c 1 -W 2 192.168.10.1 > /dev/null
has "the router has one hardware address" '^192.168.10.1 dev ens18 lladdr 3c:37:12:5a:0e:91' \
    on jonas sh -c "$(commands 'ip neigh show 192.168.10.1')"

program() {  # program LINE: the program of the chapter with this one line
    printf '#include <stdio.h>\n#include <string.h>\nstatic void hello(const char *eingabe) {\n%s\n%s\nprintf("Hallo %%s\\n", name);\n}\n' \
        "$(block 'char name[8];' | grep '^char')" "$(block 'char name[8];' | grep "^$1")"
    echo 'int main(int argc, char **argv) { if (argc > 1) hello(argv[1]); return 0; }'
}
long=Jonas-aus-dem-Planungsbuero
program strcpy > wrong.c; gcc -w -fstack-protector-strong -o begruessung wrong.c
is "a short name" "Hallo Jonas" ./begruessung Jonas
has "a long name stops the program" 'stack smashing detected' ./begruessung $long
program snprintf > right.c; gcc -w -fstack-protector-strong -o begruessung right.c
is "the corrected line cuts the name" "Hallo Jonas-a" ./begruessung $long
