import SwiftUI

@main
struct DailyGamesApp: App {
    @StateObject private var store = GameStore()

    var body: some Scene {
        MenuBarExtra("DailyGames", systemImage: "gamecontroller.fill") {
            ContentView()
                .environmentObject(store)
        }
        .menuBarExtraStyle(.window)
    }
}
