//
//  EnergyOrb.swift
//  astrology-app
//
//  Created by Cagatay Uslu on 10.03.26.
//  Updated for Black & White Design
//

import SwiftUI

struct EnergyOrb: View {
    let planet: String
    let size: CGFloat

    @State private var animate = false

    var body: some View {
        ZStack {
            // Outer glow - monochrome
            Circle()
                .fill(planetColor.opacity(0.15))
                .frame(width: size * 1.5, height: size * 1.5)
                .blur(radius: 20)
                .scaleEffect(animate ? 1.1 : 1.0)

            // Pulse ring
            Circle()
                .stroke(planetColor.opacity(0.2), lineWidth: 2)
                .frame(width: size * 1.3, height: size * 1.3)
                .scaleEffect(animate ? 1.2 : 1.0)
                .opacity(animate ? 0 : 1)

            // Main orb - monochrome radial gradient
            Circle()
                .fill(
                    RadialGradient(
                        colors: [
                            planetColor,
                            planetColor.opacity(0.6),
                            planetColor.opacity(0.2)
                        ],
                        center: UnitPoint(x: 0.3, y: 0.3),
                        startRadius: 0,
                        endRadius: size / 2
                    )
                )
                .frame(width: size, height: size)
                .overlay(
                    Circle()
                        .stroke(planetColor.opacity(0.4), lineWidth: 1)
                )
                .shadow(color: planetColor.opacity(0.4), radius: 10, x: 0, y: 0)

            // Planet icon
            Image(systemName: planetIcon)
                .font(.system(size: size * 0.4, weight: .medium))
                .foregroundColor(.black)
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 2).repeatForever(autoreverses: true)) {
                animate = true
            }
        }
    }

    // Monochrome color scheme based on planet
    private var planetColor: Color {
        switch planet.lowercased() {
        case "sun", "güneş":
            return Color.white
        case "moon", "ay":
            return AppColors.lightGray
        case "mercury", "merkür", "merkur":
            return AppColors.offWhite
        case "venus", "venüs":
            return AppColors.lightGray.opacity(0.9)
        case "mars":
            return AppColors.mediumGray
        case "jupiter", "jüpiter":
            return Color.white.opacity(0.95)
        case "saturn", "satürn":
            return AppColors.mediumGray.opacity(0.8)
        case "uranus", "uranüs":
            return AppColors.lightGray.opacity(0.7)
        case "neptune", "neptün":
            return AppColors.mediumGray.opacity(0.6)
        case "pluto", "plüton":
            return AppColors.darkGray
        default:
            return Color.white.opacity(0.8)
        }
    }

    private var planetIcon: String {
        switch planet.lowercased() {
        case "sun", "güneş": return "sun.max.fill"
        case "moon", "ay": return "moon.fill"
        case "mercury", "merkür", "merkur": return "circle.fill"
        case "venus", "venüs": return "heart.fill"
        case "mars": return "flame.fill"
        case "jupiter", "jüpiter": return "sparkles"
        case "saturn", "satürn": return "circle.dashed"
        case "uranus", "uranüs": return "tuningfork"
        case "neptune", "neptün": return "waveform"
        case "pluto", "plüton": return "star.fill"
        default: return "star.fill"
        }
    }
}

#Preview {
    ZStack {
        AppColors.backgroundBlack.ignoresSafeArea()
        HStack(spacing: 30) {
            EnergyOrb(planet: "Sun", size: 60)
            EnergyOrb(planet: "Moon", size: 50)
            EnergyOrb(planet: "Mars", size: 40)
        }
    }
}
