#!/bin/bash
# Runs the tests of one chapter. "make test" calls it inside the lab container.
# usage: run.sh LABEL [OPENBSD VERSION]
#        run.sh LABEL --throwaway      on a Mac that is thrown away afterwards: the test changes it
set -u
LABEL=$1
if [ "$(uname)" = Darwin ]; then
    [ "${2:-}" = --throwaway ] || { echo "This test changes the computer. Use one that you throw away, and add --throwaway."; exit 2; }
    BOOK=$(cd "$(dirname "$0")/../.." && pwd)
    names=macos
else
    BOOK=/book
    CACHE=/cache  # disk images, kept between runs
    OPENBSD=${2:-8.0}
    names="debian lab"
fi
TESTS=$BOOK/chapters/$LABEL/tests # the test and its fixtures
BLOCKS=/tmp/blocks/$LABEL         # the code blocks of the chapter
WORK=/tmp/work
mkdir -p "$WORK" && cd "$WORK" || exit 1
rm -f skipped missing

. "$BOOK/tools/lab/check.sh"
if [ "$names" != macos ]; then
    . "$BOOK/tools/lab/machines.sh"
    . "$BOOK/tools/lab/vm.sh"
    . "$BOOK/tools/lab/nft.sh"
fi

failed=0 checks=
for name in $names; do
    [ -f "$TESTS/$name.sh" ] || continue
    echo "=== $LABEL: $name"
    checks=0
    . "$TESTS/$name.sh"
    [ "$names" = macos ] || stop_machines
    [ $checks -gt 0 ] || { echo "FAIL  $name.sh checked nothing"; failed=$((failed + 1)); }
done
[ -n "$checks" ] || { echo "Chapter $LABEL has no test for this machine"; exit 2; }
[ -f missing ] && while IFS= read -r line; do result "$line" failed; done < missing
if [ -f skipped ]; then
    echo "=== $LABEL: $(grep -c . skipped) skipped on this computer"
    sed 's/^/      /' skipped
fi
[ $failed -eq 0 ] && echo "=== $LABEL: nothing failed" && exit 0
echo "=== $LABEL: $failed failed"
exit 1
