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
    
    var body: some View {
        ZStack {
            AppColors.darkBackground.ignoresSafeArea()
            
            VStack(spacing: 30) {
                Spacer()
                
                // Page content
                TabView(selection: $currentPage) {
                    OnboardingPage(
                        icon: "star.fill",
                        title: "Hoş Geldin",
                        description: "Astroloji yolculuğuna adım at. Kendi natal haritanı oluştur, günlük transitterini takip et.",
                        color: AppColors.liquidPurple
                    )
                    .tag(0)
                    
                    OnboardingPage(
                        icon: "globe",
                        title: "Çoklu Perspektif",
                        description: "Aynı enerjiyi Batı ve Evrimsel astroloji perspektifinden yorumla. Kendi rezonansını bul.",
                        color: AppColors.liquidBlue
                    )
                    .tag(1)
                    
                    OnboardingPage(
                        icon: "brain.head.profile",
                        title: "Yapay Zeka Destekli",
                        description: "OpenAI ile kişiselleştirilmiş, derin içgörüler. 24 saat boyunca cached yorumlar.",
                        color: AppColors.liquidPink
                    )
                    .tag(2)
                }
                .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))
                .frame(height: 400)
                
                // Page indicator
                HStack(spacing: 8) {
                    ForEach(0..<3) { index in
                        Circle()
                            .fill(index == currentPage ? AppColors.liquidPurple : AppColors.glassWhite)
                            .frame(width: 8, height: 8)
                    }
                }
                
                Spacer()
                
                // Buttons
                VStack(spacing: 16) {
                    if currentPage < 2 {
                        GlassButton("İleri", icon: "arrow.right") {
                            withAnimation {
                                currentPage += 1
                            }
                        }
                        
                        Button("Atla") {
                            hasCompletedOnboarding = true
                        }
                        .foregroundColor(.gray)
                        .font(.footnote)
                    } else {
                        NavigationLink(destination: BirthDataInputView(hasCompletedOnboarding: $hasCompletedOnboarding)) {
                            Text("Başla")
                                .font(.headline)
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(
                                    LinearGradient(
                                        colors: [AppColors.liquidPurple, AppColors.liquidBlue],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .cornerRadius(14)
                        }
                    }
                }
                .padding(.horizontal, 40)
                .padding(.bottom, 40)
            }
        }
        .navigationBarHidden(true)
    }
}

struct OnboardingPage: View {
    let icon: String
    let title: String
    let description: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 30) {
            EnergyOrb(planet: icon.replacingOccurrences(of: ".fill", with: ""), size: 120)
            
            Text(title)
                .font(.system(size: 28, weight: .bold, design: .rounded))
                .foregroundColor(.white)
            
            Text(description)
                .font(.body)
                .foregroundColor(.white.opacity(0.8))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 30)
        }
    }
}

#Preview {
    OnboardingView(hasCompletedOnboarding: .constant(false))
}
