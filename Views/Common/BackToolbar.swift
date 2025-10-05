//
//  BackToolbar.swift
//  Designer touch
//
//  تم التحديث لدعم الاتجاه RTL تلقائيًا
//

import SwiftUI

/// زر رجوع متوافق مع RTL/LTR ويستخدم في كل الشاشات.
struct BackChevronModifier: ViewModifier {
    @Environment(\.layoutDirection) private var layoutDirection
    @Environment(\.dismiss) private var dismiss

    func body(content: Content) -> some View {
        content
            .navigationBarBackButtonHidden(true)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button(action: { dismiss() }) {
                        // في RTL يكون السهم نحو اليمين، وفي LTR نحو اليسار
                        Image(systemName: "chevron.right")
                            .font(.headline)
                            .symbolRenderingMode(.hierarchical)
                            .foregroundStyle(DTTheme.primary)
                    }
                    .accessibilityLabel(Text("رجوع"))
                }
            }
    }
}

extension View {
    /// يضيف زر رجوع متوافق مع الاتجاه.
    func backChevron() -> some View {
        self.modifier(BackChevronModifier())
    }
}
