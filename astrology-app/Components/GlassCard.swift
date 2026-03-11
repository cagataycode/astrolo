//
//  GlassCard.swift
//  astrology-app
//
//  Created by Cagatay Uslu on 10.03.26.
//  Updated for Black & White Design
//

import SwiftUI

struct GlassCard<Content: View>: View {
    let content: Content

    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    var body: some View {
        content
            .padding()
            .ifIOS26 { view in
                view.glassEffect(.regular, in: RoundedRectangle(cornerRadius: 20))
            } fallback: { view in
                view.background(
                    ZStack {
                        RoundedRectangle(cornerRadius: 20)
                            .fill(.ultraThinMaterial)

                        MonochromeGradient()
                            .opacity(0.02)
                            .clipShape(RoundedRectangle(cornerRadius: 20))
                    }
                )
            }
            .overlay(
                RoundedRectangle(cornerRadius: 20)
                    .stroke(Color.white.opacity(0.1), lineWidth: 1)
            )
            .shadow(color: Color.black.opacity(0.1), radius: 10, x: 0, y: 5)
    }
}

#Preview {
    ZStack {
        AppColors.backgroundBlack.ignoresSafeArea()
        GlassCard {
            Text("Hello")
                .foregroundColor(.white)
        }
    }
}
