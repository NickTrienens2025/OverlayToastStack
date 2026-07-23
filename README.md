# OverlayToastStack

A lightweight Swift package for displaying toast notifications as overlay **windows** in iOS and iPadOS apps. Toasts render with SwiftUI and float above your existing UI (using a dedicated `UIWindow`), so they work from both UIKit and SwiftUI code and in any app state.

## Features

- Display any SwiftUI view as a toast
- Custom background per toast (blur + tint via `ToastBackground`, or your own view)
- Top or bottom anchoring, with multiple toasts stacking vertically
- **Compact corner toasts** — pin a width-capped toast to the leading/trailing edge
- Customizable display duration, spacing, and edge inset
- Tap to dismiss; automatic dismissal with animations
- Auto-dismisses on interface rotation (a toast is positioned for one orientation and is dropped on rotation rather than mislaid in the new one)
- Pluggable animators (`ToastAnimations`, `SimpleToastAnimator`, `FancyToastAnimator`)

## Requirements

- iOS 16.0+ / iPadOS 16.0+
- Swift 6

## Installation

### Swift Package Manager

```swift
dependencies: [
    .package(url: "https://github.com/NickTrienens2025/OverlayToastStack.git", branch: "main")
]
```

Or in Xcode: **File > Add Package Dependencies…** and enter the repository URL.

## Usage

`OverlayToastStack` is a `@MainActor` class. Hold one shared instance and call `present(…)` on it — typically from a small helper:

```swift
import SwiftUI
import OverlayToastStack

enum Toast {
    @MainActor private static let stack = OverlayToastStack()

    @MainActor
    static func showSaved() {
        stack.present(duration: 2.0, anchor: .top) {
            HStack(spacing: 12) {
                Image(systemName: "checkmark.circle.fill").foregroundColor(.green)
                Text("Saved").foregroundColor(.white)
            }
            .padding()
        } background: {
            ToastBackground(cornerRadius: 12)
        }
    }
}
```

### Anchoring

Toasts anchor to the top or bottom of the screen (`anchor:` takes a SwiftUI `VerticalEdge`). Multiple toasts on the same edge stack with configurable spacing.

```swift
stack.present(duration: 3.0, anchor: .bottom) {
    Text("Uploaded").padding()
} background: {
    ToastBackground()
}
```

### Compact corner toasts

By default a toast spans the usable screen width (a banner). To show a small notification pinned to a corner, pair a `horizontalAlignment` with a `maxWidth` — this makes the toast **window itself** compact, so the visible pill and its tap-to-dismiss area line up and the rest of the screen stays interactive.

```swift
stack.present(
    duration: 4.0,
    anchor: .bottom,
    horizontalAlignment: .trailing,   // .leading | .center | .trailing
    maxWidth: 360                     // clamped to the usable width
) {
    HStack(alignment: .top, spacing: 12) {
        Image(systemName: "video.slash").foregroundColor(.orange)
        VStack(alignment: .leading, spacing: 4) {
            Text("No Video Feeds Available")
                .font(.headline).foregroundColor(.white)
            Text("This game does not have any video feeds available yet")
                .font(.subheadline).foregroundColor(.white.opacity(0.9))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
    .padding(16)
} background: {
    ToastBackground(lightColorTint: .orange, darkColorTint: .orange,
                    colorTintAlpha: 0.5, blurRadius: 8, cornerRadius: 8)
}
```

`horizontalAlignment` defaults to `.center` and `maxWidth` to `nil`, so existing calls are unaffected — `.center` with no `maxWidth` is the classic full-width banner.

### Customization

```swift
let stack = OverlayToastStack(animator: FancyToastAnimator())
stack.toastSpacing = 12   // gap between stacked toasts
stack.edgeInset = 50      // distance from the anchored edge
```

### Dismiss all toasts

```swift
stack.dismissAll()
```

## License

Available under the MIT license. See the LICENSE file for details.
