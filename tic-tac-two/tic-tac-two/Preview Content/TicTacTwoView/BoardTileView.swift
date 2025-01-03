import SwiftUI

struct BoardTileView: View {
    let checkForWinner: () -> Void
    let switchCurrentPlayer: () -> Void
    let isMinGamePieceCountReached: () -> Bool
    let isMaxGamePieceCountReached: () -> Bool
    let isBotMove: () -> Bool
    let isGameWon: () -> Bool
    let x: Int
    let y: Int
    let gridStartX: Int
    let gridStartY: Int
    
    @Binding var board: [[Player?]]
    @Binding var currentPlayer: Player
    @Binding var selectedGamePieceX: Int?
    @Binding var selectedGamePieceY: Int?
    
    @AppStorage(Constants.xGamePieceColorKey) private var xGamePieceColor = Color.red.description
    @AppStorage(Constants.oGamePieceColorKey) private var oGamePieceColor = Color.blue.description
    
    let size: CGFloat = 50
    
    var body: some View {
        Button(
            action: setGamePiece,
            label: {
                ZStack {
                    RoundedRectangle(cornerRadius: 10)
                        .foregroundColor(
                            currentColor(x, y)
                        )
                        .frame(width: size, height: size)
                        .shadow(radius: 5)
                    Text(board[x][y]?.rawValue ?? " ")
                        .font(.largeTitle)
                        .frame(width: size, height: size)
                        .foregroundColor(.white)
                }.padding(0)
            }
        )
        .disabled(isGameWon() || isBotMove())
    }
    
    func currentColor(_ row: Int, _ col: Int) -> Color {
        if (isSelected()) {
            return .orange
        }
        let existingGamePiece: Player? = board[row][col]
        if (existingGamePiece == .x) {
            return getColorFromString(color: xGamePieceColor)
        } else if (existingGamePiece == .o) {
            return getColorFromString(color: oGamePieceColor)
        } else if (isInGrid()) {
            return .mint
        }
        return .gray
    }
    
    func isSelected() -> Bool {
        return x == selectedGamePieceX && y == selectedGamePieceY
    }
    
    func isInGrid() -> Bool {
        return x >= gridStartX && x <= gridStartX + 2 &&
        y >= gridStartY && y <= gridStartY + 2
    }
    
    func setGamePiece() {
        if board[x][y] == nil && isInGrid() {
            if (selectedGamePieceX != nil && selectedGamePieceY != nil) {
                board[selectedGamePieceX!][selectedGamePieceY!] = nil
                selectedGamePieceX = nil
                selectedGamePieceY = nil
                
                board[x][y] = currentPlayer
                switchCurrentPlayer()
                checkForWinner()
            } else if (!isMaxGamePieceCountReached()) {
                board[x][y] = currentPlayer
                switchCurrentPlayer()
                checkForWinner()
            }
        } else if board[x][y] == currentPlayer && isMinGamePieceCountReached() {
            if (selectedGamePieceX == nil || selectedGamePieceY == nil) {
                selectedGamePieceX = x
                selectedGamePieceY = y
            } else if (selectedGamePieceX == x && selectedGamePieceY == y) {
                selectedGamePieceX = nil
                selectedGamePieceY = nil
            }
        }
    }
    
    func getColorFromString(color: String) -> Color {
        let xGamePieceColors = [Color.red.description, Color.yellow.description]
        let oGamePieceColors = [Color.blue.description, Color.purple.description]
        return switch color {
        case Color.red.description:
                .red
        case Color.yellow.description:
                .yellow
        case Color.blue.description:
                .blue
        case Color.purple.description:
                .purple
        default:
                .white
        }
    }
}
