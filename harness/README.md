# harness/ — property harness (row H)

**What goes here:** your own small property harness, used by every test and problem. Every `harness/*.c` is linked into every test and problem binary; `harness/*.h` is on the include path (`-Iharness`) and is covered by `make header-check`.

**Filled by:** row H (L0), specified in BL-01, in stages. Empty now.

**Spec:** hub `docs/phases/phase-2-dsa.md` § Rules (property harness); hub `docs/dsa/library.md` § Layout.

| Before | Contents |
|---|---|
| row 2 (L1) | seeded PRNG; seed printed on every failure and read from `DSA_SEED`; operation sequences decoded from a byte buffer and applied to the structure and the oracle, state compared after each step; copy and allocation counters; counting allocator (allocations, bytes, peak) and failing allocator (fails the N-th allocation) behind `dsa_allocator`; self-test against a deliberately buggy reference |
| row 9 (L2) | comparison counters; adversarial generators |
| row 7 (L3) | probe counters; simple shrinking (truncate, delete fixed-size chunks). Adaptive ddmin belongs to row 14c only |
| optional | libFuzzer entry point reusing the decoder (valve 1) |

The **problem kit** (input generators, a `PROBLEM_PROPERTY` macro) is also row H, so that a problem's `test.c` takes a few lines.

**Self-test:** in `tests/harness/` (naming as in `tests/README.md`), not in `harness/` as the library spec's layout lists it. Every `harness/*.c` is linked into every test binary, so a second `main` here would clash. Recorded in `DECISIONS.md`.

**Not here:** the `-Wl,--wrap=malloc` shim (see `tests/README.md`); BL-01 decides where it lives.

**Headers:** `harness/<name>.h` with the include guard `DSA_HARNESS_<NAME>_H`. Never name a header after a standard header (`-Iharness` would shadow it).

**Counters:** counter storage lives in `harness/`; `src/` only increments counters, under `DSA_COUNTERS` (BL-01 confirms). Counters are exposed to properties, so cost bugs fail tests (counts are deterministic).

**Seed contract (`DSA_SEED`)** (provisional scaffold default; BL-01 may change the variable name, format and seed set; only the Makefile changes):
- `make` sets `DSA_SEED` (an unsigned decimal that fits in `uint64_t`) in the environment of every test and problem binary. See `make help` and the root README for the fixed, replay and random modes.
- The harness reads it, seeds the PRNG from it, and prints it in every failure message, so a failure replays with `DSA_SEED=<n> ./build/asan/<path>`.
- What the harness does when `DSA_SEED` is unset (a binary run by hand) is decided in BL-01.
- Statistical assertions live in `stat_*` tests, which Make runs only with the pinned seeds. The harness needs no "random mode" flag.

**Replay across architectures** (CI runs amd64 and arm64; a seed must replay the same on both):
- The PRNG uses `uint64_t` only: no `rand()`, no `long`.
- Generators never depend on `char` signedness or on `qsort`'s order for equal elements.
- Parse `DSA_SEED` with `strtoull` and reject out-of-range values (`ERANGE`).

**Own work:** everything here is yours, without AI authoring.