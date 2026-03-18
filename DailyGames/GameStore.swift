import Foundation

class GameStore: ObservableObject {
    @Published var completedIDs: Set<String> = []
    @Published var hiddenIDs: Set<String> = []

    let games: [Game] = [
        Game(
            id: "globle",
            name: "Globle",
            url: URL(string: "https://globle-game.com")!,
            symbol: "globe.americas"
        ),
        Game(
            id: "globlecapitals",
            name: "Globle Capitals",
            url: URL(string: "https://globle-capitals.com/")!,
            symbol: "building.columns"
        ),
        Game(
            id: "purring",
            name: "Purring Test",
            url: URL(string: "https://www.ted.com/games/the-purring-test")!,
            symbol: "waveform"
        ),
        Game(
            id: "letterbrew",
            name: "Letter Brew",
            url: URL(string: "https://www.ted.com/games/letter-brew")!,
            symbol: "cup.and.saucer"
        ),
        Game(
            id: "pixellence",
            name: "Pixellence",
            url: URL(string: "https://www.ted.com/games/pixellence")!,
            symbol: "photo"
        ),
        Game(
            id: "connections",
            name: "Connections",
            url: URL(string: "https://www.nytimes.com/games/connections")!,
            symbol: "square.grid.2x2"
        ),
        Game(
            id: "metazooa",
            name: "Metazooa",
            url: URL(string: "https://metazooa.com/game")!,
            symbol: "pawprint"
        ),
        Game(
            id: "octordle",
            name: "Octordle",
            url: URL(string: "https://www.octordle.com")!,
            symbol: "8.square"
        ),
        Game(
            id: "zip",
            name: "Zip",
            url: URL(string: "https://www.nytimes.com/games/zip")!,
            symbol: "bolt.fill"
        ),
        Game(
            id: "tango",
            name: "Tango",
            url: URL(string: "https://www.linkedin.com/games/tango/")!,
            symbol: "sun.max"
        ),
        Game(
            id: "queens",
            name: "Queens",
            url: URL(string: "https://www.linkedin.com/games/queens/")!,
            symbol: "crown"
        ),
        Game(
            id: "wordle",
            name: "Wordle",
            url: URL(string: "https://www.nytimes.com/games/wordle/index.html")!,
            symbol: "textformat"
        )
    ]

    private let completedKey = "completedGameIDs"
    private let hiddenKey = "hiddenGameIDs"
    private let lastResetDateKey = "lastResetDate"
    private var midnightTimer: Timer?

    var progress: (completed: Int, total: Int) {
        let active = games.filter { !hiddenIDs.contains($0.id) }
        let done = active.filter { completedIDs.contains($0.id) }.count
        return (done, active.count)
    }

    init() {
        loadState()
        scheduleMidnightReset()
    }

    func toggle(_ game: Game) {
        if completedIDs.contains(game.id) {
            completedIDs.remove(game.id)
        } else {
            completedIDs.insert(game.id)
        }
        persist()
    }

    func hide(_ game: Game) {
        hiddenIDs.insert(game.id)
        completedIDs.remove(game.id)
        persist()
    }

    func unhide(_ game: Game) {
        hiddenIDs.remove(game.id)
        persist()
    }

    func reset() {
        completedIDs = []
        UserDefaults.standard.set(todayString(), forKey: lastResetDateKey)
        persist()
    }

    private func loadState() {
        let hiddenIds = UserDefaults.standard.stringArray(forKey: hiddenKey) ?? []
        hiddenIDs = Set(hiddenIds)

        let savedDate = UserDefaults.standard.string(forKey: lastResetDateKey) ?? ""
        if savedDate != todayString() {
            reset()
        } else {
            let ids = UserDefaults.standard.stringArray(forKey: completedKey) ?? []
            completedIDs = Set(ids)
        }
    }

    private func persist() {
        UserDefaults.standard.set(Array(completedIDs), forKey: completedKey)
        UserDefaults.standard.set(Array(hiddenIDs), forKey: hiddenKey)
    }

    private func todayString() -> String {
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd"
        return f.string(from: Date())
    }

    private func scheduleMidnightReset() {
        midnightTimer?.invalidate()
        let calendar = Calendar.current
        guard let midnight = calendar.nextDate(
            after: Date(),
            matching: DateComponents(hour: 0, minute: 0, second: 0),
            matchingPolicy: .nextTime
        ) else { return }

        midnightTimer = Timer.scheduledTimer(
            withTimeInterval: midnight.timeIntervalSinceNow,
            repeats: false
        ) { [weak self] _ in
            DispatchQueue.main.async {
                self?.reset()
                self?.scheduleMidnightReset()
            }
        }
    }

    deinit {
        midnightTimer?.invalidate()
    }
}
