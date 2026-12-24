# Retro: port `report`

## What was done

`km2 report`, with `km report`'s options, formats, JSON schema and exit codes. `report_measure.kai` reads, classifies and parses each file once and emits a `FileMeasured` event; `report_fold.kai` folds the events into the sections with henua's `aggregate.fold_events`, the first use of henua in km2; `report_sections.kai` holds, for each section that lists files, its text, its columns and its JSON side by side; `report_output.kai` writes the formats and `report_cli.kai` is the command. `tree_walk.measured_all` hands a command every file, those without a grammar included.

## What the binary said that the interface does not

- A file whose content was read already, under another path, is left out of every section and not only of the lines. The fold does it, since the workers do not share what they have seen.
- The lines by language read what the metrics of code read (no documents, no generated files), and count the inline Rust tests the other sections leave out.
- `--full` is the largest 64-bit unsigned count, printed as such in the text and in JSON. A kaikai `Int` does not hold it.
- A `|` in a path is escaped in the tables.
- The index of a Rust file with inline tests is not the one of `km mi`: km's `report` divides by lines whose operators it did not count. km2 keeps the index of `mi`, and the README has the row.

## What went well

- Each difference between the two reports is explained by a command, and `make report-files` checks that: on the 3,564 Rust, Elixir and Kaikai files of seven trees (km2's `src`, cargo, bevy, phoenix, hexpm, plausible, the kaikai stdlib) every section km2 reports is what its own command says, and what differs from km differs in the command too, or is an index of inline tests.

## What cost time

- Kimün's source was not at hand in this lane, nor was the network: the behaviour was read from the released binary, option by option, and from the corpus.

## Left open

- Memory is over budget on Elixir and Kaikai (1.53× to 1.77×), as for `score`.
- `mi`, `hal`, `cycom` and the other commands name a file given as `./dir/file.rs` with its `./`, where km does not. `score` and `report` look the repository up from the directory that holds the file, and the others should.
- `report --min-lines 0` on a small tree panics in km and in km2 alike, as `score` does.
