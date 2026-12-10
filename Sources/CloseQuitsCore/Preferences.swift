import Foundation

/// User settings, persisted in `UserDefaults`.
public final class Preferences {
    private enum Key {
        static let enabled = "enabled"
        static let excluded = "excluded"
    }

    private let defaults: UserDefaults

    public init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    public var isEnabled: Bool {
        get { defaults.object(forKey: Key.enabled) as? Bool ?? true }
        set { defaults.set(newValue, forKey: Key.enabled) }
    }

    public var excluded: Set<String> {
        get { Set(defaults.stringArray(forKey: Key.excluded) ?? []) }
        set { defaults.set(newValue.sorted(), forKey: Key.excluded) }
    }

    public func toggleExclusion(of bundleID: String) {
        excluded.formSymmetricDifference([bundleID])
    }
}
