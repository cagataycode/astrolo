//
//  NatalChartView.swift
//  astrology-app
//
//  Created by Cagatay Uslu on 10.03.26.
//

import SwiftUI
import SwiftData
import SwissEphemeris

struct NatalChartView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var users: [User]
    
    @StateObject private var astroService = AstroChartService.shared
    
    @State private var planetPositions: [PlanetPosition] = []
    @State private var isLoading = true
    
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
                    // Header
                    headerSection

                    // Big Three
                    if !planetPositions.isEmpty {
                        bigThreeSection
                    }

                    // All Planets
                    if isLoading {
                        loadingView
                    } else {
                        allPlanetsSection
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 20)
            }
        }
        .navigationTitle("Doğum Haritası")
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarHidden(true)
        .onAppear {
            loadNatalChart()
        }
    }
    
    // MARK: - Header Section
    private var headerSection: some View {
        VStack(spacing: 12) {
            Text("Doğum Haritan")
                .font(.system(size: 32, weight: .bold, design: .rounded))
                .foregroundStyle(
                    LinearGradient(
                        colors: [.white, .white.opacity(0.9)],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
            
            if let birthData = birthData {
                HStack(spacing: 8) {
                    Image(systemName: "mappin.and.ellipse")
                        .font(.system(size: 14))
                    Text("\(birthData.city)")
                        .font(.subheadline)
                    Text("•")
                        .foregroundColor(.white.opacity(0.3))
                    Text(birthData.date.formatted(date: .abbreviated, time: .omitted))
                        .font(.subheadline)
                }
                .foregroundColor(AppColors.liquidBlue)
            }
        }
        .padding(.top, 20)
    }
    
    // MARK: - Loading View
    private var loadingView: some View {
        VStack(spacing: 16) {
            ZStack {
                Circle()
                    .stroke(Color.white.opacity(0.1), lineWidth: 4)
                    .frame(width: 60, height: 60)
                
                Circle()
                    .trim(from: 0, to: 0.7)
                    .stroke(
                        LinearGradient(
                            colors: [
                                AppColors.liquidPurple,
                                AppColors.liquidBlue
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        style: StrokeStyle(lineWidth: 4, lineCap: .round)
                    )
                    .frame(width: 60, height: 60)
                    .rotationEffect(.degrees(isLoading ? 360 : 0))
                    .animation(.linear(duration: 1).repeatForever(autoreverses: false), value: isLoading)
            }
            
            Text("Yükleniyor...")
                .font(.subheadline)
                .foregroundColor(.white.opacity(0.6))
        }
        .padding(.top, 60)
    }
    
    // MARK: - Big Three Section
    private var bigThreeSection: some View {
        VStack(spacing: 16) {
            HStack {
                Text("Büyük Üçlü")
                    .font(.headline)
                    .foregroundColor(.white)
                Spacer()
                Image(systemName: "sparkles")
                    .font(.system(size: 14))
                    .foregroundColor(AppColors.liquidGold)
            }
            .padding(.horizontal, 4)
            
            HStack(spacing: 12) {
                // Sun
                EnhancedBigThreeCard(
                    title: "Güneş",
                    subtitle: planetPositions.first(where: { $0.planet == .sun })?.turkishSign ?? "-",
                    icon: "sun.max.fill",
                    color: AppColors.liquidGold
                )
                
                // Moon
                EnhancedBigThreeCard(
                    title: "Ay",
                    subtitle: planetPositions.first(where: { $0.planet == .moon })?.turkishSign ?? "-",
                    icon: "moon.fill",
                    color: AppColors.liquidBlue
                )
                
                // Rising
                EnhancedBigThreeCard(
                    title: "Yükselen",
                    subtitle: planetPositions.first(where: { $0.planet == .mercury })?.turkishSign ?? "-",
                    icon: "arrow.up.circle.fill",
                    color: AppColors.liquidPink
                )
            }
        }
    }
    
    // MARK: - All Planets Section
    private var allPlanetsSection: some View {
        VStack(spacing: 16) {
            HStack {
                Text("Gezegen Konumları")
                    .font(.headline)
                    .foregroundColor(.white)
                Spacer()
            }
            .padding(.horizontal, 4)
            
            ForEach(planetPositions, id: \.planet) { position in
                EnhancedPlanetRow(position: position)
            }
        }
    }
    
    // MARK: - Data Loading
    private func loadNatalChart() {
        guard let birthData = birthData else {
            isLoading = false
            return
        }
        
        Task {
            let positions = await astroService.calculateNatalChart(for: birthData)
            
            await MainActor.run {
                self.planetPositions = positions
                self.isLoading = false
            }
        }
    }
}

// MARK: - Enhanced Big Three Card
struct EnhancedBigThreeCard: View {
    let title: String
    let subtitle: String
    let icon: String
    let color: Color
    
    @State private var isPressed = false
    
    var body: some View {
        VStack(spacing: 12) {
            // Icon with glow
            ZStack {
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [
                                color.opacity(0.3),
                                Color.clear
                            ],
                            center: .center,
                            startRadius: 0,
                            endRadius: 30
                        )
                    )
                    .frame(width: 60, height: 60)
                
                Image(systemName: icon)
                    .font(.system(size: 26, weight: .semibold))
                    .foregroundColor(color)
            }
            
            Text(title)
                .font(.caption)
                .foregroundColor(.white.opacity(0.6))
            
            Text(subtitle)
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(.white)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 18)
        .background(
            ZStack {
                RoundedRectangle(cornerRadius: 18)
                    .fill(.ultraThinMaterial)
                
                LiquidGradient()
                    .opacity(0.03)
                    .clipShape(RoundedRectangle(cornerRadius: 18))
            }
        )
        .overlay(
            RoundedRectangle(cornerRadius: 18)
                .stroke(
                    LinearGradient(
                        colors: [
                            Color.white.opacity(0.1),
                            Color.white.opacity(0.05)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1
                )
        )
        .shadow(color: Color.black.opacity(0.06), radius: 10, x: 0, y: 5)
        .scaleEffect(isPressed ? 0.97 : 1.0)
        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isPressed)
        .onLongPressGesture(minimumDuration: 0) {
            isPressed = true
        }
    }
}

// MARK: - Enhanced Planet Position Row
struct EnhancedPlanetRow: View {
    let position: PlanetPosition
    
    @State private var isPressed = false
    
    var body: some View {
        HStack(spacing: 16) {
            // Planet orb with glow
            ZStack {
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [
                                planetColor.opacity(0.2),
                                Color.clear
                            ],
                            center: .center,
                            startRadius: 0,
                            endRadius: 30
                        )
                    )
                    .frame(width: 50, height: 50)
                
                EnergyOrb(planet: turkishPlanetName(position.planet), size: 36)
            }
            
            // Planet info
            VStack(alignment: .leading, spacing: 4) {
                Text(turkishPlanetName(position.planet))
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)
                
                Text(position.formatted)
                    .font(.subheadline)
                    .foregroundColor(.white.opacity(0.5))
            }
            
            Spacer()
            
            // Sign badge
            Text(position.turkishSign)
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(planetColor)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(
                    Capsule()
                        .fill(planetColor.opacity(0.15))
                )
                .overlay(
                    Capsule()
                        .stroke(planetColor.opacity(0.3), lineWidth: 1)
                )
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
    
    private var planetColor: Color {
        switch position.planet {
        case .sun: return AppColors.liquidGold
        case .moon: return AppColors.liquidBlue
        case .mercury: return AppColors.liquidBlue
        case .venus: return AppColors.liquidPink
        case .mars: return .red
        case .jupiter: return AppColors.liquidPurple
        case .saturn: return Color.gray
        case .uranus: return AppColors.liquidBlue
        case .neptune: return AppColors.liquidPurple
        case .pluto: return Color.purple
        }
    }
    
    private func turkishPlanetName(_ planet: Planet) -> String {
        switch planet {
        case .sun: return "Güneş"
        case .moon: return "Ay"
        case .mercury: return "Merkür"
        case .venus: return "Venüs"
        case .mars: return "Mars"
        case .jupiter: return "Jüpiter"
        case .saturn: return "Satürn"
        case .uranus: return "Uranüs"
        case .neptune: return "Neptün"
        case .pluto: return "Plüton"
        }
    }
}

#Preview {
    NavigationStack {
        NatalChartView()
    }
    .modelContainer(for: [User.self, BirthData.self, CachedTransit.self, UserSettings.self])
}
