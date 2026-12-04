import XCTest
@testable import PhotoScope

final class AppConfigurationTests: XCTestCase {
    /// The bundle ID must never change (DECISIONS.md #11b): a new ID means
    /// a "new app" on the iPhone, another sideload slot, and lost scan data.
    func testBundleIdentifierIsFixed() {
        XCTAssertEqual(Bundle.main.bundleIdentifier, "com.photoscope.app")
    }
}
