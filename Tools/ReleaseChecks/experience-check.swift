import Foundation
@main struct ExperienceChecks {
    static func main() throws {
        var lesson = MountainTutorial()
        let initial = lesson.game.tiles.map(\.value)
        precondition(!lesson.choose(0), "Off-row tutorial action must be rejected")
        for step in 0..<4 {
            precondition(lesson.step == step && !lesson.finished)
            precondition(lesson.choose(lesson.game.legalMoves[0]))
            precondition(lesson.game.isValid && lesson.game.moves == step + 1)
        }
        precondition(lesson.finished && !lesson.choose(lesson.game.legalMoves[0]))
        lesson.navigate(to: 0); precondition(lesson.game.tiles.map(\.value) == initial)
        lesson.navigate(to: 4); precondition(lesson.finished)
        lesson.navigate(to: 1); precondition(lesson.choose(lesson.game.legalMoves.last!))
        precondition(lesson.step == 2 && !lesson.canGoForward, "Changing an earlier choice must invalidate later steps")
        lesson.navigate(to: 4); precondition(lesson.step == 2)
        var paging = MountainTutorial()
        paging.navigate(to: -1); precondition(paging.step == 0)
        let choice = paging.game.legalMoves.last!
        precondition(choice != paging.game.legalMoves.first!)
        precondition(paging.choose(choice))
        let chosenScores = paging.game.scores
        paging.navigate(to: 0)
        precondition(paging.advancePage() && paging.lastMove == choice && paging.game.scores == chosenScores)
        for step in 2...MountainTutorial.lastStep {
            let expected = paging.game.legalMoves.first!
            precondition(paging.advancePage() && paging.step == step && paging.lastMove == expected && paging.game.isValid)
        }
        precondition(!paging.advancePage() && paging.finished)
        paging.navigate(to: 3)
        let newBranch = paging.game.legalMoves.last!
        precondition(paging.choose(newBranch) && paging.finished && paging.lastMove == newBranch)
        var demonstration = MountainTutorial()
        let slots = demonstration.game.tiles.map(\.id)
        let originalValues = demonstration.game.tiles.map(\.value)
        let expectedTiles = [4, 0, 1, 5]
        let expectedPoints = [13, 4, 11, 6]
        let expectedScores = [[13, 0], [13, 4], [24, 4], [24, 10]]
        var boards = [originalValues]
        for offset in expectedTiles.indices {
            let movingPlayer = demonstration.game.turn
            let legal = demonstration.game.legalMoves
            precondition(demonstration.game.size == 4 && legal.first == expectedTiles[offset])
            precondition(demonstration.advancePage())
            precondition(demonstration.game.tiles.map(\.id) == slots)
            precondition(demonstration.game.scores == expectedScores[offset])
            precondition(demonstration.game.turn == 1 - movingPlayer)
            precondition(demonstration.change(from: offset) == .init(tile: expectedTiles[offset], points: expectedPoints[offset], player: movingPlayer, forward: true))
            let after = demonstration.game.tiles.map(\.value)
            precondition(after.indices.filter { after[$0] != boards[offset][$0] } == [expectedTiles[offset]])
            precondition(after[expectedTiles[offset]] == 0)
            boards.append(after)
        }
        precondition(!demonstration.advancePage())
        for step in (0..<MountainTutorial.lastStep).reversed() {
            demonstration.navigate(to: step)
            precondition(demonstration.game.tiles.map(\.value) == boards[step])
            precondition(demonstration.game.tiles.map(\.id) == slots)
            precondition(demonstration.change(from: step + 1) == .init(tile: expectedTiles[step], points: expectedPoints[step], player: step % 2, forward: false))
        }
        precondition(demonstration.game.scores == [0, 0] && demonstration.lastMove == nil)
        precondition(demonstration.choose(expectedTiles[0]) && demonstration.canGoForward,
                     "Re-selecting the same legal tile preserves the existing route")
        var pass = SavedMountainGame(size: 4, names: ["A", "B"], computers: [false,false], difficulty: .level1, adjustment: 0)
        precondition(!pass.hasScore && pass.category == .passAndPlay)
        pass.game.play(pass.game.legalMoves[0]); precondition(pass.hasScore)
        let ai = SavedMountainGame(size: 4, names: ["A", "B"], computers: [false,true], difficulty: .level4, adjustment: 0)
        precondition(!ai.hasScore && ai.category == .ai && ai.title.contains("Finn (4)"))
        let names = ComputerDifficulty.allCases.map(\.name); precondition(names == names.sorted(), "Rival names rise alphabetically with difficulty")
        for profile in ComputerDifficulty.allCases { precondition(profile.displayName == "\(profile.name) (\(profile.rawValue + 1))") }
        let legacy = Data("{\"A\":{\"displayName\":\"Nathan\",\"symbol\":\"leaf.fill\"}}".utf8)
        let profile = MountainHumanProfile.read(identity: "A", data: legacy)
        precondition(profile.displayName == "Nathan" && profile.resolvedStyle == "symbol")
        precondition(MountainHumanProfile.read(identity: "B", data: legacy).resolvedStyle == "fonster")
        let updated = MountainHumanProfile.updating(identity: "A", displayName: "Nathan", symbol: "person.fill", data: legacy, avatarStyle: "photo", photoID: UUID().uuidString)!
        precondition(MountainHumanProfile.read(identity: "A", data: updated).resolvedStyle == "photo")
        precondition(MountainHumanProfile.updating(identity: "A", displayName: "A", symbol: "person.fill", data: updated, avatarStyle: "photo", photoID: "../../bad") == nil)
        let formatter = ISO8601DateFormatter()
        let noon = MountainSky(date: formatter.date(from: "2026-06-15T12:00:00Z")!, timeZone: TimeZone(secondsFromGMT: 0)!)
        let night = MountainSky(date: formatter.date(from: "2026-06-15T00:00:00Z")!, timeZone: TimeZone(secondsFromGMT: 0)!)
        precondition(noon.daylight == 1 && night.daylight == 0 && noon.sunProgress == 0.5)
        for zone in TimeZone.knownTimeZoneIdentifiers {
            let sky = MountainSky(date: Date(timeIntervalSince1970: 1792000000), timeZone: TimeZone(identifier: zone)!)
            precondition((0...1).contains(sky.daylight) && (0...1).contains(sky.sunProgress))
        }
        print("PASS: tutorial actions, legal branching/back navigation and isolation; scoreless filtering/categories; all 18 alphabetical AI name levels; legacy/avatar/photo profile decoding and path validation; local-time decorative sky bounds.")
    }
}
