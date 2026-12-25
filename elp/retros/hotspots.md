# Retro: port `hotspots`

## What was done

`km2 hotspots`, with `km hotspots`'s options, formats, JSON schema and exit codes. `hotspots.kai` holds the score, the order and the reports; `hotspots_cli.kai` reads the history with `churn`'s frequencies, measures only the files that have commits, and takes each complexity from the command that owns it: `indent.analyze`, `cycom_cli.measured` or `cogcom_cli.measured`.

## What the binary said that the interface does not

- The complexity of `indent` is the sum of the structural depths, not of the raw ones.
- A document (`--kind docs`, or `[kinds] docs`) is scored by its lines that are not blank, whatever `--complexity` says, and its `complexity_metric` is `lines`; the table takes its words from the files it shows, with others for a mix. Neither the help nor the ticket says so: the differential case with `--kind` over this repository found it.
- `[hotspots] complexity` with a name that is no metric is ignored without a word, while the flag is a usage error.
- `--since` is checked before the repository is looked up.
- A repository without commits is an error (`reference 'refs/heads/main' not found`), exit 1.
- A PATH that is a file is analyzed, and its path is written with a slash after it. km2 writes the path; the README has the row.
- The path column is as wide as the paths show, but padded by characters, so a wide name moves its row.

## What was compared

`make hotspots-files` on this repository (with its history), cargo, plausible, phoenix and kaikai: the commits, the languages and the indentation of all 3,283 files are km's, in the same order, and every other difference is one `km cycom` or `km cogcom` has with km2's. The corpus clones hold one commit each, so only this repository and the ones `tools/diff-hotspots.sh` builds exercise the count of commits.

## What cost time

- Kimün's source was not at hand: the behaviour was read from the released binary.
- `history_report.left` said it padded by characters and padded by bytes, as the stdlib does. Fixing it also corrects the tables of `churn`, `age`, `indent` and `tc` for a path that is not ASCII.
- km does not follow a rename the same way twice when the commits around it share a second: the repositories of the test give each commit its own time.

## Left open

- `churn` and the other git commands still refuse a PATH that is a file and exit 0 on a repository without commits, where km does not. `git.with_commits` and `ref_side.directory` are what they need.
- `indent` is 3× km on large generated C files, and `hotspots` inherits it.
