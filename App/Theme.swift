//
//  Theme.swift
//  Designer touch
//
//  Created by Badrshammry on 12/04/1447 AH.
//

import SwiftUI

// MARK: - Design System (Colors, Spacing, Typography)
enum DTTheme {
    // Colors
    static let primary        = Color(hex: "#5B7CFF")
    static let primaryDark    = Color(hex: "#3B56E0")
    static let success        = Color(hex: "#22C55E")
    static let warning        = Color(hex: "#F59E0B")
    static let danger         = Color(hex: "#EF4444")
    static let surface        = Color.white
    static let background     = Color(hex: "#F6F7FB")
    static let textPrimary    = Color(hex: "#0F172A")
    static let textSecondary  = Color(hex: "#64748B")
    static let divider        = Color(hex: "#E5E7EB")

    // Spacing
    enum Spacing {
        static let xs: CGFloat = 8
        static let sm: CGFloat = 12
        static let md: CGFloat = 16
        static let lg: CGFloat = 24
        static let xl: CGFloat = 32
    }

    // Corner radius
    enum Radius {
        static let card: CGFloat = 16
        static let control: CGFloat = 16
        static let badge: CGFloat = 12
    }
}

// MARK: - Helpers
extension Color {
    init(hex: String) {
        let r, g, b: Double
        var str = hex.trimmingCharacters(in: .whitespacesAndNewlines)
        if str.hasPrefix("#") { str.removeFirst() }
        var value: UInt64 = 0
        Scanner(string: str).scanHexInt64(&value)
        switch str.count {
        case 6:
            r = Double((value & 0xFF0000) >> 16) / 255
            g = Double((value & 0x00FF00) >> 8) / 255
            b = Double(value & 0x0000FF) / 255
            self = Color(red: r, green: g, blue: b)
        default:
            self = .gray
        }
    }
}
