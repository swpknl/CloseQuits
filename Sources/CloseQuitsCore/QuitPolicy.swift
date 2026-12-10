/// The rules for deciding whether an app should be quit. Free of system calls so it can be tested.
public enum QuitPolicy {
    /// Apps that are expected to keep running with no windows.
    public static let alwaysExcluded: Set<String> = ["com.apple.finder"]

    /// Window subroles that mean the app is still in use.
    public static let blockingSubroles: Set<String> = ["AXStandardWindow", "AXDialog"]

    /// - Parameters:
    ///   - bundleID: The app's bundle identifier.
    ///   - isRegularApp: Whether the app appears in the Dock.
    ///   - excluded: Bundle identifiers the user has chosen to keep running.
    ///   - windowSubroles: Subroles of the app's remaining windows, or `nil` if they couldn't be read.
    public static func shouldQuit(
        bundleID: String?,
        isRegularApp: Bool,
        excluded: Set<String>,
        windowSubroles: [String]?
    ) -> Bool {
        guard isRegularApp,
              let bundleID,
              !alwaysExcluded.contains(bundleID),
              !excluded.contains(bundleID),
              // When in doubt, leave the app running.
              let windowSubroles
        else { return false }
        return !windowSubroles.contains(where: blockingSubroles.contains)
    }
}
