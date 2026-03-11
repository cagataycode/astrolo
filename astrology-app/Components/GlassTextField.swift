//
//  GlassTextField.swift
//  astrology-app
//
//  Created by Cagatay Uslu on 10.03.26.
//

import SwiftUI

struct GlassTextField: View {
    let title: String
    @Binding var text: String
    var placeholder: String = ""
    var keyboardType: UIKeyboardType = .default
    var isSecure: Bool = false
    var icon: String?
    
    @FocusState private var isFocused: Bool
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            // Title
            Text(title)
                .font(.caption)
                .foregroundColor(AppColors.liquidPurple)
                .fontWeight(.medium)
            
            // Text field container
            ZStack {
                // Background
                RoundedRectangle(cornerRadius: 12)
                    .fill(.ultraThinMaterial)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(
                                isFocused
                                    ? LinearGradient(
                                        colors: [
                                            AppColors.liquidPurple.opacity(0.5),
                                            AppColors.liquidBlue.opacity(0.5)
                                        ],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                    : LinearGradient(
                                        colors: [
                                            Color.white.opacity(0.1),
                                            Color.white.opacity(0.05)
                                        ],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    ),
                                lineWidth: isFocused ? 1.5 : 1
                            )
                    )
                
                // Content
                HStack(spacing: 12) {
                    if let icon = icon {
                        Image(systemName: icon)
                            .font(.system(size: 16))
                            .foregroundColor(isFocused ? AppColors.liquidPurple : .white.opacity(0.4))
                    }
                    
                    if isSecure {
                        SecureField(placeholder, text: $text)
                            .textFieldStyle(PlainTextFieldStyle())
                            .foregroundColor(.white)
                            .font(.system(size: 16))
                    } else {
                        TextField(placeholder, text: $text)
                            .textFieldStyle(PlainTextFieldStyle())
                            .foregroundColor(.white)
                            .font(.system(size: 16))
                    }
                    
                    if !text.isEmpty && !isSecure {
                        Button(action: {
                            text = ""
                        }) {
                            Image(systemName: "xmark.circle.fill")
                                .font(.system(size: 16))
                                .foregroundColor(.white.opacity(0.4))
                        }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 14)
            }
            .shadow(
                color: isFocused ? AppColors.liquidPurple.opacity(0.2) : Color.black.opacity(0.05),
                radius: isFocused ? 8 : 4,
                x: 0,
                y: isFocused ? 4 : 2
            )
        }
        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isFocused)
    }
}

// MARK: - Glass Picker
struct GlassPicker<T: Hashable & CaseIterable>: View where T.AllCases: RandomAccessCollection {
    let title: String
    @Binding var selection: T
    let display: (T) -> String
    
    init(_ title: String, selection: Binding<T>, display: @escaping (T) -> String) {
        self.title = title
        self._selection = selection
        self.display = display
    }
    
    @FocusState private var isFocused: Bool
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.caption)
                .foregroundColor(AppColors.liquidPurple)
                .fontWeight(.medium)
            
            ZStack {
                RoundedRectangle(cornerRadius: 12)
                    .fill(.ultraThinMaterial)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(
                                Color.white.opacity(0.1),
                                lineWidth: 1
                            )
                    )
                
                Picker("", selection: $selection) {
                    ForEach(Array(T.allCases), id: \.self) { item in
                        Text(display(item))
                            .tag(item)
                    }
                }
                .pickerStyle(.menu)
                .colorScheme(.dark)
                .tint(AppColors.liquidPurple)
                .padding(.horizontal, 16)
                .padding(.vertical, 14)
            }
            .shadow(color: Color.black.opacity(0.05), radius: 4, x: 0, y: 2)
        }
    }
}

// MARK: - Glass Segmented Control
struct GlassSegmentedControl<T: Hashable>: View {
    let options: [(T, String)]
    @Binding var selection: T
    
    var body: some View {
        HStack(spacing: 4) {
            ForEach(options, id: \.0) { option in
                SegmentButton(
                    title: option.1,
                    isSelected: selection == option.0
                ) {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                        selection = option.0
                    }
                }
            }
        }
        .padding(4)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(.ultraThinMaterial)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.white.opacity(0.1), lineWidth: 1)
        )
    }
}

struct SegmentButton: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 14, weight: isSelected ? .semibold : .regular))
                .foregroundColor(isSelected ? .white : .white.opacity(0.6))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)
                .background(
                    ZStack {
                        if isSelected {
                            RoundedRectangle(cornerRadius: 8)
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
                        }
                    }
                )
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Preview Helper
enum FrequencyOption: String, CaseIterable {
    case weekly = "Weekly"
    case daily = "Daily"
}

#Preview {
    ZStack {
        AppColors.darkBackground.ignoresSafeArea()

        VStack(spacing: 24) {
            GlassTextField(
                title: "Full Name",
                text: .constant(""),
                placeholder: "Enter your name",
                icon: "person.fill"
            )

            GlassTextField(
                title: "Email",
                text: .constant("test@example.com"),
                placeholder: "Enter your email",
                icon: "envelope.fill"
            )

            GlassTextField(
                title: "Password",
                text: .constant(""),
                placeholder: "Enter your password",
                isSecure: true,
                icon: "lock.fill"
            )

            GlassSegmentedControl(
                options: [
                    (FrequencyOption.weekly, "Weekly"),
                    (FrequencyOption.daily, "Daily")
                ],
                selection: .constant(FrequencyOption.daily)
            )
        }
        .padding(20)
    }
}
