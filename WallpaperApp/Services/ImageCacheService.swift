import UIKit
import Foundation

// MARK: - Image Cache Service (NSCache + Disk)
final class ImageCacheService {
    static let shared = ImageCacheService()

    private let memoryCache = NSCache<NSString, UIImage>()
    private let diskCacheURL: URL
    private let fileManager = FileManager.default

    private init() {
        memoryCache.countLimit = 100
        memoryCache.totalCostLimit = 50 * 1024 * 1024 // 50 MB
        let caches = fileManager.urls(for: .cachesDirectory, in: .userDomainMask).first!
        diskCacheURL = caches.appendingPathComponent("WallpaperImageCache", isDirectory: true)
        try? fileManager.createDirectory(at: diskCacheURL, withIntermediateDirectories: true)
    }

    func image(for url: URL) -> UIImage? {
        if let cached = memoryCache.object(forKey: url.absoluteString as NSString) {
            return cached
        }
        let fileURL = diskURL(for: url)
        if let data = try? Data(contentsOf: fileURL), let img = UIImage(data: data) {
            memoryCache.setObject(img, forKey: url.absoluteString as NSString)
            return img
        }
        return nil
    }

    func store(_ image: UIImage, for url: URL) {
        memoryCache.setObject(image, forKey: url.absoluteString as NSString)
        if let data = image.jpegData(compressionQuality: 0.9) {
            try? data.write(to: diskURL(for: url))
        }
    }

    func loadAsync(from url: URL, completion: @escaping (UIImage?) -> Void) {
        if let cached = image(for: url) {
            completion(cached)
            return
        }
        URLSession.shared.dataTask(with: url) { [weak self] data, _, _ in
            guard let data, let img = UIImage(data: data) else {
                DispatchQueue.main.async { completion(nil) }
                return
            }
            self?.store(img, for: url)
            DispatchQueue.main.async { completion(img) }
        }.resume()
    }

    private func diskURL(for url: URL) -> URL {
        let name = url.absoluteString.data(using: .utf8)?.base64EncodedString() ?? UUID().uuidString
        return diskCacheURL.appendingPathComponent(name)
    }

    func clearCache() {
        memoryCache.removeAllObjects()
        try? fileManager.removeItem(at: diskCacheURL)
        try? fileManager.createDirectory(at: diskCacheURL, withIntermediateDirectories: true)
    }
}
