import SwiftUI

enum GameTab {
    case active, hidden
}

struct ContentView: View {
    @EnvironmentObject var store: GameStore
    @State private var selectedTab: GameTab = .active

    private var activeGames: [Game] {
        store.games.filter { !store.hiddenIDs.contains($0.id) }
    }

    private var hiddenGames: [Game] {
        store.games.filter { store.hiddenIDs.contains($0.id) }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HeaderView(selectedTab: $selectedTab)
            Divider()
            if selectedTab == .active {
                gameList(activeGames)
                Divider()
                FooterView()
            } else {
                hiddenList
            }
        }
        .frame(width: 280)
    }

    private func gameList(_ games: [Game]) -> some View {
        ForEach(Array(games.enumerated()), id: \.element.id) { index, game in
            GameRow(game: game)
            if index < games.count - 1 {
                Divider()
                    .padding(.leading, 44)
            }
        }
    }

    private var hiddenList: some View {
        Group {
            if hiddenGames.isEmpty {
                Text("No hidden games")
                    .font(.system(size: 12))
                    .foregroundStyle(.tertiary)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 20)
            } else {
                ForEach(Array(hiddenGames.enumerated()), id: \.element.id) { index, game in
                    HiddenGameRow(game: game)
                    if index < hiddenGames.count - 1 {
                        Divider()
                            .padding(.leading, 44)
                    }
                }
            }
        }
    }
}

struct HeaderView: View {
    @EnvironmentObject var store: GameStore
    @Binding var selectedTab: GameTab

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("Daily Games")
                    .font(.system(size: 13, weight: .semibold))
                Spacer()
                if selectedTab == .active {
                    Text("\(store.progress.completed) / \(store.progress.total) played today")
                        .font(.system(size: 12))
                        .foregroundStyle(.secondary)
                }
            }
            Picker("", selection: $selectedTab) {
                Text("Active").tag(GameTab.active)
                Text("Hidden").tag(GameTab.hidden)
            }
            .pickerStyle(.segmented)
            .labelsHidden()
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
    }
}

struct FooterView: View {
    @EnvironmentObject var store: GameStore

    var body: some View {
        HStack(spacing: 10) {
            ProgressView(
                value: Double(store.progress.completed),
                total: Double(max(store.progress.total, 1))
            )
            .progressViewStyle(.linear)
            .tint(store.progress.completed == store.progress.total ? .green : .accentColor)

            Button("Reset") {
                store.reset()
            }
            .buttonStyle(.plain)
            .foregroundStyle(.secondary)
            .font(.system(size: 12))
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
    }
}

struct GameRow: View {
    let game: Game
    @EnvironmentObject var store: GameStore
    @State private var isHovered = false

    private var isCompleted: Bool {
        store.completedIDs.contains(game.id)
    }

    var body: some View {
        HStack(spacing: 10) {
            Button {
                withAnimation(.easeInOut(duration: 0.15)) {
                    store.toggle(game)
                }
            } label: {
                Image(systemName: isCompleted ? "checkmark.circle.fill" : "circle")
                    .foregroundStyle(isCompleted ? .green : .secondary)
                    .font(.system(size: 16))
            }
            .buttonStyle(.plain)

            Image(systemName: game.symbol)
                .foregroundStyle(.secondary)
                .font(.system(size: 12))
                .frame(width: 16)

            Text(game.name)
                .font(.system(size: 13))

            Spacer()

            Image(systemName: "arrow.up.right")
                .foregroundStyle(.tertiary)
                .font(.system(size: 10))
                .opacity(isHovered ? 1 : 0)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 9)
        .contentShape(Rectangle())
        .background(isHovered ? Color.primary.opacity(0.05) : Color.clear)
        .onTapGesture {
            NSWorkspace.shared.open(game.url)
            if !isCompleted {
                withAnimation(.easeInOut(duration: 0.15)) {
                    store.toggle(game)
                }
            }
        }
        .onHover { isHovered = $0 }
        .contextMenu {
            Button("Hide Game") {
                store.hide(game)
            }
        }
    }
}

struct HiddenGameRow: View {
    let game: Game
    @EnvironmentObject var store: GameStore
    @State private var isHovered = false

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: game.symbol)
                .foregroundStyle(.tertiary)
                .font(.system(size: 12))
                .frame(width: 16)
                .padding(.leading, 26)

            Text(game.name)
                .font(.system(size: 13))
                .foregroundStyle(.secondary)

            Spacer()

            Button {
                store.unhide(game)
            } label: {
                Image(systemName: "eye")
                    .foregroundStyle(.secondary)
                    .font(.system(size: 11))
            }
            .buttonStyle(.plain)
            .opacity(isHovered ? 1 : 0)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 9)
        .contentShape(Rectangle())
        .background(isHovered ? Color.primary.opacity(0.05) : Color.clear)
        .onTapGesture {
            NSWorkspace.shared.open(game.url)
        }
        .onHover { isHovered = $0 }
        .contextMenu {
            Button("Unhide Game") {
                store.unhide(game)
            }
        }
    }
}
