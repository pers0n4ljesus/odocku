# Odocku

A circular ring Dock for macOS. Press **⌥Space** (or middle-click) and your Dock appears as a Liquid Glass ring around the pointer — with live window previews, the Bin and the Dock's right-hand stacks — while the native Dock stays hidden.

Requires macOS 26+ on Apple silicon.

## Develop
```bash
brew install xcodegen     # once
scripts/test.sh           # unit tests
scripts/run.sh            # build + launch (menu bar icon ◎, then ⌥Space)
xcodegen generate && open Odocku.xcodeproj   # to work in Xcode
```
Docs: [Roadmap](docs/ROADMAP.md) · [Architecture](docs/ARCHITECTURE.md) · [Design spec](docs/design/DESIGN.md).
Source design: `odocku UI.fig` (OpenPencil).
