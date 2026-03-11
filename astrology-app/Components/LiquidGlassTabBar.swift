//
//  LiquidGlassTabBar.swift
//  astrology-app
//
//  Created by Cagatay Uslu on 10.03.26.
//

import SwiftUI

struct LiquidGlassTabBar: View {
    @Binding var selectedTab: TabItem
    
    var body: some View {
        HStack(spacing: 0) {
            ForEach(TabItem.allCases, id: \.self) { tab in
                TabBarButton(
                    tab: tab,
                    isSelected: selectedTab == tab
                ) {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                        selectedTab = tab
                    }
                }
            }
        }
        .padding(.horizontal, 6)
        .padding(.vertical, 10)
        .background(
            // Floating capsule with glass material
            Capsule()
                .fill(.ultraThinMaterial)
                .overlay(
                    Capsule()
                        .stroke(
                            LinearGradient(
                                colors: [
                                    AppColors.liquidPurple.opacity(0.3),
                                    AppColors.liquidBlue.opacity(0.15)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 0.5
                        )
                )
        )
        .shadow(color: Color.black.opacity(0.15), radius: 15, x: 0, y: 8)
        .padding(.horizontal, 40)
    }
}

struct TabBarButton: View {
    let tab: TabItem
    let isSelected: Bool
    let action: () -> Void
    
    @State private var isPressed = false
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                // Icon with glow effect when selected
                ZStack {
                    // Glow background
                    if isSelected {
                        Circle()
                            .fill(
                                RadialGradient(
                                    colors: [
                                        AppColors.liquidPurple.opacity(0.4),
                                        AppColors.liquidPurple.opacity(0)
                                    ],
                                    center: .center,
                                    startRadius: 0,
                                    endRadius: 25
                                )
                            )
                            .frame(width: 50, height: 50)
                    }
                    
                    // Icon container
                    if isSelected {
                        Circle()
                            .fill(
                                LinearGradient(
                                    colors: [AppColors.liquidPurple, AppColors.liquidBlue],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .frame(width: 36, height: 36)
                    } else {
                        Circle()
                            .fill(Color.clear)
                            .frame(width: 36, height: 36)
                    }
                    
                    Image(systemName: tab.icon)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(isSelected ? .white : .white.opacity(0.5))
                        .scaleEffect(isSelected ? 1.0 : 0.9)
                }
                .animation(.spring(response: 0.3, dampingFraction: 0.6), value: isSelected)
                
                // Label
                Text(tab.rawValue)
                    .font(.system(size: 9, weight: isSelected ? .semibold : .regular))
                    .foregroundColor(isSelected ? .white : .white.opacity(0.5))
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 4)
            .padding(.horizontal, 8)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

#Preview {
    ZStack {
        AppColors.darkBackground.ignoresSafeArea()
        VStack {
            Spacer()
            LiquidGlassTabBar(selectedTab: Binding.constant(TabItem.home))
        }
    }
}
