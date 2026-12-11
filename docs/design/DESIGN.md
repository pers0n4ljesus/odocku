# Odocku — Design Spec (distilled from `odocku UI.fig`)

Read this first. Open a PNG in `screens/` only for the screen you are building.
Need an exact value not listed here? Use the `design-lookup` skill (OpenPencil CLI).

Source pages: 00 Cover · 01 Foundations (lo-fi kit) · 02 Wireframes (annotated, the
behaviour spec) · 03 Flows · 04 UI — Liquid Glass (hi-fi, the visual spec).
Hi-fi wins on visuals; wireframe annotations win on behaviour.

## Screens
| PNG | What |
|---|---|
| `01-ring-invoked.png` | Ring open over desktop, hint pill at bottom |
| `wire-01-ring-annotated.png` | Same, with numbered behaviour notes |
| `wire-01b-inner-ring-off.png` | Single-ring layout when inner ring is off |
| `02-hover-window-previews.png` | Hover an app → live window thumbnails panel |
| `03-bin-menu-empty.png` | Bin menu + "Empty Bin" alert |
| `04-app-context-menu.png` | Right-click app → Dock-parity menu + Options submenu |
| `05-settings-general-ring.png` | Settings, hi-fi: General + Ring panes |
| `wire-05-settings-all-panels.png` | Settings, every pane (General, Activation, Ring, Window Previews, Native Dock, About) |
| `06-07-menubar-onboarding.png` | Menu bar extra + first-run permissions onboarding |
| `glass-ui-kit.png` | Toggle, pop-up, buttons (default/destructive/primary), shortcut field |

## Visual language
Apple HIG + Liquid Glass (macOS 26+). Use **native** glass (`.glassEffect`, `GlassEffectContainer`,
`NSGlassEffectView`) — never fake it with blur+gradients. Font: system (SF Pro; design uses Inter as stand-in).
Settings / menus / alerts use stock SwiftUI/AppKit controls — they already match the kit.
Theme: System / Light / Dark (General › Appearance). Glass must read well in both.

### Tokens (collection "Glass", Light mode)
| Token | Value |
|---|---|
| Label/Primary | `#1D1D1F` |
| Label/Secondary | `#6E6E73` |
| Label/OnGlass | white |
| Tint/Regular | white @ 18% (ring platter) |
| Tint/Strong | white @ 72% (hub) |
| Tint/Dark | `#1C1C1E` |
| Accent | `#0A84FF` (use system accent) |
| Danger | `#FF3B30` · Success `#30D158` |
| Separator | white @ 40% |

### Ring geometry (default "Ring size", points)
Ring is content-fitted (user decision 2026-12-08): see `OdockuCore.RingGeometry`; icon size follows the Dock's `tilesize`; dividers 0.5 slot. The glass is a **ring, never a disc** (user decision 2026-12-08): `.clear` Liquid Glass outer band (track) + hub disc with see-through space between; inner items float on that clear space (no inner platter) — no tint, frosting, well fill or strokes on the glass. The table below is the old hi-fi reference, not the rule.

| Part | Spec |
|---|---|
| Outer platter | (old hi-fi: Ø576) circle, Tint/Regular, 1pt stroke white 35%, shadow y24 r60 black 25%, glass (refraction .7, depth 34) |
| Outer slot track | slot centres on radius **240** (old hi-fi reference) |
| App slot | 58×58 icon, corner 15 (continuous), + 5pt gap + running dot (4pt white) below |
| Inner well | Ø384, fill `#0B0820` @ 16%, stroke white 20%, inner shadow y6 r18 |
| Inner items | Ø48 glass circles on radius ≈122 at 45°/135°/225°/315° |
| Hub | Ø148 circle, Tint/Strong glass; idle, per Settings › Ring › Centre shows: Fluid (default; two gauges split by a thin gap — memory used (blue, left) │ GPU busy (green, right), gentle wave, no text, numbers in tooltip/VoiceOver) │ Percentages (three plain rows CPU / GPU / RAM) │ Off; fades out on hover; no search, no hide-Dock eye, Settings moved to the inner ring: user decisions 2026-12-09); shows hovered item name + subtitle ("3 windows", "Running", "24 items") |
| Dividers | 1.5pt white 40%, round caps, radial line across the slot track |
| Hint pill | bottom-centre of screen: `Click open · Hover windows · esc close` key-cap chips |
| Recent apps | opacity 0.62 |

Default angular layout (16 units, 22.5° each, clockwise from 12 o'clock):
pinned apps 0°…247.5° → divider (takes 1 unit, 270°) → recent apps 292.5°, 315° → divider (0 units, between) → Bin 337.5°.
Implemented in `OdockuCore.RingLayout` — keep tests in sync with this.

Slot states: Rest · Hover (enlarged ~1.3×, white 2pt focus ring, neighbours eased aside along the arc, others dimmed) ·
Menu open (accent ring) · Drop target (gap marker) · Faded (recent / minimised).

## Behaviour (from wireframe annotations)
1. **Invoke**: custom shortcut (default ⌥Space) or middle-click. Ring opens **centred on the pointer** (setting: pointer / screen centre; Fixed dropped — user decision 2026-12-08). The desktop dims behind it (black 28%, its own window; setting, default on — user decision 2026-12-12).
2. **Outer ring** = Dock's app section: pinned apps from 12 o'clock clockwise with running dots; recent apps faded between two dividers (9→12 o'clock).
3. **Inner ring** = Dock's right section: Applications, Downloads & Documents stacks (Applications replaced Launchpad — user decision 2026-12-10), Minimised windows, then a **Settings** gear (user decision 2026-12-09; joins the outer ring like the others when the inner ring is off). **Bin** is the last slot of the main ring (like Trash ends the Dock).
4. **Hub**: hovering a slot shows its full name in the hub; otherwise the hub shows the stats chosen in Settings › Ring (Fluid memory │ GPU gauges, CPU/GPU/RAM percentages, or nothing; sampled ~1 Hz only while the ring is open; they fade out on hover). No type-to-search (Spotlight does it), no hide-Dock toggle (menu bar + Settings have it), Settings sits on the inner ring — user decisions 2026-12-09.
5. Odocku lives in the menu bar; native Dock hidden when the option is on.
6. **Hover** a slot (≈250 ms, setting) → enlarge + bare window thumbnails beside the ring (Screen Recording), one small dot per window under them (only with 2+ windows), hovered one lit. **No platter, tail, header, titles or captions** (user decision 2026-12-09: minimal and self-explanatory; the PNG's panel is outdated). Click thumbnail = bring window forward; click icon = activate app. Thumbnails go on the side with room; 6+ windows → scrollable 2-row grid. Faded thumbnail = minimised / other Space. ← → choose (↑ ↓ switch rows in the 2-row grid), The frontmost window is highlighted as soon as previews show; Return focuses the highlighted one. No "+ New Window" button (user decision 2026-12-09).
7. **Bin**: click opens Bin in Finder; right-click/⌃-click → Dock-style menu (Open Bin ⌘O, Empty Bin… ⇧⌘⌫) — no count/size header or recent items, no menu on hover (user decision 2026-12-09); hovering shows the item count as the hub subtitle. Empty Bin closes the ring and shows a standard alert centred on the active screen. Drag files onto Bin = delete; drag a disk = eject. Icon shows full/empty.
7a. **Stacks**: clicking Downloads, Documents or Applications opens a stack beside the ring (side with room, like the window previews, never over the ring); hover only shows the name in the hub. Views (`stacksView` setting, Settings control in M6): **Fan** (default; up to 10 icons rising from the item's centre line, bowing away from the ring, glass name capsules on the far side, an Open in Finder chip last), **Grid** (one glass panel, scrolls past 4 rows, Open in Finder button in the corner) and **List** (stock menu, folders as submenus, Open in Finder last). Downloads sort by date added (newest first), the rest by name. Clicking an entry opens it and closes the ring; clicking the item again, empty space or settling the pointer on an app closes the stack (a pointer heading to the stack doesn't, "menu aim", user decision 2026-12-10); Esc closes the stack before the ring. No captions or headers (user decision 2026-12-09).
8. **Right-click / ⌃-click** an outer app slot → trimmed stock NSMenu (user decision 2026-12-09; no Options submenu, Open at Login, Assign To, Show All Windows or Move to Recent): window list (frontmost app's first window checked), Keep in Odocku ✓, Show in Finder, Hide ⌘H, Quit ⌘Q (⌥ → Force Quit ⌥⌘Q). Not-running apps: Keep in Odocku, Show in Finder, Open. Ring stays open unless an action is taken (Keep in Odocku keeps it open).
9. **Edit**: drag slot to reorder; drag off ring to remove; drop app from Finder to pin.
10. **Dismiss**: Esc, click outside, trigger again, or after launching an app (always; no setting — user decision 2026-12-08).
11. **Ring full**: second outer ring or pages via scroll wheel (setting). Bin + inner items stay on first ring.
12. **Inner ring off**: everything on one ring in Dock order: pinned │ recent │ Applications, Downloads, Documents, Minimised, Settings → Bin last. Slots re-spaced evenly.
13. **Safety**: quitting Odocku always restores the native Dock; if Odocku crashes the Dock comes back automatically (non-optional).

## Flow (03 · Flows)
⌥Space / middle-click → ring opens at cursor → user action:
click app → launch/activate → close · hover app → thumbnails → click thumb → window forward → close ·
hover/right-click Bin → menu → Empty? → erase, Bin icon empty → close · right-click app → Options/Hide/Quit ·
Esc / click outside / trigger again → close.

## App icon
`App/Resources/AppIcon.icon` (Icon Composer; macOS renders the Liquid Glass and the Dark/Clear/Tinted variants). Concept D from `docs/design/icon/concepts.png` (user decision 2026-12-10): white automatic-gradient background, ring (r 307, stroke 123 on the 1024 canvas) and hub (r 108), both glass, gradient #5AC8FA → #0A84FF → #7D5CFF. Edit the SVG layers in `Assets/` or open the file in Icon Composer.

## Settings (sidebar window, macOS System Settings style)
- **General** — Startup: Launch at login, Show in menu bar (off ⇒ open Settings by pressing shortcut twice). Appearance: Theme (System/Light/Dark segmented), Reduce motion (Use system setting / On / Off; fade instead of scale-and-spin). Ring: Background (Liquid Glass / Solid / None = bare icons and buttons with a soft shadow; stacks and hints stay solid), Glass animation (Fade in / Grow from pointer; glass only), Dim the desktop; the footer states the memory cost (user decision 2026-12-12). Updates & Data: Check for updates automatically (Sparkle's own preference, daily; user decision 2026-12-11), Export…/Import… config (JSON), Reset… (destructive; restores Dock, keeps pinned items).
- **Activation** — Keyboard: Shortcut (recorder; states Rest / Recording / Conflict e.g. "Used by Spotlight — choose another"), Shortcut behaviour (Toggle | Hold to peek: release launches hovered app). Mouse: Middle mouse button, Other mouse button (None/4/5), Hot corner (None/corners) — no trackpad gesture: no public API, macOS owns multi-finger gestures (user decision 2026-12-10). Placement: Open ring at (Pointer position / Screen centre), Disable in these apps (list).
- **Ring** — Layout: Icon size slider (scales the content-fitted ring; no separate Ring size slider), Magnification toggle + amount, When ring is full (Second ring | Pages). Contents: Show inner ring + item checkboxes (Applications, Downloads, Documents, Minimised windows; Applications replaced Launchpad, user decision 2026-12-10), Show recent apps (toggle + 1–6 count), Stacks view as (Fan | Grid | List); footer: "Drag icons to reorder, drag one off the ring to remove it, drop an app from Finder to add it." (no Edit ring items… button). Hub: Centre shows: Fluid | Percentages | Off (`hubStatsStyle`). Indicators: Running dots, Notification badges. User decisions 2026-12-10: no Ring size slider, no "Animate opening apps (pulse)" (the ring closes on launch), "Minimise windows into app icon" dropped (only affects the hidden native Dock; previews already show minimised windows).
- **Window Previews** — Show thumbnails on hover, Hover delay slider (0–1 s), Thumbnail size slider (140–320 pt wide); Which windows: include minimised, other Spaces, hidden apps; Actions: Close windows from preview (× on hover), Screen Recording permission status. User decisions 2026-12-10: no "Show window titles" setting (thumbnails stay bare, the title is only a tooltip); no "Clicking an app with windows" choice: clicking an app always brings it forward; previews pick a window (Cycle dropped: the ring closes after each click, so it would need a reopen per step).
- **Native Dock** — Hide the macOS Dock, Fallback if Odocku stops (always on, locked), Import from macOS Dock…, Keep in sync with macOS Dock, Restore native Dock now. No mirrored Dock options (minimise effect, title-bar double-click, recents, minimise into app icon): System Settings › Desktop & Dock already has them (user decision 2026-12-10).
- **About** — app icon, name, version + build, Show welcome guide again, Check for Updates… (Sparkle; disabled while a check runs), Feedback… (opens a prefilled GitHub new-issue page with the versions), License row (link "GPL-3.0 · Source on GitHub"), Acknowledgements row ("Updates by Sparkle" → sparkle-project.org, required by its MIT licence). User decisions 2026-12-10/11.

## Menu bar extra
Header (app icon, "Odocku", status "Native Dock hidden") · Open Ring ⌥Space · ✓ Hide macOS Dock · ✓ Middle-click opens ring · Settings… ⌘, · Quit Odocku ⌘Q.
Edit Ring Items… dropped: the ring is edited in place by drag (user decision 2026-12-10).
Header is a non-actionable item (disabled button with icon, title and subtitle: "Native Dock hidden" / "Native Dock shown"). Conditional warnings (Login Items approval, Accessibility) sit right after the toggles.

## Onboarding (first run, paged, 3 dots)
"Your Dock, in a ring" — needs Accessibility (shortcut + middle-click, focus windows) and Screen Recording (thumbnails).
Rows show Granted ✓ or a primary "Grant…" button. While any permission is pending, Grant… is the only primary action and Continue is muted; once both are granted Continue becomes primary. "Skip for now" always available.
Three pages with pager dots bottom-left, actions bottom-right (user decision 2026-12-11):
1. Welcome: app icon, "Your Dock, in a ring", one line on how to open the ring (current shortcut, or middle-click). Continue.
2. Permissions: the rows above (this is the PNG). Skip for now closes the guide.
3. Try it: "Hide the macOS Dock" toggle (same as Settings › Native Dock) and a primary Done.
Opens on first launch only (`onboardingSeen`; closing, Skip and Done set it). Settings › About › "Show welcome guide again" reopens it.
