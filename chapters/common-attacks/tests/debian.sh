# Proves: the output for the neighbour table and for the program with the too small buffer, and that
#   the corrected line does not fail. The program that reads memory it has given back.
# Not covered: everything else. The chapter explains attacks, this test does not carry any out.

machine jonas vmbr1 192.168.10.20/24
machine router vmbr1 192.168.10.1/24
on router ip link set ens18 address 3c:37:12:5a:0e:91
on jonas ping -c 1 -W 2 192.168.10.1 > /dev/null
has "the router has one hardware address" '^192.168.10.1 dev ens18 lladdr 3c:37:12:5a:0e:91' \
    on jonas sh -c "$(commands 'ip neigh show 192.168.10.1')"

program() {  # program LINE: the program of the chapter with this one line
    printf '#include <stdio.h>\n#include <string.h>\nstatic void hello(const char *input) {\n%s\n%s\nprintf("Hello %%s\\n", name);\n}\n' \
        "$(block 'char name[8];' | grep '^char')" "$(block 'char name[8];' | grep "^$1")"
    echo 'int main(int argc, char **argv) { if (argc > 1) hello(argv[1]); return 0; }'
}
long=Jonas-from-the-planning-office
program strcpy > wrong.c; gcc -w -fstack-protector-strong -o greeting wrong.c
is "a short name" "Hello Jonas" ./greeting Jonas
has "a long name stops the program" 'stack smashing detected' ./greeting $long
program snprintf > right.c; gcc -w -fstack-protector-strong -o greeting right.c
is "the corrected line cuts the name" "Hello Jonas-f" ./greeting $long

{ printf '#include <stdio.h>\n#include <stdlib.h>\n#include <string.h>\nint main(void) {\n'; block 'free(role);'; echo 'return 0; }'; } > role.c
gcc -w -o role role.c
is "the old address shows the new text" "$(block '$ ./role' | sed 1d)" ./role
gcc -w -fsanitize=address -o role role.c
has "a testing tool reports it" 'heap-use-after-free' ./role
