import XCTest
@testable import CloseQuitsCore

final class QuitPolicyTests: XCTestCase {
    private func shouldQuit(
        _ bundleID: String? = "com.example.app",
        regular: Bool = true,
        excluded: Set<String> = [],
        windows: [String]? = []
    ) -> Bool {
        QuitPolicy.shouldQuit(bundleID: bundleID, isRegularApp: regular,
                              excluded: excluded, windowSubroles: windows)
    }

    func testQuitsWhenNoWindowsRemain() {
        XCTAssertTrue(shouldQuit())
    }

    func testKeepsAppWithStandardWindow() {
        XCTAssertFalse(shouldQuit(windows: ["AXStandardWindow"]))
    }

    func testKeepsAppWithDialog() {
        XCTAssertFalse(shouldQuit(windows: ["AXDialog"]))
    }

    func testIgnoresFloatingPanels() {
        XCTAssertTrue(shouldQuit(windows: ["AXFloatingWindow"]))
    }

    func testKeepsAppWhenWindowsCannotBeRead() {
        XCTAssertFalse(shouldQuit(windows: nil))
    }

    func testKeepsExcludedApp() {
        XCTAssertFalse(shouldQuit(excluded: ["com.example.app"]))
    }

    func testKeepsFinder() {
        XCTAssertFalse(shouldQuit("com.apple.finder"))
    }

    func testKeepsBackgroundApp() {
        XCTAssertFalse(shouldQuit(regular: false))
    }

    func testKeepsAppWithoutBundleID() {
        XCTAssertFalse(shouldQuit(nil))
    }
}
