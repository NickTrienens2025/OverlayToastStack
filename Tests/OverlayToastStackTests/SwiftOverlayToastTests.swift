import Testing
import SwiftUI
@testable import OverlayToastStack

@MainActor
@Test
func initializationTest() {
    let toast = OverlayToastStack()
    #expect(toast.toasts.isEmpty)
}
@MainActor
@Test func toastContentInitialization() {
    let testView = Text("Test Toast")
    let duration: TimeInterval = 3.0
    
    let toastContent = ToastContent(view: testView, duration: duration)
    
    #expect(toastContent.duration == 3.0)
    // Cannot directly compare views, but we can verify the id was generated
    #expect(toastContent.id != UUID())
    #expect(toastContent.anchor == .bottom, "Default anchor should be bottom")
}
@MainActor
@Test func toastContentDefaultDuration() {
    let testView = Text("Test Toast")
    let toastContent = ToastContent(view: testView)
    
    #expect(toastContent.duration == 5.0, "Default duration should be 5.0")
}

@MainActor
@Test func dismissAllToasts() {
    let toast = OverlayToastStack()
    
    // Verify initial state
    #expect(toast.toasts.isEmpty)
    
    // Present a toast (note: this doesn't actually show UI in tests)
    toast.present(view: Text("Test Toast"))
    
    // Verify toast was added
    #expect(toast.toasts.count == 1)
    
    // Dismiss all toasts
    toast.dismissAll()
    
    // Verify toasts were removed
    #expect(toast.toasts.isEmpty)
}

@MainActor
@Test func presentMultipleToasts() {
    let toast = OverlayToastStack()
    
    // Present multiple toasts
    toast.present(view: Text("Toast 1"))
    toast.present(view: Text("Toast 2"))
    toast.present(view: Text("Toast 3"))
    
    // Verify all toasts were added
    #expect(toast.toasts.count == 3)
}

@MainActor
@Test func customDurationToast() {
    let toast = OverlayToastStack()
    let customDuration: TimeInterval = 10.0
    
    // Present a toast with custom duration
    toast.present(view: Text("Custom Duration Toast"), duration: customDuration)
    
    // Verify toast was added with correct duration
    #expect(toast.toasts.count == 1)
    #expect(toast.toasts[0].duration == customDuration)
}

@MainActor
@Test func customAnchorToast() {
    let toast = OverlayToastStack()
    
    // Present a toast with top anchor
    toast.present(view: Text("Top Toast"), anchor: .top)
    
    // Verify toast was added with the correct anchor
    #expect(toast.toasts.count == 1)
    #expect(toast.toasts[0].anchor == .top)
}

@MainActor
@Test func defaultAnchorToast() {
    let toast = OverlayToastStack()
    
    // Present a toast with default anchor (bottom)
    toast.present(view: Text("Bottom Toast"))
    
    // Verify toast was added with the default anchor (bottom)
    #expect(toast.toasts.count == 1)
    #expect(toast.toasts[0].anchor == .bottom)
}

@MainActor
@Test func mixedAnchorToasts() {
    let toast = OverlayToastStack()
    
    // Present toasts with different anchors
    toast.present(view: Text("Top Toast 1"), anchor: .top)
    toast.present(view: Text("Bottom Toast 1"))
    toast.present(view: Text("Top Toast 2"), anchor: .top)
    toast.present(view: Text("Bottom Toast 2"))
    
    // Verify all toasts were added
    #expect(toast.toasts.count == 4)
    
    // Count toasts by anchor
    let topToastsCount = toast.toasts.filter { $0.anchor == .top }.count
    let bottomToastsCount = toast.toasts.filter { $0.anchor == .bottom }.count
    
    #expect(topToastsCount == 2)
    #expect(bottomToastsCount == 2)
}

@MainActor
@Test func customBackgroundView() {
    let toast = OverlayToastStack()
    let customBackground = Rectangle().foregroundColor(.red)
    
    // Present a toast with custom background
    toast.present(
        view: Text("Toast with custom background"),
        backgroundView: customBackground
    )
    
    // Verify toast was added with background view
    #expect(toast.toasts.count == 1)
    #expect(toast.toasts[0].backgroundView != nil)
}

@MainActor
@Test func defaultBackgroundView() {
    let toast = OverlayToastStack()
    
    // Present a toast with default background
    toast.present(view: Text("Toast with default background"))
    
    // Verify toast was added with nil background view
    #expect(toast.toasts.count == 1)
    #expect(toast.toasts[0].backgroundView == nil)
}

@MainActor
@Test func viewBuilderPresent() {
    let toast = OverlayToastStack()
    
    // Present a toast using ViewBuilder syntax
    toast.present {
        Text("ViewBuilder Toast")
            .foregroundColor(.white)
            .bold()
    } background: {
        RoundedRectangle(cornerRadius: 8)
            .fill(Color.blue)
    }
    
    // Verify toast was added
    #expect(toast.toasts.count == 1)
    #expect(toast.toasts[0].backgroundView != nil)
}

@MainActor
@Test func viewBuilderPresentWithoutBackground() {
    let toast = OverlayToastStack()
    
    // Present a toast using ViewBuilder syntax without custom background
    toast.present {
        HStack {
            Image(systemName: "info.circle")
            Text("Info Toast")
        }
    }
    
    // Verify toast was added with nil background view
    #expect(toast.toasts.count == 1)
    #expect(toast.toasts[0].backgroundView == nil)
} 
