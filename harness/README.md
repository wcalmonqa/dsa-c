# harness/ — property harness (row H)

**What goes here:** your own small property harness, used by every test and problem. Every `harness/*.c` is linked into every test and problem binary; `harness/*.h` is on the include path (`-Iharness`) and is covered by `make header-check`.

**Filled by:** row H (L0), in stages. Empty now.

**Spec:** hub `docs/dsa/harness-spec.md` (BL-01): the contract, the row H unit split (U1–U5) and what lands before row 9, before row 7 and after Phase 1 §7.13. Background: hub `docs/phases/phase-2-dsa.md` § Rules; hub `docs/dsa/library.md` § Layout.

| Stage | Contents (details in the spec, §1–§2) |
|---|---|
| Row H core, before row 2 (L1) | allocator API, default, counting and failing allocators; SplitMix64 and the seed contract; byte-buffer decoder; model-based runner with the allocation-failure loop; `copies` and `shifts` counters; failure line and replay; problem kit; self-test with one planted bug |
| Before row 9 (L2) | `comparisons` counter; adversarial generators |
| Before row 7 (L3) | `probes` counter; simple shrinking (truncate, delete fixed-size chunks). Adaptive ddmin belongs to row 14c only |
| Optional (valve 1) | libFuzzer entry points in `fuzz/` (after the Phase 3 libFuzzer smoke), crash lines from signal hooks, soak runs |

The **problem kit** (input generators, a `PROBLEM_PROPERTY` macro) is also row H, so that a problem's `test.c` takes a few lines.

**Self-test:** in `tests/harness/` (naming as in `tests/README.md`), not in `harness/` as the library spec's layout lists it. Every `harness/*.c` is linked into every test binary, so a second `main` here would clash. Recorded in `DECISIONS.md`.

**Not here:** the `-Wl,--wrap=malloc` shim. It lives in its own test file, `tests/alloc/wrap_<name>.c` (after Phase 1 §7.13, Linux only; see `tests/README.md`).

**Headers:** `harness/<name>.h` with the include guard `DSA_HARNESS_<NAME>_H`. Never name a header after a standard header (`-Iharness` would shadow it).

**Counters:** `include/dsa/counters.h` declares the counters (`copies`, `shifts`; `comparisons` before row 9; `probes` before row 7) and `DSA_COUNT`; storage is in `harness/counters.c`; `src/` only increments, under `DSA_COUNTERS`. Counters are exposed to properties, so cost bugs fail tests (counts are deterministic).

**Seed contract (`DSA_SEED`)** (hub `docs/dsa/harness-spec.md` §4):
- `make` sets `DSA_SEED` (an unsigned decimal that fits in `uint64_t`) in the environment of every test and problem binary. See `make help` and the root README for the fixed, replay and random modes.
- The harness reads it, seeds the PRNG from it, and prints it and the failing bytes in every `DSA-FAIL` line; replay with `DSA_REPLAY=<prop>:<hex>` or `DSA_REPLAY=<prop>:case=<i>`.
- Unset: seed 1 and a `DSA-NOTE` line, so a binary runs as is in gdb. An invalid value: exit status 2.
- Statistical assertions live in `stat_*` tests, which Make runs only with the pinned seeds. The harness needs no "random mode" flag.

**Replay across architectures** (CI runs amd64 and arm64; a seed must replay the same on both):
- The PRNG uses `uint64_t` only: no `rand()`, no `long`.
- Generators never depend on `char` signedness or on `qsort`'s order for equal elements.
- Parse `DSA_SEED`: require a leading digit, parse with `strtoull` base 10, and reject trailing characters, `ERANGE` and values above `UINT64_MAX`.

**Own work:** everything here is yours, without AI authoring.