//
//  ToastBackground.swift
//  SwiftOverlayToast
//
//  Created by Nick Trienens on 3/18/25.
//
import SwiftUI

public struct ToastBackground: View {
    
    @Environment(\.colorScheme) var colorScheme
    
    private let lightColorTint: Color
    private let darkColorTint: Color
    private let colorTintAlpha: Double
    private let blurRadius: CGFloat
    private let cornerRadius: CGFloat
    
    public init(
        lightColorTint: Color = .white,
        darkColorTint: Color = .black,
        colorTintAlpha: Double = 0.4,
        blurRadius: CGFloat = 6,
        cornerRadius: CGFloat = 8
    ) {
        self.lightColorTint = lightColorTint
        self.darkColorTint = darkColorTint
        self.colorTintAlpha = colorTintAlpha
        self.blurRadius = blurRadius
        self.cornerRadius = cornerRadius
    }
    
    public var body: some View {
        BlurEffect(colorTint: colorScheme == .light ? lightColorTint : darkColorTint,
                   colorTintAlpha: colorTintAlpha,
                   blurRadius: blurRadius)
            .cornerRadius(cornerRadius)
    }
}
