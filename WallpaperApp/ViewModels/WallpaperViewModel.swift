import Foundation
import Combine
import SwiftUI

@MainActor
final class WallpaperViewModel: ObservableObject {
    @Published var wallpapers: [Wallpaper] = []
    @Published var filteredWallpapers: [Wallpaper] = []
    @Published var selectedCategory: WallpaperCategory = .all
    @Published var searchQuery: String = ""
    @Published var isLoading = false
    @Published var selectedWallpaper: Wallpaper?
    @Published var showDetail = false

    private let service: WallpaperService
    private var cancellables = Set<AnyCancellable>()

    init(service: WallpaperService = WallpaperService()) {
        self.service = service
        bind()
    }

    private func bind() {
        service.$wallpapers
            .receive(on: DispatchQueue.main)
            .sink { [weak self] items in
                self?.wallpapers = items
                self?.applyFilters()
            }
            .store(in: &cancellables)

        Publishers.CombineLatest($selectedCategory, $searchQuery)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _, _ in self?.applyFilters() }
            .store(in: &cancellables)
    }

    private func applyFilters() {
        var result = wallpapers
        if selectedCategory != .all {
            result = result.filter { $0.category == selectedCategory }
        }
        if !searchQuery.isEmpty {
            let q = searchQuery.lowercased()
            result = result.filter {
                $0.title.lowercased().contains(q) ||
                $0.tags.contains(where: { $0.lowercased().contains(q) })
            }
        }
        filteredWallpapers = result
    }

    func select(_ wallpaper: Wallpaper) {
        selectedWallpaper = wallpaper
        showDetail = true
    }

    func refresh() async {
        await service.fetchCatalog()
    }
}

// MARK: - Favorites VM
@MainActor
final class FavoritesViewModel: ObservableObject {
    @Published var favorites: [Wallpaper] = []
    private let service: WallpaperService
    private var appState: AppState?

    init(service: WallpaperService = WallpaperService()) {
        self.service = service
    }

    func bind(appState: AppState) {
        self.appState = appState
        rebuild()
    }

    func rebuild() {
        guard let appState else { return }
        favorites = service.wallpapers.filter { appState.favoriteIDs.contains($0.id) }
    }
}

// MARK: - Home VM
@MainActor
final class HomeViewModel: ObservableObject {
    @Published var featured: [Wallpaper] = []
    @Published var popular: [Wallpaper] = []
    @Published var newArrivals: [Wallpaper] = []
    @Published var collections: [WallpaperCollection] = []
    @Published var recommendations: [Wallpaper] = []

    func load(from service: WallpaperService, appState: AppState) {
        let all = service.wallpapers
        featured = all.filter { $0.isFeatured }
        popular = all.sorted { $0.downloadCount > $1.downloadCount }.prefix(10).map { $0 }
        newArrivals = all.sorted { $0.createdAt > $1.createdAt }.prefix(10).map { $0 }
        collections = service.collections
        recommendations = service.recommended(for: appState.viewHistory, favorites: appState.favoriteIDs)
    }
}
EOF
echo done