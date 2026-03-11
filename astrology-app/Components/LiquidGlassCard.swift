//
//  LiquidGlassCard.swift
//  astrology-app
//
//  Created by Cagatay Uslu on 10.03.26.
//

import SwiftUI

struct LiquidGlassCard<Content: View>: View {
    let content: Content
    var cornerRadius: CGFloat = 20
    var blurAmount: CGFloat = 30
    var borderColor: Color = .white
    var borderOpacity: Double = 0.15
    var shadowOpacity: Double = 0.15
    var shadowRadius: CGFloat = 20
    
    @State private var isPressed = false
    
    init(
        cornerRadius: CGFloat = 20,
        blurAmount: CGFloat = 30,
        borderColor: Color = .white,
        borderOpacity: Double = 0.15,
        shadowOpacity: Double = 0.15,
        shadowRadius: CGFloat = 20,
        @ViewBuilder content: () -> Content
    ) {
        self.content = content()
        self.cornerRadius = cornerRadius
        self.blurAmount = blurAmount
        self.borderColor = borderColor
        self.borderOpacity = borderOpacity
        self.shadowOpacity = shadowOpacity
        self.shadowRadius = shadowRadius
    }
    
    var body: some View {
        content
            .padding(20)
            .background(
                ZStack {
                    // Base glass material
                    RoundedRectangle(cornerRadius: cornerRadius)
                        .fill(.ultraThinMaterial)
                    
                    // Animated liquid gradient overlay
                    LiquidGradient()
                        .opacity(0.08)
                        .clipShape(RoundedRectangle(cornerRadius: cornerRadius))
                    
                    // Highlight gradient (top-left)
                    RoundedRectangle(cornerRadius: cornerRadius)
                        .fill(
                            LinearGradient(
                                colors: [
                                    Color.white.opacity(0.15),
                                    Color.white.opacity(0.05),
                                    Color.clear
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                }
            )
            .overlay(
                // Subtle border with inner glow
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
                                Color.white.opacity(0.3),
                                Color.clear
                            ],
                            startPoint: .topLeading,
                            endPoint: .center
                        ),
                        lineWidth: 1
                    )
                    .padding(1)
                    .opacity(0.5)
            )
            .shadow(
                color: borderColor.opacity(shadowOpacity),
                radius: shadowRadius,
                x: 0,
                y: 10
            )
            .shadow(
                color: borderColor.opacity(shadowOpacity * 0.5),
                radius: shadowRadius * 2,
                x: 0,
                y: 20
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

// MARK: - Liquid Gradient Animation
struct LiquidGradient: View {
    @State private var animateGradient = false
    
    var body: some View {
        LinearGradient(
            colors: [
                AppColors.liquidPurple,
                AppColors.liquidBlue,
                AppColors.liquidPink,
                AppColors.liquidPurple
            ],
            startPoint: animateGradient ? .topLeading : .bottomTrailing,
            endPoint: animateGradient ? .bottomTrailing : .topLeading
        )
        .onAppear {
            withAnimation(.easeInOut(duration: 5).repeatForever(autoreverses: true)) {
                animateGradient = true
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
            .background(
                ZStack {
                    RoundedRectangle(cornerRadius: 14)
                        .fill(.ultraThinMaterial)
                    
                    LiquidGradient()
                        .opacity(0.05)
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                    
                    RoundedRectangle(cornerRadius: 14)
                        .fill(Color.white.opacity(0.08))
                }
            )
            .overlay(
                RoundedRectangle(cornerRadius: 14)
                    .stroke(Color.white.opacity(0.1), lineWidth: 0.5)
            )
            .shadow(color: Color.black.opacity(0.1), radius: 8, x: 0, y: 4)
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
            .background(
                ZStack {
                    RoundedRectangle(cornerRadius: 24)
                        .fill(.thinMaterial)
                    
                    LinearGradient(
                        colors: [
                            Color.white.opacity(0.1),
                            Color.white.opacity(0.02)
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 24))
                }
            )
            .overlay(
                RoundedRectangle(cornerRadius: 24)
                    .stroke(
                        LinearGradient(
                            colors: [
                                AppColors.liquidPurple.opacity(0.2),
                                Color.clear
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1
                    )
            )
            .shadow(color: Color.black.opacity(0.2), radius: 25, x: 0, y: 10)
    }
}

#Preview {
    ZStack {
        AppColors.darkBackground
            .ignoresSafeArea()
        
        VStack(spacing: 20) {
            LiquidGlassCard {
                VStack(alignment: .leading, spacing: 12) {
                    Text("Liquid Glass Card")
                        .font(.title3)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                    Text("This is a beautiful glass card with liquid gradient effects and subtle animations.")
                        .font(.body)
                        .foregroundColor(.white.opacity(0.8))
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
                        .foregroundColor(.white.opacity(0.6))
                }
            }
            
            GlassSheet {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Glass Sheet")
                        .font(.headline)
                        .foregroundColor(.white)
                    Text("For larger content sections")
                        .font(.subheadline)
                        .foregroundColor(.white.opacity(0.7))
                }
            }
        }
        .padding(20)
    }
}
