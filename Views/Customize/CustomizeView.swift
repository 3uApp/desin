//
//  CustomizeView.swift
//  Designer touch
//
//  Created by Badrshammry on 12/04/1447 AH.
//

import SwiftUI
import PhotosUI

struct CustomizeView: View {
    @StateObject private var viewModel: CustomizeViewModel
    @State private var showResetAlert = false

    init(template: Template) {
        _viewModel = StateObject(wrappedValue: CustomizeViewModel(template: template))
    }

    // تقسيم الحقول لتخفيف عبء type-checker
    private var textFields:  [EditableField] { viewModel.template.editable.filter { $0.type == .text  } }
    private var colorFields: [EditableField] { viewModel.template.editable.filter { $0.type == .color } }
    private var imageFields: [EditableField] { viewModel.template.editable.filter { $0.type == .image } }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                // عنوان ورأس عربي بالكامل
                HStack(spacing: 10) {
                    Label("\(viewModel.template.preview.durationSec) ث", systemImage: "clock")
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                // اسم القالب كما في المانيفست (قد يكون إنجليزيًا)
                Text(viewModel.template.name)
                    .font(.title3.weight(.semibold))

                Text("اختر القيم ثم أنشئ طلب الرندر")
                    .foregroundStyle(.secondary)

                // النصوص
                if !textFields.isEmpty {
                    SectionHeader("النصوص")
                    VStack(spacing: 12) {
                        ForEach(textFields) { field in
                            LabeledFieldBox(
                                titleAr: field.displayNameAr,
                                titleEn: field.helperAr
                            ) {
                                TextField("أدخل النص...", text: Binding(
                                    get: { viewModel.params[field.key] ?? "" },
                                    set: { viewModel.set($0, for: field.key) }
                                ))
                                .textFieldStyle(.roundedBorder)
                            }
                        }
                    }
                }

                // الألوان
                if !colorFields.isEmpty {
                    SectionHeader("الألوان")
                    VStack(spacing: 12) {
                        ForEach(colorFields) { field in
                            LabeledFieldBox(
                                titleAr: field.displayNameAr,
                                titleEn: field.helperAr
                            ) {
                                ColorPicker("",
                                    selection: Binding<Color>(
                                        get: { Color(hex: viewModel.params[field.key] ?? "#FFFFFF") },
                                        set: { viewModel.set($0.toHex() ?? "#FFFFFF", for: field.key) }
                                    )
                                )
                                .labelsHidden()
                            }
                        }
                    }
                }

                // الصور
                if !imageFields.isEmpty {
                    SectionHeader("الصور")
                    VStack(spacing: 12) {
                        ForEach(imageFields) { field in
                            LabeledFieldBox(
                                titleAr: field.displayNameAr,
                                titleEn: field.helperAr
                            ) {
                                ImageRow(viewModel: viewModel, field: field)
                            }
                        }
                    }
                }

                // أزرار التحكم
                VStack(spacing: 10) {
                    Button(role: .destructive) {
                        showResetAlert = true
                    } label: {
                        Label("إرجاع القيم الافتراضية", systemImage: "arrow.counterclockwise")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(DTSecondaryButtonStyle())
                    .alert("تأكيد", isPresented: $showResetAlert) {
                        Button("إلغاء", role: .cancel) {}
                        Button("إرجاع", role: .destructive) {
                            viewModel.resetToDefaults()
                        }
                    } message: {
                        Text("هل ترغـب بإرجـاع جميع القيم إلى الوضع الافتراضي؟")
                    }

                    Button {
                        let _ = viewModel.createRenderJob()
                    } label: {
                        Label("إنشاء طلب الرندر", systemImage: "play.circle.fill")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(DTPrimaryButtonStyle())
                }
                .padding(.top, 8)
            }
            .padding(.horizontal)
            .padding(.bottom, 24)
        }
        .navigationTitle("تخصيص القالب")
        .navigationBarTitleDisplayMode(.large)
        .environment(\.layoutDirection, .rightToLeft)
        .backChevron()
    }
}

// MARK: - صناديق حقول مع عنوان عربي + سطر مساعد من المانيفست
private struct LabeledFieldBox<Content: View>: View {
    let titleAr: String
    let titleEn: String
    @ViewBuilder var content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            // العنوان بالعربية بارز
            Text(titleAr)
                .font(.callout.weight(.semibold))

            // سطر مساعد (label من المانيفست – قد يكون إنجليزيًا)
            if !titleEn.isEmpty {
                Text(titleEn)
                    .font(.caption)
                    .foregroundColor(DTTheme.textSecondary)
            }

            content
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(Color(.secondarySystemBackground))
        )
    }
}

private struct SectionHeader: View {
    let title: String
    init(_ title: String) { self.title = title }
    var body: some View {
        Text(title)
            .font(.title3.weight(.semibold))
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.top, 6)
    }
}

// صف الصورة مع PhotosPicker
private struct ImageRow: View {
    @ObservedObject var viewModel: CustomizeViewModel
    let field: EditableField
    @State private var item: PhotosPickerItem?

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            if let ui = viewModel.pickedImages[field.key] {
                Image(uiImage: ui)
                    .resizable()
                    .scaledToFit()
                    .frame(maxHeight: 180)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    .shadow(radius: 2)
            }

            PhotosPicker(selection: $item, matching: .images) {
                Label("اختيار صورة", systemImage: "photo.on.rectangle")
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .onChange(of: item) { newItem in
                guard let newItem else { return }
                Task {
                    if let data = try? await newItem.loadTransferable(type: Data.self),
                       let ui = UIImage(data: data) {
                        await MainActor.run {
                            viewModel.setImage(ui, for: field.key)
                        }
                    }
                }
            }
        }
    }
}


// MARK: - Color -> Hex
extension Color {
    func toHex() -> String? {
        let ui = UIColor(self)
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        guard ui.getRed(&r, green: &g, blue: &b, alpha: &a) else { return nil }
        let ri = lroundf(Float(r * 255))
        let gi = lroundf(Float(g * 255))
        let bi = lroundf(Float(b * 255))
        return String(format: "#%02X%02X%02X", ri, gi, bi)
    }
}
