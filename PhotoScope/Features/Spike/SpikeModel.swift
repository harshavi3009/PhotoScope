import Foundation
import Observation
import Photos

/// Drives the Stage 0 spike screen: Photos access, item count, and the A-vs-B size test.
@MainActor
@Observable
final class SpikeModel {
    static let sampleSize = 20

    var access: PHAuthorizationStatus = PHPhotoLibrary.authorizationStatus(for: .readWrite)
    var itemCount: Int?
    var rows: [SpikeRow] = []
    var isMeasuring = false
    var progress = 0
    var lastSaved: SpikeSummary? = SpikeStore.load()

    var canRead: Bool { access == .authorized || access == .limited }

    var accessText: String {
        switch access {
        case .authorized: return "Full access"
        case .limited: return "Limited (only items you picked)"
        case .denied: return "Denied"
        case .restricted: return "Restricted"
        case .notDetermined: return "Not asked yet"
        @unknown default: return "Unknown"
        }
    }

    func requestAccess() async {
        access = await PHPhotoLibrary.requestAuthorization(for: .readWrite)
        refreshCount()
    }

    func refreshCount() {
        access = PHPhotoLibrary.authorizationStatus(for: .readWrite)
        itemCount = canRead ? PHAsset.fetchAssets(with: nil).count : nil
    }

    /// Measures the newest items with both methods, one at a time.
    func measure() async {
        guard canRead, !isMeasuring else { return }
        isMeasuring = true
        rows = []
        progress = 0
        defer { isMeasuring = false }

        let options = PHFetchOptions()
        options.sortDescriptors = [NSSortDescriptor(key: "creationDate", ascending: false)]
        options.fetchLimit = Self.sampleSize
        let fetch = PHAsset.fetchAssets(with: options)
        var assets: [PHAsset] = []
        fetch.enumerateObjects { asset, _, _ in assets.append(asset) }

        let clock = ContinuousClock()
        for (index, asset) in assets.enumerated() {
            let resources = PHAssetResource.assetResources(for: asset)

            let startB = clock.now
            let bytesB = SizeSpike.sizeB(of: resources)
            let secondsB = SizeSpike.seconds(clock.now - startB)

            let startA = clock.now
            let resultA = await SizeSpike.sizeA(of: resources)
            let secondsA = SizeSpike.seconds(clock.now - startA)

            let nsError = resultA.error.map { $0 as NSError }
            rows.append(SpikeRow(
                id: index + 1,
                kind: SizeSpike.kind(mediaType: asset.mediaType, subtypes: asset.mediaSubtypes),
                resourceCount: resources.count,
                bytesA: resultA.bytes,
                secondsA: secondsA,
                statusA: SpikeStatus.from(error: resultA.error),
                errorA: nsError.map { "\($0.domain) \($0.code)" },
                bytesB: bytesB,
                secondsB: secondsB
            ))
            progress = index + 1
        }

        let summary = SpikeSummary(measured: count(.measured),
                                   notOnDevice: count(.notOnDevice),
                                   failed: count(.failed),
                                   totalBytesA: rows.reduce(0) { $0 + $1.bytesA })
        try? SpikeStore.save(summary)
        lastSaved = SpikeStore.load()
    }

    func clearSaved() {
        SpikeStore.clear()
        lastSaved = nil
    }

    // MARK: Summary numbers

    func count(_ status: SpikeStatus) -> Int { rows.filter { $0.statusA == status }.count }
    var totalSecondsA: Double { rows.reduce(0) { $0 + $1.secondsA } }
    var totalSecondsB: Double { rows.reduce(0) { $0 + $1.secondsB } }
    var sameSizeCount: Int { rows.filter { $0.statusA == .measured && $0.bytesB == $0.bytesA }.count }
}
