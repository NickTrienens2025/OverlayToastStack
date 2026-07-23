// The Swift Programming Language
// https://docs.swift.org/swift-book
import UIKit
import SwiftUI
import Foundation

@preconcurrency
@MainActor
public class OverlayToastStack: ObservableObject {
    
    // Dictionary to store windows for each toast
    private var toastWindows: [UUID: UIWindow] = [:]
    
    // Configurable settings
    public var toastSpacing: CGFloat = 16
    public var edgeInset: CGFloat = 50
    
    // Animation provider
    public var animator: ToastAnimator
    
    @Published var toasts: [ToastContent] = []
    
    /// Initialize with a custom animator
    /// - Parameter animator: The animator to use for toast animations
    public init(animator: ToastAnimator = ToastAnimations()) {
        self.animator = animator
    }
    
    @MainActor
    private func createWindowForToast(_ toast: ToastContent) -> UIWindow? {
        let windowScene = UIApplication.shared.connectedScenes
            .filter { $0.activationState == .foregroundActive }
            .compactMap { $0 as? UIWindowScene }
            .first
        
        guard let windowScene = windowScene else { return nil }
        
        let window = UIWindow(windowScene: windowScene)
        window.backgroundColor = .clear // .red.withAlphaComponent(0.3) // Semi-transparent red for debugging
        window.isUserInteractionEnabled = true
        window.windowLevel = .alert + 1
        
        // Width the toast is allowed to occupy: the usable width by default, or the caller's cap
        // (clamped to the usable width) for a compact corner toast.
        let usableWidth = UIScreen.main.bounds.width - 48
        let effectiveWidth = min(toast.maxWidth ?? usableWidth, usableWidth)

        // Create a SwiftUI view with accurate sizing using background GeometryReader
        let measurementView = UIHostingController(
            rootView: MeasurementView(
                toast: toast,
                maxWidth: effectiveWidth,
                onSizeChange: { size in
                    // Update window size in the next run loop
                    DispatchQueue.main.async {
                        let finalSize = CGSize(
                            width: min(effectiveWidth, size.width),
                            height: size.height
                        )
                        self.animator.animateWindowResize(
                            window: window,
                            to: finalSize,
                            anchor: toast.anchor,
                            edgeInset: self.edgeInset,
                            completion: nil
                        )
                    }
                }
            )
        )
        
        measurementView.view.backgroundColor = .clear
        
        // Disable auto resizing masks
        measurementView.view.translatesAutoresizingMaskIntoConstraints = false
        measurementView.sizingOptions = [.intrinsicContentSize]
        
        // Create a hosting controller with the toast view.
        //
        // Pin an explicit width matching the window: the container uses `.frame(maxWidth: .infinity)`,
        // whose *intrinsic* width is undefined, so a layout pass without a width to anchor to (e.g. the
        // one a rotation triggers) can otherwise collapse wrapping text into a 1-character-wide sliver.
        //
        // Toast windows are not re-solved for a new orientation; instead the controller dismisses all
        // toasts when the interface begins rotating (see ToastHostingController).
        let hostingController = ToastHostingController(
            rootView:
                SingleToastContainerView(
                    toast: toast,
                    dismissAction: { [weak self] in
                        self?.dismiss(toast: toast)
                    }
                )
                .frame(width: effectiveWidth)
                .ignoresSafeArea(.all)
        )
        hostingController.onInterfaceRotation = { [weak self] in
            self?.dismissAll()
        }

        hostingController.view.backgroundColor = .clear
        hostingController.view.translatesAutoresizingMaskIntoConstraints = false
        hostingController.sizingOptions = [.intrinsicContentSize]

        window.rootViewController = hostingController
        
        // Position the window based on the toast anchor before making it visible
        positionWindow(window, for: toast, with: hostingController)
        
        // Apply initial transform for animation
        hostingController.view.transform = animator.initialAppearTransform()
        hostingController.view.alpha = 0
        
        window.makeKeyAndVisible()
        
        // Animate appearance
        animator.animateAppearance(of: hostingController.view, completion: nil)
        
        return window
    }
    
    @MainActor
    private func positionWindow(_ window: UIWindow, for toast: ToastContent, with controller: UIHostingController<some View>) {
        // Get screen dimensions
        let screenBounds = UIScreen.main.bounds
        let usableWidth = screenBounds.width - 48 // 24 points margin on each side
        // Honor an explicit width cap (compact corner toast), clamped to the usable width.
        let windowWidth = min(toast.maxWidth ?? usableWidth, usableWidth)

        // Use intrinsicContentSize for more accurate measurement
        controller.view.invalidateIntrinsicContentSize()

        // For SwiftUI views, we need to first set a reasonable frame to get accurate sizing
        let tempSize = CGSize(width: windowWidth, height: UIView.layoutFittingExpandedSize.height)
        controller.view.frame = CGRect(origin: .zero, size: tempSize)

        // Now get the fitting size
        let fittingSize = controller.view.systemLayoutSizeFitting(
            CGSize(width: windowWidth, height: UIView.layoutFittingExpandedSize.height),
            withHorizontalFittingPriority: .required,
            verticalFittingPriority: .fittingSizeLevel
        )

        // Horizontal origin based on the requested alignment. Centered toasts keep the classic layout;
        // leading/trailing pin the (capped-width) window to the corresponding screen edge.
        let horizontalInset: CGFloat = 16
        let originX: CGFloat
        switch toast.horizontalAlignment {
        case .leading:
            originX = horizontalInset
        case .center:
            originX = (screenBounds.width - windowWidth) / 2
        case .trailing:
            originX = screenBounds.width - windowWidth - horizontalInset
        }

        // Create a frame with the fitting size
        let windowFrame = CGRect(
            x: originX,
            y: 0, // Will be set based on anchor
            width: windowWidth,
            height: fittingSize.height
        )
        
        // Position vertically based on anchor
        var finalFrame = windowFrame
        
        if toast.anchor == .top {
            finalFrame.origin.y = edgeInset // Use configurable edge inset
            
            // Adjust for any existing top toasts
            let topToasts = toasts.filter { $0.anchor == .top && $0.id != toast.id }
            let totalTopHeight = topToasts.reduce(0) { height, existingToast in
                guard let window = toastWindows[existingToast.id] else { return height }
                return height + window.frame.height + toastSpacing // Use configurable spacing
            }
            
            finalFrame.origin.y += totalTopHeight
        } else {
            // Bottom anchor
            finalFrame.origin.y = screenBounds.height - finalFrame.height - edgeInset // Use configurable edge inset
            
            // Adjust for any existing bottom toasts
            let bottomToasts = toasts.filter { $0.anchor == .bottom && $0.id != toast.id }
            let totalBottomHeight = bottomToasts.reduce(0) { height, existingToast in
                guard let window = toastWindows[existingToast.id] else { return height }
                return height + window.frame.height + toastSpacing // Use configurable spacing
            }
            
            finalFrame.origin.y -= totalBottomHeight
        }
        
        // Apply final frame
        window.frame = finalFrame
    }
    
    @MainActor
    private func reposToasts() {
        // Group toasts by anchor
        let topToasts = toasts.filter { $0.anchor == .top }
        let bottomToasts = toasts.filter { $0.anchor == .bottom }.reversed()
        
        // Reposition top toasts
        var currentTopY: CGFloat = edgeInset // Use configurable edge inset
        for toast in topToasts {
            guard let window = toastWindows[toast.id] else { continue }
            var frame = window.frame
            frame.origin.y = currentTopY
            window.frame = frame
            currentTopY += frame.height + toastSpacing // Use configurable spacing
        }
        
        // Reposition bottom toasts
        var currentBottomY = UIScreen.main.bounds.height - edgeInset // Use configurable edge inset
        for toast in bottomToasts.reversed() {
            guard let window = toastWindows[toast.id] else { continue }
            var frame = window.frame
            frame.origin.y = currentBottomY - frame.height
            window.frame = frame
            currentBottomY -= frame.height + toastSpacing // Use configurable spacing
        }
    }
    
    @MainActor
    private func dismiss(toast: ToastContent) {
        // Animate the window out
        if let window = toastWindows[toast.id] {
            // Use the animator to perform disappearance animation
            animator.animateDisappearance(
                of: window.rootViewController?.view ?? window,
                for: toast.anchor,
                delay: 0,
                completion: { _ in
                    window.isHidden = true
                    self.toastWindows.removeValue(forKey: toast.id)
                }
            )
        }
        
        // Remove from array
        withAnimation {
            toasts.removeAll { $0.id == toast.id }
        }
        
        // Reposition remaining toasts with animation
        animator.animateRepositioning {
            self.reposToasts()
        }
    }
    
    // MARK: - Public API
    
    /// Presents a toast with the given content
    /// @MainActor
    private func present<V: View>(
        view: V,
        duration: TimeInterval = 6.0,
        anchor: VerticalEdge = .bottom,
        horizontalAlignment: ToastHorizontalAlignment = .center,
        maxWidth: CGFloat? = nil
    ) {
        let toast = ToastContent(
            view: view,
            duration: duration,
            anchor: anchor,
            horizontalAlignment: horizontalAlignment,
            maxWidth: maxWidth
        )

        // Create window for this toast
        guard let window = createWindowForToast(toast) else { return }
        
        // Store window
        toastWindows[toast.id] = window
        
        // Add to toasts array
        withAnimation {
            toasts.append(toast)
        }
        
        // Auto dismiss after duration
        Task { @MainActor in
            try? await Task.sleep(for: .seconds(toast.duration))
            if toasts.contains(where: { $0.id == toast.id }) {
                dismiss(toast: toast)
            }
        }
    }
    
    /// Presents a toast with the given content and custom background
    /// @MainActor
    private func present<V: View, B: View>(
        view: V,
        duration: TimeInterval = 6.0,
        anchor: VerticalEdge = .bottom,
        horizontalAlignment: ToastHorizontalAlignment = .center,
        maxWidth: CGFloat? = nil,
        backgroundView: B
    ) {
        let toast = ToastContent(
            view: view,
            duration: duration,
            anchor: anchor,
            horizontalAlignment: horizontalAlignment,
            maxWidth: maxWidth,
            backgroundView: backgroundView
        )

        // Create window for this toast
        guard let window = createWindowForToast(toast) else { return }
        
        // Store window
        toastWindows[toast.id] = window
        
        // Add to toasts array
        withAnimation {
            toasts.append(toast)
        }
        
        // Auto dismiss after duration
        Task { @MainActor in
            try? await Task.sleep(for: .seconds(toast.duration))
            if toasts.contains(where: { $0.id == toast.id }) {
                dismiss(toast: toast)
            }
        }
    }
    
    /// Presents a toast using a ViewBuilder
    /// @MainActor
    public func present(
        duration: TimeInterval = 6.0,
        anchor: VerticalEdge = .bottom,
        horizontalAlignment: ToastHorizontalAlignment = .center,
        maxWidth: CGFloat? = nil,
        @ViewBuilder content: () -> some View) {

            let contentView = content()
            present(
                view: contentView,
                duration: duration,
                anchor: anchor,
                horizontalAlignment: horizontalAlignment,
                maxWidth: maxWidth
            )
        }
    
    /// Presents a toast using a ViewBuilder
    /// @MainActor
    public func present(
        duration: TimeInterval = 6.0,
        anchor: VerticalEdge = .bottom,
        horizontalAlignment: ToastHorizontalAlignment = .center,
        maxWidth: CGFloat? = nil,
        @ViewBuilder content: () -> some View,
        @ViewBuilder background: () -> some View) {

            let contentView = content()
            let backgroundView = background()
            present(
                view: contentView,
                duration: duration,
                anchor: anchor,
                horizontalAlignment: horizontalAlignment,
                maxWidth: maxWidth,
                backgroundView: backgroundView
            )
        }
    
    /// Dismisses all active toasts
    /// @MainActor
    public func dismissAll() {
        // Animate all windows out with staggered timing
        let totalWindows = toastWindows.count
        var counter = 0
        
        for (id, window) in toastWindows {
            let toast = toasts.first { $0.id == id }
            let anchor = toast?.anchor ?? .bottom
            let delay = animator.staggerDelay * Double(counter)
            counter += 1
            
            // Use the animator to perform disappearance animation
            animator.animateDisappearance(
                of: window.rootViewController?.view ?? window,
                for: anchor,
                delay: delay,
                completion: { _ in
                    window.isHidden = true
                    // Only remove from dictionary when the last window is hidden
                    if counter == totalWindows {
                        self.toastWindows.removeAll()
                    }
                }
            )
        }
        
        // Clear toasts array
        withAnimation {
            toasts.removeAll()
        }
    }
    
    /// Change the animator at runtime
    /// - Parameter animator: The new animator to use
    public func setAnimator(_ animator: ToastAnimator) {
        self.animator = animator
    }
    
    /// Convenience method to use the default smooth animations
    public func useDefaultAnimations() {
        self.animator = ToastAnimations()
    }
    
    /// Convenience method to use simple fade animations
    public func useSimpleAnimations() {
        self.animator = SimpleToastAnimator()
    }
    
    /// Convenience method to use fancy animations
    public func useFancyAnimations() {
        self.animator = FancyToastAnimator()
    }
}
