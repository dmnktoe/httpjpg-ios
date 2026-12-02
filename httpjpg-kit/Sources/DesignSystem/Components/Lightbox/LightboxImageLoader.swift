import UIKit

enum LightboxImageLoader {
    static func cachedImage(at url: URL?) -> UIImage? {
        guard let url, let cached = URLCache.shared.cachedResponse(for: URLRequest(url: url)) else { return nil }
        return UIImage(data: cached.data)
    }

    static func image(at url: URL, animated: Bool) async -> UIImage? {
        let request = URLRequest(url: url, cachePolicy: .returnCacheDataElseLoad)
        guard let loaded = try? await URLSession.shared.data(for: request) else { return nil }
        if let status = (loaded.1 as? HTTPURLResponse)?.statusCode, !(200 ..< 300).contains(status) {
            return nil
        }
        if animated {
            return AnimatedGIFView.Coordinator.image(from: loaded.0)
        }
        guard let image = UIImage(data: loaded.0) else { return nil }
        return await image.byPreparingForDisplay() ?? image
    }
}
