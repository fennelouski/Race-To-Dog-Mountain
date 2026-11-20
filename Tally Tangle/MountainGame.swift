import Foundation

/// A fixed scale makes a value look equally valuable on every board size.
enum MountainTileIntensity {
    static let maximumValue = 14 * 14
    static func edgeOpacity(for value: Int) -> Double {
        let normalized = Double(min(maximumValue, max(0, value))) / Double(maximumValue)
        return normalized.squareRoot() / 2
    }
}

enum ComputerDifficulty: Int, CaseIterable, Identifiable, Sendable, Codable {
    case level1, level2, level3, level4, level5, level6, level7, level8
    case level9, level10, level11, level12, level13, level14, level15, level16
    case level17, level18
    var id: Int { rawValue }
    /// Alphabetical from easiest to hardest, so a later letter always means a tougher rival.
    var name: String { ["Amara", "Avery", "Ezra", "Finn", "Hugo", "Inez", "June", "Kai", "Leila", "Milo", "Nia", "Oscar", "Quinn", "Rosa", "Sana", "Theo", "Wren", "Zuri"][rawValue] }
    var title: String { String(localized: "Level \(rawValue + 1)") }
    var displayName: String { "\(name) (\(rawValue + 1))" }
    /// Painted portraits stay with their names. Rosa and Wren have no painting yet and use their Fonster.
    var portrait: String? {
        let painted = ["Quinn": 1, "Milo": 2, "June": 3, "Theo": 4, "Amara": 5, "Finn": 6, "Leila": 7, "Oscar": 8, "Nia": 9, "Hugo": 10, "Sana": 11, "Ezra": 12, "Inez": 13, "Kai": 14, "Zuri": 15, "Avery": 16]
        return painted[name].map { "Opponent\($0)" }
    }
    var detail: String {
        [String(localized: "Curious beginner"), String(localized: "Easygoing explorer"), String(localized: "Enthusiastic newcomer"), String(localized: "Patient gardener"), String(localized: "Careful vine finder"), String(localized: "Adventurous thinker"), String(localized: "Observant challenger"), String(localized: "Steady tactician"), String(localized: "Playful strategist"), String(localized: "Quiet problem solver"), String(localized: "Focused planner"), String(localized: "Analytical navigator"), String(localized: "Confident grower"), String(localized: "Precise pathfinder"), String(localized: "Inventive expert"), String(localized: "Canopy strategist"), String(localized: "Deep-root strategist"), String(localized: "Master of the tangle")][rawValue]
    }
    var depth: Int { rawValue < 16 ? rawValue / 4 + 1 : rawValue == 16 ? 8 : 10 }
    var branches: Int { rawValue < 16 ? rawValue % 4 + 3 : rawValue == 16 ? 8 : 10 }
    var accuracy: Double { min(1, 0.10 + Double(rawValue) * (0.88 / 15)) }
    var greeting: String {
        [String(localized: "Let's learn the vines together."), String(localized: "No rush. Let's enjoy the garden."), String(localized: "Ready to try a new route?"), String(localized: "One thoughtful step at a time."), String(localized: "Let's see where the numbers take us."), String(localized: "I have a good feeling about this tangle."), String(localized: "There's always another angle."), String(localized: "Let's put our plans to the test."), String(localized: "Care for a friendly challenge?"), String(localized: "I'll take a moment to think."), String(localized: "Ready when you are."), String(localized: "Every choice changes the possibilities."), String(localized: "Let's find the cleanest vine."), String(localized: "The small details matter."), String(localized: "Let's try something unexpected."), String(localized: "A good tangle starts with a good choice."), String(localized: "I've already traced every vine on this board."), String(localized: "Bring your best. I'll bring mine.")][rawValue]
    }
    func phrase(move: Int) -> String {
        let phrases = [
            [String(localized: "That looked promising!"), String(localized: "I'm still finding my feet."), String(localized: "Your turn to explore.")],
            [String(localized: "Nice and steady."), String(localized: "Let's see what happens next."), String(localized: "Plenty of vine ahead.")],
            [String(localized: "Found a new path!"), String(localized: "Let's keep moving."), String(localized: "I wonder what you'll choose.")],
            [String(localized: "A little patience goes a long way."), String(localized: "One step, then the next."), String(localized: "Take your time.")],
            [String(localized: "That opens a useful route."), String(localized: "I've checked the next turn."), String(localized: "What will you leave me?")],
            [String(localized: "Let's follow this one."), String(localized: "A bold step can pay off."), String(localized: "Your adventure continues.")],
            [String(localized: "Did you notice that column?"), String(localized: "There's more than one way through."), String(localized: "Look at the next row.")],
            [String(localized: "A steady route is still a route."), String(localized: "Now we test the plan."), String(localized: "Your next move matters.")],
            [String(localized: "A little twist in the vine."), String(localized: "This is getting interesting."), String(localized: "Surprise me.")],
            [String(localized: "I've thought through a few turns."), String(localized: "No need to rush the choice."), String(localized: "The next step is yours.")],
            [String(localized: "Keep an eye on what follows."), String(localized: "This route has potential."), String(localized: "Your move, your plan.")],
            [String(localized: "The possibilities just changed."), String(localized: "I compared a few routes."), String(localized: "Which reply do you prefer?")],
            [String(localized: "A clean path through the numbers."), String(localized: "I'll take the longer view."), String(localized: "Think one turn beyond mine.")],
            [String(localized: "A small detail can decide the tangle."), String(localized: "I weighed the next few steps."), String(localized: "Choose your reply carefully.")],
            [String(localized: "An unexpected route can be useful."), String(localized: "Let's change the shape of the game."), String(localized: "I have another idea.")],
            [String(localized: "Look beyond the next step."), String(localized: "Every route has a tradeoff."), String(localized: "The canopy takes planning.")],
            [String(localized: "I saw that coming a few turns ago."), String(localized: "Roots run deeper than they look."), String(localized: "Every vine leads somewhere.")],
            [String(localized: "The whole board is one tangle to me."), String(localized: "I've counted to the very end."), String(localized: "Your move. Make it count.")]
        ]
        return phrases[rawValue][move % 3]
    }
    func resultPhrase(humanWon: Bool) -> String {
        humanWon ? [String(localized: "You found the route!"), String(localized: "A lovely tangle. Well played."), String(localized: "That was a clever adventure!"), String(localized: "Your patience paid off."), String(localized: "You spotted the better path."), String(localized: "A bold finish. Nice work!"), String(localized: "You saw something I missed."), String(localized: "Your plan held up. Well played."), String(localized: "A delightful surprise!"), String(localized: "You gave me something to think about."), String(localized: "A well-earned finish."), String(localized: "Your choices made the difference."), String(localized: "An excellent harvest."), String(localized: "You caught the decisive detail."), String(localized: "A creative route to victory!"), String(localized: "A worthy bloom. You earned the canopy."), String(localized: "You out-rooted me. Remarkable."), String(localized: "You untangled the master. Brilliant!")][rawValue]
            : [String(localized: "Another try? We'll learn together."), String(localized: "There's always another vine."), String(localized: "Next adventure, new possibilities."), String(localized: "Take another steady tangle."), String(localized: "Let's find a different route."), String(localized: "The next tangle could be yours."), String(localized: "Try another angle next time."), String(localized: "A new plan, a new game."), String(localized: "Let's play another friendly round."), String(localized: "A fresh board gives us both a fresh start."), String(localized: "Another chance to test your plan."), String(localized: "The next game has new possibilities."), String(localized: "Let's explore another path."), String(localized: "There's another route waiting."), String(localized: "Try something unexpected next time."), String(localized: "The vines will be here for another tangle."), String(localized: "Deeper roots next time?"), String(localized: "The tangle is patient. Try again.")][rawValue]
    }
    static func adjusted(_ current: Int, humanWon: Bool) -> Int {
        min(2, max(-2, current + (humanWon ? 1 : -1)))
    }
}


/// A second roster at existing difficulty settings. The raw names are stable
/// persistence identifiers; they do not change ComputerDifficulty's Codable IDs.
enum MountainRivalProfile: String, CaseIterable, Codable, Identifiable, Sendable {
    case bea, pip, kit, cleo, nell, rue, otis, tavi, zelda, flora, remy, ivor, fern, lark, rowan
    var id: String { rawValue }
    var name: String { rawValue.capitalized }
    var symbol: String {
        let choices = ["sparkle", "shield.fill", "triangle.fill", "eye.fill", "moon.fill", "bolt.fill", "paperplane.fill", "location.fill", "scope", "leaf.fill", "hare.fill", "flame.fill", "flag.fill", "bird.fill", "tree.fill"]
        return choices[max(0, difficulty.rawValue - 1)]
    }
    static let preferenceKey = "selectedMountainRivalProfile.v1"
    static var chosen: Self? {
        MountainExperience.defaults.string(forKey: preferenceKey).flatMap(Self.init(rawValue:))
    }
    var difficulty: ComputerDifficulty {
        switch self {
        case .bea: .level2
        case .pip: .level3
        case .kit: .level4
        case .cleo: .level5
        case .nell: .level6
        case .rue: .level7
        case .otis: .level8
        case .tavi: .level9
        case .zelda: .level10
        case .flora: .level11
        case .remy: .level12
        case .ivor: .level13
        case .fern: .level14
        case .lark: .level15
        case .rowan: .level16
        }
    }

    var detail: String {
        switch self {
        case .bea: String(localized: "Takes the largest number")
        case .pip: String(localized: "Limits your biggest reply")
        case .kit: String(localized: "Leaves fewer choices")
        case .cleo: String(localized: "Leaves low-value replies")
        case .nell: String(localized: "Prefers steady routes")
        case .rue: String(localized: "Seeks uneven choices")
        case .otis: String(localized: "Keeps future routes open")
        case .tavi: String(localized: "Avoids narrow escape routes")
        case .zelda: String(localized: "Blocks high-value replies")
        case .flora: String(localized: "Plans around even choices")
        case .remy: String(localized: "Leaves a tempting low number")
        case .ivor: String(localized: "Balances points and control")
        case .fern: String(localized: "Looks for a winning finish")
        case .lark: String(localized: "Takes risks when behind")
        case .rowan: String(localized: "Changes plans with the lead")
        }
    }

    fileprivate func score(_ f: RivalFeatures) -> Double {
        let v = Double(f.gain), high = Double(f.highest), low = Double(f.lowest)
        let count = Double(f.replies), spread = high - low
        switch self {
        case .bea: return v
        case .pip: return v * 0.6 - high * 2
        case .kit: return v * 0.8 - count * 30
        case .cleo: return v * 0.8 - f.mean * 2
        case .nell: return v - spread * 1.9
        case .rue: return v + spread * 1.8
        case .otis: return v * 0.6 - high + Double(f.mobilityAfterBest) * 20
        case .tavi: return v * 0.4 - high * 0.6 + Double(f.minimumMobility) * 34
        case .zelda: return v * 0.6 - Double(f.threats) * 60 - high * 0.1
        case .flora: return v * 0.5 + (f.replies.isMultiple(of: 2) ? 38 : 0) - count
        case .remy: return v * 0.5 - low * 2 + count * 4
        case .ivor: return v * 2 - count * 12
        case .fern: return f.replies == 0 && f.lead > 0 ? 500 : v * 0.6 - count * 12 - high * 0.6
        case .lark: return f.lead < 0 ? v + spread * 2.5 : v - high * 1.4
        case .rowan:
            return f.lead < 0 ? v * 1.8 + Double(f.mobilityAfterBest) * 15
                : v * 0.6 - Double(f.threats) * 35 - count * 8
        }
    }
}

fileprivate struct RivalFeatures {
    let gain: Int
    let highest: Int
    let lowest: Int
    let replies: Int
    let mean: Double
    let threats: Int
    let mobilityAfterBest: Int
    let minimumMobility: Int
    let lead: Int
}

struct MountainGame: Sendable, Codable {
#if os(tvOS)
    static let maximumBoardSize = 15
#else
    static let maximumBoardSize = 14
#endif

    struct Tile: Identifiable, Sendable, Codable {
        let id: Int
        var value: Int
    }
    let size: Int
    private(set) var tiles: [Tile]
    private(set) var scores = [0, 0]
    private(set) var turn: Int
    private(set) var row: Int
    private(set) var column: Int
    private(set) var moves = 0

    init(size: Int, values: [Int]? = nil, firstPlayer: Int = 0, startingLine: Int? = nil) {
        self.size = min(max(size, 4), Self.maximumBoardSize)
        let side = self.size
        let count = side * side
        let numbers = values?.count == count ? values! : Array(1...count).shuffled()
        tiles = numbers.enumerated().map { Tile(id: $0.offset, value: $0.element) }
        turn = min(max(firstPlayer, 0), 1)
        row = min(max(startingLine ?? Int.random(in: 0..<self.size), 0), self.size - 1)
        column = row
    }

    func canPlay(_ id: Int) -> Bool {
        guard tiles.indices.contains(id), tiles[id].value > 0 else { return false }
        return turn == 0 ? id / size == row : id % size == column
    }
    var legalMoves: [Int] {
#if os(tvOS)
        if size == 15 {
            // Search just the active row/column instead of scanning 225 tiles per CPU branch.
            if turn == 0 { return (row * size..<(row + 1) * size).filter(canPlay) }
            return stride(from: column, to: size * size, by: size).filter(canPlay)
        }
#endif
        return tiles.filter { canPlay($0.id) }.map(\.id)
    }
    var isOver: Bool { legalMoves.isEmpty }

    @discardableResult mutating func play(_ id: Int) -> Bool {
        guard canPlay(id) else { return false }
        scores[turn] += tiles[id].value
        if turn == 0 { column = id % size }
        else { row = id / size }
        tiles[id].value = 0
        turn = 1 - turn
        moves += 1
        return true
    }

    static func startingPlayer(computers: [Bool]) -> Int {
        computers.firstIndex(of: false) ?? 0
    }

    static func randomStartingPlayer(computers: [Bool], coin: Int? = nil) -> Int {
        guard computers.contains(true) else { return 0 }
        return coin.map { min(1, max(0, $0)) } ?? Int.random(in: 0...1)
    }

    func computerMove(difficulty: ComputerDifficulty = .level6, adjustment: Int = 0, roll: Double? = nil) -> Int? {
        var random = SystemRandomNumberGenerator()
        return computerMove(difficulty: difficulty, adjustment: adjustment, roll: roll, using: &random)
    }
    func computerMove<R: RandomNumberGenerator>(difficulty: ComputerDifficulty, adjustment: Int = 0, roll: Double? = nil, using random: inout R) -> Int? {
        // ponytail: the deepest rival narrows on big boards to keep a move near a second; iterative deepening if that's too coarse.
        var branches = size > 8 ? min(8, difficulty.branches) : difficulty.branches
        var depth = difficulty.depth
#if os(tvOS)
        // Avoid a long single turn for the two deepest rivals on the TV's densest grid.
        if size == 15 && difficulty.rawValue >= 16 {
            branches = difficulty.rawValue == 16 ? 5 : 6
            depth = difficulty.rawValue == 16 ? 5 : 6
        }
#endif
        let evaluatedMoves: [(id: Int, value: Int)] = legalMoves.map { id in
            (id: id, value: evaluated(id, depth: depth, branches: branches))
        }
        let ranked = evaluatedMoves.sorted { left, right in
            if left.value == right.value { return left.id < right.id }
            return left.value > right.value
        }.map(\.id)
        // Only the easiest rival may close the game on a loss while another move keeps it going.
        let safe = difficulty == .level1 ? ranked : ranked.filter { !endsInLoss($0) }
        let choices = safe.isEmpty ? ranked : safe
        guard let best = choices.first else { return nil }
        let accuracy = min(1, max(0, difficulty.accuracy + Double(min(2, max(-2, adjustment))) * 0.0125))
        if (roll ?? Double.random(in: 0..<1, using: &random)) < accuracy || choices.count == 1 { return best }
        // A softer opponent sometimes picks another promising route, not an illegal move.
        let alternatives = Array(choices.dropFirst().prefix(difficulty.rawValue < 4 ? choices.count : 3))
        return alternatives.randomElement(using: &random) ?? best
    }

    func computerMove(profile: MountainRivalProfile, adjustment: Int = 0, roll: Double? = nil) -> Int? {
        var random = SystemRandomNumberGenerator()
        return computerMove(profile: profile, adjustment: adjustment, roll: roll, using: &random)
    }

    /// Single board pass plus one scan of each outgoing line. No extra recursive
    /// branches, and no modification to the existing opponent's search.
    func computerMove<R: RandomNumberGenerator>(profile: MountainRivalProfile, adjustment: Int = 0,
                                                  roll: Double? = nil, using random: inout R) -> Int? {
        let moves = legalMoves
        guard !moves.isEmpty else { return nil }
        var ownMobility = Array(repeating: 0, count: size)
        for tile in tiles where tile.value > 0 {
            ownMobility[turn == 0 ? tile.id / size : tile.id % size] += 1
        }
        func evaluate(_ id: Int) -> RivalFeatures {
            var highest = 0, lowest = Int.max, count = 0, sum = 0, threats = 0
            var mobilityAfterBest = 0, minimumMobility = Int.max
            for offset in 0..<size {
                let response = turn == 0 ? offset * size + id % size : (id / size) * size + offset
                let value = tiles[response].value
                guard response != id, value > 0 else { continue }
                let mobility = ownMobility[offset] - 1
                if value > highest { highest = value; mobilityAfterBest = mobility }
                lowest = min(lowest, value); minimumMobility = min(minimumMobility, mobility)
                count += 1; sum += value
                if value * 100 > size * size * 65 { threats += 1 }
            }
            return RivalFeatures(gain: tiles[id].value, highest: highest, lowest: count > 0 ? lowest : 0,
                                 replies: count, mean: count > 0 ? Double(sum) / Double(count) : 0,
                                 threats: threats, mobilityAfterBest: mobilityAfterBest,
                                 minimumMobility: count > 0 ? minimumMobility : 0,
                                 lead: scores[turn] + tiles[id].value - scores[1 - turn])
        }
        let features = moves.map { ($0, evaluate($0)) }
        let safe = features.filter { $0.1.replies != 0 || $0.1.lead >= 0 }
        let candidates = safe.isEmpty ? features : safe
        let scored: [(id: Int, score: Double)] = candidates.map { candidate in
            (id: candidate.0, score: profile.score(candidate.1))
        }
        let ordered = scored.sorted { lhs, rhs in
            if lhs.score == rhs.score { return lhs.id < rhs.id }
            return lhs.score > rhs.score
        }
        let ranked = ordered.map(\.id)
        guard let best = ranked.first else { return nil }
        let accuracy = min(1, max(0, profile.difficulty.accuracy + Double(min(2, max(-2, adjustment))) * 0.0125))
        if (roll ?? Double.random(in: 0..<1, using: &random)) < accuracy || ranked.count == 1 { return best }
        return ranked.dropFirst().prefix(profile.difficulty.rawValue < 4 ? ranked.count : 3).randomElement(using: &random) ?? best
    }

    /// True when this move leaves the next player stuck while the mover trails.
    func endsInLoss(_ id: Int) -> Bool {
        var next = self
        guard next.play(id) else { return false }
        return next.isOver && next.scores[turn] < next.scores[1 - turn]
    }
    /// A finished game outweighs any points still on the board.
    private static let decisive = 1_000_000
    private func evaluated(_ id: Int, depth: Int, branches: Int) -> Int {
        var next = self
        next.play(id)
        return tiles[id].value - next.bestValue(depth: depth - 1, branches: branches, alpha: -Int.max / 2, beta: Int.max / 2)
    }
    /// Negamax with alpha-beta: points the player to move gains minus the other's, and a
    /// finished game counts as a decisive win or loss instead of a neutral zero.
    private func bestValue(depth: Int, branches: Int, alpha: Int, beta: Int) -> Int {
        let moves = legalMoves
        if moves.isEmpty {
            let lead = scores[turn] - scores[1 - turn]
            return lead == 0 ? 0 : lead > 0 ? Self.decisive : -Self.decisive
        }
        guard depth > 0 else { return 0 }
        var alpha = alpha, best = -Int.max / 2
        // ponytail: at most `branches` moves per deeper ply bounds large-board work; widen after profiling.
        for id in moves.sorted(by: { tiles[$0].value > tiles[$1].value }).prefix(branches) {
            var next = self
            next.play(id)
            let gain = tiles[id].value
            best = max(best, gain - next.bestValue(depth: depth - 1, branches: branches, alpha: gain - beta, beta: gain - alpha))
            alpha = max(alpha, best)
            if alpha >= beta { break }
        }
        return best
    }

}

/// A read-only view of play. Avatar animation never owns or advances the game.
struct MountainAvatarActivity: Equatable, Sendable {
    enum Outcome: Equatable, Sendable { case playing, won, finished }
    var score = 0
    var moves = 0
    var isTurn = false
    var outcome: Outcome = .playing
    var paused = false
    var look: Float = 0

    init() {}
    init(game: MountainGame, player: Int, paused: Bool = false, lastMove: Int? = nil) {
        score = game.scores[player]; moves = game.moves
        isTurn = game.turn == player && !game.isOver
        self.paused = paused
        if game.isOver {
            outcome = game.scores[player] > game.scores[1 - player] ? .won : .finished
        }
        let column = lastMove.map { $0 % game.size } ?? game.column
        look = Float(column) / Float(max(1, game.size - 1)) * 2 - 1
    }

    func cue(after old: Self?) -> MountainAvatarCue {
        guard !paused else { return .settle }
        guard let old else { return .enter }
        // Undo, reset and replay jumps cannot masquerade as a new score.
        guard moves >= old.moves, score >= old.score else { return .attention }
        if outcome != old.outcome { return outcome == .won ? .win : .finish }
        if score > old.score { return .score }
        if moves > old.moves || isTurn != old.isTurn { return .attention }
        return .settle
    }
}

enum MountainAvatarCue: Equatable, Sendable { case enter, attention, score, win, finish, settle }

/// All offsets are in scene space, behind a fixed camera and circular rim.
/// A finite response settles to a quiet pose instead of running an idle loop.
struct MountainAvatarPose: Equatable, Sendable {
    var position: SIMD3<Float> = .zero
    var yaw: Float = -0.16
    var roll: Float = 0
    var stride: Float = 0
    var smile: Float = 0.65
    var smilingEyes: Float = 0.1

    static func sample(activity: MountainAvatarActivity, cue: MountainAvatarCue, progress: Float) -> Self {
        let p = min(1, max(0, progress))
        let ease = p * p * (3 - 2 * p)
        let pulse = sin(p * .pi)
        var pose = Self()
        pose.position = [activity.isTurn ? 0.06 : -0.06, 0, activity.isTurn ? 0.12 : -0.13]
        pose.yaw += activity.look * 0.18
        if activity.outcome == .won { pose.smile = 0.95; pose.smilingEyes = 0.45 }
        if activity.paused { return pose }
        switch cue {
        case .enter:
            let steps = sin(p * .pi * 8) * (1 - p)
            pose.position += [-2.3 * (1 - ease), abs(steps) * 0.07, -0.8 * (1 - ease)]
            pose.yaw += 0.85 * (1 - ease)
            pose.roll = steps * 0.08; pose.stride = steps * 0.35
        case .attention:
            pose.position += [activity.look * pulse * 0.13, pulse * 0.025, pulse * 0.12]
            pose.yaw += activity.look * pulse * 0.25
        case .score, .win:
            let hop = abs(sin(p * .pi * (cue == .win ? 2 : 1)))
            pose.position += [sin(p * .pi * 2) * 0.1, hop * (cue == .win ? 0.16 : 0.1), pulse * 0.16]
            pose.roll = sin(p * .pi * 4) * 0.09 * (1 - p)
            pose.stride = pulse * 0.45
            pose.smile = max(pose.smile, 0.65 + pulse * 0.35)
            pose.smilingEyes = max(pose.smilingEyes, pulse * 0.65)
        case .finish:
            pose.yaw += sin(p * .pi * 2) * 0.15 * (1 - p)
            pose.smile = 0.55
        case .settle: break
        }
        return pose
    }
}

extension MountainGame {
    var isValid: Bool {
        guard (4...Self.maximumBoardSize).contains(size) else { return false }
        let count = size * size, total = count * (count + 1) / 2
        guard tiles.count == count, scores.count == 2, (0...1).contains(turn),
              (0..<size).contains(row), (0..<size).contains(column), (0...count).contains(moves),
              scores.allSatisfy({ (0...total).contains($0) }),
              tiles.enumerated().allSatisfy({ $0.offset == $0.element.id && (0...count).contains($0.element.value) }) else { return false }
        let remaining = tiles.filter { $0.value > 0 }.map(\.value)
        return Set(remaining).count == remaining.count && count - remaining.count == moves &&
            scores.reduce(0, +) + remaining.reduce(0, +) == total
    }
}

struct MountainReplay: Sendable, Codable {
    let before: MountainGame
    let tileID: Int
    let difficulty: ComputerDifficulty
    var rivalProfileID: String? = nil
    var rivalName: String { rivalProfileID.flatMap(MountainRivalProfile.init(rawValue:))?.name ?? difficulty.displayName }
    var after: MountainGame {
        var result = before
        result.play(tileID)
        return result
    }
}


// Only a DEBUG launch with an explicit valid UUID may use the private QA store.
enum MountainExperience {
    static let qaSession: UUID? = {
        #if DEBUG
        let args = ProcessInfo.processInfo.arguments
        guard args.contains("-MountainUITests") else { return nil }
        guard let flag = args.firstIndex(of: "-MountainTestSession"),
              args.indices.contains(flag + 1), let id = UUID(uuidString: args[flag + 1]) else {
            fatalError("Private Mountain QA requires a valid session UUID")
        }
        return id
        #else
        return nil
        #endif
    }()
    static var isQAActive: Bool { qaSession != nil }
    static let defaults: UserDefaults = {
        guard let id = qaSession else { return .standard }
        return UserDefaults(suiteName: "com.codex.racedog.qa." + id.uuidString)!
    }()
    static var animationsEnabled: Bool { defaults.object(forKey: "animationsEnabled") as? Bool ?? true }
    static var hapticsEnabled: Bool { defaults.object(forKey: "hapticsEnabled") as? Bool ?? true }
    static var computerDuration: Double {
        let value = defaults.object(forKey: "computerMoveDuration") as? Double ?? 0.7
        return value.isFinite ? min(1.2, max(0.4, value)) : 0.7
    }
}

#if canImport(ObjectiveC)
@objc(MountainQARuntime) public final class MountainQARuntime: NSObject {
    @objc public static var isActive: Bool { MountainExperience.isQAActive }
}
#endif

/// The initial board and successful legal choices are enough to reproduce a game.
/// Optional on legacy saves: missing moves must never be invented.
struct MountainHistory: Codable, Sendable {
    let initial: MountainGame
    private(set) var choices: [Int] = []
    init(initial: MountainGame) { self.initial = initial }
    var states: [MountainGame]? {
        guard initial.isValid, initial.moves == 0, choices.count <= initial.size * initial.size else { return nil }
        var game = initial
        var result = [game]
        for tile in choices {
            guard game.play(tile) else { return nil }
            result.append(game)
        }
        return result
    }
    func matches(_ game: MountainGame) -> Bool {
        guard let last = states?.last else { return false }
        return last.size == game.size && last.turn == game.turn && last.moves == game.moves &&
            last.row == game.row && last.column == game.column && last.scores == game.scores &&
            last.tiles.map(\.value) == game.tiles.map(\.value)
    }
    @discardableResult mutating func record(_ tile: Int, before: MountainGame) -> Bool {
        guard matches(before), before.canPlay(tile), choices.count < initial.size * initial.size else { return false }
        choices.append(tile)
        return true
    }
}

#if TALLYTANGLE_CHECKS
@main enum MountainGameCheck {
    static func main() {
        var classic = MountainGame(size: 4, values: Array(1...16), firstPlayer: 0, startingLine: 0)
        assert(!classic.play(4))
        assert(classic.play(2) && classic.scores == [3, 0] && classic.turn == 1)
        assert(!classic.play(2) && !classic.play(5))
        assert(classic.play(14) && classic.scores == [3, 15] && classic.row == 3)
        assert(!classic.play(-1) && !classic.play(16))
        assert(MountainGame(size: 1).size == 4 && MountainGame(size: 99).size == MountainGame.maximumBoardSize)
        assert(MountainGame(size: 4).turn == 0)
        assert(MountainGame.startingPlayer(computers: [false, true]) == 0)
        assert(MountainGame.startingPlayer(computers: [true, false]) == 1)
        assert(MountainGame.startingPlayer(computers: [true, true]) == 0)
        assert(ComputerDifficulty.adjusted(0, humanWon: true) == 1)
        assert(ComputerDifficulty.adjusted(0, humanWon: false) == -1)
        assert(ComputerDifficulty.adjusted(2, humanWon: true) == 2)
        assert(ComputerDifficulty.adjusted(-2, humanWon: false) == -2)
        let before = classic
        let replay = MountainReplay(before: before, tileID: before.legalMoves[0], difficulty: .level6)
        assert(replay.after.moves == before.moves + 1 && classic.moves == before.moves)
        assert(replay.after.tiles[replay.tileID].value == 0)
        for difficulty in ComputerDifficulty.allCases {
            // The deep rivals take seconds per move unoptimised on 14 × 14, so they play the smaller boards here.
            for side in difficulty.rawValue < 16 ? [4, 6, 14] : [4, 6] {
                var game = MountainGame(size: side)
                for roll in [0.0, 0.999] { assert(game.canPlay(game.computerMove(difficulty: difficulty, roll: roll)!)) }
                while let move = game.computerMove(difficulty: difficulty, roll: 0) {
                    assert(game.play(move)); assert(game.moves <= side * side)
                }
                assert(game.isOver && game.scores.reduce(0, +) + game.tiles.map(\.value).reduce(0, +) == (side * side) * (side * side + 1) / 2)
            }
        }
        // Above level 1, a rival never closes the game on a loss while another move keeps it going.
        var closings = 0
        while closings < 20 {
            var game = MountainGame(size: 4)
            while !game.isOver {
                let legal = game.legalMoves
                if legal.contains(where: game.endsInLoss) && legal.contains(where: { !game.endsInLoss($0) }) {
                    closings += 1
                    for difficulty in ComputerDifficulty.allCases.dropFirst() { for roll in [0.0, 0.999] {
                        assert(!game.endsInLoss(game.computerMove(difficulty: difficulty, roll: roll)!), "\(difficulty.name) closed on a loss")
                    } }
                }
                game.play(legal.randomElement()!)
            }
        }
        // The new roster is selectable independently of the eighteen saved difficulty IDs.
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
        for side in [4, 6] {
            let fair = MountainGame.balanced(size: side, firstPlayer: 1, candidates: 8)
            assert(fair.isValid && fair.turn == 1 && fair.moves == 0)
            let samples = (0..<8).map { _ in abs(MountainGame(size: side, firstPlayer: 1).openingBias) }
            assert(abs(fair.openingBias) <= samples.max()!)
        }
        let emojiData = MountainHumanProfile.updating(identity: "A", displayName: "Ana", symbol: "🦊", data: Data(), avatarStyle: "emoji")!
        assert(MountainHumanProfile.read(identity: "A", data: emojiData).resolvedStyle == "emoji")
        assert(MountainHumanProfile.updating(identity: "A", displayName: "Ana", symbol: "ab", data: Data(), avatarStyle: "emoji") == nil)
        assert(MountainHumanProfile.knownNames(data: emojiData) == ["Ana"])
        assert(MountainBoardDeck.next(size: 99, firstPlayer: 5).size == 14)
        print("Classic rules, human starts, replay isolation, bounded adaptation, eighteen AI levels, no losing closes and score conservation passed.")
    }
}
#endif

/// Local, between-game AIMD controller. Outcomes guide challenge; they never alter a board or score.
struct MountainLearning: Codable, Sendable {
    enum Outcome: String, Codable, Sendable { case win, loss, tie }
    static let maximumSkill = Double(ComputerDifficulty.allCases.count - 1)
    private(set) var skill = 0.0
    private(set) var recent: [Outcome] = []
    private(set) var cooldown = 0
    var difficulty: ComputerDifficulty { ComputerDifficulty(rawValue: Int(skill.rounded(.down))) ?? .level1 }
    var winRate: Double? {
        let decisive = recent.filter { $0 != .tie }
        guard !decisive.isEmpty else { return nil }
        return Double(decisive.filter { $0 == .win }.count) / Double(decisive.count)
    }
    var isValid: Bool {
        skill.isFinite && (0...Self.maximumSkill).contains(skill) && recent.count <= 12 && (0...2).contains(cooldown)
    }
    mutating func record(_ outcome: Outcome) {
        // Ties do not count as wins or losses, and break a winning/losing streak.
        recent.append(outcome); recent = Array(recent.suffix(12))
        if cooldown > 0 { cooldown -= 1; return }
        let decisive = recent.filter { $0 != .tie }
        guard outcome != .tie, decisive.count >= 4 else { return }
        let wins = Double(decisive.filter { $0 == .win }.count)
        // Four prior observations centred on 65% damp short-session noise.
        let smoothed = (wins + 2.6) / (Double(decisive.count) + 4)
        let pair = Array(recent.suffix(2))
        if outcome == .loss && smoothed < 0.60 {
            skill = max(0, skill * 0.65)
            cooldown = 2
        } else if outcome == .win && pair == [.win, .win] && smoothed > 0.70 {
            skill = min(Self.maximumSkill, skill + 0.25)
            cooldown = 2
        }
    }
}

struct MountainLearningContext: Codable, Sendable {
    let key: String
    let generation: UUID
}

/// Pure geometry policy, shared by live, friend and replay boards.
struct MountainBoardLayout {
    let tile: Double
    let extent: Double
    let scrolls: Bool
    static let padding = 8.0
    static let gap = 4.0
    init(size: Int, availableWidth: Double, availableHeight: Double? = nil, compact: Bool, scrollThreshold: Int, minimumTile: Double) {
        let side = Double(min(14, max(4, size)))
        scrolls = compact && size > min(14, max(4, scrollThreshold))
        let available = max(64, availableWidth)
        let fittedExtent = min(available, availableHeight.map { max(64, $0) } ?? available)
        let fittedTile = max(1, (fittedExtent - Self.padding * 2 - Self.gap * (side - 1)) / side)
        tile = scrolls ? max(minimumTile, fittedTile) : fittedTile
        extent = tile * side + Self.gap * (side - 1) + Self.padding * 2
    }
}

/// Decorative solar timing only: local civil time plus a coarse seasonal latitude
/// estimate. It requests no location and makes no astronomical accuracy claim.
struct MountainSky {
    let daylight: Double
    let sunProgress: Double
    init(date: Date, timeZone: TimeZone = .current) {
        var calendar = Calendar(identifier: .gregorian); calendar.timeZone = timeZone
        let parts = calendar.dateComponents([.hour, .minute, .second], from: date)
        let hour = Double(parts.hour ?? 12) + Double(parts.minute ?? 0) / 60 + Double(parts.second ?? 0) / 3600
        let day = Double(calendar.ordinality(of: .day, in: .year, for: date) ?? 182)
        let zone = timeZone.identifier
        let latitudes: [String: Double] = ["Europe/Amsterdam": 52, "Europe/London": 51, "America/New_York": 41, "America/Los_Angeles": 34, "America/Chicago": 42, "America/Toronto": 44, "Asia/Tokyo": 36, "Asia/Singapore": 1, "Asia/Kolkata": 23, "Australia/Sydney": -34, "Pacific/Auckland": -37, "America/Sao_Paulo": -24]
        let latitude = latitudes[zone] ?? (zone.hasPrefix("Australia/") ? -30 : zone.hasPrefix("Africa/") ? 0 : 35)
        let season = sin((day - 80) / 365.25 * 2 * .pi)
        let length = min(17, max(7, 12 + 4 * season * latitude / 52))
        let sunrise = 12 - length / 2, sunset = 12 + length / 2
        daylight = min(1, max(0, min(hour - sunrise + 0.5, sunset - hour + 0.5)))
        sunProgress = min(1, max(0, (hour - sunrise) / length))
    }
}

/// Snapshots of a single teaching board, played by the same rules as a match.
/// No step swaps in a new board; the real move removes only its own tile.
struct MountainTutorial {
    static let lastStep = 4
    private static let startingBoard = MountainGame(
        size: 4, values: [4, 11, 2, 8, 13, 6, 15, 1, 7, 16, 3, 10, 12, 5, 14, 9],
        firstPlayer: 0, startingLine: 1)
    private(set) var step = 0
    private var states = [MountainTutorial.startingBoard]
    private var choices: [Int] = []
    var game: MountainGame { states[step] }
    var finished: Bool { step == Self.lastStep }
    var canGoForward: Bool { step + 1 < states.count }
    var lastMove: Int? { step > 0 ? choices[step - 1] : nil }
    var lastPoints: Int { lastMove.map { states[step - 1].tiles[$0].value } ?? 0 }
    @discardableResult mutating func choose(_ tile: Int) -> Bool {
        guard !finished, game.canPlay(tile) else { return false }
        if canGoForward && choices[step] == tile { step += 1; return true }
        var next = game
        guard next.play(tile) else { return false }
        states = Array(states.prefix(step + 1)) + [next]
        choices = Array(choices.prefix(step)) + [tile]
        step += 1
        return true
    }
    /// Paging demonstrates a legal move only when no recorded next step exists.
    @discardableResult mutating func advancePage() -> Bool {
        if canGoForward { navigate(to: step + 1); return true }
        guard !finished, let example = game.legalMoves.first else { return false }
        return choose(example)
    }
    mutating func navigate(to page: Int) {
        guard (0..<states.count).contains(page) else { return }
        step = page
    }

    /// A change that naturally reverses on Back: `tile` has just been removed
    /// on forward travel or restored on backward travel.
    struct StepChange: Equatable {
        let tile: Int
        let points: Int
        let player: Int
        let forward: Bool
    }
    func change(from previousStep: Int) -> StepChange? {
        guard abs(step - previousStep) == 1, states.indices.contains(previousStep) else { return nil }
        let before = min(previousStep, step)
        guard choices.indices.contains(before) else { return nil }
        let tile = choices[before]
        return StepChange(tile: tile, points: states[before].tiles[tile].value,
                          player: states[before].turn, forward: step > previousStep)
    }
}

struct MountainHumanProfile: Codable {
    var displayName: String
    var symbol: String
    var avatarStyle: String? = nil
    var photoID: String? = nil
    var resolvedStyle: String { avatarStyle ?? (symbol == "person.fill" ? "fonster" : "symbol") }
    static let symbols = ["person.fill", "pawprint.fill", "leaf.fill", "sun.max.fill", "camera.macro", "sparkles",
                          "star.fill", "heart.fill", "bolt.fill", "flame.fill", "moon.stars.fill", "cloud.fill",
                          "snowflake", "tree.fill", "bird.fill", "fish.fill", "tortoise.fill", "hare.fill", "crown.fill", "music.note"]
    static let emoji = ["🐶", "🐱", "🦊", "🐻", "🐼", "🐸", "🦉", "🐢", "🦄", "🐙", "🌻", "🌵", "🍄", "🌈", "⭐️", "🔥", "🚀", "⚽️", "🎸", "🎨", "👑", "😎", "🤖", "👻"]
    static let styles = ["fonster", "symbol", "photo", "emoji"]
    static func label(symbol: String) -> String { symbol.replacingOccurrences(of: ".fill", with: "").replacingOccurrences(of: ".", with: " ") }
    static func isEmoji(_ value: String) -> Bool {
        value.count == 1 && value.unicodeScalars.contains { $0.properties.isEmojiPresentation || $0.value == 0xFE0F }
    }
    static func validIcon(_ symbol: String, style: String?) -> Bool { style == "emoji" ? isEmoji(symbol) : symbols.contains(symbol) }
    /// Names people have already used on this device, for quick selection.
    static func knownNames(data: Data) -> [String] {
        let profiles = (data.count < 262_144 ? try? JSONDecoder().decode([String: Self].self, from: data) : nil) ?? [:]
        let names = profiles.values.map { $0.displayName.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty && !["Player 1", "Player 2", String(localized: "Player 1"), String(localized: "Player 2")].contains($0) }
        return Array(Set(names)).sorted().prefix(24).map { $0 }
    }
    static func read(identity: String, data: Data) -> Self {
        let profiles = (data.count < 262_144 ? try? JSONDecoder().decode([String: Self].self, from: data) : nil) ?? [:]
        guard let profile = profiles[identity], validIcon(profile.symbol, style: profile.resolvedStyle) else { return Self(displayName: identity, symbol: "person.fill") }
        return Self(displayName: String(profile.displayName.trimmingCharacters(in: .whitespacesAndNewlines).prefix(60)).isEmpty ? identity : String(profile.displayName.prefix(60)), symbol: profile.symbol, avatarStyle: styles.contains(profile.resolvedStyle) ? profile.resolvedStyle : "fonster", photoID: profile.photoID.flatMap { UUID(uuidString: $0) == nil ? nil : $0 })
    }
    static func updating(identity: String, displayName: String, symbol: String, data: Data, avatarStyle: String? = nil, photoID: String? = nil) -> Data? {
        guard validIcon(symbol, style: avatarStyle), avatarStyle == nil || styles.contains(avatarStyle!), photoID == nil || UUID(uuidString: photoID!) != nil else { return nil }
        var profiles = (data.count < 262_144 ? try? JSONDecoder().decode([String: Self].self, from: data) : nil) ?? [:]
        let name = String(displayName.trimmingCharacters(in: .whitespacesAndNewlines).prefix(60))
        profiles[identity] = Self(displayName: name.isEmpty ? identity : name, symbol: symbol, avatarStyle: avatarStyle, photoID: photoID)
        guard profiles.count <= 256 else { return nil }
        return try? JSONEncoder().encode(profiles)
    }
}

struct MountainMoveFeedback: Identifiable, Sendable {
    let id: Int
    let token = UUID() // A late completion can never remove a later game’s move with the same number.
    let tile: Int
    let player: Int
    let points: Int
    let maximum: Int
    static let maximumActive = 4
    static let duration = 0.9
    var particleCount: Int { min(48, max(0, points)) }
    var spread: Double { 8 + sqrt(Double(min(196, max(0, points)))) * 4 }
    func adding(to events: [Self]) -> [Self] { Array((events + [self]).suffix(Self.maximumActive)) }
    static func finishing(_ token: UUID, in events: [Self]) -> [Self] { events.filter { $0.token != token } }
    var intensity: Double { maximum > 0 ? min(1, max(0, Double(points) / Double(maximum))) : 0 }
}

/// Deterministic individual point paths; independent of game state and authoritative scoring.
struct MountainPointParticle {
    let x: Double
    let y: Double
    let opacity: Double
    static func sample(index: Int, count: Int, progress: Double, startX: Double, startY: Double,
                       endX: Double, endY: Double, spread: Double) -> Self {
        let delay = count > 1 ? Double(index) / Double(count - 1) * 0.22 : 0
        let t = min(1, max(0, (progress - delay) / (1 - delay)))
        let travel = t * t * (3 - 2 * t)
        let fan = sin(.pi * t)
        let lane = sin(Double(index + 1) * 2.39996)
        return Self(x: startX + (endX - startX) * travel + fan * lane * spread,
                    y: startY + (endY - startY) * travel - fan * (24 + spread * (0.4 + abs(lane))),
                    opacity: progress < delay || t >= 1 ? 0 : min(1, t * 12) * min(1, (1 - t) * 10))
    }
}

struct MountainDisplaySnapshot: Sendable {
    let owner: UUID
    let game: MountainGame
    let names: [String]
    let symbols: [String]
    let computers: [Bool]
    let difficulty: ComputerDifficulty
    let lastMove: Int?
    let lastPoints: Int
    let paused: Bool
    var avatarStyles: [String] = []
    var photoIDs: [String?] = []
    var firstDifficulty: ComputerDifficulty? = nil
    /// The move transcript, so a connected display can replay the finished board.
    var history: MountainHistory? = nil
    /// True once the phone has moved on to its finish layout (after the last points land).
    var finished = false
    func rival(_ seat: Int) -> ComputerDifficulty { seat == 0 && computers[1] ? firstDifficulty ?? difficulty : difficulty }
    var humanVictory: Bool { game.isOver && game.scores[0] != game.scores[1] && !computers[game.scores[0] > game.scores[1] ? 0 : 1] }
    static var design: Self {
        var game = MountainGame(size: 6, values: Array(1...36), startingLine: 2)
        for tile in [17, 35, 30, 0, 4, 28] { game.play(tile) }
        return Self(owner: UUID(uuidString: "00000000-0000-4000-8000-000000000001")!, game: game, names: ["Nathan", "Quinn"], symbols: ["leaf.fill", "pawprint.fill"], computers: [false, true], difficulty: .level1, lastMove: 28, lastPoints: 29, paused: false)
    }
}

/// Random boards, nudged toward fairness: two equal computers play each candidate out,
/// and the board whose first mover wins or loses by the least is kept.
extension MountainGame {
    var openingBias: Int {
        var game = self
        let first = turn
        while let move = game.computerMove(difficulty: .level9, roll: 0) { game.play(move) }
        return game.scores[first] - game.scores[1 - first]
    }
    // ponytail: best-of-N sampling, not a solver; raise candidates if bias still shows in play.
    static func balanced(size: Int, firstPlayer: Int, candidates: Int = 12) -> MountainGame {
        let boards = (0..<max(1, candidates)).map { _ in MountainGame(size: size, firstPlayer: firstPlayer) }
        return boards.map { ($0, abs($0.openingBias)) }.min { $0.1 < $1.1 }!.0
    }
}

/// One balanced board per size and first player, prepared in the background during play.
enum MountainBoardDeck {
    private static let lock = NSLock()
    nonisolated(unsafe) private static var ready: [Int: MountainGame] = [:]
    nonisolated(unsafe) private static var filling = false
    private static func key(_ size: Int, _ first: Int) -> Int { size * 2 + first }

    static func next(size: Int, firstPlayer: Int) -> MountainGame {
        let side = min(max(size, 4), 14), first = min(max(firstPlayer, 0), 1)
        let cached = lock.withLock { ready.removeValue(forKey: key(side, first)) }
        refill()
        return cached ?? MountainGame.balanced(size: side, firstPlayer: first, candidates: side > 8 ? 2 : 6)
    }
    static func refill() {
        let start = lock.withLock { () -> Bool in
            if filling { return false }
            filling = true; return true
        }
        guard start else { return }
        Task.detached(priority: .background) {
            for size in 4...14 { for first in 0...1 where lock.withLock({ ready[key(size, first)] == nil }) {
                let board = MountainGame.balanced(size: size, firstPlayer: first)
                lock.withLock { ready[key(size, first)] = board }
            } }
            lock.withLock { filling = false }
        }
    }
}
