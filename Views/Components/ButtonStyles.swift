import SwiftUI

/// زر ثانوي بخط خارجي + خلفية خفيفة (للأفعال الثانوية كإرجاع القيم/مشاركة…)
public struct DTSecondaryButtonStyle: ButtonStyle {
    public init() {}

    public func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.body.weight(.semibold))
            .padding(.vertical, 12)
            .padding(.horizontal, 14)
            .frame(maxWidth: .infinity)
            .background(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(DTTheme.primary.opacity(0.06))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .stroke(DTTheme.primary.opacity(configuration.isPressed ? 0.7 : 1.0), lineWidth: 1.2)
            )
            .foregroundStyle(DTTheme.primary)
            .opacity(configuration.isPressed ? 0.85 : 1.0)
            .animation(.easeOut(duration: 0.12), value: configuration.isPressed)
    }
}
