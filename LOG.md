# Session log

**Format:** hub `docs/03-method.md`, "Repo log format": a `## <date> · <home|work> · <track> · <n>u · <item>` heading, then three lines (State, Next, Open question). Example heading: `## 2026-12-17 · home · A · 1u · P0-B03`. The heading suffix (hub retro-inbox #12) is required during the sprint trial (#55): hub `tools/log-count.sh` counts units from it. Fields: hub `progress/sprints/README.md`. Template: hub `templates/log-entry.md`.

**Order:** append at the end of every session, newest last. At the start of a session, read the last entry.

**Debug thread:** if a session ends inside a debug thread with no done state (at most two units; hub `docs/03-method.md`, "Session protocol"), its entry adds the lines below, and that entry is the done state:
- the exact repro command (seed, flags, iterations);
- the repro rate k/n;
- the hypotheses ruled out;
- the next probe.

**Own work:** every entry below this header is yours.
