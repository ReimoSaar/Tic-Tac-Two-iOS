import SwiftUI

struct MenuButtonContentView: View {
    
    let text: String
    
    let width: CGFloat = 220
    let height: CGFloat = 50
    
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 10)
                .foregroundColor(
                    .blue
                )
                .frame(width: width, height: height)
            Text(text)
                .font(.title)
                .frame(width: width, height: height)
                .foregroundColor(.white)
        }.padding(0)
    }
    
}
