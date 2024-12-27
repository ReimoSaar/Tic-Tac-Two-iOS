import SwiftUI
import SwiftData

@main
struct tic_tac_twoApp: App {
    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            SaveGame.self,
        ])
        let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)

        do {
            return try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            MenuView()
        }
        .modelContainer(sharedModelContainer)
    }
}
