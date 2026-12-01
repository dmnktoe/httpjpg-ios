import UIKit

enum LightboxImageLoader {
    // The page's own image views went through URLSession.shared, so the thumbnail is usually here already.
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
        // Decoded off the main thread: a 2560px file would otherwise stall the first frame it shows in.
        return await image.byPreparingForDisplay() ?? image
    }
}
