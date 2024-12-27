import Foundation
import SwiftData

@Model
final class SaveGame {
    var timestamp: Date
    var board: [[Player?]]
    var currentPlayer: Player
    var gridStartX: Int
    var gridStartY: Int
    var gameType: GameType
    
    init(
        timestamp: Date,
        board: [[Player?]],
        currentPlayer: Player,
        gridStartX: Int,
        gridStartY: Int,
        gameType: GameType
    ) {
        self.timestamp = timestamp
        self.board = board
        self.currentPlayer = currentPlayer
        self.gridStartX = gridStartX
        self.gridStartY = gridStartY
        self.gameType = gameType
    }
}
