import Cocoa

/// Reports the owning process whenever a window's red close button is clicked.
final class CloseButtonMonitor {
    private var monitor: Any?
    private var pressed: Accessibility.CloseButton?
    private let onClick: (Accessibility.CloseButton) -> Void

    init(onClick: @escaping (Accessibility.CloseButton) -> Void) {
        self.onClick = onClick
    }

    func start() {
        monitor = NSEvent.addGlobalMonitorForEvents(matching: [.leftMouseDown, .leftMouseUp]) { [weak self] event in
            self?.handle(event)
        }
    }

    deinit {
        if let monitor { NSEvent.removeMonitor(monitor) }
    }

    private func handle(_ event: NSEvent) {
        guard Accessibility.isTrusted, let point = Accessibility.pointerLocation else { return }
        if event.type == .leftMouseDown {
            // Look now: the button may be gone by the time the mouse is released.
            pressed = Accessibility.closeButton(at: point)
        } else if let button = pressed {
            pressed = nil
            // Dragging off the button before releasing cancels the click.
            if button.frame.contains(point) { onClick(button) }
        }
    }
}
