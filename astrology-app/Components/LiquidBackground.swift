//
//  LiquidBackground.swift
//  astrology-app
//
//  Created by Cagatay Uslu on 10.03.26.
//  Updated for Black & White Design
//

import SwiftUI

// MARK: - Main Liquid Glass Background (Monochrome)
struct LiquidGlassBackground: View {
    @State private var animateOrbs = false

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                // Base gradient - monochrome
                LinearGradient(
                    colors: [
                        AppColors.backgroundBlack,
                        Color(hex: "060606"),
                        AppColors.deepBlack
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()

                // Floating white/grey orbs with blur
                ZStack {
                    // White orb (top left)
                    MonochromeOrb(
                        color: Color.white.opacity(0.15),
                        position: animateOrbs ? CGPoint(x: 80, y: 150) : CGPoint(x: 60, y: 120),
                        size: animateOrbs ? 180 : 200,
                        screenSize: geometry.size
                    )

                    // Light gray orb (top right)
                    MonochromeOrb(
                        color: Color.white.opacity(0.1),
                        position: animateOrbs ? CGPoint(x: -60, y: 200) : CGPoint(x: -80, y: 180),
                        size: animateOrbs ? 140 : 160,
                        screenSize: geometry.size
                    )

                    // Dark gray orb (bottom right)
                    MonochromeOrb(
                        color: AppColors.mediumGray.opacity(0.08),
                        position: animateOrbs ? CGPoint(x: 70, y: -100) : CGPoint(x: 50, y: -120),
                        size: animateOrbs ? 120 : 140,
                        screenSize: geometry.size
                    )

                    // Subtle accent orb (bottom left)
                    MonochromeOrb(
                        color: AppColors.lightGray.opacity(0.06),
                        position: animateOrbs ? CGPoint(x: -50, y: -80) : CGPoint(x: -70, y: -100),
                        size: animateOrbs ? 80 : 100,
                        screenSize: geometry.size
                    )
                }
                .blur(radius: 40)
                .opacity(0.3)
                .onAppear {
                    withAnimation(.easeInOut(duration: 15).repeatForever(autoreverses: true)) {
                        animateOrbs = true
                    }
                }

                // Noise texture overlay for realism
                NoiseTexture()
                    .opacity(0.02)
            }
        }
    }
}

// MARK: - Monochrome Orb Component
struct MonochromeOrb: View {
    let color: Color
    let position: CGPoint
    let size: CGFloat
    let screenSize: CGSize

    var body: some View {
        Circle()
            .fill(
                RadialGradient(
                    colors: [
                        color,
                        color.opacity(0.3),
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

// MARK: - Onboarding Background (Monochrome)
struct OnboardingBackground: View {
    @State private var animateGradient = false
    @State private var orbOffset: CGFloat = 0

    var body: some View {
        ZStack {
            // Animated gradient - monochrome
            LinearGradient(
                colors: [
                    AppColors.backgroundBlack,
                    Color(hex: "030303"),
                    AppColors.surfaceBlack,
                    AppColors.deepBlack
                ],
                startPoint: animateGradient ? .topLeading : .bottomTrailing,
                endPoint: animateGradient ? .bottomTrailing : .topLeading
            )
            .ignoresSafeArea()
            .onAppear {
                withAnimation(.easeInOut(duration: 18).repeatForever(autoreverses: true)) {
                    animateGradient = true
                }
            }

            // Large central white orb
            Circle()
                .fill(
                    RadialGradient(
                        colors: [
                            Color.white.opacity(0.15),
                            Color.white.opacity(0.05),
                            Color.clear
                        ],
                        center: .center,
                        startRadius: 0,
                        endRadius: 300
                    )
                )
                .frame(width: 500, height: 500)
                .offset(y: orbOffset)
                .blur(radius: 50)
                .opacity(0.3)
                .onAppear {
                    withAnimation(.easeInOut(duration: 8).repeatForever(autoreverses: true)) {
                        orbOffset = -50
                    }
                }

            // Floating monochrome particles
            ForEach(0..<4, id: \.self) { index in
                MonochromeParticle(
                    color: [Color.white, AppColors.lightGray, AppColors.mediumGray][index % 3],
                    delay: Double(index) * 0.6
                )
            }

            NoiseTexture()
                .opacity(0.015)
        }
    }
}

// MARK: - Floating Monochrome Particle
struct MonochromeParticle: View {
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
        withAnimation(.easeInOut(duration: 14 + Double.random(in: -3...3)).repeatForever(autoreverses: true).delay(delay)) {
            position = CGPoint(
                x: CGFloat.random(in: 50...size.width - 50),
                y: CGFloat.random(in: 100...size.height - 200)
            )
            opacity = Double.random(in: 0.2...0.5)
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
            .ifIOS26 { view in
                view.glassEffect(.regular, in: Rectangle())
            } fallback: { view in
                view.background(
                    ZStack {
                        // Glass material
                        Rectangle()
                            .fill(.ultraThinMaterial)
                            .ignoresSafeArea(edges: .top)

                        // Gradient overlay - monochrome
                        LinearGradient(
                            colors: [
                                Color.white.opacity(0.05),
                                Color.white.opacity(0.01)
                            ],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                        .ignoresSafeArea(edges: .top)
                    }
                )
            }
            .overlay(
                // Bottom separator
                Rectangle()
                    .fill(
                        LinearGradient(
                            colors: [
                                Color.white.opacity(0.08),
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
