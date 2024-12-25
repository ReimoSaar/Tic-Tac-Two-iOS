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
            Text("Tic-Tac-Toe")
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
                    GridMoveButtonView(text: "UL", moveGridX: -1, moveGridY: -1, gridStartX: $gridStartX, gridStartY: $gridStartY)
                    GridMoveButtonView(text: "U", moveGridX: 0, moveGridY: -1, gridStartX: $gridStartX, gridStartY: $gridStartY)
                    GridMoveButtonView(text: "UR", moveGridX: 1, moveGridY: -1, gridStartX: $gridStartX, gridStartY: $gridStartY)
                }
                HStack() {
                    GridMoveButtonView(text: "L", moveGridX: -1, moveGridY: 0, gridStartX: $gridStartX, gridStartY: $gridStartY)
                    Spacer()
                        .frame(width: 75)
                    GridMoveButtonView(text: "R", moveGridX: 1, moveGridY: 0, gridStartX: $gridStartX, gridStartY: $gridStartY)
                }.frame(width: 260)
                HStack() {
                    GridMoveButtonView(text: "DL", moveGridX: -1, moveGridY: 1, gridStartX: $gridStartX, gridStartY: $gridStartY)
                    GridMoveButtonView(text: "D", moveGridX: 0, moveGridY: 1, gridStartX: $gridStartX, gridStartY: $gridStartY)
                    GridMoveButtonView(text: "DR", moveGridX: 1, moveGridY: 1, gridStartX: $gridStartX, gridStartY: $gridStartY)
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
        // rows
        for row in 0..<3 {
            if let player = board[row][0],
                player == board[row][1],
                player == board[row][2]
            {
                winner = player
                winningCells = Set([[row, 0], [row, 1], [row, 2]])
                return
            }
        }

        // columns
        for col in 0..<3 {
            if let player = board[0][col],
                player == board[1][col],
                player == board[2][col]
            {
                winner = player
                winningCells = Set([[0, col], [1, col], [2, col]])
                return
            }
        }

        // diag1
        if let player = board[0][0],
            player == board[1][1],
            player == board[2][2]
        {
            winner = player
            winningCells = Set([[0, 0], [1, 1], [2, 2]])
            return
        }

        // diag2
        if let player = board[0][2],
            player == board[1][1],
            player == board[2][0]
        {
            winner = player
            winningCells = Set([[0, 2], [1, 1], [2, 0]])
            return
        }

        if !board.flatMap({ $0 }).contains(nil) {
            isDraw = true
        }

    }

    func resetGame() {
        currentPlayer = .x
        board = Array(repeating: Array(repeating: nil, count: 5), count: 5)
        winner = nil
        isDraw = false
        winningCells = []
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
}

#Preview {
    TicTacTwoView()
}
