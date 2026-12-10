import ApplicationServices
import Cocoa
import CloseQuitsCore

/// Thin wrappers around the macOS Accessibility API.
enum Accessibility {
    struct CloseButton {
        let pid: pid_t
        /// In screen coordinates with a top-left origin.
        let frame: CGRect
        /// True if the app's Accessibility info can't be relied on, so check the screen instead.
        var usesWindowList = false
    }

    static var isTrusted: Bool { AXIsProcessTrusted() }

    static func requestAccess() {
        let key = kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String
        _ = AXIsProcessTrustedWithOptions([key: true] as CFDictionary)
    }

    /// Stops an unresponsive app from stalling CloseQuits.
    static func limitMessagingTimeout() {
        AXUIElementSetMessagingTimeout(AXUIElementCreateSystemWide(), 0.5)
    }

    static var pointerLocation: CGPoint? { CGEvent(source: nil)?.location }

    static func closeButton(at point: CGPoint) -> CloseButton? {
        // Record this first: Accessibility calls can be slow enough for the window to start closing.
        let onScreen = WindowList.all()
        var found: AXUIElement?
        let error = AXUIElementCopyElementAtPosition(
            AXUIElementCreateSystemWide(), Float(point.x), Float(point.y), &found)
        guard error == .success, let element = found else { return nil }
        var pid: pid_t = 0
        guard AXUIElementGetPid(element, &pid) == .success else { return nil }

        if string(element, kAXSubroleAttribute) == kAXCloseButtonSubrole as String, let frame = frame(of: element) {
            return CloseButton(pid: pid, frame: frame)
        }
        // Some apps don't return the button itself, so check where their windows' close buttons are.
        let app = AXUIElementCreateApplication(pid)
        var windows = value(app, kAXWindowsAttribute) as? [AXUIElement] ?? []
        if let focused = child(app, kAXFocusedWindowAttribute) { windows.append(focused) }
        if let containing = child(element, kAXWindowAttribute) { windows.append(containing) }

        // These apps can go on listing a window after closing it, so verify against the screen.
        guard let clicked = onScreen.first(where: { $0.pid == pid && $0.frame.contains(point) })
        else { return nil }
        let buttonFrames = windows.compactMap { child($0, kAXCloseButtonAttribute).flatMap(frame(of:)) }
        let expected = WindowGeometry.closeButtonArea(of: clicked.frame)
        guard let frame = (buttonFrames + [expected]).first(where: { $0.contains(point) }) else { return nil }
        return CloseButton(pid: pid, frame: frame, usesWindowList: true)
    }

    private static func child(_ element: AXUIElement, _ attribute: String) -> AXUIElement? {
        guard let result = value(element, attribute), CFGetTypeID(result) == AXUIElementGetTypeID() else { return nil }
        return (result as! AXUIElement)
    }

    /// Subroles of an app's windows, or `nil` if the app couldn't be queried.
    static func windowSubroles(pid: pid_t) -> [String]? {
        guard let windows = value(AXUIElementCreateApplication(pid), kAXWindowsAttribute) as? [AXUIElement]
        else { return nil }
        return windows.map { string($0, kAXSubroleAttribute) ?? "" }
    }

    private static func value(_ element: AXUIElement, _ attribute: String) -> CFTypeRef? {
        var result: CFTypeRef?
        guard AXUIElementCopyAttributeValue(element, attribute as CFString, &result) == .success else { return nil }
        return result
    }

    private static func string(_ element: AXUIElement, _ attribute: String) -> String? {
        value(element, attribute) as? String
    }

    private static func frame(of element: AXUIElement) -> CGRect? {
        guard let position = value(element, kAXPositionAttribute),
              let size = value(element, kAXSizeAttribute) else { return nil }
        var origin = CGPoint.zero
        var extent = CGSize.zero
        guard AXValueGetValue(position as! AXValue, .cgPoint, &origin),
              AXValueGetValue(size as! AXValue, .cgSize, &extent) else { return nil }
        return CGRect(origin: origin, size: extent)
    }
}
