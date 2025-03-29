// The Swift Programming Language
// https://docs.swift.org/swift-book
import SwiftUI

/// View that displays a single toast notification
struct SingleToastContainerView: View {
    /// The toast content to display
    let toast: ToastContent
    
    /// Action to execute when dismissing the toast
    let dismissAction: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            toast.view
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                .layoutPriority(1)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 16)
        .background {
            if let customBackground = toast.backgroundView {
                customBackground
            } else {
                ToastBackground()
            }
        }
        .cornerRadius(12)
        .contentShape(Rectangle()) // Make the entire view tappable
        .onTapGesture {
            dismissAction()
        }
    }
}

#if DEBUG
struct SingleToastView_Previews: PreviewProvider {
    static var previews: some View {
        SingleToastContainerView(
            toast: ToastContent(
                view: Text("Hello, World!"),
                duration: 3.0,
                anchor: .bottom
            ),
            dismissAction: {}
        )
        .previewLayout(.sizeThatFits)
        .padding()
        
        // Dark mode preview
        SingleToastContainerView(
            toast: ToastContent(
                view: Text("Hello, World!"),
                duration: 3.0,
                anchor: .bottom
            ),
            dismissAction: {}
        )
        .previewLayout(.sizeThatFits)
        .padding()
        .preferredColorScheme(.dark)
    }
}
#endif
