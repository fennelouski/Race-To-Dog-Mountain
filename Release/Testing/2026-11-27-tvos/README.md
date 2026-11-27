# November 27 TV verification

These are unmodified Simulator captures, not mockups. All checks used tvOS Simulator; no physical install or store action was performed in this reconciliation.

## Original board preserved

Source `3ea2f0083cbcb571a6bf175b93ca604bde171b8c` removes the extra board-wide lane glow while retaining the existing board geometry, tile styling and accepted turn feedback. The full TV build and three targeted remote checks passed. See [board capture](board-preserved.png), [test summary](board-test-summary.json) and [binary/source record](board-revision.json).

## Latest main integrated

Source `5d6433c` merges the accepted TV changes with remote main's Jungle Jewel artwork and release records. The full TV app and embedded Top Shelf build passed. The remote test opened all three Top Shelf cards and checked the guide and two-player destinations: 1 test passed, 0 failures. Save compatibility and standalone strategy/tutorial checks passed again (18 legacy difficulty IDs, 15 saved rival IDs, 500 seeded boards, 108 legal four-move paths).

See [Top Shelf capture](merged-top-shelf.png), [opened guide](merged-guide.png), [opened Player screen](merged-player.png), [test summary](merged-test-summary.json) and [exact source/binary record](merged-revision.json). The final task-list/evidence commit changes documentation only after this tested revision.

The earlier full seven-test suite and animation recording remain in [November 20 evidence](../2026-11-20-tvos/README.md). Remaining project work is tracked only in [TASKS.md](../../../TASKS.md).
