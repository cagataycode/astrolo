//
//  LiquidGlassCard.swift
//  astrology-app
//
//  Created by Cagatay Uslu on 10.03.26.
//  Updated for iOS 26 Liquid Glass + Black & White Design
//

import SwiftUI

// iOS 26 Liquid Glass Card
struct LiquidGlassCard<Content: View>: View {
    let content: Content
    var cornerRadius: CGFloat = 20
    var borderColor: Color = .white
    var borderOpacity: Double = 0.08
    var shadowOpacity: Double = 0.1
    var shadowRadius: CGFloat = 20

    @State private var isPressed = false

    init(
        cornerRadius: CGFloat = 20,
        borderColor: Color = .white,
        borderOpacity: Double = 0.08,
        shadowOpacity: Double = 0.1,
        shadowRadius: CGFloat = 20,
        @ViewBuilder content: () -> Content
    ) {
        self.content = content()
        self.cornerRadius = cornerRadius
        self.borderColor = borderColor
        self.borderOpacity = borderOpacity
        self.shadowOpacity = shadowOpacity
        self.shadowRadius = shadowRadius
    }

    var body: some View {
        content
            .padding(20)
            .ifIOS26 { view in
                // iOS 26: Native Liquid Glass
                view.glassEffect(.regular, in: RoundedRectangle(cornerRadius: cornerRadius))
            } fallback: { view in
                // Fallback for older iOS
                view.background(
                    ZStack {
                        RoundedRectangle(cornerRadius: cornerRadius)
                            .fill(.ultraThinMaterial)
                        
                        MonochromeGradient()
                            .opacity(0.03)
                            .clipShape(RoundedRectangle(cornerRadius: cornerRadius))
                        
                        RoundedRectangle(cornerRadius: cornerRadius)
                            .fill(LinearGradient.monochromeFade)
                    }
                )
            }
            .overlay(
                // Subtle border
                RoundedRectangle(cornerRadius: cornerRadius)
                    .stroke(
                        LinearGradient(
                            colors: [
                                borderColor.opacity(borderOpacity * 1.5),
                                borderColor.opacity(borderOpacity * 0.5),
                                Color.clear
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1
                    )
            )
            .overlay(
                // Inner glow highlight
                RoundedRectangle(cornerRadius: cornerRadius)
                    .stroke(
                        LinearGradient(
                            colors: [
                                Color.white.opacity(0.12),
                                Color.clear
                            ],
                            startPoint: .topLeading,
                            endPoint: .center
                        ),
                        lineWidth: 1
                    )
                    .padding(1)
                    .opacity(0.4)
            )
            .shadow(
                color: borderColor.opacity(shadowOpacity),
                radius: shadowRadius,
                x: 0,
                y: 6
            )
            .scaleEffect(isPressed ? 0.98 : 1.0)
            .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isPressed)
            .onTapGesture {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                    isPressed = true
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                        isPressed = false
                    }
                }
            }
    }
}

// MARK: - Compact Glass Card (for tight spaces)
struct CompactGlassCard<Content: View>: View {
    let content: Content

    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    var body: some View {
        content
            .padding(14)
            .ifIOS26 { view in
                view.glassEffect(.regular, in: RoundedRectangle(cornerRadius: 14))
            } fallback: { view in
                view.background(
                    ZStack {
                        RoundedRectangle(cornerRadius: 14)
                            .fill(.ultraThinMaterial)
                        
                        MonochromeGradient()
                            .opacity(0.02)
                            .clipShape(RoundedRectangle(cornerRadius: 14))
                        
                        RoundedRectangle(cornerRadius: 14)
                            .fill(Color.white.opacity(0.04))
                    }
                )
            }
            .overlay(
                RoundedRectangle(cornerRadius: 14)
                    .stroke(Color.white.opacity(0.06), lineWidth: 0.5)
            )
            .shadow(color: Color.black.opacity(0.08), radius: 8, x: 0, y: 4)
    }
}

// MARK: - Glass Sheet (for sections)
struct GlassSheet<Content: View>: View {
    let content: Content

    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    var body: some View {
        content
            .padding(20)
            .ifIOS26 { view in
                view.glassEffect(.regular, in: RoundedRectangle(cornerRadius: 24))
            } fallback: { view in
                view.background(
                    ZStack {
                        RoundedRectangle(cornerRadius: 24)
                            .fill(.ultraThinMaterial)
                        
                        LinearGradient(
                            colors: [
                                Color.white.opacity(0.05),
                                Color.white.opacity(0.01)
                            ],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 24))
                    }
                )
            }
            .overlay(
                RoundedRectangle(cornerRadius: 24)
                    .stroke(
                        LinearGradient(
                            colors: [
                                Color.white.opacity(0.08),
                                Color.clear
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1
                    )
            )
            .shadow(color: Color.black.opacity(0.15), radius: 25, x: 0, y: 10)
    }
}

// MARK: - Monochrome Gradient
struct MonochromeGradient: View {
    @State private var animateGradient = false

    var body: some View {
        LinearGradient(
            colors: [
                Color.white.opacity(0.08),
                Color.white.opacity(0.04),
                Color.white.opacity(0.06),
                Color.white.opacity(0.08)
            ],
            startPoint: animateGradient ? .topLeading : .bottomTrailing,
            endPoint: animateGradient ? .bottomTrailing : .topLeading
        )
        .onAppear {
            withAnimation(.linear(duration: 8).repeatForever(autoreverses: true)) {
                animateGradient = true
            }
        }
    }
}

// MARK: - iOS Availability Helper
extension View {
    @ViewBuilder
    func ifIOS26(
        transform: (Self) -> some View
    ) -> some View {
        if #available(iOS 26.0, *) {
            transform(self)
        } else {
            self
        }
    }

    @ViewBuilder
    func ifIOS26(
        transform: (Self) -> some View,
        fallback: (Self) -> some View
    ) -> some View {
        if #available(iOS 26.0, *) {
            transform(self)
        } else {
            fallback(self)
        }
    }
}

#Preview {
    ZStack {
        AppColors.backgroundBlack
            .ignoresSafeArea()
        
        VStack(spacing: 20) {
            LiquidGlassCard {
                VStack(alignment: .leading, spacing: 12) {
                    Text("Liquid Glass Card")
                        .font(.title3)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                    Text("Black & white design with iOS 26 Liquid Glass effect")
                        .font(.body)
                        .foregroundColor(AppColors.secondaryText)
                }
            }
            
            CompactGlassCard {
                HStack {
                    Text("Compact")
                        .font(.headline)
                        .foregroundColor(.white)
                    Spacer()
                    Text("Glass")
                        .font(.caption)
                        .foregroundColor(AppColors.tertiaryText)
                }
            }
            
            GlassSheet {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Glass Sheet")
                        .font(.headline)
                        .foregroundColor(.white)
                    Text("For larger content sections")
                        .font(.subheadline)
                        .foregroundColor(AppColors.tertiaryText)
                }
            }
        }
        .padding(20)
    }
}
