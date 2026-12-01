#!/bin/sh
# Time of ts_query_new for each query of each vendored grammar, and the
# captures a query gives over files, against a tree-sitter checkout.
# usage: bench/ts-query/run.sh [tree-sitter lib/src dir] [files...]
#   With no argument it builds against vendor/tree-sitter. Given another
#   tree-sitter's lib/src (a branch to compare), it builds against that.
#   Files given after it are run through each Elixir query and their
#   captures printed as a checksum, to compare two builds.
set -eu
root=$(cd "$(dirname "$0")/../.." && pwd)
src=${1:-$root/vendor/tree-sitter/lib/src}
[ $# -gt 0 ] && shift
out=$(mktemp -d)
g=$root/vendor/grammars
grammars="$g/elixir/src/parser.c $g/elixir/src/scanner.c $g/rust/src/parser.c $g/rust/src/scanner.c $g/kaikai/src/parser.c $g/kaikai/src/scanner.c"
# shellcheck disable=SC2086
cc -O2 -I"$src/../include" -I"$src" "$root/bench/ts-query/compile_time.c" "$src/lib.c" $grammars -o "$out/compile_time"
for lang in elixir rust kaikai; do
  for q in cycom cogcom hal smells; do
    best=""
    for _ in 1 2 3 4 5; do
      t=$("$out/compile_time" "$lang" "$root/queries/$lang/$q.scm" | awk '{print $1}')
      best=$(printf '%s\n%s\n' "$t" "${best:-$t}" | sort -g | head -1)
    done
    printf '%-7s %-7s %8s ms\n' "$lang" "$q" "$best"
  done
done
if [ $# -gt 0 ]; then
  # shellcheck disable=SC2086
  cc -O2 -I"$src/../include" -I"$src" "$root/bench/ts-query/captures.c" "$src/lib.c" $grammars -o "$out/captures"
  for q in cycom cogcom hal smells; do
    printf 'elixir  %-7s captures %s\n' "$q" "$("$out/captures" "$root/queries/elixir/$q.scm" "$@" | shasum | cut -c1-12)"
  done
fi
rm -rf "$out"
