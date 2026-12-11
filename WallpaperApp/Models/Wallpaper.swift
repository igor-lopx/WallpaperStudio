import Foundation

// MARK: - Wallpaper Model
struct Wallpaper: Identifiable, Codable, Hashable {
    let id: String
    let title: String
    let description: String
    let category: WallpaperCategory
    let tags: [String]
    let resolution: String
    let aspectRatio: String
    let imageURL: String
    let thumbnailURL: String
    let animatedURL: String?
    let livePhotoVideoURL: String?
    let isLivePhoto: Bool
    let isAnimated: Bool
    let isAMOLED: Bool
    let width: Int
    let height: Int
    let createdAt: Date
    let downloadCount: Int
    let isFeatured: Bool

    var isVertical: Bool { aspectRatio == "9:16" }

    static func == (lhs: Wallpaper, rhs: Wallpaper) -> Bool { lhs.id == rhs.id }
    func hash(into hasher: inout Hasher) { hasher.combine(id) }
}

enum WallpaperCategory: String, Codable, CaseIterable, Identifiable {
    case all = "Todos"
    case nature = "Natureza"
    case cars = "Carros"
    case technology = "Tecnologia"
    case anime = "Anime"
    case space = "Espaço"
    case abstract = "Abstratos"
    case minimalist = "Minimalistas"
    case cinematic = "Cinematográficos"
    case amoled = "AMOLED"
    case live = "Live"
    case animated = "Animados"

    var id: String { rawValue }

    var iconName: String {
        switch self {
        case .all: return "square.grid.2x2"
        case .nature: return "leaf.fill"
        case .cars: return "car.fill"
        case .technology: return "cpu.fill"
        case .anime: return "sparkles"
        case .space: return "star.fill"
        case .abstract: return "waveform"
        case .minimalist: return "circle"
        case .cinematic: return "film.fill"
        case .amoled: return "moon.fill"
        case .live: return "play.circle.fill"
        case .animated: return "film.stack"
        }
    }

    var color: String {
        switch self {
        case .all: return "#6366F1"
        case .nature: return "#10B981"
        case .cars: return "#EF4444"
        case .technology: return "#3B82F6"
        case .anime: return "#EC4899"
        case .space: return "#8B5CF6"
        case .abstract: return "#F59E0B"
        case .minimalist: return "#6B7280"
        case .cinematic: return "#1F2937"
        case .amoled: return "#000000"
        case .live: return "#06B6D4"
        case .animated: return "#84CC16"
        }
    }
}

// MARK: - Collection
struct WallpaperCollection: Identifiable, Codable, Hashable {
    let id: String
    let title: String
    let subtitle: String
    let coverImageURL: String
    let wallpaperIDs: [String]
    let isFeatured: Bool
    let category: WallpaperCategory?

    static func == (lhs: WallpaperCollection, rhs: WallpaperCollection) -> Bool { lhs.id == rhs.id }
    func hash(into hasher: inout Hasher) { hasher.combine(id) }
}

// MARK: - Theme Pack
struct ThemePack: Identifiable, Codable {
    let id: String
    let name: String
    let description: String
    let previewImageURL: String
    let wallpaperIDs: [String]
    let accentColor: String
    let isPremium: Bool
}

// MARK: - User Profile
struct UserProfile: Codable {
    var name: String = "Usuário"
    var avatarURL: String?
    var totalDownloads: Int = 0
    var totalFavorites: Int = 0
    var memberSince: Date = Date()
}
