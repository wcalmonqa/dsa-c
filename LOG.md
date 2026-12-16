# Session log

**Format:** hub `docs/03-method.md`, "Repo log format": a `## <date>` heading, then three lines (State, Next, Open question). Template: hub `templates/log-entry.md`.

**Order:** append at the end of every session, newest last. At the start of a session, read the last entry.

**Debug thread:** if a session ends inside a debug thread with no done state (at most two units; hub `docs/03-method.md`, "Session protocol"), its entry adds the lines below, and that entry is the done state:
- the exact repro command (seed, flags, iterations);
- the repro rate k/n;
- the hypotheses ruled out;
- the next probe.

**Own work:** every entry below this header is yours.
