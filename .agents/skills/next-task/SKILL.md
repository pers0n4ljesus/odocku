---
name: next-task
description: Run the Odocku delivery loop in Antigravity for the next unchecked ROADMAP task (or a user-named task) — plan, delegate to subagents, verify, review, commit.
---
# Next task loop (Antigravity)

1. **Pick**: First `- [ ]` in `docs/ROADMAP.md` (or the user's choice). State it in one line.
2. **Plan (main agent)**: Decide the approach in ≤10 bullets: files, types, edge cases, test cases. Settle open product questions with the user before coding.
   - `[spike]` task → invoke built-in `research` subagent (`Model: "flash"`) with precise questions; write findings into `docs/ARCHITECTURE.md` › Risks; stop for user review.
3. **Implement**: Ensure `implementer` subagent is defined via `define_subagent` (`EnableWriteTools: true`) and invoke it with the task text + plan + file paths.
   - Small edits (≤ ~30 lines, 1–2 files) → do directly in the main agent.
   - Always format modified `.swift` files with `xcrun swift-format format -i <files>`.
4. **Verify**: `scripts/test.sh` and `scripts/build.sh` must be clean with zero new warnings. Skim `git diff --stat` and key hunks.
   - System-level or complex change (event tap, AX, Dock prefs, TCC, QuickLook, dragging, concurrency, perf) → invoke read-only `reviewer` subagent (`define_subagent`, `EnableWriteTools: false`); fix anything it confirms.
   - `[ui]` task → do not launch the app to drive the overlay; ask the user to verify visually with `scripts/run.sh`.
5. **Commit**: `git add -A && git commit -m "<area>: <what>"` with the `docs/ROADMAP.md` tick included. Push only if the user asked.
6. **Report**: Short summary of what shipped, test/build result, and what's next.
