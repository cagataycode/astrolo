//
//  SettingsView.swift
//  astrology-app
//
//  Created by Cagatay Uslu on 10.03.26.
//

import SwiftUI
import SwiftData

struct SettingsView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var users: [User]
    
    @State private var showDeleteConfirmation = false
    
    var currentUser: User? {
        users.first
    }
    
    var body: some View {
        ZStack {
            LiquidGlassBackground()
            
            ScrollView {
                VStack(spacing: 16) {
                    // Profile section
                    profileSection

                    // Settings options
                    settingsSection

                    // App info
                    appInfoSection
                }
                .padding(.horizontal, 20)
                .padding(.top, 10)
            }
        }
        .navigationTitle("Settings")
        .navigationBarTitleDisplayMode(.large)
        .navigationBarHidden(true)
    }
    
    // MARK: - Profile Section
    private var profileSection: some View {
        LiquidGlassCard {
            VStack(spacing: 12) {
                // Energy orb with glow
                ZStack {
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [
                                    AppColors.liquidGold.opacity(0.3),
                                    Color.clear
                                ],
                                center: .center,
                                startRadius: 0,
                                endRadius: 50
                            )
                        )
                        .frame(width: 100, height: 100)

                    EnergyOrb(planet: "sun", size: 60)
                }

                Text(currentUser?.name ?? "User")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundStyle(
                        LinearGradient(
                            colors: [.white, .white.opacity(0.9)],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )

                if let birthData = currentUser?.birthData {
                    VStack(spacing: 4) {
                        HStack(spacing: 4) {
                            Image(systemName: "mappin.and.ellipse")
                                .font(.system(size: 12))
                            Text(birthData.city)
                                .font(.subheadline)
                                .foregroundColor(AppColors.liquidBlue)
                        }
                        
                        Text(birthData.date.formatted(date: .abbreviated, time: .omitted))
                            .font(.caption)
                            .foregroundColor(.white.opacity(0.6))
                    }
                }
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 24)
        }
    }
    
    // MARK: - Settings Section
    private var settingsSection: some View {
        VStack(spacing: 16) {
            HStack {
                Text("Preferences")
                    .font(.headline)
                    .foregroundColor(.white)
                Spacer()
            }
            .padding(.horizontal, 4)
            
            // Preferred Ekol
            if let settings = currentUser?.settings {
                Button {
                    let newEkol = settings.preferredEkol == "Western" ? "Evolutionary" : "Western"
                    settings.preferredEkol = newEkol
                    try? modelContext.save()
                } label: {
                    EnhancedSettingsRow(
                        icon: "globe",
                        title: "Preferred Ekol",
                        subtitle: settings.preferredEkol,
                        iconColor: AppColors.liquidBlue
                    )
                }
            }
            
            // Notifications
            if let settings = currentUser?.settings {
                Toggle(isOn: Binding(
                    get: { settings.notificationsEnabled },
                    set: { newValue in
                        settings.notificationsEnabled = newValue
                        try? modelContext.save()
                    }
                )) {
                    EnhancedSettingsRow(
                        icon: "bell.fill",
                        title: "Notifications",
                        subtitle: settings.notificationsEnabled ? "On" : "Off",
                        iconColor: AppColors.liquidPink,
                        showChevron: false
                    )
                }
                .tint(AppColors.liquidPurple)
            }
            
            // Auto Refresh Cache
            if let settings = currentUser?.settings {
                Toggle(isOn: Binding(
                    get: { settings.autoRefreshCache },
                    set: { newValue in
                        settings.autoRefreshCache = newValue
                        try? modelContext.save()
                    }
                )) {
                    EnhancedSettingsRow(
                        icon: "arrow.clockwise",
                        title: "Auto Refresh",
                        subtitle: settings.autoRefreshCache ? "On" : "Off",
                        iconColor: AppColors.liquidBlue,
                        showChevron: false
                    )
                }
                .tint(AppColors.liquidPurple)
            }
            
            // Clear cache
            Button {
                Task { @MainActor in
                    await CacheService.shared.clearExpiredCache(in: modelContext)
                }
            } label: {
                EnhancedSettingsRow(
                    icon: "trash.fill",
                    title: "Clear Cache",
                    subtitle: "Clear expired cache",
                    iconColor: .orange
                )
            }
        }
    }
    
    // MARK: - App Info Section
    private var appInfoSection: some View {
        LiquidGlassCard {
            VStack(spacing: 16) {
                HStack {
                    Text("About")
                        .font(.headline)
                        .foregroundColor(.white)
                    Spacer()
                }
                
                Divider()
                    .background(.white.opacity(0.1))
                
                HStack {
                    Text("Version")
                        .foregroundColor(.white.opacity(0.6))
                    Spacer()
                    Text("1.0.0")
                        .foregroundColor(.white)
                }
                
                HStack {
                    Text("Build")
                        .foregroundColor(.white.opacity(0.6))
                    Spacer()
                    Text("2026.03.10")
                        .foregroundColor(.white)
                }
            }
        }
    }
}

// MARK: - Enhanced Settings Row
struct EnhancedSettingsRow: View {
    let icon: String
    let title: String
    let subtitle: String
    let iconColor: Color
    var showChevron: Bool = true
    
    @State private var isPressed = false
    
    var body: some View {
        HStack(spacing: 14) {
            // Icon with glow
            ZStack {
                Circle()
                    .fill(iconColor.opacity(0.15))
                    .frame(width: 38, height: 38)
                
                Image(systemName: icon)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(iconColor)
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(.white)
                Text(subtitle)
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.5))
            }
            
            Spacer()
            
            if showChevron {
                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.white.opacity(0.3))
            }
        }
        .padding(14)
        .background(
            ZStack {
                RoundedRectangle(cornerRadius: 16)
                    .fill(.ultraThinMaterial)
                
                LiquidGradient()
                    .opacity(0.03)
                    .clipShape(RoundedRectangle(cornerRadius: 16))
            }
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(
                    LinearGradient(
                        colors: [
                            Color.white.opacity(0.08),
                            Color.white.opacity(0.03)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1
                )
        )
        .shadow(color: Color.black.opacity(0.04), radius: 8, x: 0, y: 4)
        .scaleEffect(isPressed ? 0.98 : 1.0)
        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isPressed)
        .onLongPressGesture(minimumDuration: 0) {
            isPressed = true
        }
    }
}

#Preview {
    NavigationStack {
        SettingsView()
    }
    .modelContainer(for: [User.self, BirthData.self, CachedTransit.self, UserSettings.self])
}
