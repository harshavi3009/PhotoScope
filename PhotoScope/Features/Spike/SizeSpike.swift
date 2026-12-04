import Foundation
import Photos

// Stage 0 spike (throwaway): compares two ways of measuring an asset's size.
//   A = stream the bytes with PHAssetResourceManager (documented, slow for big videos)
//   B = read the "fileSize" key on PHAssetResource (undocumented, fast)
// Results stay on screen only. Nothing is logged or saved (PRIVACY.md rules 6, 7).

enum SpikeStatus: String {
    case measured = "Measured"
    case notOnDevice = "Not on device"
    case failed = "Failed"

    /// Turns the error from a byte-streaming request into a status.
    static func from(error: Error?) -> SpikeStatus {
        guard let error else { return .measured }
        let nsError = error as NSError
        if nsError.domain == PHPhotosErrorDomain,
           nsError.code == PHPhotosError.Code.networkAccessRequired.rawValue {
            return .notOnDevice
        }
        return .failed
    }
}

struct SpikeRow: Identifiable {
    let id: Int               // position in the list; asset IDs are never shown
    let kind: String
    let resourceCount: Int
    let bytesA: Int64
    let secondsA: Double
    let statusA: SpikeStatus
    let errorA: String?       // error domain + code only, to learn what iCloud-only items return
    let bytesB: Int64?
    let secondsB: Double
}

enum SizeSpike {
    /// Plain-words label for an asset type.
    static func kind(mediaType: PHAssetMediaType, subtypes: PHAssetMediaSubtype) -> String {
        switch mediaType {
        case .image:
            if subtypes.contains(.photoScreenshot) { return "Screenshot" }
            if subtypes.contains(.photoLive) { return "Live Photo" }
            return "Photo"
        case .video:
            if subtypes.contains(.videoScreenRecording) { return "Screen recording" }
            return "Video"
        case .audio: return "Audio"
        default: return "Other"
        }
    }

    /// Method B: add up the undocumented "fileSize" value. nil if any resource lacks it.
    static func sizeB(of resources: [PHAssetResource]) -> Int64? {
        var total: Int64 = 0
        for resource in resources {
            guard let size = resource.value(forKey: "fileSize") as? NSNumber else { return nil }
            total += size.int64Value
        }
        return total
    }

    /// Method A: stream every resource's bytes (never from iCloud) and count them.
    static func sizeA(of resources: [PHAssetResource]) async -> (bytes: Int64, error: Error?) {
        var total: Int64 = 0
        for resource in resources {
            let result = await streamByteCount(of: resource)
            total += result.bytes
            if let error = result.error { return (total, error) }
        }
        return (total, nil)
    }

    private static func streamByteCount(of resource: PHAssetResource) async -> (bytes: Int64, error: Error?) {
        let options = PHAssetResourceRequestOptions()
        options.isNetworkAccessAllowed = false // PRIVACY.md rule 4: never download from iCloud
        let counter = ByteCounter()
        return await withCheckedContinuation { continuation in
            PHAssetResourceManager.default().requestData(
                for: resource,
                options: options,
                dataReceivedHandler: { chunk in counter.add(chunk.count) },
                completionHandler: { error in continuation.resume(returning: (counter.total, error)) }
            )
        }
    }

    static func seconds(_ duration: Duration) -> Double {
        let parts = duration.components
        return Double(parts.seconds) + Double(parts.attoseconds) / 1e18
    }
}

/// Thread-safe running byte total (PhotoKit delivers chunks on a background queue).
private final class ByteCounter: @unchecked Sendable {
    private let lock = NSLock()
    private var value: Int64 = 0
    func add(_ count: Int) { lock.lock(); value += Int64(count); lock.unlock() }
    var total: Int64 { lock.lock(); defer { lock.unlock() }; return value }
}
