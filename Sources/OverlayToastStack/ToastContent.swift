import SwiftUI
import Foundation

/// A container for views to be displayed in the toast
public struct ToastContent: @unchecked Sendable, Identifiable {
    public let id = UUID()
    public let view: AnyView
    public let backgroundView: AnyView?
    public let duration: TimeInterval
    public let anchor: VerticalEdge
    
    public init<V: View, B: View>(
        view: V, 
        duration: TimeInterval = 5.0, 
        anchor: VerticalEdge = .bottom,
        backgroundView: B? = nil
    ) {
        self.view = AnyView(view)
        self.backgroundView = backgroundView != nil ? AnyView(backgroundView!) : nil
        self.duration = duration
        self.anchor = anchor
    }
    
    public init<V: View>(
        view: V, 
        duration: TimeInterval = 5.0, 
        anchor: VerticalEdge = .bottom
    ) {
        self.view = AnyView(view)
        self.backgroundView = nil
        self.duration = duration
        self.anchor = anchor
    }
} 
