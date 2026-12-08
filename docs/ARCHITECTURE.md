# Odocku — Architecture

## Stack (decided)
| Concern | Choice | Why |
|---|---|---|
| Language | Swift 6.x, strict concurrency, Swift 6 language mode | Native, fastest, smallest footprint |
| UI | SwiftUI for views; AppKit for windows/panels/menus | SwiftUI gives native Liquid Glass; AppKit gives precise panel control |
| Glass | `.glassEffect`, `GlassEffectContainer`, `NSGlassEffectView` | Real Liquid Glass, GPU-composited by the system |
| Min OS / CPU | macOS 26 Tahoe, Apple silicon only (arm64) | Native glass; one arch = smaller binary, no Rosetta paths |
| Project | XcodeGen (`project.yml`) + local SwiftPM package `OdockuKit` | Text-only project (no pbxproj churn), fast module-level `swift test` |
| Tests | Swift Testing (`import Testing`) | Modern, parallel, concise |
| Distribution | Developer ID + notarized DMG, Sparkle updates (milestone M7) | App Store sandbox forbids Dock/event-tap/AX features |
| Signing (dev) | Apple Development, personal team `5RGYZWDBKL` | Stable signature ⇒ TCC permissions survive rebuilds |

## Process model
```
Odocku.app (LSUIElement agent: no Dock icon, menu bar extra only)
 └─ DockGuard (M5, SMAppService LaunchAgent, ~1 MB): watches the app pid; restores the native Dock if Odocku dies
```

## Modules (`Packages/OdockuKit`)
Dependency direction is strictly downward. Never import upward.
```
OdockuFeatures   Ring panel + views, Previews, Settings, Onboarding, MenuBar   (SwiftUI + AppKit)
      │
OdockuDesign     Glass tokens, metrics, Theme, shared glass components         (SwiftUI)
OdockuSystem     macOS integration services                                    (AppKit, AX, CG, SCK, Carbon)
      │
OdockuCore       Models, RingLayout geometry, Settings schema, config codec    (Foundation only — pure, 100% unit-testable)
```
`App/` is a thin shell: `@main`, AppDelegate wiring, Info.plist, entitlements, assets.

### OdockuSystem services (one file each, protocol + live impl so features can be tested with fakes)
| Service | API | Permission |
|---|---|---|
| `HotkeyService` | Carbon `RegisterEventHotKey` | none |
| `MouseTriggerService` | `CGEventTap` (session, active) for middle/other button | Accessibility |
| `AppMonitor` | `NSWorkspace` notifications (launch/terminate/activate/hide) | none |
| `DockPrefs` | read `com.apple.dock` (persistent-apps, recent-apps); hide via autohide + huge delay, restore originals | none |
| `WindowService` | `CGWindowListCopyWindowInfo` + AX (`AXUIElement`) for focus/minimise/close | Accessibility |
| `ThumbnailService` | ScreenCaptureKit `SCScreenshotManager` single-frame captures, sized to thumbnail | Screen Recording |
| `IconCache` | `NSWorkspace.icon(forFile:)` rasterised at slot size, `NSCache` | none |
| `BinService` | `~/.Trash` contents/size, empty via Finder AppleEvent | Automation (Finder) |
| `Permissions` | `AXIsProcessTrustedWithOptions`, `CGRequestScreenCaptureAccess`; refreshed on `com.apple.accessibility.api` distributed notification + app activation | — |

## Performance & memory budget (enforced in review)
- Idle: **0% CPU**, **≤ 40 MB** RSS. Ring open: ≤ 90 MB, first frame **< 50 ms** after trigger.
- Event-driven only — no timers/polling loops. Observe, don't poll.
- One ring `NSPanel`, created on first use then reused (`orderOut`, never re-created). Non-activating, `.canJoinAllSpaces`, `.fullScreenAuxiliary`.
- Thumbnails: capture only after hover delay, only visible windows, at display size; drop the cache when the ring closes.
- Icons cached at the exact pixel size drawn; never keep full-resolution `NSImage`s.
- Settings/Onboarding windows are created on demand and released on close.
- `@Observable` models; keep view bodies cheap; avoid `AnyView`; no per-frame allocations in ring animation.
- Profile with Instruments (Allocations, Time Profiler) at each milestone; record numbers in the PR.

## Concurrency rules
- UI + AppKit services are `@MainActor`. Heavy work (captures, trash sizing, search indexing) in `actor`s or `Task.detached` with `Sendable` results.
- C callbacks (Carbon, CGEventTap) hop to the main actor via a single trampoline; never capture non-Sendable state.

## Settings
Single `@Observable SettingsStore` (OdockuDesign/Features) backed by `UserDefaults`, schema + defaults + JSON export/import in `OdockuCore.Settings`. Keys are typed; no stringly-typed `@AppStorage` scattered in views.

## Risks / research spikes
- **Notification badges**: no public API (Dock reads LaunchServices status labels). Spike before committing.
- **Hiding the Dock**: no public API; autohide + `autohide-delay 1000` is the accepted approach. Must save and restore user's originals; DockGuard covers crashes.
- **Middle-click consumption** breaks browser middle-click; respect "Disable in these apps".
- **Hold-to-peek** uses Carbon `kEventHotKeyReleased` for the shortcut (no permission) and the middle-click tap's `otherMouseUp` for the mouse; a quick tap (< 0.3 s) in hold mode leaves the ring open. A held button sends drags, not hovers, so NSEvent drag monitors (installed only while the button is held, never in the blocking tap) feed `RingHitTest`, and SwiftUI hover stands aside meanwhile. A press whose up can't be seen (tap disabled mid-hold) is reported as `.cancelled`.
- **Hot corner** uses NSEvent mouse-moved monitors (no permission), installed only when a corner is chosen; costs a wake per mouse move then, 0 when idle or set to None.
