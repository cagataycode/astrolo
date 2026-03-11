//
//  BirthDataInputView.swift
//  astrology-app
//
//  Created by Cagatay Uslu on 10.03.26.
//

import SwiftUI
import SwiftData

struct BirthDataInputView: View {
    @Environment(\.modelContext) private var modelContext
    @Binding var hasCompletedOnboarding: Bool
    
    @State private var name = ""
    @State private var birthDate = Date()
    @State private var birthTime = Date()
    @State private var city = ""
    @State private var latitude: Double = 41.0082 // Istanbul default
    @State private var longitude: Double = 28.9784
    @State private var selectedTimezone = "Europe/Istanbul"
    
    let timezones = ["Europe/Istanbul", "Europe/London", "Europe/Paris", "America/New_York", "America/Los_Angeles", "Asia/Tokyo", "Australia/Sydney"]
    
    var body: some View {
        ZStack {
            LiquidGlassBackground()
            
            ScrollView {
                VStack(spacing: 16) {
                    // Header
                    headerSection

                    // Form sections
                    formSection

                    // Save Button
                    LiquidGlassPrimaryButton(title: "Kaydet ve Devam Et", icon: "arrow.right") {
                        saveBirthData()
                    }
                    .padding(.top, 8)

                    // Skip for now with default data
                    Button("Şimdilik atla") {
                        createDefaultUser()
                        hasCompletedOnboarding = true
                    }
                    .foregroundColor(.white.opacity(0.4))
                    .font(.system(size: 14, weight: .medium))
                    .padding(.bottom, 20)
                }
                .padding(.horizontal, 20)
            }
        }
        .navigationBarHidden(true)
    }
    
    // MARK: - Header Section
    private var headerSection: some View {
        VStack(spacing: 12) {
            Text("Doğum Bilgilerin")
                .font(.system(size: 32, weight: .bold, design: .rounded))
                .foregroundStyle(
                    LinearGradient(
                        colors: [.white, .white.opacity(0.9)],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
            
            Text("Natal haritanı oluşturmak için bilgilerini girmelisin")
                .font(.subheadline)
                .foregroundColor(.white.opacity(0.6))
                .multilineTextAlignment(.center)
        }
        .padding(.top, 20)
    }
    
    // MARK: - Form Section
    private var formSection: some View {
        VStack(spacing: 20) {
            // Name
            GlassTextField(
                title: "İsmin",
                text: $name,
                placeholder: "Adın",
                icon: "person.fill"
            )
            
            // Birth Date
            GlassCard {
                VStack(alignment: .leading, spacing: 12) {
                    Text("Doğum Tarihi")
                        .font(.caption)
                        .foregroundColor(AppColors.liquidPurple)
                        .fontWeight(.medium)
                    
                    DatePicker("", selection: $birthDate, displayedComponents: .date)
                        .datePickerStyle(.graphical)
                        .colorScheme(.dark)
                        .tint(AppColors.liquidPurple)
                }
            }
            
            // Birth Time
            GlassCard {
                VStack(alignment: .leading, spacing: 12) {
                    Text("Doğum Saati")
                        .font(.caption)
                        .foregroundColor(AppColors.liquidPurple)
                        .fontWeight(.medium)
                    
                    DatePicker("", selection: $birthTime, displayedComponents: .hourAndMinute)
                        .datePickerStyle(.wheel)
                        .colorScheme(.dark)
                        .tint(AppColors.liquidPurple)
                }
            }
            
            // City / Location
            GlassCard {
                VStack(alignment: .leading, spacing: 16) {
                    Text("Doğum Yeri")
                        .font(.caption)
                        .foregroundColor(AppColors.liquidPurple)
                        .fontWeight(.medium)
                    
                    GlassTextField(
                        title: "",
                        text: $city,
                        placeholder: "Şehir",
                        icon: "location.fill"
                    )
                    
                    // Coordinates display
                    HStack(spacing: 20) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Enlem")
                                .font(.caption2)
                                .foregroundColor(.white.opacity(0.4))
                            Text(String(format: "%.4f°", latitude))
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(.white)
                        }
                        
                        Spacer()
                        
                        VStack(alignment: .trailing, spacing: 4) {
                            Text("Boylam")
                                .font(.caption2)
                                .foregroundColor(.white.opacity(0.4))
                            Text(String(format: "%.4f°", longitude))
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(.white)
                        }
                    }
                    .padding(.vertical, 8)
                    .padding(.horizontal, 12)
                    .background(
                        RoundedRectangle(cornerRadius: 10)
                            .fill(.ultraThinMaterial)
                    )
                    
                    // Location presets
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Hızlı seçim")
                            .font(.caption2)
                            .foregroundColor(.white.opacity(0.4))
                        
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 10) {
                                LocationPreset(title: "İstanbul", lat: 41.0082, lon: 28.9784) {
                                    selectLocation(41.0082, 28.9784, "İstanbul")
                                }
                                LocationPreset(title: "Ankara", lat: 39.9334, lon: 32.8597) {
                                    selectLocation(39.9334, 32.8597, "Ankara")
                                }
                                LocationPreset(title: "İzmir", lat: 38.4237, lon: 27.1428) {
                                    selectLocation(38.4237, 27.1428, "İzmir")
                                }
                                LocationPreset(title: "London", lat: 51.5074, lon: -0.1278) {
                                    selectLocation(51.5074, -0.1278, "London")
                                }
                                LocationPreset(title: "New York", lat: 40.7128, lon: -74.0060) {
                                    selectLocation(40.7128, -74.0060, "New York")
                                }
                            }
                            .padding(.vertical, 4)
                        }
                    }
                }
            }
        }
    }
    
    // MARK: - Helper Methods
    private func selectLocation(_ lat: Double, _ lon: Double, _ cityName: String) {
        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
            latitude = lat
            longitude = lon
            city = cityName
        }
    }
    
    private func saveBirthData() {
        let calendar = Calendar.current
        let hour = calendar.component(.hour, from: birthTime)
        let minute = calendar.component(.minute, from: birthTime)
        
        let birthData = BirthData(
            date: birthDate,
            timeHour: hour,
            timeMinute: minute,
            latitude: latitude,
            longitude: longitude,
            city: city.isEmpty ? "Unknown" : city,
            timezone: selectedTimezone
        )
        
        let settings = UserSettings()
        
        let user = User(name: name)
        user.birthData = birthData
        user.settings = settings
        birthData.user = user
        
        modelContext.insert(user)
        modelContext.insert(birthData)
        modelContext.insert(settings)
        
        do {
            try modelContext.save()
            hasCompletedOnboarding = true
        } catch {
            print("Failed to save: \(error)")
        }
    }
    
    private func createDefaultUser() {
        let birthData = BirthData(
            date: Date(),
            timeHour: 12,
            timeMinute: 0,
            latitude: 41.0082,
            longitude: 28.9784,
            city: "İstanbul",
            timezone: "Europe/Istanbul"
        )
        
        let settings = UserSettings()
        let user = User()
        
        user.birthData = birthData
        user.settings = settings
        birthData.user = user
        
        modelContext.insert(user)
        modelContext.insert(birthData)
        modelContext.insert(settings)
        
        try? modelContext.save()
    }
}

// MARK: - Location Preset Component
struct LocationPreset: View {
    let title: String
    let lat: Double
    let lon: Double
    let action: () -> Void
    
    @State private var isPressed = false
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 13, weight: .medium))
                .foregroundColor(.white)
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .background(
                    ZStack {
                        RoundedRectangle(cornerRadius: 12)
                            .fill(.ultraThinMaterial)
                        
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color.white.opacity(0.05))
                    }
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color.white.opacity(0.1), lineWidth: 1)
                )
        }
        .scaleEffect(isPressed ? 0.95 : 1.0)
        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isPressed)
        .onLongPressGesture(minimumDuration: 0) {
            isPressed = true
        }
    }
}

#Preview {
    BirthDataInputView(hasCompletedOnboarding: .constant(false))
        .modelContainer(for: [User.self, BirthData.self, CachedTransit.self, UserSettings.self])
}
