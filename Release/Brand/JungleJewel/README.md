# Jungle Jewel app identity

User-selected concept 03: glossy lime and turquoise interlocking vine T’s on deep teal.

`approved-icon.png` is the unchanged approved concept. `mark.png`, `back.png`, and `leaf.png` are imagegen-derived components with generation instructions in `generation.json`. The mark and leaf layers have genuine transparency; backgrounds are opaque. `top-shelf-master.png` is the generated panoramic rainforest artwork; its prompt is recorded separately.

Run from the repository root:

```sh
swift Tools/generate-app-icon.swift
swift Tools/export-messages-icons.swift
```

These export the existing catalog dimensions for iPhone/iPad (including adaptive Duo layouts), native Mac, Watch, Messages, Vision, and TV. Duo uses the iOS app icon. Vision uses three 1024-square layers with a smaller central mark to fit the circular system mask. Watch also has extra circular-mask clearance.

TV includes three separate depth layers at 400×240, 800×480, 1280×768, and 2560×1536. Opaque Back, transparent Middle monogram, and transparent Front leaf accents produce actual depth separation. The mark occupies about three quarters of the available height with generous side clearance. The background fills the entire well. Top Shelf fallback artwork is exported at 1920×720, 3840×1440, 2320×720, and 4640×1440. The three 1920×1080 dynamic shelf cards use original shipped gameplay crops, archived under `OriginalShelf`, rather than generated game UI. Existing shelf actions and titles remain connected.

Open `preview.html` to compare icons and inspect illustrative TV parallax. Platform focus motion still requires runtime/device inspection; the HTML preview does not claim to reproduce the system renderer.

Specifications: [Apple app icon guidance](https://developer.apple.com/design/human-interface-guidelines/app-icons), [Top Shelf guidance](https://developer.apple.com/design/human-interface-guidelines/top-shelf).

The icon update requires new binary uploads. Historical 2.3 submission records describe the prior icon. New upload evidence is tracked separately for 2.3.1.

All four 2.3.1 (2026112101) releases uploaded through Xcode and were submitted November 22. iOS, macOS, and visionOS were observed Ready for Distribution on November 24; tvOS was resubmitted that day and confirmed Waiting for Review. Current receipts are in `Release/Readiness/2026-11-24/`. The submitted TV App Store icon was visually confirmed as Jungle Jewel in Connect. Remaining work is tracked in [TASKS.md](../../../TASKS.md).
