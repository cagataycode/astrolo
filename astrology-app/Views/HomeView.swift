//
//  HomeView.swift
//  astrology-app
//
//  Created by Cagatay Uslu on 10.03.26.
//

import SwiftUI
import SwiftData

struct HomeView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var users: [User]
    
    @StateObject private var astroService = AstroChartService.shared
    @StateObject private var openAIClient = OpenAIClient.shared
    
    @State private var transits: [TransitInfo] = []
    @State private var cachedTransits: [CachedTransit] = []
    @State private var isLoading = true
    @State private var selectedTransit: TransitInfo?
    @State private var showTransitDetail = false
    
    var currentUser: User? {
        users.first
    }
    
    var birthData: BirthData? {
        currentUser?.birthData
    }
    
    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Header
                VStack(alignment: .leading, spacing: 4) {
                    Text(greeting)
                        .font(.subheadline)
                        .foregroundColor(.white.opacity(0.7))
                    Text(currentUser?.name ?? "Astroloji")
                        .font(.system(size: 28, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 20)
                .padding(.top, 20)
                
                // Date
                Text(formattedDate)
                    .font(.caption)
                    .foregroundColor(AppColors.liquidBlue)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 20)
                
                // Energy orb header
                HStack {
                    Text("Bugünün Enerjileri")
                        .font(.headline)
                        .foregroundColor(.white)
                    Spacer()
                    if isLoading {
                        ProgressView()
                            .tint(AppColors.liquidPurple)
                            .scaleEffect(0.8)
                    }
                }
                .padding(.horizontal, 20)
                
                // Transit cards
                if transits.isEmpty && !isLoading {
                    emptyState
                } else {
                    ForEach(Array(transits.enumerated()), id: \.offset) { index, transit in
                        NavigationLink(destination: TransitDetailView(transit: transit, birthData: birthData)) {
                            TransitCard(transit: transit, index: index)
                        }
                    }
                }
                
                // Cache status
                if !cachedTransits.isEmpty {
                    VStack(spacing: 4) {
                        HStack {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundColor(.green)
                            Text("Cache aktif")
                                .font(.caption)
                                .foregroundColor(.white.opacity(0.6))
                        }
                        Text("Son güncelleme: \(cachedTransits.first?.date.formatted(date: .omitted, time: .shortened) ?? "")")
                            .font(.caption2)
                            .foregroundColor(.gray)
                    }
                    .padding(.top, 10)
                }
                
                // Bottom padding for tab bar
                Spacer(minLength: 100)
            }
            .padding(.bottom, 30)
        }
        .onAppear {
            loadData()
        }
    }
    
    private var greeting: String {
        let hour = Calendar.current.component(.hour, from: Date())
        if hour < 12 { return "Günaydın" }
        if hour < 18 { return "İyi günler" }
        return "İyi akşamlar"
    }
    
    private var formattedDate: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEEE, d MMMM"
        formatter.locale = Locale(identifier: "tr_TR")
        return formatter.string(from: Date())
    }
    
    private var emptyState: some View {
        GlassCard {
            VStack(spacing: 16) {
                Image(systemName: "star.slash")
                    .font(.system(size: 40))
                    .foregroundColor(AppColors.liquidPurple)
                Text("Bugün aktif transit yok")
                    .font(.headline)
                    .foregroundColor(.white)
                Text("Yarın tekrar kontrol et!")
                    .font(.subheadline)
                    .foregroundColor(.white.opacity(0.7))
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 40)
        }
        .padding(.horizontal, 20)
    }
    
    private func loadData() {
        isLoading = true
        
        // Clear expired cache on load
        Task {
            await CacheService.shared.clearExpiredCache(in: modelContext)
        }
        
        // Check for cached transits
        if let birthData = birthData {
            Task {
                let todayTransits = await astroService.calculateDailyTransits(for: birthData, date: Date())
                
                await MainActor.run {
                    self.transits = todayTransits
                    self.isLoading = false
                }
            }
        } else {
            isLoading = false
        }
    }
}

struct TransitCard: View {
    let transit: TransitInfo
    let index: Int
    
    var body: some View {
        HStack(spacing: 16) {
            // Energy orb
            EnergyOrb(planet: transit.planet, size: 50)
            
            // Info
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(transit.planet)
                        .font(.headline)
                        .foregroundColor(.white)
                    Text(transit.aspect)
                        .font(.subheadline)
                        .foregroundColor(AppColors.liquidPink)
                }
                Text("\(transit.house). Ev")
                    .font(.caption)
                    .foregroundColor(AppColors.liquidBlue)
            }
            
            Spacer()
            
            Image(systemName: "chevron.right")
                .foregroundColor(.gray)
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(AppColors.glassWhite)
        )
        .padding(.horizontal, 20)
    }
}

#Preview {
    HomeView()
        .modelContainer(for: [User.self, BirthData.self, CachedTransit.self, UserSettings.self])
}
