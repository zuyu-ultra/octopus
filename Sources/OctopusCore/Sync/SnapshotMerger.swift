import Foundation

public enum SnapshotMerger {
    /// Conflict-free record-level merge using `updatedAt` (Last-Write-Wins) and `deletedAt` tombstones.
    public static func merge(
        local: OctopusDataSnapshot,
        remote: OctopusDataSnapshot
    ) -> OctopusDataSnapshot {
        var mergedById: [UUID: Subscription] = [:]

        for sub in local.subscriptions {
            mergedById[sub.id] = sub
        }

        for remoteSub in remote.subscriptions {
            if let localSub = mergedById[remoteSub.id] {
                if remoteSub.updatedAt > localSub.updatedAt {
                    mergedById[remoteSub.id] = remoteSub
                } else if remoteSub.updatedAt == localSub.updatedAt {
                    // Tie-breaker: prefer tombstone so deletions do not resurrect across devices.
                    if remoteSub.isDeleted && !localSub.isDeleted {
                        mergedById[remoteSub.id] = remoteSub
                    }
                }
            } else {
                mergedById[remoteSub.id] = remoteSub
            }
        }

        let mergedSubs = mergedById.values.sorted {
            if $0.createdAt != $1.createdAt {
                return $0.createdAt < $1.createdAt
            }
            return $0.id.uuidString < $1.id.uuidString
        }

        let mergedSettings = remote.settings.updatedAt > local.settings.updatedAt
            ? remote.settings
            : local.settings

        return OctopusDataSnapshot(
            schemaVersion: max(local.schemaVersion, remote.schemaVersion),
            subscriptions: mergedSubs,
            settings: mergedSettings,
            exportedAt: Date()
        )
    }
}
