# Odocku — Roadmap

Each `- [ ]` is one task sized for one implementer run (≈1 PR-sized change).
`/next-task` picks the first unchecked task. Tick it (`- [x]`) in the same commit that completes it.
Tags: **[spike]** = research first (researcher agent), report before coding · **[ui]** = verify against design PNG.

## M0 · Foundation ✅
- [x] Repo, XcodeGen project, OdockuKit modules, scripts, agent setup
- [x] Walking skeleton: menu bar extra, ⌥Space opens a glass ring of running apps at the pointer, Esc/click-outside closes
- [x] `RingLayout` angular layout + tests

## M1 · Ring core
- [ ] `RingModel` in Core: entries (pinned, recent, inner items, Bin) built from inputs; unit tests
- [ ] `DockPrefs.readItems()` — import pinned + recent apps from `com.apple.dock`; feed `RingModel`
- [ ] [ui] Ring visuals to spec: platter, inner well, hub, dividers, slot sizes, running dots, recent fade (compare `01-ring-invoked.png`)
- [ ] [ui] Open/close animation (scale-and-spin; fade when Reduce Motion) + desktop dim scrim
- [ ] Click slot → launch/activate app (NSWorkspace) + "Close after opening an app"
- [ ] Hover slot: magnify + ease neighbours along arc + hub shows name/subtitle
- [ ] Hint pill at bottom of screen
- [ ] Inner ring items: Launchpad, Downloads, Documents, Minimised windows (open in Finder for now)
- [ ] Inner-ring-off single-ring layout (`wire-01b-inner-ring-off.png`)

## M2 · Activation
- [ ] `Permissions` service + Accessibility prompt
- [ ] Middle-click trigger via CGEventTap (consume event; skip "Disable in these apps")
- [ ] Shortcut recorder control + persistence + conflict detection (Spotlight ⌘Space)
- [ ] Shortcut behaviour: Toggle vs Hold-to-peek
- [ ] Placement: pointer / screen centre / fixed; multi-display correctness
- [ ] Other mouse button, hot corner triggers

## M3 · Native Dock replacement
- [ ] [spike] Confirm Dock hide/restore approach on macOS 26/27; document exact defaults keys
- [ ] `DockController.hide()/restore()` saving user originals; restore on quit
- [ ] DockGuard LaunchAgent helper (SMAppService) restoring Dock on crash
- [ ] Dock options applied system-wide (minimise effect, double-click title bar, recents)
- [ ] Keep in sync with macOS Dock

## M4 · Windows & previews
- [ ] `WindowService`: list windows per app (incl. minimised / other Spaces / hidden flags), focus, minimise, close via AX
- [ ] `ThumbnailService`: ScreenCaptureKit single-frame captures, cached while ring open
- [ ] [ui] Preview panel fan-out with tail, side flipping, 2-row grid for 6+ (`02-hover-window-previews.png`)
- [ ] Keyboard nav in previews (← → Return), "+ New Window"
- [ ] Hub type-to-search (apps + settings)

## M5 · Menus, Bin, editing
- [ ] [ui] App context menu with Options submenu, ⌥ Force Quit (`04-app-context-menu.png`)
- [ ] [ui] Bin slot: full/empty icon, menu, Empty Bin alert, drag-to-delete, eject disks (`03-bin-menu-empty.png`)
- [ ] Drag to reorder / drag off to remove / drop from Finder to pin
- [ ] Stacks (Downloads/Documents) as Fan / Grid / List
- [ ] Ring full → second ring or pages
- [ ] [spike] Notification badges feasibility

## M6 · Settings, menu bar, onboarding
- [ ] `SettingsStore` with every key from DESIGN.md + JSON export/import + reset
- [ ] [ui] Settings window shell (sidebar) + General pane
- [ ] [ui] Activation pane · Ring pane · Window Previews pane · Native Dock pane · About pane (one task each)
- [ ] [ui] Menu bar extra to spec
- [ ] [ui] Onboarding (permissions pager) to spec
- [ ] Launch at login (SMAppService.mainApp)

## M7 · Ship
- [ ] Performance pass: Instruments numbers vs budget in ARCHITECTURE.md
- [ ] Sparkle updates + appcast
- [ ] Developer ID signing, notarization, DMG script
- [ ] App icon (from cover concept)
