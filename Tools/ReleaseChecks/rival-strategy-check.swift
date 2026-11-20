import Foundation
@main struct ExactFocusedChecks {
    static func main() {
        let roster = MountainRivalProfile.allCases
        assert(roster.count == 15 && Set(roster.map(\.id)).count == 15)
        assert(ComputerDifficulty.allCases.map(\.rawValue) == Array(0..<18))
        for profile in roster {
            let decoded = try! JSONDecoder().decode(MountainRivalProfile.self, from: JSONEncoder().encode(profile))
            assert(decoded == profile)
        }
        var fixtureSeed: UInt64 = 7331
        func choice(_ n: Int) -> Int {
            fixtureSeed = fixtureSeed &* 1_664_525 &+ 1_013_904_223
            return Int((fixtureSeed & 0xffff_ffff) % UInt64(n))
        }
        var fingerprints = Array(repeating: [Int](), count: roster.count)
        for board in 0..<500 {
            let size = 4 + board % 7
            var tiles = Array(1...(size * size))
            for i in stride(from: tiles.count - 1, through: 1, by: -1) { tiles.swapAt(i, choice(i + 1)) }
            var state = MountainGame(size: size, values: tiles, firstPlayer: board % 2, startingLine: choice(size))
            for _ in 0..<choice(size * size) {
                guard !state.isOver else { break }
                let legal = state.legalMoves
                assert(state.play(legal[choice(legal.count)]))
            }
            for (index, profile) in roster.enumerated() {
                let best = state.computerMove(profile: profile, roll: 0)
                if let best {
                    assert(state.canPlay(best))
                    if state.legalMoves.contains(where: { !state.endsInLoss($0) }) {
                        assert(!state.endsInLoss(best))
                    }
                    assert(state.computerMove(profile: profile, roll: 0) == best)
                    fingerprints[index].append(best)
                } else { assert(state.isOver) }
            }
        }
        assert(Set(fingerprints).count == roster.count, "Every new rival must produce a different legal decision signature")

        func walk(_ game: MountainGame, depth: Int) -> Int {
            precondition(game.isValid && game.size == 4)
            if depth == 4 || game.isOver { return 1 }
            return game.legalMoves.reduce(0) { count, move in
                var next = game
                let player = next.turn
                let points = next.tiles[move].value
                precondition(next.play(move))
                precondition(next.moves == game.moves + 1 && next.tiles[move].value == 0)
                precondition(next.scores[player] == game.scores[player] + points)
                precondition(next.scores[1 - player] == game.scores[1 - player])
                return count + walk(next, depth: depth + 1)
            }
        }
        let leaves = walk(MountainTutorial().game, depth: 0)
        precondition(leaves == 108, "Expected 108 legal four-ply leaves, got \(leaves)")
        print("PASS: 15 Codable opponent IDs; 18 unchanged difficulty raw IDs; 500 seeded boards, distinct deterministic legal-choice fingerprints and no avoidable losing closes; \(leaves) native 4×4 legal trajectories with exact score/removal checks.")
    }
}
