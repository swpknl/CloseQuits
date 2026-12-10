import CoreGraphics

public enum WindowGeometry {
    /// Where the red button sits in a window, for apps that don't report it to Accessibility.
    /// Uses screen coordinates with a top-left origin.
    public static func closeButtonArea(of window: CGRect) -> CGRect {
        CGRect(x: window.minX + 8, y: window.minY + 8, width: 22, height: 24)
    }
}
