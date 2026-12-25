#!/bin/bash
# Builds tests/link_deps/ in test_result/. Run from the repository root.

set -e

dir=test_result/link_deps

fail() {
    echo "[test error]: $1" >&2
    exit 1
}

mkdir -p test_result
rm -rf $dir
cp -r tests/link_deps $dir
# ninja writes its log in the current directory
cd $dir
pb -P repo=../..

app=$(ninja -t targets all | sed -n 's/^\(.*\/my_app\):.*/\1/p')
[ -n "$app" ] || fail "Missing target: my_app"

# No statement other than the link refers to the script
ninja "$app"
[ "$($app)" = 1 ] || fail "Unexpected link value: expected 1"

sed -i 's/link_value = 1;/link_value = 2;/' src/mem.in
ninja "$app"
[ "$($app)" = 2 ] || fail "Missing relink: mem.ld changed"

for name in testcases/src/main my_reloc.o; do
    target=$(ninja -t targets all | sed -n "s|^\(.*/$name\):.*|\1|p")
    [ -n "$target" ] || fail "Missing target: $name"
    # ninja -t query marks implicit inputs with "|"
    ninja -t query "$target" | grep -q '^ *| .*/mem\.ld$' \
        || fail "Missing link dependency: $name"
    ninja "$target"
done
