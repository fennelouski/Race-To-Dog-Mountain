#!/usr/bin/env python3
"""Decode the shipped v1 TV save schema with the current production types."""
from pathlib import Path
import subprocess
import tempfile

root = Path(__file__).resolve().parents[2]
source = (root / 'TV/MountainTVApp.swift').read_text()
save = source[source.index('struct TVSave:'):source.index('private enum TVPage')]
claims = source[source.index('struct TVClaim:'):source.index('private struct TVActionStyle')]
check = r'''
struct LegacyTVSave: Codable {
    var game: MountainGame
    var history: [MountainGame]
    var difficulty: Int
    var local: Bool
}
@main struct TVCompatibilityCheck {
    static func main() throws {
        for level in 0..<18 {
            for local in [true, false] {
                var game = MountainGame(size: 4, values: Array(1...16), startingLine: 1)
                let before = game
                precondition(game.play(5))
                let legacy = LegacyTVSave(game: game, history: [before], difficulty: level, local: local)
                let data = try JSONEncoder().encode(legacy)
                let restored = try JSONDecoder().decode(TVSave.self, from: data)
                precondition(restored.game.isValid && restored.game.moves == 1)
                precondition(restored.game.scores == [6, 0] && restored.difficulty == level)
                precondition(restored.local == local && restored.rivalProfileID == nil)
                precondition(TVClaim.reconstruct(history: restored.history, final: restored.game)[5] == TVClaim(player: 0, turn: 1))
                let upgraded = try JSONEncoder().encode(restored)
                let oldReader = try JSONDecoder().decode(LegacyTVSave.self, from: upgraded)
                precondition(oldReader.difficulty == level && oldReader.game.moves == 1)
            }
        }
        for profile in MountainRivalProfile.allCases {
            let game = MountainGame(size: 4, values: Array(1...16), startingLine: 1)
            let save = TVSave(game: game, history: [], difficulty: profile.difficulty.rawValue,
                              local: false, rivalProfileID: profile.rawValue)
            let restored = try JSONDecoder().decode(TVSave.self, from: JSONEncoder().encode(save))
            precondition(restored.rivalProfileID == profile.rawValue)
        }
        print("PASS: all 18 legacy TV opponents, both player modes, game scores/history/claims and all 15 new saved profile IDs survive v1 decoding.")
    }
}
'''
with tempfile.TemporaryDirectory(prefix='tally-tv-save-') as temp:
    temp = Path(temp)
    swift = temp / 'check.swift'
    swift.write_text('import Foundation\n' + save + claims + check)
    executable = temp / 'check'
    subprocess.run(['xcrun', 'swiftc', '-parse-as-library', str(root / 'Tally Tangle/MountainGame.swift'), str(swift), '-o', str(executable)], check=True)
    subprocess.run([str(executable)], check=True)
