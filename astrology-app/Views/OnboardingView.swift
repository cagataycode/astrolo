//
//  OnboardingView.swift
//  astrology-app
//
//  Created by Cagatay Uslu on 10.03.26.
//

import SwiftUI
import SwiftData

struct OnboardingView: View {
    @Environment(\.modelContext) private var modelContext
    @Binding var hasCompletedOnboarding: Bool

    @State private var currentPage = 0
    @State private var orbScale: CGFloat = 1.0

    var body: some View {
        mainContent
            .navigationBarHidden(true)
    }

    private var mainContent: some View {
        ZStack {
            OnboardingBackground()

            VStack(spacing: 0) {
                skipButton
                Spacer()
                pageContent
                pageIndicators
                Spacer()
                bottomButtons
            }
        }
    }

    private var skipButton: some View {
        HStack {
            Spacer()
            Button("Skip") {
                hasCompletedOnboarding = true
            }
            .foregroundColor(.white.opacity(0.5))
            .font(.system(size: 15, weight: .medium))
            .padding(.top, 20)
            .padding(.trailing, 24)
        }
    }

    private var pageContent: some View {
        TabView(selection: $currentPage) {
            page0.tag(0)
            page1.tag(1)
            page2.tag(2)
        }
        .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))
        .frame(height: 350)
        .animation(.spring(response: 0.5, dampingFraction: 0.7), value: currentPage)
        .onChange(of: currentPage) { _, _ in
            withAnimation(.spring(response: 0.6, dampingFraction: 0.6)) {
                orbScale = 1.2
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                withAnimation(.spring(response: 0.6, dampingFraction: 0.6)) {
                    orbScale = 1.0
                }
            }
        }
    }

    private var pageIndicators: some View {
        HStack(spacing: 10) {
            ForEach(0..<3) { index in
                Circle()
                    .fill(index == currentPage ? Color.white : Color.white.opacity(0.3))
                    .frame(width: index == currentPage ? 8 : 6, height: index == currentPage ? 8 : 6)
                    .shadow(color: index == currentPage ? AppColors.liquidPurple.opacity(0.5) : .clear, radius: 4)
            }
        }
        .padding(.vertical, 12)
    }

    private var bottomButtons: some View {
        VStack(spacing: 16) {
            if currentPage < 2 {
                LiquidGlassPrimaryButton(title: "İleri", icon: "arrow.right") {
                    withAnimation(.easeInOut(duration: 0.3)) {
                        currentPage += 1
                    }
                }

                Button("Atla") {
                    hasCompletedOnboarding = true
                }
                .foregroundColor(.white.opacity(0.5))
                .font(.system(size: 15, weight: .medium))
            } else {
                finalButton
            }
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 20)
    }

    private var finalButton: some View {
        NavigationLink(destination: BirthDataInputView(hasCompletedOnboarding: $hasCompletedOnboarding)) {
            ZStack {
                // Gradient button
                RoundedRectangle(cornerRadius: 16)
                    .fill(
                        LinearGradient(
                            colors: [
                                AppColors.liquidPurple,
                                AppColors.liquidBlue,
                                AppColors.liquidPink
                            ],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .frame(maxWidth: .infinity)
                    .frame(height: 56)

                // Glass overlay
                RoundedRectangle(cornerRadius: 16)
                    .fill(.ultraThinMaterial)
                    .opacity(0.2)
                    .frame(maxWidth: .infinity)
                    .frame(height: 56)

                Text("Başla")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundColor(.white)
            }
            .shadow(color: AppColors.liquidPurple.opacity(0.5), radius: 20, x: 0, y: 10)
        }
    }

    // MARK: - Computed Pages
    private var page0: some View {
        OnboardingPage(
            icon: "star.fill",
            title: "Hoş Geldin",
            description: "Astroloji yolculuğuna adım at. Kendi natal haritanı oluştur, günlük transitterini takip et.",
            color: AppColors.liquidPurple
        )
    }

    private var page1: some View {
        OnboardingPage(
            icon: "globe",
            title: "Çoklu Perspektif",
            description: "Aynı enerjiyi Batı ve Evrimsel astroloji perspektifinden yorumla. Kendi rezonansını bul.",
            color: AppColors.liquidBlue
        )
    }

    private var page2: some View {
        OnboardingPage(
            icon: "brain.head.profile",
            title: "Yapay Zeka Destekli",
            description: "OpenAI ile kişiselleştirilmiş, derin içgörüler. 24 saat boyunca cached yorumlar.",
            color: AppColors.liquidPink
        )
    }
}

struct OnboardingPage: View {
    let icon: String
    let title: String
    let description: String
    let color: Color

    @State private var animateGlow = false
    @State private var scale: CGFloat = 1.0
    
    var body: some View {
        VStack(spacing: 32) {
            // Large animated orb
            ZStack {
                // Outer glow
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [
                                color.opacity(0.4),
                                color.opacity(0.1),
                                Color.clear
                            ],
                            center: .center,
                            startRadius: 0,
                            endRadius: 100
                        )
                    )
                    .frame(width: 200, height: 200)
                    .scaleEffect(animateGlow ? 1.1 : 1.0)
                    .blur(radius: 20)
                    .opacity(0.6)
                    .animation(.easeInOut(duration: 2).repeatForever(autoreverses: true), value: animateGlow)

                // Main orb
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [
                                color,
                                color.opacity(0.6)
                            ],
                            center: .topLeading,
                            startRadius: 0,
                            endRadius: 80
                        )
                    )
                    .frame(width: 140, height: 140)
                    .scaleEffect(scale)
                    .animation(.spring(response: 0.3, dampingFraction: 0.6), value: scale)
                    .shadow(color: color.opacity(0.5), radius: 30, x: 0, y: 0)

                // Icon
                Image(systemName: icon)
                    .font(.system(size: 50, weight: .medium))
                    .foregroundColor(.white)
                    .shadow(color: .white.opacity(0.3), radius: 5, x: 0, y: 0)
            }
            .onAppear {
                animateGlow = true
                withAnimation(.spring(response: 0.6, dampingFraction: 0.6)) {
                    scale = 1.2
                }
            }
            .onChange(of: scale) { _, _ in
                if scale > 1.1 {
                    withAnimation(.spring(response: 0.6, dampingFraction: 0.6)) {
                        scale = 1.0
                    }
                }
            }

            // Title
            Text(title)
                .font(.system(size: 32, weight: .bold, design: .rounded))
                .foregroundStyle(
                    LinearGradient(
                        colors: [.white, .white.opacity(0.9)],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .shadow(color: color.opacity(0.3), radius: 10, x: 0, y: 5)
            
            // Description
            Text(description)
                .font(.system(size: 17))
                .foregroundColor(.white.opacity(0.8))
                .multilineTextAlignment(.center)
                .lineSpacing(6)
                .padding(.horizontal, 40)
        }
    }
}

#Preview {
    OnboardingView(hasCompletedOnboarding: .constant(false))
        .modelContainer(for: [User.self, BirthData.self, CachedTransit.self, UserSettings.self])
}
