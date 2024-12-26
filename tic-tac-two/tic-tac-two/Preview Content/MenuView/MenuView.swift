import SwiftUI

struct MenuView: View {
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
                    .frame(height: 40)
                Text(getHeaderText())
                    .font(.title)
                Spacer()
                    .frame(height: 100)
                switch menuState {
                case .menuInitial:
                    MenuButtonView(action: {menuState = .menuNewGame}, text: "New Game")
                    MenuButtonView(action: {menuState = .menuLoadGame}, text: "Load Game")
                    MenuButtonView(action: {menuState = .menuSettings}, text: "Settings")
                    MenuButtonView(action: {menuState = .menuLeaderboard}, text: "Leaderboard")
                case .menuNewGame:
                    RedirectButtonView(text: "Player vs Player")
                    RedirectButtonView(text: "Player vs Ai")
                    RedirectButtonView(text: "Ai vs Ai")
                case .menuLoadGame:
                    Text("Load game")
                case .menuSettings:
                    Text("Settings")
                case .menuLeaderboard:
                    Text("Leaderboard")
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
        case .menuLeaderboard:
            return "Leaderboard"
        }
    }
    
    func createNewGame(gameType: GameType) {
        
    }
    
    struct RedirectButtonView: View {
        let text: String
        
        var body: some View {
            Button(action: {}, label: {
                NavigationLink(destination: TicTacTwoView(), label: {
                    //Button(action: {}, label: {
                    MenuButtonContentView(text: text)
                    //})
                })
            })
        }
    }
}

#Preview {
    MenuView()
}
