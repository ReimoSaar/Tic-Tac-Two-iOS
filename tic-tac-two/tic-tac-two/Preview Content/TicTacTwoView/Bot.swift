import SwiftUI

public struct Bot {
    let isValidGridMove: (_ gridMoveX: Int, _ gridMoveY: Int) -> Bool
    let isMinGamePieceCountReached: () -> Bool
    let isMaxGamePieceCountReached: () -> Bool
    let winPatterns: [[Vector2]]
    let currentPlayer: Player
    
    @Binding var board: [[Player?]]
    @Binding var gridStartX: Int
    @Binding var gridStartY: Int
    
    let gridMoveDirections: [Vector2] = [
        Vector2(x: 1, y: -1),
        Vector2(x: 1, y: 0),
        Vector2(x: 1, y: 1),
        Vector2(x: 0, y: 1),
        Vector2(x: -1, y: 1),
        Vector2(x: -1, y: 0),
        Vector2(x: -1, y: -1),
        Vector2(x: 0, y: -1),
    ]
    
    public func makeAMove() {
        let winPattern: [Vector2]? = findWinPattern()
        
        if winPattern != nil {
            makeWinningMove(winPattern: winPattern!)
        } else if !isMaxGamePieceCountReached() {
            addGamePiece()
        } else {
            let moveableGamePiece = findGamePieceCoordsNotInGrid()
            if (moveableGamePiece != nil) {
                board[moveableGamePiece!.x][moveableGamePiece!.y] = nil
                addGamePiece()
            } else {
                moveGrid()
            }
        }
    }
    
    private func findWinPattern() -> [Vector2]? {
        for pattern in winPatterns {
            if pattern.count(where: { board[$0.x][$0.y] == currentPlayer }) == 2 &&
                pattern.count(where: { board[$0.x][$0.y] == nil }) == 1 {
                return pattern
            }
        }
        return nil
    }
    
    private func makeWinningMove(winPattern: [Vector2]) {
        let emptyTileCoords: Vector2 = winPattern.first { board[$0.x][$0.y] == nil }!
        if isMaxGamePieceCountReached() {
            var gamePieceCoordsNotInWinPattern: Vector2? = nil
            for row in 0..<5 {
                if (gamePieceCoordsNotInWinPattern != nil) {
                    break
                }
                for col in 0..<5 {
                    let gamePiece: Player? = board[row][col]
                    if gamePiece == currentPlayer && winPattern.first(where: { $0.x == row && $0.y == col }) == nil {
                        gamePieceCoordsNotInWinPattern = Vector2(x: row, y: col)
                        break
                    }
                }
            }
            board[emptyTileCoords.x][emptyTileCoords.y] = nil
        }
        board[emptyTileCoords.x][emptyTileCoords.y] = currentPlayer
    }
    
    private func isInGrid(x: Int, y: Int) -> Bool {
        return x >= gridStartX && x <= gridStartX + 2 &&
        y >= gridStartY && y <= gridStartY + 2
    }
    
    private func findGamePieceCoordsNotInGrid() -> Vector2? {
        for row in 0..<5 {
            for col in 0..<5 {
                let gamePiece: Player? = board[row][col]
                if gamePiece == currentPlayer && !isInGrid(x: row, y: col) {
                    return Vector2(x: row, y: col)
                }
            }
        }
        return nil
    }
    
    private func addGamePiece() {
        var emptyBoardTileCoords: [Vector2] = []
        for row in gridStartX..<gridStartX + 3 {
            for col in gridStartY..<gridStartY + 3 {
                if (board[row][col] == nil) {
                    emptyBoardTileCoords.append(Vector2(x: row, y: col))
                }
            }
        }
        let randomBoardTileCoord = emptyBoardTileCoords.randomElement()!
        board[randomBoardTileCoord.x][randomBoardTileCoord.y] = currentPlayer
    }
    
    private func moveGrid() {
        let gridMove = gridMoveDirections.filter { isValidGridMove($0.x, $0.y) }.randomElement()!
        gridStartX += gridMove.x
        gridStartY += gridMove.y
    }
}
