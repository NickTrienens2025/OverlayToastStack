// The Swift Programming Language
// https://docs.swift.org/swift-book
import UIKit
import SwiftUI

/// Protocol defining the animation capabilities for toast notifications
@preconcurrency
@MainActor
public protocol ToastAnimator {
    /// Animate a view appearing
    func animateAppearance(of view: UIView, completion: ((Bool) -> Void)?)
    
    /// Animate a view disappearing
    func animateDisappearance(of view: UIView, for anchor: VerticalEdge, delay: TimeInterval, completion: ((Bool) -> Void)?)
    
    /// Animate repositioning
    func animateRepositioning(animations: @escaping () -> Void)
    
    /// Animate window resizing
    func animateWindowResize(window: UIWindow, to size: CGSize, anchor: VerticalEdge, edgeInset: CGFloat, completion: ((Bool) -> Void)?)
    
    var staggerDelay: TimeInterval { get }
    
    func initialAppearTransform() -> CGAffineTransform
}

extension ToastAnimator {
    public var staggerDelay: TimeInterval { 0.2 }
    public func initialAppearTransform() -> CGAffineTransform {
        return CGAffineTransform(scaleX: 0.9, y: 0.9)
    }
}

/// Default UIKit-based animation implementation for toast notifications
@preconcurrency
@MainActor
public struct ToastAnimations: ToastAnimator {
    
    // MARK: - Animation Parameters
    
    /// Scale factor for appear/disappear animations
    public var scaleFactor: CGFloat = 0.8
    
    /// Vertical offset for transition animations
    public var transitionOffset: CGFloat = 20
    
    /// Duration for appear animation
    public var appearDuration: TimeInterval = 0.5
    
    /// Spring damping for appear animation
    public var appearSpringDamping: CGFloat = 0.7
    
    /// Initial spring velocity for appear animation
    public var appearSpringVelocity: CGFloat = 0.5
    
    /// Duration for disappear animation
    public var disappearDuration: TimeInterval = 0.3
    
    /// Duration for repositioning animation
    public var repositionDuration: TimeInterval = 0.3
    
    /// Delay between staggered dismissals
    public var staggerDelay: TimeInterval = 0.05
    
    /// Create a default ToastAnimations instance
    public init() {}
    
    // MARK: - Transform Utilities
    
    /// Get the transform for a toast appearance animation
    /// - Returns: Initial transform for the appearance animation
    public func initialAppearTransform() -> CGAffineTransform {
        return CGAffineTransform(scaleX: scaleFactor, y: scaleFactor)
    }
    
    /// Get the transform for a toast disappearance animation
    /// - Parameter anchor: The anchor edge of the toast
    /// - Returns: Transform to apply during disappearance
    public func disappearTransform(for anchor: VerticalEdge) -> CGAffineTransform {
        let yOffset = anchor == .top ? -transitionOffset : transitionOffset
        return CGAffineTransform(scaleX: scaleFactor, y: scaleFactor)
            .translatedBy(x: 0, y: yOffset)
    }
    
    // MARK: - Animation Functions
    
    /// Perform an appearance animation on a UIView
    /// - Parameters:
    ///   - view: The view to animate
    ///   - completion: Optional completion handler
    public func animateAppearance(of view: UIView, completion: ((Bool) -> Void)? = nil) {
        view.alpha = 0
        view.transform = initialAppearTransform()
        
        UIView.animate(
            withDuration: appearDuration,
            delay: 0,
            usingSpringWithDamping: appearSpringDamping,
            initialSpringVelocity: appearSpringVelocity,
            options: [],
            animations: {
                view.alpha = 1
                view.transform = .identity
            },
            completion: completion
        )
    }
    
    /// Perform a disappearance animation on a UIView
    /// - Parameters:
    ///   - view: The view to animate
    ///   - anchor: The anchor edge of the toast
    ///   - delay: Optional delay before animation starts
    ///   - completion: Optional completion handler
    public func animateDisappearance(
        of view: UIView,
        for anchor: VerticalEdge,
        delay: TimeInterval = 0,
        completion: ((Bool) -> Void)? = nil
    ) {
        UIView.animate(
            withDuration: disappearDuration,
            delay: delay, 
            options: [.curveEaseOut],
            animations: {
                view.alpha = 0
                view.transform = disappearTransform(for: anchor)
            },
            completion: completion
        )
    }
    
    /// Animate the repositioning of toasts
    /// - Parameter animations: The animations to perform
    public func animateRepositioning(animations: @escaping () -> Void) {
        UIView.animate(
            withDuration: repositionDuration,
            delay: 0,
            options: [.curveEaseInOut],
            animations: animations
        )
    }
    
    /// Animate a window size change
    /// - Parameters:
    ///   - window: The window to resize
    ///   - size: The new size
    ///   - anchor: The anchor edge to maintain position for
    ///   - edgeInset: The edge inset to maintain
    ///   - completion: Optional completion handler
    public func animateWindowResize(
        window: UIWindow, 
        to size: CGSize,
        anchor: VerticalEdge,
        edgeInset: CGFloat,
        completion: ((Bool) -> Void)? = nil
    ) {
        var frame = window.frame
        frame.size = size
        
        // Maintain anchor position
        if anchor == .bottom {
            frame.origin.y = UIScreen.main.bounds.height - size.height - edgeInset
        }
        
        UIView.animate(
            withDuration: repositionDuration,
            delay: 0,
            options: [.curveEaseInOut],
            animations: {
                window.frame = frame
            },
            completion: completion
        )
    }
}

/// A quick animation implementation with minimal animations
@preconcurrency
@MainActor
public struct SimpleToastAnimator: ToastAnimator {
    public init() {}
    
    public func animateAppearance(of view: UIView, completion: ((Bool) -> Void)?) {
        view.alpha = 0
        UIView.animate(
            withDuration: 0.2,
            animations: {
                view.alpha = 1
            },
            completion: completion
        )
    }
    
    public func animateDisappearance(of view: UIView, for anchor: VerticalEdge, delay: TimeInterval, completion: ((Bool) -> Void)?) {
        UIView.animate(
            withDuration: 0.2,
            delay: delay,
            animations: {
                view.alpha = 0
            },
            completion: completion
        )
    }
    
    public func animateRepositioning(animations: @escaping () -> Void) {
        animations() // No animation, just execute
    }
    
    public func animateWindowResize(window: UIWindow, to size: CGSize, anchor: VerticalEdge, edgeInset: CGFloat, completion: ((Bool) -> Void)?) {
        var frame = window.frame
        frame.size = size
        
        // Maintain anchor position
        if anchor == .bottom {
            frame.origin.y = UIScreen.main.bounds.height - size.height - edgeInset
        }
        
        // No animation, just set the frame
        window.frame = frame
        completion?(true)
    }
}

/// A fancy animator with more elaborate effects
@preconcurrency
@MainActor
public struct FancyToastAnimator: ToastAnimator {
    public init() {}
    
    public func animateAppearance(of view: UIView, completion: ((Bool) -> Void)?) {
        // Start with view scaled down and faded out
        view.alpha = 0
        view.transform = CGAffineTransform(scaleX: 0.5, y: 0.5)
            .rotated(by: -0.1) // Slight rotation
        
        // First animation: bounce in
        UIView.animate(
            withDuration: 0.6,
            delay: 0,
            usingSpringWithDamping: 0.5, // Bouncy spring
            initialSpringVelocity: 0.8,
            options: [],
            animations: {
                view.alpha = 1
                view.transform = CGAffineTransform.identity
            },
            completion: completion
        )
    }
    
    public func animateDisappearance(of view: UIView, for anchor: VerticalEdge, delay: TimeInterval, completion: ((Bool) -> Void)?) {
        let yOffset: CGFloat = anchor == .top ? -40 : 40
        
        // Two-part animation for disappearance
        UIView.animateKeyframes(
            withDuration: 0.5,
            delay: delay,
            options: [],
            animations: {
                // First part: scale up slightly and start fading
                UIView.addKeyframe(withRelativeStartTime: 0, relativeDuration: 0.3) {
                    view.transform = CGAffineTransform(scaleX: 1.1, y: 1.1)
                    view.alpha = 0.8
                }
                
                // Second part: shrink away while moving in anchor direction
                UIView.addKeyframe(withRelativeStartTime: 0.3, relativeDuration: 0.7) {
                    view.transform = CGAffineTransform(scaleX: 0.5, y: 0.5)
                        .translatedBy(x: 0, y: yOffset)
                    view.alpha = 0
                }
            },
            completion: completion
        )
    }
    
    public func animateRepositioning(animations: @escaping () -> Void) {
        UIView.animate(
            withDuration: 0.5,
            delay: 0,
            usingSpringWithDamping: 0.7,
            initialSpringVelocity: 0.5,
            options: [],
            animations: animations
        )
    }
    
    public func animateWindowResize(window: UIWindow, to size: CGSize, anchor: VerticalEdge, edgeInset: CGFloat, completion: ((Bool) -> Void)?) {
        var frame = window.frame
        frame.size = size
        
        // Maintain anchor position
        if anchor == .bottom {
            frame.origin.y = UIScreen.main.bounds.height - size.height - edgeInset
        }
        
        // Animate with spring for a bouncy effect
        UIView.animate(
            withDuration: 0.4,
            delay: 0,
            usingSpringWithDamping: 0.7,
            initialSpringVelocity: 0.5,
            options: [],
            animations: {
                window.frame = frame
            },
            completion: completion
        )
    }
}
