//
//  ContentView.swift
//  astrology-app
//
//  Created by Cagatay Uslu on 10.03.26.
//

import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var users: [User]
    
    @State private var hasCompletedOnboarding: Bool
    @State private var selectedTab: TabItem = .home
    
    init() {
        let onboardingCompleted = UserDefaults.standard.bool(forKey: "hasCompletedOnboarding")
        _hasCompletedOnboarding = State(initialValue: onboardingCompleted)
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                AppColors.darkBackground.ignoresSafeArea()
                
                if !hasCompletedOnboarding {
                    OnboardingView(hasCompletedOnboarding: $hasCompletedOnboarding)
                } else if users.isEmpty {
                    BirthDataInputView(hasCompletedOnboarding: $hasCompletedOnboarding)
                } else {
                    MainTabView(selectedTab: $selectedTab)
                }
            }
            .navigationBarHidden(true)
            .onChange(of: hasCompletedOnboarding) { _, newValue in
                UserDefaults.standard.set(newValue, forKey: "hasCompletedOnboarding")
            }
        }
    }
}

struct MainTabView: View {
    @Binding var selectedTab: TabItem
    @Environment(\.modelContext) private var modelContext
    @Query private var users: [User]
    
    var currentUser: User? {
        users.first
    }
    
    var birthData: BirthData? {
        currentUser?.birthData
    }
    
    var body: some View {
        ZStack {
            // Content based on selected tab
            Group {
                switch selectedTab {
                case .home:
                    HomeView()
                case .chart:
                    ChartView(birthData: birthData)
                case .profile:
                    SettingsView()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            
            // Floating tab bar at bottom
            VStack {
                Spacer()
                LiquidGlassTabBar(selectedTab: $selectedTab)
                    .padding(.bottom, 8)
            }
        }
    }
}

// MARK: - Chart View (Placeholder)

struct ChartView: View {
    let birthData: BirthData?
    
    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Header
                VStack(spacing: 16) {
                    EnergyOrb(planet: "Güneş", size: 80)
                    
                    Text("Doğum Haritan")
                        .font(.system(size: 28, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                    
                    if let birthData = birthData {
                        Text("\(birthData.city) • \(birthData.date.formatted(date: .abbreviated, time: .omitted))")
                            .font(.subheadline)
                            .foregroundColor(.white.opacity(0.7))
                    }
                }
                .padding(.top, 40)
                
                // Chart placeholder
                GlassCard {
                    VStack(spacing: 16) {
                        Image(systemName: "star.circle")
                            .font(.system(size: 60))
                            .foregroundColor(AppColors.liquidPurple)
                        
                        Text("Harita Yakında")
                            .font(.headline)
                            .foregroundColor(.white)
                        
                        Text("Detaylı doğum haritası analimi yakında eklenecek")
                            .font(.subheadline)
                            .foregroundColor(.white.opacity(0.7))
                            .multilineTextAlignment(.center)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 40)
                }
                .padding(.horizontal, 20)
                
                Spacer(minLength: 100)
            }
        }
    }
}

#Preview {
    ContentView()
        .modelContainer(for: [User.self, BirthData.self, CachedTransit.self, UserSettings.self])
}
