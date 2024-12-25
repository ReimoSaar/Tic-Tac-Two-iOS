import SwiftUI

struct GridMoveButtonView: View {
    let checkForWinner: () -> Void
    let switchCurrentPlayer: () -> Void
    let isMinGamePieceCountReached: Bool
    let text: String
    let enabled: Bool
    let moveGridX: Int
    let moveGridY: Int
    
    @Binding var gridStartX: Int
    @Binding var gridStartY: Int
    
    let size: CGFloat = 60
    
    var body: some View {
        Button(action: moveGrid,
            label: {
                ZStack {
                    RoundedRectangle(cornerRadius: 10)
                        .foregroundColor(
                            isEnabled() ? .yellow : .gray
                        )
                        .frame(width: size, height: size)
                        .shadow(radius: 5)
                    Text(text)
                        .font(.largeTitle)
                        .frame(width: size, height: size)
                        .foregroundColor(.white)
                }.padding(0)
            }
        ).disabled(!isEnabled() || !enabled)
    }
    
    func moveGrid() {
        gridStartX+=moveGridX
        gridStartY+=moveGridY
        checkForWinner()
        switchCurrentPlayer()
    }
    
    func isEnabled() -> Bool {
        let gridStartXAfterMove = gridStartX + moveGridX
        let gridStartYAfterMove = gridStartY + moveGridY
        return isMinGamePieceCountReached && gridStartXAfterMove >= 0 && gridStartXAfterMove <= 2 &&
        gridStartYAfterMove >= 0 && gridStartYAfterMove <= 2
    }
}
