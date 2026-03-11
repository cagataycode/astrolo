//
//  EnhancedLiquidGlassTabBar.swift
//  astrology-app
//
//  Created by Cagatay Uslu on 10.03.26.
//

import SwiftUI

// MARK: - Enhanced Liquid Glass Tab Bar
struct EnhancedLiquidGlassTabBar: View {
    @Binding var selectedTab: TabItem
    
    var body: some View {
        HStack {
            ForEach(TabItem.allCases, id: \.self) { tab in
                EnhancedTabBarButton(
                    tab: tab,
                    isSelected: selectedTab == tab
                ) {
                    withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                        selectedTab = tab
                    }
                }
            }
        }
        
        .background(
            ZStack {
                // Base glass capsule
                Capsule()
                    .fill(.ultraThinMaterial)
                
                // Animated gradient overlay
                LiquidGradient()
                    .opacity(0.06)
                    .clipShape(Capsule())
                
                // Border with gradient
                Capsule()
                    .stroke(
                        LinearGradient(
                            colors: [
                                Color.white.opacity(0.2),
                                Color.white.opacity(0.15)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 0.5
                    )
            }
        )
        .shadow(
            color: Color.black.opacity(0.2),
            radius: 20,
            x: 0,
            y: 10
        )
        .shadow(
            color: Color.black.opacity(0.1),
            radius: 35,
            x: 0,
            y: 15
        )
        .padding(.horizontal, 32)
    }
}

struct EnhancedTabBarButton: View {
    let tab: TabItem
    let isSelected: Bool
    let action: () -> Void
    
    @State private var isPressed = false
    
    var body: some View {
        Button(action: action) {
            VStack {
                // Icon container with glow
                ZStack {
                    // Glow background for selected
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
                                    endRadius: 28
                                )
                            )
                            .frame(width: 56, height: 56)
                            .transition(.scale.combined(with: .opacity))
                    }
                    
                    // Icon circle background
                    if isSelected {
                        Circle()
                            .fill(
                                LinearGradient(
                                    colors: [
                                        AppColors.liquidPurple,
                                        AppColors.liquidBlue
                                    ],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .frame(width: 40, height: 40)
                            .shadow(
                                color: AppColors.liquidPurple.opacity(0.5),
                                radius: 8,
                                x: 0,
                                y: 4
                            )
                            .transition(.scale.combined(with: .opacity))
                    } else {
                        Circle()
                            .fill(Color.clear)
                            .frame(width: 40, height: 40)
                    }
                    
                    // Icon
                    Image(systemName: tab.icon)
                        .font(.system(size: 17, weight: isSelected ? .semibold : .regular))
                        .foregroundColor(isSelected ? .white : .white.opacity(0.5))
                        .scaleEffect(isSelected ? 1.0 : 0.9)
                        .animation(.spring(response: 0.3, dampingFraction: 0.6), value: isSelected)
                }
                .frame(width: 56, height: 56)
                
                // Label
                Text(tab.rawValue)
                    .font(.system(size: 10, weight: isSelected ? .semibold : .regular))
                    .foregroundColor(isSelected ? .white : .white.opacity(0.5))
                    .offset(y: isSelected ? 0 : 2)
                    .animation(.spring(response: 0.3, dampingFraction: 0.6), value: isSelected)
            }
            .frame(maxWidth: .infinity)
            .scaleEffect(isPressed ? 0.92 : 1.0)
            .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isPressed)
        }
        .buttonStyle(PlainButtonStyle())
        .onLongPressGesture(minimumDuration: 0) {
            isPressed = true
        }
    }
}

// MARK: - Compact Tab Bar (alternative style)
struct CompactLiquidGlassTabBar: View {
    @Binding var selectedTab: TabItem
    
    var body: some View {
        HStack {
            ForEach(TabItem.allCases, id: \.self) { tab in
                CompactTabBarButton(
                    tab: tab,
                    isSelected: selectedTab == tab
                ) {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                        selectedTab = tab
                    }
                }
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(.ultraThinMaterial)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(
                    LinearGradient(
                        colors: [
                            Color.white.opacity(0.15),
                            Color.white.opacity(0.05)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 0.5
                )
        )
        .shadow(color: Color.black.opacity(0.15), radius: 15, x: 0, y: 8)
        .padding(.horizontal, 40)
    }
}

struct CompactTabBarButton: View {
    let tab: TabItem
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack {
                Image(systemName: tab.icon)
                    .font(.system(size: 16, weight: isSelected ? .semibold : .regular))
                    .foregroundColor(isSelected ? AppColors.liquidPurple : .white.opacity(0.5))
                
                if isSelected {
                    Text(tab.rawValue)
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(.white)
                        .transition(.move(edge: .trailing).combined(with: .opacity))
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .background(
                ZStack {
                    if isSelected {
                        RoundedRectangle(cornerRadius: 12)
                            .fill(
                                LinearGradient(
                                    colors: [
                                        AppColors.liquidPurple,
                                        AppColors.liquidBlue
                                    ],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .shadow(color: AppColors.liquidPurple.opacity(0.3), radius: 8, x: 0, y: 4)
                            .transition(.scale.combined(with: .opacity))
                    }
                }
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
}

#Preview {
    ZStack {
        AppColors.darkBackground.ignoresSafeArea()
        VStack {
            Spacer()
            EnhancedLiquidGlassTabBar(selectedTab: Binding.constant(TabItem.home))
        }
    }
}

#Preview("Compact") {
    ZStack {
        AppColors.darkBackground.ignoresSafeArea()
        VStack {
            Spacer()
            CompactLiquidGlassTabBar(selectedTab: Binding.constant(TabItem.chart))
        }
    }
}
