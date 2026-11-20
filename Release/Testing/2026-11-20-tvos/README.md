# Tally Tangle TV reconciliation — 20 November 2026

App source revision: `3aa7e3d7c910c7d9309a17c739ba886bf9b63f2b`.

Base: GitHub `main`, `b3f7dcd762e2a37fbc1589ef9631114dd69df8b3`. The clean managed worktree fast-forwarded through Studio candidate `58f4c61d5dc0511e1a6ca9007fac0a34da7cddb3`, then applied the reconciliation fixes. Branch: `codex/tally-tv-reconcile`. The original checkout was left untouched.

Tested installed app executable SHA-256: `4e6c0355d612b9a3de96642b9e73b031b906e17288815b60610f2d0d7e2a4eda`. The simulator-installed executable was checked against that checksum. Later documentation, capture and test-harness commits do not change the app source.

## Result

**PASS — 7 tvOS Simulator remote tests, zero failures.** The run finished at 13:55 Amsterdam on 20 November 2026 (302.5 seconds of tests), with Xcode finalizing successfully at 13:57.

The real `Tally Tangle TV` app and its embedded Top Shelf extension build with Xcode 27.1, build `27A9275`. Runtime checks use tvOS 26.4 on a dedicated Apple TV 4K (third generation) 1080p Simulator, UDID `291087EB-885A-4D77-9EF4-14335AB1508D`. The test target launches the real installed bundle, `com.nathanfennel.RacetoDogMountain`, and every input uses `XCUIRemote`. Each launch uses a private QA save namespace.

The seven remote checks cover:

- Actual computer pick, score flight, line handoff, retained last score and leaving through Back.
- Next, Previous, completion, Back and reopening the same native 4×4 guide.
- A complete two-player round, save/relaunch/Continue, ownership and turn order, and New Game.
- Opponent selection at existing levels, two-player labelling, live 15×15 preview, 15×15 computer play and selected-opponent restoration.
- Guide navigation with app animation disabled.
- Native system Reduce Motion enabled through Settings, guide forward/reverse/Back, then restoration of the original system setting.
- All three real Top Shelf previews and links: first guide step, final guide step, and focus on the two-player card while the computer opponent remains selected.

Standalone checks pass: fifteen Codable rival IDs; all eighteen existing difficulty raw IDs; distinct deterministic decision signatures over 500 seeded boards; legal choices and no avoidable losing closes; all 108 legal four-move tutorial paths with exact score/removal checks; and old TV save decoding for all eighteen opponents in both player modes, including scores, history, ownership reconstruction and the new optional profile IDs. The experience checks also pass.

## Reconciled behavior

The fifteen extra rivals use different scoring policies, share existing levels and appear beside the original opponent at each level. Their cards have distinct symbol avatars, names and strategy descriptions. Saved original opponent IDs and the `tv.game.v1` schema remain readable.

The full title and bottom Home actions remain visible. Player and Board Size stay separate, with two-player Pass & Play and the TV-only 15×15 option. Focused tiles share one paint order above all neighbors. Live play uses Back and Continue rather than inaccessible Home/New Game/Replay controls. Results show owners and turn numbers and offer New Game.

A computer's actual choice is acknowledged for 300 ms before resolution. Number pills and glowing points fly for 480 ms, and lane/tile tints hand over in 700 ms. The score pill's intrinsic width prevents values such as `+11` from becoming an ellipsis. Plain names and portraits sit by scores. The guide's Next control receives focus after its view mounts. Shelf entry focus is separate from the saved opponent, so the two-player preview does not change that saved choice.

## Real captures

[Contact sheet](remote-captures.jpg), [computer turn recording](computer-turn.mp4), and [full-size captures](captures/).

The contact sheet only resizes and labels real Simulator screenshots. The video is a 5.5-second excerpt of the Simulator recording at its original speed. `points-flight.png` and `computer-pick.png` are frames from that recording. The complete XCTest evidence remains in the local result bundle named in `verification.json`.

The approved icon and Top Shelf source artwork are unchanged from `main`. Both icon sizes have three separate layers: opaque Back, transparent Middle and Front. Source dimensions are 400×240 and 1280×768, with 2× variants. Static shelf assets are 1920×720 / 2320×720 at 1× and 2×; dynamic previews are 960×540. Their real Home presentation and all three links were checked in Simulator.

## Other-platform preservation and limits

The full iOS app builds. The extracted non-TV guide is byte-for-byte the `main` implementation apart from its visibility declaration, including the iOS horizontal swipe gesture. New gameplay animation behavior remains scoped to TV. An additional iOS UI run did not start because Xcode reported an `invalidDigitCount(94232)` SDK metadata error; it was interrupted and is not counted as a passing test.

The existing localization audit is not a clean release gate: running the same checker on `main` finds 867 catalog issues and one uncatalogued literal label. This work does not translate the new opponent/settings descriptions; those use English fallback. No store submission, archive upload or physical-device install/test was performed. Fendoku focus and Settings feedback were not imported into this task.

## Reproduce

Use `Tools/TVRemoteQA/run.sh` with a dedicated tvOS Simulator UDID and a new absolute output directory. It records the revision, working diff, binary checksum, logs, result bundle and exported attachments. The runner accepts Simulator IDs only. Do not overlap separate test runs on one simulator.
