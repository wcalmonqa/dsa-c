# tests/ — tests of structures and of the harness

**What goes here:** `tests/<structure>/<kind>_<name>.c`. Each file has its own `main`, is linked with the library and harness object files, and becomes one binary. Exit status 0 means pass. The harness self-test goes in `tests/harness/`.

**Filled by:** every build row from L0, in its Break step. Empty now.

**Spec:** hub `docs/03-method.md` § The loop (Break); hub `docs/phases/phase-2-dsa.md` § Rules.

## Kinds (the file prefix decides where a test runs)

| Prefix | Kind | Runs in |
|---|---|---|
| `unit_` | Example-based tests and edge cases: empty, one, boundary, max | `test`, `test-asan` |
| `prop_` | Property test against the naive oracle (seeded, op sequences from the byte decoder) | `test`, `test-asan`, `test-props` (all modes) |
| `cost_` | Cost property over the harness counters for deterministic worst-case or amortized bounds only, e.g. amortized copies per push ≤ c, comparisons ≤ c·n·log₂n, height ≤ 2·log₂(n+1). Expected-case bounds go in `stat_` | `test`, `test-asan`, `test-props` (all modes) |
| `alloc_` | Allocation-failure script: ≤ 50 ops, run for N = 1…K failing allocations; asserts no leak, error reported, declared strong/basic guarantee held (rows 2, 6, 7, 12; row 3 if the arena chains blocks) | `test`, `test-asan` |
| `stat_` | Statistical assertion (FP rate, distribution, expected-case cost) with a tolerance stated in the test (binomial only for Bernoulli counts and rates) | `test-props` fixed mode only (pinned seeds) |

- **No leak** in `alloc_` means: at the end of each N, the counting allocator reports 0 live bytes and 0 live allocations. LeakSanitizer is a second net, not the proof: it is conservative (your Phase 0 sanitizer note covers where it can miss).
- **`stat_`** is a scaffold convention beyond the library spec's four kinds (see `DECISIONS.md`).
- **Link-time `-Wl,--wrap=malloc` tests** (the default allocator's failure paths): `tests/alloc/wrap_<name>.c`, with the shim inside the test file. Make will add `-Wl,--wrap` to `wrap_` binaries only, on Linux, after Phase 1 §7.13 (hub `docs/dsa/harness-spec.md` §9). The shim cannot live in `harness/`: every `harness/*.c` is linked into every binary, and `__real_malloc` exists only in binaries linked with `--wrap`.
- **Timeout:** each test binary is stopped after `TEST_TIMEOUT` seconds (default 120) and reported as a timeout with its replay command.

A `.c` file under `tests/` without one of these prefixes fails `make build` (`layout-check`), so a misnamed test cannot silently never run. There are no helper `.c` files here: shared test code belongs in `harness/` (one place, header-checked). A structure folder may hold private headers, `tests/<structure>/<name>.h` (model, op table, script encoder), included only by that folder's tests.

## Sanitizers
- `make test`: the fast tier, without sanitizers (session start).
- `make test-asan`: the same tests under ASan + UBSan (`-fsanitize=address,undefined -fno-sanitize-recover=all`). This is the CI `test` step and the standard for "done".
- Threaded code (L7) adds a separate TSan job later.

## Planted-bug protocol (per row or build stage)
1. Commit the suite first.
2. Plant the bug (the row's *Bug to hunt* where one exists).
3. Run the suite and record **caught** or **missed** before adding any test.
4. A miss is a finding: analyse it, add the test that now catches it, then revert the plant.
5. Write the outcome in the topic note's "Planted bug" section.

Planted bugs are practice, not measurement.

**Own work:** every test here is yours, without AI authoring.