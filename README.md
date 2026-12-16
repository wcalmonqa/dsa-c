# DSA-C

A memory-aware data-structures-and-algorithms library in C23, built level by level (L0–L6). Every structure takes an explicit allocator, so allocations and peak bytes are observable in tests. Every structure is checked by invariant checkers and property tests against naive oracles. Every "use X when" claim is backed by a measured trade-off in `DECISIONS.md`. It is a learning repository; this README summarises what you need to work here.

- **Starts:** after Phase 0 core (hub `docs/phases/phase-2-dsa.md` § Gates).
- **Spec (hub repo, private):** `docs/dsa/library.md`, `docs/dsa/catalogue.md`, `docs/phases/phase-2-dsa.md`.
- **IDs** (D7, BL-01, row H, L0 …): hub `docs/glossary.md`.

**Ladder** (status updated at each level close; live status in the hub tracker): L0 not started · L1 not started · L2 not started · L3 not started · L4 not started · L5 not started · L6 not started

## Principles
1. **Memory is explicit.** Every structure takes an allocator; nothing calls `malloc` directly except the default allocator. Allocation counts are observable in tests.
2. **Structures are reused, not re-derived.** A problem at level Ln uses only structures built at levels ≤ n; problem code may not hide a structure inside itself to skip a level.
3. **Every claim has a test.** Invariant checkers, oracle-based property tests, cost properties, allocation-failure scripts.
4. **Every choice has evidence.** `DECISIONS.md` lines cite a measurement; each structure's topic note opens with a card.
5. **Own words only.** Problem statements are paraphrased and linked; official or editorial solutions are never copied.

## Own work and AI
The scaffold (Makefile, CI workflow, dev container, editor settings, `.gitignore`/`.gitattributes`/`.editorconfig`, the folder READMEs present at scaffold time, the templates in `problems/_template/` and `notes/_template.md`, the toolchain smoke test in `ci/smoke/`, the `LOG.md` header and the scaffold-convention section of `DECISIONS.md`) was generated with AI help. Everything else under `include/`, `src/`, `harness/`, `tests/`, `bench/`, `problems/` and `notes/`, plus the structure rows of `DECISIONS.md` and the entries of `LOG.md`, is your own work. AI does not author code here. You use it only after your own attempt, as a reviewer, quizzer or explainer. Never paste its output in; if a review finds a bug, write the failing test first, then fix it yourself.

**Editor:** `.zed/settings.json` turns off Zed's AI for this project (`disable_ai`, `show_edit_predictions: false`, `edit_predictions.provider: "none"`; keys from [Edit Prediction](https://zed.dev/docs/ai/edit-prediction) and [AI Quick Start](https://zed.dev/docs/ai/quick-start)). Zed does not honour every setting at the project level ([zed-industries/zed#16156](https://github.com/zed-industries/zed/issues/16156)), so also set it in your **user** settings: either `"disable_ai": true`, or add this repo to `"edit_predictions": { "disabled_globs": [...] }`. Then check that the edit-prediction icon in the status bar is off.

## Run it
**Local (Podman dev container, arm64 on the Mac).** The repo must live under `$HOME`:
```bash
podman build -t systems-lab .devcontainer
podman run --rm -it -v "$PWD":/work -w /work \
  --cap-add=SYS_PTRACE --security-opt seccomp=unconfined systems-lab bash
make check        # inside the container
```
`SYS_PTRACE` and `seccomp=unconfined` let gdb attach and sanitizers disable ASLR. They weaken isolation, so use them only for own code.

Zed can also open the repo in this container ([Dev Containers](https://zed.dev/docs/dev-containers)); with Podman, set `"use_podman": true` in your Zed **user** settings, or Zed looks for the `docker` CLI.

If an ASan run aborts at start with "Shadow memory range interleaves with an existing memory mapping", the host kernel's address randomisation (`vm.mmap_rnd_bits` above 28) is more than clang 18's ASan supports; the code is not at fault. Run `setarch "$(uname -m)" -R make check` (randomisation off for that command), or set `sudo sysctl vm.mmap_rnd_bits=28` on a host you control. Seen on WSL 2 (x86-64).

**Codespaces (x86-64).** Open the repo in a codespace (2-core); it builds the same `.devcontainer/`. Use it for correctness only, never for benchmarks. Stop it when idle and push a WIP branch at the end of a slot.

**Mac native:** `make bench` only. Apple clang `-std=c23` depends on the Xcode version (if it is rejected, use `STD=c2x`). To check the Mac, run the host probe from the c-study repo (`bash ci/mac/probe.sh`, with this repo cloned next to c-study under `$HOME`): it parses this Makefile with the macOS GNU Make 3.81 and runs `make check` in the container. GNU Make 3.81 was tested in a container, not yet on a real Mac.

**CI** runs on every push to `main` and on every pull request: the same steps as `make check`, on amd64 and arm64. arm64 runs on a native runner: LeakSanitizer does not work under emulation.

## Make targets
| Target | What it runs | CI |
|---|---|---|
| `make` / `make help` | Lists the targets and variables | — |
| `make build` | C23 build check (`-Werror`) of every library, harness, test, problem and benchmark source in the `dev` variant; plus `header-check` and `layout-check`. Runs nothing | build |
| `make test` | Fast tier: `unit_ prop_ cost_ alloc_` tests without sanitizers, one seed | — |
| `make test-asan` | The same tests under ASan + UBSan | test |
| `make test-props` | `prop_ cost_ stat_` tests under ASan + UBSan, once per seed in `FIXED_SEEDS` | props-fixed |
| `make test-props SEED=random` | `prop_ cost_` with a fresh seed, printed first (`stat_` excluded) | props-random |
| `make test-props SEED=<n>` | Replay: `prop_ cost_` with that seed | — |
| `make problems` | Every `problems/L<n>/L<n>-P<nn>-<slug>/` with a `test.c`, under ASan + UBSan | problems |
| `make bench` | Builds `bench/*/*.c` at `-O2 -DNDEBUG`, counters off; you run each binary by hand. Refused in CI and Codespaces; needs `predictions.md` first | never |
| `make header-check` | Each `include/dsa/*.h` and `harness/*.h` compiles alone, plain and with `-DDSA_COUNTERS`, and has its include guard (`DSA_<NAME>_H`; `DSA_HARNESS_<NAME>_H` in `harness/`) | (in build) |
| `make smoke` | Toolchain smoke test (`ci/smoke/`), including a symbolized ASan report | smoke |
| `make check` | The CI steps, in order: `smoke build test-asan test-props`, then `test-props SEED=random` and `problems`. Stops at the first failing step; CI runs every step and reports each | all |
| `make clean` | Removes `build/` | — |

**Variables:**
- `CONVERSION_ERRORS=0|1`: default 0 keeps `-Wconversion`/`-Wsign-conversion` as warnings (Phases 0–1). Set it to 1 when the Phase 0 retro agrees.
- `FIXED_SEEDS` (default `1 2 3`): the pinned seeds, space-separated decimals.
- `SEED=<n>`: also replays `test`, `test-asan` and `problems`. Pass it on the make command line; a `SEED` from the environment is an error.
- `TEST_TIMEOUT` (default `120`): seconds before a test binary is stopped and reported as a timeout.
- `CC` (default `clang`): `CC=gcc` needs GCC 14 or later (C23 and `<stdckdint.h>`).
- `STD` (default `c23`): the `-std=` value.

**How the Makefile works:**
- It discovers sources by path and file prefix, so adding a structure, test or problem needs no Makefile edit. `layout-check` fails on any `.c` or `.h` file that would never be built, and says where it belongs.
- Variants: `build/dev/` (`-O0 -g`, counters on), `build/asan/` (`-O1` + ASan + UBSan, counters on), `build/bench/` (`-O2`, `NDEBUG`, counters off). Objects rebuild when the flags or the compiler change.
- Test and problem binaries link the library and harness object files directly.
- Make sets `DSA_SEED` for every test binary. The harness prints one `DSA-FAIL … replay: DSA_SEED=<n> DSA_REPLAY=<prop>:<hex|case=i> <binary>` line per failing property (hub `docs/dsa/harness-spec.md` §4). A `stat_` failure replays by running the binary directly; `make test-props SEED=<n>` skips `stat_`. A crash has no `DSA-FAIL` line: Make's own `FAIL … replay:` line reproduces it.
- Toolchain: Clang 18 and GNU Make 4.3 from the pinned `ubuntu:24.04` image.

## Layout
```
include/dsa/        public headers (alloc.h first, in L0)
src/<structure>/    implementations + invariant checkers
harness/            property harness and problem kit (row H)
tests/<structure>/  unit_ prop_ cost_ alloc_ stat_ tests, one binary each; optional private <name>.h
bench/<structure>/  predictions.md first, benchmarks, measurement records
problems/L<n>/      L<n>-P<nn>-<slug>/ per catalogue problem; _template/ to copy
notes/              topic notes (card first); tradeoffs/T1-T3
ci/smoke/           toolchain smoke test (infrastructure)
DECISIONS.md        which structure when, with measured evidence
LOG.md              session log
.devcontainer/      dev container (same image locally and in Codespaces)
.github/workflows/  CI
```
Each folder's README says what goes there, the rules, and which level fills it.

## Problem loop (untimed)
Predict → solve (hint ladder) → check → note, one folder per catalogue problem. Rules, files and the definition of done: `problems/README.md`.

## API conventions (planned, implemented from L0)
- **Allocator:** one `dsa_allocator` per program, passed explicitly. It has `alloc(ctx, size, align)`, a moving `remap` that returns NULL on failure and leaves the old block unchanged, a sized `free(ctx, p, size)`, and `ctx`. Zero sizes are contract violations. Only the default allocator calls `malloc`. The harness provides counting and failing allocators.
- **Errors:** allocating functions return a status (`dsa_ok`, `dsa_enomem`, `dsa_eoverflow`, …). Sizes use `size_t` with `ckd_add`/`ckd_mul`. Each mutating operation documents a strong or basic guarantee.
- **Ownership:** structures never free elements they did not allocate. Any mutation invalidates iterators unless the header says otherwise.
- **Generics:**
  - Dynamic array and ring buffer: `void*` plus the element size.
  - Heap: macros.
  - Hash map: `void*` (the pain-note benchmark).
  - Later structures choose per case and record the choice in `DECISIONS.md`.
- **Map keys:** key size plus `hash(key, seed)` and `eq(a, b)` callbacks; byte-string keys are a `dsa_slice` hashed by content. Keys are borrowed by default (the caller keeps them alive, e.g. in an arena) or copied with `DSA_MAP_COPY_KEYS`; the structure's card records which.
- **Checks and counters:** every non-trivial structure exports `<structure>_check()`. Cost counters exist only under `DSA_COUNTERS` (on in `dev`/`asan`, off in `bench`).

## Licence
MIT; see `LICENSE`. Third-party code typed in from a reference (e.g. the CC0 SipHash reference) keeps its notice.
