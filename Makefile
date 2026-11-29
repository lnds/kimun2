# km2: build, test, and quality gates.
# `make ci` is everything CI runs.

KAI ?= kai
KM  ?= km
KM2 := ./km2

.PHONY: build test fmt fmt-check lint toolchain gate-km gate-km2 gate diff-km diff-km-slow corpus ci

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
# history, on repositories tools/diff-refs.sh builds.
diff-km: build
	@cat tests/diff/*.args | bash tools/diff-matrix.sh $(KM2)
	@bash tools/diff-km.sh --km2 $(KM2) --files fixtures/lang && echo "SAME  loc per file, fixtures/lang"
	@bash tools/diff-refs.sh $(KM2)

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
