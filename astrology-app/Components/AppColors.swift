//
//  AppColors.swift
//  astrology-app
//
//  Created by Cagatay Uslu on 10.03.26.
//  Updated for Black & White Dominant Design
//

import SwiftUI

enum AppColors {
    // Primary Colors - Black & White
    static let pureBlack = Color(hex: "000000")
    static let deepBlack = Color(hex: "050505")
    static let backgroundBlack = Color(hex: "080808")
    static let surfaceBlack = Color(hex: "0A0A0A")
    static let cardBlack = Color(hex: "0F0F0F")
    
    // White Variations
    static let pureWhite = Color.white
    static let offWhite = Color(hex: "F5F5F5")
    static let glassWhite = Color.white.opacity(0.1)
    static let borderWhite = Color.white.opacity(0.08)
    static let subtleWhite = Color.white.opacity(0.05)
    
    // Accent Colors - Monochrome
    static let accentGray = Color(hex: "888888")
    static let lightGray = Color(hex: "B0B0B0")
    static let mediumGray = Color(hex: "6B6B6B")
    static let darkGray = Color(hex: "2A2A2A")
    
    // Semantic Colors (for specific use cases)
    static let primaryText = Color.white
    static let secondaryText = Color.white.opacity(0.7)
    static let tertiaryText = Color.white.opacity(0.5)
    static let quaternaryText = Color.white.opacity(0.3)
    
    static let success = Color.green.opacity(0.8)
    static let warning = Color.orange.opacity(0.8)
    static let error = Color.red.opacity(0.8)
}

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (1, 1, 1, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

// Gradient Helpers
extension LinearGradient {
    static var monochromeFade: LinearGradient {
        LinearGradient(
            colors: [
                Color.white.opacity(0.15),
                Color.white.opacity(0.03),
                Color.clear
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
    
    static var monochromeVertical: LinearGradient {
        LinearGradient(
            colors: [
                AppColors.backgroundBlack,
                AppColors.deepBlack
            ],
            startPoint: .top,
            endPoint: .bottom
        )
    }
}
