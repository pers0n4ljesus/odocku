---
name: next-task
description: Run the Odocku delivery loop for the next unchecked ROADMAP task (or a task the user names) — plan, delegate to agents, verify, commit.
---
# Next task loop

1. **Pick**: first `- [ ]` in `docs/ROADMAP.md` (or the user's choice). State it in one line.
2. **Plan (you)**: decide the approach in ≤10 bullets: files, types, edge cases, test cases. Settle open questions now; ask the user only for product decisions.
   - `[spike]` task → send `researcher` with precise questions; write findings into ARCHITECTURE.md › Risks; stop for user review.
3. **Implement**: one `implementer` agent with the task text + your plan. Don't paste file contents into the brief; name paths.
   - Small (≤ ~30 lines, 1–2 files) → do it yourself; a spawn costs more than the edit.
4. **Verify**: `scripts/test.sh` and `scripts/build.sh` must be clean. Skim `git diff --stat` and the key hunks.
   - System-level change (event tap, AX, Dock prefs, concurrency, DockGuard) → `reviewer` agent; fix what it confirms.
   - `[ui]` task → ask the user to run `scripts/run.sh` and compare with the named PNG (the ring overlay covers the screen, so don't drive it yourself unless asked).
5. **Commit**: `git add -A && git commit -m "<area>: <what>"` with the ROADMAP tick included. Push only if the user asked.
6. Report in ≤6 lines: what shipped, test/build result, what's next.
