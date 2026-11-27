# Tally Tangle project tasks

This is the shared task list for all platforms, releases, artwork, localization, and project maintenance. Update it as work is completed; keep release receipts in [Release/Readiness](Release/Readiness/) and implementation details in the existing design documents.

Updated November 27, 2026. App Store statuses below are the last observations from November 24, not a new account check. This list also includes the remaining work from the TV reconciliation and board-preservation changes.

Physical-device installs and store uploads/submissions require an explicit user request. Simulator checks may continue within an authorized development task. Physical automated tests may run only from 01:00–07:00 Europe/Amsterdam; use Xcode's UI when requested. Keep the live game board's established layout, tiles, colors and typography when doing follow-up work.

## Release follow up

- [ ] Check the outcome of tvOS 2.3.1 (2026112101), resubmitted November 24 after the physical Apple TV demo and review information were supplied. Last observed: Waiting for Review. Record Apple's decision and address any further feedback. [Receipt](Release/Readiness/2026-11-24/tvos-submission-receipt.json).
- [ ] Before the next publication, audit every localized store description, promotional field, release note, screenshot caption, creative asset, and marketing website against the marketing-copy rule in [AGENTS.md](AGENTS.md). Inspect final rendered assets as well as source text. Review the localized TV privacy text in `Tools/Localization/store-copy.ndjson` and `Release/Readiness/app-store-metadata-localized.json`, which includes the prohibited term in English and needs a language-by-language audit.
- [ ] When the next release is authorized, prepare new version/build identifiers and signed archives from the merged gameplay source. The existing 2.3.1 (2026112101) archives and submission receipts do not establish inclusion of this merged gameplay revision; verify their source revision rather than treating those older binaries as proof of the accepted TV work. Validate the assembled app and embedded extensions before any authorized upload.
- [ ] Refresh the App Store preview PDF and screenshot sets when preparing the next release so they reflect Jungle Jewel and the current UI. The existing PDF shows earlier artwork. Decide whether to complete the optional medium-iPhone set from 27 to 30 valid captures and add localized screenshot captions.

## Localization

- [ ] Resolve the current localization audit: 17 existing UI keys lack 867 translations across 51 languages, and 19 literal UI labels are uncatalogued after the TV merge. Add and translate all 19, including the new rival descriptions, opponent picker labels, guide Next control and `Back to home`; then run `python3 Tools/ReleaseChecks/check-localizations.py` until it passes and rerun `bash Tools/ReleaseChecks/run.sh`. English fallback is not completed localization. [Current audit](Release/Readiness/localization-audit.json).
- [ ] Review translation quality with native speakers and inspect rendered RTL, large text, and accessibility layouts on the supported platforms. Structural coverage alone does not establish language quality.

## Device and service verification

- [ ] Rerun the iOS guide UI test once Xcode's `invalidDigitCount(94232)` SDK metadata issue is resolved or a working Simulator/toolchain is selected. Exercise forward/back swipes, Next/Previous, branching to a different legal tile, reopening and Reduce Motion. The iOS build and preserved guide source passed inspection; the extra November 20 iOS UI run did not start and must not be counted as a runtime pass. [TV reconciliation evidence](Release/Testing/2026-11-20-tvos/README.md).
- [ ] Verify the read-only external-display composition over hardware AirPlay and a cable: Home, a live round, results, screen-shape changes and reconnect. Confirm the portrait phone remains the controller, its game survives reconnect, and the external view never runs a second AI/game controller.
- [ ] Verify Game Center invitations, turns, results, rematches, interruptions, and concurrent races with two authenticated accounts across iPhone/iPad, Mac, and Vision Pro. Include Watch inbox refresh and turn delivery through a paired iPhone, with offline and reconnect behavior. [Feature notes](Release/cross-platform-multiplayer.md).
- [ ] Exercise Messages on two devices: open the board/composer, send alternating moves, reopen old bubbles, cancel drafts, finish, rematch, and keep simultaneous conversations independent.
- [ ] Verify iPhone Duo book and laptop poses, outer/open portrait/open landscape layouts, and division changes during play. Previous live pose checks were blocked by simulator tools.
- [ ] Complete physical-device accessibility checks: VoiceOver, largest text, focus/selection, contrast, interrupted games, and saved-progress relaunch. Include physical Watch battery and haptic comfort, and Vision Pro gaze/pinch interaction, compact windows, and prolonged-use comfort.
- [ ] Verify Jungle Jewel depth and focus motion on physical Apple TV and headset icon appearance on Vision Pro. The November 23 Apple TV launch/gameplay demo is available in the review conversation; static layer validation does not establish focus-motion behavior.

## Maintenance and deferred choices

- [ ] Update `Tools/ReleaseChecks/verify-archives.py` to support current archive directories and marketing versions instead of assuming the November 17 archives and version 2.3. Keep historical audit receipts intact.
- [ ] Reassess the legacy Objective-C controllers, unused Core Data scaffolding, and modernization proposals against the shipped SwiftUI app before removing code or scheduling more migration. Preserve existing saves and player history. Review current regression/UI-test gaps and profile animation/memory costs where needed.
- [ ] Decide whether the older optional proposals remain useful: iPad multiple windows and scene restoration, audio feedback/music, cloud progress/preferences, and analytics/crash reporting. Define scope and privacy requirements before implementation; these are deferred product decisions.

## Completed in this release

- [x] Package Jungle Jewel across iPhone/iPad, Mac, Watch, Messages, Vision Pro, and TV, including layered TV icons and Top Shelf artwork.
- [x] Upload all four 2.3.1 (2026112101) builds and submit them for review. iOS, Mac, and Vision Pro were observed Ready for Distribution on November 24.
- [x] Verify the header and search-results artwork assigned to iOS 2.3.1.
- [x] Resubmit tvOS with the already supplied physical-device demo and review notes; verify Waiting for Review.
- [x] Confirm the submitted tvOS App Store icon in Connect matches Jungle Jewel. [Preview](Release/Brand/JungleJewel/tv-store-icon-preview.png).

## Completed TV reconciliation

- [x] Preserve all 18 existing difficulty IDs and legacy TV saves while adding 15 distinct strategy rivals at existing levels, with readable names, avatars and two-player Pass & Play labelling.
- [x] Keep board size separate with a live preview and 15×15 support. Retain the live board's existing geometry and tile styling; remove only the extra board-wide lane-glow layer requested to be left out on November 27.
- [x] Verify the complete seven-test remote Simulator flow for Home, Player, board preview/play, guide navigation and reopening, result/New Game, resume, Reduce Motion and all three Top Shelf links. [November 20 evidence](Release/Testing/2026-11-20-tvos/README.md). The November 27 board-only follow-up also passed the TV build and three targeted Simulator remote checks.
- [x] Preserve the original non-TV guide and iOS swipe implementation; keep the new gameplay feedback TV-only. Standalone checks cover 500 seeded boards, 108 legal four-move guide paths, rival ID stability and old-save compatibility.

- [x] Merge the accepted TV source with the latest Jungle Jewel artwork and release records; rerun the full TV build, save/model checks and all three Top Shelf destinations on Simulator. [November 27 captures and exact revisions](Release/Testing/2026-11-27-tvos/README.md).
