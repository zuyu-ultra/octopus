import Foundation

public struct OctopusDataSnapshot: Codable, Sendable, Equatable {
    public var schemaVersion: Int
    public var subscriptions: [Subscription]
    public var settings: AppSettings
    public var exportedAt: Date

    public init(
        schemaVersion: Int = 1,
        subscriptions: [Subscription] = [],
        settings: AppSettings = AppSettings(),
        exportedAt: Date = Date()
    ) {
        self.schemaVersion = schemaVersion
        self.subscriptions = subscriptions
        self.settings = settings
        self.exportedAt = exportedAt
    }
}

public final class LocalPersistence: Sendable {
    public let fileURL: URL

    public init(fileURL: URL? = nil) {
        if let fileURL {
            self.fileURL = fileURL
        } else {
            let appSupport = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
                ?? FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent("Library/Application Support")
            self.fileURL = appSupport
                .appendingPathComponent("Octopus", isDirectory: true)
                .appendingPathComponent("data.json")
        }
    }

    public static func makeEncoder() -> JSONEncoder {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        encoder.dateEncodingStrategy = .iso8601
        return encoder
    }

    public static func makeDecoder() -> JSONDecoder {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return decoder
    }

    public func fileExists() -> Bool {
        FileManager.default.fileExists(atPath: fileURL.path)
    }

    public func load() throws -> OctopusDataSnapshot {
        let data = try Data(contentsOf: fileURL)
        return try Self.makeDecoder().decode(OctopusDataSnapshot.self, from: data)
    }

    public func save(_ snapshot: OctopusDataSnapshot) throws {
        let dir = fileURL.deletingLastPathComponent()
        try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        let data = try Self.makeEncoder().encode(snapshot)
        try data.write(to: fileURL, options: .atomic)
    }
}
