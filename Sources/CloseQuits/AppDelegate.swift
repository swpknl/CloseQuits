import Cocoa
import CloseQuitsCore
import ServiceManagement

final class AppDelegate: NSObject, NSApplicationDelegate, NSMenuDelegate {
    /// Time given to an app to finish closing its window.
    private let closeDelay: TimeInterval = 0.7
    private let preferences = Preferences()
    private var statusItem: NSStatusItem?
    private var monitor: CloseButtonMonitor?

    func applicationDidFinishLaunching(_ notification: Notification) {
        let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        item.button?.image = NSImage(systemSymbolName: "xmark.circle.fill",
                                     accessibilityDescription: "CloseQuits")
        let menu = NSMenu()
        menu.delegate = self
        item.menu = menu
        statusItem = item

        enableLoginItemOnFirstLaunch()
        Accessibility.limitMessagingTimeout()
        if !Accessibility.isTrusted { Accessibility.requestAccess() }

        monitor = CloseButtonMonitor { [weak self] button in self?.closeButtonClicked(button) }
        monitor?.start()
    }

    private func enableLoginItemOnFirstLaunch() {
        // Only from an Applications folder, so a copy in Downloads or a build folder isn't registered.
        guard !preferences.didSetUpLoginItem,
              Bundle.main.bundlePath.contains("/Applications/")
        else { return }
        do {
            try SMAppService.mainApp.register()
            preferences.didSetUpLoginItem = true
        } catch {
            // Try again next launch; the menu item still works in the meantime.
            NSLog("Couldn't enable start at login: %@", error.localizedDescription)
        }
    }

    private func closeButtonClicked(_ button: Accessibility.CloseButton) {
        guard preferences.isEnabled else { return }
        DispatchQueue.main.asyncAfter(deadline: .now() + closeDelay) { [weak self] in
            self?.quitIfNoWindows(button)
        }
    }

    private func quitIfNoWindows(_ button: Accessibility.CloseButton) {
        let pid = button.pid
        guard preferences.isEnabled,
              pid != ProcessInfo.processInfo.processIdentifier,
              let app = NSRunningApplication(processIdentifier: pid)
        else { return }
        let windows = button.usesWindowList
            ? WindowList.windows(pid: pid).map { _ in "AXStandardWindow" }
            : Accessibility.windowSubroles(pid: pid)
        guard QuitPolicy.shouldQuit(
            bundleID: app.bundleIdentifier,
            isRegularApp: app.activationPolicy == .regular,
            excluded: preferences.excluded,
            windowSubroles: windows)
        else { return }
        // A normal quit, so apps can still ask to save changes.
        app.terminate()
    }

    // MARK: - Menu

    func menuNeedsUpdate(_ menu: NSMenu) {
        menu.removeAllItems()
        if !Accessibility.isTrusted {
            add(to: menu, "Grant Accessibility Access…", #selector(openAccessibilitySettings))
            menu.addItem(.separator())
        }
        add(to: menu, "Enabled", #selector(toggleEnabled)).state = preferences.isEnabled ? .on : .off

        let excluded = preferences.excluded
        let front = NSWorkspace.shared.frontmostApplication
        if let front, let id = front.bundleIdentifier, !QuitPolicy.alwaysExcluded.contains(id) {
            let item = add(to: menu, "Never Quit \(front.localizedName ?? id)", #selector(toggleExclusion(_:)))
            item.representedObject = id
            item.state = excluded.contains(id) ? .on : .off
        }
        if !excluded.isEmpty {
            let submenu = NSMenu()
            for id in excluded.sorted() {
                add(to: submenu, displayName(for: id), #selector(toggleExclusion(_:))).representedObject = id
            }
            let parent = menu.addItem(withTitle: "Excluded Apps (click to remove)", action: nil, keyEquivalent: "")
            parent.submenu = submenu
        }

        menu.addItem(.separator())
        add(to: menu, "Start at Login", #selector(toggleLoginItem)).state =
            SMAppService.mainApp.status == .enabled ? .on : .off
        add(to: menu, "About CloseQuits", #selector(showAbout))
        add(to: menu, "Quit CloseQuits", #selector(quit))
    }

    @discardableResult
    private func add(to menu: NSMenu, _ title: String, _ action: Selector) -> NSMenuItem {
        let item = menu.addItem(withTitle: title, action: action, keyEquivalent: "")
        item.target = self
        return item
    }

    private func displayName(for bundleID: String) -> String {
        guard let url = NSWorkspace.shared.urlForApplication(withBundleIdentifier: bundleID) else { return bundleID }
        return FileManager.default.displayName(atPath: url.path)
    }

    @objc private func toggleEnabled() { preferences.isEnabled.toggle() }

    @objc private func toggleExclusion(_ sender: NSMenuItem) {
        guard let id = sender.representedObject as? String else { return }
        preferences.toggleExclusion(of: id)
    }

    @objc private func toggleLoginItem() {
        do {
            if SMAppService.mainApp.status == .enabled {
                try SMAppService.mainApp.unregister()
            } else {
                try SMAppService.mainApp.register()
            }
        } catch {
            NSAlert(error: error).runModal()
        }
    }

    @objc private func openAccessibilitySettings() {
        let url = "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility"
        if let url = URL(string: url) { NSWorkspace.shared.open(url) }
    }

    @objc private func showAbout() {
        NSApp.activate(ignoringOtherApps: true)
        NSApp.orderFrontStandardAboutPanel(nil)
    }

    @objc private func quit() { NSApp.terminate(nil) }
}
