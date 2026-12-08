---
name: verify
description: Runs the full quality gate (format, compile, unit and integration tests) and reports the result. Use before every commit and before opening a PR.
---

Run the full gate and fix what fails:

1. Read the root `CLAUDE.md` and inspect the actual build files. Run the configured formatter, unit checks and integration checks only if they exist. Do not assume Gradle or Docker is present.
2. If anything fails, read the first failure, fix the cause (never weaken or skip a test, rule or check), and run the gate again.
3. Stop after three failed attempts at the same failure and report what you tried.
4. Report: which tasks ran, pass/fail, and any tests you added.

If integration tests require Docker and Docker is unavailable, report that limitation; do not claim the full gate passed.
