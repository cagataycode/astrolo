//
//  TransitDetailView.swift
//  astrology-app
//
//  Created by Cagatay Uslu on 10.03.26.
//

import SwiftUI

// MARK: - Ekol Selection Button Component

struct EkolSelectionButton: View {
    let title: String
    let icon: String
    let isSelected: Bool
    let color: Color
    let action: () -> Void
    
    @State private var isPressed = false
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 10) {
                Image(systemName: icon)
                    .font(.title2)
                    .foregroundColor(isSelected ? .white : color)
                
                Text(title)
                    .font(.subheadline)
                    .fontWeight(isSelected ? .semibold : .medium)
                    .foregroundColor(.white)
                
                if isSelected {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(.green)
                        .font(.caption)
                        .transition(.scale.combined(with: .opacity))
                }
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(
                ZStack {
                    RoundedRectangle(cornerRadius: 18)
                        .fill(.ultraThinMaterial)
                    
                    LiquidGradient()
                        .opacity(isSelected ? 0.2 : 0.03)
                        .clipShape(RoundedRectangle(cornerRadius: 18))
                }
            )
            .overlay(
                Group {
                    if isSelected {
                        RoundedRectangle(cornerRadius: 18)
                            .stroke(
                                LinearGradient(
                                    colors: [
                                        color.opacity(0.5),
                                        color.opacity(0.2)
                                    ],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                lineWidth: 1.5
                            )
                    } else {
                        RoundedRectangle(cornerRadius: 18)
                            .stroke(
                                LinearGradient(
                                    colors: [Color.white.opacity(0.1), Color.white.opacity(0.1)],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                ),
                                lineWidth: 1
                            )
                    }
                }
            )
            .shadow(
                color: isSelected ? color.opacity(0.2) : Color.black.opacity(0.05),
                radius: isSelected ? 12 : 6,
                x: 0,
                y: isSelected ? 6 : 3
            )
            .scaleEffect(isPressed ? 0.97 : 1.0)
        }
        .buttonStyle(PlainButtonStyle())
        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isPressed)
        .onLongPressGesture(minimumDuration: 0) {
            isPressed = true
        }
    }
}

// MARK: - Transit Detail View

struct TransitDetailView: View {
    let transit: TransitInfo
    let birthData: BirthData?
    
    @StateObject private var openAIClient = OpenAIClient.shared
    @State private var westernInterpretation: String?
    @State private var evolutionaryInterpretation: String?
    @State private var isLoadingWestern = true
    @State private var isLoadingEvolutionary = true
    @State private var selectedEkol: EkolType = .western
    
    enum EkolType: String, CaseIterable {
        case western = "Batı"
        case evolutionary = "Evrimsel"
    }
    
    var body: some View {
        ZStack {
            LiquidGlassBackground()
            
            ScrollView {
                VStack(spacing: 16) {
                    // Header with transit info
                    transitHeader
                    
                    // Ekol selection buttons
                    ekolSelector
                    
                    // Interpretation content
                    if selectedEkol == .western {
                        interpretationSection(
                            title: "Batı Astrolojisi Yorumu",
                            content: westernInterpretation,
                            isLoading: isLoadingWestern,
                            icon: "sparkles"
                        )
                    } else {
                        interpretationSection(
                            title: "Evrimsel Astrolojisi Yorumu",
                            content: evolutionaryInterpretation,
                            isLoading: isLoadingEvolutionary,
                            icon: "star.fill"
                        )
                    }
                    
                    Spacer(minLength: 60)
                }
                .padding(.horizontal, 20)
                .padding(.top, 10)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .task {
            await loadInterpretations()
        }
    }
    
    // MARK: - Transit Header
    private var transitHeader: some View {
        VStack(spacing: 12) {
            // Energy orb
            ZStack {
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [
                                orbColor.opacity(0.3),
                                Color.clear
                            ],
                            center: .center,
                            startRadius: 0,
                            endRadius: 80
                        )
                    )
                    .frame(width: 160, height: 160)
                
                EnergyOrb(planet: transit.planet, size: 100)
            }
            
            // Planet name
            Text(transit.planet)
                .font(.system(size: 28, weight: .bold, design: .rounded))
                .foregroundStyle(
                    LinearGradient(
                        colors: [.white, .white.opacity(0.9)],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
            
            // Aspect and house info
            HStack(spacing: 12) {
                // Aspect badge
                Label(transit.aspect, systemImage: "circle.hexagongrid")
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(.white)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 8)
                    .background(
                        Capsule()
                            .fill(AppColors.liquidPink.opacity(0.25))
                    )
                    .overlay(
                        Capsule()
                            .stroke(AppColors.liquidPink.opacity(0.5), lineWidth: 1)
                    )
                
                // House badge
                Label("\(transit.house). Ev", systemImage: "house.fill")
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(.white)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 8)
                    .background(
                        Capsule()
                            .fill(AppColors.liquidBlue.opacity(0.25))
                    )
                    .overlay(
                        Capsule()
                            .stroke(AppColors.liquidBlue.opacity(0.5), lineWidth: 1)
                    )
            }
        }
        .padding(.vertical, 20)
    }
    
    // MARK: - Ekol Selector
    private var ekolSelector: some View {
        HStack(spacing: 12) {
            ForEach(EkolType.allCases, id: \.self) { ekol in
                EkolSelectionButton(
                    title: ekol.rawValue,
                    icon: ekol == .western ? "sparkles" : "star.fill",
                    isSelected: selectedEkol == ekol,
                    color: ekol == .western ? AppColors.liquidPurple : AppColors.liquidBlue
                ) {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                        selectedEkol = ekol
                    }
                }
            }
        }
    }
    
    // MARK: - Interpretation Section
    private func interpretationSection(title: String, content: String?, isLoading: Bool, icon: String) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(spacing: 8) {
                Image(systemName: icon)
                    .foregroundColor(AppColors.liquidPurple)
                Text(title)
                    .font(.headline)
                    .foregroundColor(.white)
            }
            
            if isLoading {
                LiquidGlassCard {
                    VStack(spacing: 16) {
                        ProgressView()
                            .tint(AppColors.liquidPurple)
                        Text("Yorum yükleniyor...")
                            .font(.subheadline)
                            .foregroundColor(.white.opacity(0.6))
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 30)
                }
            } else if let text = content {
                LiquidGlassCard {
                    Text(text)
                        .font(.body)
                        .foregroundColor(.white.opacity(0.9))
                        .lineSpacing(6)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
            } else {
                LiquidGlassCard {
                    VStack(spacing: 12) {
                        Image(systemName: "exclamationmark.triangle")
                            .font(.title2)
                            .foregroundColor(.orange)
                        Text("Yorum yüklenemedi")
                            .font(.subheadline)
                            .foregroundColor(.white.opacity(0.6))
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 30)
                }
            }
        }
    }
    
    // MARK: - Helpers
    private var orbColor: Color {
        switch transit.planet.lowercased() {
        case "sun", "güneş": return .orange
        case "moon", "ay": return .white
        case "mercury", "merkür": return AppColors.liquidBlue
        case "venus", "venüs": return AppColors.liquidPink
        case "mars": return .red
        default: return AppColors.liquidPurple
        }
    }
    
    private func loadInterpretations() async {
        guard let birthData = birthData else { return }
        
        // Load Western interpretation
        isLoadingWestern = true
        if let result = await openAIClient.getWesternInterpretation(birthData: birthData, transit: transit) {
            await MainActor.run {
                self.westernInterpretation = result
                self.isLoadingWestern = false
            }
        } else {
            await MainActor.run {
                self.isLoadingWestern = false
            }
        }
        
        // Load Evolutionary interpretation
        isLoadingEvolutionary = true
        if let result = await openAIClient.getEvolutionaryInterpretation(birthData: birthData, transit: transit) {
            await MainActor.run {
                self.evolutionaryInterpretation = result
                self.isLoadingEvolutionary = false
            }
        } else {
            await MainActor.run {
                self.isLoadingEvolutionary = false
            }
        }
    }
}

#Preview {
    NavigationStack {
        TransitDetailView(
            transit: TransitInfo(planet: "Mars", aspect: "Square", house: 4, date: Date()),
            birthData: BirthData(date: Date(), timeHour: 12, timeMinute: 0, latitude: 41, longitude: 28, city: "İstanbul", timezone: "Europe/Istanbul")
        )
    }
}
