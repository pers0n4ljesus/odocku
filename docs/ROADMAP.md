# Odocku — Roadmap

Each `- [ ]` is one task sized for one implementer run (≈1 PR-sized change).
`/next-task` picks the first unchecked task. Tick it (`- [x]`) in the same commit that completes it.
Tags: **[spike]** = research first (researcher agent), report before coding · **[ui]** = verify against design PNG.

## M0 · Foundation ✅
- [x] Repo, XcodeGen project, OdockuKit modules, scripts, agent setup
- [x] Walking skeleton: menu bar extra, ⌥Space opens a glass ring of running apps at the pointer, Esc/click-outside closes
- [x] `RingLayout` angular layout + tests

## M1 · Ring core
- [x] `RingModel` in Core: entries (pinned, recent, inner items, Bin) built from inputs; unit tests
- [x] `DockPrefs.readItems()` — import pinned + recent apps from `com.apple.dock`; feed `RingModel`
- [x] [ui] Ring visuals to spec: platter, inner well, hub, dividers, slot sizes, running dots, recent fade (compare `01-ring-invoked.png`)
- [x] [ui] Open/close animation (scale-and-spin; fade when Reduce Motion) + desktop dim scrim
- [x] Click slot → launch/activate app (NSWorkspace); ring closes after opening
- [x] Hover slot: magnify + ease neighbours along arc + hub shows name/subtitle
- [x] Hint pill at bottom of screen
- [x] Inner ring items: Launchpad, Downloads, Documents, Minimised windows (open in Finder for now)
- [x] Inner-ring-off single-ring layout (`wire-01b-inner-ring-off.png`)

## M2 · Activation
- [x] `Permissions` service + Accessibility prompt
- [x] Middle-click trigger via CGEventTap (consume event; skip "Disable in these apps")
- [x] Shortcut recorder control + persistence + conflict detection (Spotlight ⌘Space)
- [x] Shortcut behaviour: Toggle vs Hold-to-peek
- [x] Placement: pointer / screen centre; multi-display correctness
- [x] Other mouse button, hot corner triggers

## M3 · Native Dock replacement
- [x] [spike] Confirm Dock hide/restore approach on macOS 26/27; document exact defaults keys
- [x] `DockController.hide()/restore()` saving user originals; restore on quit
- [x] DockGuard LaunchAgent helper (SMAppService) restoring Dock on crash
- [x] Dock options applied system-wide — dropped later: System Settings already has them (user decision 2026-12-10)
- [x] Keep in sync with macOS Dock

## M4 · Windows & previews
- [x] `WindowService`: list windows per app (incl. minimised / other Spaces / hidden flags), focus, minimise, close via AX
- [x] `ThumbnailService`: ScreenCaptureKit single-frame captures, cached while ring open
- [x] [ui] Preview panel fan-out with tail, side flipping, 2-row grid for 6+ (`02-hover-window-previews.png`)
- [x] Keyboard nav in previews (← → Return) — "+ New Window" dropped (user decision 2026-12-09)
- [x] ~~Hub type-to-search~~ — dropped: Spotlight covers it, keep Odocku minimal (user decision 2026-12-09)

## M5 · Menus, Bin, editing
- [x] [ui] Hub fluid gauges: memory used (blue, left) │ GPU busy (green, right), fade out on hover (user decision 2026-12-09)
- [x] Hub stats style: Fluid │ Percentages (CPU, GPU, RAM) │ Off, in Settings › Ring (user decision 2026-12-09)
- [x] App context menu (windows, Keep in Odocku, Show in Finder, Hide, Quit/⌥ Force Quit) — Options submenu trimmed (user decision 2026-12-09)
- [x] Bin slot: full/empty icon, Dock-style menu (Open Bin, Empty Bin…), Empty Bin alert, drag-to-delete, eject disks — no recent-items/size menu (user decision 2026-12-09)
- [x] Drag to reorder / drag off to remove / drop from Finder to pin (sync on: write back to `persistent-apps` + Dock restart); must also make the context menu's Keep in Odocku work with sync on
- [x] Stacks (Downloads/Documents) as Fan / Grid / List
- [x] Ring full → second ring or pages
- [x] [spike] Notification badges feasibility — AX `AXStatusLabel`, read on ring open + hub tick (user decision 2026-12-10)
- [x] Notification badges on ring icons (`BadgeService` via Dock AX; Settings toggle, default on; verify with Dock autohidden)

## M6 · Settings, menu bar, onboarding
- [x] `SettingsStore` with every key from DESIGN.md + JSON export/import + reset
- [x] [ui] Settings window shell (sidebar) + General pane
- [x] [ui] Activation pane — disabled-apps list; trackpad gesture dropped (user decision 2026-12-10)
- [x] [ui] Ring pane
- [x] [ui] Window Previews pane
- [x] [ui] Native Dock pane
  (no mirrored Dock options: System Settings › Desktop & Dock has them, user decision 2026-12-10)
- [x] [ui] About pane (icon, version, Send feedback; the rest lands with its feature)
- [x] [ui] Menu bar extra to spec
- [x] [ui] Onboarding (permissions pager) to spec (+ About › Show welcome guide again)
- [x] Launch at login (SMAppService.mainApp) (+ General › Startup toggle)
- [x] Launchpad dropped; Applications stack takes its place (user decision 2026-12-10)
- [x] Stacks: pointer heading to an open stack doesn't hover-close it (user decision 2026-12-10)

## M7 · Ship
- [x] Open source under GPL-3.0 (`LICENSE`); free distribution, no paid Apple account needed (user decision 2026-12-10)
- [x] Performance pass: Instruments numbers vs budget in ARCHITECTURE.md (2026-12-12: idle 19 MB / 0% CPU, open 35–38 MB, closed 32–34 MB, first frame ~34 ms; Bin count no longer compiles AppleScript, running apps tracked by events, hosting view reused)
- [x] Ring-sized panel: the ring panel covers only the ring and grows for previews, stacks and drags; key hints in their own small panel (user decision 2026-12-12)
- [x] Ring appearance settings: Background (Liquid Glass / Solid / None), Glass animation (Fade in, default / Grow from pointer), Dim the desktop (its own window, stronger than the old scrim); costs in the footer. The open/close memory peak is now ~95 MB with the default look and ~33 MB with Solid or None (ARCHITECTURE › Peak; user decision 2026-12-12)
- [x] Settings › General › Permissions: live status of Accessibility, Screen Recording and the Dock helper with Grant… buttons, and how to clear a stale entry after an update; Debug builds no longer update themselves through Sparkle (that broke middle-click after 0.2.0); menu bar toggle renamed "Show menu bar icon"
- [x] Sparkle updates + appcast (+ General › auto-check toggle, About › Check for Updates, Sparkle credit); EdDSA key in the maintainer's Keychain, appcast on GitHub Pages, never installs silently (user decision 2026-12-11)
- [x] Verify DockGuard on an ad-hoc build: Dock hides and restores, a wrong-identifier peer is rejected, Login Items approval survives an update (ad-hoc launch constraints pin the helper's cdhash, so after an update the app re-registers the agent; hiding resumes in ~15–20 s)
- [x] Free release: ad-hoc signed DMG script, GitHub Releases, README install steps (Open Anyway; re-grant Accessibility after updates) — v0.1.0 published 2026-12-11, appcast live on GitHub Pages (`gh-pages`)
- [x] Stable release signing: self-signed "Odocku Release Signing" certificate in the maintainer's Keychain, so updates from 0.3.0 on keep Accessibility and Screen Recording (user decision 2026-12-12)
- [x] Grant… clears a stale permission row first (`tccutil reset` for Odocku's own bundle ID), so a grant left by another build (ad-hoc update, developer build) no longer blocks middle-click while System Settings shows it as on
- [x] 0.4.0 polish: Applications stack also lists ~/Applications; Minimised windows item dropped; Ring background "None" removed; fluid hub gauges removed (hub shows CPU/GPU/RAM percentages or nothing); fan stacks scroll with the wheel; Recent apps picker aligned (user decisions 2026-12-13)
- [ ] Optional, later: Developer ID signing + notarization ($99/yr Apple Developer Program; removes the Gatekeeper warning)
- [x] App icon — concept D, light with a blue-violet ring and hub (user decision 2026-12-10); `App/Resources/AppIcon.icon` (Icon Composer)

## M8 · Stacks, custom folders & network monitor
- [x] Folder access permissions: add usage descriptions (`Downloads`, `Documents`, `Desktop`) in `project.yml`, dismiss the ring when the macOS TCC prompt blocks first read, and show a clear denied-access glass card in stacks instead of a tiny empty panel
- [x] [ui] Hub network speed monitor & wider centre/inner ring geometry: live `↓`/`↑` KB/s–MB/s throughput (`getifaddrs`, ~1 Hz while ring open), wider hub & dynamic inner-ring spacing for comfortable layout, plus Settings › Ring › Hub toggle
- [x] [ui] Custom pinned folders in inner ring: pin up to 5 custom folders with curated SF Symbol + tint color picker in Settings › Ring (persisted in `SettingsStore`, works with inner ring on or off, opens as stack)
- [x] Stack file thumbnail previews: `QuickLookThumbnailing` async thumbnails with bounded LRU cache cleared on close, behind a Settings › Ring toggle (`Show file thumbnails in stacks`)
- [x] [ui] Stack Spacebar Quick Look preview: inline Liquid Glass Quick Look preview (`QLPreviewView`) beside the open stack toggled by Spacebar (with arrow-key navigation and Esc closing preview → stack → ring)
- [x] Stack file drag, copy, and move: drag files out of Fan/Grid stacks, drop files onto inner-ring folder icons or open stack/subfolders (Move by default, Option-Copy), plus `⌘C`/`⌘V`/`⌥⌘V` clipboard copy/paste/move and stack context menus

## M9 · Multi-folder explorer & minimal hub redesign
- [x] [ui] Minimal hub stats redesign: 2-zone circular complication layout (3-column CPU · GPU · RAM equator + refined `↓`/`↑` network speeds with muted labels/units and subtle shadow) and slightly roomier centre hub
- [x] [ui] Mini file explorer navigation in open stacks: click subfolders to browse in-place with Back/Forward history, clickable breadcrumbs (with drop support), empty-folder state, keyboard nav (`⌘[`/`⌘]`/`⌘↑`/`⇧⌘N`), and close button
- [x] Multi-open folder stacks: allow opening multiple inner-ring / custom folders simultaneously without closing existing ones, placed non-overlapping around the ring for side-by-side drag-and-drop with live reload of all open stacks

## M10 · Explorer polish, resizable windows & custom shortcuts
- [x] [ui] Start-aligned, stable-sized, resizable folder explorer: group folders first and top-leading align grid items, keep a consistent default explorer size across subfolder navigation (no shrinking), and add corner drag-to-resize
- [ ] Custom & Finder explorer shortcuts + resizable stack thumbnails: configurable Back / Forward / Zoom-in / Zoom-out shortcuts in Settings › Ring (plus Finder `⌘[`/`⌘]`/`⌘↑`/`⌘↓` and mouse Back/Forward buttons), and live thumbnail resizing (`32...112` pt) with grid reflow
- [ ] [ui] Resizable & zoomable Quick Look preview: corner drag-to-resize on `StackQuickLookView` and `NSScrollView` magnification zoom (`0.5×–4.0×` via header controls, `⌘+`/`⌘-`/`⌘0`, and pinch)
