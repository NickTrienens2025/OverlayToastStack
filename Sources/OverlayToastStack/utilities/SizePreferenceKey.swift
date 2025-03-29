// The Swift Programming Language
// https://docs.swift.org/swift-book
import SwiftUI

/// A preference key for capturing the size of a view
@preconcurrency
@MainActor
struct SizePreferenceKey: @preconcurrency PreferenceKey {
    static var defaultValue: CGSize = .zero
    
    static func reduce(value: inout CGSize, nextValue: () -> CGSize) {
        value = nextValue()
    }
}

/// Extensions for measuring view sizes
extension View {
    /// Reads the size of a view and reports changes through a callback
    /// - Parameter onChange: Closure called when the view size changes
    /// - Returns: A modified view that reports its size
    func readSize(onChange: @Sendable @escaping (CGSize) -> Void) -> some View {
        background(
            GeometryReader { geometryProxy in
                Color.clear
                    .preference(key: SizePreferenceKey.self, value: geometryProxy.size)
                    .onPreferenceChange(SizePreferenceKey.self, perform: onChange)
            }
        )
    }
    
    /// Prints the size of a view to the console for debugging
    /// - Parameter prefix: Optional text to include in the debug print
    /// - Returns: A modified view that prints its size when changed
    func debugSize(_ prefix: String = "") -> some View {
        readSize { size in
            print("\(prefix) size: \(size)")
        }
    }
}
