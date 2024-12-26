import SwiftUI

struct MenuButtonView: View {
    let action: () -> Void
    let text: String
    
    var body: some View {
        Button(action: action, label: {
            MenuButtonContentView(text: text)
        })
    }
}

#Preview {
    MenuView()
}
