import Cocoa

/// The window server's view of what's on screen. Needs no extra permission.
enum WindowList {
    struct Window {
        let pid: pid_t
        /// In screen coordinates with a top-left origin.
        let frame: CGRect
    }

    static func windows(pid: pid_t) -> [Window] {
        all().filter { $0.pid == pid }
    }

    /// Every app's normal on-screen windows, frontmost first.
    static func all() -> [Window] {
        let options: CGWindowListOption = [.optionOnScreenOnly, .excludeDesktopElements]
        let list = CGWindowListCopyWindowInfo(options, kCGNullWindowID) as? [[String: Any]] ?? []
        return list.compactMap { info in
            guard let pid = info[kCGWindowOwnerPID as String] as? pid_t,
                  info[kCGWindowLayer as String] as? Int == 0,
                  let bounds = info[kCGWindowBounds as String] as? NSDictionary,
                  let frame = CGRect(dictionaryRepresentation: bounds),
                  // Skip tiny helper windows.
                  frame.width > 100, frame.height > 100
            else { return nil }
            return Window(pid: pid, frame: frame)
        }
    }
}
