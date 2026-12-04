import Photos
import XCTest
@testable import PhotoScope

final class SizeSpikeTests: XCTestCase {
    func testNoErrorMeansMeasured() {
        XCTAssertEqual(SpikeStatus.from(error: nil), .measured)
    }

    func testNetworkRequiredMeansNotOnDevice() {
        let error = NSError(domain: PHPhotosErrorDomain,
                            code: PHPhotosError.Code.networkAccessRequired.rawValue)
        XCTAssertEqual(SpikeStatus.from(error: error), .notOnDevice)
    }

    func testOtherErrorMeansFailed() {
        let error = NSError(domain: "SomeOtherDomain", code: 1)
        XCTAssertEqual(SpikeStatus.from(error: error), .failed)
    }

    func testKindLabels() {
        XCTAssertEqual(SizeSpike.kind(mediaType: .image, subtypes: []), "Photo")
        XCTAssertEqual(SizeSpike.kind(mediaType: .image, subtypes: .photoLive), "Live Photo")
        XCTAssertEqual(SizeSpike.kind(mediaType: .image, subtypes: .photoScreenshot), "Screenshot")
        XCTAssertEqual(SizeSpike.kind(mediaType: .video, subtypes: []), "Video")
        XCTAssertEqual(SizeSpike.kind(mediaType: .video, subtypes: .videoScreenRecording), "Screen recording")
    }

    func testSummarySavesLoadsAndClears() throws {
        let summary = SpikeSummary(measured: 17, notOnDevice: 2, failed: 1, totalBytesA: 123_456_789)
        try SpikeStore.save(summary)
        XCTAssertEqual(SpikeStore.load(), summary)

        let values = try SpikeStore.fileURL.resourceValues(forKeys: [.isExcludedFromBackupKey])
        XCTAssertEqual(values.isExcludedFromBackup, true)

        SpikeStore.clear()
        XCTAssertNil(SpikeStore.load())
    }

    func testSecondsConversion() {
        XCTAssertEqual(SizeSpike.seconds(.milliseconds(1500)), 1.5, accuracy: 0.0001)
    }
}
