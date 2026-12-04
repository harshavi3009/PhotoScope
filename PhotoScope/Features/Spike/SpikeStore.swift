import Foundation

/// Summary of the last spike run. Only counts and byte totals (allowed by PRIVACY.md).
struct SpikeSummary: Codable, Equatable {
    var measured: Int
    var notOnDevice: Int
    var failed: Int
    var totalBytesA: Int64
}

/// Saves the last summary so we can check that app data survives a re-sign (Stage 0).
/// Same storage rules as the future ScanCache: Application Support, complete file
/// protection, excluded from backup.
enum SpikeStore {
    static var fileURL: URL {
        URL.applicationSupportDirectory.appending(path: "spike-summary.json")
    }

    static func save(_ summary: SpikeSummary) throws {
        try FileManager.default.createDirectory(at: URL.applicationSupportDirectory,
                                                withIntermediateDirectories: true)
        try JSONEncoder().encode(summary).write(to: fileURL, options: [.atomic, .completeFileProtection])
        var url = fileURL
        var values = URLResourceValues()
        values.isExcludedFromBackup = true
        try url.setResourceValues(values)
    }

    static func load() -> SpikeSummary? {
        guard let data = try? Data(contentsOf: fileURL) else { return nil }
        return try? JSONDecoder().decode(SpikeSummary.self, from: data)
    }

    static func clear() {
        try? FileManager.default.removeItem(at: fileURL)
    }
}
