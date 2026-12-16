# DSA-C build. Run `make` (or `make help`) to list the targets.
#
# - Written for GNU Make 4.3 (dev container). It avoids 4.x-only features so that
#   `make bench` also works with the GNU Make 3.81 that macOS ships (native timing).
# - Everything is discovered from the folder layout: adding a structure, test,
#   problem or benchmark needs no edit here. Each folder's README gives its rules.
# - This file is infrastructure (generated with AI help); the code it builds is own work.

.DEFAULT_GOAL := help
SHELL := /bin/sh
MAKEFLAGS += --no-builtin-rules
.SUFFIXES:
.DELETE_ON_ERROR:

# ---------------------------------------------------------------------------
# Compiler and the build check (study plan, 03-method "Build check")
# ---------------------------------------------------------------------------
# CC defaults to `cc` inside Make, so `CC ?= clang` would never apply.
# Use clang unless CC was set on the command line or in the environment.
ifeq ($(origin CC),default)
CC = clang
endif

# C standard, passed as -std=$(STD) (the same variable as in c-study).
STD ?= c23

# GCC before 14 has neither -std=c23 nor <stdckdint.h>: stop now with a hint
# instead of failing on the first file. Any clang passes (e.g. CC=clang-19).
CC_VERSION_LINE := $(shell $(CC) --version 2>/dev/null | head -n 1)
CC_GCC_MAJOR    := $(if $(findstring clang,$(CC_VERSION_LINE)),,$(firstword $(subst ., ,$(shell $(CC) -dumpversion 2>/dev/null))))
ifneq ($(shell [ "$(CC_GCC_MAJOR)" -lt 14 ] 2>/dev/null && echo old),)
$(error CC=$(CC) is GCC $(CC_GCC_MAJOR). This library needs C23 and <stdckdint.h>, which need GCC 14 or later. Use the default (clang) or a newer GCC, e.g. CC=gcc-14. The container's GCC 13 is there for -fanalyzer and CS:APP)
endif

# Phases 0-1: conversion warnings are printed but do not fail the build.
# Set CONVERSION_ERRORS=1 (here, or `make ... CONVERSION_ERRORS=1`) once the
# Phase 0 retro agrees; conversion warnings then become errors.
CONVERSION_ERRORS ?= 0

WARNINGS = -Wpedantic -Wall -Wextra -Werror -Wconversion -Wsign-conversion
ifeq ($(CONVERSION_ERRORS),0)
WARNINGS += -Wno-error=conversion -Wno-error=sign-conversion
else ifneq ($(CONVERSION_ERRORS),1)
$(error CONVERSION_ERRORS must be 0 (conversion warnings stay warnings) or 1 (they fail the build), not '$(CONVERSION_ERRORS)')
endif

CPPFLAGS = -Iinclude -Iharness
CFLAGS   = -std=$(STD) $(WARNINGS)
DEPFLAGS = -MMD -MP
LDLIBS   = -lm

# Build variants. Each one has its own folder under build/, so objects never mix.
# Its extra flags are FLAGS_<variant>.
#   dev    no sanitizers, cost counters on           make build, make test
#   asan   ASan + UBSan, cost counters on            make test-asan, test-props, problems
#   bench  -O2, asserts and cost counters off        make bench
VARIANTS    = dev asan bench
SANITIZERS  = -fsanitize=address,undefined -fno-sanitize-recover=all -fno-omit-frame-pointer -g
FLAGS_dev   = -O0 -g -DDSA_COUNTERS
FLAGS_asan  = -O1 $(SANITIZERS) -DDSA_COUNTERS
FLAGS_bench = -O2 -g -DNDEBUG
BUILD       = build

# $(call compile_cmd,<variant>): the variant's full compiler command, without files.
compile_cmd = $(CC) $(CPPFLAGS) $(CFLAGS) $(FLAGS_$(1))

# Sanitizer runtime options (an existing environment value wins).
export ASAN_OPTIONS  ?= detect_leaks=1
export UBSAN_OPTIONS ?= print_stacktrace=1

# ---------------------------------------------------------------------------
# Seeds. Every test process gets DSA_SEED (an unsigned decimal that fits in
# uint64_t) in its environment. The harness reads it and prints it in every
# DSA-FAIL line (contract: hub docs/dsa/harness-spec.md section 4).
#   SEED unset    fixed mode: each seed in FIXED_SEEDS
#   SEED=<n>      replay: that seed only
#   SEED=random   test-props only: a fresh seed from /dev/urandom, printed first
# SEED is read from the make command line only: a SEED left exported in your
# shell would silently change which seeds run, so it is an error.
# ---------------------------------------------------------------------------
FIXED_SEEDS ?= 1 2 3
SEED        ?=
ifneq ($(filter environment%,$(origin SEED)),)
$(error SEED=$(SEED) comes from your shell environment. Pass it on the make command line instead (make test-props SEED=<n>) and run `unset SEED`)
endif
ifeq ($(strip $(FIXED_SEEDS)),)
$(error FIXED_SEEDS is empty: give at least one seed, e.g. FIXED_SEEDS="1 2 3")
endif
ifneq ($(shell printf '%s' '$(FIXED_SEEDS)' | tr -d '0-9 '),)
$(error FIXED_SEEDS must be decimal integers separated by spaces, e.g. FIXED_SEEDS="1 2 3", not '$(FIXED_SEEDS)')
endif
ifneq ($(filter-out random,$(SEED)),)
ifneq ($(shell printf '%s' '$(SEED)' | tr -d '0-9'),)
$(error SEED must be one decimal integer or 'random', not '$(SEED)')
endif
endif
# test, test-asan and problems use one seed: SEED=<n> if given, else the first fixed seed.
SUITE_SEED = $(if $(filter-out random,$(SEED)),$(SEED),$(firstword $(FIXED_SEEDS)))

# Time limit for one test run, in seconds. A run that hits it fails as a timeout.
TEST_TIMEOUT ?= 120
ifneq ($(shell printf '%s' '$(TEST_TIMEOUT)' | tr -d '0-9'),)
$(error TEST_TIMEOUT must be a whole number of seconds, e.g. TEST_TIMEOUT=300, not '$(TEST_TIMEOUT)')
endif
ifeq ($(strip $(TEST_TIMEOUT)),)
$(error TEST_TIMEOUT is empty: give a whole number of seconds, e.g. TEST_TIMEOUT=300)
endif

# ---------------------------------------------------------------------------
# Discovery (wildcards only)
# ---------------------------------------------------------------------------
HEADERS      := $(wildcard include/dsa/*.h harness/*.h)
DSA_SRCS     := $(wildcard src/*/*.c)
HARNESS_SRCS := $(wildcard harness/*.c)

# tests/<structure>/<kind>_<name>.c: one file, one binary (tests/README.md)
UNIT_TESTS  := $(wildcard tests/*/unit_*.c)
PROP_TESTS  := $(wildcard tests/*/prop_*.c)
COST_TESTS  := $(wildcard tests/*/cost_*.c)
ALLOC_TESTS := $(wildcard tests/*/alloc_*.c)
STAT_TESTS  := $(wildcard tests/*/stat_*.c)
SUITE_TESTS := $(UNIT_TESTS) $(PROP_TESTS) $(COST_TESTS) $(ALLOC_TESTS)
SEEDED_TESTS := $(PROP_TESTS) $(COST_TESTS)
ALL_TESTS   := $(SUITE_TESTS) $(STAT_TESTS)

# problems/L<n>/L<n>-P<nn>-<slug>/ : built when the folder has a test.c.
# Any path component starting with "_" (e.g. problems/_template) is skipped.
no_underscore = $(foreach f,$(1),$(if $(filter _%,$(subst /, ,$(f))),,$(f)))
PROBLEM_DIRS     := $(call no_underscore,$(patsubst %/test.c,%,$(wildcard problems/L*/L*-P*-*/test.c)))
PENDING_PROBLEMS := $(filter-out $(PROBLEM_DIRS),$(call no_underscore,$(patsubst %/,%,$(dir $(wildcard problems/L*/L*-P*-*/README.md)))))

# bench/<structure>/<name>.c: one file, one binary
BENCH_SRCS := $(wildcard bench/*/*.c)
BENCH_DIRS := $(sort $(dir $(BENCH_SRCS)))

# Strays, for layout-check: .c and .h files (at any depth) that discovery above
# would never compile or check. Headers next to the .c files that include them
# are fine in src/<structure>/ and in a problem folder.
LAYOUT_FILES   := $(sort $(shell find src harness include tests bench problems -name '*.[ch]' 2>/dev/null))
STRAY_SRC      := $(filter-out $(DSA_SRCS) $(wildcard src/*/*.h),$(filter src/%,$(LAYOUT_FILES)))
STRAY_HARNESS  := $(filter-out $(HARNESS_SRCS) $(wildcard harness/*.h),$(filter harness/%,$(LAYOUT_FILES)))
STRAY_INCLUDE  := $(filter-out $(wildcard include/dsa/*.h),$(filter include/%,$(LAYOUT_FILES)))
STRAY_TESTS    := $(filter-out $(ALL_TESTS) $(wildcard tests/*/*.h),$(filter tests/%,$(LAYOUT_FILES)))
STRAY_BENCH    := $(filter-out $(BENCH_SRCS),$(filter bench/%,$(LAYOUT_FILES)))
STRAY_PROBLEMS := $(call no_underscore,$(filter-out $(wildcard problems/L*/L*-P*-*/*.[ch]),$(filter problems/%,$(LAYOUT_FILES))))

# Path helpers: $(call objs,<variant>,<sources>) and friends.
objs = $(patsubst %.c,$(BUILD)/$(1)/%.o,$(2))
bins = $(patsubst %.c,$(BUILD)/$(1)/%,$(2))
problem_bins = $(addprefix $(BUILD)/$(1)/,$(addsuffix /test,$(PROBLEM_DIRS)))
# Every test, problem and benchmark links all harness and library objects.
# They are plain object files (no archive), so their order on the link line does not matter.
lib_objs = $(call objs,$(1),$(HARNESS_SRCS) $(DSA_SRCS))

# $(call run_tests,<binaries>,<seeds>): run each binary once per seed with
# DSA_SEED set, under `timeout` when it exists (macOS has none). Report every
# failure with its replay command, then fail if any failed.
# `timeout` exits with 124 when the time limit stops the test.
run_tests = fail=0; \
    limit=; if command -v timeout >/dev/null 2>&1; then limit="timeout -k 5 $(TEST_TIMEOUT)"; fi; \
    for seed in $(2); do \
      for t in $(1); do \
        DSA_SEED=$$seed $$limit ./$$t; status=$$?; \
        if [ $$status -eq 0 ]; then echo "PASS $$t  DSA_SEED=$$seed"; \
        elif [ $$status -eq 124 ] && [ -n "$$limit" ]; then \
          echo "FAIL $$t  DSA_SEED=$$seed  (timeout after $(TEST_TIMEOUT)s)  replay: DSA_SEED=$$seed ./$$t"; fail=1; \
        else echo "FAIL $$t  DSA_SEED=$$seed  (exit status $$status)  replay: DSA_SEED=$$seed ./$$t"; fail=1; fi; \
      done; \
    done; \
    test $$fail -eq 0

# $(call run_or_say,<binaries>,<seeds>,<message if there is nothing to run>)
run_or_say = if [ -z "$(strip $(1))" ]; then echo "$(3)"; else $(call run_tests,$(1),$(2)); fi

# ---------------------------------------------------------------------------
# Targets
# ---------------------------------------------------------------------------
.PHONY: help build test test-asan test-props problems bench bench-guard bench-predictions \
        check clean header-check layout-check smoke FORCE

help:
	@echo "DSA-C make targets (details in README.md)"
	@echo ""
	@echo "  help          this list (default)"
	@echo "  build         -Werror build of everything in the dev variant (nothing runs);"
	@echo "                runs layout-check and header-check first"
	@echo "  test          fast tier: unit_ prop_ cost_ alloc_ tests, no sanitizers"
	@echo "  test-asan     the same tests under ASan + UBSan                       [CI: test]"
	@echo "  test-props    prop_ cost_ stat_ tests, ASan + UBSan, FIXED_SEEDS       [CI: props-fixed]"
	@echo "                SEED=<n> replays one seed; SEED=random draws and prints one [CI: props-random]"
	@echo "  problems      every problems/L<n>/L<n>-P<nn>-<slug>/test.c, ASan + UBSan [CI: problems]"
	@echo "  bench         build benchmarks at -O2 (refused in CI and Codespaces, and for"
	@echo "                a bench/<structure>/ folder without predictions.md)"
	@echo "  layout-check  fails on any .c or .h file that discovery would never build or check"
	@echo "  header-check  each include/dsa/<name>.h and harness/<name>.h compiles alone, with and"
	@echo "                without -DDSA_COUNTERS, and has the guard DSA_<NAME>_H or DSA_HARNESS_<NAME>_H"
	@echo "  smoke         toolchain smoke test (ci/smoke): C23, sanitizers, symbolized reports [CI: smoke]"
	@echo "  check         the CI steps, in CI order: smoke build test-asan test-props (fixed, then"
	@echo "                random) problems. Stops at the first failing step; CI runs every"
	@echo "                test step once build passes and reports each."
	@echo "  clean         remove build/"
	@echo ""
	@echo "Variables (current value):"
	@echo "  CC=$(CC)  STD=$(STD)   (clang, or GCC 14 or later)"
	@echo "  CONVERSION_ERRORS=$(CONVERSION_ERRORS)   (1 = conversion warnings fail the build)"
	@echo "  FIXED_SEEDS=$(FIXED_SEEDS)  SEED=$(SEED)   (SEED only on the make command line)"
	@echo "  TEST_TIMEOUT=$(TEST_TIMEOUT)   (seconds per test run)"

# The C23 build check: every source, test, problem and benchmark compiles with -Werror.
build: layout-check header-check $(call lib_objs,dev) $(call bins,dev,$(ALL_TESTS) $(BENCH_SRCS)) $(call problem_bins,dev)
	@if [ -z "$(strip $(DSA_SRCS) $(HARNESS_SRCS) $(ALL_TESTS) $(BENCH_SRCS) $(PROBLEM_DIRS))" ]; then \
	  echo "build: nothing to compile yet (no sources in src/ harness/ tests/ bench/ problems/)"; \
	else echo "build: ok"; fi

# Fails when a .c or .h file sits where it would never be built or checked.
# Each message says where such a file belongs.
layout-check:
	@bad=0; \
	for f in $(STRAY_SRC); do bad=1; \
	  echo "layout-check: $$f: library code goes in src/<structure>/<name>.c (private headers next to it); public headers go in include/dsa/"; done; \
	for f in $(STRAY_HARNESS); do bad=1; \
	  echo "layout-check: $$f: the harness is flat: harness/<name>.c and harness/<name>.h, no subfolders"; done; \
	for f in $(STRAY_INCLUDE); do bad=1; \
	  echo "layout-check: $$f: public headers are include/dsa/<name>.h; .c files go in src/<structure>/"; done; \
	for f in $(STRAY_TESTS); do bad=1; \
	  echo "layout-check: $$f: a test is tests/<structure>/<kind>_<name>.c, kind = unit prop cost alloc stat; private headers tests/<structure>/<name>.h are allowed; shared test code goes in harness/"; done; \
	for f in $(STRAY_BENCH); do bad=1; \
	  echo "layout-check: $$f: a benchmark is bench/<structure>/<name>.c, one file per binary; shared code goes in harness/"; done; \
	for f in $(STRAY_PROBLEMS); do bad=1; \
	  echo "layout-check: $$f: a problem's files go directly in problems/L<n>/L<n>-P<nn>-<slug>/"; done; \
	if [ $$bad -ne 0 ]; then echo "layout-check: FAIL: move or rename the files above (each folder's README.md has its layout)"; exit 1; fi

# Each header must compile alone, also when included twice (so its guard works),
# with and without -DDSA_COUNTERS, and its guard must be named after its path:
#   include/dsa/<name>.h -> DSA_<NAME>_H        harness/<name>.h -> DSA_HARNESS_<NAME>_H
header-check:
	@if [ -z "$(strip $(HEADERS))" ]; then echo "header-check: nothing to check yet (no include/dsa/*.h or harness/*.h)"; fi
	@for h in $(HEADERS); do \
	  name=$$(basename $$h .h | tr 'a-z' 'A-Z'); \
	  case $$h in harness/*) guard=DSA_HARNESS_$${name}_H ;; *) guard=DSA_$${name}_H ;; esac; \
	  if ! grep -Eq "^#[[:space:]]*ifndef[[:space:]]+$$guard[[:space:]]*$$" $$h \
	     || ! grep -Eq "^#[[:space:]]*define[[:space:]]+$$guard[[:space:]]*$$" $$h; then \
	    echo "header-check: FAIL $$h: its include guard must be $$guard (#ifndef $$guard, #define $$guard)"; exit 1; fi; \
	  inc=$${h#include/}; inc=$${inc#harness/}; \
	  for defs in "" -DDSA_COUNTERS; do \
	    printf '#include "%s"\n#include "%s"\ntypedef int header_check_tu;\n' "$$inc" "$$inc" \
	      | $(CC) $(CPPFLAGS) $(CFLAGS) $$defs -x c -fsyntax-only - \
	      || { echo "header-check: FAIL $$h (extra flags: $${defs:-none}): it must compile on its own (include what it uses) and survive a second include"; exit 1; }; \
	  done; \
	  echo "header-check: ok   $$h"; \
	done

test: $(call bins,dev,$(SUITE_TESTS))
	@$(call run_or_say,$(call bins,dev,$(SUITE_TESTS)),$(SUITE_SEED),test: nothing to run yet (no tests/<structure>/unit_ prop_ cost_ or alloc_ files))

test-asan: $(call bins,asan,$(SUITE_TESTS))
	@$(call run_or_say,$(call bins,asan,$(SUITE_TESTS)),$(SUITE_SEED),test-asan: nothing to run yet (no tests/<structure>/unit_ prop_ cost_ or alloc_ files))

# Statistical (stat_) tests run only with the pinned FIXED_SEEDS: their tolerance
# is calibrated, so a random seed could fail them by chance (03-method, Break).
test-props: $(call bins,asan,$(SEEDED_TESTS) $(STAT_TESTS))
ifeq ($(SEED),)
	@echo "test-props: fixed mode, FIXED_SEEDS=$(FIXED_SEEDS) (prop_ cost_ stat_)"
	@$(call run_or_say,$(call bins,asan,$(SEEDED_TESTS) $(STAT_TESTS)),$(FIXED_SEEDS),test-props: nothing to run yet (no prop_ cost_ or stat_ tests; the harness that reads DSA_SEED is row H))
else ifeq ($(SEED),random)
	@seed=$$(od -An -N8 -tu8 /dev/urandom | tr -d ' \n'); \
	echo "test-props: random mode, DSA_SEED=$$seed (replay: make test-props SEED=$$seed); stat_ tests excluded"; \
	$(call run_or_say,$(call bins,asan,$(SEEDED_TESTS)),$$seed,test-props: nothing to run yet (no prop_ or cost_ tests; the harness that reads DSA_SEED is row H))
else
	@echo "test-props: replay mode, DSA_SEED=$(SEED) (prop_ cost_; stat_ tests run only with FIXED_SEEDS)"
	@$(call run_or_say,$(call bins,asan,$(SEEDED_TESTS)),$(SEED),test-props: nothing to run yet (no prop_ or cost_ tests))
endif

problems: $(call problem_bins,asan)
	@for d in $(PENDING_PROBLEMS); do echo "problems: skip $$d (no test.c yet)"; done
	@$(call run_or_say,$(call problem_bins,asan),$(SUITE_SEED),problems: nothing to run yet (no problems/L<n>/L<n>-P<nn>-<slug>/test.c))

# Benchmarks are built here and run by hand, one at a time (bench/README.md).
# bench-guard and bench-predictions come first, so a refusal compiles nothing.
bench: bench-guard bench-predictions $(call bins,bench,$(BENCH_SRCS))
	@if [ -z "$(strip $(BENCH_SRCS))" ]; then echo "bench: nothing to build yet (no bench/<structure>/*.c)"; \
	else echo "bench: built with $(call compile_cmd,bench):"; \
	  for b in $(call bins,bench,$(BENCH_SRCS)); do echo "  ./$$b"; done; \
	  echo "Run one at a time; record each run with the hub's templates/measurement-record.md (see bench/README.md)."; fi

bench-guard:
	@if [ -n "$$CI" ] || [ -n "$$CODESPACES" ]; then \
	  echo "bench: refused: benchmarks never run in CI or Codespaces (shared, noisy machines)"; exit 1; fi

# Predict first: a bench/<structure>/ folder with a benchmark needs predictions.md.
bench-predictions:
	@missing=0; \
	for d in $(BENCH_DIRS); do \
	  if [ ! -f $${d}predictions.md ]; then missing=1; \
	    echo "bench: refused: write $${d}predictions.md before building the benchmarks in $$d (predict first)"; fi; \
	done; \
	test $$missing -eq 0

# Exactly the CI steps, in the same order (.github/workflows/ci.yml).
# Make stops at the first failing step; CI runs every test step once build
# passes and reports each.
check:
	$(MAKE) --no-print-directory smoke
	$(MAKE) --no-print-directory build
	$(MAKE) --no-print-directory test-asan
	$(MAKE) --no-print-directory test-props SEED=
	$(MAKE) --no-print-directory test-props SEED=random
	$(MAKE) --no-print-directory problems

# Toolchain smoke (infrastructure, ci/smoke/README.md):
# - smoke.c: C23 flags, <stdckdint.h>, the ASan and UBSan runtimes;
# - symbolizer.c: sanitizer stack traces name the function and file:line
#   (they need llvm-symbolizer, from the llvm-18 package). The step reads the
#   probe's output and fails unless the frame for main is symbolized.
smoke:
	@mkdir -p $(BUILD)/smoke
	@$(CC) --version | head -n 1
	$(call compile_cmd,dev) ci/smoke/smoke.c -o $(BUILD)/smoke/smoke $(LDLIBS)
	$(call compile_cmd,asan) ci/smoke/smoke.c -o $(BUILD)/smoke/smoke-asan $(LDLIBS)
	./$(BUILD)/smoke/smoke
	./$(BUILD)/smoke/smoke-asan
	$(CC) $(CPPFLAGS) $(CFLAGS) -O0 -g -fsanitize=address -fno-omit-frame-pointer ci/smoke/symbolizer.c -o $(BUILD)/smoke/symbolizer
	@./$(BUILD)/smoke/symbolizer >$(BUILD)/smoke/symbolizer.log 2>&1; \
	if grep -Eq 'in main .*symbolizer\.c:[0-9]+' $(BUILD)/smoke/symbolizer.log; then \
	  echo "smoke: symbolizer ok (stack traces show function names and file:line)"; \
	else \
	  echo "smoke: FAIL symbolizer: no 'in main ... symbolizer.c:<line>' frame in the trace below,"; \
	  echo "  so sanitizer reports would show bare addresses. Install llvm-18 (it provides llvm-symbolizer)."; \
	  sed 's/^/  | /' $(BUILD)/smoke/symbolizer.log; exit 1; \
	fi

clean:
	rm -rf $(BUILD)

# ---------------------------------------------------------------------------
# Rules
# ---------------------------------------------------------------------------
# Flag stamps. $(BUILD)/<variant>/.flags holds the variant's compiler command.
# FORCE makes Make run this recipe every time, but the file is rewritten only
# when the command changed (another CC, STD, CONVERSION_ERRORS, ...). Every
# object depends on its stamp and on this Makefile, so a changed command
# recompiles the whole variant.
$(addsuffix /.flags,$(addprefix $(BUILD)/,$(VARIANTS))): FORCE
	@mkdir -p $(@D)
	@new='$(call compile_cmd,$(notdir $(@D)))'; \
	if [ ! -f $@ ]; then echo "$$new" >$@; \
	elif [ "$$(cat $@)" != "$$new" ]; then \
	  echo "$(@D): compiler command changed, recompiling this variant"; echo "$$new" >$@; fi

FORCE:

# Compile: one pattern rule per variant.
$(BUILD)/dev/%.o: %.c $(BUILD)/dev/.flags Makefile
	@mkdir -p $(@D)
	$(call compile_cmd,dev) $(DEPFLAGS) -c $< -o $@

$(BUILD)/asan/%.o: %.c $(BUILD)/asan/.flags Makefile
	@mkdir -p $(@D)
	$(call compile_cmd,asan) $(DEPFLAGS) -c $< -o $@

$(BUILD)/bench/%.o: %.c $(BUILD)/bench/.flags Makefile
	@mkdir -p $(@D)
	$(call compile_cmd,bench) $(DEPFLAGS) -c $< -o $@

# One-file binaries (tests, benchmarks): the file's object plus every harness and library object.
$(call bins,dev,$(ALL_TESTS) $(BENCH_SRCS)): $(BUILD)/dev/%: $(BUILD)/dev/%.o $(call lib_objs,dev)
	$(CC) $(CFLAGS) $(FLAGS_dev) -o $@ $^ $(LDLIBS)

$(call bins,asan,$(ALL_TESTS)): $(BUILD)/asan/%: $(BUILD)/asan/%.o $(call lib_objs,asan)
	$(CC) $(CFLAGS) $(FLAGS_asan) -o $@ $^ $(LDLIBS)

# Nothing in the bench variant compiles before the bench checks pass.
$(call objs,bench,$(BENCH_SRCS)) $(call lib_objs,bench): | bench-guard bench-predictions
$(call bins,bench,$(BENCH_SRCS)): $(BUILD)/bench/%: $(BUILD)/bench/%.o $(call lib_objs,bench)
	$(CC) $(CFLAGS) $(FLAGS_bench) -o $@ $^ $(LDLIBS)

# Problems: every .c in the folder (solution.c, oracle.c if present, test.c) plus
# every harness and library object -> one binary.
define PROBLEM_RULE
$(BUILD)/$(2)/$(1)/test: $(call objs,$(2),$(wildcard $(1)/*.c)) $(call lib_objs,$(2))
	$$(CC) $$(CFLAGS) $$(FLAGS_$(2)) -o $$@ $$^ $$(LDLIBS)
endef
$(foreach d,$(PROBLEM_DIRS),$(eval $(call PROBLEM_RULE,$(d),dev))$(eval $(call PROBLEM_RULE,$(d),asan)))

# Header dependencies recorded by -MMD (rebuild when an included header changes).
-include $(shell find $(BUILD) -name '*.d' 2>/dev/null)
