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
 └─ DockGuard (M3, SMAppService LaunchAgent, ~1 MB, Contents/MacOS/DockGuard): on-demand via MachServices
    `app.odocku.Odocku.DockGuard` (peers must be Odocku signed by our team). The app says hello; the guard arms a
    kqueue exit watch on the peer pid, then replies, and only then does the app hide the Dock. When the last watched
    pid exits (or at startup with no Odocku running) it restores from `dockOriginals` and exits (`DockGuardPolicy`).
    Hide is refused, and the Dock restored, if the agent isn't approved in Login Items or the connection goes invalid.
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
| `DockPrefs` | read `com.apple.dock` (persistent-apps, recent-apps); hide via autohide + `autohide-delay 1000` + `killall Dock`, restore originals (absent keys deleted) | none |
| `WindowService` | `CGWindowListCopyWindowInfo` + AX (`AXUIElement`) for focus/minimise/close | Accessibility |
| `ThumbnailService` | ScreenCaptureKit `SCScreenshotManager` single-frame captures, sized to thumbnail; minimised windows return nil (icon fallback); LRU cache with a 24 MB byte budget (`ByteBudgetLRU`) and one shared `SCShareableContent` fetch per ring session, dropped on hide; calls carry the ring session number so late or reordered calls never touch a newer session | Screen Recording |
| `IconCache` | `NSWorkspace.icon(forFile:)` rasterised at slot size, `NSCache` | none |
| `BinService` | `~/.Trash` contents/size, empty via Finder AppleEvent | Automation (Finder) |
| `Permissions` | `AXIsProcessTrustedWithOptions`, `CGRequestScreenCaptureAccess`; refreshed on `com.apple.accessibility.api` distributed notification + app activation | — |

## Performance & memory budget (enforced in review)
- Idle: **0% CPU**, **≤ 40 MB** RSS. Ring open: ≤ 90 MB, first frame **< 50 ms** after trigger.
- Event-driven only — no timers/polling loops. Observe, don't poll. Sole exception: hub gauges (memory, GPU) sample ~1 Hz while the ring is visible and stop on close (user decision 2026-12-09).
- One ring `NSPanel`, created on first use then reused (`orderOut`, never re-created). Non-activating, `.canJoinAllSpaces`, `.fullScreenAuxiliary`.
- Thumbnails: previews must appear the instant an app is hovered (user decision 2026-12-09), so each ring opening, once its open animation ends, lists the windows of the running apps on the ring once (cached for the opening) and prefetches their thumbnails (4 at a time, at thumbnail size, inside the 24 MB LRU). Minimised windows are never captured. Everything is dropped when the ring closes; nothing runs while it is closed.
- Icons cached at the exact pixel size drawn; never keep full-resolution `NSImage`s.
- Settings/Onboarding windows are created on demand and released on close.
- `@Observable` models; keep view bodies cheap; avoid `AnyView`; no per-frame allocations in ring animation.
- Profile with Instruments (Allocations, Time Profiler) at each milestone; record numbers in the PR.

## Concurrency rules
- UI + AppKit services are `@MainActor`. Heavy work (captures, trash sizing) in `actor`s or `Task.detached` with `Sendable` results.
- C callbacks (Carbon, CGEventTap) hop to the main actor via a single trampoline; never capture non-Sendable state.

## Settings
Single `@Observable SettingsStore` (OdockuDesign/Features) backed by `UserDefaults`, schema + defaults + JSON export/import in `OdockuCore.Settings`. Keys are typed; no stringly-typed `@AppStorage` scattered in views.

## Risks / research spikes
- **Bin** (`TrashService`): the item count needs Full Disk Access or an already-granted Finder Automation (never prompted on ring open; nil → subtitle omitted). Empty Bin uses Finder Automation (AppleScript; first-use prompt).
- **Hub GPU gauge**: GPU utilisation comes from undocumented `IOAccelerator` `PerformanceStatistics` keys ("Device Utilization %", fallback "GPU Activity(%)"); degrades to an empty gauge if missing.
- **Window listing/focus** (`WindowService`): AX↔CG match uses private `_AXUIElementGetWindow` via `dlsym` (title + frame fallback if missing); AX calls use a 0.25 s messaging timeout so a hung app can't stall the main thread.
  - Cross-Space focus: AX doesn't list other Spaces' windows, so focus just activates the app (macOS switches Space per the user's setting); exact cross-Space focus needs private SkyLight, not used.
  - Titles come from AX; Screen Recording is only needed for the CG `kCGWindowName` fallback.
  - CG `.optionAll` also lists closed-but-retained window buffers as off-screen (62 of 75 off-screen layer-0 windows on a test Mac). Private `SLSCopySpacesForWindows` (dlsym, CGS name fallback) keeps only off-screen windows that belong to a Space. Without it, the fallback "has a CG title" needs Screen Recording.
  - Off-screen windows on a Space that is showing (`SLSCopyManagedDisplaySpaces` "Current Space") are ordered out, not on another Space: AX would list them otherwise. Browsers keep such windows (they captured blank as a phantom second preview), so the merge drops them unless the app is hidden.
  - Focus raises via AX and sets the app `AXFrontmost` (no reopen event); `NSWorkspace.openApplication` only when AX doesn't list the window. `minimizedWindows()` only queries AX for apps that have an off-screen normal window.
- **Thumbnails** (`ThumbnailService`): other-Space windows should usually still capture from the WindowServer backing store (unverified); minimised windows can't be captured, so they get nil and the UI shows the app icon.
- **Notification badges** (spike 2026-12-10): no public API (`NSDockTile.badgeLabel` is own-app only).
  - AX route (recommended): each Dock item (Dock pid → `AXList` → `AXDockItem`) has the undocumented attribute `AXStatusLabel` (String: "3", "•"; absent = no badge). Needs only Accessibility, which Odocku already has. Source: Menu-Bar-Dock issue #11 and Doll. Unverified while the Dock is autohidden; its AX tree should still exist.
  - No change notification: the Dock posts no AX notification for badge changes, and Doll polls once a second. Plan: read every badge in one pass when the ring opens. While it's open, `BadgeModel` refreshes at the hub's ~1 Hz interval with its own loop, because the hub may be set to Off. It never reads while the ring is closed. One pass reads the label first, then the subrole and URL only for badged tiles, and is capped at 0.5 s. Match items to ring apps by `AXURL` → bundle URL.
  - LaunchServices route (`_LSCopyApplicationInformationItem(…, "StatusLabel")`): signature only, from WebCore SPI. No known change notification, so it's no better than AX and riskier. Not used.
  - Failure mode: if Apple drops `AXStatusLabel`, badges just disappear and the ring and Dock are unaffected. Ship behind a Settings toggle (default on).
- **Hiding the Dock** (spike, macOS 27.2.1): no public API.
  - Keys (`com.apple.dock`): `autohide` (bool), `autohide-delay` (float, seconds), `autohide-time-modifier` (float). Hide = `autohide true` + `autohide-delay 1000` (+ `autohide-time-modifier 0` so a reveal isn't animated). No report of the delay being clamped on 15/26/27.
  - Originals are tri-state per key: value or **absent** (the default here: autohide is set, both delay keys are absent). Restore writes saved values and **deletes** keys that were absent; never write Apple's defaults back. Persist originals in Odocku's own defaults before the first write. Never overwrite them while hidden (after a crash, the live prefs are Odocku's values).
  - **Decision: write prefs (CFPreferences on `com.apple.dock`), then `killall Dock`, once per hide and once per restore.** On-device test (27.2.1, Dock frame read via AX `AXList` position while posting edge mouse moves):
    | Method after writing delay 1000 | Dock reveals at bottom edge? |
    |---|---|
    | prefs write only | yes, delay ignored |
    | private `CoreDockSetAutoHideEnabled` off→on | yes, delay ignored (autohide itself toggles live) |
    | private `CoreDockSetPreferences(["autohide-delay":1000,…])` | yes, ignored |
    | `killall Dock` | **no, fully hidden** |
  - So no private API is needed or used. `killall Dock` resets Mission Control and loses minimised-window state, and the wallpaper/Spaces redraw briefly, so only do it when the target state differs from the live prefs (never on a launch or quit that changes nothing). For ~1 s after a restart the Dock's AX list reports a zero frame.
  - System Events `dock preferences` AppleScript also has no delay property, and it needs Automation consent. Rejected. The `com.apple.dock.prefchanged` notification is unconfirmed, so don't rely on it.
  - ⌥⌘D: synthetic key events didn't toggle autohide in the test (inconclusive; synthetic hotkeys may not reach WindowServer). Decision: while hidden, `LiveDockPrefsWatcher` (vnode source on `com.apple.dock.plist`, only active while hiding) notices any change; if the Dock left our hidden state, `DockController.hide()` re-hides it. Saved originals are never touched.
  - `DockController` (M3) persists originals as JSON in Odocku's defaults (`dockOriginals`) before writing; prefs are read from the same layer they're written to (current user, any host), and hide is skipped when a profile forces the keys. Quit (incl. SIGTERM) restores and restarts the Dock even at logout: skipping the restart would leave the Dock hidden if the logout is cancelled after Odocku quit.
  - DockGuard restores from the persisted originals if Odocku dies (see Process model).
- **Dock options** (`DockOptionsService`): `com.apple.dock` `mineffect` ("genie"/"scale") and `show-recents` need a Dock restart (one per apply, only when they change). Global `AppleActionOnDoubleClick` ("Fill"/"Maximize"/"Minimize"/"None", as System Settings writes; legacy `AppleMiniaturizeOnDoubleClick` kept in step) needs no restart. That apps pick it up live is assumed (AppKit reads it per double-click), not verified. macOS prefs are the source of truth; Odocku stores no copy.
- **Middle-click consumption** breaks browser middle-click; respect "Disable in these apps".
- **Hold-to-peek** uses Carbon `kEventHotKeyReleased` for the shortcut (no permission) and the middle-click tap's `otherMouseUp` for the mouse; a quick tap (< 0.3 s) in hold mode leaves the ring open. A held button sends drags, not hovers, so NSEvent drag monitors (installed only while the button is held, never in the blocking tap) feed `RingHitTest`, and SwiftUI hover stands aside meanwhile. A press whose up can't be seen (tap disabled mid-hold) is reported as `.cancelled`.
- **Hot corner** uses NSEvent mouse-moved monitors (no permission), installed only when a corner is chosen; costs a wake per mouse move then, 0 when idle or set to None.
