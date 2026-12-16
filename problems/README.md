# problems/ — catalogue problems

**What goes here:** one folder per catalogue problem: `problems/L<n>/L<n>-P<nn>-<slug>/` (e.g. `problems/L3/L3-P05-<slug>/`). IDs are stable and never reused; the slug is short, lowercase and hyphenated. Start a folder by copying `_template/`.

**Filled by:** each level's problems, L0–L6, through the problem loop (hub `docs/03-method.md` § Problem loop). Empty now.

## Problem loop (untimed)
1. **Predict** in the folder's `README.md` before coding: approach, time, space, allocation count, peak bytes.
2. **Solve** with the library's structures up to the problem's level only.
   - Give it at least one unit (1 h) of your own attempt before the first hint.
   - Hint ladder: pattern → invariant → sketch, at least 20 minutes apart. AI counts as a hint.
   - Record every hint: times in the README's attempt log, the count in `NOTE.md`.
3. **Check:** the tests in `test.c` (below), under ASan + UBSan.
4. **Note:** `NOTE.md`.

## Files in a problem folder
| File | Content |
|---|---|
| `README.md` | From `_template/`: link, own paraphrase, constraints, prediction (written before solving), attempt log |
| `solution.c` | Uses the library's structures up to level n only; no hidden structures; takes `const dsa_allocator *` |
| `oracle.c` | Brute force, obviously correct, small inputs only. Required for Medium and Hard, build-backed included; optional for Easy |
| `test.c` | Medium/Hard: harness property test where the oracle accepts the output (equal, equal after sort, or a validator), plus edge cases. Easy: a table-driven test with ≥ 8 cases. Build-backed: that table on top of its difficulty's checks (hub `docs/dsa/levels/README.md` § Problem checks by category). All: one fixed-input run under the counting allocator that asserts the README's predicted allocation count and peak bytes |
| `NOTE.md` | From `_template/`: the four lines and the hints line |

`test.c` uses the harness API and the problem kit (`PROBLEM_PROPERTY`), which row H builds (hub `docs/dsa/harness-spec.md` §13). The template therefore ships no `.c` files.

## Build
- `make problems` builds every folder that has a `test.c` from all its `.c` files plus the library and harness objects, under ASan + UBSan, and runs it with `DSA_SEED` set. Folders without `test.c` yet are listed as skipped.
- Folders or path components starting with `_` (such as `_template`) are never built.
- A `.c` file outside a correctly named folder fails `make build`. A problem folder may hold a private `.h` next to its `.c` files; don't give it a harness header's name (`-Iharness`).

## Done
A problem is done when its test passes under ASan + UBSan, the memory assertion passes, and `NOTE.md` has the four lines plus the hints line. Measuring is optional unless the prediction looked wrong.

## Copyright
Write your own one-paragraph paraphrase plus a link only. Never copy statements, examples, constraints text or official or editorial solutions. Solve offline against your own oracle; problem platforms are not used for submissions.

**Own work:** everything except `_template/` and this README is yours, without AI authoring.