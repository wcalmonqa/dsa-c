# src/ — implementations

**What goes here:** `src/<structure>/*.c`, one folder per structure (e.g. `src/vec/vec.c`), each with its invariant checker `<structure>_check()`. Make compiles every `src/*/*.c` once per build variant and links the objects into the test, problem and benchmark binaries. No `Makefile` edit is needed; a `.c` file directly under `src/` fails `layout-check`. A private header (`src/<structure>/<name>.h`) may sit next to the `.c` files that include it; public headers go in `include/dsa/`.

**Filled by:** L0 onwards, one folder per build row (row 1 slice/string/bitset, row 2 dynamic array, …). The default allocator, the only code that calls `malloc`, goes with `alloc.h`'s implementation (e.g. `src/alloc/`). Empty now.

**Rules:**
- Every structure takes a `const dsa_allocator *`; allocation goes through it.
- Checked size arithmetic (`ckd_add`, `ckd_mul`); functions that allocate return a status (`dsa_ok`, `dsa_enomem`, …).
- Cost counters only under `#ifdef DSA_COUNTERS`, zero cost when off (the `bench` variant compiles them out). Increment with `DSA_COUNT(field, n)` from `<dsa/counters.h>`; never include a harness header.
- `<structure>_check()` returns pass or fail and never aborts; the property runner calls it after each step. `assert` (active in `dev` and `asan`) guards caller preconditions only.
- Code must pass `make build` (the C23 build check, `-Werror`).

**Own work:** everything here is yours, without AI authoring.
