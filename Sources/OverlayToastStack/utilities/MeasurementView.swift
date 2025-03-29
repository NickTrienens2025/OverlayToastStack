// The Swift Programming Language
// https://docs.swift.org/swift-book
import SwiftUI

/// A view used for measuring the actual size of toast content
@MainActor
struct MeasurementView: View {
    /// The toast content being measured
    let toast: ToastContent
    
    /// Maximum width constraint for the view
    let maxWidth: CGFloat
    
    /// Callback for when the size changes
    let onSizeChange: @Sendable (CGSize) -> Void
    
    var body: some View {
        SingleToastContainerView(
            toast: toast,
            dismissAction: {}
        )
        .fixedSize(horizontal: false, vertical: true)
        .frame(width: maxWidth, alignment: .center)
        .readSize { size in
            onSizeChange(size)
        }
    }
}

#if DEBUG
struct MeasurementView_Previews: PreviewProvider {
    static var previews: some View {
        MeasurementView(
            toast: ToastContent(
                view: Text("Hello, World!"),
                duration: 3.0,
                anchor: .bottom
            ),
            maxWidth: 350,
            onSizeChange: { _ in }
        )
        .previewLayout(.sizeThatFits)
        .padding()
    }
}
#endif
