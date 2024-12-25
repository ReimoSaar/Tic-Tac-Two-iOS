import SwiftUI

struct TicTacTwoView: View {

    @State private var currentPlayer: Player = .x
    @State private var board: [[Player?]] =
        Array(repeating: Array(repeating: nil, count: 5), count: 5)
    @State private var winner: Player?
    @State private var isDraw: Bool = false
    @State private var winningCells: Set<[Int]> = []
    @State private var gridStartX: Int = 1
    @State private var gridStartY: Int = 1
    @State private var selectedGamePieceX: Int? = nil
    @State private var selectedGamePieceY: Int? = nil
    
    init() {
        
    }

    var body: some View {
        VStack {
            Text("Tic-Tac-Two")
                .font(.largeTitle)

            if winner == nil && !isDraw {
                Text("Player \(currentPlayer.rawValue.uppercased())'s turn")
                    .font(.title2)
                    .foregroundColor(currentPlayer == .x ? .red : .blue)

            } else {
                Text(" ")
                    .font(.title2)
            }

            ForEach(0..<5) { row in
                HStack() {
                    ForEach(0..<5) { column in
                        VStack(spacing: 0) {
                            BoardTileView(
                                checkForWinner: { self.checkForWinner() },
                                switchCurrentPlayer: { self.switchCurrentPlayer() },
                                isMinGamePieceCountReached: { self.isMinGamePieceCountReached() },
                                isMaxGamePieceCountReached: { self.isMaxGamePieceCountReached() },
                                winner: winner,
                                x: column,
                                y: row,
                                gridStartX: gridStartX,
                                gridStartY: gridStartY,
                                board: $board,
                                currentPlayer: $currentPlayer,
                                winningCells: $winningCells,
                                selectedGamePieceX: $selectedGamePieceX,
                                selectedGamePieceY: $selectedGamePieceY
                            )
                        }
                    }
                }
            }
            VStack() {
                HStack() {
                    GridMoveButtonView(checkForWinner: checkForWinner, switchCurrentPlayer: switchCurrentPlayer, isMinGamePieceCountReached: isMinGamePieceCountReached(), text: "UL", enabled: !isGameWon(), moveGridX: -1, moveGridY: -1, gridStartX: $gridStartX, gridStartY: $gridStartY)
                    GridMoveButtonView(checkForWinner: checkForWinner, switchCurrentPlayer: switchCurrentPlayer, isMinGamePieceCountReached: isMinGamePieceCountReached(), text: "U", enabled: !isGameWon(), moveGridX: 0, moveGridY: -1, gridStartX: $gridStartX, gridStartY: $gridStartY)
                    GridMoveButtonView(checkForWinner: checkForWinner, switchCurrentPlayer: switchCurrentPlayer, isMinGamePieceCountReached: isMinGamePieceCountReached(), text: "UR", enabled: !isGameWon(), moveGridX: 1, moveGridY: -1, gridStartX: $gridStartX, gridStartY: $gridStartY)
                }
                HStack() {
                    GridMoveButtonView(checkForWinner: checkForWinner, switchCurrentPlayer: switchCurrentPlayer, isMinGamePieceCountReached: isMinGamePieceCountReached(), text: "L", enabled: !isGameWon(), moveGridX: -1, moveGridY: 0, gridStartX: $gridStartX, gridStartY: $gridStartY)
                    Spacer()
                        .frame(width: 75)
                    GridMoveButtonView(checkForWinner: checkForWinner, switchCurrentPlayer: switchCurrentPlayer, isMinGamePieceCountReached: isMinGamePieceCountReached(), text: "R", enabled: !isGameWon(), moveGridX: 1, moveGridY: 0, gridStartX: $gridStartX, gridStartY: $gridStartY)
                }.frame(width: 260)
                HStack() {
                    GridMoveButtonView(checkForWinner: checkForWinner, switchCurrentPlayer: switchCurrentPlayer, isMinGamePieceCountReached: isMinGamePieceCountReached(), text: "DL", enabled: !isGameWon(), moveGridX: -1, moveGridY: 1, gridStartX: $gridStartX, gridStartY: $gridStartY)
                    GridMoveButtonView(checkForWinner: checkForWinner, switchCurrentPlayer: switchCurrentPlayer, isMinGamePieceCountReached: isMinGamePieceCountReached(), text: "D", enabled: !isGameWon(), moveGridX: 0, moveGridY: 1, gridStartX: $gridStartX, gridStartY: $gridStartY)
                    GridMoveButtonView(checkForWinner: checkForWinner, switchCurrentPlayer: switchCurrentPlayer, isMinGamePieceCountReached: isMinGamePieceCountReached(), text: "DR", enabled: !isGameWon(), moveGridX: 1, moveGridY: 1, gridStartX: $gridStartX, gridStartY: $gridStartY)
                }
            }.padding(.top, 20)

            Spacer()

            if let winner = winner {
                Text("Player \(winner.rawValue) wins!")
                    .foregroundColor(.green)
                    .scaleEffect(2)
                    .animation(.easeInOut(duration: 2), value: UUID())
                    .padding(.vertical)
            } else if isDraw {
                Text("It's a draw!")
                    .foregroundColor(.orange)
                    .scaleEffect(2)
                    .animation(.easeInOut(duration: 2), value: UUID())
                    .padding(.vertical)
            } else {
                Text(" ")
                    .scaleEffect(2)
                    .padding(.vertical)
            }

            Spacer()

            Button("Reset Game", action: resetGame)
                .foregroundColor(.white)
                .padding(.vertical)
                .frame(maxWidth: .infinity)
                .background(Color.blue)
                .cornerRadius(10)
        }

        .padding()
    }
    
    func moveGrid(x: Int, y: Int) {
        gridStartX+=x
        gridStartY+=y
    }

    func checkForWinner() {
        var xWon: Bool = false
        var oWon: Bool = false
        var winPatterns: [Set<[Int]>] = []
        for row in gridStartX..<gridStartX + 3 {
            winPatterns.append(Set([[row, gridStartY], [row, gridStartY + 1], [row, gridStartY + 2]]))
        }
        for col in gridStartY..<gridStartY + 3 {
            winPatterns.append(Set([[gridStartX, col], [gridStartX + 1, col], [gridStartX + 2, col]]))
        }
        winPatterns.append(Set([[gridStartX, gridStartY], [gridStartX + 1, gridStartY + 1], [gridStartX + 2, gridStartY + 2]]))
        winPatterns.append(Set([[gridStartX, gridStartY + 2], [gridStartX + 1, gridStartY + 1], [gridStartX + 2, gridStartY]]))
        
        
        for pattern in winPatterns {
            if !xWon && pattern.allSatisfy({ board[$0[0]][$0[1]] == .x }) {
                xWon = true
            }
            if !oWon && pattern.allSatisfy({ board[$0[0]][$0[1]] == .o }) {
                oWon = true
            }
            if xWon && oWon {
                break
            }
        }
        
        if xWon && oWon {
            isDraw = true
        } else if xWon {
            winner = .x
        } else if oWon {
            winner = .o
        }
    }

    func resetGame() {
        currentPlayer = .x
        board = Array(repeating: Array(repeating: nil, count: 5), count: 5)
        winner = nil
        isDraw = false
        winningCells = []
        gridStartX = 1
        gridStartY = 1
    }
    
    func switchCurrentPlayer() {
        currentPlayer = currentPlayer == .x ? .o : .x
    }
    
    func getPlacedGamePieceCount() -> Int {
        var count: Int = 0
        board.forEach { column in
            column.forEach { gamePiece in
                if gamePiece == currentPlayer {
                    count+=1
                }
            }
        }
        return count
    }
    
    func isMinGamePieceCountReached() -> Bool {
        return getPlacedGamePieceCount() >= 2
    }
    
    func isMaxGamePieceCountReached() -> Bool {
        return getPlacedGamePieceCount() >= 4
    }
    
    func isGameWon() -> Bool {
        return winner != nil || isDraw
    }
}

#Preview {
    TicTacTwoView()
}
