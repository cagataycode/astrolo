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
            AppColors.darkBackground.ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 24) {
                    // Profile section
                    profileSection
                    
                    // Settings options
                    settingsSection
                    
                    // App info
                    appInfoSection
                }
                .padding(.horizontal, 20)
                .padding(.top, 20)
            }
        }
        .navigationTitle("Ayarlar")
        .navigationBarTitleDisplayMode(.large)
    }
    
    private var profileSection: some View {
        GlassCard {
            VStack(spacing: 16) {
                EnergyOrb(planet: "sun", size: 60)
                
                Text(currentUser?.name ?? "Kullanıcı")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                
                if let birthData = currentUser?.birthData {
                    VStack(spacing: 4) {
                        Text(birthData.city)
                            .font(.subheadline)
                            .foregroundColor(AppColors.liquidBlue)
                        Text(birthData.date.formatted(date: .abbreviated, time: .omitted))
                            .font(.caption)
                            .foregroundColor(.white.opacity(0.7))
                    }
                }
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 20)
        }
    }
    
    private var settingsSection: some View {
        VStack(spacing: 12) {
            // Preferred Ekol
            if let settings = currentUser?.settings {
                Button {
                    let newEkol = settings.preferredEkol == "Batı" ? "Evrim" : "Batı"
                    settings.preferredEkol = newEkol
                    try? modelContext.save()
                } label: {
                    SettingsRow(
                        icon: "globe",
                        title: "Tercih Edilen Ekol",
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
                    SettingsRow(icon: "bell.fill", title: "Bildirimler", subtitle: settings.notificationsEnabled ? "Açık" : "Kapalı", iconColor: AppColors.liquidPink)
                }
                .tint(AppColors.liquidPurple)
            }
            
            // Clear cache
            Button {
                Task {
                    await CacheService.shared.clearExpiredCache(in: modelContext)
                }
            } label: {
                SettingsRow(icon: "trash.fill", title: "Cache Temizle", subtitle: "Süresi dolmuş önbelleği temizle", iconColor: .orange)
            }
        }
    }
    
    private var appInfoSection: some View {
        GlassCard {
            VStack(spacing: 12) {
                HStack {
                    Text("Uygulama")
                        .font(.headline)
                        .foregroundColor(.white)
                    Spacer()
                }
                
                Divider()
                    .background(.gray.opacity(0.3))
                
                HStack {
                    Text("Versiyon")
                        .foregroundColor(.white.opacity(0.7))
                    Spacer()
                    Text("1.0.0")
                        .foregroundColor(.white)
                }
            }
        }
    }
}

struct SettingsRow: View {
    let icon: String
    let title: String
    let subtitle: String
    let iconColor: Color
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundColor(iconColor)
                .frame(width: 30)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.body)
                    .foregroundColor(.white)
                Text(subtitle)
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.6))
            }
            
            Spacer()
            
            Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundColor(.gray)
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(AppColors.glassWhite)
        )
    }
}

#Preview {
    NavigationStack {
        SettingsView()
    }
    .modelContainer(for: [User.self, BirthData.self, CachedTransit.self, UserSettings.self])
}
