import AppKit
import Foundation
import OctopusCore

@MainActor
@Observable
final class FaviconCache {
    static let shared = FaviconCache()

    private var memoryCache: [String: NSImage] = [:]
    private var inFlight: Set<String> = []
    private let cacheDirectory: URL

    init() {
        let caches = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask).first
            ?? FileManager.default.temporaryDirectory
        self.cacheDirectory = caches
            .appendingPathComponent("Octopus", isDirectory: true)
            .appendingPathComponent("favicons", isDirectory: true)
        try? FileManager.default.createDirectory(at: cacheDirectory, withIntermediateDirectories: true)
    }

    func image(for rawDomain: String) -> NSImage? {
        let domain = BrandCatalog.normalizeDomain(rawDomain)
        guard !domain.isEmpty else { return nil }

        if let cached = memoryCache[domain] {
            return cached
        }

        let diskURL = cacheFileURL(for: domain)
        if let diskImage = NSImage(contentsOf: diskURL) {
            memoryCache[domain] = diskImage
            return diskImage
        }

        // Kick off async download if not already in-flight
        if !inFlight.contains(domain) {
            inFlight.insert(domain)
            Task {
                await fetchFavicon(for: domain)
            }
        }
        return nil
    }

    func prefetch(rawDomain: String) async -> NSImage? {
        let domain = BrandCatalog.normalizeDomain(rawDomain)
        guard !domain.isEmpty else { return nil }
        if let cached = memoryCache[domain] { return cached }
        let diskURL = cacheFileURL(for: domain)
        if let diskImage = NSImage(contentsOf: diskURL) {
            memoryCache[domain] = diskImage
            return diskImage
        }
        await fetchFavicon(for: domain)
        return memoryCache[domain]
    }

    private func fetchFavicon(for domain: String) async {
        defer { inFlight.remove(domain) }

        let candidates = [
            "https://www.google.com/s2/favicons?domain=\(domain)&sz=64",
            "https://icons.duckduckgo.com/ip3/\(domain).ico"
        ]

        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = 6
        let session = URLSession(configuration: config)

        for urlString in candidates {
            guard let url = URL(string: urlString) else { continue }
            do {
                let (data, response) = try await session.data(from: url)
                guard let http = response as? HTTPURLResponse,
                      (200...299).contains(http.statusCode),
                      data.count > 100,
                      let img = NSImage(data: data) else {
                    continue
                }
                memoryCache[domain] = img
                try? data.write(to: cacheFileURL(for: domain), options: .atomic)
                return
            } catch {
                continue
            }
        }
    }

    private func cacheFileURL(for domain: String) -> URL {
        let safe = domain.replacingOccurrences(of: "[^a-zA-Z0-9.-]", with: "_", options: .regularExpression)
        return cacheDirectory.appendingPathComponent("\(safe).png")
    }
}
