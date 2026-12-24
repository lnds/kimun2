#!/usr/bin/env bash
# Differential tests of `report` that need more than one command line of
# output compared: the differences pinned by fixtures/report/differ, and
# the cases that need a repository of their own.
#
#   tools/diff-report.sh [KM2]
#
# Exit status: 0 when every case matches, 1 otherwise.
set -u

FIXTURES=$(cd "$(dirname "$0")/../fixtures/report" && pwd)
. "$(dirname "$0")/diff-refs-lib.sh"

# What `report` says of one file, a value per section, rounded.
VALUES='def r: . * 100 | round / 100;
  [(.indent.entries[0].path | tojson), .loc[0].code, .duplication.total_code_lines, .indent.entries[0].code_lines,
   (.halstead.entries[0] | if . then (.effort | r) else "-" end),
   (.cyclomatic.entries[0] | if . then .total else "-" end),
   (.mi_visual_studio.entries[0] | if . then (.mi_score | r) else "-" end),
   (.mi_verifysoft.entries[0] | if . then (.mi_score | r) else "-" end)] | join(" ")'

# The document without its values: every key, and the type of what it holds
# but for the entries of a section, which one of the two may have none of.
SCHEMA='[paths(scalars) as $p | select($p | index("entries") | not) | [$p, (getpath($p) | type)]]'

pinned() {
  local name=$1 want_km=$2 want_km2=$3 a b
  a=$(cd "$TMP/differ" && km report --format json "$name")
  b=$(cd "$TMP/differ" && "$KM2" report --format json "$name")
  if [ "$(jq -r "$VALUES" <<< "$a")" == "$want_km" ] \
    && [ "$(jq -r "$VALUES" <<< "$b")" == "$want_km2" ] \
    && [ "$(jq -c "$SCHEMA" <<< "$a")" == "$(jq -c "$SCHEMA" <<< "$b")" ]; then
    echo "DIFFERS AS PINNED  [differ] report $name"
  else
    echo "UNEXPECTED  [differ] report $name"
    echo "  km  $(jq -r "$VALUES" <<< "$a"), expected $want_km"
    echo "  km2 $(jq -r "$VALUES" <<< "$b"), expected $want_km2"
    status=1
  fi
}

# The file's name, which km leaves empty for a file analyzed on its own
# outside a repository; its code lines by language, for duplicates and for
# indentation; effort, cyclomatic complexity, and both indexes.
cp -R "$FIXTURES/differ" "$TMP/differ"
pinned operands.rs '"" 4 4 4 1142 1 71.89 169.47' '"operands.rs" 4 4 4 786.33 1 72.73 170.9'
pinned decisions.rs '"" 8 8 8 1777.64 3 64.94 155.2' '"decisions.rs" 8 8 8 1777.64 1 65.21 155.66'
pinned inline_tests.rs '"" 13 3 3 170.53 1 64.62 152.72' '"inline_tests.rs" 13 3 3 170.53 1 78.51 183.98'
pinned unparsed.py '"" 4 4 4 664.21 2 74.03 173.13' '"unparsed.py" 4 4 4 - - - -'

# With the tests included, the index covers the same lines in both.
r=$TMP/with-tests
mkdir -p "$r"; cp "$FIXTURES/differ/inline_tests.rs" "$r/"
compare "$r" report --include-tests

# In a repository: paths from its root wherever the command runs, a path
# that parts the cells of a table, and a copy under another name.
r=$TMP/repository
mkdir -p "$r/lib"; git_q init -q "$r"
cp "$FIXTURES/same/orders.rs" "$r/lib/a|b.rs"
cp "$FIXTURES/same/orders.rs" "$r/lib/copy.rs"
cp "$FIXTURES/same/invoices.rs" "$r/lib/invoices.rs"
cp "$FIXTURES/same/shop.ex" "$r/shop.ex"
commit "$r" one
compare "$r" report
compare "$r" report --format json
compare "$r" report lib/
compare "$r/lib" report
compare "$r/lib" report ../shop.ex
compare "$r/lib" report --format json ./invoices.rs

# [dups] min_lines is the default of --min-lines, which wins over it, and
# [exclude] holds.
printf '[dups]\nmin_lines = 3\n[exclude]\nextensions = ["ex"]\n' > "$r/.kimun.toml"
compare "$r" report
compare "$r" report --min-lines 8 --format json
rm "$r/.kimun.toml"

# Outside a repository, paths from the directory analyzed.
mkdir -p "$TMP/no-repository/lib"; cp "$FIXTURES/same/shop.ex" "$TMP/no-repository/lib/"
compare "$TMP/no-repository" report
compare "$TMP" report no-repository

# A file that cannot be read is a warning, and the rest is reported.
chmod 000 "$r/lib/invoices.rs"
if ! cat "$r/lib/invoices.rs" > /dev/null 2>&1; then
  compare "$r" report --format short
fi
chmod 644 "$r/lib/invoices.rs"

# Usage errors exit with 2.
exits "$r" 2 report --top=-1
exits "$r" 2 report --top x
exits "$r" 2 report --min-lines=-1
exits "$r" 2 report --format nope
exits "$r" 2 report --include-ext rs --exclude-ext ex
exits "$r" 2 report lib shop.ex
exits "$r" 2 report --sort-by effort
exits "$r" 1 report --format github
exits "$r" 0 report --help

exit $status
