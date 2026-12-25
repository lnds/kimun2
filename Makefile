# km2: build, test, and quality gates.
# `make ci` is everything CI runs.

KAI ?= kai
KM  ?= km
KM2 := ./km2

.PHONY: build test fmt fmt-check lint toolchain gate-km gate-km2 gate \
	diff-km diff-matrix diff-files diff-refs diff-score diff-report diff-hotspots diff-knowledge \
	diff-km-slow score-files report-files hotspots-files knowledge-files bench corpus ci

# km2 builds with the latest kaikai and is compared with the latest km:
# both must be installed, and the versions found are printed, not required.
toolchain:
	@command -v $(KAI) >/dev/null || { echo "toolchain: $(KAI) not found; install the latest kaikai release"; exit 1; }
	@command -v $(KM) >/dev/null || { echo "toolchain: $(KM) not found; install the latest km release"; exit 1; }
	@echo "toolchain: $$($(KAI) --version | head -1)"
	@echo "toolchain: $$($(KM) --version | head -1)"

build: toolchain
	$(KAI) build -o $(KM2)

test: toolchain
	$(KAI) test

fmt:
	$(KAI) fmt .

fmt-check:
	$(KAI) fmt --check .

lint:
	$(KAI) lint .

# The reference gate, with the released km.
gate-km:
	@sh tools/quality-gate.sh $(KM)

# Dogfooding: the same gate with km2, over the commands km2 implements.
gate-km2: build
	@sh tools/quality-gate.sh $(KM2)

gate: gate-km gate-km2

# Differential tests: km and km2 on the same arguments, output compared
# byte for byte (tests/diff/*.args, one argument set per line), then each
# file of the language fixtures on its own, then the cases that need git
# history or a repository of their own, on those tools/diff-refs.sh,
# tools/diff-score.sh, tools/diff-report.sh, tools/diff-hotspots.sh and
# tools/diff-knowledge.sh build.
# They do not depend on each other: `make -j4 diff-km` runs them at once.
#
# CASES picks the argument sets by command, to try one alone:
# `make diff-matrix CASES=score`.
CASES ?= *

diff-km: diff-matrix diff-files diff-refs diff-score diff-report diff-hotspots diff-knowledge

diff-matrix: build
	@cat tests/diff/$(CASES).args | bash tools/diff-matrix.sh $(KM2)

diff-files: build
	@bash tools/diff-km.sh --km2 $(KM2) --files fixtures/lang && echo "SAME  loc per file, fixtures/lang"

diff-refs: build
	@bash tools/diff-refs.sh $(KM2)

diff-score: build
	@bash tools/diff-score.sh $(KM2)

diff-report: build
	@bash tools/diff-report.sh $(KM2)

diff-hotspots: build
	@bash tools/diff-hotspots.sh $(KM2)

diff-knowledge: build
	@bash tools/diff-knowledge.sh $(KM2)

# `score` compared with km file by file on a real tree, each difference
# traced to the metric behind it:
# `make score-files DIR=../kimun/src FILTERS="--include-ext rs"`.
score-files:
	@bash tools/score-files.sh --km2 $(KM2) $(DIR) $(FILTERS)

# `report` compared with km the same way, each difference traced to the
# command behind its section:
# `make report-files DIR=../kimun/src FILTERS="--include-ext rs"`.
report-files:
	@bash tools/report-files.sh --km2 $(KM2) $(DIR) $(FILTERS)

# `knowledge` compared with km file by file, author by author, on a
# repository with its history:
# `make knowledge-files DIR=../kimun FILTERS="--include-ext rs"`.
knowledge-files:
	@bash tools/knowledge-files.sh --km2 $(KM2) $(DIR) $(FILTERS)

# `hotspots` compared with km file by file, with each metric:
# `make hotspots-files DIR=.`.
hotspots-files:
	@bash tools/hotspots-files.sh --km2 $(KM2) $(DIR) $(FILTERS)

# Time and memory of a command against km, on the same arguments:
# `make bench DIR=../kimun/src ARGS="score --include-ext rs"`.
bench:
	@sh bench/compare.sh $(DIR) $(ARGS) -- $(ARGS)

# The differential cases too slow for ci (tests/diff/slow/*.args):
# `authors .` blames every file of this repository, the vendored parsers
# included.
diff-km-slow: build
	@cat tests/diff/slow/*.args | bash tools/diff-matrix.sh $(KM2)

# The language corpus (tests/corpus/repos.tsv): real repositories, two per
# language, fetched once and compared with km. Not part of ci: it needs
# the network and several gigabytes.
corpus: build
	@bash tools/corpus.sh --km2 $(KM2) fetch
	@bash tools/corpus.sh --km2 $(KM2) run

ci: toolchain fmt-check lint build test gate diff-km
