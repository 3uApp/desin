import SwiftUI

struct TemplateDetailView: View {
    let template: Template

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {

                // صورة المعاينة (إن وُجدت ضمن الأصول)
                if !template.preview.thumbnail.isEmpty {
                    Image(template.preview.thumbnail)
                        .resizable()
                        .scaledToFit()
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                        .shadow(radius: 3)
                        .padding(.bottom, 8)
                }

                // العنوان والمدة
                HStack {
                    Text(template.name)
                        .font(.title2.bold())
                    Spacer()
                    Label("\(template.preview.durationSec) ث", systemImage: "clock")
                        .foregroundStyle(.secondary)
                }

                Divider()

                // الحقول القابلة للتخصيص
                if !template.editable.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("الحقول القابلة للتخصيص")
                            .font(.headline)
                        ForEach(template.editable) { field in
                            HStack {
                                Text(field.type.displayNameAr)
                                    .foregroundStyle(.secondary)
                                Spacer()
                                Text(field.label)
                            }
                            .font(.body)
                        }
                    }
                    .padding(.vertical, 8)
                }

                // زر التخصيص
                NavigationLink(destination: CustomizeView(template: template)) {
                    Text("تخصيص")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(DTPrimaryButtonStyle())
            }
            .padding()
        }
        .navigationTitle("تفاصيل القالب")
        .navigationBarTitleDisplayMode(.inline)
        .environment(\.layoutDirection, .rightToLeft)
        .backChevron()
    }
}

