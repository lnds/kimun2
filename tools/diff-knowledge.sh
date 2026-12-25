#!/usr/bin/env bash
# Differential tests of `knowledge` on repositories built for them: files
# of several authors, some of them inactive, bots, `.mailmap`, revisions to
# ignore, lines moved between files, and the difference pinned by
# fixtures/knowledge/differ.
#
#   tools/diff-knowledge.sh [KM2]
#
# Exit status: 0 when every case matches, 1 otherwise.
set -u

FIXTURES=$(cd "$(dirname "$0")/../fixtures/knowledge" && pwd)
. "$(dirname "$0")/diff-refs-lib.sh"

NOW=$(date +%s)

# Commits everything in $r as author $1, whose email is $2, $3 days ago.
signed() {
  local at="$((NOW - $3 * 86400)) +0000"
  git_q -C "$r" add -A
  GIT_AUTHOR_NAME=$1 GIT_AUTHOR_EMAIL=$2 GIT_AUTHOR_DATE=$at GIT_COMMITTER_DATE=$at \
    git_q -C "$r" commit -qm "$1"
}

# Appends $2 lines of $1 to the file $3.
lines() {
  mkdir -p "$(dirname "$r/$3")"
  for i in $(seq 1 "$2"); do printf 'fn %s_%d() {}\n' "$1" "$i"; done >> "$r/$3"
}

# Every risk, shares that end in a half, ties, names of several widths, a
# person under two names, a person joined by .mailmap, and two bots.
r=$TMP/team
git_q init -q "$r"
lines ana 5 lib/half.rs; lines ana 12 lib/alone.rs; lines ana 2 lib/mixed.ex
printf 'Ana Rojas <ana@example.com> <old@example.com>\n' > "$r/.mailmap"
signed ana old@example.com 900
lines jose 3 lib/half.rs; lines jose 2 lib/mixed.ex; lines jose 7 shop.py
signed "José Ñandú" jose@example.com 800
lines yamada 2 lib/mixed.ex; lines yamada 4 wide.kai; lines yamada 1 shop.py
lines yamada 3 "lib/año_ñandú.rs"
signed "山田太郎" yamada@example.com 40
lines carla 2 lib/mixed.ex; lines carla 4 tie.c; lines carla 9 big.go
signed Carla carla@example.com 20
lines dana 2 lib/mixed.ex; lines dana 4 tie.c; lines dana 8 big.go
signed Dana DANA@example.com 10
lines dee 3 wide.kai; lines dee 6 lib/dee.rs
signed "Dana Díaz" dana@example.com 9
lines bump 9 bumped.rs; lines bump 30 lib/half.rs
signed "dependabot[bot]" support@example.com 5
lines renew 9 lib/renewed.rs; lines renew 9 lib/dee.rs
signed renovate "29139614+renovate[bot]@users.noreply.github.com" 4
printf 'not yet committed\n' > "$r/draft.rs"

# The cases below prove little on a history of one author.
people=$(git -C "$r" log --format=%aE | sort -u | wc -l | tr -d ' ')
if [ "$people" != 8 ]; then
  echo "DIFF  [team] $people authors, expected 8"
  status=1
fi

for by in concentration diffusion risk; do
  for mode in "" --summary; do
    compare "$r" knowledge --sort-by $by $mode
    compare "$r" knowledge --sort-by $by $mode --since 2y --format json
  done
done
for window in 7d 1m 2y; do
  compare "$r" knowledge --since $window
  compare "$r" knowledge --since $window --risk-only --sort-by risk
  compare "$r" knowledge --since $window --summary
  compare "$r" knowledge --since $window --bus-factor
  compare "$r" knowledge --since $window --bus-factor --format json
  compare "$r" knowledge --since $window --bus-factor --format short
done
for mode in "" --summary --bus-factor; do
  for format in table json short terse github codeclimate gitlab; do
    compare "$r" knowledge --format $format $mode
  done
  for top in 0 1 3 50; do
    compare "$r" knowledge $mode --top $top --since 1m
    compare "$r" knowledge $mode --top $top --since 1m --format json
  done
done
for pct in 1 2.5 33.3 62.5 99.9 5e1 .5 7. +20; do
  compare "$r" knowledge --bus-factor --bus-factor-threshold $pct
  compare "$r" knowledge --bus-factor --bus-factor-threshold $pct --format json
done
compare "$r" knowledge --author ana
compare "$r" knowledge --author ÑANDÚ
compare "$r" knowledge --author EXAMPLE.com --summary
compare "$r" knowledge --author dana --risk-only --since 7d
compare "$r" knowledge --author nobody
compare "$r" knowledge --author nobody --summary
compare "$r" knowledge --author nobody --format json
compare "$r" knowledge --author nobody --bus-factor
compare "$r" knowledge --bus-factor --summary
compare "$r" knowledge lib
compare "$r/lib" knowledge
compare "$r/lib" knowledge .. --include-ext rs --exclude-dir lib
compare "$r" knowledge --risk-only
compare "$r" knowledge --since soon
compare "$r" knowledge --since 90y

# Usage errors exit with 2.
for pct in 0 100 -5 abc nan inf ""; do
  exits "$r" 2 knowledge "--bus-factor-threshold=$pct"
done
exits "$r" 2 knowledge --top=-1
exits "$r" 2 knowledge --sort-by lines
exits "$r" 2 knowledge --format nope
exits "$r" 0 knowledge --help

# The commands that share the blame of many files, or the columns.
compare "$r" age
compare "$r" churn
compare "$r" authors
compare "$r" authors --since 1m --format json
compare "$r" loc --by-author
compare "$r" loc --by-author --format json

# A shallow clone says so once, with and without a window.
git_q clone -q --depth 2 "file://$r" "$TMP/shallow"
compare "$TMP/shallow" knowledge
compare "$TMP/shallow" knowledge --since 1y --bus-factor

# Lines moved to another file: of who wrote them, or of who moved them with
# --no-copies or [blame] copies = false. A setting of the wrong type
# discards the file, exclusions included.
r=$TMP/moved
git_q init -q "$r"
printf 'fn settle_the_invoices_of_the_month(ledger: Ledger) {}\nfn close_the_books_of_the_quarter(ledger: Ledger) {}\n' > "$r/a.rs"
lines rest 6 a.rs
signed Ana ana@example.com 30
head -2 "$r/a.rs" > "$r/core.rs"; tail -6 "$r/a.rs" > "$r/b.rs"; mv "$r/b.rs" "$r/a.rs"
signed Bruno bruno@example.com 20
compare "$r" knowledge --format json
compare "$r" knowledge --format json --no-copies
if [ "$(cd "$r" && "$KM2" knowledge --format json)" == "$(cd "$r" && "$KM2" knowledge --format json --no-copies)" ]; then
  echo "DIFF  [moved] --no-copies changes nothing"
  status=1
fi
for setting in false true '"no"'; do
  printf '[blame]\ncopies = %s\n[exclude]\npatterns = ["a.rs"]\n' "$setting" > "$r/.kimun.toml"
  compare "$r" knowledge --format json
  compare "$r" knowledge --format json --no-copies
done
rm "$r/.kimun.toml"

# Revisions to ignore, and a file of them git cannot read.
sed 's/{}/{ }/; s/ledger/book/g' "$r/core.rs" > "$r/new.rs"; mv "$r/new.rs" "$r/core.rs"
signed Carla carla@example.com 10
git -C "$r" rev-parse HEAD > "$r/.git-blame-ignore-revs"
compare "$r" knowledge --format json
echo "not a revision" > "$r/.git-blame-ignore-revs"
compare "$r" knowledge
compare "$r" knowledge --bus-factor

# Nothing to blame: no repository, no commit in the window, no code.
mkdir -p "$TMP/no-repository"; lines free 2 ../no-repository/a.rs
compare "$TMP/no-repository" knowledge
compare "$TMP/no-repository" knowledge missing
r=$TMP/no-commits
git_q init -q "$r"; lines new 2 a.rs
compare "$r" knowledge
compare "$r" knowledge --since 1y --bus-factor
r=$TMP/no-code
git_q init -q "$r"; echo "only words" > "$r/README.md"; : > "$r/empty.rs"
signed Ana ana@example.com 30
for mode in "" --summary --bus-factor; do
  for format in table json short terse; do
    compare "$r" knowledge --format $format $mode
  done
done
compare "$r" knowledge --kind docs

# A PATH that is a file: km asks git for it as a directory.
r=$TMP/differ
cp -R "$FIXTURES/differ" "$r"; git_q init -q "$r"
signed Ana ana@example.com 30
differ "$r" "warning: blame one_file.rs/: the path 'one_file.rs' exists but is not a tree; class=Tree (14); code=NotFound (-3)
knowledge files:0 critical:0 loss_risk:0
exit 0" "knowledge files:1 critical:1 loss_risk:0
exit 0" knowledge --format short one_file.rs

exit $status
