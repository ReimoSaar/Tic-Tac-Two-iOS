import SwiftUI

enum Player: String {
    case x = "X"
    case o = "O"
}

struct TicTacTwoView: View {

    @State private var currentPlayer: Player = .x
    @State private var board: [[Player?]] =
        Array(repeating: Array(repeating: nil, count: 5), count: 5)
    @State private var winner: Player?
    @State private var isDraw: Bool = false
    @State private var winningCells: Set<[Int]> = []
    @State private var gridStartX: Int = 1
    @State private var gridStartY: Int = 1
    
    init() {
        
    }

    var body: some View {
        VStack {
            Text("Tic-Tac-Toe")
                .font(.largeTitle)
                .padding(.vertical)

            Spacer()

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
                            Button(
                                action: {
                                    if board[row][column] == nil {
                                        board[row][column] = currentPlayer
                                        currentPlayer =
                                        currentPlayer == .x ? .o : .x
                                        checkForWinner()
                                    }
                                },
                                label: {
                                    ZStack {
                                        RoundedRectangle(cornerRadius: 10)
                                            .foregroundColor(
                                                currentColor(row, column)
                                            )
                                            .frame(width: 70, height: 70)
                                            .shadow(radius: 5)
                                        Text(board[row][column]?.rawValue ?? " ")
                                            .font(.largeTitle)
                                            .frame(width: 70, height: 70)
                                            .foregroundColor(.white)
                                    }.padding(0)
                                }
                            )
                            .disabled(board[row][column] != nil || winner != nil)
                            .scaleEffect(
                                winningCells.contains([row, column]) ? 1.2 : 1.0
                            )
                            .animation(
                                .easeInOut(duration: 1),
                                value: winningCells.contains([row, column])
                            )
                        }
                    }
                }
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

            Button("Reset Game", action: resetGame)
                .foregroundColor(.white)
                .padding(.vertical)
                .frame(maxWidth: .infinity)
                .background(Color.blue)
                .cornerRadius(10)
        }

        .padding()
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
        board =
            Array(repeating: Array(repeating: nil, count: 3), count: 3)
        winner = nil
        isDraw = false
        winningCells = []
    }

    func currentColor(_ row: Int, _ col: Int) -> Color {
        return
            switch board[row][col]
        {
        case .x: .red
        case .o: .blue
        case nil: .gray
        }
    }
}

#Preview {
    TicTacTwoView()
}
