# bench/ — benchmarks and measurement records

**What goes here:** `bench/<structure>/`, with:
- `predictions.md`, written **first** (skeleton below). `make bench` checks every benchmark folder for it before compiling anything, and refuses to build at all while any folder lacks it.
- `<name>.c`: one benchmark per file, one binary each, built at `-O2 -DNDEBUG` without cost counters (`make bench`).
- Results: one measurement record per run (e.g. `results-<date>-<env>.md`) with the raw numbers. **Format:** hub `templates/measurement-record.md`, one record per run session; its prediction section links to the line in `predictions.md`.
- `env/<env>-<date>.md`: machine facts, once per environment and per pin change (hub `docs/measurement.md` § Machine facts).
- `T<n>/`: trade-off study drivers and predictions (provisional home, see the hub retro inbox).

**Filled by:** each core row's Measure step (from L1), and the trade-off studies T1–T3. L2's Measure waits for CS:APP ch. 6. Empty now.

**Spec:** hub `docs/measurement.md` (BL-06); hub `docs/03-method.md` § The loop (Measure).

**Rules:**
- Never run benchmarks in CI or in Codespaces (shared, noisy machines). `make bench` refuses when `CI` or `CODESPACES` is set.
- Portable C is timed natively on the Mac (Apple clang; see "Mac native" in the root README); Linux-only code is timed in the container and compared only within it.
- Many repetitions; report the median and spread (IQR), never a single run.
- Prediction error per case: |log₂(measured / predicted)|.

**`predictions.md` skeleton:**
```markdown
# <structure> — predictions

## <benchmark> — <date>
| Case | Predicted (unit) | Why (cost model) |
|---|---|---|
```

**Own work:** benchmarks, predictions and results are yours.