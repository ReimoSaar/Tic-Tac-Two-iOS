import SwiftUI

struct TicTacTwoView: View {
    @Environment(\.modelContext) private var modelContext
    
    let gameType: GameType
    
    @State var currentPlayer: Player
    @State var board: [[Player?]]
    @State var gridStartX: Int
    @State var gridStartY: Int
    @State private var winner: Player?
    @State private var isDraw: Bool = false
    @State private var selectedGamePieceX: Int? = nil
    @State private var selectedGamePieceY: Int? = nil
    
    init(gameType: GameType, saveGame: SaveGame? = nil) {
        self.gameType = saveGame?.gameType ?? gameType
        self.board = saveGame?.board ?? Array(repeating: Array(repeating: nil, count: 5), count: 5)
        self.currentPlayer = saveGame?.currentPlayer ?? .x
        self.gridStartX = saveGame?.gridStartX ?? 1
        self.gridStartY = saveGame?.gridStartY ?? 1
    }
    
    var body: some View {
        return VStack {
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
                                isBotMove: { self.isBotMove() },
                                isGameWon: { self.isGameWon() },
                                x: column,
                                y: row,
                                gridStartX: gridStartX,
                                gridStartY: gridStartY,
                                board: $board,
                                currentPlayer: $currentPlayer,
                                selectedGamePieceX: $selectedGamePieceX,
                                selectedGamePieceY: $selectedGamePieceY
                            )
                        }
                    }
                }
            }
            
            if !isBotMove() || isGameWon() {
                VStack() {
                    HStack() {
                        GridMoveButtonView(isValidGridMove: isValidGridMove, checkForWinner: checkForWinner, switchCurrentPlayer: switchCurrentPlayer, isMinGamePieceCountReached: isMinGamePieceCountReached(), text: "UL", enabled: !isGameWon() && !isBotMove(), moveGridX: -1, moveGridY: -1, gridStartX: $gridStartX, gridStartY: $gridStartY)
                        GridMoveButtonView(isValidGridMove: isValidGridMove, checkForWinner: checkForWinner, switchCurrentPlayer: switchCurrentPlayer, isMinGamePieceCountReached: isMinGamePieceCountReached(), text: "U", enabled: !isGameWon() && !isBotMove(), moveGridX: 0, moveGridY: -1, gridStartX: $gridStartX, gridStartY: $gridStartY)
                        GridMoveButtonView(isValidGridMove: isValidGridMove, checkForWinner: checkForWinner, switchCurrentPlayer: switchCurrentPlayer, isMinGamePieceCountReached: isMinGamePieceCountReached(), text: "UR", enabled: !isGameWon() && !isBotMove(), moveGridX: 1, moveGridY: -1, gridStartX: $gridStartX, gridStartY: $gridStartY)
                    }
                    HStack() {
                        GridMoveButtonView(isValidGridMove: isValidGridMove, checkForWinner: checkForWinner, switchCurrentPlayer: switchCurrentPlayer, isMinGamePieceCountReached: isMinGamePieceCountReached(), text: "L", enabled: !isGameWon() && !isBotMove(), moveGridX: -1, moveGridY: 0, gridStartX: $gridStartX, gridStartY: $gridStartY)
                        Spacer()
                            .frame(width: 75)
                        GridMoveButtonView(isValidGridMove: isValidGridMove, checkForWinner: checkForWinner, switchCurrentPlayer: switchCurrentPlayer, isMinGamePieceCountReached: isMinGamePieceCountReached(), text: "R", enabled: !isGameWon() && !isBotMove(), moveGridX: 1, moveGridY: 0, gridStartX: $gridStartX, gridStartY: $gridStartY)
                    }.frame(width: 260)
                    HStack() {
                        GridMoveButtonView(isValidGridMove: isValidGridMove, checkForWinner: checkForWinner, switchCurrentPlayer: switchCurrentPlayer, isMinGamePieceCountReached: isMinGamePieceCountReached(), text: "DL", enabled: !isGameWon() && !isBotMove(), moveGridX: -1, moveGridY: 1, gridStartX: $gridStartX, gridStartY: $gridStartY)
                        GridMoveButtonView(isValidGridMove: isValidGridMove, checkForWinner: checkForWinner, switchCurrentPlayer: switchCurrentPlayer, isMinGamePieceCountReached: isMinGamePieceCountReached(), text: "D", enabled: !isGameWon() && !isBotMove(), moveGridX: 0, moveGridY: 1, gridStartX: $gridStartX, gridStartY: $gridStartY)
                        GridMoveButtonView(isValidGridMove: isValidGridMove, checkForWinner: checkForWinner, switchCurrentPlayer: switchCurrentPlayer, isMinGamePieceCountReached: isMinGamePieceCountReached(), text: "DR", enabled: !isGameWon() && !isBotMove(), moveGridX: 1, moveGridY: 1, gridStartX: $gridStartX, gridStartY: $gridStartY)
                    }
                }.padding(.top, 20)
            } else {
                Text("Waiting for AI to make a move...")
                    .font(.largeTitle)
                    .multilineTextAlignment(.center)
            }
            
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
            
            if !isBotMove() && !isGameWon() {
                Button("Save Game", action: createSaveGame)
                    .foregroundColor(.white)
                    .padding(.vertical)
                    .frame(maxWidth: .infinity)
                    .background(Color.blue)
                    .cornerRadius(10)
            }
            if !isBotMove() || isGameWon() {
                Button("Reset Game", action: resetGame)
                    .foregroundColor(.white)
                    .padding(.vertical)
                    .frame(maxWidth: .infinity)
                    .background(Color.blue)
                    .cornerRadius(10)
            }
            
        }
        .padding()
        .onAppear() {
            makeMoveAsBot()
        }
        .onChange(of: currentPlayer) { oldValue, newValue in
            makeMoveAsBot()
        }
    }
    
    func moveGrid(x: Int, y: Int) {
        gridStartX+=x
        gridStartY+=y
    }
    
    func checkForWinner() {
        var xWon: Bool = false
        var oWon: Bool = false
        let winPatterns: [[Vector2]] = getWinPatterns()
        
        for pattern in winPatterns {
            if !xWon && pattern.allSatisfy({ board[$0.x][$0.y] == .x }) {
                xWon = true
            }
            if !oWon && pattern.allSatisfy({ board[$0.x][$0.y] == .o }) {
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
    
    func getWinPatterns() -> [[Vector2]] {
        var winPatterns: [[Vector2]] = []
        for row in gridStartX..<gridStartX + 3 {
            winPatterns.append([Vector2(x: row, y: gridStartY), Vector2(x: row, y: gridStartY + 1), Vector2(x: row, y: gridStartY + 2)])
        }
        for col in gridStartY..<gridStartY + 3 {
            winPatterns.append([Vector2(x: gridStartX, y: col), Vector2(x: gridStartX + 1, y: col), Vector2(x: gridStartX + 2, y: col)])
        }
        winPatterns.append([Vector2(x: gridStartX, y: gridStartY), Vector2(x: gridStartX + 1, y: gridStartY + 1), Vector2(x: gridStartX + 2, y: gridStartY + 2)])
        winPatterns.append([Vector2(x: gridStartX, y: gridStartY + 2), Vector2(x: gridStartX + 1, y: gridStartY + 1), Vector2(x: gridStartX + 2, y: gridStartY)])
        
        return winPatterns
    }
    
    func resetGame() {
        currentPlayer = .x
        board = Array(repeating: Array(repeating: nil, count: 5), count: 5)
        winner = nil
        isDraw = false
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
    
    func isBotMove() -> Bool {
        return gameType == .aiVsAi || gameType == .playerVsAi && currentPlayer == .o
    }
    
    func makeMoveAsBot() {
        if !isBotMove() || isGameWon() {
            return
        }
        DispatchQueue.global(qos: .background).async {
            Thread.sleep(forTimeInterval: 2.0)
            Bot(
                isValidGridMove: isValidGridMove,
                isMinGamePieceCountReached: isMinGamePieceCountReached,
                isMaxGamePieceCountReached: isMaxGamePieceCountReached,
                winPatterns: getWinPatterns(),
                currentPlayer: currentPlayer,
                board: $board,
                gridStartX: $gridStartX,
                gridStartY: $gridStartY
            ).makeAMove()
            checkForWinner()
            switchCurrentPlayer()
        }
    }
    
    func isValidGridMove(moveGridX: Int, moveGridY: Int) -> Bool {
        let gridStartXAfterMove = gridStartX + moveGridX
        let gridStartYAfterMove = gridStartY + moveGridY
        return gridStartXAfterMove >= 0 && gridStartXAfterMove <= 2 &&
        gridStartYAfterMove >= 0 && gridStartYAfterMove <= 2
    }
    
    private func createSaveGame() {
        let newItem = SaveGame(
            timestamp: Date(),
            board: board,
            currentPlayer: currentPlayer,
            gridStartX: gridStartX,
            gridStartY: gridStartY,
            gameType: gameType
        )
        modelContext.insert(newItem)
    }
}

#Preview {
    TicTacTwoView(gameType: .playerVsAi)
}
