//
//  CatalogView.swift
//  Designer touch
//
//  Created by Badrshammry on 12/04/1447 AH.
//

import SwiftUI

struct CatalogView: View {
    @StateObject private var viewModel = CatalogViewModel()

    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVStack(spacing: 16) {
                    ForEach(viewModel.templates) { template in
                        TemplateCardView(template: template)
                    }
                }
                .padding(.horizontal)
                .padding(.top, 12)
            }
            .navigationTitle("القوالب")
            .environment(\.layoutDirection, .rightToLeft)
        }
    }
}

private struct TemplateCardView: View {
    let template: Template

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            // صورة المعاينة — استخدام محمّل آمن من الـ Bundle/Assets
            BundleImageView(template.preview.thumbnail, height: 180)

            // العنوان + المدة
            HStack {
                Text(template.name)
                    .font(.headline)
                Spacer()
                Label("\(template.preview.durationSec) ث", systemImage: "clock")
                    .foregroundStyle(.secondary)
                    .font(.subheadline)
            }

            // زر التفاصيل
            NavigationLink(destination: TemplateDetailView(template: template)) {
                Text("عرض التفاصيل")
                    .font(.body.bold())
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(DTPrimaryButtonStyle())
        }
        .padding()
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .shadow(color: .black.opacity(0.05), radius: 4, x: 0, y: 2)
    }
}
