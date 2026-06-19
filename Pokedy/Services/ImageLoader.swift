import SwiftUI
internal import Combine

class ImageCacheManager {
    static let shared = ImageCacheManager()
    let cache = NSCache<NSString, UIImage>()
    private init() { cache.countLimit = 150 }
}

class ImageLoader: ObservableObject {
    
    
    @Published var image: UIImage? = nil
    private let urlString: String

    init(urlString: String) { self.urlString = urlString }

    @MainActor
    func load() async {
        let cacheKey = NSString(string: urlString)
        if let cached = ImageCacheManager.shared.cache.object(forKey: cacheKey) {
            self.image = cached
            return
        }
        guard let url = URL(string: urlString),
              let (data, _) = try? await URLSession.shared.data(from: url),
              let downloaded = UIImage(data: data) else { return }
        
        ImageCacheManager.shared.cache.setObject(downloaded, forKey: cacheKey)
        self.image = downloaded
    }
}
