import SwiftUI
import SwiftData

struct MenuView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.verticalSizeClass) var verticalSizeClass
    @AppStorage(Constants.playerVsPlayerCountKey) private var playerVsPlayerCount = 0
    @AppStorage(Constants.playerVsAiCountKey) private var playerVsAiCount = 0
    @AppStorage(Constants.aiVsAiCountKey) private var aiVsAiCount = 0
    
    @Query private var saveGames: [SaveGame]
    
    @State var menuState: MenuState = .menuInitial
    
    let width: CGFloat = 150
    let height: CGFloat = 50
    
    var body: some View {
        NavigationStack {
            VStack() {
                Spacer()
                    .frame(height: 70)
                Text("Tic-Tac-Two")
                    .font(.largeTitle)
                    .frame(alignment: .topLeading)
                Spacer()
                    .frame(height: verticalSizeClass == .regular ? 40 : 10)
                Text(getHeaderText())
                    .font(.title)
                Spacer()
                    .frame(height: verticalSizeClass == .regular ? 100 : 10)
                switch menuState {
                case .menuInitial:
                    MenuButtonView(action: {menuState = .menuNewGame}, text: "New Game")
                    MenuButtonView(action: {menuState = .menuLoadGame}, text: "Load Game")
                    SettingsButtonView()
                    MenuButtonView(action: {menuState = .menuStats}, text: "Stats")
                    
                case .menuNewGame:
                    StartNewGameButtonView(text: "Player vs Player", gameType: .singlePlayer)
                    StartNewGameButtonView(text: "Player vs Ai", gameType: .playerVsAi)
                    StartNewGameButtonView(text: "Ai vs Ai", gameType: .aiVsAi)
                case .menuLoadGame:
                    ScrollView(.vertical) {
                        ForEach(saveGames) { saveGame in
                            LoadGameButtonView(saveGame: saveGame)
                        }
                    }
                case .menuSettings:
                    Text("Settings")
                case .menuStats:
                    Text("Player Vs Player games played: " + String(playerVsPlayerCount))
                    Text("Player Vs Ai games played: " + String(playerVsAiCount))
                    Text("Ai Vs Ai games played: " + String(aiVsAiCount))
                }
                
                if (menuState != .menuInitial) {
                    MenuButtonView(action: {menuState = .menuInitial}, text: "Back")
                }
                Spacer()
            }
        }
    }
    
    func getHeaderText() -> String {
        switch menuState {
        case .menuInitial:
            return "What would you like to do?"
        case .menuNewGame:
            return "New Game"
        case .menuLoadGame:
            return "Load Game"
        case .menuSettings:
            return "Settings"
        case .menuStats:
            return "Stats"
        }
    }
    
    struct StartNewGameButtonView: View {
        let text: String
        let gameType: GameType
        
        var body: some View {
            Button(action: {}, label: {
                NavigationLink(destination: TicTacTwoView(gameType: gameType), label: {
                    MenuButtonContentView(text: text)
                })
            })
        }
    }
    
    struct LoadGameButtonView: View {
        let saveGame: SaveGame
        
        var body: some View {
            let formatter = DateFormatter();
            formatter.dateFormat = "MM-dd-yyyy HH:mm"
            
            return Button(action: {}, label: {
                NavigationLink(destination: TicTacTwoView(gameType: saveGame.gameType, saveGame: saveGame), label: {
                    ZStack {
                        RoundedRectangle(cornerRadius: 10)
                            .foregroundColor(
                                .yellow
                            )
                            .frame(width: 350, height: 50)
                        VStack() {
                            Text("Timestamp: \(formatter.string(from: saveGame.timestamp))")
                                .font(.title2)
                            Text("Game Type: \(saveGame.gameType)")
                        }.tint(.black)
                    }
                })
            })
        }
    }
    
    struct SettingsButtonView: View {
        var body: some View {
            Button(action: {}, label: {
                NavigationLink(destination: SettingsView(), label: {
                    MenuButtonContentView(text: "Settings")
                })
            })
        }
    }
    
    private func deleteItems(offsets: IndexSet) {
        withAnimation {
            for index in offsets {
                modelContext.delete(saveGames[index])
            }
        }
    }
}

#Preview {
    MenuView()
        .modelContainer(for: SaveGame.self, inMemory: true)
}
