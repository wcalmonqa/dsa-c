# ci/smoke/ — toolchain smoke test (infrastructure)

**What it is:** infrastructure, not study code (generated with AI help). `make smoke` proves the toolchain the rest of the repo relies on:
- clang accepts `-std=c23` with the build-check flags;
- `<stdckdint.h>` (`ckd_add`) is available;
- the ASan and UBSan runtimes link and run (`smoke.c`, built without and with sanitizers);
- sanitizer reports are symbolized: `symbolizer.c` asks the sanitizer runtime to print the current stack trace (the same format as every ASan or UBSan report), which must name `main` with `symbolizer.c:<line>`. The step fails if the trace shows raw addresses only (`llvm-symbolizer` missing).

Neither file contains a bug: `smoke.c` proves the runtimes are live, `symbolizer.c` checks the report format. Neither demonstrates anything about data structures, and neither replaces the Phase 0 sanitizer and Valgrind demos (each reproduced and its report explained), which are your own work in the Phase 0 repo (`c-study`).

**Runs in:** CI (first step) and `make check`. Nothing else goes in this folder.