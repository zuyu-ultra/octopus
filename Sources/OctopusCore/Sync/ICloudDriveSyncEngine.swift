import Foundation

public enum ICloudSyncResult: Sendable {
    case synced(snapshot: OctopusDataSnapshot, timestamp: Date, filePath: String)
    case unavailable(reason: String)
    case failed(reason: String)
}

/// Coordinates cross-Mac sync via iCloud Drive (`NSFileCoordinator`).
/// Automatically uses the app's Ubiquity Container if provisioned, or falls back to
/// `~/Library/Mobile Documents/com~apple~CloudDocs/Octopus/data.json` so personal signing works seamlessly.
public final class ICloudDriveSyncEngine: Sendable {
    private let customSyncFileURL: URL?

    public init(customSyncFileURL: URL? = nil) {
        self.customSyncFileURL = customSyncFileURL
    }

    public func resolveSyncFileURL() -> URL? {
        if let customSyncFileURL {
            return customSyncFileURL
        }

        // 1. Prefer app Ubiquity Container when iCloud entitlements are provisioned.
        if let containerURL = FileManager.default.url(forUbiquityContainerIdentifier: nil) {
            return containerURL
                .appendingPathComponent("Documents", isDirectory: true)
                .appendingPathComponent("data.json")
        }

        // 2. Fallback to standard macOS iCloud Drive folder (`CloudDocs`).
        let cloudDocs = FileManager.default.homeDirectoryForCurrentUser
            .appendingPathComponent("Library/Mobile Documents/com~apple~CloudDocs", isDirectory: true)
        if FileManager.default.fileExists(atPath: cloudDocs.path) {
            return cloudDocs
                .appendingPathComponent("Octopus", isDirectory: true)
                .appendingPathComponent("data.json")
        }

        return nil
    }

    public func sync(local: OctopusDataSnapshot) -> ICloudSyncResult {
        guard let targetURL = resolveSyncFileURL() else {
            return .unavailable(reason: "未检测到已登录的 iCloud Drive，数据已安全保存在本地")
        }

        do {
            let dir = targetURL.deletingLastPathComponent()
            try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)

            // Coordinated read of remote file (if it exists)
            let remoteSnapshot = try coordinatedRead(from: targetURL)
            let merged: OctopusDataSnapshot
            if let remoteSnapshot {
                merged = SnapshotMerger.merge(local: local, remote: remoteSnapshot)
            } else {
                merged = local
            }

            // Coordinated write of merged snapshot
            try coordinatedWrite(merged, to: targetURL)
            return .synced(snapshot: merged, timestamp: Date(), filePath: targetURL.path)
        } catch {
            return .failed(reason: "iCloud 同步失败：\(error.localizedDescription)")
        }
    }

    private func coordinatedRead(from url: URL) throws -> OctopusDataSnapshot? {
        guard FileManager.default.fileExists(atPath: url.path) else {
            return nil
        }

        var coordinatorError: NSError?
        var readResult: Result<OctopusDataSnapshot?, Error> = .success(nil)
        let coordinator = NSFileCoordinator(filePresenter: nil)

        coordinator.coordinate(readingItemAt: url, options: [], error: &coordinatorError) { coordinatedURL in
            do {
                let data = try Data(contentsOf: coordinatedURL)
                let decoded = try LocalPersistence.makeDecoder().decode(OctopusDataSnapshot.self, from: data)
                readResult = .success(decoded)
            } catch {
                readResult = .failure(error)
            }
        }

        if let coordinatorError {
            throw coordinatorError
        }
        return try readResult.get()
    }

    private func coordinatedWrite(_ snapshot: OctopusDataSnapshot, to url: URL) throws {
        let data = try LocalPersistence.makeEncoder().encode(snapshot)
        var coordinatorError: NSError?
        var writeError: Error?
        let coordinator = NSFileCoordinator(filePresenter: nil)

        coordinator.coordinate(writingItemAt: url, options: .forReplacing, error: &coordinatorError) { coordinatedURL in
            do {
                try data.write(to: coordinatedURL, options: .atomic)
            } catch {
                writeError = error
            }
        }

        if let coordinatorError {
            throw coordinatorError
        }
        if let writeError {
            throw writeError
        }
    }
}
