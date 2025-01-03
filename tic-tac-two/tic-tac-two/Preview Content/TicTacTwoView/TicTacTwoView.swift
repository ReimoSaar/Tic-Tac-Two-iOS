import SwiftUI

struct TicTacTwoView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.verticalSizeClass) var verticalSizeClass
    @AppStorage(Constants.playerVsPlayerCountKey) private var playerVsPlayerCount = 0
    @AppStorage(Constants.playerVsAiCountKey) private var playerVsAiCount = 0
    @AppStorage(Constants.aiVsAiCountKey) private var aiVsAiCount = 0
    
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
        ZStack {
            if verticalSizeClass == .compact {
                HStack {
                    VStack {
                        Spacer()
                            .frame(height: 10)
                        GridMoveButtons(ticTacTwoView: self, gridStartX: $gridStartX, gridStartY: $gridStartY)
                        GameOverText(ticTacTwoView: self)
                        Spacer()
                        FooterButtons(ticTacTwoView: self)
                    }.frame(width: 300)
                    VStack {
                        TicTacTwoText()
                        TurnText(ticTacTwoView: self)
                        Board(ticTacTwoView: self)
                    }
                }
            } else {
                VStack {
                    TicTacTwoText()
                    TurnText(ticTacTwoView: self)
                    VStack() {
                        Board(ticTacTwoView: self)
                        GridMoveButtons(ticTacTwoView: self, gridStartX: $gridStartX, gridStartY: $gridStartY)
                            .padding(.top, 20)
                    }
                    Spacer()
                    GameOverText(ticTacTwoView: self)
                    Spacer()
                    FooterButtons(ticTacTwoView: self)
                }
                .padding()
            }
        }.onAppear() {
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
        
        if xWon || oWon {
            if gameType == .singlePlayer {
                playerVsPlayerCount += 1
            } else if gameType == .playerVsAi {
                playerVsAiCount += 1
            } else if gameType == .aiVsAi {
                aiVsAiCount += 1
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
    
    struct Board: View {
        let ticTacTwoView: TicTacTwoView
        
        var body: some View {
            VStack() {
                ForEach(0..<5) { row in
                    HStack() {
                        ForEach(0..<5) { column in
                            VStack(spacing: 0) {
                                BoardTileView(
                                    checkForWinner: { ticTacTwoView.checkForWinner() },
                                    switchCurrentPlayer: { ticTacTwoView.switchCurrentPlayer() },
                                    isMinGamePieceCountReached: { ticTacTwoView.isMinGamePieceCountReached() },
                                    isMaxGamePieceCountReached: { ticTacTwoView.isMaxGamePieceCountReached() },
                                    isBotMove: { ticTacTwoView.isBotMove() },
                                    isGameWon: { ticTacTwoView.isGameWon() },
                                    x: row,
                                    y: column,
                                    gridStartX: ticTacTwoView.gridStartX,
                                    gridStartY: ticTacTwoView.gridStartY,
                                    board: ticTacTwoView.$board,
                                    currentPlayer: ticTacTwoView.$currentPlayer,
                                    selectedGamePieceX: ticTacTwoView.$selectedGamePieceX,
                                    selectedGamePieceY: ticTacTwoView.$selectedGamePieceY
                                )
                            }
                        }
                    }
                }
            }
        }
    }
    
    struct GridMoveButtons: View {
        let ticTacTwoView: TicTacTwoView
        
        @Binding var gridStartX: Int
        @Binding var gridStartY: Int
        
        var body: some View {
            let isValidGridMove = ticTacTwoView.isValidGridMove
            let checkForWinner = ticTacTwoView.checkForWinner
            let switchCurrentPlayer = ticTacTwoView.switchCurrentPlayer
            let isMinGamePieceCountReached = ticTacTwoView.isMinGamePieceCountReached()
            let enabled = !ticTacTwoView.isGameWon() && !ticTacTwoView.isBotMove()
            
            if !ticTacTwoView.isBotMove() || ticTacTwoView.isGameWon() {
                VStack() {
                    HStack() {
                        GridMoveButtonView(isValidGridMove: isValidGridMove, checkForWinner: checkForWinner, switchCurrentPlayer: switchCurrentPlayer, isMinGamePieceCountReached: isMinGamePieceCountReached, text: "UL", enabled: enabled, moveGridX: -1, moveGridY: -1, gridStartX: $gridStartX, gridStartY: $gridStartY)
                        GridMoveButtonView(isValidGridMove: isValidGridMove, checkForWinner: checkForWinner, switchCurrentPlayer: switchCurrentPlayer, isMinGamePieceCountReached: isMinGamePieceCountReached, text: "U", enabled: enabled, moveGridX: -1, moveGridY: 0, gridStartX: $gridStartX, gridStartY: $gridStartY)
                        GridMoveButtonView(isValidGridMove: isValidGridMove, checkForWinner: checkForWinner, switchCurrentPlayer: switchCurrentPlayer, isMinGamePieceCountReached: isMinGamePieceCountReached, text: "UR", enabled: enabled, moveGridX: -1, moveGridY: 1, gridStartX: $gridStartX, gridStartY: $gridStartY)
                    }
                    HStack() {
                        GridMoveButtonView(isValidGridMove: isValidGridMove, checkForWinner: checkForWinner, switchCurrentPlayer: switchCurrentPlayer, isMinGamePieceCountReached: isMinGamePieceCountReached, text: "L", enabled: enabled, moveGridX: 0, moveGridY: -1, gridStartX: $gridStartX, gridStartY: $gridStartY)
                        Spacer()
                            .frame(width: 75)
                        GridMoveButtonView(isValidGridMove: isValidGridMove, checkForWinner: checkForWinner, switchCurrentPlayer: switchCurrentPlayer, isMinGamePieceCountReached: isMinGamePieceCountReached, text: "R", enabled: enabled, moveGridX: 0, moveGridY: 1, gridStartX: $gridStartX, gridStartY: $gridStartY)
                    }.frame(width: 260)
                    HStack() {
                        GridMoveButtonView(isValidGridMove: isValidGridMove, checkForWinner: checkForWinner, switchCurrentPlayer: switchCurrentPlayer, isMinGamePieceCountReached: isMinGamePieceCountReached, text: "DL", enabled: enabled, moveGridX: 1, moveGridY: -1, gridStartX: $gridStartX, gridStartY: $gridStartY)
                        GridMoveButtonView(isValidGridMove: isValidGridMove, checkForWinner: checkForWinner, switchCurrentPlayer: switchCurrentPlayer, isMinGamePieceCountReached: isMinGamePieceCountReached, text: "D", enabled: enabled, moveGridX: 1, moveGridY: 0, gridStartX: $gridStartX, gridStartY: $gridStartY)
                        GridMoveButtonView(isValidGridMove: isValidGridMove, checkForWinner: checkForWinner, switchCurrentPlayer: switchCurrentPlayer, isMinGamePieceCountReached: isMinGamePieceCountReached, text: "DR", enabled: enabled, moveGridX: 1, moveGridY: 1, gridStartX: $gridStartX, gridStartY: $gridStartY)
                    }
                }
            } else {
                Text("Waiting for AI to make a move...")
                    .font(.largeTitle)
                    .multilineTextAlignment(.center)
            }
        }
    }
    
    struct TicTacTwoText: View {
        var body: some View {
            Text("Tic-Tac-Two")
                .font(.largeTitle)
        }
    }
    
    struct TurnText: View {
        let ticTacTwoView: TicTacTwoView
        
        var body: some View {
            if ticTacTwoView.winner == nil && !ticTacTwoView.isDraw {
                Text("Player \(ticTacTwoView.currentPlayer.rawValue.uppercased())'s turn")
                    .font(.title2)
                    .foregroundColor(ticTacTwoView.currentPlayer == .x ? .red : .blue)
            } else {
                Text(" ")
                    .font(.title2)
            }
        }
    }
    
    struct GameOverText: View {
        let ticTacTwoView: TicTacTwoView
        
        var body: some View {
            if let winner = ticTacTwoView.winner {
                Text("Player \(winner.rawValue) wins!")
                    .foregroundColor(.green)
                    .scaleEffect(2)
                    .animation(.easeInOut(duration: 2), value: UUID())
                    .padding(.vertical)
            } else if ticTacTwoView.isDraw {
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
        }
    }
    
    struct FooterButtons: View {
        let ticTacTwoView: TicTacTwoView
        
        var body: some View {
            if !ticTacTwoView.isBotMove() && !ticTacTwoView.isGameWon() {
                Button("Save Game", action: ticTacTwoView.createSaveGame)
                    .foregroundColor(.white)
                    .padding(.vertical)
                    .frame(maxWidth: .infinity)
                    .background(Color.blue)
                    .cornerRadius(10)
            }
            if !ticTacTwoView.isBotMove() || ticTacTwoView.isGameWon() {
                Button("Reset Game", action: ticTacTwoView.resetGame)
                    .foregroundColor(.white)
                    .padding(.vertical)
                    .frame(maxWidth: .infinity)
                    .background(Color.blue)
                    .cornerRadius(10)
            }
        }
    }
}

#Preview {
    TicTacTwoView(gameType: .singlePlayer)
}
