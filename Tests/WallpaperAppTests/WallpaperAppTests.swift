import XCTest
import SwiftUI
@testable import WallpaperApp

final class WallpaperAppTests: XCTestCase {
    func testWallpaperModel() {
        let wp = Wallpaper(
            id: "test-1",
            title: "Test",
            description: "Test",
            category: .nature,
            tags: ["nature"],
            resolution: "1080x1920",
            aspectRatio: "9:16",
            imageURL: "https://example.com/img.jpg",
            thumbnailURL: "https://example.com/thumb.jpg",
            animatedURL: nil,
            livePhotoVideoURL: nil,
            isLivePhoto: false,
            isAnimated: false,
            isAMOLED: false,
            width: 1080,
            height: 1920,
            createdAt: Date(),
            downloadCount: 100,
            isFeatured: false
        )
        XCTAssertEqual(wp.id, "test-1")
        XCTAssertTrue(wp.isVertical)
        XCTAssertEqual(wp.category, .nature)
    }

    func testCategoryAllCases() {
        let cats = WallpaperCategory.allCases
        XCTAssertGreaterThanOrEqual(cats.count, 12)
        XCTAssertTrue(cats.contains(.all))
    }

    func testAppStateFavorites() {
        let state = AppState()
        state.favoriteIDs = []
        state.toggleFavorite("wp-1")
        XCTAssertTrue(state.isFavorite("wp-1"))
        state.toggleFavorite("wp-1")
        XCTAssertFalse(state.isFavorite("wp-1"))
    }

    func testServiceSeed() async {
        let service = WallpaperService()
        await service.fetchCatalog()
        XCTAssertGreaterThan(service.wallpapers.count, 0)
    }

    func testImageCache() {
        let cache = ImageCacheService.shared
        cache.clearCache()
        // Basic test - no crash
        XCTAssertNotNil(cache)
    }
}
EOF
echo done