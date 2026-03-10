//
//  TransitDetailView.swift
//  astrology-app
//
//  Created by Cagatay Uslu on 10.03.26.
//

import SwiftUI
import SwiftData

struct TransitDetailView: View {
    @Environment(\.modelContext) private var modelContext
    
    let transit: TransitInfo
    let birthData: BirthData?
    
    @StateObject private var openAIClient = OpenAIClient.shared
    
    @State private var westernInterpretation: String?
    @State private var evolutionaryInterpretation: String?
    @State private var isLoadingWestern = false
    @State private var isLoadingEvolutionary = false
    
    var body: some View {
        ZStack {
            AppColors.darkBackground.ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 24) {
                    // Header with orb
                    VStack(spacing: 16) {
                        EnergyOrb(planet: transit.planet, size: 100)
                        
                        Text(transit.planet)
                            .font(.system(size: 32, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                        
                        HStack(spacing: 12) {
                            Text(transit.aspect)
                                .font(.title3)
                                .foregroundColor(AppColors.liquidPink)
                            Text("\(transit.house). Ev")
                                .font(.title3)
                                .foregroundColor(AppColors.liquidBlue)
                        }
                    }
                    .padding(.top, 20)
                    
                    // Western Interpretation
                    interpretationSection(
                        title: "Batı Astrolojisi",
                        icon: "globe",
                        color: AppColors.liquidPurple,
                        interpretation: westernInterpretation,
                        isLoading: isLoadingWestern
                    ) {
                        loadWesternInterpretation()
                    }
                    
                    // Evolutionary Interpretation
                    interpretationSection(
                        title: "Evrimsel Astrolojisi",
                        icon: "arrow.triangle.2.circlepath",
                        color: AppColors.liquidBlue,
                        interpretation: evolutionaryInterpretation,
                        isLoading: isLoadingEvolutionary
                    ) {
                        loadEvolutionaryInterpretation()
                    }
                    
                    // "Bana Uydu" button
                    GlassButton("Bana Uydu", icon: "heart.fill") {
                        saveToUserPreferences()
                    }
                    .padding(.top, 10)
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 40)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
    }
    
    private func interpretationSection(
        title: String,
        icon: String,
        color: Color,
        interpretation: String?,
        isLoading: Bool,
        onLoad: @escaping () -> Void
    ) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: icon)
                    .foregroundColor(color)
                Text(title)
                    .font(.headline)
                    .foregroundColor(.white)
            }
            
            if isLoading {
                HStack {
                    Spacer()
                    VStack(spacing: 8) {
                        ProgressView()
                            .tint(color)
                        Text("Yorum alınıyor...")
                            .font(.caption)
                            .foregroundColor(.gray)
                    }
                    Spacer()
                }
                .padding(.vertical, 30)
            } else if let text = interpretation {
                GlassCard {
                    Text(text)
                        .font(.body)
                        .foregroundColor(.white)
                        .lineSpacing(6)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
            } else {
                GlassButtonOutline("Yorumu Getir", icon: "arrow.clockwise") {
                    onLoad()
                }
            }
        }
        .padding(.top, 10)
    }
    
    private func loadWesternInterpretation() {
        guard let birthData = birthData else { return }
        
        isLoadingWestern = true
        
        Task {
            // Check cache first
            if let cached = await CacheService.shared.getCachedTransit(
                for: transit.date,
                planet: transit.planet,
                aspect: transit.aspect,
                ekol: "Batı",
                in: modelContext
            ) {
                self.westernInterpretation = cached.interpretation
                self.isLoadingWestern = false
                return
            }
            
            // Fetch from API
            let interpretation = await openAIClient.getWesternInterpretation(
                birthData: birthData,
                transit: transit
            )
            
            self.westernInterpretation = interpretation
            self.isLoadingWestern = false
            
            // Cache it
            if let text = interpretation {
                let cachedTransit = CachedTransit(
                    date: transit.date,
                    planet: transit.planet,
                    aspect: transit.aspect,
                    house: transit.house,
                    interpretation: text,
                    ekol: "Batı",
                    expiresAt: await CacheService.shared.createExpirationDate()
                )
                await CacheService.shared.cacheTransit(cachedTransit, in: modelContext)
            }
        }
    }
    
    private func loadEvolutionaryInterpretation() {
        guard let birthData = birthData else { return }
        
        isLoadingEvolutionary = true
        
        Task {
            if let cached = await CacheService.shared.getCachedTransit(
                for: transit.date,
                planet: transit.planet,
                aspect: transit.aspect,
                ekol: "Evrim",
                in: modelContext
            ) {
                self.evolutionaryInterpretation = cached.interpretation
                self.isLoadingEvolutionary = false
                return
            }
            
            let interpretation = await openAIClient.getEvolutionaryInterpretation(
                birthData: birthData,
                transit: transit
            )
            
            self.evolutionaryInterpretation = interpretation
            self.isLoadingEvolutionary = false
            
            if let text = interpretation {
                let cachedTransit = CachedTransit(
                    date: transit.date,
                    planet: transit.planet,
                    aspect: transit.aspect,
                    house: transit.house,
                    interpretation: text,
                    ekol: "Evrim",
                    expiresAt: await CacheService.shared.createExpirationDate()
                )
                await CacheService.shared.cacheTransit(cachedTransit, in: modelContext)
            }
        }
    }
    
    private func saveToUserPreferences() {
        // This would update user's preferred ekol based on their choice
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
