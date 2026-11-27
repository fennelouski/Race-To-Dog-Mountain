# Tally Tangle release

Remaining project work is tracked in [TASKS.md](../TASKS.md). Dated sections below retain the status observed at that time.

## tvOS resubmitted, 2026-11-24

tvOS **2.3.1 (2026112101)** was resubmitted and confirmed **Waiting for Review**. Apple had requested additional information under Guideline 2.1. The November 23 review reply already includes a launch-first physical Apple TV demonstration and feature/access details; matching review notes were already saved. Updated the rejected review item and selected Resubmit to App Review. Receipt: [Readiness/2026-11-24/tvos-submission-receipt.json](Readiness/2026-11-24/tvos-submission-receipt.json). iOS, macOS and visionOS 2.3.1 were observed as Ready for Distribution.

## Submitted for App Store review, 2026-11-22

All four **2.3.1 (2026112101)** releases — iOS, macOS, tvOS, and visionOS — were submitted through App Store Connect and confirmed **Waiting for Review**. The iOS build includes Apple Watch and Messages. Submission IDs, links, and confirmation screenshots are in [Readiness/2026-11-22/](Readiness/2026-11-22/submission-receipt.json).

The dedicated header (3840 × 1646) and search-results (3840 × 2560) images were visually verified as assigned to **iOS 2.3.1** before submission. Their local file hashes still match the discovery manifest. Existing automatic release settings were preserved. Earlier staging reports below are historical.

## Jungle Jewel icon update, 2026-11-21

The selected concept 03 is installed across iPhone/iPad/Duo, native Mac, Watch, Messages, Vision, and TV. TV includes three genuine depth layers at Home Screen and App Store sizes, four panoramic Top Shelf fallback exports, and three branded shelves using real gameplay. View [the artwork and illustrative parallax preview](Brand/JungleJewel/preview.html). Generation sources, prompts, reproducible Swift exporters, dimension/transparency checks, and archive-signature checks are in `Brand/JungleJewel/`.

All four **2.3.1 (2026112101)** builds uploaded successfully through Xcode Organizer. **iOS, macOS, visionOS and tvOS are all Ready for Review**, with the new builds processed, attached, and validated by App Store Connect. The TV upload initially identified missing display-name and arm64 capability metadata in the newer Top Shelf extension; both were fixed, rebuilt, and accepted on retry. Current receipts and the four-platform readiness screenshot are in `Readiness/2026-11-21/`. No new 2.3.1 release has been submitted for review.

The icon checks pass, but the localization audit independently flags 17 untranslated keys introduced by recent gameplay commits (867 missing translations across 51 languages), plus one uncatalogued TV label. Native focus-motion/headset appearance remains a device check. Earlier release records and the screenshot PDF below describe the preceding artwork. iOS, Mac, and Vision 2.3 were observed as Ready for Distribution on November 21.

## Submitted for App Store review, 2026-11-19

iOS 2.3 (2026111803), macOS 2.3 (2026111802), and visionOS 2.3 (2026111802) were submitted through App Store Connect. All three show **Waiting for Review**. tvOS remains **Ready for Review** and was not submitted in this action. Receipts, submission IDs, and confirmation screenshots are in `Readiness/2026-11-19/`. Earlier readiness reports below describe the prior staging state.

## App Store Connect completion, 2026-11-18

All four version 2.3 releases are **Ready for Review**, with **Item Ready to Submit** shown in their draft submissions. The final Submit for Review action has not been performed. iOS uses build **2026111803**; macOS, visionOS and tvOS use **2026111802**. Uploads and automatic distribution signing succeeded through Xcode. Final status evidence is in `Readiness/2026-11-18/all-platforms-ready.jpg` and each platform's `*-ready-final` files.

Dedicated header (3840 × 1646) and search-results (3840 × 2560) images are uploaded and assigned to iOS 2.3. Device previews passed on iPhone and iPad; Arabic inherits the primary artwork. The artwork-inclusive iOS draft was revalidated as Ready for Review at 13:04 on November 18. Exports and editable sources are in `Marketing/Discovery/`.

The iOS Game Center blocker was resolved by enabling the Game Center entitlement and linking GameKit on the Watch companion, whose friend games use the paired iPhone. The main app retains Game Center. tvOS Game Center remains off because this edition provides local play only.

All 50 available App Store locales are populated for every platform. The 49 additional locale entries per platform, all shared names/subtitles, and all additional Apple TV privacy entries were checked after reload against the prepared copy. The in-app catalog contains 428 translatable keys in 51 translated languages, including complete Amharic resources. Structural and placeholder checks pass; this is not native-speaker or rendered RTL/accessibility certification.

Marketing galleries contain ten images each for medium iPhone, large Dynamic Island iPhone, large Face ID iPhone, iPhone Duo, iPad 13-inch, Mac, Apple Vision Pro and Apple TV. Duo mixes closed, open portrait and open landscape poses. Existing Watch and Messages screenshots are retained. Translated store pages inherit the primary English-caption marketing images.

The preview PDF at `output/pdf/Tally-Tangle-App-Store-Preview.pdf` contains 300 native captures and 100 marketing images across 164 pages. Every requested platform has at least 30 native captures. The bonus medium-iPhone set has 27; three blank frames were excluded. Live Duo book/laptop poses, physical comfort, two-account Game Center delivery and live Messages delivery remain unverified and are not claimed by the evidence. The localized Mac archive includes matching universal dSYMs.

Current archives are `Tally-iOS-watch-gc.xcarchive` and `Tally-{Mac,Vision,TV}-localized.xcarchive` under `build/release-20261117/`. `python3 Tools/ReleaseChecks/verify-archives.py` validates current builds, strict signatures, Game Center packaging, compiled Amharic strings and TV shelf assets. Earlier sections below are historical records and are superseded by this completion report.

## App Store preparation, 2026-11-17

App Store Connect work is paused at the owner's request while the service is unavailable. The local preview is `output/pdf/Tally-Tangle-App-Store-Preview.pdf`. It contains 300 valid native captures and 100 marketing compositions, including additional iPhone sizes and Duo outer/open portrait/open landscape sets. Every requested platform has at least 30 captures. The additional medium iPhone set has 27 valid captures; three blank simulator frames were excluded and retained under `build/release-20261117/excluded-captures/`.

Store PNGs and editable SVGs are in `Release/Marketing/AppStore/`; `manifest.json` records dimensions, exact copy and capture hashes. Rebuild them with `Tools/Screenshots/render-marketing.mjs`. Build the PDF with `Tools/Screenshots/make-preview-pdf.py` using Python with Pillow and ReportLab. Original native PNGs remain in `Release/Marketing/Screenshots/`.

A new native `Tally Tangle TV` target provides remote-focused solo and local two-player games, 18 computer rivals, 4-14 boards, saved progress and replay. Its layered icons include 2x images and both Top Shelf variants. The first TV upload was rejected for missing wide Top Shelf metadata and a 2x icon background; those packaging omissions are corrected in the prepared archive. No replacement upload was attempted after the owner paused Connect work.

All four signed archives are version 2.3, build 2026111703, at `build/release-20261117/Tally-{iOS,Mac,Vision,TV}-ready.xcarchive`. Strict signature checks passed. `Release/Readiness/archive-audit.json` records binaries, compiled locales, symbols and packaging checks. Once Connect work resumes, `Tools/ReleaseChecks/upload-prepared.sh` uses Xcode's signed-in account and automatic distribution signing. The earlier visionOS build 2026111701 uploaded successfully before the outage; it is superseded by the local prepared build. Processing, build selection, final store metadata/localizations, media uploads, Messages media requirements and submission validation still need verification in Connect.

The localization audit covers 428 translatable keys in 50 translated UI languages. Eight missing Find Game/search/external-display keys were completed in all 50 languages. Literal UI keys and format placeholders pass. The historical Amharic app-name override remains; the rest of that locale falls back to English and is not a complete Amharic UI translation. This audit does not certify linguistic quality or store metadata translations.

The full release-check suite passes. Capture relaunches now terminate and launch separately to avoid the tvOS Home-screen race. Active Duo divisions use a system split arrangement for the board and score controls; home controls stay in one usable pane. These changes compile and are included in the prepared archives. Final live book/laptop-pose verification remains pending because Device Hub and simulator commands became unresponsive; no unverified pose images are included in the preview. Physical-device comfort, accessibility operation, two-account Game Center delivery and live Messages delivery remain runtime checks.

## Marketing screenshots, 2026-11-12

Debug builds have a showcase mode: `-MountainUITests -MountainTestSession <uuid> -MountainMarketingCapture -MountainShowcase <1–30>` opens one of 30 prepared scenes in a private store (home and title growth, games from 4 × 4 to 14 × 14 against several rivals, pass and play, computer versus computer, finishes, settings, history, the guide, replay and player editors). Every board comes from real AI moves on a seeded deal. `bash Tools/Screenshots/capture-mac.sh <folder>` captures the Mac set at 2560 × 1600; `bash Tools/Screenshots/capture-sim.sh <udid> <app> <bundle id> <folder>` captures a simulator set (iPhone 6.9" 1320 × 2868, iPhone 6.5" 1242 × 2688 on iOS 18.6, iPad 13" 2064 × 2752, Apple Vision Pro 3840 × 2160). iPhone Duo has two App Store screenshot sizes: the outer display at 1398 × 2034 (`DISPLAY_ID=1`, in `iphone-duo-closed/`) and the inner display at 2007 × 2853 (`DISPLAY_ID=3`, for `iphone-duo-open/`). The inner set is not captured yet: the simulator must first be opened in Device Hub, and `simctl` has no command for that. The iOS simulator build needs the iOS 27 scene-accessory calls stubbed on the 26.5 SDK. Captures are in `Release/Marketing/Screenshots/`, one folder per device size.

## Version 2.1, build 8 — 2026-10-01

macOS and visionOS are **Waiting for Review**. The iOS build, including Watch and Messages, uploaded and processed but is blocked by required Messages screenshots and a conflicting App Store Connect Game Center entitlement check. The prior iOS build 7 submission was removed to replace it. Current media, submission IDs, verification and limitations are in [submission-2.1-8.md](submission-2.1-8.md). Earlier sections below are historical records.

## Apple Watch edition, 2026-09-30

The `Tally Tangle Watch` scheme builds an independent native watchOS 10+ game. Classic starts with a 4 × 4 board, human first and computer player 2. All sixteen human rivals, adaptive accuracy and replay reuse the existing game. Watch play is fixed at 4 × 4; only rival difficulty is configurable. Native vertical pages separate moves, board, score/replay and settings. A thin gold/mint/remaining-points bar sits in a separate footer below the moves, away from the native clock. Exact totals have their own page. Controls use icons, portraits and numbers, with descriptive VoiceOver labels; only exit confirmation displays explanatory text. Large legal-number buttons and Crown scrolling suit wrist play. Every move is saved locally. Computer turns pause while inactive or dimmed, and on any page except Moves, during replay and during exit confirmation. The home backdrop is static and the game uses plain pine.

Run `./script/build_watch_and_run.sh` or Codex **Run Apple Watch** to rebuild, install and open the watch simulator. The script preserves saved matches. Debug simulator and unsigned watchOS device Release builds passed. Production rules, computer lifecycle, persistence, replay and adaptation checks run with `bash Tools/ReleaseChecks/run.sh`. iOS, macOS and visionOS regression builds passed after the shared scenery extraction.

The independent visual finish review returned `ship` for the supplied 40 mm and 42 mm captures and source. Native simulator captures and verification are recorded in `/Users/nathan/Documents/GitHub/app-store-audit/2026-09-30-race-watchos/`. Physical Watch battery, haptic comfort, VoiceOver and accessibility text sizes remain hardware/runtime checks. The device build is unsigned; this work does not constitute a watch App Store upload or submission. No phone sync, complications or widgets are included.

## Native visionOS build — 2026-09-30

The `Tally Tangle Vision` scheme builds a native SwiftUI app for visionOS 2 and later. Its floating alpine window opens with the invitation and named human rival beside Play. The wide game centers a larger board between both scores, with subtle depth and native hover feedback. Compact windows use vertical scrolling. The three-layer Vision Pro icon matches the pine, cream, amber and mint palette. Classic rules, sixteen difficulty levels, human-first defaults, adaptive accuracy and paused computer replay use the existing game.

Run `./script/build_vision_and_run.sh` or Codex **Run Vision Pro** to rebuild, install and open the app in an available Vision Pro simulator. Debug simulator and unsigned arm64 device Release builds passed, as did the production game checks and iOS/macOS regression builds. The app was installed and launched in the visionOS 26.5 simulator, and the native home was captured. The reviewer scored the home/source corrections separately; live visionOS gameplay, replay, compact layout, large text, gaze/pinch comfort and physical-headset performance remain unverified. Shared Simulator focus and synthetic input prevented a reliable live gameplay check.

The device build at `build/vision/Build/Products/Release-xros/Tally Tangle Vision.app` is unsigned (`CODE_SIGNING_ALLOWED=NO`); this is not a headset installation or App Store submission. Build logs, native capture and receipt are in `/Users/nathan/Documents/GitHub/app-store-audit/2026-09-30-race-visionos/`.

## Native macOS build — 2026-09-30

The separate `Tally Tangle Mac` scheme builds a native SwiftUI application for macOS 14 and later. It reuses the Classic game, sixteen rivals, portraits, animated scenery and icon. At desktop widths the score and replay controls sit beside the board; narrower windows scroll. Native commands provide New Game (⌘N), Replay (⌘R), player options (⌘,), and Leave Game (⇧⌘W); Escape also opens the leave confirmation.

Run `./script/build_and_run.sh` or the Codex **Run** action to rebuild and launch Debug. A universal Apple Silicon/Intel Release app is at `build/mac/Build/Products/Release/Tally Tangle Mac.app`. Both Mac configurations and the iOS simulator build passed; production game checks passed. Native checks verified human-first play, computer response, replay, menu shortcuts, player settings and compact-window scrolling. Strict signature verification passed. This build is signed locally, without notarization or Mac App Store submission. Receipt, build logs and native captures are in `/Users/nathan/Documents/GitHub/app-store-audit/2026-09-30-race-macos/`.

## Version 2.1, build 7 — 2026-09-30

The alpine redesign now has 16 human computer rivals with named difficulty levels, illustrated portraits, profile-specific motion and optional dialogue (off by default). The computer defaults to player 2; the lone human starts. Computer-only opening turns wait for Play. Replay keeps a snapshot of the last computer move and pauses live play. Completed human-versus-computer results adjust accuracy slightly, capped at two steps; changed player roles and demonstrations do not adjust it. Manual difficulty changes reset the adjustment.

The new opaque 1024-pixel mountain icon feeds every supported iOS device class and compatible iOS installs. Matching legacy icon exports were refreshed. Exact icon and portrait generation prompts are recorded beside this release. Six App Store compositions in `Release/Marketing/` combine a generated alpine backdrop, exact typeset captions and unchanged native screenshots from version 2.1 build 7. Their capture hashes, copy and output dimensions are in `manifest.json`.

Verification: Debug simulator build and Release archive succeeded; strict signature verification passed. `bash Tools/ReleaseChecks/run.sh` passes Classic legality, all 16 AI levels, human starts, score conservation, replay isolation, bounded win/loss adaptation, explicit Play gates and cancellation on exit/replay/inactive/dismissal. Current native phone 6.9-inch and iPad 13-inch captures verify home, human move/computer response and replay. Earlier native checks also exercised all 16 selections, dialogue and computer-only Play. Independent visual review returned `ship` for current default-size native screens, portraits and icon. The marketing reviewer scored its one typesetting correction resolved. Current rendered large Dynamic Type, VoiceOver and physical-device performance remain outside that review.

Release archive and successful distribution upload are preserved outside this repo in `/Users/nathan/Documents/GitHub/app-store-audit/2026-09-30-race-2.1-build7/`. App Store Connect version 2.1 was created, Classic-only metadata saved, and build 7 uploaded successfully. Submitted September 30, 2026 at 19:13 Europe/Amsterdam. App Store Connect visibly confirms **Waiting for Review**, version **2.1 (7)**, submission `4147317b-6a51-4cfe-a521-dfead4c50bfc`. Receipt and final screenshot are `submission-receipt.json` and `waiting-for-review.png` in that audit directory. The existing automatic-release-after-approval setting was preserved.

## Current UI redesign, 2026-09-30

The current worktree launches into an alpine poster scene with direct Play, animated clouds/stars/trail, cream serif display lettering, and amber/mint rivalry colors. Player configuration and instructions are secondary sheets. The custom tile board animates score changes and turn highlights, gives move/result haptics, and offers a confetti result and immediate rematch. Classic is the only Swift game mode; the old Plus preference cannot select another mode. Existing names, board-size preferences and win-history keys remain in use.

Scenery updates only its Canvas at up to 30 fps, pauses while covered or inactive, and has a static Reduce Motion alternative. Large text changes the title composition and stacks score panels; large boards scroll rather than shrinking touch targets below 44 points. Computer turns require an active application and pause during exit confirmation.

Verification: Debug simulator build succeeded. `bash Tools/ReleaseChecks/run.sh` passes Classic legality, repeated/out-of-range moves, board limits, AI completion, score conservation, dialog cancellation, inactive/background pause, and dismissal checks. Native captures cover iPhone 17 opening at regular and largest accessibility text sizes, system light/dark appearance, and iPad Pro 11-inch opening and board. Native iPad interaction checks cover Play, a human move and computer response, in-game player controls, complete matches, result and rematch controls, persisted win display and board-size editing. The visual finish review returned `ship` for those supplied captures and source. Physical-device performance and VoiceOver operation were not verified.

Captures: `/Users/nathan/Documents/GitHub/app-store-audit/2026-09-30-race-ui/`. This is a local UI preview, not an App Store upload or submission. Previous archives below describe earlier revisions.

## Earlier release preparation

Apple ID 971329310, bundle `com.nathanfennel.RacetoDogMountain`, team EJLR2RPSV2. Prepared iOS version 2.0 build 5 fixes computer turns continuing behind the exit confirmation. Build 4 and earlier archives remain preserved as prior evidence.

The SwiftUI setup and board preserve Classic row/column and Plus neighbor-flip rules, human/computer choices, board sizes and the existing `playerNamevvvotherName` win-history keys. Both modes keep a random first player. Used tiles cannot score again. Computer turns pause when inactive or when the exit confirmation is open. Cancel resumes play. Board cells have spoken row, column, value and Plus ownership; Reduce Motion disables move animation. Quitting no longer initializes an unused legacy Core Data store. Existing files and preferences remain intact.

Run `bash Tools/ReleaseChecks/run.sh` for production-model checks of legal/illegal/repeated moves, score conservation and complete computer games in both modes. The runner also executes the actual computer-task body and identity with isolated state to verify dialog pause, Cancel resume and task cancellation. These checks do not verify native visuals or touch controls.

Still required: actual phone/iPad setup and both-mode games, interrupted turns, win-history relaunch, VoiceOver, large text and dark mode; current screenshots; authenticated Apple distribution export/upload, processing and build selection; current metadata verification and submission. The supplied review contact was already saved and visually verified in App Store Connect. Verify Waiting for Review or In Review before reporting submission.

Native releases are outside the parent workspace AWS/Vercel policy. Apply that policy to any future website or API deployment.

Build 4 adds the canonical Privacy Policy link at Home > Privacy > Privacy Policy. All app behavior, storage, bundle/team and entitlements remain unchanged. Previous build 3 archives and source evidence are retained; they do not prove build 4 runtime, screenshots, upload or submission. Build 4 compilation and strict archive verification passed; actual link navigation remains part of native QA. Build 5 passed Release archive and strict signature verification. Its actual native QA and screenshots remain pending before upload.


## Social play development preview · 30 September 2026

The full-size editions now have a multi-game lobby. New local games and pass-and-play games save independently, resume after relaunch and keep completed games in a disclosure. Game Center uses native two-player turn-based matches with invitations, refreshed authoritative moves and rematches. The iOS app embeds the `Tally Tangle Messages` extension: a fixed 4 × 4 board, one move per prepared bubble and an independent Messages session for every race. The player taps the native Send control. No custom server is required.

Run `bash Tools/ReleaseChecks/run.sh` for rules, computer turn gates, Watch persistence and validated social transcript/save checks. Shared schemes are `Tally Tangle`, `Tally Tangle in Messages`, `Tally Tangle Mac`, `Tally Tangle Vision` and `Tally Tangle Watch`. The `Tally Tangle in Messages` scheme uses the native Messages host; the main iOS scheme embeds the extension. Debug simulator and unsigned device Release builds compile the extension.

This is an unsubmitted development preview. Local concurrent games were exercised and survived relaunch. Live Game Center invitation, turn delivery, outcomes and cross-platform grouping still require service configuration, valid provisioning and two authenticated test accounts. Messages registered with the simulator, but opening its board/composer has not yet been verified. Before release, test both devices selecting old bubbles, alternating turns, cancelling a draft, finishing, rematching and keeping two races independent. Confirm the Messages-specific App Store icon requirements. Do not treat compilation or these checks as proof of live delivery. The Watch retains its simple solo game.
