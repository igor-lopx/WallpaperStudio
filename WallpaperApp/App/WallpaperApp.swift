import SwiftUI

@main
struct WallpaperApp: App {
    @StateObject private var appState = AppState()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(appState)
                .preferredColorScheme(appState.preferredColorScheme)
        }
    }
}

// MARK: - App State
class AppState: ObservableObject {
    @Published var favoriteIDs: Set<String> = []
    @Published var viewHistory: [String] = []
    @Published var downloadHistory: [String] = []
    @Published var preferredColorScheme: ColorScheme? = nil
    @Published var currentTheme: AppTheme = .system

    private let defaults = UserDefaults.standard

    init() {
        load()
    }

    func toggleFavorite(_ id: String) {
        if favoriteIDs.contains(id) {
            favoriteIDs.remove(id)
        } else {
            favoriteIDs.insert(id)
        }
        save()
    }

    func isFavorite(_ id: String) -> Bool {
        favoriteIDs.contains(id)
    }

    func recordView(_ id: String) {
        viewHistory.insert(id, at: 0)
        if viewHistory.count > 100 { viewHistory = Array(viewHistory.prefix(100)) }
        save()
    }

    func recordDownload(_ id: String) {
        downloadHistory.insert(id, at: 0)
        if downloadHistory.count > 50 { downloadHistory = Array(downloadHistory.prefix(50)) }
        save()
    }

    private func save() {
        defaults.set(Array(favoriteIDs), forKey: "favoriteIDs")
        defaults.set(viewHistory, forKey: "viewHistory")
        defaults.set(downloadHistory, forKey: "downloadHistory")
        defaults.set(currentTheme.rawValue, forKey: "theme")
    }

    private func load() {
        if let arr = defaults.stringArray(forKey: "favoriteIDs") {
            favoriteIDs = Set(arr)
        }
        viewHistory = defaults.stringArray(forKey: "viewHistory") ?? []
        downloadHistory = defaults.stringArray(forKey: "downloadHistory") ?? []
        if let raw = defaults.string(forKey: "theme"),
           let t = AppTheme(rawValue: raw) {
            currentTheme = t
        }
    }
}

enum AppTheme: String, CaseIterable {
    case system = "system"
    case light = "light"
    case dark = "dark"

    var colorScheme: ColorScheme? {
        switch self {
        case .system: return nil
        case .light: return .light
        case .dark: return .dark
        }
    }
}
