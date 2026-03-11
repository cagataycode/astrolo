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
                    NatalChartView()
                case .profile:
                    SettingsView()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            
            // Floating tab bar at bottom
            VStack {
                Spacer()
                EnhancedLiquidGlassTabBar(selectedTab: $selectedTab)
                    .padding(.bottom, 8)
            }
        }
    }
}

#Preview {
    ContentView()
        .modelContainer(for: [User.self, BirthData.self, CachedTransit.self, UserSettings.self])
}
