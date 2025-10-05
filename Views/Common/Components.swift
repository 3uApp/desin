//
//  Components.swift
//  Designer touch
//
//  Created by Badrshammry on 12/04/1447 AH.
//

import SwiftUI

// MARK: - Primary Button Style
struct DTPrimaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 16, weight: .semibold))
            .foregroundColor(.white)
            .frame(maxWidth: .infinity, minHeight: 52)
            .background(DTTheme.primary)
            .clipShape(RoundedRectangle(cornerRadius: DTTheme.Radius.control, style: .continuous))
            .opacity(configuration.isPressed ? 0.92 : 1.0)
            .scaleEffect(configuration.isPressed ? 0.98 : 1.0)
            .animation(.easeInOut(duration: 0.12), value: configuration.isPressed)
    }
}

// MARK: - Ghost Button Style
struct DTGhostButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 16, weight: .semibold))
            .foregroundColor(DTTheme.textPrimary)
            .frame(maxWidth: .infinity, minHeight: 52)
            .overlay(
                RoundedRectangle(cornerRadius: DTTheme.Radius.control)
                    .stroke(DTTheme.divider, lineWidth: 1)
            )
            .background(DTTheme.surface)
            .clipShape(RoundedRectangle(cornerRadius: DTTheme.Radius.control, style: .continuous))
            .opacity(configuration.isPressed ? 0.92 : 1.0)
            .scaleEffect(configuration.isPressed ? 0.98 : 1.0)
            .animation(.easeInOut(duration: 0.12), value: configuration.isPressed)
    }
}

// MARK: - Card
struct DTCard<Content: View>: View {
    let content: Content
    init(@ViewBuilder content: () -> Content) { self.content = content() }
    var body: some View {
        content
            .padding(DTTheme.Spacing.md)
            .background(DTTheme.surface)
            .clipShape(RoundedRectangle(cornerRadius: DTTheme.Radius.card, style: .continuous))
            .shadow(color: .black.opacity(0.08), radius: 12, x: 0, y: 4)
    }
}

// MARK: - Duration Badge
struct DurationBadge: View {
    let text: String
    var body: some View {
        Text(text)
            .font(.system(size: 12, weight: .semibold))
            .foregroundColor(.white)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(.black.opacity(0.4))
            .clipShape(Capsule())
    }
}

// MARK: - Progress Row
struct DTProgressRow: View {
    let title: String
    let statusText: String
    let statusColor: Color
    let progress: Double?

    var body: some View {
        VStack(alignment: .leading, spacing: DTTheme.Spacing.xs) {
            Text(title)
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(DTTheme.textPrimary)

            HStack {
                Text(statusText)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(statusColor)
                Spacer()
            }

            if let progress {
                ProgressView(value: progress)
                    .tint(DTTheme.primary)
                    .scaleEffect(x: 1, y: 1.1, anchor: .center)
            }
        }
    }
}
