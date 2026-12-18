# Odocku (Antigravity Guide)

Circular "ring" Dock replacement for macOS. Opens at the pointer on a shortcut (⌥Space) or middle-click; can hide the native Dock.
Swift 6 · SwiftUI + AppKit · native Liquid Glass · macOS 26+ · Apple silicon only · direct distribution (not App Store).

> Note: `CLAUDE.md` and `.claude/` are kept intact for Claude Code compatibility. This file (`GEMINI.md`) and `.agents/` mirror the project workflow for Antigravity.

## Read on demand (don't preload)
- `docs/ROADMAP.md` — milestones + task checklist (source of truth for "what next")
- `docs/ARCHITECTURE.md` — modules, services, perf budget, concurrency rules
- `docs/design/DESIGN.md` — distilled design spec; PNGs in `docs/design/screens/`. Never open `odocku UI.fig` directly.

## Commands (always use these — they print only errors + a one-line result)
- `scripts/test.sh [Filter]` — package unit tests (fast; no Xcode project needed)
- `scripts/build.sh [Debug|Release]` — regenerates the Xcode project if `project.yml` changed, builds the app
- `scripts/run.sh` — build + relaunch. Add `--args -OdockuOpenRingOnLaunch YES` to `open` to show the ring at launch
- Full logs live in `build/last-build.log` / `build/last-test.log` — grep them, never cat them.
- `Odocku.xcodeproj` is generated (XcodeGen) and git-ignored: edit `project.yml`, never the project.

## Layout
```
App/                       thin @main shell, Info.plist + entitlements (generated from project.yml)
Packages/OdockuKit/Sources
  OdockuCore/              pure Foundation: models, RingLayout, settings schema — no AppKit/SwiftUI
  OdockuSystem/            macOS integration services (Carbon hotkey, event tap, AX, ScreenCaptureKit, Dock prefs)
  OdockuDesign/            GlassTokens, Theme, shared glass components
  OdockuFeatures/          Ring, Previews, Settings, Onboarding, MenuBar, AppCoordinator (composition root)
Packages/OdockuKit/Tests   Swift Testing (`import Testing`, `@Test`, `#expect`)
```
Imports only point downward: Features → Design, System → Core.

## Rules
- Swift 6 strict concurrency. UI/AppKit code is `@MainActor`; heavy work in actors. No `@unchecked Sendable` without a comment saying why.
- Event-driven only: no polling timers. One exception: the hub gauges/network monitor sample ~1 Hz while the ring is visible, and so do Dock badge reads (AX), never while it's closed. Respect the perf budget in `docs/ARCHITECTURE.md` (idle 0% CPU, ≤40 MB).
- Liquid Glass via native APIs only (`.glassEffect`, `GlassEffectContainer`, `NSGlassEffectView`, `.ringSurface`). Colors/metrics come from `GlassTokens` — no magic numbers in views.
- Stock controls for settings/menus/alerts; they already match the design.
- One type per file, files < ~250 lines. New service = protocol + live impl in `OdockuSystem`.
- Pure logic goes in `OdockuCore` with Swift Testing tests.
- Format edited Swift files with `xcrun swift-format format -i <files>` (replaces Claude Code's `PostToolUse` hook).
- Quitting or crashing must never leave the user without a Dock.
- Don't add third-party dependencies without asking (Sparkle is pre-approved).
- Commit per finished task; message `<area>: <what>`; tick the task in `docs/ROADMAP.md` in the same commit.

## Antigravity Agent Workflow (see `.agents/skills/next-task/SKILL.md`)
Main agent plans, reviews, and commits; delegate execution using Antigravity subagents:
- `research` (built-in, `Model: "flash"`) — read-only codebase/SDK/design lookups.
- `implementer` (via `define_subagent`, `EnableWriteTools: true`) — one ROADMAP task: code + tests + swift-format + test/build, ticks ROADMAP, does not commit.
- `reviewer` (via `define_subagent`, `EnableWriteTools: false`) — read-only review of risky/system-level diffs (concurrency, AX/event taps, Dock prefs, TCC, QuickLook, dragging, perf).
Don't spawn a subagent for something 1–2 file reads/greps answer directly.
