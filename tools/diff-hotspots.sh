#!/usr/bin/env bash
# Differential tests of `hotspots`, which needs history: builds small
# repositories in a temporary directory from the code of fixtures/hotspots
# and compares km and km2 on them, output and exit code.
#
#   tools/diff-hotspots.sh [KM2]
#
# Exit status: 0 when every case matches, 1 otherwise.
set -u

FIXTURES=$(cd "$(dirname "$0")/../fixtures/hotspots" && pwd)
. "$(dirname "$0")/diff-refs-lib.sh"

# Every commit has a time of its own, all within the last hour: km follows
# a rename or not when the commits around it share one.
clock=$(($(date +%s) - 3600))
commit() {
  clock=$((clock + 1))
  git_q -C "$1" add -A
  GIT_COMMITTER_DATE="${dated:-@$clock +0000}" git_q -C "$1" commit -qm "$2"
}

# Appends a line of comment to a file $2 times, each a commit.
touched() {
  local i
  for i in $(seq 1 "$2"); do printf '%s\n' "$3 $i" >> "$r/$1"; commit "$r" "$1 $i"; done
}

# Every language, tests, generated files, ties, a rename and wide names.
r=$TMP/history
mkdir -p "$r"; git_q init -q "$r"
cp -R "$FIXTURES/same/." "$r/"
mkdir "$r/tests"; cp "$r/orders.rs" "$r/tests/orders_test.rs"
cp "$r/orders.rs" "$r/código 数据.rs"
printf '// @generated\nfn made() {\n    one();\n}\n' > "$r/made.rs"
printf '// only a note\n' > "$r/note.rs"
commit "$r" one
touched orders.rs 3 //
touched report.py 5 '#'
touched shop.ex 2 '#'
git_q -C "$r" mv words.kai lexicon.kai; commit "$r" renamed
touched lexicon.kai 1 '#'

compare "$r" hotspots
compare "$r" hotspots --complexity indent
for format in json short terse; do compare "$r" hotspots --format "$format"; done
for metric in cycom cogcom; do
  for format in table json short terse; do
    compare "$r" hotspots --complexity "$metric" --format "$format" \
      --include-ext rs --include-ext ex --include-ext kai
  done
done
for by in score commits complexity; do
  compare "$r" hotspots --sort-by "$by"
  compare "$r" hotspots --sort-by "$by" --format json
  compare "$r" hotspots --sort-by "$by" --format short
done
for format in table json short terse; do
  compare "$r" hotspots --top 1 --format "$format"
  compare "$r" hotspots --top 0 --format "$format"
  compare "$r" hotspots --include-ext none --format "$format"
  compare "$r" hotspots --since 1d --format "$format"
done
compare "$r" hotspots --include-tests
compare "$r" hotspots --include-tests --complexity cogcom --include-ext rs --format json

# Documents are scored by their lines, under any metric; the table names
# the metric of the files it shows.
touched guide.md 6 ''
printf 'FROM scratch\n' > "$r/Dockerfile"
printf '\n  \n\n' > "$r/blank.md"; : > "$r/empty.md"; printf '\t\r\ntext\r\n' > "$r/crlf.txt"
commit "$r" infra
for metric in indent cycom cogcom; do
  for kinds in docs docs,infra; do
    compare "$r" hotspots --complexity "$metric" --kind "$kinds"
    compare "$r" hotspots --complexity "$metric" --kind "$kinds" --format json
  done
  compare "$r" hotspots --complexity "$metric" --kind docs,code --exclude-ext py
  compare "$r" hotspots --complexity "$metric" --kind docs,code --exclude-ext py --format json
  compare "$r" hotspots --complexity "$metric" --kind docs,code --exclude-ext py --top 1
done
compare "$r" hotspots --kind all
compare "$r" hotspots --kind all --sort-by commits --top 2 --format short
printf '[kinds]\ndocs = ["orders.rs"]\ncode = ["*.md"]\n' > "$r/.kimun.toml"
compare "$r" hotspots
compare "$r" hotspots --format json
compare "$r" hotspots --kind docs --format json
compare "$r" hotspots --kind docs --include-tests --format json
rm "$r/.kimun.toml"
compare "$r" hotspots -E '*.rs' --exclude-ext py
compare "$r" hotspots --list-excluded
compare "$r" hotspots tests
compare "$r" hotspots tests --include-tests
compare "$r/tests" hotspots ..
compare "$r/tests" hotspots --include-tests --format json
printf 'fn fresh() {\n    if one() {\n        two();\n    }\n}\n' > "$r/untracked.rs"
compare "$r" hotspots
compare "$r" hotspots untracked.rs
compare "$r" hotspots nonexistent

# The other tables that pad a path as this one does.
for command in churn age indent; do compare "$r" "$command"; done
compare "$r" tc --min-degree 1 --min-shared 1

# --since is read, and its errors come first.
compare "$r" hotspots --since 6
compare "$r" hotspots --since 6x --format github
compare "$r" hotspots --since 0d
compare "$r" hotspots --since 0d --format json

# Formats of the CI-facing commands alone.
for format in github codeclimate gitlab; do compare "$r" hotspots --format "$format"; done
compare "$r" hotspots --format github --include-ext none
compare "$r" hotspots --format github --since 0d

# [hotspots] complexity is the default of --complexity, which wins over it.
for value in cycom cogcom indent CYCOM other ''; do
  printf '[hotspots]\ncomplexity = "%s"\n[exclude]\nextensions = ["py"]\n' "$value" > "$r/.kimun.toml"
  compare "$r" hotspots
  compare "$r" hotspots --format json
  compare "$r" hotspots --complexity cogcom --format short
done
printf '[hotspots]\ncomplexity = 3\n' > "$r/.kimun.toml"
compare "$r" hotspots
rm "$r/.kimun.toml"

# A window that leaves commits out: two old, one new.
r=$TMP/window
mkdir -p "$r"; git_q init -q "$r"; cp "$FIXTURES/same/orders.rs" "$r/"
dated="2020-01-01T10:00:00Z" commit "$r" one
printf '// old\n' >> "$r/orders.rs"; dated="2020-02-01T10:00:00Z" commit "$r" two
cp "$FIXTURES/same/shop.ex" "$r/"; printf '// new\n' >> "$r/orders.rs"; commit "$r" three
compare "$r" hotspots
compare "$r" hotspots --since 1m
compare "$r" hotspots --since 1y --format json

# More files than a table lists.
r=$TMP/many
mkdir -p "$r"; git_q init -q "$r"
for i in $(seq 10 34); do cp "$FIXTURES/same/orders.rs" "$r/o$i.rs"; done
printf 'deeply\n' > "$r/a.rs"; mkdir "$r/a_much_longer_directory_name_to_widen_the_table"
cp "$FIXTURES/same/shop.ex" "$r/a_much_longer_directory_name_to_widen_the_table/"
commit "$r" one
compare "$r" hotspots
compare "$r" hotspots --format json
compare "$r" hotspots --top 100

# A shallow clone, a repository without commits, and none.
git_q clone -q --depth 1 "file://$TMP/history" "$TMP/shallow"
compare "$TMP/shallow" hotspots
mkdir -p "$TMP/unborn" "$TMP/no-repository"
git_q init -q "$TMP/unborn"
cp "$FIXTURES/same/orders.rs" "$TMP/unborn/"; cp "$FIXTURES/same/orders.rs" "$TMP/no-repository/"
compare "$TMP/unborn" hotspots
compare "$TMP/unborn" hotspots --format json
compare "$TMP/no-repository" hotspots
compare "$TMP/no-repository" hotspots --since x

# A submodule, left out unless asked for.
r=$TMP/submodule
mkdir -p "$r"; git_q init -q "$r"; cp "$FIXTURES/same/orders.rs" "$r/"
git_q -C "$r" submodule add -q "$TMP/window" sub; commit "$r" one
compare "$r" hotspots
compare "$r" hotspots --submodules --format json

# What the score inherits from the metrics km2 reads better, a language it
# has no grammar for, and a PATH that is a file, which km writes with a
# slash after its name: each file changed twice.
r=$TMP/differ
mkdir -p "$r/lib"; git_q init -q "$r"; cp "$FIXTURES/differ"/* "$r/"
cp "$FIXTURES/same/orders.rs" "$r/lib/"
commit "$r" one
for f in decisions.rs nesting.rs lib/orders.rs; do printf '// two\n' >> "$r/$f"; done
printf '# two\n' >> "$r/unparsed.py"; commit "$r" two
compare "$r" hotspots
compare "$r" hotspots --format json
differ "$r" "hotspots top:decisions.rs score:6 commits:2 cx:3
exit 0" "hotspots top:decisions.rs score:2 commits:2 cx:1
exit 0" hotspots --complexity cycom --format short -E nesting.rs -E 'lib/*' -E '*.py'
differ "$r" "hotspots top:nesting.rs score:4 commits:2 cx:2
exit 0" "hotspots top:nesting.rs score:6 commits:2 cx:3
exit 0" hotspots --complexity cogcom --format short -E decisions.rs -E 'lib/*' -E '*.py'
for metric in cycom cogcom; do
  differ "$r" "unparsed.py
exit 0" "-
exit 0" hotspots --complexity "$metric" --format terse --include-ext py
done
differ "$r" "lib/orders.rs/
exit 0" "lib/orders.rs
exit 0" hotspots --format terse lib/orders.rs
differ "$r/lib" "hotspots top:lib/orders.rs/ score:18 commits:2 cx:9
exit 0" "hotspots top:lib/orders.rs score:18 commits:2 cx:9
exit 0" hotspots --complexity cycom --format short ./orders.rs

# Usage errors exit with 2.
r=$TMP/history
exits "$r" 2 hotspots --top=-1
exits "$r" 2 hotspots --top x
exits "$r" 2 hotspots --sort-by path
exits "$r" 2 hotspots --complexity hal
exits "$r" 2 hotspots --format nope
exits "$r" 2 hotspots --include-ext rs --exclude-ext ex
exits "$r" 2 hotspots orders.rs shop.ex
exits "$r" 1 hotspots --format github
exits "$r" 0 hotspots --help

exit $status
