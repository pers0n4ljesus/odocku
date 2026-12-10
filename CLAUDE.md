# Odocku

Circular "ring" Dock replacement for macOS. Opens at the pointer on a shortcut (⌥Space) or middle-click; can hide the native Dock.
Swift 6 · SwiftUI + AppKit · native Liquid Glass · macOS 26+ · Apple silicon only · direct distribution (not App Store).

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
  OdockuSystem/            macOS services (Carbon hotkey, event tap, AX, ScreenCaptureKit, Dock prefs)
  OdockuDesign/            GlassTokens, Theme, shared glass components
  OdockuFeatures/          Ring, Previews, Settings, Onboarding, MenuBar, AppCoordinator (composition root)
Packages/OdockuKit/Tests   Swift Testing (`import Testing`, `@Test`, `#expect`)
```
Imports only point downward: Features → Design, System → Core.

## Rules
- Swift 6 strict concurrency. UI/AppKit code is `@MainActor`; heavy work in actors. No `@unchecked Sendable` without a comment saying why.
- Event-driven only: no polling timers. One exception: the hub gauges sample ~1 Hz while the ring is visible, and so do Dock badge reads (AX), never while it's closed (user decisions 2026-12-09, 2026-12-10). Respect the perf budget in ARCHITECTURE.md (idle 0% CPU, ≤40 MB).
- Liquid Glass via native APIs only (`.glassEffect`, `GlassEffectContainer`, `NSGlassEffectView`). Colors/metrics come from `GlassTokens` — no magic numbers in views.
- Stock controls for settings/menus/alerts; they already match the design.
- One type per file, files < ~250 lines. New service = protocol + live impl in OdockuSystem.
- Pure logic goes in OdockuCore with tests. UI changes: build, then compare with the matching design PNG.
- Quitting or crashing must never leave the user without a Dock.
- Don't add third-party dependencies without asking (Sparkle is pre-approved for M7).
- Commit per finished task; message `<area>: <what>`; tick the task in ROADMAP.md in the same commit.

## Agent workflow (see .claude/agents)
Main session plans and reviews; delegate execution:
- `researcher` (Haiku) — find code, read SDK headers/docs, pull design values. Returns ≤15-line answers.
- `implementer` (Sonnet) — one ROADMAP task: code + tests + build, returns a short diff summary.
- `reviewer` (Opus) — read-only review of risky diffs (concurrency, AX/event taps, Dock prefs, perf).
Don't spawn an agent for something a single Read/grep answers. `/next-task` runs the whole loop.
