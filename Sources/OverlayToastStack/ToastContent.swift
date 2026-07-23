import SwiftUI
import Foundation

/// Horizontal placement of a toast within its anchor edge.
///
/// `.center` reproduces the classic full-width banner. `.leading` / `.trailing` pin the toast to the
/// corresponding screen edge and are intended to be paired with an explicit `maxWidth` so the toast
/// reads as a compact corner notification rather than a stretched banner.
public enum ToastHorizontalAlignment: Sendable {
    case leading
    case center
    case trailing
}

/// A container for views to be displayed in the toast
public struct ToastContent: @unchecked Sendable, Identifiable {
    public let id = UUID()
    public let view: AnyView
    public let backgroundView: AnyView?
    public let duration: TimeInterval
    public let anchor: VerticalEdge

    /// Horizontal placement within the anchor edge. Defaults to `.center` (full-width banner).
    public let horizontalAlignment: ToastHorizontalAlignment

    /// Optional width cap. When `nil` the toast spans the usable width (screen minus side margins);
    /// when set, the window is sized to this width (clamped to the usable width) so a `.leading` /
    /// `.trailing` toast becomes a compact corner notification.
    public let maxWidth: CGFloat?

    public init<V: View, B: View>(
        view: V,
        duration: TimeInterval = 5.0,
        anchor: VerticalEdge = .bottom,
        horizontalAlignment: ToastHorizontalAlignment = .center,
        maxWidth: CGFloat? = nil,
        backgroundView: B? = nil
    ) {
        self.view = AnyView(view)
        self.backgroundView = backgroundView != nil ? AnyView(backgroundView!) : nil
        self.duration = duration
        self.anchor = anchor
        self.horizontalAlignment = horizontalAlignment
        self.maxWidth = maxWidth
    }

    public init<V: View>(
        view: V,
        duration: TimeInterval = 5.0,
        anchor: VerticalEdge = .bottom,
        horizontalAlignment: ToastHorizontalAlignment = .center,
        maxWidth: CGFloat? = nil
    ) {
        self.view = AnyView(view)
        self.backgroundView = nil
        self.duration = duration
        self.anchor = anchor
        self.horizontalAlignment = horizontalAlignment
        self.maxWidth = maxWidth
    }
}
