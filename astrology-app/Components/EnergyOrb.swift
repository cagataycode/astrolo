//
//  EnergyOrb.swift
//  astrology-app
//
//  Created by Cagatay Uslu on 10.03.26.
//

import SwiftUI

struct EnergyOrb: View {
    let planet: String
    let size: CGFloat
    
    @State private var animate = false
    
    var body: some View {
        ZStack {
            // Outer glow
            Circle()
                .fill(planetColor.opacity(0.2))
                .frame(width: size * 1.5, height: size * 1.5)
                .blur(radius: 20)
                .scaleEffect(animate ? 1.1 : 1.0)
            
            // Pulse ring
            Circle()
                .stroke(planetColor.opacity(0.3), lineWidth: 2)
                .frame(width: size * 1.3, height: size * 1.3)
                .scaleEffect(animate ? 1.2 : 1.0)
                .opacity(animate ? 0 : 1)
            
            // Main orb
            Circle()
                .fill(
                    RadialGradient(
                        colors: [planetColor, planetColor.opacity(0.6)],
                        center: .center,
                        startRadius: 0,
                        endRadius: size / 2
                    )
                )
                .frame(width: size, height: size)
                .overlay(
                    Circle()
                        .stroke(planetColor.opacity(0.5), lineWidth: 1)
                )
                .shadow(color: planetColor.opacity(0.5), radius: 10, x: 0, y: 0)
            
            // Planet icon
            Image(systemName: planetIcon)
                .font(.system(size: size * 0.4, weight: .medium))
                .foregroundColor(.white)
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 2).repeatForever(autoreverses: true)) {
                animate = true
            }
        }
    }
    
    private var planetColor: Color {
        switch planet.lowercased() {
        case "sun", "güneş": return .orange
        case "moon", "ay": return .white
        case "mercury", "merkür", "merkur": return AppColors.liquidBlue
        case "venus", "venüs": return AppColors.liquidPink
        case "mars": return .red
        case "jupiter", "jüpiter": return AppColors.liquidPurple
        case "saturn", "satürn": return Color.gray
        case "uranus", "uranüs": return AppColors.liquidBlue
        case "neptune", "neptün": return AppColors.liquidPurple
        case "pluto", "plüton": return Color.purple
        default: return AppColors.liquidPurple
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
        AppColors.darkBackground.ignoresSafeArea()
        HStack(spacing: 30) {
            EnergyOrb(planet: "Sun", size: 60)
            EnergyOrb(planet: "Moon", size: 50)
            EnergyOrb(planet: "Mars", size: 40)
        }
    }
}
