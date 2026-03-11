//
//  ContentView.swift
//  astrology-app
//
//  Created by Cagatay Uslu on 10.03.26.
//  Updated with GlassTabView (UnionTabView 1:1 style)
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
        GlassTabView(selection: $selectedTab, tabs: TabItem.allCases) {
            HomeView()
                .glassTab(TabItem.home)
            NatalChartView()
                .glassTab(TabItem.chart)
            SettingsView()
                .glassTab(TabItem.profile)
        } item: { tab, isSelected in
            TabItemContent(tab: tab, isSelected: isSelected)
        }
        .preferredColorScheme(.dark)
    }
}

#Preview {
    ContentView()
        .modelContainer(for: [User.self, BirthData.self, CachedTransit.self, UserSettings.self])
}
