import Foundation
import Combine

// MARK: - Wallpaper Service (Remote Catalog + Cache)
@MainActor
final class WallpaperService: ObservableObject {
    @Published var wallpapers: [Wallpaper] = []
    @Published var collections: [WallpaperCollection] = []
    @Published var isLoading = false
    @Published var errorMessage: String?

    private let session = URLSession.shared
    private let cache = NSCache<NSString, NSData>()
    private let decoder = JSONDecoder()

    // Remote catalog URL (configurable)
    private let catalogURL = URL(string: "https://raw.githubusercontent.com/igor/wallpaper-catalog/main/catalog.json")!

    init() {
        decoder.dateDecodingStrategy = .iso8601
        loadBundledCatalog()
    }

    // MARK: - Load bundled catalog (offline fallback)
    private func loadBundledCatalog() {
        if let url = Bundle.main.url(forResource: "catalog", withExtension: "json"),
           let data = try? Data(contentsOf: url),
           let catalog = try? decoder.decode(Catalog.self, from: data) {
            self.wallpapers = catalog.wallpapers
            self.collections = catalog.collections
        } else {
            // Seed with generated sample data
            seedSampleData()
        }
    }

    // MARK: - Fetch remote catalog
    func fetchCatalog() async {
        isLoading = true
        defer { isLoading = false }
        do {
            let (data, _) = try await session.data(from: catalogURL)
            let catalog = try decoder.decode(Catalog.self, from: data)
            self.wallpapers = catalog.wallpapers
            self.collections = catalog.collections
        } catch {
            errorMessage = "Falha ao atualizar catálogo: \(error.localizedDescription)"
        }
    }

    // MARK: - Search
    func search(_ query: String) -> [Wallpaper] {
        guard !query.isEmpty else { return wallpapers }
        let q = query.lowercased()
        return wallpapers.filter {
            $0.title.lowercased().contains(q) ||
            $0.description.lowercased().contains(q) ||
            $0.tags.contains(where: { $0.lowercased().contains(q) }) ||
            $0.category.rawValue.lowercased().contains(q)
        }
    }

    // MARK: - Filter by category
    func byCategory(_ category: WallpaperCategory) -> [Wallpaper] {
        if category == .all { return wallpapers }
        return wallpapers.filter { $0.category == category }
    }

    // MARK: - Recommendations
    func recommended(for history: [String], favorites: Set<String>) -> [Wallpaper] {
        let favCats = wallpapers.filter { favorites.contains($0.id) }.map { $0.category }
        let catCounts = Dictionary(grouping: favCats, by: { $0 }).mapValues { $0.count }
        let topCats = catCounts.sorted { $0.value > $1.value }.prefix(3).map { $0.key }

        var result = wallpapers.filter { !favorites.contains($0.id) }
        if !topCats.isEmpty {
            result.sort { a, b in
                let aScore = topCats.contains(a.category) ? 1 : 0
                let bScore = topCats.contains(b.category) ? 1 : 0
                if aScore != bScore { return aScore > bScore }
                return a.downloadCount > b.downloadCount
            }
        } else {
            result.sort { $0.downloadCount > $1.downloadCount }
        }
        return Array(result.prefix(20))
    }

    // MARK: - Image cache
    func cachedImage(for url: String) -> Data? {
        cache.object(forKey: url as NSString) as Data?
    }

    func cacheImage(_ data: Data, for url: String) {
        cache.setObject(data as NSData, forKey: url as NSString)
    }

    // MARK: - Seed data
    private func seedSampleData() {
        let cats = WallpaperCategory.allCases.filter { $0 != .all }
        var items: [Wallpaper] = []
        let sampleTitles = [
            "Aurora Boreal", "Pôr do Sol Neon", "Galáxia Andromeda", "Floresta Encantada",
            "Cidade Futurista", "Montanha Nevada", "Oceano Profundo", "Deserto Dourado",
            "Aurora Polar", "Carro Esportivo", "Anime Hero", "Abstrato Vibrante",
            "Minimalista Branco", "Cinematográfico Dark", "Espaço Sideral", "AMOLED Pure Black"
        ]
        let sampleImages = [
            "https://images.unsplash.com/photo-1506744038136-46273834b3fb?w=1080",
            "https://images.unsplash.com/photo-1469474968028-56623f02e42e?w=1080",
            "https://images.unsplash.com/photo-1441974231531-c6227db76b6e?w=1080",
            "https://images.unsplash.com/photo-1501785888041-af3ef285b470?w=1080",
            "https://images.unsplash.com/photo-1470071459604-3b5ec3a7fe05?w=1080",
            "https://images.unsplash.com/photo-1447752875215-b2761acb3c5d?w=1080",
            "https://images.unsplash.com/photo-1433086966358-54859d0ed716?w=1080",
            "https://images.unsplash.com/photo-1518837695005-2083093ee35b?w=1080",
            "https://images.unsplash.com/photo-1464822759023-fed622ff2c3b?w=1080",
            "https://images.unsplash.com/photo-1506905925346-21bda4d32df4?w=1080"
        ]
        for i in 0..<40 {
            let cat = cats[i % cats.count]
            let img = sampleImages[i % sampleImages.count]
            items.append(Wallpaper(
                id: "wp-\(i)",
                title: "\(sampleTitles[i % sampleTitles.count]) \(i+1)",
                description: "Wallpaper de alta qualidade em 4K para iPhone.",
                category: cat,
                tags: [cat.rawValue.lowercased(), "4k", "iphone", "premium"],
                resolution: "1080x1920",
                aspectRatio: "9:16",
                imageURL: img,
                thumbnailURL: img,
                animatedURL: nil,
                livePhotoVideoURL: nil,
                isLivePhoto: cat == .live,
                isAnimated: cat == .animated,
                isAMOLED: cat == .amoled,
                width: 1080,
                height: 1920,
                createdAt: Date().addingTimeInterval(-Double(i) * 86400),
                downloadCount: Int.random(in: 100...5000),
                isFeatured: i < 6
            ))
        }
        wallpapers = items
        collections = [
            WallpaperCollection(id: "col-1", title: "Destaques da Semana", subtitle: "Os mais baixados", coverImageURL: sampleImages[0], wallpaperIDs: Array(items.prefix(8).map { $0.id }), isFeatured: true, category: nil),
            WallpaperCollection(id: "col-2", title: "Natureza Cinematográfica", subtitle: "Paisagens incríveis", coverImageURL: sampleImages[1], wallpaperIDs: items.filter { $0.category == .nature }.map { $0.id }, isFeatured: true, category: .nature),
            WallpaperCollection(id: "col-3", title: "AMOLED Puro", subtitle: "Preto absoluto", coverImageURL: sampleImages[2], wallpaperIDs: items.filter { $0.category == .amoled }.map { $0.id }, isFeatured: false, category: .amoled),
            WallpaperCollection(id: "col-4", title: "Anime & Manga", subtitle: "Estilo japonês", coverImageURL: sampleImages[3], wallpaperIDs: items.filter { $0.category == .anime }.map { $0.id }, isFeatured: true, category: .anime)
        ]
    }
}

struct Catalog: Codable {
    let wallpapers: [Wallpaper]
    let collections: [WallpaperCollection]
}
