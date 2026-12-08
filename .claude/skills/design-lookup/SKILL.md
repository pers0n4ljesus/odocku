---
name: design-lookup
description: Get exact design values for Odocku (sizes, colors, glass effect params, spacing, copy) from the OpenPencil design file when docs/design/DESIGN.md and the PNGs aren't precise enough.
---
# Design lookup

1. `docs/design/DESIGN.md` answers most questions. Screens: `docs/design/screens/*.png`.
2. For exact values, query the live design through OpenPencil (the app must be running with `odocku UI.fig` open; if it isn't: `open -a OpenPencil "odocku UI.fig"`):

```bash
tools/openpencil.py list_documents
tools/openpencil.py query_nodes '{"selector":"//FRAME[contains(@name,\"Hub\")]","page":"04 · UI — Liquid Glass","limit":20}'
tools/openpencil.py get_jsx '{"id":"<node id>","page_id":"420347947:4504"}'     # compact, exact styling
tools/openpencil.py export_image '{"ids":["<node id>"],"page_id":"420347947:4504","format":"PNG","maxEdge":800}' build/node.png
```

Pages: `420347947:4504` UI — Liquid Glass (hi-fi) · `420347947:23` Wireframes (behaviour notes) · `420347947:28` Flows · `420347947:18` Foundations.
Top frames on hi-fi page: Ring `4555` (ring node `4604`), Interaction states `4730` (hover `4731`, bin `4880`, context menu `5020`), Glass UI kit `5768`, Settings `5809`, Menu bar + onboarding `6186`.

`get_jsx` output is the cheapest exact spec: fills, strokes, radii, `glass({refraction, depth…})`, effects. Translate to SwiftUI with GlassTokens; add new tokens there rather than literals in views.
If DESIGN.md was missing something you had to look up, add one line to it.
OpenPencil allows few concurrent MCP sessions; the CLI closes its session after each call — don't run calls in parallel.
