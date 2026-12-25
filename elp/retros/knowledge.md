# Retro: port `knowledge`

## What was done

`km2 knowledge`, with `km knowledge`'s options, formats, JSON schema and exit codes, `--no-copies` and `[blame] copies` included, which km 0.54.0 has and the ticket did not list. `knowledge.kai` holds the ownership of files and authors, `bus_factor.kai` the bus factor, each with its report beside it, and `knowledge_cli.kai` is the command. `blame.kai` blames many files at once for `knowledge`, `authors` and `loc --by-author`.

## What the binary said that the interface does not

- With `--summary`, an author goes by the name on the first of their files in the order of `--sort-by`, not of the walk.
- The author of a summary is padded twice, by columns and then by characters, which shows on names in wide characters.
- A PATH that is a file finds nothing, after a warning. km2 measures it, and the README has the row.

## What cost time

- The first repository built for the tests had one author: `GIT_AUTHOR_NAME` in the environment wins over `-c user.name`, and every case passed. The script now sets the variables and checks how many authors there are.

## Left open

- `authors` and `loc --by-author` have no `--no-copies` yet, and do not read `[blame] copies`.
- `tests/diff/git.args` compares on `../kimun` and `../minerva`: where they are missing both tools fail alike and the case says SAME.
- `churn`, `age`, `authors` and `tc` still refuse a PATH that is a file, exit 1, where km exits 0: its `churn` and `age` measure the file, its `authors` warns and finds nothing.
- `process.wait(c) == Ok(Exited(0))` compiles and is false for a program that exited with 0; `match` works. To be reported to kaikai with a repro.
