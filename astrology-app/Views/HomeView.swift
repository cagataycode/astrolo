//
//  HomeView.swift
//  astrology-app
//
//  Created by Cagatay Uslu on 10.03.26.
//  Updated for Black & White Design
//

import SwiftUI
import SwiftData

struct HomeView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var users: [User]
    @Query private var allCachedTransits: [CachedTransit]
    
    @StateObject private var astroService = AstroChartService.shared
    @StateObject private var openAIClient = OpenAIClient.shared
    
    @State private var transits: [TransitInfo] = []
    @State private var isLoading = true
    @State private var selectedTransit: TransitInfo?
    @State private var showTransitDetail = false
    @State private var refreshDate: Date?
    
    // Filter cached transits for today, sorted by date descending
    private var todayCachedTransits: [CachedTransit] {
        let calendar = Calendar.current
        return allCachedTransits
            .filter { calendar.isDateInToday($0.date) }
            .sorted { $0.date > $1.date }
    }
    
    var currentUser: User? {
        users.first
    }
    
    var birthData: BirthData? {
        currentUser?.birthData
    }
    
    var body: some View {
        ZStack {
            LiquidGlassBackground()
            
            ScrollView {
                VStack(spacing: 16) {
                    // Header section
                    headerSection

                    // Date pill
                    datePill

                    // Quick stats
                    if !transits.isEmpty {
                        quickStatsSection
                    }

                    // Energy orb header with refresh
                    energyHeader

                    // Transit cards
                    if transits.isEmpty && !isLoading {
                        emptyState
                    } else {
                        ForEach(Array(transits.enumerated()), id: \.offset) { index, transit in
                            NavigationLink(destination: TransitDetailView(transit: transit, birthData: birthData)) {
                                EnhancedTransitCard(transit: transit, index: index)
                            }
                            .buttonStyle(PlainButtonStyle())
                        }
                    }

                    // Cache status
                    if !todayCachedTransits.isEmpty {
                        cacheStatus
                    }

                    // Bottom padding for tab bar
                    Spacer(minLength: 80)
                }
                .padding(.horizontal, 20)
            }
            .refreshable {
                await refreshTransits()
            }
        }
        .onAppear {
            Task {
                await loadData()
            }
        }
    }
    
    // MARK: - Header Section
    private var headerSection: some View {
        HStack {
            VStack(alignment: .leading, spacing: 6) {
                Text(greeting)
                    .font(.subheadline)
                    .foregroundColor(AppColors.tertiaryText)
                Text(currentUser?.name ?? "Astrology")
                    .font(.system(size: 32, weight: .bold, design: .rounded))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [.white, .white.opacity(0.95)],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
            }
            
            Spacer()
            
            // Profile button
            NavigationLink(destination: NatalChartView()) {
                ZStack {
                    Circle()
                        .fill(.ultraThinMaterial)
                        .frame(width: 44, height: 44)
                    
                    MonochromeGradient()
                        .opacity(0.1)
                        .clipShape(Circle())
                        .frame(width: 44, height: 44)
                    
                    Image(systemName: "person.circle.fill")
                        .font(.system(size: 20))
                        .foregroundColor(.white)
                }
                .overlay(
                    Circle()
                        .stroke(Color.white.opacity(0.15), lineWidth: 1)
                )
            }
        }
        .padding(.top, 20)
    }
    
    // MARK: - Date Pill
    private var datePill: some View {
        HStack(spacing: 8) {
            Image(systemName: "calendar")
                .font(.system(size: 14, weight: .medium))
            Text(formattedDate)
                .font(.system(size: 14, weight: .medium))
        }
        .foregroundColor(AppColors.lightGray)
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
        .background(
            Capsule()
                .fill(.ultraThinMaterial)
        )
        .overlay(
            Capsule()
                .stroke(AppColors.borderWhite.opacity(1.5), lineWidth: 1)
        )
    }
    
    // MARK: - Quick Stats Section
    private var quickStatsSection: some View {
        HStack(spacing: 8) {
            QuickStatCard(
                icon: "star.fill",
                value: "\(transits.count)",
                label: "Active Transits"
            )
            
            QuickStatCard(
                icon: "moon.fill",
                value: String(birthData?.date.formatted(.dateTime.day().month()) ?? "-"),
                label: "Birth Date"
            )
        }
    }
    
    // MARK: - Energy Header
    private var energyHeader: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("Today's Energies")
                    .font(.headline)
                    .foregroundColor(.white)
                
                if let refreshDate = refreshDate {
                    Text("Updated \(refreshDate.formatted(date: .omitted, time: .shortened))")
                        .font(.caption2)
                        .foregroundColor(AppColors.quaternaryText)
                }
            }
            
            Spacer()
            
            Button(action: {
                Task {
                    await refreshTransits()
                }
            }) {
                ZStack {
                    Circle()
                        .fill(.ultraThinMaterial)
                        .frame(width: 36, height: 36)
                    
                    if isLoading {
                        ProgressView()
                            .tint(.white)
                            .scaleEffect(0.8)
                    } else {
                        Image(systemName: "arrow.clockwise")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(.white)
                    }
                }
                .overlay(
                    Circle()
                        .stroke(Color.white.opacity(0.1), lineWidth: 1)
                )
            }
            .disabled(isLoading)
        }
    }
    
    // MARK: - Empty State
    private var emptyState: some View {
        LiquidGlassCard {
            VStack(spacing: 20) {
                ZStack {
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [
                                    Color.white.opacity(0.1),
                                    Color.clear
                                ],
                                center: .center,
                                startRadius: 0,
                                endRadius: 60
                            )
                        )
                        .frame(width: 120, height: 120)
                    
                    Image(systemName: "star.slash")
                        .font(.system(size: 40))
                        .foregroundColor(AppColors.lightGray)
                }
                
                Text("No Active Transits")
                    .font(.title3)
                    .fontWeight(.semibold)
                    .foregroundColor(.white)
                
                Text("Check back tomorrow for new cosmic insights")
                    .font(.subheadline)
                    .foregroundColor(AppColors.tertiaryText)
                    .multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 20)
        }
    }
    
    // MARK: - Cache Status
    private var cacheStatus: some View {
        CompactGlassCard {
            HStack(spacing: 12) {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundColor(AppColors.success)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text("Using cached data")
                        .font(.caption)
                        .foregroundColor(AppColors.secondaryText)
                    Text("Last updated: \(todayCachedTransits.first?.date.formatted(date: .omitted, time: .shortened) ?? "")")
                        .font(.caption2)
                        .foregroundColor(AppColors.quaternaryText)
                }
                
                Spacer()
            }
        }
    }
    
    // MARK: - Data Loading
    private var greeting: String {
        let hour = Calendar.current.component(.hour, from: Date())
        if hour < 12 { return "Good morning" }
        if hour < 18 { return "Good afternoon" }
        return "Good evening"
    }
    
    private var formattedDate: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEEE, d MMMM"
        formatter.locale = Locale(identifier: "en_US")
        return formatter.string(from: Date())
    }
    
    private func loadData() async {
        isLoading = true

        // Clear expired cache on load
        await CacheService.shared.clearExpiredCache(in: modelContext)

        // Check for cached transits
        if let birthData = birthData {
            let todayTransits = await astroService.calculateDailyTransits(for: birthData, date: Date())

            await MainActor.run {
                self.transits = todayTransits
                self.isLoading = false
                self.refreshDate = Date()
            }
        } else {
            await MainActor.run {
                isLoading = false
            }
        }
    }
    
    private func refreshTransits() async {
        isLoading = true
        await loadData()
    }
}

// MARK: - Quick Stat Card
struct QuickStatCard: View {
    let icon: String
    let value: String
    let label: String
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 20, weight: .semibold))
                .foregroundColor(.white)
            
            Text(value)
                .font(.system(size: 22, weight: .bold))
                .foregroundColor(.white)
            
            Text(label)
                .font(.caption)
                .foregroundColor(AppColors.tertiaryText)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .background(
            ZStack {
                RoundedRectangle(cornerRadius: 16)
                    .fill(.ultraThinMaterial)
                
                MonochromeGradient()
                    .opacity(0.03)
                    .clipShape(RoundedRectangle(cornerRadius: 16))
            }
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color.white.opacity(0.08), lineWidth: 0.5)
        )
    }
}

// MARK: - Enhanced Transit Card
struct EnhancedTransitCard: View {
    let transit: TransitInfo
    let index: Int
    
    @State private var isPressed = false
    
    var body: some View {
        HStack(spacing: 16) {
            // Enhanced energy orb with glow
            ZStack {
                // Glow background
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [
                                orbColor.opacity(0.15),
                                Color.clear
                            ],
                            center: .center,
                            startRadius: 0,
                            endRadius: 40
                        )
                    )
                    .frame(width: 70, height: 70)
                
                EnergyOrb(planet: transit.planet, size: 50)
            }
            
            // Info
            VStack(alignment: .leading, spacing: 6) {
                HStack(spacing: 8) {
                    Text(transit.planet)
                        .font(.headline)
                        .foregroundColor(.white)
                    
                    Spacer()
                    
                    // Aspect badge
                    Text(transit.aspect)
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(.black)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .background(
                            Capsule()
                                .fill(Color.white.opacity(0.9))
                        )
                        .overlay(
                            Capsule()
                                .stroke(Color.white.opacity(0.5), lineWidth: 1)
                        )
                }
                
                // House badge
                HStack(spacing: 6) {
                    Image(systemName: "house.fill")
                        .font(.system(size: 10))
                        .foregroundColor(AppColors.lightGray)
                    Text("\(transit.house). House")
                        .font(.subheadline)
                        .foregroundColor(AppColors.secondaryText)
                }
            }
            
            Spacer()
            
            Image(systemName: "chevron.right")
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(AppColors.quaternaryText)
        }
        .padding(16)
        .background(
            ZStack {
                RoundedRectangle(cornerRadius: 18)
                    .fill(.ultraThinMaterial)
                
                MonochromeGradient()
                    .opacity(0.02)
                    .clipShape(RoundedRectangle(cornerRadius: 18))
                
                // Highlight on left
                RoundedRectangle(cornerRadius: 18)
                    .fill(Color.white.opacity(0.04))
                    .frame(width: 4)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        )
        .overlay(
            RoundedRectangle(cornerRadius: 18)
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
        .shadow(
            color: Color.black.opacity(0.1),
            radius: 12,
            x: 0,
            y: 6
        )
        .scaleEffect(isPressed ? 0.98 : 1.0)
        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isPressed)
        .onLongPressGesture(minimumDuration: 0) {
            withAnimation {
                isPressed = true
            }
        }
    }
    
    private var orbColor: Color {
        switch transit.planet.lowercased() {
        case "sun", "güneş": return .white
        case "moon", "ay": return AppColors.lightGray
        case "mercury", "merkür": return AppColors.offWhite
        case "venus", "venüs": return AppColors.lightGray.opacity(0.9)
        case "mars": return AppColors.mediumGray
        default: return Color.white.opacity(0.8)
        }
    }
}

#Preview {
    NavigationStack {
        HomeView()
    }
    .modelContainer(for: [User.self, BirthData.self, CachedTransit.self, UserSettings.self])
}
