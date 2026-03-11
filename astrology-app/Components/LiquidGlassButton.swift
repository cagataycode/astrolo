//
//  LiquidGlassButton.swift
//  astrology-app
//
//  Created by Cagatay Uslu on 10.03.26.
//  Updated for iOS 26 Liquid Glass + Black & White Design
//

import SwiftUI

// iOS 26 Glass Button
struct LiquidGlassButton: View {
    let title: String
    let icon: String?
    let action: () -> Void
    
    @State private var isPressed = false
    @State private var shimmerOffset: CGFloat = -200
    
    var body: some View {
        Button(action: {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                isPressed = true
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                    isPressed = false
                }
                action()
            }
        }) {
            if #available(iOS 26.0, *) {
                // iOS 26: Native glass button style
                HStack(spacing: 12) {
                    if let icon = icon {
                        Image(systemName: icon)
                            .font(.system(size: 18, weight: .semibold))
                    }
                    Text(title)
                        .font(.system(size: 17, weight: .semibold))
                }
                .padding(.horizontal, 24)
                .padding(.vertical, 18)
                .buttonStyle(.glass)
            } else {
                // Fallback for older iOS
                buttonContent
            }
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    @ViewBuilder
    private var buttonContent: some View {
        ZStack {
            // Background layers
            RoundedRectangle(cornerRadius: 16)
                .fill(.ultraThinMaterial)
            
            // Monochrome gradient
            MonochromeGradient()
                .opacity(isPressed ? 0.15 : 0.08)
                .clipShape(RoundedRectangle(cornerRadius: 16))
            
            // Shimmer effect
            RoundedRectangle(cornerRadius: 16)
                .fill(
                    LinearGradient(
                        colors: [
                            Color.clear,
                            Color.white.opacity(0.1),
                            Color.clear
                        ],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .offset(x: shimmerOffset)
                .mask(RoundedRectangle(cornerRadius: 16))
                .onAppear {
                    withAnimation(.linear(duration: 4).repeatForever(autoreverses: false)) {
                        shimmerOffset = 200
                    }
                }
        }
        .overlay(
            // Border
            RoundedRectangle(cornerRadius: 16)
                .stroke(
                    LinearGradient(
                        colors: [
                            Color.white.opacity(0.12),
                            Color.white.opacity(0.04)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1
                )
        )
        .overlay(
            // Content
            HStack(spacing: 12) {
                if let icon = icon {
                    Image(systemName: icon)
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.white)
                        .shadow(color: .white.opacity(0.3), radius: 3, x: 0, y: 0)
                }
                
                Text(title)
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundColor(.white)
                    .shadow(color: .black.opacity(0.3), radius: 2, x: 0, y: 1)
            }
            .padding(.horizontal, 24)
            .padding(.vertical, 18)
        )
        .shadow(
            color: Color.white.opacity(0.05),
            radius: 15,
            x: 0,
            y: 8
        )
        .scaleEffect(isPressed ? 0.96 : 1.0)
        .opacity(isPressed ? 0.9 : 1.0)
    }
}

// MARK: - Primary Button (White, prominent)
struct LiquidGlassPrimaryButton: View {
    let title: String
    let icon: String?
    let action: () -> Void
    
    @State private var isPressed = false
    @State private var animateGradient = false
    
    var body: some View {
        Button(action: {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                isPressed = true
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                    isPressed = false
                }
                action()
            }
        }) {
            if #available(iOS 26.0, *) {
                // iOS 26: Native prominent button
                HStack(spacing: 12) {
                    if let icon = icon {
                        Image(systemName: icon)
                            .font(.system(size: 18, weight: .semibold))
                    }
                    Text(title)
                        .font(.system(size: 17, weight: .semibold))
                }
                .padding(.horizontal, 28)
                .padding(.vertical, 18)
                .buttonStyle(.glassProminent)
            } else {
                // Fallback
                primaryButtonContent
            }
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    @ViewBuilder
    private var primaryButtonContent: some View {
        ZStack {
            // White gradient background
            RoundedRectangle(cornerRadius: 16)
                .fill(
                    LinearGradient(
                        colors: [
                            Color.white.opacity(0.95),
                            Color.white.opacity(0.85),
                            AppColors.offWhite.opacity(0.9)
                        ],
                        startPoint: animateGradient ? .topLeading : .bottomTrailing,
                        endPoint: animateGradient ? .bottomTrailing : .topLeading
                    )
                )
                .onAppear {
                    withAnimation(.easeInOut(duration: 4).repeatForever(autoreverses: true)) {
                        animateGradient = true
                    }
                }
            
            // Glass overlay
            RoundedRectangle(cornerRadius: 16)
                .fill(.ultraThinMaterial)
                .opacity(isPressed ? 0.2 : 0.1)
            
            // Shimmer
            RoundedRectangle(cornerRadius: 16)
                .fill(
                    LinearGradient(
                        colors: [
                            Color.clear,
                            Color.white.opacity(0.4),
                            Color.clear
                        ],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .opacity(isPressed ? 0 : 0.5)
        }
        .overlay(
            // Inner glow border
            RoundedRectangle(cornerRadius: 16)
                .stroke(
                    LinearGradient(
                        colors: [
                            Color.white.opacity(0.6),
                            Color.white.opacity(0.3)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1.5
                )
        )
        .overlay(
            // Content
            HStack(spacing: 12) {
                if let icon = icon {
                    Image(systemName: icon)
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.black)
                }
                
                Text(title)
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundColor(.black)
            }
            .padding(.horizontal, 28)
            .padding(.vertical, 18)
            .shadow(color: .black.opacity(0.1), radius: 2, x: 0, y: 1)
        )
        .shadow(
            color: Color.white.opacity(0.15),
            radius: 20,
            x: 0,
            y: 10
        )
        .scaleEffect(isPressed ? 0.95 : 1.0)
    }
}

// MARK: - Outline Button
struct LiquidGlassOutlineButton: View {
    let title: String
    let icon: String?
    let action: () -> Void
    
    @State private var isPressed = false
    
    var body: some View {
        Button(action: {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                isPressed = true
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                    isPressed = false
                }
                action()
            }
        }) {
            ZStack {
                // Background
                RoundedRectangle(cornerRadius: 14)
                    .fill(.ultraThinMaterial)
                
                MonochromeGradient()
                    .opacity(0.02)
                    .clipShape(RoundedRectangle(cornerRadius: 14))
            }
            .overlay(
                // Border with gradient
                RoundedRectangle(cornerRadius: 14)
                    .stroke(
                        LinearGradient(
                            colors: [
                                Color.white.opacity(0.25),
                                Color.white.opacity(0.1)
                            ],
                            startPoint: .leading,
                            endPoint: .trailing
                        ),
                        lineWidth: isPressed ? 2 : 1.5
                    )
            )
            .overlay(
                // Content
                HStack(spacing: 8) {
                    if let icon = icon {
                        Image(systemName: icon)
                            .font(.system(size: 16, weight: .semibold))
                    }
                    Text(title)
                        .font(.system(size: 16, weight: .semibold))
                }
                .foregroundColor(.white)
                .padding(.horizontal, 24)
                .padding(.vertical, 14)
            )
            .scaleEffect(isPressed ? 0.95 : 1.0)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Icon Button
struct LiquidGlassIconButton: View {
    let icon: String
    let action: () -> Void
    var size: CGFloat = 44
    
    @State private var isPressed = false
    
    var body: some View {
        Button(action: {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                isPressed = true
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                    isPressed = false
                }
                action()
            }
        }) {
            if #available(iOS 26.0, *) {
                // iOS 26: Native glass icon button
                Image(systemName: icon)
                    .font(.system(size: size * 0.4, weight: .semibold))
                    .frame(width: size, height: size)
                    .buttonStyle(.glass)
                    .buttonBorderShape(.circle)
            } else {
                // Fallback
                iconButtonContent
            }
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    @ViewBuilder
    private var iconButtonContent: some View {
        ZStack {
            Circle()
                .fill(.ultraThinMaterial)
            
            MonochromeGradient()
                .opacity(isPressed ? 0.15 : 0.08)
                .clipShape(Circle())
        }
        .frame(width: size, height: size)
        .overlay(
            Circle()
                .stroke(Color.white.opacity(0.1), lineWidth: 1)
        )
        .overlay(
            Image(systemName: icon)
                .font(.system(size: size * 0.4, weight: .semibold))
                .foregroundColor(.white)
        )
        .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 4)
        .scaleEffect(isPressed ? 0.9 : 1.0)
    }
}

#Preview {
    ZStack {
        AppColors.backgroundBlack.ignoresSafeArea()
        
        VStack(spacing: 24) {
            LiquidGlassButton(title: "Get Interpretation", icon: "sparkles") {}
            
            LiquidGlassPrimaryButton(title: "Save Changes", icon: "checkmark") {}
            
            LiquidGlassOutlineButton(title: "Skip for Now", icon: "arrow.right") {}
            
            HStack(spacing: 16) {
                LiquidGlassIconButton(icon: "heart.fill") {}
                LiquidGlassIconButton(icon: "bookmark.fill") {}
                LiquidGlassIconButton(icon: "square.and.arrow.up") {}
            }
        }
        .padding(40)
    }
}
