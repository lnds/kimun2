# Retro: port `miv`

## What was done

`km2 miv`, the verifysoft variant of the Maintainability Index, for Rust, Elixir and Kaikai, with `km miv`'s arguments, options, formats and JSON schema. `mi.kai` gives both variants their inputs; `mi_cli.kai` gives them the walk, the sort and the options; `miv.kai`, `miv_report.kai` and `miv_cli.kai` hold what is the variant's own.

## What went well

- The issue's estimate held: `mi.Read` already carried the line kinds, so the comment count was one fold away and the port was mostly formula and report.
- The differential tests caught two things a reading of the code had missed: km takes a negative index as zero in the weighted mean (`report_helpers::weighted_mi`), which never showed in `mi` because its scores are clamped; and the rule of the table is 53 columns past the path, not 54.
- The quality gate caught the duplication between `mi` and `miv` (the options of the command and the opening fields of the JSON entry) before review did; both are now shared.

## What cost time

- The worktree sits three levels below the repository, so the `../kimun` of `CLAUDE.md` and of `tests/diff/*.args` does not resolve. The differential suite was run with the paths rewritten.
- `.kaikai-version` pins 0.201.3 and the installed toolchain is 0.201.5; `make ci` was run with `KAI_VERSION=0.201.5`.
- `authors .` in `tests/diff/git.args` blames the vendored parsers and took over ten minutes on a loaded machine, twice.

## What to do differently

- Read km's shared helpers (`report_helpers.rs`), not only the command's directory, before porting a report: the totals row lives there.
- Run the quality gate before the first full `make ci`, since it is the cheap step that changes the shape of the code.

## Left open

- Memory is over budget (1.43× to 2.00×), as `mi` and `hal` are: the `hal` captures of a file are held as a list of records. Nothing in `miv` adds to it.
- `render` is the same shape in `hal_cli`, `mi_cli` and `miv_cli` (four formats, one error); it was left alone to keep the change inside the lane.
