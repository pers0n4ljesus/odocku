# Odocku

A circular ring Dock for macOS. Press **⌥Space** (or middle-click) and your Dock appears as a Liquid Glass ring around the pointer — with live window previews, the Bin and the Dock's right-hand stacks — while the native Dock stays hidden.

Requires macOS 14+ (Sonoma or later) on Apple silicon (Liquid Glass on macOS 26+, frosted translucency on macOS 14–15). Free and open source.

## Install
1. Download `Odocku-<version>.dmg` from [Releases](https://github.com/pers0n4ljesus/odocku/releases) and drag Odocku to Applications.
2. Open it. macOS blocks the first launch because Odocku isn't notarized (it's built without a paid Apple
   Developer account): open **System Settings › Privacy & Security**, scroll down and click **Open Anyway**.
3. The welcome guide asks for **Accessibility** (shortcut, middle-click, focusing windows) and
   **Screen Recording** (window thumbnails). Both are optional, but the ring can't open without Accessibility.
4. To hide the macOS Dock, turn on **Hide the macOS Dock** (welcome guide or Settings › Native Dock). If macOS
   asks, allow Odocku in **System Settings › General › Login Items**: that small helper brings the Dock back if
   Odocku ever quits unexpectedly.

**Updates** arrive through Settings › About › Check for Updates… (or automatically, daily) and keep your
permissions. One exception: updating from 0.1.0 or 0.2.0 to 0.3.0 or later, grant **Accessibility** and **Screen
Recording** again — in System Settings, remove the old Odocku entry with – first (switching it off and on isn't
enough). Settings › General › Permissions shows what's granted. Hiding the Dock resumes on its own within about
20 seconds.

**Uninstall:** turn off Hide the macOS Dock (or quit Odocku, which always restores it), then move Odocku to the Bin and remove its entry from System Settings › General › Login Items.

## Develop
```bash
brew install xcodegen     # once
scripts/test.sh           # unit tests
scripts/run.sh            # build + launch (menu bar icon ◎, then ⌥Space)
xcodegen generate && open Odocku.xcodeproj   # to work in Xcode
```
Docs: [Roadmap](docs/ROADMAP.md) · [Architecture](docs/ARCHITECTURE.md) · [Design spec](docs/design/DESIGN.md) · [Releasing](docs/RELEASING.md).
Source design: `odocku UI.fig` (OpenPencil).

## License
Odocku is free software under the [GNU General Public License v3.0](LICENSE). Updates use
[Sparkle](https://sparkle-project.org) (MIT).
