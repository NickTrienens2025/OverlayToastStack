import UIKit
import SwiftUI

/// Hosting controller for a single toast window.
///
/// A toast window is positioned once for the orientation it was created in; it does not re-solve its
/// on-screen position when the interface rotates. Rather than attempt cross-orientation window math,
/// a toast dismisses itself as soon as its interface begins rotating. Toasts are short-lived, so this
/// avoids the mislaid — and, for wrapping text, collapsed — layout that would otherwise appear after a
/// rotation, at the cost of a toast that happened to be visible mid-rotation being dropped.
final class ToastHostingController<Content: View>: UIHostingController<Content> {

    /// Invoked when the interface is about to rotate.
    var onInterfaceRotation: (() -> Void)?

    override func viewWillTransition(to size: CGSize, with coordinator: UIViewControllerTransitionCoordinator) {
        super.viewWillTransition(to: size, with: coordinator)
        onInterfaceRotation?()
    }
}
