# tvOS remote verification

Run from the repository with Xcode and XcodeGen installed. Use a dedicated **tvOS Simulator** with only Settings and this app installed; the Top Shelf check navigates that Home layout. Never run two test invocations on the same simulator at once.

```sh
Tools/TVRemoteQA/run.sh TV_SIMULATOR_UDID /absolute/path/to/new-evidence-folder
```

The runner builds the real `Tally Tangle TV` scheme and its embedded Top Shelf extension, installs that build, and drives it with `XCUIRemote`. Every app launch uses a unique private QA save namespace. Tests cover the native 4×4 guide, reversing/reopening, two-player play, persisted resume, results/New Game, rival selection at existing levels, the live 15×15 preview and play, animation disabled, and system Reduce Motion (restoring its original setting afterwards). Model checks exercise 500 seeded boards, 108 legal tutorial trajectories, stable difficulty IDs and legacy TV saves.

The output records the Git revision, any uncommitted diff, app binary checksum, build/test logs, the XCTest result bundle, and exported captures. Only simulator IDs from `simctl` are accepted. No archive, store upload or physical install is performed.
