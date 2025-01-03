import SwiftUI

struct SettingsView: View {
    @AppStorage("showPreview") private var showPreview = true
    @AppStorage("fontSize") private var fontSize = 12.0
    @AppStorage(Constants.xGamePieceColorKey) private var xGamePieceColor = Color.red.description
    @AppStorage(Constants.oGamePieceColorKey) private var oGamePieceColor = Color.blue.description
    let xGamePieceColors = [Color.red.description, Color.yellow.description]
    let oGamePieceColors = [Color.blue.description, Color.purple.description]


    var body: some View {
        Spacer()
            .frame(height: 70)
        Text("Settings")
            .font(.largeTitle)
            .frame(alignment: .topLeading)
        Form {
            Picker("Color for X game piece", selection: $xGamePieceColor) {
                            ForEach(xGamePieceColors, id: \.self) {
                                Text($0)
                            }
                        }
                        .pickerStyle(.menu)
            Picker("Color for O game piece", selection: $oGamePieceColor) {
                            ForEach(oGamePieceColors, id: \.self) {
                                Text($0)
                            }
                        }
                        .pickerStyle(.menu)
        }
    }
}

#Preview {
    SettingsView()
}
