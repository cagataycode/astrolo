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
            AppColors.darkBackground.ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 24) {
                    // Header
                    VStack(spacing: 8) {
                        Text("Doğum Bilgilerin")
                            .font(.system(size: 28, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                        
                        Text("Natal haritanı oluşturmak için bilgilerini girmelisin")
                            .font(.subheadline)
                            .foregroundColor(.white.opacity(0.7))
                    }
                    .padding(.top, 20)
                    
                    // Name
                    GlassCard {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("İsmin")
                                .font(.caption)
                                .foregroundColor(AppColors.liquidPurple)
                            TextField("Adın", text: $name)
                                .textFieldStyle(PlainTextFieldStyle())
                                .foregroundColor(.white)
                        }
                    }
                    
                    // Birth Date
                    GlassCard {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Doğum Tarihi")
                                .font(.caption)
                                .foregroundColor(AppColors.liquidPurple)
                            DatePicker("", selection: $birthDate, displayedComponents: .date)
                                .datePickerStyle(.graphical)
                                .colorScheme(.dark)
                                .tint(AppColors.liquidPurple)
                        }
                    }
                    
                    // Birth Time
                    GlassCard {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Doğum Saati")
                                .font(.caption)
                                .foregroundColor(AppColors.liquidPurple)
                            DatePicker("", selection: $birthTime, displayedComponents: .hourAndMinute)
                                .datePickerStyle(.wheel)
                                .colorScheme(.dark)
                                .tint(AppColors.liquidPurple)
                        }
                    }
                    
                    // City / Location
                    GlassCard {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Doğum Yeri")
                                .font(.caption)
                                .foregroundColor(AppColors.liquidPurple)
                            
                            TextField("Şehir", text: $city)
                                .textFieldStyle(PlainTextFieldStyle())
                                .foregroundColor(.white)
                            
                            HStack {
                                VStack(alignment: .leading) {
                                    Text("Enlem")
                                        .font(.caption2)
                                        .foregroundColor(.gray)
                                    Text(String(format: "%.4f", latitude))
                                        .foregroundColor(.white)
                                }
                                Spacer()
                                VStack(alignment: .trailing) {
                                    Text("Boylam")
                                        .font(.caption2)
                                        .foregroundColor(.gray)
                                    Text(String(format: "%.4f", longitude))
                                        .foregroundColor(.white)
                                }
                            }
                            
                            // Simple location presets
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 8) {
                                    LocationButton(title: "İstanbul", lat: 41.0082, lon: 28.9784) {
                                        latitude = 41.0082
                                        longitude = 28.9784
                                        city = "İstanbul"
                                    }
                                    LocationButton(title: "Ankara", lat: 39.9334, lon: 32.8597) {
                                        latitude = 39.9334
                                        longitude = 32.8597
                                        city = "Ankara"
                                    }
                                    LocationButton(title: "İzmir", lat: 38.4237, lon: 27.1428) {
                                        latitude = 38.4237
                                        longitude = 27.1428
                                        city = "İzmir"
                                    }
                                    LocationButton(title: "London", lat: 51.5074, lon: -0.1278) {
                                        latitude = 51.5074
                                        longitude = -0.1278
                                        city = "London"
                                    }
                                    LocationButton(title: "New York", lat: 40.7128, lon: -74.0060) {
                                        latitude = 40.7128
                                        longitude = -74.0060
                                        city = "New York"
                                    }
                                }
                            }
                        }
                    }
                    
                    // Save Button
                    GlassButton("Kaydet ve Devam Et", icon: "arrow.right") {
                        saveBirthData()
                    }
                    .padding(.top, 10)
                    
                    // Skip for now with default data
                    Button("Şimdilik atla") {
                        createDefaultUser()
                        hasCompletedOnboarding = true
                    }
                    .foregroundColor(.gray)
                    .font(.footnote)
                    .padding(.bottom, 30)
                }
                .padding(.horizontal, 20)
            }
        }
        .navigationBarHidden(true)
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

struct LocationButton: View {
    let title: String
    let lat: Double
    let lon: Double
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.caption)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(AppColors.glassWhite)
                .cornerRadius(8)
        }
    }
}

#Preview {
    BirthDataInputView(hasCompletedOnboarding: .constant(false))
        .modelContainer(for: [User.self, BirthData.self, CachedTransit.self, UserSettings.self])
}
