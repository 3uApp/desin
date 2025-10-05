//
//  PaywallView.swift
//  Designer touch
//
//  Created by Badrshammry on 12/04/1447 AH.
//

import SwiftUI

struct PaywallView: View {
    // حفظ الرصيد محليًا (محاكاة للشراء في مرحلة M1)
    @AppStorage("dt_credits") private var credits: Int = 0
    @State private var showToast = false
    @State private var toastText = ""

    private let products: [CreditsProduct] = [
        .init(id: "credits.5",  title: "5 أرصدة",  subtitle: "تكفي لخمسة تصديرات 1080p", price: "SAR 9.99",  value: 5),
        .init(id: "credits.20", title: "20 رصيدًا", subtitle: "أفضل قيمة – 20 تصدير",     price: "SAR 29.99", value: 20)
    ]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    // بطاقة الرصيد الحالي
                    CreditsHeader(credits: credits)

                    // منتجات الأرصدة
                    VStack(alignment: .leading, spacing: 12) {
                        Text("باقات الأرصدة")
                            .font(.headline)

                        ForEach(products) { p in
                            ProductCard(product: p) {
                                // محاكاة شراء ناجح
                                credits += p.value
                                toast("تمت إضافة \(p.value) رصيدًا إلى حسابك")
                            }
                        }
                    }

                    // ملاحظات عامة
                    VStack(alignment: .leading, spacing: 8) {
                        Text("ملاحظات")
                            .font(.headline)
                        Label("تُستخدم الأرصدة عند إنشاء فيديو (1 رصيد لكل تصدير خفيف).", systemImage: "checkmark.circle")
                        Label("في حال فشل التصيير، لا يتم خصم الرصيد.", systemImage: "checkmark.circle")
                        Label("يمكنك استعادة عمليات الشراء من إعدادات الحساب لاحقًا.", systemImage: "arrow.clockwise")
                    }
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .padding(.top, 8)
                }
                .padding(16)
            }
            .navigationTitle("الأرصدة")
        }
        .environment(\.layoutDirection, .rightToLeft)
        .overlay(alignment: .bottom) {
            if showToast {
                ToastView(text: toastText)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                    .padding(.bottom, 16)
            }
        }
    }

    private func toast(_ text: String) {
        withAnimation {
            toastText = text
            showToast = true
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.3) {
            withAnimation { showToast = false }
        }
    }
}

// MARK: - Models

private struct CreditsProduct: Identifiable {
    let id: String
    let title: String
    let subtitle: String
    let price: String
    let value: Int
}

// MARK: - Subviews

private struct CreditsHeader: View {
    let credits: Int
    var body: some View {
        HStack(spacing: 16) {
            ZStack {
                Circle().fill(DTTheme.primary.opacity(0.12)).frame(width: 64, height: 64)
                Image(systemName: "creditcard")
                    .font(.system(size: 26, weight: .semibold))
                    .foregroundColor(DTTheme.primary)
            }
            VStack(alignment: .leading, spacing: 6) {
                Text("رصيدك الحالي")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Text("\(credits) رصيد")
                    .font(.title2.bold())
                Text("يُخصم 1 رصيد لكل تصدير (قوالب خفيفة)")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
            Spacer()
        }
        .padding()
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .shadow(color: .black.opacity(0.05), radius: 4, x: 0, y: 2)
    }
}

private struct ProductCard: View {
    let product: CreditsProduct
    let onBuy: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .firstTextBaseline) {
                Text(product.title)
                    .font(.headline)
                Spacer()
                Text(product.price)
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(DTTheme.primary)
            }
            Text(product.subtitle)
                .font(.subheadline)
                .foregroundStyle(.secondary)

            Button(action: onBuy) {
                Label("شراء الآن", systemImage: "cart")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(DTPrimaryButtonStyle())
        }
        .padding()
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.05), radius: 3, x: 0, y: 1)
    }
}

private struct ToastView: View {
    let text: String
    var body: some View {
        Text(text)
            .font(.caption.weight(.semibold))
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(.ultraThinMaterial)
            .clipShape(Capsule())
            .shadow(radius: 2)
    }
}
