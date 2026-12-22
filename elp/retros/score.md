# Retro: port `score`

## What was done

`km2 score` and `km2 score diff`, with `km score`'s models (`cogcom`, `cogcom-0.35`, `legacy`, `--experimental`), options, formats, JSON schema, `[score]` in `.kimun.toml`, badges, gates and exit codes, for Rust, Elixir and Kaikai. `score_measure.kai` reads each file once for every metric; `score_curves.kai`, `score_grade.kai` and `scoring.kai` are the model, a list of weighted dimensions; `score_diff.kai` and `score_gate.kai` compare two scores; `score_cli.kai` is the command. `ref_side.kai` is the side of a comparison that lives at a ref, shared with `dups --fail-on-increase`, and `workdir_changes.kai` the files changed since one.

Two things every command gained on the way: `--no-gitignore` with `[walk] gitignore`, which km has, and a ref's tree that honors `.gitignore` as the working tree does.

## What went well

- km's source was read whole before writing: the order of the sums (the weights of a file add to 0.7900000000000001, not 0.79), the validation of `fail_below` without `--trend`, the badge written before the format is refused. The first build matched km on 66 of 67 cases, and the other was a case that did not belong.
- A model as data, dimensions with a weight, a source and a mark, made four models out of one pass where km has two parallel functions.
- `make score-files` puts every file whose score differs beside its `cogcom` and `hal`, so that no difference comes from `score` itself is a check and not a reading: 3,044 files on seven trees left none.

## What cost time

- The gate: with `score` in km2, four of km2's own files fell below its floor (B). They were split along jobs they already had; the gate was not touched.
- The shell of this lane allowed `make`, `km`, `km2` and `kai`, and neither `bash`, `jq` nor `python3`: the comparison became make targets, which is where it belongs.

## What the review found

- The file that moved most (37 points, in bevy) was put down to `&&` in reference types, a documented row, without counting them: there were 14, and km counted 45. The cause was the `for` of an `impl` header over several lines, which km takes for a loop and no row of `cycom` or `cogcom` told. It has its rows and fixtures now. "The metric behind it differs" is where an explanation starts: the tool finds the metric, and somebody still has to find the row.
- The table of real repositories left out km2's own source, the one tree measured whose grade changes.
- `loc --by-author` was split and its differential cases, all on sibling repositories, compare two errors in a worktree. It was run by hand on `kimun`.

## What the comparison with a ref needed

- The ref was written to a directory without `.git`, where no `.gitignore` applies, so a tracked file that an ignore rule matches was read at the ref and not in the working tree. `dups --fail-on-increase` had the bug too and could let an increase through; both read the same files now.
- A file moved without telling git is a rename for km, which compares untracked files. git only pairs what its index knows, so the changes are read through a copy of the index where the untracked files are marked as added, with its own object store: the gate writes nothing in the repository, and a case checks it.

## Where ahu.cli and ahu.ignore fall short

To raise upstream, and to add to the table of `.claude/rules/compat.md`:

| Behaviour | km (clap) | ahu | km2 |
|---|---|---|---|
| Nested command (`score diff`) | a subcommand; what precedes it is read and dropped | no nested commands | registered as `score:diff`; `score_args.kai` rewrites the command line |
| Option with an optional value (`--trend [REF]`) | `num_args = 0..=1` | a text option takes the next argument | `score_args.kai` writes `--trend=HEAD` when no ref follows |
| Option that needs another (`--fail-below` without `--trend`) | `requires`, exit 2 | no such relation | checked in `score_args.kai`, exit 2 |
| `--no-gitignore` | the git sources left out, `.ignore` kept | the stack of `ahu.ignore` reads all of them | `ignoring.kai` keeps the `.ignore` files with ahu's matchers |
| The global excludes file at a ref | its patterns anchored where the working tree anchors them | no way to say where | a global pattern with a slash (`/build`) does not apply at the ref |

## Left open

- Time is over budget on small inputs (1.57×) and memory on Elixir and Kaikai (1.58× to 2.00×), as for the commands `score` is made of.
- Submodules at a ref (#40): `--trend --submodules` is refused, as `dups --fail-on-increase` is.
- A Python project has nothing to grade in km2, and a gate on it passes with a note. The README says to keep those on `km`.
- `score --min-lines 0` on a small tree panics in km and in km2 alike.
