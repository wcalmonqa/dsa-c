# Decisions: which structure when

The cumulative decision guide for this library. Each line names a workload, the structure picked for it, the runner-up, and the measured crossover where one wins over the other. Every line cites evidence: a C measurement from `bench/` (with its prediction), and the JDK pick with JVM evidence, or "unmeasured on JVM". Lines are added by the trade-off studies (`notes/tradeoffs/`) and whenever a later phase reuses a structure. A pick without a measurement is not a line here.

**Spec:** hub `docs/phases/phase-2-dsa.md` § Trade-off studies (decision guide).

| Workload | Pick | Runner-up | Crossover (measured) | C evidence | JDK pick | JVM evidence or "unmeasured on JVM" |
|---|---|---|---|---|---|---|

## Scaffold conventions

Not structure decisions: choices the scaffold made where the spec is silent or had to bend. Each is a scaffold default, to confirm at the Phase 0 retro. Origin: scaffold review, round 1.

| Date | Convention | Why | Status |
|---|---|---|---|
| 2026-12-15 | `stat_` test kind, beyond the library spec's four kinds (unit, property, cost-property, allocation-failure) | Statistical assertions and expected-case cost bounds must run only with pinned seeds (03-method, Break); a prefix lets Make keep them out of random-seed runs | scaffold default, confirm at Phase 0 retro |
| 2026-12-15 | Harness self-test in `tests/harness/`, not `harness/` (library spec § Layout) | Every `harness/*.c` is linked into every test binary, so a self-test `main` in `harness/` would clash | scaffold default, confirm at Phase 0 retro |
| 2026-12-15 | CI: a `smoke` step before the spec's jobs; the jobs run as steps of one job per architecture, on amd64 and arm64 | Smoke separates toolchain failures from code failures; amd64 matches Codespaces, arm64 the local container on Apple Silicon | scaffold default, confirm at Phase 0 retro |
| 2026-12-15 | Apt package versions float under the pinned image digest | The digest pins the base image only; `apt-get install` takes the archive's current versions, so CI toolchain versions can drift between runs | scaffold default, confirm at Phase 0 retro |
| 2026-12-15 | CI triggers: push to `main`, pull requests, manual dispatch | Checks what lands on `main` and every proposed change; a branch push with an open PR does not run twice | scaffold default, confirm at Phase 0 retro |
| 2026-12-15 | `llvm-18` installed (dev container and CI) for `llvm-symbolizer` | Sanitizer reports need symbolized frames (function, `file:line`); `make smoke` checks for them | scaffold default, confirm at Phase 0 retro |