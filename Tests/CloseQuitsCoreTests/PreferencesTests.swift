import XCTest
@testable import CloseQuitsCore

final class PreferencesTests: XCTestCase {
    private let suite = "CloseQuitsTests"
    private var defaults: UserDefaults!

    override func setUp() {
        defaults = UserDefaults(suiteName: suite)
        defaults.removePersistentDomain(forName: suite)
    }

    override func tearDown() {
        defaults.removePersistentDomain(forName: suite)
    }

    func testDefaults() {
        let preferences = Preferences(defaults: defaults)
        XCTAssertTrue(preferences.isEnabled)
        XCTAssertTrue(preferences.excluded.isEmpty)
    }

    func testLoginItemSetUpIsRemembered() {
        XCTAssertFalse(Preferences(defaults: defaults).didSetUpLoginItem)
        Preferences(defaults: defaults).didSetUpLoginItem = true
        XCTAssertTrue(Preferences(defaults: defaults).didSetUpLoginItem)
    }

    func testEnabledPersists() {
        Preferences(defaults: defaults).isEnabled = false
        XCTAssertFalse(Preferences(defaults: defaults).isEnabled)
    }

    func testToggleExclusionAddsThenRemoves() {
        let preferences = Preferences(defaults: defaults)
        preferences.toggleExclusion(of: "com.example.app")
        XCTAssertEqual(preferences.excluded, ["com.example.app"])
        preferences.toggleExclusion(of: "com.example.app")
        XCTAssertTrue(preferences.excluded.isEmpty)
    }
}
