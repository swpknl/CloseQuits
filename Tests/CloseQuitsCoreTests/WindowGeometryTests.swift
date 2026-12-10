import XCTest
@testable import CloseQuitsCore

final class WindowGeometryTests: XCTestCase {
    private let area = WindowGeometry.closeButtonArea(of: CGRect(x: 100, y: 200, width: 800, height: 600))

    func testIncludesStandardButtonPositions() {
        XCTAssertTrue(area.contains(CGPoint(x: 114, y: 214)))
        XCTAssertTrue(area.contains(CGPoint(x: 126, y: 226)))
    }

    func testExcludesMinimizeButton() {
        XCTAssertFalse(area.contains(CGPoint(x: 136, y: 214)))
    }

    func testExcludesWindowContent() {
        XCTAssertFalse(area.contains(CGPoint(x: 500, y: 500)))
    }
}
