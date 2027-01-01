# Checks and access to the code blocks of the chapter. Sourced by run.sh and by macos.sh.

result() {  # result TEXT passed|failed [DETAILS]
    checks=$((${checks:-0} + 1))
    if [ "$2" = passed ]; then
        echo "ok    $1"
    else
        failed=$((${failed:-0} + 1))
        echo "FAIL  $1"
        echo "${3:-}" | tail -n 15 | sed 's/^/      /'
    fi
}

is() {  # is TEXT EXPECTED COMMAND...: the output is exactly this
    local text=$1 expected=$2 output
    shift 2
    output=$("$@" 2>&1)
    if [ "$output" = "$expected" ]; then result "$text" passed
    else result "$text" failed "expected: $expected
found:    $output"; fi
}

has() {  # has TEXT PATTERN COMMAND...: the output contains this (extended regular expression)
    local text=$1 pattern=$2 output
    shift 2
    output=$("$@" 2>&1)
    if printf '%s\n' "$output" | grep -qE -- "$pattern"; then result "$text" passed
    else result "$text" failed "expected: $pattern
found:    $output"; fi
}

works() {  # works TEXT COMMAND...: the command succeeds
    local text=$1 output
    shift
    if output=$("$@" 2>&1); then result "$text" passed; else result "$text" failed "$output"; fi
}

fails() {  # fails TEXT COMMAND...: the command is refused
    local text=$1 output
    shift
    if output=$("$@" 2>&1); then result "$text" failed "expected an error, found: $output"
    else result "$text" passed; fi
}

skip() {  # skip TEXT: this computer cannot check it. run.sh counts these and names them at the end
    echo "SKIP  $1"
    echo "$1" >> "$WORK/skipped"
}

has_ipv6() { [ -d /proc/sys/net/ipv6 ]; }  # not every Linux kernel has it, and containers share that of their host

wait_for() {  # wait_for SECONDS COMMAND...: repeats a command until it succeeds
    local end=$(($(date +%s) + $1))
    shift
    until "$@" >/dev/null 2>&1; do
        [ "$(date +%s)" -lt $end ] || return 1
        sleep 1
    done
}

chapter() {  # chapter [LABEL]: the file with the English text of a chapter
    echo "$BOOK/chapters/${1:-$LABEL}/content/${1:-$LABEL}.md"
}

cut_blocks() {  # cut_blocks CHAPTER.md DIRECTORY: writes every code block into a file of its own
    # The pieces of a long file have the same label {on="..." file="..."} and are joined, as tools/export.py does it
    mkdir -p "$2"
    awk -v dir="$2" '
        file == "" { quoted = /^> *```/ }
        quoted     { sub(/^> ?/, "") }  # a code block inside a box
        /^ *```/ { if (file) { close(file); file = "" }
                   else { match($0, /^ */); indent = RLENGTH
                          label = / file="/ ? substr($0, index($0, "{")) : ""
                          if (label && label in pieces) { file = pieces[label]; print "" >> file }
                          else { file = sprintf("%s/%03d", dir, ++n); printf "" > file; close(file)
                                 if (label) pieces[label] = file } }
                   next }
        file     { print substr($0, indent + 1) >> file }' "$1"
}

block() {  # block TEXT [LABEL]: prints the one code block that contains this text, or the whole file it is a piece of
    # Runs in a subshell most of the time, so run.sh reports what is missing at the end
    local label=${2:-$LABEL} dir found
    dir=$(dirname "$BLOCKS")/$label
    [ -d "$dir" ] || cut_blocks "$(chapter "$label")" "$dir"
    found=$(grep -lF -- "$1" "$dir"/*)
    if [ "$(echo "$found" | grep -c .)" -ne 1 ]; then
        echo "one code block of $label contains: $1 (found: ${found:-none})" >> "$WORK/missing"
        return 1
    fi
    cat "$found"
}

commands() {  # commands TEXT [LABEL]: like block, but only what is typed, without prompts and output
    block "$@" | awk '
        more                              { print; more = /\\$/; next }
        sub(/^([a-z]+)?[#$] +/, "")       { print; more = /\\$/ }'
}

insert_after() {  # insert_after PATTERN FILE: standard input, with the lines of FILE after each line that fits
    awk -v pattern="$1" -v lines="$2" '
        { print }
        $0 ~ pattern { while ((getline line < lines) > 0) print line; close(lines) }'
}

table() {  # table HEADER [LABEL]: the rows of the table that starts with this header, as a|b|c
    awk -v header="$1" '
        inside && !/^\|/            { exit }
        inside && !/^\|[-|: ]+\|$/  { gsub(/`/, ""); gsub(/^\| *| *\|$/, ""); gsub(/ *\| */, "|"); print }
        index($0, header) == 1      { inside = 1 }' "$(chapter "${2:-}")"
}
