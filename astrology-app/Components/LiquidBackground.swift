//
//  LiquidBackground.swift
//  astrology-app
//
//  Created by Cagatay Uslu on 10.03.26.
//

import SwiftUI

// MARK: - Main Liquid Glass Background
struct LiquidGlassBackground: View {
    @State private var animateOrbs = false

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                // Base gradient
                LinearGradient(
                    colors: [
                        AppColors.darkBackground,
                        Color(hex: "0F0F1F"),
                        AppColors.darkBackground
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()

                // Floating orbs with blur
                ZStack {
                    // Purple orb (top left)
                    Orb(
                        color: AppColors.liquidPurple,
                        position: animateOrbs ? CGPoint(x: 80, y: 150) : CGPoint(x: 60, y: 120),
                        size: animateOrbs ? 180 : 200,
                        screenSize: geometry.size
                    )

                    // Blue orb (top right)
                    Orb(
                        color: AppColors.liquidBlue,
                        position: animateOrbs ? CGPoint(x: -60, y: 200) : CGPoint(x: -80, y: 180),
                        size: animateOrbs ? 140 : 160,
                        screenSize: geometry.size
                    )

                    // Pink orb (bottom right)
                    Orb(
                        color: AppColors.liquidPink,
                        position: animateOrbs ? CGPoint(x: 70, y: -100) : CGPoint(x: 50, y: -120),
                        size: animateOrbs ? 120 : 140,
                        screenSize: geometry.size
                    )

                    // Gold accent orb (bottom left)
                    Orb(
                        color: AppColors.liquidGold,
                        position: animateOrbs ? CGPoint(x: -50, y: -80) : CGPoint(x: -70, y: -100),
                        size: animateOrbs ? 80 : 100,
                        screenSize: geometry.size
                    )
                }
                .blur(radius: 60)
                .opacity(0.4)
                .onAppear {
                    withAnimation(.easeInOut(duration: 8).repeatForever(autoreverses: true)) {
                        animateOrbs = true
                    }
                }

                // Noise texture overlay for realism
                NoiseTexture()
                    .opacity(0.03)
            }
        }
    }
}

// MARK: - Orb Component
struct Orb: View {
    let color: Color
    let position: CGPoint
    let size: CGFloat
    let screenSize: CGSize

    var body: some View {
        Circle()
            .fill(
                RadialGradient(
                    colors: [
                        color.opacity(0.6),
                        color.opacity(0.2),
                        Color.clear
                    ],
                    center: .center,
                    startRadius: 0,
                    endRadius: size / 2
                )
            )
            .frame(width: size, height: size)
            .position(x: screenSize.width / 2 + position.x,
                      y: screenSize.height / 2 + position.y)
    }
}

// MARK: - Noise Texture
struct NoiseTexture: View {
    var body: some View {
        GeometryReader { geometry in
            Image(systemName: "photo")
                .resizable()
                .renderingMode(.original)
                .interpolation(.none)
                .antialiased(false)
                .frame(width: geometry.size.width, height: geometry.size.height)
                .colorMultiply(Color.black.opacity(0.05))
                .blendMode(.overlay)
        }
    }
}

// MARK: - Onboarding Background
struct OnboardingBackground: View {
    @State private var animateGradient = false
    @State private var orbOffset: CGFloat = 0
    
    var body: some View {
        ZStack {
            // Animated gradient
            LinearGradient(
                colors: [
                    AppColors.darkBackground,
                    Color(hex: "0A0A15"),
                    Color(hex: "0D0D20"),
                    AppColors.darkBackground
                ],
                startPoint: animateGradient ? .topLeading : .bottomTrailing,
                endPoint: animateGradient ? .bottomTrailing : .topLeading
            )
            .ignoresSafeArea()
            .onAppear {
                withAnimation(.easeInOut(duration: 10).repeatForever(autoreverses: true)) {
                    animateGradient = true
                }
            }
            
            // Large central orb
            Circle()
                .fill(
                    RadialGradient(
                        colors: [
                            AppColors.liquidPurple.opacity(0.5),
                            AppColors.liquidBlue.opacity(0.2),
                            Color.clear
                        ],
                        center: .center,
                        startRadius: 0,
                        endRadius: 300
                    )
                )
                .frame(width: 500, height: 500)
                .offset(y: orbOffset)
                .blur(radius: 80)
                .opacity(0.4)
                .onAppear {
                    withAnimation(.easeInOut(duration: 6).repeatForever(autoreverses: true)) {
                        orbOffset = -50
                    }
                }
            
            // Floating particles
            ForEach(0..<8, id: \.self) { index in
                Particle(
                    color: [AppColors.liquidPurple, AppColors.liquidBlue, AppColors.liquidPink][index % 3],
                    delay: Double(index) * 0.5
                )
            }
            
            NoiseTexture()
                .opacity(0.02)
        }
    }
}

// MARK: - Floating Particle
struct Particle: View {
    let color: Color
    let delay: Double

    @State private var position: CGPoint = .zero
    @State private var opacity: Double = 0
    @State private var scale: CGFloat = 0.5

    var body: some View {
        GeometryReader { geometry in
            Circle()
                .fill(color)
                .frame(width: 4, height: 4)
                .opacity(opacity)
                .scaleEffect(scale)
                .position(position)
                .blur(radius: 1)
                .onAppear {
                    startAnimation(size: geometry.size)
                }
        }
    }

    private func startAnimation(size: CGSize) {
        withAnimation(.easeInOut(duration: 8 + Double.random(in: -2...2)).repeatForever(autoreverses: true).delay(delay)) {
            position = CGPoint(
                x: CGFloat.random(in: 50...size.width - 50),
                y: CGFloat.random(in: 100...size.height - 200)
            )
            opacity = Double.random(in: 0.3...0.7)
            scale = CGFloat.random(in: 0.5...1.2)
        }
    }
}

// MARK: - Glass Header
struct GlassHeader<Content: View>: View {
    let content: Content
    
    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }
    
    var body: some View {
        content
            .padding(.horizontal, 20)
            .padding(.vertical, 16)
            .background(
                ZStack {
                    // Glass material
                    Rectangle()
                        .fill(.thinMaterial)
                        .ignoresSafeArea(edges: .top)
                    
                    // Gradient overlay
                    LinearGradient(
                        colors: [
                            Color.white.opacity(0.1),
                            Color.white.opacity(0.02)
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                    .ignoresSafeArea(edges: .top)
                }
            )
            .overlay(
                // Bottom separator
                Rectangle()
                    .fill(
                        LinearGradient(
                            colors: [
                                Color.white.opacity(0.1),
                                Color.clear
                            ],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .frame(height: 1)
                    .padding(.top, 60)
                , alignment: .bottom
            )
    }
}

#Preview {
    LiquidGlassBackground()
        .overlay {
            Text("Background Preview")
                .font(.title)
                .foregroundColor(.white)
        }
}

#Preview("Onboarding") {
    OnboardingBackground()
        .overlay {
            VStack {
                Text("Onboarding")
                    .font(.largeTitle)
                    .foregroundColor(.white)
                Spacer()
            }
        }
}
